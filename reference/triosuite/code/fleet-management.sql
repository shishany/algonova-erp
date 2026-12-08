-- SQL_STORED_PROCEDURE FleetBooking_ClearTrans

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetBooking_ClearTrans]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @BookingID						INT					DECLARE	@BookingCode					VARCHAR(50)
	DECLARE	@BookingStatusID				VARCHAR(50)			DECLARE @FleetBookingSeqID				INT	
	DECLARE @BookingDate					DATE				DECLARE @BookingTemplateID				INT

	DECLARE	@TransID						INT
	DECLARE @TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@BookingID				= ID			, @BookingStatusID		= BookingStatusID	, 
			@BookingCode			= Code			, @BookingDate			= BookingDate		,
			@BookingTemplateID		= BookingTemplateID
		FROM FleetBooking
	WHERE ID = @ID
	
	IF @BookingStatusID IN ('Invoiced' , 'Invoiced_Fetched')
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' This Booking is under Invoice' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هذا الحجز تحت الفاتورة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @BookingStatusID = 'Created'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = Count(ID)
			FROM FleetBookingTrans
		WHERE BookingID = @ID

		IF ISNULL(@TransCount ,0 ) > 0 
		BEGIN
			
			DELETE FROM FleetBookingVehicleDriverTransDetails
				WHERE BookingID = @ID

			DELETE FROM FleetBookingVehicleDriverTrans
				WHERE BookingID = @ID

			DELETE FROM FleetBookingVehicleDrivers
				WHERE BookingID = @ID

			DELETE FROM FleetBookingVehicleTrans
				WHERE BookingID = @ID

			DELETE FROM FleetBookingVehicles
				WHERE BookingID = @ID

			DELETE FROM FleetBookingTrans
				WHERE BookingID = @ID
		END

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




-- SQL_STORED_PROCEDURE FleetBooking_Confirm

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetBooking_Confirm] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @BookingID						INT					DECLARE	@BookingCode					VARCHAR(50)
	DECLARE	@BookingStatusID				VARCHAR(50)			DECLARE @BookingDate					DATE
	DECLARE @FleetBookingSeqID				INT	

	DECLARE @TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@BookingID				= ID			, @BookingStatusID		= BookingStatusID	, 
			@BookingCode			= Code			, @BookingDate			= BookingDate
		FROM FleetBooking
	WHERE ID = @ID

	IF @BookingStatusID = 'Created'
	BEGIN
		
		IF ISNULL(@BookingCode , '') = ''
		BEGIN
			
			SELECT @FleetBookingSeqID = FleetBookingSeqID 
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetBookingSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Booking Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم الحجوزات غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@FleetBookingSeqID		,
													@CompanyID				, @BookingDate			, 
													@BookingCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE FleetBooking
				SET Code = @BookingCode
			WHERE ID = @ID

		END

		UPDATE FleetBooking 
			SET BookingStatusID = 'Confirmed'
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




-- SQL_STORED_PROCEDURE FleetBooking_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetBooking_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @BookingID						INT					DECLARE	@BookingCode					VARCHAR(50)
	DECLARE	@BookingStatusID				VARCHAR(50)			DECLARE @FleetBookingSeqID				INT	
	DECLARE @BookingDate					DATE				DECLARE @BookingTemplateID				INT

	DECLARE	@TransID						INT					DECLARE @BookingDate_Temp				DATE
	DECLARE	@Seq							INT

	DECLARE @TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@BookingID				= ID				, @BookingStatusID		= BookingStatusID	, 
			@BookingCode			= Code				, @BookingDate			= BookingDate		,
			@BookingTemplateID		= BookingTemplateID
		FROM FleetBooking
	WHERE ID = @ID
	
	IF @BookingStatusID IN ('Invoiced' , 'Invoiced_Fetched')
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' This Booking is under Invoice' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هذا الحجز تحت الفاتورة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @BookingStatusID = 'Created'
	BEGIN

		--IF @BookingCode = '****'
		--BEGIN
					
		--	SELECT @FleetBookingSeqID = FleetBookingSeqID 
		--		FROM FleetParameter
		--	WHERE ID = 1
			
		--	IF 	@FleetBookingSeqID IS NULL
		--	BEGIN
		--		IF @LanguageID = 1
		--			SET @ErrorMessage = 'Fleet Booking Sequence Is Not Defined In Fleet Parameter'
		--		ELSE IF @LanguageID = 2
		--			SET @ErrorMessage = 'تسلسل رقم الحجوزات غير معرف فى متغيرات النقل' 

		--		RAISERROR(@ErrorMessage , 18 , 1)
		--		RETURN
		--	END
			
		--	EXECUTE SysSequences_GenerateSequence	@FleetBookingSeqID		,
		--											@CompanyID				, @BookingDate			, 
		--											@BookingCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
		--	IF @ErrorMessage <> 'OK' 
		--	BEGIN
		--		RAISERROR(@ErrorMessage , 18 , 1)
		--		RETURN
		--	END
			
		--	-- Update SalesContract
		--	UPDATE FleetBooking
		--		SET Code = @BookingCode
		--	WHERE ID = @ID
						
		--END

		SET @TransCount = 0

		SELECT @TransCount = Count(ID)
			FROM FleetBookingTrans
		WHERE BookingID = @ID

		IF ISNULL(@TransCount ,0 ) = 0 AND @BookingTemplateID IS NOT NULL
		BEGIN

			INSERT INTO FleetBookingTrans
				(	CompanyID	, BookingID		, BookingDate	, BookingStartTime	, BookingEndTime	, 
					FromAreaID	, ToArea1ID		, ToArea2ID		, ToArea3ID			, ToArea4ID			, 
					ToArea5ID	, ToArea6ID		, ToArea7ID		, ToArea8ID			,
					CreatedUser	, CreatedDate	, Note
				)
			SELECT	@CompanyID	, @ID			, @BookingDate	, BookingStartTime	, BookingEndTime	, 
					FromAreaID	, ToArea1ID		, ToArea2ID		, ToArea3ID			, ToArea4ID			, 
					ToArea5ID	, ToArea6ID		, ToArea7ID		, ToArea8ID			,
					@UserID		, GETDATE()		, ''
				FROM FleetBookingTemplateDetails
			WHERE BookingTemplateID = @BookingTemplateID

			SET @BookingDate_Temp	= @BookingDate
			SET @Seq				= 0

			DECLARE FleetBookingTrans CURSOR FOR 
				SELECT ID
					FROM FleetBookingTrans
						WHERE BookingID = @ID

			OPEN FleetBookingTrans 

			FETCH NEXT FROM FleetBookingTrans INTO @TransID
		
			WHILE @@FETCH_STATUS = 0 
			BEGIN
				
				UPDATE FleetBookingTrans
					SET BookingDate = DATEADD(DAY , @Seq , @BookingDate)
				WHERE ID = @TransID
				
				SET @Seq = @Seq + 1

				FETCH NEXT FROM FleetBookingTrans INTO @TransID
			END
			CLOSE FleetBookingTrans 
			DEALLOCATE FleetBookingTrans

		END

	END

	-- Update FleetBookingTrans 
	DECLARE FleetBookingTrans CURSOR FOR 
		SELECT ID
			FROM FleetBookingTrans
				WHERE BookingID = @ID

	OPEN FleetBookingTrans 

	FETCH NEXT FROM FleetBookingTrans INTO @TransID
		
	WHILE @@FETCH_STATUS = 0 
	BEGIN
					
		EXECUTE FleetBookingTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
		FETCH NEXT FROM FleetBookingTrans INTO @TransID
	END
	CLOSE FleetBookingTrans 
	DEALLOCATE FleetBookingTrans

END




-- SQL_STORED_PROCEDURE FleetBooking_Invoice

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetBooking_Invoice] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @BookingID						INT						DECLARE	@BookingCode					VARCHAR(50)
	DECLARE	@BookingStatusID				VARCHAR(50)				DECLARE @BookingDate					DATE

	DECLARE @CustID							INT						DECLARE @TaxGroupID						INT
	DECLARE @CustPostingProfileID			INT						DECLARE	@PaymentTermID					INT
	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @DescriptionAr					VARCHAR(250)

	DECLARE @FleetInvoiceID					INT						DECLARE @FleetInvoiceCode				VARCHAR(50)
	
	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@BookingID				= ID				, @BookingStatusID		= BookingStatusID	, 
			@BookingCode			= Code				, @BookingDate			= BookingDate		,
			@CustID					= CustID			, @FleetInvoiceID		= FleetInvoiceID	,
			@CurrencyID				= CurrencyID
		FROM FleetBooking
	WHERE ID = @ID

	IF @FleetInvoiceID IS NOT NULL
	BEGIN
		
		SELECT @FleetInvoiceCode = Code 
			FROM FleetInvoices
		WHERE ID = @FleetInvoiceID

		IF @LanguageID = 1
			SET @ErrorMessage = ' There is Invoiced for this Booking - Invoice No. : ' + @FleetInvoiceCode
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' يوجد فاتورة لهذا الحجز - رقم الفاتورة :  ' + @FleetInvoiceCode

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	IF @BookingStatusID = 'Confirmed' 
	BEGIN
		
		SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

		SELECT	@DescriptionEn			= 'Booking Invoice for customer : ' + DescriptionEn	,
				@DescriptionAr			= 'فاتورة حجز للعميل : ' + DescriptionAr			,
				@PaymentTermID			= PaymentTermID		, 
				@CustPostingProfileID	= CustPostingProfileID	,
				@TaxGroupID				= TaxGroupID 
			FROM CustTable
		WHERE ID = @CustID

		INSERT INTO FleetInvoices
			(	CompanyID				, BookingID					, CustID				, PricingRateID					, 
				Code					, FleetInvoiceDate			, FleetInvoiceStatusID	, 
				DescriptionEn			, DescriptionAr				, 
				CustPostingProfileID	, PaymentTermID				, TaxGroupID			, 
				NetTotalBeforeDiscount	, DiscountTotal				, NetTotalAfterDiscount	, 
				TaxAmount				, NetTotalAfterTax			, 
				CurrencyID				, MainCurrencyID			, ExchangeRate			, ExchangeRateManual			,
				MainCurrencyNetTotalAfterDiscount					, MainCurrencyTotalTax	, 
				MainCurrencyNetTotalAfterTax						, ReceiptAmount			, MainCurrencyReceiptAmount		, 
				ReceiptMethodID			, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
				ReceiptAccountCode		, ReceiptAccountID			, 
				ReceiptBankNameID		, ReceiptChequeID			, ReceiptChequeNumber	, ReceiptChequeDate				, 
				CashierID				, CashBookID				, CustContactID			, LedgerVoucherID				, 
				CreatedUser				, CreatedDate				, PostedUser			, PostedDate					, 
				Note					)
		VALUES
			(	@CompanyID				, @ID						, @CustID				, NULL							, 
				'****'					, GETDATE()					, 'Created'				, 
				@DescriptionEn			, @DescriptionAr			, 
				@CustPostingProfileID	, @PaymentTermID			, @TaxGroupID			, 
				0						, 0							, 0						, 
				0						, 0							, 
				@CurrencyID				, @MainCurrencyID			, 0						, 0								,
				0						, 0							, 
				0						, 0							, 0						, 
				NULL					, NULL						, NULL					, 
				NULL					, NULL						, 
				NULL					, NULL						, NULL					, NULL							, 
				NULL					, NULL						, NULL					, NULL							, 
				@UserID					, GETDATE()					, NULL					, NULL							, 
				''						)

		SET @FleetInvoiceID = SCOPE_IDENTITY()

		UPDATE FleetBooking 
			SET FleetInvoiceID = @FleetInvoiceID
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


-- SQL_STORED_PROCEDURE FleetBookingRpt_Create


CREATE PROCEDURE[dbo].[FleetBookingRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE

	DECLARE	@Companies						VARCHAR(MAX)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)				
	
	DECLARE @Customers						VARCHAR(MAX)
	DECLARE @CustomersDescriptionEn			VARCHAR(MAX)		DECLARE @CustomersDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @Bookings						VARCHAR(MAX)		DECLARE @BookingStatusID				VARCHAR(50)
	
	UPDATE FleetBookingRpt
		SET CompanyID	= @CompanyID				
	WHERE ID = @ID

	-- Delete temp table
	DELETE FROM FleetBookingTemp
		WHERE RptID = @ID

	-- Set Values	
	SELECT	@FromDate			= FromDate			, @ToDate				= ToDate				, 
			@Companies			= Companies			, @Customers			= Customers				,
			@Bookings			= Bookings			, @BookingStatusID		= BookingStatusID		,
			@PeriodRangeID		= PeriodRangeID
		FROM FleetBookingRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL OR ISNULL(@PeriodRangeID , '') <> ''
	BEGIN
		SET @FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID)

		UPDATE FleetBookingRpt
			SET FromDate	= @FromDate	,
				ToDate		= @ToDate			
		WHERE ID = @ID

	END
	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(50) , ID)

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

	--### Customers
	SELECT @ID AS RptID , ID AS CustID , DescriptionEn , DescriptionAr INTO #Customers
		FROM CustTable
	WHERE @Customers LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Customers LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Customers LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Customers LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@Customers , '') = ''
	BEGIN
		SET	@Customers				= NULL
		SET @CustomersDescriptionEn	= 'All'
		SET @CustomersDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @CustomersDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Customers
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CustomersDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Customers
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	--### Bookings
	SELECT @ID AS RptID , ID AS BookingID , DescriptionEn	, DescriptionAr INTO #Bookings
		FROM FleetBooking 
	WHERE @Bookings LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Bookings LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Bookings LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Bookings LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@Bookings , '') = ''
	BEGIN
		SET	@Bookings				= NULL
	END
	
	UPDATE FleetBookingRpt
		SET CustomersDescriptionEn		= @CustomersDescriptionEn	,
			CustomersDescriptionAr		= @CustomersDescriptionAr	,
			CompaniesDescriptionEn		= @CompaniesDescriptionEn	,
			CompaniesDescriptionAr		= @CompaniesDescriptionAr
	WHERE ID = @ID

	INSERT INTO FleetBookingTemp
		(	RptID				, CompanyID				, BookingID				, 
			BookingCode			, BookingDate			, BookingStatusID		, 
			DescriptionEn		, DescriptionAr			, BookingCategoryID		, 
			CustID				, CustCode				, 
			CustDescriptionEn	, CustDescriptionAr		, BookingReference
		)
	SELECT	@ID					, FB.CompanyID			, FB.ID					, 
			FB.Code				, FB.BookingDate		, FB.BookingStatusID	, 
			FB.DescriptionEn	, FB.DescriptionAr		, FB.BookingCategoryID	, 
			FB.CustID			, CT.Code				, 
			CT.DescriptionEn	, CT.DescriptionAr		, FB.BookingReference
		FROM FleetBooking FB
			INNER JOIN CustTable CT	ON FB.CustID = CT.ID
	WHERE (@Companies			IS NULL 
			OR FB.CompanyID		IN (SELECT #Companies.CompanyID		FROM #Companies	WHERE RptID = @ID))	
	  AND (@Customers			IS NULL 
			OR FB.CustID		IN (SELECT #Customers.CustID		FROM #Customers	WHERE RptID = @ID))
	  AND (@Bookings			IS NULL 
			OR FB.ID			IN (SELECT #Bookings.BookingID		FROM #Bookings	WHERE RptID = @ID))
	  AND CONVERT(DATE , FB.BookingDate)	>= CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE , FB.BookingDate)	<= CONVERT(DATE , @ToDate)
	  AND FB.BookingStatusID				= ISNULL(@BookingStatusID , FB.BookingStatusID)

END












-- SQL_STORED_PROCEDURE FleetBookingTrans_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetBookingTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @BookingID						INT					DECLARE @BookingTransID					INT	
	DECLARE @FleetBookingSeqID				INT	
	DECLARE @BookingTransDate				DATE				DECLARE @BookingTime					DATETIME

	DECLARE @FromAreaID						INT
	DECLARE @ToArea1ID						INT					DECLARE @ToArea2ID						INT
	DECLARE @ToArea3ID						INT					DECLARE @ToArea4ID 						INT
	DECLARE @ToArea5ID						INT					DECLARE @ToArea6ID 						INT
	DECLARE @ToArea7ID						INT					DECLARE @ToArea8ID 						INT
	DECLARE @ToArea9ID						INT					DECLARE @ToArea10ID						INT

	DECLARE @Distance						DECIMAL(18 ,6)		DECLARE @TotalDistance					DECIMAL(18 ,6)	

	DECLARE @RateTypeID						INT					DECLARE @VehicleBrandID					INT	 
	DECLARE @VehicleModelID					INT					DECLARE @VehicleNumberOfSeats			INT	 
	DECLARE @VehicleSizeID					INT					DECLARE @VehicleCategoryID				INT	 
	DECLARE @NumberOfPassengers				INT

	DECLARE	@TransID						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@BookingID				= BookingID			, @BookingTransID		= ID			,
			@BookingTransDate		= BookingDate	,
			@FromAreaID				= FromAreaID		,
			@ToArea1ID				= ToArea1ID			, @ToArea2ID			= ToArea2ID		,
			@ToArea3ID				= ToArea3ID			, @ToArea4ID 			= ToArea4ID		,
			@ToArea5ID				= ToArea5ID			, @ToArea6ID 			= ToArea6ID 	,
			@ToArea7ID				= ToArea7ID			, @ToArea8ID 			= ToArea8ID
		FROM FleetBookingTrans
	WHERE ID = @ID

	SET @TotalDistance	= 0
	
	-- ## ## From Area ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @FromAreaID
	  AND AreaID		= @ToArea1ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 1 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea1ID
	  AND AreaID		= @ToArea2ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)
	
	-- ## ## Area 2 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea2ID
	  AND AreaID		= @ToArea3ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 3 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea2ID
	  AND AreaID		= @ToArea4ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 4 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea4ID
	  AND AreaID		= @ToArea5ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 5 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea5ID
	  AND AreaID		= @ToArea6ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 6 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea6ID
	  AND AreaID		= @ToArea7ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 7 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea7ID
	  AND AreaID		= @ToArea8ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 8 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea8ID
	  AND AreaID		= @ToArea9ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	-- ## ## Area 9 ## ##
	SET @Distance		= 0

	SELECT @Distance = Distance
		FROM FleetBookingAreaDistances
	WHERE BookingAreaID = @ToArea9ID
	  AND AreaID		= @ToArea10ID

	SET @TotalDistance = @TotalDistance + ISNULL(@Distance , 0)

	UPDATE FleetBookingTrans
		SET Distance = @TotalDistance
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE FleetBookingVehicleDrivers_Create
CREATE PROCEDURE[dbo].[FleetBookingVehicleDrivers_Create] 
	@MenuID INT, @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingVehicleDriverID			INT					DECLARE	@BookingID					INT	
	DECLARE	@BookingTransID					INT					DECLARE	@BookingStatusID			VARCHAR(50)
	DECLARE @BookingVehicleID				INT					DECLARE @BookingVehicleTransID		INT

	DECLARE @VehicleSizeID					INT					DECLARE @VehicleModelID				INT
	DECLARE @FromDate						DATE				DECLARE @ToDate						DATE
	DECLARE	@VehicleID						INT					DECLARE	@DriverID					INT	
	DECLARE	@PlateNo						VARCHAR(50)			DECLARE @TransCount_Date			INT
	DECLARE @Count							INT					DECLARE @BookingTrans_Count			INT
	DECLARE @BookingDateQty					INT					DECLARE @VehicleQty					INT

	DECLARE	@TransID						INT					DECLARE @TransCount_Trans			INT
	DECLARE @TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@BookingVehicleDriverID = ID			,
			@BookingID				= BookingID
		FROM FleetBookingVehicleDrivers
	WHERE ID = @ID

	SELECT	@BookingStatusID = BookingStatusID
		FROM FleetBooking
	WHERE ID = @BookingID
	
	IF @BookingStatusID IN ('Invoiced' , 'Invoiced_Fetched')
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' This Booking is under Invoice' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هذا الحجز تحت الفاتورة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	DELETE FROM FleetBookingVehicleDriverTransDetails
		WHERE BookingVehicleDriverID	= @ID
		  AND BookingVehicleDriverTransID NOT IN (SELECT ID FROM FleetBookingVehicleDriverTrans 
														WHERE BookingVehicleDriverID = @ID) 

	-- ### ### UPDATE Status ### ### START
	DECLARE FleetBookingVehicleDriverTrans CURSOR FOR 
		SELECT	ID			, VehicleSizeID	,
				VehicleID	, DriverID		, PlateNo	,
				CONVERT(DATE , FromDate)	, CONVERT(DATE , ToDate)
			FROM FleetBookingVehicleDriverTrans
				WHERE BookingVehicleDriverID = @ID

	OPEN FleetBookingVehicleDriverTrans 

	FETCH NEXT FROM FleetBookingVehicleDriverTrans INTO @TransID	, @VehicleSizeID	,
														@VehicleID	, @DriverID			, @PlateNo	,
														@FromDate	, @ToDate
		
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		
		DELETE FROM FleetBookingVehicleDriverTransDetails
			WHERE BookingVehicleDriverID		= @ID
			  AND BookingVehicleDriverTransID	= @TransID
			  AND CONVERT(DATE , BookingDate)	NOT BETWEEN @FromDate AND @ToDate

		SET @TransCount_Date = DATEDIFF(DAY, @FromDate , @ToDate) + 1

		SET @TransCount	= 0

		SELECT @TransCount = COUNT(ID) 
			FROM FleetBookingVehicleDriverTransDetails
		WHERE BookingVehicleDriverID		= @BookingVehicleDriverID
		  AND BookingID						= @BookingID
		  AND BookingVehicleDriverTransID	= @TransID

		IF ISNULL(@TransCount_Date, 0) > ISNULL(@TransCount ,0)
		BEGIN
			
			WHILE (@FromDate <= @ToDate)
			BEGIN
				
				SET @BookingDateQty	= 0

				SELECT @BookingDateQty = COUNT(ID) 
					FROM FleetBookingVehicleDriverTransDetails
				WHERE BookingVehicleDriverTransID	= @TransID
				  AND CONVERT(DATE, BookingDate)	= CONVERT(DATE, @FromDate)

				IF ISNULL(@BookingDateQty, 0) <= 0
				BEGIN
					
					SET @BookingTransID = NULL

					SELECT	@BookingTrans_Count	= COUNT(FBT.ID)
						FROM FleetBookingVehicleTrans FBVT
							INNER JOIN FleetBookingTrans FBT ON FBT.ID = FBVT.BookingTransID 
					WHERE FBVT.BookingID					= @BookingID
					  AND FBVT.VehicleSizeID				= @VehicleSizeID
					  AND ISNULL(FBVT.VehicleModelID, 0)	= ISNULL(@VehicleModelID, ISNULL(FBVT.VehicleModelID, 0))
					  AND CONVERT(DATE, FBT.BookingDate)	= CONVERT(DATE, @FromDate)
					
					IF ISNULL(@BookingTrans_Count , 0) = 1
					BEGIN

						SELECT	@BookingTransID			= FBT.ID				,
								@BookingVehicleID		= FBVT.BookingVehicleID	,
								@BookingVehicleTransID	= FBVT.ID
							FROM FleetBookingVehicleTrans FBVT
								INNER JOIN FleetBookingTrans FBT ON FBT.ID = FBVT.BookingTransID 
						WHERE FBVT.BookingID					= @BookingID
						  AND FBVT.VehicleSizeID				= @VehicleSizeID
						  AND ISNULL(FBVT.VehicleModelID, 0)	= ISNULL(@VehicleModelID, ISNULL(FBVT.VehicleModelID, 0))
						  AND CONVERT(DATE, FBT.BookingDate)	= CONVERT(DATE, @FromDate)

						INSERT INTO FleetBookingVehicleDriverTransDetails
							(	CompanyID				, BookingID						, BookingTransID	,
								BookingVehicleID		, BookingVehicleTransID			,
								BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
								VehicleSizeID			, VehicleModelID				, StatusID			, 
								VehicleID				, DriverID						, PlateNo			, 
								CreatedUser				, CreatedDate					, Note
							)
						VALUES
							(	@CompanyID				, @BookingID					, @BookingTransID	,
								@BookingVehicleID		, @BookingVehicleTransID		, 
								@ID						, @TransID						, @FromDate			, 
								@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
								NULL					, NULL							, NULL				, 
								@UserID					, GETDATE()						, ''
							)

					END
					ELSE
					BEGIN
						
						DECLARE FleetBookingVehicleTrans CURSOR FOR 
							SELECT	FBT.ID , FBVT.BookingVehicleID , FBVT.ID , FBVT.Qty
								FROM FleetBookingVehicleTrans FBVT
										INNER JOIN FleetBookingTrans FBT ON FBT.ID = FBVT.BookingTransID 
									WHERE FBVT.BookingID					= @BookingID
									  AND FBVT.VehicleSizeID				= @VehicleSizeID
									  AND ISNULL(FBVT.VehicleModelID, 0)	= ISNULL(@VehicleModelID, ISNULL(FBVT.VehicleModelID, 0))
									  AND CONVERT(DATE, FBT.BookingDate)	= CONVERT(DATE, @FromDate)

						OPEN FleetBookingVehicleTrans 

						FETCH NEXT FROM FleetBookingVehicleTrans INTO
									@BookingTransID , @BookingVehicleID , @BookingVehicleTransID , @VehicleQty 

						WHILE @@FETCH_STATUS = 0 
						BEGIN
							
							SET @TransCount	= 0

							SELECT @TransCount = COUNT(ID) 
								FROM FleetBookingVehicleDriverTransDetails
							WHERE BookingVehicleDriverID			= @BookingVehicleDriverID
							  AND BookingID							= @BookingID
							  AND BookingTransID					= @BookingTransID
							  AND CONVERT(DATE, BookingDate)		= CONVERT(DATE, @FromDate)

							IF ISNULL(@TransCount , 0) = 0 OR ISNULL(@TransCount , 0) < ISNULL(@VehicleQty , 0)
							BEGIN

								INSERT INTO FleetBookingVehicleDriverTransDetails
									(	CompanyID				, BookingID						, BookingTransID	,
										BookingVehicleID		, BookingVehicleTransID			,
										BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
										VehicleSizeID			, VehicleModelID				, StatusID			, 
										VehicleID				, DriverID						, PlateNo			, 
										CreatedUser				, CreatedDate					, Note
									)
								VALUES
									(	@CompanyID				, @BookingID					, @BookingTransID	,
										@BookingVehicleID		, @BookingVehicleTransID		, 
										@ID						, @TransID						, @FromDate			, 
										@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
										NULL					, NULL							, NULL				, 
										@UserID					, GETDATE()						, ''
									)

								BREAK ; 
							END

							FETCH NEXT FROM FleetBookingVehicleTrans INTO
									@BookingTransID , @BookingVehicleID , @BookingVehicleTransID , @VehicleQty 

						END
						CLOSE FleetBookingVehicleTrans 
						DEALLOCATE FleetBookingVehicleTrans
					END

				END

				SET @FromDate = DATEADD(DAY , 1 , @FromDate)

			END
		END

		IF @VehicleID IS NOT NULL AND @DriverID IS NOT NULL
		BEGIN
			
			UPDATE FleetBookingVehicleDriverTrans
				SET StatusID = 'Scheduled'
			WHERE ID = @TransID

			UPDATE FleetBookingVehicleDriverTransDetails
				SET StatusID	= 'Scheduled'	,
					VehicleID	= @VehicleID	,
					DriverID	= @DriverID		,
					PlateNo		= @PlateNo
			WHERE BookingVehicleDriverTransID = @TransID

		END
		ELSE
		BEGIN
			
			UPDATE FleetBookingVehicleDriverTrans
				SET StatusID = 'Pending'
			WHERE ID = @TransID

			UPDATE FleetBookingVehicleDriverTransDetails
				SET StatusID	= 'Pending'	,
					VehicleID	= NULL		,
					DriverID	= NULL		,
					PlateNo		= NULL
			WHERE BookingVehicleDriverTransID = @TransID

		END

		FETCH NEXT FROM FleetBookingVehicleDriverTrans INTO @TransID	, @VehicleSizeID	,
															@VehicleID	, @DriverID			, @PlateNo	,
															@FromDate	, @ToDate
	END
	CLOSE FleetBookingVehicleDriverTrans 
	DEALLOCATE FleetBookingVehicleDriverTrans
	-- ### ### UPDATE Status ### ### END

	---- ### ### INSERT AND UPDATE Details ### ### START
	--DECLARE FleetBookingVehicleDriverTrans CURSOR FOR 
	--	SELECT	ID						, VehicleSizeID			, VehicleModelID	,
	--			CONVERT(DATE ,FromDate)	, CONVERT(DATE ,ToDate)
	--		FROM FleetBookingVehicleDriverTrans
	--			WHERE BookingVehicleDriverID	= @ID

	--OPEN FleetBookingVehicleDriverTrans 

	--FETCH NEXT FROM FleetBookingVehicleDriverTrans INTO	@TransID		, @VehicleSizeID	, @VehicleModelID	,
	--													@FromDate		, @ToDate
		
	--WHILE @@FETCH_STATUS = 0 
	--BEGIN
			
	--	SET @TransCount_Date = DATEDIFF(DAY, @FromDate , @ToDate) + 1

	--	SET @TransCount	= 0

	--	SELECT @TransCount = COUNT(ID) 
	--		FROM FleetBookingVehicleDriverTransDetails
	--	WHERE BookingVehicleDriverID		= @BookingVehicleDriverID
	--	  AND BookingID						= @BookingID
	--	  AND BookingVehicleDriverTransID	= @TransID

	--	IF ISNULL(@TransCount_Date, 0) > ISNULL(@TransCount ,0)
	--	BEGIN
			
	--		--SET @FromDate = DATEADD(DAY , @TransCount , @FromDate)

	--		WHILE (@FromDate <= @ToDate)
	--		BEGIN
				
	--			SET @BookingDateQty	= 0

	--			SELECT @BookingDateQty = COUNT(ID) 
	--				FROM FleetBookingVehicleDriverTransDetails
	--			WHERE BookingVehicleDriverTransID	= @TransID
	--			  AND CONVERT(DATE, BookingDate)	= CONVERT(DATE, @FromDate)

	--			--SET @BookingDateQty = NULL

	--			--SELECT @BookingDateQty = COUNT(ID) 
	--			--	FROM FleetBookingTrans
	--			--WHERE BookingID						= @BookingID
	--			--  AND CONVERT(DATE, BookingDate)	= CONVERT(DATE, @FromDate)

	--			IF ISNULL(@BookingDateQty, 0) <= 0
	--			BEGIN
					
	--				SET @BookingTransID = NULL

	--				SELECT	@BookingTransID = FBT.ID , 
	--						@VehicleQty		= Qty 
	--					FROM FleetBookingVehicleTrans FBVT
	--						INNER JOIN FleetBookingTrans FBT ON FBT.ID = FBVT.BookingTransID 
	--				WHERE FBVT.BookingID					= @BookingID
	--				  AND FBVT.VehicleSizeID				= @VehicleSizeID
	--				  AND ISNULL(FBVT.VehicleModelID, 0)	= ISNULL(@VehicleModelID, ISNULL(FBVT.VehicleModelID, 0))
	--				  AND CONVERT(DATE, FBT.BookingDate)	= CONVERT(DATE, @FromDate)
				
	--				INSERT INTO FleetBookingVehicleDriverTransDetails
	--					(	CompanyID				, BookingID						, BookingTransID	, 
	--						BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
	--						VehicleSizeID			, VehicleModelID				, StatusID			, 
	--						VehicleID				, DriverID						, PlateNo			, 
	--						CreatedUser				, CreatedDate					, Note
	--					)
	--				VALUES
	--					(	@CompanyID				, @BookingID					, @BookingTransID	, 
	--						@ID						, @TransID						, @FromDate			, 
	--						@VehicleSizeID			, @VehicleModelID				, 'Scheduled'		, 
	--						NULL					, NULL							, NULL				, 
	--						@UserID					, GETDATE()						, ''
	--					)
	--			END

	--			SET @FromDate = DATEADD(DAY , 1 , @FromDate)

	--		END
	--	END
	--	ELSE IF ISNULL(@TransCount_Date, 0) < ISNULL(@TransCount ,0)
	--	BEGIN
			
	--		DELETE FROM FleetBookingVehicleDriverTransDetails
	--			WHERE BookingVehicleDriverID		= @ID
	--			  AND BookingVehicleDriverTransID	= @TransID

	--		SET @TransCount = 0

	--		SET @FromDate	= DATEADD(DAY , @TransCount , @FromDate)

	--		WHILE (@FromDate <= @ToDate)
	--		BEGIN
				
	--			SET @BookingDateQty = NULL

	--			SELECT @BookingDateQty = COUNT(ID) 
	--				FROM FleetBookingTrans
	--			WHERE BookingID						= @BookingID
	--			  AND CONVERT(DATE, BookingDate)	= CONVERT(DATE, @FromDate)

	--			IF ISNULL(@BookingDateQty, 0) = 1
	--			BEGIN
					
	--				SET @BookingTransID = NULL

	--				SELECT	@BookingTransID = FBT.ID , 
	--						@VehicleQty		= Qty 
	--					FROM FleetBookingVehicleTrans FBVT
	--						INNER JOIN FleetBookingTrans FBT ON FBT.ID = FBVT.BookingTransID 
	--				WHERE FBVT.BookingID					= @BookingID
	--				  AND FBVT.VehicleSizeID				= @VehicleSizeID
	--				  AND ISNULL(FBVT.VehicleModelID, 0)	= ISNULL(@VehicleModelID, ISNULL(FBVT.VehicleModelID, 0))
	--				  AND CONVERT(DATE, FBT.BookingDate)	= CONVERT(DATE, @FromDate)

	--				INSERT INTO FleetBookingVehicleDriverTransDetails
	--					(	CompanyID				, BookingID						, BookingTransID	, 
	--						BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
	--						VehicleSizeID			, VehicleModelID				, StatusID			, 
	--						VehicleID				, DriverID						, PlateNo			, 
	--						CreatedUser				, CreatedDate					, Note
	--					)
	--				VALUES
	--					(	@CompanyID				, @BookingID					, @BookingTransID	, 
	--						@ID						, @TransID						, @FromDate			, 
	--						@VehicleSizeID			, @VehicleModelID				, 'Scheduled'		, 
	--						@VehicleID				, @DriverID						, @PlateNo			, 
	--						@UserID					, GETDATE()						, ''
	--					)
	--			END
				
	--			SET @FromDate = DATEADD(DAY , 1 , @FromDate)

	--		END
	--	END

	--	FETCH NEXT FROM FleetBookingVehicleDriverTrans INTO @TransID		, @VehicleSizeID	, @VehicleModelID	,
	--														@FromDate		, @ToDate

	--END
	--CLOSE FleetBookingVehicleDriverTrans 
	--DEALLOCATE FleetBookingVehicleDriverTrans
	---- ### ### INSERT Details ### ### END

END


-- SQL_STORED_PROCEDURE FleetBookingVehicleDrivers_Fetch

CREATE PROCEDURE[dbo].[FleetBookingVehicleDrivers_Fetch] 
	@MenuID INT, @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingVehicleDriverID			INT					DECLARE	@BookingID					INT	
	DECLARE	@BookingTransID					INT					DECLARE @BookingTransDate			DATE
	DECLARE	@BookingStatusID				VARCHAR(50)

	DECLARE @BookingVehicleID				INT					DECLARE @BookingVehicleTransID		INT
	DECLARE @VehicleSizeID					INT					DECLARE @VehicleSizeID_Trans		INT

	DECLARE @Qty							INT
	DECLARE @VehicleModelID					INT

	DECLARE @StartFrom						INT					DECLARE @EndTo						INT

	DECLARE @BookingDriverTransID			INT					DECLARE @BookingTransDate_Trans		DATE
	DECLARE @FromDate						DATE				DECLARE @ToDate						DATE
	DECLARE @TransCount_Date				INT

	DECLARE @Count							INT
	DECLARE @TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@BookingVehicleDriverID	= ID			,
			@BookingID				= BookingID
		FROM FleetBookingVehicleDrivers
	WHERE ID = @ID

	SELECT	@BookingStatusID = BookingStatusID
		FROM FleetBooking
	WHERE ID = @BookingID
	
	IF @BookingStatusID IN ('Invoiced' , 'Invoiced_Fetched')
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' This Booking is under Invoice' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هذا الحجز تحت الفاتورة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	DELETE FROM FleetBookingVehicleDriverTransDetails
		WHERE BookingVehicleDriverID = @ID

	DELETE FROM FleetBookingVehicleDriverTrans
		WHERE BookingVehicleDriverID = @ID

	DECLARE FleetBookingVehicleTrans CURSOR FOR 
		SELECT Distinct VehicleSizeID
			FROM FleetBookingVehicleTrans 
				WHERE BookingID = @BookingID

	OPEN FleetBookingVehicleTrans 

	FETCH NEXT FROM FleetBookingVehicleTrans INTO	@VehicleSizeID
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		
		DECLARE FleetBookingVehicleTrans_1 CURSOR FOR 
			SELECT	FBT.ID			, FBVT.BookingVehicleID , FBVT.ID				, 
					FBT.BookingDate	, FBVT.Qty				, FBVT.VehicleModelID
				FROM FleetBookingTrans FBT
						INNER JOIN FleetBookingVehicleTrans FBVT	ON	FBT.ID			= FBVT.BookingTransID 
																	AND FBT.BookingID	= FBVT.BookingID
					WHERE FBT.BookingID			= @BookingID
					  AND ISNULL(FBVT.Qty , 0)	> 0
					  AND FBVT.VehicleSizeID	= @VehicleSizeID
					ORDER BY FBT.BookingDate

		OPEN FleetBookingVehicleTrans_1 

		FETCH NEXT FROM FleetBookingVehicleTrans_1 INTO	@BookingTransID		, @BookingVehicleID	, @BookingVehicleTransID	, 
														@BookingTransDate	, @Qty				, @VehicleModelID
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			IF ISNULL(@Qty , 0)	= 1
			BEGIN
				
				SET @TransCount	= 0

				SELECT @TransCount = COUNT(ID) 
					FROM FleetBookingVehicleDriverTrans
				WHERE BookingVehicleDriverID	= @ID
				  AND VehicleSizeID				= @VehicleSizeID

				IF ISNULL(@TransCount , 0) <= 0
				BEGIN
					
					SET @BookingDriverTransID = NULL

					INSERT INTO FleetBookingVehicleDriverTrans
						(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleDriverID	, 
							FromDate			, ToDate			,
							VehicleSizeID		, VehicleModelID	, StatusID			, 
							VehicleID			, DriverID			, PlateNo			, 
							CreatedUser			, CreatedDate		, Note
						)
					VALUES
						(	@CompanyID			, @BookingID		, NULL				, @ID						, 
							@BookingTransDate	, @BookingTransDate	,
							@VehicleSizeID		,
							@VehicleModelID		, 'Pending'			, 
							NULL				, NULL				, NULL				, 
							@UserID				, GETDATE()			, ''
						)

					SET @BookingDriverTransID = SCOPE_IDENTITY()

					INSERT INTO FleetBookingVehicleDriverTransDetails
						(	CompanyID				, BookingID						, BookingTransID	,
							BookingVehicleID		, BookingVehicleTransID			,
							BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
							VehicleSizeID			, VehicleModelID				, StatusID			, 
							VehicleID				, DriverID						, PlateNo			, 
							CreatedUser				, CreatedDate					, Note
						)
					VALUES
						(	@CompanyID				, @BookingID					, @BookingTransID	,
							@BookingVehicleID		, @BookingVehicleTransID		, 
							@BookingVehicleDriverID	, @BookingDriverTransID			, @BookingTransDate	, 
							@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
							NULL					, NULL							, NULL				, 
							@UserID					, GETDATE()						, ''
						)

				END
				ELSE IF ISNULL(@TransCount , 0) = 1
				BEGIN
					
					SELECT @BookingDriverTransID = ID
						FROM FleetBookingVehicleDriverTrans
					WHERE BookingVehicleDriverID	= @ID
					  AND VehicleSizeID				= @VehicleSizeID
					  
					SET @TransCount_Date = NULL

					SELECT @TransCount_Date = COUNT(ID)
						FROM FleetBookingVehicleDriverTrans
					WHERE BookingVehicleDriverID	= @ID
					  AND VehicleSizeID				= @VehicleSizeID
					  AND CONVERT(DATE , ToDate)	= CONVERT(DATE , @BookingTransDate)

					IF ISNULL(@TransCount_Date , 0) <= 0
					BEGIN

						UPDATE FleetBookingVehicleDriverTrans
							SET ToDate = @BookingTransDate
						WHERE BookingVehicleDriverID	= @ID
						  AND VehicleSizeID				= @VehicleSizeID
						  AND ID						= @BookingDriverTransID

						INSERT INTO FleetBookingVehicleDriverTransDetails
							(	CompanyID				, BookingID						, BookingTransID	,
								BookingVehicleID		, BookingVehicleTransID			,
								BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
								VehicleSizeID			, VehicleModelID				, StatusID			, 
								VehicleID				, DriverID						, PlateNo			, 
								CreatedUser				, CreatedDate					, Note
							)
						VALUES
							(	@CompanyID				, @BookingID					, @BookingTransID	, 
								@BookingVehicleID		, @BookingVehicleTransID		,
								@BookingVehicleDriverID	, @BookingDriverTransID			, @BookingTransDate	, 
								@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
								NULL					, NULL							, NULL				, 
								@UserID					, GETDATE()						, ''
							)
					END
					ELSE IF ISNULL(@TransCount_Date , 0) > 0
					BEGIN

						SET @BookingDriverTransID = NULL

						INSERT INTO FleetBookingVehicleDriverTrans
							(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleDriverID	, 
								FromDate			, ToDate			,
								VehicleSizeID		, VehicleModelID	, StatusID			, 
								VehicleID			, DriverID			, PlateNo			, 
								CreatedUser			, CreatedDate		, Note
							)
						VALUES
							(	@CompanyID			, @BookingID		, NULL				, @ID						, 
								@BookingTransDate	, @BookingTransDate	,
								@VehicleSizeID		,
								@VehicleModelID		, 'Pending'			, 
								NULL				, NULL				, NULL				, 
								@UserID				, GETDATE()			, ''
							)

						SET @BookingDriverTransID = SCOPE_IDENTITY()

						INSERT INTO FleetBookingVehicleDriverTransDetails
							(	CompanyID				, BookingID						, BookingTransID	,
								BookingVehicleID		, BookingVehicleTransID			,
								BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
								VehicleSizeID			, VehicleModelID				, StatusID			, 
								VehicleID				, DriverID						, PlateNo			, 
								CreatedUser				, CreatedDate					, Note
							)
						VALUES
							(	@CompanyID				, @BookingID					, @BookingTransID	,
								@BookingVehicleID		, @BookingVehicleTransID			,
								@BookingVehicleDriverID	, @BookingDriverTransID			, @BookingTransDate	, 
								@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
								NULL					, NULL							, NULL				, 
								@UserID					, GETDATE()						, ''
							)
					END

				END
				ELSE IF ISNULL(@TransCount , 0) > 1
				BEGIN
					
					SELECT @BookingDriverTransID = MIN(ID) 
						FROM FleetBookingVehicleDriverTrans
					WHERE BookingVehicleDriverID	= @ID
						AND VehicleSizeID				= @VehicleSizeID

					UPDATE FleetBookingVehicleDriverTrans
						SET ToDate = @BookingTransDate
					WHERE BookingVehicleDriverID	= @ID
						AND VehicleSizeID			= @VehicleSizeID
						AND ID						= @BookingDriverTransID
					
					INSERT INTO FleetBookingVehicleDriverTransDetails
						(	CompanyID				, BookingID						, BookingTransID	,
							BookingVehicleID		, BookingVehicleTransID			, 
							BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
							VehicleSizeID			, VehicleModelID				, StatusID			, 
							VehicleID				, DriverID						, PlateNo			, 
							CreatedUser				, CreatedDate					, Note
						)
					VALUES
						(	@CompanyID				, @BookingID					, @BookingTransID	,
							@BookingVehicleID		, @BookingVehicleTransID		,
							@BookingVehicleDriverID	, @BookingDriverTransID			, @BookingTransDate	, 
							@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
							NULL					, NULL							, NULL				, 
							@UserID					, GETDATE()						, ''
						)
				END
			END

			ELSE IF ISNULL(@Qty , 0) > 1
			BEGIN
				
				SET @TransCount	= 0

				SELECT @TransCount = COUNT(ID) 
					FROM FleetBookingVehicleDriverTrans
				WHERE BookingVehicleDriverID	= @ID
				  AND VehicleSizeID				= @VehicleSizeID

				SET @TransCount_Date = NULL

				SELECT @TransCount_Date = COUNT(ID)
					FROM FleetBookingVehicleDriverTrans
				WHERE BookingVehicleDriverID	= @ID
					AND VehicleSizeID				= @VehicleSizeID
					AND CONVERT(DATE , ToDate)	= CONVERT(DATE , @BookingTransDate)

				IF ISNULL(@Qty , 0) > ISNULL(@TransCount , 0) - ISNULL(@TransCount_Date , 0)
				BEGIN
				
					SET @Count = ISNULL(@TransCount , 0) - ISNULL(@TransCount_Date , 0)

					SET @StartFrom	= @Count
					SET @EndTo		= @Qty

					WHILE (@StartFrom < @EndTo)
					BEGIN
						
						SET @BookingDriverTransID = NULL

						INSERT INTO FleetBookingVehicleDriverTrans
							(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleDriverID	, 
								FromDate			, ToDate			,
								VehicleSizeID		, VehicleModelID	, StatusID			, 
								VehicleID			, DriverID			, PlateNo			, 
								CreatedUser			, CreatedDate		, Note
							)
						VALUES
							(	@CompanyID			, @BookingID		, NULL				, @ID						, 
								@BookingTransDate	, @BookingTransDate	,
								@VehicleSizeID		,
								@VehicleModelID		, 'Pending'			, 
								NULL				, NULL				, NULL				, 
								@UserID				, GETDATE()			, ''
							)

						SET @BookingDriverTransID = SCOPE_IDENTITY()

						INSERT INTO FleetBookingVehicleDriverTransDetails
							(	CompanyID				, BookingID						, BookingTransID	,
								BookingVehicleID		, BookingVehicleTransID			,
								BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
								VehicleSizeID			, VehicleModelID				, StatusID			, 
								VehicleID				, DriverID						, PlateNo			, 
								CreatedUser				, CreatedDate					, Note
							)
						VALUES
							(	@CompanyID				, @BookingID					, @BookingTransID	,
								@BookingVehicleID		, @BookingVehicleTransID		,
								@BookingVehicleDriverID	, @BookingDriverTransID			, @BookingTransDate	, 
								@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
								NULL					, NULL							, NULL				, 
								@UserID					, GETDATE()						, ''
							)

						SET @StartFrom = @StartFrom + 1
		
					END
				END
				ELSE IF ISNULL(@Qty , 0) <= ISNULL(@TransCount , 0)
				BEGIN
					
					SET @BookingDriverTransID	= NULL
					SET @Count					= 0

					DECLARE FleetBookingVehicleTrans_2 CURSOR FOR 
						SELECT ID , FromDate , ToDate
							FROM FleetBookingVehicleDriverTrans 
								WHERE BookingID					= @BookingID
								  AND BookingVehicleDriverID	= @ID
								  AND VehicleSizeID				= @VehicleSizeID

					OPEN FleetBookingVehicleTrans_2 

					FETCH NEXT FROM FleetBookingVehicleTrans_2 INTO	@BookingDriverTransID , @FromDate , @ToDate
					WHILE @@FETCH_STATUS = 0 
					BEGIN
						
						SET @Count	= @Count + 1

						IF ISNULL(@Count,0) <= @Qty
						BEGIN

							UPDATE FleetBookingVehicleDriverTrans
								SET ToDate = @BookingTransDate
							WHERE BookingVehicleDriverID	= @ID
							  AND VehicleSizeID				= @VehicleSizeID
							  AND ID						= @BookingDriverTransID
						
							INSERT INTO FleetBookingVehicleDriverTransDetails
								(	CompanyID				, BookingID						, BookingTransID	,
									BookingVehicleID		, BookingVehicleTransID			, 
									BookingVehicleDriverID	, BookingVehicleDriverTransID	, BookingDate		, 
									VehicleSizeID			, VehicleModelID				, StatusID			, 
									VehicleID				, DriverID						, PlateNo			, 
									CreatedUser				, CreatedDate					, Note
								)
							VALUES
								(	@CompanyID				, @BookingID					, @BookingTransID	,
									@BookingVehicleID		, @BookingVehicleTransID		,
									@BookingVehicleDriverID	, @BookingDriverTransID			, @BookingTransDate	, 
									@VehicleSizeID			, @VehicleModelID				, 'Pending'			, 
									NULL					, NULL							, NULL				, 
									@UserID					, GETDATE()						, ''
								)
						END

						FETCH NEXT FROM FleetBookingVehicleTrans_2 INTO	@BookingDriverTransID , @FromDate , @ToDate
					END
					CLOSE FleetBookingVehicleTrans_2 
					DEALLOCATE FleetBookingVehicleTrans_2

				END

			END

		FETCH NEXT FROM FleetBookingVehicleTrans_1 INTO	@BookingTransID		, @BookingVehicleID	, @BookingVehicleTransID	, 
														@BookingTransDate	, @Qty				, @VehicleModelID
		END
		CLOSE FleetBookingVehicleTrans_1 
		DEALLOCATE FleetBookingVehicleTrans_1

		FETCH NEXT FROM FleetBookingVehicleTrans INTO	@VehicleSizeID
	END
	CLOSE FleetBookingVehicleTrans 
	DEALLOCATE FleetBookingVehicleTrans

	--DELETE FROM FleetBookingVehicleDriverTransDetails
	--	WHERE BookingVehicleDriverID		= @ID

	--DECLARE FleetBookingTrans CURSOR FOR 
	--	SELECT	FBT.ID				, FBVT.ID					, FBT.BookingDate		, 
	--			FBVT.VehicleSizeID	, 
	--			FBVT.Qty			, FBVT.VehicleModelID
	--		FROM FleetBookingTrans FBT
	--				INNER JOIN FleetBookingVehicleTrans FBVT	ON	FBT.ID			= FBVT.BookingTransID 
	--															AND FBT.BookingID	= FBVT.BookingID
	--			WHERE FBT.BookingID			= @BookingID
	--			  AND ISNULL(FBVT.Qty , 0)	> 0

	--OPEN FleetBookingTrans 

	--FETCH NEXT FROM FleetBookingTrans INTO	@BookingTransID	, @BookingVehicleTransID	, @BookingTransDate	, 
	--										@VehicleSizeID	, 
	--										@Qty			, @VehicleModelID
	--WHILE @@FETCH_STATUS = 0 
	--BEGIN
		
	--	IF ISNULL(@Qty , 0)	> 0
	--	BEGIN

	--		SET @TransCount = 0

	--		SELECT @TransCount = COUNT(ID)
	--			FROM FleetBookingVehicleDriverTransDetails
	--		WHERE BookingID						= @BookingID
	--		  AND BookingTransID				= @BookingTransID
	--		  AND VehicleSizeID					= @VehicleSizeID
	--		  AND ISNULL(VehicleModelID , 0)	= ISNULL(@VehicleModelID , ISNULL(VehicleModelID , 0))

	--		IF ISNULL(@Qty , 0) > ISNULL(@TransCount , 0)
	--		BEGIN
				
	--			SET @Count = ISNULL(@TransCount , 0)

	--			SET @StartFrom	= @Count
	--			SET @EndTo		= @Qty

	--			WHILE (@StartFrom < @EndTo)
	--			BEGIN
				
	--				INSERT INTO FleetBookingVehicleDriverTransDetails
	--					(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleDriverID	, 
	--						BookingDate			, 
	--						VehicleSizeID		,
	--						VehicleModelID		, StatusID			, 
	--						VehicleID			, DriverID			, PlateNo			, 
	--						CreatedUser			, CreatedDate		, Note
	--					)
	--				VALUES
	--					(	@CompanyID			, @BookingID		, @BookingTransID	, @ID						, 
	--						@BookingTransDate	, 
	--						@VehicleSizeID	,
	--						@VehicleModelID		, 'Pending'			, 
	--						NULL				, NULL				, NULL				, 
	--						@UserID				, GETDATE()			, ''
	--					)

	--				SET @StartFrom = @StartFrom + 1
		
	--			END
	--		END
	--		ELSE IF ISNULL(@Qty , 0) < ISNULL(@TransCount , 0)
	--		BEGIN
	--			IF @LanguageID = 1
	--				SET @ErrorMessage = 'There is a difference in the number of vehicles - Line : ' + CONVERT(VARCHAR(10), @BookingTransID)
	--			ELSE IF @LanguageID = 2
	--				SET @ErrorMessage = 'يوجد فرق في عدد المركبات - السطر :' + CONVERT(VARCHAR(10), @BookingTransID)

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN
	--		END
	--	END
	--	ELSE 
	--	BEGIN
			
	--		SELECT @TransCount = COUNT(ID)
	--			FROM FleetBookingVehicleDriverTransDetails
	--		WHERE BookingID						= @BookingID
	--		  AND BookingTransID				= @BookingTransID
	--		  AND VehicleSizeID					= @VehicleSizeID
	--		  AND ISNULL(VehicleModelID , 0)	= ISNULL(@VehicleModelID , ISNULL(VehicleModelID , 0))

	--		IF ISNULL(@Qty , 0) < ISNULL(@TransCount , 0)
	--		IF @LanguageID = 1
	--			SET @ErrorMessage = 'There is a difference in the number of vehicles - Line : ' + CONVERT(VARCHAR(10), @BookingTransID)
	--		ELSE IF @LanguageID = 2
	--			SET @ErrorMessage = 'يوجد فرق في عدد المركبات - السطر :' + CONVERT(VARCHAR(10), @BookingTransID)

	--		RAISERROR(@ErrorMessage , 18 , 1)
	--		RETURN

	--	END

	--	FETCH NEXT FROM FleetBookingTrans INTO	@BookingTransID	, @BookingVehicleTransID	, @BookingTransDate	, 
	--											@VehicleSizeID	, 
	--											@Qty			, @VehicleModelID
	--END
	--CLOSE FleetBookingTrans 
	--DEALLOCATE FleetBookingTrans

END



-- SQL_STORED_PROCEDURE FleetBookingVehicleDrivers_Fetch_old

CREATE PROCEDURE[dbo].[FleetBookingVehicleDrivers_Fetch_old] 
	@MenuID INT, @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingVehicleDriverID			INT					DECLARE	@BookingID					INT	
	DECLARE	@BookingTransID					INT					DECLARE @BookingTransDate			DATE
	
	DECLARE @BookingVehicleTransID			INT
	DECLARE @VehicleSizeID					VARCHAR(50)			DECLARE @VehicleSizeID_Trans		VARCHAR(50)

	DECLARE @Qty							INT
	DECLARE @VehicleModelID					INT

	DECLARE @StartFrom						INT					DECLARE @EndTo						INT

	DECLARE @BookingDriverTransID			INT
	DECLARE @FromDate						DATE				DECLARE @ToDate						DATE
	DECLARE @TransCount_Date				INT

	DECLARE @Count							INT
	DECLARE @TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@BookingVehicleDriverID	= ID			,
			@BookingID				= BookingID
		FROM FleetBookingVehicleDrivers
	WHERE ID = @ID

	--DECLARE FleetBookingVehicleTrans CURSOR FOR 
	--	SELECT Distinct VehicleSizeID
	--		FROM FleetBookingVehicleTrans 
	--			WHERE BookingID = @BookingID

	--OPEN FleetBookingVehicleTrans 

	--FETCH NEXT FROM FleetBookingVehicleTrans INTO	@VehicleSizeID
	--WHILE @@FETCH_STATUS = 0 
	--BEGIN
		
	--	DECLARE FleetBookingVehicleTrans_1 CURSOR FOR 
	--		SELECT	FBT.ID		, FBVT.ID				, FBT.BookingDate	, 
	--				FBVT.Qty	, FBVT.VehicleModelID
	--			FROM FleetBookingTrans FBT
	--					INNER JOIN FleetBookingVehicleTrans FBVT	ON	FBT.ID = FBVT.BookingTransID 
	--																AND FBT.BookingID = FBVT.BookingID
	--				WHERE FBT.BookingID			= @BookingID
	--				  AND ISNULL(FBVT.Qty , 0)	> 0
	--				  AND FBVT.VehicleSizeID	= @VehicleSizeID
	--				ORDER BY FBT.BookingDate

	--	OPEN FleetBookingVehicleTrans_1 

	--	FETCH NEXT FROM FleetBookingVehicleTrans_1 INTO	@BookingTransID	, @BookingVehicleTransID	, @BookingTransDate	, 
	--													@Qty			, @VehicleModelID
	--	WHILE @@FETCH_STATUS = 0 
	--	BEGIN
			
	--		IF ISNULL(@Qty , 0)	= 1
	--		BEGIN
				
	--			SET @TransCount	= 0

	--			SELECT @TransCount = COUNT(ID) 
	--				FROM FleetBookingVehicleDriverTrans
	--			WHERE BookingVehicleDriverID	= @ID
	--			  AND VehicleSizeID				= @VehicleSizeID

	--			IF ISNULL(@TransCount , 0) <= 0
	--			BEGIN
					
	--				INSERT INTO FleetBookingVehicleDriverTrans
	--					(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleDriverID	, 
	--						FromDate			, ToDate			,
	--						VehicleSizeID		, VehicleModelID	, StatusID			, 
	--						VehicleID			, DriverID			, PlateNo			, 
	--						CreatedUser			, CreatedDate		, Note
	--					)
	--				VALUES
	--					(	@CompanyID			, @BookingID		, NULL				, @ID						, 
	--						@BookingTransDate	, @BookingTransDate	,
	--						@VehicleSizeID		,
	--						@VehicleModelID		, 'Pending'			, 
	--						NULL				, NULL				, NULL				, 
	--						@UserID				, GETDATE()			, ''
	--					)

	--			END
	--			ELSE IF ISNULL(@TransCount , 0) = 1
	--			BEGIN
					
	--				SELECT @BookingDriverTransID = ID
	--					FROM FleetBookingVehicleDriverTrans
	--				WHERE BookingVehicleDriverID	= @ID
	--				  AND VehicleSizeID				= @VehicleSizeID

	--				UPDATE FleetBookingVehicleDriverTrans
	--					SET ToDate = @BookingTransDate
	--				WHERE BookingVehicleDriverID	= @ID
	--				  AND VehicleSizeID				= @VehicleSizeID
	--				  AND ID						= @BookingDriverTransID
	--			END
	--			ELSE IF ISNULL(@TransCount , 0) > 1
	--			BEGIN
					
	--				SELECT @BookingDriverTransID = MIN(ID) 
	--					FROM FleetBookingVehicleDriverTrans
	--				WHERE BookingVehicleDriverID	= @ID
	--					AND VehicleSizeID				= @VehicleSizeID

	--				UPDATE FleetBookingVehicleDriverTrans
	--					SET ToDate = @BookingTransDate
	--				WHERE BookingVehicleDriverID	= @ID
	--					AND VehicleSizeID				= @VehicleSizeID
	--					AND ID						= @BookingDriverTransID

	--			END
	--		END

	--		IF ISNULL(@Qty , 0)	> 1
	--		BEGIN
				
	--			SET @TransCount	= 0

	--			SELECT @TransCount = COUNT(ID) 
	--				FROM FleetBookingVehicleDriverTrans
	--			WHERE BookingVehicleDriverID	= @ID
	--			  AND VehicleSizeID				= @VehicleSizeID

	--			--PRINT @TransCount
	--			--PRINT @Qty

	--			--RAISERROR(@ErrorMessage , 18 , 1)
	--			--RETURN

	--			IF ISNULL(@Qty , 0) > ISNULL(@TransCount , 0)
	--			BEGIN
				
	--				SET @Count = ISNULL(@TransCount , 0)

	--				SET @StartFrom	= @Count
	--				SET @EndTo		= @Qty

	--				WHILE (@StartFrom < @EndTo)
	--				BEGIN
				
	--					INSERT INTO FleetBookingVehicleDriverTrans
	--						(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleDriverID	, 
	--							FromDate			, ToDate			,
	--							VehicleSizeID		, VehicleModelID	, StatusID			, 
	--							VehicleID			, DriverID			, PlateNo			, 
	--							CreatedUser			, CreatedDate		, Note
	--						)
	--					VALUES
	--						(	@CompanyID			, @BookingID		, NULL				, @ID						, 
	--							@BookingTransDate	, @BookingTransDate	,
	--							@VehicleSizeID		,
	--							@VehicleModelID		, 'Pending'			, 
	--							NULL				, NULL				, NULL				, 
	--							@UserID				, GETDATE()			, ''
	--						)

	--					SET @StartFrom = @StartFrom + 1
		
	--				END
	--			END
	--			ELSE IF ISNULL(@Qty , 0) <= ISNULL(@TransCount , 0)
	--			BEGIN
					
	--				SET @BookingDriverTransID = NULL

	--				DECLARE FleetBookingVehicleTrans_2 CURSOR FOR 
	--					SELECT ID , FromDate , ToDate
	--						FROM FleetBookingVehicleDriverTrans 
	--							WHERE BookingID					= @BookingID
	--							  AND BookingVehicleDriverID	= @ID
	--							  AND VehicleSizeID				= @VehicleSizeID

	--				OPEN FleetBookingVehicleTrans_2 

	--				FETCH NEXT FROM FleetBookingVehicleTrans_2 INTO	@BookingDriverTransID , @FromDate , @ToDate
	--				WHILE @@FETCH_STATUS = 0 
	--				BEGIN
						
	--					--SET @TransCount_Date = DATEDIFF(DAY, @ToDate, @BookingTransDate)

	--					--IF ISNULL(@TransCount_Date,0) <= 1
	--					--BEGIN

	--						UPDATE FleetBookingVehicleDriverTrans
	--							SET ToDate = @BookingTransDate
	--						WHERE BookingVehicleDriverID	= @ID
	--						  AND VehicleSizeID				= @VehicleSizeID
	--						  AND ID						= @BookingDriverTransID
	--					--END
						
	--					FETCH NEXT FROM FleetBookingVehicleTrans_2 INTO	@BookingDriverTransID , @FromDate , @ToDate
	--				END
	--				CLOSE FleetBookingVehicleTrans_2 
	--				DEALLOCATE FleetBookingVehicleTrans_2

	--			END

	--		END

	--	FETCH NEXT FROM FleetBookingVehicleTrans_1 INTO	@BookingTransID	, @BookingVehicleTransID	, @BookingTransDate	, 
	--													@Qty			, @VehicleModelID
	--	END
	--	CLOSE FleetBookingVehicleTrans_1 
	--	DEALLOCATE FleetBookingVehicleTrans_1

	--	FETCH NEXT FROM FleetBookingVehicleTrans INTO	@VehicleSizeID
	--END
	--CLOSE FleetBookingVehicleTrans 
	--DEALLOCATE FleetBookingVehicleTrans

	DELETE FROM FleetBookingVehicleDriverTransDetails
		WHERE BookingVehicleDriverID		= @ID

	DECLARE FleetBookingTrans CURSOR FOR 
		SELECT	FBT.ID				, FBVT.ID					, FBT.BookingDate		, 
				FBVT.VehicleSizeID	, 
				FBVT.Qty			, FBVT.VehicleModelID
			FROM FleetBookingTrans FBT
					INNER JOIN FleetBookingVehicleTrans FBVT	ON	FBT.ID			= FBVT.BookingTransID 
																AND FBT.BookingID	= FBVT.BookingID
				WHERE FBT.BookingID			= @BookingID
				  AND ISNULL(FBVT.Qty , 0)	> 0

	OPEN FleetBookingTrans 

	FETCH NEXT FROM FleetBookingTrans INTO	@BookingTransID	, @BookingVehicleTransID	, @BookingTransDate	, 
											@VehicleSizeID	, 
											@Qty			, @VehicleModelID
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		
		IF ISNULL(@Qty , 0)	> 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM FleetBookingVehicleDriverTransDetails
			WHERE BookingID						= @BookingID
			  AND BookingTransID				= @BookingTransID
			  AND VehicleSizeID					= @VehicleSizeID
			  AND ISNULL(VehicleModelID , 0)	= ISNULL(@VehicleModelID , ISNULL(VehicleModelID , 0))

			IF ISNULL(@Qty , 0) > ISNULL(@TransCount , 0)
			BEGIN
				
				SET @Count = ISNULL(@TransCount , 0)

				SET @StartFrom	= @Count
				SET @EndTo		= @Qty

				WHILE (@StartFrom < @EndTo)
				BEGIN
				
					INSERT INTO FleetBookingVehicleDriverTransDetails
						(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleDriverID	, 
							BookingDate			, 
							VehicleSizeID		,
							VehicleModelID		, StatusID			, 
							VehicleID			, DriverID			, PlateNo			, 
							CreatedUser			, CreatedDate		, Note
						)
					VALUES
						(	@CompanyID			, @BookingID		, @BookingTransID	, @ID						, 
							@BookingTransDate	, 
							@VehicleSizeID	,
							@VehicleModelID		, 'Pending'			, 
							NULL				, NULL				, NULL				, 
							@UserID				, GETDATE()			, ''
						)

					SET @StartFrom = @StartFrom + 1
		
				END
			END
			ELSE IF ISNULL(@Qty , 0) < ISNULL(@TransCount , 0)
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'There is a difference in the number of vehicles - Line : ' + CONVERT(VARCHAR(10), @BookingTransID)
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد فرق في عدد المركبات - السطر :' + CONVERT(VARCHAR(10), @BookingTransID)

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		END
		ELSE 
		BEGIN
			
			SELECT @TransCount = COUNT(ID)
				FROM FleetBookingVehicleDriverTransDetails
			WHERE BookingID						= @BookingID
			  AND BookingTransID				= @BookingTransID
			  AND VehicleSizeID					= @VehicleSizeID
			  AND ISNULL(VehicleModelID , 0)	= ISNULL(@VehicleModelID , ISNULL(VehicleModelID , 0))

			IF ISNULL(@Qty , 0) < ISNULL(@TransCount , 0)
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is a difference in the number of vehicles - Line : ' + CONVERT(VARCHAR(10), @BookingTransID)
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد فرق في عدد المركبات - السطر :' + CONVERT(VARCHAR(10), @BookingTransID)

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		FETCH NEXT FROM FleetBookingTrans INTO	@BookingTransID	, @BookingVehicleTransID	, @BookingTransDate	, 
												@VehicleSizeID	, 
												@Qty			, @VehicleModelID
	END
	CLOSE FleetBookingTrans 
	DEALLOCATE FleetBookingTrans

END



-- SQL_STORED_PROCEDURE FleetBookingVehicleDrivers_Open

CREATE PROCEDURE[dbo].[FleetBookingVehicleDrivers_Open] 
	@MenuID INT, @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingVehicleID				INT					DECLARE	@BookingID				INT	
	DECLARE	@BookingTransID					INT	
	
	SELECT @BookingVehicleID = ID 
		FROM FleetBookingVehicleDrivers
	WHERE BookingID = @ID

	IF @BookingVehicleID IS NULL
	BEGIN

		INSERT INTO FleetBookingVehicleDrivers
			(	CompanyID	, BookingID		, CreatedUser	, CreatedDate	)
		VALUES
			(	@CompanyID	, @ID			, @UserID		, GETDATE()		)
	
	END

END



-- SQL_STORED_PROCEDURE FleetBookingVehicles_Create

CREATE PROCEDURE[dbo].[FleetBookingVehicles_Create] 
	@MenuID INT, @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingVehicleID				INT					DECLARE	@BookingID					INT	
	DECLARE	@BookingTransID					INT					DECLARE @BookingTransDate			DATE
	DECLARE	@BookingStatusID				VARCHAR(50)

	DECLARE	@BookingVehicleID_New			INT					DECLARE	@BookingVehicleID_Old		INT
	DECLARE	@BookingVehicleTransID			INT

	DECLARE @VehicleSizeID					INT					DECLARE @VehicleCategoryID			INT
	DECLARE @VehicleModelID					INT

	DECLARE @AllVehicles					INT					DECLARE @WaitingQty					INT
	DECLARE @ConfirmedQty					INT					DECLARE @AvilableQty				INT

	DECLARE	@TransID						INT					DECLARE @TransCount_Trans			INT
	DECLARE @TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@BookingID			= BookingID			,
			@BookingTransID		= BookingTransID
		FROM FleetBookingVehicles
	WHERE ID = @ID

	SELECT	@BookingStatusID = BookingStatusID
		FROM FleetBooking
	WHERE ID = @BookingID
	
	IF @BookingStatusID IN ('Invoiced' , 'Invoiced_Fetched')
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' This Booking is under Invoice' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هذا الحجز تحت الفاتورة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount_Trans = 0

	SELECT @TransCount_Trans = COUNT(ID) 
		FROM FleetBookingVehicleTrans
	WHERE BookingVehicleID = @ID

	IF ISNULL(@TransCount_Trans ,0) > 0
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM FleetBookingVehicleTrans
		WHERE BookingVehicleID	= @ID
		  AND ISNULL(Qty ,0)	> 0

		IF ISNULL(@TransCount ,0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Please enter the Vehicle Qty '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى إدخال عدد المركبات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		DELETE FROM FleetBookingVehicleTrans
			WHERE BookingVehicleID	= @ID
			  AND ISNULL(Qty ,0)	<= 0

		SET @TransCount = 0

	END

	DECLARE FleetBookingVehicleTrans CURSOR FOR 
		SELECT	FBT.ID				, FBVT.ID					, FBT.BookingDate		, 
				FBVT.VehicleSizeID	, FBVT.VehicleCategoryID	, FBVT.VehicleModelID
			FROM FleetBookingTrans FBT
					LEFT OUTER JOIN FleetBookingVehicleTrans FBVT	ON	FBT.ID			= FBVT.BookingTransID
																	AND FBT.BookingID	= FBVT.BookingID
				WHERE FBT.BookingID			= @BookingID
				  AND FBT.ID				= @BookingTransID
				  AND FBVT.BookingVehicleID	= @ID

	OPEN FleetBookingVehicleTrans 

	FETCH NEXT FROM FleetBookingVehicleTrans INTO	@TransID		, @BookingVehicleTransID	, @BookingTransDate	, 
													@VehicleSizeID	, @VehicleCategoryID		, @VehicleModelID
		
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		
		SELECT @AllVehicles		= DBO.FleetVehicles_GetAllActive( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		SELECT @WaitingQty		= DBO.FleetVehicles_GetWaiting( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		SELECT @ConfirmedQty	= DBO.FleetVehicles_GetConfirmed( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		SELECT @AvilableQty		= DBO.FleetVehicles_GetAvailable( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		UPDATE FleetBookingVehicleTrans
			SET AvailableQty	= @AvilableQty	,
				WaitingQty		= @WaitingQty	,
				TotalQty		= @AllVehicles	,
				ConfirmedQty	= @ConfirmedQty
		WHERE ID				= @BookingVehicleTransID
		  AND BookingVehicleID	= @ID 

		FETCH NEXT FROM FleetBookingVehicleTrans INTO	@TransID		, @BookingVehicleTransID	, @BookingTransDate	, 
														@VehicleSizeID	, @VehicleCategoryID		, @VehicleModelID

	END
	CLOSE FleetBookingVehicleTrans 
	DEALLOCATE FleetBookingVehicleTrans

END



-- SQL_STORED_PROCEDURE FleetBookingVehicles_Fetch

CREATE PROCEDURE[dbo].[FleetBookingVehicles_Fetch] 
	@MenuID INT, @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN

	DECLARE	@BookingVehicleID				INT					DECLARE	@BookingID					INT	
	DECLARE	@BookingTransID					INT					DECLARE @BookingTransDate			DATE
	DECLARE	@BookingStatusID				VARCHAR(50)

	DECLARE @VehicleSizeID					INT					DECLARE @VehicleCategoryID			INT
	DECLARE @VehicleModelID					INT

	DECLARE @AllVehicles					INT					DECLARE @WaitingQty					INT
	DECLARE @ConfirmedQty					INT					DECLARE @AvilableQty				INT

	DECLARE @StartFrom						INT					DECLARE @EndTo						INT

	DECLARE @BookingVehicleTransID			INT

	DECLARE @TransID						INT
	DECLARE @TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@BookingVehicleID	= ID				,
			@BookingID			= BookingID			,
			@BookingTransID		= BookingTransID
		FROM FleetBookingVehicles
	WHERE ID = @ID

	SELECT	@BookingStatusID = BookingStatusID
		FROM FleetBooking
	WHERE ID = @BookingID
	
	IF @BookingStatusID IN ('Invoiced' , 'Invoiced_Fetched')
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' This Booking is under Invoice' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هذا الحجز تحت الفاتورة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID) 
		FROM FleetBookingVehicleTrans
	WHERE BookingVehicleID = @ID

	INSERT INTO FleetBookingVehicleTrans
		(	CompanyID			, BookingID			, BookingTransID	, BookingVehicleID		, 
			VehicleSizeID		, VehicleCategoryID	, VehicleModelID	,
			Qty					, TotalQty			, WaitingQty		, 
			ConfirmedQty		, AvailableQty		, NumberOfPassengers, 
			CreatedUser			, CreatedDate		, Note
		)
	SELECT	@CompanyID			, @BookingID		, @BookingTransID	, @ID					, 
			FVS.ID				, NULL				, NULL				,
			0					, 0					, 0					, 
			0					, 0					, 0					,
			@UserID				, GETDATE()			, ''
		FROM FleetVehicleSizes FVS
	WHERE FVS.ID NOT IN (SELECT VehicleSizeID FROM FleetBookingVehicleTrans WHERE BookingVehicleID = @ID)

	UPDATE FBVT
		SET VehicleCategoryID = (SELECT TOP 1 ID FROM FleetVehicleCategories FVC WHERE FVC.VehicleSizeID = FBVT.VehicleSizeID )
	FROM FleetBookingVehicleTrans FBVT
	WHERE BookingID			= @BookingID
	  AND BookingTransID	= @BookingTransID
	  AND BookingVehicleID	= @ID

	DECLARE FleetBookingVehicleTrans CURSOR FOR 
		SELECT	FBT.ID				, FBVT.ID					, FBT.BookingDate		,
				FBVT.VehicleSizeID	, FBVT.VehicleCategoryID	, FBVT.VehicleModelID
			FROM FleetBookingTrans FBT
					LEFT OUTER JOIN FleetBookingVehicleTrans FBVT	ON	FBT.ID			= FBVT.BookingTransID
																	AND FBT.BookingID	= FBVT.BookingID
				WHERE FBT.BookingID			= @BookingID
				  AND FBT.ID				= @BookingTransID
				  AND FBVT.BookingVehicleID	= @ID

	OPEN FleetBookingVehicleTrans

	FETCH NEXT FROM FleetBookingVehicleTrans INTO	@TransID		, @BookingVehicleTransID	, @BookingTransDate	, 
													@VehicleSizeID	, @VehicleCategoryID		, @VehicleModelID

	WHILE @@FETCH_STATUS = 0 
	BEGIN
		
		SELECT @AllVehicles		= DBO.FleetVehicles_GetAllActive( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		SELECT @WaitingQty		= DBO.FleetVehicles_GetWaiting( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		SELECT @ConfirmedQty	= DBO.FleetVehicles_GetConfirmed( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		SELECT @AvilableQty		= DBO.FleetVehicles_GetAvailable( @CompanyID , @BookingTransDate , @VehicleSizeID , @VehicleModelID)

		UPDATE FleetBookingVehicleTrans
			SET AvailableQty	= @AvilableQty	,
				WaitingQty		= @WaitingQty	,
				TotalQty		= @AllVehicles	,
				ConfirmedQty	= @ConfirmedQty
		WHERE ID				= @BookingVehicleTransID
		  AND BookingVehicleID	= @ID 

		FETCH NEXT FROM FleetBookingVehicleTrans INTO	@TransID		, @BookingVehicleTransID	, @BookingTransDate	, 
														@VehicleSizeID	, @VehicleCategoryID		, @VehicleModelID

	END
	CLOSE FleetBookingVehicleTrans 
	DEALLOCATE FleetBookingVehicleTrans

END


-- SQL_STORED_PROCEDURE FleetBookingVehicles_Open


CREATE PROCEDURE[dbo].[FleetBookingVehicles_Open] 
	@MenuID INT, @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingVehicleID				INT					DECLARE	@BookingID				INT	
	DECLARE	@BookingTransID					INT					DECLARE @BookingDate			DATE
	
	SELECT @BookingVehicleID = ID 
		FROM FleetBookingVehicles
	WHERE BookingTransID = @ID

	SELECT	@BookingID		= BookingID		,
			@BookingDate	= BookingDate 
		FROM FleetBookingTrans
	WHERE ID = @ID

	IF @BookingVehicleID IS NULL
	BEGIN

		INSERT INTO FleetBookingVehicles
			(	CompanyID	, BookingID		, BookingTransID	, 
				BookingDate	, CreatedUser	, CreatedDate	
			)
		VALUES
			(	@CompanyID	, @BookingID	, @ID				, 
				@BookingDate, @UserID		, GETDATE()		
			)
	
	END
	ELSE
	BEGIN

		UPDATE FleetBookingVehicles
			SET BookingDate	= @BookingDate
		WHERE ID = @BookingVehicleID
	
	END

END



-- SQL_STORED_PROCEDURE FleetDriverRpt_Create

CREATE PROCEDURE[dbo].[FleetDriverRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @LicensePeriodRangeID				VARCHAR(50)
	DECLARE @LicenseFromDate					DATE				DECLARE @LicenseToDate					DATE

	DECLARE	@Companies							VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Drivers							VARCHAR(250)
	DECLARE @DriversDescriptionEn				VARCHAR(MAX)		DECLARE @DriversDescriptionAr			VARCHAR(MAX)

	DECLARE @LicenseTypes						VARCHAR(250)
	DECLARE @LicenseTypesDescriptionEn			VARCHAR(MAX)		DECLARE @LicenseTypesDescriptionAr		VARCHAR(MAX)
	
	DECLARE @DriverStatus						VARCHAR(250)
	DECLARE @DriverStatusDescriptionEn			VARCHAR(MAX)		DECLARE @DriverStatusDescriptionAr		VARCHAR(MAX)

	SELECT	@Companies							= Companies								,
			@LicensePeriodRangeID				= LicensePeriodRangeID					, 
			@LicenseFromDate					= CONVERT(DATE,LicenseFromDate	)		,
			@LicenseToDate						= CONVERT(DATE,LicenseToDate	)		,
			@Drivers							= Drivers								,
			@DriverStatus						= DriverStatus
		FROM FleetDriverRpt
	WHERE ID = @ID

	DELETE FROM FleetDriverTemp
		WHERE RptID = @ID

	IF @LicensePeriodRangeID IS NOT NULL
	BEGIN
		SET	@LicenseFromDate	= DBO.GenPeriodRanges_GetFromDate(@LicensePeriodRangeID)
		SET @LicenseToDate		= DBO.GenPeriodRanges_GetToDate(@LicensePeriodRangeID) 
	END

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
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

	--### @FleetDrivers
	SELECT @ID AS RptID , ID AS DriverID , DescriptionEn , DescriptionAr INTO #Drivers
		FROM FleetDrivers
	WHERE ISNULL(@Drivers , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Drivers , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Drivers , '') = ''
	BEGIN

		SET	@Drivers				= NULL
		SET @DriversDescriptionEn	= 'All'
		SET @DriversDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @DriversDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Drivers
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @DriversDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Drivers
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @DriverStatus
	SELECT @ID AS RptID , ID AS DriverStatusID , DescriptionEn	, DescriptionAr INTO #DriverStatus
		FROM FleetDriverStatus
	WHERE ISNULL(@DriverStatus , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@DriverStatus , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@DriverStatus , '') = ''
	BEGIN

		SET	@DriverStatus				= NULL
		SET @DriverStatusDescriptionEn	= 'All'
		SET @DriverStatusDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @DriverStatusDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #DriverStatus
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @DriverStatusDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #DriverStatus
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END
	
	UPDATE FleetDriverRpt
		SET CompanyID						= @CompanyID					,
			Companies						= @Companies					,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn		,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr		,
			DriversDescriptionEn			= @DriversDescriptionEn			,
			DriversDescriptionAr			= @DriversDescriptionAr			,
			DriverStatusDescriptionEn		= @DriverStatusDescriptionEn	,
			DriverStatusDescriptionAr		= @DriverStatusDescriptionAr	,
			LicenseFromDate					= @LicenseFromDate				,
			LicenseToDate					= @LicenseToDate
	WHERE ID = @ID

	INSERT INTO FleetDriverTemp
		(	CompanyID		, RptID						, 
			DriverID		, DriverCode				, DriverDescriptionEn		, DriverDescriptionAr		, 
			EmpID			, EmpDescriptionEn			, EmpDescriptionAr			, ProjectID					,
			OrgID			, OrgDescriptionEn			, OrgDescriptionAr			, VehicleID					,
			DriverStatusID	, DriverStatusDescriptionEn	, DriverStatusDescriptionAr	, VehicleStatusID			,
			PhoneNumber		, LicenseType				, LicenseTypeDescriptionEn	, LicenseTypeDescriptionAr	, 
			LicenseNo		, LicenseStartDate			, LicenseEndDate
		)
	SELECT	@CompanyID		, @ID						, 
			FD.ID			, FD.Code					, FD.DescriptionEn			, FD.DescriptionAr			, 
			FD.EmpID		, ET.FullNameEn				, ET.FullNameAr				, FD.ProjectID				,
			FD.OrgID		, Org.DescriptionEn			, Org.DescriptionAr			, FV.ID						,
			DriverStatusID	, FDS.DescriptionEn			, FDS.DescriptionAr			, FV.VehicleStatusID		,
			PhoneNumber		, LicenseType				, NULL						, NULL						, 
			FD.LicenseNo	, FD.LicenseStartDate		, FD.LicenseEndDate
		FROM FleetDrivers FD
				LEFT JOIN HrEmpTable			ET	ON	ET.ID				= FD.EmpID
				LEFT JOIN HrOrganizations		Org	ON	Org.ID				= FD.OrgID
				LEFT JOIN FleetDriverStatus		FDS	ON	FDS.ID				= FD.DriverStatusID
				LEFT JOIN FleetVehicles			FV	ON	FV.CurrentDriverID	= FD.ID
	WHERE (@Companies							IS NULL
		OR FD.CompanyID							IN (SELECT #Companies.CompanyID			FROM #Companies		WHERE RptID = @ID))	
	  AND (@Drivers								IS NULL 
		OR FD.ID								IN (SELECT #Drivers.DriverID			FROM #Drivers		WHERE RptID = @ID))
	 AND (@DriverStatus							IS NULL
		OR FD.DriverStatusID					IN (SELECT #DriverStatus.DriverStatusID	FROM #DriverStatus	WHERE RptID = @ID))
	 AND ISNULL(CONVERT(DATE , FD.LicenseEndDate	),  '01-01-1700')	>= ISNULL(@LicenseFromDate	, ISNULL(CONVERT(DATE , FD.LicenseEndDate),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , FD.LicenseEndDate	),  '01-01-1700')	<= ISNULL(@LicenseToDate	, ISNULL(CONVERT(DATE , FD.LicenseEndDate	),'01-01-1700'))

END


-- SQL_STORED_PROCEDURE FleetDrivers_Create


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetDrivers_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @DriverID					INT					DECLARE	@DriverCode					VARCHAR(50)
	DECLARE	@DriverStatusID				VARCHAR(50)			DECLARE @FleetDriverSeqID				INT	
	DECLARE @DriverDate					DATE

	DECLARE	@TransID						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@DriverID				= ID				, 
			@DriverStatusID		= DriverStatusID	, 
			@DriverCode			= Code
		FROM FleetDrivers
	WHERE ID = @ID
	
	SET @DriverDate = GETDATE()

	IF @DriverStatusID IN( 'Active' , 'In Active', 'On Duty')
	BEGIN

		IF @DriverCode = '****'
		BEGIN
					
			SELECT @FleetDriverSeqID = FleetDriverSeqID 
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetDriverSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Driver Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم السائقين غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@FleetDriverSeqID		,
													@CompanyID				, @DriverDate			, 
													@DriverCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			-- Update FleetDrivers
			UPDATE FleetDrivers
				SET Code = @DriverCode
			WHERE ID = @ID
						
		END

	END
	
END




-- SQL_STORED_PROCEDURE FleetFuelIntakes_Create


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetFuelIntakes_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@FuelIntakesCode							VARCHAR(50)
	DECLARE	@TransactionStatusID						VARCHAR(50)			DECLARE @FleetFuelIntakesSeqID				INT	
	DECLARE @TransactionDate							DATE
	DECLARE @StationID									INT					DECLARE	@VendID								INT	
	
	DECLARE @Amount										DECIMAL(18,6)		DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)		DECLARE @DiscountPerUnit					DECIMAL(18,6)
	DECLARE @DiscountTotal								DECIMAL(18,6)		DECLARE @DiscountTypeID						INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)		DECLARE @TaxAmount							DECIMAL(18,6)

	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)

	DECLARE	@ErrorMessage								VARCHAR(255)

	SELECT	@FuelIntakesCode		= Code							, @TransactionStatusID		= TransactionStatusID				, 
			@TransactionDate		= TransactionDate				, @StationID				= StationID							,
			@Amount					= ISNULL(Amount,0)				,
			@DiscountTotal			= DiscountTotal					, @DiscountTotal			= ISNULL(DiscountTotal	, 0)		, 
			@DiscountTotal			= ISNULL(DiscountTotal , 0)		, @DiscountPerUnit			= ISNULL(DiscountPerUnit, 0)		,
			@TaxAmount				= ISNULL(TaxAmount,0)			,
			@CurrencyID				= CurrencyID					, @DiscountPercentage		= DiscountPercentage				,
			@ExchangeRate			= ExchangeRate
		FROM FleetFuelIntakes
	WHERE ID = @ID
	
	SELECT @VendID = VendID
		FROM FleetServiceStations
	WHERE ID = @StationID

	IF @TransactionStatusID =  'Created'
	BEGIN
	--- Genrate code for The Transaction  -- 

		IF @FuelIntakesCode = '****'
		BEGIN  
	
			SELECT @FleetFuelIntakesSeqID  =  FleetFuelIntakesSeqID
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetFuelIntakesSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Fuel Intakes Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم تعبئة الوقود  غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END	

			EXECUTE SysSequences_GenerateSequence	@FleetFuelIntakesSeqID		,
													@CompanyID					, @TransactionDate		, 
													@FuelIntakesCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
		-- Update Fleet Fuel Intakes BY the new code --

			UPDATE FleetFuelIntakes
				SET Code = @FuelIntakesCode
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransactionDate)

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

		--### ### ### ### ### Currency ### ### ### ### ###
		UPDATE FleetFuelIntakes
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE ID = @ID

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

		SET @MainCurrencyAmount					= @Amount * @ExchangeRate
		SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

		SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)
		SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

		SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
		SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

		SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate

		SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

		IF @DiscountTotal > @Amount
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END

		UPDATE FleetFuelIntakes
			SET VendID								= @VendID								,
				DiscountTotal						= @DiscountTotal						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				MainCurrencyAmount					= @MainCurrencyAmount					,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
				NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				NetTotalAfterTax					= @NetTotalAfterDiscount				,
				MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
				DiscountPerUnit						= @DiscountPerUnit						,
				DiscountPercentage					= @DiscountPercentage					,
				TaxAmount							= 0
		WHERE ID = @ID

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetFuelIntakes'	, @ID			, NULL			,
														NULL				, NULL			, NULL			,
														NULL				, NULL			, NULL			,
														@CompanyID			, @UserID		, @LanguageID

	END
	
END


-- SQL_STORED_PROCEDURE FleetFuelIntakes_FinalApprove
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetFuelIntakes_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FuelIntakesCode						VARCHAR(50)				DECLARE	@TransactionStatusID					VARCHAR(50)			
	DECLARE @VoucherDate							DATE					DECLARE @StationID								INT
	DECLARE @VehicleID								INT						DECLARE @FuelTypeID								INT	
	DECLARE @VehicleTypeID							VARCHAR(50)	

	DECLARE @Amount									DECIMAL(18,6)			
	DECLARE @NetTotalBeforeDiscount					DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage						DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)	

	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE	@ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)
	
	DECLARE	@VendID									INT	
	DECLARE	@VendPostingProfileID					INT						DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate						DATE					
	DECLARE	@VendNameEn								VARCHAR(250)			DECLARE	@VendNameAr								VARCHAR(250)	

	DECLARE @ID_Journal								INT						DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID							INT						DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID								VARCHAR(50)

	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @VehicleStatusID						VARCHAR(50)				DECLARE @RentAgreementID						INT
	DECLARE @LastDriverID							INT						DECLARE @CurrentDriverID						INT
	DECLARE @LastDriverCode							VARCHAR(50)				DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo								VARCHAR(50)				DECLARE @LogDate								DATE
	DECLARE	@OrgID									INT						DECLARE	@ProjectID								INT

	DECLARE @DescriptionEn							VARCHAR(250)			DECLARE @DescriptionAr							VARCHAR(250)	

	DECLARE @ReferenceTableName						VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate							DATE
	DECLARE @Note									VARCHAR(250)

	DECLARE	@ErrorMessage							VARCHAR(250)


	SELECT	@FuelIntakesCode					= Code											, @TransactionStatusID				= TransactionStatusID						, 
			@VoucherDate						= TransactionDate								, @StationID						= StationID									,
			@Amount								= Amount										, @FuelTypeID						= FuelTypeID								,
			@DescriptionEn						= DescriptionEn									, @DescriptionAr					= DescriptionAr								, 
			@NetTotalBeforeDiscount				= ISNULL(NetTotalBeforeDiscount,0)				, @VehicleID						= VehicleID									,		 
			@NetTotalAfterDiscount				= ISNULL(NetTotalAfterDiscount,0)				, @NetTotalAfterTax					= ISNULL(NetTotalAfterTax,0)				,
			@TaxAmount							= ISNULL(TaxAmount,0)							, 								 
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	, @CurrencyID						= CurrencyID								, 								 
			@ExchangeRate						= ExchangeRate									, @MainCurrencyNetTotalAfterTax		= ISNULL(MainCurrencyNetTotalAfterTax,0)	,
            @MainCurrencyID						= MainCurrencyID	
		FROM FleetFuelIntakes
	WHERE ID = @ID
	
	SET @LogDate = GETDATE()

	SELECT @VendID = VendID
		FROM FleetServiceStations
	WHERE ID = @StationID

	SELECT	@VendNameEn				= DescriptionEn			,
			@VendNameAr				= DescriptionAr			,
			@VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID			= PaymentTermID
		FROM VendTable
	WHERE ID = @VendID

	SELECT	@VehicleTypeID		= VehicleTypeID		,
			@VendID				= VendID			,
			@VehicleStatusID	= VehicleStatusID	, 
			@CurrentDriverID	= CurrentDriverID	, 
			@LastDriverID		= LastDriverID		,
			@PlateNo			= PlateNo			,
			@ProjectID			= ProjectID			,
			@OrgID				= OrgID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SELECT @LastDriverCode = Code
		FROM FleetDrivers
	WHERE ID = @LastDriverID

	SELECT @CurrentDriverCode = Code
		FROM FleetDrivers
	WHERE ID = @CurrentDriverID

	IF @TransactionStatusID = 'Requested'
	BEGIN
		
		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		IF ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @FuelIntakesCode
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			SET @CreatedUser			= @UserID		SET @CreatedDate			= GETDATE()


			SET @ReferenceTableName		= 'FleetFuelIntakes'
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
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		SELECT @LedgerAccountID = FuelLedgerAccountID	
			FROM FleetPostingProfile
		WHERE VehicleTypeID = @VehicleTypeID

		IF @LedgerAccountID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Expense Ledger Account is not defined in Ledger Type'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'حساب المصاريف غير معرف في انواع الدفتر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		IF @VendID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'the Vendor is not defind'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'المورد غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @PaymentTermID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Payment Term IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'شرط دفع غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @VendPostingProfileID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Vendor Posting Profile IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN

			EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal							, @VoucherID	, 
														'Vendor'						, @VendID								,
														0								, @NetTotalAfterTax						,
														0								, @MainCurrencyNetTotalAfterTax			, 
														@CurrencyID						, @ExchangeRate							,
														@VendPostingProfileID			, @PaymentTermID						, NULL			,
														@DescriptionAr					, @DescriptionEn						, 
														NULL							, NULL									, NULL			,
														@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
														NULL							, @CompanyID							, 
														@UserID							, @LanguageID							, 
														@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
														@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal							,				
																0								, @NetTotalAfterTax						,
																0								, @MainCurrencyNetTotalAfterTax			,
																NULL							, @ExchangeRate							,
																@ID_Journal_Trans				, 										
																@ReferenceTableName				, @ReferenceTableRecordID				,
																'Journal Trans'					, @ReferenceTableRecordID				,
																NULL							,
																0								, ''									,
																0								, NULL									,
																@VendInvoiceDueDate				,
																0								, @CompanyID							,
																@UserID							, @LanguageID

			EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal					, @VoucherID		, 
														'Ledger'							, @LedgerAccountID				, 
														@NetTotalAfterDiscount				, 0								,
														@MainCurrencyNetTotalAfterDiscount	, 0								, 
														@CurrencyID							, @ExchangeRate					,
														NULL								, NULL							, NULL				,
														@DescriptionAr						, @DescriptionEn				, 
														NULL								, NULL							, NULL				, 
														@ReferenceTableName					, @ReferenceTableRecordID		, ''				,
														NULL								, @CompanyID					, 
														@UserID								, @LanguageID					, 
														@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT		, 
														@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT
			
			EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, @NetTotalAfterTax			,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT

		END

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetFuelIntakes'	, @ID		, @ID_Journal	, 
														@VoucherID			, 'Posted'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID
		END

		UPDATE FleetFuelIntakes
			SET TransactionStatusID		= 'Posted'		,
				VendID					= @VendID		,
				LedgerVoucherID			= @VoucherID	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetFuelIntakes_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetFuelIntakes_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransactionStatusID			VARCHAR(50)
	DECLARE @TransactionDate				DATE				DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@TransactionStatusID   = TransactionStatusID	, 
			@TransactionDate	   = TransactionDate
		FROM FleetFuelIntakes
	WHERE ID = @ID
	
	IF @TransactionStatusID =  'Created'
	BEGIN
	
		UPDATE FleetFuelIntakes
			SET TransactionStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetFuelIntakes_Reject

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetFuelIntakes_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransactionStatusID			VARCHAR(50)
	DECLARE @TransactionDate				DATE			DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@TransactionStatusID   = TransactionStatusID	, 
			@TransactionDate	   = TransactionDate
		FROM FleetFuelIntakes
	WHERE ID = @ID
	
	IF @TransactionStatusID IN('Created','Requested')
	BEGIN
	
		UPDATE FleetFuelIntakes
			SET TransactionStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created or Requested '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetIdleRentedVehiclesRpt_Create

CREATE PROCEDURE[dbo].[FleetIdleRentedVehiclesRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate							DATE

	DECLARE	@Vendors							VARCHAR(250)		
	DECLARE @VendorsDescriptionEn				VARCHAR(MAX)		DECLARE @VendorsDescriptionAr			VARCHAR(MAX)

	DECLARE	@Vehicles							VARCHAR(250)		
	DECLARE @VehiclesDescriptionEn				VARCHAR(MAX)		DECLARE @VehiclesDescriptionAr			VARCHAR(MAX)

	DECLARE	@Projects							VARCHAR(250)		
	DECLARE @ProjectsDescriptionEn				VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)

	DECLARE	@Organizations						VARCHAR(250)		
	DECLARE @OrganizationsDescriptionEn			VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @RentAgreements						VARCHAR(250)
	DECLARE @RentAgreementsDescriptionEn		VARCHAR(MAX)		DECLARE @RentAgreementsDescriptionAr	VARCHAR(MAX)

	DECLARE @MonthDaysAsID						VARCHAR(50)

	DECLARE @RentInvoiceTransID					INT						DECLARE @ContractID_T					INT
	DECLARE @FromDate_C							DATE					DECLARE @ToDate_C						DATE
	DECLARE @FromDate_T							DATE					DECLARE @ToDate_T						DATE
	DECLARE @FromDate_Temp						DATE					DECLARE @OrginalAmount					DECIMAL(18,6)
	DECLARE @Amount_PerPeriod					DECIMAL(18,6)			DECLARE	@PeriodDay						INT	
	DECLARE	@MonthDays							INT						DECLARE @TotalAmount					DECIMAL(18,6)
	DECLARE @Amount_Sum							DECIMAL(18,6)		

	DECLARE @CurrencyID_T						VARCHAR(4)				DECLARE @ExchangeRate_T					DECIMAL(18,6)

	SELECT	@PeriodRangeID		= PeriodRangeID		, 
			@FromDate			= FromDate			, @ToDate				= ToDate			,
			@Vendors			= Vendors			, @RentAgreements		= RentAgreements	,
			@Projects			= Projects			, @Organizations		= Organizations		,
			@Vehicles			= Vehicles			
		FROM FleetIdleRentedVehiclesRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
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

	--### @Vehicles
	SELECT @ID AS ID , ID AS VehicleID , DescriptionEn , DescriptionAr INTO #Vehicles
		FROM FleetVehicles
	WHERE ISNULL(@Vehicles , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Vehicles , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Vehicles , '') = ''
	BEGIN
		SET @Vehicles				= NULL
		SET @VehiclesDescriptionEn = 'All'
		SET @VehiclesDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @VehiclesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Vehicles
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VehiclesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Vehicles
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--### @RentAgreements
	SELECT @ID AS ID , ID AS RentAgreementID , DescriptionEn , DescriptionAr INTO #RentAgreements
		FROM FleetRentAgreements
	WHERE ISNULL(@RentAgreements , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@RentAgreements , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@RentAgreements , '') = ''
	BEGIN
		SET	@RentAgreements				= NULL
		SET @RentAgreementsDescriptionEn	= 'All'
		SET @RentAgreementsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @RentAgreementsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #RentAgreements
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @RentAgreementsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #RentAgreements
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

	SELECT DISTINCT
			@ID							ID							, RC.RentAgreementID			RentAgreementID					, 
			V.CityID					CityID						, C.DescriptionEn				CityDescriptionEn				, 
			C.DescriptionAr				CityDescriptionAr			, V.ProjectID					ProjectID						, 
			P.Code						ProjectCode					, P.DescriptionEn				ProjectDescriptionEn			, 
			P.DescriptionAr				ProjectDescriptionAr		, V.ID							VehicleID						, 
			V.DescriptionEn				VehicleDescriptionEn		, V.DescriptionAr				VehicleDescriptionAr			, 						 
			V.VehicleStatusID			VehicleStatus				, D.ID							DriverID						, 
			ET.EntryNo					IqamaEntryNo				, D.DescriptionEn				DriverDescriptionEn				, 
			D.DescriptionAr				DriverDescriptionAr			, V.VehicleBrandID				VehicleBrandID					, 
			VB.DescriptionEn			VehicleBrandDescriptionEn	, VB.DescriptionAr				VehicleBrandDescriptionAr		,
			V.VehicleModelID			VehicleModelID				, VM.DescriptionEn				VehicleModelDescriptionEn		, 
			VM.DescriptionAr			VehicleModelDescriptionAr	, V.VehicleColorID				VehicleColorID					, 
			COL.DescriptionEn			VehicleColorDescriptionEn	, COL.DescriptionAr				VehicleColorDescriptionAr		, 						 
			PlateNo						PlateNo						, V.VendID						VendID							, 
			V.OrgID						OrgID						, ORG.DescriptionEn				OrgDescriptionEn				, 
			ORG.DescriptionAr			OrgDescriptionAr			, RC.ID							ContractID						, 
			RC.DescriptionEn			ContractDescriptionEn		, RC.DescriptionAr				ContractDescriptionAr			, 
			Amount						RentAmount					, ContractStartDate				ContractStartDate				, 
			RC.ContractDate				ContractDate				,
			ContractEndDate				ContractEndDate				, NULL							DeliveryToDriverDate			, 
			NULL						ReceiptFromDriverDate		, 0								IdleDaysSinceStopped			, 
			0							IdleDaysSinceContract		, 0								IdleCostAmount					, 
			ET.Code						EmpCode						, RC.CurrencyID					CurrencyID						,
			RC.ExchangeRate				ExchangeRate
			INTO #FleetRentContracts
		FROM FleetVehicles						V
			INNER JOIN FleetRentContracts		RC	ON V.ID					= RC.VehicleID
			--LEFT JOIN FleetVehicleDeliveries	VD	ON VD.VehicleID			= V.ID
			--LEFT JOIN FleetVehicleReceive		VR	ON V.ID					= VR.VehicleID
			LEFT JOIN FleetDrivers				D	ON V.CurrentDriverID	= D.ID
			LEFT JOIN HrEmpTable				ET	ON D.EmpID				= ET.ID
			LEFT JOIN VendTable					VT	ON V.VendID				= VT.ID
			LEFT JOIN HrOrganizations			ORG	ON V.OrgID				= ORG.ID
			LEFT JOIN ProjectTable				P	ON V.ProjectID			= P.ID
			LEFT JOIN FleetVehicleBrands		VB	ON V.VehicleBrandID		= VB.ID
			LEFT JOIN FleetVehicleModel			VM	ON V.VehicleModelID		= VM.ID
			LEFT JOIN GenCities					C	ON V.CityID				= C.ID
			LEFT JOIN FleetVehicleColors		COL	ON V.VehicleColorID		= COL.ID
	WHERE (@Vendors							IS NULL
			OR V.VendID						IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@Vehicles						IS NULL
			OR V.ID							IN (SELECT #Vehicles.VehicleID				FROM #Vehicles			WHERE ID = @ID))
	  AND (@Organizations					IS NULL
			OR V.OrgID						IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects						IS NULL
			OR V.ProjectID					IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@RentAgreements					IS NULL
			OR RC.RentAgreementID			IN (SELECT #RentAgreements.RentAgreementID	FROM #RentAgreements	WHERE ID = @ID))
	  AND CONVERT(DATE , RC.ContractDate)	>= ISNULL(CONVERT(DATE , @FromDate	)	, RC.ContractDate)
	  AND CONVERT(DATE , RC.ContractDate)	<= ISNULL(CONVERT(DATE , @ToDate	)	, RC.ContractDate)	 
	  AND RC.RentContractStatusID			= 'Approved'
	  AND V.VehicleStatusID					= 'Active'
	
	UPDATE #FleetRentContracts
		SET IdleDaysSinceContract	= ISNULL(DATEDIFF(DAY , ContractDate , @ToDate ) + 1,0)	
	WHERE ID			= @ID
	  AND VehicleStatus = 'Active' 
	
	SELECT DISTINCT
			1							ID							, NULL							RentAgreementID					, 
			V.CityID					CityID						, C.DescriptionEn				CityDescriptionEn				, 
			C.DescriptionAr				CityDescriptionAr			, V.ProjectID					ProjectID						, 
			P.Code						ProjectCode					, P.DescriptionEn				ProjectDescriptionEn			, 
			P.DescriptionAr				ProjectDescriptionAr		, V.ID							VehicleID						, 
			V.DescriptionEn				VehicleDescriptionEn		, V.DescriptionAr				VehicleDescriptionAr			, 						 
			V.VehicleStatusID			VehicleStatus				, D.ID							DriverID						, 
			ET.EntryNo					IqamaEntryNo				, D.DescriptionEn				DriverDescriptionEn				, 
			D.DescriptionAr				DriverDescriptionAr			, V.VehicleBrandID				VehicleBrandID					, 
			VB.DescriptionEn			VehicleBrandDescriptionEn	, VB.DescriptionAr				VehicleBrandDescriptionAr		,
			V.VehicleModelID			VehicleModelID				, VM.DescriptionEn				VehicleModelDescriptionEn		, 
			VM.DescriptionAr			VehicleModelDescriptionAr	, V.VehicleColorID				VehicleColorID					, 
			COL.DescriptionEn			VehicleColorDescriptionEn	, COL.DescriptionAr				VehicleColorDescriptionAr		, 						 
			PlateNo						PlateNo						, V.VendID						VendID							, 
			V.OrgID						OrgID						, ORG.DescriptionEn				OrgDescriptionEn				, 
			ORG.DescriptionAr			OrgDescriptionAr			, RC.ID							ContractID						, 
			RC.DescriptionEn			ContractDescriptionEn		, RC.DescriptionAr				ContractDescriptionAr			, 
			RC.Amount					RentAmount					, ContractStartDate				ContractStartDate				, 
			RC.ContractDate				ContractDate				,
			ContractEndDate				ContractEndDate				, DeliveryDate					DeliveryToDriverDate			, 
			NULL						ReceiptFromDriverDate		, 0								IdleDaysSinceStopped			, 
			0							IdleDaysSinceContract		, 0								IdleCostAmount					, 
			ET.Code						EmpCode						, NULL							CurrencyID						,
			NULL						ExchangeRate
			INTO #FleetVehicleDeliveries
		FROM FleetVehicles						V
			LEFT JOIN FleetRentContracts		RC	ON V.ID					= RC.VehicleID
			LEFT JOIN FleetVehicleDeliveries	VD	ON VD.VehicleID			= V.ID
			INNER JOIN FleetDrivers				D	ON V.CurrentDriverID	= D.ID
			LEFT JOIN HrEmpTable				ET	ON D.EmpID				= ET.ID
			LEFT JOIN VendTable					VT	ON V.VendID				= VT.ID
			LEFT JOIN HrOrganizations			ORG	ON V.OrgID				= ORG.ID
			LEFT JOIN ProjectTable				P	ON V.ProjectID			= P.ID
			LEFT JOIN FleetVehicleBrands		VB	ON V.VehicleBrandID		= VB.ID
			LEFT JOIN FleetVehicleModel			VM	ON V.VehicleModelID		= VM.ID
			LEFT JOIN GenCities					C	ON V.CityID				= C.ID
			LEFT JOIN FleetVehicleColors		COL	ON V.VehicleColorID		= COL.ID
	WHERE (@Vendors							IS NULL
			OR V.VendID						IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@Vehicles						IS NULL
			OR V.ID							IN (SELECT #Vehicles.VehicleID				FROM #Vehicles			WHERE ID = @ID))
	  AND (@Organizations					IS NULL
			OR V.OrgID						IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects						IS NULL
			OR V.ProjectID					IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@RentAgreements					IS NULL
			OR RC.RentAgreementID			IN (SELECT #RentAgreements.RentAgreementID	FROM #RentAgreements	WHERE ID = @ID))
	  AND CONVERT(DATE , VD.DeliveryDate)	>= ISNULL(CONVERT(DATE , @FromDate	)	, VD.DeliveryDate)
	  AND CONVERT(DATE , VD.DeliveryDate)	<= ISNULL(CONVERT(DATE , @ToDate	)	, VD.DeliveryDate)	 
	  AND DeliveryStatusID					= 'Approved'
	  AND V.VehicleStatusID					= 'Delivered'

	UPDATE #FleetVehicleDeliveries
		SET IdleDaysSinceContract	= ISNULL(DATEDIFF(DAY , ContractDate , DeliveryToDriverDate ) + 1	,0)
	WHERE ID			= @ID
	  AND VehicleStatus = 'Delivered' 
	
	SELECT DISTINCT
			1							ID							, NULL							RentAgreementID					, 
			V.CityID					CityID						, C.DescriptionEn				CityDescriptionEn				, 
			C.DescriptionAr				CityDescriptionAr			, V.ProjectID					ProjectID						, 
			P.Code						ProjectCode					, P.DescriptionEn				ProjectDescriptionEn			, 
			P.DescriptionAr				ProjectDescriptionAr		, V.ID							VehicleID						, 
			V.DescriptionEn				VehicleDescriptionEn		, V.DescriptionAr				VehicleDescriptionAr			, 						 
			V.VehicleStatusID			VehicleStatus				, D.ID							DriverID						, 
			ET.EntryNo					IqamaEntryNo				, D.DescriptionEn				DriverDescriptionEn				, 
			D.DescriptionAr				DriverDescriptionAr			, V.VehicleBrandID				VehicleBrandID					, 
			VB.DescriptionEn			VehicleBrandDescriptionEn	, VB.DescriptionAr				VehicleBrandDescriptionAr		,
			V.VehicleModelID			VehicleModelID				, VM.DescriptionEn				VehicleModelDescriptionEn		, 
			VM.DescriptionAr			VehicleModelDescriptionAr	, V.VehicleColorID				VehicleColorID					, 
			COL.DescriptionEn			VehicleColorDescriptionEn	, COL.DescriptionAr				VehicleColorDescriptionAr		, 						 
			PlateNo						PlateNo						, V.VendID						VendID							, 
			V.OrgID						OrgID						, ORG.DescriptionEn				OrgDescriptionEn				, 
			ORG.DescriptionAr			OrgDescriptionAr			, RC.ID							ContractID						, 
			RC.DescriptionEn			ContractDescriptionEn		, RC.DescriptionAr				ContractDescriptionAr			, 
			RC.Amount					RentAmount					, ContractStartDate				ContractStartDate				, 
			RC.ContractDate				ContractDate				,
			ContractEndDate				ContractEndDate				, NULL							DeliveryToDriverDate			, 
			VR.ReceiveDate				ReceiptFromDriverDate		, 0								IdleDaysSinceStopped			, 
			0							IdleDaysSinceContract		, 0								IdleCostAmount					, 
			ET.Code						EmpCode						, NULL							CurrencyID						,
			NULL						ExchangeRate
			INTO #FleetVehicleReceive
		FROM FleetVehicles						V
			LEFT JOIN FleetRentContracts		RC	ON V.ID					= RC.VehicleID
			LEFT JOIN FleetVehicleReceive		VR	ON V.ID					= VR.VehicleID
			INNER JOIN FleetDrivers				D	ON V.LastDriverID	= D.ID
			LEFT JOIN HrEmpTable				ET	ON D.EmpID				= ET.ID
			LEFT JOIN VendTable					VT	ON V.VendID				= VT.ID
			LEFT JOIN HrOrganizations			ORG	ON V.OrgID				= ORG.ID
			LEFT JOIN ProjectTable				P	ON V.ProjectID			= P.ID
			LEFT JOIN FleetVehicleBrands		VB	ON V.VehicleBrandID		= VB.ID
			LEFT JOIN FleetVehicleModel			VM	ON V.VehicleModelID		= VM.ID
			LEFT JOIN GenCities					C	ON V.CityID				= C.ID
			LEFT JOIN FleetVehicleColors		COL	ON V.VehicleColorID		= COL.ID
	WHERE (@Vendors							IS NULL
			OR V.VendID						IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@Vehicles						IS NULL
			OR V.ID							IN (SELECT #Vehicles.VehicleID				FROM #Vehicles			WHERE ID = @ID))
	  AND (@Organizations					IS NULL
			OR V.OrgID						IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	  AND (@Projects						IS NULL
			OR V.ProjectID					IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@RentAgreements					IS NULL
			OR RC.RentAgreementID			IN (SELECT #RentAgreements.RentAgreementID	FROM #RentAgreements	WHERE ID = @ID))
	  AND CONVERT(DATE , VR.ReceiveDate)	>= ISNULL(CONVERT(DATE , @FromDate	)	, VR.ReceiveDate)
	  AND CONVERT(DATE , VR.ReceiveDate)	<= ISNULL(CONVERT(DATE , @ToDate	)	, VR.ReceiveDate)	 
	  AND VR.ReceiveStatusID				= 'Approved'
	  AND V.VehicleStatusID					= 'Stopped'

	UPDATE #FleetVehicleReceive
		SET IdleDaysSinceStopped = ISNULL(DATEDIFF(DAY , ReceiptFromDriverDate , @ToDate ) + 1,0)
	WHERE ID			= @ID
	  AND VehicleStatus = 'Stopped'
	
	UPDATE FleetIdleRentedVehiclesRpt
		SET CompanyID						= @CompanyID						,
			Vendors							= @Vendors							,
			VendorDescriptionEn				= @VendorsDescriptionEn				,
			VendorDescriptionAr				= @VendorsDescriptionAr				,
			RentAgreements					= @RentAgreements					,
			RentAgreementDescriptionEn		= @RentAgreementsDescriptionEn		,
			RentAgreementDescriptionAr		= @RentAgreementsDescriptionEn		,
			Organizations					= @Organizations					,
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		,
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			Projects						= @Projects							,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			,
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			,
			Vehicles						= @Vehicles							,
			VehiclesDescriptionEn			= @VehiclesDescriptionEn			,
			VehiclesDescriptionAr			= VehiclesDescriptionAr				,
			FromDate						= @FromDate							,
			ToDate							= @ToDate		
	WHERE ID = @ID

	DELETE FROM FleetIdleRentedVehiclesTemp
		WHERE RptID = @ID
	
	INSERT INTO FleetIdleRentedVehiclesTemp
        (	CompanyID				, RptID							, RentAgreementID					, 
			CityID					, CityDescriptionEn				, CityDescriptionAr					, ProjectID					, 
			ProjectCode				, ProjectDescriptionEn			, ProjectDescriptionAr				, 
			VehicleID				, VehicleDescriptionEn			, VehicleDescriptionAr				, 
			VehicleStatus			, DriverID						, IqamaEntryNo						, DriverDescriptionEn		, 
			DriverDescriptionAr		, VehicleBrandID				, VehicleBrandDescriptionEn			, VehicleBrandDescriptionAr	,
			VehicleModelID			, VehicleModelDescriptionEn		, VehicleModelDescriptionAr			,
			VehicleColorID			, VehicleColorDescriptionEn		, VehicleColorDescriptionAr			, 
			PlateNo					, VendID						, OrgID								, OrgDescriptionEn			, 
			OrgDescriptionAr		, ContractID					, ContractDescriptionEn				, ContractDescriptionAr		, 
			RentAmount				, ContractStartDate				, ContractEndDate					, DeliveryToDriverDate		, 
			ReceiptFromDriverDate	, IdleDaysSinceStopped			, IdleDaysSinceContract				, IdleCostAmount			, 
			EmpCode
		)
	SELECT	@CompanyID				, @ID							, RentAgreementID					, 
			CityID					, CityDescriptionEn				, CityDescriptionAr					, ProjectID					, 
			ProjectCode				, ProjectDescriptionEn			, ProjectDescriptionAr				, 
			VehicleID				, VehicleDescriptionEn			, VehicleDescriptionAr				, 
			VehicleStatus			, DriverID						, IqamaEntryNo						, DriverDescriptionEn		, 
			DriverDescriptionAr		, VehicleBrandID				, VehicleBrandDescriptionEn			, VehicleBrandDescriptionAr	,
			VehicleModelID			, VehicleModelDescriptionEn		, VehicleModelDescriptionAr			,
			VehicleColorID			, VehicleColorDescriptionEn		, VehicleColorDescriptionAr			, 
			PlateNo					, VendID						, OrgID								, OrgDescriptionEn			, 
			OrgDescriptionAr		, ContractID					, ContractDescriptionEn				, ContractDescriptionAr		, 
			ISNULL(RentAmount,0)	, ContractStartDate				, ContractEndDate					, DeliveryToDriverDate		, 
			ReceiptFromDriverDate	, ISNULL(IdleDaysSinceStopped,0), ISNULL(IdleDaysSinceContract,0)	, IdleCostAmount			, 
			EmpCode
		FROM #FleetRentContracts	
	UNION ALL
	SELECT	@CompanyID				, @ID						, RentAgreementID					, 
			CityID					, CityDescriptionEn				, CityDescriptionAr					, ProjectID					, 
			ProjectCode				, ProjectDescriptionEn			, ProjectDescriptionAr				, 
			VehicleID				, VehicleDescriptionEn			, VehicleDescriptionAr				, 
			VehicleStatus			, DriverID						, IqamaEntryNo						, DriverDescriptionEn		, 
			DriverDescriptionAr		, VehicleBrandID				, VehicleBrandDescriptionEn			, VehicleBrandDescriptionAr	,
			VehicleModelID			, VehicleModelDescriptionEn		, VehicleModelDescriptionAr			,
			VehicleColorID			, VehicleColorDescriptionEn		, VehicleColorDescriptionAr			, 
			PlateNo					, VendID						, OrgID								, OrgDescriptionEn			, 
			OrgDescriptionAr		, ContractID					, ContractDescriptionEn				, ContractDescriptionAr		, 
			ISNULL(RentAmount,0)	, ContractStartDate				, ContractEndDate					, DeliveryToDriverDate		, 
			ReceiptFromDriverDate	, ISNULL(IdleDaysSinceStopped,0), ISNULL(IdleDaysSinceContract,0)	, IdleCostAmount			, 
			EmpCode
		FROM #FleetVehicleDeliveries	
	UNION ALL
	SELECT	@CompanyID				, @ID						, RentAgreementID					, 
			CityID					, CityDescriptionEn				, CityDescriptionAr					, ProjectID					, 
			ProjectCode				, ProjectDescriptionEn			, ProjectDescriptionAr				, 
			VehicleID				, VehicleDescriptionEn			, VehicleDescriptionAr				, 
			VehicleStatus			, DriverID						, IqamaEntryNo						, DriverDescriptionEn		, 
			DriverDescriptionAr		, VehicleBrandID				, VehicleBrandDescriptionEn			, VehicleBrandDescriptionAr	,
			VehicleModelID			, VehicleModelDescriptionEn		, VehicleModelDescriptionAr			,
			VehicleColorID			, VehicleColorDescriptionEn		, VehicleColorDescriptionAr			, 
			PlateNo					, VendID						, OrgID								, OrgDescriptionEn			, 
			OrgDescriptionAr		, ContractID					, ContractDescriptionEn				, ContractDescriptionAr		, 
			ISNULL(RentAmount,0)	, ContractStartDate				, ContractEndDate					, DeliveryToDriverDate		, 
			ReceiptFromDriverDate	, ISNULL(IdleDaysSinceStopped,0), ISNULL(IdleDaysSinceContract,0)	, IdleCostAmount			, 
			EmpCode
		FROM #FleetVehicleReceive	
	
	UPDATE FleetIdleRentedVehiclesTemp
		SET IdleCostAmount = (RentAmount * IdleDaysSinceContract) / 30
	WHERE RptID			= @ID
	  AND VehicleStatus IN ('Active','Delivered')

	UPDATE FleetIdleRentedVehiclesTemp
		SET IdleCostAmount = (RentAmount * IdleDaysSinceStopped) / 30
	WHERE RptID			= @ID
	  AND VehicleStatus = 'Stopped'

	DROP TABLE #FleetRentContracts
	DROP TABLE #FleetVehicleDeliveries
	DROP TABLE #FleetVehicleReceive
	
END


-- SQL_STORED_PROCEDURE FleetInvoiceReceipts_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoiceReceipts_Create] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@FleetInvoiceID				INT						
	DECLARE	@ReceiptAmount					DECIMAL(18,6)			DECLARE	@MainCurrencyReceiptAmount		DECIMAL(18,6)
	DECLARE	@ReceiptMethodID				INT
	
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT	@FleetInvoiceID			= FleetInvoiceID		,
			@ReceiptAmount			= ReceiptAmount			, @CurrencyID		= CurrencyID	,
			@ReceiptMethodID		= ReceiptMethodID		, @ExchangeRate		= ExchangeRate
		FROM FleetInvoiceReceipts
	WHERE ID = @ID
	
	SET @MainCurrencyReceiptAmount = @ReceiptAmount * @ExchangeRate

	IF ABS(@MainCurrencyReceiptAmount)		< 0.001 SET @MainCurrencyReceiptAmount = 0
	SET	@MainCurrencyReceiptAmount			= CAST (@MainCurrencyReceiptAmount AS DECIMAL(18,2))
			
	UPDATE FleetInvoiceReceipts
		SET @MainCurrencyReceiptAmount = @MainCurrencyReceiptAmount			
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FleetInvoiceReceipts_CreateVoucher



CREATE PROCEDURE[dbo].[FleetInvoiceReceipts_CreateVoucher]
	@MenuID INT , @ID INT , @ID_Journal INT , @VoucherID VARCHAR(50) , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID					INT					DECLARE	@FleetInvoiceCode					VARCHAR(50)
	DECLARE	@FleetInvoiceDate					DATE				DECLARE	@CustID								INT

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
	
	SELECT	@FleetInvoiceID				= FleetInvoiceID				,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr				,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate				,
			@MainCurrencyID				= MainCurrencyID			, 
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM FleetInvoiceReceipts
	WHERE ID = @ID

	SELECT	@FleetInvoiceDate	= FleetInvoiceDate	,
			@CustID				= CustID			,
			@FleetInvoiceCode	= Code
		FROM FleetInvoices
	WHERE ID = @FleetInvoiceID

	SET @ReferenceTableName		= 'FleetInvoiceReceipts'
	SET @ReferenceTableRecordID	= @ID
	
	SET @DescriptionEn	= 'Direct Receipt from Fleet invoice : '	+ @FleetInvoiceCode	
								+ ', In : '		+ CONVERT( VARCHAR(30) , @FleetInvoiceDate) + ' : ' + ISNULL(@DescriptionEn , '')
	SET @DescriptionAr	= 'الاستلام المباشر من فاتورة النقل رقم : '	+ @FleetInvoiceCode	
								+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @FleetInvoiceDate) + ' : ' + ISNULL(@DescriptionAr , '')
	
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
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
			BEGIN
						
				IF @LanguageID = 1
					SET @ErrorMessage =  ' When Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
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
				
		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR (@ErrorMessage , 18 , 1)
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



-- SQL_STORED_PROCEDURE FleetInvoiceReceipts_FinalApprove


CREATE PROCEDURE[dbo].[FleetInvoiceReceipts_FinalApprove]
	@MenuID INT , @ID INT , @ID_Journal INT , @VoucherID VARCHAR(50) , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID						INT					DECLARE	@FleetInvoiceCode					VARCHAR(50)
	DECLARE	@FleetInvoiceDate					DATE				DECLARE	@CustID								INT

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
	
	DECLARE @TransCompanyID						INT
	
	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT
	
	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@FleetInvoiceID				= FleetInvoiceID			,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr				,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate				,
			@MainCurrencyID				= MainCurrencyID			, 
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM FleetInvoiceReceipts
	WHERE ID = @ID

	SELECT	@FleetInvoiceDate	= FleetInvoiceDate	,
			@CustID				= CustID			,
			@FleetInvoiceCode	= Code
		FROM FleetInvoices
	WHERE ID = @FleetInvoiceID

	SET @ReferenceTableName		= 'FleetInvoiceReceipts'
	SET @ReferenceTableRecordID	= @ID
	
	SET @DescriptionEn	= 'Direct Receipt from Fleet invoice : '		+ @FleetInvoiceCode	
							+ ', In : '		+ CONVERT( VARCHAR(30) , @FleetInvoiceDate) + ' : ' + ISNULL(@DescriptionEn , '')
	SET @DescriptionAr	= 'الاستلام المباشر من فاتورة النقل رقم : '	+ @FleetInvoiceCode	
							+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @FleetInvoiceDate) + ' : ' + ISNULL(@DescriptionAr , '')
	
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
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
			BEGIN
						
				IF @LanguageID = 1
					SET @ErrorMessage =  ' When Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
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
														@FleetInvoiceDate			, @ReceiptAmount			, 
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
				
		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR (@ErrorMessage , 18 , 1)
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

		EXECUTE CashReceiptCheques_Receive	@ReceiptBankNameID			, @ReceiptChequeNumber		,
											@ReceiptChequeID 	OUTPUT	,
											@FleetInvoiceDate			, @ReceiptChequeDate		, 
											@ReceiptAccountTypeID		, @ReceiptAccountID			, 
											@CashierID					, @ReceiptMethodID			,
											'Customer'					, @CustID					, 
											@ID_Journal					, @ID_Journal_Trans			,
											'FleetInvoices'				, @FleetInvoiceID			,
											@ReferenceTableName			, @ReferenceTableRecordID	,
											@UserID						, @FleetInvoiceDate			, 
											@CompanyID					, @UserID					, @LanguageID

	END
	

END



-- SQL_STORED_PROCEDURE FleetInvoiceReceipts_Validate




CREATE PROCEDURE[dbo].[FleetInvoiceReceipts_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@FleetInvoiceID					INT
	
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

	SELECT	@FleetInvoiceID				= FleetInvoiceID			,
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM FleetInvoiceReceipts
	WHERE ID = @ID
	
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
			SET @ErrorMessage = 'Main Currency Amount Is Zero'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ العمله الرئيسيه صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	-- ### ### Receipt Method Type ### ### START
	IF @ReceiptMethodID IS NULL
	BEGIN
			
		IF @LanguageID = 1
			SET @ErrorMessage =  'Receipt Method is empty' 					
		ELSE IF @LanguageID = 2
			SET @ErrorMessage =  'طريقة الاستلام فارغه '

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
			
			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END

		ELSE IF @ReceiptAccountCode IS NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Receipt Account Code is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		ELSE IF @ReceiptAccountID IS NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Receipt Account is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END
					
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

			SELECT	@CustodyStatusID	= CustodyStatusID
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

		END

		ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Bank'
			BEGIN
					
				IF @LanguageID = 1
					SET @ErrorMessage =  ' When Method Type is Bank Transfeer the Receipt Account Type must be Bank'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي يجب ان يكون نوع حساب الاستلام هو بنك'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN
					
				IF @LanguageID = 1
					SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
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

			RAISERROR(@ErrorMessage , 18 , 1 )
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

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
	-- ### ### Receipt Account Type ### ### END

END



-- SQL_STORED_PROCEDURE FleetInvoices_Calculate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoices_Calculate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID						INT						DECLARE @FleetInvoiceStatusID				VARCHAR(50)
	DECLARE @Code								VARCHAR(50)				DECLARE @FleetInvoiceDate					DATE
	DECLARE	@BookingID							INT						DECLARE @PricingRateID						INT

	DECLARE @CurrencyID							VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate						DECIMAL(18,6)			DECLARE	@ExchangeRateManual					DECIMAL(18,6)

	DECLARE @PricingCurrencyID					VARCHAR(4)				
	DECLARE @PricingExchangeRate				DECIMAL(18,6)			DECLARE	@PricingExchangeRateManual			DECIMAL(18,6)

	DECLARE	@TransID							INT						DECLARE @RateTypeID							INT
	DECLARE @KM									BIT						DECLARE @Distance							DECIMAL(18,6)
	DECLARE @Fixed								BIT						DECLARE @KMDistanceDifference				DECIMAL(18,6)
	DECLARE @KMDistance							DECIMAL(18,6)			DECLARE @ExtraKMAmount						DECIMAL(18,6)

	DECLARE @InvoiceVehicleTransID				INT						DECLARE @InvoiceVehicleTransDetailsID		INT
	DECLARE	@Qty								INT
	DECLARE @VehicleSizeID						INT						DECLARE @VehicleCategoryID					INT
	DECLARE @Amount								DECIMAL(18,6)			DECLARE @TotalAmount						DECIMAL(18,6)
	DECLARE @KMAmount							DECIMAL(18,6)			DECLARE @TotalKMAmount						DECIMAL(18,6)
	DECLARE @TotalKMDistanceDifference			DECIMAL(18,6)

	DECLARE @PricingCurrencyAmount				DECIMAL(18,6)			DECLARE @PricingCurrencyKMAmount			DECIMAL(18,6)
	DECLARE @PricingCurrencyNetTotalAmount		DECIMAL(18,6)

	DECLARE @TotalPricingCurrencyAmount			DECIMAL(18,6)			DECLARE @TotalPricingCurrencyKMAmount		DECIMAL(18,6)
	DECLARE @TotalPricingCurrencyNetTotalAmount	DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount				DECIMAL(18,6)

	DECLARE @TransCount							INT						DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@FleetInvoiceID				= ID									, @Code						= Code								, 
			@FleetInvoiceDate			= FleetInvoiceDate						, @FleetInvoiceStatusID		= FleetInvoiceStatusID				, 
			@PricingRateID				= PricingRateID							,
			@CurrencyID					= CurrencyID							, @MainCurrencyID			= MainCurrencyID					,
			@ExchangeRate				= ISNULL(ExchangeRate , 0)				, @ExchangeRateManual		= ISNULL(ExchangeRateManual	, 0)	,
			@PricingCurrencyID			= PricingCurrencyID						, @PricingExchangeRate		= ISNULL(PricingExchangeRate , 0)	,
			@PricingExchangeRateManual	= ISNULL(PricingExchangeRateManual ,0)
		FROM FleetInvoices
	WHERE ID = @ID

	IF @FleetInvoiceStatusID = 'Fetched' 
	BEGIN
		
		IF ISNULL(@PricingRateID , 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Pricing Rate ID IS NULL '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معرف تسعير التعرفة فارغ ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END

		SELECT	@KM = KMFlag
			FROM FleetPricingRates
		WHERE ID = @PricingRateID

		DECLARE FleetInvoiceTrans CURSOR FOR  
			SELECT	FIT.ID		, FIT.RateTypeID , FIT.Distance	,
					FRTy.Fixed	, FRTy.KMDistance
				FROM FleetInvoiceTrans FIT
						INNER JOIN FleetRateTypes FRTy ON FIT.RateTypeID = FRTy.ID
					WHERE FIT.FleetInvoiceID = @ID
		
		OPEN FleetInvoiceTrans   
		
		FETCH NEXT FROM FleetInvoiceTrans INTO	@TransID	, @RateTypeID , @Distance	,
												@Fixed		, @KMDistance
		
		WHILE @@FETCH_STATUS = 0   
		BEGIN
			
			IF ISNULL(@RateTypeID , 0) = 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Rate Type ID IS NULL - Line : ' + CONVERT(VARCHAR(50), @TransID)
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معرف نوع التعرفة فارغ - السطر : ' + CONVERT(VARCHAR(50), @TransID)

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END

			SET @TotalAmount				= 0
			SET @TotalKMAmount				= 0
			SET @TotalKMDistanceDifference	= 0
			SET @KMDistanceDifference		= 0

			SET @KMDistanceDifference = ISNULL(@Distance, 0) - ISNULL(@KMDistance, 0)

			IF @KMDistanceDifference <= 0
				SET @KMDistanceDifference = 0

			DECLARE FleetInvoiceVehicleTrans CURSOR FOR  
				
				SELECT	FIVT.ID					, FIVTD.ID				, 
						ISNULL(FIVT.Qty , 0)	, FIVT.VehicleSizeID	, FIVT.VehicleCategoryID
					FROM FleetInvoiceVehicleTrans FIVT
							INNER JOIN FleetInvoiceVehicleTransDetails FIVTD	ON	FIVT.ID = FIVTD.FleetInvoiceVehicleTransID
						WHERE FIVT.FleetInvoiceID		= @ID
						  AND FIVT.FleetInvoiceTransID	= @TransID
						  AND ISNULL(FIVT.Qty , 0)	> 0

			OPEN FleetInvoiceVehicleTrans   
		
			FETCH NEXT FROM FleetInvoiceVehicleTrans INTO	@InvoiceVehicleTransID	, @InvoiceVehicleTransDetailsID	,
															@Qty					, @VehicleSizeID				, @VehicleCategoryID
		
			WHILE @@FETCH_STATUS = 0   
			BEGIN
				
				SET @Amount			= 0
				SET @ExtraKMAmount	= 0

				SELECT	@Amount			= ISNULL(Amount			, 0)	,
						@ExtraKMAmount	= ISNULL(ExtraKMAmount	, 0)
					FROM FleetPricingRateDetails
				WHERE PricingRateID		= @PricingRateID
				  AND RateTypeID		= @RateTypeID 
				  AND VehicleSizeID		= @VehicleSizeID
				  AND VehicleCategoryID = @VehicleCategoryID

				IF ISNULL(@KM , 0) = 1 AND ISNULL(@Fixed, 0) = 0
				BEGIN
					IF @KMDistanceDifference <= 0
					BEGIN
						SET @KMAmount = 0
					END
					ELSE IF @KMDistanceDifference > 0
					BEGIN
						SET @KMAmount = @ExtraKMAmount * @KMDistanceDifference
					END
				END
				ELSE 
				BEGIN
					SET @KMAmount = 0
				END
				
				SET @PricingCurrencyAmount				= @Amount
				SET @PricingCurrencyKMAmount			= @KMAmount
				
				SET @Amount								= @Amount * @PricingExchangeRate
				SET @KMAmount							= @KMAmount * @PricingExchangeRate

				IF ABS(@PricingCurrencyAmount)			< 0.0000001 SET @PricingCurrencyAmount = 0
				SET	@PricingCurrencyAmount				= CAST (@PricingCurrencyAmount AS DECIMAL(18,6))

				IF ABS(@PricingCurrencyKMAmount)		< 0.0000001 SET @PricingCurrencyKMAmount = 0
				SET	@PricingCurrencyKMAmount			= CAST (@PricingCurrencyKMAmount AS DECIMAL(18,6))

				IF ABS(@Amount)							< 0.0000001 SET @Amount = 0
				SET	@Amount								= CAST (@Amount AS DECIMAL(18,6))

				IF ABS(@KMAmount)						< 0.0000001 SET @KMAmount = 0
				SET	@KMAmount							= CAST (@KMAmount AS DECIMAL(18,6))

				UPDATE FleetInvoiceVehicleTransDetails
					SET PricingCurrencyAmount			= @PricingCurrencyAmount	,
						PricingCurrencyKMAmount			= @PricingCurrencyKMAmount	,
						Amount							= @Amount					,
						KMAmount						= @KMAmount
				WHERE FleetInvoiceVehicleTransID		= @InvoiceVehicleTransID
				  AND ID								= @InvoiceVehicleTransDetailsID

				FETCH NEXT FROM FleetInvoiceVehicleTrans INTO	@InvoiceVehicleTransID	, @InvoiceVehicleTransDetailsID	,
																@Qty					, @VehicleSizeID				, @VehicleCategoryID

			END
			CLOSE FleetInvoiceVehicleTrans   
			DEALLOCATE FleetInvoiceVehicleTrans

			EXECUTE FleetInvoiceTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM FleetInvoiceTrans INTO	@TransID	, @RateTypeID , @Distance	,
													@Fixed		, @KMDistance

		END
		CLOSE FleetInvoiceTrans   
		DEALLOCATE FleetInvoiceTrans

		SET @NetTotalBeforeDiscount					=  0
		SET @NetTotalAfterDiscount					=  0
		SET @DiscountTotal							=  0
		SET @MainCurrencyNetTotalAfterDiscount		=  0
		SET @TaxAmount								=  0
		SET @MainCurrencyTaxAmount					=  0
		SET @NetTotalAfterTax						=  0
		SET @MainCurrencyNetTotalAfterTax			=  0
		SET @TotalPricingCurrencyAmount				=  0
		SET @TotalPricingCurrencyKMAmount			=  0
		SET @TotalPricingCurrencyNetTotalAmount		=  0

		SELECT  @NetTotalBeforeDiscount				= ISNULL(SUM(NetTotalBeforeDiscount)			, 0)	,
				@NetTotalAfterDiscount				= ISNULL(SUM(NetTotalAfterDiscount)				, 0)	,
				@DiscountTotal						= ISNULL(SUM(DiscountTotal)						, 0)	,
				@MainCurrencyNetTotalAfterDiscount	= ISNULL(SUM(MainCurrencyNetTotalAfterDiscount)	, 0)	,
				@TaxAmount							= ISNULL(SUM(TaxAmount)							, 0)	,
				@MainCurrencyTaxAmount				= ISNULL(SUM(MainCurrencyTaxAmount)				, 0)	,
				@NetTotalAfterTax					= ISNULL(SUM(NetTotalAfterTax)					, 0)	,
				@MainCurrencyNetTotalAfterTax		= ISNULL(SUM(MainCurrencyNetTotalAfterTax)		, 0)	,
				@TotalPricingCurrencyAmount			= ISNULL(SUM(PricingCurrencyAmount	)		, 0)	,
				@TotalPricingCurrencyKMAmount		= ISNULL(SUM(PricingCurrencyKMAmount)		, 0)	,
				@TotalPricingCurrencyNetTotalAmount	= ISNULL(SUM(PricingCurrencyNetTotalAmount)	, 0)
			FROM FleetInvoiceTrans 
		WHERE FleetInvoiceID = @ID

		IF ABS(@NetTotalBeforeDiscount)				< 0.001 SET @NetTotalBeforeDiscount = 0
		SET	@NetTotalBeforeDiscount					= CAST (@NetTotalBeforeDiscount AS DECIMAL(18,2))
	
		IF ABS(@NetTotalAfterDiscount)				< 0.001 SET @NetTotalAfterDiscount = 0
		SET	@NetTotalAfterDiscount					= CAST (@NetTotalAfterDiscount AS DECIMAL(18,2))
	
		IF ABS(@DiscountTotal)						< 0.001 SET @DiscountTotal = 0
		SET	@DiscountTotal							= CAST (@DiscountTotal AS DECIMAL(18,2))

		IF ABS(@MainCurrencyNetTotalAfterDiscount)	< 0.001 SET @MainCurrencyNetTotalAfterDiscount = 0
		SET	@MainCurrencyNetTotalAfterDiscount		= CAST (@MainCurrencyNetTotalAfterDiscount AS DECIMAL(18,2))
		
		IF ABS(@TaxAmount)							< 0.001 SET @TaxAmount = 0
		SET	@TaxAmount								= CAST (@TaxAmount AS DECIMAL(18,2))
		
		IF ABS(@NetTotalAfterTax)					< 0.001 SET @NetTotalAfterTax = 0
		SET	@NetTotalAfterTax						= CAST (@NetTotalAfterTax AS DECIMAL(18,2))
		
		IF ABS(@MainCurrencyTaxAmount)				< 0.001 SET @MainCurrencyTaxAmount = 0
		SET	@MainCurrencyTaxAmount					= CAST (@MainCurrencyTaxAmount AS DECIMAL(18,2))
		
		IF ABS(@MainCurrencyNetTotalAfterTax)		< 0.001 SET @MainCurrencyNetTotalAfterTax = 0
		SET	@MainCurrencyNetTotalAfterTax			= CAST (@MainCurrencyNetTotalAfterTax AS DECIMAL(18,2))

		IF ABS(@TotalPricingCurrencyAmount)			< 0.001 SET @TotalPricingCurrencyAmount = 0
		SET	@TotalPricingCurrencyAmount				= CAST (@TotalPricingCurrencyAmount AS DECIMAL(18,2))

		IF ABS(@TotalPricingCurrencyKMAmount)		< 0.001 SET @TotalPricingCurrencyKMAmount = 0
		SET	@TotalPricingCurrencyKMAmount			= CAST (@TotalPricingCurrencyKMAmount AS DECIMAL(18,2))

		IF ABS(@TotalPricingCurrencyNetTotalAmount)	< 0.001 SET @TotalPricingCurrencyNetTotalAmount = 0
		SET	@TotalPricingCurrencyNetTotalAmount		= CAST (@TotalPricingCurrencyNetTotalAmount AS DECIMAL(18,2))

		UPDATE FleetInvoices
			SET FleetInvoiceStatusID				= 'Calculated'							,
				NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				DiscountTotal						= @DiscountTotal						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
				TaxAmount							= @TaxAmount							,
				NetTotalAfterTax					= @NetTotalAfterTax						,
				MainCurrencyTotalTax				= @MainCurrencyTaxAmount				,
				MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterTax			,
				PricingCurrencyAmount				= @TotalPricingCurrencyAmount			,
				PricingCurrencyKMAmount				= @TotalPricingCurrencyKMAmount			,
				PricingCurrencyNetTotalAmount		= @TotalPricingCurrencyNetTotalAmount
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Fetched' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END


-- SQL_STORED_PROCEDURE FleetInvoices_Clear

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FleetInvoices_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FleetInvoiceID					INT
	DECLARE @FleetInvoiceSeqID				INT						DECLARE @FleetInvoiceStatusID				VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @FleetInvoiceDate					DATE
	DECLARE @CustID							INT						DECLARE	@BookingID							INT
	DECLARE @CustPostingProfileID			INT						DECLARE	@PaymentTermID						INT
	DECLARE @PricingRateID					INT

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@FleetInvoiceID				= ID						, @Code							= Code						, 
			@FleetInvoiceDate			= FleetInvoiceDate			, @FleetInvoiceStatusID			= FleetInvoiceStatusID		, 
			@CustID						= CustID					, @PaymentTermID				= PaymentTermID				,
			@BookingID					= BookingID					, @PricingRateID				= PricingRateID	
		FROM FleetInvoices
	WHERE ID = @ID
	
	IF @FleetInvoiceStatusID IN ('Fetched' , 'Calculated')
	BEGIN
		
		UPDATE FleetBookingVehicles
			SET FleetInvoiceID		= NULL	,
				FleetInvoiceTransID	= NULL
		WHERE BookingID = @BookingID

		DELETE FROM FleetInvoiceVehicleTransDetails
			WHERE FleetInvoiceID = @ID

		DELETE FROM FleetInvoiceVehicleTrans
			WHERE FleetInvoiceID = @ID

		DELETE FROM FleetInvoiceVehicles
			WHERE FleetInvoiceID = @ID

		DELETE FROM FleetInvoiceTrans
			WHERE FleetInvoiceID = @ID

		UPDATE FleetBooking
			SET	BookingStatusID = 'Confirmed' 
		WHERE ID = @BookingID

		UPDATE FleetInvoices
			SET FleetInvoiceStatusID				= 'Created'	,
				NetTotalBeforeDiscount				= 0			,
				DiscountTotal						= 0			,
				NetTotalAfterDiscount				= 0			,
				MainCurrencyNetTotalAfterDiscount	= 0			,
				TaxAmount							= 0			,
				NetTotalAfterTax					= 0			,
				MainCurrencyTotalTax				= 0			,
				MainCurrencyNetTotalAfterTax		= 0			
		WHERE ID = @ID

	END	
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Fetched or Calculated' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون جلب او محتسبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetInvoices_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoices_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID					INT
	DECLARE @FleetInvoiceSeqID				INT						DECLARE @FleetInvoiceStatusID				VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @FleetInvoiceDate					DATE
	DECLARE @CustID							INT						DECLARE	@BookingID							INT
	DECLARE @CustPostingProfileID			INT						DECLARE	@PaymentTermID						INT
	DECLARE @PricingRateID					INT

	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @TaxAmount						DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount				DECIMAL(18,6)

	DECLARE @PricingCurrencyAmount			DECIMAL(18,6)			DECLARE @PricingCurrencyKMAmount			DECIMAL(18,6)
	DECLARE @PricingCurrencyNetTotalAmount	DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)			DECLARE	@ExchangeRateManual					DECIMAL(18,6)
	
	DECLARE @PricingCurrencyID				VARCHAR(4)				
	DECLARE @PricingExchangeRate			DECIMAL(18,6)			DECLARE	@PricingExchangeRateManual			DECIMAL(18,6)

	DECLARE @ReceiptAmount					DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	DECLARE @ReceiptAmount_Validation		DECIMAL(18,6)

	DECLARE @ReceiptMethodID				INT						DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID			VARCHAR(50)				DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID				INT

	DECLARE	@DimensionTransID_IN			INT						DECLARE	@DimensionTransID_OUT				INT
	
	DECLARE @ReferenceTableName				VARCHAR(50)				DECLARE @ReferenceTableRecordID				INT

	DECLARE	@TransID						INT		
	DECLARE @TransCount						INT						DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@FleetInvoiceID				= ID									, @Code						= Code						, 
			@FleetInvoiceDate			= FleetInvoiceDate						, @FleetInvoiceStatusID		= FleetInvoiceStatusID		, 
			@CustID						= CustID								, @PaymentTermID			= PaymentTermID				,
			@BookingID					= BookingID								, @PricingRateID			= PricingRateID				,
			@ReceiptAmount				= ReceiptAmount							,
			@ReceiptMethodID			= ReceiptMethodID						, @ReceiptMethodTypeID		= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID					, @ReceiptAccountCode		= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID						, @CurrencyID				= CurrencyID				,
			@ExchangeRateManual			= ISNULL(ExchangeRateManual	, 0)		, @PricingCurrencyID		= PricingCurrencyID			,
			@PricingExchangeRateManual	= ISNULL(PricingExchangeRateManual ,0)
		FROM FleetInvoices
	WHERE ID = @ID

	-- Customer status and expiry date validation	
	SET @ErrorMessage = DBO.CustTable_StatusValidation(@CustID , NULL , @LanguageID)		
	
	IF @ErrorMessage IS NOT NULL 
	BEGIN
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @FleetInvoiceStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @FleetInvoiceSeqID	= FleetInvoiceSeqID
				FROM FleetParameter
			WHERE ID = 1

			IF @FleetInvoiceSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Invoice ID Sequence Is Not Defined In The Fleet Parameter' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم فاتورة الحجز غير معرف فى متغيرات النقل'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@FleetInvoiceSeqID	, 
													@CompanyID				, @FleetInvoiceDate	, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE FleetInvoices
				SET Code = @Code
			WHERE ID = @ID
		
		END
	
		EXECUTE FleetInvoices_Fetch @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END	
	
	--### ### ###  Update FleetInvoiceTrans ### ### ###  START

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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , @ExchangeRateManual , @FleetInvoiceDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE FleetInvoices
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate			,
				ExchangeRateManual	= @ExchangeRateManual		
		WHERE ID = @ID

	END
	--############# Currency #################

	--############# Pricing Currency #################
	BEGIN
		
		SET @PricingCurrencyID = NULL

		SELECT @PricingCurrencyID = CurrencyID 
			FROM FleetPricingRates 
		WHERE ID = @PricingRateID

		IF @PricingCurrencyID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Pricing Currency IS NULL ' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة للتسعير '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		
		SET @PricingExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @PricingCurrencyID , @CurrencyID , @PricingExchangeRateManual , @FleetInvoiceDate)

		IF ISNULL(@PricingExchangeRate , 0 ) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Pricing Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف للتسعير فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END	

		UPDATE FleetInvoices
			SET PricingCurrencyID			= @PricingCurrencyID			,
				PricingExchangeRate			= @PricingExchangeRate			,
				PricingExchangeRateManual	= @PricingExchangeRateManual
		WHERE ID = @ID

	END
	--############# Pricing Currency #################

	UPDATE FleetInvoiceTrans
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate
	WHERE FleetInvoiceID = @ID

	DECLARE FleetInvoiceTrans CURSOR FOR  
		SELECT ID
			FROM FleetInvoiceTrans
				WHERE FleetInvoiceID = @ID
		
	OPEN FleetInvoiceTrans   
		
	FETCH NEXT FROM FleetInvoiceTrans INTO @TransID
		
	WHILE @@FETCH_STATUS = 0   
	BEGIN
			
		EXECUTE FleetInvoiceTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
		FETCH NEXT FROM FleetInvoiceTrans INTO @TransID
			
	END
	CLOSE FleetInvoiceTrans   
	DEALLOCATE FleetInvoiceTrans

	--### ### ###  Update FleetInvoiceTrans ### ### ###  END

	-- ### #### ##### Receipts ### #### ##### START
	BEGIN
			
		SET @TransCount	= 0

		SELECT @TransCount	= COUNT(ID)
			FROM FleetInvoiceReceipts
		WHERE FleetInvoiceID = @ID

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
					
				IF @LanguageID = 1
					SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
				
			SET @ReceiptAmount				= 0
			SET @MainCurrencyReceiptAmount	= 0
				
			UPDATE FleetInvoiceReceipts
				SET CurrencyID					= @CurrencyID					,
					MainCurrencyID				= @MainCurrencyID				,
					ExchangeRate				= @ExchangeRate					,
					MainCurrencyReceiptAmount	= ReceiptAmount * @ExchangeRate
			WHERE FleetInvoiceID = @ID
			
			UPDATE FleetInvoiceReceipts
				SET	MainCurrencyReceiptAmount	= CAST(MainCurrencyReceiptAmount AS NUMERIC(18,2))
			WHERE FleetInvoiceID = @ID

			DECLARE FleetInvoiceReceipts CURSOR FOR  
				SELECT ID
					FROM FleetInvoiceReceipts
						WHERE FleetInvoiceID = @ID

			OPEN FleetInvoiceReceipts

			FETCH NEXT FROM FleetInvoiceReceipts INTO @TransID
			
			WHILE @@FETCH_STATUS = 0   
			BEGIN
			
				EXECUTE FleetInvoiceReceipts_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
				FETCH NEXT FROM FleetInvoiceReceipts INTO @TransID
			
			END

			CLOSE FleetInvoiceReceipts   
			DEALLOCATE FleetInvoiceReceipts

			SELECT	@ReceiptAmount				= SUM(ReceiptAmount)	,
					@MainCurrencyReceiptAmount	= SUM(MainCurrencyReceiptAmount)
				FROM FleetInvoiceReceipts
			WHERE FleetInvoiceID = @ID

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

	-- الرجع لتفعيلها بعد عمل كود في الضرائب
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
			@MainCurrencyNetTotalAfterTax		= ISNULL(SUM(MainCurrencyNetTotalAfterTax)		, 0)	,
			@PricingCurrencyAmount				= ISNULL(SUM(PricingCurrencyAmount	)			, 0)	,
			@PricingCurrencyKMAmount			= ISNULL(SUM(PricingCurrencyKMAmount)			, 0)	,
			@PricingCurrencyNetTotalAmount		= ISNULL(SUM(PricingCurrencyNetTotalAmount)		, 0)
		FROM FleetInvoiceTrans 
	WHERE FleetInvoiceID = @ID
	
	IF ABS(@NetTotalBeforeDiscount)				< 0.001 SET @NetTotalBeforeDiscount = 0
	SET	@NetTotalBeforeDiscount					= CAST (@NetTotalBeforeDiscount AS DECIMAL(18,2))
	
	IF ABS(@NetTotalAfterDiscount)				< 0.001 SET @NetTotalAfterDiscount = 0
	SET	@NetTotalAfterDiscount					= CAST (@NetTotalAfterDiscount AS DECIMAL(18,2))
	
	IF ABS(@DiscountTotal)						< 0.001 SET @DiscountTotal = 0
	SET	@DiscountTotal							= CAST (@DiscountTotal AS DECIMAL(18,2))

	IF ABS(@MainCurrencyNetTotalAfterDiscount)	< 0.001 SET @MainCurrencyNetTotalAfterDiscount = 0
	SET	@MainCurrencyNetTotalAfterDiscount		= CAST (@MainCurrencyNetTotalAfterDiscount AS DECIMAL(18,2))
		
	IF ABS(@TaxAmount)							< 0.001 SET @TaxAmount = 0
	SET	@TaxAmount								= CAST (@TaxAmount AS DECIMAL(18,2))
		
	IF ABS(@NetTotalAfterTax)					< 0.001 SET @NetTotalAfterTax = 0
	SET	@NetTotalAfterTax						= CAST (@NetTotalAfterTax AS DECIMAL(18,2))
		
	IF ABS(@MainCurrencyTaxAmount)				< 0.001 SET @MainCurrencyTaxAmount = 0
	SET	@MainCurrencyTaxAmount					= CAST (@MainCurrencyTaxAmount AS DECIMAL(18,2))
		
	IF ABS(@MainCurrencyNetTotalAfterTax)		< 0.001 SET @MainCurrencyNetTotalAfterTax = 0
	SET	@MainCurrencyNetTotalAfterTax			= CAST (@MainCurrencyNetTotalAfterTax AS DECIMAL(18,2))
		
	IF ABS(@ReceiptAmount)						< 0.001 SET @ReceiptAmount = 0
	SET	@ReceiptAmount							= CAST (@ReceiptAmount AS DECIMAL(18,2))
		
	IF ABS(@MainCurrencyReceiptAmount)			< 0.001 SET @MainCurrencyReceiptAmount = 0
	SET	@MainCurrencyReceiptAmount				= CAST (@MainCurrencyReceiptAmount AS DECIMAL(18,2))

	IF ABS(@PricingCurrencyAmount)				< 0.001 SET @PricingCurrencyAmount = 0
	SET	@PricingCurrencyAmount					= CAST (@PricingCurrencyAmount AS DECIMAL(18,2))

	IF ABS(@PricingCurrencyKMAmount)			< 0.001 SET @PricingCurrencyKMAmount = 0
	SET	@PricingCurrencyKMAmount				= CAST (@PricingCurrencyKMAmount AS DECIMAL(18,2))

	IF ABS(@PricingCurrencyNetTotalAmount)		< 0.001 SET @PricingCurrencyNetTotalAmount = 0
	SET	@PricingCurrencyNetTotalAmount			= CAST (@PricingCurrencyNetTotalAmount AS DECIMAL(18,2))

	IF @ReceiptAmount > @NetTotalAfterTax
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Total of receipt amount should be less than Or equal To net total after tax '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى المبلغ المستلم لابد أن يكون أقل من أو يساوى صافى الإجمالى بعد الضريبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @MainCurrencyReceiptAmount > @MainCurrencyNetTotalAfterTax
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Total of main currency receipt amount must be less than or equal main currency net total after tax'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى المبلغ المستلم للعمله الرئيسيه لابد أن يكون أقل من أو يساوى صافى الإجمالى بعد الضريبة للعمله الرئيسيه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE FleetBooking 
		SET FleetInvoiceID = NULL
	WHERE FleetInvoiceID = @ID

	UPDATE FleetBooking 
		SET FleetInvoiceID = @ID
	WHERE ID = @BookingID
		 
	UPDATE FleetInvoices
		SET NetTotalBeforeDiscount				= @NetTotalBeforeDiscount			,
			DiscountTotal						= @DiscountTotal					,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount			,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount,
			TaxAmount							= @TaxAmount						,
			NetTotalAfterTax					= @NetTotalAfterTax					,
			MainCurrencyTotalTax				= @MainCurrencyTaxAmount			,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterTax		,
			PricingCurrencyAmount				= @PricingCurrencyAmount			,
			PricingCurrencyKMAmount				= @PricingCurrencyKMAmount			,
			PricingCurrencyNetTotalAmount		= @PricingCurrencyNetTotalAmount	,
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




-- SQL_STORED_PROCEDURE FleetInvoices_Fetch

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoices_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID					INT
	DECLARE @FleetInvoiceSeqID				INT						DECLARE @FleetInvoiceStatusID				VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @FleetInvoiceDate					DATE
	DECLARE @CustID							INT						DECLARE	@BookingID							INT
	DECLARE @CustPostingProfileID			INT						DECLARE	@PaymentTermID						INT
	DECLARE @PricingRateID					INT

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @FleetInvoiceVehicleID			INT						DECLARE @FleetInvoiceVehicleTransID			INT

	DECLARE @TransID						INT						DECLARE @BookingTransID						INT
	DECLARE @BookingTransID_Trans			INT
	DECLARE @BookingVehicleID_Trans			INT						DECLARE @BookingVehicleTransID_Trans		INT

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@FleetInvoiceID				= ID						, @Code							= Code						, 
			@FleetInvoiceDate			= FleetInvoiceDate			, @FleetInvoiceStatusID			= FleetInvoiceStatusID		, 
			@CustID						= CustID					, @PaymentTermID				= PaymentTermID				,
			@BookingID					= BookingID					, @PricingRateID				= PricingRateID				,
			@CurrencyID					= CurrencyID				, @MainCurrencyID				= MainCurrencyID			,
			@ExchangeRate				= ExchangeRate
		FROM FleetInvoices
	WHERE ID = @ID

	IF @FleetInvoiceStatusID = 'Created' 
	BEGIN
		
		IF ISNULL(@BookingID , 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Booking ID IS NULL '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معرف الحجز فارغ ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END	

		INSERT INTO FleetInvoiceTrans
			(	CompanyID							, FleetInvoiceID			, CustID						, 
				BookingID							, BookingCode				, BookingTransID				, 
				BookingDate							, DescriptionEn				, DescriptionAr					,
				Distance							, RateTypeID				, 
				Amount								, KMAmount					, KMDistanceDifference			,
				NetTotalBeforeDiscount				, DiscountTypeID			, 
				DiscountTotal						, NetTotalAfterDiscount		, 
				TaxGroupID							, TaxAmount					, NetTotalAfterTax				, 
				CurrencyID							, MainCurrencyID			, 
				ExchangeRate						, MainCurrencyAmount		, 
				MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount		, MainCurrencyNetTotalAfterTax	, Note	)
		SELECT	@CompanyID							, @ID						, FB.CustID						,
				FB.ID								, FB.Code					, FBT.ID						,
				FBT.BookingDate						, NULL						, NULL							,
				FBT.Distance						, NULL						,
				0									, 0							, 0								,
				0									, NULL						, 
				0									, 0							, 
				NULL								, 0							, 0								, 
				@CurrencyID							, @MainCurrencyID			, 
				@ExchangeRate						, 0							, 
				0									, 0							, 0								, ''
			FROM FleetBookingTrans FBT
					INNER JOIN FleetBooking FB ON FB.ID = FBT.BookingID
		WHERE FB.ID						= @BookingID
		  AND FB.CustID					= @CustID
		  AND FB.BookingStatusID		= 'Confirmed'

		UPDATE FIT
			SET FIT.DescriptionEn = ISNULL((SELECT DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.FromAreaID),'') 
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea1ID),'')
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea2ID),'')
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea3ID),'')
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea4ID),'')
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea5ID),'')
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea6ID),'')
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea7ID),'')
									+  ISNULL((SELECT ' - ' + DescriptionEn FROM FleetBookingAreas WHERE ID = FBT.ToArea8ID),'')	,
				FIT.DescriptionAr = ISNULL((SELECT DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.FromAreaID),'') 
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea1ID),'')
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea2ID),'')
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea3ID),'')
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea4ID),'')
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea5ID),'')
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea6ID),'')
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea7ID),'')
									+ ISNULL((SELECT ' - ' + DescriptionAr FROM FleetBookingAreas WHERE ID = FBT.ToArea8ID),'') 
			FROM FleetInvoiceTrans FIT
				INNER JOIN FleetBookingTrans FBT ON FBT.ID = FIT.BookingTransID
		WHERE FleetInvoiceID = @ID

		DECLARE FleetInvoiceTrans CURSOR FOR 
			SELECT ID , BookingTransID
				FROM FleetInvoiceTrans
					WHERE FleetInvoiceID = @FleetInvoiceID

		OPEN FleetInvoiceTrans 

		FETCH NEXT FROM FleetInvoiceTrans INTO	@TransID , @BookingTransID
		
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			SET @FleetInvoiceVehicleID		= NULL
			SET @FleetInvoiceVehicleTransID	= NULL

			INSERT INTO FleetInvoiceVehicles
				(	CompanyID		, BookingID				, BookingTransID	, 
					FleetInvoiceID	, FleetInvoiceTransID	,
					CreatedUser		, CreatedDate			, Note
				)
			VALUES
				(	@CompanyID		, @BookingID			, @BookingTransID	, 
					@ID				, @TransID				, 
					@UserID			, GETDATE()				, ''
				)
			
			SET @FleetInvoiceVehicleID = SCOPE_IDENTITY()

			INSERT INTO FleetInvoiceVehicleTrans
				(	CompanyID				, BookingID				, BookingTransID			,
					BookingVehicleID		, BookingVehicleTransID	,
					FleetInvoiceID			, FleetInvoiceTransID	, FleetInvoiceVehicleID		, 
					BookingDate				, VehicleSizeID			, VehicleCategoryID			,
					VehicleModelID			, Qty
				)	
			SELECT	@CompanyID				, FBVT.BookingID		, FBVT.BookingTransID		,
					FBVT.BookingVehicleID	, FBVT.ID				,
					@ID						, @TransID				, @FleetInvoiceVehicleID	,
					FBT.BookingDate			, FBVT.VehicleSizeID	, FBVT.VehicleCategoryID	,
					FBVT.VehicleModelID		, FBVT.Qty
				FROM FleetBookingVehicleTrans FBVT
					INNER JOIN FleetBookingTrans FBT ON FBT.ID = FBVT.BookingTransID
			WHERE FBVT.BookingID		= @BookingID
			  AND FBVT.BookingTransID	= @BookingTransID
			  
			DECLARE FleetInvoiceVehicleTrans CURSOR FOR 
				SELECT ID , BookingTransID , BookingVehicleID , BookingVehicleTransID
					FROM FleetInvoiceVehicleTrans
						WHERE FleetInvoiceID		= @FleetInvoiceID
						  AND FleetInvoiceTransID	= @TransID
						  AND FleetInvoiceVehicleID	= @FleetInvoiceVehicleID

			OPEN FleetInvoiceVehicleTrans 

			FETCH NEXT FROM FleetInvoiceVehicleTrans INTO	@FleetInvoiceVehicleTransID , @BookingTransID_Trans			,
															@BookingVehicleID_Trans		, @BookingVehicleTransID_Trans
		
			WHILE @@FETCH_STATUS = 0 
			BEGIN
				
				INSERT INTO FleetInvoiceVehicleTransDetails
					(	CompanyID		, BookingID				, BookingTransID		, 
						BookingVehicleID, BookingVehicleTransID	,
						FleetInvoiceID	, FleetInvoiceTransID	, FleetInvoiceVehicleID	, FleetInvoiceVehicleTransID	, 
						BookingDate		, VehicleSizeID			, VehicleModelID		, VehicleID						, 
						DriverID		, PlateNo				, Amount				, CurrencyID					,
						KMAmount		, NetTotalBeforeDiscount, DiscountTypeID		, 
						DiscountTotal	, NetTotalAfterDiscount
					)
				SELECT	CompanyID		, BookingID				, @BookingTransID_Trans	,
						BookingVehicleID, BookingVehicleTransID	,
						@ID				, @TransID				, @FleetInvoiceVehicleID, @FleetInvoiceVehicleTransID	, 
						BookingDate		, VehicleSizeID			, VehicleModelID		, VehicleID						, 
						DriverID		, PlateNo				, 0						, @CurrencyID					,
						0				, 0						, NULL					, 
						0				, 0
					FROM FleetBookingVehicleDriverTransDetails
				WHERE BookingID				= @BookingID
				  AND BookingTransID		= @BookingTransID_Trans
				  AND BookingVehicleID		= @BookingVehicleID_Trans
				  AND BookingVehicleTransID	= @BookingVehicleTransID_Trans

				FETCH NEXT FROM FleetInvoiceVehicleTrans INTO	@FleetInvoiceVehicleTransID , @BookingTransID_Trans			,
																@BookingVehicleID_Trans		, @BookingVehicleTransID_Trans

			END
			CLOSE FleetInvoiceVehicleTrans 
			DEALLOCATE FleetInvoiceVehicleTrans

			UPDATE FleetBookingVehicles
				SET FleetInvoiceID		= @FleetInvoiceID	,
					FleetInvoiceTransID	= @TransID
			WHERE BookingID			= @BookingID
			  AND BookingTransID	= @BookingTransID 

			FETCH NEXT FROM FleetInvoiceTrans INTO	@TransID , @BookingTransID

		END
		CLOSE FleetInvoiceTrans 
		DEALLOCATE FleetInvoiceTrans

		UPDATE FleetBooking
			SET	BookingStatusID = 'Invoiced_Fetched' 
		WHERE ID = @BookingID

		UPDATE FleetInvoices
			SET	FleetInvoiceStatusID = 'Fetched' 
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


-- SQL_STORED_PROCEDURE FleetInvoices_FinalApprove


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoices_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID						INT					DECLARE @FleetInvoiceCode					VARCHAR(50)
	DECLARE	@FleetInvoiceStatusID				VARCHAR(50)			DECLARE @FleetInvoiceDate					DATE
	DECLARE	@CustInvoiceDueDate					DATE

	DECLARE	@CustID								INT
	DECLARE	@CustNameAr							VARCHAR(250)		DECLARE	@CustNameEn							VARCHAR(250)
		
	DECLARE @DescriptionAr						VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr_Trans				VARCHAR(250)		DECLARE @DescriptionEn_Trans				VARCHAR(250)
		
	DECLARE @CustPostingProfileID				INT					DECLARE	@PaymentTermID					INT
		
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
	
	DECLARE @ID_Journal_Trans_Cust				INT

	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT					DECLARE @CreatedDate						DATE
	DECLARE @Note								VARCHAR(500)

	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE @ID_Journal_Trans_Debit				INT					DECLARE @ID_Journal_Trans_Credit			INT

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
	
	SELECT	@FleetInvoiceID						= ID								, @FleetInvoiceCode					= Code							,
			@CustID								= CustID							, @FleetInvoiceStatusID				= FleetInvoiceStatusID			,
			@FleetInvoiceDate					= FleetInvoiceDate					, 
			@DescriptionEn						= DescriptionEn						, @DescriptionAr					= DescriptionAr					, 
			@PaymentTermID						= PaymentTermID						, @CustPostingProfileID				= CustPostingProfileID			, 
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
		FROM FleetInvoices
	WHERE ID = @ID

	SET @ReferenceTableName		= 'FleetInvoices'
	SET @ReferenceTableRecordID	= @FleetInvoiceID

	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT	@CustNameAr = DescriptionAr		,
			@CustNameEn = DescriptionEn 
		FROM CustTable
	WHERE ID = @CustID
		
	IF @FleetInvoiceStatusID = 'Requested'
	BEGIN

		-- ### ### ###	Validation ### ### ### -- BEGIN
		BEGIN
			
			IF @CustPostingProfileID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Customer Posting Profile IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل العميل غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			-- 2 Fleet Invoice Trans No Records
			SELECT @TransCount = COUNT(ID) 
				FROM FleetInvoiceTrans
			WHERE FleetInvoiceID = @FleetInvoiceID
			
			IF ISNULL(@TransCount , 0) = 0
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'There is no records in Fleet invoice trans'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'لاتوجد حركات لفاتورة النقل'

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
		
		SET @FleetInvoiceStatusID = 'Posted'

		IF @ReceiptAmount > 0 AND @ReceiptAmount < @NetTotalAfterTax
		BEGIN
			SET @FleetInvoiceStatusID = 'Partially Paid'
		END 
		ELSE IF @ReceiptAmount > 0 AND @ReceiptAmount = @NetTotalAfterTax
		BEGIN
			SET @FleetInvoiceStatusID = 'Fully Paid'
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
			
			SELECT  @JournalNameID = FleetInvoiceJN
				FROM FleetParameter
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

			SET @VoucherID			= @FleetInvoiceCode
			
			EXECUTE AccountJournal_CreateAutomatic	
							@JournalNameID			, @FleetInvoiceDate		, @ID_Journal	OUTPUT	, @VoucherID	OUTPUT		, 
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
				SET VoucherDate		= @FleetInvoiceDate		,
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
			
			EXECUTE AccountJournalTrans_CreateAutomatic	
									0								, @ID_Journal				, @VoucherID				, 
									'Customer'						, @CustID					,
									@NetTotalAfterTax				, 0							,
									0								, 0							, @CurrencyID				, @ExchangeRate			,
									@CustPostingProfileID			, @PaymentTermID		, 'Journal Trans'			,
									@DescriptionAr					, @DescriptionEn			, NULL						, NULL					,
									NULL							, @ReferenceTableName		, @ReferenceTableRecordID	, ''					,
									NULL							, @CompanyID				, @UserID					, @LanguageID			, 
									@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
									@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			SET @ID_Journal_Trans_Cust = @ID_Journal_Trans

			EXECUTE AccountJournalTransDetails_CreateAutomatic	1									, @ID_Journal				,				
																@NetTotalAfterTax					, 0							,
																@MainCurrencyNetTotalAfterTax		, 0							,
																NULL								, @ExchangeRate				,
																@ID_Journal_Trans					, 							
																@ReferenceTableName					, @ReferenceTableRecordID	,
																'Journal Trans'						, @ID_Journal_Trans			,
																NULL								,
																0									, ''						,
																0									, NULL						,
																@CustInvoiceDueDate					,
																0									, @CompanyID				,
																@UserID								, @LanguageID

		END
		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --End
		
		---- ### ### ### CREATE JOURNAL TRANS -- Invoice Trans ### ### ### -- Start
		BEGIN
			
			SET @ReferenceTableName		= 'FleetInvoiceTrans'

			SELECT  @LedgerAccountID = FleetInvoiceLedgerAccountID
				FROM FleetParameter
			WHERE ID = 1

			DECLARE FleetInvoiceTrans CURSOR FOR  
				SELECT	FIT.ID						, FIT.CompanyID			, 
						FIT.NetTotalBeforeDiscount	, FIT.DiscountTotal		, FIT.NetTotalAfterDiscount	,
						FIT.DiscountTypeID			, CDT.AccountTypeID		, 
						CDT.AccountID				, CDT.AccountCode
					FROM FleetInvoiceTrans FIT
							LEFT JOIN CustDiscountTypes CDT ON FIT.DiscountTypeID = CDT.ID
						WHERE FleetInvoiceID = @FleetInvoiceID
				
			OPEN FleetInvoiceTrans   
			
			FETCH NEXT FROM FleetInvoiceTrans INTO	@TransID				, @TransCompanyID			, 
													@NetTotalBeforeDiscount	, @DiscountTotal			, @NetTotalAfterDiscount	,
													@DiscountTypeID			, @DiscountAccountTypeID	, 
													@DiscountAccountID		, @DiscountAccountCode
			WHILE @@FETCH_STATUS = 0   
			BEGIN   
				
				SET @ReferenceTableRecordID	= @TransID

				SET @EmpID					= NULL

				IF	@LedgerAccountID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Ledger Account must be fill in Fleet Parameter '
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'الحساب المالي يجب تعبئته في متغيرات النقل '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END
				
				IF @NetTotalBeforeDiscount > 0 AND @DiscountTypeID IS NOT NULL AND @DiscountAccountID IS NOT NULL
					SET @NetTotalAfterDiscount = @NetTotalBeforeDiscount
				
				IF @NetTotalAfterDiscount > 0
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW		@ID_Journal						, @VoucherID							,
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
					
					--SET @LedgerAccountID = NULL
					
					--SELECT @LedgerAccountID = CompanyACreditAccountID
					--	FROM LedgerInterCompanies
					--WHERE CompanyAID = @TransCompanyID
					--  AND CompanyBID = @CompanyID
		
					--IF @LedgerAccountID IS NULL
					--	SELECT @LedgerAccountID = CompanyBCreditAccountID
					--		FROM LedgerInterCompanies 
					--	WHERE CompanyBID = @TransCompanyID 
					--	  AND CompanyAID = @CompanyID

					--EXECUTE	AccountJournalTrans_CreateAutomatic_NEW	0									, @ID_Journal							, @VoucherID		, 
					--												'Ledger'							, @LedgerAccountID						,
					--												@NetTotalAfterDiscount				, 0										,
					--												@MainCurrencyNetTotalAfterDiscount	, 0										,
					--												@CurrencyID							, @ExchangeRate							,
					--												NULL								, NULL									, NULL				,
					--												@DescriptionAr_Trans				, @DescriptionEn_Trans					, 
					--												NULL								, NULL									, NULL				,
					--												NULL								, NULL									, NULL				,
					--												@ReferenceTableName					, @ReferenceTableRecordID				, ''				, 
					--												NULL								, @TransCompanyID						,
					--												@UserID								, @LanguageID							, 
					--												@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT	, 
					--												@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT
			
					--SET @LedgerAccountID = NULL
						
					--SELECT @LedgerAccountID = CompanyBDebitAccountID 
					--	FROM LedgerInterCompanies
					--WHERE CompanyBID = @CompanyID 
					--  AND CompanyAID = @TransCompanyID
						
					--IF @LedgerAccountID IS NULL
					--	SELECT @LedgerAccountID = CompanyADebitAccountID 
					--		FROM LedgerInterCompanies 
					--	WHERE CompanyAID = @CompanyID
					--	  AND CompanyBID = @TransCompanyID

					--EXECUTE	AccountJournalTrans_CreateAutomatic_NEW	0									, @ID_Journal							, @VoucherID		,
					--												'Ledger'							, @LedgerAccountID						,
					--												0									, @NetTotalAfterDiscount				,
					--												0									, @MainCurrencyNetTotalAfterDiscount	,
					--												@CurrencyID							, @ExchangeRate							,
					--												NULL								, NULL									, NULL				,
					--												@DescriptionAr_Trans				, @DescriptionEn_Trans					, 
					--												NULL								, NULL									, NULL				,
					--												NULL								, NULL									, NULL				,
					--												@ReferenceTableName					, @ReferenceTableRecordID				, ''				, 
					--												NULL								, @CompanyID							, 
					--												@UserID								, @LanguageID							, 
					--												@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT	, 
					--												@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT
			
					
					--EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
					--												@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
					--												@TransCompanyID						, @CompanyID							,
					--												@NetTotalAfterDiscount				, @MainCurrencyNetTotalAfterDiscount	,
					--												@CurrencyID							, @MainCurrencyID						,
					--												0									,
					--												@DescriptionEn_Trans				, @DescriptionAr_Trans					,
					--												NULL								, NULL									,
					--												NULL								, NULL									,
					--												NULL								, NULL									,
					--												NULL								, NULL									,
					--												NULL								, NULL									,
					--												NULL								, NULL									,
					--												@ReferenceTableName					, @ReferenceTableRecordID				,
					--												@Note								,
					--												@CompanyID							, @UserID								,
					--												@LanguageID							, @ErrorMessage		OUTPUT

					EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
																	@CompanyID							, @TransCompanyID						, 
																	@NetTotalAfterDiscount				, @MainCurrencyNetTotalAfterDiscount	,
																	@CurrencyID							, @MainCurrencyID						,
																	0									,
																	@DescriptionEn_Trans				, @DescriptionAr_Trans					,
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
				
				FETCH NEXT FROM FleetInvoiceTrans INTO	@TransID				, @TransCompanyID			, 
														@NetTotalBeforeDiscount	, @DiscountTotal			, @NetTotalAfterDiscount	,
														@DiscountTypeID			, @DiscountAccountTypeID	, 
														@DiscountAccountID		, @DiscountAccountCode

			END

			CLOSE FleetInvoiceTrans
			DEALLOCATE FleetInvoiceTrans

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
			
			SET @ReferenceTableName		= 'FleetInvoices'
			SET @ReferenceTableRecordID	= @FleetInvoiceID

			SET @DescriptionEn_Trans	= 'Direct receipt from Fleet invoice : '		+ @FleetInvoiceCode	+ ', In : '		+ CONVERT( VARCHAR(30) , @FleetInvoiceDate)
			SET @DescriptionAr_Trans	= 'الاستلام المباشر من فاتورة النقل رقم : '	+ @FleetInvoiceCode	+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @FleetInvoiceDate)
			
			SET @TransCount	= 0

			SELECT @TransCount	= COUNT(ID)
				FROM FleetInvoiceReceipts
			WHERE FleetInvoiceID = @FleetInvoiceID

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

						SELECT	@CashierStatusID		= StatusID			,
								@CashierMangaedByUser	= MangaedByUser		,
								@ReceiptCompanyID		= CashierCompanyID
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
																	@FleetInvoiceDate		, @ReceiptAmount			, 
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
				
					ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
					BEGIN
					
						IF @ReceiptAccountTypeID <> 'Ledger'
						BEGIN

							IF @LanguageID = 1
								SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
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
																	'Customer'						, @CustID								, 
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
																	@CompanyID						, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT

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
				
					EXECUTE CashReceiptCheques_Receive	@ReceiptBankNameID			, @ReceiptChequeNumber			, @ReceiptChequeID 	OUTPUT	,
														@FleetInvoiceDate			, @ReceiptChequeDate			, 
														@ReceiptAccountTypeID		, @ReceiptAccountID				, 
														@CashierID					, @ReceiptMethodID				,
														'Customer'					, @CustID						, 
														@ID_Journal					, @ID_Journal_Trans				, 
														@ReferenceTableName			, @ReferenceTableRecordID		,
														NULL						, NULL							,
														@UserID						, @FleetInvoiceDate				, 
														@CompanyID					, @UserID						, @LanguageID

				END
				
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

				SET @ReferenceTableName		= 'FleetInvoiceReceipts'
			
				DECLARE FleetInvoiceReceipts CURSOR FOR  
					SELECT ID , ReceiptAmount , MainCurrencyReceiptAmount
						FROM FleetInvoiceReceipts
							WHERE FleetInvoiceID = @FleetInvoiceID

				OPEN FleetInvoiceReceipts

				FETCH NEXT FROM FleetInvoiceReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount
			
				WHILE @@FETCH_STATUS = 0   
				BEGIN
					
					SET @ReferenceTableRecordID	= @TransID
					
					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Customer'						, @CustID								, 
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
																		@CompanyID						, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT

					EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
																		0								, @ReceiptAmount					,
																		0								, @MainCurrencyReceiptAmount		,
																		NULL							, @ExchangeRate						,
																		@ID_Journal_Trans				, 								
																		@ReferenceTableName				, @ReferenceTableRecordID			,
																		'CI'							, @FleetInvoiceID					,
																		@ID_Journal_Trans_Cust			,
																		0								, ''								,
																		0								, NULL								,
																		NULL							,
																		0								, @CompanyID						,
																		@UserID							, @LanguageID
						
					EXECUTE CustInvoiceReceipts_FinalApprove @MenuID , @TransID ,  @ID_Journal , @VoucherID , @CompanyID , @UserID , @LanguageID
					
					FETCH NEXT FROM FleetInvoiceReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount
			
				END

				CLOSE FleetInvoiceReceipts   
				DEALLOCATE FleetInvoiceReceipts
			
			END
			
		END
		-- ### ### ### Receipts  ### ### ### --End

		-- يجب تفعيلها بعد كتاة كود الضريبة الخاص في فاتورة النقل

		--EXECUTE LedgerTaxTransactions_PostAutomatic_NEW	'CI'		, @ID			,  @ID_Journal	, @VoucherID	, 'Posted'	, 
		--													@CompanyID	, @UserID		, @MenuID		, @LanguageID 

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID
											
		--UPDATE FBT
		--	SET BookingStatusID = 'Invoiced'
		--FROM FleetBookingTrans FBT
		--	INNER JOIN FleetInvoiceTrans FIT ON FBT.ID = FIT.BookingTransID
		--WHERE FIT.FleetInvoiceID = @ID

		UPDATE FleetInvoices
			SET FleetInvoiceStatusID	= @FleetInvoiceStatusID	,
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
			SET @ErrorMessage = 'حالة فاتورة النقل لابد أن تكون مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE FleetInvoices_FirstApprove

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoices_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FleetInvoiceSeqID				INT						DECLARE @FleetInvoiceStatusID			VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @FleetInvoiceDate				DATE
	DECLARE @CustID							INT						DECLARE	@BookingID						INT	

	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT  @Code					= Code					,
			@FleetInvoiceStatusID	= FleetInvoiceStatusID	,
			@FleetInvoiceDate		= FleetInvoiceDate		,
			@CustID					= CustID				, 
			@BookingID				= BookingID
		FROM FleetInvoices
	WHERE ID = @ID

	IF @FleetInvoiceStatusID = 'Calculated'
	BEGIN
					
		UPDATE FleetInvoices 
			SET FleetInvoiceStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Should Be Calculated '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون محتسبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
			
END




-- SQL_STORED_PROCEDURE FleetInvoices_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoices_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FleetInvoiceSeqID			INT					DECLARE @FleetInvoiceStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @FleetInvoiceDate			DATE

	DECLARE @PropertyClaimID			INT					DECLARE @PropertyClaimTransID		INT	
		
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @Code						= Code					,
			@FleetInvoiceStatusID		= FleetInvoiceStatusID	,
			@FleetInvoiceDate			= FleetInvoiceDate
		FROM FleetInvoices
	WHERE ID = @ID

	IF @FleetInvoiceStatusID IN ('Created','Fetched','Calculated')
	BEGIN
		
		DELETE FROM FleetInvoiceReceipts
			WHERE FleetInvoiceID = @ID

		DELETE FROM FleetInvoiceTrans
			WHERE FleetInvoiceID = @ID

		UPDATE FleetInvoices 
			SET FleetInvoiceStatusID = 'Rejected'
		WHERE ID = @ID

		UPDATE FleetBooking 
			SET FleetInvoiceID = NULL
		WHERE FleetInvoiceID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Should Be Created or Fetched or Calculated'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة او جلب او محتسبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
			
END




-- SQL_STORED_PROCEDURE FleetInvoices_Validate


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoices_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@FleetInvoiceID						INT					DECLARE	@FleetInvoiceStatusID			VARCHAR(50)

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
	

	SELECT	@FleetInvoiceID					= ID										, @FleetInvoiceStatusID			= FleetInvoiceStatusID			,
			@CustID							= CustID									,
			@PaymentTermID					= PaymentTermID								,
			@ReceiptAmount					= ReceiptAmount 							, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount		,
			@ReceiptMethodID				= ReceiptMethodID							, @ReceiptMethodTypeID			= ReceiptMethodTypeID			,
			@ReceiptAccountTypeID			= ReceiptAccountTypeID						, @ReceiptAccountCode			= ReceiptAccountCode			,
			@ReceiptAccountID				= ReceiptAccountID							, 
			@ReceiptBankNameID				= ReceiptBankNameID							, @ReceiptChequeDate			= ReceiptChequeDate				,
			@ReceiptChequeNumber			= ReceiptChequeNumber						, @CashierID					= CashierID						,
			@NetTotalAfterTax				= ISNULL(NetTotalAfterTax				, 0),
			@MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax	, 0)
		FROM FleetInvoices 
	WHERE ID = @ID
	
	SET @ReferenceTableName		= 'FleetInvoices'
	SET @ReferenceTableRecordID	= @ID

	IF @FleetInvoiceStatusID = 'Requested'
	BEGIN
		
		SELECT @TransCount = COUNT(ID) 
			FROM FleetInvoiceTrans
		WHERE FleetInvoiceID = @ID
			
		IF ISNULL(@TransCount , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is no records in Fleet invoice trans'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لاتوجد حركات لفاتورة النقل'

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
		
		SELECT	@NetTotalAfterTax_SUM				= ISNULL(SUM(NetTotalAfterTax				)	, 0)	,
				@MainCurrencyNetTotalAfterTax_SUM	= ISNULL(SUM(MainCurrencyNetTotalAfterTax	)	, 0)
			FROM FleetInvoiceTrans
		WHERE FleetInvoiceID = @ID

		IF @NetTotalAfterTax <> @NetTotalAfterTax_Sum
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Net Total After Tax In Header Is Not Equal The Transaction Net Total After Tax'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' قيمة المبلغ الإجمالي بعد الضريبة بالرئيسي لاتساوى قيمة المبلغ الإجمالي بعد الضريبة بالحركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		IF @MainCurrencyNetTotalAfterTax <> @MainCurrencyNetTotalAfterTax_Sum
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Main Currency Net Total After Tax In Header Is Not Equal The Transaction Main Currency Net Total After Tax'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة المبلغ الإجمالي بعد الضريبة بالعمله الرئيسيه بالرئيسي لاتساوى قيمة المبلغ الإجمالي بعد الضريبة  بالعمله الرئيسيه بالحركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### #### ##### Receipts ### #### ##### START
		BEGIN
			
			EXECUTE CustPaymentTerms_ReceiptMethodValidation	@PaymentTermID						, @ReceiptMethodID						,
																@NetTotalAfterTax					, @ReceiptAmount						,
																@ReceiptAmount_Validation	OUTPUT	,
																@NumberOfDays				OUTPUT	, @ReceiptPercentage			OUTPUT	,
																@AutomaticReceipt			OUTPUT	,
																@CompanyID							, @UserID								,
																@LanguageID							, @ErrorMessage					OUTPUT
			IF @ErrorMessage <> 'OK'
			BEGIN
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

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
			
			SET @ReferenceTableName		= 'FleetInvoices'
			SET @ReferenceTableRecordID	= @FleetInvoiceID

			SET @TransCount	= 0

			SELECT @TransCount	= COUNT(ID)
				FROM FleetInvoiceReceipts
			WHERE FleetInvoiceID = @FleetInvoiceID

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
						SET @ErrorMessage =  'Receipt Method is empty' 					
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =  'طريقة الاستلام فارغه '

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
								SET @ErrorMessage =  ' Whwn Method Type is Cash the Receipt Account Type must be Cashier'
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
								SET @ErrorMessage =  ' Whwn Method Type is Custody the Receipt Account Type must be Custody'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						SELECT	@CustodyStatusID	= CustodyStatusID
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

					END

					ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
					BEGIN
				
						IF @ReceiptAccountTypeID <> 'Bank'
						BEGIN
					
							IF @LanguageID = 1
								SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer the Receipt Account Type must be Bank'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي يجب ان يكون نوع حساب الاستلام هو بنك'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

					ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
					BEGIN
				
						IF @ReceiptAccountTypeID <> 'Ledger'
						BEGIN
					
							IF @LanguageID = 1
								SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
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

				DECLARE FleetInvoiceReceipts CURSOR FOR  
					SELECT ID
						FROM FleetInvoiceReceipts
							WHERE FleetInvoiceID = @FleetInvoiceID

				OPEN FleetInvoiceReceipts

				FETCH NEXT FROM FleetInvoiceReceipts INTO @TransID
			
				WHILE @@FETCH_STATUS = 0   
				BEGIN
			
					EXECUTE FleetInvoiceReceipts_Validate @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
					FETCH NEXT FROM FleetInvoiceReceipts INTO @TransID
			
				END

				CLOSE FleetInvoiceReceipts   
				DEALLOCATE FleetInvoiceReceipts
		
			END

		END
		-- ### #### ##### Receipts ### #### ##### END

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون منشأة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END	
		
END




-- SQL_STORED_PROCEDURE FleetInvoiceTrans_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoiceTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID					INT						
	
	DECLARE @Distance						DECIMAL(18 ,6)			DECLARE @TotalDistance						DECIMAL(18 ,6)	
	DECLARE @KMDistanceDifference			DECIMAL(18,6)

	DECLARE	@Amount							DECIMAL(18,6)			DECLARE @KMAmount							DECIMAL(18,6)
	DECLARE @DiscountTypeID					INT
	DECLARE	@ManualDiscount					BIT						DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE	@DiscountTotal					DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			
	DECLARE @DiscountPercentage				DECIMAL(18,6)	
	
	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	
	
	DECLARE @PricingCurrencyAmount			DECIMAL(18,6)			DECLARE @PricingCurrencyKMAmount			DECIMAL(18,6)
	DECLARE @PricingCurrencyNetTotalAmount	DECIMAL(18,6)

	DECLARE	@TransID						INT						DECLARE	@ErrorMessage						VARCHAR(255)
	
	SELECT	@FleetInvoiceID			= FleetInvoiceID				, @DiscountTypeID		= DiscountTypeID			,
			@DiscountTotal			= ISNULL(DiscountTotal , 0)		, 
			@CurrencyID				= CurrencyID					, @MainCurrencyID		= MainCurrencyID			,
			@ExchangeRate			= ExchangeRate
		FROM FleetInvoiceTrans 
	WHERE ID = @ID

	DECLARE FleetInvoiceVehicleTransDetails CURSOR FOR  
		SELECT ID
			FROM FleetInvoiceVehicleTransDetails
				WHERE FleetInvoiceTransID = @ID
		
	OPEN FleetInvoiceVehicleTransDetails   
		
	FETCH NEXT FROM FleetInvoiceVehicleTransDetails INTO @TransID
		
	WHILE @@FETCH_STATUS = 0   
	BEGIN
			
		EXECUTE FleetInvoiceVehicleTransDetails_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
		FETCH NEXT FROM FleetInvoiceVehicleTransDetails INTO @TransID
			
	END
	CLOSE FleetInvoiceVehicleTransDetails   
	DEALLOCATE FleetInvoiceVehicleTransDetails

	SELECT	@Amount								= ISNULL(SUM(Amount)						, 0)	,
			@KMAmount							= ISNULL(SUM(KMAmount)						, 0)	,
			@NetTotalBeforeDiscount				= ISNULL(SUM(NetTotalBeforeDiscount)		, 0)	,
			@NetTotalAfterDiscount				= ISNULL(SUM(NetTotalAfterDiscount)			, 0)	,
			@DiscountTotal						= ISNULL(SUM(DiscountTotal)					, 0)	,
			@PricingCurrencyAmount				= ISNULL(SUM(PricingCurrencyAmount	)		, 0)	,
			@PricingCurrencyKMAmount			= ISNULL(SUM(PricingCurrencyKMAmount)		, 0)	,
			@PricingCurrencyNetTotalAmount		= ISNULL(SUM(PricingCurrencyNetTotalAmount)	, 0)
		FROM FleetInvoiceVehicleTransDetails 
	WHERE FleetInvoiceTransID	= @ID

	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate

	IF ABS(@PricingCurrencyAmount)			< 0.0000001 SET @PricingCurrencyAmount = 0
	SET	@PricingCurrencyAmount				= CAST (@PricingCurrencyAmount AS DECIMAL(18,6))

	IF ABS(@PricingCurrencyKMAmount)		< 0.0000001 SET @PricingCurrencyKMAmount = 0
	SET	@PricingCurrencyKMAmount			= CAST (@PricingCurrencyKMAmount AS DECIMAL(18,6))

	IF ABS(@PricingCurrencyNetTotalAmount)	< 0.0000001 SET @PricingCurrencyNetTotalAmount = 0
	SET	@PricingCurrencyNetTotalAmount		= CAST (@PricingCurrencyNetTotalAmount AS DECIMAL(18,6))

	IF ABS(@Amount)							< 0.0000001 SET @Amount = 0
	SET	@Amount								= CAST (@Amount AS DECIMAL(18,6))
	
	IF ABS(@KMAmount)						< 0.0000001 SET @KMAmount = 0
	SET	@KMAmount							= CAST (@KMAmount AS DECIMAL(18,6))

	IF ABS(@NetTotalBeforeDiscount)			< 0.0000001 SET @NetTotalBeforeDiscount = 0
	SET	@NetTotalBeforeDiscount				= CAST (@NetTotalBeforeDiscount AS DECIMAL(18,6))
	
	IF ABS(@DiscountTotal)					< 0.0000001 SET @DiscountTotal = 0
	SET	@DiscountTotal						= CAST (@DiscountTotal AS DECIMAL(18,6))
	
	IF ABS(@NetTotalAfterDiscount)			< 0.0000001 SET @NetTotalAfterDiscount = 0
	SET	@NetTotalAfterDiscount				= CAST (@NetTotalAfterDiscount AS DECIMAL(18,6))
	
	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
	END
	 
	SET @MainCurrencyAmount						= @Amount					* @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount		= @NetTotalAfterDiscount	* @ExchangeRate
	
	IF ABS(@MainCurrencyAmount)					< 0.0000001 SET @MainCurrencyAmount = 0
	SET	@MainCurrencyAmount						= CAST (@MainCurrencyAmount AS DECIMAL(18,6))
	
	IF ABS(@MainCurrencyNetTotalAfterDiscount)	< 0.0000001 SET @MainCurrencyNetTotalAfterDiscount = 0
	SET	@MainCurrencyNetTotalAfterDiscount		= CAST (@MainCurrencyNetTotalAfterDiscount AS DECIMAL(18,6))
	
	UPDATE FleetInvoiceTrans
		SET Amount								= @Amount								,
			KMAmount							= @KMAmount								,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			TaxAmount							= 0										,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			ExchangeRate						= @ExchangeRate							,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
			PricingCurrencyAmount				= @PricingCurrencyAmount				,
			PricingCurrencyKMAmount				= @PricingCurrencyKMAmount				,
			PricingCurrencyNetTotalAmount		= @PricingCurrencyNetTotalAmount
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE FleetInvoiceVehicleTransDetails_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetInvoiceVehicleTransDetails_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetInvoiceID					INT						DECLARE @FleetInvoiceTransID				INT		
	
	DECLARE @Distance						DECIMAL(18 ,6)			DECLARE @TotalDistance						DECIMAL(18 ,6)	
	DECLARE @KMDistanceDifference			DECIMAL(18,6)

	DECLARE @PricingExchangeRate			DECIMAL(18,6)

	DECLARE	@Amount							DECIMAL(18,6)			DECLARE @KMAmount							DECIMAL(18,6)
	DECLARE @DiscountTypeID					INT
	DECLARE	@ManualDiscount					BIT						DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE	@DiscountTotal					DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			
	DECLARE @DiscountPercentage				DECIMAL(18,6)			DECLARE @DiscountPerUnit					DECIMAL(18,6)
	DECLARE @Qty							INT
	
	DECLARE @PricingCurrencyAmount			DECIMAL(18,6)			DECLARE @PricingCurrencyKMAmount			DECIMAL(18,6)
	DECLARE @PricingCurrencyNetTotalAmount	DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	
	
	DECLARE @RateTypeID						INT						DECLARE @VehicleBrandID						INT	 
	DECLARE @VehicleModelID					INT						DECLARE @VehicleNumberOfSeats				INT	 
	DECLARE @VehicleSizeID					INT						DECLARE @VehicleCategoryID					INT	 
	DECLARE @NumberOfPassengers				INT

	DECLARE	@TransID						INT						DECLARE	@ErrorMessage						VARCHAR(255)
	
	SELECT	@FleetInvoiceID			= FleetInvoiceID		, @FleetInvoiceTransID		= FleetInvoiceTransID			,
			@Amount					= ISNULL(Amount	, 0)	, @KMAmount					= ISNULL(KMAmount , 0)			,
			@PricingCurrencyAmount	= PricingCurrencyAmount	, @PricingCurrencyKMAmount	= PricingCurrencyKMAmount
		FROM FleetInvoiceVehicleTransDetails 
	WHERE ID = @ID

	SELECT	@DiscountTypeID			= DiscountTypeID		, @DiscountTotal		= ISNULL(DiscountTotal , 0)	, 
			@CurrencyID				= CurrencyID			, @MainCurrencyID		= MainCurrencyID			,
			@ExchangeRate			= ExchangeRate
		FROM FleetInvoiceTrans 
	WHERE ID = @FleetInvoiceTransID

	SELECT	@PricingExchangeRate = ISNULL(PricingExchangeRate ,0)
		FROM FleetInvoices
	WHERE ID = @FleetInvoiceID

	SET @Qty = 0

	SELECT @Qty = COUNT(ID) 
		FROM FleetInvoiceVehicleTransDetails
	WHERE FleetInvoiceTransID = @FleetInvoiceTransID

	--Discount Types
	SELECT	@ManualDiscount						= ISNULL(Manual				, 0	)	,
			@DiscountPercentage_DiscountType	= ISNULL(DiscountPercentage , 0 )
		FROM CustDiscountTypes
	WHERE ID = @DiscountTypeID

	IF @ManualDiscount = 0
	BEGIN
		
		SET @DiscountPercentage = @DiscountPercentage_DiscountType
		SET @DiscountTotal		= 0

	END

	SET @Amount				= @PricingCurrencyAmount * @PricingExchangeRate
	SET @KMAmount			= @PricingCurrencyKMAmount * @PricingExchangeRate
	SET	@DiscountPerUnit	= 0

	IF @Amount <= 0
	BEGIN
		
		SET @Amount				= 0
		SET @DiscountTotal		= 0.
		SET	@DiscountPerUnit	= 0
		SET	@DiscountPercentage	= 0

	END
	
	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END

	SET @NetTotalBeforeDiscount			= @Amount + @KMAmount
	
	SET @PricingCurrencyNetTotalAmount	= @PricingCurrencyAmount + @PricingCurrencyKMAmount

	IF @DiscountTotal > 0
	BEGIN
		SET	@DiscountPercentage	= 0
		SET @DiscountPerUnit	= 0
	END
	ELSE IF @DiscountPercentage > 0
	BEGIN
		
		SET @DiscountPerUnit	= 0

	END
	
	IF @NetTotalBeforeDiscount > 0
	BEGIN

		IF @DiscountPercentage > 0
		BEGIN
			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
				SET @DiscountPercentage = 0

			SET @DiscountTotal		= @NetTotalBeforeDiscount	* @DiscountPercentage / 100
		END

		ELSE IF @DiscountTotal > 0
		BEGIN
			IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
				SET @DiscountTotal = 0

			SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
			SET @DiscountPerUnit	= @DiscountTotal		/ @Qty
		END
	END

	IF ABS(@PricingCurrencyAmount)			< 0.0000001 SET @PricingCurrencyAmount = 0
	SET	@PricingCurrencyAmount				= CAST (@PricingCurrencyAmount AS DECIMAL(18,6))

	IF ABS(@PricingCurrencyKMAmount)		< 0.0000001 SET @PricingCurrencyKMAmount = 0
	SET	@PricingCurrencyKMAmount			= CAST (@PricingCurrencyKMAmount AS DECIMAL(18,6))

	IF ABS(@PricingCurrencyNetTotalAmount)	< 0.0000001 SET @PricingCurrencyNetTotalAmount = 0
	SET	@PricingCurrencyNetTotalAmount		= CAST (@PricingCurrencyNetTotalAmount AS DECIMAL(18,6))

	IF ABS(@Amount)							< 0.0000001 SET @Amount = 0
	SET	@Amount								= CAST (@Amount AS DECIMAL(18,6))
	
	IF ABS(@KMAmount)						< 0.0000001 SET @KMAmount = 0
	SET	@KMAmount							= CAST (@KMAmount AS DECIMAL(18,6))

	IF ABS(@NetTotalBeforeDiscount)			< 0.0000001 SET @NetTotalBeforeDiscount = 0
	SET	@NetTotalBeforeDiscount				= CAST (@NetTotalBeforeDiscount AS DECIMAL(18,6))
	
	IF ABS(@DiscountPerUnit)				< 0.0000001 SET @DiscountPerUnit = 0
	SET	@DiscountPerUnit					= CAST (@DiscountPerUnit AS DECIMAL(18,6))
	
	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountPerUnit

	IF ABS(@NetTotalAfterDiscount)			< 0.0000001 SET @NetTotalAfterDiscount = 0
	SET	@NetTotalAfterDiscount				= CAST (@NetTotalAfterDiscount AS DECIMAL(18,6))
	
	UPDATE FleetInvoiceVehicleTransDetails
		SET Amount								= @Amount								,
			KMAmount							= @KMAmount								,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountTotal						= @DiscountPerUnit						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			PricingCurrencyAmount				= @PricingCurrencyAmount				,
			PricingCurrencyKMAmount				= @PricingCurrencyKMAmount				,
			PricingCurrencyNetTotalAmount		= @PricingCurrencyNetTotalAmount
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE FleetPricingRates_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetPricingRates_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PricingRateID						INT					DECLARE @PricingRateDate					DATE

	DECLARE @Amount								DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT

	DECLARE	@TransID							INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@PricingRateID		= ID				,
			@PricingRateDate	= PricingRateDate	,
			@CurrencyID			= CurrencyID
		FROM FleetPricingRates
	WHERE ID = @ID
	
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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PricingRateDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE FleetPricingRates
			SET CurrencyID			= @CurrencyID		,
				MainCurrencyID		= @MainCurrencyID	,
				ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

	DECLARE FleetPricingRateDetails CURSOR FOR 
		SELECT ID , Amount
			FROM FleetPricingRateDetails 
		WHERE PricingRateID	= @ID
				
	OPEN FleetPricingRateDetails
			
	FETCH NEXT FROM FleetPricingRateDetails INTO @TransID , @Amount
			
	WHILE @@FETCH_STATUS = 0 
	BEGIN 
		
		IF ABS(@Amount)					< 0.0000001 SET @Amount = 0
		SET	@Amount						= CAST (@Amount AS DECIMAL(18,6))

		SET @MainCurrencyAmount			= @Amount * @ExchangeRate

		IF ABS(@MainCurrencyAmount)		< 0.001 SET @MainCurrencyAmount = 0
		SET	@MainCurrencyAmount			= CAST (@MainCurrencyAmount AS DECIMAL(18,6))

		UPDATE FleetPricingRateDetails
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate			,
				Amount				= @Amount				,
				MainCurrencyAmount	= @MainCurrencyAmount
		WHERE ID = @TransID

		FETCH NEXT FROM FleetPricingRateDetails INTO @TransID , @Amount
	END 

	CLOSE FleetPricingRateDetails 
	DEALLOCATE FleetPricingRateDetails
	
END


-- SQL_STORED_PROCEDURE FleetPricingRates_FetchTemplate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetPricingRates_FetchTemplate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PricingRateID						INT					DECLARE @PricingRateDate				DATE
	DECLARE @PricingRateTemplateID				INT

	DECLARE @Amount								DECIMAL(18,6)		DECLARE @MainCurrencyAmount				DECIMAL(18,6)

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate					INT

	DECLARE	@TransID							INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@PricingRateID			= ID						,
			@PricingRateDate		= PricingRateDate			,
			@CurrencyID				= CurrencyID				,
			@ExchangeRate			= ExchangeRate				,
			@PricingRateTemplateID	= PricingRateTemplateID
		FROM FleetPricingRates
	WHERE ID = @ID
	
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)


	INSERT INTO FleetPricingRateDetails
		(	CompanyID		, PricingRateID			, RateTypeID		, 
			DescriptionEn	, DescriptionAr			, 
			VehicleSizeID	, VehicleCategoryID		,
			Amount			, MainCurrencyAmount	, 
			CurrencyID		, MainCurrencyID		, ExchangeRate		, 
			CreatedUser		, CreatedDate			, Note
		)
	SELECT	@CompanyID		, @ID					, RateTypeID		, 
			DescriptionEn	, DescriptionAr			, 
			VehicleSizeID	, VehicleCategoryID		,
			0				, 0						, 
			@CurrencyID		, @MainCurrencyID		, @ExchangeRate		, 
			@UserID			, GETDATE()				, ''
		FROM FleetPricingRateTemplateDetails
	WHERE TemplateID = @PricingRateTemplateID

END


-- SQL_STORED_PROCEDURE FleetPricingRateTemplates_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetPricingRateTemplates_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @RateTypeID							INT					
	DECLARE	@DescriptionEn						VARCHAR(255)				DECLARE	@DescriptionAr					VARCHAR(255)

	DECLARE @PricingRateDate					DATE
	DECLARE @PricingRateTemplateID				INT

	DECLARE @Amount								DECIMAL(18,6)		DECLARE @MainCurrencyAmount				DECIMAL(18,6)

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate					INT

	DECLARE	@TransID							INT					
	DECLARE @TransCount							INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SET @TransCount = 0

	SELECT @TransCount = Count(ID)
		FROM FleetPricingRateTemplateDetails
	WHERE TemplateID = @ID

	IF ISNULL(@TransCount ,0 ) = 0 
	BEGIN
		
		DECLARE FleetBookingTrans CURSOR FOR 
			SELECT ID , DescriptionEn , DescriptionAr
				FROM FleetRateTypes
					
		OPEN FleetBookingTrans 

		FETCH NEXT FROM FleetBookingTrans INTO @RateTypeID , @DescriptionEn , @DescriptionAr
		
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			INSERT INTO FleetPricingRateTemplateDetails
				(	CompanyID		, TemplateID		, RateTypeID		, 
					DescriptionEn	, DescriptionAr		, 
					VehicleSizeID	, VehicleCategoryID
				)
			SELECT  @CompanyID		, @ID				, @RateTypeID		, 
					@DescriptionEn	, @DescriptionAr	, 
					FVS.ID			, FVC.ID
			FROM FleetVehicleSizes FVS
					LEFT OUTER JOIN FleetVehicleCategories FVC ON FVC.VehicleSizeID = FVS.ID
			 
			FETCH NEXT FROM FleetBookingTrans INTO @RateTypeID , @DescriptionEn , @DescriptionAr
		END
		CLOSE FleetBookingTrans 
		DEALLOCATE FleetBookingTrans
	END
END


-- SQL_STORED_PROCEDURE FleetRentAgreements_Create
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetRentAgreements_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @VendID							INT					DECLARE	@AgreementStatusID					VARCHAR(50)
	DECLARE @FleetRentAgreementsSeqID		INT	
	DECLARE @AgreementDate					DATE				
	DECLARE @DescriptionEn					VARCHAR(255)		DECLARE @Code								VARCHAR(50)	
	DECLARE	@TransID						INT					DECLARE @OriginalVehicleID					INT
	DECLARE @DescriptionAr					VARCHAR(255)		DECLARE @ProjectID							INT
	DECLARE @OrgID							INT					DECLARE @ApprovedVendorID					INT

	DECLARE @Qty							INT					DECLARE @TotalAmount						DECIMAL(18,6)
	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)

	DECLARE @MainCurrencyAmount				DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)

	DECLARE @DiscountTypeID					INT
	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)		DECLARE	@NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @TaxAmount						DECIMAL(18,6)		DECLARE	@TotalTax							DECIMAL(18,6)
		
	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@Code			= Code			, @AgreementStatusID    = AgreementStatusID		, 
			@AgreementDate	= AgreementDate	, @ExchangeRate			= ExchangeRate			,
			@CurrencyID		= CurrencyID	
		FROM FleetRentAgreements
	WHERE ID = @ID
	
	IF @AgreementStatusID =  'Created'
	BEGIN
	--- Genrate code for rent Agreement -- 
		IF @Code = '****'
		BEGIN  
	
			SELECT @FleetRentAgreementsSeqID  =   FleetRentAgreementsSeqID
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetRentAgreementsSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Rent Agreement Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم اتفاقية   الايجار غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			
			EXECUTE SysSequences_GenerateSequence	@FleetRentAgreementsSeqID		,
													@CompanyID					, @AgreementDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			-- Update Fleet Rent Agreement  BY the new code 
			UPDATE FleetRentAgreements
				SET Code = @Code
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @AgreementDate)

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
		--### ### ### ### ### Currency ### ### ### ### ###
		UPDATE FleetRentAgreements
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE ID = @ID

		UPDATE FleetRentAgreementsVehicles
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE RentAgreementID = @ID

		DECLARE FleetRentAgreementsVehicles CURSOR FOR 
		SELECT	ID				
			FROM FleetRentAgreementsVehicles  
				WHERE RentAgreementID = @ID

		OPEN FleetRentAgreementsVehicles

		FETCH NEXT FROM FleetRentAgreementsVehicles INTO @TransID

		WHILE @@FETCH_STATUS = 0 
		BEGIN

			EXECUTE FleetRentAgreementsVehicles_Create	NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 

			FETCH NEXT FROM FleetRentAgreementsVehicles INTO @TransID		

		END

		CLOSE FleetRentAgreementsVehicles 
		DEALLOCATE FleetRentAgreementsVehicles

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetRentAgreements'	, @ID			, NULL			,
														NULL					, NULL			, NULL			,
														NULL					, NULL			, NULL			,
														@CompanyID				, @UserID		, @LanguageID

		SELECT	@NetTotalBeforeDiscount				= ISNULL(SUM(NetTotalBeforeDiscount					) , 0)	,
				@DiscountTotal						= ISNULL(SUM(DiscountTotal							) , 0)	,
				@NetTotalAfterDiscount				= ISNULL(SUM(NetTotalAfterDiscount					) , 0)	,
				@TaxAmount							= ISNULL(SUM(TaxAmount								) , 0)	,
				@NetTotalAfterTax					= ISNULL(SUM(NetTotalAfterTax						) , 0)	,
				@Qty								= ISNULL(SUM(Qty									) , 0)	,
				@TotalAmount						= ISNULL(SUM(TotalAmount							) , 0)	,
				@MainCurrencyAmount					= ISNULL(SUM(MainCurrencyAmount						) , 0)	,
				@MainCurrencyNetTotalAfterDiscount	= ISNULL(SUM(MainCurrencyNetTotalAfterDiscount		) , 0)
			FROM FleetRentAgreementsVehicles
		WHERE RentAgreementID = @ID

		SET @NetTotalBeforeDiscount					= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount, @MainCurrencyID, -1)
		SET @NetTotalAfterDiscount					= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @MainCurrencyID, -1)
		SET @DiscountTotal							= DBO.Currency_GetRoundedValue(@DiscountTotal, @MainCurrencyID, -1)
		SET @NetTotalAfterTax						= DBO.Currency_GetRoundedValue(@NetTotalAfterTax, @MainCurrencyID, -1)

		SET @MainCurrencyAmount						= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)
		SET @MainCurrencyNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

		UPDATE FleetRentAgreements
			SET NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				DiscountTotal						= @DiscountTotal						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				TaxAmount							= @TaxAmount							,
				NetTotalAfterTax					= @NetTotalAfterTax						,
				TotalQty							= @Qty									,
				TotalAmount							= @TotalAmount							,
				MainCurrencyAmount					= @MainCurrencyAmount					,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
				MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	
		WHERE ID = @ID
					
		-- 1 :  calculate total qty and total amount tax and discount from Vehicle tab 
	
	END
	
END


-- SQL_STORED_PROCEDURE FleetRentAgreements_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetRentAgreements_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @VendID						INT					DECLARE	@AgreementStatusID			VARCHAR(50)
	DECLARE	@DriverStatusID				VARCHAR(50)			DECLARE @ProjectID					INT
	DECLARE @AgreementDate				DATE				
	DECLARE @DescriptionEn				VARCHAR(255)		DECLARE @DescriptionAr				VARCHAR(255)

	DECLARE	@TransID					INT					DECLARE @VehicleBrandID				INT
	DECLARE @VehicleSizeID				INT					DECLARE @Qty						INT	
	DECLARE @VehicleModelID				VARCHAR(50)			DECLARE @VehicleCount				INT
	DECLARE @FuelTypeID					INT					DECLARE @VehicleColorID				INT

	DECLARE @OrgID						INT					DECLARE @ApprovedVendorID			INT
	DECLARE @VehiclesID					INT					
	
	DECLARE	@TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(255)
		
	SELECT	@AgreementStatusID      = AgreementStatusID		, 
			@AgreementDate		    = AgreementDate			,
			@ProjectID				= ProjectID				,
			@VendID					= VendID			
		FROM FleetRentAgreements
	WHERE ID = @ID
	
	IF @AgreementStatusID =  'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT  @TransCount = COUNT(ID) 
			FROM FleetRentAgreementsVehicles
		WHERE RentAgreementID = @ID
			
		IF ISNULL(@TransCount , 0 ) = 0 
		BEGIN
				
			SET @ErrorMessage = 'There are no Vehicles in this agreement'
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا توجد مركبات في هذه الاتفاقية ' 
						
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DECLARE FleetRentAgreementsVehicles CURSOR FOR 
		SELECT	ID				, Qty				, VehicleSizeID		, FuelTypeID ,
				VehicleBrandID	, VehicleModelID	, VehicleColorID	,
				DescriptionEn	, DescriptionAr
			FROM FleetRentAgreementsVehicles  
				WHERE RentAgreementID = @ID

		OPEN FleetRentAgreementsVehicles 

		FETCH NEXT FROM FleetRentAgreementsVehicles INTO	@TransID		, @Qty				, @VehicleSizeID	, @FuelTypeID		, 
															@VehicleBrandID	, @VehicleModelID	, @VehicleColorID	,
															@DescriptionEn	, @DescriptionAr

		WHILE @@FETCH_STATUS = 0 
		BEGIN
				
			SET @VehicleCount = 0

			WHILE @VehicleCount < ISNULL(@Qty,0)
			BEGIN 
					
				INSERT INTO FleetVehicles
					(	CompanyID			, Code					, VehicleStatusID				, VehicleTypeID		, 
						VehicleSizeID		, FAID					, DescriptionEn					, DescriptionAr		, 
						PlateNo				, FuelTypeID			, VehicleBrandID				, VehicleModelID	, 
						VehicleColorID		, TrackingDevice		, LicenseNo						, LicenseStartDate	, 
						LicenseEndDate		, InsuranceCompany		, InsurancePolicyNo				, InsuranceType		, 
						InsuranceStartDate	, InsuranceEndDate		, PeriodicInspectionEndDate		, WeightCard		, 
						WeightCardEndDate	, ChassisNo				, VendID						, OrgID				, 
						ProjectID			, CurrentDriverID		, LastDriverID					,
						RentAgreementID		, RentAgreementTransID	,
						CreatedUser			, CreatedDate			, Note
					)
				VALUES
					(	@CompanyID			, '****'			, 'In Active'					, 'Rented'			, 
						@VehicleSizeID		, NULL				, @DescriptionEn				, @DescriptionAr	,  
						NULL				, @FuelTypeID		, @VehicleBrandID				, @VehicleModelID	, 
						@VehicleColorID		, NULL				, NULL							, NULL				,
						NULL				, NULL				, NULL							, NULL				,
						NULL				, NULL				, NULL							, NULL				,
						NULL				, NULL				, @VendID						, NULL				,
						@ProjectID			, NULL				, NULL							,
						@ID					, @TransID			,
						@UserID				, GETDATE()			, ''
					)

				SET @VehiclesID = SCOPE_IDENTITY()

				EXECUTE FleetVehicles_Create NULL , @VehiclesID , @CompanyID , @UserID , @LanguageID

				SET @VehicleCount = @VehicleCount + 1

			END
			
			FETCH NEXT FROM FleetRentAgreementsVehicles INTO	@TransID		, @Qty				, @VehicleSizeID	, @FuelTypeID	, 
																@VehicleBrandID	, @VehicleModelID	, @VehicleColorID	,
																@DescriptionEn	, @DescriptionAr

		END

		CLOSE FleetRentAgreementsVehicles 
		DEALLOCATE FleetRentAgreementsVehicles

		UPDATE FleetRentAgreements 
			SET AgreementStatusID	= 'Approved'	,
				PostedDate			= GETDATE()		,
				PostedUser			= @UserID
		WHERE ID = @ID

	END 
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status must be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مطلوبة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE FleetRentAgreements_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetRentAgreements_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@AgreementStatusID			VARCHAR(50)
	DECLARE @AgreementDate				DATE				
	
	DECLARE	@TransCount					VARCHAR(255)		DECLARE	@ErrorMessage				VARCHAR(255)
		
	SELECT	@AgreementStatusID	= AgreementStatusID		, 
			@AgreementDate		= AgreementDate			
		FROM FleetRentAgreements
	WHERE ID = @ID
	
	IF @AgreementStatusID =  'Created'
	BEGIN
		
		SET @TransCount = 0

		SELECT  @TransCount = COUNT(ID) 
			FROM FleetRentAgreementsVehicles
		WHERE RentAgreementID = @ID
			
		IF ISNULL(@TransCount , 0 ) = 0 
		BEGIN
				
			SET @ErrorMessage = 'There are no Vehicles in this agreement'
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا توجد مركبات في هذه الاتفاقية ' 
						
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE FleetRentAgreements
			SET AgreementStatusID = 'Requested'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status must be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE FleetRentAgreements_Revoke

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentAgreements_Revoke]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@AgreementStatusID			VARCHAR(50)
	DECLARE @AgreementDate				DATE				
	
	DECLARE	@TransCount					VARCHAR(255)		DECLARE	@ErrorMessage				VARCHAR(255)
		
	SELECT	@AgreementStatusID	= AgreementStatusID		, 
			@AgreementDate		= AgreementDate			
		FROM FleetRentAgreements
	WHERE ID = @ID
	
	IF @AgreementStatusID =  'Approved'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM FleetVehicles 
		WHERE VehicleStatusID <> 'In Active' 
		  AND RentAgreementID = @ID
			
		IF ISNULL(@TransCount , 0 ) > 0 
		BEGIN
				
			SET @ErrorMessage = 'There are Vehicles not in Active'
			IF @LanguageID = 2
				SET @ErrorMessage = 'There are Vehicles not in Active'
						
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE FleetRentAgreements
			SET AgreementStatusID = 'Created'	,
				PostedDate			= NULL	,
				PostedUser			= NULL
		WHERE ID = @ID 

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status must be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE FleetRentAgreementsVehicles_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetRentAgreementsVehicles_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @RentAgreementID						INT					DECLARE @RentPeriod							INT					
	DECLARE @PeriodTypeID							VARCHAR(50)

	DECLARE	@Qty									INT					DECLARE	@Amount								DECIMAL(18,6)
	DECLARE @TaxAmount								DECIMAL(18,6)		DECLARE	@NetTotalAfterTax					DECIMAL(18,6)

	DECLARE	@ManualDiscount							BIT					DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE @DiscountTypeID							INT					DECLARE @ApprovedVendorID					INT	
	DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)		DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)
	DECLARE	@MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)	
	DECLARE @DiscountPerUnit						DECIMAL(18,6)
	DECLARE	@DiscountTotal							DECIMAL(18,6)		DECLARE @DiscountPercentage					DECIMAL(18,6)	
	
	DECLARE	@CurrencyID								VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)			
		
	DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@RentAgreementID	= RentAgreementID		, @PeriodTypeID		= PeriodTypeID					,
			@RentPeriod			= RentPeriod			, @Qty				= Qty							, 
			@Amount				= Amount				, @DiscountPerUnit	= ISNULL(DiscountPerUnit, 0)	,
			@DiscountPercentage	= DiscountPercentage	, @DiscountTotal	= DiscountTotal					,
			@TaxAmount			= TaxAmount				,
			@CurrencyID			= CurrencyID			, @MainCurrencyID	= MainCurrencyID				, 
			@ExchangeRate		= ExchangeRate
		FROM FleetRentAgreementsVehicles
	WHERE ID = @ID
	
	IF @Amount <= 0
	BEGIN
		
		SET @Amount				= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET @DiscountPerUnit	= 0

	END
	
	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET	@DiscountPerUnit	= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount * @Qty * @RentPeriod

	IF @DiscountTotal > 0
	BEGIN
		
		SET	@DiscountPercentage	= 0

	END
	ELSE IF @DiscountPercentage > 0
	BEGIN
		
		SET @DiscountPerUnit	= 0

	END
	
	IF @Amount > 0 AND @Qty > 0
	BEGIN
		
		IF @DiscountPerUnit > 0
		BEGIN
		
			IF @DiscountPerUnit > @Amount OR @DiscountPerUnit < 0
				SET @DiscountPerUnit = 0

			SET @DiscountPercentage = @DiscountPerUnit * 100 / @Amount
			SET @DiscountTotal		= @DiscountPerUnit * @Qty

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
			SET @DiscountPerUnit	= @DiscountTotal		/ @Qty
		
		END
	END

	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
	
	SET @DiscountPerUnit					= DBO.Currency_GetRoundedValue(@DiscountPerUnit			, @CurrencyID, -1)
	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)
	SET @Amount								= DBO.Currency_GetRoundedValue(@Amount					, @CurrencyID, -1)
	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)
	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)
	

	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
	END

	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
	
	SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

	UPDATE FleetRentAgreementsVehicles
		SET Amount								= @Amount								,
			TotalAmount							= @NetTotalBeforeDiscount				,
			DiscountTotal						= @DiscountTotal						,
			DiscountPerUnit						= @DiscountPerUnit						,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			TaxAmount							= 0										,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE FleetRentContractClosing_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContractClosing_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code							VARCHAR(50)			DECLARE	@ClosingStatusID					VARCHAR(50)
	DECLARE @FleetContractClosingSeqID		INT					
	DECLARE @ClosingDate					DATE				DECLARE @ClosingReson						VARCHAR(50)
	DECLARE @VehicleID						INT					DECLARE @DamagesCharges						DECIMAL(18,6)
	DECLARE @PenaltyAmount					DECIMAL(18,6)		DECLARE @LastDriverID						INT
	DECLARE @ContractID						INT					DECLARE @RentAgreementID					INT
	DECLARE @ContractStartDate				DATE				DECLARE @ContractEndDate					DATE
	DECLARE @ClosingContractDate			INT					DECLARE @ActionTypeID						VARCHAR(50)
	DECLARE @VendID							INT					DECLARE @VendInvoiceNo						VARCHAR(50)	

	DECLARE	@Amount							DECIMAL(18,6)

	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)		DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			
	DECLARE @DiscountPercentage				DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)		
	DECLARE @DiscountTypeID					INT
	DECLARE	@ManualDiscount					BIT					DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE @DiscountPerUnit				DECIMAL(18,6)			

	DECLARE @MainCurrencyAmount				DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	

	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		
	DECLARE @TaxAmount						DECIMAL(18,6)		DECLARE	@TotalTax							DECIMAL(18,6)

	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)

	DECLARE @PenaltyMonths					INT					DECLARE @ClosingPenaltyAmount				DECIMAL(18,6)
	DECLARE @ClosingPenalty					DECIMAL(18,6)
	DECLARE @CancellationYears				INT					DECLARE	@VehicleAmount						DECIMAL(18,6)
	DECLARE @TransID						INT
	DECLARE @CountID						INT					
	DECLARE @TransCount						INT					DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT	 @Code						= Code						, @ClosingStatusID	    = ClosingStatusID				, 
			 @ClosingDate			    = ClosingDate				, @VehicleID			= VehicleID						,
			 @ClosingReson				= ClosingReson				, @DamagesCharges		= ISNULL(DamagesCharges,0)		,
			 @PenaltyAmount				= ISNULL(PenaltyAmount,0)	, @ContractID			= ContractID					,
			 @ActionTypeID				= ActionTypeID				, @VendID				= VendID						,
			 @VendInvoiceNo				= VendInvoiceNo				, 
			 @CurrencyID				= CurrencyID				, @DiscountPerUnit		= ISNULL(DiscountPerUnit, 0)	,
			 @DiscountTotal				= DiscountTotal				, @TaxAmount			= ISNULL(TaxAmount,0)			,
			 @DiscountPercentage		= DiscountPercentage
		FROM FleetRentContractClosing
	WHERE ID = @ID
	
	SELECT	@RentAgreementID	= RentAgreementID	,
			@ContractStartDate	= StartDate			,
			@ContractEndDate	= EndDate
		FROM FleetRentContracts
	WHERE ID = @ContractID

	SELECT @LastDriverID = LastDriverID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	IF @ClosingStatusID =  'Created'
	BEGIN

		IF @Code = '****'
		BEGIN
	
			SELECT @FleetContractClosingSeqID  = FleetContractClosingSeqID 
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetContractClosingSeqID  IS NULL
			BEGIN

				SET @ErrorMessage = 'Fleet  Contract closing Sequence Is Not Defined In Fleet Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم اقفال العقود غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			
			EXECUTE SysSequences_GenerateSequence	@FleetContractClosingSeqID		,
													@CompanyID					, @ClosingDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE FleetRentContractClosing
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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ClosingDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
	END
	--### ### ### ### ### Currency ### ### ### ### ###

	UPDATE FleetRentContractClosing
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate		
	WHERE ID = @ID

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID) 
		FROM FleetRentContractClosing 
	WHERE VendID			= @VendID 
		AND VendInvoiceNo	= @VendInvoiceNo
		AND ActionTypeID	= @ActionTypeID
		AND ClosingStatusID	<> 'Rejected'
		AND ID				<> @ID
	
	IF ISNULL(@TransCount , 0) > 0
	BEGIN
		
		SET @ErrorMessage = 'Vendor invoice number exist before for this vendor, cannot enter it twoice.' 
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم فاتورة المورد موجود من قبل لنفس المورد ولايمكن إدخاله مرة ثانية'	
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

--- Insert  check list TO check vehicle status  --- 
---1: insert just 1 time 
---2 : calculate Penalty Amount  from agreemnet terms 
---3: calculate tax amount , Net Total After Tax
		
	SET @Amount	= 0

	SET @Amount = ISNULL(@PenaltyAmount,0) + ISNULL(@DamagesCharges,0)

	IF @Amount <= 0
	BEGIN	

		SET @Amount				= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET @DiscountPerUnit	= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount 
	SET @DiscountTotal			= 0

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
		
			IF @DiscountPerUnit > @NetTotalBeforeDiscount OR @DiscountPerUnit < 0
				SET @DiscountPerUnit = 0

			SET @DiscountPercentage = @DiscountPerUnit * 100 / @NetTotalBeforeDiscount
			SET @DiscountTotal		= @DiscountPerUnit

		END
	
		ELSE IF @DiscountPercentage > 0
		BEGIN
			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
				SET @DiscountPercentage = 0

			SET @DiscountPerUnit	= @NetTotalBeforeDiscount	* @DiscountPercentage / 100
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

	SET @MainCurrencyAmount						= @Amount * @ExchangeRate
	SET @MainCurrencyAmount						= DBO.Currency_GetRoundedValue(@MainCurrencyAmount					, @MainCurrencyID, -1)

	SET @NetTotalBeforeDiscount					= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID, -1)
	SET @DiscountTotal							= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID, -1)	

	SET @NetTotalAfterDiscount					= @NetTotalBeforeDiscount - ISNULL(@DiscountTotal, 0)
	SET @NetTotalAfterDiscount					= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount				, @CurrencyID, -1)
	
	SET @MainCurrencyNetTotalAfterDiscount		= @NetTotalAfterDiscount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID, -1)


	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN

		SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

	IF @ClosingReson = 'Accident' AND ISNULL(@DamagesCharges,0) <= 0
	BEGIN
			
		SET @ErrorMessage = 'Damages Charges Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Damages Charges Is Zero ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	IF @ClosingReson IS NULL
	BEGIN

		SET @ErrorMessage = 'Closing Reason Is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Closing Reason Is not defined ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
	IF @LastDriverID IS NULL
	BEGIN

		SET @ErrorMessage = 'Last Driver Is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Last DriverIs not defined ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @CountID = 0

	SELECT @CountID = COUNT(ID) 
		FROM FleetVehicleChickListTrans 
	WHERE ClosingID = @ID 

	IF ISNULL(@CountID,0) = 0 
	BEGIN

		INSERT INTO FleetVehicleChickListTrans
			(	CompanyID		, DescriptionEn	, DescriptionAr	, 
				Good			, Bad			, VehicleID		, 
				ContractID		, ReceiveID		, DeliveryID	, 
				ClosingID		, TransactionID	, Notes
			)
		SELECT	@CompanyID		, DescriptionEn	, DescriptionAr	, 
				0				, 0				, @VehicleID	, 
				NULL			, NULL			, NULL			, 
				@ID				, NULL			, ''
			FROM FleetVehicleChickList

	END 

	UPDATE FleetRentContractClosing
		SET	NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			LastDriverID						= @LastDriverID							,
			ContractStartDate					= @ContractStartDate					,
			ContractEndDate						= @ContractEndDate						,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
			TaxAmount							= 0										,
			ClosingStatusID						=  'Under Checking'		
	WHERE ID = @ID

	EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetRentContractClosing'	, @ID			, NULL			,
													NULL						, NULL			, NULL			,
													NULL						, NULL			, NULL			,
													@CompanyID					, @UserID		, @LanguageID

END


-- SQL_STORED_PROCEDURE FleetRentContractClosing_CreateVoucher

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContractClosing_CreateVoucher]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code									VARCHAR(50)				DECLARE	@ClosingStatusID						VARCHAR(50)
	DECLARE @FleetContractClosingSeqID				INT						
	DECLARE @VoucherDate							DATE					DECLARE @ClosingReson							VARCHAR(50)
	DECLARE @VehicleID								INT						DECLARE @RentContractStatusID					VARCHAR(50)		
	DECLARE @DamagesCharges							DECIMAL(18,6)
	DECLARE @PenaltyAmount							DECIMAL(18,6)			DECLARE @CurrentDriverID						INT
	DECLARE @ContractID								INT						DECLARE @RentAgreementID						INT
	DECLARE @ContractStartDate						DATE					DECLARE @ContractEndDate						DATE
	DECLARE @ClosingContractDate					INT						DECLARE @VehicleTypeID							VARCHAR(50)	
	DECLARE @ActionTypeID							VARCHAR(50)				DECLARE @ResponsibilityTypeID					VARCHAR(50)
	DECLARE @DeductionTypeID						INT

	DECLARE @EmpID									INT	
	DECLARE	@EmpCode								VARCHAR(50)				DECLARE	@EmpStatusID							VARCHAR(50)
	DECLARE @FullNameEn								VARCHAR(250)			DECLARE @FullNameAr								VARCHAR(250)	
	DECLARE	@OrgID									INT						DECLARE	@PositionID								INT
	DECLARE	@ProjectID								INT						DECLARE @EmpCompanyID							INT

	DECLARE	@VendID									INT	
	DECLARE	@VendPostingProfileID					INT						DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate						DATE					
	DECLARE	@VendNameEn								VARCHAR(250)			DECLARE	@VendNameAr								VARCHAR(250)	

	DECLARE @Amount									DECIMAL(18,6)				
	DECLARE @NetTotalBeforeDiscount					DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage						DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)	
	
	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE	@ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)

	DECLARE @ID_Journal								INT						DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID							INT						DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID								VARCHAR(50)

	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @VehicleStatusID						VARCHAR(50)				DECLARE @LastDriverID							INT						
	DECLARE @LastDriverCode							VARCHAR(50)				DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo								VARCHAR(50)				DECLARE @LogDate								DATE
	DECLARE	@OrgID_L								INT						DECLARE	@ProjectID_L							INT
	

	DECLARE @DescriptionEn							VARCHAR(250)			DECLARE @DescriptionAr							VARCHAR(250)

	DECLARE @ReferenceTableName						VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate							DATE
	DECLARE @Note									VARCHAR(250)

	DECLARE @EmpCurrencyID							VARCHAR(4)				DECLARE	@ExchangeRate_Trans						DECIMAL(18,6)
	DECLARE @EmployeeAmount_Trans					DECIMAL(18,6)			DECLARE @EmpTransID								INT

	DECLARE	@ErrorMessage							VARCHAR(250)
				
	SELECT	@Code								= Code											, @ClosingStatusID						= ClosingStatusID								, 
			@VoucherDate						= ClosingDate									, @VehicleID							= VehicleID										,
			@ClosingReson						= ClosingReson									, @DamagesCharges						= ISNULL(DamagesCharges,0)						,
			@PenaltyAmount						= ISNULL(PenaltyAmount,0)						, @ContractID							= ContractID									,
			@ActionTypeID						= ActionTypeID									, @ResponsibilityTypeID					= ResponsibilityTypeID							,
			@DeductionTypeID					= DeductionTypeID								,
			@DescriptionEn						= DescriptionEn									, @DescriptionAr						= DescriptionAr									,
			@LastDriverID						= LastDriverID									, @VendID								= VendID										,
			@NetTotalBeforeDiscount				= ISNULL(NetTotalBeforeDiscount,0)				, @NetTotalAfterDiscount				= ISNULL(NetTotalAfterDiscount,0)				,
			@NetTotalAfterTax					= ISNULL(NetTotalAfterTax,0)					, @TaxAmount							= ISNULL(TaxAmount,0)							,
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	, @CurrencyID							= CurrencyID									,
			@ExchangeRate						= ExchangeRate									, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
            @MainCurrencyID						= MainCurrencyID								,
			@VoucherID							= LedgerVoucherID							
		FROM FleetRentContractClosing
	WHERE ID = @ID

	SET @LogDate = GETDATE()

	SELECT	@VehicleID				= VehicleID				,
			@RentContractStatusID	= RentContractStatusID
		FROM FleetRentContracts
	WHERE ID = @ContractID

	SELECT	@VehicleTypeID		= VehicleTypeID		,
			@VehicleStatusID	= VehicleStatusID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SELECT @EmpID = EmpID
		FROM FleetDrivers
	WHERE ID = @LastDriverID

	SELECT	@VendNameEn				= DescriptionEn			,
			@VendNameAr				= DescriptionAr			,
			@VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID			= PaymentTermID
		FROM VendTable
	WHERE ID = @VendID

	SELECT	@EmpCode			= Code			, @EmpCompanyID		= EmpCompanyID	,
			@EmpStatusID		= EmpStatusID	, @EmpCurrencyID	= CurrencyID	,
			@FullNameEn			= FullNameEn	, @FullNameAr		= FullNameAr	,
			@OrgID				= OrgID			, @PositionID		= PositionID	,
			@ProjectID			= ProjectID
		FROM HrEmpTable
	WHERE ID = @EmpID
	
	SELECT @LedgerAccountID = ExpenseLedgerAccountID
		FROM FleetPostingProfile
	WHERE VehicleTypeID = @VehicleTypeID

	--(1) :  In the event the contract is closed prematurely
	-- A fine must be paid to the supplier according to the agreement terms


	--(2):In the event that the contract is closed due to an accident ,the employee is charged the value of the damag

	IF @ClosingStatusID =  'Requested'
	BEGIN
		
		IF @RentContractStatusID <> 'Approved'
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Contract Status  Should be Approved'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يجب أن تكون حالة العقد موافقه '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @VehicleStatusID	NOT IN('Active', 'Stopped','In Active')
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Vehicle Status Should be Active , In Active or Stopped '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يجب أن تكون حالة المركبة نشطة او غير نشطة او متوقفة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @ActionTypeID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Action Type IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type IS NULL'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		IF @ActionTypeID IN ('Deduct','Expense')
		BEGIN
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @CreatedUser			= @UserID
			SET @CreatedDate			= GETDATE()
			SET @ReferenceTableName		= 'FleetRentContractClosing'
			SET @ReferenceTableRecordID	= @ID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT @JournalNameID = FleetInvoiceJN					
					FROM FleetParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Journal Name ID IS NULL'

					IF @LanguageID = 2

						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID				= @Code
				SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
				SET	@Note					= ''
			
				SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

				IF ISNULL(@NetTotalAfterTax,0)	> 0
				BEGIN

					EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
															@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
															@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
															@ReferenceDocument	, @ReferenceDate			, 
															@ReferenceTableName	, @ReferenceTableRecordID	,
															@CreatedUser		, @CreatedDate				,
															@CompanyID			, @UserID					, @LanguageID	,
															@Note				, @ErrorMessage OUTPUT
				END

			END
			ELSE 
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @VoucherDate			,
						DescriptionEn	= @DescriptionEn		,
						DescriptionAr	= @DescriptionAr		,
						CreatedDate		= @CreatedDate			,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN

			IF @LedgerAccountID IS NULL
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Expense Ledger Account is not defined in Ledger Type'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المصاريف غير معرف في انواع الدفتر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ActionTypeID NOT IN ('Deduct','Expense','None')
			BEGIN
			
				SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

				IF @LanguageID = 2
					SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @ActionTypeID = 'Deduct'
			BEGIN
			
				IF @ResponsibilityTypeID = 'Company'
				BEGIN
				
					SET @ErrorMessage = 'Responsibility Type Should be Driver'

					IF @LanguageID = 2
						SET @ErrorMessage = 'Responsibility Type Should be Driver'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				ELSE IF @ResponsibilityTypeID = 'Driver'
				BEGIN
				
					IF @LastDriverID IS NULL
					BEGIN
				
						SET @ErrorMessage = 'Please Enter The Driver'

						IF @LanguageID = 2
							SET @ErrorMessage = 'الرجاء اختيار السائق'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					ELSE 
					BEGIN
				
						IF @EmpID IS NULL
						BEGIN
			
							SET @ErrorMessage = 'Employee is not defined'

							IF @LanguageID = 2
								SET @ErrorMessage = 'الموظف غير معرف'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF ISNULL(@EmpStatusID , '-') <> 'On Duty'
						BEGIN
			
							SET @ErrorMessage =  'Employee Status Must Be On Duty'

							IF @LanguageID = 2
								SET @ErrorMessage =  'حالة الموظف يجب أن يكون تحت الخدمه '

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

					IF @VendID IS NULL
					BEGIN
				
						SET @ErrorMessage = 'the Vendor is not defind'

						IF @LanguageID = 2
							SET @ErrorMessage = 'العميل غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @PaymentTermID IS NULL
					BEGIN
				
						SET @ErrorMessage = 'Payment Term IS NULL'

						IF @LanguageID = 2
							SET @ErrorMessage = 'شرط دفع غير موجود'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @VendPostingProfileID IS NULL
					BEGIN
				
						
						SET @ErrorMessage = 'Vendor Posting Profile IS NULL'

						IF @LanguageID = 2
							SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
		
					IF @DeductionTypeID IS NULL
					BEGIN

						SET @ErrorMessage = 'Deduction Type Is not defind' 

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع غير معرف ' 

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW		@ID_Journal							, @VoucherID							,
					--														@ID_Journal_Trans		OUTPUT		, 0										,
					--														'Employee'							, @EmpID								, 
					--														@NetTotalAfterDiscount				, 0										, 
					--														@MainCurrencyNetTotalAfterDiscount	, 0										, 
					--														@CurrencyID							, @ExchangeRate							,
					--														NULL								, NULL									,
					--														NULL								, 
					--														@DescriptionEn						, @DescriptionAr						, 
					--														NULL								, NULL									, 
					--														@EmpID								, NULL									, 
					--														NULL								,
					--														NULL								, @DeductionTypeID						, 
					--														NULL								,
					--														0									, 0										,
					--														NULL								, 
					--														NULL								, NULL									,
					--														NULL								, NULL									, 
					--														NULL								, NULL									,
					--														NULL								, NULL									,
					--														NULL								,
					--														@ReferenceTableName					, @ReferenceTableRecordID				,
					--														''									,
					--														@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
					--														@EmpCompanyID						, @UserID								,
					--														@LanguageID							, @ErrorMessage					OUTPUT

					SET @EmpTransID = NULL

					EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'							,
																		@EmpID						, @VoucherDate						,
																		@DescriptionEn				, @DescriptionAr					,
																		NULL						, @DeductionTypeID					, 
																		'Manual'					, @NetTotalAfterTax					, 
																		@VoucherDate				, 1									,
																		0							, 
																		@NetTotalAfterTax			, 0									,
																		@NetTotalAfterTax			,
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

					EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal							, @VoucherID	, 
																'Vendor'						, @VendID								,
																0								, @NetTotalAfterTax						,
																0								, @MainCurrencyNetTotalAfterTax			, 
																@CurrencyID						, @ExchangeRate							,
																@VendPostingProfileID			, @PaymentTermID						, NULL			,
																@DescriptionAr					, @DescriptionEn						, 
																NULL							, NULL									, NULL			,
																@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
																NULL							, @CompanyID							, 
																@UserID							, @LanguageID							, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
					EXECUTE AccountJournalTransDetails_CreateAutomatic	1						, @ID_Journal					,
																		0						, @NetTotalAfterTax				,
																		0						, @MainCurrencyNetTotalAfterTax	,
																		NULL					, @ExchangeRate					,
																		@ID_Journal_Trans		,
																		@ReferenceTableName		, @ReferenceTableRecordID		,
																		'Journal Trans'			, @ReferenceTableRecordID		,
																		NULL					,
																		0						, ''							,
																		0						, NULL							,
																		@VendInvoiceDueDate		,
																		0						, @CompanyID					,
																		@UserID					, @LanguageID
				
				
				END

			END

			ELSE IF @ActionTypeID = 'Expense'
			BEGIN
			
				IF @ResponsibilityTypeID = 'Driver'
				BEGIN
				
					
					SET @ErrorMessage = 'Responsibility Type Should be Company'

					IF @LanguageID = 2
						SET @ErrorMessage = 'Responsibility Type Should be Company'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @VendID IS NULL
				BEGIN
							
					SET @ErrorMessage = 'the Vendor is not defind'

					IF @LanguageID = 2
						SET @ErrorMessage = 'العميل غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @PaymentTermID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Payment Term IS NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'شرط دفع غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @VendPostingProfileID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Vendor Posting Profile IS NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal							, @VoucherID	, 
															'Vendor'						, @VendID								,
															0								, @NetTotalAfterTax						,
															0								, 0										, 
															@CurrencyID						, @ExchangeRate							,
															@VendPostingProfileID			, @PaymentTermID						, NULL			,
															@DescriptionAr					, @DescriptionEn						, 
															NULL							, NULL									, NULL			,
															@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
															NULL							, @CompanyID							, 
															@UserID							, @LanguageID							, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
				EXECUTE AccountJournalTransDetails_CreateAutomatic	1						, @ID_Journal					,				
																	0						, @NetTotalAfterTax				,
																	0						, @MainCurrencyNetTotalAfterTax	,
																	NULL					, @ExchangeRate					,
																	@ID_Journal_Trans		, 								
																	@ReferenceTableName		, @ReferenceTableRecordID		,
																	'Journal Trans'			, @ReferenceTableRecordID		,
																	NULL					,
																	0						, ''							,
																	0						, NULL							,
																	@VendInvoiceDueDate		,
																	0						, @CompanyID					,
																	@UserID					, @LanguageID

				EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal					, @VoucherID		, 
															'Ledger'				, @LedgerAccountID				, 
															@NetTotalAfterDiscount	, 0								,
															0						, 0								, 
															@CurrencyID				, @ExchangeRate					,
															NULL					, NULL							, NULL				,
															@DescriptionAr			, @DescriptionEn				, 
															NULL					, NULL							, NULL				, 
															@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
															NULL					, @CompanyID					, 
															@UserID					, @LanguageID					, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
				
			END

		END

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetRentContractClosing'	, @ID		,  @ID_Journal	, 
														@VoucherID					, 'Created'	,
														NULL						, NULL		, NULL			,
														NULL						, NULL		, NULL			,
														@CompanyID					, @UserID	, @LanguageID 

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		END

		
		UPDATE FleetRentContractClosing
			SET LedgerVoucherID			= @VoucherID	
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Under Checking'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون تحت الفحص ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentContractClosing_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContractClosing_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code									VARCHAR(50)				DECLARE	@ClosingStatusID						VARCHAR(50)
	DECLARE @FleetContractClosingSeqID				INT						
	DECLARE @VoucherDate							DATE					DECLARE @ClosingReson							VARCHAR(50)
	DECLARE @VehicleID								INT						DECLARE @RentContractStatusID					VARCHAR(50)		
	DECLARE @DamagesCharges							DECIMAL(18,6)
	DECLARE @PenaltyAmount							DECIMAL(18,6)			DECLARE @CurrentDriverID						INT
	DECLARE @ContractID								INT						DECLARE @RentAgreementID						INT
	DECLARE @ContractStartDate						DATE					DECLARE @ContractEndDate						DATE
	DECLARE @ClosingContractDate					INT						DECLARE @VehicleTypeID							VARCHAR(50)	
	DECLARE @ActionTypeID							VARCHAR(50)				DECLARE @ResponsibilityTypeID					VARCHAR(50)
	DECLARE @DeductionTypeID						INT

	DECLARE @EmpID									INT	
	DECLARE	@EmpCode								VARCHAR(50)				DECLARE	@EmpStatusID							VARCHAR(50)
	DECLARE @FullNameEn								VARCHAR(250)			DECLARE @FullNameAr								VARCHAR(250)	
	DECLARE	@OrgID									INT						DECLARE	@PositionID								INT
	DECLARE	@ProjectID								INT						DECLARE @EmpCompanyID							INT

	DECLARE	@VendID									INT	
	DECLARE	@VendPostingProfileID					INT						DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate						DATE					
	DECLARE	@VendNameEn								VARCHAR(250)			DECLARE	@VendNameAr								VARCHAR(250)	

	DECLARE @Amount									DECIMAL(18,6)				
	DECLARE @NetTotalBeforeDiscount					DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage						DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)	
	
	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE	@ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)

	DECLARE @ID_Journal								INT						DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID							INT						DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID								VARCHAR(50)

	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @VehicleStatusID						VARCHAR(50)				DECLARE @LastDriverID							INT						
	DECLARE @LastDriverCode							VARCHAR(50)				DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo								VARCHAR(50)				DECLARE @LogDate								DATE
	DECLARE	@OrgID_L								INT						DECLARE	@ProjectID_L							INT
	

	DECLARE @DescriptionEn							VARCHAR(250)			DECLARE @DescriptionAr							VARCHAR(250)

	DECLARE @ReferenceTableName						VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate							DATE
	DECLARE @Note									VARCHAR(250)

	DECLARE @EmpCurrencyID							VARCHAR(4)				DECLARE	@ExchangeRate_Trans						DECIMAL(18,6)
	DECLARE @EmployeeAmount_Trans					DECIMAL(18,6)			DECLARE @EmpTransID								INT

	DECLARE	@ErrorMessage							VARCHAR(250)
				
	SELECT	@Code								= Code											, @ClosingStatusID						= ClosingStatusID								, 
			@VoucherDate						= ClosingDate									, @VehicleID							= VehicleID										,
			@ClosingReson						= ClosingReson									, @DamagesCharges						= ISNULL(DamagesCharges,0)						,
			@PenaltyAmount						= ISNULL(PenaltyAmount,0)						, @ContractID							= ContractID									,
			@ActionTypeID						= ActionTypeID									, @ResponsibilityTypeID					= ResponsibilityTypeID							,
			@DeductionTypeID					= DeductionTypeID								,
			@DescriptionEn						= DescriptionEn									, @DescriptionAr						= DescriptionAr									,
			@CurrentDriverID					= LastDriverID									, @VendID								= VendID										,
			@NetTotalBeforeDiscount				= ISNULL(NetTotalBeforeDiscount,0)				, @NetTotalAfterDiscount				= ISNULL(NetTotalAfterDiscount,0)				,
			@NetTotalAfterTax					= ISNULL(NetTotalAfterTax,0)					, @TaxAmount							= ISNULL(TaxAmount,0)							,
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	, @CurrencyID							= CurrencyID									,
			@ExchangeRate						= ExchangeRate									, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
            @MainCurrencyID						= MainCurrencyID								,
			@VoucherID							= LedgerVoucherID																			
		FROM FleetRentContractClosing
	WHERE ID = @ID

	SET @LogDate = GETDATE()

	SELECT	@VehicleID				= VehicleID				,
			@RentContractStatusID	= RentContractStatusID
		FROM FleetRentContracts
	WHERE ID = @ContractID

	SELECT	@VehicleTypeID		= VehicleTypeID		,
			@VehicleStatusID	= VehicleStatusID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SELECT @EmpID = EmpID
		FROM FleetDrivers
	WHERE ID = @CurrentDriverID

	SELECT	@VendNameEn				= DescriptionEn			,
			@VendNameAr				= DescriptionAr			,
			@VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID			= PaymentTermID
		FROM VendTable
	WHERE ID = @VendID

	SELECT	@EmpCode			= Code			, @EmpCompanyID		= EmpCompanyID	,
			@EmpStatusID		= EmpStatusID	, @EmpCurrencyID	= CurrencyID	,
			@FullNameEn			= FullNameEn	, @FullNameAr		= FullNameAr	,
			@OrgID				= OrgID			, @PositionID		= PositionID	,
			@ProjectID			= ProjectID
		FROM HrEmpTable
	WHERE ID = @EmpID
	
	SELECT @LedgerAccountID = ExpenseLedgerAccountID
		FROM FleetPostingProfile
	WHERE VehicleTypeID = @VehicleTypeID

	--(1) :  In the event the contract is closed prematurely
	-- A fine must be paid to the supplier according to the agreement terms


	--(2):In the event that the contract is closed due to an accident ,the employee is charged the value of the damag

	IF @ClosingStatusID =  'Requested'
	BEGIN
		
		IF @RentContractStatusID <> 'Approved'
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Contract Status  Should be Approved'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يجب أن تكون حالة العقد موافقه '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @VehicleStatusID	NOT IN('Active', 'Stopped','In Active')
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Vehicle Status Should be Active , In Active or Stopped '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يجب أن تكون حالة المركبة نشطة او غير نشطة او متوقفة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @ActionTypeID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Action Type IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type IS NULL'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN

		IF @ActionTypeID IN ('Deduct','Expense')
		BEGIN
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @CreatedUser			= @UserID
			SET @CreatedDate			= GETDATE()
			SET @ReferenceTableName		= 'FleetRentContractClosing'
			SET @ReferenceTableRecordID	= @ID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT @JournalNameID = FleetInvoiceJN					
					FROM FleetParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Journal Name ID IS NULL'

					IF @LanguageID = 2

						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID				= @Code
				SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
				SET	@Note					= ''
			
				SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

				IF ISNULL(@NetTotalAfterTax,0)	> 0
				BEGIN

					EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
															@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
															@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
															@ReferenceDocument	, @ReferenceDate			, 
															@ReferenceTableName	, @ReferenceTableRecordID	,
															@CreatedUser		, @CreatedDate				,
															@CompanyID			, @UserID					, @LanguageID	,
															@Note				, @ErrorMessage OUTPUT
				END

			END
			ELSE 
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @VoucherDate			,
						DescriptionEn	= @DescriptionEn		,
						DescriptionAr	= @DescriptionAr		,
						CreatedDate		= @CreatedDate			,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN

			IF @LedgerAccountID IS NULL
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Expense Ledger Account is not defined in Ledger Type'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المصاريف غير معرف في انواع الدفتر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ActionTypeID NOT IN ('Deduct','Expense','None')
			BEGIN
			
				SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

				IF @LanguageID = 2
					SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @ActionTypeID = 'Deduct'
			BEGIN
			
				IF @ResponsibilityTypeID = 'Company'
				BEGIN
				
					SET @ErrorMessage = 'Responsibility Type Should be Driver'

					IF @LanguageID = 2
						SET @ErrorMessage = 'Responsibility Type Should be Driver'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				ELSE IF @ResponsibilityTypeID = 'Driver'
				BEGIN
				
					IF @CurrentDriverID IS NULL
					BEGIN
				
						SET @ErrorMessage = 'Please Enter The Driver'

						IF @LanguageID = 2
							SET @ErrorMessage = 'الرجاء اختيار السائق'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					ELSE 
					BEGIN
				
						IF @EmpID IS NULL
						BEGIN
			
							SET @ErrorMessage = 'Employee is not defined'

							IF @LanguageID = 2
								SET @ErrorMessage = 'الموظف غير معرف'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF ISNULL(@EmpStatusID , '-') <> 'On Duty'
						BEGIN
			
							SET @ErrorMessage =  'Employee Status Must Be On Duty'

							IF @LanguageID = 2
								SET @ErrorMessage =  'حالة الموظف يجب أن يكون تحت الخدمه '

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

					IF @VendID IS NULL
					BEGIN
				
						SET @ErrorMessage = 'the Vendor is not defind'

						IF @LanguageID = 2
							SET @ErrorMessage = 'العميل غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @PaymentTermID IS NULL
					BEGIN
				
						SET @ErrorMessage = 'Payment Term IS NULL'

						IF @LanguageID = 2
							SET @ErrorMessage = 'شرط دفع غير موجود'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @VendPostingProfileID IS NULL
					BEGIN
				
						
						SET @ErrorMessage = 'Vendor Posting Profile IS NULL'

						IF @LanguageID = 2
							SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
		
					IF @DeductionTypeID IS NULL
					BEGIN

						SET @ErrorMessage = 'Deduction Type Is not defind' 

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع غير معرف ' 

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal					, @VoucherID							,
					--											@ID_Journal_Trans		OUTPUT		, 0										,
					--											'Employee'							, @EmpID								, 
					--											@NetTotalAfterDiscount				, 0										, 
					--											@MainCurrencyNetTotalAfterDiscount	, 0										, 
					--											@CurrencyID							, @ExchangeRate							,
					--											NULL								, NULL									,
					--											NULL								, 
					--											@DescriptionEn						, @DescriptionAr						, 
					--											NULL								, NULL									, 
					--											@EmpID								, NULL									, 
					--											NULL								,
					--											NULL								, @DeductionTypeID						, 
					--											NULL								,
					--											0									, 0										,
					--											NULL								, 
					--											NULL								, NULL									,
					--											NULL								, NULL									, 
					--											NULL								, NULL									,
					--											NULL								, NULL									,
					--											NULL								,
					--											@ReferenceTableName					, @ReferenceTableRecordID				,
					--											''									,
					--											@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
					--											@EmpCompanyID						, @UserID								,
					--											@LanguageID							, @ErrorMessage					OUTPUT

					SET @EmpTransID = NULL

					EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'							,
																@EmpID						, @VoucherDate						,
																@DescriptionEn				, @DescriptionAr					,
																NULL						, @DeductionTypeID					, 
																'Manual'					, @NetTotalAfterTax					, 
																@VoucherDate				, 1									,
																0							, 
																@NetTotalAfterTax			, 0									,
																@NetTotalAfterTax			,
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

					EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal							, @VoucherID	, 
																'Vendor'						, @VendID								,
																0								, @NetTotalAfterTax						,
																0								, @MainCurrencyNetTotalAfterTax			, 
																@CurrencyID						, @ExchangeRate							,
																@VendPostingProfileID			, @PaymentTermID						, NULL			,
																@DescriptionAr					, @DescriptionEn						, 
																NULL							, NULL									, NULL			,
																@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
																NULL							, @CompanyID							, 
																@UserID							, @LanguageID							, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
					EXECUTE AccountJournalTransDetails_CreateAutomatic	1						, @ID_Journal					,
																		0						, @NetTotalAfterTax				,
																		0						, @MainCurrencyNetTotalAfterTax	,
																		NULL					, @ExchangeRate					,
																		@ID_Journal_Trans		,
																		@ReferenceTableName		, @ReferenceTableRecordID		,
																		'Journal Trans'			, @ReferenceTableRecordID		,
																		NULL					,
																		0						, ''							,
																		0						, NULL							,
																		@VendInvoiceDueDate		,
																		0						, @CompanyID					,
																		@UserID					, @LanguageID
				
					UPDATE FleetVehicles
						SET VehicleStatusID = 'Closing'
					WHERE ID = @VehicleID

					SELECT	@VehicleStatusID	= VehicleStatusID	, 
							@CurrentDriverID	= CurrentDriverID	, 
							@LastDriverID		= LastDriverID		,
							@RentAgreementID	= RentAgreementID	,
							@PlateNo			= PlateNo			,
							@ProjectID_L		= ProjectID			,
							@OrgID_L			= OrgID
						FROM FleetVehicles
					WHERE ID = @VehicleID

					SELECT @LastDriverCode = Code
						FROM FleetDrivers
					WHERE ID = @LastDriverID

					SELECT @CurrentDriverCode = Code
						FROM FleetDrivers
					WHERE ID = @CurrentDriverID

					SET @DescriptionEn = @DescriptionEn + '- Action Type :' + @ActionTypeID
					SET @DescriptionAr = @DescriptionAr + '- Action Type :' + @ActionTypeID

					EXECUTE FleetVehiclelogs_CreateAutomatic	@VehicleID			, @VehicleStatusID			, 
																@CurrentDriverID	, @LastDriverID				,
																@DescriptionEn		, @DescriptionAr			, 
																@LogDate			, @NetTotalAfterTax			,
																@PenaltyAmount		, @DamagesCharges			,
																@RentAgreementID	, @ProjectID_L				,
																@OrgID_L			, @PlateNo					,
																@CurrentDriverCode	, @LastDriverCode			,
																NULL				, NULL						,
																NULL				, NULL						,
																@CompanyID			, @UserID					,
																@LanguageID			, @ErrorMessage		OUTPUT

				END

			END

			ELSE IF @ActionTypeID = 'Expense'
			BEGIN
			
				IF @ResponsibilityTypeID = 'Driver'
				BEGIN
				
					
					SET @ErrorMessage = 'Responsibility Type Should be Company'

					IF @LanguageID = 2
						SET @ErrorMessage = 'Responsibility Type Should be Company'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @VendID IS NULL
				BEGIN
							
					SET @ErrorMessage = 'the Vendor is not defind'

					IF @LanguageID = 2
						SET @ErrorMessage = 'العميل غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @PaymentTermID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Payment Term IS NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'شرط دفع غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @VendPostingProfileID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Vendor Posting Profile IS NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal							, @VoucherID	, 
															'Vendor'						, @VendID								,
															0								, @NetTotalAfterTax						,
															0								, 0										, 
															@CurrencyID						, @ExchangeRate							,
															@VendPostingProfileID			, @PaymentTermID						, NULL			,
															@DescriptionAr					, @DescriptionEn						, 
															NULL							, NULL									, NULL			,
															@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
															NULL							, @CompanyID							, 
															@UserID							, @LanguageID							, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
				EXECUTE AccountJournalTransDetails_CreateAutomatic	1						, @ID_Journal					,				
																	0						, @NetTotalAfterTax				,
																	0						, @MainCurrencyNetTotalAfterTax	,
																	NULL					, @ExchangeRate					,
																	@ID_Journal_Trans		, 								
																	@ReferenceTableName		, @ReferenceTableRecordID		,
																	'Journal Trans'			, @ReferenceTableRecordID		,
																	NULL					,
																	0						, ''							,
																	0						, NULL							,
																	@VendInvoiceDueDate		,
																	0						, @CompanyID					,
																	@UserID					, @LanguageID

				EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal					, @VoucherID		, 
															'Ledger'				, @LedgerAccountID				, 
															@NetTotalAfterDiscount	, 0								,
															0						, 0								, 
															@CurrencyID				, @ExchangeRate					,
															NULL					, NULL							, NULL				,
															@DescriptionAr			, @DescriptionEn				, 
															NULL					, NULL							, NULL				, 
															@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
															NULL					, @CompanyID					, 
															@UserID					, @LanguageID					, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
				UPDATE FleetVehicles
					SET VehicleStatusID = 'Closing'
				WHERE ID = @VehicleID

				SELECT	@VehicleStatusID	= VehicleStatusID	,
						@CurrentDriverID	= CurrentDriverID	,
						@LastDriverID		= LastDriverID		,
						@RentAgreementID	= RentAgreementID	,
						@PlateNo			= PlateNo			,
						@ProjectID_L		= ProjectID			,
						@OrgID_L			= OrgID
					FROM FleetVehicles
				WHERE ID = @VehicleID

				SELECT @LastDriverCode = Code
					FROM FleetDrivers
				WHERE ID = @LastDriverID

				SELECT @CurrentDriverCode = Code
					FROM FleetDrivers
				WHERE ID = @CurrentDriverID

				SET @DescriptionEn = @DescriptionEn + '- Action Type :' + @ActionTypeID
				SET @DescriptionAr = @DescriptionAr + '- Action Type :' + @ActionTypeID

				EXECUTE FleetVehiclelogs_CreateAutomatic	@VehicleID			, @VehicleStatusID			, 
															@CurrentDriverID	, @LastDriverID				,
															@DescriptionEn		, @DescriptionAr			, 
															@LogDate			, @NetTotalAfterTax			,
															@PenaltyAmount		, @DamagesCharges			,
															@RentAgreementID	, @ProjectID_L				,
															@OrgID_L			, @PlateNo					,
															@CurrentDriverCode	, @LastDriverCode			,
															NULL				, NULL						,
															NULL				, NULL						,
															@CompanyID			, @UserID					,
															@LanguageID			, @ErrorMessage		OUTPUT

			END
			
		END

		IF @ActionTypeID = 'None'
		BEGIN
				
			UPDATE FleetVehicles
				SET VehicleStatusID = 'Closing'
			WHERE ID = @VehicleID

			SELECT	@VehicleStatusID	= VehicleStatusID	,
					@CurrentDriverID	= CurrentDriverID	,
					@LastDriverID		= LastDriverID		,
					@RentAgreementID	= RentAgreementID	,
					@PlateNo			= PlateNo			,
					@ProjectID_L		= ProjectID			,
					@OrgID_L			= OrgID
				FROM FleetVehicles
			WHERE ID = @VehicleID

			SELECT @LastDriverCode = Code
				FROM FleetDrivers
			WHERE ID = @LastDriverID

			SELECT @CurrentDriverCode = Code
				FROM FleetDrivers
			WHERE ID = @CurrentDriverID

			SET @DescriptionEn = @DescriptionEn + '- Action Type :' + @ActionTypeID
			SET @DescriptionAr = @DescriptionAr + '- Action Type :' + @ActionTypeID

			EXECUTE FleetVehiclelogs_CreateAutomatic	@VehicleID			, @VehicleStatusID			, 
														@CurrentDriverID	, @LastDriverID				,
														@DescriptionEn		, @DescriptionAr			, 
														@LogDate			, @NetTotalAfterTax			,
														@PenaltyAmount		, @DamagesCharges			,
														@RentAgreementID	, @ProjectID_L				,
														@OrgID_L			, @PlateNo					,
														@CurrentDriverCode	, @LastDriverCode			,
														NULL				, NULL						,
														NULL				, NULL						,
														@CompanyID			, @UserID					,
														@LanguageID			, @ErrorMessage		OUTPUT

		END

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetRentContractClosing'	, @ID		,  @ID_Journal	, 
														@VoucherID					, 'Posted'	,
														NULL						, NULL		, NULL			,
														NULL						, NULL		, NULL			,
														@CompanyID					, @UserID	, @LanguageID 

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID
		END

		UPDATE FleetRentContracts
			SET RentContractStatusID =  'Closed'
		WHERE ID = @ContractID

		UPDATE FleetRentContractClosing
			SET ClosingStatusID			= 'Approved'	,
				ContractEndDate			= GETDATE()		,
				LedgerVoucherID			= @VoucherID	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()		,
				EmpTransID				= @EmpTransID
		WHERE ID = @ID

		SELECT @ClosingStatusID = ClosingStatusID
			FROM FleetRentContractClosing
		WHERE ID = @ID

		EXECUTE FleetRentcontractlogs_CreateAutomatic	
						@ContractID				, @ClosingStatusID			,
						@DescriptionEn			, @DescriptionAr			, 
						@LogDate				, 
						NULL					, NULL						,
						@CompanyID				, @UserID					,
						@LanguageID				, @ErrorMessage	OUTPUT	


	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Under Checking'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون تحت الفحص ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentContractClosing_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContractClosing_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
			
	DECLARE	@ClosingStatusID			VARCHAR(50)			DECLARE @ClosingDate			DATE				
	DECLARE @DriverID					INT	

	DECLARE @EmpID						INT

	DECLARE	@DimensionID				INT
	DECLARE	@ReferenceTableName_Dim		VARCHAR(250)		DECLARE @ReferenceTableRecordID_Dim		INT
	DECLARE	@ReferenceTableName			VARCHAR(250)		DECLARE @ReferenceTableRecordID			INT

	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	 @ClosingStatusID	= ClosingStatusID	, 
			 @ClosingDate		= ClosingDate		,
			 @DriverID			= LastDriverID										 
		FROM FleetRentContractClosing
	WHERE ID = @ID
	
	SELECT @EmpID = EmpID
		FROM FleetDrivers
	WHERE ID = @DriverID

	SET @ReferenceTableName			= 'FleetRentContractClosing'
	SET @ReferenceTableRecordID		= @ID

	IF @ClosingStatusID = 'Under Checking'
	BEGIN
		
		IF @EmpID IS NOT NULL
		BEGIN
			
			SET @ReferenceTableName_Dim		= 'HrEmpTable'
			SET @ReferenceTableRecordID_Dim	=  @EmpID

			DELETE Dimensions
				WHERE LinkedTable		= @ReferenceTableName
				  AND LinkedRecordID	= @ID 

			DELETE Dimensions
				WHERE ReferenceTableName		= @ReferenceTableName
				  AND ReferenceTableRecordID	= @ID 

			EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim	, @ReferenceTableRecordID_Dim	,
														NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
														1			, 1							,
														@CompanyID	, @UserID					, @LanguageID

		END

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
														0							, 0								,
														0							,
														0							, NULL							,
														0							, 0								,
														0							, 0								,
														NULL						, NULL							,
														NULL						,
														NULL						, 
														@ReferenceTableName			, @ReferenceTableRecordID		,
														1							, 1								,
														'FleetRentContractClosing'	, @ID							,
														@ReferenceTableName			, @ReferenceTableRecordID		,
														@UserID						, NULL							,
														0							,
														@CompanyID					, @UserID						,
														@LanguageID					, @ErrorMessage	OUTPUT


		UPDATE FleetRentContractClosing
			SET ClosingStatusID = 'Requested'
		WHERE ID = @ID 

		EXECUTE FleetRentContractClosing_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Under Checking'
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status must be Under Checking'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentContractClosing_Reject

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContractClosing_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ClosingStatusID		VARCHAR(50)			DECLARE @ClosingDate		DATE	
	
	DECLARE @ID_Journal				INT					DECLARE @VoucherID			VARCHAR(50)			
	
	DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	 @ClosingStatusID	= ClosingStatusID		, 
			 @ClosingDate		= ClosingDate			,
			 @VoucherID			= LedgerVoucherID
		FROM FleetRentContractClosing
	WHERE ID = @ID
	
	IF @ClosingStatusID IN('Under Checking', 'Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT			, @VoucherID			,
													'FleetRentContractClosing'	, @ID					,
													@CompanyID					, @UserID				,
													@LanguageID					, @ErrorMessage	OUTPUT
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FleetRentContractClosing'
			  AND MainReferenceTableRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		UPDATE FleetRentContractClosing
			SET ClosingStatusID = 'Rejected'	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()	
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Under Checking'
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status must be Under Checking'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentContractClosing_ReturnBeginStep

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContractClosing_ReturnBeginStep]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ClosingStatusID		VARCHAR(50)			DECLARE @ClosingDate		DATE	
	
	DECLARE @ID_Journal				INT					DECLARE @VoucherID			VARCHAR(50)			
	
	DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	 @ClosingStatusID	= ClosingStatusID		, 
			 @ClosingDate		= ClosingDate			,
			 @VoucherID			= LedgerVoucherID
		FROM FleetRentContractClosing
	WHERE ID = @ID
	
	IF @ClosingStatusID IN('Under Checking', 'Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal					, @VoucherID			,
													'FleetRentContractClosing'	, @ID					,
													@CompanyID					, @UserID				,
													@LanguageID					, @ErrorMessage	OUTPUT
		
		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		UPDATE FleetRentContractClosing
			SET ClosingStatusID = 'Created'	
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Under Checking'
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status must be Under Checking'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentContractClosingRpt_Create

CREATE PROCEDURE[dbo].[FleetRentContractClosingRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ExpectedClosingDate			DATE

	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(250)		DECLARE @CompaniesDescriptionAr			VARCHAR(250)

	DECLARE	@Vendors						VARCHAR(MAX)		
	DECLARE @VendorsDescriptionEn			VARCHAR(MAX)		DECLARE @VendorsDescriptionAr			VARCHAR(MAX)

	DECLARE	@Contracts						VARCHAR(MAX)		
	DECLARE @ContractsDescriptionEn			VARCHAR(MAX)		DECLARE @ContractsDescriptionAr			VARCHAR(MAX)


	SELECT	@ExpectedClosingDate			= ExpectedClosingDate		,
			@Companies						= Companies					, 
			@Contracts						= Contracts					, 
			@Vendors						= Vendors	
		FROM FleetRentContractClosingRpt
	WHERE ID = @ID

	--### @Companies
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

	--### @Contracts
	SELECT @ID AS ID , ID AS RentContractID , DescriptionEn , DescriptionAr INTO #RentContracts
		FROM FleetRentContracts
	WHERE ISNULL(@Contracts , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Contracts , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Contracts , '') = ''
	BEGIN
		SET	@Contracts				= NULL
		SET @ContractsDescriptionEn	= 'All'
		SET @ContractsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ContractsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #RentContracts
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ContractsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #RentContracts
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	UPDATE FleetRentContractClosingRpt
		SET CompanyID					= @CompanyID						,
			Companies					= @Companies						,
			CompaniesDescriptionEn		= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr		= @CompaniesDescriptionAr			,
			Vendors						= @Vendors							,
			VendDescriptionEn			= @VendorsDescriptionEn				,
			VendDescriptionAr			= @VendorsDescriptionAr				,
			Contracts					= @Contracts						,
			ExpectedClosingDate			= @ExpectedClosingDate		
	WHERE ID = @ID

	DELETE FROM FleetRentContractClosingTemp
		WHERE RptID = @ID

	INSERT INTO FleetRentContractClosingTemp
        (	CompanyID				, RptID								, VendID						, RentAgreementID	, 
			ContractID				, VehicleID							, ContractStartDate				, ContractEndDate	, 
			ExpectedClosingDate		, RemainingContractMonths			, RentAmount					, PenaltyAmount		, 
			CurrencyID				, CancellationYears					, PenaltyMonths
		)
	SELECT	@CompanyID				, @ID								, C.VendID						, RA.ID				,
			C.ID					, C.VehicleID						, C.StartDate					, C.EndDate			,
			@ExpectedClosingDate	, 0									, ISNULL(C.NetTotalAfterTax,0)	, 0					,
			C.CurrencyID			, ISNULL(RAT.CancellationYears,0)	, ISNULL(RAT.PenaltyMonths,0)
		FROM FleetRentContracts					C	
			INNER JOIN FleetRentAgreements		RA	ON C.RentAgreementID	= RA.ID
			LEFT JOIN FleetRentAgreementsTerms	RAT	ON RA.ID				= RAT.RentAgreementID
	WHERE (@Companies														IS NULL
			OR C.CompanyID													IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE ID = @ID))
	  AND (@Vendors															IS NULL
			OR C.VendID														IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	  AND (@Contracts														IS NULL
			OR C.ID															IN (SELECT #RentContracts.RentContractID	FROM #RentContracts		WHERE ID = @ID))
	  AND C.RentContractStatusID											= 'Approved'
	  AND ISNULL(DATEDIFF(YEAR , C.StartDate , @ExpectedClosingDate ),0)	= ISNULL(RAT.CancellationYears,0)

	UPDATE FleetRentContractClosingTemp
		SET RemainingContractMonths = ISNULL(DATEDIFF(MONTH , ContractStartDate , ExpectedClosingDate ),0)		,
			CancellationYears		= ISNULL(DATEDIFF(YEAR	 , ContractStartDate, ExpectedClosingDate	),0)
	WHERE RPTID = @ID

	UPDATE FleetRentContractClosingTemp 
		SET PenaltyAmount = ISNULL(PenaltyMonths,0) * ISNULL(RentAmount,0)
	WHERE RptID								= @ID
	  AND ISNULL(RemainingContractMonths,0)	> 0

END


-- SQL_STORED_PROCEDURE FleetRentContractlogs_CreateAutomatic

CREATE PROCEDURE[dbo].[FleetRentContractlogs_CreateAutomatic] 						
	@RentContractID		INT				, @LogStatusID			VARCHAR(250)			,
	@DescriptionEn		VARCHAR(250)	, @DescriptionAr		VARCHAR(250)			, 
	@LogDate			DATETIME		,
	@Temp1				INT				, @Temp2				INT						,
	@CompanyID			INT				, @UserID				INT						,
	@LanguageID			INT				, @ErrorMessage			VARCHAR(250) OUTPUT		
	
AS
BEGIN

	DECLARE @ContractLogID			INT

	INSERT INTO FleetRentContractlogs
         (	CompanyID			, LogDate			, ContractStatusID		, 
			DescriptionEn		, DescriptionAr		, RentContractID		,
			CreatedUser			, CreatedDate
		)
	VALUES        
		(	@CompanyID			, @LogDate			, @LogStatusID			, 
			@DescriptionEn		, @DescriptionAr	, @RentContractID		, 
			@UserID				, GETDATE()
		)

	SET @ContractLogID = SCOPE_IDENTITY()

	IF @ContractLogID IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Rent Contract Log is not genereate '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لم يتم انشاء سجل عقد  التأجير  '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE FleetRentContractReplacement_Create


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetRentContractReplacement_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ToVehicleID				INT					DECLARE	@ReplacementStatusID		VARCHAR(50)			
	DECLARE @VehicleID					INT					DECLARE @ReplacementReasonID		INT
	DECLARE @ReplacementDate			DATE				DECLARE	@VehicleStatusID			VARCHAR(50)	
	DECLARE @ContractID					INT					DECLARE @VendID						INT
	
	DECLARE @CountID					INT					DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@ReplacementDate	= ReplacementDate	, @VehicleID				= VehicleID				,
			@ToVehicleID		= ToVehicleID		, @ReplacementStatusID		= ReplacementStatusID	,
			@VendID				= VendID			, @ToVehicleID				= ToVehicleID
		FROM  FleetRentContractReplacement
	WHERE ID = @ID
	
	SELECT @VehicleStatusID = VehicleStatusID 
		FROM FleetVehicles
	WHERE ID = @ToVehicleID

	IF @ReplacementStatusID =  'Created'
	BEGIN

		IF @VehicleID = @ToVehicleID 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Vehicles cannot be replaced by the same vehicle. Please choose a replacement vehicle'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لا يمكن تبديل المركبه بنفس المركبة ، يرجى اختيار مركبة بديلة '

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		IF @VehicleStatusID <> 'In Active'
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'The selected vehicle is in active'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'المركبة المختاره غير فعاله ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @CountID = 0

		SELECT @CountID = COUNT(ID)
			FROM FleetVehicles
		WHERE ID		= @VehicleID
		  AND VendID	= @VendID
		IF @CountID = 0 
		BEGIN 
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'This Car For Another Vendor'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'This Car For Another Vendor ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
	END 
	
END




-- SQL_STORED_PROCEDURE FleetRentContractReplacement_FinalApprove


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetRentContractReplacement_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ToVehicleID				INT					DECLARE	@ReplacementStatusID		VARCHAR(50)			
	DECLARE @VehicleID					INT					DECLARE @ReplacementReasonID		INT
	DECLARE @ReplacementDate			DATE				DECLARE	@VehicleStatusID			VARCHAR(50)	
	DECLARE @ContractID					INT					DECLARE @RentContractStatusID		VARCHAR(50)
		
	DECLARE @LastDriverID				INT					DECLARE @CurrentDriverID			INT
	DECLARE @RentAgreementID			INT
	DECLARE @LastDriverCode				VARCHAR(50)			DECLARE @CurrentDriverCode			VARCHAR(50)
	DECLARE @PlateNo					VARCHAR(50)			DECLARE @LogDate					DATE
	DECLARE	@OrgID						INT					DECLARE	@ProjectID					INT

	DECLARE @DescriptionAr				VARCHAR(255)		DECLARE @DescriptionEn 				VARCHAR(255)
	DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@ReplacementDate	= ReplacementDate	, @ReplacementStatusID	= ReplacementStatusID	,
			@VehicleID			= VehicleID			, @ToVehicleID			= ToVehicleID			,
			@ContractID			= ContractID		, @DescriptionEn		= DescriptionEn			,
			@DescriptionAr		= DescriptionAr
		FROM FleetRentContractReplacement
	WHERE ID = @ID

	SET @LogDate = GETDATE() 

	SELECT @RentContractStatusID = RentContractStatusID
			FROM FleetRentContracts
	WHERE ID = @ContractID

	SELECT @VehicleStatusID	= VehicleStatusID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	IF @ReplacementStatusID =  'Created'
	BEGIN
		
		IF @RentContractStatusID <> 'Approved'
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Contract Status  Should be Approved'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يجب أن تكون حالة العقد موافقه '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @VehicleStatusID	= 'Stopped'
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Vehicle Status IS Stopped'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' حالة المركبة  موقوف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE FleetVehicles
			SET VehicleStatusID = 'Replaced'
		WHERE ID = @VehicleID
	
		SELECT	@VehicleStatusID	= VehicleStatusID	, 
				@CurrentDriverID	= CurrentDriverID	, 
				@LastDriverID		= LastDriverID		,
				@RentAgreementID	= RentAgreementID	,
				@PlateNo			= PlateNo			,
				@ProjectID			= ProjectID			,
				@OrgID				= OrgID
			FROM FleetVehicles
		WHERE ID = @VehicleID

		SELECT @LastDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @LastDriverID

		SELECT @CurrentDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @CurrentDriverID

		EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, 0							,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT

		UPDATE FleetVehicles
			SET VehicleStatusID = 'Active'
		WHERE ID = @ToVehicleID

		SET @VehicleStatusID	 = NULL
		SET @CurrentDriverID	 = NULL
		SET @LastDriverID		 = NULL
		SET @RentAgreementID	 = NULL
		SET @PlateNo			 = NULL
		SET @ProjectID			 = NULL
		SET @OrgID				 = NULL
		SET @LastDriverCode		 = NULL
		SET @CurrentDriverCode	 = NULL

		SELECT	@VehicleStatusID	= VehicleStatusID	, 
				@CurrentDriverID	= CurrentDriverID	, 
				@LastDriverID		= LastDriverID		,
				@RentAgreementID	= RentAgreementID	,
				@PlateNo			= PlateNo			,
				@ProjectID			= ProjectID			,
				@OrgID				= OrgID
			FROM FleetVehicles
		WHERE ID = @ToVehicleID

		SELECT @LastDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @LastDriverID

		SELECT @CurrentDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @CurrentDriverID

		EXECUTE FleetVehiclelogs_CreateAutomatic 
						@ToVehicleID		, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, 0							,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT

		UPDATE FleetRentContracts	
			SET VehicleID			=  @ToVehicleID		,
				OriginalVehicleID	= @VehicleID
		WHERE ID = @ContractID

		UPDATE FleetRentContractReplacement 
			SET ReplacementStatusID = 'Approved'
		WHERE ID = @ID

		SELECT @ReplacementStatusID = ReplacementStatusID
			FROM FleetRentContractReplacement
		WHERE ID = @ID

		EXECUTE FleetRentcontractlogs_CreateAutomatic 	
				@ContractID				, @ReplacementStatusID		,
				@DescriptionEn			, @DescriptionAr			, 
				@LogDate				, 
				NULL					, NULL						,
				@CompanyID				, @UserID					,
				@LanguageID				, @ErrorMessage	OUTPUT		

	END 
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE FleetRentContracts_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContracts_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RentContractStatusID				VARCHAR(50)				DECLARE @Code									VARCHAR(50)	
	DECLARE @FleetRentContractSeqID				INT						DECLARE @RentAgreementID						INT
	DECLARE @ContractDate						DATE				
	
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE @VehicleID								INT
	DECLARE @TaxGroupID							INT

	DECLARE @DiscountTypeID						INT
	DECLARE	@ManualDiscount						BIT						DECLARE	@DiscountPercentage_DiscountType		DECIMAL(18,6)
	DECLARE @DiscountPerUnit					DECIMAL(18,6)			DECLARE	@DiscountTotal							DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)			
	DECLARE @DiscountPercentage					DECIMAL(18,6)			

	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)

	DECLARE	@NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)			DECLARE	@TotalTax								DECIMAL(18,6)

	DECLARE	@CurrencyID							VARCHAR(4)				DECLARE	@MainCurrencyID							VARCHAR(4)
	DECLARE	@ExchangeRate						DECIMAL(18,6)

	DECLARE @AgreementTotalAmount				DECIMAL(18,6)

	DECLARE @CountID							INT						DECLARE	@ErrorMessage							VARCHAR(255)
	
	SELECT	@Code					= Code				, @RentContractStatusID		= RentContractStatusID		, 
			@ContractDate			= ContractDate		, @RentAgreementID			= RentAgreementID			,
			@VehicleID				= VehicleID
		FROM FleetRentContracts
	WHERE ID = @ID
	
	SELECT	@ManualDiscount						= ISNULL(Manual				, 0	)	,
			@DiscountPercentage_DiscountType	= ISNULL(DiscountPercentage , 0 )
		FROM CustDiscountTypes
	WHERE ID = @DiscountTypeID

	SET @Amount = 0

	SELECT	@Amount				= ISNULL(FRAV.Amount, 0)	,
			@CurrencyID			= FRAV.CurrencyID			,
			@TaxGroupID			= FRAV.TaxGroupID			,
			@DiscountPerUnit	= FRAV.DiscountPerUnit		,
			@DiscountPercentage	= FRAV.DiscountPercentage
		FROM FleetRentAgreementsVehicles	FRAV
			INNER JOIN FleetVehicles		FV	ON	FRAV.RentAgreementID	= FV.RentAgreementID
												AND FRAV.ID					= FV.RentAgreementTransID
	WHERE FRAV.RentAgreementID	= @RentAgreementID
	  AND FV.ID					= @VehicleID

	IF @RentContractStatusID =  'Created'
	BEGIN

	--- Genrate code for rent contract -- 
		IF @Code = '****'
		BEGIN
	
			SELECT @FleetRentContractSeqID  = FleetRentContractSeqID 
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetRentContractSeqID  IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Rent Contract Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقود الايجار غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			
			EXECUTE SysSequences_GenerateSequence	@FleetRentContractSeqID		,
													@CompanyID					, @ContractDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE FleetRentContracts
				SET Code = @Code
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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ContractDate)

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

	--### ### ### ### ### Currency ### ### ### ### ###
	UPDATE FleetRentContracts
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate
	WHERE ID = @ID

	SET @Amount	= ISNULL(@Amount , 0)

	IF @Amount <= 0
	BEGIN	

		SET @Amount				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount 

	IF @DiscountPercentage > 0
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

	END

	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID, -1)

	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID, -1)

	SET @NetTotalAfterDiscount				= @Amount - ISNULL(@DiscountTotal,0)

	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount				, @CurrencyID, -1)

	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
	SET @NetTotalAfterTax					= @NetTotalAfterDiscount

	SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount					, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID, -1)

	--- Insert  check list TO check vehicle status  --- 
	---1: Insert just one time
	---2: calculate amount after tax and discounts 
 
	

	UPDATE FleetRentContracts
		SET Amount								= @Amount								,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountPerUnit						= @DiscountPerUnit						,
			DiscountPercentage					= @DiscountPercentage					,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			TaxGroupID							= @TaxGroupID							,
			TaxAmount							= @TaxAmount							,
			NetTotalAfterTax					= @NetTotalAfterTax						,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
			RentContractStatusID				= 'Under Checking'
	WHERE ID = @ID

	EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetRentContracts'	, @ID			, NULL			,
													NULL					, NULL			, NULL			,
													NULL					, NULL			, NULL			,
													@CompanyID				, @UserID		, @LanguageID
	
	SET @CountID = 0

	SELECT @CountID = COUNT(ID) 
		FROM FleetVehicleChickListTrans 
	WHERE ContractID = @ID 

	IF ISNULL(@CountID,0) = 0 
	BEGIN

		INSERT INTO FleetVehicleChickListTrans
			(	CompanyID		, DescriptionEn	, DescriptionAr	, 
				Good			, Bad			, VehicleID		, 
				ContractID		, ReceiveID		, DeliveryID	, 
				ClosingID		, TransactionID	, Notes
			)
		SELECT	@CompanyID		, DescriptionEn	, DescriptionAr	, 
				0				, 0				, @VehicleID	, 
				@ID				, NULL			, NULL			, 
				NULL			, NULL			, ''
				FROM FleetVehicleChickList

	END 

END


-- SQL_STORED_PROCEDURE FleetRentContracts_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentContracts_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @VendID						INT					DECLARE	@RentContractStatusID		VARCHAR(50)
	DECLARE	@DriverStatusID				VARCHAR(50)			DECLARE @VehicleID					INT
	DECLARE @ContractDate				DATE				

	DECLARE @VehicleStatusID			VARCHAR(50)			DECLARE @RentAgreementID			INT
	DECLARE @LastDriverID				INT					DECLARE @CurrentDriverID			INT
	DECLARE @LastDriverCode				VARCHAR(50)			DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo					VARCHAR(50)			DECLARE @LogDate								DATE
	DECLARE	@OrgID						INT					DECLARE	@ProjectID								INT

	DECLARE @DescriptionEn				VARCHAR(50)			DECLARE @DescriptionAr				VARCHAR(50)

	DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@RentContractStatusID   = RentContractStatusID		, @ContractDate		    = ContractDate		,
			@VehicleID				= VehicleID					, @RentAgreementID		= RentAgreementID	,
			@DescriptionEn			= DescriptionEn				, @DescriptionAr		= DescriptionAr
		FROM FleetRentContracts
	WHERE ID = @ID

	SELECT	@VehicleStatusID	= VehicleStatusID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SET @LogDate	= GETDATE()

	IF @RentContractStatusID =  'Under Checking'
	BEGIN
		
		IF @VehicleStatusID <> 'In Active'
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'Vehicle Status Should be In Active'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يجب أن تكون حالة المركبة غير فعالة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE FleetVehicles
			SET VehicleStatusID = 'Active'
		WHERE ID = @VehicleID

		SELECT	@VehicleStatusID	= VehicleStatusID	, 
				@CurrentDriverID	= CurrentDriverID	, 
				@LastDriverID		= LastDriverID		,
				@PlateNo			= PlateNo			,
				@ProjectID			= ProjectID			,
				@OrgID				= OrgID
			FROM FleetVehicles
		WHERE ID = @VehicleID

		SELECT @LastDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @LastDriverID

		SELECT @CurrentDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @CurrentDriverID

		EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, 0							,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT

		UPDATE FleetRentContracts
			SET RentContractStatusID = 'Approved'
		WHERE ID = @ID
		
		SELECT @RentContractStatusID = RentContractStatusID
			FROM FleetRentContracts
		WHERE ID = @ID

		EXECUTE FleetRentcontractlogs_CreateAutomatic	
						@ID						, @RentContractStatusID		,
						@DescriptionEn			, @DescriptionAr			, 
						@LogDate				, 
						NULL					, NULL						,
						@CompanyID				, @UserID					,
						@LanguageID				, @ErrorMessage	OUTPUT	

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Checked'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentContractStatementRpt_Create
CREATE PROCEDURE[dbo].[FleetRentContractStatementRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)				
	DECLARE @FromDate							DATE				DECLARE @ToDate							DATE

	DECLARE @Vendors							VARCHAR(250)
	DECLARE @VendDescriptionEn					VARCHAR(MAX)		DECLARE @VendDescriptionAr				VARCHAR(MAX)

	DECLARE	@Companies							VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Contracts							VARCHAR(250)
	DECLARE @ContractsDescriptionEn				VARCHAR(MAX)		DECLARE @ContractsDescriptionAr			VARCHAR(MAX)

	DECLARE @RentContractStatusID				VARCHAR(250)		
	
	SELECT	@Contracts				= Contracts				, @Companies				= Companies					, 
			@Vendors				= Vendors				, @PeriodRangeID			= PeriodRangeID				,
			@FromDate				= FromDate				, @ToDate					= ToDate					, 
			@RentContractStatusID	= RentContractStatusID	
		FROM FleetRentContractStatementRpt
	WHERE ID = @ID

	DELETE FROM FleetRentContractStatementTemp
		WHERE RptID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID)

	END

	--### @Companies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
			FROM Sys_CompanyInfo
		WHERE ISNULL(@Companies , '')												<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@Companies , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@Companies , '') = ''
			SET @Companies = NULL

	--### @Contracts
	SELECT @ID AS ID , ID AS RentContractID , DescriptionEn , DescriptionAr INTO #RentContracts
		FROM FleetRentContracts
	WHERE ISNULL(@Contracts , '')												<>''
		AND DBO.Gen_MultiCheckBox_Compare (@Companies , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Contracts , '') = ''
		SET @Contracts = NULL

	--### @Vendors
	SELECT @ID AS ID , ID AS VendID , DescriptionEn , DescriptionAr INTO #VendTable
		FROM VendTable
	WHERE ISNULL(@Vendors , '')												<>''
		AND DBO.Gen_MultiCheckBox_Compare (@Vendors , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Vendors , '') = ''
		SET @Vendors = NULL

	--### @RentContractStatusID
	SELECT @ID AS ID , ID AS ContractStatusID , DescriptionEn , DescriptionAr INTO #FleetVehicleContractStatus
		FROM FleetVehicleContractStatus
	WHERE ISNULL(@RentContractStatusID , '')												<>''
		AND DBO.Gen_MultiCheckBox_Compare (@RentContractStatusID , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@RentContractStatusID , '') = ''
		SET @RentContractStatusID = NULL

	
	UPDATE FleetRentContractStatementRpt
		SET CompanyID						= @CompanyID					,
			Companies						= @Companies					,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn		,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr		,
			VendDescriptionEn				= @VendDescriptionEn			,
			VendDescriptionAr				= @VendDescriptionAr			,
			FromDate						= @FromDate						,
			ToDate							= @ToDate
	WHERE ID = @ID

	INSERT INTO FleetRentContractStatementTemp
         (	CompanyID				, DescriptionEn					, DescriptionAr			, Code						, ContractDate	, 
			RentContractStatusID	, VendID						, VendDescriptionEn		, VendDescriptionAr			, 
			RentAgreementID			, VehicleID						, OriginalVehicleID		, StartDate					, 
			EndDate					, Amount						, RptID					, LastInvoiceDate			)
	SELECT	@CompanyID				, FRC.DescriptionEn				, FRC.DescriptionAr		, FRC.Code					, ContractDate	, 
			RentContractStatusID	, VendID						, VT.DescriptionEn		, VT.DescriptionAr			, 
			RentAgreementID			, VehicleID						, OriginalVehicleID		, StartDate					, 
			EndDate					, ISNULL(NetTotalAfterTax,0)	, @ID					, LastInvoiceDate
		FROM FleetRentContracts FRC
				LEFT JOIN VendTable	VT		ON FRC.VendID	= VT.ID
	WHERE (@Companies						IS NULL 
			OR VT.CompanyID					IN (SELECT #Companies.CompanyID	FROM #Companies WHERE #Companies.ID = @ID))
	   AND (@Contracts						IS NULL
			OR FRC.ID IN (SELECT #RentContracts.RentContractID			FROM #RentContracts WHERE #RentContracts.ID = @ID))
	  AND (@Vendors							IS NULL
			OR VT.ID						IN (SELECT #VendTable.VendID	FROM #VendTable WHERE #VendTable.ID = @ID))
	  AND (@RentContractStatusID			IS NULL 
			OR FRC.RentContractStatusID		IN (SELECT #FleetVehicleContractStatus.ContractStatusID	FROM #FleetVehicleContractStatus
																		WHERE #FleetVehicleContractStatus.ID = @ID))
	  AND CONVERT(DATE, FRC.ContractDate)	>= CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE, FRC.ContractDate)	<= CONVERT(DATE , @ToDate)

END



-- SQL_STORED_PROCEDURE FleetRentInvoiceConfirmation_Clear

CREATE PROCEDURE[dbo].[FleetRentInvoiceConfirmation_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransactionStatus		VARCHAR(50)			
	DECLARE @TransactionDate		DATE

	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@TransactionDate	= TransactionDate	, 
			@TransactionStatus	= TransactionStatus	
		FROM FleetRentInvoiceConfirmation
	WHERE ID = @ID

	IF @TransactionStatus ='Fetched'
	BEGIN
		
		DELETE FROM FleetRentInvoiceConfirmationTrans
			WHERE ConfirmationID = @ID

		UPDATE FleetRentInvoiceConfirmation
			SET TransactionStatus = 'Created'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE FleetRentInvoiceConfirmation_Create

CREATE PROCEDURE[dbo].[FleetRentInvoiceConfirmation_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransactionStatus		VARCHAR(50)			DECLARE @TransactionDate		DATE
	DECLARE @FromDate				DATE				DECLARE @ToDate					DATE

	DECLARE	@VendorID				INT					DECLARE	@ProjectID				INT				
	DECLARE	@CountryID				INT					DECLARE	@CityID					INT
	DECLARE	@OrgID					INT
	DECLARE	@NetTotal				DECIMAL(18,6)	

	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@TransactionDate	= TransactionDate	, 
			@FromDate			= FromDate			, @ToDate		= ToDate		,
			@TransactionStatus	= TransactionStatus	, @VendorID		= VendorID		,	 
			@OrgID				= OrgID				, @ProjectID	= ProjectID		, 
			@CountryID			= CountryID			, @CityID		= CityID		
		FROM FleetRentInvoiceConfirmation
	WHERE ID = @ID

	IF @TransactionStatus = 'Created'
	BEGIN

		EXECUTE FleetRentInvoiceConfirmation_Fetch 	NULL , @ID  , @CompanyID  , @UserID  , @LanguageID 
		
		SET @NetTotal = 0

		SELECT @NetTotal = SUM(ISNULL(RentAmountBeforeTax,0)) 
			FROM FleetRentInvoiceConfirmationTrans 
		WHERE ConfirmationID = @ID

		UPDATE FleetRentInvoiceConfirmation
			SET NetTotal = @NetTotal
		WHERE ID = @ID

	END	
	
END


-- SQL_STORED_PROCEDURE FleetRentInvoiceConfirmation_Fetch

CREATE PROCEDURE[dbo].[FleetRentInvoiceConfirmation_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransactionStatus		VARCHAR(50)			DECLARE @TransactionDate		DATE
	DECLARE @FromDate				DATE				DECLARE @ToDate					DATE

	DECLARE	@VendorID				INT					DECLARE	@ProjectID				INT				
	DECLARE	@CountryID				VARCHAR(50)			DECLARE	@CityID					VARCHAR(50)
	DECLARE	@OrgID					INT
	DECLARE	@NetTotal				DECIMAL(18,6)	
	
	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT	@TransactionDate	= TransactionDate	, 
			@FromDate			= FromDate			, @ToDate		= ToDate		,
			@TransactionStatus	= TransactionStatus	, @VendorID		= VendorID		,	 
			@OrgID				= OrgID				, @ProjectID	= ProjectID		, 
			@CountryID			= CountryID			, @CityID		= CityID		,
			@NetTotal			= NetTotal
		FROM FleetRentInvoiceConfirmation
	WHERE ID = @ID

	IF @TransactionStatus = 'Created'
	BEGIN

		SELECT DISTINCT	InvoiceDate						, VT.ID					VendID					, VT.DescriptionEn		VendNameEn					, 
				VT.DescriptionAr	VendNameAr			,
				ET.ID				EmpID				, ET.FullNameEn			FullNameEn				, ET.FullNameAr			FullNameAr					, 
				ET.Code				EmpCode				,
				ET.EntryNo			EntryNo				, ORG.ID				OrgID					, ORG.DescriptionEn		OrgDescriptionEn			, 
				ORG.DescriptionAr	OrgDescriptionAr	, P.Code				ProjectCode				,
				P.ID				ProjectID			, P.DescriptionEn		ProjectDescriptionEn	, P.DescriptionAr		ProjectDescriptionAr		, 
				V.ID				VehicleID			, VehicleBrandID		VehicleBrandID			, VB.DescriptionEn		BrandDescriptionEn			, 
				VB.DescriptionAr	BrandDescriptionAr	, V.PlateNo				PlateNo					, V.VehicleSizeID		VehicleSizeID				,
				VehicleModelID		VehicleModelID		, VM.DescriptionEn		ModelDescriptionEn		, VM.DescriptionAr		ModelDescriptionAr			,
				ET.WorkCityID		CityID				, C.DescriptionEn		CityDescriptionEn		, C.DescriptionAr		 CityDescriptionAr			,
				V.RentAgreementID	RentAgreementID		, D.ID					DriverID				,
				--ISNULL(RIT.NetTotalAfterTax,0) NetTotalAfterTax					--, ISNULL(DI.AllocationPercentage,0)	AllocationPercentage	, 
				(ISNULL(RITD.TotalAmount,0) * ISNULL(AllocationPercentage,0)) / 100 RentAmount 
			INTO #FleetRentInvoicesTemp
			FROM FleetRentInvoices							RI
				INNER JOIN FleetRentInvoicesTrans			RIT	 ON RI.ID				= RIT.InvoiceID
				INNER JOIN FleetRentInvoicesTransDetails	RITD ON RIT.ID				= RITD.InvoiceTransID
				INNER JOIN FleetVehicles					V	 ON RIT.VehicleID		= V.ID
				INNER JOIN FleetDrivers						D	 ON RIT.DriverID		= D.ID
				INNER JOIN HrEmpTable						ET	 ON D.EmpID				= ET.ID
				INNER JOIN VendTable						VT	 ON V.VendID			= VT.ID
				LEFT JOIN GenCities							C	 ON V.CityID			= C.ID
				INNER JOIN Dimensions						DI	 ON ET.ID				= DI.LinkedRecordID 
																						--AND DI.ProjectID	= RIT.ProjectID
																							AND DI.LinkedTable	= 'HrEmpTable'
				LEFT JOIN HrOrganizations					ORG	ON ET.OrgID				= ORG.ID
				INNER JOIN ProjectTable						P	ON DI.ProjectID			= P.ID
				LEFT JOIN FleetVehicleBrands				VB	ON V.VehicleBrandID		= VB.ID
				LEFT JOIN FleetVehicleModel					VM	ON V.VehicleModelID		= VM.ID
		WHERE VT.ID								= @VendorID
		  AND ( @ProjectID						IS NULL
					OR P.ID						= @ProjectID	)
		  AND ( @OrgID							IS NULL
					OR ORG.ID					= @OrgID		 )
		  AND ISNULL(V.CityID		, 0 )		= ISNULL(@CityID	, ISNULL(V.CityID		, 0 ))
		  AND ISNULL(V.CountryID	, '' )		= ISNULL(@CountryID	, ISNULL(V.CountryID	, '' ))
		  AND InvoiceStatusID					IN( 'Posted', 'Fetched')
		  AND V.VehicleStatusID					<> 'In Active'
		 --- AND RIT.RentContractStatusID		= 'Approved'
		  AND CONVERT(DATE , RITD.FromDate)		>= ISNULL(CONVERT(DATE , @FromDate	)	, RITD.FromDate)
		  AND CONVERT(DATE , RITD.ToDate)		<= ISNULL(CONVERT(DATE , @ToDate	)	, RITD.ToDate)	
		  AND ISNULL(RIT.SelectFlag	, 0 )		= 1

		DELETE FROM FleetRentInvoiceConfirmationTrans
			WHERE ConfirmationID = @ID

		INSERT INTO FleetRentInvoiceConfirmationTrans
			 (	CompanyID		, ConfirmationID	, Approved				, CityID			, 
				ProjectID		, ProjectCode		, VehicleID				, DriverID			, 
				EmpCode			, IqamaEntryNo		, DriverNameEn			, DriverNameAr		, 
				VehicleBrandID	, VehicleModelID	, VehicleSizeID			, PlateNo			, 
				VendID			, OrgID				, RentAmountBeforeTax	, 
				Note
			)

		 SELECT @CompanyID		, @ID				, 0						, CityID			, 
				ProjectID		, ProjectCode		, VehicleID				, DriverID			, 
				EmpCode			, EntryNo			, FullNameEn			, FullNameAr		, 
				VehicleBrandID	, VehicleModelID	, VehicleSizeID			, PlateNo			, 
				VendID			, OrgID				, RentAmount			, 
				''
			FROM #FleetRentInvoicesTemp

		UPDATE FleetRentInvoiceConfirmation
			SET TransactionStatus = 'Fetched'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END


-- SQL_STORED_PROCEDURE FleetRentInvoiceConfirmation_FinalApprove

CREATE PROCEDURE[dbo].[FleetRentInvoiceConfirmation_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransactionStatus		VARCHAR(50)			DECLARE @TransactionDate		DATE
	DECLARE @FromDate				DATE				DECLARE @ToDate					DATE

	DECLARE	@VendorID				INT					DECLARE	@ProjectID				INT				
	DECLARE	@CountryID				INT					DECLARE	@CityID					INT
	DECLARE	@OrgID					INT
	DECLARE	@NetTotal				DECIMAL(18,6)	

	DECLARE @TransCount				VARCHAR(250)		DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@TransactionDate	= TransactionDate	, 
			@FromDate			= FromDate			, @ToDate		= ToDate		,
			@TransactionStatus	= TransactionStatus	, @VendorID		= VendorID		,	 
			@OrgID				= OrgID				, @ProjectID	= ProjectID		, 
			@CountryID			= CountryID			, @CityID		= CityID		
		FROM FleetRentInvoiceConfirmation
	WHERE ID = @ID

	IF @TransactionStatus = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM FleetRentInvoiceConfirmationTrans
		WHERE ConfirmationID		= @ID
		  AND ISNULL(Approved,0)	= 0
		
		IF ISNULL(@TransCount,0) > 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Theres One or More Record In Transaction Not Approved'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Theres One or More Record In Transaction Not Approved'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE FleetRentInvoiceConfirmation
			SET TransactionStatus = 'Approved'
		WHERE ID = @ID 

	END	
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END


-- SQL_STORED_PROCEDURE FleetRentInvoiceConfirmation_FirstApprove

CREATE PROCEDURE[dbo].[FleetRentInvoiceConfirmation_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransactionStatus		VARCHAR(50)			DECLARE @TransactionDate		DATE

	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@TransactionDate	= TransactionDate	, 
			@TransactionStatus	= TransactionStatus	
		FROM FleetRentInvoiceConfirmation
	WHERE ID = @ID

	IF @TransactionStatus = 'Fetched'
	BEGIN
		
		UPDATE FleetRentInvoiceConfirmation
			SET TransactionStatus = 'Requested'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE FleetRentInvoiceConfirmation_Reject

CREATE PROCEDURE[dbo].[FleetRentInvoiceConfirmation_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransactionStatus		VARCHAR(50)			DECLARE @TransactionDate		DATE

	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@TransactionDate	= TransactionDate	, 
			@TransactionStatus	= TransactionStatus	
		FROM FleetRentInvoiceConfirmation
	WHERE ID = @ID

	IF @TransactionStatus IN( 'Fetched','Requested')
	BEGIN
		
		
		UPDATE FleetRentInvoiceConfirmation
			SET TransactionStatus = 'Rejected'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Fetched Or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة او مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE FleetRentInvoiceConfirmation_Return

CREATE PROCEDURE[dbo].[FleetRentInvoiceConfirmation_Return] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransactionStatus		VARCHAR(50)			DECLARE @TransactionDate		DATE

	DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT	@TransactionDate	= TransactionDate	, 
			@TransactionStatus	= TransactionStatus	
		FROM FleetRentInvoiceConfirmation
	WHERE ID = @ID

	IF @TransactionStatus = 'Requested'
	BEGIN
		
		UPDATE FleetRentInvoiceConfirmation
			SET TransactionStatus = 'Fetched'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE FleetRentInvoices_Clear
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @InvoiceStatusID		VARCHAR(50)	

	DECLARE	@TransCount				INT				DECLARE	@ErrorMessage			VARCHAR(250)
					
	SELECT	@InvoiceStatusID = InvoiceStatusID
		FROM FleetRentInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Fetched'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM FleetRentInvoiceConfirmation 
		WHERE InvoiceID			= @ID 
		  AND TransactionStatus NOT IN( 'Fetched','Created')

		IF ISNULL(@TransCount , 0) > 0
		BEGIN

			SET @ErrorMessage = 'Rent invoice confirmation Should be created or Fetched '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Rent invoice confirmation Should be created or Fetched'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		DELETE CT
			 FROM FleetRentInvoiceConfirmationTrans	CT
				INNER JOIN FleetRentInvoiceConfirmation C ON CT.ConfirmationID = C.ID
		WHERE InvoiceID = @ID 

		DELETE FROM FleetRentInvoiceConfirmation 
			WHERE InvoiceID = @ID 

		DELETE FROM FleetRentInvoicesTransDetails
			WHERE InvoiceID = @ID

		DELETE FROM FleetRentInvoicesTrans
			WHERE InvoiceID = @ID

		UPDATE FleetRentInvoices
			SET InvoiceStatusID						= 'Created'	,
				NetTotalBeforeDiscount				= 0			,
				DiscountTotal						= 0			,
				NetTotalAfterDiscount				= 0			,
				TaxAmount							= 0			,
				NetTotalAfterTax					= 0			,
				MainCurrencyAmount					= 0			,
				MainCurrencyNetTotalAfterDiscount	= 0			,
				MainCurrencyNetTotalAfterTax		= 0
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Fetched '

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مجلوبه' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_Create
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @Code							VARCHAR(50)				DECLARE @FleetRentInvoicesSeqID					INT		
	DECLARE @InvoiceStatusID				VARCHAR(50)				DECLARE @InvoiceDate							DATE
	
	DECLARE @Amount							DECIMAL(18,6)
	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE	@DiscountTotal							DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE	@NetTotalAfterTax						DECIMAL(18,6)
	DECLARE @TaxAmount						DECIMAL(18,6)			DECLARE	@TotalTax								DECIMAL(18,6)

	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax	DECIMAL(18,6)

	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID							VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)

	DECLARE @TransID						INT
	DECLARE	@ErrorMessage					VARCHAR(250)
					
	SELECT	@Code				= Code				, @InvoiceStatusID		= InvoiceStatusID	, 
			@InvoiceDate		= InvoiceDate		, @ExchangeRate			= ExchangeRate		,
			@CurrencyID			= CurrencyID	
		FROM FleetRentInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Created'
	BEGIN
	--1: Genarate code for the rent invoice 
		
		IF @Code = '****'
		BEGIN
			
			SELECT @FleetRentInvoicesSeqID	= FleetRentInvoicesSeqID	
				FROM FleetParameter
			WHERE ID = 1

			IF @FleetRentInvoicesSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = ' Fleet Rent Invoice Sequence Is Not Defined In The Fleet Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم فاتورة الايجار غير معرف فى متغيرات النقل'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@FleetRentInvoicesSeqID	, 
													@CompanyID				, @InvoiceDate		, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE FleetRentInvoices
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @InvoiceDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		--### ### ### ### ### Currency ### ### ### ### ###
		UPDATE FleetRentInvoices
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE ID = @ID

		EXECUTE FleetRentInvoices_Fetch NULL , @ID  , @CompanyID  , @UserID  , @LanguageID

	END

	DECLARE FleetRentInvoicesTrans CURSOR FOR
		SELECT ID
			FROM FleetRentInvoicesTrans
				WHERE InvoiceID = @ID

	OPEN FleetRentInvoicesTrans

	FETCH NEXT FROM FleetRentInvoicesTrans INTO	@TransID
		
	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		EXECUTE FleetRentInvoicesTrans_Create NULL , @TransID  , @CompanyID  , @UserID  , @LanguageID

		FETCH NEXT FROM FleetRentInvoicesTrans INTO	@TransID
	END
	CLOSE FleetRentInvoicesTrans
	DEALLOCATE FleetRentInvoicesTrans

	EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetRentInvoices'	, @ID			, NULL			,
													NULL				, NULL			, NULL			,
													NULL				, NULL			, NULL			,
													@CompanyID			, @UserID		, @LanguageID

	SELECT	@Amount								= ISNULL(SUM(Amount									) , 0)	,
			@NetTotalBeforeDiscount				= ISNULL(SUM(NetTotalBeforeDiscount					) , 0)	,
			@DiscountTotal						= ISNULL(SUM(DiscountTotal							) , 0)	,
			@NetTotalAfterDiscount				= ISNULL(SUM(NetTotalAfterDiscount					) , 0)	,
			@TaxAmount							= ISNULL(SUM(TaxAmount								) , 0)	,
			@NetTotalAfterTax					= ISNULL(SUM(NetTotalAfterTax						) , 0)	,
			@MainCurrencyAmount					= ISNULL(SUM(MainCurrencyAmount						) , 0)	,
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(SUM(MainCurrencyNetTotalAfterDiscount		) , 0)	,
			@MainCurrencyNetTotalAfterTax		= ISNULL(SUM(MainCurrencyNetTotalAfterTax			) , 0)
		FROM FleetRentInvoicesTrans
	WHERE InvoiceID					= @ID
	  AND ISNULL(SelectFlag , 0)	= 1

	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID, -1)
	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount				, @CurrencyID, -1)
	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID, -1)
	SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue(@NetTotalAfterTax					, @CurrencyID, -1)
	SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount					, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax		, @MainCurrencyID, -1)

	UPDATE FleetRentInvoices
		SET	Amount								= @Amount								,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			TaxAmount							= @TaxAmount							,
			NetTotalAfterTax					= @NetTotalAfterTax						,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterTax	
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_CreateConfirmations
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_CreateConfirmations]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @Code					VARCHAR(50)				DECLARE @FleetRentInvoicesSeqID			INT		
	DECLARE @InvoiceStatusID		VARCHAR(50)				DECLARE @TransactionDate				DATE

	DECLARE @VendID					INT						DECLARE @ProjectID						INT	
	DECLARE @FromDate				DATE					DECLARE @ToDate							DATE

	DECLARE	@DescriptionEn			VARCHAR(50)				DECLARE	@DescriptionAr					VARCHAR(50)

	DECLARE	@CurrencyID				VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE	@ExchangeRate			DECIMAL(18,6)

	DECLARE @ConfirmationID			INT						DECLARE @OrgID							INT

	DECLARE @TransCount				INT						DECLARE	@ErrorMessage					VARCHAR(250)
					
	SELECT	@Code				= Code				, @InvoiceStatusID		= InvoiceStatusID	, 
			@TransactionDate	= InvoiceDate		, @ExchangeRate			= ExchangeRate		,
			@CurrencyID			= CurrencyID		, @VendID				= VendID			,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr		= DescriptionAr	
		FROM FleetRentInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID IN ( 'Posted', 'Fetched')
	BEGIN
		
		SET @TransCount	= 0

		SELECT @TransCount = COUNT(ID)
			FROM FleetRentInvoicesTrans
		WHERE InvoiceID				= @ID
		  AND ISNULL(SelectFlag, 0)	= 1

		IF ISNULL(@TransCount , 0) = 0
		BEGIN

			SET @ErrorMessage = 'There are no transaction Selected '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا توجد حركات مختارة '

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		SET @TransCount	= 0

		SELECT @TransCount = COUNT(ID)
			FROM FleetRentInvoiceConfirmation
		WHERE InvoiceID	= @ID

		IF ISNULL(@TransCount , 0) > 0
		BEGIN

			SET @ErrorMessage = 'Rent invoice confirmation has been created '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Rent invoice confirmation has been created'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END


		DECLARE FleetRentInvoicesTrans CURSOR FOR
		SELECT P.ID , ORG.ID , FromDate , ToDate 
			FROM FleetRentInvoicesTrans		RIT
				INNER JOIN FleetDrivers		D	 ON RIT.DriverID		= D.ID
				INNER JOIN HrEmpTable		ET	 ON D.EmpID				= ET.ID
				INNER JOIN FleetVehicles	V	 ON RIT.VehicleID		= V.ID
				INNER JOIN Dimensions		DI	 ON ET.ID				= DI.LinkedRecordID 
													AND DI.LinkedTable	= 'HrEmpTable'
				LEFT JOIN HrOrganizations	ORG	ON ET.OrgID				= ORG.ID
				INNER JOIN ProjectTable		P	ON DI.ProjectID			= P.ID
		WHERE InvoiceID					= @ID
		  AND ISNULL(SelectFlag , 0 )	= 1
		GROUP BY P.ID , FromDate , ToDate , ORG.ID

		OPEN FleetRentInvoicesTrans

		FETCH NEXT FROM FleetRentInvoicesTrans INTO	@ProjectID , @OrgID , @FromDate , @ToDate 
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ConfirmationID = NULL

			INSERT INTO FleetRentInvoiceConfirmation
                (	CompanyID			, TransactionDate	, TransactionStatus	, VendorID		, 
					DescriptionEn		, DescriptionAr		, FromDate			, ToDate		, 
					OrgID				, ProjectID			, CountryID			, CityID		, 
					NetTotal			, InvoiceID			, CreatedUser		, CreatedDate	, 
					Note
				)
			VALUES        
				(	@CompanyID			, GETDATE()			, 'Created'			, @VendID		, 
					@DescriptionEn		, @DescriptionAr	, @FromDate			, @ToDate		, 
					@OrgID				, @ProjectID		, NULL				, NULL			, 
					0					, @ID				, @UserID			, GETDATE()		, 
					NULL
				)

			SET @ConfirmationID = SCOPE_IDENTITY()

			EXECUTE FleetRentInvoiceConfirmation_Create NULL , @ConfirmationID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM FleetRentInvoicesTrans INTO	@ProjectID , @OrgID , @FromDate , @ToDate  

		END

		CLOSE FleetRentInvoicesTrans
		DEALLOCATE FleetRentInvoicesTrans

	END

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_CreateVoucher
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_CreateVoucher]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)				DECLARE @FleetRentInvoicesSeqID					INT
	DECLARE @InvoiceStatusID				VARCHAR(50)				DECLARE @VoucherDate							DATE
	
	DECLARE @Amount							DECIMAL(18,6)			
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage				DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)

	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID							VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)

	DECLARE	@VendID							INT
	DECLARE	@VendPostingProfileID			INT						DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate				DATE					DECLARE	@VendNameEn								VARCHAR(250)
	DECLARE	@VendNameAr						NVARCHAR(250)			DECLARE	@PaymentTermID_V						INT

	DECLARE @ID_Journal						INT						DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument				VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID					INT						DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID						VARCHAR(50)

	DECLARE @LedgerAccountID_OUT			INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @DescriptionEn_C				VARCHAR(255)			DECLARE @DescriptionAr_C						VARCHAR(255)
	DECLARE @DescriptionEn					VARCHAR(255)			DECLARE @DescriptionAr							VARCHAR(255)

	DECLARE @VehicleID						INT	
	DECLARE @VehicleStatusID				VARCHAR(50)				DECLARE @RentAgreementID						INT
	DECLARE @LastDriverID					INT						DECLARE @CurrentDriverID						INT
	DECLARE @LastDriverCode					VARCHAR(50)				DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo						VARCHAR(50)				DECLARE @LogDate								DATE
	DECLARE	@OrgID_V						INT						DECLARE	@ProjectID_V							INT
	DECLARE @FromDate						DATE					DECLARE @ToDate								DATE

	DECLARE @ReferenceTableName				VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate							DATE
	DECLARE @Note							VARCHAR(500)

	DECLARE	@ProjectID_T					INT

	DECLARE @InvoiceFromDate				DATE					DECLARE @InvoiceToDate							DATE

	DECLARE	@DimensionSourceID				VARCHAR(50)				DECLARE @GroupByDimensions						VARCHAR(MAX)
	DECLARE	@ReferenceTableName_Dim			VARCHAR(250)			DECLARE @ReferenceTableRecordID_Dim				INT

	DECLARE @EmpID							INT						DECLARE @OrgID									INT
	DECLARE	@PositionID						INT						DECLARE	@ProjectID								INT

	DECLARE @EmpID_L						INT						DECLARE @OrgID_L								INT
	DECLARE	@PositionID_L					INT						DECLARE	@ProjectID_L							INT

	DECLARE	@DimensionID					INT

	DECLARE @TransID						INT						DECLARE @ContractID								INT
	DECLARE @TransCount						INT						DECLARE	@ErrorMessage							VARCHAR(250)
					
	SELECT	@Code						= Code								, @InvoiceStatusID						= InvoiceStatusID								, 
			@VoucherDate				= InvoiceDate						, @ExchangeRate							= ExchangeRate									,
			@CurrencyID					= CurrencyID						, @VendID								= VendID										,
			@DescriptionEn_C			= DescriptionEn						, @DescriptionAr_C						= DescriptionAr									, 
			@Amount						= Amount							, @CurrencyID							= CurrencyID									,
			@NetTotalBeforeDiscount		= ISNULL(NetTotalBeforeDiscount,0)	, @VendID								= VendID										,
			@NetTotalAfterDiscount		= ISNULL(NetTotalAfterDiscount,0)	, @NetTotalAfterTax						= ISNULL(NetTotalAfterTax,0)					,
			@TaxAmount					= ISNULL(TaxAmount,0)				, @MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	,
			@ExchangeRate				= ExchangeRate						, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
            @MainCurrencyID				= MainCurrencyID					, @PaymentTermID						= PaymentTermID									,
			@VoucherID					= LedgerVoucherID
		FROM FleetRentInvoices
	WHERE ID = @ID
	
	SET @LogDate = GETDATE()

	SELECT	@VendNameEn				= DescriptionEn			,
			@VendNameAr				= DescriptionAr			,
			@VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID_V		= PaymentTermID
		FROM VendTable
	WHERE ID = @VendID

	IF @PaymentTermID IS NULL
		SET @PaymentTermID = @PaymentTermID_V

	IF @InvoiceStatusID = 'Requested'
	BEGIN
		
		--DELETE ITD 
		--	FROM FleetRentInvoicesTransDetails ITD 
		--	INNER JOIN FleetRentInvoicesTrans IT ON ITD.InvoiceTransID = IT.ID
		--WHERE ITD.InvoiceID				= @ID
		--  AND ISNULL(IT.SelectFlag,0)	= 0

		--DELETE FROM FleetRentInvoicesTrans
		--	WHERE InvoiceID				= @ID
		--	  AND ISNULL(SelectFlag, 0)	= 0

		SET @TransCount	= 0

		SELECT @TransCount = COUNT(ID)
			FROM FleetRentInvoicesTrans
		WHERE InvoiceID				= @ID
		  AND ISNULL(SelectFlag, 0)	= 1

		IF ISNULL(@TransCount , 0) = 0
		BEGIN

			SET @ErrorMessage = 'There are no transaction Selected '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا توجد حركات مختارة '

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @CreatedUser			= @UserID		SET @CreatedDate			= GETDATE()

		SET @DescriptionEn			= ISNULL(@DescriptionEn_C , ' ') + ' - ' + 'Contracts Invoices Journal For Vendor ' + @VendNameEn +
										' In ' + CONVERT( VARCHAR(50) , @VoucherDate)
			
		SET @DescriptionAr			= ISNULL(@DescriptionAr_C , ' ') + ' - ' + 'Contracts Invoices Journal For Vendor ' + @VendNameAr +
										' بتاريخ ' + CONVERT( VARCHAR(50) , @VoucherDate)
			
		SET @ReferenceTableName		= 'FleetRentInvoices'
		SET @ReferenceTableRecordID	= @ID
			
		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @Code
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			IF @NetTotalAfterTax > 0
			BEGIN

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT
			END

		END
		ELSE 
		BEGIN
			
			EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
														@ReferenceTableName		, @ReferenceTableRecordID	,
														@CompanyID				, @UserID					,
														@LanguageID				, @ErrorMessage	OUTPUT

			UPDATE AccountJournals
				SET VoucherDate		= @VoucherDate			,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @VendID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'the Vendor is not defind'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'العميل غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @PaymentTermID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Payment Term IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'شرط دفع غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @VendPostingProfileID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Vendor Posting Profile IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal							, @VoucherID	, 
													'Vendor'						, @VendID								,
													0								, @NetTotalAfterTax						,
													0								, @MainCurrencyNetTotalAfterTax			, 
													@CurrencyID						, @ExchangeRate							,
													@VendPostingProfileID			, @PaymentTermID						, NULL			,
													@DescriptionAr					, @DescriptionEn						, 
													NULL							, NULL									, NULL			,
													@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
													NULL							, @CompanyID							, 
													@UserID							, @LanguageID							, 
													@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
													@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
		EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal							,				
															0								, @NetTotalAfterTax						,
															0								, @MainCurrencyNetTotalAfterTax			,
															NULL							, @ExchangeRate							,
															@ID_Journal_Trans				, 										
															@ReferenceTableName				, @ReferenceTableRecordID				,
															'Journal Trans'					, @ReferenceTableRecordID				,
															NULL							,
															0								, ''									,
															0								, NULL									,
															@VendInvoiceDueDate				,
															0								, @CompanyID							,
															@UserID							, @LanguageID
		

		SELECT @LedgerAccountID = ExpenseLedgerAccountID	
			FROM FleetPostingProfile
		WHERE VehicleTypeID = 'Rented'

		IF @LedgerAccountID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Expense Ledger Account is not defined in Fleet Posting Profile - Vehicle Type : Rented '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'حساب المصاريف غير معرف في ملف ترحيل الاسطول - نوع السيارة : ايجار '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		SET @ReferenceTableName = 'FleetRentInvoicesTrans'

		SELECT	@DimensionSourceID	= DimensionSourceID ,
				@GroupByDimensions	= GroupByDimensions
			FROM HrCompanyParameters
		WHERE ForCompanyID = @CompanyID

		SELECT @ReferenceTableName_Dim = ReferenceTableName
			FROM HrGenDimensions
		WHERE ID = @DimensionSourceID

		SET @GroupByDimensions = REPLACE(@GroupByDimensions , ' ', '')
		SET @GroupByDimensions = ISNULL(@GroupByDimensions , '')

		DECLARE FleetRentInvoicesTrans CURSOR FOR
			SELECT	FI.ID						,
					FI.ContractID				, FI.VehicleID							, FV.VehicleStatusID	,
					FI.DescriptionEn			, FI.DescriptionEn						, FI.ProjectID			,
					FV.RentAgreementID			, FV.CurrentDriverID					, FV.LastDriverID		,
					FI.NetTotalAfterDiscount	, FI.MainCurrencyNetTotalAfterDiscount	, FI.NetTotalAfterTax	,
					ET.ID						, ET.OrgID								, 
					ET.PositionID				, ET.ProjectID							,
					ET_L.ID						, ET_L.OrgID							, 
					ET_L.PositionID				, ET_L.ProjectID						,
					FI.FromDate					, FI.ToDate
				FROM FleetRentInvoicesTrans FI
						INNER JOIN FleetVehicles	FV		ON	FI.VehicleID		= FV.ID
						LEFT JOIN FleetDrivers		FD		ON	FV.CurrentDriverID	= FD.ID
															AND FV.CurrentDriverID	IS NOT NULL
						LEFT JOIN HrEmpTable		ET		ON	FD.EmpID			= ET.ID
						LEFT JOIN FleetDrivers		FD_L	ON	FV.LastDriverID		= FD_L.ID 
															AND FV.LastDriverID		IS NOT NULL
															AND FV.CurrentDriverID	IS NULL
						LEFT JOIN HrEmpTable		ET_L	ON	FD_L.EmpID			= ET_L.ID
					WHERE InvoiceID = @ID

		OPEN FleetRentInvoicesTrans

		FETCH NEXT FROM FleetRentInvoicesTrans INTO @TransID				,
													@ContractID				, @VehicleID							, @VehicleStatusID	,
													@DescriptionAr_C		, @DescriptionEn_C						, @ProjectID_T		,
													@RentAgreementID		, @CurrentDriverID						, @LastDriverID		,
													@NetTotalAfterDiscount	, @MainCurrencyNetTotalAfterDiscount	, @NetTotalAfterTax	,
													@EmpID					, @OrgID								,
													@PositionID				, @ProjectID							,
													@EmpID_L				, @OrgID_L								,
													@PositionID_L			, @ProjectID_L							,
													@FromDate				, @ToDate

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableRecordID = @TransID

			IF @DimensionSourceID IS NOT NULL AND @CurrentDriverID IS NOT NULL
			BEGIN

				IF @DimensionSourceID = 'EmpID'
					SET @ReferenceTableRecordID_Dim = @EmpID
				ELSE IF @DimensionSourceID = 'OrgID'
					SET @ReferenceTableRecordID_Dim = @OrgID
				ELSE IF @DimensionSourceID = 'PositionID'
					SET @ReferenceTableRecordID_Dim = @PositionID
				ELSE IF @DimensionSourceID = 'ProjectID'
					SET @ReferenceTableRecordID_Dim = @ProjectID

			END
			ELSE IF @DimensionSourceID IS NOT NULL AND @CurrentDriverID IS NULL AND @LastDriverID IS NOT NULL
			BEGIN

				IF @DimensionSourceID = 'EmpID'
					SET @ReferenceTableRecordID_Dim = @EmpID_L
				ELSE IF @DimensionSourceID = 'OrgID'
					SET @ReferenceTableRecordID_Dim = @OrgID_L
				ELSE IF @DimensionSourceID = 'PositionID'
					SET @ReferenceTableRecordID_Dim = @PositionID_L
				ELSE IF @DimensionSourceID = 'ProjectID'
					SET @ReferenceTableRecordID_Dim = @ProjectID_L

			END

			IF @DimensionSourceID		IS NOT NULL
				AND (@CurrentDriverID	IS NOT NULL
					OR @LastDriverID	IS NOT NULL)
			BEGIN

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
																'FleetRentInvoices'			, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT

			END

			ELSE IF @CurrentDriverID	IS NULL
				AND @LastDriverID		IS NULL
				AND @ProjectID_T		IS NOT NULL
			BEGIN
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
																'FleetRentInvoices'			, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT
			END

			EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal					, @VoucherID	,
														'Ledger'							, @LedgerAccountID				,
														@NetTotalAfterDiscount				, 0								,
														@MainCurrencyNetTotalAfterDiscount	, 0								,
														@CurrencyID							, @ExchangeRate					,
														NULL								, NULL							, NULL			,
														@DescriptionAr_C					, @DescriptionEn_C				,
														NULL								, NULL							, NULL			,
														@ReferenceTableName					, @ReferenceTableRecordID		, ''			,
														NULL								, @CompanyID					,
														@UserID								, @LanguageID					,
														@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT			,
														@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT
			
			--UPDATE FleetRentContracts
			--	SET LastInvoiceDate = @ToDate
			--WHERE ID = @ContractID

			--SELECT	@VehicleStatusID	= VehicleStatusID	, 
			--		@CurrentDriverID	= CurrentDriverID	, 
			--		@LastDriverID		= LastDriverID		,
			--		@RentAgreementID	= RentAgreementID	,
			--		@PlateNo			= PlateNo			,
			--		@ProjectID_V		= ProjectID			,
			--		@OrgID_V			= OrgID
			--	FROM FleetVehicles
			--WHERE ID = @VehicleID

			--SELECT @LastDriverCode = Code
			--	FROM FleetDrivers
			--WHERE ID = @LastDriverID

			--SELECT @CurrentDriverCode = Code
			--	FROM FleetDrivers
			--WHERE ID = @CurrentDriverID

			--EXECUTE FleetVehiclelogs_CreateAutomatic	@VehicleID			, @VehicleStatusID			, 
			--											@CurrentDriverID	, @LastDriverID				,
			--											@DescriptionEn		, @DescriptionAr			, 
			--											@LogDate			, @NetTotalAfterTax			,
			--											0					, 0							,
			--											@RentAgreementID	, @ProjectID_V				,
			--											@OrgID_V			, @PlateNo					,
			--											@CurrentDriverCode	, @LastDriverCode			,
			--											NULL				, NULL						,
			--											NULL				, NULL						,
			--											@CompanyID			, @UserID					,
			--											@LanguageID			, @ErrorMessage		OUTPUT

			FETCH NEXT FROM FleetRentInvoicesTrans INTO @TransID				,
														@ContractID				, @VehicleID							, @VehicleStatusID	,
														@DescriptionAr_C		, @DescriptionEn_C						, @ProjectID_T		,
														@RentAgreementID		, @CurrentDriverID						, @LastDriverID		,
														@NetTotalAfterDiscount	, @MainCurrencyNetTotalAfterDiscount	, @NetTotalAfterTax	,
														@EmpID					, @OrgID								,
														@PositionID				, @ProjectID							,
														@EmpID_L				, @OrgID_L								,
														@PositionID_L			, @ProjectID_L							,
														@FromDate				, @ToDate

		END

		CLOSE FleetRentInvoicesTrans 
		DEALLOCATE FleetRentInvoicesTrans

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetRentInvoices'	, @ID		,  @ID_Journal	, 
														@VoucherID			, 'Created'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		END
		
		UPDATE FleetRentInvoices
			SET LedgerVoucherID	= @VoucherID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--IF @InvoiceStatusID = 'Fetched'
	
	--AFter fetch and  Calculate the total amount  for the rented veichle 
	---:انشأ قيد وفاتوره للمورد بالمبلغ الكامل 
		-- D : posting profile (( rent expense )) 
		-- C : vendor

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_Fetch
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @Code							VARCHAR(50)				DECLARE @FleetRentInvoicesSeqID			INT	
	DECLARE @InvoiceStatusID				VARCHAR(50)				DECLARE @InvoiceDate					DATE
	DECLARE @VendID							INT						DECLARE @OrgID							INT
	DECLARE @ProjectID						INT						DECLARE @TaxGroups						VARCHAR(250)
	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @RentInvoiceTransID				INT						DECLARE @ContractID_T					INT
	DECLARE @FromDate						DATE					DECLARE @ToDate							DATE
	DECLARE @FromDate_T						DATE					DECLARE @ToDate_T						DATE
	DECLARE @FromDate_Temp					DATE					DECLARE @OrginalAmount					DECIMAL(18,6)
	DECLARE @Amount_PerPeriod				DECIMAL(18,6)			DECLARE	@PeriodDay						INT	
	DECLARE	@MonthDays						INT						DECLARE @TotalAmount					DECIMAL(18,6)
	DECLARE @Amount_Sum						DECIMAL(18,6)			DECLARE @MainCurrencyOrginalAmount		DECIMAL(18,6)
	DECLARE @MainCurrencyTotalAmount		DECIMAL(18,6)

	DECLARE @CurrencyID_T					VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate_T					DECIMAL(18,6)

	DECLARE @MonthDaysAsID					VARCHAR(50)

	DECLARE	@ErrorMessage					VARCHAR(250)				
	
	SELECT	@InvoiceStatusID	= InvoiceStatusID					, 
			@InvoiceDate		= CONVERT(DATE, InvoiceDate	)		,
			@VendID				= VendID							, 
			@TaxGroups			= TaxGroups							,
			@CurrencyID			= CurrencyID						,
			@ExchangeRate		= ISNULL(ExchangeRate, 0)	
		FROM FleetRentInvoices
	WHERE ID = @ID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @InvoiceStatusID = 'Created'
	BEGIN
		
		IF @CurrencyID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Currency is not Defined '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'العملة غير معرفه'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--### @TaxGroups
		SELECT @ID AS ID , ID AS TaxGroupID , DescriptionEn , DescriptionAr INTO #TaxGroups
			FROM LedgerTaxGroups
		WHERE ISNULL(@TaxGroups , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@TaxGroups , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@TaxGroups , '') = ''
			SET @TaxGroups = NULL

		DELETE FROM FleetRentInvoicesTrans
			WHERE InvoiceID = @ID
		
		-- الرجاء عدم ايقاف او حذف اي كود موقوف الا بعد التاكد
		SELECT	@ID																					InvoiceID							,
				RC.ID																				RentContractID						,
				RC.Code																				RentContractCode					, 
				RC.ContractDate																		ContractDate						,
				RC.RentContractStatusID																RentContractStatusID				, 
				RC.DescriptionEn																	DescriptionEn						, 
				RC.DescriptionAr																	DescriptionAr						, 
				RC.RentAgreementID																	RentAgreementID						, 
				RC.VendID																			VendID								, 
				V.ID																				VehicleID							, 
				V.VehicleStatusID																	VehicleStatusID						, 
				FV.PlateNo																			OriginalPlateNo						, 
				V.PlateNo																			CurrentPlateNo						, 
				V.CurrentDriverID																	DriverID							, 
				FD.DescriptionEn																	DriverName							, 
				V.OrgID																				OrgID								, 
				V.ProjectID																			ProjectID							, 
				RC.StartDate																		StartDate							, 
				RC.EndDate																			EndDate								, 
				ISNULL(RC.NetTotalAfterDiscount, 0)													NetTotalAfterDiscount				, 
				RC.TaxGroupID																		TaxGroupID							, 
				RC.CurrencyID																		CurrencyID							,
				ISNULL(RC.ExchangeRate	, 0)														ExchangeRate						,
				ISNULL(RC.MainCurrencyNetTotalAfterDiscount,0)										MainCurrencyNetTotalAfterDiscount	,
				RC.LastInvoiceDate																	LastInvoiceDate						,
				CONVERT(INT,0)																		ActualDays							,
				ISNULL(DATEADD(DAY,1,CONVERT(DATE,RC.LastInvoiceDate)),CONVERT(DATE,RC.StartDate))	FromDate							,
				CONVERT(DATE, @InvoiceDate)															ToDate
			INTO #FleetRentContracts
			FROM FleetRentContracts	RC
				INNER JOIN FleetVehicles					V	ON RC.VehicleID			= V.ID
				LEFT JOIN FleetDrivers						FD	ON V.CurrentDriverID	= FD.ID
				LEFT JOIN FleetRentalContractReplacement	CR	ON RC.ID				= CR.ContractID
				LEFT JOIN FleetVehicles						FV	ON CR.VehicleID			= FV.ID
		WHERE RC.VendID															= @VendID
		  AND ISNULL(CONVERT(DATE,LastInvoiceDate), CONVERT(DATE, StartDate))	<= CONVERT(DATE, @InvoiceDate)
		  AND RentContractStatusID												= 'Approved'
		  AND V.VehicleStatusID													IN ('Active' , 'Delivered' , 'Received', 'Rented', 'Stopped')
		  AND RC.CurrencyID														= @CurrencyID
		  AND NOT EXISTS(	SELECT 1
								FROM FleetRentInvoicesTrans RIT
										INNER JOIN FleetRentInvoices RI ON RI.ID = RIT.InvoiceID
									WHERE RIT.ContractID		= RC.ID
									  AND RI.InvoiceStatusID	NOT IN ('Posted','Rejected','Approved'))
		  AND (@TaxGroups		IS NULL
			OR RC.TaxGroupID	IN (SELECT TaxGroupID FROM #TaxGroups WHERE ID = @ID))

		INSERT INTO #FleetRentContracts
			(	InvoiceID							, RentContractID			, RentContractCode		, ContractDate			, 
				RentContractStatusID				, DescriptionEn				, DescriptionAr			,
				RentAgreementID						, VendID					, VehicleID				, VehicleStatusID		,
				OriginalPlateNo						, CurrentPlateNo			, DriverID				, DriverName			,
				OrgID								, ProjectID					, StartDate				, EndDate				,
				NetTotalAfterDiscount				, TaxGroupID				, CurrencyID			, ExchangeRate			,
				MainCurrencyNetTotalAfterDiscount	, LastInvoiceDate			, ActualDays			,
				FromDate																				, 
				ToDate
			)
		SELECT	@ID									, RC.ID						, RC.Code				, RC.ContractDate		,
				RC.RentContractStatusID				, RC.DescriptionEn			, RC.DescriptionAr		,
				RC.RentAgreementID					, RC.VendID					, V.ID					, V.VehicleStatusID		,
				FV.PlateNo							, V.PlateNo					, V.CurrentDriverID		, FD.DescriptionEn		,
				V.OrgID								, V.ProjectID				, RC.StartDate			, RC.EndDate			,
				RC.NetTotalAfterDiscount			, RC.TaxGroupID				, RC.CurrencyID			, RC.ExchangeRate		,
				RC.MainCurrencyNetTotalAfterDiscount, RC.LastInvoiceDate		, 0						,
				ISNULL(DATEADD(DAY,1,CONVERT(DATE,RC.LastInvoiceDate)),CONVERT(DATE,RC.StartDate))		,
				IIF(RCC.ClosingDate >= @InvoiceDate , @InvoiceDate , RCC.ClosingDate)
		FROM FleetRentContracts	RC
				INNER JOIN FleetVehicles					V	ON RC.VehicleID			= V.ID
				INNER JOIN FleetRentContractClosing			RCC	ON RCC.ContractID		= RC.ID
				LEFT JOIN FleetDrivers						FD	ON V.CurrentDriverID	= FD.ID
				LEFT JOIN FleetRentalContractReplacement	CR	ON RC.ID				= CR.ContractID
				LEFT JOIN FleetVehicles						FV	ON CR.VehicleID			= FV.ID
		WHERE RC.VendID															= @VendID
		  AND ISNULL(CONVERT(DATE,LastInvoiceDate), CONVERT(DATE,StartDate))	<= CONVERT(DATE, @InvoiceDate)
		  --AND CONVERT(DATE, ClosingDate)										>= ISNULL(CONVERT(DATE,LastInvoiceDate), CONVERT(DATE,StartDate))
		  AND CONVERT(DATE, ClosingDate)										<= CONVERT(DATE, @InvoiceDate)
		  AND RentContractStatusID												= 'Closed'
		  AND V.VehicleStatusID													= 'Closing'
		  AND RCC.ClosingStatusID												= 'Approved'
		  AND RC.CurrencyID														= @CurrencyID

		--UPDATE #FleetRentContracts
		--	SET FromDate = CONVERT(DATE, @InvoiceDate)
		--WHERE InvoiceID = @ID
		--  AND FromDate	< CONVERT(DATE, @InvoiceDate)

		UPDATE #FleetRentContracts
			SET ActualDays = DATEDIFF(DAY, CONVERT(DATE, FromDate), CONVERT(DATE, ToDate)) + 1
		WHERE InvoiceID = @ID

		INSERT INTO FleetRentInvoicesTrans
            (	CompanyID							, InvoiceID							, SelectFlag		,
				ContractID							, ContractCode						, ContractDate		, RentContractStatusID	, 
				DescriptionEn						, DescriptionAr						, RentAgreementID	, VendID				, 
				VehicleID							, VehicleStatusID					, OriginalPlateNo	, CurrentPlateNo		, 
				DriverID							, DriverName						, OrgID				, ProjectID				, 
				ContractStartDate					, ContractEndDate					, FromDate			, ToDate				,
				OrginalAmount						, MainCurrencyOrginalAmount			, Amount			, MainCurrencyAmount	, 
				NetTotalBeforeDiscount				, DiscountPercentage				, DiscountPerUnit	, DiscountTotal			, 
				NetTotalAfterDiscount				, TaxGroupID						, TaxAmount			, NetTotalAfterTax		, 
				CurrencyID							, MainCurrencyID					, ExchangeRate		, 
				MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax		, ActualDays		)
		SELECT	@CompanyID							, @ID								, 0					,
				RentContractID						, RentContractCode					, ContractDate		, RentContractStatusID	, 
				DescriptionEn						, DescriptionAr						, RentAgreementID	, VendID				, 
				VehicleID							, VehicleStatusID					, OriginalPlateNo	, CurrentPlateNo		, 
				DriverID							, DriverName						, OrgID				, ProjectID				, 
				StartDate							, EndDate							, FromDate			, ToDate				,
				NetTotalAfterDiscount				, MainCurrencyNetTotalAfterDiscount	, 0					, 0						, 
				0									, 0									, 0					, 0						, 
				0									, TaxGroupID						, 0					, 0						, 
				CurrencyID							, @MainCurrencyID					, @ExchangeRate		, 
				0									, 0									, ActualDays
			FROM #FleetRentContracts
		WHERE InvoiceID = @ID
		
		SELECT @MonthDaysAsID = MonthDaysAsID
			FROM FleetParameter
		WHERE ID = 1

		DECLARE FleetRentInvoicesTrans CURSOR FOR
			SELECT	ID				, ContractID				, 
					FromDate		, ToDate					, 
					OrginalAmount	, MainCurrencyOrginalAmount , 
					CurrencyID		, ExchangeRate
				FROM FleetRentInvoicesTrans
					WHERE InvoiceID = @ID

		OPEN FleetRentInvoicesTrans

		FETCH NEXT FROM FleetRentInvoicesTrans INTO	@RentInvoiceTransID	, @ContractID_T					, 
													@FromDate			, @ToDate						,
													@OrginalAmount		, @MainCurrencyOrginalAmount	, 
													@CurrencyID_T		, @ExchangeRate_T
		
		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @Amount_Sum			= 0
			SET @FromDate_Temp		= @FromDate
			
			WHILE @FromDate_Temp <= @ToDate
			BEGIN
				
				SET @MonthDays					= 0
				SET @PeriodDay					= 0
				SET @Amount_PerPeriod			= 0
				SET @TotalAmount				= 0
				SET @MainCurrencyTotalAmount	= 0

				SET @FromDate_T			= @FromDate_Temp
				SET @ToDate_T			= EOMONTH(@FromDate_Temp)

				IF @ToDate_T > @ToDate
					SET @ToDate_T = @ToDate

				SET @FromDate_Temp		= DATEADD (Month, DATEDIFF(MM, -1, @FromDate_Temp) , 0)

				IF @MonthDaysAsID = '30 Days'
					SET @MonthDays		= 30.00
				ELSE IF @MonthDaysAsID = 'Actual Days'
					SET @MonthDays		= DAY(DATEADD(MM, DATEDIFF(MM, -1, @FromDate_T), -1))

				IF @OrginalAmount > 0
					SET @Amount_PerPeriod = @OrginalAmount / @MonthDays

				IF MONTH(@FromDate_T) = MONTH(@ToDate_T) AND YEAR(@FromDate_T) = YEAR(@ToDate_T)
				BEGIN

					SET @PeriodDay = DAY(@ToDate_T) - DAY(@FromDate_T) + 1

				END
				ELSE
				BEGIN

					SET @PeriodDay	= @MonthDays - DAY(@FromDate_T) + 1

				END

				SET @TotalAmount				= @Amount_PerPeriod * @PeriodDay
				SET @TotalAmount				= DBO.Currency_GetRoundedValue(@TotalAmount , @CurrencyID_T , -1)

				SET @MainCurrencyTotalAmount	= @TotalAmount * @ExchangeRate_T
				SET @MainCurrencyTotalAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyTotalAmount , @MainCurrencyID , -1)

				SET @Amount_Sum					= @Amount_Sum + @TotalAmount

				INSERT INTO FleetRentInvoicesTransDetails
					(	CompanyID					, InvoiceID					, InvoiceTransID		, 
						ContractID					, FromDate					, ToDate				, 
						Amount						, AmountPerday				, ActualDays			, TotalAmount	, 
						CurrencyID					, MainCurrencyID			, ExchangeRate			, 
						MainCurrencyAmount			, MainCurrencyTotalAmount
					)
				VALUES
					(	@CompanyID					, @ID						, @RentInvoiceTransID	, 
						@ContractID_T				, @FromDate_T				, @ToDate_T				, 
						@OrginalAmount				, @Amount_PerPeriod			, @PeriodDay			, @TotalAmount	, 
						@CurrencyID_T				, @MainCurrencyID			, @ExchangeRate_T		, 
						@MainCurrencyOrginalAmount	, @MainCurrencyTotalAmount
					)

			END

			UPDATE FleetRentInvoicesTrans
				SET	Amount = @Amount_Sum
			WHERE ID = @RentInvoiceTransID

			FETCH NEXT FROM FleetRentInvoicesTrans INTO	@RentInvoiceTransID	, @ContractID_T					, 
														@FromDate			, @ToDate						,
														@OrginalAmount		, @MainCurrencyOrginalAmount	, 
														@CurrencyID_T		, @ExchangeRate_T
		END
		CLOSE FleetRentInvoicesTrans
		DEALLOCATE FleetRentInvoicesTrans

		UPDATE FleetRentInvoices
			SET InvoiceStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Created '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مطلوبه' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	---2: Fetch the Active rent contract related to vendor  based on the  
		-- invoice date and applay the dimension on to the organization or to the prject  that the vehicle working in 
	---3: calculate the rent amount for each contract ((Vehicle))
	---4: calculate the total amount for  the invice 
	---5:انشأ قيد وفاتوره للمورد بالمبلغ الكامل 

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_Fetch_OLD
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_Fetch_OLD]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @Code							VARCHAR(50)				DECLARE @FleetRentInvoicesSeqID				INT	
	DECLARE @InvoiceStatusID				VARCHAR(50)				DECLARE @FleetInvoiceDate					DATE
	DECLARE @VendID							INT						DECLARE @OrgID								INT
	DECLARE @ProjectID						INT

	DECLARE	@ErrorMessage					VARCHAR(250)				
	
		SELECT	@InvoiceStatusID	= InvoiceStatusID	, @FleetInvoiceDate	= InvoiceDate		,
				@VendID				= VendID			
			FROM FleetRentInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Created'
	BEGIN
		
		DELETE FROM FleetRentInvoicesTrans
			WHERE InvoiceID = @ID
		
		INSERT INTO FleetRentInvoicesTrans
            (	CompanyID									, Code									, ContractDate				, RentContractStatusID			, 
				DescriptionEn								, DescriptionAr							, RentAgreementID			, VendID						, 
				VehicleID									, VehicleStatusID						, OriginalPlateNo			, CurrentPlateNo				, 
				DriverID									, DriverName							, OrgID						, ProjectID						, 
				ContractStartDate							, ContractEndDate						, Amount					, 
				NetTotalBeforeDiscount						, DiscountPercentage					, DiscountPerUnit			, DiscountTotal					, 
				NetTotalAfterDiscount						, TaxGroupID							, TaxAmount					, NetTotalAfterTax				, 
				CurrencyID									, MainCurrencyID						, ExchangeRate				, MainCurrencyAmount			, 
				MainCurrencyNetTotalAfterDiscount			, MainCurrencyNetTotalAfterTax			, InvoiceID					, ContractID					,
				ActualDays
			)
		SELECT	@CompanyID									, RC.Code								, ContractDate				, RentContractStatusID			, 
				RC.DescriptionEn							, RC.DescriptionAr						, RC.RentAgreementID		, RC.VendID						, 
				V.ID										, V.VehicleStatusID						, FV.PlateNo				, V.PlateNo						, 
				V.CurrentDriverID							, FD.DescriptionEn						, V.OrgID					, V.ProjectID					, 
				RC.StartDate								, RC.EndDate							, ISNULL(Amount, 0)			, 
				ISNULL(NetTotalBeforeDiscount, 0)			, ISNULL(DiscountPercentage, 0)			, ISNULL(DiscountPerUnit, 0), ISNULL(DiscountTotal, 0)		, 
				ISNULL(NetTotalAfterDiscount, 0)			, TaxGroupID							, ISNULL(TaxAmount, 0)		, ISNULL(NetTotalAfterTax, 0)	, 
				CurrencyID									, MainCurrencyID						, ExchangeRate				, MainCurrencyAmount			, 
				ISNULL(MainCurrencyNetTotalAfterDiscount,0)	, ISNULL(MainCurrencyNetTotalAfterTax,0), @ID						, RC.ID							,
				DATEDIFF(DAY,ISNULL(CONVERT(DATE,LastInvoiceDate),CONVERT(DATE,StartDate)),CONVERT(DATE,@FleetInvoiceDate) )
			FROM FleetRentContracts							RC
				INNER JOIN FleetVehicles					V	ON RC.VehicleID			= V.ID	
				LEFT JOIN FleetDrivers						FD	ON V.CurrentDriverID	= FD.ID
				LEFT JOIN FleetRentalContractReplacement	CR	ON RC.ID				= CR.ContractID
				LEFT JOIN FleetVehicles						FV	ON CR.VehicleID			= FV.ID
		WHERE RC.VendID														= @VendID
		  AND ISNULL(CONVERT(DATE,LastInvoiceDate),CONVERT(DATE,StartDate))	< CONVERT(DATE,@FleetInvoiceDate) 
		  AND RentContractStatusID											= 'Approved'
		  AND V.VehicleStatusID												IN ('Active' , 'Delivered' , 'Received', 'Rented', 'Stopped')
	
		UPDATE FleetRentInvoices
			SET InvoiceStatusID = 'Fetched'
		WHERE ID = @ID

	END	
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مطلوبه' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	---2: Fetch the Active rent contract related to vendor  based on the  
		-- invoice date and applay the dimension on to the organization or to the prject  that the vehicle working in 
	---3: calculate the rent amount for each contract ((Vehicle))
	---4: calculate the total amount for  the invice 
	---5:انشأ قيد وفاتوره للمورد بالمبلغ الكامل 

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_FinalApprove
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)				DECLARE @FleetRentInvoicesSeqID					INT
	DECLARE @InvoiceStatusID				VARCHAR(50)				DECLARE @VoucherDate							DATE
	
	DECLARE @Amount							DECIMAL(18,6)			
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage				DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)

	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID							VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)

	DECLARE	@VendID							INT
	DECLARE	@VendPostingProfileID			INT						DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate				DATE					DECLARE	@VendNameEn								VARCHAR(250)
	DECLARE	@VendNameAr						NVARCHAR(250)			DECLARE	@PaymentTermID_V						INT

	DECLARE @ID_Journal						INT						DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument				VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID					INT						DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID						VARCHAR(50)

	DECLARE @LedgerAccountID_OUT			INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @DescriptionEn_C				VARCHAR(255)			DECLARE @DescriptionAr_C						VARCHAR(255)
	DECLARE @DescriptionEn					VARCHAR(255)			DECLARE @DescriptionAr							VARCHAR(255)

	DECLARE @VehicleID						INT	
	DECLARE @VehicleStatusID				VARCHAR(50)				DECLARE @RentAgreementID						INT
	DECLARE @LastDriverID					INT						DECLARE @CurrentDriverID						INT
	DECLARE @LastDriverCode					VARCHAR(50)				DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo						VARCHAR(50)				DECLARE @LogDate								DATE
	DECLARE	@OrgID_V						INT						DECLARE	@ProjectID_V							INT
	DECLARE @FromDate						DATE					DECLARE @ToDate								DATE

	DECLARE @ReferenceTableName				VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate							DATE
	DECLARE @Note							VARCHAR(500)

	DECLARE	@ProjectID_T					INT

	DECLARE @InvoiceFromDate				DATE					DECLARE @InvoiceToDate							DATE

	DECLARE	@DimensionSourceID				VARCHAR(50)				DECLARE @GroupByDimensions						VARCHAR(MAX)
	DECLARE	@ReferenceTableName_Dim			VARCHAR(250)			DECLARE @ReferenceTableRecordID_Dim				INT

	DECLARE @EmpID							INT						DECLARE @OrgID									INT
	DECLARE	@PositionID						INT						DECLARE	@ProjectID								INT

	DECLARE @EmpID_L						INT						DECLARE @OrgID_L								INT
	DECLARE	@PositionID_L					INT						DECLARE	@ProjectID_L							INT

	DECLARE	@DimensionID					INT

	DECLARE @TransID						INT						DECLARE @ContractID								INT
	DECLARE @TransCount						INT						DECLARE	@ErrorMessage							VARCHAR(250)
					
	SELECT	@Code						= Code								, @InvoiceStatusID						= InvoiceStatusID								, 
			@VoucherDate				= InvoiceDate						, @ExchangeRate							= ExchangeRate									,
			@CurrencyID					= CurrencyID						, @VendID								= VendID										,
			@DescriptionEn_C			= DescriptionEn						, @DescriptionAr_C						= DescriptionAr									, 
			@Amount						= Amount							, @CurrencyID							= CurrencyID									,
			@NetTotalBeforeDiscount		= ISNULL(NetTotalBeforeDiscount,0)	, @VendID								= VendID										,
			@NetTotalAfterDiscount		= ISNULL(NetTotalAfterDiscount,0)	, @NetTotalAfterTax						= ISNULL(NetTotalAfterTax,0)					,
			@TaxAmount					= ISNULL(TaxAmount,0)				, @MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	,
			@ExchangeRate				= ExchangeRate						, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
            @MainCurrencyID				= MainCurrencyID					, @PaymentTermID						= PaymentTermID									,
			@VoucherID					= LedgerVoucherID
		FROM FleetRentInvoices
	WHERE ID = @ID
	
	SET @LogDate = GETDATE()

	SELECT	@VendNameEn				= DescriptionEn			,
			@VendNameAr				= DescriptionAr			,
			@VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID_V		= PaymentTermID
		FROM VendTable
	WHERE ID = @VendID

	IF @PaymentTermID IS NULL
		SET @PaymentTermID = @PaymentTermID_V

	IF @InvoiceStatusID = 'Requested'
	BEGIN
		
		DELETE ITD 
			FROM FleetRentInvoicesTransDetails ITD 
			INNER JOIN FleetRentInvoicesTrans IT ON ITD.InvoiceTransID = IT.ID
		WHERE ITD.InvoiceID				= @ID
		  AND ISNULL(IT.SelectFlag,0)	= 0

		DELETE FROM FleetRentInvoicesTrans
			WHERE InvoiceID				= @ID
			  AND ISNULL(SelectFlag, 0)	= 0

		SET @TransCount	= 0

		SELECT @TransCount = COUNT(ID)
			FROM FleetRentInvoicesTrans
		WHERE InvoiceID				= @ID
		  AND ISNULL(SelectFlag, 0)	= 1

		IF ISNULL(@TransCount , 0) = 0
		BEGIN

			SET @ErrorMessage = 'There are no transaction Selected '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا توجد حركات مختارة '

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @CreatedUser			= @UserID		SET @CreatedDate			= GETDATE()

		SET @DescriptionEn			= ISNULL(@DescriptionEn_C , ' ') + ' - ' + 'Contracts Invoices Journal For Vendor ' + @VendNameEn +
										' In ' + CONVERT( VARCHAR(50) , @VoucherDate)
			
		SET @DescriptionAr			= ISNULL(@DescriptionAr_C , ' ') + ' - ' + 'Contracts Invoices Journal For Vendor ' + @VendNameAr +
										' بتاريخ ' + CONVERT( VARCHAR(50) , @VoucherDate)
			
		SET @ReferenceTableName		= 'FleetRentInvoices'
		SET @ReferenceTableRecordID	= @ID
			
		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @Code
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			IF @NetTotalAfterTax > 0
			BEGIN

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT
			END

		END
		ELSE 
		BEGIN
			
			EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
														@ReferenceTableName		, @ReferenceTableRecordID	,
														@CompanyID				, @UserID					,
														@LanguageID				, @ErrorMessage	OUTPUT

			UPDATE AccountJournals
				SET VoucherDate		= @VoucherDate			,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @VendID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'the Vendor is not defind'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'العميل غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @PaymentTermID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Payment Term IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'شرط دفع غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @VendPostingProfileID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Vendor Posting Profile IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal							, @VoucherID	, 
													'Vendor'						, @VendID								,
													0								, @NetTotalAfterTax						,
													0								, @MainCurrencyNetTotalAfterTax			, 
													@CurrencyID						, @ExchangeRate							,
													@VendPostingProfileID			, @PaymentTermID						, NULL			,
													@DescriptionAr					, @DescriptionEn						, 
													NULL							, NULL									, NULL			,
													@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
													NULL							, @CompanyID							, 
													@UserID							, @LanguageID							, 
													@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
													@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
		EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal							,				
															0								, @NetTotalAfterTax						,
															0								, @MainCurrencyNetTotalAfterTax			,
															NULL							, @ExchangeRate							,
															@ID_Journal_Trans				, 										
															@ReferenceTableName				, @ReferenceTableRecordID				,
															'Journal Trans'					, @ReferenceTableRecordID				,
															NULL							,
															0								, ''									,
															0								, NULL									,
															@VendInvoiceDueDate				,
															0								, @CompanyID							,
															@UserID							, @LanguageID
		

		SELECT @LedgerAccountID = ExpenseLedgerAccountID	
			FROM FleetPostingProfile
		WHERE VehicleTypeID = 'Rented'

		IF @LedgerAccountID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Expense Ledger Account is not defined in Fleet Posting Profile - Vehicle Type : Rented '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'حساب المصاريف غير معرف في ملف ترحيل الاسطول - نوع السيارة : ايجار '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ReferenceTableName = 'FleetRentInvoicesTrans'

		SELECT	@DimensionSourceID	= DimensionSourceID ,
				@GroupByDimensions	= GroupByDimensions
			FROM HrCompanyParameters
		WHERE ForCompanyID = @CompanyID

		SELECT @ReferenceTableName_Dim = ReferenceTableName
			FROM HrGenDimensions
		WHERE ID = @DimensionSourceID

		SET @GroupByDimensions = REPLACE(@GroupByDimensions , ' ', '')
		SET @GroupByDimensions = ISNULL(@GroupByDimensions , '')

		DECLARE FleetRentInvoicesTrans CURSOR FOR
			SELECT	FI.ID						,
					FI.ContractID				, FI.VehicleID							, FV.VehicleStatusID	,
					FI.DescriptionEn			, FI.DescriptionEn						, FI.ProjectID			,
					FV.RentAgreementID			, FV.CurrentDriverID					, FV.LastDriverID		,
					FI.NetTotalAfterDiscount	, FI.MainCurrencyNetTotalAfterDiscount	, FI.NetTotalAfterTax	,
					ET.ID						, ET.OrgID								, 
					ET.PositionID				, ET.ProjectID							,
					ET_L.ID						, ET_L.OrgID							, 
					ET_L.PositionID				, ET_L.ProjectID						,
					FI.FromDate					, FI.ToDate
				FROM FleetRentInvoicesTrans FI
						INNER JOIN FleetVehicles	FV		ON	FI.VehicleID		= FV.ID
						LEFT JOIN FleetDrivers		FD		ON	FV.CurrentDriverID	= FD.ID
															AND FV.CurrentDriverID	IS NOT NULL
						LEFT JOIN HrEmpTable		ET		ON	FD.EmpID			= ET.ID
						LEFT JOIN FleetDrivers		FD_L	ON	FV.LastDriverID		= FD_L.ID 
															AND FV.LastDriverID		IS NOT NULL
															AND FV.CurrentDriverID	IS NULL
						LEFT JOIN HrEmpTable		ET_L	ON	FD_L.EmpID			= ET_L.ID
					WHERE InvoiceID = @ID

		OPEN FleetRentInvoicesTrans

		FETCH NEXT FROM FleetRentInvoicesTrans INTO @TransID				,
													@ContractID				, @VehicleID							, @VehicleStatusID	,
													@DescriptionAr_C		, @DescriptionEn_C						, @ProjectID_T		,
													@RentAgreementID		, @CurrentDriverID						, @LastDriverID		,
													@NetTotalAfterDiscount	, @MainCurrencyNetTotalAfterDiscount	, @NetTotalAfterTax	,
													@EmpID					, @OrgID								,
													@PositionID				, @ProjectID							,
													@EmpID_L				, @OrgID_L								,
													@PositionID_L			, @ProjectID_L							,
													@FromDate				, @ToDate

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableRecordID = @TransID

			IF @DimensionSourceID IS NOT NULL AND @CurrentDriverID IS NOT NULL
			BEGIN

				IF @DimensionSourceID = 'EmpID'
					SET @ReferenceTableRecordID_Dim = @EmpID
				ELSE IF @DimensionSourceID = 'OrgID'
					SET @ReferenceTableRecordID_Dim = @OrgID
				ELSE IF @DimensionSourceID = 'PositionID'
					SET @ReferenceTableRecordID_Dim = @PositionID
				ELSE IF @DimensionSourceID = 'ProjectID'
					SET @ReferenceTableRecordID_Dim = @ProjectID

			END
			ELSE IF @DimensionSourceID IS NOT NULL AND @CurrentDriverID IS NULL AND @LastDriverID IS NOT NULL
			BEGIN

				IF @DimensionSourceID = 'EmpID'
					SET @ReferenceTableRecordID_Dim = @EmpID_L
				ELSE IF @DimensionSourceID = 'OrgID'
					SET @ReferenceTableRecordID_Dim = @OrgID_L
				ELSE IF @DimensionSourceID = 'PositionID'
					SET @ReferenceTableRecordID_Dim = @PositionID_L
				ELSE IF @DimensionSourceID = 'ProjectID'
					SET @ReferenceTableRecordID_Dim = @ProjectID_L

			END

			IF @DimensionSourceID		IS NOT NULL
				AND (@CurrentDriverID	IS NOT NULL
					OR @LastDriverID	IS NOT NULL)
			BEGIN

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
																'FleetRentInvoices'			, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT

			END

			ELSE IF @CurrentDriverID	IS NULL
				AND @LastDriverID		IS NULL
				AND @ProjectID_T		IS NOT NULL
			BEGIN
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
																'FleetRentInvoices'			, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT
			END

			EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal					, @VoucherID	,
														'Ledger'							, @LedgerAccountID				,
														@NetTotalAfterDiscount				, 0								,
														@MainCurrencyNetTotalAfterDiscount	, 0								,
														@CurrencyID							, @ExchangeRate					,
														NULL								, NULL							, NULL			,
														@DescriptionAr_C					, @DescriptionEn_C				,
														NULL								, NULL							, NULL			,
														@ReferenceTableName					, @ReferenceTableRecordID		, ''			,
														NULL								, @CompanyID					,
														@UserID								, @LanguageID					,
														@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT			,
														@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT
			
			UPDATE FleetRentContracts
				SET LastInvoiceDate = @ToDate
			WHERE ID = @ContractID

			SELECT	@VehicleStatusID	= VehicleStatusID	, 
					@CurrentDriverID	= CurrentDriverID	, 
					@LastDriverID		= LastDriverID		,
					@RentAgreementID	= RentAgreementID	,
					@PlateNo			= PlateNo			,
					@ProjectID_V		= ProjectID			,
					@OrgID_V			= OrgID
				FROM FleetVehicles
			WHERE ID = @VehicleID

			SELECT @LastDriverCode = Code
				FROM FleetDrivers
			WHERE ID = @LastDriverID

			SELECT @CurrentDriverCode = Code
				FROM FleetDrivers
			WHERE ID = @CurrentDriverID

			EXECUTE FleetVehiclelogs_CreateAutomatic	@VehicleID			, @VehicleStatusID			, 
														@CurrentDriverID	, @LastDriverID				,
														@DescriptionEn		, @DescriptionAr			, 
														@LogDate			, @NetTotalAfterTax			,
														0					, 0							,
														@RentAgreementID	, @ProjectID_V				,
														@OrgID_V			, @PlateNo					,
														@CurrentDriverCode	, @LastDriverCode			,
														NULL				, NULL						,
														NULL				, NULL						,
														@CompanyID			, @UserID					,
														@LanguageID			, @ErrorMessage		OUTPUT

			FETCH NEXT FROM FleetRentInvoicesTrans INTO @TransID				,
														@ContractID				, @VehicleID							, @VehicleStatusID	,
														@DescriptionAr_C		, @DescriptionEn_C						, @ProjectID_T		,
														@RentAgreementID		, @CurrentDriverID						, @LastDriverID		,
														@NetTotalAfterDiscount	, @MainCurrencyNetTotalAfterDiscount	, @NetTotalAfterTax	,
														@EmpID					, @OrgID								,
														@PositionID				, @ProjectID							,
														@EmpID_L				, @OrgID_L								,
														@PositionID_L			, @ProjectID_L							,
														@FromDate				, @ToDate

		END

		CLOSE FleetRentInvoicesTrans 
		DEALLOCATE FleetRentInvoicesTrans

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetRentInvoices'	, @ID		,  @ID_Journal	, 
														@VoucherID			, 'Posted'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

		END
		
		UPDATE FleetRentInvoices
			SET InvoiceStatusID			= 'Posted'		,
				LedgerVoucherID			= @VoucherID	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_FirstApprove
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @InvoiceStatusID				VARCHAR(50)

	DECLARE @TransCount						INT				DECLARE	@ErrorMessage					VARCHAR(250)
					
	SELECT @InvoiceStatusID	= InvoiceStatusID
		FROM FleetRentInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Fetched'
	BEGIN
		
		DELETE ITD 
			FROM FleetRentInvoicesTransDetails ITD 
			INNER JOIN FleetRentInvoicesTrans IT ON ITD.InvoiceTransID = IT.ID
		WHERE ITD.InvoiceID				= @ID
		  AND ISNULL(IT.SelectFlag,0)	= 0

		DELETE FROM FleetRentInvoicesTrans
			WHERE InvoiceID				= @ID
			  AND ISNULL(SelectFlag, 0)	= 0

		SET @TransCount	= 0

		SELECT @TransCount = COUNT(ID)
			FROM FleetRentInvoicesTrans
		WHERE InvoiceID				= @ID
		  AND ISNULL(SelectFlag, 0)	= 1

		IF ISNULL(@TransCount , 0) = 0
		BEGIN

			SET @ErrorMessage = 'There are no transaction Selected '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا توجد حركات مختارة '

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		UPDATE FleetRentInvoices
			SET InvoiceStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE FleetRentInvoices_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 
		
	END	
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مطلوبه ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_Reject
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @InvoiceStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID			VARCHAR(50)

	DECLARE	@ErrorMessage			VARCHAR(250)
					
	SELECT	@InvoiceStatusID	= InvoiceStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FleetRentInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID IN('Created','Requested','Fetched')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FleetRentInvoices'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FleetRentInvoices'
			  AND MainReferenceTableRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID
		
		DELETE FROM FleetRentInvoiceTrans
			WHERE InvoiceID = @ID

		UPDATE FleetRentInvoices
			SET InvoiceStatusID = 'Rejected'	,
				PostedDate		= GETDATE()		,
				PostedUser		= @UserID 
		WHERE ID = @ID
		
	END	
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created or Requested or Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مطلوبه او مطلوبةاو مجلوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentInvoices_ReturnBeginStep
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoices_ReturnBeginStep]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN  

	DECLARE @InvoiceStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID			VARCHAR(50)

	DECLARE	@ErrorMessage			VARCHAR(250)
					
	SELECT	@InvoiceStatusID	= InvoiceStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FleetRentInvoices
	WHERE ID = @ID

	IF @InvoiceStatusID IN('Requested','Fetched')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FleetRentInvoices'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
	
		UPDATE FleetRentInvoices
			SET InvoiceStatusID = 'Fetched'	
		WHERE ID = @ID
		
	END	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be Created or Requested or Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مطلوبه او مطلوبةاو مجلوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetRentInvoicesDetailsRpt_Create

CREATE PROCEDURE[dbo].[FleetRentInvoicesDetailsRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate							DATE

	DECLARE	@Vendors							VARCHAR(250)		
	DECLARE @VendorsDescriptionEn				VARCHAR(MAX)		DECLARE @VendorsDescriptionAr			VARCHAR(MAX)

	DECLARE	@Projects							VARCHAR(250)		
	DECLARE @ProjectsDescriptionEn				VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)

	DECLARE	@Organizations						VARCHAR(250)		
	DECLARE @OrganizationsDescriptionEn			VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @RentAgreements						VARCHAR(250)
	DECLARE @RentAgreementsDescriptionEn		VARCHAR(MAX)		DECLARE @RentAgreementsDescriptionAr	VARCHAR(MAX)

	SELECT	@PeriodRangeID		= PeriodRangeID		, 
			@FromDate			= FromDate			, 
			@ToDate				= ToDate			,
			@Vendors			= Vendors			,
			@RentAgreements		= RentAgreements	,
			@Projects			= Projects			,
			@Organizations		= Organizations
		FROM FleetRentInvoicesDetailsRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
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

	--### @RentAgreements
	SELECT @ID AS ID , ID AS RentAgreementID , DescriptionEn , DescriptionAr INTO #RentAgreements
		FROM FleetRentAgreements
	WHERE ISNULL(@RentAgreements , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@RentAgreements , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@RentAgreements , '') = ''
	BEGIN
		SET	@RentAgreements				= NULL
		SET @RentAgreementsDescriptionEn	= 'All'
		SET @RentAgreementsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @RentAgreementsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #RentAgreements
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @RentAgreementsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #RentAgreements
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

	SELECT DISTINCT	InvoiceToDate					, VT.ID VendID									, VT.DescriptionEn		VendNameEn					, 
			VT.DescriptionAr	VendNameAr			,
			ET.ID				EmpID				, ET.FullNameEn									, ET.FullNameAr										, 
			ET.EntryNo								, ORG.ID				OrgID					, ORG.DescriptionEn		OrgDescriptionEn			, 
			ORG.DescriptionAr	OrgDescriptionAr	, P.Code				ProjectCode				,
			P.ID				ProjectID			, P.DescriptionEn		ProjectDescriptionEn	, P.DescriptionAr		ProjectDescriptionAr		, 
			V.ID				VehicleID			, VehicleBrandID								, VB.DescriptionEn		BrandDescriptionEn			, 
			VB.DescriptionAr	BrandDescriptionAr	, V.PlateNo										,
			VehicleModelID							, VM.DescriptionEn		ModelDescriptionEn		, VM.DescriptionAr		ModelDescriptionAr			,
			ET.WorkCityID		CityID				, C.DescriptionEn		CityDescriptionEn		, C.DescriptionAr		 CityDescriptionAr			,
			V.RentAgreementID						, D.ID					DriverID				,
			--ISNULL(RIT.NetTotalAfterTax,0) NetTotalAfterTax					--, ISNULL(DI.AllocationPercentage,0)	AllocationPercentage	, 
			(ISNULL(RITD.TotalAmount,0) * ISNULL(AllocationPercentage,0)) / 100 RentAmount 
			INTO #FleetRentInvoicesTemp
		FROM FleetRentInvoices							RI
			INNER JOIN FleetRentInvoicesTrans			RIT	 ON RI.ID				= RIT.InvoiceID
			INNER JOIN FleetRentInvoicesTransDetails	RITD ON RIT.ID				= RITD.InvoiceTransID
			INNER JOIN FleetVehicles					V	 ON RIT.VehicleID		= V.ID
			INNER JOIN FleetDrivers						D	 ON RIT.DriverID		= D.ID
			INNER JOIN HrEmpTable						ET	 ON D.EmpID				= ET.ID
			INNER JOIN VendTable						VT	 ON V.VendID			= VT.ID
			LEFT JOIN GenCities							C	 ON V.CityID			= C.ID
			INNER JOIN Dimensions						DI	 ON ET.ID				= DI.LinkedRecordID 
																				--AND DI.ProjectID	= RIT.ProjectID
																				AND DI.LinkedTable	= 'HrEmpTable'

			LEFT JOIN HrOrganizations			ORG	ON DI.OrgID				= ORG.ID
			INNER JOIN ProjectTable				P	ON DI.ProjectID			= P.ID
			LEFT JOIN FleetVehicleBrands		VB	ON V.VehicleBrandID		= VB.ID
			LEFT JOIN FleetVehicleModel			VM	ON V.VehicleModelID		= VM.ID
	WHERE(@Vendors							IS NULL
			OR RI.VendID					IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	   AND (@Organizations					IS NULL
			OR DI.OrgID						IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	   AND (@Projects						IS NULL
			OR DI.ProjectID					IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@RentAgreements					IS NULL
			OR V.RentAgreementID			IN (SELECT #RentAgreements.RentAgreementID	FROM #RentAgreements	WHERE ID = @ID))
	  AND InvoiceStatusID					= 'Posted'
	  AND V.VehicleStatusID					<> 'In Active'
	  AND RIT.RentContractStatusID			= 'Approved'
	  AND CONVERT(DATE , RITD.FromDate)		>= ISNULL(CONVERT(DATE , @FromDate	)	, RITD.FromDate)
	  AND CONVERT(DATE , RITD.ToDate)		<= ISNULL(CONVERT(DATE , @ToDate	)	, RITD.ToDate)	

	UPDATE FleetRentInvoicesDetailsRpt
		SET CompanyID						= @CompanyID						,
			Vendors							= @Vendors							,
			VendorDescriptionEn				= @VendorsDescriptionEn				,
			VendorDescriptionAr				= @VendorsDescriptionAr				,
			RentAgreements					= @RentAgreements					,
			RentAgreementDescriptionEn		= @RentAgreementsDescriptionEn		,
			RentAgreementDescriptionAr		= @RentAgreementsDescriptionEn		,
			Organizations					= @Organizations					,
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		,
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			Projects						= @Projects							,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			,
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			,
			FromDate						= @FromDate							,
			ToDate							= @ToDate		
	WHERE ID = @ID

	DELETE FROM FleetRentInvoicesDetailsTemp
		WHERE RptID = @ID

	INSERT INTO FleetRentInvoicesDetailsTemp
        (	CompanyID				, RptID							, RentAgreementID			, CityID				, 
			CityDescriptionEn		, CityDescriptionAr				, ProjectID					, ProjectCode			, 
			ProjectDescriptionEn	, ProjectDescriptionAr			, VehicleID					, 
			DriverID				, IqamaEntryNo					, DriverDescriptionEn		,  DriverDescriptionAr	, 
			VehicleBrandID			, VehicleBrandDescriptionEn		, VehicleBrandDescriptionAr	, 
			VehicleModelID			, VehicleModelDescriptionEn		, VehicleModelDescriptionAr	, 
			PlateNo					, VendID						, OrgID						, OrgDescriptionEn		,
			OrgDescriptionAr		, RentAmount
		)
	SELECT	@CompanyID				, @ID							, RentAgreementID			, CityID				,
			CityDescriptionEn		, CityDescriptionAr				, ProjectID					, ProjectCode			,
			ProjectDescriptionEn	, ProjectDescriptionAr			, VehicleID					,
			DriverID				, EntryNo						, FullNameEn				, FullNameAr			, 
			VehicleBrandID			, BrandDescriptionEn			, BrandDescriptionAr		,
			VehicleModelID			, ModelDescriptionEn			, ModelDescriptionAr		,
			PlateNo					, VendID						, OrgID						, OrgDescriptionEn		,
			OrgDescriptionAr		, SUM(RentAmount)
		FROM #FleetRentInvoicesTemp
	GROUP BY RentAgreementID		, CityID						,
			CityDescriptionEn		, CityDescriptionAr				, ProjectID					, ProjectCode			,
			ProjectDescriptionEn	, ProjectDescriptionAr			, VehicleID					,
			DriverID				, EntryNo						, FullNameEn				, FullNameAr			, 
			VehicleBrandID			, BrandDescriptionEn			, BrandDescriptionAr		,
			VehicleModelID			, ModelDescriptionEn			, ModelDescriptionAr		,
			PlateNo					, VendID						, OrgID						, OrgDescriptionEn		,
			OrgDescriptionAr		
	
END


-- SQL_STORED_PROCEDURE FleetRentInvoicesRpt_Create

CREATE PROCEDURE[dbo].[FleetRentInvoicesRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate							DATE

	DECLARE	@Vendors							VARCHAR(250)		
	DECLARE @VendorsDescriptionEn				VARCHAR(MAX)		DECLARE @VendorsDescriptionAr			VARCHAR(MAX)

	DECLARE	@Projects							VARCHAR(250)		
	DECLARE @ProjectsDescriptionEn				VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)

	DECLARE	@Organizations						VARCHAR(250)		
	DECLARE @OrganizationsDescriptionEn			VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @RentAgreements						VARCHAR(250)
	DECLARE @RentAgreementsDescriptionEn		VARCHAR(MAX)		DECLARE @RentAgreementsDescriptionAr	VARCHAR(MAX)

	SELECT	@PeriodRangeID		= PeriodRangeID		, 
			@FromDate			= FromDate			, 
			@ToDate				= ToDate			,
			@Vendors			= Vendors			,
			@RentAgreements		= RentAgreements	,
			@Projects			= Projects			,
			@Organizations		= Organizations
		FROM FleetRentInvoicesRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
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

	--### @RentAgreements
	SELECT @ID AS ID , ID AS RentAgreementID , DescriptionEn , DescriptionAr INTO #RentAgreements
		FROM FleetRentAgreements
	WHERE ISNULL(@RentAgreements , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@RentAgreements , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@RentAgreements , '') = ''
	BEGIN
		SET	@RentAgreements				= NULL
		SET @RentAgreementsDescriptionEn	= 'All'
		SET @RentAgreementsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @RentAgreementsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #RentAgreements
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @RentAgreementsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #RentAgreements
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

	SELECT DISTINCT	P.ID						ProjectID				, ORG.ID									,
			P.DescriptionEn						ProjectDescriptionEn	, P.DescriptionAr	ProjectDescriptionAr	, 
			V.RentAgreementID					RentAgreementID			, ET.ID				EmpID					,
			V.ID								NumberOfVehicles		, V.CityID			CityID					, 
			C.DescriptionEn						CityEn					, C.DescriptionAr	CityAr					,
			((ISNULL(DI.AllocationPercentage,0) * ISNULL(RITD.TotalAmount,0)) / 100 )	TotalAmount					,
			RITD.TotalAmount					Amount
			INTO #FleetRentInvoicesTemp
		FROM FleetRentInvoices							RI
			INNER JOIN FleetRentInvoicesTrans			RIT	 ON RI.ID				= RIT.InvoiceID
			INNER JOIN FleetRentInvoicesTransDetails	RITD ON RIT.ID				= RITD.InvoiceTransID
			INNER JOIN FleetVehicles					V	 ON RIT.VehicleID		= V.ID
			LEFT JOIN FleetDrivers						D	 ON RIT.DriverID		= D.ID
			INNER JOIN HrEmpTable						ET	 ON D.EmpID				= ET.ID
			LEFT JOIN VendTable							VT	 ON V.VendID			= VT.ID
			LEFT JOIN GenCities							C	 ON V.CityID			= C.ID
			LEFT JOIN Dimensions						DI	 ON ET.ID				= DI.LinkedRecordID
																						--AND DI.ProjectID	= V.ProjectID
																						AND DI.LinkedTable	= 'HrEmpTable'
			LEFT JOIN HrOrganizations					ORG	ON DI.OrgID				= ORG.ID
			INNER JOIN ProjectTable						P	ON DI.ProjectID			= P.ID
	WHERE(@Vendors								IS NULL
			OR RI.VendID						IN (SELECT #Vendors.VendID					FROM #Vendors			WHERE ID = @ID))
	   AND (@Organizations						IS NULL
			OR DI.OrgID							IN (SELECT #Organizations.OrgID				FROM #Organizations		WHERE ID = @ID))
	   AND (@Projects							IS NULL
			OR P.ID								IN (SELECT #Projects.ProjectID				FROM #Projects			WHERE ID = @ID))
	  AND (@RentAgreements						IS NULL
			OR V.RentAgreementID				IN (SELECT #RentAgreements.RentAgreementID	FROM #RentAgreements	WHERE ID = @ID))
	  AND InvoiceStatusID						= 'Posted'
	  AND RIT.RentContractStatusID				= 'Approved'
	  AND CONVERT(DATE , RITD.FromDate)			>= ISNULL(CONVERT(DATE , @FromDate	)	, RITD.FromDate)
	  AND CONVERT(DATE , RITD.ToDate)			<= ISNULL(CONVERT(DATE , @ToDate	)	, RITD.ToDate)	
	--GROUP BY P.ID					, ORG.ID									,
	--		P.DescriptionEn			, P.DescriptionAr	, 
	--		V.RentAgreementID		, ET.ID				,
	--		V.ID					, V.CityID			, 
	--		C.DescriptionEn			, C.DescriptionAr	

	UPDATE FleetRentInvoicesRpt
		SET CompanyID						= @CompanyID						,
			Vendors							= @Vendors							,
			VendorDescriptionEn				= @VendorsDescriptionEn				,
			VendorDescriptionAr				= @VendorsDescriptionAr				,
			RentAgreements					= @RentAgreements					,
			RentAgreementDescriptionEn		= @RentAgreementsDescriptionEn		,
			RentAgreementDescriptionAr		= @RentAgreementsDescriptionEn		,
			Organizations					= @Organizations					,
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		,
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			Projects						= @Projects							,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			,
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			,
			FromDate						= @FromDate							,
			ToDate							= @ToDate		
	WHERE ID = @ID

	DELETE FROM FleetRentInvoicesTemp
		WHERE RptID = @ID

	INSERT INTO FleetRentInvoicesTemp
        (	CompanyID				, RptID			, CityID				, CityDescriptionEn		, 
			CityDescriptionAr		, ProjectID		, ProjectDescriptionEn	, ProjectDescriptionAr	, 
			NumberOfVehicles		, TotalAmount	, TotalCityAmount
		)
	SELECT	@CompanyID				, @ID			, CityID				, CityEn				,
			CityAr					, ProjectID		, ProjectDescriptionEn	, ProjectDescriptionAr	,
			COUNT(NumberOfVehicles)	, SUM(Amount)	, SUM(TotalAmount)
		FROM #FleetRentInvoicesTemp	
	GROUP BY CityID				, CityEn		, 
			CityAr				, ProjectID		, ProjectDescriptionEn	, ProjectDescriptionAr	
			
	DROP TABLE #FleetRentInvoicesTemp

END


-- SQL_STORED_PROCEDURE FleetRentInvoicesTrans_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentInvoicesTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Amount										DECIMAL(18,6)		DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)		DECLARE @DiscountPerUnit					DECIMAL(18,6)
	DECLARE @DiscountTotal								DECIMAL(18,6)		DECLARE @DiscountTypeID						INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)		DECLARE @TaxAmount							DECIMAL(18,6)

	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)

	DECLARE	@ErrorMessage								VARCHAR(255)

	SELECT	@Amount					= ISNULL(Amount,0)				,
			@DiscountTotal			= DiscountTotal					, @DiscountTotal			= ISNULL(DiscountTotal	, 0)		, 
			@DiscountTotal			= ISNULL(DiscountTotal , 0)		, @DiscountPerUnit			= ISNULL(DiscountPerUnit, 0)		,
			@TaxAmount				= ISNULL(TaxAmount,0)			,
			@CurrencyID				= CurrencyID					, @DiscountPercentage		= DiscountPercentage				,
			@ExchangeRate			= ExchangeRate
		FROM FleetRentInvoicesTrans
	WHERE ID = @ID
	
	UPDATE FleetRentInvoicesTransDetails
		SET AmountPerday = TotalAmount / ActualDays
	WHERE InvoiceTransID	= @ID
	  AND AmountPerday		= 0
	  AND ActualDays		> 0

	SELECT @Amount = SUM(ISNULL(TotalAmount, 0))
		FROM FleetRentInvoicesTransDetails
	WHERE InvoiceTransID = @ID

	SET @Amount = DBO.Currency_GetRoundedValue(@Amount , @CurrencyID, -1)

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

	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)
	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate

	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

	IF @DiscountTotal > @Amount
	BEGIN
		
		SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

	UPDATE FleetRentInvoicesTrans
		SET Amount								= @Amount								,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
			DiscountPerUnit						= @DiscountPerUnit						,
			DiscountPercentage					= @DiscountPercentage					,
			TaxAmount							= 0
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE FleetRentRequest_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentRequest_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(50)			DECLARE	@RentRequestStatusID			VARCHAR(50)
	DECLARE @FleetRentRequestSeqID		INT					DECLARE @RentRequestDate				DATE	
				
	DECLARE	@TransID					INT					DECLARE @RentRequestVendorID			INT					
	DECLARE	@CountID					INT					DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	 @Code					 = Code					,
			 @RentRequestStatusID    = RentRequestStatusID	, 
			 @RentRequestDate		 = RentRequestDate
		FROM FleetRentRequest
	WHERE ID = @ID
	
	IF @RentRequestStatusID =  'Created'
	BEGIN
	--- Genrate code for rent contract -- 
		IF @Code = '****'
		BEGIN  
	
			SELECT @FleetRentRequestSeqID  =   FleetRentRequestSeqID
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetRentRequestSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Rent Request Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم طلب  عقود الايجار غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence	@FleetRentRequestSeqID		,
													@CompanyID					, @RentRequestDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE FleetRentRequest
				SET Code = @Code
			WHERE ID = @ID

		END

		UPDATE FRRV
			SET FRRV.RentRequestID = FRR.ID
			FROM FleetRentRequest FRR
				INNER JOIN FleetRentRequestVendors			FRRV	ON FRR.ID = FRRV.RentRequestID
				INNER JOIN FleetRentRequestVendorVehicles	FRRVV	ON FRRV.ID = FRRVV.RentRequestVendorID
		WHERE FRR.ID = @ID

		DECLARE FleetRentRequestVendors CURSOR FOR 
			SELECT ID
				FROM FleetRentRequestVendors
					WHERE RentRequestID = @ID

		OPEN FleetRentRequestVendors

		FETCH NEXT FROM FleetRentRequestVendors INTO @RentRequestVendorID

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			EXECUTE FleetRentRequestVendors_Create	NULL , @RentRequestVendorID  , @CompanyID  , @UserID  , @LanguageID

			FETCH NEXT FROM FleetRentRequestVendors INTO @RentRequestVendorID

		END

		CLOSE FleetRentRequestVendors
		DEALLOCATE FleetRentRequestVendors

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetRentRequest'	, @ID			, NULL			,
														NULL				, NULL			, NULL			,
														NULL				, NULL			, NULL			,
														@CompanyID			, @UserID		, @LanguageID

	END
	
END


-- SQL_STORED_PROCEDURE FleetRentRequest_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentRequest_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @VendID						INT					DECLARE	@RentRequestStatusID		VARCHAR(50)
	DECLARE	@DriverStatusID				VARCHAR(50)			DECLARE @FleetRentRequestSeqID		INT	
	DECLARE @ProjectID					INT					DECLARE @RentRequestDate			DATE				
	DECLARE @Code						VARCHAR(50)	
	DECLARE	@TransID					INT					DECLARE @DelivaryPeriod				VARCHAR(50)
	
	DECLARE @OrgID						INT					DECLARE @ApprovedVendorID			INT

	DECLARE @DescriptionEn				VARCHAR(255)		DECLARE @DescriptionAr				VARCHAR(255)
	DECLARE @CurrencyID					VARCHAR(4)
	DECLARE @RentAgreementID			INT					DECLARE @RequestVendorID			INT
	
	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@Code					= Code					,
			@RentRequestStatusID	= RentRequestStatusID	, 
			@RentRequestDate		= RentRequestDate		,
			@ApprovedVendorID		= ApprovedVendorID		, 
			@ProjectID				= ProjectID
	 FROM FleetRentRequest
	WHERE ID = @ID

	IF @RentRequestStatusID =  'Created'
	BEGIN

		IF @ApprovedVendorID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Kindly , select the Approved Vendor from the main  '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى تحديد المورد المعتمد من الصفحة الرئيسيه' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		ELSE
		BEGIN 
			
			SELECT	@RequestVendorID	= ID				, @VendID			= VendID			,
					@DescriptionEn		= DescriptionEn		, @DescriptionAr	= DescriptionAr		, 
					@DelivaryPeriod		= DelivaryPeriod
				FROM FleetRentRequestVendors
			WHERE RentRequestID = @ID
			  AND ID			= @ApprovedVendorID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM FleetRentRequestVendorVehicles 
			WHERE RentRequestVendorID = @RequestVendorID

			IF @TransCount = 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'There is no Vehicle in Vendors - Line : ' + CONVERT(VARCHAR(10) , @RequestVendorID)
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'There is no Vehicle in Vendors - Line : ' + CONVERT(VARCHAR(10) , @RequestVendorID)
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			SET @RentAgreementID = NULL

			SELECT @CurrencyID = CurrencyID
				FROM FleetRentRequestVendorVehicles
			WHERE RentRequestVendorID = @RequestVendorID
			
			IF @CurrencyID IS NULL
				SET @CurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

			INSERT INTO FleetRentAgreements
				(	CompanyID			, Code						, DescriptionEn				, DescriptionAr		,
					AgreementDate		, AgreementStatusID			, VendID					, PaymentMethodID	, 
					PaymentTermID		, ProjectID					, TotalQty					, TotalAmount		, 
					NetTotalAfterTax	, NetTotalBeforeDiscount	, CurrencyID				,
					DiscountTotal		, NetTotalAfterDiscount		, Note						, RentRequestID		, 
					CreatedUser			, CreatedDate				)
			VALUES 
				(	@CompanyID			, '****'					, @DescriptionEn			, @DescriptionAr	,
					GETDATE()			, 'Created'					, @VendID					, NULL				,
					NULL				, @ProjectID				, 0							, 0					,
					0					, 0							, @CurrencyID				,
					0					, 0							, ''						, @ID				,
					@UserID				, GETDATE()					)

			SET @RentAgreementID = SCOPE_IDENTITY()
			
			INSERT INTO FleetRentAgreementsVehicles
                (	CompanyID			, DescriptionEn					, DescriptionAr				, 
					VehicleSizeID		, FuelTypeID					, VehicleBrandID			, VehicleModelID						,
					VehicleColorID		, PeriodTypeID					, RentPeriod				, Qty									, 
					Amount				, CurrencyID					, TotalAmount				, TaxGroupID							, 
					TaxAmount			, NetTotalAfterTax				, NetTotalBeforeDiscount	, DiscountPerUnit						, 
					DiscountPercentage	, DiscountTotal					, NetTotalAfterDiscount		, MainCurrencyID						, 
					ExchangeRate		, MainCurrencyNetTotalAfterTax	, MainCurrencyAmount		, MainCurrencyNetTotalAfterDiscount		, 
					RentAgreementID		)
			SELECT  CompanyID			, DescriptionEn					, DescriptionAr				, 
					VehicleSizeID		, FuelTypeID					, VehicleBrandID			, VehicleModelID						,
					VehicleColorID		, PeriodTypeID					, RentPeriod				, Qty									, 
					Amount				, CurrencyID					, TotalAmount				, TaxGroupID							, 
					TaxAmount			, NetTotalAfterTax				, NetTotalBeforeDiscount	, DiscountPerUnit						, 
					DiscountPercentage	, DiscountTotal					, NetTotalAfterDiscount		, MainCurrencyID						, 
					ExchangeRate		, MainCurrencyNetTotalAfterTax	, MainCurrencyAmount		, MainCurrencyNetTotalAfterDiscount		, 
					@RentAgreementID
				FROM FleetRentRequestVendorVehicles
			WHERE RentRequestVendorID = @RequestVendorID

			EXECUTE FleetRentAgreements_Create NULL  , @RentAgreementID  , @CompanyID , @UserID , @LanguageID
		
			UPDATE FleetRentAgreements
				SET TotalQty	= (SELECT SUM(Qty)
									FROM FleetRentAgreementsVehicles
										WHERE RentAgreementID = @RentAgreementID )	,
					TotalAmount	= (SELECT SUM(TotalAmount)
									FROM FleetRentAgreementsVehicles
										WHERE RentAgreementID = @RentAgreementID )
			WHERE ID = @RentAgreementID

		END
		
		UPDATE FleetRentRequest
			SET RentRequestStatusID = 'Approved'
		WHERE ID = @ID

	END
	ELSE 
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'status must be Created '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة يجب ان تكون منشأه '
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE FleetRentRequestVendors_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetRentRequestVendors_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @RequestVendorID				INT					DECLARE @RentRequestID				INT	
	
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@RequestVendorID	= ID				,
			@RentRequestID		= RentRequestID
		FROM FleetRentRequestVendors
	WHERE ID = @ID
	
	DECLARE FleetRentRequestVendorVehicles CURSOR FOR 
		SELECT	ID
			FROM FleetRentRequestVendorVehicles
				WHERE RentRequestVendorID = @RequestVendorID

	OPEN FleetRentRequestVendorVehicles

	FETCH NEXT FROM FleetRentRequestVendorVehicles INTO @TransID

	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		UPDATE FleetRentRequestVendorVehicles
			SET RentRequestID = @RentRequestID
		WHERE ID = @TransID

		EXECUTE FleetRentRequestVendorVehicles_Create	NULL , @TransID  , @CompanyID  , @UserID  , @LanguageID

		FETCH NEXT FROM FleetRentRequestVendorVehicles INTO @TransID

	END

	CLOSE FleetRentRequestVendorVehicles
	DEALLOCATE FleetRentRequestVendorVehicles

END




-- SQL_STORED_PROCEDURE FleetRentRequestVendorVehicles_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetRentRequestVendorVehicles_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @RentAgreementID						INT					DECLARE @RentPeriod							INT					
	DECLARE @PeriodTypeID							VARCHAR(50)

	DECLARE	@Qty									INT					DECLARE	@Amount								DECIMAL(18,6)
	DECLARE @TaxAmount								DECIMAL(18,6)		DECLARE	@NetTotalAfterTax					DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount						DECIMAL(18,6)

	DECLARE	@ManualDiscount							BIT					DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE @DiscountTypeID							INT					DECLARE @ApprovedVendorID					INT	
	DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)		DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)
	DECLARE	@MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		DECLARE @DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@DiscountTotal							DECIMAL(18,6)		DECLARE @DiscountPercentage					DECIMAL(18,6)	
	
	DECLARE	@CurrencyID								VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)			
		
	DECLARE	@ErrorMessage							VARCHAR(255)

	SELECT	@PeriodTypeID		= PeriodTypeID					,
			@RentPeriod			= ISNULL(RentPeriod, 0)			, @Qty				= ISNULL(Qty, 0)				, 
			@Amount				= ISNULL(Amount, 0)				, @DiscountPerUnit	= ISNULL(DiscountPerUnit, 0)	,
			@DiscountPercentage	= ISNULL(DiscountPercentage, 0)	, @DiscountTotal	= ISNULL(DiscountTotal, 0)		,
			@CurrencyID			= CurrencyID					, @MainCurrencyID	= MainCurrencyID				, 
			@ExchangeRate		= ExchangeRate
		FROM FleetRentRequestVendorVehicles
	WHERE ID = @ID
	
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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , GETDATE())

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

	--### ### ### ### ### Currency ### ### ### ### ###
	UPDATE FleetRentRequestVendorVehicles
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate	
	WHERE ID = @ID

	IF @Amount <= 0
	BEGIN
		
		SET @Amount				= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET @DiscountPerUnit	= 0

	END
	
	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET	@DiscountPerUnit	= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount * @Qty * @RentPeriod
	SET @DiscountTotal			= 0

	--IF @DiscountTotal > 0
	--BEGIN
		
	--	SET	@DiscountPercentage	= 0

	--END
	--ELSE IF @DiscountPercentage > 0
	--BEGIN
		
	--	SET @DiscountPerUnit	= 0

	--END
	
	IF @Amount > 0 AND @Qty > 0
	BEGIN
		
		IF @DiscountPerUnit > 0
		BEGIN
		
			IF @DiscountPerUnit > @Amount OR @DiscountPerUnit < 0
				SET @DiscountPerUnit = 0

			SET @DiscountPercentage = @DiscountPerUnit * 100 / @Amount
			SET @DiscountTotal		= @DiscountPerUnit * @Qty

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
			SET @DiscountPerUnit	= @DiscountTotal		/ @Qty
		
		END
	END

	SET @Amount								= DBO.Currency_GetRoundedValue(@Amount					, @CurrencyID, -1)
	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)
	SET @DiscountPerUnit					= DBO.Currency_GetRoundedValue(@DiscountPerUnit			, @CurrencyID, -1)
	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)

	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal

	SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount		, @MainCurrencyID, -1)
	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate

	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount , @MainCurrencyID, -1)

	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
	END

	UPDATE FleetRentRequestVendorVehicles
		SET Amount								= @Amount								,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			TotalAmount							= @NetTotalBeforeDiscount				,
			DiscountTotal						= @DiscountTotal						,
			DiscountPerUnit						= @DiscountPerUnit						,
			DiscountPercentage					= @DiscountPercentage					,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			TaxAmount							= 0										,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE FleetTransactions_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransactions_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code										VARCHAR(50)

	DECLARE	@TransactionStatusID						VARCHAR(50)			DECLARE @FleetTransactionsSeqID				INT	
	DECLARE @TransactionDate							DATE				DECLARE @VendInvoiceNo						VARCHAR(50)	

	DECLARE @VehicleID									INT					DECLARE @DriverID							INT
	DECLARE @ActionTypeID								VARCHAR(50)			DECLARE @TransactionTypeID					VARCHAR(50)
	DECLARE @ResponsibilityTypeID						VARCHAR(50)			DECLARE @DeductionTypeID					INT
	DECLARE @VendID										INT

	DECLARE @AccountTypeID								VARCHAR(50)			DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID									INT

	DECLARE @EmpID										INT
	DECLARE @CashierID									INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser						INT					DECLARE @CashierEmpID						INT
	DECLARE @CashBookID									INT					DECLARE @CashBookStatusID					VARCHAR(50)

	DECLARE @Amount										DECIMAL(18,6)		DECLARE @MistakePercentage					DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount						DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)		DECLARE @DiscountPerUnit					DECIMAL(18,6)			
	DECLARE @DiscountTotal								DECIMAL(18,6)		DECLARE @DiscountTypeID						INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)
	
	DECLARE @TaxAmount									DECIMAL(18,6)
	
	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)

	DECLARE @CountID									INT					
	DECLARE @TransCount									INT					DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT	@Code					= Code							, @TransactionDate		= TransactionDate				, 
			@TransactionStatusID	= TransactionStatusID			, @VehicleID			= VehicleID						,
			@DriverID				= DriverID						, @ActionTypeID			= ActionTypeID					,
			@TransactionTypeID		= TransactionTypeID				, @ResponsibilityTypeID	= ResponsibilityTypeID			,
			@DeductionTypeID		= DeductionTypeID				, @MistakePercentage	= MistakePercentage				, 
			@AccountTypeID			= AccountTypeID					, @AccountCode			= AccountCode					,
			@AccountID				= AccountID						, @VendInvoiceNo		= VendInvoiceNo					,
			@Amount					= Amount						, @CurrencyID			= CurrencyID					,
			@DiscountPerUnit		= ISNULL(DiscountPerUnit, 0)	, @DiscountPercentage	= ISNULL(DiscountPercentage, 0)	, 
			@ExchangeRate			= ExchangeRate					, @MainCurrencyID		= MainCurrencyID				
		FROM FleetTransactions
	WHERE ID = @ID
	
	SELECT @EmpID = EmpID
		FROM FleetDrivers 
	WHERE ID = @DriverID

	SELECT @VendID = VendID 
		FROM FleetVehicles
	WHERE ID = @VehicleID

	IF @TransactionStatusID =  'Created'
	BEGIN
	--- Genrate code for The Transaction  -- 

		IF @Code = '****'
		BEGIN  
	
			SELECT @FleetTransactionsSeqID  =   FleetTransactionsSeqID
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetTransactionsSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Transactions Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم الحركات  غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END	

			EXECUTE SysSequences_GenerateSequence	@FleetTransactionsSeqID		,
													@CompanyID					, @TransactionDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			UPDATE FleetTransactions
				SET Code = @Code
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransactionDate)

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

		--### ### ### ### ### Currency ### ### ### ### ###
		UPDATE FleetTransactions
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE ID = @ID

		-- ### ### ### Account Type ### ### ### START
		IF @AccountTypeID IS NOT NULL
		BEGIN

			IF @AccountCode IS NULL
			BEGIN
								
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب المدين غير معرف'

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

			IF @AccountTypeID = 'Cashier'
			BEGIN
				
				IF (SELECT StatusID FROM Cashiers WHERE ID = @AccountID) <> 'Active'
				BEGIN
						
					
					SET @ErrorMessage = 'Cashier must be Active'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير يجب ان يكون فعال'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT @CashierMangaedByUser = MangaedByUser
					FROM Cashiers
				WHERE ID = @AccountID
								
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

			ELSE IF @AccountTypeID = 'Custody' 
			BEGIN

				IF (SELECT CustodyStatusID FROM CashCustodyTable WHERE ID = @AccountID) <> 'Paid'
				BEGIN
							
					
					SET @ErrorMessage = 'Custody must be Paid'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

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
		-- ### ### ### Account Type ### ### ### END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM FleetTransactions 
		WHERE VendID				= @VendID 
		  AND VendInvoiceNo			= @VendInvoiceNo
		  AND ActionTypeID			= @ActionTypeID
		  AND TransactionStatusID	<> 'Rejected'
		  AND ID					<> @ID
	
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
		
			SET @ErrorMessage = 'Vendor invoice number exist before for this vendor, cannot enter it twoice.' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم فاتورة المورد موجود من قبل لنفس المورد ولايمكن إدخاله مرة ثانية'	
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @Amount <= 0
		BEGIN	

			SET @Amount				= 0
			SET @DiscountTotal		= 0
			SET	@DiscountPercentage	= 0
			SET @DiscountPerUnit	= 0

		END

		SET @NetTotalBeforeDiscount	= @Amount 
		SET @DiscountTotal			= 0

		IF @DiscountPercentage > 0
		BEGIN
		
			SET @DiscountPerUnit	= 0

		END

		IF @Amount > 0 
		BEGIN
			IF @DiscountPerUnit > 0
			BEGIN
		
				IF @DiscountPerUnit > @NetTotalBeforeDiscount OR @DiscountPerUnit < 0
					SET @DiscountPerUnit = 0

				SET @DiscountPercentage = @DiscountPerUnit * 100 / @NetTotalBeforeDiscount
				SET @DiscountTotal		= @DiscountPerUnit 

			END
	
			ELSE IF @DiscountPercentage > 0
			BEGIN
				IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
					SET @DiscountPercentage = 0

				SET @DiscountPerUnit	= @NetTotalBeforeDiscount					* @DiscountPercentage / 100
				SET @DiscountTotal		= @NetTotalBeforeDiscount					* @DiscountPercentage / 100
			END

			ELSE IF @DiscountTotal > 0
			BEGIN
				IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
					SET @DiscountTotal = 0

				SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
				SET @DiscountPerUnit	= @DiscountTotal		
			END

		END

		SET @MainCurrencyAmount					= @Amount * @ExchangeRate
		SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

		SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)
		SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

		SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
		SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

		SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
		SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

		IF @DiscountTotal > @Amount
		BEGIN
			
			SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		UPDATE FleetTransactions
			SET VendID								= @VendID								,
				DiscountTotal						= @DiscountTotal						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				MainCurrencyAmount					= @MainCurrencyAmount					,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
				NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				NetTotalAfterTax					= @NetTotalAfterDiscount				,
				MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
				DiscountPerUnit						= @DiscountPerUnit						,
				DiscountPercentage					= @DiscountPercentage					,
				TaxAmount							= 0										,
				EmpID								= @EmpID
		WHERE ID = @ID

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetTransactions'	, @ID			, NULL			,
														NULL				, NULL			, NULL			,
														NULL				, NULL			, NULL			,
														@CompanyID			, @UserID		, @LanguageID
		
		SET @CountID = 0

		SELECT @CountID = COUNT(ID) 
			FROM FleetVehicleChickListTrans 
		WHERE TransactionID = @ID 

		IF ISNULL(@CountID,0) = 0 
		BEGIN

			INSERT INTO FleetVehicleChickListTrans
				(	CompanyID		, DescriptionEn	, DescriptionAr	, 
					Good			, Bad			, VehicleID		, 
					ContractID		, ReceiveID		, DeliveryID	, 
					ClosingID		, TransactionID	, Notes
				)
			SELECT	@CompanyID		, DescriptionEn	, DescriptionAr	, 
					0				, 0				, @VehicleID	, 
					NULL			, NULL			, NULL			, 
					NULL			, @ID			, ''
				 FROM FleetVehicleChickList

		END 

	END
	
END


-- SQL_STORED_PROCEDURE FleetTransactions_CreateVoucher


-- =============================================
-- Author:		<Samah,,Name>
-- Development:	<Ahmad,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransactions_CreateVoucher]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code							VARCHAR(50)
	DECLARE	@TransactionStatusID			VARCHAR(50)				DECLARE @FleetTransactionsSeqID					INT	
	DECLARE @VoucherDate					DATE					
	DECLARE @VehicleID						INT						DECLARE @DriverID								INT
	DECLARE @ActionTypeID					VARCHAR(50)				DECLARE @TransactionTypeID						VARCHAR(50)
	DECLARE @ResponsibilityTypeID			VARCHAR(50)				DECLARE @DeductionTypeID						INT
	DECLARE @VehicleTypeID					VARCHAR(50)				DECLARE @DriverEmpID							INT	
	
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode							VARCHAR(50)
	DECLARE @AccountID						INT						DECLARE @LedgerCompanyID						INT	

	DECLARE @CashierID						INT						DECLARE @CashierStatusID						VARCHAR(50)
	DECLARE @CashierMangaedByUser			INT						DECLARE @CashierEmpID							INT
	DECLARE @CashBookID						INT						DECLARE @CashBookStatusID						VARCHAR(50)

	DECLARE @CurrencyID_Bank				VARCHAR(4)				DECLARE @CurrencyControl						BIT

	DECLARE	@CustodyStatusID				VARCHAR(50)				DECLARE @CustodyEmpID							INT
	DECLARE	@Remaining						DECIMAL(18,9)			DECLARE	@AllowOverBalance						BIT

	DECLARE @Amount							DECIMAL(18,6)			
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage				DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)	
		
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID					VARCHAR(4)			

	DECLARE	@EmpCode						VARCHAR(50)				DECLARE	@EmpStatusID							VARCHAR(50)
	DECLARE @FullNameEn						VARCHAR(250)			DECLARE @FullNameAr								VARCHAR(250)	
	DECLARE	@PositionID						INT						DECLARE @EmpCompanyID							INT
	DECLARE	@ProjectID						INT

	DECLARE	@VendID							INT	
	DECLARE	@VendPostingProfileID			INT						DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate				DATE					DECLARE	@VendNameEn								VARCHAR(250)
	DECLARE	@VendNameAr						NVARCHAR(250)

	DECLARE @ID_Journal						INT						DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument				VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID					INT						DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID						VARCHAR(50)

	DECLARE @LedgerAccountID_OUT			INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @ID_Journal_Trans_Debit			INT						DECLARE @ID_Journal_Trans_Credit				INT

	DECLARE @VehicleStatusID				VARCHAR(50)				DECLARE @RentAgreementID						INT
	DECLARE @LastDriverID					INT						DECLARE @CurrentDriverID						INT
	DECLARE @LastDriverCode					VARCHAR(50)				DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo						VARCHAR(50)				DECLARE @LogDate								DATE
	DECLARE	@OrgID							INT						DECLARE	@ProjectID_V							INT


	DECLARE @DescriptionEn					VARCHAR(255)			DECLARE @DescriptionAr							VARCHAR(255)

	DECLARE @ReferenceTableName				VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate							DATE
	DECLARE @Note							VARCHAR(500)

	DECLARE @EmpCurrencyID					VARCHAR(4)				DECLARE	@ExchangeRate_Trans						DECIMAL(18,6)
	DECLARE @EmployeeAmount_Trans			DECIMAL(18,6)			DECLARE @EmpTransID								INT

	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@Code						= Code								, @VoucherDate							= TransactionDate								, 
			@TransactionStatusID		= TransactionStatusID				, @VehicleID							= VehicleID										,
			@DriverID					= DriverID							, @ActionTypeID							= ActionTypeID									,
			@DescriptionEn				= DescriptionEn						, @DescriptionAr						= DescriptionAr									,  
			@TransactionTypeID			= TransactionTypeID					, @ResponsibilityTypeID					= ResponsibilityTypeID							,
			@DeductionTypeID			= DeductionTypeID					, @MistakePercentage					= MistakePercentage								,
			@AccountTypeID				= AccountTypeID						, @AccountCode							= AccountCode									,
			@AccountID					= AccountID							,
			@Amount						= Amount							, @CurrencyID							= CurrencyID									,
			@NetTotalBeforeDiscount		= ISNULL(NetTotalBeforeDiscount,0)	,
			@NetTotalAfterDiscount		= ISNULL(NetTotalAfterDiscount,0)	, @NetTotalAfterTax						= ISNULL(NetTotalAfterTax,0)					,
			@TaxAmount					= ISNULL(TaxAmount,0)				, @MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	,
			@ExchangeRate				= ExchangeRate						, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
            @MainCurrencyID				= MainCurrencyID					,
			@VoucherID					= LedgerVoucherID					, @DriverEmpID							= EmpID	
		FROM FleetTransactions
	WHERE ID = @ID

	SELECT	@VehicleStatusID	= VehicleStatusID	, 
			@CurrentDriverID	= CurrentDriverID	, 
			@LastDriverID		= LastDriverID		,
			@RentAgreementID	= RentAgreementID	,
			@PlateNo			= PlateNo			,
			@ProjectID_V		= ProjectID			,
			@OrgID				= OrgID				,
			@VehicleTypeID		= VehicleTypeID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SELECT @CurrentDriverCode	= Code	
		FROM FleetDrivers
	WHERE ID = @DriverID

	--IF @DriverEmpID IS NULL
	--BEGIN 
		
	--	SELECT @DriverEmpID	= EmpID	
	--		FROM FleetDrivers
	--	WHERE ID = @LastDriverID

	--END 

	--SELECT @LastDriverCode = Code
	--	FROM FleetDrivers
	--WHERE ID = @LastDriverID

	SELECT	@EmpCode		= Code			, @EmpCompanyID		= EmpCompanyID	,
			@EmpStatusID	= EmpStatusID	, @EmpCurrencyID	= CurrencyID	,
			@FullNameEn		= FullNameEn	, @FullNameAr		= FullNameAr	,
			@ProjectID		= ProjectID		, @PositionID		= PositionID	
		FROM HrEmpTable
	WHERE ID = @DriverEmpID

	IF @TransactionStatusID =  'Requested'
	BEGIN
		
		IF @ActionTypeID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Action Type IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type IS NULL'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @ReferenceTableName		= 'FleetTransactions'
		SET @ReferenceTableRecordID	= @ID
		SET @CreatedUser			= @UserID
		SET @CreatedDate			= GETDATE()

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN

		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @Code
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			IF @ActionTypeID IN ('Deduct' , 'Expense') AND ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT
			END

		END
		ELSE 
		BEGIN
			
			EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
														@ReferenceTableName		, @ReferenceTableRecordID	,
														@CompanyID				, @UserID					,
														@LanguageID				, @ErrorMessage	OUTPUT

			UPDATE AccountJournals
				SET VoucherDate		= @VoucherDate			,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @ActionTypeID NOT IN ('Deduct','Expense','None')
		BEGIN
			
			SET @ErrorMessage = 'Action Type is not defined in Ledger Type'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ActionTypeID = 'Deduct' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			IF @ResponsibilityTypeID = 'Company'
			BEGIN
				
				SET @ErrorMessage = 'Responsibility Type Should be Driver'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Responsibility Type Should be Driver'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @ResponsibilityTypeID = 'Driver'
			BEGIN
				
				IF @DriverID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Please Enter The Driver'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Please Enter The Driver'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @DriverEmpID IS NULL
				BEGIN
			
					SET @ErrorMessage = 'Employee is not defined'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الموظف غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@EmpStatusID , '-') <> 'On Duty'
				BEGIN
			
					SET @ErrorMessage =  'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'حالة الموظف يجب أن يكون فى دوام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			IF @DeductionTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Deduction Type Is not defind' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاقتطاع غير معرف ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW  	@ID_Journal							, @VoucherID							,
			--														@ID_Journal_Trans		OUTPUT		, 0										,
			--														'Employee'							, @DriverEmpID							, 
			--														@NetTotalAfterDiscount				, 0										, 
			--														@MainCurrencyNetTotalAfterDiscount	, 0										, 
			--														@CurrencyID							, @ExchangeRate							,
			--														NULL								, NULL									,
			--														NULL								, 
			--														@DescriptionEn						, @DescriptionAr						, 
			--														NULL								, NULL									, 
			--														@DriverEmpID						, NULL									, 
			--														NULL								,
			--														NULL								, @DeductionTypeID						, 
			--														NULL								,
			--														0									, 0										,
			--														NULL								, 
			--														NULL								, NULL									,
			--														NULL								, NULL									, 
			--														NULL								, NULL									,
			--														NULL								, NULL									,
			--														NULL								,
			--														@ReferenceTableName					, @ReferenceTableRecordID				,
			--														''									,
			--														@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
			--														@EmpCompanyID						, @UserID								,
			--														@LanguageID							, @ErrorMessage					OUTPUT
				

			SET @EmpTransID = NULL
			
			EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						, 
																@DriverEmpID				, @VoucherDate						,
																@DescriptionEn				, @DescriptionAr					,
																NULL						, @DeductionTypeID					, 
																'Manual'					, @NetTotalAfterTax					, 
																@VoucherDate				, 1									,
																0							, 
																@NetTotalAfterTax			, 0									,
																@NetTotalAfterTax			,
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

		ELSE IF @ActionTypeID = 'Expense' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			SELECT @LedgerAccountID = TransLedgerAccountID	
				FROM FleetPostingProfile
			WHERE VehicleTypeID = @VehicleTypeID

			IF @LedgerAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Expense Ledger Account is not defined in Ledger Type'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المصاريف غير معرف في انواع الدفتر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @ResponsibilityTypeID = 'Driver'
			BEGIN
				
				SET @ErrorMessage = 'Responsibility Type Should be Company'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Responsibility Type Should be Company'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE AccountJournalTrans_CreateAutomatic		 0						, @ID_Journal					, @VoucherID		, 
															'Ledger'				, @LedgerAccountID				, 
															@NetTotalAfterDiscount	, 0								,
															0						, 0								, 
															@CurrencyID				, @ExchangeRate					,
															NULL					, NULL							, NULL				,
															@DescriptionAr			, @DescriptionEn				, 
															NULL					, NULL							, NULL				, 
															@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
															NULL					, @CompanyID					, 
															@UserID					, @LanguageID					, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

		END

		-- ##### Credit Transactions ##### START
		IF @ActionTypeID IN ('Deduct','Expense')
		BEGIN
			
			SET @LedgerCompanyID = @CompanyID

			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountCode IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountTypeID = 'Cashier'
			BEGIN
			
				SET @CashierStatusID		= NULL
				SET @CashierMangaedByUser	= NULL
				SET @CashierEmpID			= NULL

				SELECT	@CashierStatusID		= StatusID			,
						@CashierMangaedByUser	= MangaedByUser		,
						@LedgerCompanyID		= CashierCompanyID
					FROM Cashiers
				WHERE ID = @AccountID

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

			ELSE IF @AccountTypeID = 'Custody'
			BEGIN
				
				SET @CustodyStatusID	= NULL
				SET @Remaining			= 0
				SET @AllowOverBalance	= 0

				SELECT	@CustodyStatusID	= CustodyStatusID					,
						@CustodyEmpID		= EmpID								,
						@Remaining			= ISNULL(Remaining			, 0)	,
						@AllowOverBalance	= ISNULL(AllowOverBalance	, 0)
					FROM CashCustodyTable
				WHERE ID = @AccountID

				IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
				BEGIN

					SET @ErrorMessage = 'Custody must be Paid'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@Remaining , 0) < ISNULL(@NetTotalAfterTax , 0) AND @AllowOverBalance = 0
				BEGIN
						
					SET @ErrorMessage = 'Custody Remaining must be greater than or equal Receipt Amount'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المتبقي في العهده يجب ان يكون اكبر او مساوي للمبلغ المستلم'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
					
				END
				
				--EXECUTE CashCustodyTable_PaymentAutomatic	@AccountID					, @CustodyEmpID				, 
				--											@VoucherDate				, @NetTotalAfterTax			, 
				--											@DescriptionEn				, @DescriptionAr			,
				--											@CurrencyID					, @MainCurrencyID			, 
				--											@ExchangeRate				, NULL						,
				--											NULL						, NULL						,
				--											NULL						, NULL						, 
				--											NULL						, NULL						,
				--											NULL						, NULL						,
				--											@ReferenceTableName			, @ReferenceTableRecordID	, 
				--											@CompanyID					, @LanguageID				, 
				--											@ErrorMessage	OUTPUT	

			END
			
			ELSE IF @AccountTypeID = 'Bank'
			BEGIN

				SELECT	@LedgerCompanyID		= BankCompanyID	,
						@CurrencyID_Bank		= CurrencyID				,
						@CurrencyControl		= ISNULL(CurrencyControl, 0)
					FROM BankTable
				WHERE ID = @AccountID

				IF @CurrencyControl = 1 AND (@CurrencyID_Bank <> @CurrencyID)
				BEGIN
					
					SET @ErrorMessage =  ' Bank Currency Not Equal Violation Currency'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'عملة البنك لا تساوي عملة المخالفة '
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Bank' , 'Cashier' , 'Custody' , 'Customer' , 'Vendor' , 'Ledger')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Ledger, Bank, Cashier , Custody , Vendor or Customer'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون حسابات، بنك، كاشير، عهده، موردين او عملاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@AccountTypeID					, @AccountID							,
																	0								, @NetTotalAfterTax						,
																	0								, @MainCurrencyNetTotalAfterTax			,
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn					, @DescriptionAr						, 
																	@ProjectID						, NULL									, 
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
																	@LedgerCompanyID				, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT
			

				IF @AccountTypeID = 'Vendor'
				BEGIN
				
					EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
																		0								, @NetTotalAfterTax					,
																		0								, @MainCurrencyNetTotalAfterTax		,
																		@CurrencyID						, @ExchangeRate						,
																		@ID_Journal_Trans				, 								
																		@ReferenceTableName				, @ReferenceTableRecordID			,
																		'Journal Trans'					, @ID_Journal_Trans					,
																		NULL							, 0									, 
																		''								, 0									, 
																		@VoucherDate					, @VoucherDate						, 
																		0								, @LedgerCompanyID					,
																		@UserID							, @LanguageID
			
				END
				
				-- ### ### Intercompany ### ### START
				IF @CompanyID <> @LedgerCompanyID
				BEGIN
			
					EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
																	@CompanyID							, @LedgerCompanyID						, 
																	@NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax			,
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

			END

		END

		-- ##### Credit Transactions ##### END
		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetTransactions'		, @ID		, @ID_Journal	, 
														@VoucherID				, 'Created'	,
														NULL					, NULL		, NULL			,
														NULL					, NULL		, NULL			,
														@CompanyID				, @UserID	, @LanguageID 

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		END

		UPDATE FleetTransactions
			SET LedgerVoucherID	= @VoucherID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FleetTransactions_FinalApprove


-- =============================================
-- Author:		<Samah,,Name>
-- Development:	<Ahmad,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransactions_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code							VARCHAR(50)
	DECLARE	@TransactionStatusID			VARCHAR(50)				DECLARE @FleetTransactionsSeqID					INT	
	DECLARE @VoucherDate					DATE					
	DECLARE @VehicleID						INT						DECLARE @DriverID								INT
	DECLARE @ActionTypeID					VARCHAR(50)				DECLARE @TransactionTypeID						VARCHAR(50)
	DECLARE @ResponsibilityTypeID			VARCHAR(50)				DECLARE @DeductionTypeID						INT
	DECLARE @VehicleTypeID					VARCHAR(50)				DECLARE @DriverEmpID							INT	
	DECLARE @DriverCode						VARCHAR(50)
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode							VARCHAR(50)
	DECLARE @AccountID						INT						DECLARE @LedgerCompanyID						INT	

	DECLARE @CashierID						INT						DECLARE @CashierStatusID						VARCHAR(50)
	DECLARE @CashierMangaedByUser			INT						DECLARE @CashierEmpID							INT
	DECLARE @CashBookID						INT						DECLARE @CashBookStatusID						VARCHAR(50)

	DECLARE @CurrencyID_Bank				VARCHAR(4)				DECLARE @CurrencyControl						BIT

	DECLARE	@CustodyStatusID				VARCHAR(50)				DECLARE @CustodyEmpID							INT
	DECLARE	@Remaining						DECIMAL(18,9)			DECLARE	@AllowOverBalance						BIT

	DECLARE @Amount							DECIMAL(18,6)			
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage				DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)	
		
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID					VARCHAR(4)			

	DECLARE	@EmpCode						VARCHAR(50)				DECLARE	@EmpStatusID							VARCHAR(50)
	DECLARE @FullNameEn						VARCHAR(250)			DECLARE @FullNameAr								VARCHAR(250)	
	DECLARE	@PositionID						INT						DECLARE @EmpCompanyID							INT
	DECLARE	@ProjectID						INT

	DECLARE	@VendID							INT	
	DECLARE	@VendPostingProfileID			INT						DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate				DATE					DECLARE	@VendNameEn								VARCHAR(250)
	DECLARE	@VendNameAr						NVARCHAR(250)

	DECLARE @ID_Journal						INT						DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument				VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID					INT						DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID						VARCHAR(50)

	DECLARE @LedgerAccountID_OUT			INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @ID_Journal_Trans_Debit			INT						DECLARE @ID_Journal_Trans_Credit				INT

	DECLARE @VehicleStatusID				VARCHAR(50)				DECLARE @RentAgreementID						INT
	DECLARE @LastDriverID					INT						DECLARE @CurrentDriverID						INT
	DECLARE @LastDriverCode					VARCHAR(50)				DECLARE @CurrentDriverCode						VARCHAR(50)
	DECLARE @PlateNo						VARCHAR(50)				DECLARE @LogDate								DATE
	DECLARE	@OrgID							INT						DECLARE	@ProjectID_V							INT


	DECLARE @DescriptionEn					VARCHAR(255)			DECLARE @DescriptionAr							VARCHAR(255)

	DECLARE @ReferenceTableName				VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate							DATE
	DECLARE @Note							VARCHAR(500)

	DECLARE @EmpCurrencyID					VARCHAR(4)				DECLARE	@ExchangeRate_Trans						DECIMAL(18,6)
	DECLARE @EmployeeAmount_Trans			DECIMAL(18,6)			DECLARE @EmpTransID								INT

	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@Code						= Code								, @VoucherDate							= TransactionDate								, 
			@TransactionStatusID		= TransactionStatusID				, @VehicleID							= VehicleID										,
			@DriverID					= DriverID							, @ActionTypeID							= ActionTypeID									,
			@DescriptionEn				= DescriptionEn						, @DescriptionAr						= DescriptionAr									,  
			@TransactionTypeID			= TransactionTypeID					, @ResponsibilityTypeID					= ResponsibilityTypeID							,
			@DeductionTypeID			= DeductionTypeID					, @MistakePercentage					= MistakePercentage								,
			@AccountTypeID				= AccountTypeID						, @AccountCode							= AccountCode									,
			@AccountID					= AccountID							,
			@Amount						= Amount							, @CurrencyID							= CurrencyID									,
			@NetTotalBeforeDiscount		= ISNULL(NetTotalBeforeDiscount,0)	,
			@NetTotalAfterDiscount		= ISNULL(NetTotalAfterDiscount,0)	, @NetTotalAfterTax						= ISNULL(NetTotalAfterTax,0)					,
			@TaxAmount					= ISNULL(TaxAmount,0)				, @MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	,
			@ExchangeRate				= ExchangeRate						, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
            @MainCurrencyID				= MainCurrencyID					,
			@VoucherID					= LedgerVoucherID					, @DriverEmpID							= EmpID	
		FROM FleetTransactions
	WHERE ID = @ID

	SELECT	@VehicleStatusID	= VehicleStatusID	, 
			@CurrentDriverID	= CurrentDriverID	, 
			@LastDriverID		= LastDriverID		,
			@RentAgreementID	= RentAgreementID	,
			@PlateNo			= PlateNo			,
			@ProjectID_V		= ProjectID			,
			@OrgID				= OrgID				,
			@VehicleTypeID		= VehicleTypeID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SELECT  @DriverCode			= Code	
		FROM FleetDrivers
	WHERE ID = @DriverID

	SELECT @CurrentDriverCode	= Code
		FROM FleetDrivers
	WHERE ID = @CurrentDriverID

	SELECT @LastDriverCode = Code
		FROM FleetDrivers
	WHERE ID = @LastDriverID

	SELECT	@EmpCode		= Code			, @EmpCompanyID		= EmpCompanyID	,
			@EmpStatusID	= EmpStatusID	, @EmpCurrencyID	= CurrencyID	,
			@FullNameEn		= FullNameEn	, @FullNameAr		= FullNameAr	,
			@ProjectID		= ProjectID		, @PositionID		= PositionID	
		FROM HrEmpTable
	WHERE ID = @DriverEmpID

	IF @TransactionStatusID =  'Requested'
	BEGIN
		
		IF @ActionTypeID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Action Type IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type IS NULL'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN

		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @ReferenceTableName		= 'FleetTransactions'
		SET @ReferenceTableRecordID	= @ID
		SET @CreatedUser			= @UserID
		SET @CreatedDate			= GETDATE()

		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @Code
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			IF @ActionTypeID IN ('Deduct' , 'Expense') AND ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT
			END

		END
		ELSE 
		BEGIN
			
			EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
														@ReferenceTableName		, @ReferenceTableRecordID	,
														@CompanyID				, @UserID					,
														@LanguageID				, @ErrorMessage	OUTPUT

			UPDATE AccountJournals
				SET VoucherDate		= @VoucherDate			,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @ActionTypeID NOT IN ('Deduct','Expense','None')
		BEGIN
			
			SET @ErrorMessage = 'Action Type is not defined in Ledger Type'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ActionTypeID = 'Deduct' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			IF @ResponsibilityTypeID = 'Company'
			BEGIN
				
				SET @ErrorMessage = 'Responsibility Type Should be Driver'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Responsibility Type Should be Driver'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @ResponsibilityTypeID = 'Driver'
			BEGIN
				
				IF @DriverID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Please Enter The Driver'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Please Enter The Driver'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @DriverEmpID IS NULL
				BEGIN
			
					SET @ErrorMessage = 'Employee is not defined'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الموظف غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@EmpStatusID , '-') <> 'On Duty'
				BEGIN
			
					SET @ErrorMessage =  'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'حالة الموظف يجب أن يكون فى دوام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			IF @DeductionTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Deduction Type Is not defind' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاقتطاع غير معرف ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW  	@ID_Journal							, @VoucherID							,
			--														@ID_Journal_Trans		OUTPUT		, 0										,
			--														'Employee'							, @DriverEmpID							, 
			--														@NetTotalAfterDiscount				, 0										, 
			--														@MainCurrencyNetTotalAfterDiscount	, 0										, 
			--														@CurrencyID							, @ExchangeRate							,
			--														NULL								, NULL									,
			--														NULL								, 
			--														@DescriptionEn						, @DescriptionAr						, 
			--														NULL								, NULL									, 
			--														@DriverEmpID						, NULL									, 
			--														NULL								,
			--														NULL								, @DeductionTypeID						, 
			--														NULL								,
			--														0									, 0										,
			--														NULL								, 
			--														NULL								, NULL									,
			--														NULL								, NULL									, 
			--														NULL								, NULL									,
			--														NULL								, NULL									,
			--														NULL								,
			--														@ReferenceTableName					, @ReferenceTableRecordID				,
			--														''									,
			--														@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
			--														@EmpCompanyID						, @UserID								,
			--														@LanguageID							, @ErrorMessage					OUTPUT
				

			SET @EmpTransID = NULL
			
			EXECUTE HrEmpTransactions_CreateAutomatic 	@EmpTransID			OUTPUT	, '****'							, 
														@DriverEmpID				, @VoucherDate						,
														@DescriptionEn				, @DescriptionAr					,
														NULL						, @DeductionTypeID					, 
														'Manual'					, @NetTotalAfterTax					, 
														@VoucherDate				, 1									,
														0							, 
														@NetTotalAfterTax			, 0									,
														@NetTotalAfterTax			,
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

			EXECUTE FleetVehiclelogs_CreateAutomatic 
							@VehicleID			, @VehicleStatusID			, 
							@CurrentDriverID	, @LastDriverID				,
							@DescriptionEn		, @DescriptionAr			, 
							@LogDate			, @NetTotalAfterTax			,
							0					, 0							,
							@RentAgreementID	, @ProjectID_V				,
							@OrgID				, @PlateNo					,
							@CurrentDriverCode	, @LastDriverCode			,
							NULL				, NULL						,
							NULL				, NULL						,
							@CompanyID			, @UserID					,
							@LanguageID			, @ErrorMessage		OUTPUT

		END

		ELSE IF @ActionTypeID = 'Expense' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			SELECT @LedgerAccountID = TransLedgerAccountID	
				FROM FleetPostingProfile
			WHERE VehicleTypeID = @VehicleTypeID

			IF @LedgerAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Expense Ledger Account is not defined in Ledger Type'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المصاريف غير معرف في انواع الدفتر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @ResponsibilityTypeID = 'Driver'
			BEGIN
				
				SET @ErrorMessage = 'Responsibility Type Should be Company'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Responsibility Type Should be Company'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE AccountJournalTrans_CreateAutomatic		 0						, @ID_Journal					, @VoucherID		, 
															'Ledger'				, @LedgerAccountID				, 
															@NetTotalAfterDiscount	, 0								,
															0						, 0								, 
															@CurrencyID				, @ExchangeRate					,
															NULL					, NULL							, NULL				,
															@DescriptionAr			, @DescriptionEn				, 
															NULL					, NULL							, NULL				, 
															@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
															NULL					, @CompanyID					, 
															@UserID					, @LanguageID					, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			EXECUTE FleetVehiclelogs_CreateAutomatic 
					@VehicleID			, @VehicleStatusID			, 
					@CurrentDriverID	, @LastDriverID				,
					@DescriptionEn		, @DescriptionAr			, 
					@LogDate			, @NetTotalAfterTax			,
					0					, 0							,
					@RentAgreementID	, @ProjectID_V				,
					@OrgID				, @PlateNo					,
					@CurrentDriverCode	, @LastDriverCode			,
					NULL				, NULL						,
					NULL				, NULL						,
					@CompanyID			, @UserID					,
					@LanguageID			, @ErrorMessage		OUTPUT

		END

		-- ##### Credit Transactions ##### START
		IF @ActionTypeID IN ('Deduct','Expense')
		BEGIN
			
			SET @LedgerCompanyID = @CompanyID

			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountCode IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountTypeID = 'Cashier'
			BEGIN
			
				SET @CashierStatusID		= NULL
				SET @CashierMangaedByUser	= NULL
				SET @CashierEmpID			= NULL

				SELECT	@CashierStatusID		= StatusID			,
						@CashierMangaedByUser	= MangaedByUser		,
						@LedgerCompanyID		= CashierCompanyID
					FROM Cashiers
				WHERE ID = @AccountID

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

			ELSE IF @AccountTypeID = 'Custody'
			BEGIN
				
				SET @CustodyStatusID	= NULL
				SET @Remaining			= 0
				SET @AllowOverBalance	= 0

				SELECT	@CustodyStatusID	= CustodyStatusID					,
						@CustodyEmpID		= EmpID								,
						@Remaining			= ISNULL(Remaining			, 0)	,
						@AllowOverBalance	= ISNULL(AllowOverBalance	, 0)
					FROM CashCustodyTable
				WHERE ID = @AccountID

				IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
				BEGIN

					SET @ErrorMessage = 'Custody must be Paid'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@Remaining , 0) < ISNULL(@NetTotalAfterTax , 0) AND @AllowOverBalance = 0
				BEGIN
						
					SET @ErrorMessage = 'Custody Remaining must be greater than or equal Receipt Amount'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المتبقي في العهده يجب ان يكون اكبر او مساوي للمبلغ المستلم'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
					
				END
				
				EXECUTE CashCustodyTable_PaymentAutomatic	@AccountID					, @CustodyEmpID				, 
															@VoucherDate				, @NetTotalAfterTax			, 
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
			
			ELSE IF @AccountTypeID = 'Bank'
			BEGIN

				SELECT	@LedgerCompanyID		= BankCompanyID	,
						@CurrencyID_Bank		= CurrencyID				,
						@CurrencyControl		= ISNULL(CurrencyControl, 0)
					FROM BankTable
				WHERE ID = @AccountID

				IF @CurrencyControl = 1 AND (@CurrencyID_Bank <> @CurrencyID)
				BEGIN
					
					SET @ErrorMessage =  ' Bank Currency Not Equal Violation Currency'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'عملة البنك لا تساوي عملة المخالفة '
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Bank' , 'Cashier' , 'Custody' , 'Customer' , 'Vendor' , 'Ledger')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Ledger, Bank, Cashier , Custody , Vendor or Customer'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون حسابات، بنك، كاشير، عهده، موردين او عملاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@AccountTypeID					, @AccountID							,
																	0								, @NetTotalAfterTax						,
																	0								, @MainCurrencyNetTotalAfterTax			,
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn					, @DescriptionAr						, 
																	@ProjectID						, NULL									, 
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
																	@LedgerCompanyID				, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT
			

				IF @AccountTypeID = 'Vendor'
				BEGIN
				
					EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
																		0								, @NetTotalAfterTax					,
																		0								, @MainCurrencyNetTotalAfterTax		,
																		@CurrencyID						, @ExchangeRate						,
																		@ID_Journal_Trans				, 								
																		@ReferenceTableName				, @ReferenceTableRecordID			,
																		'Journal Trans'					, @ID_Journal_Trans					,
																		NULL							, 0									, 
																		''								, 0									, 
																		@VoucherDate					, @VoucherDate						, 
																		0								, @LedgerCompanyID					,
																		@UserID							, @LanguageID
			
				END
				
				-- ### ### Intercompany ### ### START
				IF @CompanyID <> @LedgerCompanyID
				BEGIN
			
					EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
																	@CompanyID							, @LedgerCompanyID						, 
																	@NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax			,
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

			END

		END

		-- ##### Credit Transactions ##### END
		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetTransactions'		, @ID		, @ID_Journal	, 
														@VoucherID				, 'Posted'	,
														NULL					, NULL		, NULL			,
														NULL					, NULL		, NULL			,
														@CompanyID				, @UserID	, @LanguageID 

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID
		END

		UPDATE FleetTransactions
			SET TransactionStatusID		= 'Posted'		,
				VendID					= @VendID		,
				LedgerVoucherID			= @VoucherID	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()		,
				EmpTransID				= @EmpTransID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FleetTransactions_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransactions_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransactionStatusID		VARCHAR(50)			DECLARE @TransactionDate				DATE				
	DECLARE @DriverID					INT	

	DECLARE @EmpID						INT
	
	DECLARE	@DimensionID				INT
	DECLARE	@ReferenceTableName_Dim		VARCHAR(250)		DECLARE @ReferenceTableRecordID_Dim		INT
	DECLARE	@ReferenceTableName			VARCHAR(250)		DECLARE @ReferenceTableRecordID			INT

	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@TransactionStatusID   = TransactionStatusID , 
			@TransactionDate	    = TransactionDate	,
			@DriverID				= DriverID			
		FROM FleetTransactions
	WHERE ID = @ID
	
	SELECT @EmpID = EmpID
		FROM FleetDrivers
	WHERE ID = @DriverID

	SET @ReferenceTableName			= 'FleetTransactions'
	SET @ReferenceTableRecordID		= @ID

	IF @TransactionStatusID =  'Created'
	BEGIN
		
		IF @EmpID IS NOT NULL
		BEGIN
			
			SET @ReferenceTableName_Dim		= 'HrEmpTable'
			SET @ReferenceTableRecordID_Dim	=  @EmpID

			DELETE Dimensions
				WHERE LinkedTable		= @ReferenceTableName
				  AND LinkedRecordID	= @ID 

			DELETE Dimensions
				WHERE ReferenceTableName		= @ReferenceTableName
				  AND ReferenceTableRecordID	= @ID 

			EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim	, @ReferenceTableRecordID_Dim	,
														NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
														1			, 1							,
														@CompanyID	, @UserID					, @LanguageID

		END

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
														0							, 0								,
														0							,
														0							, NULL							,
														0							, 0								,
														0							, 0								,
														NULL						, NULL							,
														NULL						,
														NULL						, 
														@ReferenceTableName			, @ReferenceTableRecordID		,
														1							, 1								,
														'FleetTransactions'			, @ID							,
														@ReferenceTableName			, @ReferenceTableRecordID		,
														@UserID						, NULL							,
														0							,
														@CompanyID					, @UserID						,
														@LanguageID					, @ErrorMessage	OUTPUT

		UPDATE FleetTransactions
			SET TransactionStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE FleetTransactions_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetTransactions_Reject

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransactions_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransactionStatusID			VARCHAR(50)

	DECLARE @ID_Journal						INT				DECLARE @VoucherID			VARCHAR(50)

	DECLARE @TransactionDate				DATE			DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@TransactionStatusID	= TransactionStatusID	, 
			@TransactionDate		= TransactionDate		,
			@VoucherID				= LedgerVoucherID
		FROM FleetTransactions
	WHERE ID = @ID
	
	IF @TransactionStatusID IN('Created','Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FleetTransactions'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FleetTransactions'
			  AND MainReferenceTableRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID


		UPDATE FleetTransactions
			SET TransactionStatusID = 'Rejected'	,
				PostedDate			= GETDATE()		,
				PostedUser			= @UserID 
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Created or Requested '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetTransactions_ReturnBeginStep

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetTransactions_ReturnBeginStep]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransactionStatusID	VARCHAR(50)		DECLARE @TransactionDate		DATE				
	
	DECLARE @ID_Journal				INT				DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	@TransactionStatusID	= TransactionStatusID	, 
			@TransactionDate		= TransactionDate		,
			@VoucherID				= LedgerVoucherID
		FROM FleetTransactions
	WHERE ID = @ID
	
	IF @TransactionStatusID =  'Requested'
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FleetTransactions'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT

		UPDATE FleetTransactions
			SET TransactionStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Should be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة يجب ان تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetTransporterContracts_Active
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransporterContracts_Active]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ContractID						INT					DECLARE	@ContractStatusID				VARCHAR(50)
	DECLARE	@VendID							INT

	DECLARE	@TransID						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@ContractID			= ID				,
			@VendID				= VendID			,
			@ContractStatusID	= ContractStatusID
		FROM FleetTransporterContracts 
	WHERE ID = @ID
	
	IF @ContractStatusID = 'InActive'
	BEGIN
		
		SET @TransID = NULL

		SELECT TOP 1 @TransID = ID
			FROM FleetTransporterContracts
		WHERE VendID			= @VendID
		  AND ContractStatusID	= 'Approved'
		  AND ID				<> @ID

		IF @TransID IS NOT NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is an Approved contract'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد عقد فعال للمورد'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		UPDATE FleetTransporterContracts
			SET	ContractStatusID = 'Approved'
		WHERE ID = @ContractID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage	= 'Status should be in InActive' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage	= ' الحاله يجب ان تكون غير فعال'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END



-- SQL_STORED_PROCEDURE FleetTransporterContracts_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransporterContracts_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransporterContractID			INT					DECLARE	@ContractCode					VARCHAR(50)
	DECLARE	@ContractStatusID				VARCHAR(50)			DECLARE @FleetTransporterContractSeqID	INT	
	DECLARE @ContractDate					DATE

	DECLARE @ValidUntil						DATE
	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)		DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)
	DECLARE	@DiscountTotal					DECIMAL(18,6)				
	
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@TransporterContractID	= ID			, @ContractStatusID		= ContractStatusID	, 
			@ContractCode			= Code			, @ContractDate			= ContractDate		,
			@ValidUntil				= ValidUntil
		FROM FleetTransporterContracts 
	WHERE ID = @ID
	
	IF @ValidUntil < @ContractDate
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'The Valid Until Date Must Be Greater Than Or Equal FleetTransporter Contract Date'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'تاريخ السماح لابد أن يكون أكبر من أو يساوى تاريخ العقد'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @ContractStatusID = 'Created'
	BEGIN
		
		IF @ContractCode = '****'
		BEGIN
					
			SELECT @FleetTransporterContractSeqID = FleetTransporterContractSeqID 
				FROM FleetParameter
			WHERE ID = 1
			
			IF @FleetTransporterContractSeqID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Transporter Contract Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد النقل غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@FleetTransporterContractSeqID			,
													@CompanyID				, @ContractDate	, 
													@ContractCode OUTPUT	, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			-- Update SalesContract
			UPDATE FleetTransporterContracts
				SET Code	= @ContractCode
			WHERE ID = @ID
						
		END

		-- Update FleetTransporterContractTrans 
		DECLARE FleetTransporterContractTrans CURSOR FOR 
			SELECT ID
				FROM FleetTransporterContractTrans
					WHERE TransporterContractID = @TransporterContractID
				
		OPEN FleetTransporterContractTrans 

		FETCH NEXT FROM FleetTransporterContractTrans INTO @TransID
		
		WHILE @@FETCH_STATUS = 0 
		BEGIN
					
			EXECUTE FleetTransporterContractTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
			FETCH NEXT FROM FleetTransporterContractTrans INTO @TransID

		END


		CLOSE FleetTransporterContractTrans 
		DEALLOCATE FleetTransporterContractTrans

		SELECT	@NetTotalBeforeDiscount = SUM(Amount)					--, 
		--		@NetTotalAfterDiscount	= SUM(NetTotalAfterDiscount	)	,
		--		@DiscountTotal			= SUM(DiscountTotal			)
			FROM FleetTransporterContractTrans
		WHERE TransporterContractID = @TransporterContractID
	
		IF ABS(@NetTotalBeforeDiscount)	< 0.001 SET @NetTotalBeforeDiscount = 0
		SET	@NetTotalBeforeDiscount		= CAST (@NetTotalBeforeDiscount AS NUMERIC(18,2))
	
		IF ABS(@NetTotalAfterDiscount)	< 0.001 SET @NetTotalAfterDiscount = 0
		SET	@NetTotalAfterDiscount		= CAST (@NetTotalAfterDiscount AS NUMERIC(18,2))
	
		IF ABS(@DiscountTotal)			< 0.001 SET @DiscountTotal = 0
		SET	@DiscountTotal				= CAST (@DiscountTotal AS NUMERIC(18,2))
	
		UPDATE FleetTransporterContracts
			SET	NetTotalBeforeDiscount 	= ISNULL(@NetTotalBeforeDiscount	, 0 ) , 
				NetTotalAfterDiscount	= ISNULL(@NetTotalAfterDiscount		, 0 ) , 
				DiscountTotal			= ISNULL(@DiscountTotal				, 0 ) 
		WHERE ID = @TransporterContractID

	END

	--ELSE IF(@ContractStatusID = 'Approved') 
	--BEGIN
	--	IF (ISNULL((SELECT COUNT(ID) FROM FleetTransporterContractTrans 
	--					WHERE PurchContractID = @TransporterContractID) , 0 )) = 0
	--	BEGIN

	--		IF @LanguageID = 1
	--			SET @ErrorMessage = 'There is no transaction' 	
	--		ELSE IF @LanguageID = 2
	--			SET @ErrorMessage = 'لا يوجد حركات'

	--		RAISERROR (@ErrorMessage,18, 1)
	--		RETURN

	--	END
	--END

END


-- SQL_STORED_PROCEDURE FleetTransporterContracts_FinalApprove
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransporterContracts_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ContractID						INT					DECLARE	@ContractCode					VARCHAR(50)
	DECLARE	@ContractStatusID				VARCHAR(50)			DECLARE @ContractDate					DATE
	DECLARE	@TransporterID							INT

	DECLARE @ValidUntil						DATE
	
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@ContractID				= ID			, @ContractStatusID		= ContractStatusID	, 
			@ContractCode			= Code			, @ContractDate			= ContractDate		,
			@ValidUntil				= ValidUntil	, @TransporterID		= TransporterID
		FROM FleetTransporterContracts 
	WHERE ID = @ID
	
	IF(@ContractStatusID = 'Created') 
	BEGIN
		
		IF @ValidUntil < @ContractDate
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'The Valid Until Date Must Be Greater Than Or Equal Purchase Contract Date'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ السماح لابد أن يكون أكبر من أو يساوى تاريخ العقد'
		
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		-- VALIDATE IF SAME VENDOR  AND PRODUCT ALREADY EXIST IN ANOTHER APPROVED CONTRACT

		SET @TransID = NULL

		SELECT TOP 1 @TransID = ID
			FROM FleetTransporterContracts
		WHERE TransporterID		= @TransporterID
		  AND ContractStatusID	= 'Approved'

		IF @TransID IS NOT NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is an Approved contract'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد عقد فعال'
		
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		UPDATE FleetTransporterContracts
			SET	ContractStatusID = 'Approved'
		WHERE ID = @ContractID
	END
END



-- SQL_STORED_PROCEDURE FleetTransporterContracts_InActive
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransporterContracts_InActive]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ContractID						INT					DECLARE	@ContractStatusID				VARCHAR(50)
	DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@ContractID			= ID				,
			@ContractStatusID	= ContractStatusID
		FROM FleetTransporterContracts 
	WHERE ID = @ID
	
	IF @ContractStatusID = 'Approved'
	BEGIN
		
		UPDATE FleetTransporterContracts
			SET	ContractStatusID = 'InActive'
		WHERE ID = @ContractID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage	= 'Status should be in Approved' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage	= ' الحاله يجب ان تكون معتمده'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FleetTransporterContractTrans_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetTransporterContractTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TransporterContractID			INT						--DECLARE @PurchOrderDate						DATE
	DECLARE @ProductID						INT						DECLARE @ProductGroupID						INT
	
	DECLARE	@Amount							DECIMAL(18,6)			
	
	DECLARE	@DiscountTotal					DECIMAL(18,6)			DECLARE @DiscountPerUnit					DECIMAL(18,6)			
	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)
	
	DECLARE	@Factor							DECIMAL(18,6)
	DECLARE	@MainUOMQty						DECIMAL(18,6)			DECLARE	@MainUOMID							INT
	DECLARE	@MainUOMAmount					DECIMAL(18,6)			DECLARE	@MainUOMConversion					DECIMAL(18,6)
	
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)
	
	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT	@TransporterContractID	= TransporterContractID	,
			@ProductID			= ProductID		, @CurrencyID	= CurrencyID ,
			@MainUOMQty				= MainUOMQty			, @MainUOMID			= MainUOMID		, @Amount		= Amount
			--	 , 
			--@DiscountPerUnit		= DiscountPerUnit
		FROM FleetTransporterContractTrans
	WHERE ID = @ID

	SET @MainUOMID = DBO.InvProduct_GetMainUOM(@ProductID)
	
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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , GETDATE())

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

	IF(ISNULL(@MainUOMQty , -1 ) < 0)
	BEGIN
		SET @MainUOMQty = 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPerUnit	= 0
	END
	
	IF @Amount = 0 OR @MainUOMQty = 0
	BEGIN
		SET @DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
	END
	
	IF @DiscountPerUnit IS NOT NULL
	BEGIN
		
		IF @DiscountPerUnit > @Amount OR @DiscountPerUnit < 0
			SET @DiscountPerUnit = 0

		SET @DiscountTotal		= @DiscountPerUnit * @MainUOMQty

	END
	ELSE IF @DiscountTotal IS NOT NULL
	BEGIN
		IF @DiscountTotal > (@Amount * @MainUOMQty) OR @DiscountTotal < 0
			SET @DiscountTotal = 0

		SET @DiscountPerUnit	= @DiscountTotal / @MainUOMQty
	END
		
	IF(ISNULL(@DiscountTotal , - 1 ) < 0)
	BEGIN
		SET @DiscountTotal = 0
	END
	
	SET @NetTotalBeforeDiscount				=	@Amount * @MainUOMQty
	SET @NetTotalAfterDiscount				=	@NetTotalBeforeDiscount - @DiscountTotal
	
	IF(@MainUOMID = @MainUOMID)
	BEGIN
		SET @MainUOMConversion	= 1
		SET @MainUOMQty			= @MainUOMQty
		SET @MainUOMAmount		= @Amount
	END
	ELSE IF(@MainUOMID <> @MainUOMID)
	BEGIN
		SELECT @Factor = Factor 
			FROM InvUOMConversion
		WHERE UOMIDFrom = @MainUOMID 
		  AND UOMIDTO	= @MainUOMID
		
		IF ISNULL(@Factor , 0 ) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'The Factor IS NULL Or Zero For Product : ' + CONVERT(VARCHAR(30) , @ProductID )
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' قيمة المُعامل غير موجودة أو تساوى الصفر للمنتج : ' + CONVERT(VARCHAR(30) , @ProductID )

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		
		SET @MainUOMConversion	= @Factor
				 
		SET @MainUOMQty			= @MainUOMQty		* @MainUOMConversion
		SET @MainUOMAmount		= @Amount	/ @MainUOMConversion
	END
	
	
	IF ABS(@MainUOMQty)						< 0.001 SET @MainUOMQty = 0
	SET	@MainUOMQty							= CAST (@MainUOMQty AS NUMERIC(18,2))
	
	IF ABS(@Amount)						< 0.001 SET @Amount = 0
	SET	@Amount							= CAST (@Amount AS NUMERIC(18,6))
	
	IF ABS(@DiscountPerUnit)			< 0.001 SET @DiscountPerUnit = 0
	SET	@DiscountPerUnit				= CAST (@DiscountPerUnit AS NUMERIC(18,6))
	
	IF ABS(@DiscountTotal)				< 0.001 SET @DiscountTotal = 0
	SET	@DiscountTotal					= CAST (@DiscountTotal AS NUMERIC(18,2))
	
	IF ABS(@NetTotalBeforeDiscount)		< 0.001 SET @NetTotalBeforeDiscount = 0
	SET	@NetTotalBeforeDiscount			= CAST (@NetTotalBeforeDiscount AS NUMERIC(18,2))
	
	IF ABS(@NetTotalAfterDiscount)		< 0.001 SET @NetTotalAfterDiscount = 0
	SET	@NetTotalAfterDiscount			= CAST (@NetTotalAfterDiscount AS NUMERIC(18,2))
	
	IF ABS(@MainUOMConversion)			< 0.001 SET @MainUOMConversion = 0
	SET	@MainUOMConversion				= CAST (@MainUOMConversion AS NUMERIC(18,6))
	
	IF ABS(@MainUOMQty)					< 0.001 SET @MainUOMQty = 0
	SET	@MainUOMQty						= CAST (@MainUOMQty AS NUMERIC(18,2))
	
	IF ABS(@MainUOMAmount)				< 0.001 SET @MainUOMAmount = 0
	SET	@MainUOMAmount					= CAST (@MainUOMAmount AS NUMERIC(18,6))
	
	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Discount Total Must Be Less Or Equal Net Total Before Discount - Line '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الإجمالى قبل الخصم فى الصف : '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	UPDATE FleetTransporterContractTrans
		SET Amount					= @Amount					,
			--MainUOMQty			= @MainUOMQty				,
			--DiscountPerUnit		= @DiscountPerUnit			, 
			--DiscountTotal			= @DiscountTotal			,
			--NetTotalBeforeDiscount= @NetTotalBeforeDiscount	,
			--NetTotalAfterDiscount	= @NetTotalAfterDiscount	,
			--MainUOMConversion		= @MainUOMConversion		,
			MainUOMID				= @MainUOMID				,
			MainUOMQty				= @MainUOMQty				--,
			--MainUOMAmount			= @MainUOMAmount			,
			--MainCurrencyID		= @MainCurrencyID			,
			--ExchangeRate			= @ExchangeRate
	WHERE ID = @ID
END



-- SQL_STORED_PROCEDURE FleetVehicleDeliveries_Create




-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleDeliveries_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@DeliveryStatusID			VARCHAR(50)			DECLARE @VehicleRequestID		INT
	DECLARE @DeliveryDate				DATE				DECLARE @DriverID				INT
	DECLARE @VehicleID					INT					DECLARE @VehicleTypeID			VARCHAR(50)

	DECLARE @VehicleStatusID			VARCHAR(50)			DECLARE @LastDriverID			INT

	DECLARE @CountID					INT					DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	@DeliveryStatusID		= DeliveryStatusID	, @DeliveryDate		= DeliveryDate		,
			@VehicleRequestID		= VehicleRequestID	, @DriverID			= DriverID			,
			@VehicleID				= VehicleID			, @VehicleTypeID	= VehicleTypeID
		FROM FleetVehicleDeliveries
	WHERE ID = @ID
	
	IF @DeliveryStatusID =  'Created'
	BEGIN 

	--- Insert  check list TO check vehicle status  --- 
	---1: Insert just one time  
		
		SELECT	@VehicleStatusID	= VehicleStatusID ,
				@LastDriverID		= LastDriverID
			FROM FleetVehicles
		WHERE ID = @VehicleID

		IF @VehicleStatusID = 'In Active'
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'The selected vehicle is in active'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'المركبة المختاره غير فعاله ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @CountID = 0

		SELECT @CountID = COUNT(ID) 
			FROM FleetVehicleChickListTrans 
		WHERE DeliveryID = @ID 

		IF ISNULL(@CountID,0) = 0 
		BEGIN

			INSERT INTO FleetVehicleChickListTrans
				(	CompanyID		, DescriptionEn	, DescriptionAr	, 
					Good			, Bad			, VehicleID		, 
					ContractID		, ReceiveID		, DeliveryID	, 
					ClosingID		, TransactionID	, Notes
				)
			SELECT	@CompanyID		, DescriptionEn	, DescriptionAr	, 
					0				, 0				, @VehicleID	, 
					NULL			, NULL			, @ID			, 
					NULL			, NULL			, ''
				 FROM FleetVehicleChickList

		END 

		 UPDATE FleetVehicleDeliveries
		 	SET LastDriverID		= @LastDriverID			,
				DeliveryStatusID	=  'Under Checking'
		 WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleDeliveries_FinalApprove
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleDeliveries_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@DeliveryStatusID			VARCHAR(50)			DECLARE @VehicleRequestID		INT
	DECLARE @DeliveryDate				DATE				DECLARE @DriverID				INT
	DECLARE @VehicleID					INT					DECLARE @VehicleTypeID			VARCHAR(50)

	DECLARE @VehicleStatusID			VARCHAR(50)			DECLARE @LastDriverID			INT
	DECLARE @EmpID						INT					DECLARE @CurrentDriverID		INT
	DECLARE @ProjectID					INT					DECLARE @OrgID					INT

	DECLARE @DescriptionEn				VARCHAR(50)			DECLARE @DescriptionAr			VARCHAR(50)
	DECLARE @LogDate					DATE				DECLARE @RentAgreementID		INT
	DECLARE @LastDriverCode				VARCHAR(50)			DECLARE @CurrentDriverCode		VARCHAR(50)
	DECLARE @PlateNo					VARCHAR(50)	

	DECLARE @CountryID					VARCHAR(50)			DECLARE @CityID					INT
	DECLARE @TicketID					INT					DECLARE @TicketNote				NVARCHAR(250)
	DECLARE @DriverNameAr				VARCHAR(50)

	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@DeliveryStatusID		= DeliveryStatusID	, @DeliveryDate		= DeliveryDate		,
			@VehicleRequestID		= VehicleRequestID	, @DriverID			= DriverID			,
			@VehicleID				= VehicleID			, @VehicleTypeID	= VehicleTypeID		,
			@VehicleRequestID		= VehicleRequestID	, @LastDriverID		= LastDriverID		,
			@DescriptionEn			= DescriptionEn		, @DescriptionAr	= DescriptionAr		,
			@ProjectID				= ProjectID			, @OrgID			= OrgID				,
			@CountryID				= CountryID			, @CityID			= CityID
		FROM FleetVehicleDeliveries
	WHERE ID = @ID

	SET @LogDate	= GETDATE()

	IF @DeliveryStatusID =  'Under Checking'
	BEGIN
		
		SELECT @DriverNameAr = DescriptionAr  
			FROM FleetDrivers 
		WHERE ID = @DriverID

		SET @TicketNote = 'تسليم مركبة للموظف '+ '' + @DriverNameAr
		SET @TicketID = NULL 
		
		INSERT INTO GenTickets
            (	CompanyID			, TicketSourceID		, TicketStatusID		, TicketTypeID			, 
				DescriptionEn		, DescriptionAr			, TicketPriorityID		, DueDate				, 
				EstimatedHours		, ProjectID				, OnBehalfOfEmpID		, OnBehalfOfCustID		, 
				CCOrganizaions		, CCEmployees			, AssignedToOrgs		, AssignedToUsers		, 
				TicketActionTypeID	, ReAssignedToUsers		, TicketNote			, FeedbackNote			, 
				ReferenceMenuID		, ReferenceRecordID		, CreatedUser			, CreatedDate			, 
				TechnicalNote		, TrioProjectCode		, TrioTicketStatus
			)
		VALUES  
			(	@CompanyID			, 'Trio'				, 'Created'				, 1						, 
				@DescriptionEn		, @DescriptionAr		, ''					, NULL					, 
				NULL				, @ProjectID			, NULL					, NULL					, 
				NULL				, NULL					, NULL					, NULL					, 
				NULL				, NULL					, @TicketNote			, NULL					, 
				@MenuID				, @ID					, @UserID				, GETDATE()				, 
				NULL				, NULL					, NULL
			)

		SET @TicketID = SCOPE_IDENTITY()

		EXECUTE GenTicket_Create NULL, @TicketID , @CompanyID , @UserID , @LanguageID 

		 UPDATE FleetVehicles
		 	SET LastDriverID = CurrentDriverID		
		 WHERE ID = @VehicleID 

		 UPDATE FleetVehicles
		 	SET CurrentDriverID		= @DriverID		,
				VehicleStatusID		= 'Delivered'	,
				LastDriverID		= @LastDriverID	,
				ProjectID			= @ProjectID	,
				OrgID				= @OrgID		,
				CountryID			= @CountryID	,
				CityID				= @CityID
		 WHERE ID = @VehicleID 

		SELECT	@VehicleStatusID	= VehicleStatusID	, 
				@CurrentDriverID	= CurrentDriverID	, 
				@LastDriverID		= LastDriverID		,
				@PlateNo			= PlateNo
			FROM FleetVehicles
		WHERE ID = @VehicleID

		SELECT @LastDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @LastDriverID

		SELECT @CurrentDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @CurrentDriverID

		EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, 0							,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT


		 UPDATE FleetVehicleRequest
				SET VehicleDeliveryID = @ID
			WHERE ID = @VehicleRequestID

		 UPDATE FleetVehicleDeliveries
		 	SET DeliveryStatusID =  'Approved'
		 WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleDeliveries_Reject




-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleDeliveries_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @VendID						INT					DECLARE	@RentContractStatusID					VARCHAR(50)
	DECLARE	@DeliveryStatusID			VARCHAR(50)			DECLARE @FleetRentContractSeqID					INT	
	DECLARE @DeliveryDate				DATE				DECLARE	@ErrorMessage							VARCHAR(255)
	DECLARE @DescriptionEn				VARCHAR(255)		DECLARE @Code									VARCHAR(50)	
	DECLARE	@TransID					INT					DECLARE @OriginalVehicleID						INT
	DECLARE @DescriptionAr				VARCHAR(255)		DECLARE @LastDriverID							INT
	DECLARE @VehicleID					INT
	
	SELECT	@DeliveryStatusID		 = DeliveryStatusID , 
			@DeliveryDate		     = DeliveryDate
		FROM FleetVehicleDeliveries
	WHERE ID = @ID
	
	IF @DeliveryStatusID =  'Under Checking'
	BEGIN
			
		 UPDATE FleetVehicleDeliveries
		 	SET DeliveryStatusID =  'Reject'
		 WHERE ID = @ID
	

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleDeliveries_Return




-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleDeliveries_Return]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @VendID						INT					DECLARE	@RentContractStatusID					VARCHAR(50)
	DECLARE	@DeliveryStatusID			VARCHAR(50)			DECLARE @FleetRentContractSeqID					INT	
	DECLARE @DeliveryDate				DATE				DECLARE	@ErrorMessage							VARCHAR(255)
	DECLARE @DescriptionEn				VARCHAR(255)		DECLARE @Code									VARCHAR(50)	
	DECLARE	@TransID					INT					DECLARE @OriginalVehicleID						INT
	DECLARE @DescriptionAr				VARCHAR(255)		DECLARE @LastDriverID							INT
	DECLARE @VehicleID					INT
	
	SELECT	@DeliveryStatusID		 = DeliveryStatusID , 
			@DeliveryDate		     = DeliveryDate
		FROM FleetVehicleDeliveries
	WHERE ID = @ID
	
	IF @DeliveryStatusID =  'Under Checking'
	BEGIN
			
		 UPDATE FleetVehicleDeliveries
		 	SET DeliveryStatusID =  'Created'
		 WHERE ID = @ID
	

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleDeliveries_Revoke
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleDeliveries_Revoke]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@DeliveryStatusID			VARCHAR(50)			DECLARE @VehicleRequestID		INT
	DECLARE @DeliveryDate				DATE				DECLARE @DriverID				INT
	DECLARE @VehicleID					INT					DECLARE @VehicleTypeID			VARCHAR(50)

	DECLARE @VehicleStatusID			VARCHAR(50)			DECLARE @LastDriverID			INT
	DECLARE @EmpID						INT					DECLARE @CurrentDriverID		INT
	DECLARE @ProjectID					INT					DECLARE @OrgID					INT
	DECLARE @LastDriverCode				VARCHAR(50)			DECLARE @CurrentDriverCode		VARCHAR(50)
	DECLARE @PlateNo					VARCHAR(50)	

	DECLARE @DescriptionEn				VARCHAR(50)			DECLARE @DescriptionAr			VARCHAR(50)
	DECLARE @LogDate					DATE				DECLARE @RentAgreementID		INT

	DECLARE @CountryID					VARCHAR(50)			DECLARE @CityID					INT
	DECLARE @TicketID					INT					DECLARE @TicketNote				NVARCHAR(250)
	DECLARE @DriverNameAr				VARCHAR(50)
	DECLARE @TransCount					INT
	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@DeliveryStatusID		= DeliveryStatusID	, @DeliveryDate		= DeliveryDate		,
			@VehicleRequestID		= VehicleRequestID	, @DriverID			= DriverID			,
			@VehicleID				= VehicleID			, @VehicleTypeID	= VehicleTypeID		,
			@LastDriverID			= LastDriverID		,
			@DescriptionEn			= DescriptionEn		, @DescriptionAr	= DescriptionAr		,
			@ProjectID				= ProjectID			, @OrgID			= OrgID				,
			@CountryID				= CountryID			, @CityID			= CityID
		FROM FleetVehicleDeliveries
	WHERE ID = @ID

	SET @LogDate	= GETDATE()

	IF @DeliveryStatusID =  'Approved'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM GenTickets 
		WHERE ReferenceMenuID	= @MenuID 
		  AND ReferenceRecordID = @ID 
		  AND TicketStatusID	<> 'Created'

		IF ISNULL(@TransCount ,0) > 0
		BEGIN

			SET @ErrorMessage = 'Gen Tickets status must be Created '
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'Gen Tickets status must be Created' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE FROM GenTickets 
			WHERE ReferenceMenuID	= @MenuID 
			  AND ReferenceRecordID = @ID 

		 UPDATE FleetVehicles
		 	SET CurrentDriverID		= NULL			,
				VehicleStatusID		= 'Delivered'	,
				LastDriverID		= @LastDriverID	,
				ProjectID			= NULL			,
				OrgID				= NULL			,
				CountryID			= NULL			,
				CityID				= NULL
		 WHERE ID = @VehicleID 

		SET @DescriptionEn =  + @DescriptionEn + ' - Revoke Transaction'
		SET @DescriptionAr =  + @DescriptionAr + ' - Revoke Transaction'

		SELECT	@VehicleStatusID	= VehicleStatusID	, 
				@CurrentDriverID	= CurrentDriverID	, 
				@LastDriverID		= LastDriverID		,
				@PlateNo			= PlateNo
			FROM FleetVehicles
		WHERE ID = @VehicleID

		SELECT @LastDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @LastDriverID

		SELECT @CurrentDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @CurrentDriverID

		EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, 0							,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT


		 UPDATE FleetVehicleRequest
				SET VehicleDeliveryID = NULL
			WHERE ID = @VehicleRequestID

		 UPDATE FleetVehicleDeliveries
		 	SET DeliveryStatusID =  'Created'
		 WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehiclelogs_CreateAutomatic

CREATE PROCEDURE [dbo].[FleetVehiclelogs_CreateAutomatic] 
	@VehicleID			INT				, @VehicleStatusID		VARCHAR(250)			, 
	@CurrentDriverID	INT				, @LastDriverID			INT						,
	@DescriptionEn		VARCHAR(250)	, @DescriptionAr		VARCHAR(250)			, 
	@LogDate			DATETIME		, @Amount				DECIMAL(18,6)			,
	@PenaltyAmount		DECIMAL(18,6)	, @DamagesCharges		DECIMAL(18,6)			,
	@RentAgreementID	INT				, @ProjectID			INT						,
	@OrgID				INT				, @PlateNo				VARCHAR(50)				,
	@CurrentDriverCode	VARCHAR(50)		, @LastDriverCode		VARCHAR(50)				,
	@Temp1				INT				, @Temp2				INT						,
	@Temp3				INT				, @Temp4				INT						,
	@CompanyID			INT				, @UserID				INT						,
	@LanguageID			INT				, @ErrorMessage			VARCHAR(250) OUTPUT
AS
BEGIN

	DECLARE @VehicleLogID			INT
	

	INSERT INTO FleetVehiclelogs
        (	CompanyID			, LogDate			, VehicleStatusID	, 
			DescriptionEn		, DescriptionAr		, VehicleID			, 
			PlateNo				, ProjectID			, OrgID				, 
			CurrentDriverID		, CurrentDriverCode	, LastDriverID		, 
			LastDriverCode		, RentAgreementID	, 
			DamagesCharges		, PenaltyAmount		, Amount			, 
			CreatedUser			, CreatedDate
		)
	VALUES        
		 (	@CompanyID			, @LogDate			, @VehicleStatusID	, 
			@DescriptionEn		, @DescriptionAr	, @VehicleID		, 
			@PlateNo			, @ProjectID		, @OrgID			, 
			@CurrentDriverID	, @CurrentDriverCode, @LastDriverID		, 
			@LastDriverCode		, @RentAgreementID	, 
			@DamagesCharges		, @PenaltyAmount	, @Amount			, 
			@UserID				, GETDATE()
		)
			
	SET @VehicleLogID = SCOPE_IDENTITY()

	IF @VehicleLogID IS NULL
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = ' Vehicle Log is not genereate '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لم يتم انشاء سجل المركبة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE FleetVehicleReceive_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleReceive_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ReceiveStatusID			VARCHAR(50)			DECLARE @ReceiveDate				DATE	
	DECLARE @VehicleDeliveryID			INT					DECLARE @DriverID					INT
	DECLARE @VehicleID					INT					DECLARE @VehicleStatusID			VARCHAR(50)	
	DECLARE @CurrentDriverID			INT					DECLARE @VehicleTypeID				VARCHAR(50)	
	DECLARE @CountryID					VARCHAR(50)			DECLARE @CityID						VARCHAR(50)	
	DECLARE @DeliveryDriverID			INT					DECLARE @LastDriverID				INT

	DECLARE @CountID					INT					DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@ReceiveStatusID		= ReceiveStatusID	, @ReceiveDate		    = ReceiveDate		,
			@VehicleDeliveryID		= VehicleDeliveryID	, @DriverID				= DriverID			,
			@VehicleID				= VehicleID
		FROM FleetVehicleReceive
	WHERE ID = @ID
	
	SELECT	@VehicleStatusID	= VehicleStatusID	,
			@CurrentDriverID	= CurrentDriverID	,
			@VehicleTypeID		= VehicleTypeID		,
			@LastDriverID		= LastDriverID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	IF @ReceiveStatusID =  'Created'
	BEGIN
	--- Insert  check list TO check vehicle status  --- 
	---1: Insert just one time  

		IF @VehicleStatusID <> 'Delivered'
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'The selected vehicle status is Not Delivered'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'حالة المركبة المختاره لم يتم التسليم ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @VehicleDeliveryID IS NOT NULL
		BEGIN
			
			SELECT	@CountryID			= CountryID		,
					@CityID				= CityID		,
					@DeliveryDriverID	= DriverID	
				FROM FleetVehicleDeliveries
			WHERE ID = @VehicleDeliveryID

			IF @CurrentDriverID <> @DriverID
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = 'This driver is not the driver of this vehicle'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'هذا السائق ليس سائق هذه المركبة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END


		SET @CountID = 0

		SELECT @CountID = COUNT(ID) 
			FROM FleetVehicleChickListTrans 
		WHERE ReceiveID = @ID 

		IF ISNULL(@CountID,0) = 0 
		BEGIN

			INSERT INTO FleetVehicleChickListTrans
				(	CompanyID		, DescriptionEn	, DescriptionAr	, 
					Good			, Bad			, VehicleID		, 
					ContractID		, ReceiveID		, DeliveryID	, 
					ClosingID		, TransactionID	, Notes
				)
			SELECT	@CompanyID		, DescriptionEn	, DescriptionAr	, 
					0				, 0				, NULL			, 
					NULL			, @ID			, @VehicleID	, 
					NULL			, NULL			, ''
				 FROM FleetVehicleChickList

		END 

		UPDATE FleetVehicleReceive
		SET VehicleTypeID		= @VehicleTypeID		,
			LastDriverID		= @LastDriverID			,
			CountryID			= @CountryID			,
			CityID				= @CityID				,
			ReceiveStatusID		= 'Under Checking'	
		WHERE ID = @ID
		 
	END

END


-- SQL_STORED_PROCEDURE FleetVehicleReceive_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleReceive_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ReceiveStatusID			VARCHAR(50)			DECLARE @ReceiveDate				DATE	
	DECLARE @VehicleDeliveryID			INT					DECLARE @DriverID					INT
	DECLARE @VehicleID					INT					DECLARE @VehicleStatusID			VARCHAR(50)	
	DECLARE @CurrentDriverID			INT					DECLARE @VehicleTypeID				VARCHAR(50)	
	DECLARE @CountryID					VARCHAR(50)			DECLARE @CityID						VARCHAR(50)	
	DECLARE @DeliveryDriverID			INT					DECLARE @LastDriverID				INT
	
	DECLARE @VehicleStatusID_L			VARCHAR(50)			DECLARE @RentAgreementID			INT
	DECLARE @LastDriverID_L				INT					DECLARE @CurrentDriverID_L			INT
	DECLARE @DescriptionEn				VARCHAR(50)			DECLARE @DescriptionAr				VARCHAR(50)
	DECLARE @LastDriverCode				VARCHAR(50)			DECLARE @CurrentDriverCode			VARCHAR(50)
	DECLARE @PlateNo					VARCHAR(50)			DECLARE @LogDate					DATE
	DECLARE	@OrgID						INT					DECLARE	@ProjectID					INT

	DECLARE @TicketID					INT					DECLARE @TicketNote					NVARCHAR(250)
	DECLARE @DriverNameAr				VARCHAR(50)

	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@ReceiveStatusID		= ReceiveStatusID	, @ReceiveDate		    = ReceiveDate		,
			@VehicleDeliveryID		= VehicleDeliveryID	, @DriverID				= DriverID			,
			@VehicleID				= VehicleID			,
			@DescriptionEn			= DescriptionEn		, @DescriptionAr		= DescriptionAr
		FROM FleetVehicleReceive
	WHERE ID = @ID

	SET @LogDate	= GETDATE()

	IF @ReceiveStatusID =  'Under Checking'
	BEGIN
		
		SELECT @DriverNameAr = DescriptionAr  
			FROM FleetDrivers 
		WHERE ID = @DriverID

		SET @TicketNote = 'إستلام مركبة من الموظف '+ '' + @DriverNameAr
		SET @TicketID = NULL 
		
		INSERT INTO GenTickets
            (	CompanyID			, TicketSourceID		, TicketStatusID		, TicketTypeID			, 
				DescriptionEn		, DescriptionAr			, TicketPriorityID		, DueDate				, 
				EstimatedHours		, ProjectID				, OnBehalfOfEmpID		, OnBehalfOfCustID		, 
				CCOrganizaions		, CCEmployees			, AssignedToOrgs		, AssignedToUsers		, 
				TicketActionTypeID	, ReAssignedToUsers		, TicketNote			, FeedbackNote			, 
				ReferenceMenuID		, ReferenceRecordID		, CreatedUser			, CreatedDate			, 
				TechnicalNote		, TrioProjectCode		, TrioTicketStatus
			)
		VALUES  
			(	@CompanyID			, 'Trio'				, 'Created'				, 1						, 
				@DescriptionEn		, @DescriptionAr		, ''					, NULL					, 
				NULL				, NULL					, NULL					, NULL					, 
				NULL				, NULL					, NULL					, NULL					, 
				NULL				, NULL					, @TicketNote			, NULL					, 
				@MenuID				, @ID					, @UserID				, GETDATE()				, 
				NULL				, NULL					, NULL
			)

		SET @TicketID = SCOPE_IDENTITY()

		EXECUTE GenTicket_Create NULL, @TicketID , @CompanyID , @UserID , @LanguageID 

		 UPDATE FleetVehicles
		 	SET VehicleStatusID		= 'Stopped'		,
				LastdriverID		= @DriverID		,
				CurrentDriverID		= NULL
		 WHERE ID = @VehicleID 

		 SELECT	@VehicleStatusID_L	= VehicleStatusID	, 
				@CurrentDriverID_L	= CurrentDriverID	, 
				@LastDriverID_L		= LastDriverID		,
				@PlateNo			= PlateNo			,
				@ProjectID			= ProjectID			, 
				@OrgID				= OrgID				
			FROM FleetVehicles
		WHERE ID = @VehicleID

		SELECT @LastDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @LastDriverID

		SELECT @CurrentDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @CurrentDriverID

		EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID_L	, @LastDriverID_L			,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, 0							,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT
		 
		  UPDATE FleetVehicleReceive
		 	SET ReceiveStatusID =  'Approved'
		 WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleReceive_Reject

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleReceive_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ReceiveStatusID			VARCHAR(50)			DECLARE @ReceiveDate				DATE	
	DECLARE @VehicleDeliveryID			INT					DECLARE @DriverID					INT
	DECLARE @VehicleID					INT					DECLARE @VehicleStatusID			VARCHAR(50)	
	DECLARE @CurrentDriverID			INT					DECLARE @VehicleTypeID				VARCHAR(50)	
	DECLARE @CountryID					VARCHAR(50)			DECLARE @CityID						VARCHAR(50)	
	DECLARE @DeliveryDriverID			INT					DECLARE @LastDriverID				INT

	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@ReceiveStatusID		= ReceiveStatusID	, @ReceiveDate		    = ReceiveDate		,
			@VehicleDeliveryID		= VehicleDeliveryID	, @DriverID				= DriverID			,
			@VehicleID				= VehicleID
		FROM FleetVehicleReceive
	WHERE ID = @ID
	
	IF @ReceiveStatusID =  'Under Checking'
	BEGIN
		
		 UPDATE FleetVehicleReceive
		 	SET ReceiveStatusID =  'Reject'
		 WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleReceive_Return

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleReceive_Return]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ReceiveStatusID			VARCHAR(50)			DECLARE @ReceiveDate				DATE	
	DECLARE @VehicleDeliveryID			INT					DECLARE @DriverID					INT
	DECLARE @VehicleID					INT					DECLARE @VehicleStatusID			VARCHAR(50)	
	DECLARE @CurrentDriverID			INT					DECLARE @VehicleTypeID				VARCHAR(50)	
	DECLARE @CountryID					VARCHAR(50)			DECLARE @CityID						VARCHAR(50)	
	DECLARE @DeliveryDriverID			INT					DECLARE @LastDriverID				INT

	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@ReceiveStatusID		= ReceiveStatusID	, @ReceiveDate		    = ReceiveDate		,
			@VehicleDeliveryID		= VehicleDeliveryID	, @DriverID				= DriverID			,
			@VehicleID				= VehicleID
		FROM FleetVehicleReceive
	WHERE ID = @ID
	
	IF @ReceiveStatusID =  'Under Checking'
	BEGIN
		
		 UPDATE FleetVehicleReceive
		 	SET ReceiveStatusID =  'Created'
		 WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleReceive_Revoke

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleReceive_Revoke]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ReceiveStatusID			VARCHAR(50)			DECLARE @ReceiveDate				DATE	
	DECLARE @DriverID					INT
	DECLARE @VehicleID					INT					DECLARE @VehicleStatusID			VARCHAR(50)	
	DECLARE @CurrentDriverID			INT					DECLARE @VehicleTypeID				VARCHAR(50)	
	DECLARE @CountryID					VARCHAR(50)			DECLARE @CityID						VARCHAR(50)	
	DECLARE @DeliveryDriverID			INT					DECLARE @LastDriverID				INT
	DECLARE @RentAgreementID			INT
	
	DECLARE @DescriptionEn				VARCHAR(50)			DECLARE @DescriptionAr				VARCHAR(50)
	DECLARE @LastDriverCode				VARCHAR(50)			DECLARE @CurrentDriverCode			VARCHAR(50)
	DECLARE @PlateNo					VARCHAR(50)			DECLARE @LogDate					DATE
	DECLARE	@OrgID						INT					DECLARE	@ProjectID					INT

	DECLARE @TicketID					INT					DECLARE @TicketNote					NVARCHAR(250)
	DECLARE @DriverNameAr				VARCHAR(50)
	DECLARE @TransCount					INT
	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@ReceiveStatusID	= ReceiveStatusID	, @ReceiveDate		= ReceiveDate		,
			@DriverID			= DriverID			, @VehicleID		= VehicleID			,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr	= DescriptionAr
		FROM FleetVehicleReceive
	WHERE ID = @ID

	SET @LogDate	= GETDATE()

	IF @ReceiveStatusID =  'Approved'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM GenTickets 
		WHERE ReferenceMenuID	= @MenuID 
		  AND ReferenceRecordID = @ID 
		  AND TicketStatusID	<> 'Created'

		IF ISNULL(@TransCount ,0) > 0
		BEGIN

			SET @ErrorMessage = 'Gen Tickets status must be Created '
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'Gen Tickets status must be Created' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE FROM GenTickets 
			WHERE ReferenceMenuID	= @MenuID 
			  AND ReferenceRecordID = @ID 

		UPDATE FleetVehicles
		 	SET VehicleStatusID		= 'Delivered'	,
				LastdriverID		= NULL			,
				CurrentDriverID		= @DriverID
		WHERE ID = @VehicleID 

		SET @DescriptionEn =  + @DescriptionEn + ' - Revoke Transaction'
		SET @DescriptionAr =  + @DescriptionAr + ' - Revoke Transaction'

		SELECT	@VehicleStatusID	= VehicleStatusID	, 
				@CurrentDriverID	= CurrentDriverID	, 
				@LastDriverID		= LastDriverID		,
				@PlateNo			= PlateNo			,
				@ProjectID			= ProjectID			, 
				@OrgID				= OrgID				
			FROM FleetVehicles
		WHERE ID = @VehicleID

		SELECT @LastDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @LastDriverID

		SELECT @CurrentDriverCode = Code
			FROM FleetDrivers
		WHERE ID = @CurrentDriverID

		EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, 0							,
						0					, 0							,
						@RentAgreementID	, @ProjectID				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT
		 
		UPDATE FleetVehicleReceive
			SET ReceiveStatusID =  'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Under Checking'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد الفحص																																																	 ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleRequest_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[FleetVehicleRequest_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FleetVehicleRequestSeqID		INT
	DECLARE	@Code							VARCHAR(50)			DECLARE	@RequestStatusID		VARCHAR(50)		
	DECLARE @VehicleID						INT					DECLARE @RequestDate			DATE			
	DECLARE	@RequestTypeID					VARCHAR(50)			DECLARE @UseTypeID				VARCHAR(50)
	DECLARE @Duration						INT					DECLARE @DurationTypeID			VARCHAR(50)
	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@RequestDate		    = RequestDate		,
			@RequestStatusID		= RequestStatusID	,
			@Code					= Code				,
			@UseTypeID				= UseTypeID			,
			@Duration				= ISNULL(Duration,0),
			@DurationTypeID			= DurationTypeID
		FROM FleetVehicleRequest
	WHERE ID = @ID
	
	IF @RequestStatusID =  'Created'
	BEGIN

	--- Genrate code for V
		IF @Code = '****'
		BEGIN  
	
			SELECT @FleetVehicleRequestSeqID  = FleetVehicleRequestSeqID
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetVehicleRequestSeqID  IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet  Vehicle Request  Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم طلب المركبة غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			
			EXECUTE SysSequences_GenerateSequence	@FleetVehicleRequestSeqID	,
													@CompanyID					, @RequestDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			-- Update Fleet  Vehicle Request  BY the new code 

			UPDATE FleetVehicleRequest 
				SET Code = @Code
			WHERE ID = @ID
						
		END

		IF @UseTypeID = 'Temporary' 
		BEGIN
			
			IF @Duration = 0
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Please Enter Duration   '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Please Enter Duration '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			IF @DurationTypeID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Please Enter Duration Type '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Please Enter Duration Type '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		END

	END 

END




-- SQL_STORED_PROCEDURE FleetVehicleRequest_FinalApprove


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleRequest_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RequestStatusID			VARCHAR(50)			DECLARE @VehicleID								INT	
	DECLARE @RequestDate				DATE				DECLARE	@ErrorMessage							VARCHAR(255)
	DECLARE	@RequestTypeID				VARCHAR(50)
	DECLARE	@ActionTypeID				VARCHAR(50)
	DECLARE	@Reason						VARCHAR(50)
	DECLARE @ContractStartDate			DATE				DECLARE @FleetVehicleRequestSeqID				INT 
	DECLARE @ContractEndDate			DATE
	
	SELECT	@RequestDate		= RequestDate		, @ActionTypeID		= ActionTypeID		,
			@RequestStatusID	= RequestStatusID	, @RequestTypeID	= RequestTypeID		,
			@Reason				= Reason					
		FROM FleetVehicleRequest
	WHERE ID = @ID
	
	IF @RequestStatusID =  'Requested'
	BEGIN

	--1:If the employee requested a new car and the action was a car delivery 
		--An automatic delivery transaction is created for the employee  and then approved the request

	--2:If the employee requests to replace the car and the decision is to replace 
		IF @RequestTypeID IN   ('New', 'Replacement')  
		BEGIN 
			
			IF @ActionTypeID  IS NULL 
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Please choose Action  '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'الرجاء اختيار نوع الأجراء '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			ELSE IF @ActionTypeID ='None' AND @Reason IS NULL 
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Please choose a reason for not to deliver or replace '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'الرجاء اختيار سبب لعدم التسليم او الاستبدال '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			ELSE IF @ActionTypeID NOT IN ('Deliver','None','Replace')
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Action Type Is Not defined'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الأجراء غير معرف ' 
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END	
			ELSE
			BEGIN
				
				UPDATE FleetVehicleRequest 
					SET RequestStatusID = 'Approved'
				WHERE ID = @ID

			END
		
		END
		ELSE
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Request Type Is Not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الطلب غير معرف ' 
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END	
			

	END

END 


-- SQL_STORED_PROCEDURE FleetVehicleRequest_FirstApprove


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleRequest_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RequestStatusID			VARCHAR(50)		
	DECLARE @RequestDate				DATE				
	
	DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@RequestDate		     = RequestDate			,
			@RequestStatusID		 = RequestStatusID
		FROM FleetVehicleRequest
	WHERE ID = @ID
	
	IF @RequestStatusID =  'Created'
	BEGIN

		UPDATE FleetVehicleRequest 
				SET RequestStatusID = 'Requested'
		WHERE ID = @ID
						
		
	END 
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END




-- SQL_STORED_PROCEDURE FleetVehicleRequest_Reject


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleRequest_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RequestStatusID			VARCHAR(50)		
	DECLARE @RequestDate				DATE				
	
	DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@RequestDate		     = RequestDate			,
			@RequestStatusID		 = RequestStatusID
		FROM FleetVehicleRequest
	WHERE ID = @ID
	
	IF @RequestStatusID IN ('Created','Requested')
	BEGIN

		UPDATE FleetVehicleRequest 
				SET RequestStatusID = 'Rejected'
		WHERE ID = @ID
						
		
	END 
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأة او مطلوبة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END




-- SQL_STORED_PROCEDURE FleetVehicleRequest_Return


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleRequest_Return]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RequestStatusID			VARCHAR(50)		
	DECLARE @RequestDate				DATE				
	
	DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@RequestDate		     = RequestDate			,
			@RequestStatusID		 = RequestStatusID
		FROM FleetVehicleRequest
	WHERE ID = @ID
	
	IF @RequestStatusID = 'Requested'
	BEGIN

		UPDATE FleetVehicleRequest 
				SET RequestStatusID = 'Created'
		WHERE ID = @ID
						
		
	END 
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END




-- SQL_STORED_PROCEDURE FleetVehicleRpt_Create

CREATE PROCEDURE[dbo].[FleetVehicleRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @LicensePeriodRangeID				VARCHAR(50)
	DECLARE @LicenseFromDate					DATE				DECLARE @LicenseToDate					DATE
	DECLARE @InsurancePeriodRangeID				VARCHAR(50)
	DECLARE @InsuranceFromDate					DATE				DECLARE @InsuranceToDate				DATE
	DECLARE @WeightCardPeriodRangeID			VARCHAR(50)
	DECLARE @WeightCardFromDate					DATE				DECLARE @WeightCardToDate				DATE
	DECLARE @PeriodicInspectionPeriodRangeID	VARCHAR(50)
	DECLARE @PeriodicInspectionFromDate			DATE				DECLARE @PeriodicInspectionToDate		DATE

	DECLARE	@Companies							VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)
	
	DECLARE @VehicleTypes						VARCHAR(250)
	DECLARE @VehicleTypesDescriptionEn			VARCHAR(MAX)		DECLARE @VehicleTypesDescriptionAr		VARCHAR(MAX)

	DECLARE @VehicleModels						VARCHAR(250)
	DECLARE @VehicleModelsDescriptionEn			VARCHAR(MAX)		DECLARE @VehicleModelsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @VehicleBrands						VARCHAR(250)
	DECLARE @VehicleBrandsDescriptionEn			VARCHAR(MAX)		DECLARE @VehicleBrandsDescriptionAr		VARCHAR(MAX)

	DECLARE @VehicleStatus						VARCHAR(250)
	DECLARE @VehicleStatusDescriptionEn			VARCHAR(MAX)		DECLARE @VehicleStatusDescriptionAr		VARCHAR(MAX)

	DECLARE @VehicleSizeID						INT					DECLARE @VehicleModelID					INT

	DECLARE @FromDate_Temp						DATE				DECLARE @ToDate_Temp					DATE

	SELECT	@Companies							= Companies									, 
			@LicensePeriodRangeID				= LicensePeriodRangeID						, 
			@LicenseFromDate					= CONVERT(DATE,LicenseFromDate	)			, @LicenseToDate				= CONVERT(DATE,LicenseToDate	)			,
			@InsurancePeriodRangeID				= InsurancePeriodRangeID					, 
			@InsuranceFromDate					= CONVERT(DATE,InsuranceFromDate)			, @InsuranceToDate				= CONVERT(DATE,InsuranceToDate	)			,
			@WeightCardPeriodRangeID			= WeightCardPeriodRangeID					, 
			@WeightCardFromDate					= CONVERT(DATE,WeightCardFromDate)			, @WeightCardToDate				= CONVERT(DATE,WeightCardToDate )			,
			@PeriodicInspectionPeriodRangeID	= PeriodicInspectionPeriodRangeID			, 
			@PeriodicInspectionFromDate			= CONVERT(DATE,PeriodicInspectionFromDate)	, @PeriodicInspectionToDate		= CONVERT(DATE,PeriodicInspectionToDate	)	,
			@VehicleTypes						= VehicleTypes								, @VehicleModels				= VehicleModels								,
			@VehicleBrands						= VehicleBrands								, @VehicleStatus				= VehicleStatus
		FROM FleetVehicleRpt
	WHERE ID = @ID

	UPDATE FleetVehicleRpt
		SET CompanyID	= @CompanyID
	WHERE ID = @ID

	DELETE FROM FleetVehicleTemp
		WHERE RptID = @ID

	IF @LicensePeriodRangeID IS NOT NULL
	BEGIN
		SET	@LicenseFromDate	= DBO.GenPeriodRanges_GetFromDate(@LicensePeriodRangeID)
		SET @LicenseToDate		= DBO.GenPeriodRanges_GetToDate(@LicensePeriodRangeID) 
	END

	IF @InsurancePeriodRangeID IS NOT NULL
	BEGIN
		SET	@InsuranceFromDate	= DBO.GenPeriodRanges_GetFromDate(@InsurancePeriodRangeID)
		SET @InsuranceToDate	= DBO.GenPeriodRanges_GetToDate(@InsurancePeriodRangeID) 
	END

	IF @WeightCardPeriodRangeID IS NOT NULL
	BEGIN
		SET	@WeightCardFromDate	= DBO.GenPeriodRanges_GetFromDate(@WeightCardPeriodRangeID)
		SET @WeightCardToDate	= DBO.GenPeriodRanges_GetToDate(@WeightCardPeriodRangeID) 
	END

	IF @PeriodicInspectionPeriodRangeID IS NOT NULL
	BEGIN
		SET	@PeriodicInspectionFromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodicInspectionPeriodRangeID)
		SET @PeriodicInspectionToDate	= DBO.GenPeriodRanges_GetToDate(@PeriodicInspectionPeriodRangeID) 
	END

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(50) , ID)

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

	--### @VehicleTypes
	SELECT @ID AS RptID , ID AS VehicleTypeID , DescriptionEn , DescriptionAr INTO #VehicleTypes
		FROM FleetVehicleTypes
	WHERE @VehicleTypes LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleTypes LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleTypes LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @VehicleTypes LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@VehicleTypes , '') = ''
	BEGIN
		SET	@VehicleTypes				= NULL
		SET @VehicleTypesDescriptionEn	= 'All'
		SET @VehicleTypesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @VehicleTypesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #VehicleTypes
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VehicleTypesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #VehicleTypes
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--### VehicleModels
	SELECT @ID AS RptID , ID AS VehicleModelID , DescriptionEn	, DescriptionAr INTO #VehicleModels
		FROM FleetVehicleModel
	WHERE @VehicleModels LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleModels LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleModels LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @VehicleModels LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@VehicleModels , '') = ''
	BEGIN
		SET	@VehicleModels				= NULL
		SET @VehicleModelsDescriptionEn	= 'All'
		SET @VehicleModelsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @VehicleModelsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #VehicleModels
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VehicleModelsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #VehicleModels
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	--### VehicleBrands
	SELECT @ID AS RptID , ID AS VehicleBrandID , DescriptionEn	, DescriptionAr INTO #VehicleBrands
		FROM FleetVehicleBrands
	WHERE @VehicleBrands LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleBrands LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleBrands LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @VehicleBrands LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@VehicleBrands , '') = ''
	BEGIN
		SET	@VehicleBrands				= NULL
		SET @VehicleBrandsDescriptionEn	= 'All'
		SET @VehicleBrandsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @VehicleBrandsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #VehicleBrands
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VehicleBrandsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #VehicleBrands
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--### VehicleStatus
	SELECT @ID AS RptID , ID AS VehicleStatusID , DescriptionEn	, DescriptionAr INTO #VehicleStatus
		FROM FleetVehicleStatus
	WHERE @VehicleStatus LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleStatus LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleStatus LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @VehicleStatus LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@VehicleStatus , '') = ''
	BEGIN
		SET	@VehicleStatus				= NULL
		SET @VehicleStatusDescriptionEn	= 'All'
		SET @VehicleStatusDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @VehicleStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #VehicleStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VehicleStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #VehicleStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	UPDATE FleetVehicleRpt
		SET Companies						= @Companies					,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn		,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr		,
			VehicleTypes					= @VehicleTypes					,
			VehicleTypeDescriptionEn		= @VehicleTypesDescriptionEn	,
			VehicleTypeDescriptionAr		= @VehicleTypesDescriptionAr	,
			VehicleModels					= @VehicleModels				,
			VehicleModelsDescriptionEn		= @VehicleModelsDescriptionEn	,
			VehicleModelsDescriptionAr		= @VehicleModelsDescriptionAr	,
			VehicleBrands					= @VehicleBrands				,
			VehicleBrandDescriptionEn		= @VehicleBrandsDescriptionEn	,
			VehicleBrandDescriptionAr		= @VehicleBrandsDescriptionAr	,
			VehicleStatus					= @VehicleStatus				,
			VehicleStatusDescriptionEn		= @VehicleStatusDescriptionEn	,
			VehicleStatusDescriptionAr		= @VehicleStatusDescriptionAr	,
			LicenseFromDate					= @LicenseFromDate				,
			LicenseToDate					= @LicenseToDate				,
			InsuranceFromDate				= @InsuranceFromDate			,
			InsuranceToDate					= @InsuranceToDate				,
			WeightCardFromDate				= @WeightCardFromDate			,
			WeightCardToDate				= @WeightCardToDate				,
			PeriodicInspectionFromDate		= @PeriodicInspectionFromDate	,
			PeriodicInspectionToDate		= @PeriodicInspectionToDate
	WHERE ID = @ID

	INSERT INTO FleetVehicleTemp
		(	CompanyID				, RptID								, 
			VehicleCode				, DescriptionEn						, DescriptionAr					, 
			VehicleStatusID			, VehicleStatusDescriptionEn		, VehicleStatusDescriptionAr	, 
			VehicleTypeID			, VehicleTypeDescriptionEn			, VehicleTypeDescriptionAr		, 
			VehicleSizeID			, VehicleSizeDescriptionEn			, VehicleSizeDescriptionAr		, 
			VehicleModelID			, VehicleModelDescriptionEn			, VehicleModelDescriptionAr		, 
			VehicleBrandID			, VehicleBrandDescriptionEn			, VehicleBrandDescriptionAr		, 
			VehicleColorID			, VehicleColorDescriptionEn			, VehicleColorDescriptionAr		, 
			FAID					, FADescriptionEn					, FADescriptionAr				, 
			LastDriverID			, CurrentDriverID					, DriverDescriptionEn			, DriverDescriptionAr			, 
			SerialNo				, PlateNo							, ChassisNo						, 
			FuelTypeID				, FuelTypeDescriptionEn				, FuelTypeDescriptionAr			, 
			LicenseNo				, LicenseStartDate					, LicenseEndDate				, InsurancePolicyNo		, 
			InsuranceType			, InsuranceTypeDescriptionEn		, InsuranceTypeDescriptionAr	, 
			InsuranceStartDate		, InsuranceEndDate					, PeriodicInspectionEndDate		, 
			VehicleNumberOfSeats	, WeightCard						, WeightCardEndDate				
		)
	SELECT	@CompanyID				, @ID								, 
			FV.Code					, FV.DescriptionEn					, FV.DescriptionAr				, 
			VehicleStatusID			, VSt.DescriptionEn					, VSt.DescriptionAr				, 
			VehicleTypeID			, VTy.DescriptionEn					, VTy.DescriptionAr				, 
			VehicleSizeID			, VSz.DescriptionEn					, VSz.DescriptionAr				, 
			VehicleModelID			, VMo.DescriptionEn					, VMo.DescriptionAr				, 
			VehicleBrandID			, VBr.DescriptionEn					, VBr.DescriptionAr				, 
			VehicleColorID			, VCo.DescriptionEn					, VCo.DescriptionAr				, 
			FAID					, FA.DescriptionEn					, FA.DescriptionAr				, 
			FV.LastDriverID			, FV.CurrentDriverID				, FD.DescriptionEn				, FD.DescriptionAr		, 
			0						, PlateNo							, ChassisNo						, 
			FuelTypeID				, FTy.DescriptionEn					, FTy.DescriptionAr				, 
			FV.LicenseNo			, FV.LicenseStartDate				, FV.LicenseEndDate				, InsurancePolicyNo		, 
			InsuranceType			, ITy.DescriptionEn					, ITy.DescriptionAr				, 
			InsuranceStartDate		, InsuranceEndDate					, PeriodicInspectionEndDate		, 
			0						, WeightCard						, WeightCardEndDate				
		FROM FleetVehicles FV
				LEFT JOIN FleetVehicleTypes		VTy	ON VTy.ID	= FV.VehicleTypeID
				LEFT JOIN FleetVehicleSizes		VSz	ON VSz.ID	= FV.VehicleSizeID
				LEFT JOIN FleetVehicleModel		VMo	ON VMo.ID	= FV.VehicleModelID
				LEFT JOIN FleetVehicleBrands	VBr	ON VBr.ID	= FV.VehicleBrandID
				LEFT JOIN FleetVehicleColors	VCo	ON VCo.ID	= FV.VehicleColorID
				LEFT JOIN FATable				FA	ON FA.ID	= FV.FAID
				LEFT JOIN FleetVehicleStatus	VSt	ON VSt.ID	= FV.VehicleStatusID
				LEFT JOIN FleetFuelTypes		FTy	ON FTy.ID	= FV.FuelTypeID
				LEFT JOIN FleetDrivers			FD	ON FD.ID	= FV.CurrentDriverID
				--LEFT JOIN HrEmpTable			ET	ON ET.ID	= FV.CurrentDriverID
				LEFT JOIN FleetInsuranceTypes	ITy	ON ITy.ID	= FV.InsuranceType
	WHERE (@Companies							IS NULL
		OR FV.CompanyID							IN (SELECT #Companies.CompanyID				FROM #Companies			WHERE RptID = @ID))	
	  AND (@VehicleTypes						IS NULL
		OR FV.VehicleTypeID						IN (SELECT #VehicleTypes.VehicleTypeID		FROM #VehicleTypes		WHERE RptID = @ID))
	  AND (@VehicleModels						IS NULL
		OR FV.VehicleModelID					IN (SELECT #VehicleModels.VehicleModelID	FROM #VehicleModels		WHERE RptID = @ID))
	 AND (@VehicleBrands						IS NULL
		OR FV.VehicleBrandID					IN (SELECT #VehicleBrands.VehicleBrandID	FROM #VehicleBrands		WHERE RptID = @ID))
	 AND (@VehicleStatus						IS NULL
		OR FV.VehicleStatusID					IN (SELECT #VehicleStatus.VehicleStatusID	FROM #VehicleStatus		WHERE RptID = @ID))
	 AND ISNULL(CONVERT(DATE , FV.LicenseEndDate		)	,  '01-01-1700')>= ISNULL(@LicenseFromDate				, ISNULL(CONVERT(DATE , FV.LicenseEndDate			),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , FV.LicenseEndDate		)	,  '01-01-1700')<= ISNULL(@LicenseToDate				, ISNULL(CONVERT(DATE , FV.LicenseEndDate			),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , InsuranceEndDate			)	,  '01-01-1700')>= ISNULL(@InsuranceFromDate			, ISNULL(CONVERT(DATE , InsuranceEndDate			),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , InsuranceEndDate			)	,  '01-01-1700')<= ISNULL(@InsuranceToDate				, ISNULL(CONVERT(DATE , InsuranceEndDate			),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , WeightCardEndDate		)	,  '01-01-1700')<= ISNULL(@WeightCardFromDate			, ISNULL(CONVERT(DATE , WeightCardEndDate			),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , WeightCardEndDate		)	,  '01-01-1700')<= ISNULL(@WeightCardToDate				, ISNULL(CONVERT(DATE , WeightCardEndDate			),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , PeriodicInspectionEndDate)	,  '01-01-1700')<= ISNULL(@PeriodicInspectionFromDate	, ISNULL(CONVERT(DATE , PeriodicInspectionEndDate	),'01-01-1700'))
	 AND ISNULL(CONVERT(DATE , PeriodicInspectionEndDate)	,  '01-01-1700')<= ISNULL(@PeriodicInspectionToDate		, ISNULL(CONVERT(DATE , PeriodicInspectionEndDate	),'01-01-1700'))

END


-- SQL_STORED_PROCEDURE FleetVehicles_Create


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicles_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @VehicleID						INT					DECLARE	@VehicleCode					VARCHAR(50)
	DECLARE	@VehicleStatusID				VARCHAR(50)			DECLARE @FleetVehicleSeqID				INT	
	DECLARE @VehicleDate					DATE

	DECLARE	@TransID						INT					DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@VehicleID			= ID	, 
			@VehicleCode		= Code
		FROM FleetVehicles
	WHERE ID = @ID
	
	SET @VehicleDate = GETDATE()

	BEGIN

		IF @VehicleCode = '****'
		BEGIN
					
			SELECT @FleetVehicleSeqID = FleetVehicleSeqID 
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetVehicleSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Vehicle Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم المركبات غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@FleetVehicleSeqID		,
													@CompanyID				, @VehicleDate			, 
													@VehicleCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			-- Update FleetVehicles
			UPDATE FleetVehicles
				SET Code = @VehicleCode
			WHERE ID = @ID
						
		END

	END
	
END




-- SQL_STORED_PROCEDURE FleetVehicleShipments_Create
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleShipments_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code										VARCHAR(50)			DECLARE	@FleetVehicleShipmentsSeqID				INT		
	DECLARE	@ShipmentStatusID							VARCHAR(50)			DECLARE @VehicleID								INT	
	DECLARE @ShipmentDate								DATE		
	
	DECLARE @FromCountry								VARCHAR(50)			DECLARE @ToCountry								VARCHAR(50)	
	DECLARE @FromCity									INT					DECLARE @ToCity									INT

	DECLARE @Amount										DECIMAL(18,6)		DECLARE @NetTotalBeforeDiscount					DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)		DECLARE @DiscountPerUnit						DECIMAL(18,6)			
	DECLARE @DiscountTotal								DECIMAL(18,6)	
	DECLARE @DiscountPercentage							DECIMAL(18,6)		DECLARE @MainCurrencyAmount						DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)		DECLARE @TaxAmount								DECIMAL(18,6)

	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)			

	DECLARE	@ErrorMessage								VARCHAR(255)

	SELECT	@Code				= Code							, @ShipmentStatusID		= ShipmentStatusID				, 
			@ShipmentDate		= ShipmentDate					, @FromCountry			= FromCountry					,
			@ToCountry			= ToCountry						, @FromCity				= ToCity						,
			@Amount				= ISNULL(Amount,0)				, @DiscountPerUnit		= ISNULL(DiscountPerUnit, 0)	,
			@CurrencyID			= CurrencyID					, @DiscountPercentage	= ISNULL(DiscountPercentage, 0)	,
			@ExchangeRate		= ExchangeRate		
		FROM FleetVehicleShipments
	WHERE ID = @ID
	

	IF @ShipmentStatusID =  'Created'
	BEGIN

		--- Genrate code for rent Agreement -- 
		IF @Code = '****'
		BEGIN  
	
			SELECT @FleetVehicleShipmentsSeqID  =   FleetVehicleShipmentsSeqID
				FROM FleetParameter
			WHERE ID = 1
			
			IF 	@FleetVehicleShipmentsSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Vehicle Shipments Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم شحن المركبات غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			
			EXECUTE SysSequences_GenerateSequence	@FleetVehicleShipmentsSeqID		,
													@CompanyID						, @ShipmentDate			, 
													@Code OUTPUT					, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		

			UPDATE FleetVehicleShipments
				SET Code = @Code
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ShipmentDate)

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
		--### ### ### ### ### Currency ### ### ### ### ###

		UPDATE FleetVehicleShipments
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE ID = @ID

		IF @Amount <= 0
		BEGIN	

			SET @Amount				= 0
			SET @DiscountTotal		= 0
			SET	@DiscountPercentage	= 0
			SET @DiscountPerUnit	= 0

		END

		SET @NetTotalBeforeDiscount	= @Amount 
		SET @DiscountTotal			= 0

		IF @DiscountPercentage > 0
		BEGIN
		
			SET @DiscountPerUnit	= 0

		END

		IF @Amount > 0 
		BEGIN
			IF @DiscountPerUnit > 0
			BEGIN
		
				IF @DiscountPerUnit > @NetTotalBeforeDiscount OR @DiscountPerUnit < 0
					SET @DiscountPerUnit = 0

				SET @DiscountPercentage = @DiscountPerUnit * 100 / @NetTotalBeforeDiscount
				SET @DiscountTotal		= @DiscountPerUnit 

			END
	
			ELSE IF @DiscountPercentage > 0
			BEGIN
				IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
					SET @DiscountPercentage = 0

				SET @DiscountPerUnit	= @NetTotalBeforeDiscount					* @DiscountPercentage / 100
				SET @DiscountTotal		= @NetTotalBeforeDiscount					* @DiscountPercentage / 100
			END

			ELSE IF @DiscountTotal > 0
			BEGIN
				IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
					SET @DiscountTotal = 0

				SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
				SET @DiscountPerUnit	= @DiscountTotal		
			END

		END

		SET @MainCurrencyAmount					= @Amount * @ExchangeRate
		SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

		SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)
		SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

		SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
		SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

		SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
		SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

		IF @DiscountTotal > @Amount
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END

		UPDATE FleetVehicleShipments
			SET Amount								= @Amount								,
				DiscountTotal						= @DiscountTotal						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				MainCurrencyAmount					= @MainCurrencyAmount					,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
				NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				NetTotalAfterTax					= @NetTotalAfterDiscount				,
				MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
				DiscountPerUnit						= @DiscountPerUnit						,
				DiscountPercentage					= @DiscountPercentage					,
				TaxAmount							= 0
		WHERE ID = @ID
	
		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetVehicleShipments'	, @ID			, NULL			,
														NULL					, NULL			, NULL			,
														NULL					, NULL			, NULL			,
														@CompanyID				, @UserID		, @LanguageID

	END 
	
END


-- SQL_STORED_PROCEDURE FleetVehicleShipments_FinalApprove
-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleShipments_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code										VARCHAR(50)			DECLARE	@FleetVehicleShipmentsSeqID				INT		
	DECLARE	@ShipmentStatusID							VARCHAR(50)			DECLARE @VehicleID								INT	
	DECLARE @VoucherDate								DATE		
	DECLARE @FromCountry								VARCHAR(50)			DECLARE @ToCountry								VARCHAR(50)	
	DECLARE @FromCity									INT					DECLARE @ToCity									INT
	DECLARE @VehicleTypeID								VARCHAR(50)	

	DECLARE @Amount										DECIMAL(18,6)			
	DECLARE @NetTotalBeforeDiscount						DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MistakePercentage							DECIMAL(18,6)		DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @MainCurrencyAmount							DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		
	DECLARE @NetTotalAfterTax							DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)	

	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)			

	DECLARE	@VendID										INT					
	DECLARE	@VendPostingProfileID						INT					DECLARE	@PaymentTermID							INT
	DECLARE	@VendInvoiceDueDate							DATE				DECLARE	@VendNameEn								VARCHAR(250)
	DECLARE	@VendNameAr									NVARCHAR(250)	

	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans						INT	
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate							DATE
	DECLARE @JournalNameID								INT					DECLARE @LedgerAccountID						INT
	DECLARE @VoucherID									VARCHAR(50)

	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @VehicleStatusID							VARCHAR(50)			DECLARE @RentAgreementID						INT
	DECLARE @LastDriverID								INT					DECLARE @CurrentDriverID						INT
	DECLARE @LogDate									DATE

	DECLARE @DescriptionEn								VARCHAR(255)		DECLARE @DescriptionAr							VARCHAR(255)

	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID					INT
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate							DATE
	DECLARE @Note										VARCHAR(500)

	DECLARE	@ErrorMessage								VARCHAR(255)

	SELECT	@Code						= Code								, @ShipmentStatusID						= ShipmentStatusID								, 
			@VoucherDate				= ShipmentDate						, @FromCountry							= FromCountry									,
			@ToCountry					= ToCountry							, @FromCity								= ToCity										,
			@DescriptionEn				= DescriptionEn						, @DescriptionAr						= DescriptionAr									, 
			@VehicleID					= VehicleID							,
			@Amount						= Amount							, @CurrencyID							= CurrencyID									,
			@NetTotalBeforeDiscount		= ISNULL(NetTotalBeforeDiscount,0)	, @VendID								= VendID										,
			@NetTotalAfterDiscount		= ISNULL(NetTotalAfterDiscount,0)	, @NetTotalAfterTax						= ISNULL(NetTotalAfterTax,0)					,
			@TaxAmount					= ISNULL(TaxAmount,0)				, @MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	,
			@ExchangeRate				= ExchangeRate						, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
            @MainCurrencyID				= MainCurrencyID			
		FROM FleetVehicleShipments
	WHERE ID = @ID
	
	SELECT	@VehicleTypeID		= VehicleTypeID		,
			@VehicleStatusID	= VehicleStatusID	, 
			@CurrentDriverID	= CurrentDriverID	, 
			@LastDriverID		= LastDriverID		,
			@RentAgreementID	= RentAgreementID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SET @LogDate = GETDATE()

	SELECT	@VendNameEn				= DescriptionEn			,
			@VendNameAr				= DescriptionAr			,
			@VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID			= PaymentTermID
		FROM VendTable
	WHERE ID = @VendID

	SELECT @LedgerAccountID = ExpenseLedgerAccountID	
		FROM FleetPostingProfile
	WHERE VehicleTypeID = @VehicleTypeID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @ShipmentStatusID =  'Requested'
	BEGIN
		
		IF @FromCountry = @ToCountry AND @FromCity = @ToCity
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Vehicles cannot be Shipment to the same city In Same Country  . Please choose another Country '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لا يمكن شحن المركبات إلى نفس المدينة في نفس الدولة. يرجى اختيار دولة أخرى '

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		IF @FromCity = @ToCity 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Vehicles cannot be Shipment to the same city . Please choose another city'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لا يمكن شحن المركبات إلى نفس المدينة. يرجى اختيار مدينة أخرى '

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		IF ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @Code
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			SET @CreatedUser			= @UserID		SET @CreatedDate			= GETDATE()

			SET @ReferenceTableName		= 'FleetVehicleShipments'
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
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @VendID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'the Vendor is not defind'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'العميل غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @PaymentTermID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Payment Term IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'شرط دفع غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @VendPostingProfileID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Vendor Posting Profile IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'ملف ترحيل المورد غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN

			EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal							, @VoucherID	, 
														'Vendor'						, @VendID								,
														0								, @NetTotalAfterTax						,
														0								, @MainCurrencyNetTotalAfterTax			, 
														@CurrencyID						, @ExchangeRate							,
														@VendPostingProfileID			, @PaymentTermID						, NULL			,
														@DescriptionAr					, @DescriptionEn						, 
														NULL							, NULL									, NULL			,
														@ReferenceTableName				, @ReferenceTableRecordID				, ''			,
														NULL							, @CompanyID							, 
														@UserID							, @LanguageID							, 
														@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
														@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal							,				
																0								, @NetTotalAfterTax						,
																0								, @MainCurrencyNetTotalAfterTax			,
																NULL							, @ExchangeRate							,
																@ID_Journal_Trans				, 										
																@ReferenceTableName				, @ReferenceTableRecordID				,
																'Journal Trans'					, @ReferenceTableRecordID				,
																NULL							,
																0								, ''									,
																0								, NULL									,
																@VendInvoiceDueDate				,
																0								, @CompanyID							,
																@UserID							, @LanguageID

			EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal					, @VoucherID		, 
														'Ledger'							, @LedgerAccountID				, 
														@NetTotalAfterDiscount				, 0								,
														@MainCurrencyNetTotalAfterDiscount	, 0								, 
														@CurrencyID							, @ExchangeRate					,
														NULL								, NULL							, NULL				,
														@DescriptionAr						, @DescriptionEn				, 
														NULL								, NULL							, NULL				, 
														@ReferenceTableName					, @ReferenceTableRecordID		, ''				,
														NULL								, @CompanyID					, 
														@UserID								, @LanguageID					, 
														@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT		, 
														@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT
				
			EXECUTE FleetVehiclelogs_CreateAutomatic
					@VehicleID			, @VehicleStatusID	, 
					@CurrentDriverID	, @LastDriverID		,
					@DescriptionEn		, @DescriptionAr	, 
					@LogDate			, @NetTotalAfterTax	,
					0					, 0					,
					@RentAgreementID	, NULL				,
					NULL				, NULL				,
					@CompanyID			, @UserID			,
					@LanguageID			, @ErrorMessage	 OUTPUT

		END

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetVehicleShipments'	, @ID		, @ID_Journal	, 
														@VoucherID				, 'Posted'	,
														NULL					, NULL		, NULL			,
														NULL					, NULL		, NULL			,
														@CompanyID				, @UserID	, @LanguageID 

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID
		END

		UPDATE FleetVehicleShipments
			SET ShipmentStatusID		= 'Posted'		,
				LedgerVoucherID			= @VoucherID	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleShipments_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleShipments_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ShipmentDateStatusID			VARCHAR(50)			
	DECLARE @ShipmentDateDate				DATE				DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@ShipmentDateStatusID		= ShipmentStatusID , 
			@ShipmentDateDate			= ShipmentDate
		FROM FleetVehicleShipments
	WHERE ID = @ID
	

	IF @ShipmentDateStatusID =  'Created'
	BEGIN
	
		UPDATE FleetVehicleShipments
			SET ShipmentStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created  '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleShipments_Reject

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetVehicleShipments_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ShipmentStatusID			VARCHAR(50)			
	DECLARE @ShipmentDate				DATE				DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@ShipmentStatusID   = ShipmentStatusID , 
			@ShipmentDate	     = ShipmentDate
		FROM FleetVehicleShipments
	WHERE ID = @ID

	IF @ShipmentStatusID =  'Requested'
	BEGIN
	
		UPDATE FleetVehicleShipments
			SET ShipmentStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created or Requested '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetVehicleStatusRpt_Create

CREATE PROCEDURE[dbo].[FleetVehicleStatusRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE

	DECLARE	@Companies						VARCHAR(MAX)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)
	
	DECLARE @VehicleSizes					VARCHAR(MAX)
	DECLARE @VehicleSizesDescriptionEn		VARCHAR(MAX)		DECLARE @VehicleSizesDescriptionAr		VARCHAR(MAX)

	DECLARE @VehicleModels					VARCHAR(MAX)
	DECLARE @VehicleModelsDescriptionEn		VARCHAR(MAX)		DECLARE @VehicleModelsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @VehicleSizeID					INT					DECLARE @VehicleModelID					INT

	DECLARE @FromDate_Temp					DATE				DECLARE @ToDate_Temp					DATE

	DECLARE @TransID						INT

	UPDATE FleetVehicleStatusRpt
		SET CompanyID	= @CompanyID
	WHERE ID = @ID

	-- Delete temp table
	DELETE FROM FleetVehicleStatusTemp
		WHERE RptID = @ID

	-- Set Values	
	SELECT	@FromDate			= FromDate			, @ToDate				= ToDate				,
			@Companies			= Companies			, @PeriodRangeID		= PeriodRangeID			,
			@VehicleSizes		= VehicleSizes		, @VehicleModels		= VehicleModels
		FROM FleetVehicleStatusRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL OR ISNULL(@PeriodRangeID , '') <> ''
	BEGIN
		SET @FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID)

		UPDATE FleetVehicleStatusRpt
			SET FromDate	= @FromDate	,
				ToDate		= @ToDate			
		WHERE ID = @ID

	END

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(50) , ID)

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

	--### VehicleSizes
	SELECT @ID AS RptID , ID AS VehicleSizeID , DescriptionEn , DescriptionAr INTO #VehicleSizes
		FROM FleetVehicleSizes
	WHERE @VehicleSizes LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleSizes LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleSizes LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @VehicleSizes LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@VehicleSizes , '') = ''
	BEGIN
		SET	@VehicleSizes				= NULL
		SET @VehicleSizesDescriptionEn	= 'All'
		SET @VehicleSizesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @VehicleSizesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #VehicleSizes
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VehicleSizesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #VehicleSizes
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	--### VehicleModels
	SELECT @ID AS RptID , ID AS VehicleModelID , DescriptionEn	, DescriptionAr INTO #VehicleModels
		FROM FleetVehicleModel
	WHERE @VehicleModels LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleModels LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @VehicleModels LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @VehicleModels LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@VehicleModels , '') = ''
	BEGIN
		SET	@VehicleModels				= NULL
		SET @VehicleModelsDescriptionEn	= 'All'
		SET @VehicleModelsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @VehicleModelsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #VehicleModels
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @VehicleModelsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #VehicleModels
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	UPDATE FleetVehicleStatusRpt
		SET Companies						= @Companies					,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn		,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr		,
			VehicleSizes					= @VehicleSizes					,
			VehicleSizesDescriptionEn		= @VehicleSizesDescriptionEn	,
			VehicleSizesDescriptionAr		= @VehicleSizesDescriptionAr	,
			VehicleModels					= @VehicleModels				,
			VehicleModelsDescriptionEn		= @VehicleModelsDescriptionEn	,
			VehicleModelsDescriptionAr		= @VehicleModelsDescriptionAr
	WHERE ID = @ID

	IF @VehicleModels IS NOT NULL
	BEGIN
		DECLARE FleetVehicles CURSOR FOR 
			SELECT DISTINCT VehicleSizeID , VehicleModelID
				FROM FleetVehicles FV
					WHERE (@Companies				IS NULL 
							OR FV.CompanyID			IN (SELECT #Companies.CompanyID				FROM #Companies		WHERE RptID = @ID))	
					  AND (@VehicleSizes			IS NULL 
							OR FV.VehicleSizeID		IN (SELECT #VehicleSizes.VehicleSizeID		FROM #VehicleSizes	WHERE RptID = @ID))
					  AND (@VehicleModels			IS NULL 
							OR FV.VehicleModelID	IN (SELECT #VehicleModels.VehicleModelID	FROM #VehicleModels	WHERE RptID = @ID))

		OPEN FleetVehicles 

		FETCH NEXT FROM FleetVehicles INTO	@VehicleSizeID , @VehicleModelID
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			SET @FromDate_Temp = @FromDate

			WHILE (@FromDate_Temp <= @ToDate)
			BEGIN
			
				INSERT INTO FleetVehicleStatusTemp
					(	RptID			, CompanyID			, Date				, 
						VehicleSizeID	, VehicleModelID	, 
						TotalQty		, 
						WaitingQty		, 
						ConfirmedQty	, 
						AvailableQty	, 
						Indicator
					)
				VALUES
					(	@ID				, @CompanyID		, @FromDate_Temp	, 
						@VehicleSizeID	, @VehicleModelID	, 
						DBO.FleetVehicles_GetAllActive( @CompanyID , @FromDate_Temp , @VehicleSizeID , @VehicleModelID)	, 
						DBO.FleetVehicles_GetWaiting( @CompanyID , @FromDate_Temp , @VehicleSizeID , @VehicleModelID)	, 
						DBO.FleetVehicles_GetConfirmed( @CompanyID , @FromDate_Temp , @VehicleSizeID , @VehicleModelID)	, 
						DBO.FleetVehicles_GetAvailable( @CompanyID , @FromDate_Temp , @VehicleSizeID , @VehicleModelID)	, 
						NULL
					)

				SET @FromDate_Temp = DATEADD(DAY , 1 , @FromDate_Temp)
			END
						
			FETCH NEXT FROM FleetVehicles INTO	@VehicleSizeID , @VehicleModelID
		END
		CLOSE FleetVehicles 
		DEALLOCATE FleetVehicles
	END
	ELSE IF @VehicleModels IS NULL
	BEGIN
		DECLARE FleetVehicles CURSOR FOR 
			SELECT DISTINCT VehicleSizeID
				FROM FleetVehicles FV
					WHERE (@Companies				IS NULL 
							OR FV.CompanyID			IN (SELECT #Companies.CompanyID				FROM #Companies		WHERE RptID = @ID))	
					  AND (@VehicleSizes			IS NULL 
							OR FV.VehicleSizeID		IN (SELECT #VehicleSizes.VehicleSizeID		FROM #VehicleSizes	WHERE RptID = @ID))
		OPEN FleetVehicles 

		FETCH NEXT FROM FleetVehicles INTO	@VehicleSizeID
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			SET @VehicleModelID	= NULL

			SET @FromDate_Temp	= @FromDate

			WHILE (@FromDate_Temp <= @ToDate)
			BEGIN
			
				INSERT INTO FleetVehicleStatusTemp
					(	RptID			, CompanyID			, Date				, 
						VehicleSizeID	, VehicleModelID	, 
						TotalQty		, 
						WaitingQty		, 
						ConfirmedQty	, 
						AvailableQty	, 
						Indicator
					)
				VALUES
					(	@ID				, @CompanyID		, @FromDate_Temp	, 
						@VehicleSizeID	, @VehicleModelID	, 
						DBO.FleetVehicles_GetAllActive( @CompanyID , @FromDate_Temp , @VehicleSizeID , NULL)	, 
						DBO.FleetVehicles_GetWaiting( @CompanyID , @FromDate_Temp , @VehicleSizeID , NULL)		, 
						DBO.FleetVehicles_GetConfirmed( @CompanyID , @FromDate_Temp , @VehicleSizeID , NULL)	, 
						DBO.FleetVehicles_GetAvailable( @CompanyID , @FromDate_Temp , @VehicleSizeID , NULL)	, 
						NULL
					)

				SET @FromDate_Temp = DATEADD(DAY , 1 , @FromDate_Temp)
			END
						
			FETCH NEXT FROM FleetVehicles INTO	@VehicleSizeID
		END
		CLOSE FleetVehicles 
		DEALLOCATE FleetVehicles
	END

	UPDATE FleetVehicleStatusTemp
		SET Indicator	= (SELECT IndicatorImage FROM dbo.SysIndicatorDetails 
								WHERE (IndicatorID = 19) AND (FromValue <= AvailableQty) AND (ToValue >= AvailableQty)) 
	WHERE RptID = @ID

END


-- SQL_STORED_PROCEDURE FleetViolations_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolations_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code										VARCHAR(50)			DECLARE @FleetViolationsSeqID				INT	
	DECLARE	@ViolationStatusID							VARCHAR(50)			DECLARE @ViolationDate						DATE	
	DECLARE @VendInvoiceNo								VARCHAR(50)			DECLARE @ActionTypeID						VARCHAR(50)	

	DECLARE @AccountTypeID								VARCHAR(50)			DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID									INT			

	DECLARE @CashierID									INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser						INT					DECLARE @CashierEmpID						INT
	DECLARE @CashBookID									INT					DECLARE @CashBookStatusID					VARCHAR(50)

	DECLARE	@BankChequeID								INT					DECLARE	@BankChequeDate						DATE
	DECLARE	@BankChequeLedgerAccountID					INT

	DECLARE @Amount										DECIMAL(18,6)		DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)		DECLARE @DiscountPerUnit					DECIMAL(18,6)			
	DECLARE @DiscountTotal								DECIMAL(18,6)		DECLARE @DiscountTypeID						INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)
	
	DECLARE @TaxAmount									DECIMAL(18,6)
	
	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)			
		
	DECLARE @TransCount									INT					DECLARE	@ErrorMessage						VARCHAR(255)
	
	SELECT	@Code					= Code							, @ViolationStatusID		= ViolationStatusID					, 
			@ViolationDate			= ViolationDate					,
			@AccountTypeID			= AccountTypeID					, @AccountCode				= AccountCode						,
			@AccountID				= AccountID						, @VendInvoiceNo			= VendInvoiceNo						,
			@Amount					= ISNULL(Amount,0)				, @ActionTypeID				= ActionTypeID						,
			@DiscountPerUnit		= ISNULL(DiscountPerUnit, 0)	, @DiscountPercentage		= ISNULL(DiscountPercentage	, 0)	,
			@CurrencyID				= CurrencyID					, @ExchangeRate				= ExchangeRate
		FROM FleetViolations
	WHERE ID = @ID
	
	IF @ViolationStatusID =  'Created'
	BEGIN

	--- Genrate code for rent contract -- 
		IF @Code = '****'
		BEGIN
	
			SELECT @FleetViolationsSeqID  = FleetViolationsSeqID 
				FROM FleetParameter
			WHERE ID = 1
			
			IF @FleetViolationsSeqID  IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Violations Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم المخالفات غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence	@FleetViolationsSeqID		,
													@CompanyID					, @ViolationDate		, 
													@Code			OUTPUT		, @ErrorMessage OUTPUT	, 1
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			-- Update  Fleet Violations BY the new code 
			
			UPDATE FleetViolations
				SET Code = @Code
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

			IF @CurrencyID = @MainCurrencyID
			BEGIN

				SET @ExchangeRate = 1

			END
			ELSE
			BEGIN

				SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ViolationDate)

			END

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

		--### ### ### ### ### Currency ### ### ### ### ###
		UPDATE FleetViolations
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE ID = @ID

		-- ### ### ### Account Type ### ### ### START
		IF @AccountTypeID IS NOT NULL
		BEGIN

			IF @AccountCode IS NULL
			BEGIN
					
				IF @LanguageID = 1
					SET @ErrorMessage = 'Account Code is not defined'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب المدين غير معرف'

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

			IF @AccountTypeID = 'Cashier'
			BEGIN
				
				IF (SELECT StatusID FROM Cashiers WHERE ID = @AccountID) <> 'Active'
				BEGIN
						
					IF @LanguageID = 1
						SET @ErrorMessage = 'Cashier must be Active'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير يجب ان يكون فعال'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT @CashierMangaedByUser = MangaedByUser
					FROM Cashiers
				WHERE ID = @AccountID
								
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

			ELSE IF @AccountTypeID = 'Custody' 
			BEGIN

				IF (SELECT CustodyStatusID FROM CashCustodyTable WHERE ID = @AccountID) <> 'Paid'
				BEGIN
							
					IF @LanguageID = 1
						SET @ErrorMessage = 'Custody must be Paid'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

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
		-- ### ### ### Account Type ### ### ### END
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM FleetViolations 
		WHERE AccountID			= @AccountID
		  AND AccountTypeID		= 'Vendor'
		  AND VendInvoiceNo		= @VendInvoiceNo
		  AND ActionTypeID		= @ActionTypeID
		  AND ViolationStatusID	<> 'Rejected'
		  AND ID				<> @ID
	
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
		
			SET @ErrorMessage = 'Vendor invoice number exist before for this vendor, cannot enter it twoice.' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم فاتورة المورد موجود من قبل لنفس المورد ولايمكن إدخاله مرة ثانية'	
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @Amount <= 0
		BEGIN

			SET @Amount				= 0
			SET @DiscountTotal		= 0
			SET	@DiscountPercentage	= 0
			SET @DiscountPerUnit	= 0

		END

		SET @NetTotalBeforeDiscount	= @Amount 
		SET @DiscountTotal			= 0

		IF @DiscountPercentage > 0
		BEGIN
		
			SET @DiscountPerUnit	= 0

		END

		IF @Amount > 0
		BEGIN

			IF @DiscountPerUnit > 0
			BEGIN
		
				IF @DiscountPerUnit > @NetTotalBeforeDiscount OR @DiscountPerUnit < 0
					SET @DiscountPerUnit = 0

				SET @DiscountPercentage = @DiscountPerUnit * 100 / @NetTotalBeforeDiscount
				SET @DiscountTotal		= @DiscountPerUnit 

			END
	
			ELSE IF @DiscountPercentage > 0
			BEGIN
				IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
					SET @DiscountPercentage = 0

				SET @DiscountPerUnit	= @NetTotalBeforeDiscount					* @DiscountPercentage / 100
				SET @DiscountTotal		= @NetTotalBeforeDiscount					* @DiscountPercentage / 100
			END

			ELSE IF @DiscountTotal > 0
			BEGIN
				IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
					SET @DiscountTotal = 0

				SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
				SET @DiscountPerUnit	= @DiscountTotal		
			END

		END

		SET @MainCurrencyAmount					= @Amount * @ExchangeRate
		SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

		SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)
		SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

		SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
		SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

		SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
		SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)
		
		IF @DiscountTotal > @Amount
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END

		UPDATE FleetViolations
			SET Amount								= @Amount								,
				DiscountTotal						= @DiscountTotal						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				MainCurrencyAmount					= @MainCurrencyAmount					,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
				NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				NetTotalAfterTax					= @NetTotalAfterDiscount				,
				MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
				DiscountPerUnit						= @DiscountPerUnit						,
				DiscountPercentage					= @DiscountPercentage					,
				TaxAmount							= 0
		WHERE ID = @ID
		--1:---Calculate the amount with tax and discount----

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FleetViolations'	, @ID			, NULL			,
														NULL				, NULL			, NULL			,
														NULL				, NULL			, NULL			,
														@CompanyID			, @UserID		, @LanguageID
		 
	END
	
END



-- SQL_STORED_PROCEDURE FleetViolations_CreateVoucher

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolations_CreateVoucher]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationStatusID						VARCHAR(50)				DECLARE @VoucherDate					DATE				
	DECLARE @ViolationsCode							VARCHAR(50)				DECLARE @DriverEmpID					INT	
	DECLARE	@VehicleID								INT						DECLARE @DriverID						INT
	DECLARE @ViolationTypeID						INT						DECLARE @ActionTypeID					VARCHAR(50)
	DECLARE @CountryID								VARCHAR(50)				DECLARE @CityID							VARCHAR(50)
	DECLARE @VehicleTypeID							VARCHAR(50)				DECLARE @DeductionTypeID				INT

	DECLARE @AccountTypeID							VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID								INT						DECLARE @LedgerCompanyID				INT	

	DECLARE @CashierID								INT						DECLARE @CashierStatusID				VARCHAR(50)
	DECLARE @CashierMangaedByUser					INT						DECLARE @CashierEmpID					INT
	DECLARE @CashBookID								INT						DECLARE @CashBookStatusID				VARCHAR(50)

	DECLARE @CurrencyID_Bank						VARCHAR(4)				DECLARE @CurrencyControl				BIT

	DECLARE	@CustodyStatusID						VARCHAR(50)				DECLARE @CustodyEmpID					INT
	DECLARE	@Remaining								DECIMAL(18,9)			DECLARE	@AllowOverBalance				BIT

	DECLARE	@VendID									INT	
	DECLARE	@VendPostingProfileID					INT						DECLARE	@PaymentTermID					INT
	DECLARE	@VendInvoiceDueDate						DATE					DECLARE	@VendNameEn						VARCHAR(250)
	DECLARE	@VendNameAr								NVARCHAR(250)	

	DECLARE @Amount									DECIMAL(18,6)			DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)			DECLARE @NetTotalAfterTax				DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)			DECLARE @MainCurrencyAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)

	DECLARE @LedgerAccountID						INT

	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)	
	DECLARE	@ExchangeRate							DECIMAL(18, 6)
	DECLARE @DescriptionEn							VARCHAR(255)			DECLARE @DescriptionAr					VARCHAR(255)
	
	DECLARE @ID_Journal								INT						DECLARE @ID_Journal_Trans				INT	
	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate					DATE
	DECLARE @JournalNameID							INT						
	DECLARE @VoucherID								VARCHAR(50)

	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT		INT

	DECLARE @ID_Journal_Trans_Debit					INT						DECLARE @ID_Journal_Trans_Credit		INT

	DECLARE	@EmpCode								VARCHAR(50)				DECLARE	@EmpStatusID					VARCHAR(50)
	DECLARE @FullNameEn								VARCHAR(250)			DECLARE @FullNameAr						VARCHAR(250)	
	DECLARE	@PositionID								INT
	DECLARE	@ProjectID								INT						DECLARE @EmpCompanyID					INT

	DECLARE @VehicleStatusID						VARCHAR(50)				DECLARE @RentAgreementID				INT
	DECLARE @LastDriverID							INT						DECLARE @CurrentDriverID				INT
	DECLARE @LastDriverCode							VARCHAR(50)				DECLARE @CurrentDriverCode				VARCHAR(50)
	DECLARE @PlateNo								VARCHAR(50)				DECLARE	@OrgID							INT						
	DECLARE	@ProjectID_V							INT						DECLARE @LogDate						DATE
	
	DECLARE @ReferenceTableName						VARCHAR(250)			DECLARE @ReferenceTableRecordID			INT
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate					DATE
	DECLARE @Note									VARCHAR(500)

	DECLARE @EmpCurrencyID							VARCHAR(4)				DECLARE @EmpTransID						INT

	DECLARE	@ErrorMessage							VARCHAR(255)
	
	SELECT	@ViolationStatusID					= ViolationStatusID								, @VoucherDate				= ViolationDate							,
			@ViolationsCode						= Code											,
			@AccountTypeID						= AccountTypeID									, @AccountCode				= AccountCode							,
			@AccountID							= AccountID										,
			@DescriptionEn						= DescriptionEn									, @DescriptionAr			= DescriptionAr							,  
			@VehicleID							= VehicleID										, @DriverID					= DriverID								,
			@ViolationTypeID					= ViolationTypeID								, @ActionTypeID				= ActionTypeID							,
			@CountryID							= CountryID										, @CityID					= CityID								, 
			@Amount								= ISNULL(Amount,0)								, @NetTotalBeforeDiscount	= ISNULL(NetTotalBeforeDiscount,0)		, 
			@NetTotalAfterDiscount				= ISNULL(NetTotalAfterDiscount,0)				, @NetTotalAfterTax			= ISNULL(NetTotalAfterTax,0)			,
			@CurrencyID							= CurrencyID									, @ExchangeRate				= ExchangeRate							, 
			@MainCurrencyID						= MainCurrencyID								, @MainCurrencyAmount		= ISNULL(MainCurrencyAmount,0)			,
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	, @DeductionTypeID			= DeductionTypeID						,
			@MainCurrencyNetTotalAfterTax		= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
			@VoucherID							= LedgerVoucherID
		FROM FleetViolations
	WHERE ID = @ID

	SELECT	@VehicleTypeID		= VehicleTypeID		,
			@VehicleStatusID	= VehicleStatusID	, 
			@CurrentDriverID	= CurrentDriverID	, 
			@LastDriverID		= LastDriverID		,
			@RentAgreementID	= RentAgreementID	,
			@PlateNo			= PlateNo			,
			@OrgID				= OrgID				, 
			@ProjectID_V		= ProjectID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SELECT @LastDriverCode = Code
		FROM FleetDrivers
	WHERE ID = @LastDriverID

	SELECT @CurrentDriverCode = Code
		FROM FleetDrivers
	WHERE ID = @CurrentDriverID

	SELECT @DriverEmpID = EmpID
		FROM FleetDrivers
	WHERE ID = @DriverID

	SELECT	@EmpCode			= Code			, @EmpCompanyID		= EmpCompanyID	,
			@EmpStatusID		= EmpStatusID	, @EmpCurrencyID	= CurrencyID	,
			@FullNameEn			= FullNameEn	, @FullNameAr		= FullNameAr	,
			--@OrgID				= OrgID			, 
			@PositionID			= PositionID	,
			@ProjectID			= ProjectID
		FROM HrEmpTable
	WHERE ID = @DriverEmpID

	IF @ViolationStatusID =  'Requested'
	BEGIN
		
		IF @ActionTypeID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Action Type IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type IS NULL'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN

		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @CreatedUser			= @UserID
		SET @CreatedDate			= GETDATE()
		SET @ReferenceTableName		= 'FleetViolations'
		SET @ReferenceTableRecordID	= @ID

		IF @ID_Journal IS NULL
		BEGIN

			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID			= @ViolationsCode
			SET	@Note				= ''
			
			SET @ReferenceDocument	= NULL			SET @ReferenceDate		= NULL

			IF @ActionTypeID IN ('Deduct' , 'Expense') AND ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT
			END

		END
		ELSE 
		BEGIN
			
			DELETE Dimensions
				WHERE LinkedTable		= 'AccountJournalTrans'
				  AND LinkedRecordID	IN (SELECT ID FROM AccountJournalTrans WHERE AccountJournalID = @ID_Journal)

			DELETE AccountJournalTransDetails
				WHERE AccountJournalID = @ID_Journal

			DELETE AccountJournalTrans
				WHERE AccountJournalID = @ID_Journal

			UPDATE AccountJournals
				SET VoucherDate		= @VoucherDate			,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END
		
		-- ##### Debit - Journal Transactions ##### START
		IF @ActionTypeID NOT IN ('Deduct','Expense','None')
		BEGIN
			
			SET @ErrorMessage = 'Action Type is not defined in Ledger Type'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ActionTypeID = 'Deduct' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN

			IF @DriverID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Please Enter The Driver'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Please Enter The Driver'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @DriverEmpID IS NULL
			BEGIN
			
				SET @ErrorMessage = 'Employee is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الموظف غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@EmpStatusID , '-') <> 'On Duty'
			BEGIN
			
				SET @ErrorMessage =  'Employee Status Must Be On Duty'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'حالة الموظف يجب أن يكون فى دوام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @DeductionTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Deduction Type Is not defind'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاقتطاع غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID							,
			--													@ID_Journal_Trans		OUTPUT		, 0										,
			--													'Employee'							, @DriverEmpID							, 
			--													@NetTotalAfterDiscount				, 0										, 
			--													@MainCurrencyNetTotalAfterDiscount	, 0										, 
			--													@CurrencyID							, @ExchangeRate							,
			--													NULL								, NULL									,
			--													NULL								, 
			--													@DescriptionEn						, @DescriptionAr						, 
			--													NULL								, NULL									, 
			--													@DriverEmpID						, NULL									, 
			--													NULL								,
			--													NULL								, @DeductionTypeID						, 
			--													NULL								,
			--													0									, 0										,
			--													NULL								, 
			--													NULL								, NULL									,
			--													NULL								, NULL									, 
			--													NULL								, NULL									,
			--													NULL								, NULL									,
			--													NULL								,
			--													@ReferenceTableName					, @ReferenceTableRecordID				,
			--													''									,
			--													@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
			--													@EmpCompanyID						, @UserID								,
			--													@LanguageID							, @ErrorMessage					OUTPUT
				

			EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						, 
																@DriverEmpID				, @VoucherDate					,
																@DescriptionEn				, @DescriptionAr				,
																NULL						, @DeductionTypeID				, 
																'Manual'					, @NetTotalAfterTax				, 
																@VoucherDate				, 1								,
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
			
			--EXECUTE FleetVehiclelogs_CreateAutomatic 
			--			@VehicleID			, @VehicleStatusID			, 
			--			@CurrentDriverID	, @LastDriverID				,
			--			@DescriptionEn		, @DescriptionAr			, 
			--			@LogDate			, @NetTotalAfterTax			,
			--			0					, 0							,
			--			@RentAgreementID	, @ProjectID_V				,
			--			@OrgID				, @PlateNo					,
			--			@CurrentDriverCode	, @LastDriverCode			,
			--			NULL				, NULL						,
			--			NULL				, NULL						,
			--			@CompanyID			, @UserID					,
			--			@LanguageID			, @ErrorMessage		OUTPUT

		END

		ELSE IF @ActionTypeID = 'Expense' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			SELECT @LedgerAccountID = ViolationLedgerAccountID	
				FROM FleetPostingProfile
			WHERE VehicleTypeID = @VehicleTypeID

			IF @LedgerAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Expense Ledger Account is not defined in Fleet Posting Profile - Vehicle Type : '
											+ @VehicleTypeID
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المصاريف غير معرف في ملف ترحيل الاسطول - نوع السيارة : '
											+ @VehicleTypeID

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			EXECUTE AccountJournalTrans_CreateAutomatic		 0						, @ID_Journal					, @VoucherID		, 
															'Ledger'				, @LedgerAccountID				, 
															@NetTotalAfterDiscount	, 0								,
															0						, 0								, 
															@CurrencyID				, @ExchangeRate					,
															NULL					, NULL							, NULL				,
															@DescriptionAr			, @DescriptionEn				, 
															NULL					, NULL							, NULL				, 
															@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
															NULL					, @CompanyID					, 
															@UserID					, @LanguageID					, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			--EXECUTE FleetVehiclelogs_CreateAutomatic 
			--			@VehicleID			, @VehicleStatusID			, 
			--			@CurrentDriverID	, @LastDriverID				,
			--			@DescriptionEn		, @DescriptionAr			, 
			--			@LogDate			, @NetTotalAfterTax			,
			--			0					, 0							,
			--			@RentAgreementID	, @ProjectID_V				,
			--			@OrgID				, @PlateNo					,
			--			@CurrentDriverCode	, @LastDriverCode			,
			--			NULL				, NULL						,
			--			NULL				, NULL						,
			--			@CompanyID			, @UserID					,
			--			@LanguageID			, @ErrorMessage		OUTPUT

		END
		-- ##### Debit - Journal Transactions ##### END

		-- ##### Credit Transactions ##### START
		IF @ActionTypeID IN ('Deduct','Expense')
		BEGIN
			
			SET @LedgerCompanyID	= @CompanyID

			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Type is not defined'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountCode IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Code is not defined'

				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountTypeID = 'Cashier'
			BEGIN
			
				SET @CashierStatusID		= NULL
				SET @CashierMangaedByUser	= NULL
				SET @CashierEmpID			= NULL

				SELECT	@CashierStatusID		= StatusID			,
						@CashierMangaedByUser	= MangaedByUser		,
						@LedgerCompanyID		= CashierCompanyID
					FROM Cashiers
				WHERE ID = @AccountID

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

			ELSE IF @AccountTypeID = 'Custody'
			BEGIN
				
				SET @CustodyStatusID	= NULL
				SET @Remaining			= 0
				SET @AllowOverBalance	= 0

				SELECT	@CustodyStatusID	= CustodyStatusID					,
						@CustodyEmpID		= EmpID								,
						@Remaining			= ISNULL(Remaining			, 0)	,
						@AllowOverBalance	= ISNULL(AllowOverBalance	, 0)
					FROM CashCustodyTable
				WHERE ID = @AccountID

				IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
				BEGIN

					SET @ErrorMessage = 'Custody must be Paid'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@Remaining , 0) < ISNULL(@NetTotalAfterTax , 0) AND @AllowOverBalance = 0
				BEGIN
						
					SET @ErrorMessage = 'Custody Remaining must be greater than or equal Receipt Amount'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المتبقي في العهده يجب ان يكون اكبر او مساوي للمبلغ المستلم'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
					
				END
				
				--EXECUTE CashCustodyTable_PaymentAutomatic	@AccountID					, @CustodyEmpID				, 
				--											@VoucherDate				, @NetTotalAfterTax			, 
				--											@DescriptionEn				, @DescriptionAr			,
				--											@CurrencyID					, @MainCurrencyID			, 
				--											@ExchangeRate				, NULL						,
				--											NULL						, NULL						,
				--											NULL						, NULL						, 
				--											NULL						, NULL						,
				--											NULL						, NULL						,
				--											@ReferenceTableName			, @ReferenceTableRecordID	, 
				--											@CompanyID					, @LanguageID				, 
				--											@ErrorMessage	OUTPUT	

			END
			
			ELSE IF @AccountTypeID = 'Bank'
			BEGIN

				SELECT	@LedgerCompanyID		= BankCompanyID	,
						@CurrencyID_Bank		= CurrencyID				,
						@CurrencyControl		= ISNULL(CurrencyControl, 0)
					FROM BankTable
				WHERE ID = @AccountID

				IF @CurrencyControl = 1 AND (@CurrencyID_Bank <> @CurrencyID)
				BEGIN
					
					SET @ErrorMessage =  ' Bank Currency Not Equal Violation Currency'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'عملة البنك لا تساوي عملة المخالفة '
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Bank' , 'Cashier' , 'Custody' , 'Customer' , 'Vendor' , 'Ledger')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Ledger, Bank, Cashier , Custody , Vendor or Customer'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون حسابات، بنك، كاشير، عهده، موردين او عملاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@AccountTypeID					, @AccountID							,
																	0								, @NetTotalAfterTax						,
																	0								, @MainCurrencyNetTotalAfterTax			,
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn					, @DescriptionAr						, 
																	@ProjectID						, NULL									, 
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
																	@LedgerCompanyID				, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT
			

				IF @AccountTypeID = 'Vendor'
				BEGIN
				
					EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
																		0								, @NetTotalAfterTax					,
																		0								, @MainCurrencyNetTotalAfterTax		,
																		@CurrencyID						, @ExchangeRate						,
																		@ID_Journal_Trans				, 								
																		@ReferenceTableName				, @ReferenceTableRecordID			,
																		'Journal Trans'					, @ID_Journal_Trans					,
																		NULL							, 0									, 
																		''								, 0									, 
																		@VoucherDate					, @VoucherDate						, 
																		0								, @LedgerCompanyID					,
																		@UserID							, @LanguageID
			
				END
				
				-- ### ### Intercompany ### ### START
				IF @CompanyID <> @LedgerCompanyID
				BEGIN

					EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
																	@CompanyID							, @LedgerCompanyID						, 
																	@NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax			,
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

			END

		END
		-- ##### Credit Transactions ##### END

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetViolations'	, @ID		, @ID_Journal	, 
														@VoucherID			, 'Created'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		END

		UPDATE FleetViolations
			SET LedgerVoucherID	= @VoucherID
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE FleetViolations_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolations_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationStatusID						VARCHAR(50)				DECLARE @VoucherDate					DATE				
	DECLARE @ViolationsCode							VARCHAR(50)				DECLARE @DriverEmpID					INT	
	DECLARE	@VehicleID								INT						DECLARE @DriverID						INT
	DECLARE @ViolationTypeID						INT						DECLARE @ActionTypeID					VARCHAR(50)
	DECLARE @CountryID								VARCHAR(50)				DECLARE @CityID							VARCHAR(50)
	DECLARE @VehicleTypeID							VARCHAR(50)				DECLARE @DeductionTypeID				INT

	DECLARE @AccountTypeID							VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID								INT						DECLARE @LedgerCompanyID				INT	

	DECLARE @CashierID								INT						DECLARE @CashierStatusID				VARCHAR(50)
	DECLARE @CashierMangaedByUser					INT						DECLARE @CashierEmpID					INT
	DECLARE @CashBookID								INT						DECLARE @CashBookStatusID				VARCHAR(50)

	DECLARE @CurrencyID_Bank						VARCHAR(4)				DECLARE @CurrencyControl				BIT

	DECLARE	@CustodyStatusID						VARCHAR(50)				DECLARE @CustodyEmpID					INT
	DECLARE	@Remaining								DECIMAL(18,9)			DECLARE	@AllowOverBalance				BIT

	DECLARE	@VendID									INT	
	DECLARE	@VendPostingProfileID					INT						DECLARE	@PaymentTermID					INT
	DECLARE	@VendInvoiceDueDate						DATE					DECLARE	@VendNameEn						VARCHAR(250)
	DECLARE	@VendNameAr								NVARCHAR(250)	

	DECLARE @Amount									DECIMAL(18,6)			DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)			DECLARE @NetTotalAfterTax				DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)			DECLARE @MainCurrencyAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)

	DECLARE @LedgerAccountID						INT

	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)	
	DECLARE	@ExchangeRate							DECIMAL(18, 6)
	DECLARE @DescriptionEn							VARCHAR(255)			DECLARE @DescriptionAr					VARCHAR(255)
	
	DECLARE @ID_Journal								INT						DECLARE @ID_Journal_Trans				INT	
	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate					DATE
	DECLARE @JournalNameID							INT						
	DECLARE @VoucherID								VARCHAR(50)

	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT		INT

	DECLARE @ID_Journal_Trans_Debit					INT						DECLARE @ID_Journal_Trans_Credit		INT

	DECLARE	@EmpCode								VARCHAR(50)				DECLARE	@EmpStatusID					VARCHAR(50)
	DECLARE @FullNameEn								VARCHAR(250)			DECLARE @FullNameAr						VARCHAR(250)	
	DECLARE	@PositionID								INT
	DECLARE	@ProjectID								INT						DECLARE @EmpCompanyID					INT

	DECLARE @VehicleStatusID						VARCHAR(50)				DECLARE @RentAgreementID				INT
	DECLARE @LastDriverID							INT						DECLARE @CurrentDriverID				INT
	DECLARE @LastDriverCode							VARCHAR(50)				DECLARE @CurrentDriverCode				VARCHAR(50)
	DECLARE @PlateNo								VARCHAR(50)				DECLARE	@OrgID							INT						
	DECLARE	@ProjectID_V							INT						DECLARE @LogDate						DATE
	
	DECLARE @ReferenceTableName						VARCHAR(250)			DECLARE @ReferenceTableRecordID			INT
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate					DATE
	DECLARE @Note									VARCHAR(500)

	DECLARE @EmpCurrencyID							VARCHAR(4)				DECLARE @EmpTransID						INT

	DECLARE	@ErrorMessage							VARCHAR(255)
	
	SELECT	@ViolationStatusID					= ViolationStatusID								, @VoucherDate				= ViolationDate							,
			@ViolationsCode						= Code											,
			@AccountTypeID						= AccountTypeID									, @AccountCode				= AccountCode							,
			@AccountID							= AccountID										,
			@DescriptionEn						= DescriptionEn									, @DescriptionAr			= DescriptionAr							,  
			@VehicleID							= VehicleID										, @DriverID					= DriverID								,
			@ViolationTypeID					= ViolationTypeID								, @ActionTypeID				= ActionTypeID							,
			@CountryID							= CountryID										, @CityID					= CityID								, 
			@Amount								= ISNULL(Amount,0)								, @NetTotalBeforeDiscount	= ISNULL(NetTotalBeforeDiscount,0)		, 
			@NetTotalAfterDiscount				= ISNULL(NetTotalAfterDiscount,0)				, @NetTotalAfterTax			= ISNULL(NetTotalAfterTax,0)			,
			@CurrencyID							= CurrencyID									, @ExchangeRate				= ExchangeRate							, 
			@MainCurrencyID						= MainCurrencyID								, @MainCurrencyAmount		= ISNULL(MainCurrencyAmount,0)			,
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	, @DeductionTypeID			= DeductionTypeID						,
			@MainCurrencyNetTotalAfterTax		= ISNULL(MainCurrencyNetTotalAfterTax,0)		,
			@VoucherID							= LedgerVoucherID 
		FROM FleetViolations
	WHERE ID = @ID

	SELECT	@VehicleTypeID		= VehicleTypeID		,
			@VehicleStatusID	= VehicleStatusID	, 
			@CurrentDriverID	= CurrentDriverID	, 
			@LastDriverID		= LastDriverID		,
			@RentAgreementID	= RentAgreementID	,
			@PlateNo			= PlateNo			,
			@OrgID				= OrgID				, 
			@ProjectID_V		= ProjectID
		FROM FleetVehicles
	WHERE ID = @VehicleID

	SELECT @LastDriverCode = Code
		FROM FleetDrivers
	WHERE ID = @LastDriverID

	SELECT @CurrentDriverCode = Code
		FROM FleetDrivers
	WHERE ID = @CurrentDriverID

	SELECT @DriverEmpID = EmpID
		FROM FleetDrivers
	WHERE ID = @DriverID

	SELECT	@EmpCode			= Code			, @EmpCompanyID		= EmpCompanyID	,
			@EmpStatusID		= EmpStatusID	, @EmpCurrencyID	= CurrencyID	,
			@FullNameEn			= FullNameEn	, @FullNameAr		= FullNameAr	,
			--@OrgID				= OrgID			, 
			@PositionID			= PositionID	,
			@ProjectID			= ProjectID
		FROM HrEmpTable
	WHERE ID = @DriverEmpID

	IF @ViolationStatusID =  'Requested'
	BEGIN
		
		IF @ActionTypeID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Action Type IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type IS NULL'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN

		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @CreatedUser			= @UserID
		SET @CreatedDate			= GETDATE()
		SET @ReferenceTableName		= 'FleetViolations'
		SET @ReferenceTableRecordID	= @ID

		IF @ID_Journal IS NULL
		BEGIN

			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID			= @ViolationsCode
			SET	@Note				= ''
			
			SET @ReferenceDocument	= NULL			SET @ReferenceDate		= NULL

			IF @ActionTypeID IN ('Deduct' , 'Expense') AND ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT
			END

		END
		ELSE 
		BEGIN
			
			DELETE Dimensions
				WHERE LinkedTable		= 'AccountJournalTrans'
				  AND LinkedRecordID	IN (SELECT ID FROM AccountJournalTrans WHERE AccountJournalID = @ID_Journal)

			DELETE AccountJournalTransDetails
				WHERE AccountJournalID = @ID_Journal

			DELETE AccountJournalTrans
				WHERE AccountJournalID = @ID_Journal

			UPDATE AccountJournals
				SET VoucherDate		= @VoucherDate			,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END
		
		-- ##### Debit - Journal Transactions ##### START
		IF @ActionTypeID NOT IN ('Deduct','Expense','None')
		BEGIN
			
			SET @ErrorMessage = 'Action Type is not defined in Ledger Type'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ActionTypeID = 'Deduct' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN

			IF @DriverID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Please Enter The Driver'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Please Enter The Driver'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @DriverEmpID IS NULL
			BEGIN
			
				SET @ErrorMessage = 'Employee is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الموظف غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@EmpStatusID , '-') <> 'On Duty'
			BEGIN
			
				SET @ErrorMessage =  'Employee Status Must Be On Duty'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'حالة الموظف يجب أن يكون فى دوام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @DeductionTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Deduction Type Is not defind'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاقتطاع غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			--EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID							,
			--													@ID_Journal_Trans		OUTPUT		, 0										,
			--													'Employee'							, @DriverEmpID							, 
			--													@NetTotalAfterDiscount				, 0										, 
			--													@MainCurrencyNetTotalAfterDiscount	, 0										, 
			--													@CurrencyID							, @ExchangeRate							,
			--													NULL								, NULL									,
			--													NULL								, 
			--													@DescriptionEn						, @DescriptionAr						, 
			--													NULL								, NULL									, 
			--													@DriverEmpID						, NULL									, 
			--													NULL								,
			--													NULL								, @DeductionTypeID						, 
			--													NULL								,
			--													0									, 0										,
			--													NULL								, 
			--													NULL								, NULL									,
			--													NULL								, NULL									, 
			--													NULL								, NULL									,
			--													NULL								, NULL									,
			--													NULL								,
			--													@ReferenceTableName					, @ReferenceTableRecordID				,
			--													''									,
			--													@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
			--													@EmpCompanyID						, @UserID								,
			--													@LanguageID							, @ErrorMessage					OUTPUT
				

			EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'						, 
														@DriverEmpID				, @VoucherDate					,
														@DescriptionEn				, @DescriptionAr				,
														NULL						, @DeductionTypeID				, 
														'Manual'					, @NetTotalAfterTax				, 
														@VoucherDate				, 1								,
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
			
			EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, @NetTotalAfterTax			,
						0					, 0							,
						@RentAgreementID	, @ProjectID_V				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT

		END

		ELSE IF @ActionTypeID = 'Expense' AND ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			SELECT @LedgerAccountID = ViolationLedgerAccountID	
				FROM FleetPostingProfile
			WHERE VehicleTypeID = @VehicleTypeID

			IF @LedgerAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Expense Ledger Account is not defined in Fleet Posting Profile - Vehicle Type : '
											+ @VehicleTypeID
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المصاريف غير معرف في ملف ترحيل الاسطول - نوع السيارة : '
											+ @VehicleTypeID

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			EXECUTE AccountJournalTrans_CreateAutomatic		 0						, @ID_Journal					, @VoucherID		, 
															'Ledger'				, @LedgerAccountID				, 
															@NetTotalAfterDiscount	, 0								,
															0						, 0								, 
															@CurrencyID				, @ExchangeRate					,
															NULL					, NULL							, NULL				,
															@DescriptionAr			, @DescriptionEn				, 
															NULL					, NULL							, NULL				, 
															@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
															NULL					, @CompanyID					, 
															@UserID					, @LanguageID					, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			EXECUTE FleetVehiclelogs_CreateAutomatic 
						@VehicleID			, @VehicleStatusID			, 
						@CurrentDriverID	, @LastDriverID				,
						@DescriptionEn		, @DescriptionAr			, 
						@LogDate			, @NetTotalAfterTax			,
						0					, 0							,
						@RentAgreementID	, @ProjectID_V				,
						@OrgID				, @PlateNo					,
						@CurrentDriverCode	, @LastDriverCode			,
						NULL				, NULL						,
						NULL				, NULL						,
						@CompanyID			, @UserID					,
						@LanguageID			, @ErrorMessage		OUTPUT

		END
		-- ##### Debit - Journal Transactions ##### END

		-- ##### Credit Transactions ##### START
		IF @ActionTypeID IN ('Deduct','Expense')
		BEGIN
			
			SET @LedgerCompanyID	= @CompanyID

			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Type is not defined'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountCode IS NULL
			BEGIN

				SET @ErrorMessage = 'Account Code is not defined'

				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountTypeID = 'Cashier'
			BEGIN
			
				SET @CashierStatusID		= NULL
				SET @CashierMangaedByUser	= NULL
				SET @CashierEmpID			= NULL

				SELECT	@CashierStatusID		= StatusID			,
						@CashierMangaedByUser	= MangaedByUser		,
						@LedgerCompanyID		= CashierCompanyID
					FROM Cashiers
				WHERE ID = @AccountID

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

			ELSE IF @AccountTypeID = 'Custody'
			BEGIN
				
				SET @CustodyStatusID	= NULL
				SET @Remaining			= 0
				SET @AllowOverBalance	= 0

				SELECT	@CustodyStatusID	= CustodyStatusID					,
						@CustodyEmpID		= EmpID								,
						@Remaining			= ISNULL(Remaining			, 0)	,
						@AllowOverBalance	= ISNULL(AllowOverBalance	, 0)
					FROM CashCustodyTable
				WHERE ID = @AccountID

				IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
				BEGIN

					SET @ErrorMessage = 'Custody must be Paid'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@Remaining , 0) < ISNULL(@NetTotalAfterTax , 0) AND @AllowOverBalance = 0
				BEGIN
						
					SET @ErrorMessage = 'Custody Remaining must be greater than or equal Receipt Amount'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المتبقي في العهده يجب ان يكون اكبر او مساوي للمبلغ المستلم'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
					
				END
				
				EXECUTE CashCustodyTable_PaymentAutomatic	@AccountID					, @CustodyEmpID				, 
															@VoucherDate				, @NetTotalAfterTax			, 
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
			
			ELSE IF @AccountTypeID = 'Bank'
			BEGIN

				SELECT	@LedgerCompanyID		= BankCompanyID	,
						@CurrencyID_Bank		= CurrencyID				,
						@CurrencyControl		= ISNULL(CurrencyControl, 0)
					FROM BankTable
				WHERE ID = @AccountID

				IF @CurrencyControl = 1 AND (@CurrencyID_Bank <> @CurrencyID)
				BEGIN
					
					SET @ErrorMessage =  ' Bank Currency Not Equal Violation Currency'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'عملة البنك لا تساوي عملة المخالفة '
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Bank' , 'Cashier' , 'Custody' , 'Customer' , 'Vendor' , 'Ledger')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Ledger, Bank, Cashier , Custody , Vendor or Customer'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون حسابات، بنك، كاشير، عهده، موردين او عملاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@AccountTypeID					, @AccountID							,
																	0								, @NetTotalAfterTax						,
																	0								, @MainCurrencyNetTotalAfterTax			,
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn					, @DescriptionAr						, 
																	@ProjectID						, NULL									, 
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
																	@LedgerCompanyID				, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT
			

				IF @AccountTypeID = 'Vendor'
				BEGIN
				
					EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
																		0								, @NetTotalAfterTax					,
																		0								, @MainCurrencyNetTotalAfterTax		,
																		@CurrencyID						, @ExchangeRate						,
																		@ID_Journal_Trans				, 								
																		@ReferenceTableName				, @ReferenceTableRecordID			,
																		'Journal Trans'					, @ID_Journal_Trans					,
																		NULL							, 0									, 
																		''								, 0									, 
																		@VoucherDate					, @VoucherDate						, 
																		0								, @LedgerCompanyID					,
																		@UserID							, @LanguageID
			
				END
				
				-- ### ### Intercompany ### ### START
				IF @CompanyID <> @LedgerCompanyID
				BEGIN

					EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
																	@CompanyID							, @LedgerCompanyID						, 
																	@NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax			,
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

			END

		END
		-- ##### Credit Transactions ##### END

		IF @ID_Journal IS NOT NULL
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetViolations'	, @ID		, @ID_Journal	, 
														@VoucherID			, 'Posted'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID
		END

		UPDATE FleetViolations
			SET ViolationStatusID		= 'Posted'		,
				LedgerVoucherID			= @VoucherID	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()		,
				EmpTransID				= @EmpTransID
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE FleetViolations_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolations_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationStatusID			VARCHAR(50)			DECLARE @ViolationDate					DATE				
	DECLARE @DriverID					INT					DECLARE	@ActionTypeID					VARCHAR(50)

	DECLARE @EmpID						INT

	DECLARE	@DimensionID				INT
	DECLARE	@ReferenceTableName_Dim		VARCHAR(250)		DECLARE @ReferenceTableRecordID_Dim		INT
	DECLARE	@ReferenceTableName			VARCHAR(250)		DECLARE @ReferenceTableRecordID			INT

	DECLARE	@ErrorMessage				VARCHAR(255)
	
	SELECT	@ViolationStatusID		= ViolationStatusID , 
			@ViolationDate			= ViolationDate		,
			@DriverID				= DriverID			,
			@ActionTypeID			= ActionTypeID						
		FROM FleetViolations
	WHERE ID = @ID
	
	SELECT @EmpID = EmpID
		FROM FleetDrivers
	WHERE ID = @DriverID

	SET @ReferenceTableName			= 'FleetViolations'
	SET @ReferenceTableRecordID		= @ID

	IF @ViolationStatusID =  'Created'
	BEGIN
		
		IF @EmpID IS NOT NULL
		BEGIN
			
			SET @ReferenceTableName_Dim		= 'HrEmpTable'
			SET @ReferenceTableRecordID_Dim	=  @EmpID

			DELETE Dimensions
				WHERE LinkedTable		= @ReferenceTableName
				  AND LinkedRecordID	= @ID 

			DELETE Dimensions
				WHERE ReferenceTableName		= @ReferenceTableName
				  AND ReferenceTableRecordID	= @ID 

			EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim	, @ReferenceTableRecordID_Dim	,
														NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
														1			, 1							,
														@CompanyID	, @UserID					, @LanguageID

		END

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
														0							, 0								,
														0							,
														0							, NULL							,
														0							, 0								,
														0							, 0								,
														NULL						, NULL							,
														NULL						,
														NULL						, 
														@ReferenceTableName			, @ReferenceTableRecordID		,
														1							, 1								,
														'FleetViolations'			, @ID							,
														@ReferenceTableName			, @ReferenceTableRecordID		,
														@UserID						, NULL							,
														0							,
														@CompanyID					, @UserID						,
														@LanguageID					, @ErrorMessage	OUTPUT

		UPDATE FleetViolations
			SET ViolationStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE FleetViolations_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created  '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetViolations_Reject

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolations_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationsStatusID		VARCHAR(50)		DECLARE @ViolationsDate			DATE				

	DECLARE @ID_Journal				INT				DECLARE @VoucherID				VARCHAR(50)
	
	DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@ViolationsStatusID		= ViolationStatusID , 
			@ViolationsDate			= ViolationDate		,
			@VoucherID				= LedgerVoucherID
		FROM FleetViolations
	WHERE ID = @ID

	IF @ViolationsStatusID IN ('Created' , 'Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FleetViolations'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FADepreciations'
			  AND MainReferenceTableRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		UPDATE FleetViolations
			SET ViolationStatusID	= 'Rejected'	,
				PostedDate			= GETDATE()		,
				PostedUser			= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created or Requested '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة او مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetViolations_ReturnBeginStep

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolations_ReturnBeginStep]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationsStatusID		VARCHAR(50)		DECLARE @ViolationsDate			DATE				

	DECLARE @ID_Journal				INT				DECLARE @VoucherID				VARCHAR(50)
	
	DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@ViolationsStatusID		= ViolationStatusID , 
			@ViolationsDate			= ViolationDate		,
			@VoucherID				= LedgerVoucherID
		FROM FleetViolations
	WHERE ID = @ID

	IF @ViolationsStatusID IN ('Created' , 'Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FleetViolations'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT

		UPDATE FleetViolations
			SET ViolationStatusID	= 'Created'	
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created or Requested '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة او مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetViolationWizard_Clear

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolationWizard_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationsStatusID			VARCHAR(50)			
	DECLARE @ViolationsDate				DATE				DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@ViolationsStatusID		= ViolationStatusID , 
			@ViolationsDate			= ViolationDate
		FROM FleetViolationWizard
	WHERE ID = @ID

	IF @ViolationsStatusID IN ('Created' , 'Fetched')
	BEGIN
		
		DELETE FROM FleetViolationWizardImport
			WHERE ViolationWizardID = @ID

		DELETE FROM FleetViolations
			WHERE ViolationWizardID = @ID

		UPDATE FleetViolationWizard
			SET ViolationStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created , Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة، مسحوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetViolationWizard_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolationWizard_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)			DECLARE @FleetViolationWizardSeqID			INT
	DECLARE	@ViolationStatusID				VARCHAR(50)			DECLARE @ViolationDate						DATE

	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE @CashierID						INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser			INT					DECLARE @CashierEmpID						INT
	DECLARE @CashBookID						INT					DECLARE @CashBookStatusID					VARCHAR(50)

	DECLARE @NetTotal						DECIMAL(18,6)		DECLARE @MainCurrencyNetTotal				DECIMAL(18,6)

	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID					VARCHAR(4)

	DECLARE @TransID						INT
	DECLARE @TransCount						INT					DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@Code					= Code						, @ViolationStatusID		= ViolationStatusID			,
			@ViolationDate			= ViolationDate				,
			@AccountTypeID			= AccountTypeID				, @AccountCode				= AccountCode				,
			@AccountID				= AccountID					,
			@CurrencyID				= CurrencyID				, @ExchangeRate				= ExchangeRate
		FROM FleetViolationWizard
	WHERE ID = @ID

	IF @ViolationStatusID = 'Created'
	BEGIN

		-- Genrate code for rent contract --
		IF @Code = '****'
		BEGIN

			SELECT @FleetViolationWizardSeqID = FleetViolationWizardSeqID
				FROM FleetParameter
			WHERE ID = 1
			
			IF @FleetViolationWizardSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Violation Wizard Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم معالج المخالفات غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence	@FleetViolationWizardSeqID	,
													@CompanyID					, @ViolationDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			-- Update  Fleet Violations BY the new code 

			UPDATE FleetViolationWizard
				SET Code = @Code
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ViolationDate)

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

		--### ### ### ### ### Currency ### ### ### ### ###
		UPDATE FleetViolationWizard
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate
		WHERE ID = @ID

		-- ### ### ### Account Type ### ### ### START
		IF @AccountTypeID IS NOT NULL
		BEGIN

			IF @AccountCode IS NULL
			BEGIN
					
				IF @LanguageID = 1
					SET @ErrorMessage = 'To Account Code is not defined'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب المدين غير معرف'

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

			IF @AccountTypeID = 'Cashier'
			BEGIN

				IF (SELECT StatusID FROM Cashiers WHERE ID = @AccountID) <> 'Active'
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = 'Cashier must be Active'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير يجب ان يكون فعال'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT @CashierMangaedByUser = MangaedByUser
					FROM Cashiers
				WHERE ID = @AccountID
								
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

			ELSE IF @AccountTypeID = 'Custody' 
			BEGIN

				IF (SELECT CustodyStatusID FROM CashCustodyTable WHERE ID = @AccountID) <> 'Paid'
				BEGIN
							
					IF @LanguageID = 1
						SET @ErrorMessage = 'Custody must be Paid'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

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
		-- ### ### ### Account Type ### ### ### END

		UPDATE FleetViolations
			SET AccountTypeID	= @AccountTypeID	,
				AccountCode		= @AccountCode		,
				AccountID		= @AccountID		,
				CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate				
		WHERE ViolationWizardID = @ID

		DECLARE FleetViolations CURSOR FOR
			SELECT ID
				FROM FleetViolations
					WHERE ViolationWizardID = @ID
	
		OPEN FleetViolations

		FETCH NEXT FROM FleetViolations INTO @TransID

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			UPDATE FleetViolations
				SET Code = @Code + '-' + CONVERT(VARCHAR(10), @TransID)
			WHERE ID = @TransID

			EXECUTE FleetViolations_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM FleetViolations INTO @TransID

		END

		CLOSE FleetViolations
		DEALLOCATE FleetViolations

		SELECT	@NetTotal				= SUM(ISNULL(NetTotalAfterTax				, 0))	,
				@MainCurrencyNetTotal	= SUM(ISNULL(MainCurrencyNetTotalAfterTax	, 0))
			FROM FleetViolations
		WHERE ViolationWizardID = @ID
		  AND ActionTypeID		IN ('Deduct','Expense')

		SET @NetTotal				= ISNULL(@NetTotal				, 0)
		SET @MainCurrencyNetTotal	= ISNULL(@MainCurrencyNetTotal	, 0)

		UPDATE FleetViolationWizard
			SET NetTotal				= @NetTotal				,
				MainCurrencyNetTotal	= @MainCurrencyNetTotal
		WHERE ID = @ID

	END
	
END



-- SQL_STORED_PROCEDURE FleetViolationWizard_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolationWizard_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationStatusID						VARCHAR(50)				DECLARE @VoucherDate					DATE				
	DECLARE @Code									VARCHAR(50)				DECLARE @DriverEmpID					INT	
	DECLARE	@VehicleID								INT						DECLARE @DriverID						INT
	DECLARE @ViolationTypeID						INT						DECLARE @ActionTypeID					VARCHAR(50)
	DECLARE @CountryID								VARCHAR(50)				DECLARE @CityID							VARCHAR(50)
	DECLARE @VehicleTypeID							VARCHAR(50)				DECLARE @DeductionTypeID				INT

	DECLARE @AccountTypeID							VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID								INT						DECLARE @LedgerCompanyID				INT	

	DECLARE @CashierID								INT						DECLARE @CashierStatusID				VARCHAR(50)
	DECLARE @CashierMangaedByUser					INT						DECLARE @CashierEmpID					INT
	DECLARE @CashBookID								INT						DECLARE @CashBookStatusID				VARCHAR(50)

	DECLARE @CurrencyID_Bank						VARCHAR(4)				DECLARE @CurrencyControl				BIT

	DECLARE	@CustodyStatusID						VARCHAR(50)				DECLARE @CustodyEmpID					INT
	DECLARE	@Remaining								DECIMAL(18,9)			DECLARE	@AllowOverBalance				BIT

	DECLARE @NetTotal								DECIMAL(18,6)			DECLARE @MainCurrencyNetTotal			DECIMAL(18,6)
	
	DECLARE @ViolationID							INT						DECLARE @ViolationCode					VARCHAR(50)
	DECLARE @FleetViolationsSeqID					INT
	DECLARE @Amount									DECIMAL(18,6)			DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)			DECLARE @NetTotalAfterTax				DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)			DECLARE @MainCurrencyAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)

	DECLARE	@EmpCode								VARCHAR(50)				DECLARE	@EmpStatusID					VARCHAR(50)
	DECLARE @FullNameEn								VARCHAR(250)			DECLARE @FullNameAr						VARCHAR(250)	
	DECLARE	@OrgID									INT						DECLARE	@PositionID						INT
	DECLARE	@ProjectID								INT						DECLARE @EmpCompanyID					INT

	DECLARE @VehicleStatusID						VARCHAR(50)				DECLARE @RentAgreementID				INT
	DECLARE @LastDriverID							INT						DECLARE @CurrentDriverID				INT
	DECLARE @LogDate								DATE
	
	DECLARE @LedgerAccountID						INT

	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)	
	DECLARE	@ExchangeRate							DECIMAL(18, 6)

	DECLARE @DescriptionEn							VARCHAR(255)			DECLARE @DescriptionAr					VARCHAR(255)
	DECLARE @DescriptionEn_T						VARCHAR(255)			DECLARE @DescriptionAr_T				VARCHAR(255)

	DECLARE @ID_Journal								INT						DECLARE @ID_Journal_Trans				INT	
	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceDate					DATE
	DECLARE @JournalNameID							INT						
	DECLARE @VoucherID								VARCHAR(50)

	DECLARE @LedgerAccountID_OUT					INT						DECLARE @OffsetLedgerAccountID_OUT		INT

	DECLARE @ID_Journal_Trans_Debit					INT						DECLARE @ID_Journal_Trans_Credit		INT

	DECLARE @ReferenceTableName						VARCHAR(250)			DECLARE @ReferenceTableRecordID			INT
	DECLARE @CreatedUser							INT						DECLARE @CreatedDate					DATE
	DECLARE @Note									VARCHAR(500)

	DECLARE @EmpCurrencyID							VARCHAR(4)				DECLARE @EmpTransID						INT

	DECLARE @TransCount								INT						DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@ViolationStatusID			= ViolationStatusID			, @VoucherDate				= ViolationDate							,
			@Code						= Code						,
			@AccountTypeID				= AccountTypeID				, @AccountCode				= AccountCode							,
			@AccountID					= AccountID					,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr			= DescriptionAr							,  
			@NetTotal					= ISNULL(NetTotal,0)		, @MainCurrencyNetTotal		= ISNULL(MainCurrencyNetTotal,0)		, 
			@CurrencyID					= CurrencyID				, @ExchangeRate				= ExchangeRate							, 
			@MainCurrencyID				= MainCurrencyID	 
		FROM FleetViolationWizard
	WHERE ID = @ID

	SET @LogDate = GETDATE()

	IF @ViolationStatusID =  'Requested'
	BEGIN
		
		SELECT @FleetViolationsSeqID  = FleetViolationsSeqID 
			FROM FleetParameter
		WHERE ID = 1
			
		IF @FleetViolationsSeqID  IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Fleet Violations Sequence Is Not Defined In Fleet Parameter'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'تسلسل رقم المخالفات غير معرف فى متغيرات النقل' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		BEGIN
			
			SELECT @JournalNameID = FleetInvoiceJN					
				FROM FleetParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @Code
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			SET @CreatedUser			= @UserID		SET @CreatedDate			= GETDATE()

			SET @ReferenceTableName		= 'FleetViolationWizard'
			SET @ReferenceTableRecordID	= @ID
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM FleetViolations
			WHERE ViolationWizardID = @ID
			  AND ActionTypeID		IN ('Deduct','Expense')

			IF ISNULL(@NetTotal, 0) > 0 AND ISNULL(@TransCount, 0) > 0
			BEGIN
				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT
			END
		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END
		
		DECLARE FleetViolations CURSOR FOR
			SELECT	FVio.ID											, FVio.DescriptionEn							, FVio.DescriptionAr	,  
					FVio.VehicleID									, FVio.DriverID									, FVio.ViolationTypeID	, 
					FVio.ActionTypeID								, FVio.CountryID								, FVio.CityID			, 
					FVio.DeductionTypeID							, FVcl.VehicleTypeID							, FVcl.VehicleStatusID	, 
					FVcl.CurrentDriverID							, FVcl.LastDriverID								,
					ISNULL(FVio.Amount,0)							, ISNULL(FVio.NetTotalBeforeDiscount,0)			, 
					ISNULL(FVio.NetTotalAfterDiscount,0)			, ISNULL(FVio.NetTotalAfterTax,0)				, 
					ISNULL(FVio.MainCurrencyNetTotalAfterDiscount,0), ISNULL(FVio.MainCurrencyNetTotalAfterTax,0)
				FROM FleetViolations FVio
						INNER JOIN FleetVehicles FVcl ON FVcl.ID = FVio.VehicleID
					WHERE ViolationWizardID = @ID
	
		OPEN FleetViolations

		FETCH NEXT FROM FleetViolations INTO	@ViolationID						, @DescriptionEn_T				, @DescriptionAr_T		,  
												@VehicleID							, @DriverID						, @ViolationTypeID		, 
												@ActionTypeID						, @CountryID					, @CityID				,
												@DeductionTypeID					, @VehicleTypeID				, @VehicleStatusID		, 
												@CurrentDriverID					, @LastDriverID					,
												@Amount								, @NetTotalBeforeDiscount		, 
												@NetTotalAfterDiscount				, @NetTotalAfterTax				,
												@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyNetTotalAfterTax
												

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableName		= 'FleetViolations'
			SET @ReferenceTableRecordID	= @ViolationID
			SET @EmpTransID				= NULL
			SET @ViolationCode			= '****'

			-- ### ### Create Violation Code ### ###
			BEGIN

				EXECUTE SysSequences_GenerateSequence	@FleetViolationsSeqID		,
														@CompanyID					, @LogDate				, 
														@ViolationCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
				IF @ErrorMessage <> 'OK' 
				BEGIN
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				UPDATE FleetViolations
					SET Code = @ViolationCode
				WHERE ID = @ViolationID

			END
			-- ### ### Create Violation Code ### ###

			IF @ActionTypeID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Action Type IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Action Type IS NULL'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ActionTypeID NOT IN ('Deduct','Expense','None')
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = 'Action Type is not defined in Ledger Type'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Action Type is not defined in Ledger Type'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @ActionTypeID = 'Deduct' AND ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN

				IF @DriverID IS NULL
				BEGIN
				
					IF @LanguageID = 1
						SET @ErrorMessage = 'Please Enter The Driver'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'Please Enter The Driver'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @DriverEmpID		= NULL
				SET @EmpCode			= NULL
				SET	@EmpCompanyID		= NULL
				SET	@EmpStatusID		= NULL
				SET	@EmpCurrencyID		= NULL
				SET	@FullNameEn			= NULL
				SET	@FullNameAr			= NULL
				SET	@OrgID				= NULL
				SET	@PositionID			= NULL
				SET	@ProjectID			= NULL

				SELECT @DriverEmpID = EmpID
					FROM FleetDrivers
				WHERE ID = @DriverID

				SELECT	@EmpCode			= Code			, @EmpCompanyID		= EmpCompanyID	,
						@EmpStatusID		= EmpStatusID	, @EmpCurrencyID	= CurrencyID	,
						@FullNameEn			= FullNameEn	, @FullNameAr		= FullNameAr	,
						@OrgID				= OrgID			, @PositionID		= PositionID	,
						@ProjectID			= ProjectID
					FROM HrEmpTable
				WHERE ID = @DriverEmpID

				IF @DriverEmpID IS NULL
				BEGIN
			
					IF @LanguageID = 1
						SET @ErrorMessage = 'Employee is not defined'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'الموظف غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@EmpStatusID , '-') <> 'On Duty'
				BEGIN
			
					IF @LanguageID = 1
						SET @ErrorMessage =  'Employee Status Must Be On Duty'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =  'حالة الموظف يجب أن يكون فى دوام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @DeductionTypeID IS NULL
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = 'Deduction Type Is not defind' 
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'نوع الاقتطاع غير معرف ' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @EmpTransID = NULL
			
				EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'							, 
															@DriverEmpID				, @VoucherDate						,
															@DescriptionEn_T			, @DescriptionAr_T					,
															NULL						, @DeductionTypeID					, 
															'Manual'					, @NetTotalAfterDiscount			, 
															@VoucherDate				, 1									,
															0							, 
															@NetTotalAfterDiscount		, 0									,
															@NetTotalAfterDiscount		,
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

				EXECUTE FleetVehiclelogs_CreateAutomatic	@VehicleID			, @VehicleStatusID		, 
															@CurrentDriverID	, @LastDriverID			,
															@DescriptionEn_T	, @DescriptionAr_T		, 
															@LogDate			, @NetTotalAfterTax		,
															0					, 0						,
															@RentAgreementID	, NULL					,
															NULL				, NULL					,
															@CompanyID			, @UserID				,
															@LanguageID			, @ErrorMessage	 OUTPUT

			END

			ELSE IF @ActionTypeID = 'Expense' AND ISNULL(@NetTotalAfterTax,0) > 0
			BEGIN
			
				SET @LedgerAccountID = NULL

				SELECT @LedgerAccountID = ExpenseLedgerAccountID	
					FROM FleetPostingProfile
				WHERE VehicleTypeID = @VehicleTypeID

				IF @LedgerAccountID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Expense Ledger Account is not defined in Fleet Posting Profile - Vehicle Type : '
												+ @VehicleTypeID
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'حساب المصاريف غير معرف في ملف ترحيل الاسطول - نوع السيارة : '
												+ @VehicleTypeID

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				EXECUTE AccountJournalTrans_CreateAutomatic		0						, @ID_Journal					, @VoucherID		, 
																'Ledger'				, @LedgerAccountID				, 
																@NetTotalAfterDiscount	, 0								,
																0						, 0								, 
																@CurrencyID				, @ExchangeRate					,
																NULL					, NULL							, NULL				,
																@DescriptionAr_T		, @DescriptionEn_T				, 
																NULL					, NULL							, NULL				, 
																@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
																NULL					, @CompanyID					, 
																@UserID					, @LanguageID					, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				EXECUTE FleetVehiclelogs_CreateAutomatic
						@VehicleID			, @VehicleStatusID	, 
						@CurrentDriverID	, @LastDriverID		,
						@DescriptionEn_T	, @DescriptionAr_T	, 
						@LogDate			, @NetTotalAfterTax	,
						0					, 0					,
						@RentAgreementID	, NULL				,
						NULL				, NULL				,
						@CompanyID			, @UserID			,
						@LanguageID			, @ErrorMessage	 OUTPUT

			END

			IF @ActionTypeID IN ('Deduct','Expense')
			BEGIN
				EXECUTE LedgerTaxTransactions_PostAutomatic	'FleetViolations'	, @ViolationID	, @ID_Journal	, 
															@VoucherID			, 'Posted'		,
															NULL				, NULL			, NULL			,
															NULL				, NULL			, NULL			,
															@CompanyID			, @UserID		, @LanguageID 
			END

			UPDATE FleetViolations
				SET ViolationStatusID	= 'Posted'		,
					PostedUser			= @UserID		,
					PostedDate			= GETDATE()		,
					EmpTransID			= @EmpTransID
			WHERE ID = @ViolationID

			FETCH NEXT FROM FleetViolations INTO	@ViolationID						, @DescriptionEn_T				, @DescriptionAr_T		,  
													@VehicleID							, @DriverID						, @ViolationTypeID		, 
													@ActionTypeID						, @CountryID					, @CityID				,
													@DeductionTypeID					, @VehicleTypeID				, @VehicleStatusID		, 
													@CurrentDriverID					, @LastDriverID					,
													@Amount								, @NetTotalBeforeDiscount		, 
													@NetTotalAfterDiscount				, @NetTotalAfterTax				,
													@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyNetTotalAfterTax

		END
		CLOSE FleetViolations
		DEALLOCATE FleetViolations

		IF ISNULL(@NetTotal, 0) > 0 AND @ID_Journal IS NOT NULL
		BEGIN
			
			SET @ReferenceTableName		= 'FleetViolationWizard'
			SET @ReferenceTableRecordID	= @ID
			SET @LedgerCompanyID		= @CompanyID

			IF @AccountTypeID IS NULL
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Account Type is not defined'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountCode IS NULL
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
					SET @ErrorMessage = 'Account is not defined'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountTypeID = 'Cashier'
			BEGIN
			
				SET @CashierStatusID		= NULL
				SET @CashierMangaedByUser	= NULL
				SET @CashierEmpID			= NULL

				SELECT	@CashierStatusID		= StatusID			,
						@CashierMangaedByUser	= MangaedByUser		,
						@LedgerCompanyID		= CashierCompanyID
					FROM Cashiers
				WHERE ID = @AccountID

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

			ELSE IF @AccountTypeID = 'Custody'
			BEGIN
				
				SET @CustodyStatusID	= NULL
				SET @Remaining			= 0
				SET @AllowOverBalance	= 0

				SELECT	@CustodyStatusID	= CustodyStatusID					,
						@CustodyEmpID		= EmpID								,
						@Remaining			= ISNULL(Remaining			, 0)	,
						@AllowOverBalance	= ISNULL(AllowOverBalance	, 0)
					FROM CashCustodyTable
				WHERE ID = @AccountID

				IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = 'Custody must be Paid'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@Remaining , 0) < ISNULL(@NetTotalAfterTax , 0) AND @AllowOverBalance = 0
				BEGIN
						
					IF @LanguageID = 1
						SET @ErrorMessage = 'Custody Remaining must be greater than or equal Receipt Amount'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المتبقي في العهده يجب ان يكون اكبر او مساوي للمبلغ المستلم'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
					
				END
				
				EXECUTE CashCustodyTable_PaymentAutomatic	@AccountID					, @CustodyEmpID				, 
															@VoucherDate				, @NetTotalAfterTax			, 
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
			
			ELSE IF @AccountTypeID = 'Bank'
			BEGIN

				SELECT	@LedgerCompanyID		= BankCompanyID	,
						@CurrencyID_Bank		= CurrencyID				,
						@CurrencyControl		= ISNULL(CurrencyControl, 0)
					FROM BankTable
				WHERE ID = @AccountID

				IF @CurrencyControl = 1 AND (@CurrencyID_Bank <> @CurrencyID)
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage =  ' Bank Currency Not Equal Violation Currency'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =  'عملة البنك لا تساوي عملة المخالفة '
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Bank' , 'Cashier' , 'Custody' , 'Customer' , 'Vendor' , 'Ledger')
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Account Type must be Ledger, Bank, Cashier , Custody , Vendor or Customer'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون حسابات، بنك، كاشير، عهده، موردين او عملاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																@AccountTypeID					, @AccountID							,
																0								, @NetTotal								,
																0								, @MainCurrencyNetTotal					,
																@CurrencyID						, @ExchangeRate							,
																NULL							, NULL									,
																NULL							, 
																@DescriptionEn					, @DescriptionAr						, 
																@ProjectID						, NULL									, 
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
																@LedgerCompanyID				, @UserID								,
																@LanguageID						, @ErrorMessage					OUTPUT
			

			IF @AccountTypeID = 'Vendor'
			BEGIN

				EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal				,
																	0								, @NetTotal					,
																	0								, @MainCurrencyNetTotal		,
																	@CurrencyID						, @ExchangeRate				,
																	@ID_Journal_Trans				, 								
																	@ReferenceTableName				, @ReferenceTableRecordID	,
																	'Journal Trans'					, @ID_Journal_Trans			,
																	NULL							, 0							, 
																	''								, 0							, 
																	@VoucherDate					, @VoucherDate				, 
																	0								, @LedgerCompanyID			,
																	@UserID							, @LanguageID
			
			END
				
			-- ### ### Intercompany ### ### START
			IF @CompanyID <> @LedgerCompanyID
			BEGIN

				
				EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
																@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
																@CompanyID							, @LedgerCompanyID						, 
																@NetTotal							, @MainCurrencyNetTotal					,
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

		END

		IF @ID_Journal IS NOT NULL
		BEGIN

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID
		END

		UPDATE FleetViolationWizard
			SET ViolationStatusID		= 'Posted'		,
				LedgerVoucherID			= @VoucherID	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE FleetViolationWizard_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolationWizard_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationStatusID			VARCHAR(50)				DECLARE @ViolationDate				DATE
	
	DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@ViolationStatusID   = ViolationStatusID , 
			@ViolationDate	     = ViolationDate
		FROM FleetViolationWizard
	WHERE ID = @ID
	
	IF @ViolationStatusID =  'Created'
	BEGIN
	
		UPDATE FleetViolationWizard
			SET ViolationStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created  '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FleetViolationWizard_Import

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolationWizard_Import]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)			DECLARE @FleetViolationWizardSeqID			INT
	DECLARE	@ViolationStatusID				VARCHAR(50)			DECLARE @ViolationDate						DATE

	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE @ViolationTypeID				INT					DECLARE @ActionTypeID						VARCHAR(50)
	DECLARE @DeductionTypeID				INT

	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID					VARCHAR(4)

	DECLARE @TransID						INT
	DECLARE @TransCount						INT					DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@Code					= Code						, @ViolationStatusID		= ViolationStatusID			,
			@ViolationDate			= ViolationDate				,
			@AccountTypeID			= AccountTypeID				, @AccountCode				= AccountCode				,
			@AccountID				= AccountID					,
			@ViolationTypeID		= ViolationTypeID			, @ActionTypeID				= ActionTypeID				,
			@DeductionTypeID		= DeductionTypeID			,
			@CurrencyID				= CurrencyID				, @ExchangeRate				= ExchangeRate				,
			@MainCurrencyID			= MainCurrencyID
		FROM FleetViolationWizard
	WHERE ID = @ID

	IF @ViolationStatusID = 'Created'
	BEGIN

		UPDATE FleetViolationWizardImport
			SET VehicleID = NULL
		WHERE ViolationWizardID	= @ID
		  AND VehicleID			IS NOT NULL
		  AND NOT EXISTS(SELECT FV.ID FROM FleetVehicles FV WHERE FV.ID = VehicleID)
		  
		UPDATE EVWI
			SET	EVWI.VehicleID = FV.ID
			FROM FleetViolationWizardImport EVWI
				INNER JOIN FleetVehicles FV ON EVWI.PlateNo = FV.PlateNo
		WHERE EVWI.ViolationWizardID	= @ID
		  AND EVWI.VehicleID			IS NULL

		UPDATE EVWI
			SET	EVWI.PlateNo				= FV.PlateNo				,
				EVWI.Amount					= ISNULL(EVWI.Amount , 0)	,
				EVWI.ValidateCheck			= 1							,
				EVWI.ValidateNote			= ''
			FROM FleetViolationWizardImport EVWI
				INNER JOIN FleetVehicles FV ON EVWI.VehicleID = FV.ID
		WHERE EVWI.ViolationWizardID	= @ID
		  AND EVWI.VehicleID			IS NOT NULL

		UPDATE FleetViolationWizardImport
			SET ValidateCheck	= 0					,
				ValidateNote	= 'Vehicle is Null'
		WHERE ViolationWizardID	= @ID
		  AND VehicleID			IS NULL

		UPDATE FleetViolationWizardImport
			SET ValidateCheck	= 0					,
				ValidateNote	= 'Amount equal zero'
		WHERE ViolationWizardID	= @ID
		  AND Amount			<= 0

		INSERT INTO FleetViolations
			(	CompanyID			, Code								, ViolationDate					, ViolationStatusID	, 
				DescriptionEn											, DescriptionAr										, 
				VehicleID			, DriverID							, ViolationTypeID				, 
				ActionTypeID		, DeductionTypeID					, CountryID						, CityID			, 
				AccountTypeID		, AccountCode						, AccountID						, 
				Amount				, NetTotalBeforeDiscount			, DiscountPerUnit				, 
				DiscountPercentage	, DiscountTotal						, NetTotalAfterDiscount			, 
				TaxGroupID			, TaxAmount							, NetTotalAfterTax				, 
				CurrencyID			, ExchangeRate						, MainCurrencyID				, 
				MainCurrencyAmount	, MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax	, 
				ViolationWizardID	, EmpTransID						, LedgerVoucherID				, 
				PostedUser			, PostedDate						, CreatedUser					, CreatedDate
			)
		SELECT	@CompanyID			, @Code								, @ViolationDate				, 'Created'			, 
				'Register violation for vehicle - ' + FV.DescriptionEn	, 'تسجيل مخالفة على المركبة -' + FV.DescriptionAr, 
				EVWI.VehicleID		, FV.CurrentDriverID 				, @ViolationTypeID				, 
				@ActionTypeID		, @DeductionTypeID					, FV.CountryID					, FV.CityID			, 
				@AccountTypeID		, @AccountCode						, @AccountID					, 
				EVWI.Amount			, EVWI.Amount						, 0								, 
				0					, 0									, EVWI.Amount					, 
				NULL				, 0									, EVWI.Amount					, 
				@CurrencyID			, @ExchangeRate						, @MainCurrencyID				, 
				0					, 0									, 0								, 
				@ID					, NULL								, NULL							, 
				NULL				, NULL								, @UserID						, GETDATE()
			FROM FleetViolationWizardImport EVWI
					INNER JOIN FleetVehicles FV ON EVWI.VehicleID = FV.ID
		WHERE ViolationWizardID	= @ID
		  AND ValidateCheck		= 1

	END
	
END



-- SQL_STORED_PROCEDURE FleetViolationWizard_Reject

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FleetViolationWizard_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ViolationsStatusID			VARCHAR(50)			
	DECLARE @ViolationsDate				DATE				DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@ViolationsStatusID		= ViolationStatusID , 
			@ViolationsDate			= ViolationDate
		FROM FleetViolationWizard
	WHERE ID = @ID

	IF @ViolationsStatusID IN ('Created' , 'Fetched' , 'Requested')
	BEGIN
		
		DELETE FROM FleetViolations
			WHERE ViolationWizardID = @ID

		UPDATE FleetViolationWizard
			SET ViolationStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created , Fetched or Requested '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة، مسحوبة او مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END

