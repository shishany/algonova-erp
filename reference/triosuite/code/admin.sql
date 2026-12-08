-- SQL_STORED_PROCEDURE AdminSimCardLogs_CreateAutomatic
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimCardLogs_CreateAutomatic]
	@SimCardID				INT				, @ActivityDate				DATE					,
	@SimCardStatusID		VARCHAR(50)		, @SimCardInstallStatusID	VARCHAR(50)				,
	@DescriptionEn			NVARCHAR(250)	, @DescriptionAr			NVARCHAR(250)			,
	@EmpID					INT				, @OrgID					INT						,
	@TicketID				INT				, @Temp2					INT						,
	@Temp3					INT				, @Temp4					INT						,
	@Temp5					INT				, @Note						NVARCHAR(250)			,
	@ReferenceTableName		VARCHAR(250)	, @ReferenceTableRecordID	INT						,
	@CompanyID				INT				, @UserID					INT						,
	@LanguageID				INT				, @ErrorMessage				NVARCHAR(250) OUTPUT

AS
BEGIN
	
	DECLARE @SimLogID			INT

	SET @SimLogID = NULL

	INSERT INTO AdminSimCardLogs
		(	CompanyID			, SimCardID					, ActivityDate		, SimCardStatusID	, SimCardInstallStatusID	, 
			DescriptionEn		, DescriptionAr				, EmpID				, OrgID				, TicketID					, 
			ReferenceTableName	, ReferenceTableRecordID	, CreatedUser		, CreatedDate		, Note						)
	VALUES
		(	@CompanyID			, @SimCardID				, @ActivityDate		, @SimCardStatusID	, @SimCardInstallStatusID	, 
			@DescriptionEn		, @DescriptionAr			, @EmpID			, @OrgID			, @TicketID					, 
			@ReferenceTableName	, @ReferenceTableRecordID	, @UserID			, GETDATE()			, @Note						)

	SET @SimLogID = SCOPE_IDENTITY()

	IF @SimLogID IS NULL
	BEGIN
		
		SET @ErrorMessage = 'There is no Sim Card log'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لم يتم انشاء حركة للشريحة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE AdminSimCardPrices_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimCardPrices_Create]
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
		
	DECLARE @SimCardID				INT						DECLARE @SimCardPriceID						INT
	DECLARE @FromDate				DATE					DECLARE @ToDate								DATE
	DECLARE @MaxCompanyAmount		DECIMAL(18,6)			DECLARE @MainCurrencyMaxCompanyAmount		DECIMAL(18,6)
	DECLARE @CurrencyID				VARCHAR(4)
	DECLARE @MainCurrencyID			VARCHAR(4)				DECLARE @ExchangeRate						DECIMAL(18,6)

	DECLARE @TransCount				INT						DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@SimCardID			= SimCardID			, @SimCardPriceID	= ID			,
			@FromDate			= FromDate			, @ToDate			= ToDate		, 
			@MaxCompanyAmount	= MaxCompanyAmount	, @CurrencyID		= CurrencyID
		FROM AdminSimCardPrices
	WHERE ID = @ID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @FromDate IS NULL OR @ToDate IS NULL
	BEGIN
		
		SET @ErrorMessage = 'To Date or From Date field is not defined in Prices - line : ' + CONVERT(VARCHAR(10), @SimCardPriceID)
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'تاريخ النهاية او تاريخ البداية غير معرفة في الاسعار - السطر : ' + CONVERT(VARCHAR(10), @SimCardPriceID)

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	IF @FromDate > @ToDate
	BEGIN
		
		SET @ErrorMessage = 'To date field should be greater than from date in Prices - line : ' + CONVERT(VARCHAR(10), @SimCardPriceID)
		IF @LanguageID = 2
			SET @ErrorMessage = 'تاريخ النهاية لابد أن يكون أكبر من تاريخ البداية في الاسعار - السطر : ' + CONVERT(VARCHAR(10), @SimCardPriceID)

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM AdminSimCardPrices
	WHERE SimCardID						= @SimCardID
	  AND ID							<> @ID
	  AND (	CONVERT(DATE, @FromDate)	BETWEEN CONVERT(DATE, FromDate) AND CONVERT(DATE, ToDate)
		 OR CONVERT(DATE, @ToDate)		BETWEEN CONVERT(DATE, FromDate) AND CONVERT(DATE, ToDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		SET @ErrorMessage = 'The beginning of the new period should be greater than the end of the previuos period - line : ' + CONVERT(VARCHAR(10), @SimCardPriceID)
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'تاريخ بداية لابد أن يكون أكبر من أخر تاريخ نهاية - السطر : ' + CONVERT(VARCHAR(10), @SimCardPriceID)

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	-- ### ### Currency ### ###
	IF @CurrencyID IS NULL
	BEGIN

		SET @ErrorMessage = ' Currency is not defined' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لايوجد عملة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @FromDate)

	IF ISNULL(@ExchangeRate , 0) = 0
	BEGIN

		SET @ErrorMessage = ' Exchange Rate is not defined or equal zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' معامل تحويل العملة فارغ أو يساوى صفر ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Currency ### ###

	SET @MaxCompanyAmount				= ISNULL(@MaxCompanyAmount , 0)

	SET @MainCurrencyMaxCompanyAmount	= @MaxCompanyAmount * @ExchangeRate
	SET @MainCurrencyMaxCompanyAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyMaxCompanyAmount, @MainCurrencyID, -1)

	UPDATE AdminSimCardPrices
		SET	CurrencyID						= @CurrencyID					,
			MainCurrencyID					= @MainCurrencyID				,
			ExchangeRate					= @ExchangeRate					,
			MaxCompanyAmount				= @MaxCompanyAmount				,
			MainCurrencyMaxCompanyAmount	= @MainCurrencyMaxCompanyAmount
	WHERE ID = @SimCardPriceID

END


-- SQL_STORED_PROCEDURE AdminSimCards_Active
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimCards_Active]
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@SimCardStatusID		VARCHAR(50)			DECLARE @ActivationDate			DATE
	
	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@SimCardStatusID	= SimCardStatusID		,
			@ActivationDate		= ActivationDate
		FROM AdminSimCards
	WHERE ID = @ID
	
	IF @SimCardStatusID = 'Created'
	BEGIN
		
		SET @ActivationDate = ISNULL(@ActivationDate , GETDATE())

		UPDATE AdminSimCards
			SET SimCardStatusID	= 'Activated'		,
				ActivationDate	= @ActivationDate
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimCards_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimCards_Create]
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@SimCardStatusID		VARCHAR(50)				DECLARE @ActivationDate						DATE
	
	DECLARE @TransID				INT
	DECLARE @FromDate				DATE					DECLARE @ToDate								DATE
	DECLARE @MaxCompanyAmount		DECIMAL(18,6)			DECLARE @MainCurrencyMaxCompanyAmount		DECIMAL(18,6)
	DECLARE @CurrencyID				VARCHAR(4)
	DECLARE @MainCurrencyID			VARCHAR(4)				DECLARE @ExchangeRate						DECIMAL(18,6)

	DECLARE @TransCount				INT						DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@SimCardStatusID	= SimCardStatusID		,
			@ActivationDate		= ActivationDate
		FROM AdminSimCards
	WHERE ID = @ID

	DECLARE AdminSimCardPrices CURSOR FOR  
		SELECT ID
			FROM AdminSimCardPrices
				WHERE SimCardID = @ID

	OPEN AdminSimCardPrices

	FETCH NEXT FROM AdminSimCardPrices INTO @TransID
			
	WHILE @@FETCH_STATUS = 0   
	BEGIN

		EXECUTE AdminSimCardPrices_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

		FETCH NEXT FROM AdminSimCardPrices INTO @TransID
			
	END

	CLOSE AdminSimCardPrices   
	DEALLOCATE AdminSimCardPrices

END


-- SQL_STORED_PROCEDURE AdminSimCards_InActive
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimCards_InActive]
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@SimCardStatusID		VARCHAR(50)			DECLARE	@SimCardInstallStatusID			VARCHAR(50)
	DECLARE @ActivationDate			DATE
	
	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@SimCardStatusID		= SimCardStatusID			,
			@SimCardInstallStatusID	= SimCardInstallStatusID	,
			@ActivationDate			= ActivationDate
		FROM AdminSimCards
	WHERE ID = @ID
	
	IF @SimCardStatusID = 'Activated' AND @SimCardInstallStatusID IS NULL
	BEGIN
		
		UPDATE AdminSimCards
			SET SimCardStatusID	= 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Sim status should be Activated and there is no transaction occured on it'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الشريحة يجب ان تكون مفعلة ولا يوجد علبها حركات'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimInvoiceConfirmation_Clear

CREATE PROCEDURE[dbo].[AdminSimInvoiceConfirmation_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ConfirmationStatusID		VARCHAR(50)			

	DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT  @ConfirmationStatusID = ConfirmationStatusID			
		FROM AdminSimInvoiceConfirmation
	WHERE ID = @ID 

	IF @ConfirmationStatusID = 'Fetched'
	BEGIN

		DELETE FROM AdminSimInvoiceConfirmationTrans
			WHERE ConfirmationID = @ID

		UPDATE AdminSimInvoiceConfirmation
			SET ConfirmationStatusID	= 'Created'	,
				NetTotalCompanyAmount	= 0
		WHERE ID = @ID 

	END	
	ELSE
	BEGIN

		
		SET @ErrorMessage = 'Status should be Fetched'
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END


-- SQL_STORED_PROCEDURE AdminSimInvoiceConfirmation_Create

CREATE PROCEDURE[dbo].[AdminSimInvoiceConfirmation_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ConfirmationStatusID		VARCHAR(50)			DECLARE @TransactionDate					DATE
	DECLARE @FromDate					DATE				DECLARE @ToDate								DATE

	DECLARE	@VendorID					INT					DECLARE	@ProjectID							INT				
	DECLARE	@CountryID					INT					DECLARE	@CityID								INT
	DECLARE	@OrgID						INT
	DECLARE	@ExceededMaxCompAmount		BIT					DECLARE	@ExceededMaxCompAmountAndIgnored	BIT	
	DECLARE	@NetTotalCompanyAmount		DECIMAL(18,6)	

	DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT  @ConfirmationStatusID	= ConfirmationStatusID			, @VendorID							= VendorID							, 
			@FromDate				= FromDate						, @ToDate							= ToDate							, 
			@OrgID					= OrgID							, @ProjectID						= ProjectID							, 
			@ExceededMaxCompAmount	= ExceededMaxCompAmount			, @ExceededMaxCompAmountAndIgnored	= ExceededMaxCompAmountAndIgnored	
		FROM AdminSimInvoiceConfirmation
	WHERE ID = @ID 

	IF @ConfirmationStatusID = 'Created'
	BEGIN

		EXECUTE AdminSimInvoiceConfirmation_Fetch 	NULL , @ID  , @CompanyID  , @UserID  , @LanguageID 
		
		SET @NetTotalCompanyAmount = 0

		SELECT @NetTotalCompanyAmount = SUM(ISNULL(CompanyAmount,0)) 
			FROM AdminSimInvoiceConfirmationTrans 
		WHERE ConfirmationID = @ID

		UPDATE AdminSimInvoiceConfirmation
			SET NetTotalCompanyAmount			= ISNULL(@NetTotalCompanyAmount				,0)	,
				ExceededMaxCompAmount			= ISNULL(ExceededMaxCompAmount				,0)	,
				ExceededMaxCompAmountAndIgnored	= ISNULL(ExceededMaxCompAmountAndIgnored	,0)	
		WHERE ID = @ID

	END	
	
END


-- SQL_STORED_PROCEDURE AdminSimInvoiceConfirmation_Fetch

CREATE PROCEDURE[dbo].[AdminSimInvoiceConfirmation_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ConfirmationStatusID			VARCHAR(50)			DECLARE @TransactionDate						DATE
	DECLARE @FromDate						DATE				DECLARE @ToDate									DATE

	DECLARE	@VendorID						INT					DECLARE	@ProjectID_H							INT
	DECLARE	@OrgID_H						INT					DECLARE	@SimInvoices							VARCHAR(250)
	DECLARE	@ExceededMaxCompAmount			BIT					DECLARE	@ExceededMaxCompAmountAndIgnored		BIT	
	
	DECLARE	@SimInvoiceID					INT					DECLARE	@SimInvoiceTransID						INT
	DECLARE	@SimID_T						INT					DECLARE	@EmpID_T								INT
	DECLARE @OrgID_T						INT					DECLARE	@ProjectID_T							INT
	DECLARE @OrgID_Emp						INT

	DECLARE @CompanyAmount					DECIMAL(18,6)		DECLARE @MainCurrencyCompanyAmount				DECIMAL(18,6)

	DECLARE	@DimensionID					INT					DECLARE	@DimensionSourceID						VARCHAR(50)
	DECLARE	@ReferenceTableName_Dim			VARCHAR(250)		DECLARE @ReferenceTableRecordID_Dim				INT

	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT  @ConfirmationStatusID	= ConfirmationStatusID				, @VendorID							= VendorID									, 
			@FromDate				= FromDate							, @ToDate							= ToDate									,
			@SimInvoices			= SimInvoices						,
			@OrgID_H				= OrgID								, @ProjectID_H						= ProjectID									, 
			@ExceededMaxCompAmount	= ISNULL(ExceededMaxCompAmount,0)	, @ExceededMaxCompAmountAndIgnored	= ISNULL(ExceededMaxCompAmountAndIgnored,0)	
		FROM AdminSimInvoiceConfirmation
	WHERE ID = @ID

	IF @ConfirmationStatusID = 'Created'
	BEGIN

		--### @SimInvoices
		SELECT @ID AS ConfirmationID , ID AS SimInvoiceID , DescriptionEn , DescriptionAr INTO #SimInvoices
			FROM AdminSimInvoices
		WHERE ISNULL(@SimInvoices , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare(@SimInvoices , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@SimInvoices , '') = ''
			SET @SimInvoices = NULL

		SELECT	@ID																			ConfirmationID				,
				SIT.InvoiceID																SimInvoiceID				,
				SIT.ID																		SimInvoiceTransID			,
				SIM.ID																		SimID						,
				SA.ID																		SimAccountNumID				,
				SA.DescriptionEn															SimAccountNumber			,
				SIM.Code																SimServiceNumber			,
				VT.ID																		VendID						,
				VT.DescriptionEn															VendDescriptionEn			,
				VT.DescriptionAr															VendDescriptionAr			,
				ET.ID																		EmpID						,
				ET.FamilyNameEn																EmpDescriptionEn			,
				ET.FamilyNameAr																EmpDescriptionAr			,
				ORG.ID																		OrgID						,
				ORG.DescriptionEn															OrgDescriptionEn			,
				ORG.DescriptionAr															OrgDescriptionAr			,
				CONVERT(INT			, NULL)													ProjectID					,
				CONVERT(VARCHAR(250), NULL)													ProjectDescriptionEn		,
				CONVERT(VARCHAR(250), NULL)													ProjectDescriptionAr		,
				SIT.CompanyAmount															CompanyAmount				,
				SIT.MainCurrencyCompanyAmount												MainCurrencyCompanyAmount	,
				SIT.CurrencyID																CurrencyID					,
				SIT.ExchangeRate															ExchangeRate				,
				SIT.MainCurrencyID															MainCurrencyID				,
				SIT.EmpID																	LastSimEmpID				,
				SIT.Amount																	InvoiceAmount				,
				SIT.MaxCompanyAmount														MaxCompanyAmount			,
				CONVERT(BIT, ISNULL(SIT.IgnoreMaximumCompanyAmount,0))						IgnoreMaximumCompanyAmount
			INTO #AdminSimInvoices
			FROM AdminSimInvoices SI
				INNER JOIN AdminSimInvoiceTransDetails	SIT	ON	SI.ID					= SIT.InvoiceID
				INNER JOIN AdminSimCards				SIM	ON	SIT.SimCardID			= SIM.ID
				INNER JOIN AdminSimAccounts				SA	ON	SIM.SimAccountID		= SA.ID
				INNER JOIN VendTable					VT	ON	SIM.VendID				= VT.ID
				LEFT JOIN HrEmpTable					ET	ON	SIT.EmpID				= ET.ID
				LEFT JOIN HrOrganizations				ORG	ON	SIT.OrgID				= ORG.ID
		WHERE VT.ID								= @VendorID
		  AND (@SimInvoices						IS NULL 
				OR SI.ID						IN (SELECT S.SimInvoiceID FROM #SimInvoices S WHERE ConfirmationID = @ID))
		  AND SI.InvoiceStatusID				= 'Fetched'
		  AND CONVERT(DATE , SI.InvoiceDate)	>= ISNULL(CONVERT(DATE , @FromDate	)	, CONVERT(DATE , SI.InvoiceDate))
		  AND CONVERT(DATE , SI.InvoiceDate)	<= ISNULL(CONVERT(DATE , @ToDate	)	, CONVERT(DATE , SI.InvoiceDate))

		SELECT *
			INTO #AdminSimInvoiceConfirmationTrans
			FROM AdminSimInvoiceConfirmationTrans
		WHERE 1 = 2

		DELETE FROM #AdminSimInvoiceConfirmationTrans

		INSERT INTO #AdminSimInvoiceConfirmationTrans
			(	CompanyID			, ConfirmationID			, SimInvoiceID				, SimInvoiceTransID	,
				SimID				, SimAccountNumID			, SimAccountNumber			, SimServiceNumber	,
				EmpID				, EmpDescriptionEn			, EmpDescriptionAr			,
				VendID				, VendDescriptionEn			, VendDescriptionAr			,
				ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr		,
				OrgID				, OrgDescriptionEn			, OrgDescriptionAr			,
				Approved			, CompanyAmount				, MainCurrencyCompanyAmount	,
				CurrencyID			, MainCurrencyID			, ExchangeRate				)
		SELECT	@CompanyID			, @ID						, SimInvoiceID				, SimInvoiceTransID	,
				SimID				, SimAccountNumID			, SimAccountNumber			, SimServiceNumber	, 
				EmpID				, EmpDescriptionEn			, EmpDescriptionAr			, 
				VendID				, VendDescriptionEn			, VendDescriptionAr			, 
				ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr		, 
				OrgID				, OrgDescriptionEn			, OrgDescriptionAr			, 
				0					, CompanyAmount				, MainCurrencyCompanyAmount	,
				CurrencyID			, MainCurrencyID			, ExchangeRate
			FROM #AdminSimInvoices
		WHERE ConfirmationID								= @ID
		  AND ISNULL(@ExceededMaxCompAmountAndIgnored,0)	= 0
		  AND @ExceededMaxCompAmount						= 0

		INSERT INTO #AdminSimInvoiceConfirmationTrans
			(	CompanyID			, ConfirmationID			, SimInvoiceID				, SimInvoiceTransID	,
				SimID				, SimAccountNumID			, SimAccountNumber			, SimServiceNumber	,
				EmpID				, EmpDescriptionEn			, EmpDescriptionAr			,
				VendID				, VendDescriptionEn			, VendDescriptionAr			,
				ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr		,
				OrgID				, OrgDescriptionEn			, OrgDescriptionAr			,
				Approved			, CompanyAmount				, MainCurrencyCompanyAmount	,
				CurrencyID			, MainCurrencyID			, ExchangeRate				)
		SELECT	@CompanyID			, @ID						, SimInvoiceID				, SimInvoiceTransID	,
				SimID				, SimAccountNumID			, SimAccountNumber			, SimServiceNumber	,
				EmpID				, EmpDescriptionEn			, EmpDescriptionAr			,
				VendID				, VendDescriptionEn			, VendDescriptionAr			,
				ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr		,
				OrgID				, OrgDescriptionEn			, OrgDescriptionAr			,
				0					, CompanyAmount				, MainCurrencyCompanyAmount	,
				CurrencyID			, MainCurrencyID			, ExchangeRate
			FROM #AdminSimInvoices SI
		WHERE ConfirmationID								= @ID
		  AND LastSimEmpID									IS NULL
		  AND InvoiceAmount									> MaxCompanyAmount
		  AND ISNULL(@ExceededMaxCompAmountAndIgnored,0)	= 0
		  AND @ExceededMaxCompAmount						= 1

		INSERT INTO #AdminSimInvoiceConfirmationTrans
			(	CompanyID			, ConfirmationID			, SimInvoiceID				, SimInvoiceTransID	,
				SimID				, SimAccountNumID			, SimAccountNumber			, SimServiceNumber	,
				EmpID				, EmpDescriptionEn			, EmpDescriptionAr			,
				VendID				, VendDescriptionEn			, VendDescriptionAr			,
				ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr		,
				OrgID				, OrgDescriptionEn			, OrgDescriptionAr			,
				Approved			, CompanyAmount				, MainCurrencyCompanyAmount	,
				CurrencyID			, MainCurrencyID			, ExchangeRate				)
		SELECT	@CompanyID			, @ID						, SimInvoiceID				, SimInvoiceTransID	,
				SimID				, SimAccountNumID			, SimAccountNumber			, SimServiceNumber	,
				EmpID				, EmpDescriptionEn			, EmpDescriptionAr			,
				VendID				, VendDescriptionEn			, VendDescriptionAr			,
				ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr		,
				OrgID				, OrgDescriptionEn			, OrgDescriptionAr			,
				0					, CompanyAmount				, MainCurrencyCompanyAmount	,
				CurrencyID			, MainCurrencyID			, ExchangeRate
			FROM #AdminSimInvoices SI
		WHERE ConfirmationID								= @ID
		 AND ISNULL(IgnoreMaximumCompanyAmount, 0)			= 1
		 AND InvoiceAmount									> MaxCompanyAmount
		 AND ISNULL(@ExceededMaxCompAmountAndIgnored, 0)	= 1
		 AND @ExceededMaxCompAmount							= 0

		SELECT *
			INTO #AdminSimInvoiceConfirmationTrans_1
			FROM AdminSimInvoiceConfirmationTrans
		WHERE 1 = 2

		DELETE FROM #AdminSimInvoiceConfirmationTrans_1

		DECLARE AdminSimInvoiceConfirmationTrans CURSOR FOR
			SELECT	SIT.SimInvoiceID						, SIT.SimInvoiceTransID						,
					SIT.SimID								, SIT.EmpID									,
					ET.OrgID								, SIT.OrgID									,
					ISNULL(SIT.CompanyAmount, 0)			, ISNULL(SIT.MainCurrencyCompanyAmount, 0)	,
					DimensionSourceID						, ReferenceTableName
				FROM #AdminSimInvoiceConfirmationTrans SIT
						INNER JOIN	AdminSimCards	SC ON SC.ID = SIT.SimID
						LEFT JOIN	HrEmpTable		ET ON ET.ID = SIT.EmpID
						LEFT JOIN	HrGenDimensions	GD ON GD.ID = SC.DimensionSourceID
					WHERE SIT.ConfirmationID = @ID
						ORDER BY SimID

		OPEN AdminSimInvoiceConfirmationTrans

		FETCH NEXT FROM AdminSimInvoiceConfirmationTrans INTO	@SimInvoiceID		, @SimInvoiceTransID			,
																@SimID_T			, @EmpID_T						,
																@OrgID_Emp			, @OrgID_T						,
																@CompanyAmount		, @MainCurrencyCompanyAmount	,
																@DimensionSourceID	, @ReferenceTableName_Dim
			
		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @CompanyAmount > 0
			BEGIN
				
				SET @ReferenceTableRecordID_Dim = NULL

				IF @DimensionSourceID IS NOT NULL AND (@EmpID_T IS NOT NULL OR @OrgID_T IS NOT NULL)
				BEGIN
					
					IF @DimensionSourceID = 'EmpID'
					BEGIN

						IF @EmpID_T IS NOT NULL
						BEGIN

							SET @ReferenceTableRecordID_Dim = @EmpID_T

						END

						ELSE IF @OrgID_T IS NOT NULL
						BEGIN
							
							SET @ErrorMessage = 'The sim card is with an organizaion and the dimension source of the sim is Employee, it should be Organization'
		
							IF @LanguageID = 2
								SET @ErrorMessage = 'الشريحة مسلمة الى قسم ومصدر توزيع التكلفة (موظف) يجب ان يكون المصدر (قسم)'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

					ELSE IF @DimensionSourceID = 'OrgID'
					BEGIN
						
						IF @EmpID_T IS NOT NULL
							SET @ReferenceTableRecordID_Dim = @OrgID_Emp
						ELSE IF @OrgID_T IS NOT NULL
							SET @ReferenceTableRecordID_Dim = @OrgID_T
						
					END

				END
				ELSE
				BEGIN
					
					SET @ReferenceTableName_Dim		= 'AdminSimCards'
					SET @ReferenceTableRecordID_Dim = @SimID_T

				END

				INSERT INTO #AdminSimInvoiceConfirmationTrans_1
					(	CompanyID						, ConfirmationID			, SimInvoiceID				, SimInvoiceTransID			,
						SimID							, SimAccountNumID			, SimAccountNumber			, SimServiceNumber			,
						EmpID							, EmpDescriptionEn			, EmpDescriptionAr			, 
						VendID							, VendDescriptionEn			, VendDescriptionAr			, 
						ProjectID						, ProjectDescriptionEn		, ProjectDescriptionAr		, 
						OrgID							, OrgDescriptionEn			, OrgDescriptionAr			, Approved					,
						CompanyAmount												, 
						MainCurrencyCompanyAmount									,
						CurrencyID						, MainCurrencyID			, ExchangeRate				)
				SELECT	@CompanyID						, @ID						, SICT.SimInvoiceID			, SICT.SimInvoiceTransID	,
						SICT.SimID						, SICT.SimAccountNumID		, SICT.SimAccountNumber		, SICT.SimServiceNumber		,
						DI.EmpID						, NULL						, NULL						,
						SICT.VendID						, SICT.VendDescriptionEn	, SICT.VendDescriptionAr	,
						DI.ProjectID					, NULL						, NULL						,
						DI.OrgID						, NULL						, NULL						, 0							,
						(SICT.CompanyAmount * DI.AllocationPercentage) / 100.00									,
						(SICT.MainCurrencyCompanyAmount	* DI.AllocationPercentage) / 100.00						,
						SICT.CurrencyID					, SICT.MainCurrencyID		, SICT.ExchangeRate
					FROM #AdminSimInvoiceConfirmationTrans SICT
								INNER JOIN Dimensions DI	ON	DI.LinkedRecordID	= @ReferenceTableRecordID_Dim
															AND DI.LinkedTable		= @ReferenceTableName_Dim
				WHERE ConfirmationID			= @ID
					AND SICT.SimInvoiceTransID	= @SimInvoiceTransID
					AND SICT.SimInvoiceID		= @SimInvoiceID

			END

			FETCH NEXT FROM AdminSimInvoiceConfirmationTrans INTO	@SimInvoiceID		, @SimInvoiceTransID			,
																	@SimID_T			, @EmpID_T						,
																	@OrgID_Emp			, @OrgID_T						,
																	@CompanyAmount		, @MainCurrencyCompanyAmount	,
																	@DimensionSourceID	, @ReferenceTableName_Dim
		END
		CLOSE AdminSimInvoiceConfirmationTrans
		DEALLOCATE AdminSimInvoiceConfirmationTrans

		INSERT INTO AdminSimInvoiceConfirmationTrans
			(	CompanyID			, ConfirmationID			, SimInvoiceID						, SimInvoiceTransID		,
				SimID				, SimAccountNumID			, SimAccountNumber					, SimServiceNumber		, 
				EmpID				, EmpDescriptionEn			, EmpDescriptionAr					, 
				VendID				, VendDescriptionEn			, VendDescriptionAr					, 
				ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr				, 
				OrgID				, OrgDescriptionEn			, OrgDescriptionAr					, 
				Approved			, CompanyAmount				, MainCurrencyCompanyAmount			,
				CurrencyID			, MainCurrencyID			, ExchangeRate						)
		SELECT	@CompanyID			, @ID						, SimInvoiceID						, SimInvoiceTransID		,
				SICT.SimID			, SICT.SimAccountNumID		, SICT.SimAccountNumber				, SICT.SimServiceNumber	, 
				SICT.EmpID			, ET.FullNameEn				, ET.FullNameAr						,
				SICT.VendID			, SICT.VendDescriptionEn	, SICT.VendDescriptionAr			,
				SICT.ProjectID		, P.DescriptionEn			, P.DescriptionAr					,
				SICT.OrgID			, Org.DescriptionEn			, Org.DescriptionAr					,
				Approved			, SICT.CompanyAmount		, SICT.MainCurrencyCompanyAmount	,
				SICT.CurrencyID		, SICT.MainCurrencyID		, SICT.ExchangeRate
			FROM #AdminSimInvoiceConfirmationTrans_1 SICT
					LEFT JOIN HrEmpTable		ET	ON	SICT.EmpID		= ET.ID
					LEFT JOIN HrOrganizations	Org	ON	SICT.OrgID		= Org.ID
					LEFT JOIN ProjectTable		P	ON	SICT.ProjectID	= P.ID
		WHERE ConfirmationID				= @ID
		  AND ISNULL(SICT.ProjectID	, -1)	= ISNULL(@ProjectID_H	, ISNULL(SICT.ProjectID	, -1))
		  AND ISNULL(SICT.OrgID		, -1)	= ISNULL(@OrgID_H		, ISNULL(SICT.OrgID		, -1))

		UPDATE AdminSimInvoiceConfirmation
			SET ConfirmationStatusID = 'Fetched'
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimInvoiceConfirmation_FinalApprove

CREATE PROCEDURE[dbo].[AdminSimInvoiceConfirmation_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ConfirmationStatusID		VARCHAR(50)		
		
	DECLARE @TransCount					INT
	DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT  @ConfirmationStatusID = ConfirmationStatusID				
		FROM AdminSimInvoiceConfirmation
	WHERE ID = @ID 

	IF @ConfirmationStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM AdminSimInvoiceConfirmationTrans
		WHERE ConfirmationID		= @ID
		  AND ISNULL(Approved, 0)	= 1
		
		IF ISNULL(@TransCount,0) = 0
		BEGIN
			
			SET @ErrorMessage = 'At least on transaction should be approved'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'حركة واحدة على الاقل يجب ان يكون موافق عليها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE AdminSimInvoiceConfirmation
			SET ConfirmationStatusID = 'Approved'
		WHERE ID = @ID 

	END	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE AdminSimInvoiceConfirmation_FirstApprove

CREATE PROCEDURE[dbo].[AdminSimInvoiceConfirmation_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ConfirmationStatusID		VARCHAR(50)			

	DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT  @ConfirmationStatusID = ConfirmationStatusID				
		FROM AdminSimInvoiceConfirmation
	WHERE ID = @ID 

	IF @ConfirmationStatusID = 'Fetched'
	BEGIN

		UPDATE AdminSimInvoiceConfirmation
			SET ConfirmationStatusID = 'Requested'
		WHERE ID = @ID 

	END	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched '
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE AdminSimInvoiceConfirmation_Reject

CREATE PROCEDURE[dbo].[AdminSimInvoiceConfirmation_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ConfirmationStatusID		VARCHAR(50)			

	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT  @ConfirmationStatusID	= ConfirmationStatusID				
		FROM AdminSimInvoiceConfirmation
	WHERE ID = @ID 

	IF @ConfirmationStatusID IN( 'Fetched','Requested')
	BEGIN

		UPDATE AdminSimInvoiceConfirmation
			SET ConfirmationStatusID = 'Rejected'
		WHERE ID = @ID 

	END	
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status should be Fetched or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة او مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE AdminSimInvoiceConfirmation_Return

CREATE PROCEDURE[dbo].[AdminSimInvoiceConfirmation_Return] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ConfirmationStatusID		VARCHAR(50)			

	DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT  @ConfirmationStatusID = ConfirmationStatusID				
		FROM AdminSimInvoiceConfirmation
	WHERE ID = @ID 

	IF @ConfirmationStatusID = 'Requested'
	BEGIN

		UPDATE AdminSimInvoiceConfirmation
			SET ConfirmationStatusID = 'Fetched'
		WHERE ID = @ID 

	END	
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Requested'
		 IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE AdminSimInvoices_Clear
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_Clear]
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @AccrualID			INT			DECLARE	@InvoiceStatusID	VARCHAR(50)
	DECLARE	@Count				INT				
	
	DECLARE @ErrorMessage		VARCHAR(250)
	
	SELECT	@InvoiceStatusID = InvoiceStatusID	
		FROM AdminSimInvoices
	WHERE ID = @ID
	
	IF @InvoiceStatusID = 'Fetched'
	BEGIN
		
		DELETE AdminSimInvoiceTransDetailsImport
			WHERE InvoiceID = @ID

		DELETE AdminSimInvoiceTransDetails
			WHERE InvoiceID = @ID

		DELETE AdminSimInvoiceTrans
			WHERE InvoiceID = @ID

		UPDATE AdminSimInvoices
			SET InvoiceStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مسحوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimInvoices_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE  [dbo].[AdminSimInvoices_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@InvoiceCode							VARCHAR(50)				DECLARE @AdminSimInvoiceSeqD			INT			
	DECLARE	@InvoiceStatusID						VARCHAR(50)				DECLARE	@InvoiceDate					DATE
	
	DECLARE @NetTotal								DECIMAL(18,6)			DECLARE @TotalTax						DECIMAL(18,6)
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)

	DECLARE @MainCurrencyNetTotal					DECIMAL(18,6)			DECLARE @MainCurrencyTotalTax			DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)

	DECLARE @CompanyNetTotal						DECIMAL(18,6)			DECLARE @CompanyTotalTax				DECIMAL(18,6)
	DECLARE @CompanyNetTotalAfterTax				DECIMAL(18,6)

	DECLARE @MainCurrencyCompanyNetTotal			DECIMAL(18,6)			DECLARE @MainCurrencyCompanyTotalTax	DECIMAL(18,6)
	DECLARE @MainCurrencyCompanyNetTotalAfterTax	DECIMAL(18,6)

	DECLARE @EmployeeNetTotal						DECIMAL(18,6)			DECLARE @EmployeeTotalTax				DECIMAL(18,6)
	DECLARE @EmployeeNetTotalAfterTax				DECIMAL(18,6)

	DECLARE @MainCurrencyEmployeeNetTotal			DECIMAL(18,6)			DECLARE @MainCurrencyEmployeeTotalTax	DECIMAL(18,6)
	DECLARE @MainCurrencyEmployeeNetTotalAfterTax	DECIMAL(18,6)

	DECLARE @CurrencyID								VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate							INT

	DECLARE @TransID								INT
	DECLARE @TransCount								INT						DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@InvoiceStatusID		= InvoiceStatusID			, @InvoiceCode			= Code					,
			@InvoiceDate			= CONVERT(DATE,InvoiceDate)	,
			@CurrencyID				= CurrencyID				, @MainCurrencyID		= MainCurrencyID		,
			@ExchangeRate			= ExchangeRate
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Created' 
	BEGIN

		IF @InvoiceCode = '****'
		BEGIN

			SELECT @AdminSimInvoiceSeqD = AdminSimInvoiceSeqID
				FROM AdminParameter
			WHERE ID = 1

			IF @AdminSimInvoiceSeqD IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Admin Sim Invoice Sequence is not defined in the Parameters'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل الفواتير غير معرف في متغيرات النظام' 
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END		

			EXECUTE SysSequences_GenerateSequence	@AdminSimInvoiceSeqD	, 
													@CompanyID				, @InvoiceDate			, 
													@InvoiceCode OUTPUT		, @ErrorMessage OUTPUT	, 1
			IF @ErrorMessage <> 'OK' 
			BEGIN
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE AdminSimInvoices
				SET Code = @InvoiceCode
			WHERE ID = @ID

		END		
		
		IF @InvoiceDate < @InvoiceDate 
		BEGIN

			SET @ErrorMessage = 'Invoice Date should be bigger than To Date' 
	
			IF @LanguageID = 2
				SET @ErrorMessage = 'Invoice Date should be bigger than To Date' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--############# Currency #################
		BEGIN
			
			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
			IF @CurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = 'Currency is not defined' 
				
				IF @LanguageID = 2
				 SET @ErrorMessage = 'العملة غير معرفة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = 'Main Currency is not defined' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'العملة الرئيسية غير معرفة' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @InvoiceDate)
		
			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = 'Exchange Rate is not defined of equal zero'
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معامل تحويل العملة فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		--############# Currency #################

		UPDATE AdminSimInvoices
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate
		WHERE ID = @ID

		--EXECUTE AdminSimInvoices_Fetch	@MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END

	UPDATE AdminSimInvoiceTrans
		SET CurrencyID			= @CurrencyID			,
			MainCurrencyID		= @MainCurrencyID		,
			ExchangeRate		= @ExchangeRate			,
			Amount				= ISNULL(Amount, 0)		,
			NetTotalAfterTax	= ISNULL(Amount, 0)		,
			CompanyAmount		= 0						,
			EmployeeAmount		= 0						,
			CompanyTaxAmount	= 0						,
			EmployeeTaxAmount	= 0
	WHERE InvoiceID = @ID

	DECLARE	AdminSimInvoiceTrans CURSOR FOR
		SELECT ID
			FROM AdminSimInvoiceTrans
				WHERE InvoiceID		= @ID

	OPEN AdminSimInvoiceTrans

	FETCH NEXT FROM AdminSimInvoiceTrans INTO @TransID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		EXECUTE AdminSimInvoiceTrans_Create NULL , @TransID , @CompanyID  , @UserID  , @LanguageID

		FETCH NEXT FROM AdminSimInvoiceTrans INTO @TransID

	END
	CLOSE AdminSimInvoiceTrans
	DEALLOCATE AdminSimInvoiceTrans

	---- ### ### ### Calculate Tax ### ### ### START
	BEGIN
		
		EXECUTE LedgerTaxTransactions_CreateAutomatic	'AdminSimInvoices'			, @ID			, NULL			,
														NULL						, NULL			, NULL			,
														NULL						, NULL			, NULL			,
														@CompanyID					, @UserID		, @LanguageID

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'AdminSimInvoices_Employee'	, @ID			, NULL			,
														NULL						, NULL			, NULL			,
														NULL						, NULL			, NULL			,
														@CompanyID					, @UserID		, @LanguageID
	
		UPDATE LedgerTaxTransactions
			SET ReferenceType = 'AdminSimInvoices'
		WHERE ReferenceType		= 'AdminSimInvoices_Employee'
		  AND ReferenceRecordID = @ID

	END
	---- ### ### ### Calculate Tax ### ### ### END

	SELECT	@ID												SimInvoicesID								,
			T.ID											SimInvoicesTransID							,
			SUM(D.Amount								)	Amount_Sum									, 
			SUM(D.TaxAmount								)	TaxAmount_Sum								, 
			SUM(D.NetTotalAfterTax						)	NetTotalAfterTax_Sum						,
			SUM(D.MainCurrencyAmount					)	MainCurrencyAmount_Sum						,
			SUM(D.MainCurrencyTaxAmount					)	MainCurrencyTaxAmount_Sum					,
			SUM(D.MainCurrencyNetTotalAfterTax			)	MainCurrencyNetTotalAfterTax_Sum			,
			SUM(D.CompanyAmount							)	CompanyAmount_Sum							,
			SUM(D.CompanyTaxAmount						)	CompanyTaxAmount_Sum						,
			SUM(D.CompanyNetTotalAfterTax				)	CompanyNetTotalAfterTax_Sum					,
			SUM(D.EmployeeAmount						)	EmployeeAmount_Sum							,
			SUM(D.EmployeeTaxAmount						)	EmployeeTaxAmount_Sum						,
			SUM(D.EmployeeNetTotalAfterTax				)	EmployeeNetTotalAfterTax_Sum				,
			SUM(D.MainCurrencyCompanyAmount				)	MainCurrencyCompanyAmount_Sum				,
			SUM(D.MainCurrencyEmployeeAmount			)	MainCurrencyEmployeeAmount_Sum				,
			SUM(D.MainCurrencyCompanyNetTotalAfterTax	)	MainCurrencyCompanyNetTotalAfterTax_Sum		,
			SUM(D.MainCurrencyEmployeeNetTotalAfterTax	)	MainCurrencyEmployeeNetTotalAfterTax_Sum
		INTO #AdminSimInvoiceTransDetails
		FROM AdminSimInvoiceTrans T
				INNER JOIN AdminSimInvoiceTransDetails D ON D.InvoiceTransID = T.ID
	WHERE T.InvoiceID = @ID
	GROUP BY T.ID

	UPDATE D
		SET	D.Amount_Sum								= DBO.Currency_GetRoundedValue(D.Amount_Sum									, @CurrencyID		, -1),
			D.TaxAmount_Sum								= DBO.Currency_GetRoundedValue(D.TaxAmount_Sum								, @CurrencyID		, -1),
			D.NetTotalAfterTax_Sum						= DBO.Currency_GetRoundedValue(D.NetTotalAfterTax_Sum						, @CurrencyID		, -1),
			D.CompanyAmount_Sum							= DBO.Currency_GetRoundedValue(D.CompanyAmount_Sum							, @CurrencyID		, -1),
			D.CompanyTaxAmount_Sum						= DBO.Currency_GetRoundedValue(D.CompanyTaxAmount_Sum						, @CurrencyID		, -1),
			D.CompanyNetTotalAfterTax_Sum				= DBO.Currency_GetRoundedValue(D.CompanyNetTotalAfterTax_Sum				, @CurrencyID		, -1),
			D.EmployeeAmount_Sum						= DBO.Currency_GetRoundedValue(D.EmployeeAmount_Sum							, @CurrencyID		, -1),
			D.EmployeeTaxAmount_Sum						= DBO.Currency_GetRoundedValue(D.EmployeeTaxAmount_Sum						, @CurrencyID		, -1),
			D.EmployeeNetTotalAfterTax_Sum				= DBO.Currency_GetRoundedValue(D.EmployeeNetTotalAfterTax_Sum				, @CurrencyID		, -1),
			D.MainCurrencyAmount_Sum					= DBO.Currency_GetRoundedValue(D.MainCurrencyAmount_Sum						, @MainCurrencyID	, -1),
			D.MainCurrencyTaxAmount_Sum					= DBO.Currency_GetRoundedValue(D.MainCurrencyTaxAmount_Sum					, @MainCurrencyID	, -1),
			D.MainCurrencyNetTotalAfterTax_Sum			= DBO.Currency_GetRoundedValue(D.MainCurrencyNetTotalAfterTax_Sum			, @MainCurrencyID	, -1),
			D.MainCurrencyCompanyAmount_Sum				= DBO.Currency_GetRoundedValue(D.MainCurrencyCompanyAmount_Sum				, @MainCurrencyID	, -1),
			D.MainCurrencyEmployeeAmount_Sum			= DBO.Currency_GetRoundedValue(D.MainCurrencyEmployeeAmount_Sum				, @MainCurrencyID	, -1),
			D.MainCurrencyCompanyNetTotalAfterTax_Sum	= DBO.Currency_GetRoundedValue(D.MainCurrencyCompanyNetTotalAfterTax_Sum	, @MainCurrencyID	, -1),
			D.MainCurrencyEmployeeNetTotalAfterTax_Sum	= DBO.Currency_GetRoundedValue(D.MainCurrencyEmployeeNetTotalAfterTax_Sum	, @MainCurrencyID	, -1)
		FROM #AdminSimInvoiceTransDetails D
	WHERE D.SimInvoicesID = @ID

	UPDATE T
		SET	T.Amount								= ISNULL(D.Amount_Sum								, 0 )	,
			T.TaxAmount								= ISNULL(D.TaxAmount_Sum							, 0 )	,
			T.NetTotalAfterTax						= ISNULL(D.NetTotalAfterTax_Sum						, 0 )	,
			T.MainCurrencyAmount					= ISNULL(D.MainCurrencyAmount_Sum					, 0 )	,
			T.MainCurrencyTaxAmount					= ISNULL(D.MainCurrencyTaxAmount_Sum				, 0 )	,
			T.MainCurrencyNetTotalAfterTax			= ISNULL(D.MainCurrencyNetTotalAfterTax_Sum			, 0 )	,
			T.CompanyAmount							= ISNULL(D.CompanyAmount_Sum						, 0 )	,
			T.CompanyTaxAmount						= ISNULL(D.CompanyTaxAmount_Sum						, 0 )	,
			T.CompanyNetTotalAfterTax				= ISNULL(D.CompanyNetTotalAfterTax_Sum				, 0 )	,
			T.EmployeeAmount						= ISNULL(D.EmployeeAmount_Sum						, 0 )	,
			T.EmployeeTaxAmount						= ISNULL(D.EmployeeTaxAmount_Sum					, 0 )	,
			T.EmployeeNetTotalAfterTax				= ISNULL(D.EmployeeNetTotalAfterTax_Sum				, 0 )	,
			T.MainCurrencyCompanyAmount				= ISNULL(D.MainCurrencyCompanyAmount_Sum			, 0 )	,
			T.MainCurrencyEmployeeAmount			= ISNULL(D.MainCurrencyEmployeeAmount_Sum			, 0 )	,
			T.MainCurrencyCompanyNetTotalAfterTax	= ISNULL(D.MainCurrencyCompanyNetTotalAfterTax_Sum	, 0 )	,
			T.MainCurrencyEmployeeNetTotalAfterTax	= ISNULL(D.MainCurrencyEmployeeNetTotalAfterTax_Sum	, 0 )
		FROM AdminSimInvoiceTrans T
				INNER JOIN #AdminSimInvoiceTransDetails D ON D.SimInvoicesTransID = T.ID
	WHERE T.InvoiceID = @ID

	DROP TABLE #AdminSimInvoiceTransDetails

	SELECT	@NetTotal					= SUM(ISNULL(Amount						, 0))	,
			@TotalTax					= SUM(ISNULL(TaxAmount					, 0))	,
			@NetTotalAfterTax			= SUM(ISNULL(NetTotalAfterTax			, 0))	,
			@CompanyNetTotal			= SUM(ISNULL(CompanyAmount				, 0))	,
			@CompanyTotalTax			= SUM(ISNULL(CompanyTaxAmount			, 0))	,
			@CompanyNetTotalAfterTax	= SUM(ISNULL(CompanyNetTotalAfterTax	, 0))	,
			@EmployeeNetTotal			= SUM(ISNULL(EmployeeAmount				, 0))	,
			@EmployeeTotalTax			= SUM(ISNULL(EmployeeTaxAmount			, 0))	,
			@EmployeeNetTotalAfterTax	= SUM(ISNULL(EmployeeNetTotalAfterTax	, 0))
		FROM AdminSimInvoiceTrans
	WHERE InvoiceID = @ID

	SET @NetTotal					= DBO.Currency_GetRoundedValue(@NetTotal					, @CurrencyID, -1)
	SET @TotalTax					= DBO.Currency_GetRoundedValue(@TotalTax					, @CurrencyID, -1)
	SET @NetTotalAfterTax			= DBO.Currency_GetRoundedValue(@NetTotalAfterTax			, @CurrencyID, -1)
	SET @CompanyNetTotal			= DBO.Currency_GetRoundedValue(@CompanyNetTotal				, @CurrencyID, -1)
	SET @CompanyTotalTax			= DBO.Currency_GetRoundedValue(@CompanyTotalTax				, @CurrencyID, -1)
	SET @CompanyNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@CompanyNetTotalAfterTax		, @CurrencyID, -1)
	SET @EmployeeNetTotal			= DBO.Currency_GetRoundedValue(@EmployeeNetTotal			, @CurrencyID, -1)
	SET @EmployeeTotalTax			= DBO.Currency_GetRoundedValue(@EmployeeTotalTax			, @CurrencyID, -1)
	SET @EmployeeNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@EmployeeNetTotalAfterTax	, @CurrencyID, -1)

	SET @MainCurrencyNetTotal					= @NetTotal					* @ExchangeRate
	SET @MainCurrencyTotalTax					= @TotalTax					* @ExchangeRate
	SET @MainCurrencyNetTotalAfterTax			= @NetTotalAfterTax			* @ExchangeRate
	SET @MainCurrencyCompanyNetTotal			= @CompanyNetTotal			* @ExchangeRate
	SET @MainCurrencyCompanyTotalTax			= @CompanyTotalTax			* @ExchangeRate
	SET @MainCurrencyEmployeeNetTotalAfterTax	= @EmployeeNetTotalAfterTax	* @ExchangeRate
	SET @MainCurrencyEmployeeNetTotal			= @EmployeeNetTotal			* @ExchangeRate
	SET @MainCurrencyEmployeeTotalTax			= @EmployeeTotalTax			* @ExchangeRate

	SET @MainCurrencyNetTotal					= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotal					, @MainCurrencyID, -1)
	SET @MainCurrencyTotalTax					= DBO.Currency_GetRoundedValue(@MainCurrencyTotalTax					, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterTax			= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax			, @MainCurrencyID, -1)
	SET @MainCurrencyCompanyNetTotal			= DBO.Currency_GetRoundedValue(@MainCurrencyCompanyNetTotal				, @MainCurrencyID, -1)
	SET @MainCurrencyCompanyTotalTax			= DBO.Currency_GetRoundedValue(@MainCurrencyCompanyTotalTax				, @MainCurrencyID, -1)
	SET @MainCurrencyCompanyNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@MainCurrencyCompanyNetTotalAfterTax		, @MainCurrencyID, -1)
	SET @MainCurrencyEmployeeNetTotal			= DBO.Currency_GetRoundedValue(@MainCurrencyEmployeeNetTotal			, @MainCurrencyID, -1)
	SET @MainCurrencyEmployeeTotalTax			= DBO.Currency_GetRoundedValue(@MainCurrencyEmployeeTotalTax			, @MainCurrencyID, -1)
	SET @MainCurrencyEmployeeNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@MainCurrencyEmployeeNetTotalAfterTax	, @MainCurrencyID, -1)

	--Update Total
	UPDATE AdminSimInvoices
		SET NetTotal								= @NetTotal								,
			TotalTax								= @TotalTax								,
			NetTotalAfterTax						= @NetTotalAfterTax						,
			CompanyNetTotal							= @CompanyNetTotal						,
			CompanyTotalTax							= @CompanyTotalTax						,
			CompanyNetTotalAfterTax					= @CompanyNetTotalAfterTax				,
			EmployeeNetTotal						= @EmployeeNetTotal						,
			EmployeeTotalTax						= @EmployeeTotalTax						,
			EmployeeNetTotalAfterTax				= @EmployeeNetTotalAfterTax				,
			MainCurrencyNetTotal					= @MainCurrencyNetTotal					,
			MainCurrencyTotalTax					= @MainCurrencyTotalTax					,
			MainCurrencyNetTotalAfterTax			= @MainCurrencyNetTotalAfterTax			,
			MainCurrencyCompanyNetTotal				= @MainCurrencyCompanyNetTotal			,
			MainCurrencyCompanyTotalTax				= @MainCurrencyCompanyTotalTax			,
			MainCurrencyCompanyNetTotalAfterTax		= @MainCurrencyCompanyNetTotalAfterTax	,
			MainCurrencyEmployeeNetTotal			= @MainCurrencyEmployeeNetTotal			,
			MainCurrencyEmployeeTotalTax			= @MainCurrencyEmployeeTotalTax			,
			MainCurrencyEmployeeNetTotalAfterTax	= @MainCurrencyEmployeeNetTotalAfterTax
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE AdminSimInvoices_CreateVoucher
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_CreateVoucher]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code									VARCHAR(50)				DECLARE @VendID									INT
	DECLARE	@InvoiceStatusID						VARCHAR(50)

	DECLARE	@VendPostingProfileID					INT						DECLARE	@PaymentTermID							INT

	DECLARE @NetTotal								DECIMAL(18,6)			DECLARE @NetTotalAfterTax						DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)			DECLARE @EmployeeNetTotalAfterTax				DECIMAL(18,6)

	DECLARE	@SimCardID								INT						DECLARE	@EmpID									INT
	DECLARE	@DescriptionEn							VARCHAR(50)				DECLARE	@DescriptionAr							VARCHAR(50)
	DECLARE	@DescriptionEn_Trans					VARCHAR(50)				DECLARE	@DescriptionAr_Trans					VARCHAR(50)

	DECLARE	@LedgerAccountID						VARCHAR(50)
	DECLARE @JournalNameID							INT						DECLARE @VoucherID								VARCHAR(50)
	DECLARE	@MainCurrencyID							VARCHAR(4)				DECLARE @VoucherDate							DATE
	DECLARE @ID_Journal								INT

	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate							DATE
	DECLARE @Note									VARCHAR(500)			DECLARE @ID_Journal_Trans						INT
	DECLARE @ReferenceTableName						VARCHAR(100)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE @DeductionTypeID						INT						DECLARE	@EmpCompanyID							INT

	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE @ExchangeRate							DECIMAL(18,6)

	DECLARE	@InvoiceTransID							INT						DECLARE @InvoiceNo								VARCHAR(50)
	DECLARE @CompanyAmount_T						DECIMAL(18,6)			DECLARE @MainCurrencyCompanyAmount_T			DECIMAL(18,6)

	DECLARE	@TransDetailID							INT						DECLARE @InvoiceDate							DATE
	DECLARE @NetTotalAfterTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax_T			DECIMAL(18,6)

	DECLARE @EmpTransID								INT

	DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@Code				= Code				, @InvoiceStatusID				= InvoiceStatusID				,
			@VoucherID			= LedgerVoucherID	, @VoucherDate					= InvoiceDate					,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr				= DescriptionAr					, 
			@CurrencyID			= CurrencyID		, @ExchangeRate					= ExchangeRate					,
			@NetTotal			= NetTotal			,
			@NetTotalAfterTax	= NetTotalAfterTax	, @MainCurrencyNetTotalAfterTax	= MainCurrencyNetTotalAfterTax
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Requested' 
	BEGIN
		
		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		BEGIN
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SELECT  @LedgerAccountID	= LedgerAccountID	,
					@DeductionTypeID	= DeductionTypeID	,
					@JournalNameID		= JournalNameID
				FROM AdminParameter
			WHERE ID = 1

			SET @MainCurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@ReferenceTableName			= 'AdminSimInvoices'
			SET	@ReferenceTableRecordID		= @ID
			SET @ReferenceDocument			= NULL
			SET @ReferenceDate				= NULL
			SET @CreatedDate				= GETDATE()
			SET @CreatedUser				= @UserID
			SET	@Note						= ''

			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Main currency is not defined ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير معرفة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ID_Journal IS NULL
			BEGIN
				
				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal name is not defined'
			
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم دفتر القيد غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID = @Code

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID				, @VoucherDate				,
														@ID_Journal			OUTPUT	, @VoucherID		 OUTPUT	, 
														@DescriptionEn				, @DescriptionAr			,						 
														@MainCurrencyID				, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName			, @ReferenceTableRecordID	,
														@CreatedUser				, @CreatedDate				, 
														@CompanyID					, @UserID					,
														@LanguageID					, @Note						, @ErrorMessage OUTPUT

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
					SET VoucherDate		= @VoucherDate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		DECLARE AdminSimInvoiceTrans CURSOR FOR
			SELECT	SIT.ID								, SIT.VendID										,
					SIT.PaymentTermID					, SIT.VendPostingProfileID							,
					ISNULL(SIT.CompanyAmount	, 0)	, ISNULL(SIT.MainCurrencyCompanyAmount		, 0)	,
					ISNULL(SIT.NetTotalAfterTax	, 0)	, ISNULL(SIT.MainCurrencyNetTotalAfterTax	, 0)	,
					ISNULL(SIT.InvoiceNo, '')
				FROM AdminSimInvoiceTrans SIT
					WHERE SIT.InvoiceID = @ID

		OPEN AdminSimInvoiceTrans

		FETCH NEXT FROM AdminSimInvoiceTrans INTO	@InvoiceTransID		, @VendID							,
													@PaymentTermID		, @VendPostingProfileID				,
													@CompanyAmount_T	, @MainCurrencyCompanyAmount_T		,
													@NetTotalAfterTax_T	, @MainCurrencyNetTotalAfterTax_T	,
													@InvoiceNo
			
		WHILE @@FETCH_STATUS = 0
		BEGIN

			DECLARE AdminSimInvoiceTransDetails CURSOR FOR
				SELECT	SITD.ID		, SIT.InvoiceDate	,
						SITD.EmpID	, ET.EmpCompanyID	, ISNULL(SITD.EmployeeNetTotalAfterTax, 0)
					FROM AdminSimInvoiceTrans SIT
						INNER JOIN	AdminSimInvoiceTransDetails SITD	ON SIT.ID	= SITD.InvoiceTransID
						INNER JOIN	AdminSimCards				SC		ON SC.ID	= SITD.SimCardID
						LEFT JOIN	HrEmpTable					ET		ON ET.ID	= SITD.EmpID
							WHERE SITD.InvoiceTransID = @InvoiceTransID
						ORDER BY SimCardID , SIT.InvoiceDate
			OPEN AdminSimInvoiceTransDetails

			FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@TransDetailID	, @InvoiceDate	,
																@EmpID			, @EmpCompanyID	, @EmployeeNetTotalAfterTax
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableName		= 'AdminSimInvoiceTransDetails'
				SET	@ReferenceTableRecordID = @TransDetailID

				IF @EmployeeNetTotalAfterTax > 0
				BEGIN

					IF @DeductionTypeID IS NULL
					BEGIN

						SET @ErrorMessage = 'Deduction type should be defined in Parameters' 
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع يجب ان يكون معرف في اعدادات النظام, شاشة المتغيرات'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @EmpTransID = NULL

					EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'							, 
																		@EmpID						, @InvoiceDate						,
																		@DescriptionEn				, @DescriptionAr					,
																		NULL						, @DeductionTypeID					, 
																		'Manual'					, @EmployeeNetTotalAfterTax			, 
																		@InvoiceDate				, 1									,
																		0							, 
																		@EmployeeNetTotalAfterTax	, 0									,
																		@EmployeeNetTotalAfterTax	,
																		NULL						, NULL								, 
																		NULL						, @VoucherID						,
																		NULL						, NULL								,
																		NULL						, NULL								,
																		NULL						, NULL								,
																		NULL						, NULL								,
																		@CurrencyID					,
																		@ReferenceTableName			, @ReferenceTableRecordID			,
																		''							,
																		@EmpCompanyID				, @UserID							, 
																		@LanguageID					, @ErrorMessage				OUTPUT

				END

				FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@TransDetailID	, @InvoiceDate		,
																	@EmpID			, @EmpCompanyID	, @EmployeeNetTotalAfterTax

			END
			CLOSE AdminSimInvoiceTransDetails
			DEALLOCATE AdminSimInvoiceTransDetails
			
			SET @ReferenceTableName		= 'AdminSimInvoiceTrans'
			SET	@ReferenceTableRecordID = @InvoiceTransID

			IF @CompanyAmount_T > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @LedgerAccountID						,
																	@CompanyAmount_T				, 0										,
																	@MainCurrencyCompanyAmount_T	, 0										,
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
																	''								,
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID						, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT
			END

			IF @PaymentTermID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Vendor Payment Term is not defined'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'شرط دفع للمورد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @VendPostingProfileID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Vendor Posting Profile is not defined'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل المورد غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @DescriptionEn_Trans = @DescriptionEn + ' - ' + ISNULL(@InvoiceNo, '')
			SET @DescriptionAr_Trans = @DescriptionAr + ' - ' + ISNULL(@InvoiceNo, '')

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Vendor'						, @VendID								,
																0								, @NetTotalAfterTax_T					,
																0								, @MainCurrencyNetTotalAfterTax_T		,
																@CurrencyID						, @ExchangeRate							,
																@VendPostingProfileID			, @PaymentTermID						,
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

			EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal							,				
																0								, @NetTotalAfterTax_T					,
																0								, @MainCurrencyNetTotalAfterTax_T		,
																NULL							, @ExchangeRate							,
																@ID_Journal_Trans				, 										
																@ReferenceTableName				, @ReferenceTableRecordID				,
																'Journal Trans'					, @ReferenceTableRecordID				,
																NULL							,
																0								, ''									,
																0								, NULL									,
																NULL							,
																0								, @CompanyID							,
																@UserID							, @LanguageID

			FETCH NEXT FROM AdminSimInvoiceTrans INTO	@InvoiceTransID		, @VendID							,
														@PaymentTermID		, @VendPostingProfileID				,
														@CompanyAmount_T	, @MainCurrencyCompanyAmount_T		,
														@NetTotalAfterTax_T	, @MainCurrencyNetTotalAfterTax_T	,
														@InvoiceNo

		END
		CLOSE AdminSimInvoiceTrans
		DEALLOCATE AdminSimInvoiceTrans

		--- ## ### Posted #### ####
		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'AdminSimInvoices'	, @ID		,  @ID_Journal	, 
														@VoucherID			, 'Created'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		END

		UPDATE AdminSimInvoices 
			SET LedgerVoucherID	= @VoucherID
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimInvoices_Fetch
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@InvoiceCode				VARCHAR(50)				DECLARE	@InvoiceStatusID			VARCHAR(50)
	DECLARE	@InvoiceDate				DATE
	DECLARE @Vendors					VARCHAR(250)

	DECLARE @VendID						INT						DECLARE @SimCards					VARCHAR(250)
	DECLARE	@SimAccounts				VARCHAR(250)			DECLARE @SimPackages				VARCHAR(250)

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @MainCurrencyID				VARCHAR(4)
	DECLARE @ExchangeRate				INT

	DECLARE @SimCardID					INT

	DECLARE @TransID					INT

	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@InvoiceCode			= Code					, @InvoiceStatusID		= InvoiceStatusID			,
			@InvoiceDate			= InvoiceDate			,
			@Vendors				= Vendors				, @SimCards				= SimCards					, 
			@SimAccounts			= SimAccounts			, @SimPackages			= SimPackages				,
			@CurrencyID				= CurrencyID
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Created'
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		DELETE AdminSimInvoiceTransDetails
			WHERE InvoiceID = @ID

		DELETE AdminSimInvoiceTrans
			WHERE InvoiceID = @ID

		--### @Vendors
		SELECT @ID AS InvoiceID , ID AS VendID , DescriptionEn , DescriptionAr INTO #Vendors
			FROM VendTable
		WHERE ISNULL(@Vendors , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@Vendors , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@Vendors , '') = ''
			SET @Vendors = NULL

		--### @SimCards
		SELECT @ID AS InvoiceID , ID AS SimCardID , Code DescriptionEn , Code DescriptionAr INTO #SimCards
			FROM AdminSimCards
		WHERE ISNULL(@SimCards , '')												<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@SimCards , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@SimCards , '') = ''
			SET @SimCards = NULL

		--### @SimAccountNumbers
		SELECT @ID AS InvoiceID , ID AS SimAccountID , DescriptionEn , DescriptionAr INTO #SimAccounts
			FROM AdminSimAccounts
		WHERE ISNULL(@SimAccounts , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@SimAccounts , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@SimAccounts , '') = ''
			SET @SimAccounts = NULL

		--### @SimPackages
		SELECT @ID AS InvoiceID , ID AS SimPackageID , DescriptionEn , DescriptionAr INTO #SimPackages
			FROM AdminSimPackages
		WHERE ISNULL(@SimPackages , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@SimPackages , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@SimPackages , '') = ''
			SET @SimPackages = NULL

		SELECT	@ID															InvoiceID							,
				SC.VendID													VendID								,
				SC.ID														SimCardID							,
				SA.ID														SimAccountID						,
				SA.Code														SimAccountCode						,
				SC.Code														SimCardCode							,
				SC.SN														SimCardSN							,
				SimCardStatusID												SimCardStatusID						,
				SimCardInstallStatusID										SimCardInstallStatusID				,
				SimPackageID												SimPackageID						,
				CONVERT(DATE, ActivationDate	)							ActivationDate						,
				CONVERT(DATE, TempDisconnectDate)							TempDisconnectDate					,
				CONVERT(DATE, TerminationDate	)							TerminationDate						,
				CONVERT(DATE, SC.LastInvoiceDate	)						LastInvoiceDate						,
				@InvoiceDate												InvoiceDate							,
				'Account No : ' + ISNULL(SA.DescriptionEn, '')				DescriptionEn						,
				'حساب رقم : '	+ ISNULL(SA.DescriptionAr, '')				DescriptionAr						,
				EmpID														EmpID								,
				OrgID														OrgID								,
				CONVERT(DECIMAL(18,6)	, NULL)								MaxCompanyAmount					,
				CONVERT(VARCHAR(4)		, NULL)								SimPriceCurrencyID					,
				CONVERT(DECIMAL(18,6)	, NULL)								MainCurrencyMaxCompanyAmount
			INTO #AdminSimCards
			FROM AdminSimCards SC
					INNER JOIN AdminSimAccounts SA ON SA.ID = SC.SimAccountID
		WHERE (@Vendors														IS NULL 
				OR SC.VendID												IN (SELECT #Vendors.VendID			FROM #Vendors		WHERE #Vendors.InvoiceID = @ID))
		  AND (@SimCards													IS NULL 
				OR SC.ID													IN (SELECT #SimCards.SimCardID		FROM #SimCards		WHERE #SimCards.InvoiceID = @ID))
		  AND (@SimAccounts													IS NULL 
				OR SC.SimAccountID											IN (SELECT #SimAccounts.SimAccountID FROM #SimAccounts	WHERE #SimAccounts.InvoiceID = @ID))
		  AND (@SimPackages													IS NULL 
				OR SC.SimPackageID											IN (SELECT #SimPackages.SimPackageID FROM #SimPackages	WHERE #SimPackages.InvoiceID = @ID))
		  AND ((SC.SimCardStatusID												= 'Activated'
				--AND SC.SimInstallStatusID									IS NOT NULL
				AND CONVERT(DATE, ISNULL(SC.LastInvoiceDate, ActivationDate))	<= CONVERT(DATE , @InvoiceDate))
			OR (SC.SimCardStatusID												= 'TempDisconnect'
				AND CONVERT(DATE , SC.TempDisconnectDate)					> CONVERT(DATE , ISNULL(SC.LastInvoiceDate, SC.ActivationDate))
				AND CONVERT(DATE , SC.TempDisconnectDate)					<= CONVERT(DATE , @InvoiceDate))
			OR (SC.SimCardStatusID												= 'Terminated'
				AND CONVERT(DATE , SC.TerminationDate)						> CONVERT(DATE , ISNULL(SC.LastInvoiceDate, SC.ActivationDate))
				AND CONVERT(DATE , SC.TerminationDate)						<= CONVERT(DATE , @InvoiceDate)))

		SELECT *
			INTO #AdminSimInvoiceTrans
			FROM AdminSimInvoiceTransDetails
		WHERE 1 = 2

		DELETE FROM #AdminSimInvoiceTrans

		INSERT INTO #AdminSimInvoiceTrans
			(	CompanyID		, InvoiceID			, VendID					,
				SimCardID		, SimCardCode		, SimAccountID				, SimAccountCode	,
				SimCardSN		, SimCardStatusID	, SimCardInstallStatusID	, SimPackageID		,
				DescriptionEn	, DescriptionAr		, EmpID						, OrgID
			)
		SELECT	@CompanyID		, @ID				, VendID					,
				SimCardID		, SimCardCode		, SimAccountID				, SimAccountCode	,
				SimCardSN		, SimCardStatusID	, SimCardInstallStatusID	, SimPackageID		,
				DescriptionEn	, DescriptionAr		, EmpID						, OrgID
			FROM #AdminSimCards
		WHERE InvoiceID = @ID

		--DECLARE AdminSimCards CURSOR FOR
		--	SELECT DISTINCT SimCardID , CONVERT(DATE, SC.FromDate) , CONVERT(DATE, SC.ToDate)
		--		FROM #AdminSimCards SC
		--			WHERE InvoiceID = @ID

		--OPEN AdminSimCards

		--FETCH NEXT FROM AdminSimCards INTO @SimCardID , @FromDate_T , @ToDate_T
		
		--WHILE @@FETCH_STATUS = 0
		--BEGIN

		--	SET @FromDate_C = @FromDate_T
			
		--	WHILE @FromDate_C <= @ToDate_T
		--	BEGIN

		--		SET @ToDate_C = EOMONTH(@FromDate_C)

		--		IF @ToDate_C > @ToDate_T
		--			SET @ToDate_C = @ToDate_T

		--		INSERT INTO #AdminSimInvoiceTrans
		--			(	CompanyID		, InvoiceID			, VendID		,
		--				SimCardID		, SimCardCode		, SimAccountID	,
		--				SimCardSN		, SimCardStatusID	, SimPackageID	,
		--				DescriptionEn	, DescriptionAr		, EmpID			, OrgID
		--			)
		--		SELECT	@CompanyID		, @ID				, VendID		,
		--				SimCardID		, SimCardCode		, SimAccountID	,
		--				SimCardSN		, SimCardStatusID	, SimPackageID	,
		--				DescriptionEn	, DescriptionAr		, EmpID			, OrgID
		--			FROM #AdminSimCards
		--		WHERE InvoiceID = @ID
		--		  AND SimCardID	= @SimCardID

		--		SET @FromDate_C = DATEADD(DAY , 1 , @ToDate_C)

		--	END

		--	FETCH NEXT FROM AdminSimCards INTO	@SimCardID , @FromDate_T , @ToDate_T

		--END

		--CLOSE AdminSimCards
		--DEALLOCATE AdminSimCards

		UPDATE ASIT
			SET ASIT.MaxCompanyAmount				= ISNULL(ASCP.MaxCompanyAmount, 0)				,
				ASIT.MainCurrencyMaxCompanyAmount	= ISNULL(ASCP.MainCurrencyMaxCompanyAmount, 0)	,
				ASIT.CurrencyID				= ASCP.CurrencyID
			FROM AdminSimCardPrices ASCP
				INNER JOIN #AdminSimInvoiceTrans ASIT	ON	ASCP.SimCardID = ASIT.SimCardID
														AND	@InvoiceDate
																BETWEEN CONVERT(DATE, ASCP.FromDate)
																	AND CONVERT(DATE, ASCP.ToDate)
		WHERE ASIT.InvoiceID = @ID

		UPDATE ASIT
			SET MaxCompanyAmount				= ISNULL(MaxCompanyAmount, 0)				,
				MainCurrencyMaxCompanyAmount	= ISNULL(MainCurrencyMaxCompanyAmount, 0)
			FROM #AdminSimInvoiceTrans ASIT
		WHERE ASIT.InvoiceID = @ID

		INSERT INTO AdminSimInvoiceTrans
			(	CompanyID					, InvoiceID								,
				VendID						, SimAccountID							,
				LastInvoiceDate				, InvoiceDate							,
				DescriptionEn				, DescriptionAr							, 
				Amount						, TaxAmount								, NetTotalAfterTax							,
				CompanyAmount				, CompanyTaxAmount						, CompanyNetTotalAfterTax					,
                EmployeeAmount				, EmployeeTaxAmount						, EmployeeNetTotalAfterTax					,
				CurrencyID					, MainCurrencyID						, ExchangeRate								,
				MainCurrencyAmount			, MainCurrencyNetTotalAfterTax			, MainCurrencyCompanyAmount					,
				MainCurrencyEmployeeAmount	, MainCurrencyCompanyNetTotalAfterTax	, MainCurrencyEmployeeNetTotalAfterTax		,
				Note						)
		SELECT	@CompanyID					, @ID									, 
				ASIT.VendID					, ASIT.SimAccountID						,
				NULL						, NULL									,
				ASIT.DescriptionEn			, ASIT.DescriptionAr					, 
				0							, 0										, 0											,
				0							, 0										, 0											,
                0							, 0										, 0											,
				@CurrencyID					, @MainCurrencyID						, 1											,
				0							, 0										, 0											,
				0							, 0										, 0											,
				''
			FROM #AdminSimInvoiceTrans ASIT
		WHERE InvoiceID = @ID
		GROUP BY ASIT.VendID , ASIT.SimAccountID , ASIT.DescriptionEn , ASIT.DescriptionAr
		ORDER BY SimAccountID
		
		INSERT INTO AdminSimInvoiceTransDetails
			(	CompanyID						, InvoiceID										, 
				VendID							, SimAccountID									, SimAccountCode							,
				SimCardID						, SimCardCode									, SimCardSN									,
				SimCardStatusID					, SimCardInstallStatusID						, SimPackageID								,
				DescriptionEn					, DescriptionAr									, LastInvoiceDate							,
				EmpID							, OrgID											, ProjectID									,
				MaxCompanyAmount				, MainCurrencyMaxCompanyAmount					,
				Amount							, InclusiveTax									, ManualTaxCalculation						,
				TaxAmount						, NetTotalAfterTax								, 
				CompanyAmount					, CompanyTaxAmount								, CompanyNetTotalAfterTax					,
                EmployeeAmount					, EmployeeTaxAmount								, EmployeeNetTotalAfterTax					,
				CurrencyID						, MainCurrencyID								, ExchangeRate								,
				MainCurrencyAmount				, MainCurrencyNetTotalAfterTax					, MainCurrencyCompanyAmount					,
				MainCurrencyEmployeeAmount		, MainCurrencyCompanyNetTotalAfterTax			, MainCurrencyEmployeeNetTotalAfterTax		,
				IgnoreMaximumCompanyAmount		, EmpTransID									, Note										,
				InvoiceTransID
			)
		SELECT	@CompanyID						, @ID											, 
				SIT.VendID						, SC.SimAccountID								, SC.SimAccountCode							,
				SC.SimCardID					, SC.SimCardCode								, SC.SimCardSN								,
				SC.SimCardStatusID				, SC.SimCardInstallStatusID						, SC.SimPackageID							, 
				SC.DescriptionEn				, SC.DescriptionAr								, SC.LastInvoiceDate						,
				SC.EmpID						, SC.OrgID										, NULL										,
				ISNULL(ASIT.MaxCompanyAmount, 0), ISNULL(ASIT.MainCurrencyMaxCompanyAmount, 0)	, 
				0								, 0												, 0											, 
				0								, 0												, 
				0								, 0												, 0											, 
                0								, 0												, 0											, 
				@CurrencyID						, @MainCurrencyID								, 0											, 
				0								, 0												, 0											,
				0								, 0												, 0											, 
				0								, NULL											, NULL										,
				SIT.ID
			FROM AdminSimInvoiceTrans SIT
				INNER JOIN #AdminSimInvoiceTrans	ASIT	ON	ASIT.SimAccountID	= SIT.SimAccountID
				INNER JOIN #AdminSimCards			SC		ON	SC.SimCardID		= ASIT.SimCardID
		WHERE SIT.InvoiceID = @ID
		ORDER BY SimAccountID , SimCardID

		UPDATE SIT
			SET SIT.PaymentTermID			= VT.PaymentTermID			,
				SIT.VendPostingProfileID	= VT.VendPostingProfileID	,
				SIT.TaxGroupID				= VT.TaxGroupID				,
				SIT.TaxExemptionNumber		= VT.TaxExemptionNumber
			FROM AdminSimInvoiceTrans SIT
					INNER JOIN VendTable VT ON VT.ID = SIT.VendID
		WHERE SIT.InvoiceID	= @ID

		UPDATE SIT
			SET SIT.LastInvoiceDate	= SA.LastInvoiceDate	,
				SIT.InvoiceDate		= @InvoiceDate
			FROM AdminSimInvoiceTrans SIT
					INNER JOIN AdminSimAccounts SA ON SA.ID = SIT.SimAccountID
		WHERE SIT.InvoiceID	= @ID

		UPDATE AdminSimInvoices
			SET InvoiceStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimInvoices_FinalApprove
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code									VARCHAR(50)				DECLARE @VendID									INT
	DECLARE	@InvoiceStatusID						VARCHAR(50)				DECLARE @InvoiceDate							DATE

	DECLARE	@VendPostingProfileID					INT						DECLARE	@PaymentTermID							INT

	DECLARE @NetTotal								DECIMAL(18,6)			DECLARE @NetTotalAfterTax						DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)			DECLARE @EmployeeNetTotalAfterTax				DECIMAL(18,6)

	DECLARE	@SimCardID								INT						DECLARE	@EmpID									INT
	DECLARE	@DescriptionEn							VARCHAR(50)				DECLARE	@DescriptionAr							VARCHAR(50)
	DECLARE	@DescriptionEn_Trans					VARCHAR(50)				DECLARE	@DescriptionAr_Trans					VARCHAR(50)

	DECLARE	@LedgerAccountID						VARCHAR(50)
	DECLARE @JournalNameID							INT						DECLARE @VoucherID								VARCHAR(50)
	DECLARE	@MainCurrencyID							VARCHAR(4)				DECLARE @VoucherDate							DATE
	DECLARE @ID_Journal								INT

	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate							DATE
	DECLARE @Note									VARCHAR(500)			DECLARE @ID_Journal_Trans						INT
	DECLARE @ReferenceTableName						VARCHAR(100)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE @DeductionTypeID						INT						DECLARE	@EmpCompanyID							INT

	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE @ExchangeRate							DECIMAL(18,6)

	DECLARE	@InvoiceTransID							INT						DECLARE @InvoiceNo								VARCHAR(50)
	DECLARE @CompanyAmount_T						DECIMAL(18,6)			DECLARE @MainCurrencyCompanyAmount_T			DECIMAL(18,6)

	DECLARE	@TransID								INT
	DECLARE @NetTotalAfterTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax_T			DECIMAL(18,6)

	DECLARE @EmpTransID								INT

	DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@Code							= Code								, @InvoiceStatusID						= InvoiceStatusID				,
			@VoucherID						= LedgerVoucherID					, @VoucherDate							= InvoiceDate					,
			@DescriptionEn					= DescriptionEn						, @DescriptionAr						= DescriptionAr					, 
			@CurrencyID						= CurrencyID						, @ExchangeRate							= ExchangeRate					,
			@NetTotal						= NetTotal							,
			@NetTotalAfterTax				= NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax			= MainCurrencyNetTotalAfterTax
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Requested' 
	BEGIN
		
		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		BEGIN
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SELECT  @LedgerAccountID	= LedgerAccountID	,
					@DeductionTypeID	= DeductionTypeID	,
					@JournalNameID		= JournalNameID
				FROM AdminParameter
			WHERE ID = 1

			SET @MainCurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@ReferenceTableName			= 'AdminSimInvoices'
			SET	@ReferenceTableRecordID		= @ID
			SET @ReferenceDocument			= NULL
			SET @ReferenceDate				= NULL
			SET @CreatedDate				= GETDATE()
			SET @CreatedUser				= @UserID
			SET	@Note						= ''

			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Main currency is not defined ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير معرفة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ID_Journal IS NULL
			BEGIN
				
				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal name is not defined'
			
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم دفتر القيد غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID = @Code

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID				, @VoucherDate				,
														@ID_Journal			OUTPUT	, @VoucherID		 OUTPUT	, 
														@DescriptionEn				, @DescriptionAr			,						 
														@MainCurrencyID				, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName			, @ReferenceTableRecordID	,
														@CreatedUser				, @CreatedDate				, 
														@CompanyID					, @UserID					,
														@LanguageID					, @Note						, @ErrorMessage OUTPUT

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
					SET VoucherDate		= @VoucherDate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		DECLARE AdminSimInvoiceTrans CURSOR FOR
			SELECT	SIT.ID								, SIT.VendID										,
					SIT.PaymentTermID					, SIT.VendPostingProfileID							,
					ISNULL(SIT.CompanyAmount	, 0)	, ISNULL(SIT.MainCurrencyCompanyAmount		, 0)	,
					ISNULL(SIT.NetTotalAfterTax	, 0)	, ISNULL(SIT.MainCurrencyNetTotalAfterTax	, 0)	,
					ISNULL(SIT.InvoiceNo, '')
				FROM AdminSimInvoiceTrans SIT
					WHERE SIT.InvoiceID = @ID

		OPEN AdminSimInvoiceTrans

		FETCH NEXT FROM AdminSimInvoiceTrans INTO	@InvoiceTransID		, @VendID							,
													@PaymentTermID		, @VendPostingProfileID				,
													@CompanyAmount_T	, @MainCurrencyCompanyAmount_T		,
													@NetTotalAfterTax_T	, @MainCurrencyNetTotalAfterTax_T	,
													@InvoiceNo
			
		WHILE @@FETCH_STATUS = 0
		BEGIN

			DECLARE AdminSimInvoiceTransDetails CURSOR FOR
				SELECT	SITD.ID		, SIT.InvoiceDate	,
						SITD.EmpID	, ET.EmpCompanyID	, ISNULL(SITD.EmployeeNetTotalAfterTax, 0)
					FROM AdminSimInvoiceTrans SIT
						INNER JOIN	AdminSimInvoiceTransDetails SITD	ON SIT.ID	= SITD.InvoiceTransID
						INNER JOIN	AdminSimCards				SC		ON SC.ID	= SITD.SimCardID
						LEFT JOIN	HrEmpTable					ET		ON ET.ID	= SITD.EmpID
							WHERE SITD.InvoiceTransID = @InvoiceTransID
						ORDER BY SimCardID , SIT.InvoiceDate

			OPEN AdminSimInvoiceTransDetails

			FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@TransID	, @InvoiceDate	,
																@EmpID		, @EmpCompanyID	, @EmployeeNetTotalAfterTax
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableName		= 'AdminSimInvoiceTransDetails'
				SET	@ReferenceTableRecordID = @TransID

				IF @EmployeeNetTotalAfterTax > 0
				BEGIN

					IF @DeductionTypeID IS NULL
					BEGIN

						SET @ErrorMessage = 'Deduction type should be defined in Parameters' 

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع يجب ان يكون معرف في اعدادات النظام, شاشة المتغيرات'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @EmpTransID = NULL

					EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'							,
																@EmpID						, @InvoiceDate						,
																@DescriptionEn				, @DescriptionAr					,
																NULL						, @DeductionTypeID					, 
																'Manual'					, @EmployeeNetTotalAfterTax			, 
																@InvoiceDate				, 1									,
																0							, 
																@EmployeeNetTotalAfterTax	, 0									,
																@EmployeeNetTotalAfterTax	,
																NULL						, NULL								,
																NULL						, @VoucherID						,
																NULL						, NULL								,
																NULL						, NULL								,
																NULL						, NULL								,
																NULL						, NULL								,
																@CurrencyID					,
																@ReferenceTableName			, @ReferenceTableRecordID			,
																''							,
																@EmpCompanyID				, @UserID							,
																@LanguageID					, @ErrorMessage				OUTPUT

					UPDATE AdminSimInvoiceTransDetails
						SET EmpTransID = @EmpTransID
					WHERE InvoiceID = @ID
					  AND ID		= @TransID

				END

				FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@TransID	, @InvoiceDate	,
																	@EmpID		, @EmpCompanyID	, @EmployeeNetTotalAfterTax

			END
			CLOSE AdminSimInvoiceTransDetails
			DEALLOCATE AdminSimInvoiceTransDetails
			
			SET @ReferenceTableName		= 'AdminSimInvoiceTrans'
			SET	@ReferenceTableRecordID = @InvoiceTransID

			IF @CompanyAmount_T > 0
			BEGIN

				--EXECUTE AccountJournalTrans_CreateAutomatic_NEW	0								, @ID_Journal							, @VoucherID	,
				--												'Ledger'						, @LedgerAccountID						,
				--												@CompanyAmount_T				, 0										,
				--												@MainCurrencyCompanyAmount_T	, 0										,
				--												@CurrencyID						, @ExchangeRate							,
				--												NULL							, NULL									, NULL			, 
				--												@DescriptionAr					, @DescriptionEn						, 
				--												NULL							, NULL									, NULL			, 
				--												NULL							, NULL									, NULL			,
				--												@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
				--												NULL							,
				--												@CompanyID						, @UserID								, @LanguageID	, 
				--												@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--												@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @LedgerAccountID						,
																	@CompanyAmount_T				, 0										,
																	@MainCurrencyCompanyAmount_T	, 0										,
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
																	''								,
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID						, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT

			END

			IF @PaymentTermID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Vendor Payment Term is not defined'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'شرط دفع للمورد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @VendPostingProfileID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Vendor Posting Profile is not defined'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل المورد غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @DescriptionEn_Trans = @DescriptionEn + ' - ' + ISNULL(@InvoiceNo, '')
			SET @DescriptionAr_Trans = @DescriptionAr + ' - ' + ISNULL(@InvoiceNo, '')

			--EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal							, @VoucherID	,
			--											'Vendor'						, @VendID								,
			--											0								, @NetTotalAfterTax_T					,
			--											0								, @MainCurrencyNetTotalAfterTax_T		,
			--											@CurrencyID						, @ExchangeRate							,
			--											@VendPostingProfileID			, @PaymentTermID						, NULL			,
			--											@DescriptionAr_Trans			, @DescriptionEn_Trans					,
			--											NULL							, NULL									, NULL			,
			--											@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
			--											NULL							, @CompanyID							,
			--											@UserID							, @LanguageID							,
			--											@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	,
			--											@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Vendor'						, @VendID								,
																0								, @NetTotalAfterTax_T					,
																0								, @MainCurrencyNetTotalAfterTax_T		,
																@CurrencyID						, @ExchangeRate							,
																@VendPostingProfileID			, @PaymentTermID						,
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

			EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal							,				
																0								, @NetTotalAfterTax_T					,
																0								, @MainCurrencyNetTotalAfterTax_T		,
																NULL							, @ExchangeRate							,
																@ID_Journal_Trans				, 										
																@ReferenceTableName				, @ReferenceTableRecordID				,
																'Journal Trans'					, @ReferenceTableRecordID				,
																NULL							,
																0								, ''									,
																0								, NULL									,
																NULL							,
																0								, @CompanyID							,
																@UserID							, @LanguageID

			FETCH NEXT FROM AdminSimInvoiceTrans INTO	@InvoiceTransID		, @VendID							,
														@PaymentTermID		, @VendPostingProfileID				,
														@CompanyAmount_T	, @MainCurrencyCompanyAmount_T		,
														@NetTotalAfterTax_T	, @MainCurrencyNetTotalAfterTax_T	,
														@InvoiceNo

		END

		CLOSE AdminSimInvoiceTrans
		DEALLOCATE AdminSimInvoiceTrans

		DECLARE AdminSimInvoiceTransDetails CURSOR FOR
			SELECT	SimCardID
				FROM AdminSimInvoiceTransDetails
					WHERE InvoiceID = @ID
						GROUP BY SimCardID
							ORDER BY SimCardID

		OPEN AdminSimInvoiceTransDetails 

		FETCH NEXT FROM AdminSimInvoiceTransDetails INTO @SimCardID
			
		WHILE @@FETCH_STATUS = 0
		BEGIN

			UPDATE AdminSimCards
				SET LastInvoiceDate = @VoucherDate
			WHERE ID = @SimCardID

			FETCH NEXT FROM AdminSimInvoiceTransDetails INTO @SimCardID
		END 
		CLOSE AdminSimInvoiceTransDetails
		DEALLOCATE AdminSimInvoiceTransDetails

		UPDATE SA
			SET SA.LastInvoiceDate	= @InvoiceDate
			FROM AdminSimInvoiceTrans SIT
					INNER JOIN AdminSimAccounts SA ON SA.ID = SIT.SimAccountID
		WHERE SIT.InvoiceID	= @ID

		--- ## ### Posted #### ####
		IF @ID_Journal IS NOT NULL
		BEGIN

			EXECUTE LedgerTaxTransactions_PostAutomatic	'AdminSimInvoices'	, @ID		,  @ID_Journal	,
														@VoucherID			, 'Posted'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID	OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

		END

		UPDATE AdminSimInvoices 
			SET InvoiceStatusID = 'Posted'		,
				LedgerVoucherID	= @VoucherID	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimInvoices_FirstApprove
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@InvoiceStatusID				VARCHAR(50)

	DECLARE	@SimCardID						INT
	DECLARE	@EmpID							INT
	DECLARE @OrgID_Emp						INT						DECLARE	@ProjectID_Emp						INT
	DECLARE @OrgID_T						INT						DECLARE	@ProjectID_T						INT

	DECLARE	@InvoiceTransDetailsID			INT

	DECLARE	@DimensionID					INT
	DECLARE	@DimensionSourceID				VARCHAR(50)				DECLARE @GroupByDimensions					VARCHAR(MAX)
	DECLARE	@ReferenceTableName_Dim			VARCHAR(250)			DECLARE @ReferenceTableRecordID_Dim			INT
	DECLARE @LinkedMenuID_Target			INT						DECLARE @LinkedMenuID_Details_Target		INT

	DECLARE	@ReferenceTableName				VARCHAR(250)			DECLARE	@ReferenceTableRecordID				INT

	DECLARE @CompanyAmount_Sum				DECIMAL(18,6)

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT @InvoiceStatusID = InvoiceStatusID
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Fetched'
	BEGIN

		DELETE AdminSimInvoiceTransDetails
			WHERE InvoiceID			= @ID
			  AND ISNULL(Amount, 0)	<= 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(1)
			FROM AdminSimInvoiceTransDetails
		WHERE InvoiceID			= @ID
		  AND ISNULL(Amount, 0)	<= 0

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are amount is zero in details'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد في التفاصيل المبلغ صفر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTrans'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTrans 
											WHERE InvoiceID = @ID)

		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails 
											WHERE InvoiceID = @ID)

		SELECT TOP(1) @LinkedMenuID_Target = ID
			FROM Sys_Menus
		WHERE MainTableName = 'AdminSimInvoiceTrans'

		SELECT TOP(1) @LinkedMenuID_Details_Target = ID
			FROM Sys_Menus
		WHERE MainTableName = 'AdminSimInvoiceTransDetails'

		DECLARE AdminSimInvoiceTransDetails CURSOR FOR
			SELECT	SIT.ID					, SIT.SimCardID			,
					SIT.EmpID				,
					ET.OrgID				, ET.ProjectID			,
					SIT.OrgID				, SIT.ProjectID			,
					SC.DimensionSourceID	, GD.ReferenceTableName
				FROM AdminSimInvoiceTransDetails SIT
						INNER JOIN	AdminSimCards	SC ON SC.ID = SIT.SimCardID
						LEFT JOIN	HrEmpTable		ET ON ET.ID = SIT.EmpID
						LEFT JOIN	HrGenDimensions	GD ON GD.ID = SC.DimensionSourceID
					WHERE SIT.InvoiceID		= @ID
					  AND SIT.CompanyAmount > 0
						ORDER BY SimCardID
		OPEN AdminSimInvoiceTransDetails 

		FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@InvoiceTransDetailsID	, @SimCardID				,
															@EmpID					,
															@OrgID_Emp				, @ProjectID_Emp			,
															@OrgID_T				, @ProjectID_T				,
															@DimensionSourceID		, @ReferenceTableName_Dim

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ReferenceTableName		= 'AdminSimInvoiceTransDetails'
			SET	@ReferenceTableRecordID = @InvoiceTransDetailsID

			SET @ReferenceTableRecordID_Dim = NULL

			IF @DimensionSourceID IS NOT NULL
			BEGIN

				IF @DimensionSourceID = 'EmpID'
				BEGIN

					IF @EmpID IS NOT NULL
					BEGIN

						SET @ReferenceTableRecordID_Dim = @EmpID

					END

					ELSE IF @OrgID_T IS NOT NULL
					BEGIN

						SET @ErrorMessage = 'The sim card is with an organizaion and the dimension source of the sim is Employee, it should be Organization'

						IF @LanguageID = 2
							SET @ErrorMessage = 'الشريحة مسلمة الى قسم ومصدر توزيع التكلفة (موظف) يجب ان يكون المصدر (قسم) وليس موظف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					ELSE IF @EmpID IS NULL AND @OrgID_T IS NULL
					BEGIN

						SET @ErrorMessage = 'The sim card with dimension source Employee, Employee should be fill'

						IF @LanguageID = 2
							SET @ErrorMessage = 'الشريحه مع مرجع الابعاد هو موظف، يجب تعبئة الموظف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END
				ELSE IF @DimensionSourceID = 'OrgID'
				BEGIN

					IF @EmpID IS NOT NULL
						SET @ReferenceTableRecordID_Dim = @OrgID_Emp -- هنا يجب التعديل على الشاشه عند الحفظ
					ELSE IF @OrgID_T IS NOT NULL
						SET @ReferenceTableRecordID_Dim = @OrgID_T
					ELSE IF @EmpID IS NULL AND @OrgID_T IS NULL
					BEGIN

						SET @ErrorMessage = 'The sim card with dimension source Organization, Organization should be fill'

						IF @LanguageID = 2
							SET @ErrorMessage = 'الشريحه مع مرجع الابعاد هو الوحدة الاداريه، يجب تعبئة الوحدة الاداريه'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END
				ELSE
				BEGIN

					SET @ErrorMessage = 'dimension source should be fill'

					IF @LanguageID = 2
						SET @ErrorMessage = 'مرجع الابعاد يجب تعبئة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim	, @ReferenceTableRecordID_Dim	,
															NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
															1			, 1							,
															@CompanyID	, @UserID					, @LanguageID

				--SET @DimensionID = NULL

				--EXECUTE Dimensions_ValidateRecordByReference	@DimensionID		OUTPUT	,
				--												NULL						, NULL							,
				--												NULL						, NULL							, 
				--												NULL						, NULL							,
				--												NULL						, NULL							, 
				--												NULL						,
				--												NULL						, NULL							,
				--												NULL						, NULL							,
				--												NULL						, NULL							,
				--												NULL						, NULL							,
				--												100							, 0								,
				--												0							,
				--												0							, NULL							,
				--												0							, 0								,
				--												0							, 0								,
				--												NULL						, NULL							,
				--												NULL						,
				--												NULL						, 
				--												@ReferenceTableName			, @ReferenceTableRecordID		,
				--												1							, 1								,
				--												'AdminSimInvoices'			, @ID							,
				--												@ReferenceTableName			, @ReferenceTableRecordID		,
				--												@UserID						, NULL							,
				--												0							,
				--												@CompanyID					, @UserID						,
				--												@LanguageID					, @ErrorMessage	OUTPUT

			END

			ELSE IF @DimensionSourceID IS NULL
			BEGIN

				SET @ReferenceTableName_Dim		= 'AdminSimCards'
				SET @ReferenceTableRecordID_Dim = @SimCardID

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
																'AdminSimInvoices'			, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT
			END

			FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@InvoiceTransDetailsID	, @SimCardID				,
																@EmpID					,
																@OrgID_Emp				, @ProjectID_Emp			,
																@OrgID_T				, @ProjectID_T				,
																@DimensionSourceID		, @ReferenceTableName_Dim
		END

		CLOSE AdminSimInvoiceTransDetails
		DEALLOCATE AdminSimInvoiceTransDetails

		UPDATE Dimensions
			SET	MainReferenceTableName		= 'AdminSimInvoices'	,
				MainReferenceTableRecordID	= @ID
		WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
		  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails WHERE InvoiceID = @ID)

		SELECT	Dim.*													,
				LinkedRecordID			ID_Temp							,
				LinkedRecordID			InvoiceTransID					,
				LinkedRecordID			InvoiceTransDetailsID			,
				AllocationPercentage	AllocationPercentage_Temp		,
				AllocationPercentage	AllocationPercentage_Sum		,
				AllocationPercentage	AllocationPercentage_Temp_Sum	,
				AllocationAmount		CompanyAmount_T					,
				AllocationAmount		CompanyAmount_T_SUM				,
				AllocationAmount		CompanyAmount_TD				,
				AllocationAmount		CompanyAmount_TD_Sum
			INTO #Dimensions
			FROM Dimensions Dim
		WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
		  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails WHERE InvoiceID = @ID)

		UPDATE #Dimensions
			SET ID_Temp							= ID	,
				InvoiceTransID					= NULL	,
				AllocationPercentage_Temp		= 0		,
				AllocationPercentage_Sum		= 0		,
				AllocationPercentage_Temp_Sum	= 100	,
				CompanyAmount_T					= 0		,
				CompanyAmount_T_SUM				= 0		,
				CompanyAmount_TD				= 0		,
				CompanyAmount_TD_Sum			= 0

		ALTER TABLE #Dimensions DROP COLUMN ID

		UPDATE D
			SET D.InvoiceTransID	= TD.InvoiceTransID										,
				D.CompanyAmount_TD	= TD.CompanyAmount * D.AllocationPercentage / 100.00	,
				D.CurrencyID		= TD.CurrencyID
		FROM #Dimensions D INNER JOIN AdminSimInvoiceTransDetails TD ON D.InvoiceTransDetailsID = TD.ID

		UPDATE D
			SET D.CompanyAmount_T	= T.CompanyAmount
		FROM #Dimensions D INNER JOIN AdminSimInvoiceTrans T ON D.InvoiceTransID = T.ID

		UPDATE #Dimensions
			SET AutomaticFlag				= ISNULL(AutomaticFlag			, 0 )	,
				AutomaticDimension			= ISNULL(AutomaticDimension		, 0 )	,
				LinkedMenuID				= ISNULL(@LinkedMenuID_Target	, 0)	,
				LinkedTable					= 'AdminSimInvoiceTrans'				,
				LinkedRecordID				= InvoiceTransID						,
				MainReferenceTableName		= 'AdminSimInvoices'					,
				MainReferenceTableRecordID	= @ID									,
				ReferenceTableName			= 'AdminSimInvoiceTrans'				,
				ReferenceTableRecordID		= InvoiceTransID

		SELECT	InvoiceTransID									InvoiceTransID					,
				OrgID											OrgID							,
				ProjectID										ProjectID						,
				CurrencyID										CurrencyID						,
				CompanyAmount_T									CompanyAmount_T					,
				CONVERT(DECIMAL(18,6), SUM(CompanyAmount_TD))	CompanyAmount_TD_SumGroup		,
				CONVERT(DECIMAL(18,2), 100.00)					AllocationPercentage_Temp		,
				CONVERT(DECIMAL(18,2), 0)						AllocationPercentage_Temp_Sum	,
				CONVERT(DECIMAL(18,2), 0)						AllocationPercentage			,
				ISNULL(AutomaticFlag			, 0 )			AutomaticFlag					,
				ISNULL(AutomaticDimension		, 0 )			AutomaticDimension				,
				ISNULL(@LinkedMenuID_Target		, 0)			LinkedMenuID					,
				'AdminSimInvoiceTrans'							LinkedTable						,
				InvoiceTransID									LinkedRecordID					,
				'AdminSimInvoices'								MainReferenceTableName			,
				@ID												MainReferenceTableRecordID		,
				'AdminSimInvoiceTrans'							ReferenceTableName				,
				InvoiceTransID									ReferenceTableRecordID		
			INTO #Dimensions_Group
			FROM #Dimensions
		GROUP BY InvoiceTransID , OrgID, ProjectID , CompanyAmount_T , CurrencyID , ISNULL(AutomaticFlag, 0) , ISNULL(AutomaticDimension, 0)

		UPDATE #Dimensions_Group
			SET AllocationPercentage_Temp = DBO.Currency_GetRoundedValue((CompanyAmount_TD_SumGroup / CompanyAmount_T) * 100.00 , CurrencyID , 2)

		-- ###
		SELECT	InvoiceTransID													,
				SUM(AllocationPercentage_Temp)	AllocationPercentage_Temp_Sum
			INTO #Dimensions_Temp_SUM
			FROM #Dimensions_Group
		GROUP BY InvoiceTransID

		UPDATE D
			SET	D.AllocationPercentage_Temp_Sum = S.AllocationPercentage_Temp_Sum
		FROM #Dimensions_Group D INNER JOIN #Dimensions_Temp_SUM S ON D.InvoiceTransID = S.InvoiceTransID

		DROP TABLE #Dimensions_Temp_SUM

		-- ###
		SELECT InvoiceTransID , MAX(AllocationPercentage_Temp) AllocationPercentage_Temp_Max
			INTO #Dimensions_Max
			FROM #Dimensions_Group
		WHERE AllocationPercentage_Temp + (100 - AllocationPercentage_Temp_Sum) > 0
		GROUP BY InvoiceTransID

		UPDATE D
			SET	D.AllocationPercentage_Temp = D.AllocationPercentage_Temp + (100 - D.AllocationPercentage_Temp_Sum)
		FROM #Dimensions_Group D INNER JOIN #Dimensions_Max S
							ON	D.AllocationPercentage_Temp		= S.AllocationPercentage_Temp_Max
							AND	D.InvoiceTransID				= S.InvoiceTransID

		DROP TABLE #Dimensions_Max

		--###
		UPDATE #Dimensions_Group
			SET AllocationPercentage = AllocationPercentage_Temp

		DELETE #Dimensions_Group
			WHERE AllocationPercentage = 0

		INSERT INTO Dimensions
			(	CompanyID						, DescriptionEn					, DescriptionAr					,
				OrgID							, OrgCategoryID					, EmpID							, ProjectID				,
				ProjectTaskID					, InvestmentID					, FAID							, SalesDivisionID		,
				ProductID						, SiteID						, StoreID						,
				VehicleID						, PropertyID					, PurchBudgetID					,
				AllocationPercentage			, AllocationAmount				, MainCurrencyAllocationAmount	,
				Qty								, QtyTypeID						, Debit							, Credit				,
				CurrencyID						, MainCurrencyID				, ExchangeRate					, MainCurrencyDebit		, MainCurrencyCredit	,
				LinkedMenuID					, LinkedRecordID				, LinkedTable					, AutomaticDimension	, AutomaticFlag			,
				MainReferenceTableName			, MainReferenceTableRecordID	, ReferenceTableName			, ReferenceTableRecordID,
				AccountJournalID				, AccountJournalTransID			, VoucherID						, CreatedUser			, CreatedDate			)
		SELECT	@CompanyID						, NULL							, NULL							,
				OrgID							, NULL							, NULL							, ProjectID				,
				NULL							, NULL							, NULL							, NULL					,
				NULL							, NULL							, NULL							,
				NULL							, NULL							, NULL							,
				AllocationPercentage			, 0								, 0								,
				0								, NULL							, 0								, 0						,
				CurrencyID						, NULL							, 0								, 0						, 0						,
				LinkedMenuID					, LinkedRecordID				, LinkedTable					, AutomaticDimension	, AutomaticFlag			,
				MainReferenceTableName			, MainReferenceTableRecordID	, ReferenceTableName			, ReferenceTableRecordID,
				NULL							, NULL							, NULL							, @UserID				, GETDATE()
			FROM #Dimensions_Group

		DROP TABLE #Dimensions_Group
		DROP TABLE #Dimensions

		UPDATE AdminSimInvoices 
			SET InvoiceStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE AdminSimInvoices_CreateVoucher @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مسحوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimInvoices_FirstApprove_BackUp
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_FirstApprove_BackUp]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvoiceStatusID						VARCHAR(50)

	DECLARE	@SimCardID								INT
	DECLARE	@EmpID									INT
	DECLARE @OrgID_Emp								INT						DECLARE	@ProjectID_Emp							INT						
	DECLARE @OrgID_T								INT						DECLARE	@ProjectID_T							INT

	DECLARE	@InvoiceTransDetailsID					INT
	
	DECLARE	@DimensionID							INT
	DECLARE	@DimensionSourceID						VARCHAR(50)				DECLARE @GroupByDimensions						VARCHAR(MAX)
	DECLARE	@ReferenceTableName_Dim					VARCHAR(250)			DECLARE @ReferenceTableRecordID_Dim				INT
	DECLARE @LinkedMenuID_Target					INT						DECLARE @LinkedMenuID_Details_Target			INT

	DECLARE	@ReferenceTableName						VARCHAR(250)			DECLARE	@ReferenceTableRecordID					INT

	DECLARE @CompanyAmount_Sum						DECIMAL(18,6)

	DECLARE @TransCount								INT						DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT @InvoiceStatusID = InvoiceStatusID
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Fetched'
	BEGIN
		
		DELETE AdminSimInvoiceTransDetails
			WHERE InvoiceID			= @ID
			  AND ISNULL(Amount, 0)	<= 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(1)
			FROM AdminSimInvoiceTransDetails
		WHERE InvoiceID			= @ID
		  AND ISNULL(Amount, 0)	<= 0

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are amount is zero in details'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد في التفاصيل المبلغ صفر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTrans'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTrans 
											WHERE InvoiceID = @ID)
		
		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails 
											WHERE InvoiceID = @ID)

		SELECT TOP(1) @LinkedMenuID_Target = ID
			FROM Sys_Menus
		WHERE MainTableName = 'AdminSimInvoiceTrans'

		SELECT TOP(1) @LinkedMenuID_Details_Target = ID
			FROM Sys_Menus
		WHERE MainTableName = 'AdminSimInvoiceTransDetails'
		
		DECLARE AdminSimInvoiceTransDetails CURSOR FOR
			SELECT	SIT.ID					, SIT.SimCardID			,
					SIT.EmpID				,
					ET.OrgID				, ET.ProjectID			,
					SIT.OrgID				, SIT.ProjectID			,
					SC.DimensionSourceID	, GD.ReferenceTableName
				FROM AdminSimInvoiceTransDetails SIT
						INNER JOIN	AdminSimCards	SC ON SC.ID = SIT.SimCardID
						LEFT JOIN	HrEmpTable		ET ON ET.ID = SIT.EmpID
						LEFT JOIN	HrGenDimensions	GD ON GD.ID = SC.DimensionSourceID
					WHERE SIT.InvoiceID		= @ID
					  AND SIT.CompanyAmount > 0
						ORDER BY SimCardID
		OPEN AdminSimInvoiceTransDetails 

		FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@InvoiceTransDetailsID	, @SimCardID				,
															@EmpID					,
															@OrgID_Emp				, @ProjectID_Emp			,
															@OrgID_T				, @ProjectID_T				,
															@DimensionSourceID		, @ReferenceTableName_Dim
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
				
			SET @ReferenceTableName		= 'AdminSimInvoiceTransDetails'
			SET	@ReferenceTableRecordID = @InvoiceTransDetailsID
				
			SET @ReferenceTableRecordID_Dim = NULL

			IF @DimensionSourceID IS NOT NULL
			BEGIN
					
				IF @DimensionSourceID = 'EmpID'
				BEGIN
						
					IF @EmpID IS NOT NULL
					BEGIN

						SET @ReferenceTableRecordID_Dim = @EmpID

					END

					ELSE IF @OrgID_T IS NOT NULL
					BEGIN
							
						SET @ErrorMessage = 'The sim card is with an organizaion and the dimension source of the sim is Employee, it should be Organization'
		
						IF @LanguageID = 2
							SET @ErrorMessage = 'الشريحة مسلمة الى قسم ومصدر توزيع التكلفة (موظف) يجب ان يكون المصدر (قسم) وليس موظف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					ELSE IF @EmpID IS NULL AND @OrgID_T IS NULL
					BEGIN
							
						SET @ErrorMessage = 'The sim card with dimension source Employee, Employee should be fill'
		
						IF @LanguageID = 2
							SET @ErrorMessage = 'الشريحه مع مرجع الابعاد هو موظف، يجب تعبئة الموظف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
							
				END
				ELSE IF @DimensionSourceID = 'OrgID'
				BEGIN
						
					IF @EmpID IS NOT NULL
						SET @ReferenceTableRecordID_Dim = @OrgID_Emp -- هنا يجب التعديل على الشاشه عند الحفظ
					ELSE IF @OrgID_T IS NOT NULL
						SET @ReferenceTableRecordID_Dim = @OrgID_T
					ELSE IF @EmpID IS NULL AND @OrgID_T IS NULL
					BEGIN
							
						SET @ErrorMessage = 'The sim card with dimension source Organization, Organization should be fill'
		
						IF @LanguageID = 2
							SET @ErrorMessage = 'الشريحه مع مرجع الابعاد هو الوحدة الاداريه، يجب تعبئة الوحدة الاداريه'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
							
				END
				ELSE
				BEGIN
					
					SET @ErrorMessage = 'dimension source should be fill'
		
					IF @LanguageID = 2
						SET @ErrorMessage = 'مرجع الابعاد يجب تعبئة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim	, @ReferenceTableRecordID_Dim	,
															NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
															1			, 1							,
															@CompanyID	, @UserID					, @LanguageID

				--SET @DimensionID = NULL

				--EXECUTE Dimensions_ValidateRecordByReference	@DimensionID		OUTPUT	,
				--												NULL						, NULL							,
				--												NULL						, NULL							, 
				--												NULL						, NULL							,
				--												NULL						, NULL							, 
				--												NULL						,
				--												NULL						, NULL							,
				--												NULL						, NULL							,
				--												NULL						, NULL							,
				--												NULL						, NULL							,
				--												100							, 0								,
				--												0							,
				--												0							, NULL							,
				--												0							, 0								,
				--												0							, 0								,
				--												NULL						, NULL							,
				--												NULL						,
				--												NULL						, 
				--												@ReferenceTableName			, @ReferenceTableRecordID		,
				--												1							, 1								,
				--												'AdminSimInvoices'			, @ID							,
				--												@ReferenceTableName			, @ReferenceTableRecordID		,
				--												@UserID						, NULL							,
				--												0							,
				--												@CompanyID					, @UserID						,
				--												@LanguageID					, @ErrorMessage	OUTPUT

			END

			ELSE IF @DimensionSourceID IS NULL
			BEGIN
					
				SET @ReferenceTableName_Dim		= 'AdminSimCards'
				SET @ReferenceTableRecordID_Dim = @SimCardID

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
																'AdminSimInvoices'			, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT
			END

			FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@InvoiceTransDetailsID	, @SimCardID				,
																@EmpID					,
																@OrgID_Emp				, @ProjectID_Emp			,
																@OrgID_T				, @ProjectID_T				,
																@DimensionSourceID		, @ReferenceTableName_Dim
		END

		CLOSE AdminSimInvoiceTransDetails
		DEALLOCATE AdminSimInvoiceTransDetails
		
		SELECT	Dim.*													,
				LinkedRecordID			ID_Temp							,
				LinkedRecordID			InvoiceTransID					,
				LinkedRecordID			InvoiceTransDetailsID			,
				AllocationPercentage	AllocationPercentage_Temp		,
				AllocationPercentage	AllocationPercentage_Sum		,
				AllocationPercentage	AllocationPercentage_Temp_Sum	,
				AllocationAmount		CompanyAmount_T					,
				AllocationAmount		CompanyAmount_T_SUM				,
				AllocationAmount		CompanyAmount_TD				,
				AllocationAmount		CompanyAmount_TD_Sum
			INTO #Dimensions
			FROM Dimensions Dim
		WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
		  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails WHERE InvoiceID = @ID)
		
		UPDATE #Dimensions
			SET ID_Temp							= ID	,
				InvoiceTransID					= NULL	,
				AllocationPercentage_Temp		= 0		,
				AllocationPercentage_Sum		= 0		,
				AllocationPercentage_Temp_Sum	= 100	,
				CompanyAmount_T					= 0		,
				CompanyAmount_T_SUM				= 0		,
				CompanyAmount_TD				= 0		,
				CompanyAmount_TD_Sum			= 0
		
		ALTER TABLE #Dimensions DROP COLUMN ID

		UPDATE D
			SET D.InvoiceTransID	= TD.InvoiceTransID	,
				D.CompanyAmount_TD	= TD.CompanyAmount * D.AllocationPercentage / 100.00
		FROM #Dimensions D INNER JOIN AdminSimInvoiceTransDetails TD ON D.InvoiceTransDetailsID = TD.ID
		
		UPDATE D
			SET D.CompanyAmount_T	= T.CompanyAmount
		FROM #Dimensions D INNER JOIN AdminSimInvoiceTrans T ON D.InvoiceTransID = T.ID

		---- ###
		--SELECT @CompanyAmount_Sum = SUM(CompanyAmount_TD)
		--	FROM #Dimensions

		--UPDATE #Dimensions
		--	SET	CompanyAmount_T_Sum = @CompanyAmount_Sum	,
		--		AllocationAmount	= CompanyAmount_TD
		
		-- ###
		--SELECT	InvoiceTransID											,
		--		SUM(AllocationPercentage)	AllocationPercentage_Sum	,
		--		SUM(CompanyAmount_TD	)	CompanyAmount_T_Sum
		--	INTO #Dimensions_SUM_T
		--	FROM #Dimensions
		--GROUP BY InvoiceTransID

		--UPDATE D
		--	SET	D.AllocationPercentage_Sum	= S.AllocationPercentage_Sum	,
		--		D.CompanyAmount_TD_Sum		= S.CompanyAmount_T_Sum
		--FROM #Dimensions D INNER JOIN #Dimensions_SUM_T S ON D.InvoiceTransID = S.InvoiceTransID
		
		--DROP TABLE #Dimensions_SUM_T

		-- ###
		--SELECT	InvoiceTransID											,
		--		SUM(AllocationPercentage)	AllocationPercentage_Sum	,
		--		SUM(CompanyAmount_TD	)	CompanyAmount_TD_Sum
		--	INTO #Dimensions_SUM_TD
		--	FROM #Dimensions
		--GROUP BY InvoiceTransID

		--UPDATE D
		--	SET	D.AllocationPercentage_Sum	= S.AllocationPercentage_Sum	,
		--		D.CompanyAmount_TD_Sum		= S.CompanyAmount_TD_Sum
		--FROM #Dimensions D INNER JOIN #Dimensions_SUM_TD S ON D.InvoiceTransID = S.InvoiceTransID
		
		--DROP TABLE #Dimensions_SUM_TD

		--فحص انه لا يوجد مجمع على التفاصيل لا يساوي 100 
			
		UPDATE #Dimensions
			SET AutomaticFlag				= ISNULL(AutomaticFlag			, 0 )	,
				AutomaticDimension			= ISNULL(AutomaticDimension		, 0 )	,
				LinkedMenuID				= ISNULL(@LinkedMenuID_Target	, 0)	,
				LinkedTable					= 'AdminSimInvoiceTrans'				,
				LinkedRecordID				= InvoiceTransID						,
				MainReferenceTableName		= 'AdminSimInvoices'					,
				MainReferenceTableRecordID	= @ID									,
				ReferenceTableName			= 'AdminSimInvoiceTrans'				,
				ReferenceTableRecordID		= InvoiceTransID						,
				--AllocationPercentage_Temp	= DBO.Currency_GetRoundedValue((AllocationPercentage / AllocationPercentage_Sum) * 100.00 , CurrencyID , 2)	,
				AllocationPercentage_Temp		= DBO.Currency_GetRoundedValue((CompanyAmount_TD / CompanyAmount_T) * 100.00 , CurrencyID , 2)
		
		-- ###
		SELECT	InvoiceTransID													,
				SUM(AllocationPercentage_Temp)	AllocationPercentage_Temp_Sum
			INTO #Dimensions_Temp_SUM
			FROM #Dimensions
		GROUP BY InvoiceTransID

		UPDATE D
			SET	D.AllocationPercentage_Temp_Sum = S.AllocationPercentage_Temp_Sum
		FROM #Dimensions D INNER JOIN #Dimensions_Temp_SUM S ON D.InvoiceTransID = S.InvoiceTransID
		
		DROP TABLE #Dimensions_Temp_SUM
		
		-- ###
		SELECT InvoiceTransID , MAX(ID_Temp) ID_Temp_Max
			INTO #Dimensions_Max
			FROM #Dimensions
		WHERE AllocationPercentage_Temp + (100 - AllocationPercentage_Temp_Sum) > 0
		GROUP BY InvoiceTransID

		UPDATE D
			SET	D.AllocationPercentage_Temp = D.AllocationPercentage_Temp + (100 - D.AllocationPercentage_Temp_Sum)
		FROM #Dimensions D INNER JOIN #Dimensions_Max S
							ON	D.ID_Temp			= S.ID_Temp_Max
							AND	D.InvoiceTransID	= S.InvoiceTransID
		
		DROP TABLE #Dimensions_Max
		
		--###
		UPDATE #Dimensions
			SET AllocationPercentage = AllocationPercentage_Temp

		ALTER TABLE #Dimensions DROP COLUMN 
			ID_Temp							,
			InvoiceTransID					,
			InvoiceTransDetailsID			,
			AllocationPercentage_Temp		,
			AllocationPercentage_Sum		,
			AllocationPercentage_Temp_Sum	,
			CompanyAmount_T					,
			CompanyAmount_T_SUM				,
			CompanyAmount_TD				,
			CompanyAmount_TD_Sum
			
		DELETE #Dimensions
			WHERE AllocationPercentage = 0

		INSERT INTO Dimensions
		SELECT * FROM #Dimensions

		DROP TABLE #Dimensions
		
		UPDATE AdminSimInvoices 
			SET InvoiceStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE AdminSimInvoices_CreateVoucher @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مسحوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimInvoices_FirstApprove_OLD
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_FirstApprove_OLD]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code									VARCHAR(50)				DECLARE @VendID									INT
	DECLARE	@InvoiceDate							DATE					DECLARE	@InvoiceStatusID						VARCHAR(50)

	DECLARE @EmployeeNetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyEmployeeNetTotalAfterTax	DECIMAL(18,6)
	DECLARE @CompanyAmount							DECIMAL(18,6)			DECLARE @MainCurrencyCompanyAmount				DECIMAL(18,6)

	DECLARE	@SimCardID								INT						DECLARE	@EmpID									INT
	DECLARE	@DescriptionEn							VARCHAR(50)				DECLARE	@DescriptionAr							VARCHAR(50)
	DECLARE @OrgID									INT						DECLARE @OrgID_T								INT
	DECLARE	@PositionID								INT						DECLARE	@ProjectID								INT
	DECLARE	@ProjectID_T							INT

	DECLARE	@LedgerAccountID						VARCHAR(50)
	DECLARE @JournalNameID							INT						DECLARE @VoucherID								VARCHAR(50)
	DECLARE	@MainCurrencyID							VARCHAR(4)				DECLARE @VoucherDate							DATE
	DECLARE @ID_Journal_Trans_Cust					INT						DECLARE @ID_Journal								INT

	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate							DATE
	DECLARE @Note									VARCHAR(500)			DECLARE @ID_Journal_Trans						INT
	DECLARE @ReferenceTableName						VARCHAR(100)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE @DeductionTypeID						INT						DECLARE	@EmpCompanyID							INT

	DECLARE @EmpCurrencyID							VARCHAR(4)
	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE @ExchangeRate							DECIMAL(18,6)

	DECLARE	@InvoiceTransID							INT
	DECLARE @EmployeeNetTotalAfterTax_T				DECIMAL(18,6)			DECLARE @MainCurrencyEmployeeNetTotalAfterTax_T	DECIMAL(18,6)
	DECLARE @CompanyAmount_T						DECIMAL(18,6)			DECLARE @MainCurrencyCompanyAmount_T			DECIMAL(18,6)

	DECLARE	@InvoiceTransDetailsID					INT
	DECLARE @FromDate								DATE					DECLARE @ToDate									DATE

	DECLARE	@DimensionID							INT
	DECLARE	@DimensionSourceID						VARCHAR(50)				DECLARE @GroupByDimensions						VARCHAR(MAX)
	DECLARE	@ReferenceTableName_Dim					VARCHAR(250)			DECLARE @ReferenceTableRecordID_Dim				INT
	DECLARE @LinkedMenuID_Target					INT						DECLARE @LinkedMenuID_Details_Target			INT

	DECLARE @MaxRecord								INT						DECLARE @AllocationPercentage_Sum				DECIMAL(18,2)
	DECLARE @PercentageValue_Diff					DECIMAL(18,2)

	DECLARE @EmpTransID								INT

	DECLARE @TransCount								INT						DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@Code					= Code					, @InvoiceStatusID			= InvoiceStatusID		,
			@VoucherDate			= InvoiceDate			,
			@DescriptionEn			= DescriptionEn			, @DescriptionAr			= DescriptionAr			, 
			@CurrencyID				= CurrencyID			, @ExchangeRate				= ExchangeRate
		FROM AdminSimInvoices
	WHERE ID = @ID

	SELECT  @LedgerAccountID	= LedgerAccountID	,
			@DeductionTypeID	= DeductionTypeID	,
			@JournalNameID		= JournalNameID
		FROM AdminParameter
	WHERE ID = 1

	IF @InvoiceStatusID = 'Fetched' 
	BEGIN
		
		DELETE AdminSimInvoiceTransDetails
			WHERE InvoiceID			= @ID
			  AND ISNULL(Amount, 0)	<= 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(1)
			FROM AdminSimInvoiceTransDetails
		WHERE InvoiceID		= @ID
		  AND ISNULL(Amount, 0)	<= 0

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are amount is zero in details'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد في التفاصيل المبلغ صفر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTrans'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTrans 
											WHERE InvoiceID = @ID)
		
		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails 
											WHERE InvoiceID = @ID)

		SELECT TOP(1) @LinkedMenuID_Target = ID
			FROM Sys_Menus
		WHERE MainTableName = 'AdminSimInvoiceTrans'

		SELECT TOP(1) @LinkedMenuID_Details_Target = ID
			FROM Sys_Menus
		WHERE MainTableName = 'AdminSimInvoiceTransDetails'

		DECLARE AdminSimInvoiceTrans CURSOR FOR
			SELECT	SIT.ID									, 
					SIT.InvoiceDate							, 
					ISNULL(SIT.EmployeeNetTotalAfterTax, 0)	, ISNULL(SIT.MainCurrencyEmployeeNetTotalAfterTax, 0)	,
					ISNULL(SIT.CompanyAmount, 0)			, ISNULL(SIT.MainCurrencyCompanyAmount, 0)
				FROM AdminSimInvoiceTrans SIT
					WHERE SIT.InvoiceID = @ID
		OPEN AdminSimInvoiceTrans 

		FETCH NEXT FROM AdminSimInvoiceTrans INTO	@InvoiceTransID				, 
													@InvoiceDate				,
													@EmployeeNetTotalAfterTax_T	, @MainCurrencyEmployeeNetTotalAfterTax_T	,
													@CompanyAmount_T			, @MainCurrencyCompanyAmount_T			
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SELECT	Dim.*															,
					ID								ID_Temp							,
					@InvoiceTransID					InvoiceTransID					,
					CONVERT(INT , NULL)				InvoiceTransDetailsID			,
					CONVERT(DECIMAL(18,6) , 0)		AllocationPercentage_PerAmount	,
					CONVERT(DECIMAL(18,6) , 0)		AllocationPercentage_TotalAmount
				INTO #Dimensions
				FROM Dimensions Dim
			WHERE 1 = 2

			ALTER TABLE #Dimensions DROP COLUMN ID

			DELETE FROM #Dimensions
				WHERE InvoiceTransID = @InvoiceTransID

			DECLARE AdminSimInvoiceTransDetails CURSOR FOR
				SELECT	SIT.ID									, 
						SIT.SimCardID							,
						SIT.EmpID								, SIT.OrgID												, SIT.ProjectID		,
						ET.EmpCompanyID							, ET.CurrencyID											, ET.OrgID			, 
						ET.PositionID							, ET.ProjectID											,
						ISNULL(SIT.EmployeeNetTotalAfterTax, 0)	, ISNULL(SIT.MainCurrencyEmployeeNetTotalAfterTax, 0)	,
						ISNULL(SIT.CompanyAmount, 0)			, ISNULL(SIT.MainCurrencyCompanyAmount, 0)				,
						SC.DimensionSourceID					, GD.ReferenceTableName
					FROM AdminSimInvoiceTransDetails SIT
							INNER JOIN	AdminSimCards	SC ON SC.ID = SIT.SimCardID
							LEFT JOIN	HrEmpTable		ET ON ET.ID = SIT.EmpID
							LEFT JOIN	HrGenDimensions	GD ON GD.ID = SC.DimensionSourceID
						WHERE SIT.InvoiceTransID = @InvoiceTransID
							ORDER BY SimCardID
			OPEN AdminSimInvoiceTransDetails 

			FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@InvoiceTransDetailsID		, 
																@SimCardID					,
																@EmpID						, @OrgID_T								, @ProjectID_T		,
																@EmpCompanyID				, @EmpCurrencyID						, @OrgID			, 
																@PositionID					, @ProjectID							,
																@EmployeeNetTotalAfterTax	, @MainCurrencyEmployeeNetTotalAfterTax	,
																@CompanyAmount				, @MainCurrencyCompanyAmount			,
																@DimensionSourceID			, @ReferenceTableName_Dim
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableName		= 'AdminSimInvoiceTransDetails'
				SET	@ReferenceTableRecordID = @InvoiceTransDetailsID

				IF @CompanyAmount > 0
				BEGIN
				
					SET @ReferenceTableRecordID_Dim = NULL

					IF @DimensionSourceID IS NOT NULL
					BEGIN
					
						IF @DimensionSourceID = 'EmpID'
						BEGIN
						
							IF @EmpID IS NOT NULL
							BEGIN

								SET @ReferenceTableRecordID_Dim = @EmpID

							END

							ELSE IF @OrgID_T IS NOT NULL
							BEGIN
							
								SET @ErrorMessage = 'The sim card is with an organizaion and the dimension source of the sim is Employee, it should be Organization'
		
								IF @LanguageID = 2
									SET @ErrorMessage = 'الشريحة مسلمة الى قسم ومصدر توزيع التكلفة (موظف) يجب ان يكون المصدر (قسم)'

								RAISERROR(@ErrorMessage , 18 , 1)
								RETURN

							END
													
						END
						ELSE IF @DimensionSourceID = 'OrgID'
						BEGIN
						
							IF @EmpID IS NOT NULL
								SET @ReferenceTableRecordID_Dim = @OrgID
							ELSE IF @OrgID_T IS NOT NULL
								SET @ReferenceTableRecordID_Dim = @OrgID_T
							
						END
						ELSE
						BEGIN
					
							SET @ReferenceTableName_Dim		= 'AdminSimCards'
							SET @ReferenceTableRecordID_Dim = @SimCardID
					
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
																		'AdminSimInvoices'			, @ID							,
																		@ReferenceTableName			, @ReferenceTableRecordID		,
																		@UserID						, NULL							,
																		0							,
																		@CompanyID					, @UserID						,
																		@LanguageID					, @ErrorMessage	OUTPUT

					END

					ELSE IF @DimensionSourceID IS NULL
					BEGIN
					
						SET @ReferenceTableName_Dim		= 'AdminSimCards'
						SET @ReferenceTableRecordID_Dim = @SimCardID

						EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim	, @ReferenceTableRecordID_Dim	,
																	NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
																	1			, 1							,
																	@CompanyID	, @UserID					, @LanguageID

						SET @DimensionID = NULL

						EXECUTE Dimensions_ValidateRecordByReference	@DimensionID		OUTPUT	,
																		NULL						, NULL							,
																		NULL						, @ProjectID_T					, 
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
																		'AdminSimInvoices'			, @ID							,
																		@ReferenceTableName			, @ReferenceTableRecordID		,
																		@UserID						, NULL							,
																		0							,
																		@CompanyID					, @UserID						,
																		@LanguageID					, @ErrorMessage	OUTPUT
					END

					SELECT * , ID ID2
						INTO #Dimensions_Temp
						FROM Dimensions
					WHERE LinkedMenuID		= @LinkedMenuID_Details_Target
					  AND LinkedTable		= 'AdminSimInvoiceTransDetails'
					  AND LinkedRecordID	= @InvoiceTransDetailsID

					ALTER TABLE #Dimensions_Temp DROP COLUMN ID
					
					INSERT INTO #Dimensions
					SELECT * ,  @InvoiceTransID , @InvoiceTransDetailsID , 0 , 0
						FROM #Dimensions_Temp

					DROP TABLE #Dimensions_Temp

					SET @TransCount					= 0
					SET @AllocationPercentage_Sum	= 0
					SET @MaxRecord					= NULL

					SELECT	@AllocationPercentage_Sum	= SUM(ISNULL(AllocationPercentage, 0))	,
							@TransCount					= COUNT(1)
						FROM #Dimensions
					WHERE InvoiceTransDetailsID	= @InvoiceTransDetailsID

					SET @AllocationPercentage_Sum = ISNULL(@AllocationPercentage_Sum, 0)

					IF ISNULL(@TransCount, 0) > 0
					BEGIN

						UPDATE #Dimensions
							SET AllocationPercentage_PerAmount = DBO.Currency_GetRoundedValue((AllocationPercentage * @CompanyAmount) / 100.00, @CurrencyID , 3)
						WHERE InvoiceTransDetailsID	= @InvoiceTransDetailsID

						UPDATE #Dimensions
							SET AllocationPercentage_TotalAmount = DBO.Currency_GetRoundedValue((AllocationPercentage_PerAmount / @CompanyAmount_T) * 100.00, @CurrencyID , 3)
						WHERE InvoiceTransDetailsID	= @InvoiceTransDetailsID

						UPDATE #Dimensions
							SET AutomaticFlag		= ISNULL(AutomaticFlag			, 0 )	,
								AutomaticDimension	= ISNULL(AutomaticDimension		, 0 )
						WHERE InvoiceTransDetailsID	= @InvoiceTransDetailsID


					END

				END

				FETCH NEXT FROM AdminSimInvoiceTransDetails INTO	@InvoiceTransDetailsID		, 
																	@SimCardID					,
																	@EmpID						, @OrgID_T								, @ProjectID_T		,
																	@EmpCompanyID				, @EmpCurrencyID						, @OrgID			,
																	@PositionID					, @ProjectID							,
																	@EmployeeNetTotalAfterTax	, @MainCurrencyEmployeeNetTotalAfterTax	,
																	@CompanyAmount				, @MainCurrencyCompanyAmount			,
																	@DimensionSourceID			, @ReferenceTableName_Dim
			END

			CLOSE AdminSimInvoiceTransDetails
			DEALLOCATE AdminSimInvoiceTransDetails
			
			SET @TransCount					= 0
			SET @AllocationPercentage_Sum	= 0
			SET @MaxRecord					= NULL

			SELECT	@AllocationPercentage_Sum	= SUM(ISNULL(AllocationPercentage, 0))	,
					@TransCount					= COUNT(1)
				FROM #Dimensions
			WHERE InvoiceTransID = @InvoiceTransID

			SET @AllocationPercentage_Sum = ISNULL(@AllocationPercentage_Sum, 0)

			IF ISNULL(@TransCount, 0) > 0
			BEGIN

				UPDATE #Dimensions
					SET AutomaticFlag			= ISNULL(AutomaticFlag			, 0 )	,
						AutomaticDimension		= ISNULL(AutomaticDimension		, 0 )	,
						LinkedMenuID			= ISNULL(@LinkedMenuID_Target	, 0)	,
						LinkedTable				= 'AdminSimInvoiceTrans'				,
						LinkedRecordID			= @InvoiceTransID						,
						AllocationPercentage	= AllocationPercentage_TotalAmount
			
				SET @AllocationPercentage_Sum = 0

				SELECT	@AllocationPercentage_Sum	= SUM(ISNULL(AllocationPercentage, 0))	,
						@MaxRecord					= MAX(ID_Temp)
					FROM #Dimensions
				WHERE InvoiceTransID = @InvoiceTransID

				SET @PercentageValue_Diff = ABS(100 - @AllocationPercentage_Sum)

				IF @AllocationPercentage_Sum <> 100
					AND @PercentageValue_Diff <= 0.01
				BEGIN
				
					UPDATE #Dimensions
						SET AllocationPercentage = ISNULL(AllocationPercentage, 0) + (100 - @AllocationPercentage_Sum)
					WHERE InvoiceTransID	= @InvoiceTransID
					  AND ID_Temp			= @MaxRecord

				END
				ELSE IF @PercentageValue_Diff > 0.01
				BEGIN
				
					SET @ErrorMessage = 'Total Allocation Percentage in dimension should be 100%%'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				ALTER TABLE #Dimensions DROP COLUMN ID_Temp , InvoiceTransID , InvoiceTransDetailsID , AllocationPercentage_PerAmount , AllocationPercentage_TotalAmount

				INSERT INTO Dimensions
					SELECT * FROM #Dimensions
						WHERE LinkedMenuID		= ISNULL(@LinkedMenuID_Target , 0)
						  AND LinkedTable		= 'AdminSimInvoiceTrans'
						  AND LinkedRecordID	= @InvoiceTransID

			END

			DROP TABLE #Dimensions

			FETCH NEXT FROM AdminSimInvoiceTrans INTO	@InvoiceTransID				, 
														@InvoiceDate				,
														@EmployeeNetTotalAfterTax_T	, @MainCurrencyEmployeeNetTotalAfterTax_T	,
														@CompanyAmount_T			, @MainCurrencyCompanyAmount_T	
		END
		CLOSE AdminSimInvoiceTrans
		DEALLOCATE AdminSimInvoiceTrans

		UPDATE AdminSimInvoices 
			SET InvoiceStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE AdminSimInvoices_CreateVoucher @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مسحوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE AdminSimInvoices_Import
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimInvoices_Import] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@InvoiceCode				VARCHAR(50)				DECLARE	@InvoiceStatusID			VARCHAR(50)
	DECLARE	@InvoiceDate				DATE

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @MainCurrencyID				VARCHAR(4)
	DECLARE @ExchangeRate				INT

	DECLARE @SimCardID					INT
	DECLARE	@FromDate_T					DATE					DECLARE	@ToDate_T					DATE
	DECLARE	@FromDate_C					DATE					DECLARE	@ToDate_C					DATE

	DECLARE @TransID					INT

	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@InvoiceCode			= Code					, @InvoiceStatusID		= InvoiceStatusID			,
			@InvoiceDate			= InvoiceDate			,
			@CurrencyID				= CurrencyID
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Created'
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		DELETE AdminSimInvoiceTrans
			WHERE InvoiceID = @ID

		DELETE AdminSimInvoiceTransDetails
			WHERE InvoiceID = @ID
		
		SELECT	ID									ID_Tmp			,
				@ID									InvoiceID		, 
				VendID								VendID			, 
				VendCode							VendCode		,
				SimAccountID						SimAccountID	, 
				SimAccountCode						SimAccountCode	, 
				SimCardID							SimCardID		, 
				SimCardCode							SimCardCode		, 
				SimCardSN							SimCardSN
			INTO #AdminSimInvoiceTransDetailsImport
			FROM AdminSimInvoiceTransDetailsImport
		WHERE InvoiceID = @ID

		SELECT	*
			INTO #AdminSimCards_All
			FROM AdminSimCards

		SELECT	*
			INTO #AdminSimAccounts_All
			FROM AdminSimAccounts

		UPDATE IMP
			SET Imp.SimCardID		= SC.ID				,
				Imp.SimCardSN		= SC.SN				,
				Imp.SimAccountID	= SC.SimAccountID
			FROM #AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN #AdminSimCards_All SC ON SC.Code = Imp.SimCardCode
		WHERE Imp.InvoiceID = @ID
		  AND ISNULL(SimCardCode, '')	<> ''
		  AND ISNULL(SimCardSN	, '')	= ''
		
		UPDATE IMP
			SET Imp.SimCardID		= SC.ID				,
				Imp.SimCardCode		= SC.Code			,
				Imp.SimAccountID	= SC.SimAccountID
			FROM #AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN #AdminSimCards_All SC ON SC.SN = Imp.SimCardSN
		WHERE Imp.InvoiceID = @ID
		  AND ISNULL(SimCardCode, '')	= ''
		  AND ISNULL(SimCardSN	, '')	<> ''

		UPDATE IMP
			SET Imp.SimAccountID = SA.ID
			FROM #AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN #AdminSimAccounts_All SA ON SA.Code = Imp.SimAccountCode
		WHERE Imp.InvoiceID					= @ID
		  AND ISNULL(SimAccountCode, '')	= ''

		UPDATE IMP
			SET Imp.SimAccountCode = SA.Code
			FROM #AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN #AdminSimAccounts_All SA ON SA.ID = Imp.SimAccountID
		WHERE InvoiceID = @ID

		UPDATE IMP
			SET Imp.VendID = VT.ID
			FROM #AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN VendTable VT ON VT.Code = Imp.VendCode
		WHERE Imp.InvoiceID			= @ID
		  AND ISNULL(VendCode, '')	= ''

		UPDATE IMP
			SET Imp.VendID = SC.VendID
			FROM #AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN #AdminSimCards_All SC ON SC.ID = Imp.SimCardID
		WHERE Imp.InvoiceID = @ID
		  AND Imp.VendID	IS NULL
		  AND Imp.SimCardID	IS NOT NULL

		UPDATE IMP
			SET Imp.VendCode = VT.Code
			FROM #AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN VendTable VT ON VT.ID = Imp.VendID
		WHERE Imp.InvoiceID = @ID

		UPDATE IMP
			SET Imp.VendID						= Tmp.VendID								,
				Imp.VendCode					= Tmp.VendCode								,
				Imp.SimAccountID				= Tmp.SimAccountID							,
				Imp.SimAccountCode				= Tmp.SimAccountCode						,
				Imp.SimCardID					= Tmp.SimCardID								,
				Imp.SimCardCode					= Tmp.SimCardCode							,
				Imp.SimCardSN					= Tmp.SimCardSN								,
				Imp.IgnoreMaximumCompanyAmount	= ISNULL(Imp.IgnoreMaximumCompanyAmount, 0)	,
				Imp.Amount						= ISNULL(Imp.Amount, 0)						,
				Imp.InclusiveTax				= ISNULL(Imp.InclusiveTax, 0)				,
				Imp.MaxCompanyAmount			= ISNULL(Imp.MaxCompanyAmount, 0)			,
				Imp.ValidateCheck				= 1											,
				Imp.ValidateNote				= ''	
			FROM AdminSimInvoiceTransDetailsImport Imp
					INNER JOIN #AdminSimInvoiceTransDetailsImport Tmp ON Tmp.ID_Tmp = Imp.ID
		WHERE Imp.InvoiceID = @ID

		SELECT	@ID															InvoiceID							,
				SC.VendID													VendID								,
				SC.ID														SimCardID							,
				SA.ID														SimAccountID						,
				SA.Code														SimAccountCode						,
				SC.Code														SimCardCode							,
				SC.SN														SimCardSN							,
				SimCardStatusID												SimCardStatusID						,
				SimCardInstallStatusID										SimCardInstallStatusID				,
				SimPackageID												SimPackageID						,
				CONVERT(DATE, ActivationDate)								ActivationDate						,
				CONVERT(DATE, TempDisconnectDate)							TempDisconnectDate					,
				CONVERT(DATE, TerminationDate)								TerminationDate						,
				CONVERT(DATE, SC.LastInvoiceDate)							LastInvoiceDate						,
				@InvoiceDate												InvoiceDate							,
				'Account No : ' + ISNULL(SA.DescriptionEn, '')				DescriptionEn						,
				'حساب رقم : '	+ ISNULL(SA.DescriptionAr, '')				DescriptionAr						,
				EmpID														EmpID								,
				OrgID														OrgID								,
				CONVERT(DECIMAL(18,6)	, Amount)							Amount								,
				CONVERT(DECIMAL(18,6)	, MaxCompanyAmount)					MaxCompanyAmount					,
				CONVERT(VARCHAR(4)		, NULL)								SimPriceCurrencyID					,
				CONVERT(DECIMAL(18,6)	, 0)								MainCurrencyMaxCompanyAmount
			INTO #AdminSimCards
			FROM #AdminSimCards_All SC
					INNER JOIN #AdminSimAccounts_All SA					ON	SA.ID = SC.SimAccountID
					INNER JOIN AdminSimInvoiceTransDetailsImport Imp	ON	SA.ID = Imp.SimAccountID
																		AND	SC.ID = Imp.SimCardID
		WHERE Imp.InvoiceID													= @ID
		  AND ((SC.SimCardStatusID											= 'Activated'
				AND CONVERT(DATE, ISNULL(SC.LastInvoiceDate, ActivationDate))	<= CONVERT(DATE , @InvoiceDate))
			OR (SC.SimCardStatusID											= 'TempDisconnect'
				AND CONVERT(DATE , SC.TempDisconnectDate)					> CONVERT(DATE , ISNULL(SC.LastInvoiceDate, SC.ActivationDate))
				AND CONVERT(DATE , SC.TempDisconnectDate)					<= CONVERT(DATE , @InvoiceDate))
			OR (SC.SimCardStatusID											= 'Terminated'
				AND CONVERT(DATE , SC.TerminationDate)						> CONVERT(DATE , ISNULL(SC.LastInvoiceDate, SC.ActivationDate))
				AND CONVERT(DATE , SC.TerminationDate)						<= CONVERT(DATE , @InvoiceDate)))

		UPDATE #AdminSimCards
			SET MainCurrencyMaxCompanyAmount = DBO.Currency_GetRoundedValue(MaxCompanyAmount * @ExchangeRate , @MainCurrencyID, -1)
		WHERE InvoiceID	= @ID

		SELECT	*
			INTO #AdminSimInvoiceTrans
			FROM AdminSimInvoiceTransDetails
		WHERE 1 = 2

		DELETE FROM #AdminSimInvoiceTrans

		INSERT INTO #AdminSimInvoiceTrans
			(	CompanyID		, InvoiceID			, VendID					,
				SimCardID		, SimCardCode		, SimAccountID				, SimAccountCode	,
				SimCardSN		, SimCardStatusID	, SimCardInstallStatusID	, SimPackageID		,
				DescriptionEn	, DescriptionAr		, EmpID						, OrgID
			)
		SELECT	@CompanyID		, @ID				, VendID					,
				SimCardID		, SimCardCode		, SimAccountID				, SimAccountCode	,
				SimCardSN		, SimCardStatusID	, SimCardInstallStatusID	, SimPackageID		,
				DescriptionEn	, DescriptionAr		, EmpID						, OrgID
			FROM #AdminSimCards
		WHERE InvoiceID = @ID

		UPDATE ASIT
			SET ASIT.MaxCompanyAmount				= ISNULL(ASCP.MaxCompanyAmount, 0)				,
				ASIT.MainCurrencyMaxCompanyAmount	= ISNULL(ASCP.MainCurrencyMaxCompanyAmount, 0)	,
				ASIT.CurrencyID						= ASCP.CurrencyID
			FROM AdminSimCardPrices ASCP
				INNER JOIN #AdminSimInvoiceTrans ASIT	ON	ASCP.SimCardID = ASIT.SimCardID
														AND	@InvoiceDate
																BETWEEN CONVERT(DATE, ASCP.FromDate)
																	AND CONVERT(DATE, ASCP.ToDate)
		WHERE ASIT.InvoiceID = @ID

		UPDATE ASIT
			SET MaxCompanyAmount				= ISNULL(MaxCompanyAmount, 0)				,
				MainCurrencyMaxCompanyAmount	= ISNULL(MainCurrencyMaxCompanyAmount, 0)
			FROM #AdminSimInvoiceTrans ASIT
		WHERE ASIT.InvoiceID = @ID

		INSERT INTO AdminSimInvoiceTrans
			(	CompanyID					, InvoiceID								,
				VendID						, SimAccountID							,
				LastInvoiceDate				, InvoiceDate							,
				DescriptionEn				, DescriptionAr							, 
				Amount						, TaxAmount								, NetTotalAfterTax							,
				CompanyAmount				, CompanyTaxAmount						, CompanyNetTotalAfterTax					,
                EmployeeAmount				, EmployeeTaxAmount						, EmployeeNetTotalAfterTax					,
				CurrencyID					, MainCurrencyID						, ExchangeRate								,
				MainCurrencyAmount			, MainCurrencyNetTotalAfterTax			, MainCurrencyCompanyAmount					,
				MainCurrencyEmployeeAmount	, MainCurrencyCompanyNetTotalAfterTax	, MainCurrencyEmployeeNetTotalAfterTax		,
				Note						)
		SELECT	@CompanyID					, @ID									,
				ASIT.VendID					, ASIT.SimAccountID						,
				NULL						, NULL									,
				ASIT.DescriptionEn			, ASIT.DescriptionAr					, 
				0							, 0										, 0											,
				0							, 0										, 0											,
                0							, 0										, 0											,
				@CurrencyID					, @MainCurrencyID						, 1											,
				0							, 0										, 0											,
				0							, 0										, 0											,
				''
			FROM #AdminSimInvoiceTrans ASIT
		WHERE InvoiceID = @ID
		GROUP BY ASIT.VendID , ASIT.SimAccountID , ASIT.DescriptionEn , ASIT.DescriptionAr
		ORDER BY SimAccountID

		INSERT INTO AdminSimInvoiceTransDetails
			(	CompanyID						, InvoiceID										, 
				VendID							, SimAccountID									, SimAccountCode							,
				SimCardID						, SimCardCode									, SimCardSN									, 
				SimCardStatusID					, SimCardInstallStatusID						, SimPackageID								,
				DescriptionEn					, DescriptionAr									, LastInvoiceDate							,
				EmpID							, OrgID											, ProjectID									,
				MaxCompanyAmount				, MainCurrencyMaxCompanyAmount					,
				Amount							, InclusiveTax									, ManualTaxCalculation						,
				TaxAmount						, NetTotalAfterTax								, 
				CompanyAmount					, CompanyTaxAmount								, CompanyNetTotalAfterTax					,
                EmployeeAmount					, EmployeeTaxAmount								, EmployeeNetTotalAfterTax					,
				CurrencyID						, MainCurrencyID								, ExchangeRate								,
				MainCurrencyAmount				, MainCurrencyNetTotalAfterTax					, MainCurrencyCompanyAmount					,
				MainCurrencyEmployeeAmount		, MainCurrencyCompanyNetTotalAfterTax			, MainCurrencyEmployeeNetTotalAfterTax		,
				IgnoreMaximumCompanyAmount		, EmpTransID									, Note										,
				InvoiceTransID
			)
		SELECT	@CompanyID						, @ID											, 
				SIT.VendID						, SC.SimAccountID								, SC.SimAccountCode							,
				SC.SimCardID					, SC.SimCardCode								, SC.SimCardSN								,
				SC.SimCardStatusID				, SC.SimCardInstallStatusID						, SC.SimPackageID							, 
				SC.DescriptionEn				, SC.DescriptionAr								, SC.LastInvoiceDate						,
				SC.EmpID						, SC.OrgID										, NULL										,
				ISNULL(ASIT.MaxCompanyAmount, 0), ISNULL(ASIT.MainCurrencyMaxCompanyAmount, 0)	,
				0								, 0												, 0											, 
				0								, 0												,
				0								, 0												, 0											, 
                0								, 0												, 0											, 
				@CurrencyID						, @MainCurrencyID								, 0											, 
				0								, 0												, 0											,
				0								, 0												, 0											, 
				0								, NULL											, NULL										,
				SIT.ID
			FROM AdminSimInvoiceTrans SIT
				INNER JOIN #AdminSimInvoiceTrans	ASIT	ON	ASIT.SimAccountID	= SIT.SimAccountID
				INNER JOIN #AdminSimCards			SC		ON	SC.SimCardID		= ASIT.SimCardID
		WHERE SIT.InvoiceID = @ID
		ORDER BY SimAccountID , SimCardID

		UPDATE ASITD
			SET ASITD.Amount						= ISNULL(Imp.Amount, 0)																		,
				ASITD.MaxCompanyAmount				= IIF(Imp.MaxCompanyAmount = 0 , ISNULL(ASITD.MaxCompanyAmount, 0) , Imp.MaxCompanyAmount )	,
				ASITD.IgnoreMaximumCompanyAmount	= ISNULL(Imp.IgnoreMaximumCompanyAmount, 0)
			FROM AdminSimInvoiceTransDetailsImport Imp
				INNER JOIN AdminSimInvoiceTransDetails ASITD	ON	Imp.SimCardID = ASITD.SimCardID
		WHERE ASITD.InvoiceID = @ID

		UPDATE AdminSimInvoiceTransDetails
			SET MainCurrencyMaxCompanyAmount = DBO.Currency_GetRoundedValue(MaxCompanyAmount * @ExchangeRate , @MainCurrencyID, -1)
		WHERE InvoiceID	= @ID

		UPDATE IMP
			SET Imp.ValidateCheck	= 0		,
				Imp.ValidateNote	= ValidateNote	+ ' the sim account is not defined in details'	+ CHAR(13) + CHAR(10)	
			FROM AdminSimInvoiceTransDetailsImport Imp
		WHERE Imp.InvoiceID = @ID
		  AND NOT EXISTS (SELECT 1
							FROM AdminSimInvoiceTransDetails D
								WHERE D.SimAccountID	= Imp.SimAccountID 
								  AND D.InvoiceID		= @ID )
		
		UPDATE IMP
			SET Imp.ValidateCheck	= 0		,
				Imp.ValidateNote	= ValidateNote	+ ' the sim card is not defined in details'	+ CHAR(13) + CHAR(10)	
			FROM AdminSimInvoiceTransDetailsImport Imp
		WHERE Imp.InvoiceID = @ID
		  AND NOT EXISTS (SELECT 1
							FROM AdminSimInvoiceTransDetails D
								WHERE D.SimCardID	= Imp.SimCardID 
								  AND D.InvoiceID	= @ID )

		UPDATE SIT
			SET SIT.PaymentTermID			= VT.PaymentTermID			,
				SIT.VendPostingProfileID	= VT.VendPostingProfileID	,
				SIT.TaxGroupID				= VT.TaxGroupID				,
				SIT.TaxExemptionNumber		= VT.TaxExemptionNumber
			FROM AdminSimInvoiceTrans SIT
					INNER JOIN VendTable VT ON VT.ID = SIT.VendID
		WHERE SIT.InvoiceID	= @ID

		UPDATE SIT
			SET SIT.LastInvoiceDate	= SA.LastInvoiceDate	,
				SIT.InvoiceDate		= @InvoiceDate
			FROM AdminSimInvoiceTrans SIT
					INNER JOIN AdminSimAccounts SA ON SA.ID = SIT.SimAccountID
		WHERE SIT.InvoiceID	= @ID

		UPDATE AdminSimInvoices
			SET InvoiceStatusID = 'Fetched'	,
				Vendors			= NULL		,
				SimCards		= NULL		,
				SimAccounts		= NULL		,
				SimPackages		= NULL
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimInvoices_Reject

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimInvoices_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvoiceStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE

	DECLARE @ID_Journal					INT					DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@TransID					INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@InvoiceStatusID	= InvoiceStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID IN('Created' , 'Fetched' , 'Requested')
	BEGIN
		
		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTrans'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTrans 
											WHERE InvoiceID = @ID)
		
		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails 
											WHERE InvoiceID = @ID)

		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'AdminSimInvoices'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		DELETE LedgerTaxTransactions
			WHERE ReferenceType		= 'AdminSimInvoices_Temp'
			  AND ReferenceRecordID	= @ID

		DELETE LedgerTaxTransactions
			WHERE ReferenceType		= 'AdminSimInvoices'
			  AND ReferenceRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		DELETE AdminSimInvoiceTransDetails
			WHERE InvoiceID = @ID

		DELETE AdminSimInvoiceTrans
			WHERE InvoiceID = @ID

		UPDATE AdminSimInvoices
			SET InvoiceStatusID	= 'Rejected'	,
				PostedUser		= @UserID		,
				POstedDate		= GetDate()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Created or Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مُنشأة او مسحوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimInvoices_ReturnBeginStep

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimInvoices_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvoiceStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE

	DECLARE @ID_Journal					INT					DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@TransID					INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@InvoiceStatusID	= InvoiceStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM AdminSimInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Requested'
	BEGIN
		
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'AdminSimInvoices'
			  AND MainReferenceTableRecordID	= @ID
			  AND LinkedTable					NOT IN('AdminSimInvoices' , 'AdminSimInvoiceTrans','AdminSimInvoiceTransDetails')

		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTrans'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTrans 
											WHERE InvoiceID = @ID)
		
		DELETE Dimensions
			WHERE LinkedTable		= 'AdminSimInvoiceTransDetails'
			  AND LinkedRecordID	IN (SELECT ID FROM AdminSimInvoiceTransDetails 
											WHERE InvoiceID = @ID)

		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'AdminSimInvoices'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		DELETE LedgerTaxTransactions
			WHERE ReferenceType		= 'AdminSimInvoices_Temp'
			  AND ReferenceRecordID	= @ID

		DELETE LedgerTaxTransactions
			WHERE ReferenceType		= 'AdminSimInvoices'
			  AND ReferenceRecordID	= @ID

		UPDATE AdminSimInvoices
			SET InvoiceStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimInvoicesDimensionsRpt_Create

CREATE PROCEDURE[dbo].[AdminSimInvoicesDimensionsRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate									DATE

	DECLARE	@Employees							VARCHAR(MAX)		
	DECLARE @EmployeesDescriptionEn				VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr					VARCHAR(MAX)

	DECLARE	@Vendors							VARCHAR(250)		
	DECLARE @VendorsDescriptionEn				VARCHAR(MAX)		DECLARE @VendorsDescriptionAr					VARCHAR(MAX)

	DECLARE	@Companies							VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr					VARCHAR(MAX)

	DECLARE	@Projects							VARCHAR(250)		
	DECLARE @ProjectsDescriptionEn				VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr					VARCHAR(MAX)

	DECLARE	@Organizations						VARCHAR(250)		
	DECLARE @OrganizationsDescriptionEn			VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr				VARCHAR(MAX)
	
	DECLARE @RentAgreements						VARCHAR(250)
	DECLARE @RentAgreementsDescriptionEn		VARCHAR(MAX)		DECLARE @RentAgreementsDescriptionAr			VARCHAR(MAX)

	DECLARE	@SimPackages						VARCHAR(250)		
	DECLARE @SimPackagesDescriptionEn			VARCHAR(MAX)		DECLARE @SimPackagesDescriptionAr				VARCHAR(MAX)

	DECLARE	@SimInvoices						VARCHAR(250)		
	DECLARE @SimInvoicesDescriptionEn			VARCHAR(MAX)		DECLARE @SimInvoicesDescriptionAr				VARCHAR(MAX)

	DECLARE	@Sims								VARCHAR(250)		DECLARE	@SimAccountNumbers						VARCHAR(MAX)

	DECLARE @ExceededMaxCompAmount				BIT					DECLARE @ExceededMaxCompAmountAndIgnored		BIT

	SELECT	@PeriodRangeID						= PeriodRangeID								, 
			@FromDate							= FromDate									, @ToDate				= ToDate			,
			@Companies							= Companies									, @Employees			= Employees			, 
			@Vendors							= Vendors									, @Projects				= Projects			, 
			@Organizations						= Organizations								, @SimPackages			= SimPackages		, 
			@SimInvoices						= SimInvoices								, @Sims					= Sims				, 
			@ExceededMaxCompAmount				= ISNULL(ExceededMaxCompAmount,0)			, 
			@ExceededMaxCompAmountAndIgnored	= ISNULL(ExceededMaxCompAmountAndIgnored,0)	, @SimAccountNumbers	= SimAccountNumbers
		FROM AdminSimInvoicesDimensionsRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--1### @Companies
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

	--2### @Employees
	SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
		FROM HrEmpTable
	WHERE ISNULL(@Employees , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	= 1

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
													FROM #Employees
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @EmployeesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #Employees
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--### @Vendors
	SELECT @ID AS ID , ID AS VendID , DescriptionEn , DescriptionAr INTO #Vendors
		FROM VendTable
	WHERE ISNULL(@Vendors , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Vendors , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Vendors , '') = ''
	BEGIN
		SET @Vendors				= NULL
		SET @VendorsDescriptionEn = 'All'
		SET @VendorsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @VendorsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Vendors
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VendorsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Vendors
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

		--4### @Organizations
	SELECT @ID AS ID , ID AS OrgID , DescriptionEn , DescriptionAr INTO #Organizations
		FROM HrOrganizations
	WHERE ISNULL(@Organizations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Organizations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Organizations , '') = ''
	BEGIN
		
		SET @Organizations				= NULL
		SET @OrganizationsDescriptionEn = 'All'
		SET @OrganizationsDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @OrganizationsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #Organizations
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @OrganizationsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #Organizations
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--5### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
		AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID)) = 1
	
	IF ISNULL(@Projects , '') = ''
	BEGIN
		
		SET @Projects				= NULL
		SET @ProjectsDescriptionEn = 'All'
		SET @ProjectsDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ProjectsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Projects
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ProjectsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Projects
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--6### @SimPackages
	SELECT @ID AS ID , ID AS CardPackageID , DescriptionEn , DescriptionAr INTO #SimCardPackages
		FROM AdminSimCardPackages
	WHERE ISNULL(@SimPackages , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimPackages , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@SimPackages , '') = ''
	BEGIN
		SET	@SimPackages				= NULL
		SET @SimPackagesDescriptionEn	= 'All'
		SET @SimPackagesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @SimPackagesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SimCardPackages
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SimPackagesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SimCardPackages
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	--7### @SimInvoices
	SELECT @ID AS ID , ID AS InvoiceID , DescriptionEn , DescriptionAr INTO #SimInvoices
		FROM AdminSimInvoices
	WHERE ISNULL(@SimInvoices , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimInvoices , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@SimInvoices , '') = ''
	BEGIN
		SET	@SimInvoices				= NULL
		SET @SimInvoicesDescriptionEn	= 'All'
		SET @SimInvoicesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @SimInvoicesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SimInvoices
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SimInvoicesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SimInvoices
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--8 ### @Sims
	SELECT @ID AS ID , ID AS SimID INTO #SimCards
		FROM AdminSimCards
	WHERE ISNULL(@Sims , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimInvoices , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Sims , '') = ''
	BEGIN
		SET	@Sims	= NULL
	END
	--9### @SimAccountNumbers

	SELECT @ID AS ID , ID AS AccountID INTO #SimAccounts
		FROM AdminSimAccounts
	WHERE ISNULL(@SimAccountNumbers , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimAccountNumbers , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@SimAccountNumbers , '') = ''
	BEGIN
		SET	@SimAccountNumbers	= NULL
	END

	UPDATE AdminSimInvoicesDimensionsRpt
		SET CompanyID						= @CompanyID									,
			Companies						= @Companies									,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn						,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr						,
			Employees						= @Employees									,
			EmployeesDescriptionEn			= @EmployeesDescriptionEn						,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr						,
			Vendors							= @Vendors										,	
			VendorsDescriptionEn			= @VendorsDescriptionEn							,
			VendorsDescriptionAr			= @VendorsDescriptionAr							,
			Organizations					= @Organizations								,
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn					,
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr					,
			Projects						= @Projects										,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn						,
			ProjectsDescriptionAr			= @ProjectsDescriptionAr						,
			SimInvoices						= @SimInvoices									,
			SimPackages						= @SimPackages									,
			Sims							= @Sims											,
			ExceededMaxCompAmount			= ISNULL(@ExceededMaxCompAmount,0)				,
			ExceededMaxCompAmountAndIgnored	= ISNULL(@ExceededMaxCompAmountAndIgnored,0)	,
			FromDate						= @FromDate										,
			ToDate							= @ToDate				
	WHERE ID = @ID

	DELETE FROM AdminSimInvoicesDimensionsTemp
		WHERE RptID = @ID
	
	INSERT INTO AdminSimInvoicesDimensionsTemp
		(	CompanyID			, RptID						, SimID					, 
			EmpID				, EmpDescriptionEn			, EmpDescriptionAr		, 
			VendID				, VendDescriptionEn			, VendDescriptionAr		, 
			ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr	, 
			OrgID				, OrgDescriptionEn			, OrgDescriptionAr		, 
			SimPackageID		, PackageDescriptionEn		, PackageDescriptionAR	, 
			SimAccountNumID		, SimAccountNumber			, 
			SimServiceNumber	, CompanyAmount
		)
	SELECT	@CompanyID			, @ID						, SIM.ID				,
			ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
			VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
			P.ID				, P.DescriptionEn			, P.DescriptionAr		,
			ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
			SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
			SA.ID				, SA.DescriptionEn			,
			SIM.SimServiceNum	, SUM(SIT.CompanyAmount) * SUM(DI.AllocationPercentage) / 100	
		FROM AdminSimInvoices					SI
			INNER JOIN AdminSimInvoiceTrans	SIT ON SI.ID				= SIT.SimInvoicesID
			INNER JOIN AdminSimCards		SIM	ON SIT.SimID			= SIM.ID
			INNER JOIN AdminSimCardPackages	SMP	ON SIM.SimPackageID		= SMP.ID
			INNER JOIN AdminSimAccounts		SA	ON SIM.SimAccountID		= SA.ID
			INNER JOIN VendTable			VT	ON SIM.SimProviderID	= VT.ID
			LEFT JOIN HrEmpTable			ET	ON SIT.LastSimEmpID		= ET.ID
			LEFT JOIN HrOrganizations		ORG	ON SIT.LastSimOrgID		= ORG.ID
			LEFT JOIN Dimensions			DI	ON ET.ID				= DI.LinkedRecordID
													AND DI.LinkedTable	= 'HrEmpTable'
			
			LEFT JOIN ProjectTable			P	ON DI.ProjectID			= P.ID
	WHERE (@Companies								IS NULL
			OR ET.EmpCompanyID						IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE ID = @ID))
	  AND (@Employees								IS NULL
	  		OR ET.ID								IN (SELECT #Employees.EmpID					FROM #Employees			WHERE ID = @ID))
	  AND (@Organizations							IS NULL
	  		OR ORG.ID								IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects								IS NULL
	  		OR DI.ProjectID							IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@Vendors									IS NULL
	  		OR VT.ID								IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@SimInvoices								IS NULL
	  		OR SIT.SimInvoicesID					IN (SELECT #SimInvoices.InvoiceID			FROM #SimInvoices		WHERE ID = @ID))
	  AND (@SimPackages								IS NULL
	  		OR SIT.SimPackageID						IN (SELECT #SimCardPackages.CardPackageID	FROM #SimCardPackages	WHERE ID = @ID))
	  AND (@Sims									IS NULL
	  		OR SIM.ID								IN (SELECT #SimCards.SimID					FROM #SimCards			WHERE ID = @ID))
	  AND (@SimAccountNumbers						IS NULL
	  		OR SA.ID								IN (SELECT	#SimAccounts.AccountID			FROM #SimAccounts		WHERE ID = @ID))
	  AND SI.InvoiceStatusID						= 'Posted'
	  AND CONVERT(DATE , SI.InvoiceDate)			>= ISNULL(CONVERT(DATE , @FromDate	)	, CONVERT(DATE , SI.InvoiceDate))
	  AND CONVERT(DATE , SI.InvoiceDate)			<= ISNULL(CONVERT(DATE , @ToDate	)	, CONVERT(DATE , SI.InvoiceDate))	
	  AND (ISNULL(SIT.IgnoreMaximumCompanyAmount,0)	= 0
	  		AND SIT.Amount	> SIT.MaxCompanyAmount)
	  AND ISNULL(@ExceededMaxCompAmountAndIgnored,0) = 0
	GROUP BY	SIM.ID				,
				ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
				VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
				P.ID				, P.DescriptionEn			, P.DescriptionAr		,
				ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
				SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
				SA.ID				, SA.DescriptionEn			,
				SIM.SimServiceNum	


	INSERT INTO AdminSimInvoicesDimensionsTemp
		(	CompanyID			, RptID						, SimID					, 
			EmpID				, EmpDescriptionEn			, EmpDescriptionAr		, 
			VendID				, VendDescriptionEn			, VendDescriptionAr		, 
			ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr	, 
			OrgID				, OrgDescriptionEn			, OrgDescriptionAr		, 
			SimPackageID		, PackageDescriptionEn		, PackageDescriptionAR	, 
		--	InvoiceDescriptionEn, InvoiceDescriptionAr	, 
			SimAccountNumID		, SimAccountNumber			, 
			SimServiceNumber	, CompanyAmount
		)
	SELECT	@CompanyID			, @ID						, SIM.ID				,
			ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
			VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
			P.ID				, P.DescriptionEn			, P.DescriptionAr		,
			ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
			SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
			--SI.DescriptionEn	, SI.DescriptionAr			,
			SA.ID				, SA.DescriptionEn			,
			SIM.SimServiceNum	, SUM(SIT.CompanyAmount) * SUM(DI.AllocationPercentage) / 100	
		FROM AdminSimInvoices						SI
				INNER JOIN AdminSimInvoiceTrans	SIT ON SI.ID				= SIT.SimInvoicesID
				INNER JOIN AdminSimCards		SIM	ON SIT.SimID			= SIM.ID
				INNER JOIN AdminSimCardPackages	SMP	ON SIM.SimPackageID		= SMP.ID
				INNER JOIN AdminSimAccounts		SA	ON SIM.SimAccountID		= SA.ID
				INNER JOIN VendTable			VT	ON SIM.SimProviderID	= VT.ID
				LEFT JOIN HrEmpTable			ET	ON SIT.LastSimEmpID		= ET.ID
				LEFT JOIN Dimensions			DI	ON ET.ID				= DI.LinkedRecordID
														AND DI.LinkedTable	= 'HrEmpTable'
				LEFT JOIN HrOrganizations		ORG	ON DI.OrgID				= ORG.ID
				LEFT JOIN ProjectTable			P	ON DI.ProjectID			= P.ID
	WHERE (@Companies								IS NULL
			OR ET.EmpCompanyID						IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE ID = @ID))
	  AND (@Employees								IS NULL
	  		OR ET.ID								IN (SELECT #Employees.EmpID					FROM #Employees			WHERE ID = @ID))
	  AND (@Organizations							IS NULL
	  		OR ORG.ID								IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects								IS NULL
	  		OR DI.ProjectID							IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@Vendors									IS NULL
	  		OR VT.ID								IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@SimInvoices								IS NULL
	  		OR SIT.SimInvoicesID					IN (SELECT #SimInvoices.InvoiceID			FROM #SimInvoices		WHERE ID = @ID))
	  AND (@SimPackages								IS NULL
	  		OR SIT.SimPackageID						IN (SELECT #SimCardPackages.CardPackageID	FROM #SimCardPackages	WHERE ID = @ID))
	  AND (@Sims									IS NULL
	  		OR SIM.ID								IN (SELECT #SimCards.SimID					FROM #SimCards			WHERE ID = @ID))
	  AND (@SimAccountNumbers						IS NULL
	  		OR SA.ID								IN (SELECT	#SimAccounts.AccountID			FROM #SimAccounts		WHERE ID = @ID))
	  AND SI.InvoiceStatusID						= 'Posted'
	  AND CONVERT(DATE , SI.InvoiceDate)			>= ISNULL(CONVERT(DATE , @FromDate	)	, CONVERT(DATE , SI.InvoiceDate))
	  AND CONVERT(DATE , SI.InvoiceDate)			<= ISNULL(CONVERT(DATE , @ToDate	)	, CONVERT(DATE , SI.InvoiceDate))
	  AND SIT.LastSimEmpID							IS NULL
	  AND SIT.Amount								> SIT.MaxCompanyAmount
	 
	GROUP BY	SIM.ID				,
				ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
				VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
				P.ID				, P.DescriptionEn			, P.DescriptionAr		,
				ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
				SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
			--	SI.DescriptionEn	, SI.DescriptionAr			,
				SA.ID				, SA.DescriptionEn			,
				SIM.SimServiceNum	 

	INSERT INTO AdminSimInvoicesDimensionsTemp
		(	CompanyID			, RptID						, SimID					, 
			EmpID				, EmpDescriptionEn			, EmpDescriptionAr		, 
			VendID				, VendDescriptionEn			, VendDescriptionAr		, 
			ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr	, 
			OrgID				, OrgDescriptionEn			, OrgDescriptionAr		, 
			SimPackageID		, PackageDescriptionEn		, PackageDescriptionAR	, 
		--	InvoiceDescriptionEn, InvoiceDescriptionAr		, 
			SimAccountNumID		, SimAccountNumber			, 
			SimServiceNumber	, CompanyAmount 
		)
	SELECT	@CompanyID			, @ID						, SIM.ID				,
			ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
			VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
			P.ID				, P.DescriptionEn			, P.DescriptionAr		,
			ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
			SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
		--	SI.DescriptionEn	, SI.DescriptionAr			,
			SA.ID				, SA.DescriptionEn			,
			SIM.SimServiceNum	, SUM(SIT.CompanyAmount) * SUM(DI.AllocationPercentage) / 100	
		FROM AdminSimInvoices					SI
				INNER JOIN AdminSimInvoiceTrans	SIT ON SI.ID				= SIT.SimInvoicesID
				INNER JOIN AdminSimCards		SIM	ON SIT.SimID			= SIM.ID
				INNER JOIN AdminSimCardPackages	SMP	ON SIM.SimPackageID		= SMP.ID
				INNER JOIN AdminSimAccounts		SA	ON SIM.SimAccountID		= SA.ID
				INNER JOIN VendTable			VT	ON SIM.SimProviderID	= VT.ID
				LEFT JOIN HrEmpTable			ET	ON SIT.LastSimEmpID		= ET.ID
				LEFT JOIN Dimensions			DI	ON ET.ID				= DI.LinkedRecordID
														AND DI.LinkedTable	= 'HrEmpTable'
				LEFT JOIN HrOrganizations		ORG	ON DI.OrgID				= ORG.ID
				LEFT JOIN ProjectTable			P	ON DI.ProjectID			= P.ID
	WHERE (@Companies									IS NULL
			OR ET.EmpCompanyID							IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE ID = @ID))
	  AND (@Employees									IS NULL
	  		OR ET.ID									IN (SELECT #Employees.EmpID					FROM #Employees			WHERE ID = @ID))
	  AND (@Organizations								IS NULL
	  		OR ORG.ID									IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects									IS NULL
	  		OR DI.ProjectID								IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@Vendors										IS NULL
	  		OR VT.ID									IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@SimInvoices									IS NULL
	  		OR SIT.SimInvoicesID						IN (SELECT #SimInvoices.InvoiceID			FROM #SimInvoices		WHERE ID = @ID))
	  AND (@SimPackages									IS NULL
	  		OR SIT.SimPackageID							IN (SELECT #SimCardPackages.CardPackageID	FROM #SimCardPackages	WHERE ID = @ID))
	  AND (@Sims										IS NULL
	  		OR SIM.ID									IN (SELECT #SimCards.SimID					FROM #SimCards			WHERE ID = @ID))
	   AND (@SimAccountNumbers							IS NULL
	  		OR SA.ID									IN (SELECT	#SimAccounts.AccountID			FROM #SimAccounts		WHERE ID = @ID))
	  AND SI.InvoiceStatusID							= 'Posted'
	  AND CONVERT(DATE , SI.InvoiceDate)				>= ISNULL(CONVERT(DATE , @FromDate	)	, CONVERT(DATE , SI.InvoiceDate))
	  AND CONVERT(DATE , SI.InvoiceDate)				<= ISNULL(CONVERT(DATE , @ToDate	)	, CONVERT(DATE , SI.InvoiceDate))
	  AND (ISNULL(SIT.IgnoreMaximumCompanyAmount,0)		= 1
				AND SIT.Amount							> SIT.MaxCompanyAmount)
	GROUP BY	SIM.ID				,
				ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
				VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
				P.ID				, P.DescriptionEn			, P.DescriptionAr		,
				ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
				SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
				SA.ID				, SA.DescriptionEn			,
				SIM.SimServiceNum	
		  
END


-- SQL_STORED_PROCEDURE AdminSimInvoicesRpt_Create_BackUp

CREATE PROCEDURE[dbo].[AdminSimInvoicesRpt_Create_BackUp] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate									DATE

	DECLARE	@Employees							VARCHAR(MAX)		
	DECLARE @EmployeesDescriptionEn				VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr					VARCHAR(MAX)

	DECLARE	@Vendors							VARCHAR(250)		
	DECLARE @VendorsDescriptionEn				VARCHAR(MAX)		DECLARE @VendorsDescriptionAr					VARCHAR(MAX)

	DECLARE	@Companies							VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr					VARCHAR(MAX)

	DECLARE	@Projects							VARCHAR(250)		
	DECLARE @ProjectsDescriptionEn				VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr					VARCHAR(MAX)

	DECLARE	@Organizations						VARCHAR(250)		
	DECLARE @OrganizationsDescriptionEn			VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr				VARCHAR(MAX)
	
	DECLARE @RentAgreements						VARCHAR(250)
	DECLARE @RentAgreementsDescriptionEn		VARCHAR(MAX)		DECLARE @RentAgreementsDescriptionAr			VARCHAR(MAX)

	DECLARE	@SimPackages						VARCHAR(250)		
	DECLARE @SimPackagesDescriptionEn			VARCHAR(MAX)		DECLARE @SimPackagesDescriptionAr				VARCHAR(MAX)

	DECLARE	@SimInvoices						VARCHAR(250)		
	DECLARE @SimInvoicesDescriptionEn			VARCHAR(MAX)		DECLARE @SimInvoicesDescriptionAr				VARCHAR(MAX)

	DECLARE	@Sims								VARCHAR(250)		DECLARE	@SimAccountNumbers						VARCHAR(250)

	DECLARE @ExceededMaxCompAmount				BIT					DECLARE @ExceededMaxCompAmountAndIgnored		BIT

	SELECT	@PeriodRangeID						= PeriodRangeID								, 
			@FromDate							= FromDate									, @ToDate				= ToDate			,
			@Companies							= Companies									, @Employees			= Employees			, 
			@Vendors							= Vendors									, @Projects				= Projects			, 
			@Organizations						= Organizations								, @SimPackages			= SimPackages		, 
			@SimInvoices						= SimInvoices								, @Sims					= Sims				, 
			@ExceededMaxCompAmount				= ISNULL(ExceededMaxCompAmount,0)			, 
			@ExceededMaxCompAmountAndIgnored	= ISNULL(ExceededMaxCompAmountAndIgnored,0)	, @SimAccountNumbers	= SimAccountNumbers
		FROM AdminSimInvoicesRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--1### @Companies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE ISNULL(@Companies , '')												<>''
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

	--2### @Employees
	SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
		FROM HrEmpTable
	WHERE ISNULL(@Employees , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	= 1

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
													FROM #Employees
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @EmployeesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #Employees
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--### @Vendors
	SELECT @ID AS ID , ID AS VendID , DescriptionEn , DescriptionAr INTO #Vendors
		FROM VendTable
	WHERE ISNULL(@Vendors , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Vendors , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Vendors , '') = ''
	BEGIN
		SET @Vendors				= NULL
		SET @VendorsDescriptionEn = 'All'
		SET @VendorsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @VendorsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Vendors
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VendorsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Vendors
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

		--4### @Organizations
	SELECT @ID AS ID , ID AS OrgID , DescriptionEn , DescriptionAr INTO #Organizations
		FROM HrOrganizations
	WHERE ISNULL(@Organizations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Organizations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Organizations , '') = ''
	BEGIN
		
		SET @Organizations				= NULL
		SET @OrganizationsDescriptionEn = 'All'
		SET @OrganizationsDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @OrganizationsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #Organizations
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @OrganizationsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #Organizations
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--5### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
		AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID)) = 1
	
	IF ISNULL(@Projects , '') = ''
	BEGIN
		
		SET @Projects				= NULL
		SET @ProjectsDescriptionEn = 'All'
		SET @ProjectsDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ProjectsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Projects
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ProjectsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Projects
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @SimPackages
	SELECT @ID AS ID , ID AS CardPackageID , DescriptionEn , DescriptionAr INTO #SimCardPackages
		FROM AdminSimCardPackages
	WHERE ISNULL(@SimPackages , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimPackages , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@SimPackages , '') = ''
	BEGIN
		SET	@SimPackages				= NULL
		SET @SimPackagesDescriptionEn	= 'All'
		SET @SimPackagesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @SimPackagesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SimCardPackages
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SimPackagesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SimCardPackages
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	--### @SimInvoices
	SELECT @ID AS ID , ID AS InvoiceID , DescriptionEn , DescriptionAr INTO #SimInvoices
		FROM AdminSimInvoices
	WHERE ISNULL(@SimInvoices , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimInvoices , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@SimInvoices , '') = ''
	BEGIN
		SET	@SimInvoices				= NULL
		SET @SimInvoicesDescriptionEn	= 'All'
		SET @SimInvoicesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @SimInvoicesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SimInvoices
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SimInvoicesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SimInvoices
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @Sims
	SELECT @ID AS ID , ID AS SimID INTO #SimCards
		FROM AdminSimCards
	WHERE ISNULL(@Sims , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimInvoices , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Sims , '') = ''
	BEGIN
		SET	@Sims	= NULL
	END

	--### @Sims
	SELECT @ID AS ID , ID AS AccountID INTO #SimAccounts
		FROM AdminSimAccounts
	WHERE ISNULL(@SimAccountNumbers , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SimAccountNumbers , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@SimAccountNumbers , '') = ''
	BEGIN
		SET	@SimAccountNumbers	= NULL
	END

	UPDATE AdminSimInvoicesRpt
		SET CompanyID						= @CompanyID									,
			Companies						= @Companies									,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn						,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr						,
			Employees						= @Employees									,
			EmployeesDescriptionEn			= @EmployeesDescriptionEn						,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr						,
			Vendors							= @Vendors										,	
			VendorsDescriptionEn			= @VendorsDescriptionEn							,
			VendorsDescriptionAr			= @VendorsDescriptionAr							,
			Organizations					= @Organizations								,
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn					,
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr					,
			Projects						= @Projects										,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn						,
			ProjectsDescriptionAr			= @ProjectsDescriptionAr						,
			SimInvoices						= @SimInvoices									,
			SimPackages						= @SimPackages									,
			Sims							= @Sims											,
			ExceededMaxCompAmount			= ISNULL(@ExceededMaxCompAmount,0)				,
			ExceededMaxCompAmountAndIgnored	= ISNULL(@ExceededMaxCompAmountAndIgnored,0)	,
			FromDate						= @FromDate										,
			ToDate							= @ToDate				
	WHERE ID = @ID

	DELETE FROM AdminSimInvoiceTemp
		WHERE RptID = @ID
	
	INSERT INTO AdminSimInvoiceTemp
		(	CompanyID			, RptID						, Date					, SimID					, 
			EmpID				, EmpDescriptionEn			, EmpDescriptionAr		, 
			VendID				, VendDescriptionEn			, VendDescriptionAr		, 
			ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr	, 
			OrgID				, OrgDescriptionEn			, OrgDescriptionAr		, 
			SimPackageID		, PackageDescriptionEn		, PackageDescriptionAR	, 
		--	SimInvoiceID		, InvoiceDescriptionEn		, InvoiceDescriptionAr	, 
			SimAccountNumID		, SimAccountNumber			, 
			SimServiceNumber	, CompanyAmountBeforeTax
		)
	SELECT	@CompanyID			, @ID						, NULL					, SIM.ID		,
			ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
			VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
			P.ID				, P.DescriptionEn			, P.DescriptionAr		,
			ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
			SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
		--	SI.ID				, SI.DescriptionEn			, SI.DescriptionAr		,
			SA.ID				, SA.Description			,
			SIM.SimServiceNum	, SUM(SIT.CompanyAmount) * SUM(DI.AllocationPercentage) / 100	
		FROM AdminSimInvoices					SI
			INNER JOIN AdminSimInvoiceTrans	SIT ON SI.ID				= SIT.SimInvoicesID
			INNER JOIN AdminSimCards		SIM	ON SIT.SimID			= SIM.ID
			INNER JOIN AdminSimCardPackages	SMP	ON SIM.SimPackageID		= SMP.ID
			INNER JOIN AdminSimAccounts		SA	ON SIM.SimAccountNumID	= SA.ID
			INNER JOIN VendTable			VT	ON SIM.SimProviderID	= VT.ID
			LEFT JOIN HrEmpTable			ET	ON SIT.LastSimEmpID		= ET.ID
			LEFT JOIN HrOrganizations		ORG	ON SIT.LastSimOrgID		= ORG.ID
			LEFT JOIN Dimensions			DI	ON ET.ID				= DI.LinkedRecordID
													AND DI.LinkedTable	= 'HrEmpTable'
			
			LEFT JOIN ProjectTable			P	ON DI.ProjectID			= P.ID
	WHERE (@Companies								IS NULL
			OR ET.EmpCompanyID						IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE ID = @ID))
	  AND (@Employees								IS NULL
	  		OR ET.ID								IN (SELECT #Employees.EmpID					FROM #Employees			WHERE ID = @ID))
	  AND (@Organizations							IS NULL
	  		OR ORG.ID								IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects								IS NULL
	  		OR DI.ProjectID							IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@Vendors									IS NULL
	  		OR VT.ID								IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@SimInvoices								IS NULL
	  		OR SIT.SimInvoicesID					IN (SELECT #SimInvoices.InvoiceID			FROM #SimInvoices		WHERE ID = @ID))
	  AND (@SimPackages								IS NULL
	  		OR SIT.SimPackageID						IN (SELECT #SimCardPackages.CardPackageID	FROM #SimCardPackages	WHERE ID = @ID))
	  AND (@Sims									IS NULL
	  		OR SIM.ID								IN (SELECT #SimCards.SimID					FROM #SimCards			WHERE ID = @ID))
	  AND SI.InvoiceStatusID						= 'Posted'
	  AND CONVERT(DATE , SI.InvoiceDateFrom)		>= ISNULL(CONVERT(DATE , @FromDate	)	, CONVERT(DATE , SI.InvoiceDateFrom))
	  AND CONVERT(DATE , SI.InvoiceDateTo)			<= ISNULL(CONVERT(DATE , @ToDate	)	, CONVERT(DATE , SI.InvoiceDateTo))	
	  AND (ISNULL(SIT.IgnoreMaximumCompanyAmount,0)	= 1
	  		AND SIT.Amount	< SIT.MaxCompanyAmount)
	  AND ISNULL(@ExceededMaxCompAmountAndIgnored,0) = 1
	GROUP BY	SIM.ID				,
				ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
				VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
				P.ID				, P.DescriptionEn			, P.DescriptionAr		,
				ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
				SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
			--	SI.ID				, SI.DescriptionEn			, SI.DescriptionAr		,
				SA.ID				, SA.Description			,
				SIM.SimServiceNum	


	INSERT INTO AdminSimInvoiceTemp
		(	CompanyID			, RptID						, Date					, SimID					, 
			EmpID				, EmpDescriptionEn			, EmpDescriptionAr		, 
			VendID				, VendDescriptionEn			, VendDescriptionAr		, 
			ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr	, 
			OrgID				, OrgDescriptionEn			, OrgDescriptionAr		, 
			SimPackageID		, PackageDescriptionEn		, PackageDescriptionAR	, 
		--	InvoiceDescriptionEn, InvoiceDescriptionAr	, 
			SimAccountNumID		, SimAccountNumber			, 
			SimServiceNumber	, CompanyAmountBeforeTax
		)
	SELECT	@CompanyID			, @ID						, NULL					, SIM.ID		,
			ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
			VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
			P.ID				, P.DescriptionEn			, P.DescriptionAr		,
			ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
			SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
			--SI.DescriptionEn	, SI.DescriptionAr			,
			SA.ID				, SA.Description			,
			SIM.SimServiceNum	, SUM(SIT.CompanyAmount) * SUM(DI.AllocationPercentage) / 100	
		FROM AdminSimInvoices						SI
				INNER JOIN AdminSimInvoiceTrans	SIT ON SI.ID				= SIT.SimInvoicesID
				INNER JOIN AdminSimCards		SIM	ON SIT.SimID			= SIM.ID
				INNER JOIN AdminSimCardPackages	SMP	ON SIM.SimPackageID		= SMP.ID
				INNER JOIN AdminSimAccounts		SA	ON SIM.SimAccountNumID	= SA.ID
				INNER JOIN VendTable			VT	ON SIM.SimProviderID	= VT.ID
				LEFT JOIN HrEmpTable			ET	ON SIT.LastSimEmpID		= ET.ID
				LEFT JOIN Dimensions			DI	ON ET.ID				= DI.LinkedRecordID
														AND DI.LinkedTable	= 'HrEmpTable'
				LEFT JOIN HrOrganizations		ORG	ON DI.OrgID				= ORG.ID
				LEFT JOIN ProjectTable			P	ON DI.ProjectID			= P.ID
	WHERE (@Companies								IS NULL
			OR ET.EmpCompanyID						IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE ID = @ID))
	  AND (@Employees								IS NULL
	  		OR ET.ID								IN (SELECT #Employees.EmpID					FROM #Employees			WHERE ID = @ID))
	  AND (@Organizations							IS NULL
	  		OR ORG.ID								IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects								IS NULL
	  		OR DI.ProjectID							IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@Vendors									IS NULL
	  		OR VT.ID								IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@SimInvoices								IS NULL
	  		OR SIT.SimInvoicesID					IN (SELECT #SimInvoices.InvoiceID			FROM #SimInvoices		WHERE ID = @ID))
	  AND (@SimPackages								IS NULL
	  		OR SIT.SimPackageID						IN (SELECT #SimCardPackages.CardPackageID	FROM #SimCardPackages	WHERE ID = @ID))
	  AND (@Sims									IS NULL
	  		OR SIM.ID								IN (SELECT #SimCards.SimID					FROM #SimCards			WHERE ID = @ID))
	  AND SI.InvoiceStatusID						= 'Posted'
	  AND CONVERT(DATE , SI.InvoiceDateFrom)		>= ISNULL(CONVERT(DATE , @FromDate	)	, CONVERT(DATE , SI.InvoiceDateFrom))
	  AND CONVERT(DATE , SI.InvoiceDateTo)			<= ISNULL(CONVERT(DATE , @ToDate	)	, CONVERT(DATE , SI.InvoiceDateTo))
	  AND SIT.LastSimEmpID							IS NULL
	  AND SIT.Amount								< SIT.MaxCompanyAmount
	  AND ISNULL(@ExceededMaxCompAmount,0)			= 1
	GROUP BY	SIM.ID				,
				ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
				VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
				P.ID				, P.DescriptionEn			, P.DescriptionAr		,
				ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
				SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
			--	SI.DescriptionEn	, SI.DescriptionAr		,
				SA.ID				, SA.Description			,
				SIM.SimServiceNum	 

	INSERT INTO AdminSimInvoiceTemp
		(	CompanyID			, RptID						, Date					, SimID					, 
			EmpID				, EmpDescriptionEn			, EmpDescriptionAr		, 
			VendID				, VendDescriptionEn			, VendDescriptionAr		, 
			ProjectID			, ProjectDescriptionEn		, ProjectDescriptionAr	, 
			OrgID				, OrgDescriptionEn			, OrgDescriptionAr		, 
			SimPackageID		, PackageDescriptionEn		, PackageDescriptionAR	, 
		--	InvoiceDescriptionEn, InvoiceDescriptionAr		, 
			SimAccountNumID		, SimAccountNumber			, 
			SimServiceNumber	, CompanyAmountBeforeTax
		)
	SELECT	@CompanyID			, @ID						, NULL					, SIM.ID		,
			ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
			VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
			P.ID				, P.DescriptionEn			, P.DescriptionAr		,
			ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
			SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
		--	SI.DescriptionEn	, SI.DescriptionAr			,
			SA.ID				, SA.Description			,
			SIM.SimServiceNum	, SUM(SIT.CompanyAmount) * SUM(DI.AllocationPercentage) / 100	
		FROM AdminSimInvoices					SI
				INNER JOIN AdminSimInvoiceTrans	SIT ON SI.ID				= SIT.SimInvoicesID
				INNER JOIN AdminSimCards		SIM	ON SIT.SimID			= SIM.ID
				INNER JOIN AdminSimCardPackages	SMP	ON SIM.SimPackageID		= SMP.ID
				INNER JOIN AdminSimAccounts		SA	ON SIM.SimAccountNumID	= SA.ID
				INNER JOIN VendTable			VT	ON SIM.SimProviderID	= VT.ID
				LEFT JOIN HrEmpTable			ET	ON SIT.LastSimEmpID		= ET.ID
				LEFT JOIN Dimensions			DI	ON ET.ID				= DI.LinkedRecordID
														AND DI.LinkedTable	= 'HrEmpTable'
				LEFT JOIN HrOrganizations		ORG	ON DI.OrgID				= ORG.ID
				LEFT JOIN ProjectTable			P	ON DI.ProjectID			= P.ID
	WHERE (@Companies									IS NULL
			OR ET.EmpCompanyID							IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE ID = @ID))
	  AND (@Employees									IS NULL
	  		OR ET.ID									IN (SELECT #Employees.EmpID					FROM #Employees			WHERE ID = @ID))
	  AND (@Organizations								IS NULL
	  		OR ORG.ID									IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects									IS NULL
	  		OR DI.ProjectID								IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@Vendors										IS NULL
	  		OR VT.ID									IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@SimInvoices									IS NULL
	  		OR SIT.SimInvoicesID						IN (SELECT #SimInvoices.InvoiceID			FROM #SimInvoices		WHERE ID = @ID))
	  AND (@SimPackages									IS NULL
	  		OR SIT.SimPackageID							IN (SELECT #SimCardPackages.CardPackageID	FROM #SimCardPackages	WHERE ID = @ID))
	  AND (@Sims										IS NULL
	  		OR SIM.ID									IN (SELECT #SimCards.SimID					FROM #SimCards			WHERE ID = @ID))
	  AND SI.InvoiceStatusID							= 'Posted'
	  AND CONVERT(DATE , SI.InvoiceDateFrom)			>= ISNULL(CONVERT(DATE , @FromDate	)	, CONVERT(DATE , SI.InvoiceDateFrom))
	  AND CONVERT(DATE , SI.InvoiceDateTo)				<= ISNULL(CONVERT(DATE , @ToDate	)	, CONVERT(DATE , SI.InvoiceDateTo))
	  AND ISNULL(@ExceededMaxCompAmount,0)				= 0 
	  AND ISNULL(@ExceededMaxCompAmountAndIgnored,0)	= 0
	GROUP BY	SIM.ID				,
				ET.ID				, ET.FamilyNameEn			, ET.FamilyNameAr		,
				VT.ID				, VT.DescriptionEn			, VT.DescriptionAr		,
				P.ID				, P.DescriptionEn			, P.DescriptionAr		,
				ORG.ID				, ORG.DescriptionEn			, ORG.DescriptionAr		,
				SMP.ID				, SMP.DescriptionEn			, SMP.DescriptionAr		,
			--	SI.DescriptionEn	, SI.DescriptionAr		,
				SA.ID				, SA.Description			,
				SIM.SimServiceNum	
		  
END


-- SQL_STORED_PROCEDURE AdminSimInvoiceTrans_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE  [dbo].[AdminSimInvoiceTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @LastSimEmpID							INT						DECLARE @LastSimOrgID							INT
	DECLARE @InvoiceID								INT	

	DECLARE @TaxGroupID								INT
	DECLARE @InclusiveTax							BIT						DECLARE @ManualTaxCalculation					BIT

	DECLARE @MaxCompanyAmount						DECIMAL(18,6)			
	DECLARE @Amount									DECIMAL(18,6)			DECLARE @MainCurrencyAmount						DECIMAL(18,6)
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @TaxAmount								DECIMAL(18,6)			DECLARE	@MainCurrencyTaxAmount					DECIMAL(18,6)

	DECLARE @EmployeeAmount							DECIMAL(18,6)			DECLARE @CompanyAmount							DECIMAL(18,6)
	DECLARE @CompanyTaxAmount						DECIMAL(18,6)			DECLARE @EmployeeTaxAmount						DECIMAL(18,6)
	
	DECLARE @CompanyNetTotalAfterTax				DECIMAL(18,6)			DECLARE @EmployeeNetTotalAfterTax				DECIMAL(18,6)
	DECLARE @MainCurrencyEmployeeAmount				DECIMAL(18,6)			DECLARE @MainCurrencyCompanyAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyCompanyNetTotalAfterTax	DECIMAL(18,6)			DECLARE @MainCurrencyEmployeeNetTotalAfterTax	DECIMAL(18,6)

	DECLARE @IgnoreMaximumCompanyAmount				BIT

	DECLARE @CurrencyID								VARCHAR(4)				DECLARE @MainCurrencyID							VARCHAR(4)
	DECLARE @ExchangeRate							INT

	DECLARE @TransID								INT
	DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@InvoiceID					= InvoiceID							, @Amount				= ISNULL(Amount, 0)				,
			@TaxAmount					= ISNULL(TaxAmount, 0)				, @NetTotalAfterTax		= ISNULL(NetTotalAfterTax, 0)	,
			@CompanyTaxAmount			= ISNULL(CompanyTaxAmount, 0)		,
			@CurrencyID					= CurrencyID						,
			@MainCurrencyID				= MainCurrencyID					, @ExchangeRate			= ExchangeRate
		FROM AdminSimInvoiceTrans
	WHERE ID = @ID

	UPDATE AdminSimInvoiceTransDetails
		SET CurrencyID		= @CurrencyID	,
			ExchangeRate	= @ExchangeRate
	WHERE InvoiceTransID = @ID

	DECLARE AdminSimInvoiceTransDetails CURSOR FOR
		SELECT ID
			FROM AdminSimInvoiceTransDetails
				WHERE InvoiceTransID = @ID

	OPEN AdminSimInvoiceTransDetails
	FETCH NEXT FROM AdminSimInvoiceTransDetails INTO @TransID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		EXECUTE AdminSimInvoiceTransDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID

		FETCH NEXT FROM AdminSimInvoiceTransDetails INTO @TransID 

	END
	CLOSE AdminSimInvoiceTransDetails
	DEALLOCATE AdminSimInvoiceTransDetails

	SELECT	@Amount									= SUM(Amount								)	,
			@TaxAmount								= SUM(TaxAmount								)	,
			@NetTotalAfterTax						= SUM(NetTotalAfterTax						)	,
			@MainCurrencyAmount						= SUM(MainCurrencyAmount					)	,
			@MainCurrencyTaxAmount					= SUM(MainCurrencyTaxAmount					)	,
			@MainCurrencyNetTotalAfterTax			= SUM(MainCurrencyNetTotalAfterTax			)	,
			@CompanyAmount							= SUM(CompanyAmount							)	,
			@CompanyTaxAmount						= SUM(CompanyTaxAmount						)	,
			@CompanyNetTotalAfterTax				= SUM(CompanyNetTotalAfterTax				)	,
			@EmployeeAmount							= SUM(EmployeeAmount						)	,
			@EmployeeTaxAmount						= SUM(EmployeeTaxAmount						)	,
			@EmployeeNetTotalAfterTax				= SUM(EmployeeNetTotalAfterTax				)	,
			@MainCurrencyCompanyAmount				= SUM(MainCurrencyCompanyAmount				)	,
			@MainCurrencyEmployeeAmount				= SUM(MainCurrencyEmployeeAmount			)	,
			@MainCurrencyCompanyNetTotalAfterTax	= SUM(MainCurrencyCompanyNetTotalAfterTax	)	,
			@MainCurrencyEmployeeNetTotalAfterTax	= SUM(MainCurrencyEmployeeNetTotalAfterTax	)
		FROM AdminSimInvoiceTransDetails
	WHERE InvoiceTransID = @ID

	SET @Amount									= DBO.Currency_GetRoundedValue(@Amount									, @CurrencyID, -1)
	SET @TaxAmount								= DBO.Currency_GetRoundedValue(@TaxAmount								, @CurrencyID, -1)
	SET @NetTotalAfterTax						= DBO.Currency_GetRoundedValue(@NetTotalAfterTax						, @CurrencyID, -1)
	SET @CompanyAmount							= DBO.Currency_GetRoundedValue(@CompanyAmount							, @CurrencyID, -1)
	SET @CompanyTaxAmount						= DBO.Currency_GetRoundedValue(@CompanyTaxAmount						, @CurrencyID, -1)
	SET @CompanyNetTotalAfterTax				= DBO.Currency_GetRoundedValue(@CompanyNetTotalAfterTax					, @CurrencyID, -1)
	SET @EmployeeAmount							= DBO.Currency_GetRoundedValue(@EmployeeAmount							, @CurrencyID, -1)
	SET @EmployeeTaxAmount						= DBO.Currency_GetRoundedValue(@EmployeeTaxAmount						, @CurrencyID, -1)
	SET @EmployeeNetTotalAfterTax				= DBO.Currency_GetRoundedValue(@EmployeeNetTotalAfterTax				, @CurrencyID, -1)

	SET @MainCurrencyAmount						= DBO.Currency_GetRoundedValue(@MainCurrencyAmount						, @MainCurrencyID, -1)
	SET @MainCurrencyTaxAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount					, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterTax			= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax			, @MainCurrencyID, -1)
	SET @MainCurrencyCompanyAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyCompanyAmount				, @MainCurrencyID, -1)
	SET @MainCurrencyCompanyNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@MainCurrencyCompanyNetTotalAfterTax		, @MainCurrencyID, -1)
	SET @MainCurrencyEmployeeAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyEmployeeAmount				, @MainCurrencyID, -1)
	SET @MainCurrencyEmployeeNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@MainCurrencyEmployeeNetTotalAfterTax	, @MainCurrencyID, -1)

	UPDATE AdminSimInvoiceTrans
		SET	Amount									= ISNULL(@Amount								, 0 )	,
			TaxAmount								= ISNULL(@TaxAmount								, 0 )	,
			NetTotalAfterTax						= ISNULL(@NetTotalAfterTax						, 0 )	,
			MainCurrencyAmount						= ISNULL(@MainCurrencyAmount					, 0 )	,
			MainCurrencyTaxAmount					= ISNULL(@MainCurrencyTaxAmount					, 0 )	,
			MainCurrencyNetTotalAfterTax			= ISNULL(@MainCurrencyNetTotalAfterTax			, 0 )	,
			CompanyAmount							= ISNULL(@CompanyAmount							, 0 )	,
			CompanyTaxAmount						= ISNULL(@CompanyTaxAmount						, 0 )	,
			CompanyNetTotalAfterTax					= ISNULL(@CompanyNetTotalAfterTax				, 0 )	,
			EmployeeAmount							= ISNULL(@EmployeeAmount						, 0 )	,
			EmployeeTaxAmount						= ISNULL(@EmployeeTaxAmount						, 0 )	,
			EmployeeNetTotalAfterTax				= ISNULL(@EmployeeNetTotalAfterTax				, 0 )	,
			MainCurrencyCompanyAmount				= ISNULL(@MainCurrencyCompanyAmount				, 0 )	,
			MainCurrencyEmployeeAmount				= ISNULL(@MainCurrencyEmployeeAmount			, 0 )	,
			MainCurrencyCompanyNetTotalAfterTax		= ISNULL(@MainCurrencyCompanyNetTotalAfterTax	, 0 )	,
			MainCurrencyEmployeeNetTotalAfterTax	= ISNULL(@MainCurrencyEmployeeNetTotalAfterTax	, 0 )
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE AdminSimInvoiceTransDetails_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE  [dbo].[AdminSimInvoiceTransDetails_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @EmpID									INT						DECLARE @OrgID									INT
	DECLARE @InvoiceID								INT						DECLARE @InvoiceTransID							INT	

	DECLARE @TaxGroupID								INT
	DECLARE @InclusiveTax							BIT						DECLARE @ManualTaxCalculation					BIT

	DECLARE @MaxCompanyAmount						DECIMAL(18,6)			
	DECLARE @Amount									DECIMAL(18,6)			DECLARE @MainCurrencyAmount						DECIMAL(18,6)
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @TaxAmount								DECIMAL(18,6)			DECLARE	@MainCurrencyTaxAmount					DECIMAL(18,6)

	DECLARE @EmployeeAmount							DECIMAL(18,6)			DECLARE @CompanyAmount							DECIMAL(18,6)
	DECLARE @CompanyTaxAmount						DECIMAL(18,6)			DECLARE @EmployeeTaxAmount						DECIMAL(18,6)
	
	DECLARE @CompanyNetTotalAfterTax				DECIMAL(18,6)			DECLARE @EmployeeNetTotalAfterTax				DECIMAL(18,6)
	DECLARE @MainCurrencyEmployeeAmount				DECIMAL(18,6)			DECLARE @MainCurrencyCompanyAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyCompanyNetTotalAfterTax	DECIMAL(18,6)			DECLARE @MainCurrencyEmployeeNetTotalAfterTax	DECIMAL(18,6)

	DECLARE @IgnoreMaximumCompanyAmount				BIT

	DECLARE @CurrencyID								VARCHAR(4)				DECLARE @MainCurrencyID							VARCHAR(4)
	DECLARE @ExchangeRate							INT

	DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@InvoiceID					= InvoiceID							, @InvoiceTransID				= InvoiceTransID						,
			@OrgID						= OrgID								, @EmpID						= EmpID									,
			@MaxCompanyAmount			= ISNULL(MaxCompanyAmount, 0)		, @Amount						= ISNULL(Amount, 0)						,
			@TaxAmount					= ISNULL(TaxAmount, 0)				, @NetTotalAfterTax				= ISNULL(NetTotalAfterTax, 0)			,
			@CompanyTaxAmount			= ISNULL(CompanyTaxAmount, 0)		, @IgnoreMaximumCompanyAmount	= ISNULL(IgnoreMaximumCompanyAmount, 0)	, 
			@InclusiveTax				= ISNULL(InclusiveTax, 0)			, @ManualTaxCalculation			= ISNULL(ManualTaxCalculation, 0)		,
			@CurrencyID					= CurrencyID						,
			@MainCurrencyID				= MainCurrencyID					, @ExchangeRate					= ExchangeRate
		FROM AdminSimInvoiceTransDetails
	WHERE ID = @ID
	
	SELECT @TaxGroupID = TaxGroupID
		FROM AdminSimInvoiceTrans 
	WHERE ID = @InvoiceTransID

	--IF @CurrencyID <> @SimPriceCurrencyID
	--BEGIN
		
	--	SET @ErrorMessage = 'Not supported -  Sim price currency is not equal currency in transaction - Line : ' + CONVERT(VARCHAR(10) , @ID)
		
	--	IF @LanguageID = 2
	--		SET @ErrorMessage = 'Not supported -  Sim price currency not equal currency in transaction - Line : ' + CONVERT(VARCHAR(10) , @ID)

	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN

	--END

	--IF	(@EmpID IS NULL AND @OrgID IS NULL)
	--	OR (@EmpID IS NOT NULL AND @OrgID IS NOT NULL)
	--BEGIN
		
	--	SET @ErrorMessage = ' last sim employee or/and last sim organaization is not defined'
		
	--	IF @LanguageID = 2
	--		SET @ErrorMessage = ' last sim employee or/and last sim organaization is not defined'

	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN

	--END

	IF ((@ManualTaxCalculation	= 1
			AND @TaxAmount		> 0)
		OR @InclusiveTax		= 1)
		AND @TaxGroupID			IS NULL
	BEGIN

		SELECT TOP 1 @TaxGroupID = ID
			FROM LedgerTaxGroups
		WHERE DefaultForManualTax = 1

		IF @TaxGroupID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Since the tax is manually calculated or Inclusive, please define the group for a manual calculation at'
									+ ' tax group setup to complete the tax calculation at your transaction'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نظرًا لأنه يتم احتساب الضريبة يدويًا، يرجى تعريف المجموعة الخاصة بالاحتساب اليدوي '
										+ ' باعدادت مجموعات الضرائب لاكمال احتساب الضريبة لمعاملتك '
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE AdminSimInvoiceTrans
			SET TaxGroupID = @TaxGroupID
		WHERE ID = @InvoiceTransID

	END

	-- الرجاء عدم التعديل على الكود هنا الخاص في الضريبة مهما كان السبب الا بالرجوع الى ابوبكر
	IF @TaxGroupID IS NULL
	BEGIN

		SET @InclusiveTax			= 0
		SET @ManualTaxCalculation	= 0

		SET @TaxAmount				= 0
		SET @MainCurrencyTaxAmount	= 0

	END

	IF @InclusiveTax = 0
	BEGIN

		IF(ISNULL(@Amount , -1 ) <= 0)
			SET @Amount = 0
		
		SET @MainCurrencyAmount					= @Amount * @ExchangeRate
			
		SET @Amount								= DBO.Currency_GetRoundedValue(@Amount					, @CurrencyID		, 6)
		SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount		, @MainCurrencyID	, 6)
		
		SET @MainCurrencyNetTotalAfterTax		= @NetTotalAfterTax	* @ExchangeRate
		SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax , @MainCurrencyID , -1)

	END
	ELSE IF @InclusiveTax = 1
	BEGIN

		SET @NetTotalAfterTax					= @Amount
		SET @MainCurrencyAmount					= 0
		SET @MainCurrencyNetTotalAfterTax		= @NetTotalAfterTax	* @ExchangeRate
		SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax , @MainCurrencyID , -1)

	END

	SET @EmployeeTaxAmount	= 0
	SET @CompanyAmount		= 0
	SET @EmployeeAmount		= 0
	
	IF	@Amount							> @MaxCompanyAmount
		AND @IgnoreMaximumCompanyAmount = 0
		AND @OrgID				IS NULL 
		AND @EmpID				IS NOT NULL
	BEGIN

		SET @CompanyAmount		= @MaxCompanyAmount
		SET @EmployeeAmount		= ISNULL(@Amount, 0) - ISNULL(@CompanyAmount, 0)

	END

	ELSE IF	@Amount							<= @MaxCompanyAmount
			OR @IgnoreMaximumCompanyAmount	= 1
			OR @OrgID				IS NOT NULL
			OR @EmpID				IS NULL
	BEGIN

		SET @CompanyAmount		= @Amount
		SET @EmployeeAmount		= 0

	END
	ELSE
	BEGIN

		SET @CompanyAmount		= @Amount
		SET @EmployeeAmount		= 0
		SET @EmployeeTaxAmount	= 0

	END

	SET @CompanyAmount							= DBO.Currency_GetRoundedValue(@CompanyAmount				, @CurrencyID	, -1)

	SET @MainCurrencyCompanyAmount				= @CompanyAmount * @ExchangeRate
	SET @MainCurrencyEmployeeAmount				= @EmployeeAmount * @ExchangeRate

	SET @MainCurrencyCompanyAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyCompanyAmount	, @MainCurrencyID, -1)
	SET @MainCurrencyEmployeeAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyEmployeeAmount	, @MainCurrencyID, -1)

	UPDATE AdminSimInvoiceTransDetails
		SET	Amount									= @Amount							,
			InclusiveTax							= @InclusiveTax						,
			ManualTaxCalculation					= @ManualTaxCalculation				,
			TaxAmount								= @TaxAmount						,
			NetTotalAfterTax						= @NetTotalAfterTax					,
			MainCurrencyAmount						= @MainCurrencyAmount				,
			MainCurrencyTaxAmount					= @MainCurrencyTaxAmount			,
			MainCurrencyNetTotalAfterTax			= @MainCurrencyNetTotalAfterTax		,
			CompanyAmount							= @CompanyAmount					,
			CompanyTaxAmount						= 0									,
			CompanyNetTotalAfterTax					= @CompanyAmount					,
			EmployeeAmount							= @EmployeeAmount					,
			EmployeeTaxAmount						= 0									,
			EmployeeNetTotalAfterTax				= @EmployeeAmount					,
			MainCurrencyCompanyAmount				= @MainCurrencyCompanyAmount		,
			MainCurrencyEmployeeAmount				= @MainCurrencyEmployeeAmount		,
			MainCurrencyCompanyNetTotalAfterTax		= @MainCurrencyCompanyAmount		,
			MainCurrencyEmployeeNetTotalAfterTax	= @MainCurrencyEmployeeAmount
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE AdminSimJournals_Create
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimJournals_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE

	DECLARE	@TransID					INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Created'
	BEGIN

		UPDATE ASJT
			SET ASJT.VendID					= ADC.VendID					,
				ASJT.SimCardPackageID		= ADC.SimPackageID				,
				ASJT.SimCardStatusID		= ADC.SimCardStatusID			,
				ASJT.SimCardInstallStatusID	= ADC.SimCardInstallStatusID	,
				ASJT.EmpID					= ADC.EmpID						,
				ASJT.OrgID					= ADC.OrgID						,
				ASJT.LastInvoiceDate	= ADC.LastInvoiceDate
			FROM AdminSimJournalTrans ASJT
					INNER JOIN AdminSimCards ADC ON ASJT.SimCardID = ADC.ID
		WHERE ASJT.SimCardJournalID = @ID

		DECLARE AdminSimJournalsTrans CURSOR FOR
			SELECT ID
				FROM AdminSimJournalTrans
					WHERE SimCardJournalID = @ID

		OPEN AdminSimJournalsTrans
		
		FETCH NEXT FROM AdminSimJournalsTrans INTO @TransID
		WHILE @@FETCH_STATUS = 0
		BEGIN

			EXECUTE AdminSimJournalTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM AdminSimJournalsTrans INTO @TransID
		END
		CLOSE AdminSimJournalsTrans 
		DEALLOCATE AdminSimJournalsTrans

	END

END



-- SQL_STORED_PROCEDURE AdminSimJournals_FinalApprove
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimJournals_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate				DATE

	DECLARE	@TransID					INT
	DECLARE	@SimJournalTypeID			VARCHAR(50)			DECLARE @SimCardStatusID			VARCHAR(50)
	DECLARE	@SimCardID					INT					DECLARE @SimCardInstallStatusID		VARCHAR(50)
	DECLARE @SimCardStatusID_New		VARCHAR(50)

	DECLARE	@ToEmpID					INT					DECLARE	@ReceivedFromEmpID			INT
	DECLARE	@ReceiveFromOrgID			INT					DECLARE	@ToOrgID					INT
	DECLARE @EmpID						INT					DECLARE @OrgID						INT
	DECLARE @LastInvoiceDate			DATE

	DECLARE @EmpFullNameEn				NVARCHAR(250)		DECLARE @EmpFullNameAr				NVARCHAR(250)
	DECLARE @EmpFullNameEn_To			NVARCHAR(250)		DECLARE @EmpFullNameAr_To			NVARCHAR(250)

	DECLARE	@OrgDescriptionEn			NVARCHAR(250)		DECLARE	@OrgDescriptionAr			NVARCHAR(250)
	DECLARE	@OrgDescriptionEn_To		NVARCHAR(250)		DECLARE	@OrgDescriptionAr_To		NVARCHAR(250)

	DECLARE	@DescriptionEn				NVARCHAR(250)		DECLARE	@DescriptionAr				NVARCHAR(250)

	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM AdminSimJournalTrans
		WHERE SimCardJournalID				= @ID
		  AND ISNULL(ValidateCheck, 0)	= 0

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'There is Error(s) in transaction '  
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 ,1 )
			RETURN

		END

		DECLARE AdminSimJournalsTrans CURSOR FOR 
			SELECT	ID					, SimJournalTypeID	, DescriptionEn			, DescriptionAr						, 
					SimCardID			, SimCardStatusID		, SimCardInstallStatusID	, CONVERT(DATE, LastInvoiceDate)	,
					EmpID		, OrgID		, ToEmpID				, ToOrgID
				FROM AdminSimJournalTrans
					WHERE SimCardJournalID = @ID

		OPEN AdminSimJournalsTrans

		FETCH NEXT FROM AdminSimJournalsTrans INTO	@TransID			, @SimJournalTypeID		, @DescriptionEn		, @DescriptionAr	,
													@SimCardID			, @SimCardStatusID			, @SimCardInstallStatusID	, @LastInvoiceDate	,
													@EmpID		, @OrgID			, @ToEmpID				, @ToOrgID
													

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @EmpFullNameEn			= NULL
			SET @EmpFullNameEn_To		= NULL
			SET @EmpFullNameAr			= NULL
			SET @EmpFullNameAr_To		= NULL
			SET @OrgDescriptionEn		= NULL
			SET @OrgDescriptionEn_To	= NULL
			SET @OrgDescriptionAr		= NULL
			SET @OrgDescriptionAr_To	= NULL

			IF @SimJournalTypeID = 'Activate'
			BEGIN
				
				SET @SimCardStatusID_New = 'Activated'

				UPDATE AdminSimCards
					SET SimCardStatusID			= @SimCardStatusID_New	,
						TerminationDate		= NULL				,
						TempDisconnectDate	= NULL
				WHERE ID = @SimCardID

				SET @DescriptionEn = 'Activate Sim - in Date : ' + CONVERT( VARCHAR(50), @JournalDate)
				SET @DescriptionAr = 'Activate Sim - in Date : ' + CONVERT( VARCHAR(50), @JournalDate)

				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID_New		, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															@EmpID			, @OrgID			,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'TempDisconnect'
			BEGIN
				
				SET @SimCardStatusID_New = 'TempDisconnect'

				UPDATE AdminSimCards
					SET SimCardStatusID			= @SimCardStatusID_New	,
						TempDisconnectDate		= @JournalDate
				WHERE ID = @SimCardID
				
				SET @DescriptionEn = 'Temporary disconnect sim - in date : ' + CONVERT( VARCHAR(50), @JournalDate)
				SET @DescriptionAr = 'Temporary disconnect sim - in date : ' + CONVERT( VARCHAR(50), @JournalDate)

				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID_New		, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															@EmpID			, @OrgID			,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'Terminate'
			BEGIN
				
				SET @SimCardStatusID_New = 'Terminated'

				UPDATE AdminSimCards
					SET SimCardStatusID			= @SimCardStatusID_New	,
						SimCardInstallStatusID	= NULL				,
						TerminationDate			= @JournalDate		,
						EmpID					= NULL				,
						OrgID					= NULL
				WHERE ID = @SimCardID
				
				SET @DescriptionEn = 'Terminate sim - in date : ' + CONVERT( VARCHAR(50), @JournalDate)
				SET @DescriptionAr = 'Terminate sim - in date : ' + CONVERT( VARCHAR(50), @JournalDate)

				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID_New		, NULL					,
															@DescriptionEn			, @DescriptionAr		,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'IssueToEmp'
			BEGIN
				
				SET @SimCardInstallStatusID = 'IssuedToEmp'

				SELECT @EmpFullNameEn = FullNameEn
					FROM HrEmpTable
				WHERE ID = @ToEmpID

				UPDATE AdminSimCards
					SET SimCardInstallStatusID	= 'IssuedToEmp'		, 
						EmpID			= @ToEmpID			,
						OrgID			= NULL
				WHERE ID = @SimCardID
				
				SET @DescriptionEn = 'Issue Sim to Empolyee ' + ISNULL(@EmpFullNameEn, '') + '- In Date : ' + CONVERT( VARCHAR(50), @JournalDate)
				SET @DescriptionAr = 'Issue Sim to Empolyee ' + ISNULL(@EmpFullNameEn, '') + '- In Date : ' + CONVERT( VARCHAR(50), @JournalDate)

				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID			, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															@ToEmpID				, NULL					,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'IssueToOrg'
			BEGIN
				
				SET @SimCardInstallStatusID = 'IssuedToOrg'

				SELECT @OrgDescriptionEn = DescriptionEn
					FROM HrOrganizations
				WHERE ID = @ToOrgID

				UPDATE AdminSimCards
					SET SimCardInstallStatusID	= 'IssuedToOrg'		,
						OrgID			= @ToOrgID			,
						EmpID			= NULL				
				WHERE ID = @SimCardID

				SET @DescriptionEn = 'Issue Sim to organization ' + ISNULL(@OrgDescriptionEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @JournalDate)
				SET @DescriptionAr = 'Issue Sim to organization ' + ISNULL(@OrgDescriptionEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @JournalDate)

				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID			, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															NULL					, @ToOrgID				,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'ReceiveFromEmp'
			BEGIN
				
				SET @SimCardInstallStatusID = 'ReceivedFromEmp'

				SELECT @EmpFullNameEn = FullNameEn
					FROM HrEmpTable
				WHERE ID = @EmpID

				UPDATE AdminSimCards
					SET SimCardInstallStatusID	= 'ReceivedFromEmp'	,
						EmpID			= NULL				,
						OrgID			= NULL
				WHERE ID = @SimCardID
				
				SET @DescriptionEn = 'Recieve Sim from empolyee ' + ISNULL(@EmpFullNameEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @JournalDate)
				SET @DescriptionAr = 'Recieve Sim from empolyee ' + ISNULL(@EmpFullNameEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @JournalDate)

				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID			, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															@EmpID			, NULL					,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'ReceiveFromOrg'
			BEGIN
				
				SET @SimCardInstallStatusID = 'ReceivedFromOrg'

				SELECT @OrgDescriptionEn = DescriptionEn
					FROM HrOrganizations
				WHERE ID = @OrgID

				UPDATE AdminSimCards
					SET SimCardInstallStatusID	= 'ReceivedFromOrg'	,
						OrgID			= NULL				,
						EmpID			= NULL				
				WHERE ID = @SimCardID	
					 

				SET @DescriptionEn = 'Recieve Sim from organization ' + ISNULL(@OrgDescriptionEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @JournalDate)
				SET @DescriptionAr = 'Recieve Sim from organization ' + ISNULL(@OrgDescriptionEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @JournalDate)

				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID			, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															NULL					, @OrgID			,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'TransferToEmp'
			BEGIN
				
				SET @SimCardInstallStatusID = 'TransferedFromEmpToEmp'

				SELECT @EmpFullNameEn = FullNameEn
					FROM HrEmpTable
				WHERE ID = @EmpID

				SELECT @EmpFullNameEn_To = FullNameEn
					FROM HrEmpTable
				WHERE ID = @ToEmpID

				UPDATE AdminSimCards
					SET SimCardInstallStatusID	= 'TransferedFromEmpToEmp'	,
						EmpID			= @ToEmpID					,
						OrgID			= NULL
				WHERE ID = @SimCardID
					   
				
				SET @DescriptionEn = 'Transfer Sim from empolyee ' + ISNULL(@EmpFullNameEn, '') + ' To Empolyee ' + ISNULL(@EmpFullNameEn_To, '') + 
										' - in date : ' + CONVERT( VARCHAR(50), @JournalDate)

				SET @DescriptionAr = 'Transfer Sim from empolyee ' + ISNULL(@EmpFullNameEn, '') + ' To Empolyee ' + ISNULL(@EmpFullNameEn_To, '') + 
										' - in date : ' + CONVERT( VARCHAR(50), @JournalDate)
				
				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID			, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															@ToEmpID				, NULL					,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'TransferToOrg'
			BEGIN
				
				SET @SimCardInstallStatusID = 'TransferedToOrg '

				SELECT @OrgDescriptionEn = DescriptionEn
					FROM HrOrganizations
				WHERE ID = @OrgID

				SELECT @OrgDescriptionEn_To = DescriptionEn
					FROM HrOrganizations
				WHERE ID = @ToOrgID

				UPDATE AdminSimCards
					SET SimCardInstallStatusID	= 'TransferedToOrg '	,
						OrgID			= @ToOrgID				,
						EmpID			= NULL				
				WHERE ID = @SimCardID

				SET @DescriptionEn = 'Transfer Sim from organization ' + ISNULL(@OrgDescriptionEn, '') + ' To Organization ' + ISNULL(@OrgDescriptionEn_To, '') + 
										' - in date : ' + CONVERT( VARCHAR(50), @JournalDate)

				SET @DescriptionAr = 'Transfer Sim from organization ' + ISNULL(@OrgDescriptionEn, '') + ' To Organization ' + ISNULL(@OrgDescriptionEn_To, '') + 
										' - in date : ' + CONVERT( VARCHAR(50), @JournalDate)
				
				EXECUTE AdminSimCardLogs_CreateAutomatic	@SimCardID				, @JournalDate			,
															@SimCardStatusID			, @SimCardInstallStatusID	,
															@DescriptionEn			, @DescriptionAr		,
															NULL					, @ToOrgID				,
															NULL					, NULL					,
															NULL					, NULL					,
															NULL					, ''					,
															'AdminSimJournalTrans'	, @TransID				,
															@CompanyID				, @UserID				,
															@LanguageID				, @ErrorMessage	OUTPUT

			END

			ELSE
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Does not allowed'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Does not allowed'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			FETCH NEXT FROM AdminSimJournalsTrans INTO	@TransID		, @SimJournalTypeID	, @DescriptionEn		, @DescriptionAr	,
														@SimCardID		, @SimCardStatusID		, @SimCardInstallStatusID	, @LastInvoiceDate	,
														@EmpID	, @OrgID		, @ToEmpID				, @ToOrgID
		END
		CLOSE AdminSimJournalsTrans 
		DEALLOCATE AdminSimJournalsTrans
		
		UPDATE AdminSimJournals 
			SET JournalStatusID = 'Approved'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status should be Requested' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimJournals_FinalApprove_Backup
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimJournals_FinalApprove_New]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE	
	DECLARE	@SimJournalTypeID			VARCHAR(50)			DECLARE @SimStatusID			VARCHAR(50)
	DECLARE	@SimCardID					INT					DECLARE @SimInstallStatusID		VARCHAR(50)
	DECLARE	@ActivityDate				DATE				
	DECLARE	@DeliveredToEmpID			INT					DECLARE	@ReceivedFromEmpID		INT
	DECLARE	@ReceiveFromOrgID			INT					DECLARE	@DeliverToOrgID			INT
	DECLARE @LastSimEmpID				INT					DECLARE @LastSimOrgID			INT
	DECLARE @EmpFullNameEn				NVARCHAR(250)		DECLARE	@OrgDescriptionEn		VARCHAR(50)
	DECLARE	@DescriptionEn				VARCHAR(50)			DECLARE	@DescriptionAr			VARCHAR(50)
	DECLARE @TicketID					INT

	DECLARE	@TransID					INT					DECLARE	@ErrorMessage			VARCHAR(250)
	 

	--Update Status
	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID

	SET @ActivityDate = GETDATE()

	IF @JournalStatusID = 'Created'
	BEGIN

	--Update Sim Card
		DECLARE AdminSimJournalsTrans CURSOR FOR 
			SELECT	ASJT.ID				, SimJournalTypeID			, SimID						,
					DeliveredToEmpID	, ReceivedFromEmpID			, 
					ReceiveFromOrgID	, DeliverToOrgID			,
					DescriptionAr		, DescriptionEn				, 
					ADC.SimStatusID		, ADC.SimInstallStatusID	,
					ADC.LastSimEmpID	, ADC.LastSimOrgID			, TicketID
				FROM AdminSimJournalTrans			ASJT
						INNER JOIN AdminSimCards	ADC		ON ASJT.SimID = ADC.ID
					WHERE SimJournalID = @ID

		OPEN AdminSimJournalsTrans
		
		FETCH NEXT FROM AdminSimJournalsTrans INTO	@TransID			, @SimJournalTypeID		, @SimCardID			,
													@DeliveredToEmpID	, @ReceivedFromEmpID	,	
													@ReceiveFromOrgID	, @DeliverToOrgID		,
													@DescriptionAr		, @DescriptionEn		, 
													@SimStatusID		, @SimInstallStatusID	,
													@LastSimEmpID		, @LastSimOrgID			, @TicketID
														
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			IF @SimJournalTypeID = 'Activated' AND @SimStatusID IN ('Terminated','TempDisconnect')
			BEGIN

				UPDATE AdminSimCards
					SET SimStatusID			= 'Activated'	,
						LastActivationDate	= GETDATE()		,
						LastSimEmpID		= NULL			,
						LastSimOrgID		= NULL
				WHERE ID = @SimCardID

				SET @DescriptionEn = 'Activate Sim '+'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

				EXECUTE AdminSimCards_Log
						@ActivityDate			, @LastSimEmpID					, 
						@SimStatusID			, @SimCardID					, 
						@SimInstallStatusID		, @LastSimOrgID					,
						@DescriptionEn			, @DescriptionAr				,
						@TicketID				, NULL							,
						@CompanyID				, @UserID						,
						@LanguageID				, @ErrorMessage		OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'Terminate' AND @SimStatusID IN ('Activated','TempDisconnect')
			BEGIN
				
				UPDATE AdminSimCards
					SET SimStatusID			= 'Terminated'	,
						LastTerminationDate	= GETDATE()		,
						LastSimEmpID		= NULL			,
						LastSimOrgID		= NULL
				WHERE ID = @SimCardID
				
				SET @DescriptionEn = 'Terminate Sim '+'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

				EXECUTE AdminSimCards_Log
						@ActivityDate			, @LastSimEmpID					, 
						@SimStatusID			, @SimCardID					, 
						@SimInstallStatusID		, @LastSimOrgID					,
						@DescriptionEn			, @DescriptionAr				,
						@TicketID				, NULL							,
						@CompanyID				, @UserID						,
						@LanguageID				, @ErrorMessage		OUTPUT

			END

			IF @SimStatusID = 'Activated'
			BEGIN
				
				IF @SimJournalTypeID = 'IssueToEmp'
				BEGIN
				
					SELECT @EmpFullNameEn = FullNameEn
						FROM HrEmpTable
					WHERE ID = @DeliveredToEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'IssuedToEmp'		,
							LastSimEmpID		= @DeliveredToEmpID	,
							LastSimOrgID		= NULL
					WHERE ID = @SimCardID
					 AND (SimInstallStatusID	IS NULL
							OR SimInstallStatusID	IN ('ReceivedFromEmp' ,'ReceivedFromOrg' ))

					SET @DescriptionEn = 'Issued Sim to Empolyee '+ ' '+ @EmpFullNameEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log  
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							@TicketID				, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT
				END

				ELSE IF @SimJournalTypeID = 'IssueToOrg'
				BEGIN
				
					SELECT @OrgDescriptionEn = DescriptionEn
						FROM HrOrganizations
					WHERE ID = @DeliverToOrgID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'IssuedToOrg'		,
							LastSimOrgID		= @DeliveredToEmpID	,
							LastSimEmpID		= NULL				
					WHERE ID = @SimCardID
					   AND (SimInstallStatusID	IS NULL
							OR SimInstallStatusID	IN ('ReceivedFromEmp' ,'ReceivedFromOrg' ))

					SET @DescriptionEn = 'Issued Sim to Organization '+ ' '+ @OrgDescriptionEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							@TicketID				, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT
				END

				ELSE IF @SimJournalTypeID = 'RecieveFromEmp'
				BEGIN

					SELECT @EmpFullNameEn = FullNameEn
						FROM HrEmpTable
					WHERE ID = @DeliveredToEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'ReceivedFromEmp'	,
							LastSimEmpID		= @DeliveredToEmpID	,
							LastSimOrgID		= NULL
					WHERE ID					= @SimCardID
					  AND SimInstallStatusID	IN ('IssuedToEmp' ,'TransferToEmp' )

					SET @DescriptionEn = 'Recieved Sim From Empolyee '+ ' '+ @EmpFullNameEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							@TicketID				, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END
				ELSE IF @SimJournalTypeID = 'ReceiveFromOrg'
				BEGIN
				
					SELECT @OrgDescriptionEn = DescriptionEn
						FROM HrOrganizations
					WHERE ID = @ReceivedFromEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'ReceivedFromOrg'	,
							LastSimOrgID		= @DeliverToOrgID	,
							LastSimEmpID		= NULL				
					WHERE ID					= @SimCardID	
					  AND SimInstallStatusID	IN ('IssuedToOrg' ,'TransferToOrg' )

					SET @DescriptionEn = 'Recieved Sim From Organization '+ ' '+ @OrgDescriptionEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							@TicketID				, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END

				ELSE IF @SimJournalTypeID = 'TransferToEmp'
				BEGIN

					SELECT @EmpFullNameEn = FullNameEn
						FROM HrEmpTable
					WHERE ID = @ReceivedFromEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'TransferedFromEmpToEmp'	,
							LastSimEmpID		= @DeliveredToEmpID			,
							LastSimOrgID		= NULL
					WHERE ID = @SimCardID
					   AND SimInstallStatusID	IN ('ReceivedFromEmp' ,'ReceivedFromOrg' )
				
					SET @DescriptionEn = 'Transfer Sim From Empolyee '+ ' '+ @EmpFullNameEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							@TicketID				, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END

				ELSE IF @SimJournalTypeID = 'TransferToOrg'
				BEGIN

					SELECT @OrgDescriptionEn = DescriptionEn
						FROM HrOrganizations
					WHERE ID = @ReceivedFromEmpID


					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'TransferedFromOrgToOrg '	,
							LastSimOrgID		= @DeliverToOrgID			,
							LastSimEmpID		= NULL				
					WHERE ID					= @SimCardID
					   AND SimInstallStatusID	IN ('ReceivedFromEmp' ,'ReceivedFromOrg' )
				
					SET @DescriptionEn = 'Transfer Sim From Organization '+ ' '+ @OrgDescriptionEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							@TicketID				, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END

				ELSE IF @SimJournalTypeID = 'TempDisconnect'
				BEGIN

					UPDATE AdminSimCards
						SET SimStatusID			= 'TempDisconnect'	,
							LastTempDisconnect	= GETDATE()			,
							LastSimEmpID		= NULL				,
							LastSimOrgID		= NULL
					WHERE ID = @SimCardID

					SET @DescriptionEn = 'Temporary Disconnect Sim '+'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							@TicketID				, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END

			END
			ELSE
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Sim Card must be Activated'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Sim Card must be Activated'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM AdminSimJournalsTrans INTO	@TransID			, @SimJournalTypeID		, @SimCardID			,
														@DeliveredToEmpID	, @ReceivedFromEmpID	,	
														@ReceiveFromOrgID	, @DeliverToOrgID		,
														@DescriptionAr		, @DescriptionEn		, 
														@SimStatusID		, @SimInstallStatusID	,
														@LastSimEmpID		, @LastSimOrgID			, @TicketID
		END
		CLOSE AdminSimJournalsTrans 
		DEALLOCATE AdminSimJournalsTrans
		
		UPDATE AdminSimJournals 
			SET JournalStatusID = 'Approved'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Created' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimJournals_FinalApprove_old
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
Create PROCEDURE [dbo].[AdminSimJournals_FinalApprove_old]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE

	DECLARE	@TransID					INT
	DECLARE	@SimJournalTypeID			VARCHAR(50)			DECLARE @SimStatusID			VARCHAR(50)
	DECLARE	@SimCardID					INT					DECLARE @SimInstallStatusID		VARCHAR(50)
	
	DECLARE	@DeliveredToEmpID			INT					DECLARE	@ReceivedFromEmpID		INT
	DECLARE	@ReceiveFromOrgID			INT					DECLARE	@DeliverToOrgID			INT
	DECLARE @LastSimEmpID				INT					DECLARE @LastSimOrgID			INT
	DECLARE @LastInvoiceDate			DATE

	DECLARE @EmpFullNameEn				NVARCHAR(250)		DECLARE @EmpFullNameAr				NVARCHAR(250)		
	DECLARE	@OrgDescriptionEn			VARCHAR(50)			DECLARE	@OrgDescriptionAr			VARCHAR(50)
	DECLARE	@DescriptionEn				VARCHAR(50)			DECLARE	@DescriptionAr			VARCHAR(50)

	DECLARE	@ActivityDate				DATE

	DECLARE @TransCount					INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID

	SET @ActivityDate = GETDATE()

	IF @JournalStatusID = 'Created'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM AdminSimJournalTrans
		WHERE SimJournalID				= @ID
		  AND ISNULL(ValidateCheck, 0)	= 0

		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are Error in Transaction '  
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 ,1 )
			RETURN
		END

		DECLARE AdminSimJournalsTrans CURSOR FOR 
			SELECT	ID					, SimJournalTypeID	, DescriptionEn					, DescriptionAr		, 
					SimID				, SimStatusID		, SimInstallStatusID			,
					DeliveredToEmpID	, ReceivedFromEmpID	, ReceiveFromOrgID				, DeliverToOrgID	,
					LastSimEmpID		, LastSimOrgID		, CONVERT(DATE, LastInvoiceDate)
				FROM AdminSimJournalTrans
					WHERE SimJournalID = @ID

		OPEN AdminSimJournalsTrans
		
		FETCH NEXT FROM AdminSimJournalsTrans INTO	@TransID			, @SimJournalTypeID		, @DescriptionEn		, @DescriptionAr	,
													@SimCardID			, @SimStatusID			, @SimInstallStatusID	,
													@DeliveredToEmpID	, @ReceivedFromEmpID	, @ReceiveFromOrgID		, @DeliverToOrgID	,
													@LastSimEmpID		, @LastSimOrgID			, @LastInvoiceDate
														
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			

			IF @SimJournalTypeID = 'Activate' AND @SimStatusID IN ('Terminated','TempDisconnect')
			BEGIN

				UPDATE AdminSimCards
					SET SimStatusID			= 'Activated'	,
						ActivationDate		= GETDATE()		,
						SimEmpID			= NULL			,
						SimOrgID			= NULL
				WHERE ID = @SimCardID

				SET @DescriptionEn = 'Activate Sim '+'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

				EXECUTE AdminSimCards_Log
						@ActivityDate			, @LastSimEmpID					, 
						@SimStatusID			, @SimCardID					, 
						@SimInstallStatusID		, @LastSimOrgID					,
						@DescriptionEn			, @DescriptionAr				,
						NULL					, NULL							,
						@CompanyID				, @UserID						,
						@LanguageID				, @ErrorMessage		OUTPUT

			END

			ELSE IF @SimJournalTypeID = 'Terminate' AND @SimStatusID IN ('Activated','TempDisconnect')
			BEGIN
				
				UPDATE AdminSimCards
					SET SimStatusID			= 'Terminated'	,
						TerminationDate		= GETDATE()		,
						SimEmpID			= NULL			,
						SimOrgID			= NULL
				WHERE ID = @SimCardID
				
				SET @DescriptionEn = 'Terminate Sim '+'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

				EXECUTE AdminSimCards_Log
						@ActivityDate			, @LastSimEmpID					, 
						@SimStatusID			, @SimCardID					, 
						@SimInstallStatusID		, @LastSimOrgID					,
						@DescriptionEn			, @DescriptionAr				,
						NULL					, NULL							,
						@CompanyID				, @UserID						,
						@LanguageID				, @ErrorMessage		OUTPUT

			END

			IF @SimStatusID = 'Activated'
			BEGIN
				
				IF @SimJournalTypeID = 'IssueToEmp' AND ISNULL(@SimInstallStatusID,'') IN ('ReceivedFromEmp' ,'ReceivedFromOrg', '')
				BEGIN
				
					SELECT @EmpFullNameEn = FullNameEn
						FROM HrEmpTable
					WHERE ID = @DeliveredToEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'IssuedToEmp'		,
							SimEmpID			= @DeliveredToEmpID	,
							SimOrgID			= NULL
					WHERE ID = @SimCardID
				

					SET @DescriptionEn = 'Issue Sim to Empolyee '+ ' '+ @EmpFullNameEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log  
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							NULL					, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT
				END

				ELSE IF @SimJournalTypeID = 'IssueToOrg' AND ISNULL(@SimInstallStatusID,'') IN ('ReceivedFromEmp' ,'ReceivedFromOrg', '')
				BEGIN
				
					SELECT @OrgDescriptionEn = DescriptionEn
						FROM HrOrganizations
					WHERE ID = @DeliverToOrgID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'IssuedToOrg'		,
							SimOrgID			= @DeliveredToEmpID	,
							SimEmpID			= NULL				
					WHERE ID = @SimCardID
					 

					SET @DescriptionEn = 'Issue Sim to Organization '+ ' '+ @OrgDescriptionEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							NULL					, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT
				END

				ELSE IF @SimJournalTypeID = 'ReceiveFromEmp' AND @SimInstallStatusID IN ('IssuedToEmp' ,'TransferedToEmp')
				BEGIN

					SELECT @EmpFullNameEn = FullNameEn
						FROM HrEmpTable
					WHERE ID = @DeliveredToEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'ReceivedFromEmp'	,
							SimEmpID			= @DeliveredToEmpID	,
							SimOrgID			= NULL
					WHERE ID = @SimCardID
				

					SET @DescriptionEn = 'Recieve Sim From Empolyee '+ ' '+ @EmpFullNameEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							NULL					, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END
				ELSE IF @SimJournalTypeID = 'ReceiveFromOrg' AND @SimInstallStatusID IN ('IssuedToOrg' ,'TransferedToOrg')
				BEGIN
				
					SELECT @OrgDescriptionEn = DescriptionEn
						FROM HrOrganizations
					WHERE ID = @ReceivedFromEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'ReceivedFromOrg'	,
							SimOrgID			= @DeliverToOrgID	,
							SimEmpID			= NULL				
					WHERE ID					= @SimCardID	
					 

					SET @DescriptionEn = 'Recieve Sim From Organization '+ ' '+ @OrgDescriptionEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							NULL					, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END

				ELSE IF @SimJournalTypeID = 'TransferToEmp' AND @SimInstallStatusID IN ('IssuedToEmp' ,'IssuedToOrg')
				BEGIN

					SELECT @EmpFullNameEn = FullNameEn
						FROM HrEmpTable
					WHERE ID = @ReceivedFromEmpID

					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'TransferedFromEmpToEmp'	,
							SimEmpID			= @DeliveredToEmpID			,
							SimOrgID			= NULL
					WHERE ID = @SimCardID
					   
				
					SET @DescriptionEn = 'Transfer Sim From Empolyee '+ ' '+ @EmpFullNameEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							NULL					, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END

				ELSE IF @SimJournalTypeID = 'TransferToOrg'  AND @SimInstallStatusID IN ('IssuedToEmp' ,'IssuedToOrg')
				BEGIN

					SELECT @OrgDescriptionEn = DescriptionEn
						FROM HrOrganizations
					WHERE ID = @ReceivedFromEmpID


					UPDATE AdminSimCards
						SET SimInstallStatusID	= 'TransferedToOrg '	,
							SimOrgID			= @DeliverToOrgID			,
							SimEmpID			= NULL				
					WHERE ID					= @SimCardID

				
					SET @DescriptionEn = 'Transfer Sim to Organization '+ ' '+ @OrgDescriptionEn +'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							NULL					, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END

				ELSE IF @SimJournalTypeID = 'TempDisconnect'
				BEGIN

					UPDATE AdminSimCards
						SET SimStatusID			= 'TempDisconnect'	,
							TempDisconnectDate	= GETDATE()			,
							SimEmpID			= NULL				,
							SimOrgID			= NULL
					WHERE ID = @SimCardID

					SET @DescriptionEn = 'Temporary Disconnect Sim '+'-'+'In Date : '+' '+ CONVERT( VARCHAR(50), @ActivityDate)

					EXECUTE AdminSimCards_Log
							@ActivityDate			, @LastSimEmpID					, 
							@SimStatusID			, @SimCardID					, 
							@SimInstallStatusID		, @LastSimOrgID					,
							@DescriptionEn			, @DescriptionAr				,
							NULL					, NULL							,
							@CompanyID				, @UserID						,
							@LanguageID				, @ErrorMessage		OUTPUT

				END
				ELSE
				BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Does not allowed'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Does not allowed'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			END

			FETCH NEXT FROM AdminSimJournalsTrans INTO	@TransID			, @SimJournalTypeID		, @DescriptionEn		, @DescriptionAr	,
														@SimCardID			, @SimStatusID			, @SimInstallStatusID	,
														@DeliveredToEmpID	, @ReceivedFromEmpID	, @ReceiveFromOrgID		, @DeliverToOrgID	,
														@LastSimEmpID		, @LastSimOrgID			, @LastInvoiceDate
		END
		CLOSE AdminSimJournalsTrans 
		DEALLOCATE AdminSimJournalsTrans
		
		UPDATE AdminSimJournals 
			SET JournalStatusID = 'Approved'
		WHERE ID = @ID


	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Created' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE AdminSimJournals_FirstApprove

-- =============================================
-- Author:		<Tareq,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimJournals_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE
	DECLARE	@TransID					INT					DECLARE	@ErrorMessage			VARCHAR(250)
	DECLARE @TransCount					INT

	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID


	SELECT @TransCount = COUNT(ID)
		FROM AdminSimJournalTrans
	WHERE SimCardJournalID = @ID
	 AND  ISNULL(ValidateCheck,0) = 0	
	 	

	IF  @TransCount > 0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'There is on or more error in transactions.'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هناك خطأ او اكثر في الحركات'
		
		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN		
	END


	IF @JournalStatusID = 'Created'	
	BEGIN
		UPDATE AdminSimJournals
			SET JournalStatusID		= 'Requested'	
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status should be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN		
	END

END



-- SQL_STORED_PROCEDURE AdminSimJournals_Reject

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimJournals_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE

	DECLARE	@TransID					INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID

	IF @JournalStatusID IN ('Created', 'Requested')
	BEGIN
		
		DELETE AdminSimJournalTrans
			WHERE SimCardJournalID = @ID

		UPDATE AdminSimJournals
			SET JournalStatusID		= 'Rejected'	,
				PostedUser			= @UserID		,
				POstedDate			= GetDate()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status should be Created or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN		
	END

END



-- SQL_STORED_PROCEDURE AdminSimJournals_ReturnBeginStep

-- =============================================
-- Author:		<Tareq,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimJournals_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE
	DECLARE	@TransID					INT					DECLARE	@ErrorMessage			VARCHAR(250)
	DECLARE @TransCount					INT

	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID



	IF @JournalStatusID = 'Requested'	
	BEGIN
		UPDATE AdminSimJournals
			SET JournalStatusID		= 'Created'	
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status should be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN		
	END

END



-- SQL_STORED_PROCEDURE AdminSimJournals_Validate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimJournals_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@JournalStatusID			VARCHAR(50)			DECLARE @JournalDate			DATE

	DECLARE	@TransID					INT
	DECLARE @TransCount					INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@JournalDate		= JournalDate		, 
			@JournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @ID
	
	IF @JournalStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM AdminSimJournalTrans
		WHERE SimCardJournalID				= @ID
		  AND ISNULL(ValidateCheck, 0)	= 0

		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is error(s) in transaction '  
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 ,1 )
			RETURN
		END

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status should be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN		
	END

END



-- SQL_STORED_PROCEDURE AdminSimJournalTrans_Create
-- =============================================
-- Author:		<Bushra Amarnah>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AdminSimJournalTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @SimJournalID				INT
	DECLARE	@SimJournalStatusID			VARCHAR(50)			DECLARE @SimJournalDate				DATE

	DECLARE	@SimJournalTypeID			VARCHAR(50)			DECLARE @SimCardStatusID				VARCHAR(50)
	DECLARE	@SimCardID					INT					DECLARE @SimCardInstallStatusID			VARCHAR(50)

	DECLARE	@ToEmpID					INT					DECLARE	@ReceivedFromEmpID			INT
	DECLARE	@ReceiveFromOrgID			INT					DECLARE	@ToOrgID					INT
	DECLARE @LastSimEmpID				INT					DECLARE @LastSimOrgID				INT
	DECLARE @LastInvoiceDate			DATE

	DECLARE	@ValidateCheck				BIT					DECLARE	@ValidateNote				VARCHAR(250)

	DECLARE	@TransID					INT					DECLARE	@ErrorMessage				VARCHAR(250)
	 
	SELECT	@SimJournalID			= SimCardJournalID					, 
			@SimJournalTypeID		= SimJournalTypeID					, @SimCardID				= SimCardID								,
			@SimCardStatusID		= SimCardStatusID					, @SimCardInstallStatusID	= ISNULL(SimCardInstallStatusID,'')		,
			@LastSimEmpID			= EmpID								, @LastSimOrgID				= OrgID									,
			@ToEmpID				= ToEmpID							, @ToOrgID					= ToOrgID								,
			@LastInvoiceDate		= CONVERT(DATE, LastInvoiceDate)
		FROM AdminSimJournalTrans
	WHERE ID = @ID

	SELECT	@SimJournalDate		= CONVERT(DATE, JournalDate)		, 
			@SimJournalStatusID	= JournalStatusID
		FROM AdminSimJournals
	WHERE ID = @SimJournalID

	UPDATE AdminSimJournalTrans
		SET ValidateCheck	= 1		,
			ValidateNote	= ''
	WHERE ID = @ID

	IF @SimJournalTypeID = 'Activate'
	BEGIN
		
		IF @SimCardStatusID NOT IN ('TempDisconnect' , 'Created')
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim status should be Temporary disconnected or Created'	+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'TempDisconnect'
	BEGIN
		
		IF @SimCardStatusID <> 'Activated'
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim status should be Activated or Terminated'	+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'Terminate'
	BEGIN
		
		IF @SimCardStatusID NOT IN ('Activated','TempDisconnect')
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim status should be Temporary disconnected or Activated '	+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'IssueToEmp'
	BEGIN
		
		IF @SimCardStatusID							<> 'Activated' 
			OR ISNULL(@SimCardInstallStatusID,'')	NOT IN ('ReceivedFromEmp' ,'ReceivedFromOrg', '')
			OR @ToEmpID							IS NULL
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim Status should be Activated, not issued to employee or organization and To Employee field should be filled '	
										+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'IssueToOrg'
	BEGIN

		IF @SimCardStatusID							<> 'Activated'
			OR ISNULL(@SimCardInstallStatusID,'')	NOT IN ('ReceivedFromEmp' ,'ReceivedFromOrg', '')
			OR @ToOrgID							IS NULL
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim Status must be Activated, not issued to employee or organization and To Organization field should be filled '	
										+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'ReceiveFromEmp'
	BEGIN

		IF @SimCardStatusID							<> 'Activated'
			OR ISNULL(@SimCardInstallStatusID,'')	NOT IN ('IssuedToEmp' ,'TransferedToEmp')
			OR @LastSimEmpID					IS NULL
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim Status should be Activated and Last sim Employee should be defind '
										+ 'and Sim Install Status should be Issued' + CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

		IF @SimJournalDate > @LastInvoiceDate
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Last invoice date should be greater than or equal Journal date '+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'ReceiveFromOrg'
	BEGIN
				
		IF @SimCardStatusID							<> 'Activated'
			OR ISNULL(@SimCardInstallStatusID,'')	NOT IN ('IssuedToOrg' ,'TransferedToOrg')
			OR @LastSimOrgID					IS NULL
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim Status be should Activated and Last sim Organization should be defind '
										+ 'and Sim Install Status should be Issued' + CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

		IF @SimJournalDate > @LastInvoiceDate
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Last Invoice date must be greater than or equal Journal date '+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'TransferToEmp'
	BEGIN

		IF @SimCardStatusID							<> 'Activated'
			OR ISNULL(@SimCardInstallStatusID,'')	NOT IN ('IssuedToEmp' ,'IssuedToOrg')
			OR @ToEmpID							IS NULL
			OR @LastSimEmpID					IS NULL
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim Status should be Activated and To Employee field should be filled '
										+ 'and Sim Install Status should be Issued' + CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

		IF @SimJournalDate > @LastInvoiceDate
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Last invoice date should be greater than or equal Journal Date '+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE IF @SimJournalTypeID = 'TransferToOrg'
	BEGIN

		IF @SimCardStatusID							<> 'Activated'
			OR ISNULL(@SimCardInstallStatusID,'')	NOT IN ('IssuedToEmp' ,'IssuedToOrg')
			OR @ToOrgID							IS NULL
			OR @LastSimOrgID					IS NULL
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Sim Status should be Activated and To Organization field should be filled '
										+ 'and Sim Install Status should be Issued' + CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

		IF @SimJournalDate > @LastInvoiceDate
		BEGIN

			UPDATE AdminSimJournalTrans
				SET	ValidateCheck	= 0		,
					ValidateNote	= ValidateNote	+ 'Last invoice date should be greater than or equal Journal Date '+ CHAR(13) + CHAR(10)
			WHERE ID = @ID

		END

	END

	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Journal is not allowd, please check validate note in transaction'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحركة غير مسموحة, راجع رسالة التحقق في الحركات'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE AdminSimRequest_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE  [dbo].[AdminSimRequest_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)				DECLARE @AdminSimRequestSeqID			INT
	DECLARE	@RequisitionStatusID			VARCHAR(50)				DECLARE	@RequestDate					DATE

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@RequisitionStatusID		= RequisitionStatusID	, @Code			= Code					,
			@RequestDate				= RequestDate
		FROM AdminSimCardsRequests
	WHERE ID = @ID

	IF @RequisitionStatusID = 'Created' 
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @AdminSimRequestSeqID = AdminSimRequestSeqID
				FROM AdminParameter
			WHERE ID = 1

			IF @AdminSimRequestSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Admin Sim Request Sequence is not defined in admin Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'لم يتم تحديد تسلسل معرف ظلب الشريحة في متغيرات المسؤول' 
				
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END		

			EXECUTE SysSequences_GenerateSequence	@AdminSimRequestSeqID	, 
													@CompanyID				, @RequestDate			, 
													@Code OUTPUT		, @ErrorMessage OUTPUT	, 1
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END

			UPDATE AdminSimCardsRequests
				SET Code = @Code
			WHERE ID = @ID

		END		

	END

END


-- SQL_STORED_PROCEDURE AdminSimRequest_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimRequest_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)				DECLARE @AdminSimRequestSeqID			INT
	DECLARE	@RequisitionStatusID			VARCHAR(50)				DECLARE	@RequestDate					DATE

	DECLARE	@DescriptionEn					NVARCHAR(250)			DECLARE	@DescriptionAr					NVARCHAR(250)

	DECLARE	@SimCardID						INT
	DECLARE @SimCardStatusID				VARCHAR(50)				DECLARE @SimCardInstallStatusID			VARCHAR(50)
	DECLARE	@EmpID							INT						DECLARE	@OrgID							INT
	DECLARE @ProjectID						INT

	DECLARE @EmpFullNameEn					NVARCHAR(250)			DECLARE @EmpFullNameAr					NVARCHAR(250)

	DECLARE	@OrgDescriptionEn				NVARCHAR(250)			DECLARE	@OrgDescriptionAr				NVARCHAR(250)

	DECLARE @SimCardJournalID				INT
	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@RequisitionStatusID		= RequisitionStatusID	, @Code				= Code				,
			@RequestDate				= RequestDate			, @SimCardID		= SimCardID			,
			@EmpID						= EmpID					, @OrgID			= OrgID				,
			@DescriptionEn				= DescriptionEn			, @DescriptionAr	= DescriptionAr		,
			@ProjectID					= ProjectID
		FROM AdminSimCardsRequests
	WHERE ID = @ID

	IF @RequisitionStatusID = 'Requested'
	BEGIN
		
		IF @SimCardID IS NULL
		BEGIN

			SET @ErrorMessage = 'Sim Card is not defind' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الشريحة غير معرف ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT	@SimCardStatusID		= SimCardStatusID			, 
				@SimCardInstallStatusID	= SimCardInstallStatusID 
			FROM AdminSimCards
		WHERE ID = @SimCardID

		IF @SimCardStatusID <> 'Activated' OR @SimCardInstallStatusID IS NOT NULL
		BEGIN
					
			SET @ErrorMessage = 'Sim Status should be activated or there is no any transaction occured on the Sim'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة الشريحة يجب ان تكون مفعلة, ليس هناك اي حركات جرت على الشريحة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @DescriptionEn = 'Automatic Sim Journal from Sim Request : ' + ISNULL(@DescriptionEn, '')
								+ ' - in date : ' + CONVERT(VARCHAR(50), @RequestDate)
		SET @DescriptionAr = ' قيد شريحة اتوماتيكي من طلب الشريحة : ' + ISNULL(@DescriptionAr, '')
								+ ' - بتاريخ : ' + CONVERT(VARCHAR(50), @RequestDate)

		INSERT INTO AdminSimJournals
			(	CompanyID			, JournalDate		, JournalStatusID	, 
				DescriptionEn		, DescriptionAr		, 
				SimRequestID		, CreatedUser		, CreatedDate		, 
				PostedUser			, PostedDate		, Note
			)
		VALUES
			(	@CompanyID			, @RequestDate		, 'Created'			, 
				@DescriptionEn		, @DescriptionAr	, 
				@ID					, @UserID			, GETDATE()			, 
				NULL				, NULL				, NULL
			)

		SET @SimCardJournalID = SCOPE_IDENTITY()

		IF @EmpID IS NOT NULL AND @OrgID IS NULL
		BEGIN
			
			SELECT @EmpFullNameEn = FullNameEn
				FROM HrEmpTable
			WHERE ID = @EmpID

			SET @DescriptionEn = 'Issue Sim to Empolyee ' + ISNULL(@EmpFullNameEn, '') + '- In Date : ' + CONVERT( VARCHAR(50), @RequestDate)
			SET @DescriptionAr = 'Issue Sim to Empolyee ' + ISNULL(@EmpFullNameEn, '') + '- In Date : ' + CONVERT( VARCHAR(50), @RequestDate)

			INSERT INTO AdminSimJournalTrans
				(	CompanyID		, SimCardJournalID			, SimJournalTypeID	, 
					SimCardID		, VendID					, SimCardPackageID	, 
					SimCardStatusID	, SimCardInstallStatusID	, 
					DescriptionEn	, DescriptionAr				, ProjectID			, 
					EmpID			, OrgID						, ToEmpID			, ToOrgID		, 
					LastInvoiceDate	, SimCardRequestID			, ValidateCheck		, ValidateNote	, 
					CreatedUser		, CreatedDate				, Note
				)
			VALUES
				(	@CompanyID		, @SimCardJournalID			, 'IssueToEmp'		, 
					@SimCardID		, NULL						, NULL				, 
					NULL			, NULL						, 
					@DescriptionEn	, @DescriptionAr			, @ProjectID		, 
					NULL			, NULL						, @EmpID			, NULL			, 
					NULL			, @ID						, 1					, NULL			, 
					@UserID			, GETDATE()					, NULL
				)
		END
		ELSE IF @EmpID IS NULL AND @OrgID IS NOT NULL
		BEGIN
			
			SELECT @EmpFullNameEn = FullNameEn
				FROM HrEmpTable
			WHERE ID = @EmpID

			SET @DescriptionEn = 'Issue Sim to Organization ' + ISNULL(@OrgDescriptionEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @RequestDate)
			SET @DescriptionAr = 'Issue Sim to Organization ' + ISNULL(@OrgDescriptionEn, '') + ' - In Date : ' + CONVERT( VARCHAR(50), @RequestDate)

			INSERT INTO AdminSimJournalTrans
				(	CompanyID		, SimCardJournalID			, SimJournalTypeID	, 
					SimCardID		, VendID					, SimCardPackageID	, 
					SimCardStatusID	, SimCardInstallStatusID	, 
					DescriptionEn	, DescriptionAr				, ProjectID			, 
					EmpID			, OrgID						, ToEmpID			, ToOrgID		, 
					LastInvoiceDate	, SimCardRequestID			, ValidateCheck		, ValidateNote	, 
					CreatedUser		, CreatedDate				, Note
				)
			VALUES
				(	@CompanyID		, @SimCardJournalID			, 'IssueToOrg'		, 
					@SimCardID		, NULL						, NULL				, 
					NULL			, NULL						, 
					@DescriptionEn	, @DescriptionAr			, @ProjectID		, 
					NULL			, NULL						, NULL				, @OrgID		, 
					NULL			, @ID						, 1					, NULL			, 
					@UserID			, GETDATE()					, NULL
				)
		END
		ELSE
		BEGIN
					
			SET @ErrorMessage = 'Please selected one option employee or organization'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى اختيار خيار واحد فقط, اما موظف او قسم'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE AdminSimJournals_Create			NULL , @SimCardJournalID , @CompanyID , @UserID , @LanguageID
		EXECUTE AdminSimJournals_Validate		NULL , @SimCardJournalID , @CompanyID , @UserID , @LanguageID
		EXECUTE AdminSimJournals_FinalApprove	NULL , @SimCardJournalID , @CompanyID , @UserID , @LanguageID

		UPDATE AdminSimCardsRequests
			SET RequisitionStatusID	= 'Approved'	,
				PostedUser			= @UserID		,
				POstedDate			= GetDate()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN		

	END

END



-- SQL_STORED_PROCEDURE AdminSimRequest_FirstApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimRequest_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)				DECLARE @AdminSimRequestSeqID			INT
	DECLARE	@RequisitionStatusID			VARCHAR(50)				DECLARE	@RequestDate					DATE

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@RequisitionStatusID		= RequisitionStatusID	, @Code			= Code					,
			@RequestDate				= RequestDate
		FROM AdminSimCardsRequests
	WHERE ID = @ID

	IF @RequisitionStatusID = 'Created'
	BEGIN
		
		UPDATE AdminSimCardsRequests
			SET RequisitionStatusID	= 'Requested'				
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
		
	END

END



-- SQL_STORED_PROCEDURE AdminSimRequest_Reject

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminSimRequest_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)				DECLARE @AdminSimRequestSeqID			INT
	DECLARE	@RequisitionStatusID			VARCHAR(50)				DECLARE	@RequestDate					DATE

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@RequisitionStatusID		= RequisitionStatusID	, @Code			= Code					,
			@RequestDate				= RequestDate
		FROM AdminSimRequest
	WHERE ID = @ID

	IF @RequisitionStatusID = 'Created'
	BEGIN
		
		UPDATE AdminSimRequest
			SET RequisitionStatusID	= 'Rejected'	,
				PostedUser			= @UserID		,
				POstedDate			= GetDate()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
		
	END

END



-- SQL_STORED_PROCEDURE AdminToolsRequest_Create

-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminToolsRequest_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(25)				DECLARE	@ToolsRequestSeqID					INT
	DECLARE	@RequestDate				DATE					DECLARE @RequisitionStatusID				VARCHAR(50)	

	DECLARE @ProjectID					INT						DECLARE	@EmpID								INT
	DECLARE	@OrgID						INT						
	DECLARE	@CountryID					VARCHAR(20)				DECLARE	@CityID								VARCHAR(20)			

	DECLARE @AllowOverBudget			BIT			
				
	DECLARE	@TransID					INT	

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT  @Code			= Code			, 
			@RequestDate	= RequestDate	, @RequisitionStatusID	= RequisitionStatusID	, 
			@EmpID			= EmpID			, @OrgID				= OrgID					, 
			@ProjectID		= ProjectID		, @CountryID			= CountryID				, 
			@CityID			= CityID		, @AllowOverBudget		= AllowOverBudget
		FROM AdminToolsRequest
	WHERE ID = @ID 

	IF @RequisitionStatusID	= 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT	@ToolsRequestSeqID	= ToolsRequestSeqID
				FROM AdminParameter
			WHERE ID = 1

			IF @ToolsRequestSeqID IS NULL 
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Admin Tools Request Sequence is not defined in the Parameter' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل  طلب الأدوات  غير معرف فى المتغيرات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@ToolsRequestSeqID			, 
													@CompanyID					, @RequestDate			, 
													@Code		OUTPUT			, @ErrorMessage OUTPUT	, 1 

			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END

			UPDATE AdminToolsRequest
				SET Code = @Code
			WHERE ID = @ID

		END
		
		IF @ProjectID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Please select Project' 
			 IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى اختيار المشروع'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		IF @EmpID IS NULL
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Employee is not defined' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'الموظف غير معرف'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		IF @OrgID IS NULL
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Organization is not defined' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' القسم غير معرف'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		--## AdminToolsRequestDetails ##-- START
		DECLARE AdminToolsRequestDetails CURSOR FOR 
		SELECT  ID 
			FROM AdminToolsRequestDetails
		WHERE RequestID = @ID
				
		OPEN AdminToolsRequestDetails 
		FETCH NEXT FROM AdminToolsRequestDetails INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
				
			EXECUTE AdminToolsRequestDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM AdminToolsRequestDetails INTO @TransID 

		END
		CLOSE AdminToolsRequestDetails
		DEALLOCATE AdminToolsRequestDetails
		--## AdminToolsRequestDetails ##-- END	

		UPDATE AdminToolsRequest
			SET AllowOverBudget = ISNULL(AllowOverBudget,0)
		WHERE ID = @ID 

	END

END





























-- SQL_STORED_PROCEDURE AdminToolsRequest_FinalApprove

-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminToolsRequest_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RequestDate				DATE					
	DECLARE @RequisitionStatusID		VARCHAR(50)	

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT  @RequestDate			= RequestDate			, 
			@RequisitionStatusID	= RequisitionStatusID	
		FROM AdminToolsRequest
	WHERE ID = @ID 

	IF @RequisitionStatusID	= 'Requested'
	BEGIN

		UPDATE AdminToolsRequest
			SET RequisitionStatusID = 'Approved'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status should be Requested' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END





























-- SQL_STORED_PROCEDURE AdminToolsRequest_FirstApprove

-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminToolsRequest_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RequestDate				DATE					
	DECLARE @RequisitionStatusID		VARCHAR(50)	

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT  @RequestDate			= RequestDate			, 
			@RequisitionStatusID	= RequisitionStatusID	
		FROM AdminToolsRequest
	WHERE ID = @ID 

	IF @RequisitionStatusID	= 'Created'
	BEGIN

		UPDATE AdminToolsRequest
			SET RequisitionStatusID = 'Requested'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status should be Created' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END





























-- SQL_STORED_PROCEDURE AdminToolsRequest_Reject

-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminToolsRequest_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RequestDate				DATE					
	DECLARE @RequisitionStatusID		VARCHAR(50)	

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT  @RequestDate			= RequestDate			, 
			@RequisitionStatusID	= RequisitionStatusID	
		FROM AdminToolsRequest
	WHERE ID = @ID 

	IF @RequisitionStatusID	= 'Requested'
	BEGIN

		UPDATE AdminToolsRequest
			SET RequisitionStatusID = 'Rejected'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status should be Requested' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END





























-- SQL_STORED_PROCEDURE AdminToolsRequest_Validate

-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminToolsRequest_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code							VARCHAR(25)				DECLARE	@ToolsRequestSeqID					INT
	DECLARE	@RequestDate					DATE					DECLARE @RequisitionStatusID				VARCHAR(50)	

	DECLARE @ProjectID						INT						DECLARE	@EmpID								INT
	DECLARE	@OrgID							INT						
	DECLARE	@CountryID						VARCHAR(20)				DECLARE	@CityID								VARCHAR(20)			

	DECLARE @AllowOverBudget				BIT			
				
	DECLARE @CostsheetID					INT						DECLARE @CostsheetControlTypeID				VARCHAR(50)
	DECLARE @FAID							INT						DECLARE @ControlOnLayerID					VARCHAR(50)

	DECLARE @Qty							INT						DECLARE @Qty_Asset							INT
	DECLARE @ConsumedQty_Asset				INT						DECLARE @ConsumedAmount_Asset				DECIMAL(18,6)
	DECLARE @TotalAllocatedCost_Asset		DECIMAL(18,6)			DECLARE @TotalAllocatedCost					DECIMAL(18,6)

	DECLARE @Qty_Details					INT
	DECLARE @ConsumedQty_Details			INT						DECLARE @ConsumedAmount_Details				DECIMAL(18,6)
	DECLARE @TotalAllocatedCost_Details		DECIMAL(18,6)			

	DECLARE	@TransID						INT	

	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT  @Code			= Code			, 
			@RequestDate	= RequestDate	, @RequisitionStatusID	= RequisitionStatusID	, 
			@EmpID			= EmpID			, @OrgID				= OrgID					, 
			@ProjectID		= ProjectID		, @CountryID			= CountryID				, 
			@CityID			= CityID		, @AllowOverBudget		= AllowOverBudget
		FROM AdminToolsRequest
	WHERE ID = @ID 

	IF @RequisitionStatusID	= 'Requested'
	BEGIN

		IF @ProjectID IS NULL
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Please select Project' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى اختيار مشروع'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		IF @EmpID IS NULL
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Employee is not defined' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'الموظف غير معرف'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		IF @OrgID IS NULL
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Organization is not defined' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'الموظف غير معرف'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		--- ### ### ### Validate Costsheet ### ### ### --- START 

		SELECT @CostsheetID = ID  
			FROM GenCostsheets 
		WHERE ProjectID						= @ProjectID
		  AND CONVERT(DATE , @RequestDate)	BETWEEN CONVERT(DATE , EstimatedStartDate) AND CONVERT(DATE , EstimatedEndDate)
		  AND CostsheetStatusID				= 'Approved' 
		
		IF @CostsheetID IS NOT NULL
		BEGIN
				
			SELECT @CostsheetControlTypeID	= CostsheetControlTypeID ,
					@ControlOnLayerID		= ControlOnLayerID
				FROM GenCostsheets 
			WHERE ID = @CostsheetID

			DECLARE GenCostsheetExpenses  CURSOR FOR  
			SELECT	CSA.ID , CE.Qty , CE.TotalAllocatedCost	,
					CSA.Qty , CSA.TotalAllocatedCost , CSA.ConsumedAmount,
					CSA.ConsumedQty	, CE.FAID
				FROM AdminToolsRequestDetails	CE
					INNER JOIN GenCostsheetAssets	CSA	ON CE.FAID = CSA.FAID
						WHERE CSA.CostsheetID	= @CostsheetID
							AND RequestID		= @ID
						
			OPEN GenCostsheetExpenses
									 
			FETCH NEXT FROM GenCostsheetExpenses INTO	@TransID			, @Qty						, @TotalAllocatedCost		,
														@Qty_Asset			, @TotalAllocatedCost_Asset , @ConsumedAmount_Asset		,
														@ConsumedQty_Asset	, @FAID

			WHILE @@FETCH_STATUS = 0   
			BEGIN
				
				
				IF @ControlOnLayerID = 'Master'
				BEGIN

					SET @TotalAllocatedCost_Asset	= ISNULL(@TotalAllocatedCost_Asset,0) - ISNULL(@ConsumedAmount_Asset,0)
					SET @Qty_Asset					= ISNULL(@Qty_Asset,0)	- ISNULL(@ConsumedQty_Asset,0)

					IF @CostsheetControlTypeID	= 'Amount'
					BEGIN
					
						IF ISNULL(@TotalAllocatedCost,0) > ISNULL(@TotalAllocatedCost_Asset,0)
						BEGIN
						
						SET @ErrorMessage = 'Total allocated cost for FA'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
														'not equal the total allocated in cost sheet'
						IF @LanguageID = 2
							SET @ErrorMessage = 'مجموع التكلفة الموزعة للاصل'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
														'لا تساوي مجموع التكلفة الموزعة في جدول التكاليف '

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END
					ELSE IF @CostsheetControlTypeID	 = 'Qty'
					BEGIN
						

						IF ISNULL(@Qty,0) > ISNULL(@Qty_Asset,0)
						BEGIN
						
							IF @LanguageID = 1
								SET @ErrorMessage = 'Quantity of FA expense '+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
														'not equal the quantity in Cost Sheet '
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'كمية مصاريف الاصول '+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
														'لا تساوي الكمية في جدول التكاليف '

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END
					ELSE IF @CostsheetControlTypeID	 = 'Both'
					BEGIN
					
						IF (ISNULL(@TotalAllocatedCost,0) > ISNULL(@TotalAllocatedCost_Asset,0)) OR (ISNULL(@Qty,0) > ISNULL(@Qty_Asset,0))
						BEGIN
						
							IF @LanguageID = 1
								SET @ErrorMessage = 'Amount or Quantity or both For FA'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
														'not equal the Amount or Quantity in cost sheet '
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'مبلغ او كمية الاصل او كلاهما'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
														'لا تساوي جدول التكاليف '

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

				END
				ELSE IF @ControlOnLayerID = 'Details'
				BEGIN
					
					DECLARE GenCostsheetAssetsDetails CURSOR FOR  
					SELECT	Qty , TotalAllocatedCost , ConsumedAmount,
							ConsumedQty	
						FROM GenCostsheetAssetsDetails
							WHERE CostsheetAssetID	= @TransID
							  AND CostsheetID		= @CostsheetID
							  AND FAID				= @FAID
							  AND CONVERT(DATE , @RequestDate) BETWEEN CONVERT(DATE , EstimatedStartDate) AND CONVERT(DATE , EstimatedEndDate) 

					OPEN GenCostsheetAssetsDetails
									 
					FETCH NEXT FROM GenCostsheetAssetsDetails INTO	@Qty_Details			, @TotalAllocatedCost_Details	, @ConsumedAmount_Details		,
																	@ConsumedQty_Details	

					WHILE @@FETCH_STATUS = 0   
					BEGIN
						
						SET @TotalAllocatedCost_Details	= ISNULL(@TotalAllocatedCost_Details,0) - ISNULL(@ConsumedAmount_Details,0)
						SET @Qty_Details					= ISNULL(@Qty_Details,0)	- ISNULL(@ConsumedQty_Details,0)

						IF @CostsheetControlTypeID	= 'Amount'
						BEGIN
					
							IF ISNULL(@TotalAllocatedCost,0) > ISNULL(@TotalAllocatedCost_Details,0)
							BEGIN
						

							SET @ErrorMessage = 'Total allocated cost for FA'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
							'not equal the total allocated in cost sheet'

							IF @LanguageID = 2
							SET @ErrorMessage = 'مجموع التكلفة الموزعة للاصل'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
														'لا تساوي مجموع التكلفة الموزعة في جدول التكاليف '
								RAISERROR(@ErrorMessage , 18 , 1)
								RETURN

							END

						END
						ELSE IF @CostsheetControlTypeID	 = 'Qty'
						BEGIN
						

							IF ISNULL(@Qty,0) > ISNULL(@Qty_Details,0)
							BEGIN
						
								IF @LanguageID = 1
									SET @ErrorMessage = 'Quantity of FA expense '+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
															'not equal the quantity in Cost Sheet '
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'كمية مصاريف الاصول '+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
															'لا تساوي الكمية في جدول التكاليف '
								
								RAISERROR(@ErrorMessage , 18 , 1)
								RETURN
							END

						END
						ELSE IF @CostsheetControlTypeID	 = 'Both'
						BEGIN
					
							IF (ISNULL(@TotalAllocatedCost,0) > ISNULL(@TotalAllocatedCost_Details,0)) OR (ISNULL(@Qty,0) > ISNULL(@Qty_Details,0))
							BEGIN
								
								IF @LanguageID = 1
									SET @ErrorMessage = 'Amount or Quantity or both For FA'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
															'not equal the Amount or Quantity in cost sheet '
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'مبلغ او كمية الاصل او كلاهما'+ '-' + CONVERT(VARCHAR(50),@FAID) + '-'+
															'لا تساوي جدول التكاليف '
								
								RAISERROR(@ErrorMessage , 18 , 1)
								RETURN

							END

						END

						FETCH NEXT FROM GenCostsheetAssetsDetails INTO	@Qty_Details		, @TotalAllocatedCost_Details	, @ConsumedAmount_Details		,
																		@ConsumedQty_Details	
					END

					CLOSE GenCostsheetAssetsDetails    
					DEALLOCATE GenCostsheetAssetsDetails

				END

				FETCH NEXT FROM GenCostsheetExpenses INTO	@TransID			, @Qty						, @TotalAllocatedCost		,
															@Qty_Asset			, @TotalAllocatedCost_Asset , @ConsumedAmount_Asset		,
															@ConsumedQty_Asset	, @FAID
			END

			CLOSE GenCostsheetExpenses    
			DEALLOCATE GenCostsheetExpenses

			--- ### ### ### Validate Costsheet ### ### ### --- END 
		END
		
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Requested' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END





























-- SQL_STORED_PROCEDURE AdminToolsRequestDetails_Create

-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[AdminToolsRequestDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(25)				DECLARE	@ToolsRequestSeqID					INT
	DECLARE	@RequestDate				DATE					DECLARE @RequisitionStatusID				VARCHAR(50)	
		
	DECLARE @FAID						INT			
				
	DECLARE @Qty						INT						DECLARE @UnitCost							DECIMAL(18,6)
	DECLARE @TotalCost					DECIMAL(18, 6)			DECLARE @DepreciationCost					DECIMAL(18, 6)		
	DECLARE @EstimatedHours				DECIMAL(18, 6)			DECLARE @TotalAllocatedCost					DECIMAL(18, 6)
	DECLARE @EstimatedDays				DECIMAL(18, 6)			DECLARE @UsageDepreciationDays				DECIMAL(18, 6)
	DECLARE @DepreciationYears			DECIMAL(18,6)			DECLARE @AcquisitionAmount					DECIMAL(18,6)		

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@FAID				= FAID							,
			@UnitCost			= ISNULL(UnitCost,0)			, @Qty						= ISNULL(Qty,0)				, 
			@TotalCost			= ISNULL(TotalCost,0)			, @UsageDepreciationDays	= UsageDepreciationDays		, 
			@DepreciationCost	= ISNULL(DepreciationCost,0)	, @EstimatedDays			= ISNULL(EstimatedDays,0)	, 
			@TotalAllocatedCost	= ISNULL(TotalAllocatedCost	,0)	
		FROM AdminToolsRequestDetails
	WHERE ID = @ID 

	
	SET @DepreciationYears = 0
	SET @AcquisitionAmount = 0

	SELECT	@DepreciationYears	= ISNULL(DepreciationYears,0)	,
			@AcquisitionAmount	= ISNULL(AcquisitionAmount,0)
		FROM FATable
	WHERE ID = @FAID

	IF @UnitCost = 0
		SET @UnitCost = @AcquisitionAmount

	IF @UsageDepreciationDays = 0
		SET @UsageDepreciationDays = @DepreciationYears * 360
	
	SET @TotalCost		= 0

	SET @TotalCost		= ISNULL(@UnitCost,0) * ISNULL(@Qty,0)

	SET @DepreciationCost	= 0
	SET @DepreciationCost	= @TotalCost / @UsageDepreciationDays

	SET @TotalAllocatedCost	= 0

	SET @TotalAllocatedCost	= @DepreciationCost * @EstimatedDays

	UPDATE AdminToolsRequestDetails
		SET TotalCost				= ISNULL(@TotalCost				,0)	,
			UsageDepreciationDays	= ISNULL(@UsageDepreciationDays	,0)	,
			UnitCost				= ISNULL(@UnitCost				,0)	,
			DepreciationCost		= ISNULL(@DepreciationCost		,0)	,
			TotalAllocatedCost		= ISNULL(@TotalAllocatedCost	,0)
	WHERE ID = @ID

END




























