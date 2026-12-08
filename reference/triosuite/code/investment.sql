-- SQL_STORED_PROCEDURE InvestmentBalanceRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentBalanceRpt_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID	= @ID

END



-- SQL_STORED_PROCEDURE InvestmentContract_CalculateInstallments

-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContract_CalculateInstallments] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Decleration
	BEGIN
		DECLARE	@InvestorID						INT							DECLARE	@InvestmentID						INT
		DECLARE	@InvestmentContractDate			DATE						DECLARE	@InvestmentContractStatusID			VARCHAR(50)
	
		DECLARE	@InvestmentAmount				DECIMAL(18,6)				DECLARE	@MainCurrencyInvestmentAmount		DECIMAL(18,6)
		DECLARE	@InstallmentCount				INT							DECLARE	@InstallmentStartDate				DATE
		DECLARE	@AgreementAmount				DECIMAL(18,6)				DECLARE	@MainCurrencyAgreementAmount		DECIMAL(18,6)

		DECLARE	@CurrencyID						VARCHAR(4)					DECLARE	@MainCurrencyID						VARCHAR(4)
		DECLARE	@ExchangeRate					DECIMAL(18,6)

		DECLARE	@TotalAmount					DECIMAL(18,6)				DECLARE	@MainCurrencyTotalAmount			DECIMAL(18,6)
	
		DECLARE	@InstallmentAmount				DECIMAL(18,6)				DECLARE	@MainCurrencyInstallmentAmount		DECIMAL(18,6)				

		DECLARE	@ErrorMessage					VARCHAR(250)

	END
	--Decleration

	--Select Statements
	BEGIN

		SELECT	@InvestorID					= InvestorID					, 
				@InvestmentID				= InvestmentID					,
				@InvestmentContractDate		= InvestmentContractDate		, 
				@InvestmentContractStatusID	= InvestmentContractStatusID	,
				@InvestmentAmount			= InvestmentAmount				, 
				@InstallmentCount			= InstallmentsNumber			,
				@InstallmentStartDate		= InstallmentsStartDate			, 
				@CurrencyID					= CurrencyID					,
				@MainCurrencyID				= MainCurrencyID				,
				@AgreementAmount			= AgreementAmount
			FROM InvestmentContracts
		WHERE	ID	=	@ID
	END
	--Select Statements

	IF @InvestmentContractStatusID	=	'Created'
	BEGIN
		
		--Validations
		BEGIN
			--Check if the installment date is filled or not
			IF @InstallmentStartDate IS NULL
			BEGIN
			
				SET	@ErrorMessage = '$Investment-0015$'
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			--Check if the installment date is filled or not

			--Check if the installment date is lower than the date of the contract itself
			IF @InstallmentStartDate < @InvestmentContractDate
			BEGIN
				
				SET	@ErrorMessage = '$Investment-0016$'
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			--Check if the installment date is lower than the date of the contract itself

			--Check if installment count is higher than 0
			IF ISNULL(@InstallmentCount, 0) <= 0
			BEGIN
				
				SET	@ErrorMessage = '$Investment-0017$'
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			--Check if installment count is higher than 0

		END
		--Validations
	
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @InvestmentContractDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		END

		--############# Currency #################

		SET @MainCurrencyAgreementAmount	= @AgreementAmount * @ExchangeRate
		SET @MainCurrencyAgreementAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyAgreementAmount , @MainCurrencyID , -1)

		--Creating Installments
		BEGIN
			SET @InstallmentAmount				= @AgreementAmount				/	@InstallmentCount
			SET	@MainCurrencyInstallmentAmount	= @MainCurrencyAgreementAmount	/	@InstallmentCount

			SET @TotalAmount				= 0
			SET @MainCurrencyTotalAmount	= 0
			--Calculate installments
			BEGIN
				
				WHILE @InstallmentCount > 1
				BEGIN
					
					INSERT INTO InvestmentContractInstallments 
					(
						InvestmentID			, InvestorID							, InstallmentDate					,	
						Amount					, MainCurrencyAmount					, Settled							,	
						MainCurrencySettled		, Remaining								, MainCurrencyRemaining				,
						InvestmentContractID	, CurrencyID							, CompanyID		
					)
					VALUES	
					(	
						@InvestmentID			, @InvestorID							, @InstallmentStartDate				,
						@InstallmentAmount		, @MainCurrencyInstallmentAmount		, 0									,	
						0						, @InstallmentAmount					, @MainCurrencyInstallmentAmount	,
						@ID						, @CurrencyID							, @CompanyID
					)

					SET	@TotalAmount				= @TotalAmount				+	@InstallmentAmount
					SET	@MainCurrencyTotalAmount	= @MainCurrencyTotalAmount	+	@MainCurrencyInstallmentAmount
					SET @InstallmentStartDate		= DATEADD (MONTH	,	1	, @InstallmentStartDate)
					SET @InstallmentCount			= @InstallmentCount			-	1

				END

				SET @TotalAmount				= @AgreementAmount				-	@TotalAmount
				SET	@MainCurrencyTotalAmount	= @MainCurrencyAgreementAmount	-	@MainCurrencyTotalAmount

				INSERT INTO InvestmentContractInstallments 
				(
					InvestmentID			, InvestorID			, InstallmentDate					,	
					Amount					, MainCurrencyAmount	, Settled							,	
					MainCurrencySettled		, Remaining				, MainCurrencyRemaining				,
					InvestmentContractID	, CurrencyID			, CompanyID			
				)
				VALUES	
				(	
					@InvestmentID			, @InvestorID				, @InstallmentStartDate			,
					@TotalAmount			, @MainCurrencyTotalAmount	, 0								,	
					0						, @TotalAmount				, @MainCurrencyTotalAmount		,
					@ID						, @CurrencyID				, @CompanyID
				)

			END
		END
		--Creating Installments

		UPDATE InvestmentContracts
			SET	InvestmentContractStatusID	= 'Calculated'	
		WHERE	ID							= @ID
	END
	ELSE
	BEGIN
		SET @ErrorMessage = '$Status-1$' --Status must be created
		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN
	END
END


-- SQL_STORED_PROCEDURE InvestmentContract_ClearInstallments



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContract_ClearInstallments]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @InvestmentContractStatusID					VARCHAR(50)

	SELECT @InvestmentContractStatusID = InvestmentContractStatusID
		FROM InvestmentContracts
	WHERE ID = @ID

	--IF @InvestmentContractStatusID	= 'Calculated'
	BEGIN
		DELETE FROM InvestmentContractInstallments
			WHERE InvestmentContractID	= @ID
	END

	UPDATE InvestmentContracts
		SET InvestmentContractStatusID	= 'Created'
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE InvestmentContractInstallmentModification_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContractInstallmentModification_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvestID							INT							DECLARE	@InvestorID							INT
	DECLARE	@Amount								DECIMAL(18,6)				DECLARE	@InstallmentDate					DATE
	DECLARE	@Settled							DECIMAL(18,6)				DECLARE	@Remaining							DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount					DECIMAL(18,6)				DECLARE	@MainCurrencySettled				DECIMAL(18,6)
	DECLARE	@MainCurrencyRemaining				DECIMAL(18,6)				DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@CurrencyID							VARCHAR(4)
	
	SELECT	@InvestID			=	InvestmentID	,	@InvestorID	=	InvestorID		,	@Amount		=	Amount		,
			@InstallmentDate	=	InstallmentDate	,	@Settled	=	Settled		,	@Remaining	=	Remaining	,
			@MainCurrencyID		=	MainCurrencyID	,	@CurrencyID	=	CurrencyID
		FROM InvestmentContractInstallments
	WHERE ID = @ID
	--SET NOCOUNT ON;
END




-- SQL_STORED_PROCEDURE InvestmentContractModification_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContractModification_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@Code								VARCHAR(50)					DECLARE	@ContractModificationDate					DATE
	DECLARE	@ContractModificationStatus			VARCHAR(50)					DECLARE	@DescriptionEn								NVARCHAR(255)
	DECLARE	@DescriptionAr						NVARCHAR(255)				DECLARE	@CurrencyID									VARCHAR(4)
	DECLARE	@MainCurrencyID						VARCHAR(4)					DECLARE	@InvestmentContractID						INT
	DECLARE	@InvestmentAmount					DECIMAL(18,6)				DECLARE	@MaximumInvestmentAmount					DECIMAL(18,6)
	DECLARE	@InstallmentNumber					DECIMAL(18,0)				DECLARE	@InvestID									INT
	DECLARE	@InvestorID							INT							DECLARE	@InvestTypeID								INT
	DECLARE	@ExchangeRate						DECIMAL(18,6)

	DECLARE	@MaximumTypeInvestmentAmount		DECIMAL(18,6)				DECLARE	@MinimumTypeInvestmentAmount				DECIMAL(18,6)

	DECLARE	@InvestContractModificationSeqID	INT							

	DECLARE	@ErrorMessage						VARCHAR(MAX)

	SELECT	@Code						= Code								, @ContractModificationDate	=	ModificationDate			,	
			@ContractModificationStatus	= ModificationStatusID				, @DescriptionEn			=	DescriptionEn				,
			@DescriptionAr				= DescriptionAr						, @CurrencyID				=	CurrencyID					,
			@MainCurrencyID				= MainCurrencyID					, @InvestmentContractID		=	InvestmentContractID		,
			@InvestmentAmount			= InvestmentAmount					, @MaximumInvestmentAmount	=	MaximumInvestmentAmount		,
			@InstallmentNumber			= InstallmentsNumber				, 
			@InvestorID					= InvestorID						, @InvestTypeID				=	InvestmentTypeID
		FROM InvestmentContractModifications
	WHERE ID = @ID

	SELECT	@MaximumTypeInvestmentAmount	=	MaximumInvestmentAmount	,	
			@MinimumTypeInvestmentAmount	=	MinimumInvestmentAmount
		FROM InvestmentTypes
	WHERE ID = @InvestTypeID

	IF(@ContractModificationStatus = 'Created') 
	BEGIN
		IF @Code = '****'
		BEGIN
			
			SELECT @InvestContractModificationSeqID = InvestmentContractModificationSeqID 
				FROM InvestmentParameter
			
			IF 	@InvestContractModificationSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Invest ID Sequence Is Not Defined In investment Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم الاستثمار غير معرف بمتغيرات الاستثمار' 
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			
			EXECUTE SysSequences_GenerateSequence	@InvestContractModificationSeqID			,
													@CompanyID									, @ContractModificationDate		, 
													@Code OUTPUT								, @ErrorMessage OUTPUT			, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			-- Update InvestInvestmentContractModification
			UPDATE InvestmentContractModifications
				SET Code	= @Code
			WHERE ID = @ID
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ContractModificationDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
		END

		--############# Currency #################

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون منشأة'

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN
	END

END


-- SQL_STORED_PROCEDURE InvestmentContractModification_Validate
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContractModification_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@Code								VARCHAR(50)					DECLARE	@ContractModificationDate					DATE
	DECLARE	@ContractModificationStatus			VARCHAR(50)					DECLARE	@DescriptionEn								NVARCHAR(255)
	DECLARE	@DescriptionAr						NVARCHAR(255)				DECLARE	@CurrencyID									VARCHAR(4)
	DECLARE	@MainCurrencyID						VARCHAR(4)					DECLARE	@InvestmentContractID						INT
	DECLARE	@InvestmentAmount					DECIMAL(18,6)				DECLARE	@MaximumInvestmentAmount					DECIMAL(18,6)
	DECLARE	@InstallmentNumber					DECIMAL(18,0)				DECLARE	@InvestID									INT
	DECLARE	@InvestorID							INT							DECLARE	@InvestTypeID								INT
	DECLARE	@ExchangeRate						DECIMAL(18,6)

	DECLARE	@MaximumTypeInvestmentAmount		DECIMAL(18,6)				DECLARE	@MinimumTypeInvestmentAmount				DECIMAL(18,6)

	DECLARE	@InvestContractModificationSeqID	INT							

	DECLARE	@ErrorMessage						VARCHAR(MAX)

	SELECT	@Code						=	Code								,	@ContractModificationDate	=	ModificationDate			,	
			@ContractModificationStatus	=	ModificationStatusID				,	@DescriptionEn				=	DescriptionEn				,
			@DescriptionAr				=	DescriptionAr						,	@CurrencyID					=	CurrencyID					,
			@MainCurrencyID				=	MainCurrencyID						,	@InvestmentContractID		=	InvestmentContractID		,
			@InvestmentAmount			=	InvestmentAmount					,	@MaximumInvestmentAmount	=	MaximumInvestmentAmount		,
			@InstallmentNumber			=	InstallmentsNumber					,	
			@InvestorID					=	InvestorID							,	@InvestTypeID				=	InvestmentTypeID
		FROM InvestmentContractModifications
	WHERE ID = @ID

	SELECT	@MaximumTypeInvestmentAmount	=	MaximumInvestmentAmount	,	@MinimumTypeInvestmentAmount	=	MinimumInvestmentAmount
		FROM InvestmentTypes
	WHERE ID = @InvestTypeID

	IF(@ContractModificationStatus = 'Created') 
	BEGIN
		--Validations
		BEGIN
			IF @InvestmentAmount > @MaximumInvestmentAmount OR @InvestmentAmount > @MaximumTypeInvestmentAmount
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Investment Amount is higher than the amount allowed' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة الاستثمار اعلى من القيمة المسموح بها'

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END

			IF @InvestmentAmount < @MinimumTypeInvestmentAmount
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Investment amount is lower than the amount allowed' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة الاستثمار اقل من القيمة المسموح بها'

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END

			--IF @InstallmentNumber > 0
			--BEGIN
			--END

		END

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون منشأة'

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN
	END
	
	
END




-- SQL_STORED_PROCEDURE InvestmentContracts_Create
-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContracts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Decleration
	BEGIN
		
		DECLARE	@InvestorID						INT							DECLARE	@InvestmentID							INT
		DECLARE	@InvestmentContractDate			DATE						DECLARE	@InvestmentContractStatusID				VARCHAR(50)
		
		DECLARE	@InvestmentAmount				DECIMAL(18,6)				DECLARE	@MainCurrencyInvestmentAmount			DECIMAL(18,6)
		DECLARE	@InstallmentCount				INT							
		DECLARE	@InvestmentContractCode			VARCHAR(50)					DECLARE	@InvestmentContractSeqID				INT
		DECLARE	@AgreementAmount				DECIMAL(18,6)

		DECLARE	@CurrencyID						VARCHAR(4)					DECLARE	@MainCurrencyID							VARCHAR(4)
		DECLARE	@ExchangeRate					DECIMAL(18,6)

		DECLARE	@InvestmentValue				DECIMAL(18,6)				DECLARE	@MinimumInvestmentAmount				DECIMAL(18,6)
		DECLARE	@MaximumInvestmentAmount		DECIMAL(18,6)				
		DECLARE	@InvestmentAmount_SUM			DECIMAL(18,6)

		DECLARE	@InvestallmentAmount_SUM		DECIMAL(18,6)	
						
		DECLARE	@ErrorMessage					VARCHAR(250)				DECLARE	@Count									INT	

	END

	--Select Statement
	BEGIN
		SELECT	@InvestorID					= InvestorID					, 
				@InvestmentID				= InvestmentID					,
				@InvestmentContractDate		= InvestmentContractDate		, 
				@InvestmentContractStatusID	= InvestmentContractStatusID	,
				@InvestmentAmount			= InvestmentAmount				, 
				@InstallmentCount			= InstallmentsNumber			,
				@CurrencyID					= CurrencyID					,
				@MainCurrencyID				= MainCurrencyID				,
				@InvestmentContractCode		= Code							,
				@AgreementAmount			= AgreementAmount
			FROM InvestmentContracts
		WHERE	ID	=	@ID

		SELECT	@MinimumInvestmentAmount	= InvestmentTypes.MinimumInvestmentAmount	,
				@MaximumInvestmentAmount	= InvestmentTypes.MaximumInvestmentAmount	
			FROM InvestmentTypes
			INNER JOIN InvestmentTable
			ON InvestmentTypes.ID = InvestmentTable.InvestmentTypeID
		WHERE InvestmentTable.ID = @InvestmentID

		SELECT	@InvestmentValue	= InvestmentTable.InvestmentAmount
			FROM InvestmentTable
		WHERE ID = @InvestmentID

	END
	--Select Statement

	IF @InvestmentContractStatusID	=	'Created'
	BEGIN
		IF @InvestmentContractCode = '****'
		BEGIN
			
			SELECT @InvestmentContractSeqID = InvestmentContractSeqID 
				FROM InvestmentParameter
			WHERE ID = 1

			IF 	@InvestmentContractSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = '$Investment-0002$' --Investment Contract Sequence Is Not Defined In investment Parameter
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			
			EXECUTE SysSequences_GenerateSequence	@InvestmentContractSeqID		,
													@CompanyID						, @InvestmentContractDate					, 
													@InvestmentContractCode OUTPUT	, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			-- Update InvestmentContracts
			UPDATE InvestmentContracts
				SET Code	= @InvestmentContractCode
			WHERE ID = @ID
		END

		--### ### ### Currency ### ### ### 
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @InvestmentContractDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		--### ### ### Currency ### ### ### 

		--Validations
		BEGIN
			IF ISNULL(@InvestorID, 0) =	0
			BEGIN
			
				SET	@ErrorMessage = '$Investment-0003$' --Please choose an investor
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		
			IF ISNULL(@InvestmentID, 0)	= 0
			BEGIN
			
				SET	@ErrorMessage = '$Investment-0005$' --Please choose an investment
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@InstallmentCount, 0) > 0
			BEGIN
				
				IF ISNULL(@AgreementAmount, 0) = 0
				BEGIN
			
					SET	@ErrorMessage = '$Investment-0006$' --You cant have installments if you didnt agree on an amount to be paid
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			END
			
			SET @Count	=	0

			--Check if the investor chosen is enrolled into the chosen investment or not
			SELECT @Count	= COUNT(ID) 
				FROM InvestmentContracts
			WHERE InvestorID					= @InvestorID	
			  AND InvestmentID					= @InvestmentID 
			  AND InvestmentContractStatusID	= 'Active'

			IF @Count > 0
			BEGIN
				SET	@ErrorMessage = '$Investment-0004$' --This investor is already enrolled into the investment chosen
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			--Check if the investor chosen is enrolled into the chosen investment or not

			IF @AgreementAmount > 0
			BEGIN
				--If the investment chosne has a type check the following:
				IF ISNULL(@MinimumInvestmentAmount , 0) > 0
				BEGIN

					--check if the payed amount is less than the minimum amount of the investment
					IF @AgreementAmount < ISNULL(@MinimumInvestmentAmount, 0) 
					BEGIN
				
						SET	@ErrorMessage = '$Investment-0007$' --The agreement amount is less than the minimum investment amount declared in the type linked to the investment chosen
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--check if the payed amount is less than the minimum amount of the investment
				END

				IF ISNULL(@MaximumInvestmentAmount, 0) > 0
				BEGIN
					--Check if the payed amount is higher than the maximum amount of the investment
					IF @AgreementAmount > ISNULL(@MaximumInvestmentAmount, 0) 
					BEGIN
				
						SET	@ErrorMessage = '$Investment-0008$' --The agreement amount is more than the maximum amount of the investment type linked to the investment chosen
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--Check if the payed amount is higher than the maximum amount of the investment
				END
			END

			--Maximum investment amount in the contract is filled
			IF ISNULL(@AgreementAmount , 0) > 0
			BEGIN
				--Check if the payed amount is higher than the maximum amount defined in the contract
				IF @InvestmentValue < ISNULL(@AgreementAmount, 0)  
				BEGIN
				
					SET	@ErrorMessage = '$Investment-0009$' --The agreement amount is more than the Investment Value
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				--Check if the payed amount is higher than the maximum amount defined in the contract
			END
			--Maximum investment amount in the contract is filled

			SET @InvestmentAmount_SUM = 0

			SELECT @InvestmentAmount_SUM	= SUM(InvestmentAmount)
				FROM InvestmentContracts
			WHERE InvestmentID = @InvestmentID

			--Check if total investments for the chosne investment is higher than the investment value it self
			IF @InvestmentAmount_SUM > @InvestmentValue
			BEGIN
			
				SET	@ErrorMessage = '$Investment-0012$' --The total amount of investments in this investment is higher than the investment value
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			--Check if total investments for the chosne investment is higher than the investment value it self

			SET @InvestallmentAmount_SUM = 0

			SELECT	@InvestallmentAmount_SUM	= SUM(Amount)  
				FROM InvestmentContractInstallments
			WHERE InvestmentContractID = @ID

			--Check if the sumation of installments amount is equal to the amount of investor investment
			IF ISNULL(@InvestallmentAmount_SUM,@AgreementAmount) <> @AgreementAmount
			BEGIN
			
				SET	@ErrorMessage = '$Investment-0014$' --The Total amount of installment payments does not equal the original amount of the investment payment
				RAISERROR(@ErrorMessage , 18 , 1)	
				RETURN
				
			END
			--Check if the sumation of installments amount is equal to the amount of investor investment

			SET @Count	=	0

			SELECT	@Count	= COUNT(ID)
				FROM InvestmentTable
			WHERE ID							= @InvestmentID
			  AND CONVERT(DATE, InvestmentDate)	> @InvestmentContractDate
		
			--Check if the contract date is higher than the date of the chosen investment
			IF @Count > 0
			BEGIN
			
				SET	@ErrorMessage = '$Investment-0013$' --Contract date cant be less than the date of the investment chosen
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		--Check if the contract date is higher than the date of the chosen investment

			SET @Count = 0

			SELECT	@Count	= COUNT(ID)
				FROM InvestmentContractInstallments
			WHERE InstallmentDate		< @InvestmentContractDate
			  AND InvestmentContractID	= @ID
			
			--Check if one of the installments dates is less than the contracts date
			IF @Count > 0
			BEGIN

				SET @ErrorMessage = '$Investment-0018$' --Please check the dates of installment, they must be higher than the contract date
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN

			END
			--Check if one of the installments dates is less than the contracts date

		END
		--Validations

		SET	@MainCurrencyInvestmentAmount	= @InvestmentAmount * @ExchangeRate
		SET @MainCurrencyInvestmentAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyInvestmentAmount , @MainCurrencyID , -1)

		UPDATE InvestmentContracts
			SET	MainCurrencyInvestmentAmount	= @MainCurrencyInvestmentAmount	,
				ExchangeRate					= @ExchangeRate
		WHERE ID = @ID
	END

END


-- SQL_STORED_PROCEDURE InvestmentContracts_FinalApprove
-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContracts_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvestmentContractStatusID		VARCHAR(50)					DECLARE	@AgreementAmount				DECIMAL(18,6)				
	DECLARE	@InstallmentCount				INT							DECLARE	@InstallmentStartDate			DATE					
	
	DECLARE	@SumOfInstallmentsAmount		DECIMAL(18,6)				DECLARE	@MinimumInstallmentDate			DATE
							
	DECLARE	@ErrorMessage					VARCHAR(255)				DECLARE	@Count							INT

	--Select Statements
	BEGIN
		SELECT	@InvestmentContractStatusID	= InvestmentContractStatusID	,
				@AgreementAmount			= AgreementAmount				, 
				@InstallmentCount			= InstallmentsNumber			,
				@InstallmentStartDate		= InstallmentsStartDate						 
			FROM InvestmentContracts
		WHERE ID = @ID

		SET @Count						= 0
		SET @SumOfInstallmentsAmount	= 0

		SELECT	@SumOfInstallmentsAmount	= SUM(Amount)			, 
				@Count						= COUNT(ID)				, 
				@MinimumInstallmentDate		= MIN(InstallmentDate)
			FROM InvestmentContractInstallments
		WHERE InvestmentContractID	= @ID

	END
	--Select Statements

	IF @InvestmentContractStatusID = 'Created' OR @InvestmentContractStatusID = 'Calculated'
	BEGIN

	--Validations
		BEGIN
		--Check if there are installments inserted for this contract
			IF @Count > 0
			BEGIN
				--Check if installment count is filled 
				IF ISNULL(@InstallmentCount, 0) > 0
				BEGIN
					--Check if installment count does not equal to the number of installments records
					IF @InstallmentCount != @Count
					BEGIN
					
						SET	@ErrorMessage = '$Investment-0019$'
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--Check if installment count does not equal to the number of installments records

					--Check if the first installment date does not equal to the start date
					IF @InstallmentStartDate != @MinimumInstallmentDate
					BEGIN
					
						SET	@ErrorMessage = '$Investment-0021$'
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--Check if the first installment date does not equal to the start date
				
					SET @Count = 0

					SELECT @Count = COUNT(CONVERT(DATE, InstallmentDate)) 
						FROM InvestmentContractInstallments 
					WHERE InvestmentContractID = @ID
					GROUP BY CONVERT(DATE, InstallmentDate ) 
					HAVING COUNT(ID) > 1

					--Check if there is a duplicate date in the installments
					IF @Count > 1
					BEGIN
					
						SET	@ErrorMessage = '$Investment-0022$'
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--Check if there is a duplicate date in the installments

					--Check if total installments amount is equal to the amount of investors investment
					IF ISNULL(@SumOfInstallmentsAmount,@AgreementAmount) != @AgreementAmount
					BEGIN
					
						SET	@ErrorMessage = '$Investment-0023$'
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--Check if total installments amount is equal to the amount of investors investment
				END
				--Check if installment count is filled 
				ELSE
				BEGIN
					SET @Count = 0

					SELECT @Count = COUNT(CONVERT(DATE, InstallmentDate)) 
						FROM InvestmentContractInstallments 
					WHERE InvestmentContractID = @ID
					GROUP BY CONVERT(DATE, InstallmentDate ) 
					HAVING COUNT(ID) > 1

					--Check if there is a duplicate date in the installments
					IF @Count > 1
					BEGIN
					
						SET	@ErrorMessage = '$Investment-0022$'
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--Check if there is a duplicate date in the installments

					----Check if total installments amount is equal to the amount of investors investment
					--IF ISNULL(@SumOfInstallmentsAmount,@AgreementAmount) != @AgreementAmount
					--BEGIN
					
					--	SET	@ErrorMessage = '$Investment-0023$'
					--	RAISERROR(@ErrorMessage , 18 , 1)
					--	RETURN

					--END
					--Check if total installments amount is equal to the amount of investors investment
				END
			END
		--Check if there are installments inserted for this contract
			ELSE
			BEGIN
				--Check if installment count is filled 
				IF ISNULL(@InstallmentCount, 0) > 0 
				BEGIN
				
					SET	@ErrorMessage = '$Investment-0020$'
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				--Check if installment count is filled 

			END
		END
		--Validations
		UPDATE InvestmentContracts
			SET	InvestmentContractStatusID	= 'Active'	,
				PostedUser					= @UserID	,
				PostedDate					= GETDATE()		
		WHERE	ID	=	@ID
	END
	ELSE
	BEGIN
		SET @ErrorMessage = '$Status-2'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END
END




-- SQL_STORED_PROCEDURE InvestmentContracts_Reject



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentContracts_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@InvestmentContractStatusID				VARCHAR(50)			
	--Get Data
	SELECT	@InvestmentContractStatusID	=	InvestmentContractStatusID		
		FROM InvestmentContracts
	WHERE ID = @ID
	--Get Data
	
	IF(@InvestmentContractStatusID = 'Created') 
	BEGIN
		UPDATE	InvestmentContracts
			SET	InvestmentContractStatusID	=	'InActive'	
		WHERE ID = @ID
	END
END




-- SQL_STORED_PROCEDURE InvestmentInformationRpt_Create



-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentInformationRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@InvestmentID							INT						DECLARE	@InvestorDescriptionEn					VARCHAR(255)
	DECLARE	@InvestorDescriptionAr					VARCHAR(255)			DECLARE	@ProfitAmount							DECIMAL(18,6)
	DECLARE	@InvestmentAmount						DECIMAL(18,6)			DECLARE	@InvestmentValue						DECIMAL(18,6)
	DECLARE	@InvestorID								INT		
	DECLARE	@Temp_SqlCommand						VARCHAR(max)		
	
	SELECT @InvestmentID	= InvestmentID
		FROM InvestmentInformationRpt
	WHERE ID = @ID

	DELETE FROM InvestmentInformationTemp
		WHERE RptID = @ID
	
	SELECT	DISTINCT ISNULL(InvestmentContracts.InvestmentAmount,0) as InvestmentAmount			,	
			InvestmentContracts.InvestorID													,	
			CustTable.DescriptionEn	AS	InvestorDescriptionEn			,
			CustTable.DescriptionAr	AS	InvestorDescriptionAr			,
			CustTable.InvestorTypeID AS InvestorType					
		INTO #TempTable	FROM InvestmentContracts
		LEFT JOIN InvestmentProfitDistributionTrans 
		ON InvestmentContracts.InvestmentID = InvestmentProfitDistributionTrans.InvestmentID	
		AND InvestmentContracts.InvestorID	=	InvestmentProfitDistributionTrans.InvestorID
		INNER JOIN CustTable 
		ON InvestmentContracts.InvestorID	=	CustTable.ID
	WHERE		InvestmentContracts.InvestmentID = @InvestmentID
	SET @Temp_SqlCommand = 
		'INSERT INTO InvestmentInformationTemp
		(	RptID							,	InvestorDescriptionEn	,	InvestorDescriptionAr	,	InvestmentAmount	,	InvestorTypeID	,'	+
		'	InvestorID)'																																+
		'SELECT '	+ 
			CONVERT(VARCHAR , @ID)	+	'	,	InvestorDescriptionEn	,	InvestorDescriptionAr	,	InvestmentAmount	,	InvestorType	,'	+
			'InvestorID
			FROM #TempTable'
	EXECUTE (@Temp_SqlCommand)
	DROP TABLE #TempTable
END














-- SQL_STORED_PROCEDURE InvestmentInvestorBalanceRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentInvestorBalanceRpt_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID	= @ID

END



-- SQL_STORED_PROCEDURE InvestmentInvestorInformationRpt_Create




-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentInvestorInformationRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@InvestmentID							INT						DECLARE	@InvestmentDescriptionEn				VARCHAR(255)
	DECLARE	@InvestmentDescriptionAr				VARCHAR(255)			DECLARE	@ProfitAmount							DECIMAL(18,6)
	DECLARE	@InvestmentAmount						DECIMAL(18,6)			DECLARE	@InvestmentValue						DECIMAL(18,6)
	DECLARE	@InvestorID								INT		
	DECLARE	@Temp_SqlCommand						VARCHAR(max)		
	
	SELECT @InvestorID	=	InvestorID
		FROM InvestmentInvestorInformationRpt
	WHERE ID = @ID

	DELETE FROM InvestmentInvestorInformationTemp
		WHERE RptID = @ID
	
	SELECT	InvestmentTable.DescriptionEn AS DescriptionEn																											,	
			InvestmentTable.DescriptionAr AS DescriptionAr																											, 
			InvestmentTable.ID	AS InvestmentID																															,
			(
				SELECT SUM(ProfitAmount) 
					FROM InvestmentProfitDistributions 
				WHERE InvestmentID = InvestmentTable.ID
			)	AS TotalProfit											,
			(
				SELECT SUM(ProfitAmount) 
					FROM InvestmentProfitDistributionTrans 
				WHERE InvestorID	= @InvestorID 
				  AND InvestmentID	=  InvestmentTable.ID
			) AS InvestorProfit	,
			InvestmentContracts.InvestmentAmount	AS InvestmentAmount																						,
			(
				SELECT SUM(InvestmentAmount)	
					FROM InvestmentContracts 
				WHERE InvestmentID = InvestmentTable.ID
			) AS TotalInvestments	
		INTO #TempTable 
		FROM InvestmentTable
		INNER JOIN InvestmentContracts 
		ON InvestmentTable.ID = InvestmentContracts.InvestmentID
	WHERE InvestmentContracts.InvestorID = @InvestorID

	SET @Temp_SqlCommand = 
		'INSERT INTO InvestmentInvestorInformationTemp
		(	RptID							,	InvestmentDescriptionEn	,	InvestmentDescriptionAr	,	InvestmentAmount	,	ProfitAmount	,'	+
		'	InvestmentID					,	TotalInvestmentAmount	,	TotalProfitAmount)'														+
		'SELECT '																																	+ 
			CONVERT(VARCHAR , @ID)	+	'	,	DescriptionEn			,	DescriptionAr			,	InvestmentAmount	,	InvestorProfit	,'	+
			'InvestmentID					,	TotalInvestments		,	TotalProfit '															+
			'FROM #TempTable'
	
	EXECUTE (@Temp_SqlCommand)
	DROP TABLE #TempTable
END














-- SQL_STORED_PROCEDURE InvestmentInvestorStatementRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentInvestorStatementRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE
	DECLARE	@InvestmentID						INT					DECLARE @InvestorID							INT						
	DECLARE @CurrencyID							VARCHAR(4)
	
	SELECT	@FromDate				= CONVERT(DATE , FromDate	)	, @ToDate				= CONVERT(DATE , ToDate )	,
			@InvestorID				= InvestorID					, @CurrencyID			= CurrencyID				
		FROM InvestmentInvestorStatementRpt  
	WHERE ID = @ID
	
	UPDATE InvestmentInvestorStatementRpt
		SET	InvestorCode						= (SELECT Code			FROM CustTable				WHERE ID = InvestmentInvestorStatementRpt.InvestorID	)	,
			InvestorDescriptionAr				= (SELECT DescriptionAr FROM CustTable				WHERE ID = InvestmentInvestorStatementRpt.InvestorID	)	,
			InvestorDescriptionEn				= (SELECT DescriptionEn FROM CustTable				WHERE ID = InvestmentInvestorStatementRpt.InvestorID	)	
		WHERE ID = @ID

	-- Delete Temp Table
	DELETE FROM InvestmentInvestorStatementTemp
		WHERE RptID = @ID

	INSERT INTO InvestmentInvestorStatementTemp
		(	CompanyID					, RptID								, 
			InvestmentID				, InvestmentDescriptionEn			, InvestmentDescriptionAr			,
			InvestorID					, InvestorDescriptionEn				, InvestorDescriptionAr				, InvestorCode	,
			InvestmentContractID		, InvestmentContractDescriptionEn	, InvestmentContractDescriptionAr	,
			Debit						, Credit							,
			MainCurrencyDebit			, MainCurrencyCredit				,
			DescriptionEn				, DescriptionAr						)
	SELECT
			@CompanyID					, @ID							,
			NULL						, NULL							, NULL									,
			NULL						, NULL							, NULL									, NULL			,			
			NULL						, NULL							, NULL									,
			SUM(Debit)					, SUM(Credit)					, 
			SUM(MainCurrencyDebit)		, SUM(MainCurrencyCredit)		,
			'Opening Balance'			, 'رصيد افتتاحي'
		FROM InvestmentJournals IJ
			INNER JOIN InvestmentJournalTrans IJT
				ON IJ.ID	= IJT.InvestmentJournalID
			LEFT JOIN InvestmentTable IT
				ON IT.ID	= IJT.InvestmentID
			LEFT JOIN CustTable	CT
				ON CT.ID	= IJT.InvestorID
			LEFT JOIN InvestmentContracts IC
				ON IC.ID	= IJT.InvestmentContractID
	WHERE IJT.InvestorID	= ISNULL(@InvestorID, IJT.InvestorID)
	  AND IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
	  AND CONVERT(DATE , VoucherDate)	<= CONVERT(DATE,@FromDate)

	INSERT INTO InvestmentInvestorStatementTemp
		(	CompanyID				, RptID								, 
			InvestmentID			, InvestmentDescriptionEn			, InvestmentDescriptionAr			,
			InvestorID				, InvestorDescriptionEn				, InvestorDescriptionAr				, InvestorCode	,
			InvestmentContractID	, InvestmentContractDescriptionEn	, InvestmentContractDescriptionAr	,
			Debit					, Credit							,
			MainCurrencyDebit		, MainCurrencyCredit				,
			DescriptionEn			, DescriptionAr						)
	SELECT
			@CompanyID					, @ID							,
			IJT.InvestmentID			, IT.DescriptionEn				, IT.DescriptionAr					,
			IJT.InvestorID				, CT.DescriptionEn				, CT.DescriptionAr					, CT.Code		,			
			IJT.InvestmentContractID	, IC.DescriptionEn				, IC.DescriptionAr					,
			Debit						, Credit						, 
			MainCurrencyDebit			, MainCurrencyCredit			,
			IJT.DescriptionEn			, IJT.DescriptionAr
		FROM InvestmentJournals IJ
			INNER JOIN InvestmentJournalTrans IJT
				ON IJ.ID	= IJT.InvestmentJournalID
			LEFT JOIN InvestmentTable IT
				ON IT.ID	= IJT.InvestmentID
			LEFT JOIN CustTable	CT
				ON CT.ID	= IJT.InvestorID
			LEFT JOIN InvestmentContracts IC
				ON IC.ID	= IJT.InvestmentContractID
	WHERE IJT.InvestorID	= ISNULL(@InvestorID, IJT.InvestorID)
	  AND IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
	  AND CONVERT(DATE , VoucherDate)	>= CONVERT(DATE,@FromDate)
	  AND CONVERT(DATE , VoucherDate)	<= CONVERT(DATE,@ToDate )
END





-- SQL_STORED_PROCEDURE InvestmentInvestorStatementRpt_Create_tawi
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentInvestorStatementRpt_Create_tawi] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE
	DECLARE	@InvestmentID						INT					DECLARE @InvestorID							INT						
	DECLARE @CurrencyID							VARCHAR(4)
	
	DECLARE	@Companies							VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(250)		DECLARE @CompaniesDescriptionAr				VARCHAR(250)

	DECLARE	@Temp_SqlCommand					VARCHAR(MAX)		

	
	SELECT	--@Companies				= Companies						,
			@FromDate				= CONVERT(DATE , FromDate	)	, @ToDate				= CONVERT(DATE , ToDate )	,
			@InvestorID				= InvestorID					, @CurrencyID			= CurrencyID				
		FROM InvestmentInvestorStatementRpt  
	WHERE ID = @ID
	
	--### @Companies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(10) , ID)
	   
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

	UPDATE InvestmentInvestorStatementRpt
		SET	CompanyID						= @CompanyID																								,
			--CompaniesDescriptionEn			= @CompaniesDescriptionEn																					,
			--CompaniesDescriptionAr			= @CompaniesDescriptionAr																					,
			InvestorCode						= (SELECT Code			FROM CustTable				WHERE ID = InvestmentInvestorStatementRpt.InvestorID					)	,
			InvestorDescriptionAr				= (SELECT DescriptionAr FROM CustTable				WHERE ID = InvestmentInvestorStatementRpt.InvestorID					)	,
			InvestorDescriptionEn				= (SELECT DescriptionEn FROM CustTable				WHERE ID = InvestmentInvestorStatementRpt.InvestorID					)	
		WHERE ID = @ID

	-- Delete Temp Table
	DELETE FROM InvestmentInvestorStatementTemp
		WHERE RptID = @ID

	--BEGIN
	--	DECLARE @SqlCommand		VARCHAR(MAX)
	--	DECLARE	@DimensionID	VARCHAR(50)

	--	DECLARE	@DimID			VARCHAR(50)
	--	DECLARE	@DimData		VARCHAR(50)

	--	CREATE TABLE #DimensionRange(DimID VARCHAR(50) , DimData INT)

	--	DECLARE DimensionTable CURSOR FOR
	--		SELECT ID
	--			FROM DimensionTable

	--	OPEN DimensionTable
	--	FETCH NEXT FROM DimensionTable INTO  @DimensionID

	--	WHILE @@FETCH_STATUS = 0
	--	BEGIN
		
	--		SET @SqlCommand = 'INSERT INTO #DimensionRange(DimID , DimData) VALUES ( ''' + @DimensionID + ''' , 
	--								(SELECT ' + @DimensionID +' FROM Dimensions ' + 
	--									' WHERE LinkedTable = ''CustStatementRpt''' +
	--										+ ' AND LinkedRecordID = ' + CONVERT(VARCHAR(10) , @ID) + ' ))'
	--		EXECUTE (@SqlCommand)		

	--		FETCH NEXT FROM DimensionTable INTO  @DimensionID
	
	--	END

	--	CLOSE DimensionTable
	--	DEALLOCATE  DimensionTable

	--	DELETE #DimensionRange WHERE DimData IS NULL

	--	SET @SqlCommand = ''

	--	DECLARE DimensionRange CURSOR FOR
	--		SELECT DimID , CONVERT(VARCHAR(50) , DimData)
	--			FROM #DimensionRange

	--	OPEN DimensionRange
	--	FETCH NEXT FROM DimensionRange INTO @DimID , @DimData

	--	WHILE @@FETCH_STATUS = 0
	--	BEGIN
		
	--		SET @SqlCommand = @SqlCommand + ' AND Dimensions.' + @DimID + ' = ' + @DimData

	--		FETCH NEXT FROM DimensionRange INTO @DimID , @DimData
	
	--	END

	--	CLOSE DimensionRange
	--	DEALLOCATE  DimensionRange

	--	DROP TABLE #DimensionRange
	--END


	INSERT INTO InvestmentInvestorStatementTemp
	(
		CompanyID					, RptID								, 
		InvestmentID				, InvestmentDescriptionEn			, InvestmentDescriptionAr			,
		InvestorID					, InvestorDescriptionEn				, InvestorDescriptionAr				, InvestorCode	,
		InvestmentContractID		, InvestmentContractDescriptionEn	, InvestmentContractDescriptionAr	,
		Debit						, Credit							,
		MainCurrencyDebit			, MainCurrencyCredit				,
		DescriptionEn				, DescriptionAr		
		
	)

	SELECT
		@CompanyID					, @ID							,
		NULL						, NULL							, NULL									,
		NULL						, NULL							, NULL									, NULL			,			
		NULL						, NULL							, NULL									,
		SUM(Debit)					, SUM(Credit)					, 
		SUM(MainCurrencyDebit)		, SUM(MainCurrencyCredit)		,
		'Opening Balance'			, 'رصيد افتتاحي'
		FROM InvestmentJournals IJ
			INNER JOIN InvestmentJournalTrans IJT
				ON IJ.ID	= IJT.InvestmentJournalID
			LEFT JOIN InvestmentTable IT
				ON IT.ID	= IJT.InvestmentID
			LEFT JOIN CustTable	CT
				ON CT.ID	= IJT.InvestorID
			LEFT JOIN InvestmentContracts IC
				ON IC.ID	= IJT.InvestmentContractID
	WHERE IJT.InvestorID	= ISNULL(@InvestorID, IJT.InvestorID)
	  AND IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
	  AND CONVERT(DATE , VoucherDate)	<= CONVERT(DATE,@FromDate)

	INSERT INTO InvestmentInvestorStatementTemp
	(
		CompanyID				, RptID								, 
		InvestmentID			, InvestmentDescriptionEn			, InvestmentDescriptionAr			,
		InvestorID				, InvestorDescriptionEn				, InvestorDescriptionAr				, InvestorCode	,
		InvestmentContractID	, InvestmentContractDescriptionEn	, InvestmentContractDescriptionAr	,
		Debit					, Credit							,
		MainCurrencyDebit		, MainCurrencyCredit				,
		DescriptionEn			, DescriptionAr
		
	)

	SELECT
		@CompanyID					, @ID							,
		IJT.InvestmentID			, IT.DescriptionEn				, IT.DescriptionAr					,
		IJT.InvestorID				, CT.DescriptionEn				, CT.DescriptionAr					, CT.Code		,			
		IJT.InvestmentContractID	, IC.DescriptionEn				, IC.DescriptionAr					,
		Debit						, Credit						, 
		MainCurrencyDebit			, MainCurrencyCredit			,
		IJT.DescriptionEn			, IJT.DescriptionAr
		FROM InvestmentJournals IJ
			INNER JOIN InvestmentJournalTrans IJT
				ON IJ.ID	= IJT.InvestmentJournalID
			LEFT JOIN InvestmentTable IT
				ON IT.ID	= IJT.InvestmentID
			LEFT JOIN CustTable	CT
				ON CT.ID	= IJT.InvestorID
			LEFT JOIN InvestmentContracts IC
				ON IC.ID	= IJT.InvestmentContractID
	WHERE IJT.InvestorID	= ISNULL(@InvestorID, IJT.InvestorID)
	  AND IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
	  AND CONVERT(DATE , VoucherDate)	>= CONVERT(DATE,@FromDate)
	  AND CONVERT(DATE , VoucherDate)	<= CONVERT(DATE,@ToDate )

	--SELECT * INTO #TempAccountJournals_Trans_O1	FROM 
	--(
	--	SELECT	AccountJournalTrans.*														,
	--			ISNULL((SELECT DescriptionEn 
	--				FROM InvestmentTable  
	--				WHERE ID = InvestmentJournalTrans.InvestmentID
	--			),'Sales Invoices') AS InvestmentDescription									,
	--			InvestmentJournalTrans.InvestmentID AS InvestmentID										,
	--			0	AS InstallmentAmount													,
	--			0	AS RemainingInstallments
	--		FROM AccountJournalTrans
	--		LEFT JOIN InvestmentJournalTrans
	--		ON AccountJournalTrans.ReferenceTableRecordID	=	InvestmentJournalTrans.ID
	--		INNER JOIN SalesInvoices 
	--		ON AccountJournalTrans.ReferenceTableRecordID	=	SalesInvoices.ID
	--		--	LEFT JOIN CustReceiptTransDetails
	--		--ON CustReceiptTrans.ID = CustReceiptTransDetails.CustReceiptTransID
	--	WHERE AccountJournalTrans.AccountID = @InvestorID
	--			--AND (CustReceiptTransDetails.ReferenceTypeID = 'SI')	
	--			AND AccountJournalTrans.ReferenceTableName	IN('SalesInvoices')
	--			AND	AccountJournalTrans.AccountTypeID					= 'Customer'
	--			AND AccountJournalTrans.AccountID						= ISNULL(@InvestorID	, AccountJournalTrans.AccountID)
	--			AND AccountJournalTrans.CurrencyID						= ISNULL(@CurrencyID	, AccountJournalTrans.CurrencyID)
	--			AND CONVERT(DATE , AccountJournalTrans.TransDate)		< @FromDate
	--			AND (@Companies IS NULL
	--				OR TransCompanyID			IN (SELECT CompanyID FROM #Companies))
	--			AND	EXISTS(SELECT InvestmentID 
	--						FROM InvestmentContracts 
	--						WHERE	InvestorID = @InvestorID 
	--							AND AccountJournalTrans.AccountID = ISNULL(@InvestorID , InvestorID) 
	--							AND AccountJournalTrans.AccountTypeID					= 'Customer'
	--						)  
	--	UNION ALL
	--		(SELECT	AccountJournalTrans.*													,
	--				(SELECT DescriptionEn 
	--					FROM InvestmentTable	
	--					WHERE ID = InvestmentJournalTrans.InvestmentID)				AS InvestmentDescription	,
	--				InvestmentJournalTrans.InvestmentID								AS InvestmentID				,
	--				(SELECT	Amount
	--					FROM InvestmentContractInstallments
	--				 WHERE	ID = InvestmentJournalTrans.InvestmentID)	AS InstallmentAmount	,
	--				 (SELECT	COUNT(ID)
	--					FROM InvestmentContractInstallments
	--				 WHERE		Remaining > 0
	--						AND	InvestorID		= @InvestorID
	--						AND	InvestmentID	= InvestmentJournalTrans.InvestmentID)	AS RemainingInstallments
	--			FROM AccountJournalTrans															
	--			INNER JOIN InvestmentJournalTrans
	--			ON AccountJournalTrans.ReferenceTableRecordID	=	InvestmentJournalTrans.ID
	--		WHERE	
	--				AccountJournalTrans.AccountID = @InvestorID 
	--			AND	AccountJournalTrans.AccountTypeID					= 'Customer'
	--			AND AccountJournalTrans.ReferenceTableName				IN('InvestmentJournalTrans')
	--			AND AccountJournalTrans.AccountID						= ISNULL(@InvestorID	, AccountJournalTrans.AccountID)
	--			AND AccountJournalTrans.CurrencyID						= ISNULL(@CurrencyID	, AccountJournalTrans.CurrencyID)
	--			AND CONVERT(DATE , AccountJournalTrans.TransDate)		< @FromDate
	--			AND (@Companies IS NULL
	--				OR TransCompanyID			IN (SELECT CompanyID FROM #Companies))
	--			AND	exists(SELECT InvestmentID 
	--						FROM InvestmentContracts 
	--						WHERE	InvestorID = @InvestorID 
	--							AND AccountJournalTrans.AccountID		= ISNULL(@InvestorID , InvestorID) 
	--							AND AccountJournalTrans.AccountTypeID	= 'Customer')  
	--		)
	--) AS TEMP

	--SET @Temp_SqlCommand = 
	--	'INSERT INTO InvestmentInvestorStatementTemp '																																				+
	--	'(	AccountJournals_TransID	, 				, TransDate				, InvestorID							, DescriptionAr							, DescriptionEn			, '		+
	--	'	Debit					, Credit					, CurrencyID			, ExchangeRate						, MainCurrencyID						, InvestmentID				, '		+
	--	'	MainCurrencyDebit		, MainCurrencyCredit		, Temp					, RptID								, CompanyID								, InvestmentDescriptionEn	, '		+
	--	'	Settled					, Remaining					, InstallmentAmount		, InstallmentCount)'																						+
	--	'SELECT '																																												+
	--	'	NULL					, 1							, NULL					, AccountID							, DescriptionAr							, DescriptionEn			,'		+  
	--	'	0						, 0							, NULL					, 0									, NULL									, InvestmentID				,'		+
	--	'	MainCurrencyDebit		, MainCurrencyCredit		, 0						,' + CONVERT(VARCHAR, @ID)		+ ' , ' + CONVERT(VARCHAR, @CompanyID)+	'	, InvestmentDescription		,'		+
	--	'	Settled					, Remaining					, InstallmentAmount		, RemainingInstallments'																					+
	--	'	FROM #TempAccountJournals_Trans_O1 '																																				+
	--			' LEFT OUTER JOIN Dimensions ON #TempAccountJournals_Trans_O1.ID = Dimensions.LinkedRecordID '																					+
	--				'	AND ISNULL(Dimensions.LinkedTable , ''X'') = ''AccountJournalTrans'''																									+
	--	' WHERE 1 = 1 ' + @SqlCommand 
		
	--EXECUTE (@Temp_SqlCommand)

	--UPDATE InvestmentInvestorStatementTemp
	--	SET TransDate = @FromDate
	--WHERE RptID = @ID

	--DROP TABLE #TempAccountJournals_Trans_O1	
	
	--SELECT * INTO	#TempAccountJournals_Trans_O2 FROM 
	--(
	--	SELECT	AccountJournalTrans.*														,
	--			ISNULL((SELECT DescriptionEn 
	--				FROM InvestmentTable  
	--				WHERE ID = InvestmentJournalTrans.InvestmentID
	--			),'Sales Invoices') AS InvestmentDescription									,
	--			InvestmentJournalTrans.InvestmentID AS InvestmentID										,
	--			0	AS InstallmentAmount													,
	--			0	AS RemainingInstallments
	--		FROM AccountJournalTrans
	--		LEFT JOIN InvestmentJournalTrans
	--		ON AccountJournalTrans.ReferenceTableRecordID	=	InvestmentJournalTrans.ID
	--		INNER JOIN SalesInvoices 
	--		ON AccountJournalTrans.ReferenceTableRecordID	=	SalesInvoices.ID
	--		--	LEFT JOIN CustReceiptTransDetails
	--		--ON CustReceiptTrans.ID = CustReceiptTransDetails.CustReceiptTransID
	--	WHERE AccountJournalTrans.AccountID = @InvestorID
	--			--AND (CustReceiptTransDetails.ReferenceTypeID = 'SI')	
	--			AND AccountJournalTrans.ReferenceTableName	IN('SalesInvoices')
	--			AND	AccountJournalTrans.AccountTypeID					= 'Customer'
	--			AND AccountJournalTrans.AccountID						= ISNULL(@InvestorID	, AccountJournalTrans.AccountID)
	--			AND AccountJournalTrans.CurrencyID						= ISNULL(@CurrencyID	, AccountJournalTrans.CurrencyID)
	--			AND CONVERT(DATE , AccountJournalTrans.TransDate)		>= @FromDate
	--			AND CONVERT(DATE , AccountJournalTrans.TransDate)		<= @ToDate
	--			AND (@Companies IS NULL
	--				OR TransCompanyID			IN (SELECT CompanyID FROM #Companies))
	--			AND	EXISTS(SELECT InvestmentID 
	--						FROM InvestmentContracts 
	--						WHERE	InvestorID = @InvestorID 
	--							AND AccountJournalTrans.AccountID = ISNULL(@InvestorID , InvestorID) 
	--							AND AccountJournalTrans.AccountTypeID					= 'Customer'
	--						)  
	--	UNION ALL
	--		(SELECT	AccountJournalTrans.*											,
	--				(SELECT DescriptionEn 
	--					FROM InvestmentTable	
	--				WHERE ID = InvestmentJournalTrans.InvestmentID) AS InvestmentDescription	,
	--				InvestmentJournalTrans.InvestmentID AS InvestmentID							,
	--				(SELECT	Amount
	--					FROM InvestmentContractInstallments
	--				 WHERE	ID = InvestmentJournalTrans.InvestmentID)	AS InstallmentAmount	,
	--				 (SELECT	COUNT(ID)
	--					FROM InvestmentContractInstallments
	--				 WHERE		Remaining > 0
	--						AND	InvestorID		= @InvestorID
	--						AND	InvestmentID	= InvestmentJournalTrans.InvestmentID)	AS RemainingInstallments

	--			FROM AccountJournalTrans															
	--			INNER JOIN InvestmentJournalTrans
	--			ON AccountJournalTrans.ReferenceTableRecordID	=	InvestmentJournalTrans.ID
	--		WHERE	
	--				AccountJournalTrans.AccountID = @InvestorID 
	--			AND	AccountJournalTrans.AccountTypeID					= 'Customer'
	--			AND AccountJournalTrans.ReferenceTableName				IN('InvestmentJournalTrans')
	--			AND AccountJournalTrans.AccountID						= ISNULL(@InvestorID	, AccountJournalTrans.AccountID)
	--			AND AccountJournalTrans.CurrencyID						= ISNULL(@CurrencyID	, AccountJournalTrans.CurrencyID)
	--				AND CONVERT(DATE , AccountJournalTrans.TransDate)	>= @FromDate
	--				AND CONVERT(DATE , AccountJournalTrans.TransDate)	<= @ToDate
	--			AND (@Companies IS NULL
	--				OR TransCompanyID	IN (SELECT CompanyID FROM #Companies))
	--			AND	exists(SELECT InvestmentID 
	--						FROM InvestmentContracts 
	--						WHERE	InvestorID = @InvestorID 
	--							AND AccountJournalTrans.AccountID		= ISNULL(@InvestorID , InvestorID) 
	--							AND AccountJournalTrans.AccountTypeID	= 'Customer')  
	--		)
	--) AS TEMP

	--SET @Temp_SqlCommand = 
	--	'INSERT INTO InvestmentInvestorStatementTemp '																													+
	--	'(	AccountJournals_TransID				, 			, TransDate		, InvestorID									, DescriptionAr		, DescriptionEn		,	'		+
	--	'	Debit								, Credit				, CurrencyID	, ExchangeRate								, MainCurrencyID	, InvestmentID		,	'		+
	--	'	MainCurrencyDebit					, MainCurrencyCredit	, Temp			, RptID										, CompanyID			,	'		+
	--	'	InvestmentDescriptionEn				, Settled				, Remaining		, InstallmentAmount	, InstallmentCount)'									+
	--	'SELECT '																																					+
	--	'	#TempAccountJournals_Trans_O2.ID	, 			, TransDate		, AccountID									, DescriptionAr		, DescriptionEn		,	'		+
	--	'	Debit								, Credit				, CurrencyID	, ExchangeRate								, MainCurrencyID	, InvestmentID			,	'		+
	--	'	MainCurrencyDebit					, MainCurrencyCredit	, 1				, ' + CONVERT(VARCHAR, @ID)+ '				, TransCompanyID	,	'		+
	--	'	InvestmentDescription				, Settled				, Remaining		, InstallmentAmount	, RemainingInstallments'								+
	--	'	FROM #TempAccountJournals_Trans_O2  '																													+ 
	--				' LEFT OUTER JOIN Dimensions ON #TempAccountJournals_Trans_O2.ID = Dimensions.LinkedRecordID  '													+ 
	--					'AND ISNULL(Dimensions.LinkedTable , ''X'') = ''AccountJournalTrans'''																		+ 
	--	' WHERE 1 = 1 ' + @SqlCommand 
			
	--EXECUTE (@Temp_SqlCommand)
	
	--DROP TABLE #TempAccountJournals_Trans_O2
END





-- SQL_STORED_PROCEDURE InvestmentJournals_Create
-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournals_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @InvestmentID						INT					DECLARE @InvestorID							INT					
	DECLARE @VoucherDate						DATE				DECLARE	@InvestmentJournalCode				VARCHAR(50)
	DECLARE	@InvestmentJournalStatusID			VARCHAR(50)
	DECLARE	@SalesAmountCheck					BIT					DECLARE	@ProfitDistributionID				INT					
	DECLARE	@AutomaticVoucher					BIT

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID						VARCHAR(4)			
	DECLARE @ExchangeRate						DECIMAL(18,6)
						
	DECLARE	@InvestmentJournalSeqID				INT					

	DECLARE	@TransID							INT					
		
	DECLARE	@InvestmentDate						DATE				DECLARE	@InvestmentContractDate				DATE	

	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)		

	SELECT	@InvestmentJournalCode		= Code						, @VoucherDate				= VoucherDate		,
			@InvestmentJournalStatusID	= InvestmentJournalStatusID	, 
			@InvestmentID				= InvestmentID				, @InvestorID				= InvestorID	, 
			@CurrencyID					= CurrencyID				, 
			@ProfitDistributionID		= ProfitDistributionID		, @AutomaticVoucher			= AutomaticVoucher
		FROM InvestmentJournals
	WHERE ID = @ID

	SELECT @InvestmentDate	= InvestmentDate
		FROM InvestmentTable
	WHERE ID = @InvestmentID

	IF @InvestmentJournalStatusID = 'Created'
	BEGIN

		IF @InvestmentJournalCode = '****'
		BEGIN
			
			SELECT @InvestmentJournalSeqID = InvestmentJournalSeqID 
				FROM InvestmentParameter
			WHERE ID = 1
			
			IF @InvestmentJournalSeqID IS NULL
			BEGIN
				SET @ErrorMessage = '$Investment-0024$'
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			
			EXECUTE SysSequences_GenerateSequence	@InvestmentJournalSeqID			,
													@CompanyID						, @VoucherDate			, 
													@InvestmentJournalCode OUTPUT	, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE InvestmentJournals
				SET Code = @InvestmentJournalCode
			WHERE ID = @ID

		END

		--If both investment and investor are filled then check if they have a contract or not
		IF @InvestmentID IS NOT NULL AND @InvestorID IS NOT NULL
		BEGIN
			
			SET @TransCount	= 0

			SELECT @InvestmentContractDate	= InvestmentContractDate
				FROM InvestmentContracts
			WHERE InvestmentID					= @InvestmentID	
			  AND InvestorID					= @InvestorID
			  AND InvestmentContractStatusID	= 'Active'
		
			IF @InvestmentContractDate IS NULL
			BEGIN
				SET @ErrorMessage = '$Investment-0025$' 
				
				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END

			IF @VoucherDate < @InvestmentContractDate
			BEGIN
				SET @ErrorMessage = 'Investment journal date must be higher than the contract date' +
										' that links the chosne investoer and the chosen investment in the header'
				
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END
		END
		--If both investment and investor are filled then check if they have a contract or not

		--Check if voucher date is higher than today's date
		IF @VoucherDate	> CONVERT(DATE , GETDATE())
		BEGIN
			SET @ErrorMessage = '$Date-1$' 
			
			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
		--Check if voucher date is higher than today's date
		
		IF @InvestmentDate IS NOT NULL
		BEGIN
			IF @InvestmentDate > @VoucherDate
			BEGIN
				SET @ErrorMessage = 'Date of investment journal must be higher than the investment date for ' + 
										'the chosen investment in the header'
				
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END
		END

		--if profit distribution is filled then its proposal operation then either salesamount or profit amount must be checked
		IF @ProfitDistributionID IS NOT NULL
		BEGIN
			--Check if investment header is filled or not
			IF @InvestmentID IS NOT NULL
			BEGIN
				
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID) 
					FROM InvestmentProfitDistributions
				WHERE ID			= @ProfitDistributionID 
				  AND InvestmentID	= @InvestmentID

				 --Check if the investment chosen is linked to the profit distribution chosen
				IF @TransCount = 0
				BEGIN
					SET @ErrorMessage = '$Investment-0026$' 
					RAISERROR( @ErrorMessage , 18 , 1 )
					RETURN
				END
				--Check if the investment chosen is linked to the profit distribution chosen
			END
			--Check if investment header is filled or not
		END
		--if profit distribution is filled then its proposal operation then either salesamount or profit amount must be checked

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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @VoucherDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		--############# Currency #################
		
		UPDATE InvestmentJournalTrans
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate
		WHERE InvestmentJournalID = @ID

		DECLARE	InvestmentJournalTrans CURSOR FOR
			SELECT ID
				FROM InvestmentJournalTrans
					WHERE InvestmentJournalID = @ID

		OPEN InvestmentJournalTrans
		
		FETCH NEXT FROM InvestmentJournalTrans INTO	@TransID

		WHILE @@FETCH_STATUS = 0
		BEGIN
		
			EXECUTE InvestmentJournalTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
		
			FETCH NEXT FROM InvestmentJournalTrans INTO @TransID
			
		END 
		
		CLOSE InvestmentJournalTrans 
		DEALLOCATE InvestmentJournalTrans
		
	END
	ELSE
	BEGIN
		SET @ErrorMessage = '$Stauts-1$'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE InvestmentJournals_FinalApprove
-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournals_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvestmentJournalID				INT					DECLARE	@InvestmentJournalCode				VARCHAR(50)
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE	@DescriptionAr						VARCHAR(250)
		
	DECLARE @VoucherDate						DATE				DECLARE	@InvestmentJournalStatusID			VARCHAR(50)
	
	DECLARE	@InvestmentAmount_SUM				DECIMAL(18,6)		DECLARE	@InvestorAmount_SUM					DECIMAL(18,6)
	DECLARE	@CompanyAmount_SUM					DECIMAL(18,6)

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate						DECIMAL(18,6)		

	DECLARE	@InvestmentJournalTransID			INT					DECLARE	@InvestmentContractID				INT
	DECLARE @InvestmentID						INT					DECLARE @InvestorID							INT
	
	DECLARE	@InvestorNameEn						VARCHAR(255)		DECLARE	@InvestorNameAr						VARCHAR(255)
	DECLARE	@InvestorPaymentTermID				INT					DECLARE @InvestorPostingProfileID			INT
	DECLARE	@InvestorInvestmentPostingProfileID	INT

	DECLARE	@ReferenceTransTypeID				VARCHAR(50)

	DECLARE	@Debit								DECIMAL(18,6)		DECLARE	@Credit								DECIMAL(18,6)
	DECLARE	@MainCurrencyDebit					DECIMAL(18,6)		DECLARE	@MainCurrencyCredit					DECIMAL(18,6)
		
	DECLARE @AccountTypeID						VARCHAR(50)			DECLARE @AccountCode						VARCHAR(50)
	DECLARE @AccountID							INT					
	
	DECLARE	@CustPostingProfileID				INT					DECLARE	@VendPostingProfileID				INT
	DECLARE	@InvestmentPostingProfileID			INT					DECLARE	@PostingProfile						INT

	DECLARE	@OffsetAccountTypeID				VARCHAR(50)			DECLARE @OffsetAccountCode					VARCHAR(50)
	DECLARE	@OffsetAccountID					INT					
	
	DECLARE	@OffsetCustPostingProfileID			INT					DECLARE	@OffsetVendPostingProfileID			INT
	DECLARE	@OffsetInvestmentPostingProfileID	INT					DECLARE	@OffsetPostingProfile				INT
	
	DECLARE @JournalNameID						INT
	DECLARE @ID_Journal							INT					DECLARE @VoucherID							VARCHAR(50)
	
	DECLARE @ID_Journal_Trans					INT
	DECLARE	@DescriptionEn_Trans				VARCHAR(250)		DECLARE	@DescriptionAr_Trans				VARCHAR(250)
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT	
	
	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT					DECLARE @CreatedDate						DATE				
	DECLARE @Note								NVARCHAR(250)

	DECLARE	@DimensionID						INT

	DECLARE	@TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@InvestmentJournalID		= ID						, 
			@InvestmentJournalCode		= Code						,
			@VoucherDate				= VoucherDate				,
			@InvestmentJournalStatusID	= InvestmentJournalStatusID ,
			@DescriptionEn				= DescriptionEn				,	
			@DescriptionAr				= DescriptionAr				, 
			@CurrencyID					= CurrencyID	
		FROM InvestmentJournals
	WHERE ID = @ID

	IF @InvestmentJournalStatusID = 'Created'
	BEGIN
	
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @VoucherDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		--############# Currency #################

		--Validations
		BEGIN
		
			SET @TransCount	=	0

			SELECT	@TransCount	= COUNT(ID)
				FROM InvestmentJournalTrans
			WHERE InvestmentJournalID = @ID

			--Check there are any transactions in investment journal trans
			IF @TransCount = 0
			BEGIN
				IF @LanguageID	= 1
					SET @ErrorMessage	=	'Please fill transactions first in the transaction tab before approving'
				ELSE IF @LanguageID	=	2
					SET @ErrorMessage	=	'ارجو ادخال حركات قبل اعتماد المعاملة'
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			--Check there are any transactions in investment journal trans	

		END
		--Validations

		-- #### #### Create Ledger #### #### --
		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT @JournalNameID	= InvestmentJournalJN
				FROM InvestmentParameter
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
			
			SET @VoucherID				= @InvestmentJournalCode
			SET @CreatedUser			= @UserID
			SET @CreatedDate			= GETDATE()
			
			SET @DescriptionEn			= @DescriptionEn + ' In Date ' + CONVERT( VARCHAR(50) , @VoucherDate)
			SET @DescriptionAr			= @DescriptionAr + ' بتاريخ ' + CONVERT( VARCHAR(50) , @VoucherDate)

			SET @ReferenceTableName		= 'InvestmentJournals'
			SET @ReferenceTableRecordID	= @InvestmentJournalID
				
			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
													@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
													@DescriptionEn		, @DescriptionAr			, 						
													@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate	, 
													@ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser		, @CreatedDate				, 
													@CompanyID			, @UserID					, @LanguageID		,
													@Note				, @ErrorMessage OUTPUT

		END
		-- #### #### Create Ledger #### #### --
		
		SET @ReferenceTableName	= 'InvestmentJournalTrans'
		
		DECLARE InvestmentJournalTrans CURSOR FOR
			SELECT	IJT.ID									, IJT.ReferenceTransTypeID			, 
					IJT.InvestmentContractID				, IJT.InvestmentID					, 
					IJT.InvestorID							,
					CT.DescriptionEn						, CT.DescriptionAr					, 
					CT.PaymentTermID						, IJT.InvestorPostingProfileID		, 
					IJT.InvestorInvestmentPostingProfileID	,
					IJT.DescriptionEn						, IJT.DescriptionAr					, 
					IJT.Debit								, IJT.Credit						, 
					IJT.AccountTypeID						, IJT.AccountCode					,
					IJT.AccountID							,
					IJT.CustPostingProfileID				, IJT.VendPostingProfileID			,
					IJT.InvestmentPostingProfileID			,
					IJT.OffsetAccountTypeID					, IJT.OffsetAccountCode				,
					IJT.OffsetAccountID						, 
					IJT.OffsetCustPostingProfileID			, IJT.OffsetVendPostingProfileID	,
					IJT.OffsetInvestmentPostingProfileID	,
					IJT.MainCurrencyDebit					, IJT.MainCurrencyCredit
				FROM InvestmentJournalTrans IJT
						LEFT JOIN CustTable CT ON CT.ID = IJT.InvestorID
			WHERE InvestmentJournalID = @InvestmentJournalID
				
		OPEN InvestmentJournalTrans
			
		FETCH NEXT FROM InvestmentJournalTrans INTO	@InvestmentJournalTransID			, @ReferenceTransTypeID			, 
													@InvestmentContractID				, @InvestmentID					, 
													@InvestorID							, 
													@InvestorNameEn						, @InvestorNameAr				,
													@InvestorPaymentTermID				, @InvestorPostingProfileID		,
													@InvestorInvestmentPostingProfileID	,
													@DescriptionEn_Trans				, @DescriptionAr_Trans			,
													@Debit								, @Credit						, 
													@AccountTypeID						, @AccountCode					,
													@AccountID							,
													@CustPostingProfileID				, @VendPostingProfileID			, 
													@InvestmentPostingProfileID			,
													@OffsetAccountTypeID				, @OffsetAccountCode			,
													@OffsetAccountID					, 
													@OffsetCustPostingProfileID			, @OffsetVendPostingProfileID	,
													@OffsetInvestmentPostingProfileID	,
													@MainCurrencyDebit					, @MainCurrencyCredit
	
		--Create Journal Transactions
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableRecordID	= @InvestmentJournalTransID
			
			-- ## ## ##	## ## ## --
	
			EXECUTE Dimensions_ValidateRecordByReference	@DimensionID			OUTPUT	,
															NULL							, NULL						,
															NULL							, NULL						, 
															NULL							, NULL						,
															NULL							, NULL						, 
															@InvestmentID					,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															100								, 0							,
															0								,
															0								, NULL						,
															0								, 0							,
															0								, 0							,
															@CurrencyID						, @MainCurrencyID			,
															@ExchangeRate					,
															NULL							, 
															@ReferenceTableName				, @ReferenceTableRecordID	,
															0								, 0							,
															'InvestmentJournals'			, @ID						,
															@ReferenceTableName				, @ReferenceTableRecordID	,
															@UserID							, @CreatedDate				,
															0								,
															@CompanyID						, @UserID					,
															@LanguageID						, @ErrorMessage	OUTPUT

			-- ## ## ##	## ## ## --

			IF @Debit > 0
			BEGIN
				
				SET @DescriptionEn_Trans	 = --'Debit Transaction For Investor ' + ISNULL(@InvestorNameEn , '') +
												--' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
												--	+ ' - ' + 
													ISNULL(@DescriptionEn_Trans , ' ')

				SET @DescriptionAr_Trans = --'قيد مدين لمستثمر  ' + ISNULL(@InvestorNameAr , '') +
											--' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
											--	+ ' : ' + 
												ISNULL(@DescriptionAr_Trans , ' ')
				
			END
			ELSE IF @Credit > 0
			BEGIN
				SET @DescriptionEn_Trans	 = --'Credit transaction For Investor ' + ISNULL(@InvestorNameEn , '') +
												--' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													--+ ' - ' + 
													ISNULL(@DescriptionEn_Trans , ' ')
				
				SET @DescriptionAr_Trans = --'قيد دائن لمستثمر  ' + ISNULL(@InvestorNameAr , '') +
											--' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
												--+ ' - ' + 
												ISNULL(@DescriptionAr_Trans , ' ')
			
				SET @DescriptionEn_Trans	 = --'Credit transaction For Investor ' + ISNULL(@InvestorNameEn , '') +
												--' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													--+ ' - ' + 
													ISNULL(@DescriptionEn_Trans , ' ')
				
			END
			ELSE
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Debit or Credit must be grater than zero'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'المدين او الدائن يجب ان يكون اكبر من الصفر'
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			SET @TransCount = 0

			SELECT @TransCount	= COUNT(ID)
				FROM InvestmentJournalTransDetails
			WHERE InvestmentJournalTransID = @InvestmentJournalTransID
				
			IF @TransCount > 0
			BEGIN
				
				UPDATE ICI 
					SET	ICI.Remaining				= ICI.Remaining				-	IJTD.InstallmentAmount		,
						Settled						= ICI.Settled				+	IJTD.InstallmentAmount		,
						MainCurrencySettled			= MainCurrencySettled		+	IJTD.InstallmentAmount		,
						MainCurrencyRemaining		= MainCurrencyRemaining		-	IJTD.InstallmentAmount
					FROM InvestmentContractInstallments ICI
							INNER JOIN InvestmentJournalTransDetails IJTD
								ON ICI.ID = IJTD.InstallmentID
				WHERE IJTD.InvestmentJournalTransID = @InvestmentJournalTransID

			END
			
			/*
				اذا كان الحساب و الحساب المقابل فارغين اكتب قيد مباشر من حساب الاستثمار الى حساب المستثمر او العكس
				مع ملف ترحيل رقم اثنين للاستثمار
				اذا لم يكن الحساب و الحساب المقابل فارغين اذا اكتب اربع اسطر من حساب الاستثمار الى حساب المقابل 
				و من الحساب الى المستثمر او العكس
				اذا كان نوع الحساب استثمار اذا اعطه رقم واحد اذا كان عميل اعطه ملف ترحيل العميل اذا كان مورد
				اعطه ملف ترحيل المورد غير ذلك اعطه رقم اثنين
			*/

			-- ?? فحص اذا كان @AccountID و @OffsetAccountID احدهما فارغ
			-- يجب ان يكونان معبئين او فارغين عندما يكون المستثمر موجود
			--  لكن عندما يكون فقط الاستثمار يكون@AccountID  هو المعبأ
			----يجب ان يكون الحساب المقابل و الحساب معبئان
			--IF @AccountID IS NULL
			--BEGIN
			--	IF @LanguageID = 1
			--		SET @ErrorMessage = 'Account ID is null'
			--	ELSE IF @LanguageID = 2
			--		SET @ErrorMessage = 'الحساب فارغ'
			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN
			--END

			--IF @OffsetAccountID IS NULL
			--BEGIN
			--	IF @LanguageID = 1
			--		SET @ErrorMessage = 'Offset account ID is null'
			--	ELSE IF @LanguageID = 2
			--		SET @ErrorMessage = 'الحساب المقابل فارغ'
			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN
			--END
			----يجب ان يكون الحساب المقابل و الحساب معبئان
			
			-- validation
			BEGIN
				
				IF @InvestmentID IS NULL 
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 1'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 1'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @InvestorInvestmentPostingProfileID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 1-'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 1-'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @InvestorID IS NULL AND @InvestmentContractID IS NOT NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 2'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 2'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @InvestorID IS NOT NULL AND @InvestmentContractID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 3'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 3'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @InvestorID IS NULL AND @InvestorPostingProfileID IS NOT NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 2-'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 2-'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @InvestorID IS NOT NULL AND @InvestorPostingProfileID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 3-'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 3-'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF (@AccountTypeID	IS NOT NULL AND (@AccountID		IS NULL		OR @AccountCode	IS NULL		)) 
				OR (@AccountTypeID	IS NULL		AND (@AccountID		IS NOT NULL	OR @AccountCode	IS NOT NULL	))
				OR (@AccountCode	IS NOT NULL	AND (@AccountID		IS NULL		))
				OR (@AccountCode	IS NULL		AND (@AccountID		IS NOT NULL	))
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 4'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 4'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF (@OffsetAccountTypeID	IS NOT NULL AND (@OffsetAccountID		IS NULL		OR @OffsetAccountCode	IS NULL		)) 
				OR (@OffsetAccountTypeID	IS NULL		AND (@OffsetAccountID		IS NOT NULL	OR @OffsetAccountCode	IS NOT NULL	))
				OR (@OffsetAccountCode		IS NOT NULL	AND (@OffsetAccountID		IS NULL		))
				OR (@OffsetAccountCode		IS NULL		AND (@OffsetAccountID		IS NOT NULL	))
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 5'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 5'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				--IF ISNULL(@ReferenceTransTypeID , '') = ''
				--BEGIN
					
				IF @OffsetAccountTypeID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 6'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 6'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AccountTypeID IS NULL 
					AND (@InvestorID IS NOT NULL
						OR ( @InvestorID IS NULL AND ISNULL(@ReferenceTransTypeID , '-') IN ('ProfitDistribution' , 'Commission')))
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'ERROR 7'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ERROR 7'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				--IF @InvestorID IS NOT NULL
				--BEGIN
				--	IF @AccountTypeID IS NULL
				--	BEGIN
				--		IF @LanguageID = 1
				--			SET @ErrorMessage = 'ERROR 7'
				--		ELSE IF @LanguageID = 2
				--			SET @ErrorMessage = 'ERROR 7'

				--		RAISERROR(@ErrorMessage , 18 , 1)
				--		RETURN

				--	END
				--END
				--ELSE IF @InvestorID IS NULL
				--BEGIN
				--	IF @AccountTypeID IS NOT NULL
				--	BEGIN
				--		IF @LanguageID = 1
				--			SET @ErrorMessage = 'ERROR 8'
				--		ELSE IF @LanguageID = 2
				--			SET @ErrorMessage = 'ERROR 8'

				--		RAISERROR(@ErrorMessage , 18 , 1)
				--		RETURN

				--	END
				--END
				--END
				--ELSE IF @ReferenceTransTypeID = 'Sales'
				--BEGIN
					
				--	IF @OffsetAccountTypeID IS NULL
				--	BEGIN
				--		IF @LanguageID = 1
				--			SET @ErrorMessage = 'ERROR 9'
				--		ELSE IF @LanguageID = 2
				--			SET @ErrorMessage = 'ERROR 9'

				--		RAISERROR(@ErrorMessage , 18 , 1)
				--		RETURN

				--	END

				--	IF @InvestorID IS NOT NULL
				--	BEGIN
				--		IF @AccountTypeID IS NULL
				--		BEGIN
				--			IF @LanguageID = 1
				--				SET @ErrorMessage = 'ERROR 10'
				--			ELSE IF @LanguageID = 2
				--				SET @ErrorMessage = 'ERROR 10'

				--			RAISERROR(@ErrorMessage , 18 , 1)
				--			RETURN

				--		END
				--	END
				--	ELSE IF @InvestorID IS NULL
				--	BEGIN
				--		IF @AccountTypeID IS NOT NULL
				--		BEGIN
				--			IF @LanguageID = 1
				--				SET @ErrorMessage = 'ERROR 11'
				--			ELSE IF @LanguageID = 2
				--				SET @ErrorMessage = 'ERROR 11'

				--			RAISERROR(@ErrorMessage , 18 , 1)
				--			RETURN

				--		END
				--	END
					
				--	/*
				--		اذا كان نوع العملية تخص المبيعات و المستثمر فارغ اذا اكتب القيد من الحساب المقابل الى حساب الاستثمار نفسه او العكس
				--		حسب نوع العملية
				--		و الحساب يجب ان يكون فارغا
				--		غير ذلك يكتب القيد اربع اسطر من حساب المستثمر الى الحساب
				--		و من الحساب المقابل الى حساب الاستثمار
				--	*/
				--END
				--ELSE IF @ReferenceTransTypeID = 'ProfitDistribution'
				--BEGIN
				--	--يجب ان يكون الحساب المقابل و الحساب معبئان
				--	IF @AccountID IS NULL
				--	BEGIN
				--		IF @LanguageID = 1
				--			SET @ErrorMessage = 'Account ID is null'
				--		ELSE IF @LanguageID = 2
				--			SET @ErrorMessage = 'الحساب فارغ'
				--		RAISERROR(@ErrorMessage , 18 , 1)
				--		RETURN
				--	END

				--	IF @OffsetAccountID IS NULL
				--	BEGIN
				--		IF @LanguageID = 1
				--			SET @ErrorMessage = 'Offset account ID is null'
				--		ELSE IF @LanguageID = 2
				--			SET @ErrorMessage = 'الحساب المقابل فارغ'
				--		RAISERROR(@ErrorMessage , 18 , 1)
				--		RETURN
				--	END
					
				--END
				
			END
			-- validation
			
			-- 1 @InvestorID 
			IF @InvestorID IS NOT NULL AND ISNULL(@ReferenceTransTypeID , '') NOT IN ('ProfitDistribution' , 'Commission')
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT		, 0										, 	
																	'Customer'							, @InvestorID							, 
																	@Debit								, @Credit								, 
																	@MainCurrencyDebit					, @MainCurrencyCredit					, 
																	@CurrencyID							, @ExchangeRate							, 
																	@InvestorPostingProfileID			, @InvestorPaymentTermID				, 
																	'Payment'							,
																	@DescriptionEn_Trans				, @DescriptionAr_Trans					, 
																	NULL								, NULL									, 
																	NULL								, NULL									, 
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								,
																	@ReferenceTableName					, @ReferenceTableRecordID				, 
																	''									, 
																	@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID							, @UserID								,
																	@LanguageID							, @ErrorMessage					OUTPUT

				IF ISNULL(@LedgerAccountID_OUT , 0 ) = 0
				BEGIN
					RAISERROR(@ErrorMessage ,18 , 1)
					RETURN
				END

				IF @Debit > 0
				BEGIN
					EXECUTE AccountJournalTransDetails_CreateAutomatic	0										, @ID_Journal								,
																		@Debit									, 0											,
																		@MainCurrencyDebit						, 0											,
																		NULL									, @Exchangerate								,
																		@ID_Journal_Trans						, 								
																		'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
																		'CI'									, @InvestmentJournalID						, 
																		NULL									,
																		0										, ''										,
																		0										, NULL										,
																		@VoucherDate							,
																		0										, @CompanyID								,
																		@UserID									, @LanguageID		
				END
						
			END

			-- 2 @AccountID
			IF @AccountID IS NOT NULL
			BEGIN
				
				--IF @InvestmentID IS NULL 
				--BEGIN
				--	IF @LanguageID = 1
				--		SET @ErrorMessage = 'ERROR 1--'
				--	ELSE IF @LanguageID = 2
				--		SET @ErrorMessage = 'ERROR 1--'

				--	RAISERROR(@ErrorMessage , 18 , 1)
				--	RETURN

				--END

				SET @PostingProfile = NULL

				IF @AccountTypeID = 'Investment'
				BEGIN
					SET @PostingProfile = @InvestmentPostingProfileID
				END
				ELSE IF @AccountTypeID = 'Customer'
				BEGIN
					SET @PostingProfile = @CustPostingProfileID
				END
				ELSE IF @AccountTypeID = 'Vendor'
				BEGIN
					SET @PostingProfile = @VendPostingProfileID
				END
				
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT		, 0										,
																	@AccountTypeID						, @AccountID							, 
																	@Credit								, @Debit								, 
																	@MainCurrencyCredit					, @MainCurrencyDebit					, 
																	@CurrencyID							, @ExchangeRate							, 
																	@PostingProfile						, NULL									, 
																	NULL								, 
																	@DescriptionEn_Trans				, @DescriptionAr_Trans					, 
																	NULL								, NULL									, 
																	NULL								, NULL									, 
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								,
																	@ReferenceTableName					, @ReferenceTableRecordID				, 
																	''									, 
																	@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID							, @UserID								,
																	@LanguageID							, @ErrorMessage					OUTPUT

				IF ISNULL(@LedgerAccountID_OUT , 0 ) = 0
				BEGIN
					RAISERROR(@ErrorMessage ,18 , 1)
					RETURN
				END
					
				IF @AccountTypeID = 'Customer' AND @Credit > 0
				BEGIN
								
					EXECUTE AccountJournalTransDetails_CreateAutomatic	0										, @ID_Journal								,				
																		@Credit									, 0											,
																		@MainCurrencyCredit						, 0											,
																		NULL									, @Exchangerate								,
																		@ID_Journal_Trans						, 								
																		'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
																		'CI'									, @InvestmentJournalID						, 
																		NULL									,
																		0										, ''										,
																		0										, NULL										,
																		@VoucherDate							,
																		0										, @CompanyID								,
																		@UserID									, @LanguageID			
							
				END		
				ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Debit > 0
				BEGIN
					EXECUTE AccountJournalTransDetails_CreateAutomatic	0										, @ID_Journal								,				
																		0										, @Debit									,
																		0										, @MainCurrencyDebit						,
																		NULL									, @Exchangerate								,
																		@ID_Journal_Trans						, 								
																		'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
																		'CI'									, @InvestmentJournalID						, 
																		NULL									,
																		0										, ''										,
																		0										, NULL										,
																		@VoucherDate							,
																		0										, @CompanyID								,
																		@UserID									, @LanguageID	
				END
			END
			
			-- 3 Investment (1 or 2)
			IF @InvestmentID IS NOT NULL AND ISNULL(@ReferenceTransTypeID , '') NOT IN ('ProfitDistribution' , 'Commission')
			BEGIN
				IF @InvestorID IS NULL AND @InvestorInvestmentPostingProfileID <> 1
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'A-ERROR 1'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'A-ERROR 2'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				ELSE IF @InvestorID IS NOT NULL AND @InvestorInvestmentPostingProfileID <> 2
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'B-ERROR 1'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'B-ERROR 2'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT		, 0										, 	
																	'Investment'						, @InvestmentID							,	
																	@Credit								, @Debit								, 
																	@MainCurrencyCredit					, @MainCurrencyDebit					,
																	@CurrencyID							, @ExchangeRate							, 
																	@InvestorInvestmentPostingProfileID	, NULL									, 
																	NULL								,
																	@DescriptionEn_Trans				, @DescriptionAr_Trans					, 
																	NULL								, NULL									, 
																	NULL								, NULL									, 
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								,
																	@ReferenceTableName					, @ReferenceTableRecordID				, 
																	''									, 
																	@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID							, @UserID								,
																	@LanguageID							, @ErrorMessage					OUTPUT
			
				IF ISNULL(@LedgerAccountID_OUT , 0 ) = 0
				BEGIN
					RAISERROR(@ErrorMessage ,18 , 1)
					RETURN
				END
			END

			-- 4 @OffsetAccountID
			--IF @OffsetAccountID IS NOT NULL
			BEGIN
				/*
					اذا كان نوع الحساب المقابل استثمار اذا اعطه ملف ترحيل الاستثمار 1 
					اذا كان نوع الحساب المقابل عميل اعطه ملف ترحيل العميل
					اذا كان نوع الحساب المقابل مورد اذا اعطه ملف ترحيل المورد
					غير ذلك اعطه ملف ترحيل الاستثمار رقم 2
				*/

				SET @OffsetPostingProfile = NULL

				IF @OffsetAccountTypeID = 'Investment'
				BEGIN
					SET @OffsetPostingProfile = @OffsetInvestmentPostingProfileID
				END
				ELSE IF @OffsetAccountTypeID = 'Customer'
				BEGIN
					SET @OffsetPostingProfile = @OffsetCustPostingProfileID
				END
				ELSE IF @OffsetAccountTypeID = 'Vendor'
				BEGIN
					SET @OffsetPostingProfile = @OffsetVendPostingProfileID
				END
					
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT		, 0										,
																	@OffsetAccountTypeID				, @OffsetAccountID						, 
																	@Debit								, @Credit								, 
																	@MainCurrencyCredit					, @MainCurrencyDebit					, 
																	@CurrencyID							, @ExchangeRate							, 
																	@OffsetPostingProfile				, NULL									, 
																	NULL								,
																	@DescriptionEn_Trans				, @DescriptionAr_Trans					, 
																	NULL								, NULL									, 
																	NULL								, NULL									, 
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								,
																	@ReferenceTableName					, @ReferenceTableRecordID				, 
																	''									, 
																	@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID							, @UserID								,
																	@LanguageID							, @ErrorMessage					OUTPUT

				IF ISNULL(@LedgerAccountID_OUT , 0 ) = 0
				BEGIN
					RAISERROR(@ErrorMessage ,18 , 1)
					RETURN
				END

				IF @OffsetAccountTypeID = 'Customer' AND @Debit > 0
				BEGIN
								
					EXECUTE AccountJournalTransDetails_CreateAutomatic
							0										, @ID_Journal								,				
							@Debit									, 0											,
							@MainCurrencyDebit						, 0											,
							NULL									, @Exchangerate								,
							@ID_Journal_Trans						, 								
							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
							'CI'									, @InvestmentJournalID						, 
							NULL									,
							0										, ''										,
							0										, NULL										,
							@VoucherDate							,
							0										, @CompanyID								,
							@UserID									, @LanguageID			
							
				END		
				ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Credit > 0
				BEGIN
					EXECUTE AccountJournalTransDetails_CreateAutomatic
							0										, @ID_Journal								,				
							0										, @Credit									,
							0										, @MainCurrencyCredit						,
							NULL									, @Exchangerate								,
							@ID_Journal_Trans						, 								
							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
							'CI'									, @InvestmentJournalID						, 
							NULL									,
							0										, ''										,
							0										, NULL										,
							@VoucherDate							,
							0										, @CompanyID								,
							@UserID									, @LanguageID	
				END
				
				/*
					اذا كان الحساب و الحساب المقابل فارغين اكتب قيد مباشر من حساب الاستثمار الى حساب المستثمر او العكس
					مع ملف ترحيل رقم اثنين للاستثمار
					اذا لم يكن الحساب و الحساب المقابل فارغين اذا اكتب اربع اسطر من حساب الاستثمار الى حساب المقابل 
					و من الحساب الى المستثمر او العكس
					اذا كان نوع الحساب استثمار اذا اعطه رقم واحد اذا كان عميل اعطه ملف ترحيل العميل اذا كان مورد
					اعطه ملف ترحيل المورد غير ذلك اعطه رقم اثنين
				*/

			END
			
			IF @InvestmentContractID IS NOT NULL
			BEGIN

				UPDATE	InvestmentContracts
					SET	InvestmentAmount		= InvestmentAmount			+ @Credit - @Debit		,
						TotalDebit				= TotalDebit				+ @Debit				,
						TotalCredit				= TotalCredit				+ @Credit				,
						MainCurrencyTotalDebit	= MainCurrencyTotalDebit	+ @MainCurrencyDebit	,
						MainCurrencyTotalCredit	= MainCurrencyTotalCredit	+ @MainCurrencyCredit	
				WHERE ID = @InvestmentContractID
				  AND ISNULL(@ReferenceTransTypeID , '') NOT IN ('ProfitDistribution' , 'Commission')

				SET @TransCount = 0
		
				SELECT @TransCount = COUNT(ID) 
					FROM InvestmentContracts
				WHERE ID			= @InvestmentContractID 
				  AND TotalDebit	> TotalCredit

				IF @TransCount > 0
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Total debit cannot be higher than total credit for contract with ID : ' 
												+ CONVERT(VARCHAR(50), @InvestmentContractID)
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'قيمة المدين اعلى من قيمة الدائن' 
			
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				SET @TransCount = 0

				SELECT @TransCount	= COUNT(ID)
					FROM InvestmentContracts
				WHERE ID				= @InvestmentContractID
				  AND InvestmentAmount	> AgreementAmount
				  AND AgreementAmount	> 0

				IF @TransCount > 0
				BEGIN
					SET @ErrorMessage = 'You cant have the investment amount higher than the agreed amount in contract number : ' 
											+ CONVERT(VARCHAR(50), @InvestmentContractID)
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				SELECT	@CompanyAmount_SUM		= CompanyAmount		,
						@InvestmentAmount_SUM	= InvestmentAmount	,
						@InvestorAmount_SUM		= InvestorAmount
					FROM InvestmentTable
				WHERE ID = @InvestmentID 

				IF @InvestmentAmount_SUM	<> @CompanyAmount_SUM + @InvestorAmount_SUM
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Investment amount for investment with ID - ' + CONVERT(VARCHAR(50), @InvestmentID) + 
											' does not equal to total of investor amount and company amount'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'قيمة الاستثمار للاستثمار رقم - ' +  CONVERT(VARCHAR(50), @InvestmentID) +
											' لا تساوي مجموع استثمار الشركة و استثمار المستثمرين'
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END
			END

			FETCH NEXT FROM InvestmentJournalTrans INTO	@InvestmentJournalTransID			, @ReferenceTransTypeID			, 
														@InvestmentContractID				, @InvestmentID					, 
														@InvestorID							, 
														@InvestorNameEn						, @InvestorNameAr				,
														@InvestorPaymentTermID				, @InvestorPostingProfileID		,
														@InvestorInvestmentPostingProfileID	,
														@DescriptionEn_Trans				, @DescriptionAr_Trans			,
														@Debit								, @Credit						, 
														@AccountTypeID						, @AccountCode					,
														@AccountID							,
														@CustPostingProfileID				, @VendPostingProfileID			, 
														@InvestmentPostingProfileID			,
														@OffsetAccountTypeID				, @OffsetAccountCode			,
														@OffsetAccountID					, 
														@OffsetCustPostingProfileID			, @OffsetVendPostingProfileID	,
														@OffsetInvestmentPostingProfileID	,
														@MainCurrencyDebit					, @MainCurrencyCredit
	
		END
		
		CLOSE InvestmentJournalTrans
		DEALLOCATE  InvestmentJournalTrans		

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

		UPDATE InvestmentJournals
			SET InvestmentJournalstatusID	= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		,
				LedgerVoucherID				= @VoucherID	
		WHERE ID = @ID
	END
	ELSE
	BEGIN

		SET @ErrorMessage = '$Status-1$'
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END



-- SQL_STORED_PROCEDURE InvestmentJournals_FinalApprove_OLD


-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournals_FinalApprove_OLD] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Decleration
	BEGIN
		DECLARE	@InvestmentJournalID				INT					DECLARE @DescriptionEn							VARCHAR(255)
		DECLARE	@DescriptionAr						VARCHAR(255)		DECLARE @InvestmentID							INT
		DECLARE @InvestorID							INT					DECLARE @VoucherDate							DATE
		DECLARE	@InvestmentJournalStatusID			VARCHAR(50)			DECLARE	@AutoJournal							BIT

		DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID							VARCHAR(4)
		DECLARE @ExchangeRate						DECIMAL(18,6)		

		DECLARE	@InvestmentJournalTransID			INT					DECLARE	@TransInvestmentID						INT					
		DECLARE	@TransInvestorID					INT					DECLARE	@InvestmentInstallmentID				INT
		DECLARE	@InvestmentContractID				INT

		DECLARE	@Debit								DECIMAL(18,6)		DECLARE	@Credit									DECIMAL(18,6)
		DECLARE	@MainCurrencyDebit					DECIMAL(18,6)		DECLARE	@MainCurrencyCredit						DECIMAL(18,6)
		
		DECLARE	@TotalDebit							DECIMAL(18,6)		DECLARE	@TotalCredit							DECIMAL(18,6)
		DECLARE	@MainCurrencyTotalDebit				DECIMAL(18,6)		DECLARE	@MainCurrencyTotalCredit				DECIMAL(18,6)

		DECLARE @AccountTypeID						VARCHAR(50)			DECLARE @AccountID								INT					
		DECLARE	@OffsetAccountTypeID				VARCHAR(50)			DECLARE	@OffsetAccountID						INT					
		DECLARE	@OffsetPostingProfile				INT
	
		DECLARE	@ReferencePaid						DECIMAL(18,6)		DECLARE	@ReferenceRemaining						DECIMAL(18,6)		
		DECLARE	@ReferenceCreditTransaction			BIT					DECLARE	@ReferenceDebitTransaction				BIT					
		DECLARE	@ReferenceProfitDistributionTransID	INT					DECLARE	@ReferenceType							VARCHAR(50)

		DECLARE	@CustEnName							VARCHAR(255)		DECLARE	@CustArName								VARCHAR(255)
		DECLARE @CustPostingProfileID				INT					DECLARE	@CustPaymentTermID						INT

		DECLARE	@Remaining							DECIMAL(18,6)		DECLARE	@MainCurrencyRemaining					DECIMAL(18,6)
		
		DECLARE @Note								VARCHAR(500)		

		DECLARE @JournalNameID						INT					DECLARE @JournalStatusID						VARCHAR(50)			
		DECLARE @VoucherID							VARCHAR(50)			DECLARE @ID_Journal								INT
		DECLARE	@DimensionTransID_IN				INT					DECLARE @ID_Journal_Trans_Cust					INT	
		DECLARE	@DescriptionEn_Trans				VARCHAR(250)		DECLARE	@DescriptionAr_Trans					VARCHAR(250)
		DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT				INT
		DECLARE @ID_Journal_Trans					INT					DECLARE @JournalTransDetails_ReferenceID		INT	
		DECLARE @JournalTransDetails_Reference		VARCHAR(50)
		DECLARE	@ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID					INT	
		DECLARE	@ReferenceRecordDueDate				DATE
	
		DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate							DATE
		DECLARE @CreatedUser						VARCHAR(50)			DECLARE @CreatedDate							DATE				
	
		DECLARE @ErrorMessage						VARCHAR(250)		DECLARE	@Count									INT
						
	END
	--Decleration

	--Select Statements
	BEGIN
		SELECT	@InvestmentJournalID		= ID						, 
				@InvestmentJournalStatusID	= InvestmentJournalStatusID ,
				@DescriptionEn				= DescriptionEn				,	
				@DescriptionAr				= DescriptionAr				, 
				@InvestmentID				= InvestmentID				,	
				@InvestorID					= InvestorID				, 
				@VoucherDate				= VoucherDate				,
				@CurrencyID					= CurrencyID				,
				@AutoJournal				= AutoJournal	
			FROM InvestmentJournals
		WHERE ID = @ID
	END
	--Select Statements

	IF @InvestmentJournalStatusID = 'Created'
	BEGIN
		--############# Currency #################
		BEGIN
			SET @MainCurrencyID = DBO.Currency_MainCurrency()
			IF( @CurrencyID IS NULL )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Currency IS NULL ' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'العملة غير موجودة ' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END
		
			IF( @MainCurrencyID IS NULL )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Main Currency IS NULL ' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'العملة الرئيسية غير موجودة' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END
		
			IF( @CurrencyID = @MainCurrencyID ) 
			BEGIN
				SET @ExchangeRate = 1
			END
			ELSE 
			BEGIN
				SET @ExchangeRate = DBO.Currency_ExchangeRate(@CurrencyID , @VoucherDate , 0 )
			END
		
			IF ( ISNULL(@ExchangeRate , 0 ) = 0 )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equale Zero' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'معدل الصرف غير موجود أو يساوى صفر'

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END	
		END

		--############# Currency #################

		--Validations
		BEGIN
		
			SET @Count	=	0

			SELECT	@Count	= COUNT(ID)
				FROM InvestmentJournalTrans
			WHERE InvestmentJournalID = @ID

			--Check there are any transactions in investment journal trans
			IF	ISNULL(@Count , 0) = 0
			BEGIN
				IF @LanguageID	= 1
					SET @ErrorMessage	=	'Please fill transactions first in the transaction tab before approving'
				ELSE IF @LanguageID	=	2
					SET @ErrorMessage	=	'ارجو ادخال حركات قبل اعتماد المعاملة'
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END
			--Check there are any transactions in investment journal trans	

		END
		--Validations

		-- #### #### Create Ledger #### #### --
		IF @ID_Journal IS NULL
		BEGIN
			SELECT @JournalNameID	= InvestmentJournalJN
				FROM InvestmentParameter
			WHERE ID = 1

			IF( @JournalNameID IS NULL )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'اسم دفتر القيد فارغ'
			
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END
			
									
			SET @JournalStatusID	= 'Created'
			SET @CreatedUser		= @UserID			
			SET @CreatedDate		= GETDATE()
			
			SET @DescriptionAr		= @DescriptionAr + ' بتاريخ ' + CONVERT( VARCHAR(50) , @VoucherDate)
			SET @DescriptionEn		= @DescriptionEn + ' In Date ' + CONVERT( VARCHAR(50) , @VoucherDate)

			SET @MainCurrencyID		= DBO.Currency_MainCurrency()

			SET @ReferenceTableName		= 'InvestmentJournals'
			SET @ReferenceTableRecordID	= @InvestmentJournalID
				
			EXECUTE AccountJournal_CreateAutomatic 
						@JournalNameID		, @VoucherDate				,
						@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
						@DescriptionEn		, @DescriptionAr			, 						
						@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		, 
						@ReferenceTableName	, @ReferenceTableRecordID	,
						@CreatedUser		, 
						@CreatedDate		, @CompanyID				, @UserID				, @LanguageID		,
						@Note				, @ErrorMessage OUTPUT
	
		END			
		-- #### #### Create Ledger #### #### --

		SET	@TotalDebit					=	0
		SET	@TotalCredit				=	0
		SET @MainCurrencyTotalCredit	=	0
		SET @MainCurrencyTotalDebit		=	0
	
		DECLARE InvestmentJournalTrans CURSOR FOR
			SELECT	ID									, InvestorID							, InvestmentID							, 
					AccountTypeID						, AccountID								, DescriptionAr							, 
					DescriptionEn						, Debit									, Credit								, 
					InvestmentInstallmentID				, ProfitDistributionTransID				,  
					ReferencePaid						, ReferenceRemaining					, CreditTransaction						,
					DebitTransaction					, ReferenceType							, OffsetAccountTypeID					, 
					OffsetAccountID						, InvestmentContractID
				FROM InvestmentJournalTrans
			WHERE InvestmentJournalID = @InvestmentJournalID
				
		OPEN InvestmentJournalTrans
			
		FETCH NEXT FROM InvestmentJournalTrans INTO 
					@InvestmentJournalTransID			, @TransInvestorID						, @TransInvestmentID					, 
					@AccountTypeID						, @AccountID							, @DescriptionAr_Trans					, 
					@DescriptionEn_Trans				, @Debit								, @Credit								, 
					@InvestmentInstallmentID			, @ReferenceProfitDistributionTransID	,  
					@ReferencePaid						, @ReferenceRemaining					, @ReferenceCreditTransaction			, 
					@ReferenceDebitTransaction			, @ReferenceType						, @OffsetAccountTypeID					, 
					@OffsetAccountID					, @InvestmentContractID
	
		--Create Journal Transactions
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @MainCurrencyDebit	= ROUND ( @Debit  * @ExchangeRate , 2 )
			SET @MainCurrencyCredit	= ROUND ( @Credit * @ExchangeRate , 2 )

			--Set total debit and credit for it to be added to the total credit and debit in the contract for the investor
			SET	@TotalCredit	= ISNULL(@Credit, 0)
			SET	@TotalDebit		= ISNULL(@Debit, 0)
			--End

			SET @ReferenceTableName			= 'InvestmentJournalTrans'
			SET @ReferenceTableRecordID		= @InvestmentJournalTransID

			SET	@MainCurrencyTotalDebit		= ISNULL(@MainCurrencyDebit, 0)
			SET	@MainCurrencyTotalCredit	= ISNULL(@MainCurrencyCredit, 0)
			--Set Main Currency Debit and total debit

			--Get Investor Information
			BEGIN
				SELECT	@CustPostingProfileID	= CustPostingProfileID	, 
						@CustEnName				= DescriptionEn			,
						@CustArName				= DescriptionAr			, 
						@CustPaymentTermID		= CustPaymentTermID
					FROM CustTable
				WHERE ID = @TransInvestorID
			END
			--Get Investor Information

			--If this journal is not automated then check for the following under other wise just create journals
			IF @AutoJournal = 0
			BEGIN 
				--Get the settled amount and remaining amount for the selected installment if installment is filled
				IF @InvestmentInstallmentID > 0
				BEGIN
					SELECT	@Remaining				= Remaining					,	
							@MainCurrencyRemaining	= MainCurrencyRemaining
						FROM InvestmentContractInstallments
					WHERE ID = @InvestmentInstallmentID

					--If its a credit transaction and not related to profit distribution check if credit is lower than the remaining installment if yes then update it with the new values
					IF	@Credit	> 0 AND ISNULL(@ReferenceProfitDistributionTransID, 0) = 0
					BEGIN
						IF	@Credit	<=	@Remaining	AND	@MainCurrencyCredit <= @MainCurrencyRemaining
						BEGIN
							UPDATE	InvestmentContractInstallments
								SET	Remaining				= Remaining					-	@Credit						,
									Settled					= Settled					+	@Credit						,
									MainCurrencySettled		= MainCurrencySettled		+	@MainCurrencyCredit			,
									MainCurrencyRemaining	= MainCurrencyRemaining		-	@MainCurrencyCredit
							WHERE ID = @InvestmentInstallmentID

						END	
						ELSE
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Credit - ' + CAST(@Credit as varchar) +' - is higher than the amount remaining of the installment  - ' + CAST(@Remaining as varchar)
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'قيمة المدفوع - ' + CAST(@Credit as varchar) +' - اعلى من قيمة ما تبقى من الدفعة  - ' + CAST(@Remaining as varchar)
			
							RAISERROR(@ErrorMessage , 18 , 1 )
							RETURN
						END
					END
					--If its a credit transaction and not related to profit distribution check if credit is lower than the remaining installment if yes then update it with the new values
				
					--If its a debit update the remaining with the new amount
					ELSE IF @Debit  > 0 AND ISNULL(@ReferenceProfitDistributionTransID, 0) = 0
					BEGIN
						UPDATE	InvestmentContractInstallments
							SET	Remaining				=	Remaining				+	@Debit							,
								MainCurrencyRemaining	=	MainCurrencyRemaining	-	@MainCurrencyDebit
						WHERE	ID = @InvestmentInstallmentID
					END
					--If its a debit update the remaining with the new amount
				END
				--Get the settled amount and remaining amount for the selected installment if installment is filled

				--Check if installment is not and its not a profit distribution related trans
				ELSE IF	ISNULL(@InvestmentInstallmentID , 0) = 0 --AND ISNULL(@ReferenceProfitDistributionTransID, 0) = 0 
				BEGIN
					--If its a credit transaction then see if the investor has installments if yet then he must pay those first
					IF @ReferenceCreditTransaction = 1
					BEGIN
						SET @Count	=	0

						SELECT @Count	=	COUNT(ID)
							FROM InvestmentContractInstallments
						WHERE InvestmentID		= @TransInvestmentID 
						  AND InvestorID		= @TransInvestorID

						IF @Count > 0
						BEGIN	
							IF @LanguageID = 1
								SET @ErrorMessage = 'Please choose an installment'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'ارجو اختيار قسط' 
			
							RAISERROR(@ErrorMessage , 18 , 1 )
							RETURN
						END
					END
					--If its a credit transaction then see if the investor has installments if yet then he must pay those first
				END
				--Check if installment is not and its not a profit distribution related trans

				--If its credit transaction then create journal transaction with credit
				IF	ISNULL(@ReferenceCreditTransaction, 0) = 1 
				BEGIN
					SET @DescriptionAr_Trans = 'قيد دائن لمستثمر  ' + ISNULL(@CustArName , '') +
												' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
					SET @DescriptionEn_Trans	 = 'Credit transaction For Investor ' + ISNULL(@CustEnName , '') +
													' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
														+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')
					--Create journal transactions
					BEGIN
						--If both account ID and offset account ID are empty then the ledger will be from investemnt account with posting profile 2 to customer account
						IF ISNULL(@AccountID, 0) = 0 AND ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
					
							--From investment account 
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Investment'					, @TransInvestmentID					,	
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					,
									@CurrencyID						, @ExchangeRate							, 
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--From investment account 
							
							--to customer account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						, 
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						,	
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--to customer account

						END
						--If both account ID and offset account ID are empty then the ledger will be from investemnt account with posting profile 2 to customer account
						ELSE
						BEGIN
							--Both account ID and Offset account ID must be filled
							IF ISNULL(@AccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END

							IF ISNULL(@OffsetAccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Offset account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب المقابل فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
							--Both account ID and Offset account ID must be filled

							--if the offset account id is investment then set investment posting profile to 1 else put it 2
							IF @OffsetAccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--if the offset account id is investment then set investment posting profile to 1 else put it 2

							--From Investment account 
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Investment'					, @TransInvestmentID					, 
									@Credit							, @Debit								,	
									@MainCurrencyCredit				, @MainCurrencyDebit					,	
									@CurrencyID						, @ExchangeRate							,	
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--From Investment account

							--to offset account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@OffsetAccountTypeID			, @OffsetAccountID						, 
									@Debit							, @Credit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--to offset account

							--Set investment posting profile to 1 if the account type is investment other wise set it to 2
							IF @AccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--Set investment posting profile to 1 if the account type is investment other wise set it to 2

							--from account ID
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@AccountTypeID					, @AccountID							, 
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--from account ID

							--if the account type is customer do account journal trans details
							IF @AccountTypeID = 'Customer'
							BEGIN
								EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Credit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID
							END									    

							--to Customer Account ID
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						, 
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--to Customer Account ID

						END
					END
					--Create journal transactions
				END
				--If its credit transaction then create journal transaction with credit

				--if the transaction is debit then create journal transaction with debit
				ELSE IF ISNULL(@ReferenceDebitTransaction, 0) = 1
				BEGIN
					SET @DescriptionAr_Trans = 'قيد مدين لمستثمر  ' + ISNULL(@CustArName , '') +
												' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
					SET @DescriptionEn_Trans	 = 'Debit Transaction For Investor ' + ISNULL(@CustEnName , '') +
													' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
														+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')
					
					--Create Transaction
					BEGIN
					--If both account ID and offset account ID are empty then the ledger will be from customer account to investment account with posting profile 2
						IF ISNULL(@AccountID, 0) = 0 AND ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
					
							--From customer account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						, 
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--From customer account

							--Create Account journal trans details
							BEGIN
								EXECUTE AccountJournalTransDetails_CreateAutomatic
										0										, @ID_Journal								,				
										@Debit									, 0											,
										@MainCurrencyDebit						, 0											,
										NULL									, @Exchangerate								,
										@ID_Journal_Trans						, 								
										'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
										'CI'									, @InvestmentJournalID						, 
										@ID_Journal_Trans						,
										0										, ''										,
										0										, NULL										,
										@ReferenceRecordDueDate					,
										0										, @CompanyID								,
										@UserID									, @LanguageID			
							END
							--Create Account journal trans details

							--To investment account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						, 
									'Investment'					, @InvestmentID							, 
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--To investment account

						END
						--If both account ID and offset account ID are empty then the ledger will be from customer account to investment account with posting profile 2
						ELSE
						BEGIN
							--Both account ID and Offset account ID must be filled
							IF ISNULL(@AccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END

							IF ISNULL(@OffsetAccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Offset account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب المقابل فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
							--Both account ID and Offset account ID must be filled

							IF @OffsetAccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--from offset account 
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@OffsetAccountTypeID			, @OffsetAccountID						,	
									@Debit							, @Credit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--from offset account 

							IF @OffsetAccountTypeID = 'Customer'
							BEGIN
								
								EXECUTE AccountJournalTransDetails_CreateAutomatic
										0										, @ID_Journal								,				
										@Debit									, 0											,
										@MainCurrencyDebit						, 0											,
										NULL									, @Exchangerate								,
										@ID_Journal_Trans						, 								
										'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
										'CI'									, @InvestmentJournalID						, 
										@ID_Journal_Trans						,
										0										, ''										,
										0										, NULL										,
										@ReferenceRecordDueDate					,
										0										, @CompanyID								,
										@UserID									, @LanguageID			
							
							END		
							--To investment account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Investment'					, @TransInvestmentID					,	
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--To investment account

							IF @AccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--from customer account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						,	
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--from customer account
							--Account journal trans
							BEGIN						 
								EXECUTE AccountJournalTransDetails_CreateAutomatic
										0										, @ID_Journal								,				
										@Debit									, 0											,
										@MainCurrencyDebit						, 0											,
										NULL									, @Exchangerate								,
										@ID_Journal_Trans						, 								
										'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
										'CI'									, @InvestmentJournalID						, 
										@ID_Journal_Trans						,
										0										, ''										,
										0										, NULL										,
										@ReferenceRecordDueDate					,
										0										, @CompanyID								,
										@UserID									, @LanguageID			
							END
							--Account journal trans
							--To account ID
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@AccountTypeID					, @AccountID							, 
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					,
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--To account ID

							IF @AccountTypeID = 'Vendor'
							BEGIN

								EXECUTE AccountJournalTransDetails_CreateAutomatic 
									0						, @ID_Journal					,
									0						, @Debit						,
									0						, @MainCurrencyDebit			,
									NULL					, @ExchangeRate					, 
									@ID_Journal_Trans		, 									
									@ReferenceTableName		, @InvestmentJournalTransID		,
									'Journal Trans'			, @InvestmentJournalID			,
									NULL					,
									0						, ''							,
									0						,
									NULL					,
									NULL					,
									0						, @CompanyID					,
									@UserID					, @LanguageID
							END
						END
					END
					--Create Transaction

				END
				--if the transaction is debit then create journal transaction with debit
			END
			--If this journal is not automated then check for the following under other wise just create journals

			--Automated journal coming from profit distribution
			ELSE
			BEGIN
				
				SET @DescriptionAr_Trans = 'قيد دائن لمستثمر  ' + ISNULL(@CustArName , '') +
												' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
				SET @DescriptionEn_Trans	 = 'Credit transaction For Investor ' + ISNULL(@CustEnName , '') +
												' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')

				--Check if the transaction is profit distribution transaction (Coming from proposal [Profit Distribution Transaction])
				BEGIN
					--Check if credit is higher than the remaining amount
					IF @Credit > @ReferenceRemaining
					BEGIN	
						IF @LanguageID = 1
							SET @ErrorMessage = 'The amount of credit is higher than the remaining amount ' 
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'قيمة الدائن اكبر من القيمة المتبقية'

						RAISERROR( @ErrorMessage , 18 , 1 )
						RETURN
					END
					--Check if credit is higher than the remaining amount
				END
				--Check if the transaction is profit distribution transaction (Coming from proposal [Profit Distribution Transaction])

				IF @ReferenceType = 'Sales'
				BEGIN
					--Both account ID and Offset account ID must be filled
					IF @TransInvestorID IS NULL
					BEGIN
						
						IF @AccountID > 0
						BEGIN
							SET @ErrorMessage = 'Please dont remove account id from transaction number - ' + CONVERT(VARCHAR(50), @InvestmentJournalTransID)
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END

						IF @OffsetAccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@OffsetAccountTypeID			, @OffsetAccountID						,	
								@Debit							, @Credit								, 
								@MainCurrencyCredit				, @MainCurrencyDebit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--from offset account 

						IF @OffsetAccountTypeID = 'Customer' AND @Debit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Credit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Credit									,
									0										, @MainCurrencyCredit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								'Investment'					, @TransInvestmentID					, 
								@Credit							, @Debit								,	
								@MainCurrencyCredit				, @MainCurrencyDebit					,	
								@CurrencyID						, @ExchangeRate							,	
								2								, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END

					END
					ELSE
					BEGIN
						IF ISNULL(@AccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END

						IF ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Offset account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب المقابل فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END
						--Both account ID and Offset account ID must be filled

					--if the offset account id is investment then set investment posting profile to 1 else put it 2
						IF @OffsetAccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END
						--if the offset account id is investment then set investment posting profile to 1 else put it 2
					
						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								'Customer'						, @TransInvestorID						, 
								@Debit							, @Credit								, 
								@MainCurrencyDebit				, @MainCurrencyCredit					, 
								@CurrencyID						, @ExchangeRate							, 
								@CustPostingProfileID			, @CustPaymentTermID					, 
								'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						
						IF @Debit > 0
						BEGIN
							--Create Account journal trans details
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							--Create Account journal trans details
						END
						
						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@OffsetAccountTypeID			, @OffsetAccountID						,	
								@Credit							, @Debit								, 
								@MainCurrencyCredit				, @MainCurrencyDebit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--from offset account 

						IF @OffsetAccountTypeID = 'Customer' AND @Debit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Credit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Credit									,
									0										, @MainCurrencyCredit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								'Investment'					, @TransInvestmentID					, 
								@Debit							, @Credit								,	
								@MainCurrencyCredit				, @MainCurrencyDebit					,	
								@CurrencyID						, @ExchangeRate							,	
								2								, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END

						IF @AccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END

						
						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@AccountTypeID					, @AccountID							, 
								@Credit							, @Debit								, 
								@MainCurrencyCredit				, @MainCurrencyDebit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--To account ID


						IF @AccountTypeID = 'Customer' AND @Debit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @AccountTypeID = 'Vendor' AND @Credit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Credit									,
									0										, @MainCurrencyCredit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END
					END
				END
				ELSE
				BEGIN
					--IF ISNULL(@TransInvestorID, 0) = 0
					BEGIN
						IF ISNULL(@AccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END

						IF ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Offset account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب المقابل فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END
						--Both account ID and Offset account ID must be filled

						--if the offset account id is investment then set investment posting profile to 1 else put it 2
						IF @OffsetAccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END
						--if the offset account id is investment then set investment posting profile to 1 else put it 2

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@OffsetAccountTypeID			, @OffsetAccountID						,	
								@Debit							, @Credit								, 
								@MainCurrencyCredit				, @MainCurrencyDebit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--from offset account 

						IF @OffsetAccountTypeID = 'Customer' AND @Debit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Credit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Credit									,
									0										, @MainCurrencyCredit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

						IF @AccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@AccountTypeID					, @AccountID							, 
								@Credit							, @Debit								, 
								@MainCurrencyCredit				, @MainCurrencyDebit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--To account ID

						IF @AccountTypeID = 'Customer' AND @Debit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @AccountTypeID = 'Vendor' AND @Credit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Credit									,
									0										, @MainCurrencyCredit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									@ID_Journal_Trans						,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

					END
				END
				----If Credit Transaction then do the following
				--IF	ISNULL(@ReferenceCreditTransaction, 0) = 1 
				--BEGIN
					
				--	SET @ReferencePaid		=	@ReferencePaid		+ @Credit
				--	SET @ReferenceRemaining	=	@ReferenceRemaining - @ReferencePaid

				--	--If Its sales then it records journal trans with the sales amount coming from profit distribution
				--	IF @ReferenceType = 'Sales'
				--	BEGIN
						
				--		--From Investment account 
				--		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--				0								, @ID_Journal							, @VoucherID						,	
				--				'Investment'					, @TransInvestmentID					, 
				--				@Credit							, @Debit								,	
				--				@MainCurrencyCredit				, @MainCurrencyDebit					,	
				--				@CurrencyID						, @ExchangeRate							,	
				--				2								, NULL									, 
				--				NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--				NULL							, NULL									, 
				--				NULL							, NULL									, NULL								,
				--				NULL							,
				--				@ReferenceTableName				, @ReferenceTableRecordID				, 
				--				''								, @DimensionTransID_IN					, @CompanyID						, 
				--				NULL							, NULL									,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				@UserID							, @LanguageID							, 
				--				@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--				@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--		IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--		BEGIN
				--			RAISERROR(@ErrorMessage ,18 , 1)
				--			RETURN
				--		END

				--		IF @AccountTypeID = 'Investment'
				--		BEGIN
				--			SET @OffsetPostingProfile = 1
				--		END

				--		ELSE 
				--		BEGIN
				--			SET @OffsetPostingProfile = 2
				--		END

				--		IF @AccountID > 0
				--		BEGIN
				--			--To account ID
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					@AccountTypeID					, @AccountID						, 
				--					@Debit							, @Credit								, 
				--					@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--					@CurrencyID						, @ExchangeRate							, 
				--					@OffsetPostingProfile			, NULL									, 
				--					NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--To account ID
				--		END
				--		ELSE
				--		BEGIN
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--				0								, @ID_Journal							, @VoucherID						,	
				--				'Investment'					, @TransInvestmentID					, 
				--				@Debit							, @Credit								,	
				--				@MainCurrencyCredit				, @MainCurrencyDebit					,	
				--				@CurrencyID						, @ExchangeRate							,	
				--				2								, NULL									, 
				--				NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--				NULL							, NULL									, 
				--				NULL							, NULL									, NULL								,
				--				NULL							,
				--				@ReferenceTableName				, @ReferenceTableRecordID				, 
				--				''								, @DimensionTransID_IN					, @CompanyID						, 
				--				NULL							, NULL									,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				@UserID							, @LanguageID							, 
				--				@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--				@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--		END

				--		IF @OffsetAccountTypeID = 'Vendor'
				--		BEGIN

				--			EXECUTE AccountJournalTransDetails_CreateAutomatic 
				--				0						, @ID_Journal					,
				--				0						, @Credit						,
				--				0						, @MainCurrencyDebit			,
				--				NULL					, @ExchangeRate					, 
				--				@ID_Journal_Trans		, 									
				--				@ReferenceTableName		, @InvestmentJournalTransID		,
				--				'Journal Trans'			, @InvestmentJournalID			,
				--				NULL					,
				--				0						, ''							,
				--				0						,
				--				NULL					,
				--				NULL					,
				--				0						, @CompanyID					,
				--				@UserID					, @LanguageID
				--		END

				--		--To Investment account 
				--		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--				0								, @ID_Journal							, @VoucherID						,	
				--				'Investment'					, @TransInvestmentID					, 
				--				@Debit							, @Credit								,	
				--				@MainCurrencyCredit				, @MainCurrencyDebit					,	
				--				@CurrencyID						, @ExchangeRate							,	
				--				2								, NULL									, 
				--				NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--				NULL							, NULL									, 
				--				NULL							, NULL									, NULL								,
				--				NULL							,
				--				@ReferenceTableName				, @ReferenceTableRecordID				, 
				--				''								, @DimensionTransID_IN					, @CompanyID						, 
				--				NULL							, NULL									,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				@UserID							, @LanguageID							, 
				--				@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--				@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--		IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--		BEGIN
				--			RAISERROR(@ErrorMessage ,18 , 1)
				--			RETURN
				--		END
				--		--To Investment account

				--	END
				--	--If Its sales then it records journal trans with the sales amount coming from profit distribution
					
				--	--Else then its credit transactions for investors
				--	ELSE
				--	BEGIN
				--		--Calculate Company share and record it in journal transaction
				--		IF ISNULL(@TransInvestorID, 0) = 0
				--		BEGIN
				--			--from offset account 
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					@OffsetAccountTypeID			, @OffsetAccountID						,	
				--					@Credit							, @Debit								, 
				--					@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--					@CurrencyID						, @ExchangeRate							, 
				--					@OffsetPostingProfile			, NULL									, 
				--					NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--from offset account 
								
				--			--if the account type is customer do account journal trans details
				--			IF @AccountTypeID = 'Customer'
				--			BEGIN
				--				EXECUTE AccountJournalTransDetails_CreateAutomatic
				--					0										, @ID_Journal								,				
				--					@Credit									, 0											,
				--					@MainCurrencyDebit						, 0											,
				--					NULL									, @Exchangerate								,
				--					@ID_Journal_Trans						, 								
				--					'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
				--					'CI'									, @InvestmentJournalID						, 
				--					@ID_Journal_Trans						,
				--					0										, ''										,
				--					0										, NULL										,
				--					@ReferenceRecordDueDate					,
				--					0										, @CompanyID								,
				--					@UserID									, @LanguageID
				--			END									    

				--			--To account ID
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					@AccountTypeID					, @AccountID							, 
				--					@Debit							, @Credit								, 
				--					@MainCurrencyCredit				, @MainCurrencyDebit					,
				--					@CurrencyID						, @ExchangeRate							, 
				--					@OffsetPostingProfile			, NULL									, 
				--					NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--To account ID

				--			IF @AccountTypeID = 'Vendor'
				--			BEGIN

				--				EXECUTE AccountJournalTransDetails_CreateAutomatic 
				--					0						, @ID_Journal					,
				--					0						, @Credit						,
				--					0						, @MainCurrencyDebit			,
				--					NULL					, @ExchangeRate					, 
				--					@ID_Journal_Trans		, 									
				--					@ReferenceTableName		, @InvestmentJournalTransID		,
				--					'Journal Trans'			, @InvestmentJournalID			,
				--					NULL					,
				--					0						, ''							,
				--					0						,
				--					NULL					,
				--					NULL					,
				--					0						, @CompanyID					,
				--					@UserID					, @LanguageID
				--			END
				--		END
				--		--Calculate Company share and record it in journal transaction
				--		ELSE
				--		BEGIN
				--			--if the offset account id is investment then set investment posting profile to 1 else put it 2
				--			--IF @OffsetAccountTypeID = 'Investment'
				--			--BEGIN
				--			--	SET @OffsetPostingProfile = 1
				--			--END

				--			--ELSE 
				--			--BEGIN
				--			--	SET @OffsetPostingProfile = 2
				--			--END
				--			--if the offset account id is investment then set investment posting profile to 1 else put it 2

				--			----From Investment account 
				--			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--			--		0								, @ID_Journal							, @VoucherID						,	
				--			--		'Investment'					, @TransInvestmentID					, 
				--			--		@Credit							, @Debit								,	
				--			--		@MainCurrencyCredit				, @MainCurrencyDebit					,	
				--			--		@CurrencyID						, @ExchangeRate							,	
				--			--		2								, NULL									, 
				--			--		NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--			--		NULL							, NULL									, 
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							,
				--			--		@ReferenceTableName				, @ReferenceTableRecordID				, 
				--			--		''								, @DimensionTransID_IN					, @CompanyID						, 
				--			--		NULL							, NULL									,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		@UserID							, @LanguageID							, 
				--			--		@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--			--		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--			--IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			--BEGIN
				--			--	RAISERROR(@ErrorMessage ,18 , 1)
				--			--	RETURN
				--			--END
				--			--From Investment account

				--			----to offset account
				--			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--			--		0								, @ID_Journal							, @VoucherID						,	
				--			--		@OffsetAccountTypeID			, @OffsetAccountID						, 
				--			--		@Debit							, @Credit								, 
				--			--		@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--			--		@CurrencyID						, @ExchangeRate							, 
				--			--		@OffsetPostingProfile			, NULL									, 
				--			--		NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--			--		NULL							, NULL									, 
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							,
				--			--		@ReferenceTableName				, @ReferenceTableRecordID				, 
				--			--		''								, @DimensionTransID_IN					, @CompanyID						, 
				--			--		NULL							, NULL									,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		@UserID							, @LanguageID							, 
				--			--		@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--			--		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
				--			--IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			--BEGIN
				--			--	RAISERROR(@ErrorMessage ,18 , 1)
				--			--	RETURN
				--			--END
				--			----to offset account

				--			--Set investment posting profile to 1 if the account type is investment other wise set it to 2
				--			IF @AccountTypeID = 'Investment'
				--			BEGIN
				--				SET @OffsetPostingProfile = 1
				--			END

				--			ELSE 
				--			BEGIN
				--				SET @OffsetPostingProfile = 2
				--			END
				--			--Set investment posting profile to 1 if the account type is investment other wise set it to 2

				--			IF @AccountID > 0
				--			BEGIN
				--				--from account ID
				--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--						0								, @ID_Journal							, @VoucherID						,	
				--						@AccountTypeID					, @AccountID							, 
				--						@Credit							, @Debit								, 
				--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--						@CurrencyID						, @ExchangeRate							, 
				--						@OffsetPostingProfile			, NULL									, 
				--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--						NULL							, NULL									, 
				--						NULL							, NULL									, NULL								,
				--						NULL							,
				--						@ReferenceTableName				, @ReferenceTableRecordID				, 
				--						''								, @DimensionTransID_IN					, @CompanyID						, 
				--						NULL							, NULL									,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						@UserID							, @LanguageID							, 
				--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--				BEGIN
				--					RAISERROR(@ErrorMessage ,18 , 1)
				--					RETURN
				--				END
				--				--from account ID
				--			END
				--			ELSE
				--			BEGIN
				--				--From Investment account 
				--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--						0								, @ID_Journal							, @VoucherID						,	
				--						'Investment'					, @TransInvestmentID					, 
				--						@Credit							, @Debit								,	
				--						@MainCurrencyCredit				, @MainCurrencyDebit					,	
				--						@CurrencyID						, @ExchangeRate							,	
				--						2								, NULL									, 
				--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--						NULL							, NULL									, 
				--						NULL							, NULL									, NULL								,
				--						NULL							,
				--						@ReferenceTableName				, @ReferenceTableRecordID				, 
				--						''								, @DimensionTransID_IN					, @CompanyID						, 
				--						NULL							, NULL									,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						@UserID							, @LanguageID							, 
				--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--				BEGIN
				--					RAISERROR(@ErrorMessage ,18 , 1)
				--					RETURN
				--				END
				--				--From Investment account
				--			END
				--			--if the account type is customer do account journal trans details
				--			IF @AccountTypeID = 'Customer'
				--			BEGIN
				--				EXECUTE AccountJournalTransDetails_CreateAutomatic
				--					0										, @ID_Journal								,				
				--					@Credit									, 0											,
				--					@MainCurrencyDebit						, 0											,
				--					NULL									, @Exchangerate								,
				--					@ID_Journal_Trans						, 								
				--					'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
				--					'CI'									, @InvestmentJournalID						, 
				--					@ID_Journal_Trans						,
				--					0										, ''										,
				--					0										, NULL										,
				--					@ReferenceRecordDueDate					,
				--					0										, @CompanyID								,
				--					@UserID									, @LanguageID
				--			END									    

				--			--to Customer Account ID
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					'Customer'						, @TransInvestorID						, 
				--					@Debit							, @Credit								, 
				--					@MainCurrencyDebit				, @MainCurrencyCredit					, 
				--					@CurrencyID						, @ExchangeRate							, 
				--					@CustPostingProfileID			, @CustPaymentTermID					, 
				--					'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--to Customer Account ID
				--		END
				--		--Calculate Company share and record it in journal transaction
				--	END
				--	--Else then its credit transactions for investors
				--END
				----If Credit Transaction then do the following

				----If Debit Transaction then do the following
				--ELSE IF ISNULL(@ReferenceDebitTransaction, 0) = 1
				--BEGIN
				--	SET @DescriptionAr_Trans = 'قيد مدين لمستثمر  ' + ISNULL(@CustArName , '') +
				--								' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
				--									+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
				--	SET @DescriptionEn_Trans	 = 'Debit Transaction For Investor ' + ISNULL(@CustEnName , '') +
				--									' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
				--										+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')

				--	--If Its sales then it records journal trans with the sales amount coming from profit distribution
				--	IF @ReferenceType = 'Sales'
				--	BEGIN
				--		IF @AccountTypeID = 'Investment'
				--		BEGIN
				--			SET @OffsetPostingProfile = 1
				--		END

				--		ELSE 
				--		BEGIN
				--			SET @OffsetPostingProfile = 2
				--		END

				--		IF @AccountID > 0
				--		BEGIN
				--			--From account ID
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					@AccountTypeID					, @AccountID						, 
				--					@Debit							, @Credit								, 
				--					@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--					@CurrencyID						, @ExchangeRate							, 
				--					@OffsetPostingProfile			, NULL									, 
				--					NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--From account ID
				--		END
				--		ELSE
				--		BEGIN
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--				0								, @ID_Journal							, @VoucherID						,	
				--				'Investment'					, @TransInvestmentID					, 
				--				@Debit							, @Credit								,	
				--				@MainCurrencyCredit				, @MainCurrencyDebit					,	
				--				@CurrencyID						, @ExchangeRate							,	
				--				2								, NULL									, 
				--				NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--				NULL							, NULL									, 
				--				NULL							, NULL									, NULL								,
				--				NULL							,
				--				@ReferenceTableName				, @ReferenceTableRecordID				, 
				--				''								, @DimensionTransID_IN					, @CompanyID						, 
				--				NULL							, NULL									,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				@UserID							, @LanguageID							, 
				--				@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--				@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--		END

				--		IF @AccountTypeID = 'Customer'
				--		BEGIN
				--			EXECUTE AccountJournalTransDetails_CreateAutomatic
				--				0										, @ID_Journal								,				
				--				@Debit									, 0											,
				--				@MainCurrencyDebit						, 0											,
				--				NULL									, @Exchangerate								,
				--				@ID_Journal_Trans						, 								
				--				'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
				--				'CI'									, @InvestmentJournalID						, 
				--				@ID_Journal_Trans						,
				--				0										, ''										,
				--				0										, NULL										,
				--				@ReferenceRecordDueDate					,
				--				0										, @CompanyID								,
				--				@UserID									, @LanguageID
				--		END

				--		--To Investment account 
				--		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--				0								, @ID_Journal							, @VoucherID						,	
				--				'Investment'					, @TransInvestmentID					, 
				--				@Credit							, @Debit								,	
				--				@MainCurrencyCredit				, @MainCurrencyDebit					,	
				--				@CurrencyID						, @ExchangeRate							,	
				--				2								, NULL									, 
				--				NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--				NULL							, NULL									, 
				--				NULL							, NULL									, NULL								,
				--				NULL							,
				--				@ReferenceTableName				, @ReferenceTableRecordID				, 
				--				''								, @DimensionTransID_IN					, @CompanyID						, 
				--				NULL							, NULL									,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				NULL							, NULL									, NULL								,
				--				@UserID							, @LanguageID							, 
				--				@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--				@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--		IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--		BEGIN
				--			RAISERROR(@ErrorMessage ,18 , 1)
				--			RETURN
				--		END
				--		--From Investment account

				--		UPDATE InvestmentProfitDistributionTrans
				--			SET PaidSalesAmount = @Debit
				--		WHERE ID = @ReferenceProfitDistributionTransID

				--	END
				--	--If Its sales then it records journal trans with the sales amount coming from profit distribution

				--	--Else then its credit transactions for investors
				--	ELSE
				--	BEGIN
				--		--Calculate Company share and record it in journal transaction
				--		IF ISNULL(@TransInvestorID, 0) = 0
				--		BEGIN

				--			--from account ID
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					@AccountTypeID					, @AccountID							, 
				--					@Debit							, @Credit								, 
				--					@MainCurrencyCredit				, @MainCurrencyDebit					,
				--					@CurrencyID						, @ExchangeRate							, 
				--					@OffsetPostingProfile			, NULL									, 
				--					NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--from account ID
								
				--			--if the account type is customer do account journal trans details
				--			IF @AccountTypeID = 'Customer'
				--			BEGIN
				--				EXECUTE AccountJournalTransDetails_CreateAutomatic
				--					0										, @ID_Journal								,				
				--					@Debit									, 0											,
				--					@MainCurrencyDebit						, 0											,
				--					NULL									, @Exchangerate								,
				--					@ID_Journal_Trans						, 								
				--					'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
				--					'CI'									, @InvestmentJournalID						, 
				--					@ID_Journal_Trans						,
				--					0										, ''										,
				--					0										, NULL										,
				--					@ReferenceRecordDueDate					,
				--					0										, @CompanyID								,
				--					@UserID									, @LanguageID
				--			END									    

				--			--To offset account ID
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					@OffsetAccountTypeID			, @OffsetAccountID						,	
				--					@Credit							, @Debit								, 
				--					@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--					@CurrencyID						, @ExchangeRate							, 
				--					@OffsetPostingProfile			, NULL									, 
				--					NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--To account ID

				--			IF @OffsetAccountTypeID = 'Vendor'
				--			BEGIN

				--				EXECUTE AccountJournalTransDetails_CreateAutomatic 
				--					0						, @ID_Journal					,
				--					0						, @Debit						,
				--					0						, @MainCurrencyDebit			,
				--					NULL					, @ExchangeRate					, 
				--					@ID_Journal_Trans		, 									
				--					@ReferenceTableName		, @InvestmentJournalTransID		,
				--					'Journal Trans'			, @InvestmentJournalID			,
				--					NULL					,
				--					0						, ''							,
				--					0						,
				--					NULL					,
				--					NULL					,
				--					0						, @CompanyID					,
				--					@UserID					, @LanguageID
				--			END

				--			UPDATE InvestmentProfitDistributionTrans
				--				SET PaidProfit = @Debit
				--			WHERE ID = @ReferenceProfitDistributionTransID

				--		END
				--		--Calculate Company share and record it in journal transaction
				--		ELSE
				--		BEGIN
				--			--IF @OffsetAccountTypeID = 'Investment'
				--			--BEGIN
				--			--	SET @OffsetPostingProfile = 1
				--			--END

				--			--ELSE 
				--			--BEGIN
				--			--	SET @OffsetPostingProfile = 2
				--			--END
				--			----from offset account 
				--			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--			--		0								, @ID_Journal							, @VoucherID						,	
				--			--		@OffsetAccountTypeID			, @OffsetAccountID						,	
				--			--		@Debit							, @Credit								, 
				--			--		@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--			--		@CurrencyID						, @ExchangeRate							, 
				--			--		@OffsetPostingProfile			, NULL									, 
				--			--		NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--			--		NULL							, NULL									, 
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							,
				--			--		@ReferenceTableName				, @ReferenceTableRecordID				, 
				--			--		''								, @DimensionTransID_IN					, @CompanyID						, 
				--			--		NULL							, NULL									,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		@UserID							, @LanguageID							, 
				--			--		@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--			--		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
				--			--IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			--BEGIN
				--			--	RAISERROR(@ErrorMessage ,18 , 1)
				--			--	RETURN
				--			--END
				--			----from offset account 

				--			--IF @OffsetAccountTypeID = 'Customer'
				--			--BEGIN
				--			--	BEGIN
				--			--	EXECUTE AccountJournalTransDetails_CreateAutomatic
				--			--			0										, @ID_Journal								,				
				--			--			@Debit									, 0											,
				--			--			@MainCurrencyDebit						, 0											,
				--			--			NULL									, @Exchangerate								,
				--			--			@ID_Journal_Trans						, 								
				--			--			'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
				--			--			'CI'									, @InvestmentJournalID						, 
				--			--			@ID_Journal_Trans						,
				--			--			0										, ''										,
				--			--			0										, NULL										,
				--			--			@ReferenceRecordDueDate					,
				--			--			0										, @CompanyID								,
				--			--			@UserID									, @LanguageID			
				--			--END
				--			--END		
				--			----To investment account
				--			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--			--		0								, @ID_Journal							, @VoucherID						,	
				--			--		'Investment'					, @TransInvestmentID					,	
				--			--		@Credit							, @Debit								, 
				--			--		@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--			--		@CurrencyID						, @ExchangeRate							, 
				--			--		2								, NULL									, 
				--			--		NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--			--		NULL							, NULL									, 
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							,
				--			--		@ReferenceTableName				, @ReferenceTableRecordID				, 
				--			--		''								, @DimensionTransID_IN					, @CompanyID						, 
				--			--		NULL							, NULL									,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		NULL							, NULL									, NULL								,
				--			--		@UserID							, @LanguageID							, 
				--			--		@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--			--		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
				--			--IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			--BEGIN
				--			--	RAISERROR(@ErrorMessage ,18 , 1)
				--			--	RETURN
				--			--END
				--			--To investment account

				--			IF @AccountTypeID = 'Investment'
				--			BEGIN
				--				SET @OffsetPostingProfile = 1
				--			END

				--			ELSE 
				--			BEGIN
				--				SET @OffsetPostingProfile = 2
				--			END
				--			--from customer account
				--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--					0								, @ID_Journal							, @VoucherID						,	
				--					'Customer'						, @TransInvestorID						,	
				--					@Debit							, @Credit								, 
				--					@MainCurrencyDebit				, @MainCurrencyCredit					, 
				--					@CurrencyID						, @ExchangeRate							, 
				--					@CustPostingProfileID			, @CustPaymentTermID					, 
				--					'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--					NULL							, NULL									, 
				--					NULL							, NULL									, NULL								,
				--					NULL							,
				--					@ReferenceTableName				, @ReferenceTableRecordID				, 
				--					''								, @DimensionTransID_IN					, @CompanyID						, 
				--					NULL							, NULL									,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					NULL							, NULL									, NULL								,
				--					@UserID							, @LanguageID							, 
				--					@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--					@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				--			IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--			BEGIN
				--				RAISERROR(@ErrorMessage ,18 , 1)
				--				RETURN
				--			END
				--			--from customer account
				--			--Account journal trans
				--			BEGIN						 
				--				EXECUTE AccountJournalTransDetails_CreateAutomatic
				--						0										, @ID_Journal								,				
				--						@Debit									, 0											,
				--						@MainCurrencyDebit						, 0											,
				--						NULL									, @Exchangerate								,
				--						@ID_Journal_Trans						, 								
				--						'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
				--						'CI'									, @InvestmentJournalID						, 
				--						@ID_Journal_Trans						,
				--						0										, ''										,
				--						0										, NULL										,
				--						@ReferenceRecordDueDate					,
				--						0										, @CompanyID								,
				--						@UserID									, @LanguageID			
				--			END
				--			--Account journal trans
				--			--To account ID
				--			IF @AccountID > 0
				--			BEGIN
				--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--						0								, @ID_Journal							, @VoucherID						,	
				--						@AccountTypeID					, @AccountID							, 
				--						@Credit							, @Debit								, 
				--						@MainCurrencyCredit				, @MainCurrencyDebit					,
				--						@CurrencyID						, @ExchangeRate							, 
				--						@OffsetPostingProfile			, NULL									, 
				--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--						NULL							, NULL									, 
				--						NULL							, NULL									, NULL								,
				--						NULL							,
				--						@ReferenceTableName				, @ReferenceTableRecordID				, 
				--						''								, @DimensionTransID_IN					, @CompanyID						, 
				--						NULL							, NULL									,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						@UserID							, @LanguageID							, 
				--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--				BEGIN
				--					RAISERROR(@ErrorMessage ,18 , 1)
				--					RETURN
				--				END
				--				--To account ID
				--			END
				--			ELSE
				--			BEGIN
				--				--To investment account
				--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
				--						0								, @ID_Journal							, @VoucherID						,	
				--						'Investment'					, @TransInvestmentID					,	
				--						@Credit							, @Debit								, 
				--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
				--						@CurrencyID						, @ExchangeRate							, 
				--						2								, NULL									, 
				--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
				--						NULL							, NULL									, 
				--						NULL							, NULL									, NULL								,
				--						NULL							,
				--						@ReferenceTableName				, @ReferenceTableRecordID				, 
				--						''								, @DimensionTransID_IN					, @CompanyID						, 
				--						NULL							, NULL									,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						NULL							, NULL									, NULL								,
				--						@UserID							, @LanguageID							, 
				--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
				--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
				--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
				--				BEGIN
				--					RAISERROR(@ErrorMessage ,18 , 1)
				--					RETURN
				--				END
				--				--To investment account
				--			END
				--			IF @AccountTypeID = 'Vendor'
				--			BEGIN

				--				EXECUTE AccountJournalTransDetails_CreateAutomatic 
				--					0						, @ID_Journal					,
				--					0						, @Debit						,
				--					0						, @MainCurrencyDebit			,
				--					NULL					, @ExchangeRate					, 
				--					@ID_Journal_Trans		, 									
				--					@ReferenceTableName		, @InvestmentJournalTransID		,
				--					'Journal Trans'			, @InvestmentJournalID			,
				--					NULL					,
				--					0						, ''							,
				--					0						,
				--					NULL					,
				--					NULL					,
				--					0						, @CompanyID					,
				--					@UserID					, @LanguageID
				--			END

				--			UPDATE InvestmentProfitDistributionTrans
				--				SET PaidProfit = @Debit
				--			WHERE ID = @ReferenceProfitDistributionTransID

				--		END
				--		--Calculate Company share and record it in journal transaction
				--	END
				--	--Else then its credit transactions for investors

				--END
				----If Debit Transaction then do the following
			END
			--Automated journal coming from profit distribution
			------------------------------------------------------------------------------------	
			
			UPDATE	InvestmentContracts
				SET	TotalDebit				= TotalDebit				+ @TotalDebit					,
					TotalCredit				= TotalCredit				+ @TotalCredit					,
					MainCurrencyTotalDebit	= MainCurrencyTotalDebit	+ @MainCurrencyTotalDebit		,
					MainCurrencyTotalCredit	= MainCurrencyTotalCredit	+ @MainCurrencyTotalCredit		
			WHERE ID = @InvestmentContractID	

			UPDATE InvestmentContracts
				SET InvestmentAmount		= (TotalCredit	- TotalDebit)
			WHERE ID = @InvestmentContractID

			SET @Count = 0
		
			SELECT @Count = COUNT(ID) 
				FROM InvestmentContracts
			WHERE ID			= @InvestmentContractID 
			  AND TotalDebit	> TotalCredit

			IF @Count > 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Total debit cannot be higher than total credit'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة المدين اعلى من قيمة الدائن' 
			
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END

			SET @Count = 0

			SELECT @Count	= COUNT(ID)
				FROM InvestmentContracts
			WHERE ID = @InvestmentContractID
			  AND InvestmentAmount > ISNULL(AgreementAmount, InvestmentAmount)
			  AND ISNULL(AgreementAmount, 0) > 0

			IF @Count > 0
			BEGIN
				SET @ErrorMessage = 'You cant have the investment amount higher than the agreed amount in contract number - ' + CONVERT(VARCHAR(50), @InvestmentContractID)
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			FETCH NEXT FROM InvestmentJournalTrans INTO 
					@InvestmentJournalTransID			, @TransInvestorID						, @TransInvestmentID					, 
					@AccountTypeID						, @AccountID							, @DescriptionAr_Trans					, 
					@DescriptionEn_Trans				, @Debit								, @Credit								, 
					@InvestmentInstallmentID			, @ReferenceProfitDistributionTransID	,  
					@ReferencePaid						, @ReferenceRemaining					, @ReferenceCreditTransaction			, 
					@ReferenceDebitTransaction			, @ReferenceType						, @OffsetAccountTypeID					, 
					@OffsetAccountID					, @InvestmentContractID

			---- ### ### ### CREATE JOURNAL TRANS -- Investment ### ### ### --START
			--BEGIN
			
			--	--If its credit transaction then create journal transaction with credit
			--	IF	ISNULL(@ReferenceCreditTransaction, 0) = 1 
			--	BEGIN
			--		SET @DescriptionAr_Trans = 'قيد دائن لمستثمر  ' + ISNULL(@CustArName , '') +
			--									' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
			--										+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
			--		SET @DescriptionEn_Trans	 = 'Credit transaction For Investor ' + ISNULL(@CustEnName , '') +
			--										' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
			--											+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')
					
			--		IF @ReferenceProfitDistributionTransID > 0 AND ISNULL(@AutoJournal, 0) > 0
			--		BEGIN
			--			IF @ReferenceType = 'Sales'
			--			BEGIN
			--				--From Investment account 
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Investment'					, @TransInvestmentID					, 
			--						@Credit							, @Debit								,	
			--						@MainCurrencyCredit				, @MainCurrencyDebit					,	
			--						@CurrencyID						, @ExchangeRate							,	
			--						2								, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--From Investment account

			--				--to offset account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						@OffsetAccountTypeID			, @OffsetAccountID						, 
			--						@Debit							, @Credit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@OffsetPostingProfile			, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END

			--			END
			--			ELSE
			--			BEGIN
			--				IF @TransInvestorID = 0
			--				BEGIN
			--					--from offset account 
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							@OffsetAccountTypeID			, @OffsetAccountID						,	
			--							@Debit							, @Credit								, 
			--							@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--							@CurrencyID						, @ExchangeRate							, 
			--							@OffsetPostingProfile			, NULL									, 
			--							NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--from offset account 
								

			--					--if the account type is customer do account journal trans details
			--					IF @AccountTypeID = 'Customer'
			--					BEGIN
			--						EXECUTE AccountJournalTransDetails_CreateAutomatic
			--							0										, @ID_Journal								,				
			--							@Credit									, 0											,
			--							@MainCurrencyDebit						, 0											,
			--							NULL									, @Exchangerate								,
			--							@ID_Journal_Trans						, 								
			--							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--							'CI'									, @InvestmentJournalID						, 
			--							@ID_Journal_Trans						,
			--							0										, ''										,
			--							0										, NULL										,
			--							@ReferenceRecordDueDate					,
			--							0										, @CompanyID								,
			--							@UserID									, @LanguageID
			--					END									    

			--					--To account ID
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							@AccountTypeID					, @AccountID							, 
			--							@Credit							, @Debit								, 
			--							@MainCurrencyCredit				, @MainCurrencyDebit					,
			--							@CurrencyID						, @ExchangeRate							, 
			--							@OffsetPostingProfile			, NULL									, 
			--							NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--To account ID

			--					IF @AccountTypeID = 'Vendor'
			--					BEGIN

			--						EXECUTE AccountJournalTransDetails_CreateAutomatic 
			--							0						, @ID_Journal					,
			--							0						, @Debit						,
			--							0						, @MainCurrencyDebit			,
			--							NULL					, @ExchangeRate					, 
			--							@ID_Journal_Trans		, 									
			--							@ReferenceTableName		, @InvestmentJournalTransID		,
			--							'Journal Trans'			, @InvestmentJournalID			,
			--							NULL					,
			--							0						, ''							,
			--							0						,
			--							NULL					,
			--							NULL					,
			--							0						, @CompanyID					,
			--							@UserID					, @LanguageID
			--					END

			--					ELSE IF @AccountTypeID = 'Customer'
			--					BEGIN
						
			--						EXECUTE AccountJournalTransDetails_CreateAutomatic
			--							0										, @ID_Journal								,				
			--							@Debit									, 0											,
			--							@MainCurrencyDebit						, 0											,
			--							NULL									, @Exchangerate								,
			--							@ID_Journal_Trans						, 								
			--							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--							'CI'									, @InvestmentJournalID						, 
			--							@ID_Journal_Trans						,
			--							0										, ''										,
			--							0										, NULL										,
			--							@ReferenceRecordDueDate					,
			--							0										, @CompanyID								,
			--							@UserID									, @LanguageID	

			--					END
			--				END
			--				ELSE
			--				BEGIN
							
			--					--From customer account
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							'Customer'						, @TransInvestorID						, 
			--							@Debit							, @Credit								, 
			--							@MainCurrencyDebit				, @MainCurrencyCredit					, 
			--							@CurrencyID						, @ExchangeRate							, 
			--							@CustPostingProfileID			, @CustPaymentTermID					, 
			--							'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--From customer account

			--					--Create Account journal trans details
			--					BEGIN
			--						EXECUTE AccountJournalTransDetails_CreateAutomatic
			--								0										, @ID_Journal								,				
			--								@Debit									, 0											,
			--								@MainCurrencyDebit						, 0											,
			--								NULL									, @Exchangerate								,
			--								@ID_Journal_Trans						, 								
			--								'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--								'CI'									, @InvestmentJournalID						, 
			--								@ID_Journal_Trans						,
			--								0										, ''										,
			--								0										, NULL										,
			--								@ReferenceRecordDueDate					,
			--								0										, @CompanyID								,
			--								@UserID									, @LanguageID			
			--					END
			--					--Create Account journal trans details

			--					--To account ID
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							@AccountTypeID					, @AccountID							, 
			--							@Credit							, @Debit								, 
			--							@MainCurrencyCredit				, @MainCurrencyDebit					,
			--							@CurrencyID						, @ExchangeRate							, 
			--							@OffsetPostingProfile			, NULL									, 
			--							NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--To account ID

			--					IF @AccountTypeID = 'Vendor'
			--					BEGIN

			--						EXECUTE AccountJournalTransDetails_CreateAutomatic 
			--							0						, @ID_Journal					,
			--							0						, @Debit						,
			--							0						, @MainCurrencyDebit			,
			--							NULL					, @ExchangeRate					, 
			--							@ID_Journal_Trans		, 									
			--							@ReferenceTableName		, @InvestmentJournalTransID		,
			--							'Journal Trans'			, @InvestmentJournalID			,
			--							NULL					,
			--							0						, ''							,
			--							0						,
			--							NULL					,
			--							NULL					,
			--							0						, @CompanyID					,
			--							@UserID					, @LanguageID
			--					END

			--					ELSE IF @AccountTypeID = 'Customer'
			--					BEGIN
						
			--						EXECUTE AccountJournalTransDetails_CreateAutomatic
			--							0										, @ID_Journal								,				
			--							@Debit									, 0											,
			--							@MainCurrencyDebit						, 0											,
			--							NULL									, @Exchangerate								,
			--							@ID_Journal_Trans						, 								
			--							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--							'CI'									, @InvestmentJournalID						, 
			--							@ID_Journal_Trans						,
			--							0										, ''										,
			--							0										, NULL										,
			--							@ReferenceRecordDueDate					,
			--							0										, @CompanyID								,
			--							@UserID									, @LanguageID	

			--					END
			--				END
			--			END
			--		END

			--		ELSE
			--		--Create journal transactions
			--		BEGIN
			--			--If both account ID and offset account ID are empty then the ledger will be from investemnt account with posting profile 2 to customer account
			--			IF ISNULL(@AccountID, 0) = 0 AND ISNULL(@OffsetAccountID, 0) = 0
			--			BEGIN
					
			--				--From investment account 
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Investment'					, @TransInvestmentID					,	
			--						@Credit							, @Debit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					,
			--						@CurrencyID						, @ExchangeRate							, 
			--						2								, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--From investment account 

			--				--to customer account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Customer'						, @TransInvestorID						, 
			--						@Debit							, @Credit								, 
			--						@MainCurrencyDebit				, @MainCurrencyCredit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@CustPostingProfileID			, @CustPaymentTermID					, 
			--						'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						,	
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--to customer account

			--			END
			--			--If both account ID and offset account ID are empty then the ledger will be from investemnt account with posting profile 2 to customer account
			--			ELSE
			--			BEGIN
			--				--Both account ID and Offset account ID must be filled
			--				IF ISNULL(@AccountID, 0) = 0
			--				BEGIN
			--					IF @LanguageID = 1
			--						SET @ErrorMessage = 'Account ID is null'
			--					ELSE IF @LanguageID = 2
			--						SET @ErrorMessage = 'الحساب فارغ'
			--					RAISERROR(@ErrorMessage, 18, 1)
			--					RETURN
			--				END

			--				IF ISNULL(@OffsetAccountID, 0) = 0
			--				BEGIN
			--					IF @LanguageID = 1
			--						SET @ErrorMessage = 'Offset account ID is null'
			--					ELSE IF @LanguageID = 2
			--						SET @ErrorMessage = 'الحساب المقابل فارغ'
			--					RAISERROR(@ErrorMessage, 18, 1)
			--					RETURN
			--				END
			--				--Both account ID and Offset account ID must be filled

			--				--if the offset account id is investment then set investment posting profile to 1 else put it 2
			--				IF @OffsetAccountTypeID = 'Investment'
			--				BEGIN
			--					SET @OffsetPostingProfile = 1
			--				END

			--				ELSE 
			--				BEGIN
			--					SET @OffsetPostingProfile = 2
			--				END
			--				--if the offset account id is investment then set investment posting profile to 1 else put it 2

			--				--From Investment account 
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Investment'					, @TransInvestmentID					, 
			--						@Credit							, @Debit								,	
			--						@MainCurrencyCredit				, @MainCurrencyDebit					,	
			--						@CurrencyID						, @ExchangeRate							,	
			--						2								, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--From Investment account

			--				--to offset account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						@OffsetAccountTypeID			, @OffsetAccountID						, 
			--						@Debit							, @Credit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@OffsetPostingProfile			, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--to offset account

			--				--Set investment posting profile to 1 if the account type is investment other wise set it to 2
			--				IF @AccountTypeID = 'Investment'
			--				BEGIN
			--					SET @OffsetPostingProfile = 1
			--				END

			--				ELSE 
			--				BEGIN
			--					SET @OffsetPostingProfile = 2
			--				END
			--				--Set investment posting profile to 1 if the account type is investment other wise set it to 2

			--				--from account ID
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						@AccountTypeID					, @AccountID							, 
			--						@Credit							, @Debit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@OffsetPostingProfile			, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--from account ID

			--				--if the account type is customer do account journal trans details
			--				IF @AccountTypeID = 'Customer'
			--				BEGIN
			--					EXECUTE AccountJournalTransDetails_CreateAutomatic
			--						0										, @ID_Journal								,				
			--						@Credit									, 0											,
			--						@MainCurrencyDebit						, 0											,
			--						NULL									, @Exchangerate								,
			--						@ID_Journal_Trans						, 								
			--						'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--						'CI'									, @InvestmentJournalID						, 
			--						@ID_Journal_Trans						,
			--						0										, ''										,
			--						0										, NULL										,
			--						@ReferenceRecordDueDate					,
			--						0										, @CompanyID								,
			--						@UserID									, @LanguageID
			--				END									    

			--				--to Customer Account ID
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Customer'						, @TransInvestorID						, 
			--						@Debit							, @Credit								, 
			--						@MainCurrencyDebit				, @MainCurrencyCredit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@CustPostingProfileID			, @CustPaymentTermID					, 
			--						'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--to Customer Account ID

			--			END
			--		END
			--		--Create journal transactions
			--	END
			--	--If its credit transaction then create journal transaction with credit

			--	--if the transaction is debit then create journal transaction with debit
			--	ELSE IF ISNULL(@ReferenceDebitTransaction, 0) = 1
			--	BEGIN
			--		SET @DescriptionAr_Trans = 'قيد مدين لمستثمر  ' + ISNULL(@CustArName , '') +
			--									' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
			--										+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
			--		SET @DescriptionEn_Trans	 = 'Debit Transaction For Investor ' + ISNULL(@CustEnName , '') +
			--										' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
			--											+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')
					
			--		IF @ReferenceProfitDistributionTransID > 0
			--		BEGIN
			--			IF @ReferenceType = 'Sales'
			--			BEGIN
			--				--From Investment account 
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Investment'					, @TransInvestmentID					, 
			--						@Credit							, @Debit								,	
			--						@MainCurrencyCredit				, @MainCurrencyDebit					,	
			--						@CurrencyID						, @ExchangeRate							,	
			--						2								, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--From Investment account

			--				--to offset account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						@OffsetAccountTypeID			, @OffsetAccountID						, 
			--						@Debit							, @Credit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@OffsetPostingProfile			, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END

			--			END
			--			ELSE
			--			BEGIN
			--				IF @TransInvestorID = 0
			--				BEGIN
			--					--from offset account 
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							@OffsetAccountTypeID			, @OffsetAccountID						,	
			--							@Debit							, @Credit								, 
			--							@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--							@CurrencyID						, @ExchangeRate							, 
			--							@OffsetPostingProfile			, NULL									, 
			--							NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--from offset account 

			--					--To investment account
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							'Investment'					, @TransInvestmentID					,	
			--							@Credit							, @Debit								, 
			--							@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--							@CurrencyID						, @ExchangeRate							, 
			--							2								, NULL									, 
			--							NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--To investment account

			--				END
			--				ELSE
			--				BEGIN
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							'Customer'						, @TransInvestorID						, 
			--							@Debit							, @Credit								, 
			--							@MainCurrencyDebit				, @MainCurrencyCredit					, 
			--							@CurrencyID						, @ExchangeRate							, 
			--							@CustPostingProfileID			, @CustPaymentTermID					, 
			--							'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--From customer account

			--					--Create Account journal trans details
			--					BEGIN
			--						EXECUTE AccountJournalTransDetails_CreateAutomatic
			--								0										, @ID_Journal								,				
			--								@Debit									, 0											,
			--								@MainCurrencyDebit						, 0											,
			--								NULL									, @Exchangerate								,
			--								@ID_Journal_Trans						, 								
			--								'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--								'CI'									, @InvestmentJournalID						, 
			--								@ID_Journal_Trans						,
			--								0										, ''										,
			--								0										, NULL										,
			--								@ReferenceRecordDueDate					,
			--								0										, @CompanyID								,
			--								@UserID									, @LanguageID			
			--					END
			--					--Create Account journal trans details

			--					--To account ID
			--					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--							0								, @ID_Journal							, @VoucherID						,	
			--							@AccountTypeID					, @AccountID							, 
			--							@Credit							, @Debit								, 
			--							@MainCurrencyCredit				, @MainCurrencyDebit					,
			--							@CurrencyID						, @ExchangeRate							, 
			--							@OffsetPostingProfile			, NULL									, 
			--							NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--							NULL							, NULL									, 
			--							NULL							, NULL									, NULL								,
			--							NULL							,
			--							@ReferenceTableName				, @ReferenceTableRecordID				, 
			--							''								, @DimensionTransID_IN					, @CompanyID						, 
			--							NULL							, NULL									,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							NULL							, NULL									, NULL								,
			--							@UserID							, @LanguageID							, 
			--							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--					IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--					BEGIN
			--						RAISERROR(@ErrorMessage ,18 , 1)
			--						RETURN
			--					END
			--					--To account ID

			--					IF @AccountTypeID = 'Vendor'
			--					BEGIN

			--						EXECUTE AccountJournalTransDetails_CreateAutomatic 
			--							0						, @ID_Journal					,
			--							0						, @Debit						,
			--							0						, @MainCurrencyDebit			,
			--							NULL					, @ExchangeRate					, 
			--							@ID_Journal_Trans		, 									
			--							@ReferenceTableName		, @InvestmentJournalTransID		,
			--							'Journal Trans'			, @InvestmentJournalID			,
			--							NULL					,
			--							0						, ''							,
			--							0						,
			--							NULL					,
			--							NULL					,
			--							0						, @CompanyID					,
			--							@UserID					, @LanguageID
			--					END

			--					ELSE IF @AccountTypeID = 'Customer'
			--					BEGIN
						
			--						EXECUTE AccountJournalTransDetails_CreateAutomatic
			--							0										, @ID_Journal								,				
			--							@Debit									, 0											,
			--							@MainCurrencyDebit						, 0											,
			--							NULL									, @Exchangerate								,
			--							@ID_Journal_Trans						, 								
			--							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--							'CI'									, @InvestmentJournalID						, 
			--							@ID_Journal_Trans						,
			--							0										, ''										,
			--							0										, NULL										,
			--							@ReferenceRecordDueDate					,
			--							0										, @CompanyID								,
			--							@UserID									, @LanguageID	

			--					END
			--				END
			--			END
			--		END
			--		ELSE
			--		--Create Transaction
			--		BEGIN
			--		--If both account ID and offset account ID are empty then the ledger will be from customer account to investment account with posting profile 2
			--			IF ISNULL(@AccountID, 0) = 0 AND ISNULL(@OffsetAccountID, 0) = 0
			--			BEGIN
					
			--				--From customer account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Customer'						, @TransInvestorID						, 
			--						@Debit							, @Credit								, 
			--						@MainCurrencyDebit				, @MainCurrencyCredit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@CustPostingProfileID			, @CustPaymentTermID					, 
			--						'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--From customer account

			--				--Create Account journal trans details
			--				BEGIN
			--					EXECUTE AccountJournalTransDetails_CreateAutomatic
			--							0										, @ID_Journal								,				
			--							@Debit									, 0											,
			--							@MainCurrencyDebit						, 0											,
			--							NULL									, @Exchangerate								,
			--							@ID_Journal_Trans						, 								
			--							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--							'CI'									, @InvestmentJournalID						, 
			--							@ID_Journal_Trans						,
			--							0										, ''										,
			--							0										, NULL										,
			--							@ReferenceRecordDueDate					,
			--							0										, @CompanyID								,
			--							@UserID									, @LanguageID			
			--				END
			--				--Create Account journal trans details

			--				--To investment account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						, 
			--						'Investment'					, @InvestmentID							, 
			--						@Credit							, @Debit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						2								, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--To investment account

			--			END
			--			--If both account ID and offset account ID are empty then the ledger will be from customer account to investment account with posting profile 2
			--			ELSE
			--			BEGIN
			--				--Both account ID and Offset account ID must be filled
			--				IF ISNULL(@AccountID, 0) = 0
			--				BEGIN
			--					IF @LanguageID = 1
			--						SET @ErrorMessage = 'Account ID is null'
			--					ELSE IF @LanguageID = 2
			--						SET @ErrorMessage = 'الحساب فارغ'
			--					RAISERROR(@ErrorMessage, 18, 1)
			--					RETURN
			--				END

			--				IF ISNULL(@OffsetAccountID, 0) = 0
			--				BEGIN
			--					IF @LanguageID = 1
			--						SET @ErrorMessage = 'Offset account ID is null'
			--					ELSE IF @LanguageID = 2
			--						SET @ErrorMessage = 'الحساب المقابل فارغ'
			--					RAISERROR(@ErrorMessage, 18, 1)
			--					RETURN
			--				END
			--				--Both account ID and Offset account ID must be filled

			--				IF @OffsetAccountTypeID = 'Investment'
			--				BEGIN
			--					SET @OffsetPostingProfile = 1
			--				END

			--				ELSE 
			--				BEGIN
			--					SET @OffsetPostingProfile = 2
			--				END
			--				--from offset account 
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						@OffsetAccountTypeID			, @OffsetAccountID						,	
			--						@Debit							, @Credit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@OffsetPostingProfile			, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--from offset account 

			--				IF @AccountTypeID = 'Customer'
			--				BEGIN
			--					EXECUTE AccountJournalTransDetails_CreateAutomatic
			--						0										, @ID_Journal								,				
			--						@Credit									, 0											,
			--						@MainCurrencyDebit						, 0											,
			--						NULL									, @Exchangerate								,
			--						@ID_Journal_Trans						, 								
			--						'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--						'CI'									, @InvestmentJournalID						, 
			--						@ID_Journal_Trans						,
			--						0										, ''										,
			--						0										, NULL										,
			--						@ReferenceRecordDueDate					,
			--						0										, @CompanyID								,
			--						@UserID									, @LanguageID
			--				END		
			--				--To investment account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Investment'					, @TransInvestmentID					,	
			--						@Credit							, @Debit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						2								, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--To investment account

			--				IF @AccountTypeID = 'Investment'
			--				BEGIN
			--					SET @OffsetPostingProfile = 1
			--				END

			--				ELSE 
			--				BEGIN
			--					SET @OffsetPostingProfile = 2
			--				END
			--				--from customer account
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						'Customer'						, @TransInvestorID						,	
			--						@Debit							, @Credit								, 
			--						@MainCurrencyDebit				, @MainCurrencyCredit					, 
			--						@CurrencyID						, @ExchangeRate							, 
			--						@CustPostingProfileID			, @CustPaymentTermID					, 
			--						'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--from customer account
			--				--Account journal trans
			--				BEGIN
														 
			--					EXECUTE AccountJournalTransDetails_CreateAutomatic
			--							0										, @ID_Journal								,				
			--							@Debit									, 0											,
			--							@MainCurrencyDebit						, 0											,
			--							NULL									, @Exchangerate								,
			--							@ID_Journal_Trans						, 								
			--							'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--							'CI'									, @InvestmentJournalID						, 
			--							@ID_Journal_Trans						,
			--							0										, ''										,
			--							0										, NULL										,
			--							@ReferenceRecordDueDate					,
			--							0										, @CompanyID								,
			--							@UserID									, @LanguageID			
			--				END
			--				--Account journal trans
			--				--To account ID
			--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
			--						0								, @ID_Journal							, @VoucherID						,	
			--						@AccountTypeID					, @AccountID							, 
			--						@Credit							, @Debit								, 
			--						@MainCurrencyCredit				, @MainCurrencyDebit					,
			--						@CurrencyID						, @ExchangeRate							, 
			--						@OffsetPostingProfile			, NULL									, 
			--						NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
			--						NULL							, NULL									, 
			--						NULL							, NULL									, NULL								,
			--						NULL							,
			--						@ReferenceTableName				, @ReferenceTableRecordID				, 
			--						''								, @DimensionTransID_IN					, @CompanyID						, 
			--						NULL							, NULL									,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						NULL							, NULL									, NULL								,
			--						@UserID							, @LanguageID							, 
			--						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
			--						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--				IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
			--				BEGIN
			--					RAISERROR(@ErrorMessage ,18 , 1)
			--					RETURN
			--				END
			--				--To account ID

			--				IF @AccountTypeID = 'Vendor'
			--				BEGIN

			--					EXECUTE AccountJournalTransDetails_CreateAutomatic 
			--						0						, @ID_Journal					,
			--						0						, @Debit						,
			--						0						, @MainCurrencyDebit			,
			--						NULL					, @ExchangeRate					, 
			--						@ID_Journal_Trans		, 									
			--						@ReferenceTableName		, @InvestmentJournalTransID		,
			--						'Journal Trans'			, @InvestmentJournalID			,
			--						NULL					,
			--						0						, ''							,
			--						0						,
			--						NULL					,
			--						NULL					,
			--						0						, @CompanyID					,
			--						@UserID					, @LanguageID
			--				END

			--				ELSE IF @AccountTypeID = 'Customer'
			--				BEGIN
						
			--					EXECUTE AccountJournalTransDetails_CreateAutomatic
			--						0										, @ID_Journal								,				
			--						@Debit									, 0											,
			--						@MainCurrencyDebit						, 0											,
			--						NULL									, @Exchangerate								,
			--						@ID_Journal_Trans						, 								
			--						'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
			--						'CI'									, @InvestmentJournalID						, 
			--						@ID_Journal_Trans						,
			--						0										, ''										,
			--						0										, NULL										,
			--						@ReferenceRecordDueDate					,
			--						0										, @CompanyID								,
			--						@UserID									, @LanguageID	

			--				END

			--			END
			--		END
			--		--Create Transaction
			--	END	
			--END
			---- ### ### ### CREATE JOURNAL TRANS -- Investment ### ### ### --End
						
			--BEGIN
			--	--IF @ReferenceType = 'Sales'
			--	--BEGIN
			--	--	UPDATE	InvestmentProfitDistributionTrans 
			--	--		SET PaidSalesAmount	= @ReferencePaid		
			--	--	WHERE ID = @ReferenceProfitDistributionTransID
			--	--END
	
			--	--ELSE IF @ReferenceType = 'Profit'
			--	--BEGIN
			--	--	UPDATE	InvestmentProfitDistributionTrans 
			--	--		SET PaidProfit			= @ReferencePaid		
			--	--	WHERE ID = @ReferenceProfitDistributionTransID
			--	--END
			--END
			--This is related to profit distribution when paying for either sales or profit amount

			--UPDATE	InvestmentJournalTrans 
			--	SET InvestmentJournalTransStatusID	= 'Paid'
			--WHERE ID = @InvestmentJournalTransID
		END
		--Create Journal Transactions

		CLOSE InvestmentJournalTrans
		DEALLOCATE  InvestmentJournalTrans		

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID
		UPDATE InvestmentJournals
			SET InvestmentJournalstatusID	= 'Approved'	,
			PostedUser						= @UserID		,
			PostedDate						= GETDATE()		,
			LedgerVoucherID					= @VoucherID	
		WHERE ID = @ID
	END
	ELSE
	BEGIN

		SET @ErrorMessage = '$Status-1$'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN

	END
END
	
	




-- SQL_STORED_PROCEDURE InvestmentJournals_FinalApprove_OLD_OLD


-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournals_FinalApprove_OLD_OLD]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Decleration
	BEGIN
		DECLARE	@InvestmentJournalID				INT					DECLARE @DescriptionEn							VARCHAR(255)
		DECLARE	@DescriptionAr						VARCHAR(255)		DECLARE @InvestmentID							INT
		DECLARE @InvestorID							INT					DECLARE @VoucherDate							DATE
		DECLARE	@InvestmentJournalStatusID			VARCHAR(50)			DECLARE	@AutoJournal							BIT

		DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID							VARCHAR(4)
		DECLARE @ExchangeRate						DECIMAL(18,6)		

		DECLARE	@InvestmentJournalTransID			INT					DECLARE	@TransInvestmentID						INT					
		DECLARE	@TransInvestorID					INT					DECLARE	@InvestmentInstallmentID				INT
		DECLARE	@InvestmentContractID				INT

		DECLARE	@Debit								DECIMAL(18,6)		DECLARE	@Credit									DECIMAL(18,6)
		DECLARE	@MainCurrencyDebit					DECIMAL(18,6)		DECLARE	@MainCurrencyCredit						DECIMAL(18,6)
		
		DECLARE	@TotalDebit							DECIMAL(18,6)		DECLARE	@TotalCredit							DECIMAL(18,6)
		DECLARE	@MainCurrencyTotalDebit				DECIMAL(18,6)		DECLARE	@MainCurrencyTotalCredit				DECIMAL(18,6)

		DECLARE @AccountTypeID						VARCHAR(50)			DECLARE @AccountID								INT					
		DECLARE	@OffsetAccountTypeID				VARCHAR(50)			DECLARE	@OffsetAccountID						INT					
		DECLARE	@OffsetPostingProfile				INT
	
		DECLARE	@ReferencePaid						DECIMAL(18,6)		DECLARE	@ReferenceRemaining						DECIMAL(18,6)		
		DECLARE	@ReferenceCreditTransaction			BIT					DECLARE	@ReferenceDebitTransaction				BIT					
		DECLARE	@ReferenceProfitDistributionTransID	INT					DECLARE	@ReferenceType							VARCHAR(50)

		DECLARE	@CustEnName							VARCHAR(255)		DECLARE	@CustArName								VARCHAR(255)
		DECLARE @CustPostingProfileID				INT					DECLARE	@CustPaymentTermID						INT

		DECLARE	@Remaining							DECIMAL(18,6)		DECLARE	@MainCurrencyRemaining					DECIMAL(18,6)
		
		DECLARE @Note								VARCHAR(500)		

		DECLARE @JournalNameID						INT					DECLARE @JournalStatusID						VARCHAR(50)			
		DECLARE @VoucherID							VARCHAR(50)			DECLARE @ID_Journal								INT
		DECLARE	@DimensionTransID_IN				INT					DECLARE @ID_Journal_Trans_Cust					INT	
		DECLARE	@DescriptionEn_Trans				VARCHAR(250)		DECLARE	@DescriptionAr_Trans					VARCHAR(250)
		DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT				INT
		DECLARE @ID_Journal_Trans					INT					DECLARE @JournalTransDetails_ReferenceID		INT	
		DECLARE @JournalTransDetails_Reference		VARCHAR(50)
		DECLARE	@ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID					INT	
		DECLARE	@ReferenceRecordDueDate				DATE
	
		DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate							DATE
		DECLARE @CreatedUser						VARCHAR(50)			DECLARE @CreatedDate							DATE				
	
		DECLARE @ErrorMessage						VARCHAR(250)		DECLARE	@Count									INT
						
	END
	--Decleration

	--Select Statements
	BEGIN
		SELECT	@InvestmentJournalID		= ID						, 
				@InvestmentJournalStatusID	= InvestmentJournalStatusID ,
				@DescriptionEn				= DescriptionEn				,	
				@DescriptionAr				= DescriptionAr				, 
				@InvestmentID				= InvestmentID				,	
				@InvestorID					= InvestorID				, 
				@VoucherDate				= VoucherDate				,
				@CurrencyID					= CurrencyID				,
				@AutoJournal				= AutoJournal	
			FROM InvestmentJournals
		WHERE ID = @ID
	END
	--Select Statements

	IF @InvestmentJournalStatusID = 'Created'
	BEGIN
		--############# Currency #################
		BEGIN
			SET @MainCurrencyID = DBO.Currency_MainCurrency()
			IF( @CurrencyID IS NULL )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Currency IS NULL ' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'العملة غير موجودة ' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END
		
			IF( @MainCurrencyID IS NULL )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Main Currency IS NULL ' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'العملة الرئيسية غير موجودة' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END
		
			IF( @CurrencyID = @MainCurrencyID ) 
			BEGIN
				SET @ExchangeRate = 1
			END
			ELSE 
			BEGIN
				SET @ExchangeRate = DBO.Currency_ExchangeRate(@CurrencyID , @VoucherDate , 0 )
			END
		
			IF ( ISNULL(@ExchangeRate , 0 ) = 0 )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equale Zero' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'معدل الصرف غير موجود أو يساوى صفر'

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END	
		END

		--############# Currency #################

		--Validations
		BEGIN
		
			SET @Count	=	0

			SELECT	@Count	= COUNT(ID)
				FROM InvestmentJournalTrans
			WHERE InvestmentJournalID = @ID

			--Check there are any transactions in investment journal trans
			IF @Count = 0
			BEGIN
				IF @LanguageID	= 1
					SET @ErrorMessage	=	'Please fill transactions first in the transaction tab before approving'
				ELSE IF @LanguageID	=	2
					SET @ErrorMessage	=	'ارجو ادخال حركات قبل اعتماد المعاملة'
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END
			--Check there are any transactions in investment journal trans	

		END
		--Validations

		-- #### #### Create Ledger #### #### --
		IF @ID_Journal IS NULL
		BEGIN
			SELECT @JournalNameID	= InvestmentJournalJN
				FROM InvestmentParameter
			WHERE ID = 1

			IF( @JournalNameID IS NULL )
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'اسم دفتر القيد فارغ'
			
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END
			
									
			SET @JournalStatusID	= 'Created'
			SET @CreatedUser		= @UserID			
			SET @CreatedDate		= GETDATE()
			
			SET @DescriptionAr		= @DescriptionAr + ' بتاريخ ' + CONVERT( VARCHAR(50) , @VoucherDate)
			SET @DescriptionEn		= @DescriptionEn + ' In Date ' + CONVERT( VARCHAR(50) , @VoucherDate)

			SET @MainCurrencyID		= DBO.Currency_MainCurrency()

			SET @ReferenceTableName		= 'InvestmentJournals'
			SET @ReferenceTableRecordID	= @InvestmentJournalID
				
			EXECUTE AccountJournal_CreateAutomatic 
						@JournalNameID		, @VoucherDate				,
						@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
						@DescriptionEn		, @DescriptionAr			, 						
						@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		, 
						@ReferenceTableName	, @ReferenceTableRecordID	,
						@CreatedUser		, 
						@CreatedDate		, @CompanyID				, @UserID				, @LanguageID		,
						@Note				, @ErrorMessage OUTPUT
	
		END			
		-- #### #### Create Ledger #### #### --

		SET	@TotalDebit					=	0
		SET	@TotalCredit				=	0
		SET @MainCurrencyTotalCredit	=	0
		SET @MainCurrencyTotalDebit		=	0
	
		DECLARE InvestmentJournalTrans CURSOR FOR
			SELECT	ID									, InvestorID				, InvestmentID							, 
					AccountTypeID						, AccountID					, DescriptionAr							, 
					DescriptionEn						, Debit						, Credit								, 
					ProfitDistributionTransID			, OffsetAccountTypeID		, OffsetAccountID						, 
					InvestmentContractID
				FROM InvestmentJournalTrans
			WHERE InvestmentJournalID = @InvestmentJournalID
				
		OPEN InvestmentJournalTrans
			
		FETCH NEXT FROM InvestmentJournalTrans INTO 
					@InvestmentJournalTransID			, @TransInvestorID			, @TransInvestmentID					, 
					@AccountTypeID						, @AccountID				, @DescriptionAr_Trans					, 
					@DescriptionEn_Trans				, @Debit					, @Credit								, 
					@ReferenceProfitDistributionTransID	, @OffsetAccountTypeID		, @OffsetAccountID						, 
					@InvestmentContractID
	
		--Create Journal Transactions
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			--SET @MainCurrencyDebit	= ROUND ( @Debit  * @ExchangeRate , 2 )
			--SET @MainCurrencyCredit	= ROUND ( @Credit * @ExchangeRate , 2 )

			--Set total debit and credit for it to be added to the total credit and debit in the contract for the investor
			--SET	@TotalCredit	= ISNULL(@Credit, 0)
			--SET	@TotalDebit		= ISNULL(@Debit, 0)
			--End

			SET @ReferenceTableName			= 'InvestmentJournalTrans'
			SET @ReferenceTableRecordID		= @InvestmentJournalTransID

			SET	@MainCurrencyTotalDebit		= ISNULL(@MainCurrencyDebit, 0)
			SET	@MainCurrencyTotalCredit	= ISNULL(@MainCurrencyCredit, 0)
			--Set Main Currency Debit and total debit

			--Get Investor Information
			BEGIN
				SELECT	@CustPostingProfileID	= CustPostingProfileID	, 
						@CustEnName				= DescriptionEn			,
						@CustArName				= DescriptionAr			, 
						@CustPaymentTermID		= CustPaymentTermID
					FROM CustTable
				WHERE ID = @TransInvestorID
			END
			--Get Investor Information

			--If this journal is not automated then check for the following under other wise just create journals
			IF @AutoJournal = 0
			BEGIN 
				--Get the settled amount and remaining amount for the selected installment if installment is filled
				IF @InvestmentInstallmentID > 0
				BEGIN
					SELECT	@Remaining				= Remaining					,	
							@MainCurrencyRemaining	= MainCurrencyRemaining
						FROM InvestmentContractInstallments
					WHERE ID = @InvestmentInstallmentID

					--If its a credit transaction and not related to profit distribution check
						-- if credit is lower than the remaining installment if yes then update it with the new values
					IF	@Credit	> 0 AND ISNULL(@ReferenceProfitDistributionTransID, 0) = 0
					BEGIN
						IF	@Credit	<=	@Remaining	AND	@MainCurrencyCredit <= @MainCurrencyRemaining
						BEGIN
							UPDATE	InvestmentContractInstallments
								SET	Remaining				= Remaining					-	@Credit						,
									Settled					= Settled					+	@Credit						,
									MainCurrencySettled		= MainCurrencySettled		+	@MainCurrencyCredit			,
									MainCurrencyRemaining	= MainCurrencyRemaining		-	@MainCurrencyCredit
							WHERE ID = @InvestmentInstallmentID

						END	
						ELSE
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Credit - ' + CAST(@Credit as varchar) +' - is higher than the amount remaining of the installment  - ' + CAST(@Remaining as varchar)
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'قيمة المدفوع - ' + CAST(@Credit as varchar) +' - اعلى من قيمة ما تبقى من الدفعة  - ' + CAST(@Remaining as varchar)
			
							RAISERROR(@ErrorMessage , 18 , 1 )
							RETURN
						END
					END
					--If its a credit transaction and not related to profit distribution check if credit is lower than the remaining installment if yes then update it with the new values
				
					--If its a debit update the remaining with the new amount
					ELSE IF @Debit  > 0 AND ISNULL(@ReferenceProfitDistributionTransID, 0) = 0
					BEGIN
						UPDATE	InvestmentContractInstallments
							SET	Remaining				=	Remaining				+	@Debit							,
								MainCurrencyRemaining	=	MainCurrencyRemaining	-	@MainCurrencyDebit
						WHERE	ID = @InvestmentInstallmentID
					END
					--If its a debit update the remaining with the new amount
				END
				--Get the settled amount and remaining amount for the selected installment if installment is filled

				--Check if installment is not and its not a profit distribution related trans
				ELSE IF	ISNULL(@InvestmentInstallmentID , 0) = 0 --AND ISNULL(@ReferenceProfitDistributionTransID, 0) = 0 
				BEGIN
					--If its a credit transaction then see if the investor has installments if yet then he must pay those first
					IF @ReferenceCreditTransaction = 1
					BEGIN
						SET @Count	=	0

						SELECT @Count	=	COUNT(ID)
							FROM InvestmentContractInstallments
						WHERE InvestmentID		= @TransInvestmentID 
						  AND InvestorID		= @TransInvestorID

						IF @Count > 0
						BEGIN	
							IF @LanguageID = 1
								SET @ErrorMessage = 'Please choose an installment'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'ارجو اختيار قسط' 
			
							RAISERROR(@ErrorMessage , 18 , 1 )
							RETURN
						END
					END
					--If its a credit transaction then see 
						--if the investor has installments if yet then he must pay those first
				END
				--Check if installment is not and its not a profit distribution related trans

				--If its credit transaction then create journal transaction with credit
				IF	ISNULL(@ReferenceCreditTransaction, 0) = 1 
				BEGIN
					SET @DescriptionAr_Trans = 'قيد دائن لمستثمر  ' + ISNULL(@CustArName , '') +
												' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
					SET @DescriptionEn_Trans	 = 'Credit transaction For Investor ' + ISNULL(@CustEnName , '') +
													' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
														+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')
					--Create journal transactions
					BEGIN
						--If both account ID and offset account ID are empty then the ledger 
							--will be from investemnt account with posting profile 2 to customer account
						IF ISNULL(@AccountID, 0) = 0 AND ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
					
							--From investment account 
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Investment'					, @TransInvestmentID					,	
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					,
									@CurrencyID						, @ExchangeRate							, 
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--From investment account 
							
							--to customer account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						, 
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						,	
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--to customer account
							
							IF @Debit > 0
							BEGIN

								SET @ID = @ID
							END
						END
						--If both account ID and offset account ID are empty then the ledger will be from investemnt account with posting profile 2 to customer account
						ELSE
						BEGIN
							--Both account ID and Offset account ID must be filled
							IF ISNULL(@AccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END

							IF ISNULL(@OffsetAccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Offset account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب المقابل فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
							--Both account ID and Offset account ID must be filled

							--if the offset account id is investment then set investment posting profile to 1 else put it 2
							IF @OffsetAccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--if the offset account id is investment then set investment posting profile to 1 else put it 2

							--From Investment account 
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Investment'					, @TransInvestmentID					, 
									@Credit							, @Debit								,	
									@MainCurrencyCredit				, @MainCurrencyDebit					,	
									@CurrencyID						, @ExchangeRate							,	
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--From Investment account

							--to offset account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@OffsetAccountTypeID			, @OffsetAccountID						, 
									@Debit							, @Credit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--to offset account

							IF @Debit > 0 AND @OffsetAccountTypeID = 'Customer'
							BEGIN

								SET @ID = @ID
							END

							--Set investment posting profile to 1 if the account type is investment other wise set it to 2
							IF @AccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--Set investment posting profile to 1 if the account type is investment other wise set it to 2

							--from account ID
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@AccountTypeID					, @AccountID							, 
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--from account ID
							IF @Debit > 0 AND @OffsetAccountTypeID = 'Customer'
							BEGIN

								SET @ID = @ID
							END

							--if the account type is customer do account journal trans details
							IF @AccountTypeID = 'Customer' AND @Credit > 0
							BEGIN
								EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Credit									, 0											,
									@MainCurrencyCredit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID
							END									    

							--to Customer Account ID
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						, 
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--to Customer Account ID

							IF @Debit > 0 AND @OffsetAccountTypeID = 'Customer'
							BEGIN

								SET @ID = @ID
							END

						END
					END
					--Create journal transactions
				END
				--If its credit transaction then create journal transaction with credit

				--if the transaction is debit then create journal transaction with debit
				ELSE IF ISNULL(@ReferenceDebitTransaction, 0) = 1
				BEGIN
					SET @DescriptionAr_Trans = 'قيد مدين لمستثمر  ' + ISNULL(@CustArName , '') +
												' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
					SET @DescriptionEn_Trans	 = 'Debit Transaction For Investor ' + ISNULL(@CustEnName , '') +
													' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
														+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')
					
					--Create Transaction
					BEGIN
					--If both account ID and offset account ID are empty then the ledger will be from customer account to investment account with posting profile 2
						IF ISNULL(@AccountID, 0) = 0 AND ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
					
							--From customer account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						, 
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--From customer account
							IF @Debit > 0 AND @OffsetAccountTypeID = 'Customer'
							BEGIN

								SET @ID = @ID
							END

							--Create Account journal trans details
							IF @Debit > 0
							BEGIN
								EXECUTE AccountJournalTransDetails_CreateAutomatic
										0										, @ID_Journal								,				
										@Debit									, 0											,
										@MainCurrencyDebit						, 0											,
										NULL									, @Exchangerate								,
										@ID_Journal_Trans						, 								
										'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
										'CI'									, @InvestmentJournalID						, 
										NULL									,
										0										, ''										,
										0										, NULL										,
										@ReferenceRecordDueDate					,
										0										, @CompanyID								,
										@UserID									, @LanguageID			
							END
							--Create Account journal trans details

							--To investment account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						, 
									'Investment'					, @InvestmentID							, 
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--To investment account

						END
						--If both account ID and offset account ID are empty then the ledger will be from customer account to investment account with posting profile 2
						ELSE
						BEGIN
							--Both account ID and Offset account ID must be filled
							IF ISNULL(@AccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END

							IF ISNULL(@OffsetAccountID, 0) = 0
							BEGIN
								IF @LanguageID = 1
									SET @ErrorMessage = 'Offset account ID is null'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الحساب المقابل فارغ'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
							--Both account ID and Offset account ID must be filled

							IF @OffsetAccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--from offset account 
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@OffsetAccountTypeID			, @OffsetAccountID						,	
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--from offset account 
							IF @Debit > 0 AND @OffsetAccountTypeID = 'Customer'
							BEGIN

								SET @ID = @ID
							END

							IF @OffsetAccountTypeID = 'Customer' AND @Debit > 0
							BEGIN
								
								EXECUTE AccountJournalTransDetails_CreateAutomatic
										0										, @ID_Journal								,				
										@Debit									, 0											,
										@MainCurrencyDebit						, 0											,
										NULL									, @Exchangerate								,
										@ID_Journal_Trans						, 								
										'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
										'CI'									, @InvestmentJournalID						, 
										NULL									,
										0										, ''										,
										0										, NULL										,
										@ReferenceRecordDueDate					,
										0										, @CompanyID								,
										@UserID									, @LanguageID			
							
							END		
							--To investment account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Investment'					, @TransInvestmentID					,	
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					, 
									@CurrencyID						, @ExchangeRate							, 
									2								, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--To investment account

							IF @AccountTypeID = 'Investment'
							BEGIN
								SET @OffsetPostingProfile = 1
							END

							ELSE 
							BEGIN
								SET @OffsetPostingProfile = 2
							END
							--from customer account
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									'Customer'						, @TransInvestorID						,	
									@Debit							, @Credit								, 
									@MainCurrencyDebit				, @MainCurrencyCredit					, 
									@CurrencyID						, @ExchangeRate							, 
									@CustPostingProfileID			, @CustPaymentTermID					, 
									'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							IF @Debit > 0 AND @OffsetAccountTypeID = 'Customer'
							BEGIN

								SET @ID = @ID
							END
							--from customer account
							--Account journal trans
							IF @Debit > 0
							BEGIN						 
								EXECUTE AccountJournalTransDetails_CreateAutomatic
										0										, @ID_Journal								,				
										@Debit									, 0											,
										@MainCurrencyDebit						, 0											,
										NULL									, @Exchangerate								,
										@ID_Journal_Trans						, 								
										'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
										'CI'									, @InvestmentJournalID						, 
										NULL									,
										0										, ''										,
										0										, NULL										,
										@ReferenceRecordDueDate					,
										0										, @CompanyID								,
										@UserID									, @LanguageID			
							END
							--Account journal trans
							--To account ID
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
									0								, @ID_Journal							, @VoucherID						,	
									@AccountTypeID					, @AccountID							, 
									@Credit							, @Debit								, 
									@MainCurrencyCredit				, @MainCurrencyDebit					,
									@CurrencyID						, @ExchangeRate							, 
									@OffsetPostingProfile			, NULL									, 
									NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
									NULL							, NULL									, 
									NULL							, NULL									, NULL								,
									NULL							,
									@ReferenceTableName				, @ReferenceTableRecordID				, 
									''								, @DimensionTransID_IN					, @CompanyID						, 
									NULL							, NULL									,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									NULL							, NULL									, NULL								,
									@UserID							, @LanguageID							, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

							IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
							BEGIN
								RAISERROR(@ErrorMessage ,18 , 1)
								RETURN
							END
							--To account ID

							IF @Debit > 0 AND @OffsetAccountTypeID = 'Customer'
							BEGIN

								SET @ID = @ID
							END

							IF @AccountTypeID = 'Vendor' AND @Debit > 0
							BEGIN

								EXECUTE AccountJournalTransDetails_CreateAutomatic 
									0						, @ID_Journal					,
									0						, @Debit						,
									0						, @MainCurrencyDebit			,
									NULL					, @ExchangeRate					, 
									@ID_Journal_Trans		, 									
									@ReferenceTableName		, @InvestmentJournalTransID		,
									'Journal Trans'			, @InvestmentJournalID			,
									NULL					,
									0						, ''							,
									0						,
									NULL					,
									NULL					,
									0						, @CompanyID					,
									@UserID					, @LanguageID
							END
						END
					END
					--Create Transaction

				END
				--if the transaction is debit then create journal transaction with debit

				SET	@TotalCredit	= ISNULL(@Credit, 0)
				SET	@TotalDebit		= ISNULL(@Debit, 0)

			END
			--If this journal is not automated then check for the following under other wise just create journals

			--Automated journal coming from profit distribution
			ELSE
			BEGIN
				
				SET @DescriptionAr_Trans = 'قيد دائن لمستثمر  ' + ISNULL(@CustArName , '') +
												' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionAr_Trans , ' ')
			
				SET @DescriptionEn_Trans	 = 'Credit transaction For Investor ' + ISNULL(@CustEnName , '') +
												' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
													+ ' - ' + ISNULL(@DescriptionEn_Trans , ' ')

				--Check if the transaction is profit distribution transaction (Coming from proposal [Profit Distribution Transaction])
				BEGIN
					--Check if credit is higher than the remaining amount
					IF @Credit > @ReferenceRemaining
					BEGIN	
						IF @LanguageID = 1
							SET @ErrorMessage = 'The amount of credit is higher than the remaining amount ' 
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'قيمة الدائن اكبر من القيمة المتبقية'

						RAISERROR( @ErrorMessage , 18 , 1 )
						RETURN
					END
					--Check if credit is higher than the remaining amount
				END
				--Check if the transaction is profit distribution transaction (Coming from proposal [Profit Distribution Transaction])

				IF @ReferenceType = 'Sales'
				BEGIN
					--Both account ID and Offset account ID must be filled
					IF @TransInvestorID IS NULL
					BEGIN
						
						IF @AccountID > 0
						BEGIN
							SET @ErrorMessage = 'Please dont remove account id from transaction number - ' + CONVERT(VARCHAR(50), @InvestmentJournalTransID)
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END

						IF @OffsetAccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@OffsetAccountTypeID			, @OffsetAccountID						,	
								@Debit							, @Credit								, 
								@MainCurrencyDebit				, @MainCurrencyCredit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--from offset account 

						IF @OffsetAccountTypeID = 'Customer' AND @Debit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Credit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Credit									,
									0										, @MainCurrencyCredit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								'Investment'					, @TransInvestmentID					, 
								@Credit							, @Debit								,	
								@MainCurrencyCredit				, @MainCurrencyDebit					,	
								@CurrencyID						, @ExchangeRate							,	
								1								, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END

					END
					ELSE
					BEGIN
						IF ISNULL(@AccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END

						IF ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Offset account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب المقابل فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END
						--Both account ID and Offset account ID must be filled

					--if the offset account id is investment then set investment posting profile to 1 else put it 2
						IF @OffsetAccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END
						--if the offset account id is investment then set investment posting profile to 1 else put it 2
					
						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								'Customer'						, @TransInvestorID						, 
								@Debit							, @Credit								, 
								@MainCurrencyDebit				, @MainCurrencyCredit					, 
								@CurrencyID						, @ExchangeRate							, 
								@CustPostingProfileID			, @CustPaymentTermID					, 
								'Payment'						, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						
						IF @Debit > 0
						BEGIN
							--Create Account journal trans details
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							--Create Account journal trans details
						END
						
						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@OffsetAccountTypeID			, @OffsetAccountID						,	
								@Debit							, @Credit								, 
								@MainCurrencyDebit				, @MainCurrencyCredit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--from offset account 

						IF @OffsetAccountTypeID = 'Customer' AND @Credit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Credit									, 0											,
									@MainCurrencyCredit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Debit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Debit									,
									0										, @MainCurrencyDebit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								'Investment'					, @TransInvestmentID					, 
								@Credit							, @Debit								,	
								@MainCurrencyCredit				, @MainCurrencyDebit					,	
								@CurrencyID						, @ExchangeRate							,	
								1								, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END

						IF @AccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END

						
						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@AccountTypeID					, @AccountID							, 
								@Credit							, @Debit								, 
								@MainCurrencyCredit				, @MainCurrencyDebit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--To account ID


						IF @AccountTypeID = 'Customer' AND @Credit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Credit									, 0											,
									@MainCurrencyCredit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @AccountTypeID = 'Vendor' AND @Debit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Debit									,
									0										, @MainCurrencyDebit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END
					END

					SET	@TotalCredit	= ISNULL(@Credit, 0)
					SET	@TotalDebit		= ISNULL(@Debit, 0)

				END
				ELSE
				BEGIN
					--IF ISNULL(@TransInvestorID, 0) = 0
					BEGIN
						IF ISNULL(@AccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END

						IF ISNULL(@OffsetAccountID, 0) = 0
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Offset account ID is null'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب المقابل فارغ'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END
						--Both account ID and Offset account ID must be filled

						--if the offset account id is investment then set investment posting profile to 1 else put it 2
						IF @OffsetAccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END
						--if the offset account id is investment then set investment posting profile to 1 else put it 2

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@OffsetAccountTypeID			, @OffsetAccountID						,	
								@Debit							, @Credit								, 
								@MainCurrencyDebit				, @MainCurrencyCredit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--from offset account 

						IF @OffsetAccountTypeID = 'Customer' AND @Debit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Debit									, 0											,
									@MainCurrencyDebit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @OffsetAccountTypeID = 'Vendor' AND @Credit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Credit									,
									0										, @MainCurrencyCredit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

						IF @AccountTypeID = 'Investment'
						BEGIN
							SET @OffsetPostingProfile = 1
						END

						ELSE 
						BEGIN
							SET @OffsetPostingProfile = NULL
						END

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	
								0								, @ID_Journal							, @VoucherID						,	
								@AccountTypeID					, @AccountID							, 
								@Credit							, @Debit								, 
								@MainCurrencyCredit				, @MainCurrencyDebit					, 
								@CurrencyID						, @ExchangeRate							, 
								@OffsetPostingProfile			, NULL									, 
								NULL							, @DescriptionAr_Trans					, @DescriptionEn_Trans				, 
								NULL							, NULL									, 
								NULL							, NULL									, NULL								,
								NULL							,
								@ReferenceTableName				, @ReferenceTableRecordID				, 
								''								, @DimensionTransID_IN					, @CompanyID						, 
								NULL							, NULL									,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								NULL							, NULL									, NULL								,
								@UserID							, @LanguageID							, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18 , 1)
							RETURN
						END
						--To account ID

						IF @AccountTypeID = 'Customer' AND @Credit > 0
						BEGIN
								
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									@Credit									, 0											,
									@MainCurrencyCredit						, 0											,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID			
							
						END		
						ELSE IF @AccountTypeID = 'Vendor' AND @Debit > 0
						BEGIN
							EXECUTE AccountJournalTransDetails_CreateAutomatic
									0										, @ID_Journal								,				
									0										, @Debit									,
									0										, @MainCurrencyDebit						,
									NULL									, @Exchangerate								,
									@ID_Journal_Trans						, 								
									'InvestmentJournalTrans'				, @InvestmentJournalTransID					,
									'CI'									, @InvestmentJournalID						, 
									NULL									,
									0										, ''										,
									0										, NULL										,
									@ReferenceRecordDueDate					,
									0										, @CompanyID								,
									@UserID									, @LanguageID	
						END

					END
				END
				
			END
			--Automated journal coming from profit distribution
			------------------------------------------------------------------------------------	
			
			UPDATE	InvestmentContracts
				SET	TotalDebit				= TotalDebit				+ @TotalDebit					,
					TotalCredit				= TotalCredit				+ @TotalCredit					,
					MainCurrencyTotalDebit	= MainCurrencyTotalDebit	+ @MainCurrencyTotalDebit		,
					MainCurrencyTotalCredit	= MainCurrencyTotalCredit	+ @MainCurrencyTotalCredit		
			WHERE ID = @InvestmentContractID	

			UPDATE InvestmentContracts
				SET InvestmentAmount	= (TotalCredit	- TotalDebit)
			WHERE ID = @InvestmentContractID

			SET @Count = 0
		
			SELECT @Count = COUNT(ID) 
				FROM InvestmentContracts
			WHERE ID			= @InvestmentContractID 
			  AND TotalDebit	> TotalCredit

			IF @Count > 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Total debit cannot be higher than total credit'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة المدين اعلى من قيمة الدائن' 
			
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END

			SET @Count = 0

			SELECT @Count	= COUNT(ID)
				FROM InvestmentContracts
			WHERE ID = @InvestmentContractID
			  AND InvestmentAmount > ISNULL(AgreementAmount, InvestmentAmount)
			  AND ISNULL(AgreementAmount, 0) > 0

			IF @Count > 0
			BEGIN
				SET @ErrorMessage = 'You cant have the investment amount higher than the agreed amount in contract number - ' + CONVERT(VARCHAR(50), @InvestmentContractID)
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			FETCH NEXT FROM InvestmentJournalTrans INTO 
					@InvestmentJournalTransID			, @TransInvestorID			, @TransInvestmentID					, 
					@AccountTypeID						, @AccountID				, @DescriptionAr_Trans					, 
					@DescriptionEn_Trans				, @Debit					, @Credit								, 
					@ReferenceProfitDistributionTransID	, @OffsetAccountTypeID		, @OffsetAccountID						, 
					@InvestmentContractID
		END
		--Create Journal Transactions

		CLOSE InvestmentJournalTrans
		DEALLOCATE  InvestmentJournalTrans		

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID
		UPDATE InvestmentJournals
			SET InvestmentJournalstatusID	= 'Approved'	,
			PostedUser						= @UserID		,
			PostedDate						= GETDATE()		,
			LedgerVoucherID					= @VoucherID	
		WHERE ID = @ID
	END
	ELSE
	BEGIN

		SET @ErrorMessage = '$Status-1$'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN

	END
END
	
	




-- SQL_STORED_PROCEDURE InvestmentJournals_Proposal


-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournals_Proposal]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvestmentJournalStatusID			VARCHAR(50)			DECLARE	@ProfitDistributionID				INT					
	DECLARE	@SalesAmountCheck					BIT					DECLARE	@ProfitAmountCheck					BIT					

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID						VARCHAR(4)

	DECLARE	@ProfitDistProfitAmount				DECIMAL(18,6)		DECLARE	@ProfitDistSalesAmount				DECIMAL(18,6)
	DECLARE	@PaidProfitAmount					DECIMAL(18,6)		DECLARE	@PaidSalesAmount					DECIMAL(18,6)

	DECLARE	@ReferenceRemaining					DECIMAL(18,6)		DECLARE	@ReferenceTableName					VARCHAR(255)
	DECLARE	@ReferenceRecordID					INT					DECLARE	@ReferencePaidProfit				DECIMAL(18,6)
	DECLARE	@ReferenceAmount					DECIMAL(18,6)		DECLARE	@ReferenceDescriptionEn				VARCHAR(255)
	DECLARE	@ReferenceDescriptionAr				VARCHAR(255)		DECLARE	@ReferencePaidSales					DECIMAL(18,6)	
	DECLARE	@ReferenceType						VARCHAR(50)

	DECLARE	@TransInvestmentID					INT					DECLARE	@TransInvestorID					INT
	DECLARE	@InvestmentContractID				INT	
					
	DECLARE	@TransCurrencyID					VARCHAR(4)			DECLARE	@TransMainCurrencyID				VARCHAR(4)
	
	DECLARE	@TransID							INT						
	
	DECLARE @ErrorMessage						VARCHAR(250)		

	--Get Data
	SELECT	@CurrencyID					= CurrencyID					,	
			@InvestmentJournalStatusID	= InvestmentJournalStatusID		,	
			@SalesAmountCheck			= SalesAmount					,
			@ProfitAmountCheck			= ProfitAmount					,	
			@ProfitDistributionID		= ProfitDistributionID	
		FROM InvestmentJournals
	WHERE ID = @ID

	IF @InvestmentJournalStatusID	=	'Created'
	BEGIN

		IF (ISNULL(@SalesAmountCheck, 0) = 0 AND ISNULL(@ProfitAmountCheck, 0) = 0) OR ISNULL(@ProfitDistributionID, 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Please check if either profit amount or sales amount is check and profit distribution id is choosen' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'ارجو التأكد ان واحد من قيمة المبيعات او قيمة الربح مختارة و ايضا اختيار احد سجلات توزيع الارباح' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END

		DECLARE	InvestProfitDistTrans CURSOR FOR
			SELECT	InvestmentProfitDistributionTrans.ID			, InvestmentProfitDistributionTrans.ProfitAmount	, 
					InvestmentSalesAmount							, PaidProfit										, 
					PaidSalesAmount									, InvestmentProfitDistributions.InvestmentID		,	
					InvestmentProfitDistributionTrans.InvestorID	, CurrencyID										,	
					MainCurrencyID
				FROM InvestmentProfitDistributionTrans 
				INNER JOIN InvestmentProfitDistributions
				ON InvestmentProfitDistributionTrans.ProfitDistributionID = InvestmentProfitDistributions.ID
			WHERE ProfitDistributionID										= @ProfitDistributionID
			  AND InvestmentProfitDistributions.ProfitDistributionStatusID	= 'Approved'

		OPEN InvestProfitDistTrans

		FETCH NEXT FROM InvestProfitDistTrans INTO 
					@TransID										, @ProfitDistProfitAmount							, 
					@ProfitDistSalesAmount							, @PaidProfitAmount									, 
					@PaidSalesAmount								, @TransInvestmentID							,
					@TransInvestorID								, @TransCurrencyID									,
					@TransMainCurrencyID																			    

		WHILE @@FETCH_STATUS = 0
		
		BEGIN

			SELECT	@InvestmentContractID	= ID
				FROM InvestmentContracts
			WHERE InvestorID	= @TransInvestorID	
			  AND InvestmentID	= @TransInvestmentID

			SET @ReferenceTableName			= 'InvestmentProfitDistributionsTrans'
			SET @ReferenceRecordID			= @TransID
			
			
			IF	@ProfitAmountCheck = 1
			BEGIN
				
				SET	@ReferenceAmount		=	ISNULL(@ProfitDistProfitAmount, 0)
				SET	@ReferencePaidProfit	=	ISNULL(@PaidProfitAmount, 0)
				SET	@ReferenceRemaining		=	ISNULL((@ReferenceAmount	-	@ReferencePaidProfit), 0)
				SET	@ReferenceType			=	'Profit'

				SET	@ReferenceDescriptionEn	=	'Profit Amount'
				SET @ReferenceDescriptionAr	=	'قيمة ربح'

				IF @ReferenceRemaining > 0
				BEGIN
					INSERT INTO InvestmentJournalTrans
					(	InvestmentJournalID				, InvestmentContractID		, AccountID							, 
						MainCurrencyID					, MainCurrencyDebit			, MainCurrencyCredit				, 
						ReferenceRecordID				, ReferenceTable			, InvestmentID						, 
						InvestorID						, DescriptionEn				, DescriptionAr						,
						InvestmentInstallmentID			, AccountTypeID				, AccountCode						, 
						InvestmentTransTypeID			, CurrencyID				, Debit								, 
						Credit							, ReferenceAmount			, ReferencePaid						, 
						ReferenceRemaining				, ReferenceDescriptionEn	,  
						DebitTransaction				, CreditTransaction			, ReferenceDescriptionAr			,
						CompanyID						, ProfitDistributionTransID	, ReferenceType		
					)
					
					VALUES
					(	@ID								, @InvestmentContractID		, NULL								,	
						@MainCurrencyID					, 0							, 0									, 
						@TransID						, @ReferenceTableName		, @TransInvestmentID				, 
						@TransInvestorID				, ''						, ''								,
						NULL							, NULL						, NULL								,	
						NULL							, @TransCurrencyID			, 0									, 
						0								, @ReferenceAmount			, @ReferencePaidProfit				, 
						@ReferenceRemaining				, @ReferenceDescriptionEn	,  
						0								, 1							, @ReferenceDescriptionAr			,
						@CompanyID						, @TransID					, @ReferenceType		
					)
				END
			END

			IF	@SalesAmountCheck = 1
			BEGIN

				SET	@ReferenceAmount		= @ProfitDistSalesAmount
				SET	@ReferencePaidSales		= ISNULL(@PaidSalesAmount , 0)
				SET	@ReferenceRemaining		= ISNULL((@ReferenceAmount	-	@ReferencePaidSales), 0)
				SET @ReferenceType			= 'Sales'

				SET	@ReferenceDescriptionEn	= 'Sales Amount'
				SET @ReferenceDescriptionAr	= 'قيمة مبيعات'

				IF @ReferenceRemaining > 0
				BEGIN
					INSERT INTO InvestmentJournalTrans
					(
						InvestmentJournalID				, InvestmentContractID		, AccountID							, 
						MainCurrencyID					, MainCurrencyDebit			, MainCurrencyCredit				, 
						ReferenceRecordID				, ReferenceTable			, InvestmentID						, 
						InvestorID						, DescriptionEn				, DescriptionAr						,
						InvestmentInstallmentID			, AccountTypeID				, AccountCode						, 
						InvestmentTransTypeID			, CurrencyID				, Debit								, 
						Credit							, ReferenceAmount			, ReferencePaid						, 
						ReferenceRemaining				, ReferenceDescriptionEn	, 
						DebitTransaction				, CreditTransaction			, ReferenceDescriptionAr			,
						CompanyID						, ProfitDistributionTransID	, ReferenceType	
					)
					VALUES
					(
						@ID								, @InvestmentContractID		, NULL								,	
						@MainCurrencyID					, 0							, 0									, 
						@TransID						, @ReferenceTableName		, @TransInvestmentID				, 
						@TransInvestorID				, ''						, ''								,
						NULL							, NULL						, NULL								,	
						NULL							, @TransCurrencyID			, 0									, 
						0								, @ReferenceAmount			, @ReferencePaidSales				, 	
						@ReferenceRemaining				, @ReferenceDescriptionEn	,  
						0								, 1							, @ReferenceDescriptionAr			,
						@CompanyID						, @TransID					, @ReferenceType
					)
				END

			END

			FETCH NEXT FROM InvestProfitDistTrans INTO 
					@TransID										, @ProfitDistProfitAmount							, 
					@ProfitDistSalesAmount							, @PaidProfitAmount									, 
					@PaidSalesAmount								, @TransInvestmentID							,
					@TransInvestorID								, @TransCurrencyID									,
					@TransMainCurrencyID
		END 
		
		CLOSE InvestProfitDistTrans 
		DEALLOCATE InvestProfitDistTrans
	END
END


-- SQL_STORED_PROCEDURE InvestmentJournals_Reject



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournals_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@InvestmentJournalStatusID				VARCHAR(50)			
	--Get Data
	SELECT	@InvestmentJournalStatusID	=	InvestmentJournalStatusID		
		FROM InvestmentJournals
	WHERE ID = @ID
	--Get Data
	
	IF(@InvestmentJournalStatusID = 'Created') 
	BEGIN
		UPDATE	InvestmentJournals
			SET	InvestmentJournalStatusID	= 'Rejected'	
		WHERE ID = @ID
	END
END




-- SQL_STORED_PROCEDURE InvestmentJournalTrans_Clear

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournalTrans_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DELETE FROM InvestmentJournalTransDetails
		WHERE InvestmentJournalTransID	= @ID
END




-- SQL_STORED_PROCEDURE InvestmentJournalTrans_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournalTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvestmentID						INT						DECLARE	@InvestorID							INT
	DECLARE	@InvestmentTransTypeID				INT						

	DECLARE	@Debit								DECIMAL(18,6)			DECLARE	@MainCurrencyDebit					DECIMAL(18,6)
	DECLARE	@Credit								DECIMAL(18,6)			DECLARE	@MainCurrencyCredit					DECIMAL(18,6)

	DECLARE	@InvestmentJournalID				INT						DECLARE	@ProfitDistributionTransID			INT	
	DECLARE	@InvestorID_Header					INT						DECLARE	@InvestmentID_Header				INT
	DECLARE	@VoucherDate						DATE					

	DECLARE	@OffsetAccountTypeID				VARCHAR(50)				DECLARE @OffsetAccountCode					VARCHAR(50)
	DECLARE	@OffsetAccountID					INT						DECLARE	@OffsetInvestmentPostingProfileID	INT

	DECLARE	@ReferenceTransTypeID				VARCHAR(50)
				
	DECLARE	@ExchangeRate						DECIMAL(18,6)			DECLARE @MainCurrencyID						VARCHAR(4)

	DECLARE	@InstallmentAmount_SUM				DECIMAL(18,6)			DECLARE	@Remaining_SUM						DECIMAL(18,6)

	DECLARE	@TransCount							INT						DECLARE	@ErrorMessage						VARCHAR(255)
	
	SELECT	@InvestmentJournalID				= InvestmentJournalID				, 
			@InvestmentID						= InvestmentID						, 
			@InvestorID							= InvestorID						, 
			@InvestmentTransTypeID				= InvestmentTransTypeID				,
			@Debit								= Debit								,
			@Credit								= Credit							,
			@ExchangeRate						= ExchangeRate						,
			@OffsetAccountTypeID				= OffsetAccountTypeID				,
			@OffsetAccountCode					= OffsetAccountCode					,
			@OffsetAccountID					= OffsetAccountID					,
			@OffsetInvestmentPostingProfileID	= OffsetInvestmentPostingProfileID	,
			@ProfitDistributionTransID			= ProfitDistributionTransID			,
			@ReferenceTransTypeID				= ReferenceTransTypeID
		FROM InvestmentJournalTrans
	WHERE ID = @ID

	SELECT	@InvestmentID_Header	= InvestmentID	, 
			@InvestorID_Header		= InvestorID	,
			@VoucherDate			= VoucherDate	
		FROM InvestmentJournals
	WHERE ID = @InvestmentJournalID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
	IF @ReferenceTransTypeID IS NULL AND @InvestorID IS NULL
	BEGIN
		SET @ErrorMessage = 'Please fill the investor'
		
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	SET	@MainCurrencyDebit		= @Debit	* @ExchangeRate

	--IF ABS(@MainCurrencyDebit)	< 0.001 SET @MainCurrencyDebit = 0
	--SET	@MainCurrencyDebit		= CAST (@MainCurrencyDebit AS NUMERIC(18,2))
	SET @MainCurrencyDebit		= DBO.Currency_GetRoundedValue(@MainCurrencyDebit, @MainCurrencyID, -1)
	
	SET	@MainCurrencyCredit		= @Credit	* @ExchangeRate
		
	--IF ABS(@MainCurrencyCredit)	< 0.001 SET @MainCurrencyCredit = 0
	--SET	@MainCurrencyCredit		= CAST (@MainCurrencyCredit AS NUMERIC(18,2))
	SET @MainCurrencyCredit		= DBO.Currency_GetRoundedValue(@MainCurrencyCredit, @MainCurrencyID, -1)
	
	--Validations
	BEGIN
		
		IF @InvestmentID_Header IS NOT NULL
		BEGIN
			--Check if header investment is the same in the as the transaction
			IF @InvestmentID <> @InvestmentID_Header
			BEGIN
				
				SET @ErrorMessage = '$Investment-0028$' 
			
				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END
			--Check if header investment is the same in the as the transaction
		END

		IF @InvestorID_Header IS NOT NULL
		BEGIN
			--Check if header investor is the same as trans investor
			IF @InvestorID <> @InvestorID_Header
			BEGIN
				
				SET @ErrorMessage = '$Investment-0029' 
				
				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END
			--Check if header investor is the same as trans investor
		END

		SET @TransCount = 0

		SELECT	@InstallmentAmount_SUM	= SUM(InstallmentAmount)	,
				@Remaining_SUM			= SUM(Remaining)			,
				@TransCount				= COUNT(ID)
			FROM InvestmentJournalTransDetails
		WHERE InvestmentJournalTransID	= @ID

		IF @TransCount > 0
		BEGIN
			IF @Credit = 0
			BEGIN
				SET @ErrorMessage = 'If you fetched installments for transaction with ID : ' + CONVERT(VARCHAR(50), @ID)
				
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			IF @Credit <> @InstallmentAmount_SUM
			BEGIN
				SET @ErrorMessage = 'Credit amount for transaction with ID : ' + CONVERT(VARCHAR(50), @ID) + 
										' does not equal to the total of installments amounts in installments'
				
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			IF @Credit > @Remaining_SUM
			BEGIN
				SET @ErrorMessage = 'Credit amount for transaction with ID : ' + CONVERT(VARCHAR(50), @ID) + 
										' is higher than total remaining for installments'
				
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END
		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM InvestmentContracts
		WHERE InvestmentID					= @InvestmentID 
		  AND InvestorID					= @InvestorID 
		  AND InvestmentContractStatusID	= 'Active'

		--Check if the investor is enrolled into the investment
		IF @TransCount = 0 AND @ProfitDistributionTransID IS NULL AND @ReferenceTransTypeID IS NULL
		BEGIN
			
			SET @ErrorMessage = '$Investment-0032$' 
			
			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END
		--Check if the investor is enrolled into the investment
		

		SET @TransCount	=	0

		SELECT @TransCount = COUNT(ID)
			FROM InvestmentContractInstallments
		WHERE InvestmentID	= @InvestmentID	
		  AND InvestorID	= @InvestorID

		--If the transaction is not related to profit distribution then an investment trans type must be chosen else then it must be empty
		IF @InvestmentTransTypeID IS NULL AND @ProfitDistributionTransID IS NULL AND @ReferenceTransTypeID IS NULL
		BEGIN
			
			SET @ErrorMessage = '$Investment-0033$' 
			
			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END
		
		ELSE IF @InvestmentTransTypeID IS NOT NULL AND @ProfitDistributionTransID IS NOT NULL
		BEGIN
			
			SET @ErrorMessage = '$Investment-0034' 
			
			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END
		--If the transaction is not related to profit distribution then an investment trans type must be chosen else then it must be empty
		
		IF @ReferenceTransTypeID IS NULL AND @OffsetAccountTypeID IS NULL
		BEGIN
			
			SELECT	@OffsetAccountTypeID				= 'Investment'	,
					@OffsetAccountID					= @InvestmentID	,
					@OffsetAccountCode					= Code			,
					@OffsetInvestmentPostingProfileID	= 1
			FROM InvestmentTable WHERE ID = @InvestmentID

		END

		--IF @ProfitDistributionTransID IS NOT NULL
		--BEGIN
			
		--	UPDATE InvestmentJournalTrans
		--		SET	MainCurrencyDebit	= @MainCurrencyDebit	,
		--			MainCurrencyCredit	= @MainCurrencyCredit	
		--	WHERE ID = @ID

		--END
		--ELSE
		BEGIN
			
			UPDATE IJT
				SET	OffsetAccountTypeID					= @OffsetAccountTypeID					,
					OffsetAccountID						= @OffsetAccountID						,
					OffsetAccountCode					= @OffsetAccountCode					,
					OffsetInvestmentPostingProfileID	= OffsetInvestmentPostingProfileID		,
					MainCurrencyDebit					= @MainCurrencyDebit					,
					MainCurrencyCredit					= @MainCurrencyCredit					,
					InvestmentContractID				= ISNULL(IC.ID , InvestmentContractID)
				FROM InvestmentJournalTrans IJT
					LEFT JOIN InvestmentContracts IC	ON IC.InvestmentID					= IJT.InvestmentID
														AND IC.InvestorID					= IJT.InvestorID
														AND IC.InvestmentContractStatusID	= 'Active'
														AND ReferenceTransTypeID			IS NULL
			WHERE IJT.ID = @ID

		END
	END
	--Validations

END



-- SQL_STORED_PROCEDURE InvestmentJournalTrans_Fetch



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentJournalTrans_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@InvestorID						INT						DECLARE	@InvestmentContractID			INT		

	DECLARE	@Debit							DECIMAL(18,6)			DECLARE	@Credit							DECIMAL(18,6)			

	DECLARE	@InvestmentJournalID			INT						DECLARE	@ReferenceTransTypeID			VARCHAR(50)
				
	DECLARE	@ErrorMessage					VARCHAR(255)			DECLARE	@Count							INT
	
	SELECT	@InvestorID					= InvestorID			, 
			@Debit						= Debit					,	
			@Credit						= Credit				, 
			@InvestmentJournalID		= InvestmentJournalID	, 
			@ReferenceTransTypeID		= ReferenceTransTypeID	,
			@InvestmentContractID		= InvestmentContractID
		FROM InvestmentJournalTrans
	WHERE ID = @ID

	IF ISNULL(@Credit, 0) <= 0
	BEGIN
		SET @ErrorMessage = 'Transaction must be credit in order to fetch installments regarding the chosen investor and investment'
		
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	IF @InvestorID IS NULL
	BEGIN
		SET @ErrorMessage = 'Investor must be filled in order to fetch his installments'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	IF @ReferenceTransTypeID IS NOT NULL
	BEGIN
		SET @ErrorMessage = 'You cant fetch installments if the transaction is - ' + @ReferenceTransTypeID
		
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	DELETE FROM InvestmentJournalTransDetails
		WHERE InvestmentJournalTransID = @ID

	INSERT INTO InvestmentJournalTransDetails 
	(
		CompanyID					, InstallmentID		, InvestmentJournalID	, 
		InvestmentJournalTransID	, Amount			, Settled				,
		Remaining					, InstallmentAmount
	)
	SELECT	@CompanyID				, ID				, @InvestmentJournalID	,
			@ID						, Amount			, Settled				,
			Remaining				, 0
		FROM InvestmentContractInstallments
	WHERE InvestmentContractID	= @InvestmentContractID
	
END



-- SQL_STORED_PROCEDURE InvestmentLoans_Create


-- =============================================
-- Author:		<Nader,Nader>
-- Create date: <28,3,2018>
-- Description:	<Description,This is first approval of loans,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentLoans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Code								VARCHAR(50)						DECLARE	@LoanDate							DATE
	DECLARE	@LoanStatusID						VARCHAR(50)						DECLARE	@DescriptionEn						NVARCHAR(255)
	DECLARE	@DescriptionAr						NVARCHAR(255)					DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE	@MainCurrencyID						VARCHAR(4)						DECLARE	@CustID								INT
	DECLARE	@LoanTypeID							INT								DECLARE	@MonthlyInstallments				INT
	DECLARE	@LoanAmount							DECIMAL(18,6)					DECLARE	@LoanAmountAfterInterest			DECIMAL(18,6)
	DECLARE	@MaximumMonths						INT								DECLARE	@MaximumAmount						DECIMAL(18,6)
	DECLARE	@AnnualInterest						DECIMAL(18,6)

	DECLARE	@InvestmentLoanseqID				INT								DECLARE	@InvestJournalNameID				INT

	DECLARE	@ErrorMessage						VARCHAR(MAX)

	SELECT	@Code			=	Code			,	@LoanDate		=	LoanDate		,	@LoanStatusID				=	InvestmentLoanstatusID		,
			@DescriptionEn	=	DescriptionEn	,	@DescriptionAr	=	DescriptionAr	,	@CurrencyID					=	CurrencyID				,
			@MainCurrencyID	=	MainCurrencyID	,	@LoanAmount		=	LoanAmount		,	@LoanAmountAfterInterest	=	LoanAmountAfterInterest	,
			@CustID			=	CustID			,	@LoanTypeID		=	LoanTypeID		,	@MonthlyInstallments		=	MonthlyInstallment
		FROM InvestmentLoans
	WHERE ID = @ID
	
	SELECT	@MaximumAmount	=	MaximumAmount , @MaximumMonths	= MaximumMonths ,	@AnnualInterest = AnualInterestPercentage
		FROM InvestmentLoanTypes 
	WHERE ID = @LoanTypeID

	--Validations 
	--Customer empty or not
	IF @LoanStatusID = 'Created'
	BEGIN
		
		SELECT	@InvestmentLoanseqID	= InvestmentLoanSeqID			 
			FROM InvestmentParameter
		WHERE ID = 1

		IF (@Code = '****') 
		BEGIN
			EXECUTE SysSequences_GenerateSequence	@InvestmentLoanseqID			, 
													@CompanyID						, @LoanDate				, 
													@Code OUTPUT					, @ErrorMessage OUTPUT	, 1 
			
			IF @InvestmentLoanseqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Credit Investment ID Sequence Is Not Defined In Investment Parameters'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل العملية غير معرف بمتغيرات الاستثمار'

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END
		
			UPDATE InvestmentLoans	
				SET Code = @Code 
			WHERE ID = @ID
		END

		IF ISNULL(@CustID ,0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Customer field is empty'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'املئ العميل'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
			--Amount empty or not
		IF ISNULL(@LoanAmount,0) <= 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Amount must be higher than 0'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'الكمية يجب ان تكون اكبر من صفر'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
		--Date Validation
		IF ISNull(@LoanDate , '') > GETDATE() OR ISNull(@LoanDate , '') = ''
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Date must not be higher than todays date'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'التاريخ يجب ان لا يكون اكبر من تاريخ اليوم'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
			--Loan Type is empty
		IF ISNULL(@LoanTypeId , 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Select Loan Type'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'اختار نوع للقرض'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
			--Amount > Maxamout on loan type
		IF @LoanAmount > @MaximumAmount
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Amount of loan is higher than the decided maximum loan amount of the loan type'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة القرض اكبر من اعلى قيمة محددة للقرض في نوع القرض'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
			--Month Installment > Maximum months 
		IF @MonthlyInstallments> @MaximumMonths
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Monthly installments are higher than the decided maximum Months of the loan type'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عدد اشهر القرض اكبر من اعلى عدد محددة للاشهر للقرض في نوع القرض'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
	END
		UPDATE InvestmentLoans
			SET LoanAmountAfterInterest = @LoanAmount + (@LoanAmount * @AnnualInterest)
		WHERE ID = @ID
END




-- SQL_STORED_PROCEDURE InvestmentLoans_FinalApprove


-- =============================================
-- Author:		<Author,,Nader>
-- Create date: <Create Date 29,3,2018>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentLoans_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@LoanID							INT							DECLARE	@LoanStatusID					VARCHAR(50) 
	DECLARE	@LoanDate						DATE						DECLARE	@LoanCode						VARCHAR(50)
	DECLARE @DescriptionEn					VARCHAR(250)				DECLARE @DescriptionAr					NVARCHAR(255)
	
	DECLARE @LoanTypeID						VARCHAR(50) 
	DECLARE	@LoanAmount						DECIMAL(18,6)				DECLARE @MonthlyInstallment				DECIMAL(18,6) 
	
	DECLARE @PaymentOrderID					INT							
	DECLARE	@LedgerAccountID				INT							DECLARE	@LedgerAccountCode				VARCHAR(50)
	DECLARE	@BeneficiaryName				VARCHAR(250)

	DECLARE @CustomerID						INT							DECLARE @CustomerCode					VARCHAR(255)
	DECLARE	@FullNameAr						NVARCHAR(255)				DECLARE	@FullNameEn						VARCHAR(255)				 
	DECLARE	@MaxMonths						INT							DECLARE	@MaxAmount						DECIMAL(18,6)
	
	DECLARE @MainCurrencyID					VARCHAR(4)					DECLARE @CurrencyID						VARCHAR(4)

	DECLARE @CreatedUser					VARCHAR(50)					DECLARE @CreatedDate					DATE			

	DECLARE	@ErrorMessage					VARCHAR(255) 


	SELECT	@LoanID				= ID					, @LoanStatusID			= InvestmentLoanstatusID	, 
			@LoanDate			= LoanDate				, @LoanCode				= Code						,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr		= DescriptionAr				,
			@CustomerID			= CustID				, @LoanTypeID			= LoanTypeID				, 
			@LoanAmount			= LoanAmount			, @MonthlyInstallment	= MonthlyInstallment		,
			@CurrencyID			= CurrencyID			, @MainCurrencyID		= MainCurrencyID 
		FROM InvestmentLoans
	WHERE ID = @ID

	SELECT	@CustomerCode		= Code				,
			@FullNameAr			= DescriptionAr		,
			@FullNameEn			= DescriptionEn		,
			@BeneficiaryName	= DescriptionEn
		FROM CustTable
	WHERE ID = @CustomerID

	SET @DescriptionAr	= ' امر دفع لطلب قرض '			+ Cast(@LoanID as varchar) + ' للمستثمر : '		+ 
								@FullNameAr + ' -- ' + ISNULL(@DescriptionAr , ' ')
	SET @DescriptionEn	= 'Payment order for Loan Request '	+ Cast(@LoanID as varchar) + ' To customer : '	+ 
								@FullNameEn + ' -- ' + ISNULL(@DescriptionEn , ' ')

	SET @MainCurrencyID = DBO.Currency_MainCurrency()
	SET @CreatedUser	= @UserID
	SET @CreatedDate	= GETDATE()

	EXECUTE CashPaymentOrders_CreateAutomatic	@PaymentOrderID	OUTPUT	, NULL						, 
												'Created'				, @CreatedDate				,
												@DescriptionEn			, @DescriptionAr			,
												'Customer'				, @CustomerID				,
												@CustomerCode			, @LedgerAccountID			, 0				,
												NULL					, NULL						, NULL			,
												@LoanAmount				, @LoanAmount				,
												@CurrencyID				, @MainCurrencyID			,
												0						, 1							, 
												@BeneficiaryName		, @LoanCode					, @LoanDate		,
												NULL					, NULL						,
												'InvestmentLoans'		, @ID						, 
												@UserID					, @CreatedDate				, NULL			, 
												0						, 0							, 0				,
												0						, 0							, 0				,
												0						, 0							, 0				,
												@CompanyID				, @UserID					, 
												@LanguageID				, @ErrorMessage		OUTPUT

	UPDATE InvestmentLoans
		SET InvestmentLoanstatusID	= 'Approved'		, 
			PaymentOrderID			= @PaymentOrderID	,
			PostedUser				= @UserID			,
			PostedDate				= GETDATE()
	WHERE ID = @ID
			
END




-- SQL_STORED_PROCEDURE InvestmentLoans_GenerateMonthlyPayments


-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,27-3-2018,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentLoans_GenerateMonthlyPayments]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @TotalAmount Decimal(18,6) , @LoanDate DATETIME , @AmountToBePaid Decimal (18,6) , 
	@MonthlyInstallment INT ,@LoanType VARCHAR(MAX) , @LoanTransDate DATETIME , 
	@LoanPaymentAmount Decimal (18,6) , @ErrorMessage VARCHAR(MAX) , @TransCount INT

	SELECT @TotalAmount = LoanAmountAfterInterest , @LoanDate = LoanDate , @MonthlyInstallment = MonthlyInstallment , 
	@LoanType = LoanTypeID
		FROM InvestmentLoans
		WHERE ID = @ID
	--Validations 
		IF ISNull(@LoanDate , '') > GETDATE()
			BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Date must not be higher than todays date'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'التاريخ يجب ان لا يكون اكبر من تاريخ اليوم'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
			END
		IF ISNULL(@TotalAmount , 0) <= 0
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Total Amount must be filled or bigger than 0'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'الكمية يجب تعبئتها او تكون اكبر من 0'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END
		IF ISNULL(@MonthlyInstallment , 0) <= 0
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Declare how many months you want the loan to payed in'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'حدد كم شهر تريد ان تقسط القرض'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END
		--Check if there are already transactions or not
		SELECT @TransCount = Count(ID) 
			FROM InvestmentLoanTrans 
			WHERE LoanID = @ID

		IF ISNULL(@TransCount , 0) != 0
			BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are Already transactions for this loan'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'هناك حركات موجودة لهذا القرض'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
			END
		--Generating
	SET @LoanPaymentAmount = @TotalAmount / @MonthlyInstallment
	SET @LoanTransDate = EOMONTH ( @LoanDate )
	SET @LoanTransDate =  DATEADD(DAY, 1, @LoanTransDate)
	DECLARE @Seq INT
	SET @Seq = 1
	WHILE @MonthlyInstallment > 0 
	BEGIN
		INSERT INTO InvestmentLoanTrans (CompanyID , DescriptionEn , Amount , LoanID ,LoanTransStatus ,TransDate , Seq)
			VALUES (@CompanyID , 'This is a loan payment for ' + CONVERT(varchar(max) , @LoanTransDate) , 
			@LoanPaymentAmount , @ID , 'Created' ,  @LoanTransDate , @Seq)
		SET @MonthlyInstallment = @MonthlyInstallment - 1
		SET @LoanTransDate =  DATEADD(month, 1, @LoanTransDate)
		SET @Seq = @Seq + 1
	END
END




-- SQL_STORED_PROCEDURE InvestmentLoans_Validate


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentLoans_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @CustID INT , @LoanAmount Decimal(18,6) , @LoanTypeID VARCHAR(50) , @LoanDate DATE ,
	@MonthlyInstallment INT , @ErrorMessage VARCHAR(MAX)

	SELECT @CustID = CustID , @LoanAmount = LoanAmountAfterInterest , @LoanTypeID = LoanTypeID , 
	@MonthlyInstallment = MonthlyInstallment , @LoanDate = LoanDate
		FROM InvestmentLoans
		WHERE ID = @ID
	
	--Validations 
		IF ISNULL(@CustID ,0) = 0
			BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Customer field is empty'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'املئ العميل'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
			END
			IF ISNULL(@LoanAmount,0) <= 0
				BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Amount must be higher than 0'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'الكمية يجب ان تكون اكبر من صفر'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
			END
			IF ISNull(@LoanDate , '') > GETDATE() OR ISNull(@LoanDate , '') = ''
			BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Date must not be higher than todays date'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'التاريخ يجب ان لا يكون اكبر من تاريخ اليوم'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
			END
		DECLARE @TransCount INT
		SELECT @TransCount = Count(ID) 
			FROM InvestmentLoanTrans 
			WHERE LoanID = @ID

		IF ISNULL(@TransCount , 0) = 0
			BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are no transactions for this loan'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد حركات لهذا القرض'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
			END
		 
			
				DECLARE @SumOfPayments DECIMAL(18,6);
				SELECT @SumOfPayments = SUM(Amount)
					FROM InvestmentLoanTrans
					WHERE LoanID = @ID
				IF  ISNULL(@SumOfPayments ,0) != @LoanAmount
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage = 'Total Amount of payments in loan transactions does not equal the loan amount'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'مجموع القيمة التي مطلوب دفعها لا يساوي القرض'

						RAISERROR( @ErrorMessage , 18 , 1 )
						RETURN
					END
			
END




-- SQL_STORED_PROCEDURE InvestmentProfitDistributions_Calculated

-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentProfitDistributions_Calculated]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	

	DECLARE @ProfitDistributionID					INT								DECLARE	@ProfitDistributionDate					DATE
	DECLARE	@ProfitDistributionStatusID				VARCHAR(50)						DECLARE	@ProfitDistributionTypeID				VARCHAR(50)
	DECLARE	@InvestmentID							INT								
	DECLARE	@DescriptionEn							VARCHAR(250)					DECLARE	@DescriptionAr							VARCHAR(250)
	
	DECLARE	@SalesAmount_H							DECIMAL(18,6)					DECLARE	@ProfitAmount_H							DECIMAL(18,6)
	DECLARE	@CommissionAmount_H						DECIMAL(18,6)					DECLARE	@CommissionPercentage_H					DECIMAL(18,6)
	
	DECLARE	@InvestmentAmount_H						DECIMAL(18,6)					DECLARE @InvestmentPercentage					DECIMAL(18,6)
	DECLARE	@CompanyAmount							DECIMAL(18,6)					DECLARE	@InvestorAmount							DECIMAL(18,6)

	DECLARE	@InvestorID								INT								DECLARE	@InvestmentAmount						DECIMAL(18,6)
	DECLARE	@InvestorDescriptionEn					VARCHAR(250)					DECLARE	@InvestorDescriptionAr					VARCHAR(250)

	DECLARE	@SalesAmount							DECIMAL(18,6)
	DECLARE	@SalesAccountTypeID						VARCHAR(50)						DECLARE	@SalesAccountCode						VARCHAR(50)
	DECLARE	@SalesAccountID							INT
	
	DECLARE	@ProfitAmount							DECIMAL(18,6)
	DECLARE	@ProfitAccountTypeID					VARCHAR(50)						DECLARE	@ProfitAccountCode						VARCHAR(50)
	DECLARE	@ProfitAccountID						INT

	DECLARE	@CommissionAmount						DECIMAL(18,6)					DECLARE	@CommissionPercentage					DECIMAL(18,6)
	DECLARE	@CommissionAccountTypeID				VARCHAR(50)						DECLARE	@CommissionAccountCode					VARCHAR(50)
	DECLARE	@CommissionAccountID					INT
	
	DECLARE	@ProfitDistributionTransID				INT
																				DECLARE @CurrencyID								VARCHAR(4)
	DECLARE	@InvestorAmount_SUM						DECIMAL(18,6)				DECLARE	@InvestmentPercentage_SUM				DECIMAL(18,6)
	DECLARE	@SalesAmount_SUM						DECIMAL(18,6)				DECLARE	@ProfitAmount_SUM						DECIMAL(18,6)

	DECLARE	@TransCount								INT							DECLARE @ErrorMessage							VARCHAR(250)

	SET @InvestmentAmount_H			= 0
	SET @CompanyAmount				= 0
	SET @ProfitAmount_SUM			= 0
	SET @SalesAmount_SUM			= 0
	SET @InvestmentPercentage_SUM	= 0

	SELECT	@ProfitDistributionID			= ID							, @ProfitDistributionStatusID	= ProfitDistributionStatusID		,
			@ProfitDistributionDate			= ProfitDistributionDate		, @ProfitDistributionTypeID		= ProfitDistributionTypeID			,
			@InvestmentID					= InvestmentID					,
			@SalesAmount_H					= ISNULL(SalesAmount		, 0), 
			@SalesAccountTypeID				= SalesAccountTypeID			, @SalesAccountCode				= SalesAccountCode					,
			@SalesAccountID					= SalesAccountID				,
			@ProfitAmount_H					= ISNULL(ProfitAmount		, 0),
			@ProfitAccountTypeID			= ProfitAccountTypeID			, @ProfitAccountCode			= ProfitAccountCode					,
			@ProfitAccountID				= ProfitAccountID				, 
			@CommissionAmount_H				= ISNULL(CommissionAmount	, 0), @CommissionPercentage_H		= ISNULL(CommissionPercentage	, 0),
			@CommissionAccountTypeID		= CommissionAccountTypeID		,
			@CommissionAccountCode			= CommissionAccountCode			, @CommissionAccountID			= CommissionAccountID				,
			@CurrencyID						= CurrencyID
		FROM InvestmentProfitDistributions
	WHERE ID = @ID

	SELECT	@InvestmentAmount_H	= ISNULL(InvestmentAmount	, 0)	,
			@CompanyAmount		= ISNULL(CompanyAmount		, 0)	,
			@InvestorAmount		= ISNULL(InvestorAmount		, 0)
		FROM InvestmentTable
	WHERE ID = @InvestmentID
	
	IF @InvestmentAmount_H = 0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'errror 1'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'errror 1'
	
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	IF @CompanyAmount + @InvestorAmount <> @InvestmentAmount_H
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Investment amount does not equal the sumation of company amount and investor amount'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'قيمة حصة استثمار الشركة و المستثمرين لا تساوي قيمة الاستثمار'
	
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	SELECT @InvestorAmount_SUM	= SUM(InvestmentAmount)		
		FROM InvestmentContracts
	WHERE InvestmentID					= @InvestmentID 
		AND InvestmentContractStatusID	= 'Active'
		AND InvestmentAmount			> 0

	IF @InvestorAmount_SUM	<> @InvestorAmount
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Total Investors amount does not equal to the investment amount'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'مجموع قيم استثمار المستثمرين لا تساوي قيمة الاستثمار'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END
	
	DELETE InvestmentProfitDistributionTrans
		WHERE ProfitDistributionID = @ProfitDistributionID

	--IF @SalesAmount_H < 0
	--IF @CommissionAmount_H >0 AND @CommissionPercentage_H > 0
	--IF @CommissionAmount_H < OR @CommissionPercentage_H < 0
	-- COMMI
	BEGIN
		
		IF @CommissionAmount_H > 0
			SET @CommissionPercentage_H = 0

		IF @SalesAmount_H > 0 AND @ProfitAmount_H > 0 AND @CommissionPercentage_H > 0
		BEGIN
			SET @CommissionAmount_H = 0
		END
		ELSE IF @SalesAmount_H > 0 AND @CommissionPercentage_H > 0
		BEGIN
			SET @CommissionAmount_H = 0
		END
		ELSE IF @SalesAmount_H = 0 AND  @ProfitAmount_H <= 0
		BEGIN
			SET @CommissionPercentage_H = 0
			SET @CommissionAmount_H		= 0
		END
		
	END

	--Company Percentage/ Sales/ Profit Amount (حصة الشركة)
	IF @CompanyAmount > 0
	BEGIN

		SET	@DescriptionEn			= 'profit distribution for company share transaction for investment - '	
										+ CAST(@InvestmentID AS VARCHAR)	
										+ ' : In date : '	
										+ CONVERT(VARCHAR(30) , @ProfitDistributionDate)	+ 'for company ' 
											
		SET	@DescriptionAr			= 'حركة توزيع ارباح من حصة الشركة للاستثمار - '	
										+ CAST(@InvestmentID AS VARCHAR) 
										+ ' : في تاريخ : ' 
										+ CONVERT(VARCHAR(30) , @ProfitDistributionDate)	+	'للشركة  ' 
		
		SET	@InvestmentPercentage			= @CompanyAmount / @InvestmentAmount_H * 100.00

		IF ABS(@InvestmentPercentage)		< 0.0000001 SET @InvestmentPercentage = 0
		SET	@InvestmentPercentage			= CAST(@InvestmentPercentage AS NUMERIC(18,6))

		SET	@SalesAmount					= @SalesAmount_H * @InvestmentPercentage / 100.00

		--IF ABS(@SalesAmount)				< 0.001 SET @SalesAmount = 0
		--SET	@SalesAmount					= CAST(@SalesAmount AS NUMERIC(18,2))
		SET @SalesAmount					= DBO.Currency_GetRoundedValue(@SalesAmount, @CurrencyID, -1)


		SET	@ProfitAmount					= @ProfitAmount_H * @InvestmentPercentage / 100.00

		--IF ABS(@ProfitAmount)				< 0.001 SET @ProfitAmount = 0
		--SET	@ProfitAmount					= CAST(@ProfitAmount AS NUMERIC(18,2))
		SET @ProfitAmount					= DBO.Currency_GetRoundedValue(@ProfitAmount, @CurrencyID, -1)


		SET @CommissionAmount				= 0
		SET @CommissionPercentage			= 0

		SET @InvestmentPercentage_SUM		= @InvestmentPercentage_SUM	+ @InvestmentPercentage
		SET @SalesAmount_SUM				= @SalesAmount_SUM			+ @SalesAmount
		SET @ProfitAmount_SUM				= @ProfitAmount_SUM			+ @ProfitAmount

		IF ABS(@InvestmentPercentage_SUM)	< 0.0000001 SET @InvestmentPercentage_SUM = 0
		SET	@InvestmentPercentage_SUM		= CAST(@InvestmentPercentage_SUM AS NUMERIC(18,6))

		--IF ABS(@SalesAmount_SUM)			< 0.001 SET @SalesAmount_SUM = 0
		--SET	@SalesAmount_SUM				= CAST(@SalesAmount_SUM AS NUMERIC(18,2))
		SET @SalesAmount_SUM				= DBO.Currency_GetRoundedValue(@SalesAmount_SUM, @CurrencyID, -1)

		--IF ABS(@ProfitAmount_SUM)			< 0.001 SET @ProfitAmount_SUM = 0
		--SET	@ProfitAmount_SUM				= CAST(@ProfitAmount_SUM AS NUMERIC(18,2))
		SET @ProfitAmount_SUM				= DBO.Currency_GetRoundedValue(@ProfitAmount_SUM, @CurrencyID, -1)

		INSERT INTO InvestmentProfitDistributionTrans
			(	CompanyID			, ProfitDistributionID	, InvestmentID				, InvestorID			,
				DescriptionEn		, DescriptionAr			, InvestmentAmount			, InvestmentPercentage	, 
				SalesAmount			, SalesAccountTypeID	, SalesAccountCode			, SalesAccountID		,
				ProfitAmount		, ProfitAccountTypeID	, ProfitAccountCode			, ProfitAccountID		,
				CommissionAmount	, CommissionPercentage	, CommissionAccountTypeID	, CommissionAccountCode	, CommissionAccountID)
		VALUES
			(	@CompanyID			, @ProfitDistributionID	, @InvestmentID				, NULL					,
				@DescriptionEn		, @DescriptionAr		, @CompanyAmount			, @InvestmentPercentage	, 
				@SalesAmount		, @SalesAccountTypeID	, @SalesAccountCode			, @SalesAccountID		,
				@ProfitAmount		, @ProfitAccountTypeID	, @ProfitAccountCode		, @ProfitAccountID		,
				0					, 0						, NULL						, NULL					, NULL				)
	END
	--Company Percentage/ Sales/ Profit Amount

	/*
		If The Investor In The Header (Singular profit distribution) is not filled 
		then get all the investors that have a contract that is active for the chosne investment 
		other wise just get the investor
	*/
	
	DECLARE	InvestInvestmentContract CURSOR FOR
		SELECT InvestorID , InvestmentAmount
			FROM InvestmentContracts
		WHERE InvestmentID					= @InvestmentID 
		  AND InvestmentContractStatusID	= 'Active'
		  AND InvestmentAmount				> 0
	OPEN InvestInvestmentContract

	FETCH NEXT FROM InvestInvestmentContract INTO	@InvestorID , @InvestmentAmount

	WHILE @@FETCH_STATUS = 0
	BEGIN
				
		SELECT	@InvestorDescriptionAr	= DescriptionAr	, 
				@InvestorDescriptionEn	= DescriptionEn
			FROM CustTable
		WHERE ID = @InvestorID

		SET	@DescriptionAr	= 'حركة توزيع ارباح للاستثمار - '	
									+ CAST(@InvestmentID AS VARCHAR) 
									+ ' - في تاريخ - ' + CAST(@ProfitDistributionDate AS VARCHAR)	
									+	'للمستثمر  ' + @InvestorDescriptionAr

		SET	@DescriptionEn	= 'profit distribution transaction for investment - '	
									+ CAST(@InvestmentID AS VARCHAR)	
									+ ' - In date - ' + CAST(@ProfitDistributionDate AS VARCHAR) 
									+ 'for investor ' + @InvestorDescriptionEn
		
		SET	@InvestmentPercentage			= @InvestmentAmount / @InvestmentAmount_H * 100.00

		IF ABS(@InvestmentPercentage	)	< 0.0000001 SET @InvestmentPercentage = 0
		SET	@InvestmentPercentage			= CAST (@InvestmentPercentage AS NUMERIC(18,6))

		SET	@SalesAmount					= @SalesAmount_H * @InvestmentPercentage / 100.00

		--IF ABS(@SalesAmount)				< 0.001 SET @SalesAmount = 0
		--SET	@SalesAmount					= CAST (@SalesAmount AS NUMERIC(18,2))
		SET @SalesAmount					= DBO.Currency_GetRoundedValue(@SalesAmount, @CurrencyID, -1)

		SET	@ProfitAmount					= @ProfitAmount_H * @InvestmentPercentage / 100.00

		--IF ABS(@ProfitAmount)				< 0.001 SET @ProfitAmount = 0
		--SET	@ProfitAmount					= CAST (@ProfitAmount AS NUMERIC(18,2))
		SET @ProfitAmount					= DBO.Currency_GetRoundedValue(@ProfitAmount, @CurrencyID, -1)
				
		SET @InvestmentPercentage_SUM		= @InvestmentPercentage_SUM	+ @InvestmentPercentage
		SET @SalesAmount_SUM				= @SalesAmount_SUM			+ @SalesAmount
		SET @ProfitAmount_SUM				= @ProfitAmount_SUM			+ @ProfitAmount

		IF ABS(@InvestmentPercentage_SUM)	< 0.0000001 SET @InvestmentPercentage_SUM = 0
		SET	@InvestmentPercentage_SUM		= CAST (@InvestmentPercentage_SUM AS NUMERIC(18,6))

		--IF ABS(@SalesAmount_SUM)			< 0.001 SET @SalesAmount_SUM = 0
		--SET	@SalesAmount_SUM				= CAST (@SalesAmount_SUM AS NUMERIC(18,2))
		SET @SalesAmount_SUM				= DBO.Currency_GetRoundedValue(@SalesAmount_SUM, @CurrencyID, -1)

		--IF ABS(@ProfitAmount_SUM)			< 0.001 SET @ProfitAmount_SUM = 0
		--SET	@ProfitAmount_SUM				= CAST (@ProfitAmount_SUM AS NUMERIC(18,2))
		SET @ProfitAmount_SUM				= DBO.Currency_GetRoundedValue(@ProfitAmount_SUM, @CurrencyID, -1)

		-- Commission
		SET @CommissionAmount = @SalesAmount
			
		IF @ProfitAmount > 0
			SET @CommissionAmount = @CommissionAmount + @ProfitAmount
		
		IF @CommissionAmount <= 0
		BEGIN

			SET @CommissionAmount		= 0
			SET @CommissionPercentage	= 0
		END
		ELSE IF @CommissionAmount > 0
		BEGIN
			IF @CommissionAmount_H > 0
			BEGIN
				SET @CommissionAmount		= @CommissionAmount_H
				SET @CommissionPercentage	= 0
			END
			ELSE IF @CommissionPercentage_H > 0
			BEGIN
				SET @CommissionPercentage	= @CommissionPercentage_H

				SET @CommissionAmount		= @CommissionAmount * @CommissionPercentage_H / 100.00

				--IF ABS(@CommissionAmount)	< 0.001 SET @CommissionAmount = 0
				--SET	@CommissionAmount		= CAST (@CommissionAmount AS NUMERIC(18,2))
				SET @CommissionAmount		= DBO.Currency_GetRoundedValue(@CommissionAmount, @CurrencyID, -1)

			END
		END

		INSERT INTO InvestmentProfitDistributionTrans
			(	CompanyID			, ProfitDistributionID	, InvestmentID				, InvestorID			,
				DescriptionEn		, DescriptionAr			, InvestmentAmount			, InvestmentPercentage	, 
				SalesAmount			, SalesAccountTypeID	, SalesAccountCode			, SalesAccountID		,
				ProfitAmount		, ProfitAccountTypeID	, ProfitAccountCode			, ProfitAccountID		,
				CommissionAmount	, CommissionPercentage	, CommissionAccountTypeID	, CommissionAccountCode	, CommissionAccountID)
		VALUES
			(	@CompanyID			, @ProfitDistributionID	, @InvestmentID				, @InvestorID			,
				@DescriptionEn		, @DescriptionAr		, @InvestmentAmount			, @InvestmentPercentage	, 
				@SalesAmount		, @SalesAccountTypeID	, @SalesAccountCode			, @SalesAccountID		,
				@ProfitAmount		, @ProfitAccountTypeID	, @ProfitAccountCode		, @ProfitAccountID		,
				@CommissionAmount	, @CommissionPercentage	, @CommissionAccountTypeID	, @CommissionAccountCode, @CommissionAccountID)

		FETCH NEXT FROM InvestInvestmentContract INTO	@InvestorID , @InvestmentAmount

	END

	CLOSE InvestInvestmentContract
	DEALLOCATE InvestInvestmentContract

	SELECT @ProfitDistributionTransID = ID
		FROM InvestmentProfitDistributionTrans
	WHERE ProfitDistributionID	= @ProfitDistributionID
	  AND InvestorID			IS NULL

	IF @ProfitDistributionTransID IS NULL
	BEGIN
			
		SELECT TOP 1 @ProfitDistributionTransID = ID
			FROM InvestmentProfitDistributionTrans
		WHERE ProfitDistributionID	= @ProfitDistributionID
		  AND InvestorID			IS NOT NULL
		  AND InvestmentPercentage	= (	SELECT MAX(InvestmentPercentage)
											FROM InvestmentProfitDistributionTrans
										WHERE ProfitDistributionID	= @ProfitDistributionID
										  AND InvestorID			IS NOT NULL)

	END

	IF @InvestmentPercentage_SUM <> 100
	BEGIN
		
		--IF (@InvestmentPercentage_SUM - 100) < 0.00001 OR (@InvestmentPercentage_SUM - 100) < -0.00001
		--BEGIN

		--END
		
		SET @InvestmentPercentage	= 100.0 - @InvestmentPercentage_SUM

		UPDATE InvestmentProfitDistributionTrans
			SET InvestmentPercentage	= InvestmentPercentage + @InvestmentPercentage
		WHERE ID = @ProfitDistributionTransID

	END

	IF @ProfitAmount_SUM <> @ProfitAmount_H
	BEGIN	

		SET @ProfitAmount = @ProfitAmount_H - @ProfitAmount_SUM

		UPDATE InvestmentProfitDistributionTrans
			SET ProfitAmount = ProfitAmount + @ProfitAmount
		WHERE ID = @ProfitDistributionTransID

	END

	IF @SalesAmount_SUM <> @SalesAmount_H
	BEGIN	
		
		SET @SalesAmount = @SalesAmount_H - @SalesAmount_SUM

		UPDATE InvestmentProfitDistributionTrans
			SET SalesAmount	= SalesAmount + @SalesAmount
		WHERE ID = @ProfitDistributionTransID

	END

	UPDATE InvestmentProfitDistributions
		SET ProfitDistributionStatusID	= 'Calculated'				,
			CommissionAmount			= @CommissionAmount_H		,
			CommissionPercentage		= @CommissionPercentage_H
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE InvestmentProfitDistributions_Calculated_old



-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentProfitDistributions_Calculated_old]
	@ProfitDistributionID		INT				, @InvestmentID				INT				,	
	@ReferenceCompanyID			VARCHAR(50)		, @ProfitAmount				DECIMAL(18,6)	,	
	@ProfitPercentage			DECIMAL(18,6)	, @ReservePercentage		DECIMAL(18,6)	,
	@ConsiderSalesInTheProfit	BIT				, @HeaderInvestorID			INT				,
	@SalesAmount				DECIMAL(18,6)	, @HeaderDate				DATE			,
	@CommissionAmount			DECIMAL(18,6)	, @CommissionPercentage		DECIMAL(18,6)	,
	@CompanyID					INT				, @UserID					INT				,
	@LanguageID					INT
AS
BEGIN
	DECLARE	@Amount_TRANS					DECIMAL(18,6)					DECLARE	@TransDate						DATE						
	DECLARE	@InvestorID						INT								DECLARE	@LastDateOfTheYear				DATE
	DECLARE @ProfitMonths					DECIMAL(18,6)					DECLARE	@InvestorEntrollmentDate		DATE
	DECLARE	@ProfitPerInvestor				DECIMAL(18,6)					DECLARE	@ProfitDistTransID				INT
	DECLARE	@DeductionMonths				INT								DECLARE @DeductionPercentage			DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)					DECLARE @TransDescriptionEn				VARCHAR(255)
	DECLARE @SalesDate						DATE							DECLARE	@InvestAmount					DECIMAL(18,6)
	DECLARE	@InvestmentAmount_SUM			DECIMAL(18,6)					DECLARE	@InvestorProfitAmount			DECIMAL(18,6)
	DECLARE	@InvestorSalesProfit			DECIMAL(18,6)					DECLARE	@ProfitDistDescEn				VARCHAR(255)
	DECLARE	@ProfitDistDescAr				VARCHAR(255)					DECLARE	@TransDescriptionAr				VARCHAR(255)
	DECLARE	@InvestmentAmount				DECIMAL(18,6)					DECLARE	@ReferenceTableRecordID			INT
	DECLARE	@CompanyAmount					DECIMAL(18,6)

	DECLARE	@InvestorAmount					DECIMAL(18,6)					DECLARE	@InvestorAmount_SUM				DECIMAL(18,6)

	DECLARE	@InvestorNameEn					VARCHAR(255)					DECLARE	@InvestorNameAr					VARCHAR(255)

	DECLARE @InvestmentPercentage			DECIMAL(18,6)					DECLARE	@InvestmentSalesAmount			DECIMAL(18,6)
	DECLARE	@TotalProfit					DECIMAL(18,6)

	DECLARE	@InvestmentPercentage_SUM		DECIMAL(18,6)					DECLARE	@ProfitAmount_SUM				DECIMAL(18,6)
	DECLARE	@SalesAmount_SUM				DECIMAL(18,6)

	DECLARE	@CustInstallmentTypeID			INT								DECLARE	@ExcludeFromRevenu				BIT
	DECLARE	@IncludeFirstPaymentInRevenu	BIT
	
	DECLARE	@ProfitDifference				DECIMAL(18,6)					DECLARE	@SalesDifference				DECIMAL(18,6)

	DECLARE @ErrorMessage					VARCHAR(255)					DECLARE	@Count							INT

	SET @LastDateOfTheYear =	DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1)

	--IF	@ReferenceCompanyID	=	1
	--BEGIN
	--	IF ISNULL(@HeaderInvestorID , 0) = 0
	--	BEGIN
	--		IF @ConsiderSalesInTheProfit = 0
	--		BEGIN
	--			DECLARE	InvestmentContracts	CURSOR FOR
	--				SELECT InvestorID	,	InvestmentContractDate	,	InvestmentAmount
	--					FROM InvestmentContracts
	--				WHERE InvestmentID = @InvestmentID
	--			OPEN InvestmentContracts
	--			FETCH NEXT FROM InvestmentContracts INTO
	--											@InvestorID	,	@InvestorEntrollmentDate	,	@InvestmentAmount
	--			WHILE @@FETCH_STATUS = 0
	--			BEGIN
					
	--				SET @Count = 0

	--				SELECT @Count	=	COUNT(InvestmentJournalTrans.ID) 
	--					FROM InvestmentJournalTrans 
	--					INNER JOIN InvestmentInvestorTransTypes 
	--					ON	InvestmentJournalTrans.InvestmentTransTypeID = InvestmentInvestorTransTypes.ID
	--				WHERE InvestmentInvestorTransTypes.DebitTransaction	= 1 
	--				  AND InvestorID	= @InvestorID
	--				  AND InvestmentID	=	@InvestmentID

	--				IF @Count > 0
	--				BEGIN
	--					GOTO Fetch_Next
	--				END

	--				DECLARE InvestmentJournalTransactions CURSOR FOR
	--					SELECT	Credit	
	--						FROM InvestmentJournalTrans 
	--					WHERE InvestmentID					= @InvestmentID
	--					  AND InvestorID					= @InvestorID
	--					  AND Credit						> 0	
	--					  AND ISNULL(ReferenceTableRecordID, 0)	= 0							

	--				OPEN InvestmentJournalTransactions
					
	--				FETCH NEXT FROM InvestmentJournalTransactions	INTO	
	--							@Amount_TRANS	
	--				WHILE @@FETCH_STATUS = 0
	--				BEGIN
						
	--					SET @InvestmentPercentage	= ((@ProfitPercentage/100.0) * (@ProfitMonths/12.0))
	--					SET @DeductionMonths		= DATEDIFF(MONTH, @InvestorEntrollmentDate, @TransDate)
	--					SET @ProfitMonths			= DATEDIFF(MONTH, @TransDate, @LastDateOfTheYear)
	--					SET @ProfitPerInvestor		= @Amount_TRANS * ((@ProfitPercentage/100.0) * (@ProfitMonths/12.0))

	--					SELECT	@InvestorNameAr	= DescriptionAr	, 
	--							@InvestorNameEn	= DescriptionEn
	--						FROM CustTable
	--					WHERE ID = @InvestorID

	--					IF @ProfitMonths <= 6.00
	--					BEGIN
	--						SET @DeductionPercentage = 20.0/100.0
	--					END
	--					ELSE IF @ProfitMonths > 6.00 and @ProfitMonths < 9.00
	--					BEGIN
	--						SET @DeductionPercentage = 10.0/100.0
	--					END
	--					ELSE
	--					BEGIN
	--						SET @DeductionPercentage = 100.0/100.0
	--					END
					
	--					SET @ProfitPerInvestor	= @ProfitPerInvestor * (@DeductionPercentage)
					
	--					SET @TransDescriptionEn	= 'This is a Transaction for -' + @InvestorNameEn + ' Payments'
	--					SET	@TransDescriptionAr	= 'هذه حركة لدفعات - '	+	@InvestorNameAr


	--					INSERT INTO InvestmentProfitDistributionTrans
	--					(
	--						InvestmentID					, InvestorID				, 
	--						DescriptionEn					, DescriptionAr				, InvestmentAmount				,	
	--						InvestmentPercentage			, SalesAmount				, 	
	--						ProfitAmount					, CompanyID					, ProfitDistributionID
	--					)
	--					VALUES
	--					(
	--						@InvestmentID					, @InvestorID				, 
	--						@TransDescriptionEn				, @TransDescriptionAr		, @InvestmentAmount				,
	--						@InvestmentPercentage			, 0							, 
	--						@ProfitPerInvestor				, @CompanyID				, @ProfitDistributionID
	--					)

					
	--					FETCH NEXT FROM InvestmentJournalTransactions	INTO	
	--							@Amount_TRANS		
	--				END
	--				CLOSE InvestmentJournalTransactions
	--				DEALLOCATE InvestmentJournalTransactions
					
	--				Fetch_Next:
	--				FETCH NEXT FROM InvestmentContracts INTO
	--												@InvestorID	,	@InvestorEntrollmentDate	,	@InvestmentAmount
	--			END
	--			CLOSE InvestmentContracts
	--			DEALLOCATE InvestmentContracts
					
	--		END
	--		ELSE
	--		BEGIN

	--			DECLARE	InvestmentContracts	CURSOR FOR
	--				SELECT InvestorID	, InvestmentContractDate	, InvestmentAmount
	--					FROM InvestmentContracts
	--				WHERE InvestmentID = @InvestmentID
	--			OPEN InvestmentContracts
	--			FETCH NEXT FROM InvestmentContracts INTO
	--												@InvestorID	,	@InvestorEntrollmentDate	,	@InvestmentAmount
	--			WHILE @@FETCH_STATUS = 0
	--			BEGIN
					
	--				SELECT	@InvestorNameAr	= DescriptionAr	, 
	--						@InvestorNameEn	= DescriptionEn
	--					FROM CustTable
	--				WHERE ID = @InvestorID

	--				SET @Count = 0

	--				SELECT @Count	= COUNT(JT.ID) 
	--					FROM InvestmentJournalTrans JT
	--					INNER JOIN InvestmentInvestorTransTypes ITT
	--					ON	JT.InvestmentTransTypeID	=	ITT.ID
	--				WHERE ITT.DebitTransaction	= 1 
	--				  AND InvestorID									= @InvestorID
	--				  AND InvestmentID									= @InvestmentID

	--				IF @Count > 0
	--				BEGIN
	--					GOTO Fetch_Next2
	--				END
	--				------------------------------------------------------------------------------------------------------------------
	--				DECLARE SalesInvoices CURSOR FOR
						
	--				SELECT AccountJournalTrans.Credit	, AccountJournalTrans.TransDate	, CustReceiptTransDetails.ReferenceRecordID
	--						FROM AccountJournalTrans
	--						INNER JOIN CustReceiptTrans 
	--						ON AccountJournalTrans.ReferenceTableRecordID	= CustReceiptTrans.ID
	--						LEFT JOIN CustReceiptTransDetails 
	--						ON CustReceiptTrans.ID							= CustReceiptTransDetails.CustReceiptTransID
	--					WHERE 
	--					  AccountJournalTrans. AccountTypeID			= 'Customer'
	--					  AND AccountJournalTrans.ReferenceTableName	= 'CustReceiptTrans'
	--					  AND AccountJournalTrans.AccountID				= @InvestorID
	--					  AND ISNULL(AccountJournalTrans.Reversed , 0 )	= 0
	--					  AND CustReceiptTransDetails.ReferenceTypeID	= 'SI'
	--					  AND CustReceiptTransDetails.Checked			=	1
	--				ORDER BY AccountJournalTrans.TransDate

	--				OPEN SalesInvoices
	--				FETCH NEXT FROM SalesInvoices INTO @NetTotalAfterTax , @SalesDate	, @ReferenceTableRecordID

	--				WHILE @@FETCH_STATUS = 0
	--				BEGIN
						
	--					SELECT	@CustInstallmentTypeID				= SalesInvoices.CustInstallmentTypeID					, 
	--							@ExcludeFromRevenu				= CustInstallmentTypes.ExcludeFromRevenu			,
	--							@IncludeFirstPaymentInRevenu	= CustInstallmentTypes.IncludeFirstPaymentInRevenu
	--						FROM SalesInvoices
	--						INNER JOIN CustInstallmentTypes
	--						ON SalesInvoices.CustInstallmentTypeID	= CustInstallmentTypes.ID
	--					WHERE SalesInvoices.ID = @ReferenceTableRecordID
						
	--					IF ISNULL(@ExcludeFromRevenu, 0) > 0
	--					BEGIN
	--						GOTO Fetch_Next2
	--					END

	--					SET @DeductionMonths		= DATEDIFF(MONTH, @InvestorEntrollmentDate, @TransDate)
	--					SET @ProfitMonths			= DATEDIFF(MONTH, @SalesDate, @LastDateOfTheYear)
	--					SET @ProfitPerInvestor		= @NetTotalAfterTax * ((@ProfitPercentage/100.0) * (@ProfitMonths/12.0))
	--					SET	@InvestmentPercentage	= (@ProfitPercentage/100.0) * (@ProfitMonths/12.0)

	--					IF @ProfitMonths <= 6
	--					BEGIN
	--						SET @DeductionPercentage = 20.0/100.0
	--					END
	--					ELSE IF @ProfitMonths > 6.0 and @ProfitMonths < 9.0
	--					BEGIN
	--						SET @DeductionPercentage = 10.0/100.0
	--					END
	--					ELSE
	--					BEGIN
	--						SET @DeductionPercentage = 100.0/100.0
	--					END
				
	--					SET @ProfitPerInvestor	= @ProfitPerInvestor * (@DeductionPercentage)
						
	--					SET @TransDescriptionEn	= 'This is Transaction for -' + @InvestorNameEn + ' Sales Profit'
	--					SET	@TransDescriptionAr	= 'هذه حركة من اجل ارباح مبيعات ل  - ' +	@InvestorNameAr		

	--					INSERT INTO InvestmentProfitDistributionTrans
	--					(
	--						InvestmentID					, InvestorID				,
	--						DescriptionEn					, DescriptionAr				, InvestmentAmount			,	
	--						InvestmentPercentage			, SalesAmount				, 	
	--						ProfitAmount					, CompanyID					, ProfitDistributionID
	--					)
	--					VALUES
	--					(
	--						@InvestmentID					, @InvestorID				, 
	--						@TransDescriptionEn				, @TransDescriptionAr		, @InvestmentAmount			,
	--						@InvestmentPercentage			, 0							, 	
	--						@ProfitPerInvestor				, @CompanyID				, @ProfitDistributionID
	--					)

	--					FETCH NEXT FROM SalesInvoices INTO @NetTotalAfterTax , @SalesDate	, @ReferenceTableRecordID
	--				END
	--				CLOSE SalesInvoices
	--				DEALLOCATE	SalesInvoices
	--				---------------------------------------------------------------------------------------------------------------
	--				DECLARE InvestmentJournalTransactions CURSOR FOR
	--					SELECT	Credit	
	--						FROM InvestmentJournalTrans 
	--				WHERE InvestmentID					= @InvestmentID		
	--				  AND InvestorID							= @InvestorID	
	--				  AND Credit							> 0					
	--				  AND ISNULL(ReferenceTableRecordID, 0)	= 0								

	--				OPEN InvestmentJournalTransactions
	--				FETCH NEXT FROM InvestmentJournalTransactions INTO	
	--							@Amount_TRANS	

	--				WHILE @@FETCH_STATUS = 0
	--				BEGIN
	--					SET @DeductionMonths	= DATEDIFF(MONTH, @InvestorEntrollmentDate, @TransDate)
	--					SET @ProfitMonths		= DATEDIFF(MONTH, @TransDate, @LastDateOfTheYear)
	--					SET @ProfitPerInvestor	= @Amount_TRANS * ((@ProfitPercentage/100) * (@ProfitMonths/12))
	--					SET @InvestmentPercentage	= (@ProfitPercentage/100) * (@ProfitMonths/12)

	--					IF @ProfitMonths <= 6.0
	--					BEGIN
	--						SET @DeductionPercentage = 20.0/100.0
	--					END
	--					ELSE IF @ProfitMonths > 6 and @ProfitMonths < 9
	--					BEGIN
	--						SET @DeductionPercentage = 10.0/100.0
	--					END
	--					ELSE
	--					BEGIN
	--						SET @DeductionPercentage = 100.0/100.0
	--					END
						
				
	--					SET @ProfitPerInvestor	= @ProfitPerInvestor * (@DeductionPercentage)
						
	--					SET @TransDescriptionEn	= 'This is Transaction for -' + @InvestorNameEn + ' Payments'
	--					SET	@TransDescriptionAr	= 'هذه حركة لدفعات - '	+	@InvestorNameAr

	--					INSERT INTO InvestmentProfitDistributionTrans
	--					(
	--						InvestmentID					,	InvestorID				,	
	--						DescriptionEn					,	DescriptionAr			,	InvestmentAmount			,	
	--						InvestmentPercentage			,	SalesAmount				,	
	--						ProfitAmount					,	CompanyID				,	ProfitDistributionID
	--					)
	--					VALUES
	--					(
	--						@InvestmentID					,	@InvestorID				,	
	--						@TransDescriptionEn				,	@TransDescriptionAr		,	@InvestmentAmount			,
	--						@InvestmentPercentage			,	0						,		
	--						@ProfitPerInvestor				,	@CompanyID				,	@ProfitDistributionID
	--					)

											
	--					FETCH NEXT FROM InvestmentJournalTransactions	INTO	
	--							@Amount_TRANS	
	--				END		
	--				CLOSE InvestmentJournalTransactions
	--				DEALLOCATE InvestmentJournalTransactions

	--				Fetch_Next2:
	--				FETCH NEXT FROM InvestmentContracts INTO
	--												@InvestorID	,	@InvestorEntrollmentDate	,	@InvestmentAmount
	--			END
	--			CLOSE InvestmentContracts
	--			DEALLOCATE InvestmentContracts
	--		END
	--	END
	--	ELSE
	--	IF @ConsiderSalesInTheProfit = 0
	--	BEGIN
			
	--		SELECT @InvestorNameAr	= DescriptionAr	, @InvestorNameEn	= DescriptionEn
	--			FROM CustTable
	--		WHERE ID = @HeaderInvestorID

	--		SELECT @InvestmentAmount	= InvestmentAmount
	--			FROM InvestmentContracts
	--		WHERE InvestmentID	=	@InvestmentID	AND	InvestorID	=	@HeaderInvestorID

	--		DECLARE InvestmentJournalTrans CURSOR FOR
	--			SELECT	Credit 
	--				FROM InvestmentJournalTrans
	--			WHERE InvestmentID					= @InvestmentID		
	--			  AND Credit							> 0					
	--			  AND InvestorID							= @HeaderInvestorID	
	--			  AND ISNULL(ReferenceTableRecordID, 0)		= 0		
			
	--		OPEN InvestmentJournalTrans
	--		FETCH NEXT FROM InvestmentJournalTransactions	INTO	
	--					@Amount_TRANS	
			
	--		WHILE @@FETCH_STATUS = 0
	--		BEGIN
				
	--			SET @Count = 0

	--			SELECT @Count	= COUNT(InvestmentJournalTrans.ID) 
	--				FROM InvestmentJournalTrans 
	--				INNER JOIN InvestmentInvestorTransTypes 
	--				ON	InvestmentJournalTrans.InvestmentTransTypeID	= InvestmentInvestorTransTypes.ID
	--			WHERE InvestmentInvestorTransTypes.DebitTransaction	= 1 
	--					AND InvestorID									= @InvestorID
	--					AND	InvestmentID							=	@InvestmentID

	--			IF @Count > 0
	--			BEGIN
	--				GOTO Fetch_Next3
	--			END
				
	--			SET @DeductionMonths	= DATEDIFF(MONTH, @InvestorEntrollmentDate, @TransDate)
	--			SET @ProfitMonths		= DATEDIFF(MONTH, @TransDate, @LastDateOfTheYear)
	--			SET @ProfitPerInvestor	= @Amount_TRANS * ((@ProfitPercentage/100.0) * (@ProfitMonths/12.0))
	--			SET	@InvestmentPercentage	= (@ProfitPercentage/100.0) * (@ProfitMonths/12.0)

	--			IF @ProfitMonths <= 6
	--			BEGIN
	--				SET @DeductionPercentage = 20.0/100.0
	--			END
	--			ELSE IF @ProfitMonths > 6 and @ProfitMonths < 9
	--			BEGIN
	--				SET @DeductionPercentage = 10.0/100.0
	--			END
	--			ELSE
	--			BEGIN
	--				SET @DeductionPercentage = 100.0/100.0
	--			END
				
	--			SET @TransDescriptionEn	= 'This is Transaction for -' + @InvestorNameEn + ' Payments'
	--			SET	@TransDescriptionAr	= 'هذه حركة لدفعات - '	+	@InvestorNameAr
					
	--			SET @ProfitPerInvestor	= @ProfitPerInvestor * (@DeductionPercentage)

	--			INSERT INTO InvestmentProfitDistributionTrans
	--			(
	--				InvestmentID					, InvestorID				,
	--				DescriptionEn					, DescriptionAr				, InvestmentAmount			,	
	--				InvestmentPercentage			, SalesAmount				, 	
	--				ProfitAmount					, CompanyID					, ProfitDistributionID
	--			)
	--			VALUES
	--			(
	--				@InvestmentID					, @InvestorID				, 
	--				@TransDescriptionEn				, @TransDescriptionAr		, @InvestmentAmount			,
	--				@InvestmentPercentage			, 0							, 
	--				@ProfitPerInvestor				, @CompanyID				, @ProfitDistributionID
	--			)

	--			Fetch_Next3:
	--			FETCH NEXT FROM InvestmentJournalTrans INTO @Amount_TRANS	,	@TransDate
			
	--			CLOSE InvestmentJournalTrans
	--			DEALLOCATE InvestmentJournalTrans
	--		END
	--	END
	--	ELSE
	--	BEGIN
			
	--		SELECT @InvestorNameAr	= DescriptionAr	, @InvestorNameEn	= DescriptionEn
	--			FROM CustTable
	--		WHERE ID = @HeaderInvestorID

	--		SELECT @InvestmentAmount	= InvestmentAmount
	--			FROM InvestmentContracts
	--		WHERE InvestmentID	= @InvestmentID	AND	InvestorID	= @HeaderInvestorID
			
	--		DECLARE InvestmentJournalTrans CURSOR FOR
	--			SELECT	Credit 
	--				FROM InvestmentJournalTrans
	--			WHERE	InvestmentID						= @InvestmentID			AND 
	--					Credit								> 0						AND 
	--					InvestorID							= @HeaderInvestorID		AND
	--					ISNULL(ReferenceTableRecordID, 0)		= 0		
			
	--		OPEN InvestmentJournalTrans
	--		FETCH NEXT FROM InvestmentJournalTransactions	INTO	
	--					@Amount_TRANS

	--		WHILE @@FETCH_STATUS = 0
	--		BEGIN
				
	--			SET @Count = 0
				
	--			SELECT @Count	= COUNT(InvestmentJournalTrans.ID) 
	--				FROM InvestmentJournalTrans 
	--				INNER JOIN InvestmentInvestorTransTypes 
	--				ON	InvestmentJournalTrans.InvestmentTransTypeID	=	InvestmentInvestorTransTypes.ID
	--			WHERE InvestmentInvestorTransTypes.DebitTransaction	= 1 
	--					AND InvestorID									= @InvestorID
	--					AND	InvestmentID							=	@InvestmentID

	--			IF @Count > 0
	--			BEGIN
	--				GOTO Fetch_Next4
	--			END
	--			------------------------------------------------------------------------------------
	--			DECLARE SalesInvoices CURSOR FOR
	--				SELECT AccountJournalTrans.Credit	, AccountJournalTrans.TransDate	, CustReceiptTransDetails.ReferenceRecordID
	--						FROM AccountJournalTrans
	--						INNER JOIN CustReceiptTrans 
	--						ON AccountJournalTrans.ReferenceTableRecordID = CustReceiptTrans.ID
	--						LEFT JOIN CustReceiptTransDetails 
	--						ON CustReceiptTrans.ID						= CustReceiptTransDetails.CustReceiptTransID
	--				WHERE 
	--					AccountJournalTrans. AccountTypeID				= 'Customer'
	--					AND AccountJournalTrans.ReferenceTableName		= 'CustReceiptTrans'
	--					AND AccountJournalTrans.AccountID				= @InvestorID
	--					AND ISNULL(AccountJournalTrans.Reversed , 0 )	= 0
	--					AND CustReceiptTransDetails.ReferenceTypeID		= 'SI'
	--					AND CustReceiptTransDetails.Checked				=	1

	--			OPEN SalesInvoices
	--			FETCH NEXT FROM SalesInvoices INTO @NetTotalAfterTax , @SalesDate	, @ReferenceTableRecordID

	--			WHILE @@FETCH_STATUS = 0
	--			BEGIN

	--				SELECT	@CustInstallmentTypeID				= SalesInvoices.CustInstallmentTypeID					, 
	--						@ExcludeFromRevenu				= CustInstallmentTypes.ExcludeFromRevenu			,
	--						@IncludeFirstPaymentInRevenu	= CustInstallmentTypes.IncludeFirstPaymentInRevenu
	--					FROM SalesInvoices
	--					INNER JOIN CustInstallmentTypes
	--					ON SalesInvoices.CustInstallmentTypeID	= CustInstallmentTypes.ID
	--				WHERE SalesInvoices.ID = @ReferenceTableRecordID
						
	--				IF ISNULL(@ExcludeFromRevenu, 0) > 0
	--				BEGIN
	--					GOTO Fetch_Next4
	--				END
					
	--				SET @DeductionMonths	= DATEDIFF(MONTH, @InvestorEntrollmentDate, @TransDate)
	--				SET @ProfitMonths		= DATEDIFF(MONTH, @SalesDate, @LastDateOfTheYear)
	--				SET @ProfitPerInvestor	= @NetTotalAfterTax * ((@ProfitPercentage/100.0) * (@ProfitMonths/12.0))
	--				SET	@InvestmentPercentage	= ((@ProfitPercentage/100.0) * (@ProfitMonths/12.0))

	--				IF @ProfitMonths <= 6
	--				BEGIN
	--					SET @DeductionPercentage = 20.0/100.0
	--				END
	--				ELSE IF @ProfitMonths > 6 and @ProfitMonths < 9
	--				BEGIN
	--					SET @DeductionPercentage = 10.0/100.0
	--				END
	--				ELSE
	--				BEGIN
	--					SET @DeductionPercentage = 100.0/100.0
	--				END
				
	--				SET @ProfitPerInvestor	= @ProfitPerInvestor * (@DeductionPercentage)
					
	--				SET @TransDescriptionEn	= 'This is Transaction for -' + @InvestorNameEn + ' Sales Profit'
	--				SET	@TransDescriptionAr	= 'هذه حركة من اجل ارباح مبيعات ل  - ' +	@InvestorNameAr		

	--				INSERT INTO InvestmentProfitDistributionTrans
	--				(
	--					InvestmentID					, InvestorID				, 
	--					DescriptionEn					, DescriptionAr				, InvestmentAmount			,	
	--					InvestmentPercentage			, SalesAmount				, 
	--					ProfitAmount					, CompanyID					, ProfitDistributionID
	--				)
	--				VALUES
	--				(
	--					@InvestmentID					, @InvestorID				, 
	--					@TransDescriptionEn				, @TransDescriptionAr		, @InvestmentAmount			,
	--					@InvestmentPercentage			, 0							, 
	--					@ProfitPerInvestor				, @CompanyID				, @ProfitDistributionID
	--				)

	--				FETCH NEXT FROM SalesInvoices INTO @NetTotalAfterTax , @SalesDate	, @ReferenceTableRecordID
	--			END
	--			CLOSE SalesInvoices
	--			DEALLOCATE	SalesInvoices
	--			-----------------------------------------------------------------------------------------------------------------
	--			SET @DeductionMonths		= DATEDIFF(MONTH, @InvestorEntrollmentDate, @TransDate)
	--			SET @ProfitMonths			= DATEDIFF(MONTH, @TransDate, @LastDateOfTheYear)
	--			SET @ProfitPerInvestor		= @Amount_TRANS * (@ProfitPercentage/100) * (@ProfitMonths/12)
	--			SET	@InvestmentPercentage	= ((@ProfitPercentage/100.0) * (@ProfitMonths/12.0))

	--			IF @ProfitMonths <= 6
	--			BEGIN
	--				SET @DeductionPercentage = 20.0/100
	--			END
	--			ELSE IF @ProfitMonths > 6 and @ProfitMonths < 9
	--			BEGIN
	--				SET @DeductionPercentage = 10.0/100
	--			END
	--			ELSE
	--			BEGIN
	--				SET @DeductionPercentage = 100.0/100
	--			END
				
	--			SET @TransDescriptionEn	= 'This is Transaction for -' + @InvestorNameEn + ' Payments'
	--			SET	@TransDescriptionAr	= 'هذه حركة لدفعات - '	+	@InvestorNameAr
					
	--			SET @ProfitPerInvestor	= @ProfitPerInvestor * (@DeductionPercentage)

	--			INSERT INTO InvestmentProfitDistributionTrans
	--			(
	--				InvestmentID					, InvestorID				, 
	--				DescriptionEn					, DescriptionAr				, InvestmentAmount			,	
	--				InvestmentPercentage			, SalesAmount				, 
	--				ProfitAmount					, CompanyID					, ProfitDistributionID
	--			)
	--			VALUES
	--			(
	--				@InvestmentID					, @InvestorID				, 
	--				@TransDescriptionEn				, @TransDescriptionAr		, @InvestmentAmount			,
	--				@InvestmentPercentage			, 0							,	
	--				@ProfitPerInvestor				, @CompanyID				, @ProfitDistributionID
	--			)

	--			Fetch_Next4:
	--			FETCH NEXT FROM InvestmentJournalTrans INTO @Amount_TRANS	,	@TransDate
	--		END
			
	--		CLOSE InvestmentJournalTrans
	--		DEALLOCATE InvestmentJournalTrans
	--	END
	--END
	--ELSE IF @ReferenceCompanyID = 2
	BEGIN
		
		SET @InvestmentAmount_SUM		= 0
		SET @CompanyAmount				= 0
		SET @ProfitAmount_SUM			= 0
		SET @SalesAmount_SUM			= 0
		SET @InvestmentPercentage_SUM	= 0

		--Get Investment Amount And Company Amount
		SELECT	@CompanyAmount			= ISNULL(CompanyAmount, 0)		,
				@InvestmentAmount_SUM	= ISNULL(InvestmentAmount, 0)	,
				@InvestorAmount			= ISNULL(InvestorAmount, 0)
			FROM InvestmentTable
		WHERE ID = @InvestmentID
		--Get Investment Amount And Company Amount
		
		IF @CompanyAmount + @InvestorAmount <> @InvestmentAmount_SUM
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Investment amount does not equal the sumation of company amount and investor amount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة حصة استثمار الشركة و المستثمرين لا تساوي قيمة الاستثمار'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		SELECT @InvestorAmount_SUM	= SUM(InvestmentAmount)		
			FROM InvestmentContracts
		WHERE InvestmentID					= @InvestmentID 
		  AND InvestmentContractStatusID	= 'Active'
		  AND InvestmentAmount				> 0

		--IF @InvestorAmount_SUM	<> @InvestmentAmount_SUM
		--BEGIN
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'Total Investors amount does not equal to the investment amount'
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = 'مجموع قيم استثمار المستثمرين لا تساوي قيمة الاستثمار'
		--	RAISERROR(@ErrorMessage, 18, 1)
		--	RETURN
		--END

		--Company Percentage/ Sales/ Profit Amount (حصة الشركة)
		BEGIN

			SET @InvestmentPercentage = 0
		
			SET @InvestmentPercentage_SUM	= 0

			SET	@ProfitDistDescEn	= 'profit distribution for company share transaction for investment - '	
											+ CAST(@InvestmentID AS VARCHAR)	
											+ ' - In date - '	
											+ CAST(@HeaderDate AS VARCHAR) + 'for company ' 
											
			SET	@ProfitDistDescAr	= 'حركة توزيع ارباح من حصة الشركة للاستثمار - '	
											+ CAST(@InvestmentID AS VARCHAR) 
											+ ' - في تاريخ - ' 
											+ CAST(@HeaderDate AS VARCHAR)	+	'للشركة  ' 
			
			

			SET	@InvestmentPercentage			= (@CompanyAmount / @InvestmentAmount_SUM) * 100.00

			IF ABS(@InvestmentPercentage)		< 0.0000001 SET @InvestmentPercentage = 0
			SET	@InvestmentPercentage			= CAST(@InvestmentPercentage AS NUMERIC(18,6))

			SET @InvestmentSalesAmount			= 0

			SET	@InvestmentSalesAmount			= (@SalesAmount	* @InvestmentPercentage) / 100.00

			IF ABS(@InvestmentSalesAmount)		< 0.0000001 SET @InvestmentSalesAmount = 0
			SET	@InvestmentSalesAmount			= CAST(@InvestmentSalesAmount AS NUMERIC(18,6))

			SET @InvestorProfitAmount			= 0

			SET	@InvestorProfitAmount			= (@ProfitAmount * @InvestmentPercentage) / 100.00

			IF ABS(@InvestorProfitAmount)		< 0.0000001 SET @InvestorProfitAmount = 0
			SET	@InvestorProfitAmount			= CAST(@InvestorProfitAmount AS NUMERIC(18,6))

			IF ABS(@CommissionAmount)			< 0.0000001 SET @CommissionAmount = 0
			SET	@CommissionAmount				= CAST (@CommissionAmount AS NUMERIC(18,6))

			IF ABS(@CommissionPercentage)		< 0.0000001 SET @CommissionPercentage = 0
			SET	@CommissionPercentage			= CAST (@CommissionPercentage AS NUMERIC(18,6))

			SET @InvestmentPercentage_SUM		= @InvestmentPercentage_SUM	+ @InvestmentPercentage
			SET @SalesAmount_SUM				= @SalesAmount_SUM			+ @InvestmentSalesAmount
			SET @ProfitAmount_SUM				= @ProfitAmount_SUM			+ @InvestorProfitAmount

			IF ABS(@InvestmentPercentage_SUM)	< 0.0000001 SET @InvestmentPercentage_SUM = 0
			SET	@InvestmentPercentage_SUM		= CAST(@InvestmentPercentage_SUM AS NUMERIC(18,6))

			IF ABS(@SalesAmount_SUM)			< 0.0000001 SET @SalesAmount_SUM = 0
			SET	@SalesAmount_SUM				= CAST(@SalesAmount_SUM AS NUMERIC(18,6))

			IF ABS(@ProfitAmount_SUM)			< 0.0000001 SET @ProfitAmount_SUM = 0
			SET	@ProfitAmount_SUM				= CAST(@ProfitAmount_SUM AS NUMERIC(18,6))

			--Insert company profit distribution information
			INSERT INTO InvestmentProfitDistributionTrans
			(
				InvestmentID			, InvestorID			, DescriptionEn				,
				DescriptionAr			, InvestmentAmount		, InvestmentPercentage		, 
				SalesAmount				, ProfitAmount			,
				CommissionAmount		, CommissionPercentage	,
				CompanyID				, ProfitDistributionID
			)
			VALUES
			(
				@InvestmentID			, NULL					, @ProfitDistDescEn			,
				@ProfitDistDescAr		, @CompanyAmount		, @InvestmentPercentage		, 
				@InvestmentSalesAmount	, @InvestorProfitAmount	,
				0						, 0						,
				@CompanyID				, @ProfitDistributionID
			)
			--Insert company profit distribution information

		END
		--Company Percentage/ Sales/ Profit Amount

		/*
			If The Investor In The Header (Singular profit distribution) is not filled 
			then get all the investors that have a contract that is active for the chosne investment 
			other wise just get the investor
		*/
		--IF	ISNULL(@HeaderInvestorID , 0) =	0
		--BEGIN

		DECLARE	InvestInvestmentContract CURSOR FOR
			SELECT InvestmentAmount	,	InvestorID	
				FROM InvestmentContracts
			WHERE InvestmentID					= @InvestmentID 
			  AND InvestmentContractStatusID	= 'Active'
			  AND InvestmentAmount				> 0
			  AND InvestorID					= ISNULL(@HeaderInvestorID , InvestorID) 
			
		OPEN InvestInvestmentContract

		FETCH NEXT FROM InvestInvestmentContract INTO	@InvestAmount , @InvestorID

		WHILE @@FETCH_STATUS = 0
		BEGIN
				
			SELECT	@InvestorNameAr	= DescriptionAr	, 
					@InvestorNameEn	= DescriptionEn
				FROM CustTable
			WHERE ID = @InvestorID

			SET	@ProfitDistDescAr	= 'حركة توزيع ارباح للاستثمار - '	
											+ CAST(@InvestmentID AS VARCHAR) 
											+ ' - في تاريخ - ' + CAST(@HeaderDate AS VARCHAR)	
											+	'للمستثمر  ' + @InvestorNameAr

			SET	@ProfitDistDescEn	= 'profit distribution transaction for investment - '	
											+ CAST(@InvestmentID AS VARCHAR)	
											+ ' - In date - ' + CAST(@HeaderDate AS VARCHAR) 
											+ 'for investor ' + @InvestorNameEn

			SET @InvestmentPercentage			= 0

			SET	@InvestmentPercentage			=	(@InvestAmount / @InvestmentAmount_SUM) * 100.00

			IF ABS(@InvestmentPercentage)		< 0.0000001 SET @InvestmentPercentage = 0
			SET	@InvestmentPercentage			= CAST (@InvestmentPercentage AS NUMERIC(18,6))

			SET @InvestmentSalesAmount			= 0

			SET	@InvestmentSalesAmount			= (@SalesAmount * @InvestmentPercentage) / 100.00

			IF ABS(@InvestmentSalesAmount)		< 0.0000001 SET @InvestmentSalesAmount = 0
			SET	@InvestmentSalesAmount			= CAST (@InvestmentSalesAmount AS NUMERIC(18,6))

			SET @InvestorProfitAmount			= 0

			SET	@InvestorProfitAmount			= (@ProfitAmount * @InvestmentPercentage) / 100.00

			IF ABS(@InvestorProfitAmount)		< 0.0000001 SET @InvestorProfitAmount = 0
			SET	@InvestorProfitAmount			= CAST (@InvestorProfitAmount AS NUMERIC(18,6))
				
			SET @InvestmentPercentage_SUM		= @InvestmentPercentage_SUM	+ @InvestmentPercentage
			SET @SalesAmount_SUM				= @SalesAmount_SUM			+ @InvestmentSalesAmount
			SET @ProfitAmount_SUM				= @ProfitAmount_SUM			+ @InvestorProfitAmount

			IF ABS(@InvestmentPercentage_SUM)	< 0.0000001 SET @InvestmentPercentage_SUM = 0
			SET	@InvestmentPercentage_SUM		= CAST (@InvestmentPercentage_SUM AS NUMERIC(18,6))

			IF ABS(@SalesAmount_SUM)			< 0.0000001 SET @SalesAmount_SUM = 0
			SET	@SalesAmount_SUM				= CAST (@SalesAmount_SUM AS NUMERIC(18,6))

			IF ABS(@ProfitAmount_SUM)			< 0.0000001 SET @ProfitAmount_SUM = 0
			SET	@ProfitAmount_SUM				= CAST (@ProfitAmount_SUM AS NUMERIC(18,6))

			INSERT INTO InvestmentProfitDistributionTrans
			(
				InvestmentID			, InvestorID			, DescriptionEn				,
				DescriptionAr			, InvestmentAmount		, InvestmentPercentage		, 
				SalesAmount				, ProfitAmount			,
				CommissionAmount		, CommissionPercentage	,
				CompanyID				, ProfitDistributionID
			)
			VALUES
			(
				@InvestmentID			, @InvestorID			, @ProfitDistDescEn			,
				@ProfitDistDescAr		, @InvestAmount			, @InvestmentPercentage		, 
				@InvestmentSalesAmount	, @InvestorProfitAmount	,
				@CommissionAmount		, @CommissionPercentage	,
				@CompanyID				, @ProfitDistributionID
			)

			FETCH NEXT FROM InvestInvestmentContract INTO	@InvestAmount , @InvestorID	
		END

		CLOSE InvestInvestmentContract
		DEALLOCATE InvestInvestmentContract

		IF @InvestmentPercentage_SUM <> 100
		BEGIN
			
			SET @Count = 0

			SELECT	@Count	= COUNT(ID)	
				FROM InvestmentProfitDistributionTrans
			WHERE ProfitDistributionID	= @ProfitDistributionID
			  AND InvestorID			IS NULL

			IF @Count > 0
			BEGIN

				SET @InvestmentPercentage	= 100.0 - @InvestmentPercentage_SUM

				--SET @ErrorMessage = CONVERT(VARCHAR(50), @InvestmentPercentage_SUM)
				--RAISERROR(@ErrorMessage, 18, 1)
				--RETURN

				UPDATE InvestmentProfitDistributionTrans
					SET InvestmentPercentage	= InvestmentPercentage - @InvestmentPercentage
				WHERE InvestorID			IS NULL
				  AND ProfitDistributionID	= @ProfitDistributionID
			END

			ELSE
			BEGIN
				SET @InvestmentPercentage	= 100.0 - @InvestmentPercentage_SUM

				UPDATE InvestmentProfitDistributionTrans
					SET InvestmentPercentage	= InvestmentPercentage + @InvestmentPercentage
				WHERE ProfitDistributionID	= @ProfitDistributionID
				  AND InvestmentPercentage = (SELECT MAX(InvestmentPercentage) 
												FROM InvestmentProfitDistributionTrans WHERE ProfitDistributionID = @ProfitDistributionID)
			END

			--SET @ErrorMessage = 'Total Investment Percentage does not equal to 100'
			--RAISERROR(@ErrorMessage, 18, 1)
			--RETURN
		END

		IF @ProfitAmount_SUM <> @ProfitAmount
		BEGIN	

			SET @Count = 0

			SELECT	@Count	= COUNT(ID)	
				FROM InvestmentProfitDistributionTrans
			WHERE ProfitDistributionID	= @ProfitDistributionID
			  AND InvestorID IS NULL

			IF @Count > 0
			BEGIN

				SET @ProfitAmount	= @ProfitAmount - @ProfitAmount_SUM

				--SET @ErrorMessage = CONVERT(VARCHAR(50), @InvestmentPercentage_SUM)
				--RAISERROR(@ErrorMessage, 18, 1)
				--RETURN

				UPDATE InvestmentProfitDistributionTrans
					SET ProfitAmount	= ProfitAmount + @ProfitAmount
				WHERE InvestorID IS NULL
				  AND ProfitDistributionID	= @ProfitDistributionID
			END

			ELSE
			BEGIN
				SET @ProfitAmount = @ProfitAmount - @ProfitAmount_SUM

				UPDATE InvestmentProfitDistributionTrans
					SET ProfitAmount	= ProfitAmount + @ProfitAmount
				WHERE ProfitDistributionID	= @ProfitDistributionID
				  AND ProfitAmount = (SELECT MAX(ProfitAmount) FROM InvestmentProfitDistributionTrans WHERE ProfitDistributionID = @ProfitDistributionID)
			END
			
			--SET @ErrorMessage = 'Total profit amount do not equal to profit amount'
			--RAISERROR(@ErrorMessage, 18, 1)
			--RETURN
		END

		IF @SalesAmount_SUM <> @SalesAmount
		BEGIN	
			
			SET @Count = 0

			SELECT	@Count	= COUNT(ID)	
				FROM InvestmentProfitDistributionTrans
			WHERE ProfitDistributionID	= @ProfitDistributionID
			  AND InvestorID IS NULL

			IF @Count > 0
			BEGIN
				
								
				SET @SalesAmount	= @SalesAmount - @SalesAmount_SUM

				--SET @ErrorMessage = CONVERT(VARCHAR(50), @SalesAmount)
				--RAISERROR(@ErrorMessage, 18, 1)
				--RETURN

				UPDATE InvestmentProfitDistributionTrans
					SET SalesAmount	= SalesAmount + @SalesAmount
				WHERE InvestorID IS NULL
				  AND ProfitDistributionID	= @ProfitDistributionID
			END

			ELSE
			BEGIN
				SET @SalesAmount	= @SalesAmount - @SalesAmount_SUM

				UPDATE InvestmentProfitDistributionTrans
					SET SalesAmount	= SalesAmount + @SalesAmount
				WHERE ProfitDistributionID	= @ProfitDistributionID
				  AND SalesAmount = (SELECT MAX(SalesAmount) FROM InvestmentProfitDistributionTrans WHERE ProfitDistributionID = @ProfitDistributionID)
			END

			--SET @ErrorMessage = 'Total sales amount do not equal to sales amount'
			--RAISERROR(@ErrorMessage, 18, 1)
			--RETURN
		END

		BEGIN

			UPDATE InvestmentProfitDistributionTrans
				SET CommissionAmount = (SalesAmount * CommissionPercentage) / 100.00
			WHERE ProfitDistributionID	= @ProfitDistributionID
			  AND CommissionPercentage	> 0
			  AND SalesAmount			> 0

			UPDATE InvestmentProfitDistributionTrans
				SET CommissionAmount = ISNULL(CommissionAmount , 0) + (ProfitAmount * CommissionPercentage) / 100.00
			WHERE ProfitDistributionID	= @ProfitDistributionID
			  AND CommissionPercentage	> 0
			  AND ProfitAmount			> 0

		END
	END
END




-- SQL_STORED_PROCEDURE InvestmentProfitDistributions_Clear



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentProfitDistributions_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @ProfitDistStatus					VARCHAR(50)

	DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT @ProfitDistStatus = ProfitDistributionStatusID
		FROM InvestmentProfitDistributions
	WHERE ID = @ID
	
	IF @ProfitDistStatus = 'Calculated'
	BEGIN
		 
		 DELETE FROM InvestmentProfitDistributionTrans 
			WHERE ProfitDistributionID = @ID

		 UPDATE InvestmentProfitDistributions
			SET ProfitDistributionStatusID	= 'Created' 
		 WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage	= 'Status should be Calculated' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage	= ' الحاله يجب ان تكون محسوبة'

		RAISERROR(@ErrorMessage,18,2)
		RETURN
	END
END




-- SQL_STORED_PROCEDURE InvestmentProfitDistributions_Create
-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentProfitDistributions_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ProfitDistributionCode					VARCHAR(50)			DECLARE	@ProfitDistributionDate			DATE
	DECLARE	@InvestmentProfitDistributionSeqID 		INT

	DECLARE	@ProfitDistributionStatusID				VARCHAR(50)			DECLARE	@InvestmentID					INT	
	DECLARE	@InvestorID								INT					DECLARE	@ProfitDistributionTypeID		INT
	DECLARE	@SalesAmount							DECIMAL(18,6)		DECLARE	@ProfitAmount					DECIMAL(18,6)
	DECLARE	@ProfitPercentage						DECIMAL(18,6)		DECLARE	@ReservePercentage				DECIMAL(18,6)

	DECLARE	@SalesAccountTypeID						VARCHAR(50)			DECLARE	@SalesAccountCode				VARCHAR(50)
	DECLARE	@SalesAccountID							INT

	DECLARE	@ProfitAccountTypeID					VARCHAR(50)			DECLARE	@ProfitAccountCode				VARCHAR(50)
	DECLARE	@ProfitAccountID						INT

	DECLARE @CommissionAmount						DECIMAL(18,6)		DECLARE @CommissionPercentage			DECIMAL(18,6)
	DECLARE	@CommissionAccountTypeID				VARCHAR(50)			DECLARE	@CommissionAccountCode			VARCHAR(50)
	DECLARE	@CommissionAccountID					INT

	DECLARE	@CurrencyID								VARCHAR(4)			DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE	@ExchangeRate							DECIMAL(18,6)

	DECLARE	@MainCurrencyProfitAmount				DECIMAL(18,6)		DECLARE	@MainCurrencySalesAmount		DECIMAL(18,6)
		
	DECLARE	@CompanyParameter						VARCHAR(50)			DECLARE	@ConsiderSalesInTheProfit		BIT		

	DECLARE	@InvestmentDate							DATE

	DECLARE	@Count									INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	--Select Statement
	BEGIN
		SELECT	@InvestmentID				= InvestmentID					, @ProfitDistributionDate		= ProfitDistributionDate		,
				@InvestorID					= InvestorID					, @ReservePercentage			= ReservePercentage				,
				@ProfitAmount				= ProfitAmount					, @ProfitPercentage				= ProfitPercentage				,
				@ProfitDistributionTypeID	= ProfitDistributionTypeID		, @SalesAmount					= SalesAmount					,
				@CurrencyID					= CurrencyID					, @MainCurrencyID				= MainCurrencyID				,
				@SalesAccountTypeID			= SalesAccountTypeID			, @SalesAccountCode				= SalesAccountCode				,
				@SalesAccountID				= SalesAccountID				,
				@ProfitDistributionCode		= Code							, @ProfitDistributionStatusID	= ProfitDistributionStatusID	,
				@ProfitAccountTypeID		= ProfitAccountTypeID			, @ProfitAccountCode			= ProfitAccountCode				,
				@ProfitAccountID			= ProfitAccountID				, @CommissionAmount				= CommissionAmount				, 
				@CommissionPercentage		= CommissionPercentage			, @CommissionAccountTypeID		= CommissionAccountTypeID		,
				@CommissionAccountCode		= CommissionAccountCode			, @CommissionAccountID			= CommissionAccountID
			FROM InvestmentProfitDistributions
		WHERE ID = @ID

		SELECT	@InvestmentDate	= InvestmentDate
			FROM InvestmentTable
		WHERE ID = @InvestmentID

	END
	--Select Statement

	IF @ProfitDistributionStatusID = 'Created'
	BEGIN

		IF @ProfitDistributionCode = '****'
		BEGIN
			
			SELECT @InvestmentProfitDistributionSeqID  = InvestmentProfitDistributionSeqID 
				FROM InvestmentParameter
			WHERE ID = 1

			IF @InvestmentProfitDistributionSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Profit Distribution Sequence Is Not Defined In investment Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل توزيع الارباح غير معرف بمتغيرات الاستثمار' 
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@InvestmentProfitDistributionSeqID 	,
													@CompanyID							, @ProfitDistributionDate	, 
													@ProfitDistributionCode OUTPUT		, @ErrorMessage OUTPUT		, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			-- Update InvestTable
			UPDATE InvestmentProfitDistributions
				SET Code = @ProfitDistributionCode
			WHERE ID = @ID
		END

		--### ### ### Currency ### ### ###--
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ProfitDistributionDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		END

		SET	@MainCurrencyProfitAmount	= @ProfitAmount * @ExchangeRate
		SET	@MainCurrencySalesAmount	= @SalesAmount	* @ExchangeRate 

		SET @MainCurrencyProfitAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyProfitAmount , @MainCurrencyID , -1)
		SET @MainCurrencySalesAmount	= DBO.Currency_GetRoundedValue(@MainCurrencySalesAmount , @MainCurrencyID , -1)
		--############# Currency #################

		--Validations
		BEGIN
			
			IF @InvestmentID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage =	'Please pick an investment'
				ELSE IF @LanguageID	= 2
					SET @ErrorMessage =	'ارجو اختيار الاستثمار'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			IF ISNULL(@ReservePercentage , 0) <= 0 AND ISNULL(@ProfitPercentage , 0) > 0
			BEGIN
				SELECT	@ReservePercentage			= ReservePercentage			,
						@ConsiderSalesInTheProfit	= ConsiderSalesInTheProfit
					FROM InvestmentProfitDistributionTypes
				WHERE ID = @ProfitDistributionTypeID
			END

			ELSE IF ISNULL(@ProfitPercentage , 0) <= 0 AND ISNULL(@ReservePercentage , 0) > 0 
			BEGIN
				SELECT	@ProfitPercentage			= ProfitPercentage			,
						@ConsiderSalesInTheProfit	= ConsiderSalesInTheProfit
					FROM InvestmentProfitDistributionTypes
				WHERE ID = @ProfitDistributionTypeID
			END
			ELSE IF ISNULL(@ProfitPercentage , 0) <= 0 AND ISNULL(@ReservePercentage , 0) <= 0 
			BEGIN
				SELECT	@ProfitPercentage			= ProfitPercentage			, 
						@ReservePercentage			= ReservePercentage			,
						@ConsiderSalesInTheProfit	= ConsiderSalesInTheProfit
					FROM InvestmentProfitDistributionTypes
				WHERE ID = @ProfitDistributionTypeID
			END
			ELSE
			BEGIN
				SELECT	@ConsiderSalesInTheProfit	= ConsiderSalesInTheProfit	
					FROM InvestmentProfitDistributionTypes
				WHERE ID = @ProfitDistributionTypeID
			END

			IF @InvestorID IS NOT NULL
			BEGIN
				
				SET @Count = 0

				SELECT	@Count	= COUNT(ID)
					FROM InvestmentContracts
				WHERE InvestmentID					= @InvestmentID	
				  AND InvestorID					= @InvestorID
				  AND InvestmentContractStatusID	= 'Active'

				IF @Count = 0
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage =	'This investor is not enrolled in the selected investment'
					ELSE IF @LanguageID	= 2
						SET @ErrorMessage =	'هذا المستثمر غير مسجل في هذا الاستثمار'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			END

			IF @ProfitDistributionDate > CONVERT(DATE, GETDATE())
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage =	'Date must not be higher than todays date'
				ELSE IF @LanguageID	= 2
					SET @ErrorMessage =	'التاريخ يجب ان لا يكون اعلى من تاريخ اليوم'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN

			END
			
			IF @ProfitDistributionDate < @InvestmentDate
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage =	'Profit distribute date must be higher than investment creation date'
				ELSE IF @LanguageID	= 2
					SET @ErrorMessage =	'تاريخ حركة توزيع الارباح يجب ان يكون اعلى من تاريخ انشاء الاستثمار'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN

			END

			IF ISNULL(@SalesAmount , 0) < 0
			BEGIN
				IF @LanguageID	=	1
					SET @ErrorMessage	=	'Sales Amount must be higher than 0'
				ELSE IF @LanguageID	=	2
					SET @ErrorMessage	=	'قيمة المبيعات يجب ان تكون اعلى من صفر'
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @SalesAmount > 0
			BEGIN
				
				IF @SalesAccountID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'If sales amount is filled then you have to choose sales account'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'اذا كانت قيمة المبيعات معبئة ارجو اختيار حساب المبيعات'

					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END

			END

			IF @ProfitAmount > 0 OR @ProfitAmount < 0
			BEGIN
				
				IF @ProfitAccountID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'If profit amount is filled then you have to choose profit account'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'اذا كانت قيمة الارباح معبئة ارجو اختيار حساب الارباح'

					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END

			END

			IF @CommissionAmount > 0 OR @CommissionPercentage > 0
			BEGIN

				IF @CommissionAccountID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'If Commission Amount or Commission Percentage is filled ' 
													+ 'then you have to choose Commission account'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'اذا كانت قيمة العمولة او نسبة العمولة معبئة ارجو اختيار حساب العمولة'

					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END
			END

			IF @CommissionAmount > 0 AND @CommissionPercentage > 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Should be fill Commission Amount or Commission Percentage and not both ' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'يجب تعبئة قيمة العمولة او نسبة العمولة وليس كلاهما'

				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			--IF @CommissionAmount = 0 AND @CommissionPercentage = 0
			--BEGIN
			--	IF @LanguageID = 1
			--		SET @ErrorMessage = 'Should be fill Commission Amount or Commission Percentage and not both ' 
			--	ELSE IF @LanguageID = 2
			--		SET @ErrorMessage = 'يجب تعبئة قيمة العمولة او نسبة العمولة وليس كلاهما'

			--	RAISERROR(@ErrorMessage, 18, 1)
			--	RETURN
			--END

		END
		--Validations

		IF ABS(@ProfitPercentage)		< 0.000001 SET @ProfitPercentage = 0
		SET	@ProfitPercentage			= CAST (@ProfitPercentage AS NUMERIC(18,6))

		IF ABS(@ReservePercentage)		< 0.000001 SET @ReservePercentage = 0
		SET	@ReservePercentage			= CAST (@ReservePercentage AS NUMERIC(18,6))

		--IF ABS(@SalesAmount)			< 0.001 SET @SalesAmount = 0
		--SET	@SalesAmount				= CAST (@SalesAmount AS NUMERIC(18,2))
		SET @SalesAmount				= DBO.Currency_GetRoundedValue(@SalesAmount, @CurrencyID, -1)


		--IF ABS(@ProfitAmount)			< 0.001 SET @ProfitAmount = 0
		--SET	@ProfitAmount				= CAST (@ProfitAmount AS NUMERIC(18,2))
		SET @ProfitAmount				= DBO.Currency_GetRoundedValue(@ProfitAmount, @CurrencyID, -1)


		--IF ABS(@CommissionAmount)		< 0.001 SET @CommissionAmount = 0
		--SET	@CommissionAmount			= CAST (@CommissionAmount AS NUMERIC(18,2))
		SET @CommissionAmount			= DBO.Currency_GetRoundedValue(@CommissionAmount, @CurrencyID, -1)


		--IF ABS(@CommissionPercentage)	< 0.001 SET @CommissionPercentage = 0
		--SET	@CommissionPercentage		= CAST (@CommissionPercentage AS NUMERIC(18,2))
		SET @CommissionPercentage		= DBO.Currency_GetRoundedValue(@CommissionPercentage, @CurrencyID, -1)

		UPDATE	InvestmentProfitDistributions
			SET	ProfitPercentage			= @ProfitPercentage			,
				ReservePercentage			= @ReservePercentage		,
				MainCurrencyProfitAmount	= @MainCurrencyProfitAmount	,
				MainCurrencySalesAmount		= @MainCurrencySalesAmount	,
				ExchangeRate				= @ExchangeRate
		WHERE ID = @ID

		DELETE FROM InvestmentProfitDistributionTrans 
			WHERE ProfitDistributionID = @ID

		EXECUTE InvestmentProfitDistributions_Calculated @MenuID , @ID , @CompanyID , @UserID , @LanguageID


	END
	ELSE IF @ProfitDistributionStatusID = 'Calculated'
	BEGIN

		UPDATE InvestmentProfitDistributionTrans
			SET CommissionAmount = (SalesAmount * CommissionPercentage) / 100.00
		WHERE ProfitDistributionID		= @ID
			AND CommissionPercentage	> 0
			AND SalesAmount				> 0

		UPDATE InvestmentProfitDistributionTrans
			SET CommissionAmount = CommissionAmount + (ProfitAmount * CommissionPercentage) / 100.00
		WHERE ProfitDistributionID		= @ID
			AND CommissionPercentage	> 0
			AND ProfitAmount			> 0

		UPDATE InvestmentProfitDistributionTrans
			SET CommissionAmount = CAST (CommissionAmount AS NUMERIC(18,6))
		WHERE ProfitDistributionID		= @ID

	END
END



-- SQL_STORED_PROCEDURE InvestmentProfitDistributions_FinalApprove
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentProfitDistributions_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ProfitDistributionDate					DATE						DECLARE	@ProfitDistributionStatusID				VARCHAR(50)
	DECLARE	@InvestmentID_H							INT							DECLARE	@InvestorID_H							INT
	DECLARE	@ReservePercentage						DECIMAL(18,6)
	DECLARE	@ProfitAmount							DECIMAL(18,6)				DECLARE	@SalesAmount							DECIMAL(18,6) 	
	DECLARE	@ProfitDistributionTypeID				INT
	DECLARE	@DescriptionEn							VARCHAR(255)				DECLARE	@DescriptionAr							VARCHAR(255)

	DECLARE	@SalesAccountTypeID						VARCHAR(50)					DECLARE	@SalesAccountCode						VARCHAR(50)
	DECLARE	@SalesAccountID							INT

	DECLARE	@ProfitAccountTypeID					VARCHAR(50)					DECLARE	@ProfitAccountCode						VARCHAR(50)
	DECLARE	@ProfitAccountID						INT
	
	DECLARE @CommissionAmount						DECIMAL(18,6)				DECLARE @CommissionPercentage					DECIMAL(18,6)
	DECLARE	@CommissionAccountTypeID				VARCHAR(50)					DECLARE	@CommissionAccountCode					VARCHAR(50)
	DECLARE	@CommissionAccountID					INT							DECLARE	@MainCurrencyCommissionAmount			DECIMAL(18,6)

	DECLARE	@CurrencyID								VARCHAR(4)					DECLARE	@MainCurrencyID							VARCHAR(4)					
	DECLARE	@ExchangeRate							DECIMAL(18,6)	

	DECLARE	@InvestorID								INT							DECLARE	@InvestmentID							INT
	DECLARE	@MainCurrencyProfitAmount				DECIMAL(18,6)				DECLARE	@MainCurrencySalesAmount				DECIMAL(18,6)	
	DECLARE	@ProfitDistributionTransID				INT							DECLARE	@InvestorInvestmentPostingProfileID		INT

	DECLARE @InvestorPostingProfileID				INT

	DECLARE	@ProfitAmount_SUM						DECIMAL(18,6)

	DECLARE	@InvestmentNameEn						VARCHAR(255)				DECLARE	@InvestmentNameAr						VARCHAR(255)
	DECLARE	@InvestmentJournalID					INT							DECLARE	@InvestmentContractID					INT
	
	DECLARE @TransCount								INT							DECLARE	@ErrorMessage							VARCHAR(255)

	SELECT	@ProfitDistributionDate		= ProfitDistributionDate		,	
			@ProfitDistributionTypeID	= ProfitDistributionTypeID		,
			@ProfitDistributionStatusID	= ProfitDistributionStatusID	, 
			@InvestmentID_H				= InvestmentID					, 
			@InvestorID_H				= InvestorID					, 
			@ReservePercentage			= ReservePercentage				,	
			@SalesAmount				= SalesAmount					,
			@ProfitAmount				= ProfitAmount					, 
			@CurrencyID					= CurrencyID					, 
			@MainCurrencyID				= MainCurrencyID				,
			@ExchangeRate				= ExchangeRate					,
			@CommissionAccountTypeID	= CommissionAccountTypeID		,
			@CommissionAccountCode		= CommissionAccountCode			,
			@CommissionAccountID		= CommissionAccountID
		FROM InvestmentProfitDistributions
	WHERE ID = @ID

	SELECT @ProfitAmount_SUM = SUM(ProfitAmount)
		FROM InvestmentProfitDistributionTrans
	WHERE ProfitDistributionID = @ID

	SELECT	@InvestmentNameEn	= DescriptionEn	, 
			@InvestmentNameAr	= DescriptionAr
		FROM InvestmentTable
	WHERE ID = @InvestmentID_H

	IF @ProfitDistributionStatusID = 'Calculated'
	BEGIN
		
		--Validations
		BEGIN

			SET @TransCount	=	0

			SELECT @TransCount = COUNT(ID)
				FROM InvestmentProfitDistributionTrans
			WHERE ProfitDistributionID = @ID

			IF @TransCount = 0
			BEGIN	
				IF @LanguageID = 1
					SET @ErrorMessage = 'There are no profit distribution transactions for this record'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'لا يوجد حركات توزيع ارباح'
				
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			----IF @CompanyParameter = 'AS'
			--BEGIN
			--	IF @ProfitAmount_SUM > (@ProfitAmount * @ReservePercentage/100)
			--	BEGIN
			--		IF @LanguageID = 1
			--			SET @ErrorMessage = 'The total amount of profit distributed on the members is higher than the profit amount inputed'
			--		ELSE IF @LanguageID = 2
			--			SET @ErrorMessage = 'مجموع قيم الارباح الموزعة على الافراد اكبر من قيمة الربح المدخلة'
			--		RAISERROR(@ErrorMessage , 18 , 1)
			--		RETURN
			--	END
			--END

		END
		--Validations

		SET @DescriptionEn	= 'Profit Distribution Transaction For Investment : '	+ @InvestmentNameEn
		SET @DescriptionAr	= 'توزيع ارباح من اجل استثمار : '					+ @InvestmentNameAr

		INSERT INTO InvestmentJournals
			(	CompanyID				, Code			, VoucherDate				, InvestmentJournalstatusID	,
				InvestmentID			, InvestorID	, DescriptionEn				, DescriptionAr				,
				ProfitDistributionID	, CurrencyID	, MainCurrencyID			, ExchangeRate				,
				CreatedDate				, CreatedUser	, AutomaticVoucher			)
		VALUES
			(	@CompanyID				, '****'		, @ProfitDistributionDate	, 'Created'					, 
				@InvestmentID_H			, @InvestorID_H	, @DescriptionEn			, @DescriptionAr			,
				@ID						, @CurrencyID	, @MainCurrencyID			, @ExchangeRate				,
				GETDATE()				, @UserID		, 1							)

		SET @InvestmentJournalID	=	SCOPE_IDENTITY()
		
		-- فحص اذا كان هناك عدة عقود لنفس العميل والاستثمار
		DECLARE InvestmentProfitDistributionTrans CURSOR FOR
			SELECT	IPDT.ID						, IPDT.InvestorID				, IPDT.InvestmentID			,
					IPDT.DescriptionEn			, IPDT.DescriptionAr			, 
					IPDT.SalesAmount			,
					IPDT.SalesAccountTypeID		, IPDT.SalesAccountCode			, IPDT.SalesAccountID		,
					IPDT.ProfitAmount			,
					IPDT.ProfitAccountTypeID	, IPDT.ProfitAccountCode		, IPDT.ProfitAccountID		,
					IPDT.CommissionAmount		,
					IPDT.CommissionAccountTypeID, IPDT.CommissionAccountCode	, IPDT.CommissionAccountID	,
					IC.ID						, IC.InvestorPostingProfileID
				FROM InvestmentProfitDistributionTrans IPDT
						LEFT JOIN InvestmentContracts IC	ON	IC.InvestmentID					= IPDT.InvestmentID	
															AND IC.InvestorID					= IPDT.InvestorID
															AND IC.InvestmentContractStatusID	= 'Active'
			WHERE ProfitDistributionID = @ID
				
		OPEN InvestmentProfitDistributionTrans
			
		FETCH NEXT FROM InvestmentProfitDistributionTrans INTO	@ProfitDistributionTransID	, @InvestorID				, @InvestmentID			,
																@DescriptionEn				, @DescriptionAr			, 
																@SalesAmount				,
																@SalesAccountTypeID			, @SalesAccountCode			, @SalesAccountID		,
																@ProfitAmount				,
																@ProfitAccountTypeID		, @ProfitAccountCode		, @ProfitAccountID		,
																@CommissionAmount			,
																@CommissionAccountTypeID	, @CommissionAccountCode	, @CommissionAccountID	,
																@InvestmentContractID		, @InvestorPostingProfileID
		
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @DescriptionEn	= 'journal transaction for investment : '	+ @InvestmentNameEn
			SET	@DescriptionAr	= ' حركة من اجل استثمار : '				+ @InvestmentNameAr

			SET @MainCurrencySalesAmount	= @SalesAmount * @ExchangeRate
		
			IF @SalesAmount > 0
			BEGIN
				
				SET @InvestorInvestmentPostingProfileID = NULL 

				IF @InvestorID IS NOT NULL
				BEGIN
					SET @InvestorInvestmentPostingProfileID = 2
				END
				ELSE
				BEGIN
					SET @InvestorInvestmentPostingProfileID = 1
				END

				IF @SalesAccountID IS NULL
				BEGIN
					
					SET @ErrorMessage = 'Please choose sales account'
					
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END

				INSERT INTO InvestmentJournalTrans
					(	CompanyID							, InvestmentJournalID					, InvestmentContractID		, 
						ProfitDistributionTransID			, InvestmentID							, InvestorID				, 
						AccountTypeID						, AccountCode							, AccountID					, 
						CurrencyID							, MainCurrencyID						,
						Debit								, MainCurrencyDebit						,
						Credit								, MainCurrencyCredit					,	
						DescriptionEn						, DescriptionAr							,
						InvestmentTransTypeID				, ReferenceTransTypeID					,
						ReferenceTableName					, ReferenceTableRecordID				,
						OffsetAccountTypeID					, OffsetAccountCode						, OffsetAccountID			, 
						InvestorPostingProfileID			, InvestorInvestmentPostingProfileID	)
				VALUES
					(	@CompanyID							, @InvestmentJournalID					, @InvestmentContractID		, 
						@ProfitDistributionTransID			, @InvestmentID							, @InvestorID				, 
						NULL								, NULL									, NULL 						, 
						@CurrencyID							, @MainCurrencyID						,
						@SalesAmount						, @MainCurrencySalesAmount				,
						0									, 0										,
						@DescriptionEn						, @DescriptionAr						,
						NULL								, 'Sales'								,
						'InvestmentProfitDistributionTrans'	, @ProfitDistributionTransID			, 
						@SalesAccountTypeID					, @SalesAccountCode						, @SalesAccountID			, 
						@InvestorPostingProfileID			, @InvestorInvestmentPostingProfileID	)

			END

			IF @ProfitAmount < 0
			BEGIN

				SET @ProfitAmount				= @ProfitAmount	* -1
				SET	@MainCurrencyProfitAmount	= @ProfitAmount * @ExchangeRate

				IF @ProfitAccountID IS NULL
				BEGIN
					SET @ErrorMessage = 'Profit account must be filled'
					
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END

				SET @InvestorInvestmentPostingProfileID = NULL 

				IF @InvestorID IS NOT NULL
					SET @InvestorInvestmentPostingProfileID = 2
				ELSE IF @InvestorID IS NULL
					SET @InvestorInvestmentPostingProfileID = 1
				
				INSERT INTO InvestmentJournalTrans
					(	CompanyID							, InvestmentJournalID					, InvestmentContractID		, 
						ProfitDistributionTransID			, InvestmentID							, InvestorID				, 
						AccountTypeID						, AccountCode							, AccountID					, 
						CurrencyID							, MainCurrencyID						,
						Debit								, MainCurrencyDebit						,
						Credit								, MainCurrencyCredit					,	
						DescriptionEn						, DescriptionAr							,
						InvestmentTransTypeID				, ReferenceTransTypeID					,
						ReferenceTableName					, ReferenceTableRecordID				,
						OffsetAccountTypeID					, OffsetAccountCode						, OffsetAccountID			, 
						InvestorPostingProfileID			, InvestorInvestmentPostingProfileID	)
				VALUES
					(	@CompanyID							, @InvestmentJournalID					, @InvestmentContractID		, 
						@ProfitDistributionTransID			, @InvestmentID							, @InvestorID				, 
						NULL								, NULL									, NULL 						, 
						@CurrencyID							, @MainCurrencyID						,
						0									, 0										,
						@ProfitAmount						, @MainCurrencyProfitAmount				,
						@DescriptionEn						, @DescriptionAr						,
						NULL								, 'ProfitDistribution'					,
						'InvestmentProfitDistributionTrans'	, @ProfitDistributionTransID			, 
						@ProfitAccountTypeID				, @ProfitAccountCode					, @ProfitAccountID			, 
						@InvestorPostingProfileID			, @InvestorInvestmentPostingProfileID	)

			END
			ELSE IF @ProfitAmount > 0
			BEGIN
				
				SET	@MainCurrencyProfitAmount	= @ProfitAmount * @ExchangeRate

				IF @ProfitAccountID IS NULL
				BEGIN
					SET @ErrorMessage = 'Profit account must be filled'
					
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END

				SET @InvestorInvestmentPostingProfileID = NULL 

				IF @InvestorID IS NOT NULL
					SET @InvestorInvestmentPostingProfileID = 2
				ELSE IF @InvestorID IS NULL
					SET @InvestorInvestmentPostingProfileID = 1

				INSERT INTO InvestmentJournalTrans
					(	CompanyID							, InvestmentJournalID					, InvestmentContractID		, 
						ProfitDistributionTransID			, InvestmentID							, InvestorID				, 
						AccountTypeID						, AccountCode							, AccountID					, 
						CurrencyID							, MainCurrencyID						,
						Debit								, MainCurrencyDebit						,
						Credit								, MainCurrencyCredit					,	
						DescriptionEn						, DescriptionAr							,
						InvestmentTransTypeID				, ReferenceTransTypeID					,
						ReferenceTableName					, ReferenceTableRecordID				,
						OffsetAccountTypeID					, OffsetAccountCode						, OffsetAccountID			, 
						InvestorPostingProfileID			, InvestorInvestmentPostingProfileID	)
				VALUES
					(	@CompanyID							, @InvestmentJournalID					, @InvestmentContractID		, 
						@ProfitDistributionTransID			, @InvestmentID							, @InvestorID				, 
						NULL								, NULL									, NULL 						, 
						@CurrencyID							, @MainCurrencyID						,
						@ProfitAmount						, @MainCurrencyProfitAmount				,
						0									, 0										,
						@DescriptionEn						, @DescriptionAr						,
						NULL								, 'ProfitDistribution'					,
						'InvestmentProfitDistributionTrans'	, @ProfitDistributionTransID			, 
						@ProfitAccountTypeID				, @ProfitAccountCode					, @ProfitAccountID			, 
						@InvestorPostingProfileID			, @InvestorInvestmentPostingProfileID	)

			END

			IF @CommissionAmount > 0
			BEGIN
				
				SET	@MainCurrencyCommissionAmount	= @CommissionAmount * @ExchangeRate

				IF @CommissionAccountID IS NULL
				BEGIN
					SET @ErrorMessage = 'Commission account must be filled'
					
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END

				SET @InvestorInvestmentPostingProfileID = NULL 

				IF @InvestorID IS NOT NULL
					SET @InvestorInvestmentPostingProfileID = 2
				ELSE IF @InvestorID IS NULL
					SET @InvestorInvestmentPostingProfileID = 1

				INSERT INTO InvestmentJournalTrans
					(	CompanyID							, InvestmentJournalID					, InvestmentContractID		, 
						ProfitDistributionTransID			, InvestmentID							, InvestorID				, 
						AccountTypeID						, AccountCode							, AccountID					, 
						CurrencyID							, MainCurrencyID						,
						Debit								, MainCurrencyDebit						,
						Credit								, MainCurrencyCredit					,	
						DescriptionEn						, DescriptionAr							,
						InvestmentTransTypeID				, ReferenceTransTypeID					,
						ReferenceTableName					, ReferenceTableRecordID				,
						OffsetAccountTypeID					, OffsetAccountCode						, OffsetAccountID			, 
						InvestorPostingProfileID			, InvestorInvestmentPostingProfileID	)
				VALUES
					(	@CompanyID							, @InvestmentJournalID					, @InvestmentContractID		, 
						@ProfitDistributionTransID			, @InvestmentID							, @InvestorID				, 
						NULL								, NULL									, NULL 						, 
						@CurrencyID							, @MainCurrencyID						,
						0									, 0										,
						@CommissionAmount					, @MainCurrencyCommissionAmount			,
						@DescriptionEn						, @DescriptionAr						,
						NULL								, 'Commission'							,
						'InvestmentProfitDistributionTrans'	, @ProfitDistributionTransID			, 
						@CommissionAccountTypeID			, @CommissionAccountCode				, @CommissionAccountID		, 
						@InvestorPostingProfileID			, @InvestorInvestmentPostingProfileID	)

			END

			FETCH NEXT FROM InvestmentProfitDistributionTrans INTO	@ProfitDistributionTransID	, @InvestorID				, @InvestmentID		,
																	@DescriptionEn				, @DescriptionAr			, 
																	@SalesAmount				,
																	@SalesAccountTypeID			, @SalesAccountCode			, @SalesAccountID	,
																	@ProfitAmount				,
																	@ProfitAccountTypeID		, @ProfitAccountCode		, @ProfitAccountID	,
																	@CommissionAmount			,
																	@CommissionAccountTypeID	, @CommissionAccountCode	, @CommissionAccountID	,
																	@InvestmentContractID		, @InvestorPostingProfileID
		END

		CLOSE InvestmentProfitDistributionTrans
		DEALLOCATE InvestmentProfitDistributionTrans

		EXECUTE InvestmentJournals_Create	NULL , @InvestmentJournalID , @CompanyID , @UserID , @LanguageID

		UPDATE InvestmentProfitDistributions
			SET ProfitDistributionStatusID	= 'Approved'			,
				PostedUser					= @UserID				,
				PostedDate					= GETDATE()				,
				InvestmentJournalID			= @InvestmentJournalID	
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		SET @ErrorMessage = 'Status must be calculated'
		
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END
END




-- SQL_STORED_PROCEDURE InvestmentProfitDistributions_Reject



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentProfitDistributions_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@ProfitDistributionStatusID				VARCHAR(50)			
	--Get Data
	SELECT	@ProfitDistributionStatusID	=	ProfitDistributionStatusID		
		FROM InvestmentProfitDistributions
	WHERE ID = @ID
	--Get Data
	
	IF(@ProfitDistributionStatusID = 'Created') 
	BEGIN
		UPDATE InvestmentProfitDistributions
			SET	ProfitDistributionStatusID	= 'Rejected'	
		WHERE ID = @ID
	END
END




-- SQL_STORED_PROCEDURE InvestmentProfitDistributions_Validate



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentProfitDistributions_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ProfitDistributionStatusID		VARCHAR(50)			DECLARE	@ProfitAmount			DECIMAL(18,6)
	DECLARE	@SalesAmount					DECIMAL(18,6)		DECLARE	@InvestmentID			INT

	DECLARE	@InvestmentAmount				DECIMAL(18,6)		

	DECLARE	@ProfitAmount_SUM				DECIMAL(18,6)		DECLARE	@SalesAmount_SUM		DECIMAL(18,6)
	DECLARE	@InvestmentPrecentage_SUM		DECIMAL(18,6)		DECLARE	@InvestmentAmount_SUM	DECIMAL(18,6)

	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@ProfitDistributionStatusID	= ProfitDistributionStatusID	,
			@SalesAmount				= SalesAmount					,
			@ProfitAmount				= ProfitAmount					,
			@InvestmentID				= InvestmentID		
		FROM InvestmentProfitDistributions
	WHERE ID = @ID
	
	SELECT	@ProfitAmount_SUM			= SUM(ProfitAmount)				,
			@SalesAmount_SUM			= SUM(SalesAmount)	,
			@InvestmentPrecentage_SUM	= SUM(InvestmentPercentage)		,
			@InvestmentAmount_SUM		= SUM(InvestmentAmount)
		FROM InvestmentProfitDistributionTrans
	WHERE ProfitDistributionID	= @ID

	SELECT	@InvestmentAmount	= InvestmentAmount
		FROM InvestmentTable
	WHERE ID = @InvestmentID

	IF @ProfitDistributionStatusID = 'Calculated'
	BEGIN

		IF @InvestmentPrecentage_SUM <> 100
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Total Investment Percentage must be 100'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع نسب الاستثمار يجب ان يكون 100'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		IF @ProfitAmount_SUM <> @ProfitAmount
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Total profit amount in the transactions does not equal to the profit amount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع قيمة الارباح في الحركات لا يساوي قيمة الربح'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		IF @SalesAmount <> @SalesAmount_SUM
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Total sales amount in the transactions does not equal to the sales amount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع قيمة المبيعات في الحركات لا يساوي قيمة المبيعات'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		IF @InvestmentAmount_SUM <> @InvestmentAmount
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Total investment amount in the transactions does not equal to the investment amount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع قيمة الاستثمار في الحركات لا يساوي قيمة الاستثمار'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

	END
	ELSE 
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be calculated'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون محسوبة'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

END




-- SQL_STORED_PROCEDURE InvestmentStatementRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentStatementRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE
	DECLARE	@InvestmentID						INT					DECLARE @InvestorID							INT						
	DECLARE @CurrencyID							VARCHAR(4)
	
	SELECT	@FromDate				= CONVERT(DATE , FromDate	)	, @ToDate				= CONVERT(DATE , ToDate )	,
			@InvestmentID			= InvestmentID					, @CurrencyID			= CurrencyID				
		FROM InvestmentStatementRpt  
	WHERE ID = @ID
	
	UPDATE InvestmentStatementRpt
		SET	InvestmentCode			= (SELECT Code			FROM CustTable	WHERE ID = InvestmentStatementRpt.InvestmentID		)	,
			InvestmentDescriptionEn	= (SELECT DescriptionEn FROM CustTable	WHERE ID = InvestmentStatementRpt.InvestmentID		)	,
			InvestmentDescriptionAr	= (SELECT DescriptionAr FROM CustTable	WHERE ID = InvestmentStatementRpt.InvestmentID		)
	WHERE ID = @ID

	-- Delete Temp Table
	DELETE FROM InvestmentStatementTemp
		WHERE RptID = @ID

	INSERT INTO InvestmentStatementTemp
		(	CompanyID					, RptID								, 
			InvestmentID				, InvestmentDescriptionEn			, InvestmentDescriptionAr			,
			InvestorID					, InvestorDescriptionEn				, InvestorDescriptionAr				, InvestorCode	,
			InvestmentContractID		, InvestmentContractDescriptionEn	, InvestmentContractDescriptionAr	,
			Debit						, Credit							,
			MainCurrencyDebit			, MainCurrencyCredit				,
			DescriptionEn				, DescriptionAr						)
	SELECT
			@CompanyID					, @ID							,
			NULL						, NULL							, NULL									,
			NULL						, NULL							, NULL									, NULL			,
			NULL						, NULL							, NULL									,
			SUM(Debit)					, SUM(Credit)					, 
			SUM(MainCurrencyDebit)		, SUM(MainCurrencyCredit)		,
			'Opening Balance'			, 'رصيد افتتاحي'
		FROM InvestmentJournals IJ
			INNER JOIN InvestmentJournalTrans IJT
				ON IJ.ID	= IJT.InvestmentJournalID
			LEFT JOIN InvestmentTable IT
				ON IT.ID	= IJT.InvestmentID
			LEFT JOIN CustTable	CT
				ON CT.ID	= IJT.InvestorID
			LEFT JOIN InvestmentContracts IC
				ON IC.ID	= IJT.InvestmentContractID
	WHERE IJT.InvestorID	= ISNULL(@InvestorID, IJT.InvestorID)
	  AND IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
	  AND CONVERT(DATE , VoucherDate)	<= CONVERT(DATE,@FromDate)

	INSERT INTO InvestmentStatementTemp
		(	CompanyID				, RptID								, 
			InvestmentID			, InvestmentDescriptionEn			, InvestmentDescriptionAr			,
			InvestorID				, InvestorDescriptionEn				, InvestorDescriptionAr				, InvestorCode	,
			InvestmentContractID	, InvestmentContractDescriptionEn	, InvestmentContractDescriptionAr	,
			Debit					, Credit							,
			MainCurrencyDebit		, MainCurrencyCredit				,
			DescriptionEn			, DescriptionAr						)
	SELECT
			@CompanyID					, @ID							,
			IJT.InvestmentID			, IT.DescriptionEn				, IT.DescriptionAr					,
			IJT.InvestorID				, CT.DescriptionEn				, CT.DescriptionAr					, CT.Code		,			
			IJT.InvestmentContractID	, IC.DescriptionEn				, IC.DescriptionAr					,
			Debit						, Credit						, 
			MainCurrencyDebit			, MainCurrencyCredit			,
			IJT.DescriptionEn			, IJT.DescriptionAr
		FROM InvestmentJournals IJ
			INNER JOIN InvestmentJournalTrans IJT
				ON IJ.ID	= IJT.InvestmentJournalID
			LEFT JOIN InvestmentTable IT
				ON IT.ID	= IJT.InvestmentID
			LEFT JOIN CustTable	CT
				ON CT.ID	= IJT.InvestorID
			LEFT JOIN InvestmentContracts IC
				ON IC.ID	= IJT.InvestmentContractID
	WHERE IJT.InvestorID	= ISNULL(@InvestorID, IJT.InvestorID)
	  AND IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
	  AND CONVERT(DATE , VoucherDate)	>= CONVERT(DATE,@FromDate)
	  AND CONVERT(DATE , VoucherDate)	<= CONVERT(DATE,@ToDate )
END




-- SQL_STORED_PROCEDURE InvestmentStatementRpt_Create_TAWI




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentStatementRpt_Create_TAWI] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE
	DECLARE	@InvestmentID						INT					DECLARE @InvestorID							INT						
	DECLARE @CurrencyID							VARCHAR(4)
	
	DECLARE	@Companies							VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(250)		DECLARE @CompaniesDescriptionAr				VARCHAR(250)

	DECLARE	@Temp_SqlCommand					VARCHAR(MAX)		

	
	SELECT	--@Companies		= Companies						,
			@FromDate		= CONVERT(DATE , FromDate	)	, 
			@ToDate			= CONVERT(DATE , ToDate )		, 
			@CurrencyID		= CurrencyID					,
			@InvestmentID	= InvestmentID
		FROM InvestmentStatementRpt  
	WHERE ID = @ID
	
	--### @Companies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(10) , ID)
	   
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

	UPDATE InvestmentStatementRpt
		SET	CompanyID						= @CompanyID																								,
			--CompaniesDescriptionEn			= @CompaniesDescriptionEn																					,
			--CompaniesDescriptionAr			= @CompaniesDescriptionAr																					,
			InvestmentDescriptionAr			= (SELECT DescriptionAr FROM InvestmentTable				WHERE ID = InvestmentStatementRpt.InvestmentID)	,
			InvestmentDescriptionEn			= (SELECT DescriptionEn FROM InvestmentTable				WHERE ID = InvestmentStatementRpt.InvestmentID)	
		WHERE ID = @ID

	-- Delete Temp Table
	DELETE FROM InvestmentStatementTemp
		WHERE RptID = @ID

	BEGIN
		DECLARE @SqlCommand		VARCHAR(MAX)
		DECLARE	@DimensionID	VARCHAR(50)

		DECLARE	@DimID			VARCHAR(50)
		DECLARE	@DimData		VARCHAR(50)

		CREATE TABLE #DimensionRange(DimID VARCHAR(50) , DimData INT)

		DECLARE DimensionTable CURSOR FOR
			SELECT ID
				FROM DimensionTable

		OPEN DimensionTable
		FETCH NEXT FROM DimensionTable INTO  @DimensionID

		WHILE @@FETCH_STATUS = 0
		BEGIN
		
			SET @SqlCommand = 'INSERT INTO #DimensionRange(DimID , DimData) VALUES ( ''' + @DimensionID + ''' , 
									(SELECT ' + @DimensionID +' FROM Dimensions ' + 
										' WHERE LinkedTable = ''InvestmentStatementRpt''' +
											+ ' AND LinkedRecordID = ' + CONVERT(VARCHAR(10) , @ID) + ' ))'
			EXECUTE (@SqlCommand)		

			FETCH NEXT FROM DimensionTable INTO  @DimensionID
	
END

		CLOSE DimensionTable
		DEALLOCATE  DimensionTable

		DELETE #DimensionRange WHERE DimData IS NULL

		SET @SqlCommand = ''

		DECLARE DimensionRange CURSOR FOR
			SELECT DimID , CONVERT(VARCHAR(50) , DimData)
				FROM #DimensionRange

		OPEN DimensionRange
		FETCH NEXT FROM DimensionRange INTO @DimID , @DimData

		WHILE @@FETCH_STATUS = 0
		BEGIN
		
			SET @SqlCommand = @SqlCommand + ' AND Dimensions.' + @DimID + ' = ' + @DimData

			FETCH NEXT FROM DimensionRange INTO @DimID , @DimData
	
		END

		CLOSE DimensionRange
		DEALLOCATE  DimensionRange

		DROP TABLE #DimensionRange
	END

	--SELECT	AccountJournalTrans.*															,
	--				(SELECT DescriptionEn 
	--					FROM CustTable	
	--				WHERE ID = InvestmentJournalTrans.InvestorID) AS InvestorDescription		,
	--				InvestmentJournalTrans.InvestorID AS InvestorID									
	--			INTO #TempAccountJournals_Trans_O1 FROM  AccountJournalTrans															
	--			INNER JOIN InvestmentJournalTrans
	--			ON AccountJournalTrans.ReferenceTableRecordID	=	InvestmentJournalTrans.ID
	--		WHERE	
	--			InvestmentJournalTrans.InvestmentID						= @InvestmentID
	--			AND	AccountJournalTrans.AccountID						= InvestmentJournalTrans.InvestorID 
	--			AND	AccountJournalTrans.AccountTypeID					= 'Customer'
	--			AND AccountJournalTrans.ReferenceTableName				IN('InvestmentJournalTrans')
	--			AND AccountJournalTrans.AccountID						= ISNULL(InvestmentJournalTrans.InvestorID	, AccountJournalTrans.AccountID)
	--			AND AccountJournalTrans.CurrencyID						= ISNULL(@CurrencyID	, AccountJournalTrans.CurrencyID)
	--			AND CONVERT(DATE , AccountJournalTrans.TransDate)		< @FromDate
--AND(@CompaniesISNULL
	--				OR TransCompanyID			IN (SELECT CompanyID FROM #Companies))
	--			AND	exists(SELECT InvestorID 
	--						FROM InvestmentContracts 
	--						WHERE	InvestmentID = @InvestmentID
	--							AND AccountJournalTrans.AccountID		= ISNULL(InvestmentJournalTrans.InvestorID , InvestorID) 
	--							AND AccountJournalTrans.AccountTypeID	= 'Customer') 

	SELECT * INTO #TempAccountJournals_Trans_O1
		FROM AccountJournals_Trans
	WHERE AccountTypeID						= 'Investment'
	  AND AccountID				= ISNULL(@InvestmentID, AccountID)
		  --AND JournalStatusID				= ISNULL(@JournalStatusID		, JournalStatusID										)
		  --AND CustPostingProfileID			= ISNULL(@InvestPostingProfile	, CustPostingProfileID									)
	  AND CurrencyID_T					= ISNULL(@CurrencyID			, CurrencyID_T											)
	--AND ISNULL(Reversed	, 0 )		BETWEEN 0 AND @ExcludeReversed
	--AND InterCompanyTrans				BETWEEN 0 AND @InterCompanyTrans
	  AND CONVERT(DATE , VoucherDate)	< @FromDate
AND(@Companies IS NULL
		  OR TransCompanyID			IN (SELECT CompanyID FROM #Companies))

	SET @Temp_SqlCommand = 
		'INSERT INTO InvestmentStatementTemp ' +
		'(	VoucherID				, AccountJournalTransID		, TransDate		, InvestorID	, DescriptionAr			, DescriptionEn		, '	+
		'	CustPostingProfileID	, LedgerID					, Debit			, Credit		, CurrencyID			, ExchangeRate			, MainCurrencyID	, '	+
		'	MainCurrencyDebit		, MainCurrencyCredit		, Temp			, RptID			, CompanyID ) '									+
		'SELECT '																												+
		'	NULL					, NULL						, NULL			, AccountID		, ''الرصيد الافتاحي''	, ''Opining Balanc'', ' +  
		'	CustPostingProfileID	, NULL						, SUM(Debit)	, SUM(Credit)	, NULL								, 0						, NULL				, ' +
		'	SUM(MainCurrencyDebit)	, SUM(MainCurrencyCredit)	, 0				,' + CONVERT(VARCHAR, @ID)		+ ' , ' + CONVERT(VARCHAR, @CompanyID)				+
		'	FROM #TempAccountJournals_Trans_O1 ' +
				' LEFT OUTER JOIN Dimensions ON #TempAccountJournals_Trans_O1.ID = Dimensions.LinkedRecordID '	+
					'	AND ISNULL(Dimensions.LinkedTable , ''X'') = ''AccountJournalTrans'''					+
		' WHERE 1 = 1 ' + @SqlCommand +
		' GROUP BY AccountID , CustPostingProfileID '
	EXECUTE (@Temp_SqlCommand)

	DROP TABLE #TempAccountJournals_Trans_O1	

	--SELECT	AccountJournalTrans.*													,
	--				(SELECT DescriptionEn 
	--					FROM CustTable	
	--				WHERE ID = InvestmentJournalTrans.InvestorID) AS InvestorDescription		,
	--				InvestmentJournalTrans.InvestorID AS InvestorID									
	--			INTO #TempAccountJournals_Trans_O2 FROM  AccountJournalTrans															
	--			INNER JOIN InvestmentJournalTrans
	--			ON AccountJournalTrans.ReferenceTableRecordID	=	InvestmentJournalTrans.ID
	--		WHERE	
	--			InvestmentJournalTrans.InvestmentID						= @InvestmentID
	--			AND	AccountJournalTrans.AccountID						= InvestmentJournalTrans.InvestorID 
	--			AND	AccountJournalTrans.AccountTypeID					= 'Customer'
	--			AND AccountJournalTrans.ReferenceTableName				IN('InvestmentJournalTrans')
	--			AND AccountJournalTrans.AccountID						= ISNULL(InvestmentJournalTrans.InvestorID	, AccountJournalTrans.AccountID)
	--			AND AccountJournalTrans.CurrencyID						= ISNULL(@CurrencyID	, AccountJournalTrans.CurrencyID)
	--			AND CONVERT(DATE , AccountJournalTrans.TransDate)		>= @FromDate 
	--			AND CONVERT(DATE , AccountJournalTrans.TransDate)		<= @ToDate
	--			AND (@Companies IS NULL
	--				OR TransCompanyID			IN (SELECT CompanyID FROM #Companies))
	--			AND	exists(SELECT InvestorID 
	--						FROM InvestmentContracts 
	--						WHERE	InvestmentID = @InvestmentID
	--							AND AccountJournalTrans.AccountID		= ISNULL(InvestmentJournalTrans.InvestorID , InvestorID) 
	--							AND AccountJournalTrans.AccountTypeID	= 'Customer') 

	SELECT * INTO #TempAccountJournals_Trans_O2
		FROM  AccountJournals_Trans
	WHERE AccountTypeID						= 'Investment'
	  AND AccountID							= ISNULL(@InvestmentID, AccountID)
	  	  --AND JournalStatusID				= ISNULL(@JournalStatusID		, JournalStatusID										)
		  --AND CustPostingProfileID			= ISNULL(@InvestPostingProfile	, CustPostingProfileID									)
	 -- AND CurrencyID_T					= ISNULL(@CurrencyID			, CurrencyID_T											)
	--AND ISNULL(Reversed	, 0 )		BETWEEN 0 AND @ExcludeReversed
	--AND InterCompanyTrans				BETWEEN 0 AND @InterCompanyTrans
	  AND CONVERT(DATE , VoucherDate)	>= @FromDate
	  AND CONVERT(DATE , VoucherDate)	<= @ToDate
	  AND (@Companies IS NULL
		  OR TransCompanyID			IN (SELECT CompanyID FROM #Companies))

	SET @Temp_SqlCommand = 
		'INSERT INTO InvestmentStatementTemp ' +
		'(	VoucherID				, AccountJournalTransID				, TransDate		, InvestorID	, DescriptionAr		, DescriptionEn		, '	+
		'	CustPostingProfileID	, LedgerID							, Debit			, Credit		, CurrencyID		, ExchangeRate		, MainCurrencyID	, '	+
		'	MainCurrencyDebit		, MainCurrencyCredit				, Temp			, RptID								, CompanyID ) '								+
		'SELECT '																																					+
		'	VoucherID				, #TempAccountJournals_Trans_O2.ID	, VoucherDate	, AccountID		, DescriptionAr_T	, DescriptionEn_T	, ' +
		'	CustPostingProfileID	, LedgerAccountID					, Debit			, Credit		, CurrencyID_T		, ExchangeRate		, MainCurrencyID	, ' +
		'	MainCurrencyDebit		, MainCurrencyCredit				, 1				, ' + CONVERT(VARCHAR, @ID)						+ '	, TransCompanyID'		+
		'	FROM #TempAccountJournals_Trans_O2  ' + 
					' LEFT OUTER JOIN Dimensions ON #TempAccountJournals_Trans_O2.ID = Dimensions.LinkedRecordID  '	+ 
						'AND ISNULL(Dimensions.LinkedTable , ''X'') = ''AccountJournalTrans'''						+ 
		' WHERE 1 = 1 ' + @SqlCommand 
			
	EXECUTE (@Temp_SqlCommand)
	
	DROP TABLE #TempAccountJournals_Trans_O2
END




-- SQL_STORED_PROCEDURE InvestmentSummaryRpt_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentSummaryRpt_Create]
	@MenuID	INT	, @ID	INT, @CompanyID	INT, @UserID	INT, @LanguageID	INT 
AS
BEGIN
	
	DECLARE	@InvestmentID			INT			DECLARE @PeriodRangeID		VARCHAR(50)	
	DECLARE	@ToDate					DATE		DECLARE	@FromDate			DATE

	DECLARE	@SqlStatement			NVARCHAR(MAX)

	SELECT	@InvestmentID	= InvestmentID			, 
			@PeriodRangeID	= PeriodRangeID			,
			@FromDate		= FromDate				,
			@ToDate			= ToDate
		FROM InvestmentSummaryRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	DELETE FROM InvestmentSummaryTemp
		WHERE RptID	= @ID
	
	--Opening Balance
	BEGIN
		--Transactions For Each Investor
		SELECT	AJT.Debit									, AJT.Credit									,
				AJT.MainCurrencyDebit						, AJT.MainCurrencyCredit						, 
				AJT.AccountID AS InvestorID					, 
				CT.DescriptionEn AS InvestorDescriptionEn	, CT.DescriptionAr AS InvestorDescriptionAr		,
				IJT.InvestmentID							, 
				IT.DescriptionEn AS InvestmentDescriptionEn	, IT.DescriptionAr AS InvestmentDescriptionAr	,
				AJT.DescriptionEn AS DescriptionEn			, AJT.DescriptionAr AS DescriptionAr			,
				AJT.ReferenceTransTypeID INTO #InvestorsTransactions
			FROM AccountJournals_Trans AJT
				INNER JOIN InvestmentJournals IJ
					ON IJ.LedgerVoucherID	= AJT.VoucherID
				INNER JOIN InvestmentJournalTrans IJT
					ON IJ.ID				= IJT.InvestmentJournalID
					AND IJT.ID				= AJT.ReferenceTableRecordID
				LEFT JOIN InvestmentTable IT
					ON IT.ID				= IJT.InvestmentID
				LEFT JOIN CustTable CT
					ON CT.ID				= IJT.InvestorID
		WHERE AJT.AccountTypeID				= 'Customer'
		  AND IJT.InvestmentID				= ISNULL(@InvestmentID, IJT.InvestmentID)
		  AND AJT.VoucherDate				< @FromDate
		  AND IJT.ReferenceTransTypeID		IS NULL
		  AND IJT.InvestorID				IS NOT NULL
		  AND IJ.InvestmentJournalStatusID	= 'Approved'

		--Profit And Sales And Commission
		SELECT	Debit										, MainCurrencyDebit								, 
				Credit										, MainCurrencyCredit							, 
				ReferenceTransTypeID						, 
				IJT.InvestmentID							,
				IT.DescriptionEn AS InvestmentDescriptionEn	, IT.DescriptionAr AS InvestmentDescriptionAr	, 
				IJT.InvestorID								,
				CT.DescriptionEn AS InvestorDescriptionEn	, CT.DescriptionAr AS InvestorDescriptionAr		,
				IJT.DescriptionEn AS DescriptionEn			, IJT.DescriptionAr AS DescriptionAr INTO #ProfitSalesCommissions
			FROM InvestmentJournals IJ
				INNER JOIN InvestmentJournalTrans IJT
					ON IJ.ID	= IJT.InvestmentJournalID
				LEFT JOIN InvestmentTable IT
					ON IT.ID	= IJT.InvestmentID
				LEFT JOIN CustTable CT
					ON CT.ID	= IJT.InvestorID
		WHERE IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
		  AND IJ.VoucherDate	< @FromDate
		  AND ReferenceTransTypeID IS NOT NULL
	END
	--Opening Balance

	SET @SqlStatement	= ''

	SET @SqlStatement	=	'INSERT INTO InvestmentSummaryTemp '																		+ 
							'(	RptID						, CompanyID									, '								+
							'	InvestmentID				, InvestmentDescriptionEn					, InvestmentDescriptionAr	,'	+								
							'	InvestorID					, InvestorDescriptionEn						, InvestorDescriptionAr		,'	+
							'	Debit						, Credit									, ProfitAmount				,'	+
							'	SalesAmount					, CommissionAmount							, Temp						,'	+
							'	DescriptionEn				, DescriptionAr '															+
							')'																											+
							'SELECT	'																									+
							CONVERT(VARCHAR(50), @ID)	+ '	, '	+ CONVERT(VARCHAR(50), @CompanyID)	+ '	, '								+
							'	NULL						, NULL										, NULL						,'	+
							'	InvestorID					, NULL										, NULL						,'	+
							'	SUM(MainCurrencyDebit)		, SUM(MainCurrencyCredit)					, 0							,'	+
							'	0							, 0											, 1							,'	+
							'''Opening Balance''			, ''الرصيد الافتاحي'''														+
							'	FROM #InvestorsTransactions'																			+
							' GROUP BY InvestorID'
	
	EXECUTE (@SqlStatement)

	SET @SqlStatement	= ''

	SET @SqlStatement	=	'INSERT INTO InvestmentSummaryTemp '																		+ 
							'(	RptID						, CompanyID									, '								+
							'	InvestmentID				, InvestmentDescriptionEn					, InvestmentDescriptionAr	,'	+								
							'	InvestorID					, InvestorDescriptionEn						, InvestorDescriptionAr		,'	+
							'	Debit						, Credit									, ProfitAmount				,'	+
							'	SalesAmount					, CommissionAmount							, Temp						,'	+
							'	DescriptionEn				, DescriptionAr '															+
							')'																											+
							'SELECT	'																									+
							CONVERT(VARCHAR(50), @ID)	+ '	, '	+ CONVERT(VARCHAR(50), @CompanyID)	+ '	, '								+
							'	NULL						, NULL										, NULL						,'	+
							'	InvestorID					, NULL										, NULL						,'	+
							'	0							, 0											, SUM(MainCurrencyDebit)	,'	+
							'	SUM(MainCurrencyDebit)		, SUM(MainCurrencyCredit)					, 1							,'	+
							'''Opening Balance''			, ''الرصيد الافتاحي'''														+
							'	FROM #ProfitSalesCommissions'																			+
							' GROUP BY InvestorID, ReferenceTransTypeID'
	
	EXECUTE (@SqlStatement)

	--Normal Transactions
	BEGIN
		--Transactions For Each Investor
		SELECT	AJT.Debit									, AJT.Credit									,
				AJT.MainCurrencyDebit						, AJT.MainCurrencyCredit						, 
				AJT.AccountID AS InvestorID					, 
				CT.DescriptionEn AS InvestorDescriptionEn	, CT.DescriptionAr AS InvestorDescriptionAr		,
				IJT.InvestmentID							, 
				IT.DescriptionEn AS InvestmentDescriptionEn	, IT.DescriptionAr AS InvestmentDescriptionAr	,
				AJT.DescriptionEn AS DescriptionEn			, AJT.DescriptionAr AS DescriptionAr			,
				AJT.ReferenceTransTypeID INTO #InvestorsTransactions2
			FROM AccountJournals_Trans AJT
				INNER JOIN InvestmentJournals IJ
					ON IJ.LedgerVoucherID	= AJT.VoucherID
				INNER JOIN InvestmentJournalTrans IJT
					ON IJ.ID				= IJT.InvestmentJournalID
					AND IJT.ID				= AJT.ReferenceTableRecordID
				LEFT JOIN InvestmentTable IT
					ON IT.ID				= IJT.InvestmentID
				LEFT JOIN CustTable CT
					ON CT.ID				= IJT.InvestorID
		WHERE AJT.AccountTypeID				= 'Customer'
		  AND IJT.InvestmentID				= ISNULL(@InvestmentID, IJT.InvestmentID)
		  AND AJT.VoucherDate				>= @FromDate
		  AND AJT.VoucherDate				<= @ToDate
		  AND IJT.ReferenceTransTypeID		IS NULL
		  AND IJT.InvestorID				IS NOT NULL
		  AND IJ.InvestmentJournalStatusID	= 'Approved'

		--Profit And Sales And Commission
		SELECT	Debit										, MainCurrencyDebit								, 
				Credit										, MainCurrencyCredit							, 
				ReferenceTransTypeID						, 
				IJT.InvestmentID							,
				IT.DescriptionEn AS InvestmentDescriptionEn	, IT.DescriptionAr AS InvestmentDescriptionAr	, 
				IJT.InvestorID								,
				CT.DescriptionEn AS InvestorDescriptionEn	, CT.DescriptionAr AS InvestorDescriptionAr		,
				IJT.DescriptionEn							, IJT.DescriptionAr INTO #ProfitSalesCommissions2
			FROM InvestmentJournals IJ
				INNER JOIN InvestmentJournalTrans IJT
					ON IJ.ID	= IJT.InvestmentJournalID
				LEFT JOIN InvestmentTable IT
					ON IT.ID	= IJT.InvestmentID
				LEFT JOIN CustTable CT
					ON CT.ID	= IJT.InvestorID
		WHERE IJT.InvestmentID	= ISNULL(@InvestmentID, IJT.InvestmentID)
		  AND IJ.VoucherDate	>= @FromDate
		  AND IJ.VoucherDate	<= @ToDate
		  AND ReferenceTransTypeID IS NOT NULL

	END
	--Normal Transactions

	SET @SqlStatement	= ''

	SET @SqlStatement	=	'INSERT INTO InvestmentSummaryTemp '																		+ 
							'(	RptID						, CompanyID									, '								+
							'	InvestmentID				, InvestmentDescriptionEn					, InvestmentDescriptionAr	,'	+								
							'	InvestorID					, InvestorDescriptionEn						, InvestorDescriptionAr		,'	+
							'	Debit						, Credit									, ProfitAmount				,'	+
							'	SalesAmount					, CommissionAmount							, Temp						,'	+
							'	DescriptionEn				, DescriptionAr '															+
							')'																											+
							'SELECT	'																									+
							CONVERT(VARCHAR(50), @ID)	+ '	, '	+ CONVERT(VARCHAR(50), @CompanyID)	+ '	, '								+
							'	InvestmentID				, InvestmentDescriptionEn					, InvestmentDescriptionAr	,'	+
							'	InvestorID					, InvestorDescriptionEn						, InvestorDescriptionAr		,'	+
							'	MainCurrencyDebit			, MainCurrencyCredit						, 0							,'	+
							'	0							, 0											, 1							,'	+
							'	DescriptionEn				, DescriptionAr'															+
							'	FROM #InvestorsTransactions2'																			
	
	EXECUTE (@SqlStatement)

	SET @SqlStatement	= ''

	SET @SqlStatement	=	'INSERT INTO InvestmentSummaryTemp '																						+ 
							'(	RptID									, CompanyID									, '												+
							'	InvestmentID							, InvestmentDescriptionEn					, InvestmentDescriptionAr					,'	+								
							'	InvestorID								, InvestorDescriptionEn						, InvestorDescriptionAr						,'	+
							'	Debit									, Credit									, ProfitAmount								,'	+
							'	SalesAmount								, CommissionAmount							, Temp										,'	+
							'	DescriptionEn							, DescriptionAr '																			+
							')'																															+
							'SELECT	'																													+
							CONVERT(VARCHAR(50), @ID)	+ '				, '	+ CONVERT(VARCHAR(50), @CompanyID)	+ '	, '												+
							'	InvestmentID							, InvestmentDescriptionEn					, InvestmentDescriptionAr					,'	+
							'	InvestorID								, InvestorDescriptionEn						, InvestorDescriptionAr						,'	+
							'	0										, 0											, MainCurrencyDebit - MainCurrencyCredit	,'	+
							'	MainCurrencyDebit - MainCurrencyCredit	, MainCurrencyDebit - MainCurrencyCredit	, 1											,'	+
							'	DescriptionEn							, DescriptionAr'																			+
							'	FROM #ProfitSalesCommissions2'										
	
	EXECUTE (@SqlStatement)

	INSERT INTO InvestmentSummaryTemp
	(	RptID						, CompanyID									,  								
		InvestmentID				, InvestmentDescriptionEn					, InvestmentDescriptionAr	, 									
		InvestorID					, InvestorDescriptionEn						, InvestorDescriptionAr		, 	
		Debit						, Credit									, ProfitAmount				, 	
		SalesAmount					, CommissionAmount							, 
		Temp						, DescriptionEn								, DescriptionAr  															
	)	
	SELECT	
		@ID							, @CompanyID								,	
		InvestmentID				, NULL										, NULL						,
		InvestorID					, NULL										, NULL						,
		(
			SELECT SUM(Debit) 
				FROM #InvestorsTransactions2 IT2
			WHERE InvestorID			= IST.InvestorID
			  AND InvestmentID			= IST.InvestmentID
			  AND ReferenceTransTypeID	= NULL
		) AS Debit					,
		(
			SELECT SUM(Credit)
				FROM #InvestorsTransactions2 IT2
			WHERE InvestorID	= IST.InvestorID
			  AND InvestmentID	= IST.InvestmentID
		) AS Credit					,
		(
			SELECT SUM(Debit) - SUM(Credit)
				FROM #ProfitSalesCommissions2 IT2
			WHERE InvestorID			= IST.InvestorID
			  AND InvestmentID			= IST.InvestmentID
			  AND ReferenceTransTypeID	= 'ProfitDistribution'
		) AS ProfitAmount			,
		(
			SELECT SUM(Debit) - SUM(Credit)
				FROM #ProfitSalesCommissions2 IT2
			WHERE InvestorID			= IST.InvestorID
			  AND InvestmentID			= IST.InvestmentID
			  AND ReferenceTransTypeID	= 'Sales'
		) AS SalesAmount			,
		(
			SELECT SUM(Debit) - SUM(Credit)
				FROM #ProfitSalesCommissions2 IT2
			WHERE InvestorID			= IST.InvestorID
			  AND InvestmentID			= IST.InvestmentID
			  AND ReferenceTransTypeID	= 'Commission'
		) AS CommissionAmount		,
		0							, NULL									, NULL 
		FROM InvestmentSummaryTemp IST	
	WHERE RptID	= @ID	
	GROUP BY InvestmentID	, InvestorID	
					
	DELETE FROM InvestmentSummaryTemp 
	WHERE Temp = 1

	UPDATE IST
		SET InvestmentDescriptionEn	= IT.DescriptionEn	,
			InvestmentDescriptionAr	= IT.DescriptionAr	,
			InvestorDescriptionEn	= CT.DescriptionEn	,
			InvestorDescriptionAr	= CT.DescriptionAr
		FROM InvestmentSummaryTemp IST
			LEFT JOIN InvestmentTable IT
				ON IT.ID	= IST.InvestmentID
			LEFT JOIN CustTable	CT
				ON CT.ID	= IST.InvestorID
	WHERE RptID	= @ID

	--INSERT INTO InvestmentSummaryTemp
	--(
	--	RptID					, CompanyID					, InvestmentID				, 
	--	InvestmentDescriptionEn	, InvestmentDescriptionAr	,
	--	InvestorID				, InvestorDescriptionEn		, InvestorDescriptionAr		,
	--	Debit					, Credit					, ProfitAmount				,
	--	SalesAmount				, CommissionAmount			, Temp						,
	--	DescriptionEn			, DescriptionAr 
	--)
	--SELECT
	--	@ID						, @CompanyID				, InvestmentID				,
	--	InvestmentDescriptionEn	, InvestmentDescriptionAr	, 
	--	AccountID				, InvestorDescriptionEn		, InvestorDescriptionAr		,
	--	MainCurrencyDebit		, MainCurrencyCredit		, 0							,
	--	0						, 0							, 1							,
	--	'Opening Balance'		, 'رصيد افتتاحي'
	--	FROM #InvestorsTransactions

	DROP TABLE #InvestorsTransactions
	DROP TABLE #ProfitSalesCommissions
	DROP TABLE #InvestorsTransactions2
	DROP TABLE #ProfitSalesCommissions2

END



-- SQL_STORED_PROCEDURE InvestmentTable_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentTable_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	--Declaration
	BEGIN
		DECLARE	@InvestmentCode					VARCHAR(50)			DECLARE	@InvestmentDate				DATE
		DECLARE	@InvestmentStatusID				VARCHAR(50)			DECLARE	@InvestmentValue			DECIMAL(18,6)
		DECLARE	@MainCurrencyInvestmentValue	DECIMAL(18,6)		DECLARE	@CurrencyID					VARCHAR(4)
	
		DECLARE	@MainCurrencyID					VARCHAR(4)			DECLARE	@ExchangeRate				DECIMAL(18,6)
				

		DECLARE	@InvestmentSeqID				INT

		DECLARE	@ErrorMessage				VARCHAR(255)
	END

	--Select Statement
	BEGIN

		SELECT	@InvestmentDate					= InvestmentDate				,	
				@InvestmentStatusID				= InvestmentStatusID			, 
				@CurrencyID						= CurrencyID					,
				@InvestmentValue				= InvestmentAmount				, 
				@MainCurrencyInvestmentValue	= MainCurrencyInvestmentAmount	,
				@MainCurrencyID					= MainCurrencyID				,
				@InvestmentCode					= Code
			FROM InvestmentTable
		WHERE ID = @ID
	END
	
	IF @InvestmentStatusID = 'Created'
	BEGIN

		IF @InvestmentCode = '****'
		BEGIN
			
			SELECT @InvestmentSeqID = InvestmentSeqID 
				FROM InvestmentParameter
			WHERE ID = 1
			
			IF 	@InvestmentSeqID IS NULL
			BEGIN
				--
				SET @ErrorMessage = '$Investment-0001$' --Investment Sequance ID Is Not Defined In the investment Parameter
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			
			EXECUTE SysSequences_GenerateSequence	@InvestmentSeqID			,
													@CompanyID					, @InvestmentDate		, 
													@InvestmentCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			-- Update InvestmentTable
			UPDATE InvestmentTable
				SET Code	= @InvestmentCode
			WHERE ID = @ID
		END

			--### ### ### Currency ### ### ### 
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @InvestmentDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
		END

		--### ### ### Currency ### ### ### 

		SET @MainCurrencyInvestmentValue	= @InvestmentValue * @ExchangeRate
		SET @MainCurrencyInvestmentValue	= DBO.Currency_GetRoundedValue(@MainCurrencyInvestmentValue , @MainCurrencyID , -1)

		--Code added by Nader Qanadilo
		SET @ErrorMessage = DBO.AccountCode_CheckDuplicat ('InvestmentTable' , @ID	, @InvestmentCode	, @CompanyID	, @UserID	, @LanguageID)

		IF @ErrorMessage <> 'OK'
		BEGIN	
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END
			
		UPDATE InvestmentTable
			SET	MainCurrencyInvestmentAmount	= @MainCurrencyInvestmentValue	,
				ExchangeRate					= @ExchangeRate
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE InvestmentTable_FinalApprove



-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentTable_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Decleration
	BEGIN
		DECLARE	@InvestmentDate				DATE				DECLARE	@InvestmentStatusID			VARCHAR(50)					

		DECLARE	@ErrorMessage				VARCHAR(255)
	END
	--Decleration

	--Select Statement
	BEGIN
		SELECT	
				@InvestmentDate		= InvestmentDate		,	
				@InvestmentStatusID	= InvestmentStatusID	
			FROM InvestmentTable
		WHERE ID = @ID
	END

	IF @InvestmentStatusID	= 'Created'
	BEGIN
		--Validations
		BEGIN

			IF @InvestmentDate > CONVERT(DATE , GETDATE())
			BEGIN
				
				SET @ErrorMessage = '$Date-1$' --Date must not be higher than todays date
				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END

		END
		--Validations

		UPDATE	InvestmentTable
			SET	InvestmentStatusID	= 'Active'		,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		SET @ErrorMessage = '$Status-1$' --Status must be created
		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN
	END

END




-- SQL_STORED_PROCEDURE InvestmentTable_Reject



-- =============================================
-- Author:		<Nader,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[InvestmentTable_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Declaration
	BEGIN
		DECLARE	@InvestmentStatusID			VARCHAR(50)	
	
		DECLARE	@ErrorMessage				NVARCHAR(255)
	END
	--Declaration
			
	--Select Statement
	BEGIN
		SELECT	@InvestmentStatusID	=	InvestmentStatusID		
			FROM InvestmentTable
		WHERE ID = @ID
	END
	--Select Statement
	
	IF(@InvestmentStatusID = 'Created') 
	BEGIN
		UPDATE	InvestmentTable
			SET	InvestmentStatusID	=	'InActive'	
		WHERE ID = @ID
	END
	ELSE
	BEGIN
		SET @ErrorMessage = '$Status-1$' --Status must be created
		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN
	END
END



