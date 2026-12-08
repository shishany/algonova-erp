-- SQL_STORED_PROCEDURE API_GymGetTMSDate
CREATE PROCEDURE [dbo].[API_GymGetTMSDate]
	@LogDate	DATETIME , @DataString VARCHAR(MAX)

AS
BEGIN

	INSERT INTO GenTmsBulkData
		(	CompanyID	, TransDate, LogDate	, DataString	, SyncStatusID	, SyncDate	)

	VALUES
		(	1			, GETDATE(), @LogDate	, @DataString	, 'Created'		, NULL		)

	RETURN 1

END


-- SQL_STORED_PROCEDURE Gym_BachDailyLogs
CREATE PROCEDURE [dbo].[Gym_BachDailyLogs]

AS
BEGIN

	DECLARE @GenAttendanceLogsTempID	INT	
	DECLARE @DataString					VARCHAR(MAX)

	DECLARE @UserID						VARCHAR(50)
	DECLARE @UserID_Len					INT
	DECLARE @CustName					NVARCHAR(250)
	DECLARE @GymSubscriptionID			INT

	DECLARE	@DeviceID					INT
	DECLARE	@TaCode						INT
	DECLARE @Datetime					DATETIME
	DECLARE @DeviceName					NVARCHAR(MAX)

	DECLARE GenAttendanceLogsTemp CURSOR FOR
		SELECT ID , DataString
			FROM GenAttendanceLogsTemp
				WHERE SyncStatusID	= 'Created'

	OPEN GenAttendanceLogsTemp
	FETCH NEXT FROM GenAttendanceLogsTemp INTO	@GenAttendanceLogsTempID	, @DataString

	WHILE @@FETCH_STATUS = 0
	BEGIN

		SELECT	*
			INTO #DataString
			FROM OPENJSON(@DataString)
				WITH (
				ID			NVARCHAR(50)	'$.UserId'		,
				Datetime	DATETIME		'$.Datetime'	,
				DeviceID	INT				'$.DeviceID'	,
				DeviceName	VARCHAR(250)	'$.DeviceName'	,
				TaCode		INT				'$.TaCode'
				)

		DECLARE DataString CURSOR FOR
			SELECT ID	, Datetime	, DeviceID	, DeviceName	, TaCode
				FROM #DataString

		OPEN DataString
		FETCH NEXT FROM DataString INTO	@UserID	, @Datetime	, @DeviceID	, @DeviceName	, @TaCode

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @UserID LIKE 'E%'
			BEGIN

				SET @UserID_Len		= LEN(@UserID)
				SET @UserID			= SUBSTRING( @UserID , 2 , @UserID_Len )

				INSERT INTO HrTmsDailyLogs
					(	CompanyID			, CompanyBranchID	, EmpID						,
						LogStatusID			, LogType			,
						LogDateTime			, ServerLogDateTime	, MapUrl					, 
						Barcode				, DeviceID			, TMSEmpCode				,
						ImportID			, TmsEmployeeID		, OfflineFlag				,
						ValidateCheck		, ValidateNote		, ValidateNoteAr			,
						Note				)

				VALUES
					(	1					, 1					, @UserID					,
						'Created'			, IIF(@TaCode = 0 , 'CheckIn' , 'CheckOut' )	,
						@Datetime			, NULL				, NULL						,
						NULL				, @DeviceID			, NULL						,
						NULL				, NULL				, NULL						,
						NULL				, NULL				, NULL						,
						NULL				)

			END

			ELSE IF @UserID LIKE 'C%'
			BEGIN

				SET @UserID_Len = LEN(@UserID)
				SET @UserID		= SUBSTRING( @UserID , 2 , @UserID_Len )

				SELECT @GymSubscriptionID = ID
					FROM GymSubscription
				WHERE CustID				= @UserID
				  AND SubscriptionStatusID	= 'Active'
				  --AND ID					= (	SELECT MAX(ID)
						--							FROM GymSubscription
						--								WHERE CustID = @UserID	
						--								  AND SubscriptionStatusID	= 'Active'	)

				SELECT @CustName = DescriptionEn
					FROM CustTable
				WHERE ID = @UserID

				--IF @TaCode = 0
				BEGIN

					INSERT INTO GymSubscribersDailyLogs
						(	CompanyID			, CustID		, CustName		, LogStatusID	,
							LogType				,
							GymSubscriptionID	, LogDate		, LogTime		,
							DeviceID			, DeviceName	, Note			)

					VALUES 
						(	1					, @UserID		, @CustName		, 'Created'		,
							IIF(@TaCode = 0 , 'CheckIn' , 'CheckOut' )			,
							@GymSubscriptionID	, @Datetime	, @Datetime			,
							@DeviceID			, @DeviceName	, NULL			)

				END

				--ELSE
				--BEGIN

				

				--END

			END

			FETCH NEXT FROM DataString INTO	@UserID	, @Datetime	, @DeviceID	, @DeviceName	, @TaCode

		END

		CLOSE DataString
		DEALLOCATE DataString

		UPDATE GenAttendanceLogsTemp
			SET SyncStatusID = 'Synced'
		WHERE ID = @GenAttendanceLogsTempID

		DROP TABLE #DataString

		FETCH NEXT FROM GenAttendanceLogsTemp INTO	@GenAttendanceLogsTempID	, @DataString

	END

	CLOSE GenAttendanceLogsTemp
	DEALLOCATE GenAttendanceLogsTemp

END


-- SQL_STORED_PROCEDURE Gym_BatchUpdate
CREATE PROCEDURE [dbo].[Gym_BatchUpdate]

AS
BEGIN

	DECLARE @SubscriptionID				INT
	DECLARE @SubscriptionStatusID		VARCHAR(50)
	DECLARE @LastFreezeToDate			DATE
	DECLARE @StartDate					DATE
	DECLARE	@EndDate					DATE
	DECLARE @OldSubscriptionID			INT
	DECLARE @GymSubscriptionLogID		INT
	DECLARE @SubscriptionStatusID_Old	VARCHAR(50)
	DECLARE @RemainingFreezeDays		INT

	DECLARE @Today						DATE
	
	SET @Today = CONVERT(DATE,GETDATE())

	DECLARE Activate_Close CURSOR FOR
		SELECT ID , CONVERT(DATE,LastFreezeToDate) , CONVERT(DATE,ISNULL(ExtendedEndDate,EndDate)) , SubscriptionStatusID , CONVERT(DATE,StartDate)
			FROM GymSubscription
				WHERE SubscriptionStatusID				IN ( 'Active' , 'Freezed' )
				  AND ( ISNULL(ExtendedEndDate,EndDate)	< @Today
					OR	LastFreezeToDate				< @Today )

	OPEN Activate_Close
	FETCH NEXT FROM Activate_Close INTO @SubscriptionID , @LastFreezeToDate , @EndDate , @SubscriptionStatusID , @StartDate

	WHILE @@FETCH_STATUS = 0
	BEGIN
	
		IF	@SubscriptionStatusID	= 'Active'
		AND @EndDate				< @Today
		BEGIN

			UPDATE GymSubscription
				SET SubscriptionStatusID	= 'Closed'	,
					LastUpdatedDate			= GETDATE()
			WHERE ID = @SubscriptionID

		END

		ELSE 
		
		IF	@SubscriptionStatusID	= 'Freezed'
		AND @LastFreezeToDate		< @Today
		BEGIN

			UPDATE GymSubscription
				SET SubscriptionStatusID = 'Active'		,
					LastUpdatedDate		= GETDATE()
			WHERE ID = @SubscriptionID
			
			UPDATE GymSubscriptionLogs
				SET LogStatusID = 'Closed'
			WHERE GymSubscriptionID = @SubscriptionID
			  AND SubscriptionActionID = 'Freezed'

		END

		FETCH NEXT FROM Activate_Close INTO @SubscriptionID , @LastFreezeToDate , @EndDate , @SubscriptionStatusID , @StartDate

	END

	CLOSE Activate_Close
	DEALLOCATE Activate_Close

	DECLARE Renew CURSOR FOR
		SELECT ID
			FROM GymSubscription
				WHERE SubscriptionStatusID		= 'Renew'
				  AND CONVERT(DATE,StartDate)	<= @Today
				  AND CONVERT(DATE,EndDate)		> @Today

	OPEN Renew
	FETCH NEXT FROM Renew INTO @SubscriptionID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		SELECT @GymSubscriptionLogID = MAX(ID)
			FROM GymSubscriptionLogs
		WHERE GymSubscriptionID		= @SubscriptionID
		  AND SubscriptionActionID	= 'Renewed'

		SELECT @OldSubscriptionID = OldSubscriptionID
			FROM GymSubscriptionLogs
		WHERE GymSubscriptionID		= @SubscriptionID
			AND ID					= @GymSubscriptionLogID
			AND SubscriptionActionID	= 'Renewed'

		SELECT @SubscriptionStatusID_Old = SubscriptionStatusID
			FROM GymSubscription
		WHERE ID = @OldSubscriptionID

		IF @SubscriptionStatusID_Old = 'Closed'
		BEGIN

			UPDATE GymSubscription
				SET SubscriptionStatusID	= 'Active'	,
					LastUpdatedDate			= GETDATE()	,
					LastRevenueRecognition	= CONVERT(DATE,DATEADD(DAY,-1,StartDate))
			WHERE ID = @SubscriptionID

		END

		FETCH NEXT FROM Renew INTO @SubscriptionID

	END

	CLOSE Renew
	DEALLOCATE Renew

	DECLARE FreezePackage CURSOR FOR
		SELECT SFP.ID , RemainingFreezeDays , SFP.LastFreezeToDate , S.EndDate
			FROM GymSubscriptionFreezingPackages	SFP
				INNER JOIN GymSubscription			S	ON S.ID = SFP.GymSubscriptionID
				WHERE TransStatusID IN ( 'Active' )

	OPEN FreezePackage
	FETCH NEXT FROM FreezePackage INTO @SubscriptionID , @RemainingFreezeDays , @LastFreezeToDate , @EndDate

	WHILE @@FETCH_STATUS = 0
	BEGIN

		IF	ISNULL(@RemainingFreezeDays,0)	= 0
		AND CONVERT(DATE,@LastFreezeToDate)	= @Today
		BEGIN

			UPDATE GymSubscriptionFreezingPackages
				SET TransStatusID = 'Closed'
			WHERE ID = @SubscriptionID

		END

		ELSE
		IF	ISNULL(@RemainingFreezeDays,0)	> 0
		AND CONVERT(DATE,@EndDate)			= @Today
		BEGIN

			UPDATE GymSubscriptionFreezingPackages
				SET TransStatusID = 'Expired'
			WHERE ID = @SubscriptionID

		END

		ELSE
		IF	ISNULL(@RemainingFreezeDays,0)	= 0
		AND CONVERT(DATE,@EndDate)			= @Today
		BEGIN

			UPDATE GymSubscriptionFreezingPackages
				SET TransStatusID = 'Closed'
			WHERE ID = @SubscriptionID

		END

	FETCH NEXT FROM FreezePackage INTO @SubscriptionID , @RemainingFreezeDays , @LastFreezeToDate , @EndDate

	END

	CLOSE FreezePackage
	DEALLOCATE FreezePackage

END


-- SQL_STORED_PROCEDURE GymBooking_Clear

-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBooking_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @BookingStatusID	VARCHAR(50)

	SELECT @BookingStatusID = BookingStatusID
		FROM GymBooking
	WHERE ID = @ID

	IF @BookingStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		DELETE FROM GymBookingServices
			WHERE BookingID = @ID

		DELETE FROM GymBookingScheduleEmpConflictTime
			WHERE BookingSessionID IN ( SELECT ID FROM GymBookingSchedule WHERE BookingID = @ID )

		DELETE FROM GymBookingSchedule 
			WHERE BookingID = @ID

		UPDATE GymBooking
			SET BookingStatusID = 'Created'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE GymBooking_Create

-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBooking_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @BookingCode					VARCHAR(50)				DECLARE	@BookingDate					DATETIME
	DECLARE @BookingStatusID				VARCHAR(50)				DECLARE	@CustID							INT
	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @DescriptionAr					NVARCHAR(250)
	DECLARE @PackageID						INT						DECLARE @SubscriptionID					INT	
	DECLARE @FromTime						DATETIME				DECLARE	@ToTime							DATETIME
	DECLARE @DurationInMinutes				INT						DECLARE	@DurationInHours				DECIMAL(18,6)
	DECLARE	@CalculatedPrice				DECIMAL(18,6)
	DECLARE @DiscountPercentage				DECIMAL(18,6)			DECLARE	@TotalDiscount					DECIMAL(18,6)
	DECLARE @TaxGroupID						INT						DECLARE	@TotalTax						DECIMAL(18,6)
	DECLARE @DaysToBeInactive				INT						DECLARE @StartDate						DATETIME
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount			DECIMAL(18,6)
	DECLARE @TransDate						DATETIME				DECLARE @Locations						VARCHAR(250)
	DECLARE	@Settled						DECIMAL(18,6)			DECLARE	@Remaining						DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyRemaining			DECIMAL(18,6)

	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MCNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE	@MainCurrencyTaxAmount			DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax	DECIMAL(18,6)
	DECLARE @MCNetTotalBeforeDiscount		DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @PeriodTypeID					VARCHAR(50)				DECLARE @PeriodValue					INT
	DECLARE @FromDate						DATETIME				DECLARE @ToDate							DATETIME
	DECLARE @ServiceID						INT						DECLARE @NumberOfSessions				INT

	DECLARE @DescriptionEn_Pack				VARCHAR(250)			DECLARE @DescriptionAr_Pack				NVARCHAR(250)
	DECLARE	@Active							BIT						DECLARE @DurationInMinutes_Pack			INT
	DECLARE @DurationInHours_Pack			DECIMAL(18,6)

	DECLARE @BookingSeqID					INT						DECLARE	@ErrorMessage					VARCHAR(255)
	DECLARE @CountServID					INT

	DECLARE @BookingServiceID				INT						DECLARE @BookingScheduleID				INT
	
	DECLARE @ProductID						INT
	DECLARE @Qty							INT						DECLARE @UnitPrice						INT
	DECLARE @NetTotalBeforeDiscount_S		DECIMAL(18,6)
	DECLARE @BookingServiceDetailsID		INT

	DECLARE @PackageServiceKitID			INT						DECLARE @ProductID_PSD					INT
	DECLARE @Qty_PSD						INT						DECLARE @UnitPrice_PSD					DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount_PSD					INT

	DECLARE @PackageServiceDetailsPriceID	INT						DECLARE @ProductID_PSDP					INT
	DECLARE @Qty_PSDP						INT						DECLARE @UnitPrice_PSDP					DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount_PSDP				INT
	
	DECLARE @TransCount						INT						DECLARE @ProductTypeID					VARCHAR(50)

	SELECT	@BookingCode				= Code						, @BookingDate				= TransDate					,
			@BookingStatusID			= BookingStatusID			, @CustID					= CustID					, 
			@PackageID					= PackageID					, @StartDate				= StartDate					,
			@FromTime					= FromTime					, @ToTime					= ToTime					, 
			@DurationInMinutes			= DurationInMinutes			, @DurationInHours			= DurationInHours			, 
			@CalculatedPrice			= Amount					, 
            @DiscountPercentage			= DiscountPercentage		,
			@CurrencyID					= CurrencyID				, @MainCurrencyID			= MainCurrencyID			,
			@TransDate					= TransDate					, @ExchangeRate				= ExchangeRate				,
			@Settled					= Settled					,
			@NetTotalAfterDiscount		= NetTotalAfterDiscount		,
			@NetTotalAfterTax			= NetTotalAfterTax			, @DescriptionEn			= DescriptionEn				,
			@DescriptionAr				= DescriptionAr
		FROM GymBooking
	WHERE ID = @ID 

	IF @BookingStatusID =  'Created'
	BEGIN

		IF @BookingCode = '****'
		BEGIN

			SELECT @BookingSeqID = BookingSeqID 
				FROM GymParameter
			WHERE ID = 1

			IF @BookingSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Fleet Booking Sequence Is Not Defined In Fleet Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم الحجوزات غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@BookingSeqID			,
													@CompanyID				, @TransDate			,
													@BookingCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GymBooking
				SET Code = @BookingCode
			WHERE ID = @ID

		END

		--- (VALIDATION 1 ): CHECK IF THE CUREENCY IS NULL
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency is not defined ' 

			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 2 ): CHECK IF THE MAIN CUREENCY IS NULL
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main currency is not defined '
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 3 ): CHECK IF THE EXCHANGE RATE IS NULL
		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		INSERT INTO GymBookingServices
			(	CompanyID			, ProductID					, NumberOfSessions			, TaxGroupID	,
				DescriptionEn		, DescriptionAr				, CommissionPercentage		,
				CurrencyID			, Amount					, NetTotalBeforeDiscount	, 
				PackageID			, PackageServiceID			, BookingID					)
		SELECT	@CompanyID			, BP.ProductID				, BP.NumberOfSessions		, P.TaxGroupID	,
				BP.DescriptionEn	, BP.DescriptionAr			, CommissionPercentage		,
				@CurrencyID			, ISNULL(BP.UnitPrice , 0)	, ISNULL(BP.TotalPrice , 0)	, 
				BP.BookingPackageID	, BP.ID						, @ID
			FROM GymBookingPackageServices BP
					INNER JOIN InvProducts P ON P.ID = BP.ProductID
		WHERE BookingPackageID = @PackageID
		  AND NumberOfSessions > 0
		  --AND Currancyid = @CurrencyID

		SET @FromDate = @StartDate

		DECLARE BookingServices CURSOR FOR
			SELECT ID	, NumberOfSessions , ProductID
				FROM GymBookingServices
					WHERE BookingID = @ID

		OPEN BookingServices
		FETCH NEXT FROM BookingServices INTO @ServiceID , @NumberOfSessions , @ProductID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			DECLARE BookingSchedule CURSOR FOR
				SELECT PeriodTypeID	, PeriodValue
					FROM GymBookingPackageSessions
						WHERE BookingPackageID = @PackageID

			OPEN BookingSchedule
			FETCH NEXT FROM BookingSchedule INTO @PeriodTypeID, @PeriodValue

			WHILE @@FETCH_STATUS = 0
			BEGIN
			
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM GymBookingSchedule
				WHERE BookingID	= @ID
				  AND ServiceID	= @ServiceID

				IF ISNULL(@TransCount, 0) < @NumberOfSessions
				BEGIN

					IF @PeriodTypeID = 'Daily'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Weekly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Monthly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Yearly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )
				
					INSERT INTO GymBookingSchedule
						(	CompanyID			, EmpID				, ServiceID		, 
							LocationID			, SessionDate		, FromTime		, ToTime	, 
							DurationInMinutes	, DurationInHours	, ConflictTime	, 
							ConflictNote		, BookingID			)

					VALUES 
						(	@CompanyID			, NULL				, @ServiceID	,
							NULL				, @ToDate			, @FromTime		, @ToTime	,
							@DurationInMinutes	, @DurationInHours	, 0				,
							NULL				, @ID				)
							
					SET @FromDate = DATEADD (DAY , 1 , @ToDate)

				END

				FETCH NEXT FROM BookingSchedule INTO @PeriodTypeID, @PeriodValue

			END

			CLOSE BookingSchedule
			DEALLOCATE BookingSchedule

			FETCH NEXT FROM BookingServices INTO @ServiceID , @NumberOfSessions , @ProductID

		END

		CLOSE BookingServices
		DEALLOCATE BookingServices

		UPDATE GymBooking
			SET BookingStatusID				= 'Fetched'				,
				CurrencyID					= @CurrencyID			,
				MainCurrencyID				= @MainCurrencyID		,
				ExchangeRate				= @ExchangeRate			,
				TotalDiscount				= 0						,
				NetTotalAfterDiscount		= 0						,
				NetTotalAfterTax			= 0						,
				DiscountPercentage			= 0						,
				TotalTax					= 0						,
				Settled						= 0						,
				Remaining					= 0
		WHERE ID = @ID

	END

	UPDATE GymBookingServices
		SET CurrencyID		= @CurrencyID			,
			MainCurrencyID	= @MainCurrencyID		,
			ExchangeRate	= @ExchangeRate
	WHERE BookingID = @ID

	DECLARE GymBookingServices CURSOR FOR
		SELECT ID
			FROM GymBookingServices
				WHERE BookingID = @ID

	OPEN GymBookingServices
	FETCH NEXT FROM GymBookingServices INTO @BookingServiceID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		EXECUTE GymBookingServices_Create NULL , @BookingServiceID , @CompanyID  , @UserID  , @LanguageID 

		FETCH NEXT FROM GymBookingServices INTO @BookingServiceID

	END

	CLOSE GymBookingServices
	DEALLOCATE GymBookingServices
	
	DECLARE GymBookingSchedule CURSOR FOR
		SELECT ID
			FROM GymBookingSchedule
				WHERE BookingID = @ID

	OPEN GymBookingSchedule
	FETCH NEXT FROM GymBookingSchedule INTO @BookingScheduleID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		EXECUTE GymBookingSchedule_Create NULL , @BookingScheduleID , @CompanyID  , @UserID  , @LanguageID 

		FETCH NEXT FROM GymBookingSchedule INTO @BookingScheduleID

	END

	CLOSE GymBookingSchedule
	DEALLOCATE GymBookingSchedule
	
	EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymBooking'	, @ID			, NULL			,
													NULL			, NULL			, NULL			,
													NULL			, NULL			, NULL			,
													@CompanyID		, @UserID		, @LanguageID
	
	SET @BookingServiceID = NULL

	DECLARE BookingServices CURSOR FOR
		SELECT ID
			FROM GymBookingServices
				WHERE BookingID = @ID

	OPEN BookingServices
	FETCH NEXT FROM BookingServices INTO @BookingServiceID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		UPDATE GymBookingServices
			SET Remaining				= NetTotalAfterTax				,
				Settled					= 0								,
				MainCurrencyRemaining	= MainCurrencyNetTotalAfterTax	,
				MainCurrencySettled		= 0
		WHERE ID		= @BookingServiceID
		  AND BookingID = @ID

		FETCH NEXT FROM BookingServices INTO @BookingServiceID

	END

	CLOSE BookingServices
	DEALLOCATE BookingServices
	
	SET @NetTotalBeforeDiscount			= 0
	SET @NetTotalBeforeDiscount			= 0
	SET @TotalDiscount					= 0
	SET @NetTotalAfterDiscount			= 0
	SET @TotalTax						= 0
	SET @NetTotalAfterTax				= 0
	SET @MainCurrencyAmount				= 0
	SET @MCNetTotalBeforeDiscount		= 0
	SET @MCNetTotalAfterDiscount		= 0
	SET @MainCurrencyTaxAmount			= 0
	SET @MainCurrencyNetTotalAfterTax	= 0

	SELECT	@NetTotalBeforeDiscount			= SUM(ISNULL(NetTotalBeforeDiscount				, 0))	,
			@TotalDiscount					= SUM(ISNULL(TotalDiscount						, 0))	,
			@NetTotalAfterDiscount			= SUM(ISNULL(NetTotalAfterDiscount				, 0))	,
			@TotalTax						= SUM(ISNULL(TaxAmount							, 0))	,
			@NetTotalAfterTax				= SUM(ISNULL(NetTotalAfterTax					, 0))	,
			@Remaining						= SUM(ISNULL(Remaining							, 0))	,
			@MainCurrencyAmount				= SUM(ISNULL(MainCurrencyAmount					, 0))	,
			@MCNetTotalBeforeDiscount		= SUM(ISNULL(MainCurrencyNetTotalBeforeDiscount	, 0))	,
			@MCNetTotalAfterDiscount		= SUM(ISNULL(MainCurrencyNetTotalAfterDiscount	, 0))	,
			@MainCurrencyTaxAmount			= SUM(ISNULL(MainCurrencyTaxAmount				, 0))	,
			@MainCurrencyNetTotalAfterTax	= SUM(ISNULL(MainCurrencyNetTotalAfterTax		, 0))	,
			@MainCurrencyRemaining			= SUM(ISNULL(MainCurrencyRemaining				, 0))
		FROM GymBookingServices
	WHERE BookingID = @ID

	SET @NetTotalBeforeDiscount			= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount			, @CurrencyID		, -1)
	SET @TotalDiscount					= DBO.Currency_GetRoundedValue(@TotalDiscount					, @CurrencyID		, -1)
	SET @NetTotalAfterDiscount			= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount			, @CurrencyID		, -1)
	SET @TotalTax						= DBO.Currency_GetRoundedValue(@TotalTax						, @CurrencyID		, -1)
	SET @NetTotalAfterTax				= DBO.Currency_GetRoundedValue(@NetTotalAfterTax				, @CurrencyID		, -1)
	SET @Remaining						= DBO.Currency_GetRoundedValue(@Remaining						, @CurrencyID		, -1)
	SET @MainCurrencyAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyAmount				, @MainCurrencyID	, -1)
	SET @MCNetTotalBeforeDiscount		= DBO.Currency_GetRoundedValue(@MCNetTotalBeforeDiscount		, @MainCurrencyID	, -1)
	SET @MCNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MCNetTotalAfterDiscount			, @MainCurrencyID	, -1)
	SET @MainCurrencyTaxAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount			, @MainCurrencyID	, -1)
	SET @MainCurrencyNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax	, @MainCurrencyID	, -1)
	SET @MainCurrencyRemaining			= DBO.Currency_GetRoundedValue(@MainCurrencyRemaining			, @MainCurrencyID	, -1)

	UPDATE GymBooking
		SET Amount								= ISNULL(@NetTotalBeforeDiscount		, 0)	,
			TotalDiscount						= ISNULL(@TotalDiscount					, 0)	,
			NetTotalAfterDiscount				= ISNULL(@NetTotalAfterDiscount			, 0)	,
			TotalTax							= ISNULL(@TotalTax						, 0)	,
			NetTotalAfterTax					= ISNULL(@NetTotalAfterTax				, 0)	,
			Remaining							= ISNULL(@Remaining						, 0)	,
			Settled								= 0												,
			MainCurrencyAmount					= ISNULL(@MCNetTotalBeforeDiscount		, 0)	,
			MainCurrencyNetTotalAfterDiscount	= ISNULL(@MCNetTotalAfterDiscount		, 0)	,
			MainCurrencyTaxAmount				= ISNULL(@MainCurrencyTaxAmount			, 0)	,
			MainCurrencyNetTotalAfterTax		= ISNULL(@MainCurrencyNetTotalAfterTax	, 0)	,
			MainCurrencyRemaining				= ISNULL(@MainCurrencyRemaining			, 0)	,
			MainCurrencySettled					= 0
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE GymBooking_CreateInvoice

CREATE PROCEDURE [dbo].[GymBooking_CreateInvoice]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @InvoiceID					INT
	DECLARE @Remaining					DECIMAL(18,6)
	DECLARE @BookingStatusID			VARCHAR(50)
	DECLARE @CustID						INT
	DECLARE @CurrencyID					VARCHAR(4)

	DECLARE @TransCount					INT
	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@Remaining			= Remaining			,
			@BookingStatusID	= BookingStatusID	,
			@CustID				= CustID			,
			@CurrencyID			= CurrencyID
		FROM GymBooking
	WHERE ID = @ID

	IF @BookingStatusID IN ( 'Approved' , 'Active' )
	BEGIN

		IF ISNULL(@Remaining, 0) > 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(IT.ID)
				FROM GymInvoiceTrans IT
					INNER JOIN	GymInvoices I ON I.ID = IT.InvoiceID
			WHERE IT.ReferenceRecordTableRecordID	IN ( SELECT ID FROM GymBookingServices WHERE BookingID = @ID )
			  AND I.TransStatusID					NOT IN ('Posted' , 'Rejected')
			  AND IT.ReferenceRecordTableName		= 'GymBookingServices'
			  AND I.CustID							= @CustID

			IF	ISNULL(@TransCount, 0)	= 0
			BEGIN

				SET @InvoiceID = NULL

				INSERT INTO GymInvoices
					(	CompanyID					, TransDate						, CustID				, DescriptionEn					, DescriptionAr			,
						GymTransactionsTypeID		, CustPostingProfileID			, InvoiceNo				, TransCode						, CurrencyID			,
						TransStatusID				, PaymentTermID					, ReceiptCurrencyID		,
						CustTaxGroupID				, ReceiptExchangeRate			, ReceiptAmount			, ReceiptMethodID				, ReceiptMethodTypeID	, 
						ReceiptAccountTypeID		, ReceiptAccountCode			, ReceiptAccountID		, NetTotalBeforeTax				, 
						TotalTax					, NetTotalAfterTax				, MainCurrencyID		, ExchangeRate					,
						MainCurrencyReceiptAmount	, MainCurrencyNetTotalBeforeTax	, MainCurrencyTotalTax	, MainCurrencyNetTotalAfterTax	, LedgerVoucherID		,
						PostedUser					, PostedDate					, CreatedUser			, CreatedDate					, Note					)

				SELECT	@CompanyID					, CONVERT(DATE,GETDATE())		, @CustID				, GB.DescriptionEn				, GB.DescriptionAr		, 
						'Booking'					, CT.CustPostingProfileID		, NULL					, '****'						, GB.CurrencyID			, 
						'Created'					, CT.PaymentTermID				, GB.CurrencyID			,
						GB.TaxGroupID				, 0								, 0						, NULL							, NULL					,
						NULL						, NULL							, NULL					, 0								,
						0							, 0								, MainCurrencyID		, 0								,
						0							, 0								, 0						, 0								, NULL					,
						NULL						, NULL							, @UserID				, GETDATE()						, CT.Note
					FROM GymBooking GB
					INNER JOIN CustTable CT ON CT.ID = @CustID
				WHERE GB.ID		= @ID
				  AND GB.CustID	= @CustID

				SET @InvoiceID = SCOPE_IDENTITY()

				EXECUTE GymInvoices_Create	NULL , @InvoiceID , @CompanyID  , @UserID  , @LanguageID

				DELETE FROM GymInvoiceTrans
					WHERE InvoiceID						= @InvoiceID
					  AND ReferenceRecordTableName		= 'GymBookingServices'
					  AND ReferenceRecordTableRecordID	NOT IN ( SELECT ID FROM GymBookingServices WHERE BookingID = @ID )

				UPDATE GymInvoiceTrans
					SET Checked			= 1							,
						ReceiptAmount	= ISNULL(TotalRemaining, 0)
				WHERE InvoiceID						= @InvoiceID
				  AND ReferenceRecordTableRecordID	= @ID

				UPDATE GymInvoices
					SET ReceiptAmount = @Remaining
				WHERE ID = @InvoiceID

			END

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Booking status is not active or approved'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحجز ليست فعالة او موافقة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymBooking_FinalApprove
-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBooking_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @BookingStatusID			VARCHAR(50)			DECLARE @TransDate				DATETIME

	DECLARE @DescriptionEn				VARCHAR(255)		DECLARE @DescriptionAr			NVARCHAR(255)
	DECLARE @NumberOfSessions			INT					DECLARE @PackageID				INT

	DECLARE @StartDate					DATE				DECLARE @EndDate				DATE
	DECLARE @FromTime					DATETIME			DECLARE @ToTime					DATETIME

	DECLARE	@MainCurrencyID				VARCHAR(4)

	DECLARE @LogDate					DATETIME
	
	DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@BookingStatusID	= BookingStatusID	, @TransDate		= TransDate		,
			@NumberOfSessions	= NumberOfSessions	, @PackageID		= PackageID		,
			@FromTime			= FromTime			, @ToTime			= ToTime		,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr	= DescriptionAr	,
			@StartDate			= StartDate			, @EndDate			= EndDate
		FROM GymBooking
	WHERE ID = @ID

	IF @BookingStatusID = 'Requested'
	BEGIN
		
		SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

		INSERT INTO GymBookingScheduleAttendance
            (	CompanyID						, BookingSessionID							, BookingID										,
				SessionStatusID					, EmpID										, CustID										,
				ServiceID						, ProductID									, SessionDate									,
				FromTime						, ToTime									, AttendanceTypeID								,
				CustomerSignecher				, DescriptionEn								, DescriptionAr									,
				CurrencyID						, ReasonForChangeDateSession				, CommissionPercentage							,
				RevenueAmount					, CommissionAmount							, ExchangeRate									,
				MainCurrencyID					, MainCurrencyRevenueAmount					, MainCurrencyCommissionAmount					,
				CreatedUser						, CreatedDate								, AllowanceInstallmentDate						)
		SELECT  @CompanyID						, BSch.ID									, @ID											,
				'Created'						, BSch.EmpID								, B.CustID										,
				BSer.PackageServiceID			, BSer.ProductID							, SessionDate									,
				BSch.FromTime					, BSch.ToTime								, 'Attendance'									,
				NULL							, B.DescriptionEn							, B.DescriptionAr								,
				B.CurrencyID					, NULL										, BSer.CommissionPercentage						,
				BSer.RevenueAmountPerSession	, BSer.CommissionAmountPerSession			, B.ExchangeRate								,
				@MainCurrencyID					, BSer.MainCurrencyRevenueAmountPerSession	, BSer.MainCurrencyCommissionAmountPerSession	,
				@UserID							, GETDATE()									, SessionDate
			FROM GymBookingSchedule BSch
					INNER JOIN GymBooking			B		ON	B.ID	= BSch.BookingID
					INNER JOIN GymBookingServices	BSer	ON	B.ID	= BSer.BookingID
															AND BSer.ID	= BSch.ServiceID
		WHERE BSch.BookingID = @ID

		INSERT INTO GymBookingScheduleAttendanceTrans
            (	CompanyID						, ScheduleAttendanceID					, ProductID								,
				DescriptionEn					, DescriptionAr							,
				UOMID							, Qty									, AvailableQty							,
				SiteID							, StoreID								, LocationID							,
				RackID							, ShelfID								, BinID									,
				MainUOMID						, MainUOMConversion						, MainUOMQty							,
				MainCurrencyID					, MainCurrencyCostPerUnit				, MainCurrencyCostTotal					,
				MainCurrencyCostPerUnit_Temp	, MainCurrencyCostTotal_Temp			)
		SELECT	@CompanyID						, SSA.ID								, InvPA.AdditionProductID				,
				InvPA.DescriptionEn				, InvPA.DescriptionAr					,
				InvP.UOMID						, ISNULL(InvPA.AdditionProductQty, 0)	, 0										,
				NULL							, NULL									, NULL									,
				NULL							, NULL									, NULL									,
				InvP.UOMID						, 1										, ISNULL(InvPA.AdditionProductQty, 0)	,
				@MainCurrencyID					, 0										, 0										,
				0								, 0
			FROM InvProductAdditions InvPA
					INNER JOIN InvProducts					InvP	ON InvP.ID			= InvPA.AdditionProductID
					INNER JOIN GymBookingScheduleAttendance	SSA		ON SSA.ProductID	= InvPA.ProductID
		WHERE SSA.BookingID	= @ID

		SET @LogDate = GETDATE()

		EXECUTE	GymBooking_LogAutomatic @CompanyID			,
										@ID					, 'Active'			,
										@LogDate			, @TransDate		,
										@NumberOfSessions	, @PackageID		,
										@FromTime			, @ToTime			,
										@DescriptionEn		, @DescriptionAr	,
										@StartDate			, @EndDate			,
										'Approved'			, NULL

		UPDATE GymBooking
			SET BookingStatusID = 'Approved'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Booking status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحجز لا بد ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymBooking_FinalApprove_Old
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GymBooking_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingCode								VARCHAR(50)			DECLARE @BookingSeqID					INT	
	DECLARE	@BookingStatusID							VARCHAR(50)			DECLARE @GymPackageID					INT	
	DECLARE @BookingDate								DATE
	DECLARE @FromTime									DATE				DECLARE @ToTime							DATE
	DECLARE @DurationInMinutes							INT					DECLARE @DurationInHours				INT

	DECLARE @ReferenceDocument							VARCHAR(50)			 DECLARE @ReferenceDate					DATE

	DECLARE @CustID										INT					DECLARE @CustCode						VARCHAR(50)			
	DECLARE @WaitingList								BIT
	DECLARE @TaxCodeID									INT					DECLARE @InvPostingProfileID			VARCHAR(50)
	DECLARE	@CustPostingProfileID						INT					DECLARE	@PaymentTermID					INT
	DECLARE	@NumberOfDays								INT					DECLARE	@CustCustInvoiceDueDate			DATE
	DECLARE	@CustNameEn									VARCHAR(250)		DECLARE	@CustNameAr						VARCHAR(250)
	DECLARE @LedgerAccountID						    INT					DECLARE @BookingJournalNameID			INT
	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT		INT				
	
	DECLARE @CalculatedPrice							DECIMAL(18,6)		DECLARE @TotalTax						DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount						DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)		DECLARE @DiscountPerUnit				DECIMAL(18,6)
	DECLARE @NetTotalAfterTax							DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterTax	DECIMAL(18,6)			
	DECLARE @DiscountTotal								DECIMAL(18,6)		DECLARE @DiscountTypeID					INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)		DECLARE @MainCurrencyAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)
	
	DECLARE @TaxAmount									DECIMAL(18,6)
	
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans				INT	
	DECLARE @JournalNameID								INT
	DECLARE @VoucherID									VARCHAR(50)		
	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate					DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)

	DECLARE @ID_Journal_Trans_Debit						INT					DECLARE @ID_Journal_Trans_Credit		INT

	DECLARE @DescriptionAr								VARCHAR(250)		DECLARE @DescriptionEn					VARCHAR(250)
	DECLARE @DescriptionEn_T							NVARCHAR(250)		DECLARE @DescriptionAr_T				NVARCHAR(250)
	DECLARE @ReferenceTableName							VARCHAR(50)			DECLARE @ReferenceTableRecordID			INT	
	DECLARE @Note										VARCHAR(500)

	DECLARE @TransID									INT					
	DECLARE	@Createduser								VARCHAR(50)			DECLARE @CreatedDate					DATE		
	
	DECLARE @CountID									INT					DECLARE	@ErrorMessage					VARCHAR(255)	
	

	DECLARE @DescriptionAr_Trans						VARCHAR(250)		DECLARE @DescriptionEn_Trans			VARCHAR(250)
	DECLARE	@TransCount									INT
	DECLARE	@ReceiptMethodID							INT					DECLARE @ReceiptMethodTypeID			VARCHAR(50)
	DECLARE @ReceiptAccountTypeID						VARCHAR(50)			DECLARE @ReceiptAccountID				INT
	DECLARE	@ReceiptAccountCode							VARCHAR(50)			DECLARE @ReceiptCompanyID				INT
	DECLARE @ReceiptAmount								DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount		DECIMAL(18,6)

	DECLARE @CashierID									INT					DECLARE @CashierStatusID				VARCHAR(50)
	DECLARE @CashierMangaedByUser						INT					DECLARE @CashierEmpID					INT
	DECLARE @CashBookID									INT					DECLARE @CashBookStatusID				VARCHAR(50)
	DECLARE @BookingID									INT					DECLARE @ID_Journal_Trans_Account		INT

	SELECT	@BookingCode				= BookingCode						, @BookingDate					= BookingDate								,
			@BookingStatusID			= BookingStatusID					, @CustID						= CustID									, 
			@GymPackageID				= GymPackageID						, @CashierID					= CashierID								    ,
			@FromTime					= FromTime							, @ToTime						= ToTime									, 
			@DurationInMinutes			= DurationInMinutes					, @DurationInHours				= DurationInHours							, 
			@WaitingList				= WaitingList						, @CalculatedPrice				= CalculatedPrice							, 
			@DiscountPercentage			= DiscountPercentage				, @DiscountTotal				= DiscountTotal								,
			@TaxCodeID					= TaxCodeID							, @TotalTax						= TotalTax									,
			@NetTotalAfterTax			= ISNULL(NetTotalAfterTax,0)		, @MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax,0)	,
			@CurrencyID					= CurrencyID						, @ExchangeRate					= ExchangeRate								,
			@MainCurrencyID				=  MainCurrencyID					, @MainCurrencyReceiptAmount    = MainCurrencyReceiptAmount					,
			@ReceiptMethodID			= ReceiptMethodID					, @ReceiptMethodTypeID			= ReceiptMethodTypeID						,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID				, @ReceiptAccountID				= ReceiptAccountID							,
			@ReceiptAccountCode			= ReceiptAccountCode				, @ReceiptAmount				= ReceiptAmount								,
			@BookingID                  = ID										
		FROM GymBooking
	WHERE ID = @ID 
	
	SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT	@CustCode				= Code					,
			@CustNameAr				= DescriptionAr			, 
			@CustNameEn				= DescriptionEn			,
			@CustPostingProfileID	= CustPostingProfileID	,
			@PaymentTermID			= PaymentTermID		
		FROM CustTable
	WHERE ID = @CustID

	SELECT @LedgerAccountID = LedgerAccountID
		FROM GymParameter
	WHERE ID = 1

	IF @BookingStatusID = 'Created'
	BEGIN

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		BEGIN
			
			SELECT @JournalNameID = BookingJournalNameID					
				FROM GymParameter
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

			SET @VoucherID				= @BookingCode
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			SET @CreatedUser			= @UserID		SET @CreatedDate			= GETDATE()


			SET @ReferenceTableName		= 'GymBooking'
			SET @ReferenceTableRecordID	= @ID
			
			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @BookingDate				, 
													@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
													@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
													@ReferenceDocument	, @ReferenceDate			, 
													@ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser		, @CreatedDate				,
													@CompanyID			, @UserID					, @LanguageID	,
													@Note				, @ErrorMessage OUTPUT
	

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @CustPostingProfileID IS NULL
		BEGIN
				
			IF @LanguageID = 1
				SET @ErrorMessage = 'Customer Posting Profile IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'ملف ترحيل العميل غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		IF ISNULL(@NetTotalAfterTax,0) > 0
		BEGIN
			
			
			SET @DescriptionAr_T = ISNULL(@DescriptionEn , ' ') + ' - ' + ' Gym Booking  : ' 
																+' - In ' + CONVERT( VARCHAR(50) , @BookingDate)

			SET @DescriptionEn_T = ISNULL(@DescriptionEn , ' ') + ' - ' + ' Gym Booking  : ' 
																+' - In ' + CONVERT( VARCHAR(50) , @BookingDate)
			
			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Ledger'						, @LedgerAccountID						,
																0								, @NetTotalAfterTax						,
																0								, @MainCurrencyNetTotalAfterTax			,
																@CurrencyID						, @ExchangeRate							,
																NULL							, NULL									,
																NULL							, 
																@DescriptionEn_T				, @DescriptionAr_T						, 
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

			
			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Customer'						, @CustID								,
																@NetTotalAfterTax				, 0										,
																@MainCurrencyNetTotalAfterTax	, 0										,
																@CurrencyID						, @ExchangeRate							,
																NULL							, NULL									,
																NULL							, 
																@DescriptionEn_T				, @DescriptionAr_T						, 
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
			
			SET @ID_Journal_Trans_Account = @ID_Journal_Trans

			SET @NumberOfDays = 0

			SELECT @NumberOfDays = ISNULL(NumberOfDays , 0 ) 
				FROM CashPaymentTerms
			WHERE ID = @PaymentTermID
			
			SET @CustCustInvoiceDueDate = DATEADD(DAY,ISNULL(@NumberOfDays , 0 ), @BookingDate )

			EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal				,				
																@NetTotalAfterTax				, 0							,
																@MainCurrencyNetTotalAfterTax	, 0							,
																@CurrencyID						, @ExchangeRate				,
																@ID_Journal_Trans				, 							
																@ReferenceTableName				, @ReferenceTableRecordID	,
																'Journal Trans'					, @ID_Journal_Trans			,
																@ID_Journal_Trans_Account		,
																0								, ''						,
																0								, NULL						,
																@CustCustInvoiceDueDate			,
																0								, @CompanyID				,
																@UserID							, @LanguageID
			
		END
		---
		-- ### ### ### Receipts  ### ### ### --Start
		BEGIN

			SET @ReferenceTableName		= 'GymBooking'
			SET @ReferenceTableRecordID	= @ID

			SET @DescriptionEn_Trans	= 'Direct receipt from Sales invoice : '		+ @BookingCode	+ ', In : '		+ 
												CONVERT( VARCHAR(30) , @BookingDate)
			SET @DescriptionAr_Trans	= 'الاستلام المباشر من فاتورة المبيعات رقم : '	+ @BookingCode	+ ', بتاريخ : '	+ 
												CONVERT( VARCHAR(30) , @BookingDate)
			
			SET @TransCount	= 0

			SELECT @TransCount	= COUNT(ID)
				FROM GymBookingReceipts
			WHERE GymBookingID = @ID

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

					IF @ReceiptMethodTypeID = 'Cash'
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
				IF @ReceiptAccountTypeID NOT IN ('Ledger' ,  'Cashier'  )
				BEGIN
				
					IF @LanguageID = 1
						SET @ErrorMessage = 'Receipt Account Type must be Ledger, Cashier '
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، كاشير'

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
				
				--IF @AccountTypeID = 'Customer'
				--SET @ID_Journal_Trans_Account = @ID_Journal_Trans

			
				EXECUTE AccountJournalTransDetails_CreateAutomatic  0								, @ID_Journal						,
																	0								, @ReceiptAmount					,
																	0								, @MainCurrencyReceiptAmount		,
																	@CurrencyID						, @ExchangeRate						,
																	@ID_Journal_Trans				, 								
																	@ReferenceTableName				, @ID								,
																	'Journal Trans'					, @ID_Journal_Trans					,
																	@ID_Journal_Trans_Account		,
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
				

				-- ### ### Intercompany ### ### START
				--IF @ReceiptCompanyID <> @CompanyID
				--BEGIN
				
				--	EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
				--													@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
				--													@ReceiptCompanyID					, @CompanyID							, 
				--													@ReceiptAmount						, @MainCurrencyReceiptAmount			,
				--													@CurrencyID							, @MainCurrencyID						,
				--													0									,
				--													@DescriptionEn_Trans				, @DescriptionAr_Trans					,
				--													NULL								, NULL									,
				--													NULL								, NULL									,
				--													NULL								, NULL									,
				--													NULL								, NULL									,
				--													NULL								, NULL									,
				--													NULL								, NULL									,
				--													@ReferenceTableName					, @ReferenceTableRecordID				,
				--													@Note								,
				--													@CompanyID							, @UserID								,
				--													@LanguageID							, @ErrorMessage		OUTPUT
				--END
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

				SET @ReferenceTableName	= 'GymBookingReceipts'
			
				DECLARE GymBookingReceipts CURSOR FOR  
					SELECT ID , ReceiptAmount , MainCurrencyReceiptAmount 
						FROM GymBookingReceipts
							WHERE GymBookingID = @ID

				OPEN GymBookingReceipts

				FETCH NEXT FROM GymBookingReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount
			
				WHILE @@FETCH_STATUS = 0   
				BEGIN
					
					SET @ReferenceTableRecordID	= @TransID
					
					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Customer' 						, @CustID								, 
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
					
				
						--EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
						--													0								, @ReceiptAmount					,
						--													0								, @MainCurrencyReceiptAmount		,
						--													NULL							, @ExchangeRate						,
						--													@ID_Journal_Trans				, 								
						--													@ReferenceTableName				, @ReferenceTableRecordID			,
						--													'Journal Trans'					, @ID_Journal_Trans					,
						--													@ID_Journal_Trans_Account		,
						--													0								, ''								,
						--													0								, NULL								,
						--													NULL							,
						--													0								, @CompanyID						,
						--													@UserID							, @LanguageID
				
					
					---- ### ### Intercompany ### ### START
					--IF @ReceiptCompanyID <> @TransCompanyID
					--BEGIN
					
					--	EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
					--													@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
					--													@ReceiptCompanyID					, @TransCompanyID						,
					--													@ReceiptAmount						, @MainCurrencyReceiptAmount			,
					--													@CurrencyID							, @MainCurrencyID						,
					--													0									,
					--													@DescriptionEn_Trans				, @DescriptionAr_Trans					,
					--													NULL								, NULL									,
					--													NULL								, NULL									,
					--													NULL								, NULL									,
					--													NULL								, NULL									,
					--													NULL								, NULL									,
					--													NULL								, NULL									,
					--													@ReferenceTableName					, @ReferenceTableRecordID				,
					--													@Note								,
					--													@CompanyID							, @UserID								,
					--													@LanguageID							, @ErrorMessage		OUTPUT

					--END
					---- ### ### Intercompany ### ### END
				
					EXECUTE GymBookingReceipts_FinalApprove @MenuID  , @TransID  , @ID_Journal  , @VoucherID , @CompanyID  , @UserID  , @LanguageID 

					FETCH NEXT FROM GymBookingReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount
			
				END

				CLOSE GymBookingReceipts   
				DEALLOCATE GymBookingReceipts
			
			END
			
		END

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
												@CompanyID	, @UserID		, @LanguageID

		UPDATE GymBooking
			SET BookingStatusID		= 'Paid'		,
				LedgerVoucherID		= @VoucherID	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Booking StatusID Must Be Trans Created ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Booking StatusID Must Be Trans Created ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymBooking_FirstApprove
-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBooking_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @BookingStatusID	VARCHAR(50)

	DECLARE	@ErrorMessage		VARCHAR(250)

	SELECT	@BookingStatusID = BookingStatusID	
		FROM GymBooking
	WHERE ID = @ID

	IF @BookingStatusID = 'Fetched'
	BEGIN

		UPDATE GymBooking
			SET BookingStatusID = 'Requested'
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Subscription status should be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لابد أن تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymBooking_LogAutomatic
-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBooking_LogAutomatic]
	
	@CompanyID			INT					,
	@BookingID			INT					, @LogStatusID		VARCHAR(50)		  ,
	@LogDate			DATETIME			, @TransDate		DATETIME		  ,
	@NumberOfSessions	INT					, @PackageID		INT				  ,
	@FromTime			DATETIME			, @ToTime			DATETIME		  ,
	@DescriptionEn		VARCHAR(250)		, @DescriptionAr	NVARCHAR(255)	  ,
	@StartDate			DATETIME			, @EndDate			DATETIME		  ,
	@LogActionID		VARCHAR(50)			, @BookinglogID		INT

AS
BEGIN

	INSERT INTO GymBookinglogs
		(	CompanyID			, LogActionID		,
			BookingID			, LogStatusID		,
			LogDate				, TransDate			,
			NumberOfSessions	, PackageID			,
			FromTime			, ToTime			,
			DescriptionEn		, DescriptionAr		,
			StartDate			, EndDate			)

	VALUES 
		(	@CompanyID			, @LogActionID		,
			@BookingID			, @LogStatusID		, 
			@LogDate			, @TransDate		, 
			@NumberOfSessions	, @PackageID		, 
			@FromTime			, @ToTime			, 
			@DescriptionEn		, @DescriptionAr	, 
			@StartDate			, @EndDate			)

	SET @BookinglogID = NULL

	SET @BookinglogID = SCOPE_IDENTITY()

	IF @LogActionID <> 'Paid'
	BEGIN

		INSERT INTO GymBookingLogTrans
			(	CompanyID		, BookingID			,
				BookingLogID	, EmpID				,
				ServiceID		, LocationID		,
				SessionDate		, FromTime			,
				ToTime			, ConflictTime		, ConflictNote	)

		SELECT	@CompanyID		, @BookingID		,
				@BookinglogID	, EmpID				,
				ServiceID		, LocationID		, 
				SessionDate		, FromTime			,
				ToTime			, ConflictTime		, ConflictNote
			FROM GymBookingSchedule
		WHERE BookingID = @BookingID

	END

END


-- SQL_STORED_PROCEDURE GymBooking_Reschedule
-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBooking_Reschedule]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @BookingStatusID	VARCHAR(50)			DECLARE @TransDate			DATETIME
	DECLARE @PackageID			INT					DECLARE @NumberOfSessions	INT
	DECLARE @ToTime				DATETIME			DECLARE @FromTime			DATETIME
	DECLARE @DescriptionEn		VARCHAR(250)		DECLARE @DescriptionAr		NVARCHAR(255)
	DECLARE @StartDate			DATETIME			DECLARE @EndDate			DATETIME

	DECLARE @BookingSessionID	INT					DECLARE @EmpID			INT
	DECLARE @SessionDate		DATETIME

	DECLARE @LogDate			DATETIME

	DECLARE @TransCount			INT					DECLARE	@ErrorMessage	VARCHAR(250)

	SELECT	@BookingStatusID	= BookingStatusID	,
			@TransDate			= TransDate			,
			@NumberOfSessions	= NumberOfSessions	, @PackageID		= PackageID		,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr	= DescriptionAr	,
			@StartDate			= StartDate			, @EndDate			= EndDate
		FROM GymBooking
	WHERE ID = @ID

	IF @BookingStatusID = 'Active'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND ISNULL(ConflictTime,0) = 1

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen are conflict time, please check session date and time'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك جلسات محددة في شاشة الجدول الزمني هي وقت تعارض ، يرجى التحقق من تاريخ الجلسة ووقتها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID

		IF ISNULL(@TransCount,0) <> ISNULL(@NumberOfSessions,0)
		BEGIN

			SET @ErrorMessage = 'Number of sessions defined in schedule screen does not equal number of sessions in main, please check number of sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الجلسات المحددة في شاشة جدولة الحجز لا يساوي عدد الجلسات في الرئيسية ، يرجى التحقق من عدد الجلسات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM GymBookingSchedule BS
		WHERE BookingID = @ID
		  AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = BS.EmpID AND ET.EmpStatusID <> 'On Duty')

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are employees specified in the schedule screen who are not on duty'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND SessionDate > @EndDate

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen has date after end booking date, please check session date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك جلسات محددة في شاشة الجدول الزمني لها تاريخ بعد تاريخ انتهاء الحجز ، يرجى التحقق من تاريخ الجلسة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND SessionDate < @StartDate

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen has date before start booking date, please check session date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك جلسات محددة في شاشة الجدول الزمني لها تاريخ قبل تاريخ بدأ الحجز ، يرجى التحقق من تاريخ الجلسة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND ISNULL(ConflictTime,0) = 1

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen are conflict time, please check session date and time'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك جلسات محددة في شاشة الجدول الزمني هي وقت تعارض ، يرجى التحقق من تاريخ الجلسة ووقتها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND ServiceID NOT	IN ( SELECT ID FROM GymBookingServices WHERE BookingID = @ID )

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen has service does not defined in services screen'
									+', please check service in schedule screen'

			IF @LanguageID = 2
				SET @ErrorMessage = '،هناك جلسات محددة في شاشة الجدولة بها خدمة لم يتم تعريفها في شاشة الخدمات'
									+ 'يرجى التحقق من الخدمة في شاشة الجدول الزمني'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DECLARE BookingSchedule CURSOR FOR
			SELECT ID , EmpID , CONVERT(DATE,SessionDate), CONVERT(TIME,FromTime) , CONVERT(TIME,ToTime)
				FROM GymBookingSchedule
					WHERE BookingID		= @ID
					  AND EmpID			IS NOT NULL
					  AND SessionDate	IS NOT NULL
					  AND FromTime		IS NOT NULL
					  AND ToTime		IS NOT NULL
					  AND LocationID	IS NOT NULL
					  AND ConflictTime	= 0

		OPEN BookingSchedule
		FETCH NEXT FROM BookingSchedule INTO @BookingSessionID , @EmpID , @SessionDate , @FromTime , @ToTime

		WHILE @@FETCH_STATUS = 0
		BEGIN

			UPDATE GymBookingScheduleAttendance
				SET EmpID			= @EmpID		,
					SessionDate		= @SessionDate	,
					FromTime		= @FromTime		,
					ToTime			= @ToTime		,
					SessionStatusID	= 'Scheduled'
			WHERE BookingID			= @ID
			  AND BookingSessionID	= @BookingSessionID

			FETCH NEXT FROM BookingSchedule INTO @BookingSessionID , @EmpID , @SessionDate , @FromTime , @ToTime

		END

		CLOSE BookingSchedule
		DEALLOCATE BookingSchedule

		SET @LogDate = GETDATE()

		EXECUTE	GymBooking_LogAutomatic @CompanyID			,
										@ID					, 'Active'			,
										@LogDate			, @TransDate		,
										@NumberOfSessions	, @PackageID		,
										@FromTime			, @ToTime			,
										@DescriptionEn		, @DescriptionAr	,
										@StartDate			, @EndDate			,
										'Reschedule'		, NULL

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Booking status should be Active'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحجز لابد أن تكون فعالة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymBooking_Validate
-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBooking_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @BookingStatusID				VARCHAR(50)				DECLARE	@TransDate						DATETIME
	DECLARE @NumberOfSessions				INT						DECLARE	@CustID							INT
	DECLARE @PackageID						INT						DECLARE @StartDate						DATETIME
	DECLARE @EndDate						DATETIME				DECLARE @FromTime						DATETIME
	DECLARE	@ToTime							DATETIME				DECLARE @DurationInMinutes				INT
	DECLARE	@DurationInHours				DECIMAL(18,6)			DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE	@Amount							DECIMAL(18,6)
	DECLARE	@TotalDiscount					DECIMAL(18,6)			DECLARE	@TotalTax						DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount			DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MCNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MCNetTotalAfterTax				DECIMAL(18,6)
	DECLARE @MainCurrencyTaxAmount			DECIMAL(18,6)

	DECLARE	@Active							BIT						DECLARE	@NumberOfSessions_P				INT
	DECLARE @MaxCountOfSessionPerDay		INT						DECLARE @DurationSessionInMinutes		INT
	DECLARE @DurationSessionInHours			DECIMAL(18,3)			DECLARE @Amount_P						DECIMAL(18,6)
	DECLARE @ExpiryPeriodTypeID				VARCHAR(50)				DECLARE @ExpiryPeriodValue				INT
	DECLARE @EndDate_P						DATETIME
	
	DECLARE @NetTotalBeforeDiscount_S		DECIMAL(18,6)			DECLARE	@TotalDiscount_S				DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount_S		DECIMAL(18,6)			DECLARE @TaxAmount_S					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax_S				DECIMAL(18,6)			DECLARE @MCNetTotalBeforeDiscount_S		DECIMAL(18,6)
	DECLARE @MCNetTotalAfterDiscount_S		DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount_S		DECIMAL(18,6)
	DECLARE @MCNetTotalAfterTax_S			DECIMAL(18,6)

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@BookingStatusID		= BookingStatusID			, @TransDate				= TransDate							,
			@NumberOfSessions		= NumberOfSessions			, @CustID					= CustID							,
			@PackageID				= PackageID					, @StartDate				= StartDate							,
			@EndDate				= EndDate					, @FromTime					= FromTime							,
			@ToTime					= ToTime					, @DurationInMinutes		= DurationInMinutes					,
			@DurationInHours		= DurationInHours			, @CurrencyID				= CurrencyID						,
			@MainCurrencyID			= MainCurrencyID			, @Amount					= Amount							,
			@TotalDiscount			= TotalDiscount				, @NetTotalAfterDiscount	= NetTotalAfterDiscount				,
			@TotalTax				= TotalTax					, @NetTotalAfterTax			= NetTotalAfterTax					,
			@MainCurrencyAmount		= MainCurrencyAmount		, @MCNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount	,
			@MainCurrencyTaxAmount	= MainCurrencyTaxAmount		, @MCNetTotalAfterTax		= MainCurrencyNetTotalAfterTax
		FROM GymBooking
	WHERE ID = @ID

	SELECT  @Active						= Active					, @NumberOfSessions_P		= NumberOfSessions			, 
			@MaxCountOfSessionPerDay	= MaxCountOfSessionPerDay	, @DurationSessionInMinutes	= DurationSessionInMinutes	, 
			@DurationSessionInHours		= DurationSessionInHours	, @Amount_P					= Amount					, 
			@ExpiryPeriodTypeID			= ExpiryPeriodTypeID		, @ExpiryPeriodValue		= ExpiryPeriodValue
		FROM GymBookingPackages
	WHERE ID = @PackageID

	IF @BookingStatusID = 'Requested'
	BEGIN

		IF CONVERT(DATE, @TransDate) > CONVERT (DATE, @StartDate)
		BEGIN

			SET @ErrorMessage = 'Transaction date should be before start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ حركة التدريب لابد ان يكون قبل بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE, @StartDate) > CONVERT(DATE, @EndDate)
		BEGIN

			SET @ErrorMessage = 'End date should be after start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ انتهاء فاعلية التدريب لا بد أن يكون بعد بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@Active,0) <> 1
		BEGIN

			SET @ErrorMessage = 'This package is not active'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هذه الحزمة غير فعالة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@NumberOfSessions,0) <> ISNULL(@NumberOfSessions_P,0)
		BEGIN

			SET @ErrorMessage = 'Number of sessions in main does not equal number of sessions in package, please check number of sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الجلسات الرئيسية لا يساوي عدد الجلسات في الحزمة، يرجى مراجعة عدد الجلسات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@DurationSessionInMinutes,0) <> ISNULL(@DurationInMinutes,0)
		BEGIN

			SET @ErrorMessage = 'Duration in minutes in main not equal duration in minutes in package, please check duration in minutes'

			IF @LanguageID = 2
				SET @ErrorMessage = 'المدة بالدقائق في الرئيسية لا تساوي المدة بالدقائق في الحزمة، يرجى مراجعة لبمدة بالدقائق'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@DurationSessionInHours,0) <> ISNULL(@DurationInHours,0)
		BEGIN

			SET @ErrorMessage = 'Duration in hours in main not equal duration in hours in package, please check duration in hours'

			IF @LanguageID = 2
				SET @ErrorMessage = 'المدة بالساعات في الرئيسية لا تساوي المدة بالساعات في الحزمة، يرجى مراجعة لبمدة بالساعات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--IF ISNULL(@Amount_P,0) <> ISNULL(@Amount,0)
		--BEGIN

		--	SET @ErrorMessage = 'Amount defined in the main is not equal to the amount defined in the package'

		--	IF @LanguageID = 2
		--		SET @ErrorMessage = 'المبلغ المعرف في الرئيسية لا يساوي المبلغ المعرف في الحزمة'

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN

		--END

		IF @ExpiryPeriodTypeID = 'Monthly'
		BEGIN

			SET @EndDate_P = DATEADD ( DAY , -1 , ( SELECT DATEADD(MONTH , @ExpiryPeriodValue,  @StartDate )) )

		END

		ELSE IF @ExpiryPeriodTypeID = 'Daily'
		BEGIN

			SET @EndDate_P = DATEADD ( DAY , -1 , ( SELECT DATEADD(DAY , @ExpiryPeriodValue,  @StartDate )) )

		END

		IF CONVERT(DATE,@EndDate) <> CONVERT(DATE,@EndDate_P)
		BEGIN

			SET @ErrorMessage = 'End date of the booking does not equal the end date of the booking	specified in the package, please check end date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ نهاية الحجز لا يساوي تاريخ نهاية الحجز المحددة في الحزمة، الرجاء مراجعة تاريخ نهاية الحجز'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingServices
		WHERE BookingID = @ID
		  AND ProductID NOT IN ( SELECT ProductID FROM GymBookingPackageServices WHERE BookingPackageID = @PackageID )

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There are products defined on services does not defined on package services screen, please check products'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك منتجات محددة في الخدمات لم يتم تعريفها على شاشة خدمات الحزمة، يرجى التحقق من المنتجات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = SUM(NumberOfSessions)
			FROM GymBookingServices
		WHERE BookingID = @ID

		IF ISNULL(@TransCount,0) <> ISNULL(@NumberOfSessions,0)
		BEGIN

			SET @ErrorMessage = 'Number of sessions defined in services screen does not equal number of sessions in main, please check number of sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الجلسات المحددة في شاشة الخدمات لا يساوي عدد الجلسات في الرئيسية ، يرجى التحقق من عدد الجلسات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID

		IF ISNULL(@TransCount,0) <> ISNULL(@NumberOfSessions,0)
		BEGIN

			SET @ErrorMessage = 'Number of sessions defined in schedule screen does not equal number of sessions in main, please check number of sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الجلسات المحددة في شاشة جدولة الحجز لا يساوي عدد الجلسات في الرئيسية ، يرجى التحقق من عدد الجلسات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM GymBookingSchedule BS
		WHERE BookingID = @ID
		  AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = BS.EmpID AND ET.EmpStatusID <> 'On Duty')

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are employees specified in the schedule screen who are not on duty'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND SessionDate > @EndDate

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen has date after end booking date, please check session date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك جلسات محددة في شاشة الجدول الزمني لها تاريخ بعد تاريخ انتهاء الحجز ، يرجى التحقق من تاريخ الجلسة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND SessionDate < @StartDate

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen has date before start booking date, please check session date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك جلسات محددة في شاشة الجدول الزمني لها تاريخ قبل تاريخ بدأ الحجز ، يرجى التحقق من تاريخ الجلسة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND ISNULL(ConflictTime,0) = 1

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen are conflict time, please check session date and time'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك جلسات محددة في شاشة الجدول الزمني هي وقت تعارض ، يرجى التحقق من تاريخ الجلسة ووقتها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymBookingSchedule
		WHERE BookingID = @ID
		  AND ServiceID NOT	IN ( SELECT ID FROM GymBookingServices WHERE BookingID = @ID )

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are sessions specified in the schedule screen has service does not defined in services screen'
									+', please check service in schedule screen'

			IF @LanguageID = 2
				SET @ErrorMessage = '،هناك جلسات محددة في شاشة الجدولة بها خدمة لم يتم تعريفها في شاشة الخدمات'
									+ 'يرجى التحقق من الخدمة في شاشة الجدول الزمني'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT	@NetTotalBeforeDiscount_S	= ISNULL(SUM(NetTotalBeforeDiscount					) , 0)	, 
				@TotalDiscount_S			= ISNULL(SUM(TotalDiscount							) , 0)	, 
				@NetTotalAfterDiscount_S	= ISNULL(SUM(NetTotalAfterDiscount					) , 0)	, 
				@TaxAmount_S				= ISNULL(SUM(TaxAmount								) , 0)	, 
				@NetTotalAfterTax_S			= ISNULL(SUM(NetTotalAfterTax						) , 0)	, 
				@MCNetTotalBeforeDiscount_S	= ISNULL(SUM(MainCurrencyNetTotalBeforeDiscount		) , 0)	, 
				@MCNetTotalAfterDiscount_S	= ISNULL(SUM(MainCurrencyNetTotalAfterDiscount		) , 0)	, 
				@MainCurrencyTaxAmount_S	= ISNULL(SUM(MainCurrencyTaxAmount					) , 0)	, 
				@MCNetTotalAfterTax_S		= ISNULL(SUM(MainCurrencyNetTotalAfterTax			) , 0)
			FROM GymBookingServices
		WHERE BookingID = @ID
		
		SET @NetTotalBeforeDiscount_S	= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount_S	, @CurrencyID		, -1)
		SET @TotalDiscount_S			= DBO.Currency_GetRoundedValue(@TotalDiscount_S				, @CurrencyID		, -1)
		SET @NetTotalAfterDiscount_S	= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount_S		, @CurrencyID		, -1)
		SET @TaxAmount_S				= DBO.Currency_GetRoundedValue(@TaxAmount_S					, @CurrencyID		, -1)
		SET @NetTotalAfterTax_S			= DBO.Currency_GetRoundedValue(@NetTotalAfterTax_S			, @CurrencyID		, -1)
		SET @MCNetTotalBeforeDiscount_S	= DBO.Currency_GetRoundedValue(@MCNetTotalBeforeDiscount_S	, @MainCurrencyID	, -1)
		SET @MCNetTotalAfterDiscount_S	= DBO.Currency_GetRoundedValue(@MCNetTotalAfterDiscount_S	, @MainCurrencyID	, -1)
		SET @MainCurrencyTaxAmount_S	= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount_S		, @MainCurrencyID	, -1)
		SET @MCNetTotalAfterTax_S		= DBO.Currency_GetRoundedValue(@MCNetTotalAfterTax_S		, @MainCurrencyID	, -1)

		IF @NetTotalBeforeDiscount_S <> ISNULL(@Amount,0)
		BEGIN

			SET @ErrorMessage = 'Net total before discount summation in services screen does not equal net total before discount in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'صافي الإجمالي قبل الخصم في شاشة الخدمات لا يساوي صافي الإجمالي قبل الخصم في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TotalDiscount_S <> ISNULL(@TotalDiscount,0)
		BEGIN

			SET @ErrorMessage = 'Total discount summation in services screen does not equal total discount in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع مبلغ الخصم الإجمالي في شاشة الخدمات لا يساوي مبلغ الخصم في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @NetTotalAfterDiscount_S <> ISNULL(@NetTotalAfterDiscount,0)
		BEGIN

			SET @ErrorMessage = 'Net total after discount summation in services screen does not equal net total after discount in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'صافي الإجمالي قبل الخصم في شاشة الخدمات لا يساوي صافي الإجمالي بعد الخصم في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TaxAmount_S <> ISNULL(@TotalTax,0)
		BEGIN

			SET @ErrorMessage = 'Total tax summation in services screen does not equal total tax in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع مبلغ الضريبة الإجمالي في شاشة الخدمات لا يساوي مبلغ الضريبة في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @NetTotalAfterTax_S <> ISNULL(@NetTotalAfterTax,0)
		BEGIN

			SET @ErrorMessage = 'Net total after tax summation in services screen does not equal net total after tax in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'صافي الإجمالي بعد الضريبة في شاشة الخدمات لا يساوي صافي الإجمالي بعد الضريبة في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @MCNetTotalBeforeDiscount_S <> ISNULL(@MainCurrencyAmount,0)
		BEGIN

			SET @ErrorMessage = 'Main currency net total before discount summation in services screen'
								+' does not equal main currency net total before discount in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'صافي الإجمالي قبل الخصم بالعملة الرئيسية في شاشة الخدمات لا يساوي صافي الإجمالي قبل الخصم بالعملة الرئيسية في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @MCNetTotalAfterDiscount_S <> ISNULL(@MCNetTotalAfterDiscount,0)
		BEGIN

			SET @ErrorMessage = 'Main currency net total after discount summation in services screen'
								+' does not equal main currency net total after discount in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'صافي الإجمالي بعد الخصم بالعملة الرئيسية في شاشة الخدمات لا يساوي صافي الإجمالي بعد الخصم بالعملة الرئيسية في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @MainCurrencyTaxAmount_S <> ISNULL(@MainCurrencyTaxAmount,0)
		BEGIN

			SET @ErrorMessage = 'Main currency tax amount summation in services screen'
								+' does not equal main currency tax amount in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع مبلغ الضريبة بالعملة الرئيسية الإجمالي في شاشة الخدمات لا يساوي مبلغ الضريبة بالعملة الرئيسية في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @MCNetTotalAfterTax_S <> ISNULL(@MCNetTotalAfterTax,0)
		BEGIN

			SET @ErrorMessage = 'Main currency net total after tax summation in services screen does main currency not equal net total after tax in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'صافي الإجمالي بعد الضريبة بالعملة الرئيسية في شاشة الخدمات لا يساوي صافي الإجمالي بعد الضريبة بالعملة الرئيسية في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Booking status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحجز لا بد ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymBookingPackages_Create
CREATE PROCEDURE [dbo].[GymBookingPackages_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ExpiryPeriodTypeID		VARCHAR(50)
	DECLARE @ExpiryPeriodValue		INT
	DECLARE	@NumberOfSessions		INT
	DECLARE @Amount					DECIMAL(18,6)

	DECLARE @GetDate				DATE
	DECLARE @NewDate				DATE
	DECLARE @NumberOfDays			INT
	DECLARE	@Period_Session			INT
	DECLARE @Amount_PS				DECIMAL(18,6)
	DECLARE @NumberOfSessions_PS	INT

	DECLARE @SessionID				INT

	DECLARE @TransCount				INT					DECLARE @ErrorMessage		VARCHAR(250)

	SELECT @ExpiryPeriodTypeID	= ExpiryPeriodTypeID	,
		   @ExpiryPeriodValue	= ExpiryPeriodValue		,
		   @NumberOfSessions	= NumberOfSessions		,
		   @Amount				= Amount
		FROM GymBookingPackages
	WHERE ID = @ID

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymBookingPackageSessions
	WHERE BookingPackageID = @ID
	
	SET @GetDate = CONVERT(DATE ,GETDATE())

	IF @ExpiryPeriodTypeID = 'Daily'
	BEGIN

		SET @Period_Session	= @ExpiryPeriodValue / @NumberOfSessions
		
	END

	ELSE IF @ExpiryPeriodTypeID = 'Weekly'
	BEGIN
	
		SET @NewDate		= DATEADD (DAY , -1 , DATEADD(WEEK , @ExpiryPeriodValue , @GetDate ))
		SET @NumberOfDays	= DATEDIFF ( DAY , DATEADD (DAY , -1 , @NewDate ) , @GetDate )
		SET @Period_Session	= @NumberOfDays / @NumberOfSessions
		
	END

	ELSE IF @ExpiryPeriodTypeID = 'Monthly'
	BEGIN

		SET @NewDate		= DATEADD (DAY , -1 , DATEADD(MONTH , @ExpiryPeriodValue , @GetDate ))
		SET @NumberOfDays	= DATEDIFF ( DAY , DATEADD (DAY , -1 , @NewDate ) , @GetDate )
		SET @Period_Session	= @NumberOfDays / @NumberOfSessions

	END

	ELSE IF @ExpiryPeriodTypeID = 'Yearly'
	BEGIN

		SET @NewDate		= DATEADD (DAY , -1 , DATEADD(YEAR , @ExpiryPeriodValue , @GetDate ))
		SET @NumberOfDays	= DATEDIFF ( DAY , DATEADD (DAY , -1 , @NewDate ) , @GetDate )
		SET @Period_Session	= @NumberOfDays / @NumberOfSessions

	END

	DECLARE @Counter INT
		SET @Counter = ISNULL(@TransCount,0)
	
	WHILE ( @Counter < @NumberOfSessions )
	BEGIN
		
		INSERT INTO GymBookingPackageSessions
			(	CompanyID		, Seq				, PeriodTypeID	, 
				PeriodValue		, BookingPackageID	)

		VALUES 
			(	@CompanyID		, NULL				, 'Daily'		,
				@Period_Session	, @ID				) 

		SET @SessionID = SCOPE_IDENTITY()

		EXECUTE GymBookingPackagesScheduleBooking_Create NULL , @SessionID , @CompanyID , @UserID , @LanguageID

		SET @Counter  = @Counter  + 1

	END

	SET @TransCount  = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymBookingPackageSessions
	WHERE BookingPackageID = @ID

	IF @TransCount <> @NumberOfSessions
	BEGIN

		SET @ErrorMessage = 'Number of sessions in main screen not equal number of sessions in sessions screen'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'عدد الجلسات في الشاشة الرئيسية لا يساوي عدد الجلسات في شاشة الجلسات'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymBookingPackageServices
	WHERE BookingPackageID = @ID

	IF ISNULL(@TransCount,0) > 0
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = SUM(NumberOfSessions)
			FROM GymBookingPackageServices
		WHERE BookingPackageID = @ID

		IF ISNULL(@TransCount,0) <> @NumberOfSessions
		BEGIN

			SET @ErrorMessage = 'Number of sessions in main screen not equal summation number of sessions in services screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الجلسات في الشاشة الرئيسية لا يساوي مجموع عدد الجلسات في شاشة الخدمات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SELECT	@Amount_PS = ISNULL(SUM(TotalPrice),0)
			FROM GymBookingPackageServices
		WHERE BookingPackageID = @ID

		IF @Amount <> @Amount_PS
		BEGIN

			SET @ErrorMessage = 'Amount defined in main does not equal total summation amount in services screen'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'المبلغ المحدد بالرئيسية لا يساوي إجمالي مبلغ في شاشة الخدمات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

END


-- SQL_STORED_PROCEDURE GymBookingPackageServices_Create
CREATE PROCEDURE [dbo].[GymBookingPackageServices_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ProductID			INT
	DECLARE @SalesPrice			DECIMAL(18,6)
	DECLARE @UnitPrice			DECIMAL(18,6)
	DECLARE @TotalPrice			DECIMAL(18,6)
	DECLARE @NumberOfSessions	INT

	DECLARE @TotalPrice_R		DECIMAL(18,6)

	SELECT	@ProductID			= ProductID			,
			@UnitPrice			= UnitPrice			,
			@TotalPrice			= TotalPrice		,
			@NumberOfSessions	= NumberOfSessions
		FROM GymBookingPackageServices
	WHERE ID = @ID

	SELECT @SalesPrice = SalesPrice
		FROM InvProducts
	WHERE ID = @ProductID

	SET @TotalPrice_R = @SalesPrice * @NumberOfSessions

	IF @TotalPrice_R <> @TotalPrice
	BEGIN

		SET @TotalPrice = @TotalPrice_R
		SET	@UnitPrice	= @SalesPrice

	END

	UPDATE GymBookingPackageServices
		SET UnitPrice	= @UnitPrice	,
			TotalPrice	= @TotalPrice
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE GymBookingPackagesScheduleBooking_Create
CREATE PROCEDURE [dbo].[GymBookingTypeScheduleBooking_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN	
	
	DECLARE @Seq				INT
	DECLARE @BookingPackageID	INT

	SELECT	@BookingPackageID	= BookingPackageID	,
			@Seq				= Seq
		FROM GymBookingPackageSessions
	WHERE ID = @ID

	IF @Seq IS NULL
	BEGIN

		SELECT @Seq = MAX(ISNULL(Seq, 0)) + 1
			FROM GymBookingPackageSessions
		WHERE BookingPackageID = @BookingPackageID

		UPDATE GymBookingPackageSessions
			SET Seq = @Seq
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE GymBookingSchedule_Create

-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBookingSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @EmpID			INT
	DECLARE @LocationID		INT
	DECLARE @SessionDate	DATE
	DECLARE @FromTime		DATETIME
	DECLARE @ToTime			DATETIME
	DECLARE @BookingID		INT
	DECLARE @ConflictTime	BIT

	DECLARE @TransCount		INT

	SELECT	@EmpID			= EmpID			,
			@LocationID		= LocationID	,
			@SessionDate	= SessionDate	,
			@FromTime		= FromTime		,
			@ToTime			= ToTime		,
			@BookingID		= BookingID
		FROM GymBookingSchedule
	WHERE ID = @ID

	DELETE FROM GymBookingScheduleEmpConflictTime
		WHERE BookingSessionID = @ID

	SET @TransCount	= 0

	SELECT @TransCount = COUNT(BS.ID)
		FROM GymBookingSchedule BS
		INNER JOIN GymBooking B ON B.ID = BS.BookingID
	WHERE BS.ID				<> @ID
	  AND B.BookingStatusID IN ( 'Active' , 'Approved' )
	  AND BS.FromTime		IS NOT NULL
	  AND BS.ToTime			IS NOT NULL


	IF ISNULL(@TransCount,0) > 0
	BEGIN

		INSERT INTO GymBookingScheduleEmpConflictTime
            (	CompanyID			, LocationID		, SessionDate			, 
				FromTime			, ToTime			, DurationInMinutes		, 
				DurationInHours		, BookingSessionID	, BookingID				)

		SELECT	@CompanyID			, LocationID		, SessionDate			,
				BS.FromTime			, BS.ToTime			, BS.DurationInMinutes	, 
				BS.DurationInHours	, @ID				, @BookingID
			FROM GymBookingSchedule BS
			INNER JOIN GymBooking B ON B.ID = BS.BookingID
		WHERE ( BS.EmpID			= @EmpID
				  OR BS.LocationID	= @LocationID )
		  AND B.BookingStatusID IN ( 'Active' , 'Approved' )
		  AND SessionDate		= @SessionDate
		  AND BS.FromTime		IS NOT NULL
		  AND BS.ToTime			IS NOT NULL

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymBookingScheduleEmpConflictTime
	WHERE BookingSessionID	= @ID
	  AND SessionDate		= @SessionDate
	  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
		    OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )
	  
	IF ISNULL(@TransCount,0) = 0
	BEGIN

		UPDATE GymBookingSchedule
				SET ConflictTime = 0
			WHERE ID = @ID

	END
	
	IF ISNULL(@TransCount,0) > 0
	BEGIN

		UPDATE GymBookingSchedule
				SET ConflictTime = 1
			WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE GymBookingScheduleAttendance_Create
CREATE PROCEDURE [dbo].[GymBookingScheduleAttendance_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @BookingSessionID				INT					DECLARE @BookingID				INT
	DECLARE @SessionStatusID				VARCHAR(50)

	DECLARE @SiteID							INT					DECLARE @StoreID				INT
	
	DECLARE @TransID						INT
	
	DECLARE @ErrorMessage					NVARCHAR(255)

	SELECT  @BookingSessionID	= BookingSessionID		, @BookingID	= BookingID		,
			@SessionStatusID	= SessionStatusID		,
			@SiteID				= SiteID				, @StoreID		= StoreID
		FROM GymBookingScheduleAttendance
	WHERE ID = @ID

	IF @SessionStatusID IN ( 'Created' , 'Scheduled' )
	BEGIN
		
		UPDATE GymBookingScheduleAttendanceTrans
			SET SiteID	= @SiteID	,
				StoreID	= @StoreID
		WHERE ScheduleAttendanceID	= @ID

		DECLARE ScheduleAttendanceTrans CURSOR FOR
			SELECT ID
				FROM GymBookingScheduleAttendanceTrans
					WHERE ScheduleAttendanceID = @ID

		OPEN ScheduleAttendanceTrans
		FETCH NEXT FROM ScheduleAttendanceTrans INTO @TransID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			EXECUTE GymBookingScheduleAttendanceTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM ScheduleAttendanceTrans INTO @TransID

		END
		CLOSE ScheduleAttendanceTrans
		DEALLOCATE ScheduleAttendanceTrans

	END

END


-- SQL_STORED_PROCEDURE GymBookingScheduleAttendance_FinalApprove
CREATE PROCEDURE [dbo].[GymBookingScheduleAttendance_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @BookingSessionID			INT						DECLARE @BookingID						INT			
	DECLARE @SessionStatusID			VARCHAR(50)
	
	DECLARE @CustID						INT						DECLARE @CustCode						VARCHAR(50)
	DECLARE @EmpID						INT

	DECLARE @ProductID_H				INT
	DECLARE @DescriptionEn				VARCHAR(250)			DECLARE @DescriptionAr					VARCHAR(250)

	DECLARE @ServiceID					INT			
	DECLARE @FromTime					DATETIME				DECLARE @ToTime							DATETIME	
	DECLARE @AttendanceTypeID			VARCHAR(50)				DECLARE @CustomerSignecher				VARBINARY(MAX)
	DECLARE @ReasonForChangeDateSession	NVARCHAR(MAX)	

	DECLARE @RevenueAmount				DECIMAL(18,6)			DECLARE @CommissionAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyRevenueAmount	DECIMAL(18,6)			DECLARE @MainCurrencyCommissionAmount	DECIMAL(18,6)

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)			DECLARE @AllowanceInstallmentDate		DATE

	DECLARE @ProductID					INT						DECLARE	@ProductCode					VARCHAR(50)
	DECLARE	@CountingTypeID				VARCHAR(50)				DECLARE	@ProductTypeID					VARCHAR(50)

	DECLARE	@BatchControlAtSales		BIT						DECLARE	@SerialControlAtSales			BIT

	DECLARE @UOMID						INT						DECLARE @Qty							INT
	DECLARE @MainUOMID					INT						DECLARE @MainUOMQty						INT
	DECLARE	@StockQtyID					INT						DECLARE	@StockQtyTransID				INT
	DECLARE	@In_Qty						DECIMAL(18,6)			DECLARE	@In_Amount						DECIMAL(18,6)
	DECLARE	@In_TotalAmount				DECIMAL(18,6)

	DECLARE @SiteID						INT						DECLARE @StoreID						INT
	DECLARE	@LocationID					INT						DECLARE	@RackID							INT
	DECLARE	@ShelfID					INT						DECLARE	@BinID							INT

	DECLARE @TotalAmount				DECIMAL(18,6)			DECLARE @MainCurrencyTotalAmount		DECIMAL(18,6)

	DECLARE @VoucherDate				DATE					DECLARE @VoucherID						VARCHAR(50)
	DECLARE @ID_Journal					INT						DECLARE @JournalNameID					INT
	DECLARE @ID_Journal_Trans			INT
	DECLARE @ReferenceDate				DATE					DECLARE @ReferenceDocument				VARCHAR(50)
	DECLARE @Note						NVARCHAR(50)

	DECLARE @LedgerAccountID_OUT		INT						DECLARE @OffsetLedgerAccountID_OUT		INT

	DECLARE	@ReferenceJournalID			INT						DECLARE	@ReferenceJournalTransID		INT
	DECLARE	@StockTransactionTypeID		VARCHAR(50)

	DECLARE @ScheduleAttendanceTransID	INT						DECLARE @MainCurrencyCostPerUnit		DECIMAL(18,6)
	DECLARE @MainCurrencyCostTotal		DECIMAL(18,6)

	DECLARE @DescriptionEn_T			VARCHAR(250)			DECLARE @DescriptionAr_T				NVARCHAR(255)

	DECLARE @LedgerAccountID			INT						DECLARE @InvPostingProfileID			VARCHAR(100)

	DECLARE @DescriptionEn_Emp			VARCHAR(250)			DECLARE @DescriptionAr_Emp				NVARCHAR(255)
	DECLARE @EmpTransID_Out				INT

	DECLARE @CreatedDate				DATE					DECLARE @CreatedUser					INT
	DECLARE @ReferenceTableName			VARCHAR(50)				DECLARE @ReferenceTableRecordID			INT

	DECLARE @AllowanceTypeID			INT

	DECLARE @RevenueLedgerAccountID		INT						DECLARE @PrepaidRevenueLedgerAccountID	INT

	DECLARE	@BatchTempID				INT						DECLARE	@BatchTempTransID				INT
	DECLARE	@BatchID					INT						DECLARE	@BarCode						VARCHAR(50)
	DECLARE	@BatchCode					VARCHAR(50)
	DECLARE	@ManufacturingDate			DATE					DECLARE	@ExpiryDate						DATE
	DECLARE	@BatchesQty					DECIMAL(18,6)			DECLARE	@BatchesMainUOMQty				INT

	DECLARE	@SerialTempID				INT						DECLARE	@SerialTempTransID				INT
	DECLARE	@SerialID					INT						DECLARE	@SN								VARCHAR(50)
	DECLARE @MacAddress					VARCHAR(250)			DECLARE	@SerialsCount					INT

	DECLARE	@TransCount					INT						DECLARE @ErrorMessage					NVARCHAR(250)

	SELECT  @BookingSessionID			= BookingSessionID						, @BookingID					= BookingID										,
			@SessionStatusID			= SessionStatusID						, @AllowanceInstallmentDate		= ISNULL(AllowanceInstallmentDate,SessionDate)	,
			@DescriptionEn				= DescriptionEn							, @DescriptionAr				= DescriptionAr									,
			@EmpID						= EmpID									, @CustID						= CustID										, 
			@ServiceID					= ServiceID								, @ProductID_H					= ProductID										, 
			@VoucherDate				= SessionDate							,
			@FromTime					= FromTime								, @ToTime						= ToTime										,
			@AttendanceTypeID			= AttendanceTypeID						, @CustomerSignecher			= CustomerSignecher								,
			@CurrencyID					= CurrencyID							, @ReasonForChangeDateSession	= ReasonForChangeDateSession					,
			@RevenueAmount				= ISNULL(RevenueAmount, 0)				, @CommissionAmount				= ISNULL(CommissionAmount, 0)					,
			@MainCurrencyRevenueAmount	= ISNULL(MainCurrencyRevenueAmount, 0)	, @MainCurrencyCommissionAmount	= ISNULL(MainCurrencyCommissionAmount, 0)		,
			@VoucherID					= LedgerVoucherID						, @ExchangeRate					= ISNULL(ExchangeRate, 0)
		FROM GymBookingScheduleAttendance
	WHERE ID = @ID
	
	IF @SessionStatusID = 'Requested'
	BEGIN
		
		SELECT @CustCode = Code
			FROM CustTable
		WHERE ID = @CustID

		SELECT @AllowanceTypeID = AllowanceTypeID
			FROM GymBookingPackageServices
		WHERE ID = @ServiceID

		SELECT	@RevenueLedgerAccountID			= RevenueBookingLedgerAccountID			,
				@PrepaidRevenueLedgerAccountID	= PrepaidRevenueBookingLedgerAccountID
			FROM GymParameter
		WHERE ID = 1

		--### ### ### CREATE JOURNAL	### ### ### START
		BEGIN

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymBookingScheduleAttendance'
			SET @ReferenceTableRecordID	= @ID
			SET	@Note					= '-'
			SET @ReferenceDate			= NULL
			SET @ReferenceDocument		= NULL

			IF @ID_Journal IS NULL
			BEGIN
				
				SELECT @JournalNameID = BookingAttendanceJournalNameID
					FROM GymParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal name ID is NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionEn		, @DescriptionAr			, @MainCurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID		,
														@Note				, @ErrorMessage OUTPUT
			
			END
			ELSE
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @VoucherDate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

			SET @ReferenceJournalID = @ID_Journal

		END
		-- ### ### ### CREATE JOURNAL ### ### ### END

		SET @TotalAmount				= @RevenueAmount				+ @CommissionAmount
		SET @MainCurrencyTotalAmount	= @MainCurrencyCommissionAmount + @MainCurrencyRevenueAmount

		SET @TotalAmount				= ISNULL(@TotalAmount				, 0)
		SET @MainCurrencyTotalAmount	= ISNULL(@MainCurrencyTotalAmount	, 0)

		IF @TotalAmount > 0
		BEGIN

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Ledger'						, @PrepaidRevenueLedgerAccountID		,
																@TotalAmount					, 0										,
																@MainCurrencyTotalAmount		, 0										,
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
		
			IF @RevenueAmount > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @RevenueLedgerAccountID				,
																	0								, @RevenueAmount						,
																	0								, @MainCurrencyRevenueAmount			,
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

			IF @CommissionAmount > 0
			BEGIN
			
				IF @AllowanceTypeID IS NULL
				BEGIN

					SET @ErrorMessage = 'Allowance type is null, please check booking packages screen'

					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع المخصص غير موجود ، يرجى التحقق من شاشة حزم الحجز'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT	@DescriptionEn_Emp	= FullNameEn	,
						@DescriptionAr_Emp	= FullNameAr
					FROM HrEmpTable
				WHERE ID = @EmpID

				EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID_Out		OUTPUT		, '****'						, 
															@EmpID							, @VoucherDate					,
															@DescriptionEn					, @DescriptionAr				, 
															@AllowanceTypeID				, NULL							, 
															'Manual'						, @CommissionAmount				, 
															@AllowanceInstallmentDate		, 1								,
															0								,
															@CommissionAmount				, 0								, 
															@CommissionAmount				,
															NULL							, NULL							,
															NULL							, @VoucherID					,
															NULL							, NULL							, 
															NULL							, NULL							, 
															NULL							, NULL							,
															NULL							, NULL							, 
															@CurrencyID						,
															@ReferenceTableName				, @ReferenceTableRecordID		,
															''								,
															@CompanyID						, @UserID						, 
															@LanguageID						, @ErrorMessage			OUTPUT
		
			END

		END

		DECLARE ScheduleAttendanceTrans CURSOR FOR
			SELECT	BSAT.ID					,
					BSAT.ProductID			, InvP.Code							,
					BSAT.DescriptionEn		, BSAT.DescriptionAr				,
					InvP.CountingTypeID		, InvP.ProductTypeID				,
					BSAT.SiteID				, BSAT.StoreID						, BSAT.LocationID					,
					BSAT.RackID				, BSAT.ShelfID						, BSAT.BinID						,
					BSAT.UOMID				, BSAT.Qty							, BSAT.MainUOMID					, 
					BSAT.MainUOMQty			, ISNULL(BatchControlAtSales, 0)	, ISNULL(SerialControlAtSales, 0)
				FROM GymBookingScheduleAttendanceTrans BSAT
							INNER JOIN InvProducts InvP	ON InvP.ID = BSAT.ProductID
					WHERE ScheduleAttendanceID = @ID

		OPEN ScheduleAttendanceTrans
		FETCH NEXT FROM ScheduleAttendanceTrans INTO	@ScheduleAttendanceTransID	,
														@ProductID					, @ProductCode				,
														@DescriptionEn_T			, @DescriptionAr_T			,
														@CountingTypeID				, @ProductTypeID			,
														@SiteID						, @StoreID					, @LocationID				,
														@RackID						, @ShelfID					, @BinID					,
														@UOMID						, @Qty						, @MainUOMID				,
														@MainUOMQty					, @BatchControlAtSales		, @SerialControlAtSales

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableName			= 'GymBookingScheduleAttendanceTrans'
			SET @ReferenceTableRecordID		= @ScheduleAttendanceTransID
			SET @StockTransactionTypeID		= 'Issued'
			SET @ReferenceJournalTransID	= NULL
			SET @MainCurrencyCostPerUnit	= 0
			SET @MainCurrencyCostTotal		= 0

			-- Validate "CheckStoreDimensions"
			SET @ErrorMessage = DBO.Inv_CheckStoreDimensions(@SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID )

			IF @ErrorMessage <> 'OK'
			BEGIN

				SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ProductID) + ' - Line ' +
											CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				IF @LanguageID = 2
					SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID) + ' - الصف : ' +
											CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			-- Validate "CheckProductLevelValidation"
			SET @ErrorMessage = DBO.InvProduct_CheckLevelValidation (@ProductID , @SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID)

			IF @ErrorMessage <> 'OK'
			BEGIN

				SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ProductID) + ' - Line ' +
											CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				IF @LanguageID = 2
					SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID) + ' - الصف : ' +
											CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			-- Validate "CheckProductCountingType"
			SET @ErrorMessage = DBO.InvProduct_CheckCountingType(@ProductID)

			IF @ErrorMessage <> 'OK'
			BEGIN

				SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ProductID) + ' - Line ' +
											CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				IF @LanguageID = 2
					SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID) + ' - الصف : ' +
											CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE InvProducts_GetCosting_NEW	@ProductID	, @MainUOMQty			, @SiteID		, @StoreID			,
												0			, @VoucherDate			, 
												@CompanyID	, @UserID				, @LanguageID	, 
												@MainCurrencyCostPerUnit	OUTPUT	, @MainCurrencyCostTotal	OUTPUT	,
												@ErrorMessage				OUTPUT

			IF ISNULL(@MainCurrencyCostTotal , -1 ) < 0
			BEGIN

				SET @ErrorMessage = 'The Cost Not Found For ' + CONVERT(VARCHAR(50) , @ProductID ) + ' - Line '
										+ CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				IF @LanguageID = 2
					SET @ErrorMessage = 'التكلفة غير موجودة للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID ) + ' - الصف : '
										+ CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @CountingTypeID = 'Perpetual' AND @ProductTypeID <> 'Service'
			BEGIN

				IF @MainCurrencyCostTotal > 0
				BEGIN

					SET @MainCurrencyCostPerUnit	= DBO.Currency_GetRoundedValue(@MainCurrencyCostPerUnit	, @MainCurrencyID, -1)
					SET @MainCurrencyCostTotal		= DBO.Currency_GetRoundedValue(@MainCurrencyCostTotal	, @MainCurrencyID, -1)

					-- ### Line 1 ### -- START

					-- Fetch GL Account
					SET @InvPostingProfileID = 'COGS'

					SET @LedgerAccountID = DBO.InvProduct_GetLedgerAccountID(@ProductID , @InvPostingProfileID)

					IF @LedgerAccountID IS NULL
					BEGIN

						SET @ErrorMessage = 'COGS - Ledger Account is not defined for Product: ' + CONVERT(VARCHAR(50) , @ProductID ) + ' - Line ' 
											+ CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

						IF @LanguageID = 2
							SET @ErrorMessage = 'COGS - غير مرتبط بحساب للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID ) + ' - الصف : ' 
											+ CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, NULL									,
																		'Ledger'						, @LedgerAccountID						,
																		@MainCurrencyCostTotal			, 0										,
																		0								, 0										,
																		@MainCurrencyID					, 0										,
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

					-- ### Line 1 ### -- END

					-- ### Line 2 ### -- START

					-- Fetch GL Account

					SET @InvPostingProfileID	= 'SO-INV'

					SET @ErrorMessage			= 'SO-INV - '

					IF @LanguageID = 2
						SET @ErrorMessage = 'طلب البيع - '

					SET @LedgerAccountID = DBO.InvProduct_GetLedgerAccountID(@ProductID , @InvPostingProfileID)

					IF @LedgerAccountID IS NULL
					BEGIN

						SET @ErrorMessage = @ErrorMessage + ' Ledger Account is not defined for Product:' + CONVERT(VARCHAR(50) , @ProductID ) + ' - Line ' 
												+ CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

						IF @LanguageID = 2
							SET @ErrorMessage = @ErrorMessage + ' غير مرتبط بحساب للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID ) + ' - Line ' 
													+ CONVERT(VARCHAR(50) , @ScheduleAttendanceTransID )

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, NULL									,
																		'Ledger'						, @LedgerAccountID						,
																		0								, @MainCurrencyCostTotal				,
																		0								, 0										,
																		@MainCurrencyID					, 0										,
																		NULL							, NULL									,
																		NULL							,
																		@DescriptionEn_T				, @DescriptionAr_T						,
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

					SET @ReferenceJournalTransID = @ID_Journal_Trans

					-- ### Line 2 ### -- END

				END

			END

			-- ### UPDATE GymBookingScheduleAttendanceTrans ### --
			UPDATE GymBookingScheduleAttendanceTrans
				SET MainCurrencyCostPerUnit			= @MainCurrencyCostPerUnit	,
					MainCurrencyCostTotal			= @MainCurrencyCostTotal	,
					MainCurrencyCostPerUnit_Temp	= @MainCurrencyCostPerUnit	,
					MainCurrencyCostTotal_Temp		= @MainCurrencyCostTotal
			WHERE ScheduleAttendanceID	= @ID
			  AND ID					= @ScheduleAttendanceTransID
			-- ### UPDATE GymBookingScheduleAttendanceTrans ### --

			EXECUTE	dbo.InvProductStockQty_Create	@ProductID									, @SiteID									,
													@StoreID									, @LocationID								,
													@RackID										, @ShelfID									,
													@BinID										,
													@VoucherDate								,
													@UOMID										, @Qty										, 
													@MainUOMID									, @MainUOMQty								, 
													@MainCurrencyCostPerUnit					, @MainCurrencyCostTotal					, 
													0											, 0											, 
													0											, 0											,
													@StockTransactionTypeID						, 'GymBookingScheduleAttendance'			,
													@ID											, @ScheduleAttendanceTransID				,
													0											, NULL										,
													'Customer'									, @CustCode									,
													@CustID										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													@ReferenceJournalID							, @ReferenceJournalTransID					,
													@InvPostingProfileID						, NULL										,
													NULL										, NULL										,
													@StockQtyID							OUTPUT	, @StockQtyTransID					OUTPUT	,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										,
													@ReferenceTableName							, @ReferenceTableRecordID					,
													NULL										, NULL										,
													@Note										,
													@CompanyID									, @UserID									,
													@LanguageID									, @ErrorMessage						OUTPUT

			SET @In_Amount = @In_TotalAmount / @MainUOMQty

			-- ### ### ### Serials ### ### ###
			BEGIN

				SET @SerialTempID = NULL

				SELECT @SerialTempID = ID
					FROM InvProductSerialTemp
				WHERE LinkedRecordID	= @ScheduleAttendanceTransID
				  AND LinkedTable		= 'GymBookingScheduleAttendanceTrans'

				DELETE InvProductSerialTempTrans
					WHERE SerialTempID	= @SerialTempID
					  AND ProductID		<> @ProductID

				DELETE InvProductSerialTemp
					WHERE LinkedRecordID	= @ScheduleAttendanceTransID
					  AND LinkedTable		= 'GymBookingScheduleAttendanceTrans'
					  AND NOT EXISTS(SELECT ID
										FROM InvProductSerialTempTrans
											WHERE SerialTempID = InvProductSerialTemp.ID)

				-- ### #### Serial VALIDATION ### ### --

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM InvProductSerialTempTrans
				WHERE SerialTempID = @SerialTempID
				GROUP BY SN

				IF ISNULL(@TransCount, 0) > 1
				BEGIN

					SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
												+ ' Serials Duplicates Not Allowed'

					IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
												+ ' تكرار التسلسل غير مسموح'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

				IF @SerialControlAtSales = 1
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

					IF @SerialTempID IS NULL OR ISNULL(@TransCount, 0) = 0
					BEGIN

						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
													+ ' Should Have Serials.'

						IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
													+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN

					END

					SELECT @SerialsCount = COUNT(ID)
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

					IF @SerialsCount <> @Qty
					BEGIN

						SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID) 
													+ ' Should Same Serials Count.'

						IF @LanguageID = 2
							SET @ErrorMessage = 'كمية المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID) 
													+ ' لابد ان تساوي كمية التسلسل خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN

					END

				END
				-- ### #### Serial VALIDATION ### ### --

				-- ### #### Serial INSERT ### ### --
				DECLARE InvProductSerialTempTrans CURSOR FOR 
					SELECT ID , SerialID , SN , MacAddress
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

				OPEN InvProductSerialTempTrans 

				FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SerialID , @SN , @MacAddress

				WHILE @@FETCH_STATUS = 0
				BEGIN
				
					IF @SerialID IS NULL
					BEGIN

						SELECT	@SerialID = ID
							FROM InvProductSerials
						WHERE ProductID	= @ProductID
						  AND SN		= @SN

						IF @SerialID IS NULL
						BEGIN

							SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
														+ ' SerialID IS NULL'

							IF @LanguageID = 2
								SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
														+ ' رقم التسلسل غير موجود'

							RAISERROR (@ErrorMessage, 18 , 2)
							RETURN

						END
						ELSE
						BEGIN

							UPDATE InvProductSerialTempTrans
								SET SerialID = @SerialID
							WHERE ID = @SerialTempTransID

						END

					END

					EXECUTE InvProductStockQtyTransSerials_Create	@StockQtyID						, @StockQtyTransID			,
																	@ProductID						, @SiteID					,
																	@StoreID						, @LocationID				,
																	@RackID							, @ShelfID					,
																	@BinID							, @SerialID					,
																	@In_Amount						, @StockTransactionTypeID	,
																	'GymBookingScheduleAttendance'	, @ID						,
																	@ScheduleAttendanceTransID		,
																	@ReferenceJournalID				, @ReferenceJournalTransID	,
																	@VoucherDate					,
																	@CompanyID						, @UserID					,
																	@LanguageID						, @Note

					FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SerialID , @SN , @MacAddress

				END

				CLOSE InvProductSerialTempTrans 
				DEALLOCATE InvProductSerialTempTrans
			--	-- ### #### Serial INSERT ### ### --

			END
			-- ### ### ### Serials ### ### ###

			-- ### ### ### Batches ### ### ### 
			BEGIN

				SET @BatchTempID = NULL

				SELECT @BatchTempID = ID
					FROM InvProductBatchTemp
				WHERE LinkedRecordID	= @ScheduleAttendanceTransID
				  AND LinkedTable		= 'GymBookingScheduleAttendanceTrans'

				DELETE InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID
					  AND ( ProductID						<> @ProductID 
							OR ISNULL(Qty			, 0)	<= 0 
							OR ISNULL(MainUOMQty	, 0)	<= 0 )

				DELETE InvProductBatchTemp
					WHERE LinkedRecordID	= @ScheduleAttendanceTransID
					  AND LinkedTable		= 'GymBookingScheduleAttendanceTrans'
					  AND NOT EXISTS (SELECT ID FROM InvProductBatchTempTrans 
										WHERE BatchTempID = InvProductBatchTemp.ID)

				-- ### #### Batches VALIDATION ### ### --

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM InvProductBatchTempTrans
				WHERE BatchTempID = @BatchTempID
				GROUP BY BatchCode
		
				IF ISNULL(@TransCount, 0) > 1
				BEGIN

					SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID) 
												+ ' Batches Duplicates Not Allowed'

					IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID) 
												+ ' تكرار الباتش غير مسموح'

					RAISERROR (@ErrorMessage, 18 , 2)
					RETURN

				END

				IF @BatchControlAtSales = 1
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID

					IF @BatchTempID IS NULL OR ISNULL(@TransCount, 0) = 0
					BEGIN

						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID) + ' Should Have Batch'

						IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID) + ' لابد من وجود رقم الباتش خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN

					END

					SET @BatchesQty			= 0
					SET @BatchesMainUOMQty	= 0

					SELECT	@BatchesQty			= ISNULL(SUM(Qty) , 0 )			,
							@BatchesMainUOMQty	= ISNULL(SUM(MainUOMQty) , 0)
						FROM InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID

					IF @BatchesQty <> @MainUOMQty OR @BatchesMainUOMQty <> @MainUOMQty
					BEGIN

						SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), @ScheduleAttendanceTransID) 
													+ ' Should be same batches MainUOM Qty.'

						IF @LanguageID = 2
							SET @ErrorMessage = 'كمية المنتج بالوحدة الاساسية فى الصف : ' + CONVERT(VARCHAR(10), @ScheduleAttendanceTransID) 
													+ ' لابد ان تساوي كمية الباتش خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN

					END

				END
				-- ### #### Batches VALIDATION ### ### --

				-- ### #### Batch INSERT ### ### --
				DECLARE InvProductBatchTempTrans CURSOR FOR 
					SELECT ID , BatchID , BarCode , BatchCode , ManufacturingDate , ExpiryDate , Qty , MainUOMQty
						FROM InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID

				OPEN InvProductBatchTempTrans 
		
				FETCH NEXT FROM InvProductBatchTempTrans INTO	@BatchTempTransID	, @BatchID		, @BarCode	, @BatchCode	,
																@ManufacturingDate	, @ExpiryDate	, @Qty		, @MainUOMQty
		
				WHILE @@FETCH_STATUS = 0 
				BEGIN

					IF @BatchID IS NULL
					BEGIN

						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
													+ ' BatchID IS NULL'

						IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ScheduleAttendanceTransID)
													+ ' رقم الباتش غير موجود'

						RAISERROR (@ErrorMessage, 18 , 2)
						RETURN

					END

					SET @In_Qty			= @MainUOMQty
					SET @In_TotalAmount = @In_Amount * @MainUOMQty

					SET @ErrorMessage	= ''

					EXECUTE InvProductStockQtyTransBatches_Create	@StockQtyID					, @StockQtyTransID					,
																	@ProductID					, @SiteID							,
																	@StoreID					, @LocationID						,
																	@RackID						, @ShelfID							,
																	@BinID						, @BatchID							,
																	@In_Qty						, @In_Amount						,
																	@In_TotalAmount				,
																	@StockTransactionTypeID		, 'GymBookingScheduleAttendance'	,
																	@ID							, @ScheduleAttendanceTransID		,
																	@ReferenceJournalID			, @ReferenceJournalTransID			,
																	@VoucherDate				, @CompanyID						,
																	@UserID						, @LanguageID						,
																	@Note						, @ErrorMessage

					FETCH NEXT FROM InvProductBatchTempTrans INTO	@BatchTempTransID	, @BatchID		, @BarCode	, @BatchCode	,
																	@ManufacturingDate	, @ExpiryDate	, @Qty		, @MainUOMQty

				END

				CLOSE InvProductBatchTempTrans 
				DEALLOCATE InvProductBatchTempTrans
				-- ### #### Batch INSERT ### ### --

			END
			-- ### ### ### Batches ### ### ###

			FETCH NEXT FROM ScheduleAttendanceTrans INTO	@ScheduleAttendanceTransID	,
															@ProductID					, @ProductCode				,
															@DescriptionEn_T			, @DescriptionAr_T			,
															@CountingTypeID				, @ProductTypeID			,
															@SiteID						, @StoreID					, @LocationID				,
															@RackID						, @ShelfID					, @BinID					,
															@UOMID						, @Qty						, @MainUOMID				,
															@MainUOMQty					, @BatchControlAtSales		, @SerialControlAtSales

		END
		CLOSE ScheduleAttendanceTrans
		DEALLOCATE ScheduleAttendanceTrans

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM AccountJournalTrans
		WHERE AccountJournalID	= @ID_Journal

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @VoucherID = NULL

			DELETE AccountJournals
				WHERE ID = @ID_Journal

			UPDATE InvProductStockQtyTrans
				SET ReferenceJournalID = NULL
			WHERE Reference		= 'GymBookingScheduleAttendance'
			  AND ReferenceID	= @ID

		END

		ELSE IF ISNULL(@TransCount, 0) > 0
		BEGIN

			UPDATE InvProductStockQtyTrans
				SET ReferenceJournalID = @ID_Journal
			WHERE Reference		= 'GymBookingScheduleAttendance'
			  AND ReferenceID	= @ID

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

		END

		UPDATE GymBookingScheduleAttendance
			SET SessionStatusID = 'Posted'			,
				LedgerVoucherID	= @VoucherID		,
				EmpTransID		= @EmpTransID_Out	,
				PostedUser		= @UserID			,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Session status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجلسة لا بد ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymBookingScheduleAttendance_FinalApprove_Backup
CREATE PROCEDURE [dbo].[GymBookingScheduleAttendance_FinalApprove_Backup]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @BookingSessionID			INT						DECLARE @BookingID						INT			
	DECLARE @SessionStatusID			VARCHAR(50)				DECLARE @EmpID							INT	
	DECLARE @DescriptionEn				VARCHAR(250)			DECLARE @DescriptionAr					NVARCHAR(255)
	DECLARE @CustID						INT						DECLARE @ServiceID						INT			
	DECLARE @ProductID					INT						DECLARE @SessionDate					DATE			
	DECLARE @FromTime					DATETIME				DECLARE @ToTime							DATETIME	
	DECLARE @AttendanceTypeID			VARCHAR(50)				DECLARE @CustomerSignecher				VARBINARY(MAX)
	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @ReasonForChangeDateSession		NVARCHAR(MAX)	
	DECLARE @RevenueAmount				DECIMAL(18,6)			DECLARE @CommissionAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyRevenueAmount	DECIMAL(18,6)			DECLARE @MainCurrencyCommissionAmount	DECIMAL(18,6)
	DECLARE @VoucherID					VARCHAR(50)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)			DECLARE @AllowanceInstallmentDate		DATE

	DECLARE @TotalAmount				DECIMAL(18,6)			DECLARE @MainCurrencyTotalAmount		DECIMAL(18,6)

	DECLARE @LedgerAccountID_OUT		INT						DECLARE @OffsetLedgerAccountID_OUT		INT
	DECLARE @ID_Journal					INT						DECLARE @JournalNameID					INT
	DECLARE @ID_Journal_Trans			INT
	DECLARE @ReferenceDate				DATE					DECLARE @ReferenceDocument				VARCHAR(50)
	DECLARE @Note						NVARCHAR(50)
	
	DECLARE @DescriptionEn_Emp			VARCHAR(250)			DECLARE @DescriptionAr_Emp				NVARCHAR(255)
	DECLARE @EmpTransID_Out				INT						DECLARE @ReceiptDate					DATE

	DECLARE @CreatedDate				DATE					DECLARE @CreatedUser					INT
	DECLARE @ReferenceTableName			VARCHAR(50)				DECLARE @ReferenceTableRecordID			INT

	DECLARE @AllowanceTypeID			INT

	DECLARE @RevenueLedgerAccountID		INT						DECLARE @PrepaidRevenueLedgerAccountID	INT

	DECLARE @ScheduleAttendanceTransID	INT						DECLARE @ErrorMessage					NVARCHAR(255)

	SELECT  @BookingSessionID			= BookingSessionID			, @BookingID					= BookingID										,
			@SessionStatusID			= SessionStatusID			, @AllowanceInstallmentDate		= ISNULL(AllowanceInstallmentDate,SessionDate)	,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr									,
			@EmpID						= EmpID						, @CustID						= CustID										, 
			@ServiceID					= ServiceID					, @ProductID					= ProductID										, 
			@SessionDate				= SessionDate				, @ReceiptDate					= SessionDate									,
			@FromTime					= FromTime					, @ToTime						= ToTime										,
			@AttendanceTypeID			= AttendanceTypeID			, @CustomerSignecher			= CustomerSignecher								,
			@CurrencyID					= CurrencyID				, @ReasonForChangeDateSession	= ReasonForChangeDateSession					,
			@RevenueAmount				= RevenueAmount				, @CommissionAmount				= CommissionAmount								,
			@MainCurrencyRevenueAmount	= MainCurrencyRevenueAmount	, @MainCurrencyCommissionAmount	= MainCurrencyCommissionAmount					,
			@VoucherID					= LedgerVoucherID			, @ExchangeRate					= ExchangeRate
		FROM GymBookingScheduleAttendance
	WHERE ID = @ID
	
	SELECT @AllowanceTypeID = AllowanceTypeID
		FROM GymBookingPackageServices
	WHERE ID = @ServiceID

	SELECT	@RevenueLedgerAccountID			= RevenueBookingLedgerAccountID			,
			@PrepaidRevenueLedgerAccountID	= PrepaidRevenueBookingLedgerAccountID
		FROM GymParameter
	WHERE ID = 1

	IF @SessionStatusID = 'Requested'
	BEGIN

		--### ### ### CREATE JOURNAL	### ### ### START
		BEGIN

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymBookingScheduleAttendance'
			SET @ReferenceTableRecordID	= @ID
			SET	@Note					= '-'
			SET @ReferenceDate			= NULL
			SET @ReferenceDocument		= NULL

			IF @ID_Journal IS NULL
			BEGIN
				
				SELECT @JournalNameID = BookingAttendanceJournalNameID
					FROM GymParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal name ID is NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @SessionDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionEn		, @DescriptionAr			, @MainCurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID		,
														@Note				, @ErrorMessage OUTPUT
			
			END
			ELSE
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @SessionDate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END
		-- ### ### ### CREATE JOURNAL ### ### ### END
		
		IF @AllowanceTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Allowance type is null, please check booking packages screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع المخصص غير موجود ، يرجى التحقق من شاشة حزم الحجز'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TotalAmount				= @RevenueAmount + @CommissionAmount

		SET @MainCurrencyTotalAmount	= @MainCurrencyCommissionAmount + @MainCurrencyRevenueAmount

		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
															@ID_Journal_Trans		OUTPUT	, 0										,
															'Ledger'						, @PrepaidRevenueLedgerAccountID		,
															@TotalAmount					, 0										,
															@MainCurrencyTotalAmount		, 0										,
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

		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
															@ID_Journal_Trans		OUTPUT	, 0										,
															'Ledger'						, @RevenueLedgerAccountID				,
															0								, @RevenueAmount						,
															0								, @MainCurrencyRevenueAmount			,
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
												
		SELECT	@DescriptionEn_Emp	= FullNameEn	,
				@DescriptionAr_Emp	= FullNameAr
			FROM HrEmpTable
		WHERE ID = @EmpID

		EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID_Out		OUTPUT		, '****'						, 
													@EmpID							, @ReceiptDate					,
													@DescriptionEn					, @DescriptionAr				, 
													@AllowanceTypeID				, NULL							, 
													'Manual'						, @CommissionAmount				, 
													@AllowanceInstallmentDate		, 1								,
													0								,
													@CommissionAmount				, 0								, 
													@CommissionAmount				,
													NULL							, NULL							,
													NULL							, @VoucherID					,
													NULL							, NULL							, 
													NULL							, NULL							, 
													NULL							, NULL							,
													NULL							, NULL							, 
													@CurrencyID						,
													@ReferenceTableName				, @ReferenceTableRecordID		,
													''								,
													@CompanyID						, @UserID						, 
													@LanguageID						, @ErrorMessage			OUTPUT
		
		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

		UPDATE GymBookingScheduleAttendance
			SET SessionStatusID = 'Posted'			,
				LedgerVoucherID	= @VoucherID		,
				EmpTransID		= @EmpTransID_Out	,
				PostedUser		= @UserID			,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Session status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجلسة لا بد ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymBookingScheduleAttendance_FirstApprove
CREATE PROCEDURE [dbo].[GymBookingScheduleAttendance_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SessionStatusID			VARCHAR(50)

	DECLARE @ErrorMessage				NVARCHAR(255)

	SELECT  @SessionStatusID = SessionStatusID
		FROM GymBookingScheduleAttendance
	WHERE ID = @ID

	IF @SessionStatusID = 'Scheduled'
	BEGIN
	
		UPDATE GymBookingScheduleAttendance
			SET SessionStatusID = 'Requested'
		WHERE ID = @ID

	END
	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Session status should be Scheduled'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجلسة لا بد ان تكون مجدولة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymBookingScheduleAttendance_Reject
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBookingScheduleAttendance_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@ErrorMessage		VARCHAR(250)
	
	SET @ErrorMessage = 'You cannot reject this transaction, you should defined attendance type'
				
	IF @LanguageID = 2
		SET @ErrorMessage = 'لا يمكنك رفض هذه المعاملة ، يجب تحديد نوع الحضور' 

	RAISERROR(@ErrorMessage , 18 , 1)
	RETURN

END



-- SQL_STORED_PROCEDURE GymBookingScheduleAttendance_Validate
CREATE PROCEDURE [dbo].[GymBookingScheduleAttendance_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @BookingSessionID			INT						DECLARE @BookingID						INT			
	DECLARE @SessionStatusID			VARCHAR(50)				DECLARE @EmpID							INT	
	DECLARE @CustID						INT						DECLARE @ServiceID						INT			
	DECLARE @ProductID					INT						DECLARE @SessionDate					DATE			
	DECLARE @FromTime					DATETIME				DECLARE @ToTime							DATETIME	
	DECLARE @AttendanceTypeID			VARCHAR(50)				DECLARE @CustomerSignecher				VARBINARY(MAX)
	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @ReasonForChangeDateSession		NVARCHAR(MAX)	
	DECLARE @RevenueAmount				DECIMAL(18,6)			DECLARE @CommissionAmount				DECIMAL(18,6)
	DECLARE @MainCurrencyRevenueAmount	DECIMAL(18,6)			DECLARE @MainCurrencyCommissionAmount	DECIMAL(18,6)

	DECLARE @ScheduleAttendanceTransID	INT						DECLARE @Day_BS							DATE
	DECLARE @FromTime_BS				DATETIME				DECLARE @ToTime_BS						DATETIME

	DECLARE @TransCount					INT						DECLARE @ErrorMessage					NVARCHAR(255)

	SELECT  @BookingSessionID			= BookingSessionID			, @BookingID					= BookingID						,
			@SessionStatusID			= SessionStatusID			, @EmpID						= EmpID							,
			@CustID						= CustID					, @ServiceID					= ServiceID						,
			@ProductID					= ProductID					, @SessionDate					= SessionDate					,
			@FromTime					= FromTime					, @ToTime						= ToTime						,
			@AttendanceTypeID			= AttendanceTypeID			, @CustomerSignecher			= CustomerSignecher				,
			@CurrencyID					= CurrencyID				, @ReasonForChangeDateSession	= ReasonForChangeDateSession	,
			@RevenueAmount				= RevenueAmount				, @CommissionAmount				= CommissionAmount				,
			@MainCurrencyRevenueAmount	= MainCurrencyRevenueAmount	, @MainCurrencyCommissionAmount	= MainCurrencyCommissionAmount
		FROM GymBookingScheduleAttendance
	WHERE ID = @ID
	
	IF @SessionStatusID = 'Requested'
	BEGIN
		
		SELECT	@Day_BS			= CONVERT(DATE,SessionDate)	,
				@FromTime_BS	= CONVERT(TIME,FromTime)	,
				@ToTime_BS		= CONVERT(TIME,ToTime)
			FROM GymBookingSchedule
		WHERE ID		= @BookingSessionID
		  AND BookingID	= @BookingID

		IF @SessionDate > CONVERT(DATE, GETDATE())
		BEGIN

			SET @ErrorMessage = 'The date for the session has not yet come, please reschedule sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يحن موعد الجلسة بعد ، يرجى إعادة جدولة الجلسات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @SessionDate <> @Day_BS
		BEGIN

			SET @ErrorMessage = 'The specified day is not the same day that was agreed upon in the booking schedule'

			IF @LanguageID = 2
				SET @ErrorMessage = 'اليوم المحدد ليس هو نفس اليوم الذي تم الاتفاق عليه في جدول الحجوزات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF	CONVERT(TIME,@FromTime)		<> CONVERT(TIME,@FromTime_BS)
		AND @ReasonForChangeDateSession	IS NULL
		BEGIN

			SET @ErrorMessage = 'Please specify the reason for changing the agreed booking session time'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى تحديد سبب تغيير وقت الجلسة التدريبية المتفق عليه' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF	CONVERT(TIME,@ToTime)		<> CONVERT(TIME,@ToTime_BS)
		AND @ReasonForChangeDateSession	IS NULL
		BEGIN

			SET @ErrorMessage = 'Please specify the reason for changing the agreed booking session time'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى تحديد سبب تغيير وقت الجلسة التدريبية المتفق عليه' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AttendanceTypeID	= 'Attendance'
		AND @CustomerSignecher	IS NULL
		BEGIN

			SET @ErrorMessage = 'The customer registered as attendees but he has attendance is not signed, please check customer signecher'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تم تسجيل العميل كحضور ولكن لم يتم توقيع الحضور ، يرجى التحقق من توقيع العميل' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Session status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجلسة لا بد ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymBookingScheduleAttendanceTrans_Create

CREATE PROCEDURE [dbo].[GymBookingScheduleAttendanceTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@ScheduleAttendanceID			INT						DECLARE	@VoucherDate					DATE
	DECLARE @ProjectID						INT						DECLARE @MaterialRequisitionID			INT

	DECLARE @ProductID						INT						DECLARE @UOMID							INT
	DECLARE @Qty							DECIMAL(18,6)

	DECLARE	@MainUOMConversion				DECIMAL(18,6)			DECLARE	@MainUOMQty						DECIMAL(18,6)
	DECLARE	@MainUOMID						INT						DECLARE	@MainUOMAmount					DECIMAL(18,6)
	
	DECLARE @SiteID							INT						DECLARE @StoreID						INT
	DECLARE @LocationID						INT						DECLARE @RackID							INT
	DECLARE @ShelfID						INT						DECLARE @BinID							INT

	DECLARE @LedgerAccountID				INT						DECLARE @InvPostingProfileID			VARCHAR(50)

	DECLARE @Factor							DECIMAL(18,6)
	DECLARE	@AvailableQty					DECIMAL(18,6)			DECLARE	@MainUOMAvailableQty			DECIMAL(18,6)
	
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18 , 6)

	DECLARE	@MainCurrencyCostPerUnit		DECIMAL(18,6)			DECLARE	@MainCurrencyCostTotal			DECIMAL(18,6)

	DECLARE	@DimensionID					INT						DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@ScheduleAttendanceID		= ScheduleAttendanceID	, @ProductID				= ProductID	, 
			@Qty						= Qty					, @UOMID					= UOMID		,
			@SiteID						= SiteID				, @StoreID					= StoreID	,
			@LocationID					= LocationID			, @RackID					= RackID	,
			@ShelfID					= ShelfID				, @BinID					= BinID
		FROM GymBookingScheduleAttendanceTrans
	WHERE ID = @ID

	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT @VoucherDate = SessionDate
		FROM GymBookingScheduleAttendance
	WHERE ID = @ScheduleAttendanceID

	-- (VALIDATION 2) : Check If The User Enter Qty greater Than The Remaining 
	SELECT @MainUOMID = UOMID
		FROM InvProducts
	WHERE ID = @ProductID

	SET @ErrorMessage = DBO.Inv_CheckStoreDimensions(@SiteID , @StoreID ,@LocationID ,@RackID ,@ShelfID ,@BinID )

	IF @ErrorMessage <> 'OK'
	BEGIN

		SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(30) , @ProductID ) + ' - Line '
														+ CONVERT(VARCHAR(30) , @ID )
		IF @LanguageID = 2
			SET @ErrorMessage = @ErrorMessage + ' للمنتج :  '	+ CONVERT(VARCHAR(30) , @ProductID ) + ' - الصف : '
																+ CONVERT(VARCHAR(30) , @ID )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	----- (VALIDATION 3) : Check The Product Posting Profile 
	SET @InvPostingProfileID = 'SO-INV'

	SET @LedgerAccountID = DBO.InvProduct_GetLedgerAccountID(@ProductID , @InvPostingProfileID)

	IF @LedgerAccountID IS NULL
	BEGIN

		SET @ErrorMessage = 'Not Related Ledger Account ID With'	+ CONVERT(VARCHAR(30) , @ProductID	) + ' - Line ' + CONVERT(VARCHAR(30) , @ID)

		IF @LanguageID = 2
			SET @ErrorMessage = 'غير مرتبط بحساب قيد للمنتج : '	+ CONVERT(VARCHAR(30) , @ProductID	) + ' - الصف :  ' + CONVERT(VARCHAR(30) , @ID )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	----- (STEP 2 ) : Calculate Product Amount ,(Get The Average Cost For The Product) :   	
	EXECUTE InvProducts_GetCosting_NEW	@ProductID							, @Qty			, @SiteID			,
										@StoreID							, 0				, @VoucherDate		,
										@CompanyID							, @UserID		, @LanguageID		,
										@MainCurrencyCostPerUnit	OUTPUT	,
										@MainCurrencyCostTotal		OUTPUT	, @ErrorMessage OUTPUT
	
	IF @MainCurrencyCostTotal IS NULL OR @MainCurrencyCostTotal < 0
	BEGIN

		SET @ErrorMessage = 'The Cost Equal Zero Or Not Found For ' + CONVERT(VARCHAR(30) , @ProductID)
									+ ' - Line ' + CONVERT(VARCHAR(30) , @ID )

		IF @LanguageID = 2
			SET @ErrorMessage = 'التكلفة غير موجودة أو تساوى صفر للمنتج : ' + CONVERT(VARCHAR(30) , @ProductID)
									+ ' - الصف : ' + CONVERT(VARCHAR(30) , @ID )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	----- (STEP 3 ) : Convert to UOM of the Product the Recalculate the Total Amount :   	
	IF @MainUOMID <> @UOMID
	BEGIN

		SELECT @Factor = Factor
			FROM InvUOMConversion
		WHERE UOMIDFrom = @UOMID AND UOMIDTO = @MainUOMID

		IF(@Factor IS NULL OR @Factor = 0 )
		BEGIN

			SET @ErrorMessage = 'The Factor IS NULL Or Zero For ' + CONVERT(VARCHAR(30) , @ProductID)
										+ ' - Line ' + CONVERT(VARCHAR(30) , @ID )
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة المعامل غير موجودة أو تساوى صفر للمنتج : '	+ CONVERT(VARCHAR(30) , @ProductID)
										+ ' - الصف : ' + CONVERT(VARCHAR(30) , @ID )

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @MainUOMConversion	= @Factor
		
		SET @MainUOMQty			= @Qty * @MainUOMConversion
		
	END
	ELSE IF @MainUOMID = @UOMID
	BEGIN

		SET @MainUOMConversion	= 1
		SET @MainUOMQty			= @Qty

	END
	
	----- (STEP 4 ) : UPDATE AMOUNT
	SET @MainUOMConversion			= DBO.Currency_GetRoundedValue(@MainUOMConversion	, @MainCurrencyID, -1)

	SET @MainUOMQty					= DBO.Currency_GetRoundedValue(@MainUOMQty			, @MainCurrencyID, -1)

	SET @AvailableQty				= ISNULL(DBO.InvProduct_GetAvailableQtyByUOM(	@ProductID	, @SiteID	, @StoreID	, @LocationID	, 
																					@RackID		, @ShelfID	, @BinID	, @UOMID		,
																					@VoucherDate, @CompanyID ) , 0 )

	IF ABS(@AvailableQty)	< 0.00001 SET @AvailableQty = 0
	SET	@AvailableQty	= CAST (@AvailableQty AS NUMERIC(18,4))

	UPDATE GymBookingScheduleAttendanceTrans
		SET	MainCurrencyID					= @MainCurrencyID			,
			AvailableQty					= @AvailableQty				,
			MainCurrencyCostPerUnit			= @MainCurrencyCostPerUnit	,
			MainCurrencyCostTotal			= @MainCurrencyCostTotal	,
			MainCurrencyCostPerUnit_Temp	= @MainCurrencyCostPerUnit	,
			MainCurrencyCostTotal_Temp		= @MainCurrencyCostTotal	,
			MainUOMConversion				= @MainUOMConversion		,
			MainUOMID						= @MainUOMID				,
			MainUOMQty						= @MainUOMQty
	WHERE ID = @ID
	
	-- ## ## ##	## ## ## --

END


-- SQL_STORED_PROCEDURE GymBookingServiceDetails_Create
CREATE PROCEDURE [dbo].[GymBookingServiceDetails_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS 
BEGIN

	DECLARE @ProductID				INT					
	DECLARE @Qty					INT
	DECLARE @UnitPrice				DECIMAL(18,6)
	DECLARE @TotalPrice				DECIMAL(18,6)
	DECLARE @BookingServiceID		INT

	DECLARE @FromQty				INT
	DECLARE @ToQty					INT
	DECLARE @UnitPrice_SDP			DECIMAL(18,6)
	DECLARE @Qty_SD					INT

	DECLARE @ProductID_S			INT
	DECLARE @Qty_S					INT
	DECLARE @UnitPrice_S			DECIMAL(18,6)
	DECLARE @TotalPrice_S			DECIMAL(18,6)
	DECLARE @BookingID_S			INT

	DECLARE @PackageID				INT
	DECLARE @PackageServiceID		INT
	DECLARE @PackageServicePriceID	INT

	DECLARE @SubProductID			INT

	SELECT @ProductID			= ProductID			, 
		   @Qty					= Qty				, 
		   @UnitPrice			= UnitPrice			, 
		   @TotalPrice			= TotalPrice		,
		   @BookingServiceID	= BookingServiceID	
		FROM GymBookingServiceDetails
	WHERE ID = @ID

	SELECT @ProductID_S		= ProductID		, 
		   @Qty_S			= Qty			, 
		   @UnitPrice_S		= UnitPrice		, 
		   @TotalPrice_S	= TotalPrice	, 
		   @BookingID_S		= BookingID
		FROM GymBookingServices
	WHERE ID = @BookingServiceID

	DECLARE PackageServices CURSOR FOR
		SELECT ID 
			FROM GymPackageServices
				WHERE PackageID = ( SELECT PackageID
										FROM GymBooking
									WHERE ID = @BookingID_S ) 

	OPEN PackageServices

	FETCH NEXT FROM PackageServices INTO @PackageServiceID

	WHILE (@@FETCH_STATUS = 0 )
	BEGIN

		DECLARE PackageServicePrices CURSOR FOR
			SELECT ID , FromQty , ToQty , UnitPrice , SubProductID
				FROM GymPackageServicePrices
					WHERE PackageServiceID = @PackageServiceID

		OPEN PackageServicePrices

		FETCH NEXT FROM PackageServicePrices INTO @PackageServicePriceID , @FromQty , @ToQty , @UnitPrice_SDP , @SubProductID

		WHILE (@@FETCH_STATUS = 0 )
		BEGIN

			IF	ISNULL(@SubProductID , 0 ) <> 0
			AND @Qty BETWEEN @FromQty AND @ToQty 
			BEGIN

				UPDATE GymBookingServiceDetails
					SET UnitPrice	= @UnitPrice_SDP		,
						TotalPrice	= @UnitPrice_SDP * @Qty	
				WHERE ID		= @ID
				  AND ProductID = @SubProductID	

			END

			FETCH NEXT FROM PackageServicePrices INTO @PackageServicePriceID , @FromQty , @ToQty , @UnitPrice_SDP , @SubProductID

		END

		CLOSE PackageServicePrices
		DEALLOCATE PackageServicePrices

		FETCH NEXT FROM PackageServices INTO @PackageServiceID

	END

	CLOSE PackageServices
	DEALLOCATE PackageServices

END
	--DECLARE BookingServiceDetails CURSOR FOR
	--	SELECT Qty
	--		FROM GymBookingServiceDetails
	--			WHERE ID = @ID

	--OPEN BookingServiceDetails

	--FETCH NEXT FROM BookingServiceDetails INTO @Qty_SD

	--WHILE (@@FETCH_STATUS = 0 )
	--BEGIN
		
	--	DECLARE PackageServicePrices CURSOR FOR
	--	SELECT FromQty , ToQty , UnitPrice
	--		FROM GymPackageServicePrices
	--	WHERE PackageServiceID	= ( SELECT TOP 1 ID
	--									FROM GymPackageServices
	--								WHERE PackageID = ( SELECT PackageID
	--														FROM GymBooking
	--													WHERE ID = @BookingID_S ) )
	--	AND ProductID			= @ProductID

	--	OPEN PackageServicePrices

	--	FETCH NEXT FROM PackageServicePrices INTO @FromQty , @ToQty , @UnitPrice_SDP

	--	WHILE (@@FETCH_STATUS = 0 )
	--	BEGIN

	--		IF @Qty_SD BETWEEN @FromQty AND @ToQty
	--		BEGIN

	--			UPDATE GymBookingServiceDetails
	--				SET UnitPrice	= @UnitPrice_SDP			,
	--					TotalPrice	= @UnitPrice_SDP * @Qty
	--			WHERE ID = @ID

	--		END

	--		FETCH NEXT FROM PackageServicePrices INTO @FromQty , @ToQty , @UnitPrice_SDP

	--	END

	--	CLOSE PackageServicePrices
	--	DEALLOCATE PackageServicePrices

	--	FETCH NEXT FROM BookingServiceDetails INTO @Qty_SD

	--END

	--CLOSE BookingServiceDetails
	--DEALLOCATE BookingServiceDetails

	--UPDATE GymBookingServiceDetails
	--	SET TotalPrice = Qty * UnitPrice
	--WHERE ID = @ID


	--DECLARE BookingServiceDetailsPrice CURSOR FOR
	--	SELECT FromQty		, ToQty		, UnitPrice	
	--		FROM GymBookingServiceDetailsPrice
	--			WHERE BookingServiceDetailsID = @ID

	--OPEN BookingServiceDetailsPrice

	--FETCH NEXT FROM BookingServiceDetailsPrice INTO @FromQty	, @ToQty	, @UnitPrice_SDP

	--WHILE (@@FETCH_STATUS = 0)
	--BEGIN

	--	IF @Qty BETWEEN @FromQty AND @ToQty
	--	BEGIN

	--		UPDATE GymBookingServiceDetails
	--			SET UnitPrice	= @UnitPrice_SDP			,
	--				TotalPrice	= @UnitPrice_SDP * @Qty		
	--		WHERE ID = @ID

	--	END

	--	FETCH NEXT FROM BookingServiceDetailsPrice INTO @FromQty	, @ToQty	, @UnitPrice_SDP

	--END

	--CLOSE BookingServiceDetailsPrice
	--DEALLOCATE BookingServiceDetailsPrice

													


-- SQL_STORED_PROCEDURE GymBookingServices_Create

-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymBookingServices_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @BookingID					INT						DECLARE @PackageID					INT

	DECLARE @ProductID					INT						DECLARE @NumberOfSessions			INT

	DECLARE @Amount						DECIMAL(18,6)

	DECLARE @DiscountPercentage			DECIMAL(18,6)
	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @CommissionPercentage			DECIMAL(18,6)

	DECLARE @MainCurrencyID				VARCHAR(4)				DECLARE @ExchangeRate					DECIMAL(18,6)
	DECLARE @MainCurrencyAmount			DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount		DECIMAL(18,6)			DECLARE @TotalDiscount					DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount		DECIMAL(18,6)			DECLARE @MCNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @MCNetTotalBeforeDiscount	DECIMAL(18,6)

	DECLARE @RevenueAmountPerSession	DECIMAL(18,6)			DECLARE @MCRevenueAmountPerSession		DECIMAL(18,6)
	DECLARE @RemmainingAmount			DECIMAL(18,6)			DECLARE @MCRemmainingAmount				DECIMAL(18,6)

	DECLARE @CommissionAmountPerSession	DECIMAL(18,6)			DECLARE @MCCommissionAmountPerSession	DECIMAL(18,6)

	DECLARE @BookingStatusID			VARCHAR(50)				DECLARE @TransDate						DATETIME
	DECLARE @TaxGroupID					INT

	DECLARE @ErrorMessage				NVARCHAR(250)

	SELECT	@BookingID				= GBS.BookingID						, @PackageID				= GB.PackageID							,
			@ProductID				= GBS.ProductID						, @Amount					= GBS.Amount							,
			@NumberOfSessions		= ISNULL(GBS.NumberOfSessions, 0)	, @DiscountPercentage		= ISNULL(GBS.DiscountPercentage, 0)		,
			@CurrencyID				= GBS.CurrencyID					, @MainCurrencyID			= GBS.MainCurrencyID					,
			@ExchangeRate			= ISNULL(GBS.ExchangeRate, 0)		, @CommissionPercentage		= ISNULL(GBS.CommissionPercentage, 0)	
		FROM GymBookingServices GBS
				INNER JOIN GymBooking GB ON GB.ID = GBS.BookingID
	WHERE GBS.ID = @ID

	SELECT @Amount = ISNULL(UnitPrice , 0)
		FROM GymBookingPackageServices
	WHERE BookingPackageID	= @PackageID
	  AND ProductID			= @ProductID

	SET @Amount = ISNULL(@Amount , 0)

	IF @Amount <= 0
	BEGIN

		SET @Amount				= 0
		SET @TotalDiscount		= 0
		SET	@DiscountPercentage	= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount * @NumberOfSessions

	SET @NetTotalBeforeDiscount	= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

	SET @TotalDiscount = 0

	IF @NetTotalBeforeDiscount > 0 
	BEGIN

		IF ISNULL (@DiscountPercentage , 0 ) >= 0 
		BEGIN

			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
			BEGIN

				SET @DiscountPercentage = 0
				SET @TotalDiscount		= 0

			END

			SET @TotalDiscount = @NetTotalBeforeDiscount * ISNULL (@DiscountPercentage , 0 ) / 100

		END

		IF @TotalDiscount > 0
		BEGIN

			IF @TotalDiscount > @NetTotalBeforeDiscount OR @TotalDiscount < 0
				SET @TotalDiscount = 0

			SET @DiscountPercentage = @TotalDiscount * 100	/ @NetTotalBeforeDiscount

		END

	END

	SET @MainCurrencyAmount		= @Amount * @ExchangeRate
	SET @MainCurrencyAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyAmount	, @MainCurrencyID, -1)

	SET @TotalDiscount			= DBO.Currency_GetRoundedValue(@TotalDiscount	, @CurrencyID, -1)

	SET @NetTotalAfterDiscount	= @NetTotalBeforeDiscount - @TotalDiscount
	SET @NetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

	SET @MCNetTotalBeforeDiscount	= @NetTotalBeforeDiscount * @ExchangeRate
	SET @MCNetTotalBeforeDiscount	= DBO.Currency_GetRoundedValue(@MCNetTotalBeforeDiscount	, @MainCurrencyID	, -1)

	SET @MCNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
	SET @MCNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MCNetTotalAfterDiscount	, @MainCurrencyID	, -1)
	
	SET @RevenueAmountPerSession	= @NetTotalAfterDiscount * ( 100 - @CommissionPercentage) / 100 / @NumberOfSessions
	SET @RevenueAmountPerSession	= DBO.Currency_GetRoundedValue(@RevenueAmountPerSession	, @CurrencyID	, -1)

	SET @MCRevenueAmountPerSession	= @RevenueAmountPerSession * @ExchangeRate
	SET @MCRevenueAmountPerSession	= DBO.Currency_GetRoundedValue(@MCRevenueAmountPerSession , @MainCurrencyID	, -1)

	SET @CommissionAmountPerSession	= @NetTotalAfterDiscount * @CommissionPercentage / 100 / @NumberOfSessions
	SET @CommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@CommissionAmountPerSession	, @CurrencyID, -1)

	SET @MCCommissionAmountPerSession	= @CommissionAmountPerSession * @ExchangeRate
	SET @MCCommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@MCCommissionAmountPerSession	, @MainCurrencyID, -1)

	SET @RemmainingAmount	= @NetTotalAfterDiscount - ( @CommissionAmountPerSession * @NumberOfSessions ) - ( @RevenueAmountPerSession * @NumberOfSessions )

	SET @MCRemmainingAmount	= @MCNetTotalAfterDiscount - ( @MCCommissionAmountPerSession * @NumberOfSessions ) - ( @MCRevenueAmountPerSession * @NumberOfSessions )

	SET @RevenueAmountPerSession	= @RevenueAmountPerSession + @RemmainingAmount
	SET @RevenueAmountPerSession	= DBO.Currency_GetRoundedValue(@RevenueAmountPerSession	, @CurrencyID	, -1)

	SET @MCRevenueAmountPerSession	= @MCRevenueAmountPerSession + @MCRemmainingAmount
	SET @MCRevenueAmountPerSession	= DBO.Currency_GetRoundedValue(@MCRevenueAmountPerSession , @MainCurrencyID	, -1)

	UPDATE GymBookingServices
		SET Amount									= @Amount						,
			NumberOfSessions						= @NumberOfSessions				,
			MainCurrencyAmount						= @MainCurrencyAmount			,
			MainCurrencyNetTotalBeforeDiscount		= @MCNetTotalBeforeDiscount		,
			DiscountPercentage						= @DiscountPercentage			,
			TotalDiscount							= @TotalDiscount				,
			NetTotalAfterDiscount					= @NetTotalAfterDiscount		,
			TaxAmount								= 0								,
			NetTotalAfterTax						= @NetTotalAfterDiscount		,
			MainCurrencyNetTotalAfterDiscount		= @MCNetTotalAfterDiscount		,
			MainCurrencyTaxAmount					= 0								,
			MainCurrencyNetTotalAfterTax			= @MCNetTotalAfterDiscount		,
			CommissionPercentage					= @CommissionPercentage			,
			RevenueAmountPerSession					= @RevenueAmountPerSession		,
			CommissionAmountPerSession				= @CommissionAmountPerSession	,
			MainCurrencyCommissionAmountPerSession	= @MCCommissionAmountPerSession	,
			MainCurrencyRevenueAmountPerSession		= @MCRevenueAmountPerSession
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE GymEvents_Create

-- =============================================
-- Author:		<M,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymEvents_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@BookingCode								VARCHAR(50)			DECLARE @BookingSeqID						INT	
	DECLARE	@BookingStatusID							VARCHAR(50)			DECLARE @GymPackageID						INT	
	DECLARE @BookingDate								DATE
	DECLARE @FromTime									DATE				DECLARE @ToTime								DATE
	DECLARE @DurationInMinutes							INT					DECLARE @DurationInHours					INT

	DECLARE @CustID										INT					DECLARE @WaitingList						BIT
	DECLARE @TaxCodeID									INT
	
	DECLARE @CalculatedPrice							DECIMAL(18,6)		DECLARE @TotalTax							DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount						DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)				
	DECLARE @DiscountTotal								DECIMAL(18,6)		DECLARE @DiscountTypeID						INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)
	
	DECLARE @TaxAmount									DECIMAL(18,6)
	
	DECLARE	@ReceiptMethodID							INT					DECLARE @ReceiptMethodTypeID				VARCHAR(50)
	DECLARE @ReceiptAccountTypeID						VARCHAR(50)			DECLARE @ReceiptAccountID					INT
	DECLARE	@ReceiptAccountCode							VARCHAR(50)
	DECLARE @ReceiptAmount								DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	DECLARE @ReceiptAmount_Validation					DECIMAL(18 , 6)

	DECLARE	@TransID									INT					DECLARE @TransCount							INT
	DECLARE	@TranNetTotalAfterTax						DECIMAL(18,4)		DECLARE	@TransReceiptAmount					DECIMAL(18,4)

	DECLARE	@CurrencyID									VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID								VARCHAR(4)

	DECLARE @CountID									INT					DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT	@BookingCode			= BookingCode					, @BookingDate			= BookingDate			,
			@BookingStatusID		= BookingStatusID				, @CustID				= CustID				, 
			@GymPackageID			= GymPackageID					,	
			@ReceiptMethodID		= ReceiptMethodID				, @ReceiptMethodTypeID	= ReceiptMethodTypeID	,
			@ReceiptAccountTypeID	= ReceiptAccountTypeID			, @ReceiptAccountID		= ReceiptAccountID		,
			@ReceiptAccountCode		= ReceiptAccountCode			, 
			@ReceiptAmount			= ISNULL(ReceiptAmount , 0)		, 				 
			@FromTime				= FromTime						, @ToTime				= ToTime				, 
			@DurationInMinutes		= DurationInMinutes				, @DurationInHours		= DurationInHours		, 
			@WaitingList			= WaitingList					, @CalculatedPrice		= CalculatedPrice		, 
            @DiscountPercentage		= DiscountPercentage			, @DiscountTotal		= DiscountTotal			,
			@TaxCodeID				= TaxCodeID						, @TotalTax				= TotalTax				,
			@CurrencyID				= CurrencyID					, @ExchangeRate			= ExchangeRate			,
			@MainCurrencyID			= MainCurrencyID
		FROM GymBooking
	WHERE ID = @ID 

	SET @CalculatedPrice = 0

	SELECT @CalculatedPrice = UnitPrice
		FROM GymPackagePrices
	WHERE GymPackageID = @GymPackageID
	  AND ((@DurationInMinutes	BETWEEN FromPeriod AND ToPeriod AND PeriodTypeID = 'Minute')
			OR @DurationInHours BETWEEN FromPeriod AND ToPeriod AND PeriodTypeID = 'Hourly')
	   
	IF @BookingStatusID =  'Created'
	BEGIN
		
		IF @BookingCode = '****'
		BEGIN
					
			SELECT @BookingSeqID = BookingSeqID 
				FROM GymParameter
			WHERE ID = 1
			
			IF 	@BookingSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fleet Booking Sequence Is Not Defined In Fleet Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم الحجوزات غير معرف فى متغيرات النقل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@BookingSeqID		,
													@CompanyID				, @BookingDate			, 
													@BookingCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			-- Update SalesContract
			UPDATE GymBooking
				SET BookingCode = @BookingCode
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @BookingDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GymBooking
				SET CurrencyID		= @CurrencyID		,
					MainCurrencyID	= @MainCurrencyID	,
					ExchangeRate	= @ExchangeRate	
			WHERE ID = @ID

		END

		--### ### ### ### ### Currency ### ### ### ### ###

		-- ### ### ### Account Type ### ### ### START

		IF @CustID IS NULL
		BEGIN
					
			IF @LanguageID = 1
				SET @ErrorMessage = 'Customer ID is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'رقم العميل غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### Account Type ### ### ### END

		IF @CalculatedPrice <= 0
		BEGIN	

			SET @CalculatedPrice	= 0
			SET @DiscountTotal		= 0
			SET	@DiscountPercentage	= 0
		END

		SET @NetTotalBeforeDiscount	= @CalculatedPrice 
		SET @DiscountTotal			= 0

		IF @CalculatedPrice > 0 
		BEGIN

			IF @DiscountPercentage > 0
			BEGIN
				IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
					SET @DiscountPercentage = 0

				SET @DiscountTotal		= @NetTotalBeforeDiscount					* @DiscountPercentage / 100
			END

			ELSE IF @DiscountTotal > 0
			BEGIN
				IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
					SET @DiscountTotal = 0

				SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
			
			END

		END

		-- ### #### ##### Receipts ### #### ##### START
		BEGIN
			
			SET @TransCount	= 0

			SELECT @TransCount	= COUNT(ID)
				FROM GymBookingReceipts
			WHERE GymBookingID = @ID

			IF ISNULL(@TransCount , 0) = 0 
			BEGIN
				
				SET @MainCurrencyReceiptAmount	= @ReceiptAmount * @ExchangeRate
		
			END
			ELSE IF @TransCount > 0
			BEGIN
			
				SET @ReceiptAmount				= 0
				SET @MainCurrencyReceiptAmount	= 0
				
				UPDATE GymBookingReceipts
					SET CurrencyID					= @CurrencyID					,
						MainCurrencyID				= @MainCurrencyID				,
						ExchangeRate				= @ExchangeRate					,
						MainCurrencyReceiptAmount	= ReceiptAmount * @ExchangeRate
				WHERE GymBookingID = @ID
			
				UPDATE GymBookingReceipts
					SET	MainCurrencyReceiptAmount	= DBO.Currency_GetRoundedValue(MainCurrencyReceiptAmount, @MainCurrencyID, -1)
				WHERE GymBookingID = @ID

				DECLARE GymBookingReceipts CURSOR FOR  
					SELECT ID
						FROM GymBookingReceipts
							WHERE GymBookingID = @ID

				OPEN GymBookingReceipts

				FETCH NEXT FROM GymBookingReceipts INTO @TransID
			
				WHILE @@FETCH_STATUS = 0   
				BEGIN
			
					EXECUTE GymBookingReceipts_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
					FETCH NEXT FROM GymBookingReceipts INTO @TransID
			
				END

				CLOSE GymBookingReceipts   
				DEALLOCATE GymBookingReceipts
				
				SELECT	@ReceiptAmount				= SUM(ReceiptAmount)	,
						@MainCurrencyReceiptAmount	= SUM(MainCurrencyReceiptAmount)
					FROM GymBookingReceipts
				WHERE GymBookingID = @ID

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

		SET @MainCurrencyAmount					= @CalculatedPrice * @ExchangeRate
		SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

		SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal			, @CurrencyID, -1)
		SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

		SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
		SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

		SET @ReceiptAmount						= DBO.Currency_GetRoundedValue(@ReceiptAmount, @CurrencyID, -1)

		SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
		SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

		SET @MainCurrencyReceiptAmount			= @ReceiptAmount * @ExchangeRate

		SET @MainCurrencyReceiptAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount, @MainCurrencyID, -1)

		IF @DiscountTotal > @CalculatedPrice
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END

		UPDATE GymBooking
			SET CalculatedPrice						= @CalculatedPrice						,
				DiscountTotal						= @DiscountTotal						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
				NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				NetTotalAfterTax					= @NetTotalAfterDiscount				,
				ReceiptMethodID						= @ReceiptMethodID						, 
				ReceiptMethodTypeID					= @ReceiptMethodTypeID					,
				ReceiptAccountTypeID				= @ReceiptAccountTypeID					, 
				ReceiptAccountID					= @ReceiptAccountID						,
				ReceiptAccountCode					= @ReceiptAccountCode					,
				ReceiptAmount						= @ReceiptAmount						,
				MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
				MainCurrencyReceiptAmount			= @MainCurrencyReceiptAmount			,
				DiscountPercentage					= @DiscountPercentage					,
				TotalTax							= 0
		WHERE ID = @ID

	END
	
END


-- SQL_STORED_PROCEDURE GymInternalNoteRpt_Create

CREATE PROCEDURE[dbo].[GymInternalNoteRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FromDate							DATETIME		DECLARE @ToDate							DATETIME

	DECLARE @NumberOfInvoices					INT				DECLARE @SalesAmount					INT	

	DECLARE	@Packages							VARCHAR(MAX)
	DECLARE @PackagesDescriptionEn				VARCHAR(MAX)	DECLARE @PackagesDescriptionAr			VARCHAR(MAX)

	DECLARE	@PackageTypes						VARCHAR(250)
	DECLARE @PackageTypesDescriptionEn			VARCHAR(250)	DECLARE @PackageTypesDescriptionAr		VARCHAR(250)

	DECLARE	@SalesMens							VARCHAR(250)
	DECLARE @SalesMensDescriptionEn				VARCHAR(250)	DECLARE @SalesMensDescriptionAr			VARCHAR(250)

	DECLARE	@CustGroups							VARCHAR(250)
	DECLARE @CustGroupsDescriptionEn			VARCHAR(250)	DECLARE @CustGroupsDescriptionAr		VARCHAR(250)

	DECLARE	@JournalTypes						VARCHAR(250)
	DECLARE @JournalTypesDescriptionEn			VARCHAR(250)	DECLARE @JournalTypesDescriptionAr		VARCHAR(250)

	SELECT	@ToDate							= ToDate						, @FromDate						= FromDate						,
			@Packages						= Packages						, @PackageTypes					= PackageTypes					,
			@SalesMens						= SalesMens						, @CustGroups					= CustGroups					,
			@JournalTypes					= JournalTypes																					, 
			@PackagesDescriptionEn			= PackagesDescriptionEn			, @PackagesDescriptionAr		= PackagesDescriptionAr			,
			@PackageTypesDescriptionEn		= PackageTypesDescriptionEn		, @PackageTypesDescriptionAr	= PackageTypesDescriptionAr		,
			@SalesMensDescriptionEn			= SalesMensDescriptionEn		, @SalesMensDescriptionAr		= SalesMensDescriptionAr		,
			@CustGroupsDescriptionEn		= CustGroupsDescriptionEn		, @CustGroupsDescriptionAr		= CustGroupsDescriptionAr		,
			@JournalTypesDescriptionEn		= JournalTypesDescriptionEn		, @JournalTypesDescriptionAr	= JournalTypesDescriptionAr
		FROM GymSummaryRpt
	WHERE ID = @ID

	--####### Packages ########----------------------
	SELECT @ID AS RptID , ID AS PackagesID , DescriptionEn , DescriptionAr INTO #Packages
		FROM GymInvoiceTransTypes
	WHERE ISNULL(@Packages , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Packages , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Packages , '') = ''
	BEGIN
		SET @Packages				= NULL
		SET @PackagesDescriptionEn	= 'All'
		SET @PackagesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		SET @PackagesDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #Packages
												ORDER BY DescriptionEn
													FOR XML PATH(''))
		IF @LanguageID = 2
			SET @PackagesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Packages
													ORDER BY DescriptionEn
														FOR XML PATH(''))
	END

	--####### PackageTypes ########----------------------
	SELECT @ID AS RptID , ID AS PackageTypesID , DescriptionEn , DescriptionAr INTO #PackageTypes
		FROM GymInvoiceTransTypes
	WHERE ISNULL(@PackageTypes , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@PackageTypes , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@PackageTypes , '') = ''
	BEGIN
		SET @PackageTypes				= NULL
		SET @PackageTypesDescriptionEn	= 'All'
		SET @PackageTypesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		SET @PackageTypesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #PackageTypes
													ORDER BY DescriptionEn
														FOR XML PATH(''))

		IF @LanguageID = 2
			SET @PackageTypesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #PackageTypes
														ORDER BY DescriptionEn
															FOR XML PATH(''))
	END

	--####### SalesMens ########----------------------
	SELECT @ID AS RptID , ID AS SalesMensID ,  FullNameEn ,  FullNameAr INTO #SalesMens
		FROM HrEmpTable
	WHERE ISNULL(@SalesMens , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SalesMens , CONVERT(VARCHAR(10) , ID)) = 1

	IF ISNULL(@SalesMens , '') = ''
	BEGIN
		SET @SalesMens				= NULL
		SET @SalesMensDescriptionEn	= 'All'
		SET @SalesMensDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		SET @SalesMensDescriptionEn = (SELECT FullNameEn + ' , '
												FROM #SalesMens
													ORDER BY  FullNameEn
														FOR XML PATH(''))

		IF @LanguageID = 2
			SET @SalesMensDescriptionAr = (SELECT FullNameAr + ' , ' 
													FROM #SalesMens
														ORDER BY  FullNameEn
															FOR XML PATH(''))
	END

	--####### CustGroups ########----------------------
	SELECT @ID AS RptID , ID AS CustGroupsID , DescriptionEn , DescriptionAr INTO #CustGroups
		FROM CustGroups
	WHERE ISNULL(@CustGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@CustGroups , CONVERT(VARCHAR(10) , ID)) = 1

	IF ISNULL(@CustGroups , '') = ''
	BEGIN
		SET @CustGroups				 = NULL
		SET @CustGroupsDescriptionEn = 'All'
		SET @CustGroupsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		SET @CustGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #CustGroups
													ORDER BY DescriptionEn
														FOR XML PATH(''))

		IF @LanguageID = 2
		SET @CustGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #CustGroups
													ORDER BY DescriptionEn
														FOR XML PATH(''))
	END

	--####### JournalTypes ########----------------------
	SELECT @ID AS RptID , ID AS JournalTypesID , DescriptionEn , DescriptionAr INTO #JournalTypes
		FROM GymSubscriptionJournalTypes
	WHERE ISNULL(@JournalTypes , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@JournalTypes , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@JournalTypes , '') = ''
	BEGIN
		SET @JournalTypes				= NULL
		SET @JournalTypesDescriptionEn	= 'All'
		SET @JournalTypesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		SET @JournalTypesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #JournalTypes
													ORDER BY DescriptionEn
														FOR XML PATH(''))

		IF @LanguageID = 2
		SET @JournalTypesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #JournalTypes
													ORDER BY DescriptionEn
														FOR XML PATH(''))
	END

	UPDATE GymSummaryRpt
		SET Packages					= @Packages							,
			PackagesDescriptionEn		= @PackagesDescriptionEn			,
			PackagesDescriptionAr		= @PackagesDescriptionAr			,
			PackageTypes				= @PackageTypes						,
			PackageTypesDescriptionEn	= @PackageTypesDescriptionEn		,
			PackageTypesDescriptionAr	= @PackageTypesDescriptionAr		,
			SalesMens					= @SalesMens						,
			SalesMensDescriptionEn		= @SalesMensDescriptionEn			,
			SalesMensDescriptionAr		= @SalesMensDescriptionAr			,
			CustGroups					= @CustGroups						,
			CustGroupsDescriptionEn		= @CustGroupsDescriptionEn			,
			CustGroupsDescriptionAr		= @CustGroupsDescriptionAr			,
			JournalTypes				= @JournalTypes						,
			JournalTypesDescriptionEn	= @JournalTypesDescriptionEn		,
			JournalTypesDescriptionAr	= @JournalTypesDescriptionAr

	WHERE ID = @ID

	DELETE FROM GymSummaryTemp
		WHERE RptID = @ID


	SELECT @NumberOfInvoices = COUNT(ID) 
		FROM GymInvoices
	WHERE TransStatusID = 'Posted'

	SELECT @SalesAmount = SUM(NetTotalAfterTax)
		FROM GymSubscription
	WHERE SubscriptionStatusID			NOT IN( 'Created' , 'Fetched' , 'Approved' , 'Rejected' )

	SELECT @SalesAmount = SUM(NetTotalAfterTax)
		FROM GymTrainingRegistrations
	WHERE TrainingRegistrationStatusID	NOT IN( 'Created' , 'Fetched' , 'Approved' , 'Rejected' )

	SELECT @SalesAmount = SUM(NetTotalAfterTax)
		FROM GymBooking
	WHERE BookingStatusID				NOT IN( 'Created' , 'Fetched' , 'Approved' , 'Rejected' )

	--INSERT INTO GymSummaryTemp
	--	(	

	--		RptID							,
	--		FromDate						, ToDate						,
	--		NumberOfInvoices				, SalesAmount					,
	--		PackageID						, PackagesDescriptionEn			,
	--		PackagesDescriptionAr			, SalesAmountPerPackage			,
	--		PackageTypeID					, PackageTypesDescriptionEn		,
	--		PackageTypesDescriptionAr		, SalesAmountPerPackageType		,
	--		SalesManID						, SalesMensDescriptionEn		,
	--		SalesMensDescriptionAr			, SalesAmountPerSalesMan		,
	--		CustGroupID						, CustGroupsDescriptionEn		,
	--		CustGroupsDescriptionAr			, SalesAmountPerCustGroup		,
	--		JournalTypeID					, JournalTypesDescriptionEn		,
	--		JournalTypesDescriptionAr		, SalesAmountPerJournalType		

	--	)

	--SELECT	@ID								,
	--		 @FromDate						, @ToDate						,
	--		 Count(GI.ID)					, sum(GI.NetTotalAfterTax)		,
	--		 GT.ID							, GT.DescriptionEn				,
	--		 GT.DescriptionAr				, --@SalesAmountPerPackage		,
	--		--PackageTypeID					, --PackageTypesDescriptionEn	,
	--		--PackageTypesDescriptionAr		, SalesAmountPerPackageType		,

	--	FROM GymInvoices GI
	--	left join GymInvoiceTransTypes GT on GI.GymTransactionsTypeID = GT.ID 
	--where Gi.TransStatusID = 'Posted'


END


-- SQL_STORED_PROCEDURE GymInvoiceReceipts_Validate



CREATE PROCEDURE [dbo].[GymInvoiceReceipts_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @InvoiceID					INT

	DECLARE @ReceiptAmount				DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount		DECIMAL(18,6)

	DECLARE	@ReceiptMethodID			INT					DECLARE @ReceiptMethodTypeID			VARCHAR(50)
	DECLARE @ReceiptAccountTypeID		VARCHAR(50)			DECLARE	@ReceiptAccountCode				VARCHAR(50)
	DECLARE @ReceiptAccountID			INT					DECLARE @CouponID						INT

	DECLARE @CouponStatusID				VARCHAR(50)			DECLARE	@RemainingAmount				DECIMAL(18,6)
	DECLARE @ExpiryDate					DATE				DECLARE @ExpireDateCheck				DATE	

	DECLARE	@ReceiptBankNameID			INT					DECLARE	@ReceiptChequeNumber			INT
	DECLARE	@ReceiptChequeDate			DATE

	DECLARE @CashierID					INT					DECLARE @CashierStatusID				VARCHAR(50)
	DECLARE @CashierMangaedByUser		INT					DECLARE @CashierEmpID					INT

	DECLARE	@CustodyStatusID			VARCHAR(50)

	DECLARE	@TransCount					INT					DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@InvoiceID					= InvoiceID					, 
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, @CouponID						= CouponID
		FROM GymInvoiceReceiptTrans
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
			
		IF @ReceiptMethodTypeID = 'Cash'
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
		
		ELSE IF @ReceiptMethodTypeID = 'Coupon'
		BEGIN
					
			IF @ReceiptMethodID IS NULL 
			BEGIN 

				SET @ErrorMessage =  'Receipt Method is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'طريقة الاستلام غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END 
			
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN

				SET @ErrorMessage =  ' When Method Type is Coupon the Receipt Account Type must be Ledger '
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام كوبون يجب ان يكون نوع حساب الاستلام هو حسابات '
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
				
			IF @CouponID IS NULL 
			BEGIN 
				
				SET @ErrorMessage =  'Please Select Coupon'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'الرجاء اختيار كوبون '
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SET @ExpireDateCheck = GETDATE()

			SELECT	@CouponStatusID		= CouponStatusID	,
					@ExpiryDate			= ExpiryDate		,
					@RemainingAmount	= RemainingAmount
				FROM SalesCoupons
			WHERE ID = @CouponID

			IF CONVERT(DATE,@ExpiryDate) <= CONVERT(DATE,@ExpireDateCheck)
			BEGIN
			
				SET @ErrorMessage = ' This Coupon is Expired '
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'صلاحية هذا الكوبون منتهية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF (@CouponStatusID ) <> 'Sold'
			BEGIN
				
				SET @ErrorMessage =  'This Coupon is not sold'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  ' الكوبون غير مباع '
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @RemainingAmount < @ReceiptAmount
			BEGIN
				
				SET @ErrorMessage =  'Remainig Amount IN Coupon less than Receipt Amount '
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'الرصيد المتبقي في الكوبون اقل من قيمة الشراء '
					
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
	IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Coupon' )
	BEGIN
				
		SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Coupon'
					
		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او قسيمة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	-- ### ### Receipt Account Type ### ### END

END



-- SQL_STORED_PROCEDURE GymInvoiceReceiptTrans_Create



-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymInvoiceReceiptTrans_Create] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@InvoiceID						INT						DECLARE	@TransDate						DATE
	DECLARE	@ReceiptAmount					DECIMAL(18,6)			DECLARE	@MainCurrencyReceiptAmount		DECIMAL(18,6)

	DECLARE	@ReceiptCurrencyID				VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE @ReceiptExchangeRate			DECIMAL(18,6)

	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@InvoiceID				= T.InvoiceID			, @TransDate				= H.TransDate				,
			@ReceiptAmount			= T.ReceiptAmount		, @ReceiptCurrencyID		= T.ReceiptCurrencyID		,
			@MainCurrencyID			= H.MainCurrencyID		, @ReceiptExchangeRate		= T.ReceiptExchangeRate
		FROM GymInvoiceReceiptTrans T
				INNER JOIN GymInvoices H ON H.ID = T.InvoiceID
	WHERE T.ID = @ID

	-- ### ### Receipt Currency ### ### Start
	BEGIN
		
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
		IF @ReceiptCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = 'Currency iS NULL ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
	
		SET @ReceiptExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @ReceiptCurrencyID , @MainCurrencyID , 0 , @TransDate)

		IF ISNULL(@ReceiptExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = 'Exchange rate is not defined or equal zero '
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	-- ### ### Receipt Currency ### ### END

	SET @MainCurrencyReceiptAmount	= @ReceiptAmount * @ReceiptExchangeRate

	SET @MainCurrencyReceiptAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount, @MainCurrencyID, -1)

	UPDATE GymInvoiceReceiptTrans
		SET MainCurrencyID				= @MainCurrencyID				,
			ReceiptExchangeRate			= @ReceiptExchangeRate			,
			MainCurrencyReceiptAmount	= @MainCurrencyReceiptAmount
	WHERE ID = @ID

	EXECUTE [dbo].[GymInvoiceReceipts_Validate] NULL , @ID , @CompanyID , @UserID , @LanguageID

END



-- SQL_STORED_PROCEDURE GymInvoices_Clear


CREATE PROCEDURE [dbo].[GymInvoices_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TransStatusID		VARCHAR(50)
	DECLARE	@ErrorMessage		VARCHAR(255)


	SELECT @TransStatusID = TransStatusID
		FROM GymInvoices
	WHERE ID = @ID
	
	IF @TransStatusID = 'Fetched'
	BEGIN

		DELETE FROM GymInvoiceTrans
			WHERE InvoiceID = @ID
		
		DELETE FROM GymInvoiceReceiptTrans
			WHERE InvoiceID = @ID
		
		UPDATE GymInvoices
			SET TransStatusID					= 'Created'	,
				NetTotalBeforeTax				= 0			, 
				TotalTax						= 0			, 
				NetTotalAfterTax				= 0			,
				MainCurrencyNetTotalBeforeTax	= 0			, 
				MainCurrencyTotalTax			= 0			, 
				MainCurrencyNetTotalAfterTax	= 0			, 
				ReceiptMethodID					= NULL		, 
				ReceiptMethodTypeID				= NULL		, 
				ReceiptAccountTypeID			= NULL		, 
				ReceiptAccountCode				= NULL		, 
				ReceiptAccountID				= NULL		, 
				ReceiptAmount					= 0			,
				MainCurrencyReceiptAmount		= 0
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE GymInvoices_Create


CREATE PROCEDURE [dbo].[GymInvoices_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @TransCode									VARCHAR(50)
	DECLARE	@TransStatusID								VARCHAR(50)				DECLARE	@TransDate							DATE
	DECLARE	@CustID										INT						DECLARE	@InvoiceSeqID						INT
	DECLARE	@CustPostingProfileID						INT

	DECLARE @TodayDate									DATE
	DECLARE @InvoiceNo									VARCHAR(50)

	DECLARE	@ReceiptMethodID							INT						DECLARE @ReceiptTypeID						INT
	DECLARE	@ReceiptMethodTypeID						VARCHAR(50)				DECLARE	@ReceiptAccountID					INT
	DECLARE @ReceiptAccountTypeID						VARCHAR(50)				DECLARE @ReceiptAccountCode					VARCHAR(50)
	DECLARE	@ReceiptAmount								DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	DECLARE	@ReceiptCurrencyID							VARCHAR(50)				DECLARE	@ReceiptExchangeRate				DECIMAL(18,6)

	DECLARE	@NetTotalBeforeTax							DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalBeforeTax		DECIMAL(18,6)
	DECLARE	@TaxAmount									DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount				DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax							DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	
	DECLARE	@CurrencyID									VARCHAR(50)				DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE	@MainCurrencyID								VARCHAR(50)

	DECLARE @ReceiptAmount_T							DECIMAL(18,6)
	DECLARE @ReceiptAmount_Temp							DECIMAL(18,6)			DECLARE @ReferenceFeesRemaining				DECIMAL(18,6)

	DECLARE @FeesAmountAfterTax							DECIMAL(18,6)			DECLARE @MainCurrencyFeesAmountAfterTax		DECIMAL(18,6)
	DECLARE @FeesAmountBeforeTax						DECIMAL(18,6)			DECLARE @MainCurrencyFeesAmountBeforeTax	DECIMAL(18,6)
	DECLARE @FeesTaxAmount								DECIMAL(18,6)			DECLARE @MainCurrencyFeesTaxAmount			DECIMAL(18,6)

	DECLARE	@TransID									INT
	DECLARE @TransCount									INT						DECLARE @ErrorMessage						VARCHAR(255)

	SELECT	@TransCode				= TransCode						, @InvoiceNo				= InvoiceNo					,
			@TransStatusID			= TransStatusID					, @TransDate				= TransDate					, 
			@ReceiptAmount			= ISNULL(ReceiptAmount , 0)		, @CustID					= CustID					,
			@ReceiptMethodID		= ReceiptMethodID				, @ReceiptTypeID			= ReceiptTypeID				,
			@ReceiptMethodTypeID	= ReceiptMethodTypeID			, @ReceiptAccountID			= ReceiptAccountID			,
			@ReceiptAccountTypeID	= ReceiptAccountTypeID			, @ReceiptAccountCode		= ReceiptAccountCode		,
			@CurrencyID				= CurrencyID					, @ExchangeRate				= ExchangeRate				, 
			@MainCurrencyID			= MainCurrencyID				, @ReceiptCurrencyID		= ReceiptCurrencyID			,
			@ReceiptExchangeRate	= ReceiptExchangeRate
		FROM GymInvoices
	WHERE ID = @ID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @TransStatusID = 'Created'
	BEGIN

		IF @TransCode = '****'
		BEGIN

			SELECT @InvoiceSeqID = InvoiceSeqID
				FROM GymParameter
			WHERE ID = 1
		
			IF 	@InvoiceSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Fleet subscription reeceipt sequence is not defined in gym parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل استلام الاشتراكات غير معرف فى متغيرات النادي' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence	@InvoiceSeqID				,
													@CompanyID					, @TransDate			, 
													@TransCode		 OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
	
			UPDATE GymInvoices
				SET TransCode = @TransCode
			WHERE ID = @ID
	
		END

		IF @CustID IS NULL
		BEGIN

			SET @ErrorMessage = 'Customer ID is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم العميل غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### Currency ### ### Start
		BEGIN
		
			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
			IF @CurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Currency iS NULL ' 
				
				IF @LanguageID = 2
				 SET @ErrorMessage = ' لاتوجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
	
			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Main currency iS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GymInvoices
				SET CurrencyID		= @CurrencyID		,
					MainCurrencyID	= @MainCurrencyID	,
					ExchangeRate	= @ExchangeRate		
			WHERE ID = @ID

		END
		-- ### ### Currency ### ### END

		SET @TodayDate = CONVERT(DATE,GETDATE())

		IF	@TodayDate		<> CONVERT(DATE,@TransDate)
		AND @InvoiceNo		IS NULL
		BEGIN

			SET @ErrorMessage = 'Invoice date is not today, Please check trans date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ اصدار الفاتورة ليس في هذا اليوم'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymInvoiceTrans
		WHERE InvoiceID = @ID

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			EXECUTE GymInvoices_Fetch @MenuID , @ID , @CompanyID , @UserID , @LanguageID

		END

	END

	-- ### #### ##### Receipts ### #### ##### START
	BEGIN

		SET @TransCount	= 0

		SELECT @TransCount	= COUNT(ID)
			FROM GymInvoiceReceiptTrans
		WHERE InvoiceID = @ID

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @TransCount	= 0

			SELECT @TransCount = COUNT(ID)
				FROM GymInvoiceReceiptTrans
			WHERE InvoiceID			= @ID
			  AND ReceiptCurrencyID <> @CurrencyID
			
			IF ISNULL(@TransCount, 0) > 0
			BEGIN

				SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

				IF @LanguageID = 2
					SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			DECLARE GymInvoiceReceiptTrans CURSOR FOR  
				SELECT ID
					FROM GymInvoiceReceiptTrans
						WHERE InvoiceID = @ID

			OPEN GymInvoiceReceiptTrans

			FETCH NEXT FROM GymInvoiceReceiptTrans INTO @TransID
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
			
				EXECUTE GymInvoiceReceiptTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID
			
				FETCH NEXT FROM GymInvoiceReceiptTrans INTO @TransID
			
			END

			CLOSE GymInvoiceReceiptTrans   
			DEALLOCATE GymInvoiceReceiptTrans

			SET @ReceiptAmount				= 0
			SET @MainCurrencyReceiptAmount	= 0
			SET @ReceiptMethodID			= NULL
			SET @ReceiptMethodTypeID		= NULL
			SET @ReceiptAccountTypeID		= NULL
			SET @ReceiptAccountID			= NULL
			SET @ReceiptAccountCode			= NULL
		
		END

		ELSE IF ISNULL(@TransCount , 0) = 0 
		BEGIN
			
			IF @ReceiptCurrencyID <> @CurrencyID
			BEGIN

				SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

				IF @LanguageID = 2
					SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @MainCurrencyReceiptAmount	= 0

			IF	@ReceiptMethodID			IS NOT NULL 
				OR @ReceiptMethodTypeID		IS NOT NULL
				OR @ReceiptAccountTypeID	IS NOT NULL
				OR @ReceiptAccountCode		IS NOT NULL
				OR @ReceiptAccountID		IS NOT NULL
				OR @ReceiptAmount			> 0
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

				-- ### ### Receipt Currency ### ### Start
				BEGIN

					IF @ReceiptCurrencyID IS NULL
					BEGIN

						SET @ErrorMessage = ' Receipt Currency iS NULL ' 
				
						IF @LanguageID = 2
						 SET @ErrorMessage = ' لاتوجد عملة '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
	
					SET @ReceiptExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @ReceiptCurrencyID , @MainCurrencyID , 0 , @TransDate)

					IF ISNULL(@ReceiptExchangeRate , 0) = 0
					BEGIN
			
						SET @ErrorMessage = 'Receipt Exchange rate iS NULL or equal zero '
				
						IF @LanguageID = 2
							SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END
				-- ### ### Receipt Currency ### ### END

				SET @MainCurrencyReceiptAmount		= @ReceiptAmount * @ReceiptExchangeRate

				SET @MainCurrencyReceiptAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount, @MainCurrencyID, -1)

			END
		
		END

		DECLARE InvoiceTrans CURSOR FOR
			SELECT ID , ReceiptAmount , ReferenceFeesRemaining
				FROM GymInvoiceTrans
					WHERE InvoiceID					= @ID
					  AND ISNULL(ReceiptAmount, 0)	> 0

		OPEN InvoiceTrans
		FETCH NEXT FROM InvoiceTrans INTO @TransID , @ReceiptAmount_T , @ReferenceFeesRemaining

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReceiptAmount_Temp = @ReceiptAmount_T

			IF @ReferenceFeesRemaining > 0
			BEGIN

				IF @ReferenceFeesRemaining >= @ReceiptAmount_Temp
				BEGIN

					SET @FeesAmountBeforeTax				= @ReceiptAmount_Temp
					SET @FeesAmountAfterTax					= @ReceiptAmount_Temp
					SET @MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)
					SET @MainCurrencyFeesAmountAfterTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)

					SET @ReceiptAmount_Temp = 0

				END

				ELSE IF @ReferenceFeesRemaining < @ReceiptAmount_Temp
				BEGIN

					SET @FeesAmountBeforeTax				= @ReferenceFeesRemaining
					SET @FeesAmountAfterTax					= @ReferenceFeesRemaining
					SET @MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(@ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)
					SET @MainCurrencyFeesAmountAfterTax		= DBO.Currency_GetRoundedValue(@ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)

					SET @ReceiptAmount_Temp = @ReceiptAmount_Temp - @ReferenceFeesRemaining

				END

				IF @ReceiptAmount_Temp > 0
				BEGIN

					SET @NetTotalBeforeTax					= @ReceiptAmount_Temp
					SET @NetTotalAfterTax					= @ReceiptAmount_Temp
					SET @MainCurrencyNetTotalBeforeTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)
					SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)

				END

			END
			ELSE
			BEGIN

				SET @NetTotalBeforeTax					= @ReceiptAmount_Temp
				SET @NetTotalAfterTax					= @ReceiptAmount_Temp
				SET @MainCurrencyNetTotalBeforeTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)
				SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)

			END

			UPDATE GymInvoiceTrans
				SET NetTotalBeforeTax				= ISNULL(@NetTotalBeforeTax, 0)														,
					TaxAmount						= 0																					,
					NetTotalAfterTax				= ISNULL(@NetTotalAfterTax, 0)														,
					MainCurrencyNetTotalBeforeTax	= ISNULL(@MainCurrencyNetTotalBeforeTax, 0)											,
					MainCurrencyTaxAmount			= 0																					,
					MainCurrencyNetTotalAfterTax	= ISNULL(@MainCurrencyNetTotalAfterTax	, 0)										,
					MainCurrencyReceiptAmount		= DBO.Currency_GetRoundedValue(ReceiptAmount * @ExchangeRate, @MainCurrencyID, -1)	,
					FeesAmountBeforeTax				= ISNULL(@FeesAmountBeforeTax, 0)													,
					FeesTaxAmount					= 0																					,
					FeesAmountAfterTax				= ISNULL(@FeesAmountAfterTax, 0)													,
					MainCurrencyFeesAmountBeforeTax	= ISNULL(@MainCurrencyFeesAmountBeforeTax, 0)										,
					MainCurrencyFeesTaxAmount		= 0																					,
					MainCurrencyFeesAmountAfterTax	= ISNULL(@MainCurrencyFeesAmountAfterTax, 0)
			WHERE ID = @TransID

			FETCH NEXT FROM InvoiceTrans INTO @TransID , @ReceiptAmount_T , @ReferenceFeesRemaining

		END

		CLOSE InvoiceTrans
		DEALLOCATE InvoiceTrans

	END
	-- ### #### ##### Receipts ### #### ##### END

	--UPDATE GymInvoiceTrans
	--	SET NetTotalBeforeTax				= ISNULL(ReceiptAmount, 0)																			,
	--		TaxAmount						= 0																									,
	--		NetTotalAfterTax				= ISNULL(ReceiptAmount, 0)																			,
	--		MainCurrencyNetTotalBeforeTax	= DBO.Currency_GetRoundedValue(ReceiptAmount			* @ExchangeRate	, @MainCurrencyID	, -1)	,
	--		MainCurrencyTaxAmount			= 0																									,
	--		MainCurrencyNetTotalAfterTax	= DBO.Currency_GetRoundedValue(ReceiptAmount			* @ExchangeRate	, @MainCurrencyID	, -1)	,
	--		MainCurrencyReceiptAmount		= DBO.Currency_GetRoundedValue(ReceiptAmount			* @ExchangeRate	, @MainCurrencyID	, -1)	
	--		--FeesAmountBeforeTax				= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining					, @CurrencyID		, -1)	,
	--		--FeesTaxAmount					= 0																									,
	--		--FeesAmountAfterTax				= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining					, @CurrencyID		, -1)	,
	--		--MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)	,
	--		--MainCurrencyFeesTaxAmount		= 0																									,
	--		--MainCurrencyFeesAmountAfterTax	= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)
	--WHERE InvoiceID = @ID
	
	EXECUTE LedgerFeesTransactions_CreateAutomatic	'GymInvoices'	, @ID		, NULL			,
													NULL			, NULL		, NULL			,
													NULL			, NULL		, NULL			,
													@CompanyID		, @UserID	, @LanguageID

	EXECUTE LedgerTaxTransactions_CreateAutomatic 	'GymInvoices_Fees'	, @ID			, NULL			,
													NULL				, NULL			, NULL			,
													NULL				, NULL			, NULL			,
													@CompanyID			, @UserID		, @LanguageID

	EXECUTE LedgerTaxTransactions_CreateAutomatic 	'GymInvoices'		, @ID			, NULL			,
													NULL				, NULL			, NULL			,
													NULL				, NULL			, NULL			,
													@CompanyID			, @UserID		, @LanguageID

	SELECT	@NetTotalBeforeTax					= ISNULL(SUM(NetTotalBeforeTax					) , 0)	,
			@TaxAmount							= ISNULL(SUM(TaxAmount							) , 0)	,
			@NetTotalAfterTax					= ISNULL(SUM(NetTotalAfterTax					) , 0)	,
			@MainCurrencyNetTotalBeforeTax		= ISNULL(SUM(MainCurrencyNetTotalBeforeTax		) , 0)	,
			@MainCurrencyTaxAmount				= ISNULL(SUM(MainCurrencyTaxAmount				) , 0)	,
			@MainCurrencyNetTotalAfterTax		= ISNULL(SUM(MainCurrencyNetTotalAfterTax		) , 0)	,
			@FeesAmountBeforeTax				= ISNULL(SUM(FeesAmountBeforeTax				) , 0)	,
			@FeesTaxAmount						= ISNULL(SUM(FeesTaxAmount						) , 0)	,
			@FeesAmountAfterTax					= ISNULL(SUM(FeesAmountAfterTax					) , 0)	,
			@MainCurrencyFeesAmountBeforeTax	= ISNULL(SUM(MainCurrencyFeesAmountBeforeTax	) , 0)	,
			@MainCurrencyFeesTaxAmount			= ISNULL(SUM(MainCurrencyFeesTaxAmount			) , 0)	,
			@MainCurrencyFeesAmountAfterTax		= ISNULL(SUM(MainCurrencyFeesAmountAfterTax		) , 0)	
		FROM GymInvoiceTrans
	WHERE InvoiceID = @ID
	  AND Checked	= 1

	SET @NetTotalBeforeTax					= DBO.Currency_GetRoundedValue(@NetTotalBeforeTax				, @CurrencyID		, -1)
	SET @TaxAmount							= DBO.Currency_GetRoundedValue(@TaxAmount						, @CurrencyID		, -1)
	SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue(@NetTotalAfterTax				, @CurrencyID		, -1)
	SET @MainCurrencyNetTotalBeforeTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalBeforeTax	, @MainCurrencyID	, -1)
	SET @MainCurrencyTaxAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount			, @MainCurrencyID	, -1)
	SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax	, @MainCurrencyID	, -1)

	SET @FeesAmountBeforeTax				= DBO.Currency_GetRoundedValue(@FeesAmountBeforeTax				, @CurrencyID		, -1)
	SET @FeesTaxAmount						= DBO.Currency_GetRoundedValue(@FeesTaxAmount					, @CurrencyID		, -1)
	SET @FeesAmountAfterTax					= DBO.Currency_GetRoundedValue(@FeesAmountAfterTax				, @CurrencyID		, -1)
	SET @MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(@MainCurrencyFeesAmountBeforeTax	, @MainCurrencyID	, -1)
	SET @MainCurrencyFeesTaxAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyFeesTaxAmount		, @MainCurrencyID	, -1)
	SET @MainCurrencyFeesAmountAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyFeesAmountAfterTax	, @MainCurrencyID	, -1)

	UPDATE GymInvoices
		SET NetTotalBeforeTax				= @NetTotalBeforeTax				+ @FeesAmountBeforeTax				,
			TotalTax						= @TaxAmount						+ @FeesTaxAmount					,
			NetTotalAfterTax				= @NetTotalAfterTax					+ @FeesAmountAfterTax				,
			MainCurrencyNetTotalBeforeTax	= @MainCurrencyNetTotalBeforeTax	+ @MainCurrencyFeesAmountBeforeTax	,
			MainCurrencyTotalTax			= @MainCurrencyTaxAmount			+ @MainCurrencyFeesTaxAmount		,
			MainCurrencyNetTotalAfterTax	= @MainCurrencyNetTotalAfterTax		+ @MainCurrencyFeesAmountAfterTax	,
			ExchangeRate					= @ExchangeRate															,
			ReceiptTypeID					= 1																		,
			ReceiptMethodID					= @ReceiptMethodID														,
			ReceiptMethodTypeID				= @ReceiptMethodTypeID													,
			ReceiptAccountTypeID			= @ReceiptAccountTypeID													,
			ReceiptAccountID				= @ReceiptAccountID														,
			ReceiptAccountCode				= @ReceiptAccountCode													,
			ReceiptAmount					= @ReceiptAmount														,
			ReceiptExchangeRate				= @ReceiptExchangeRate													,
			MainCurrencyReceiptAmount		= @MainCurrencyReceiptAmount
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GymInvoices_Fetch

CREATE PROCEDURE [dbo].[GymInvoices_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@TransStatusID			VARCHAR(50)				DECLARE	@TransDate							DATE
	DECLARE	@CustID					INT						DECLARE	@GymTransactionsTypeID				VARCHAR(50)
	DECLARE	@CurrencyID				VARCHAR(50)				DECLARE	@CustPostingProfileID				INT
	
	DECLARE @GymSubscriptionID		INT						DECLARE @PaymentScheduleID					INT
	DECLARE @Remaining				DECIMAL(18,6)

	DECLARE @TransCount				INT						DECLARE @ErrorMessage			VARCHAR(255)

	SELECT	@TransStatusID			= TransStatusID	, @TransDate				= TransDate					, 
			@CustID					= CustID		, @GymTransactionsTypeID	= GymTransactionsTypeID		,
			@CurrencyID				= CurrencyID	, @CustPostingProfileID		= CustPostingProfileID
		FROM GymInvoices
	WHERE ID = @ID

	IF @TransStatusID = 'Created'
	BEGIN

		DELETE FROM GymInvoiceTrans
			WHERE InvoiceID	= @ID

		IF @GymTransactionsTypeID IN ('Subscription' )--, 'All')
		BEGIN

			--SELECT @GymSubscriptionID = MAX(ID)
			--	FROM GymSubscription
			--WHERE SubscriptionStatusID	IN ( 'Approved' , 'Active' , 'Freezed' )
			--  AND CustID				= @CustID

			--SELECT @PaymentScheduleID = MIN(ID)
			--	FROM GymSubscriptionPaymentSchedule
			--WHERE GymSubscriptionID			= @GymSubscriptionID
			--  AND PaymentSchedualeStatusID	<> 'Fully Paid'

			--SELECT @Remaining = Remaining
			--	FROM GymSubscriptionPaymentSchedule
			--WHERE ID = @PaymentScheduleID

			INSERT INTO GymInvoiceTrans
				(	CompanyID						, InvoiceID								, Checked								,
					CustID							, CustPostingProfileID					, DescriptionEn							, DescriptionAr										,
					ReferenceRecordTypeID			, ReferenceRecordTypeIDAr				, ReferenceRecordTableName				, ReferenceRecordTableRecordID						,
					ReferenceRecordCode				, ReferenceRecordDate					, ReferenceRecordPackageID				, ReferenceRecordTaxGroupID							,
					ReferenceRecordAmount			, ReferenceRecordSettled				, ReferenceRecordRemaining				,
					CurrencyID						, ReceiptAmount							,
					NetTotalBeforeTax				, InclusiveTax							, TaxAmount								, NetTotalAfterTax									,
					NetTotalBeforeDiscount			, TotalDiscount							, NetTotalAfterDiscount					,
					ExchangeRate					, MainCurrencyReferenceRecordAmount		, MainCurrencyReferenceRecordSettled	, MainCurrencyReferenceRecordRemaining				,
					MainCurrencyReceiptAmount		, MainCurrencyNetTotalBeforeTax			, MainCurrencyTaxAmount					, MainCurrencyNetTotalAfterTax						,
					ReferenceFeesAmount				, TotalRemaining						, MainCurrencyReferenceFeesAmount		, MainCurrencyTotalRemaining						,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax		, FeesAmountBeforeTax								,
					FeesTaxAmount					, FeesAmountAfterTax					, MainCurrencyReferenceFeesSettled		, MainCurrencyReferenceFeesRemaining				,
					ReferenceFeesSettled			, ReferenceFeesRemaining				)

			SELECT	@CompanyID						, @ID									, 1										,
					GS.CustID						, @CustPostingProfileID					, GS.DescriptionEn						, GS.DescriptionAr									,
					'Subscription'					, 'اشتراك'								, 'GymSubscription'						, GS.ID												,
					SubscriptionCode				, SubscriptionDate						, SubscriptionTypeID					, STyp.TaxGroupID									,
					GS.NetTotalAfterTax				, Settled								, Remaining								,
					GS.CurrencyID					, Remaining	+ RemainingFeesAmount		,
					0								, 1										, 0										, 0													,
					GS.NetTotalBeforeDiscount		, GS.TotalDiscount						, GS.NetTotalAfterDiscount				,
					GS.ExchangeRate					, GS.MainCurrencyNetTotalAfterTax		, MainCurrencySettled					, MainCurrencyRemaining								,
					0								, 0										, 0										, 0													,
					GS.RemainingFeesAmount			, GS.RemainingFeesAmount + Remaining	, MainCurrencyRemainingFeesAmount		, MainCurrencyFeesAmount + MainCurrencyRemaining	,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax		, FeesAmountBeforeTax								,
					FeesTaxAmount					, FeesAmountAfterTax					, MainCurrencySettledFeesAmount			, MainCurrencyRemainingFeesAmount					,
					SettledFeesAmount				, RemainingFeesAmount
				FROM GymSubscription GS
					INNER JOIN GymSubscriptionTypes	STyp	ON	STyp.ID		= GS.SubscriptionTypeID
			WHERE GS.CustID							= @CustID
			  AND SubscriptionStatusID				IN ('Active' , 'Approved' , 'Freezed' , 'InActive' , 'Renew' , 'Upgrade' , 'Transfered' , 'Closed')
			  AND (Remaining						> 0
			   OR  RemainingFeesAmount				> 0 )
			  AND GS.CurrencyID						= @CurrencyID
			  AND CONVERT(DATE,GS.SubscriptionDate)	<= @TransDate

		END

		ELSE
		IF @GymTransactionsTypeID IN ('Subscription Journals' )--, 'All')
		BEGIN
		
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE TransStatusID = 'Created'
			  AND CustID		= @CustID
			  AND Remaining		> 0

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				INSERT INTO GymInvoiceTrans
					(	CompanyID						, InvoiceID								, Checked								,
						CustID							, CustPostingProfileID					, DescriptionEn							, DescriptionAr										,
						ReferenceRecordTypeID			, ReferenceRecordTypeIDAr				, ReferenceRecordTableName				, ReferenceRecordTableRecordID						,
						ReferenceRecordCode				, ReferenceRecordDate					, ReferenceRecordPackageID				, ReferenceRecordTaxGroupID							,
						ReferenceRecordAmount			, ReferenceRecordSettled				, ReferenceRecordRemaining				,
						CurrencyID						, ReceiptAmount							,
						NetTotalBeforeTax				, InclusiveTax							, TaxAmount								, NetTotalAfterTax									,
						NetTotalBeforeDiscount			, TotalDiscount							, NetTotalAfterDiscount					,
						ExchangeRate					, MainCurrencyReferenceRecordAmount		, MainCurrencyReferenceRecordSettled	, MainCurrencyReferenceRecordRemaining				,
						MainCurrencyReceiptAmount		, MainCurrencyNetTotalBeforeTax			, MainCurrencyTaxAmount					, MainCurrencyNetTotalAfterTax						,
						ReferenceFeesAmount				, TotalRemaining						, MainCurrencyReferenceFeesAmount		, MainCurrencyTotalRemaining						,
						MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax		, FeesAmountBeforeTax								,
						FeesTaxAmount					, FeesAmountAfterTax					, MainCurrencyReferenceFeesSettled		, MainCurrencyReferenceFeesRemaining				,
						ReferenceFeesSettled			, ReferenceFeesRemaining				)

				SELECT	@CompanyID						, @ID									, 1										, 
						SFP.CustID						, @CustPostingProfileID					, SFP.DescriptionEn						, SFP.DescriptionAr									,
						'Subscription Journals'			, 'حركات الاشتراكات'					, 'GymSubscriptionJournals'				, SJ.ID												,
						JournalCode						, TransDate								, SFP.FreezingPackageID					, FP.TaxGroupID										,
						SFP.NetTotalAfterTax			, Settled								, Remaining								,
						SFP.CurrencyID					, Remaining								, 
						0								, 1										, 0										, 0													,
						SFP.NetTotalBeforeDiscount		, SFP.TotalDiscount						, SFP.NetTotalAfterDiscount				,
						SFP.ExchangeRate				, SFP.MainCurrencyNetTotalAfterTax		, 0										, MainCurrencyRemaining								,
						0								, 0										, 0										, 0													,
						0								, Remaining								, 0										, MainCurrencyRemaining								,
						0								, 0										, 0										, 0													,
						0								, 0										, 0										, 0													,
						0								, 0
					FROM GymSubscriptionFreezingPackages	SFP
						INNER JOIN GymFreezingPackages		FP	ON FP.ID = SFP.FreezingPackageID
						INNER JOIN GymSubscriptionJournals	SJ	ON SJ.ID = SFP.ReferenceTableRecordID
				WHERE SFP.CustID					= @CustID
				  AND SFP.TransStatusID				= 'Created'
				  AND SFP.Remaining					> 0
				  AND SFP.CurrencyID				= @CurrencyID
				  AND CONVERT(DATE,SFP.TransDate)	<= @TransDate
				  AND SFP.ReferenceTableName		= 'GymSubscriptionJournals'
				  AND SJ.JournalTypeID				= 'FDSales'

			END

			INSERT INTO GymInvoiceTrans
				(	CompanyID						, InvoiceID								, Checked								,
					CustID							, CustPostingProfileID					, DescriptionEn							, DescriptionAr										,
					ReferenceRecordTypeID			, ReferenceRecordTypeIDAr				, ReferenceRecordTableName				, ReferenceRecordTableRecordID						,
					ReferenceRecordCode				, ReferenceRecordDate					, ReferenceRecordPackageID				, ReferenceRecordTaxGroupID							,
					ReferenceRecordAmount			, ReferenceRecordSettled				, ReferenceRecordRemaining				,
					CurrencyID						, ReceiptAmount							,
					NetTotalBeforeTax				, InclusiveTax							, TaxAmount								, NetTotalAfterTax									,
					NetTotalBeforeDiscount			, TotalDiscount							, NetTotalAfterDiscount					,
					ExchangeRate					, MainCurrencyReferenceRecordAmount		, MainCurrencyReferenceRecordSettled	, MainCurrencyReferenceRecordRemaining				,
					MainCurrencyReceiptAmount		, MainCurrencyNetTotalBeforeTax			, MainCurrencyTaxAmount					, MainCurrencyNetTotalAfterTax						,
					ReferenceFeesAmount				, TotalRemaining						, MainCurrencyReferenceFeesAmount		, MainCurrencyTotalRemaining						,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax		, FeesAmountBeforeTax								,
					FeesTaxAmount					, FeesAmountAfterTax					, MainCurrencyReferenceFeesSettled		, MainCurrencyReferenceFeesRemaining				,
					ReferenceFeesSettled			, ReferenceFeesRemaining				)

			SELECT	@CompanyID						, @ID									, 1										, 
					SJ.CustID						, @CustPostingProfileID					, SJ.DescriptionEn						, SJ.DescriptionAr									,
					'Subscription Journals'			, 'حركات الاشتراكات'					, 'GymSubscriptionJournals'				, @ID												,
					JournalCode						, JournalDate							, NewSubscriptionTypeID					, SJ.TaxGroupID										,
					SJ.NetTotalAfterTax				, S.Settled								, S.Remaining							,
					SJ.CurrencyID					, S.Remaining							, 
					0								, 1										, 0										, 0													,
					SJ.NetTotalBeforeDiscount		, SJ.TotalDiscount						, SJ.NetTotalAfterDiscount				,
					SJ.ExchangeRate					, SJ.MainCurrencyNetTotalAfterTax		, 0										, S.MainCurrencyRemaining							,
					0								, 0										, 0										, 0													,
					0								, S.Remaining							, 0										, S.MainCurrencyRemaining							,
					0								, 0										, 0										, 0													,
					0								, 0										, 0										, 0													,
					0								, 0
				FROM GymSubscriptionJournals	SJ
					INNER JOIN GymSubscription	S	ON S.ID = SJ.GymSubscriptionID
			WHERE SJ.CustID						= @CustID
			  AND SJ.JournalsStatusID			= 'Approved'
			  AND S.Remaining					> 0
			  AND SJ.CurrencyID					= @CurrencyID
			  AND CONVERT(DATE,SJ.JournalDate)	<= @TransDate
			  AND SJ.JournalTypeID				= 'Upgrade'

		END

		ELSE
		IF @GymTransactionsTypeID IN ('Training' )--  , 'All')
		BEGIN

			SELECT @CustPostingProfileID = CustPostingProfileID
				FROM CustTable
			WHERE ID = @CustID

			INSERT INTO GymInvoiceTrans
				(	CompanyID						, InvoiceID								, Checked							,
					CustID							, CustPostingProfileID					, DescriptionEn						, DescriptionAr										,
					ReferenceRecordTypeID			, ReferenceRecordTypeIDAr				, ReferenceRecordTableName			, ReferenceRecordTableRecordID						,
					ReferenceRecordCode				, ReferenceRecordDate					, ReferenceRecordPackageID			, ReferenceRecordTaxGroupID							,
					ReferenceRecordAmount			, ReferenceRecordSettled				, ReferenceRecordRemaining			,
					CurrencyID						, ReceiptAmount							,
					NetTotalBeforeTax				, InclusiveTax							, TaxAmount							, NetTotalAfterTax									,
					NetTotalBeforeDiscount			, TotalDiscount							, NetTotalAfterDiscount				,
					ExchangeRate					, MainCurrencyReferenceRecordAmount		, MainCurrencyReferenceRecordSettled, MainCurrencyReferenceRecordRemaining				,
					MainCurrencyReceiptAmount		, MainCurrencyNetTotalBeforeTax			, MainCurrencyTaxAmount				, MainCurrencyNetTotalAfterTax						,
					ReferenceFeesAmount				, TotalRemaining						, MainCurrencyReferenceFeesAmount	, MainCurrencyTotalRemaining						,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax	, FeesAmountBeforeTax								,
					FeesTaxAmount					, FeesAmountAfterTax					, MainCurrencyReferenceFeesSettled	, MainCurrencyReferenceFeesRemaining				,
					ReferenceFeesSettled			, ReferenceFeesRemaining				)

			SELECT	@CompanyID						, @ID									, 1									,
					@CustID							, @CustPostingProfileID					, TR.DescriptionEn					, TR.DescriptionAr									,
					'Training'						, 'تدريب'								, 'GymTrainingRegistrations'		, TR.ID												,
					Code							, TR.TransDate							, TR.TrainingProgrammeID			, TPro.TaxGroupID									,
					TR.NetTotalAfterTax				, TR.Settled							, TR.Remaining						,
					TR.CurrencyID					, TR.Remaining							,
					0								, 1										, 0									, 0													,
					TR.NetTotalBeforeDiscount		, TR.TotalDiscount						, TR.NetTotalAfterDiscount			,
					TR.ExchangeRate					, TR.MainCurrencyNetTotalAfterTax		, TR.MainCurrencySettled			, TR.MainCurrencyRemaining							,
					0								, 0										, 0									, 0													,
					0								, TR.Remaining							, 0									, TR.MainCurrencyRemaining							,
					0								, 0										, 0									, 0													,
					0								, 0										, 0									, 0													,
					0								, 0
				FROM GymTrainingRegistrations TR
				INNER JOIN GymTrainingProgrammes	TPro ON TPro.ID	= TR.TrainingProgrammeID
			WHERE TR.CustID						= @CustID
			  AND TrainingRegistrationStatusID	IN ( 'Active' , 'Approved' )
			  AND (	TR.Remaining				> 0
			     OR  RemainingFeesAmount		> 0 )
			  AND TR.CurrencyID					= @CurrencyID
			  AND CONVERT(DATE,TR.TransDate)	<= CONVERT(DATE,GETDATE())

		END

		ELSE
		IF @GymTransactionsTypeID IN ('Booking' )-- , 'All')
		BEGIN

			SELECT @CustPostingProfileID = CustPostingProfileID
				FROM CustTable
			WHERE ID = @CustID

			INSERT INTO GymInvoiceTrans
				(	CompanyID						, InvoiceID							, Checked							,
					CustID							, CustPostingProfileID				, DescriptionEn						, DescriptionAr							,
					ReferenceRecordTypeID			, ReferenceRecordTypeIDAr			, ReferenceRecordTableName			, ReferenceRecordTableRecordID			,
					ReferenceRecordCode				, ReferenceRecordDate				, ReferenceRecordPackageID			, ReferenceRecordTaxGroupID				,
					ReferenceRecordAmount			, ReferenceRecordSettled			, ReferenceRecordRemaining			,
					CurrencyID						, ReceiptAmount						,
					NetTotalBeforeTax				, InclusiveTax						, TaxAmount							, NetTotalAfterTax						,
					NetTotalBeforeDiscount			, TotalDiscount						, NetTotalAfterDiscount				,
					ExchangeRate					, MainCurrencyReferenceRecordAmount	, MainCurrencyReferenceRecordSettled, MainCurrencyReferenceRecordRemaining	,
					MainCurrencyReceiptAmount		, MainCurrencyNetTotalBeforeTax		, MainCurrencyTaxAmount				, MainCurrencyNetTotalAfterTax			,
					ReferenceFeesAmount				, TotalRemaining					, MainCurrencyReferenceFeesAmount	, MainCurrencyTotalRemaining			,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount			, MainCurrencyFeesAmountAfterTax	, FeesAmountBeforeTax					,
					FeesTaxAmount					, FeesAmountAfterTax				, MainCurrencyReferenceFeesSettled	, MainCurrencyReferenceFeesRemaining	,
					ReferenceFeesSettled			, ReferenceFeesRemaining			)

			SELECT	@CompanyID						, @ID								, 1									,
					@CustID							, @CustPostingProfileID				, BS.DescriptionEn					, BS.DescriptionAr						,
					'Booking'						, 'حجز'								, 'GymBookingServices'				, BS.ID									,
					B.Code							, B.TransDate						, B.PackageID						, BS.TaxGroupID							,
					BS.NetTotalAfterTax				, BS.Settled						, BS.Remaining						,
					BS.CurrencyID					, BS.Remaining						,
					0								, 1									, 0									, 0										,
					BS.NetTotalBeforeDiscount		, BS.TotalDiscount					, BS.NetTotalAfterDiscount			,
					BS.ExchangeRate					, BS.MainCurrencyNetTotalAfterTax	, BS.MainCurrencySettled			, BS.MainCurrencyRemaining				,
					0								, 0									, 0									, 0										,
					0								, BS.Remaining						, 0									, BS.MainCurrencyRemaining				,
					0								, 0									, 0									, 0										,
					0								, 0									, 0									, 0										,
					0								, 0
				FROM GymBookingServices	BS
				INNER JOIN GymBooking	B			ON B.ID		= BS.BookingID
			WHERE B.CustID					= @CustID
			  AND BookingStatusID			IN ( 'Active' , 'Approved' )
			  AND BS.Remaining				> 0
			  AND BS.CurrencyID				= @CurrencyID
			  AND CONVERT(DATE,B.TransDate)	<= CONVERT(DATE,GETDATE())

		END

		UPDATE GymInvoices
			SET TransStatusID = 'Fetched'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymInvoices_Fetch_BackUp

CREATE PROCEDURE [dbo].[GymInvoices_Fetch_BackUp]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE	@TransStatusID			VARCHAR(50)				DECLARE	@TransDate							DATE
	DECLARE	@CustID					INT						DECLARE	@GymTransactionsTypeID				VARCHAR(50)
	DECLARE	@CurrencyID				VARCHAR(50)				DECLARE	@CustPostingProfileID				INT
	
	DECLARE @ErrorMessage			VARCHAR(255)

	SELECT	@TransStatusID			= TransStatusID					, @TransDate				= TransDate					, 
			@CustID					= CustID						, @GymTransactionsTypeID	= GymTransactionsTypeID		,
			@CurrencyID				= CurrencyID					, @CustPostingProfileID		= CustPostingProfileID
		FROM GymInvoices
	WHERE ID = @ID

	IF @TransStatusID = 'Created'
	BEGIN

		DELETE FROM GymInvoiceTrans
			WHERE InvoiceID	= @ID

		IF @GymTransactionsTypeID IN ('Subscription' , 'All')
		BEGIN

			INSERT INTO GymInvoiceTrans
				(	CompanyID						, InvoiceID							, Checked							,
					CustID							, CustPostingProfileID				, DescriptionEn						, DescriptionAr									,
					ReferenceRecordTypeID			, ReferenceRecordTypeIDAr			, ReferenceRecordTableName			, ReferenceRecordTableRecordID					,
					ReferenceRecordCode				, ReferenceRecordDate				, ReferenceRecordPackageID			, ReferenceRecordTaxGroupID						,
					ReferenceRecordAmount			, ReferenceRecordSettled			, ReferenceRecordRemaining			,
					CurrencyID						, ReceiptAmount						,
					NetTotalBeforeTax				, InclusiveTax						, TaxAmount							, NetTotalAfterTax								,
					NetTotalBeforeDiscount			, TotalDiscount						, NetTotalAfterDiscount				,
					ExchangeRate					, MainCurrencyReferenceRecordAmount	, MainCurrencyReferenceRecordSettled, MainCurrencyReferenceRecordRemaining			,
					MainCurrencyReceiptAmount		, MainCurrencyNetTotalBeforeTax		, MainCurrencyTaxAmount				, MainCurrencyNetTotalAfterTax					,
					ReferenceFeesAmount				, TotalRemaining					, MainCurrencyReferenceFeesAmount	, MainCurrencyTotalRemaining					,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount			, MainCurrencyFeesAmountAfterTax	, FeesAmountBeforeTax							,
					FeesTaxAmount					, FeesAmountAfterTax				, MainCurrencyReferenceFeesSettled	, MainCurrencyReferenceFeesRemaining			,
					ReferenceFeesSettled			, ReferenceFeesRemaining			)

			SELECT	@CompanyID						, @ID								, 1									,
					GS.CustID						, @CustPostingProfileID				, GS.DescriptionEn					, GS.DescriptionAr								,
					'Subscription'					, 'اشتراك'							, 'GymSubscription'					, GS.ID											,
					SubscriptionCode				, SubscriptionDate					, SubscriptionTypeID				, STyp.TaxGroupID								,
					GS.NetTotalAfterTax				, Settled							, Remaining							,
					GS.CurrencyID					, Remaining	+ RemainingFeesAmount	,
					0								, 1									, 0									, 0												,
					GS.NetTotalBeforeDiscount		, GS.TotalDiscount					, GS.NetTotalAfterDiscount			,
					GS.ExchangeRate					, GS.MainCurrencyNetTotalAfterTax	, MainCurrencySettled				, MainCurrencyRemaining							,
					0								, 0									, 0									, 0												,
					GS.RemainingFeesAmount			, GS.RemainingFeesAmount + Remaining, MainCurrencyRemainingFeesAmount	, MainCurrencyFeesAmount + MainCurrencyRemaining,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount			, MainCurrencyFeesAmountAfterTax	, FeesAmountBeforeTax							,
					FeesTaxAmount					, FeesAmountAfterTax				, MainCurrencySettledFeesAmount		, MainCurrencyRemainingFeesAmount				,
					SettledFeesAmount				, RemainingFeesAmount
				FROM GymSubscription GS
					INNER JOIN GymSubscriptionTypes	STyp	ON	STyp.ID		= GS.SubscriptionTypeID
			WHERE GS.CustID				= @CustID
			  AND SubscriptionStatusID	IN ('Active' , 'Approved' , 'Freezed' , 'InActive' , 'Renew' , 'Upgrade' , 'Transfered' , 'Closed')
			  AND (Remaining			> 0
			   OR  RemainingFeesAmount	> 0 )
			  AND GS.CurrencyID			= @CurrencyID
			  AND GS.SubscriptionDate	<= @TransDate

		END

		IF @GymTransactionsTypeID IN ('Training'  , 'All')
		BEGIN
			
			INSERT INTO GymInvoiceTrans
				(	CompanyID						, InvoiceID								, Checked							,
					CustID							, CustPostingProfileID					, DescriptionEn						, DescriptionAr										,
					ReferenceRecordTypeID			, ReferenceRecordTypeIDAr				, ReferenceRecordTableName			, ReferenceRecordTableRecordID						,
					ReferenceRecordCode				, ReferenceRecordDate					, ReferenceRecordPackageID			, ReferenceRecordTaxGroupID							,
					ReferenceRecordAmount			, ReferenceRecordSettled				, ReferenceRecordRemaining			,
					CurrencyID						, ReceiptAmount							,
					NetTotalBeforeTax				, InclusiveTax							, TaxAmount							, NetTotalAfterTax									,
					NetTotalBeforeDiscount			, TotalDiscount							, NetTotalAfterDiscount				,
					ExchangeRate					, MainCurrencyReferenceRecordAmount		, MainCurrencyReferenceRecordSettled, MainCurrencyReferenceRecordRemaining				,
					MainCurrencyReceiptAmount		, MainCurrencyNetTotalBeforeTax			, MainCurrencyTaxAmount				, MainCurrencyNetTotalAfterTax						,
					ReferenceFeesAmount				, TotalRemaining						, MainCurrencyReferenceFeesAmount	, MainCurrencyTotalRemaining						,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax	, FeesAmountBeforeTax								,
					FeesTaxAmount					, FeesAmountAfterTax					, MainCurrencyReferenceFeesSettled	, MainCurrencyReferenceFeesRemaining				,
					ReferenceFeesSettled			, ReferenceFeesRemaining				)
			SELECT	@CompanyID						, @ID									, 1									,
					T.CustID						, @CustPostingProfileID					, T.DescriptionEn					, T.DescriptionAr									,
					'Training'						, 'تدريب'								, 'GymTraining'						, T.ID												,
					TrainingCode					, TransDate								, TrainingTypeID					, TTyp.TaxGroupID									,
					T.NetTotalAfterTax				, T.Settled								, T.Remaining						,
					T.CurrencyID					, T.Remaining	+ RemainingFeesAmount	,
					0								, 1										, 0									, 0													,
					T.NetTotalBeforeDiscount		, T.TotalDiscount						, T.NetTotalAfterDiscount			,
					T.ExchangeRate					, T.MainCurrencyNetTotalAfterTax		, T.MainCurrencySettled				, T.MainCurrencyRemaining							,
					0								, 0										, 0									, 0													,
					T.RemainingFeesAmount			, T.RemainingFeesAmount + T.Remaining	, MainCurrencyRemainingFeesAmount	, MainCurrencyFeesAmount + T.MainCurrencyRemaining	,
					MainCurrencyFeesAmountBeforeTax	, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax	, FeesAmountBeforeTax								,
					FeesTaxAmount					, FeesAmountAfterTax					, MainCurrencySettledFeesAmount		, MainCurrencyRemainingFeesAmount					,
					SettledFeesAmount				, RemainingFeesAmount
				FROM GymTraining T
					INNER JOIN GymTrainingTypes	TTyp	ON	TTyp.ID			= T.TrainingTypeID
					INNER JOIN GymTrainingCusts	TC		ON	TC.TrainingID	= T.ID
															AND TC.CustID	= @CustID
			WHERE T.CustID				= @CustID
			  AND TrainingStatusID		IN ( 'Active' , 'Approved' )
			  AND (T.Remaining			> 0
			   OR  RemainingFeesAmount	> 0 )
			  AND T.CurrencyID			= @CurrencyID
			  AND T.TransDate			<= @TransDate

		END

		UPDATE GymInvoices
			SET TransStatusID = 'Fetched'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymInvoices_FinalApprove

CREATE PROCEDURE [dbo].[GymInvoices_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TransCode									VARCHAR(50)				DECLARE @TransDate								DATETIME
	DECLARE @TransStatusID								VARCHAR(50)				

	DECLARE @CustID										INT						DECLARE @CurrencyID								VARCHAR(50)
	DECLARE @ReceiptTypeID								INT
	DECLARE @ReceiptMethodID							INT						DECLARE @ReceiptAccountID						INT
	DECLARE	@ReceiptMethodTypeID						VARCHAR(50)				DECLARE	@ReceiptAccountCode						VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID						VARCHAR(50)				DECLARE	@MainCurrencyID							VARCHAR(50)
	DECLARE @ExchangeRate								DECIMAL(18,6)			DECLARE @DescriptionEn							VARCHAR(250)
	DECLARE @ReceiptAmount								DECIMAL(18,6)			DECLARE @CustPostingProfileID					INT
	DECLARE @DescriptionAr								VARCHAR(250)			DECLARE @MainCurrencyReceiptAmount				DECIMAL(18,6)
	DECLARE @InvoiceNo									VARCHAR(50)				DECLARE @Note									VARCHAR(500)

	DECLARE @CouponID									INT
	DECLARE @CouponStatusID								VARCHAR(50)				DECLARE @CouponUserID							INT
	DECLARE @ExpireDate									DATE					DECLARE @ExpireDateCheck						DATE
	DECLARE @CouponCurrencyID							VARCHAR(4)				DECLARE @CouponPrintingDate						DATE
	DECLARE @PriceAmount								DECIMAL(18,6)			DECLARE @CouponChargeAmount						DECIMAL(18,6)
	DECLARE @RemainingAmount							DECIMAL(18,6)			DECLARE @UsedAmount								DECIMAL(18,6)
	DECLARE @SiteID										INT						DECLARE @StoreID								INT 
	DECLARE @DescriptionEn_L							VARCHAR(250)			DECLARE @DescriptionAr_L						NVARCHAR(250)

	DECLARE @SubscriptionStatusID_Sub					VARCHAR(50)
	DECLARE @StartDate_Sub								DATETIME				DECLARE @EndDate_Sub							DATETIME
	DECLARE @SubscriptionTypeID_Sub						INT
	DECLARE @NetTotalBeforeDiscount_Sub					DECIMAL(18,6)			DECLARE @NetTotalAfterTax_Sub					DECIMAL(18,6)
	DECLARE @Settled_Sub								DECIMAL(18,6)			DECLARE @Remaining_Sub							DECIMAL(18,6)
	DECLARE	@TotalDiscount_Sub							DECIMAL(18,6)			DECLARE	@NetTotalAfterDiscount_Sub				DECIMAL(18,6)
	DECLARE @TaxAmount_Sub								DECIMAL(18,6)			DECLARE @MainCurrencyAmount_Sub					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount_Sub		DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount_Sub				DECIMAL(18,6)			
	DECLARE @DiscountPercentage_Sub						DECIMAL(18,6)
	DECLARE @SubscriptionActionID						VARCHAR(50)				DECLARE @SubscriptionLogID						INT

	DECLARE @TrainingStatusID_Tra						VARCHAR(50)				DECLARE @NetTotalBeforeDiscount_Tra				DECIMAL(18,6)
	DECLARE @TotalDiscount_Tra							DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount_Tra				DECIMAL(18,6)
	DECLARE @TaxAmount_Tra								DECIMAL(18,6)			DECLARE @NetTotalAfterTax_Tra					DECIMAL(18,6)
	DECLARE	@Remaining_Tra								DECIMAL(18,6)			DECLARE @MainCurrencyAmount_Tra					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount_Tra		DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax_Tra		DECIMAL(18,6)
	DECLARE @MainCurrencyTaxAmount_Tra					DECIMAL(18,6)			DECLARE @Settled_Tra							DECIMAL(18,6)
	DECLARE @DiscountPercentage_Tra						DECIMAL(18,6)			DECLARE @StartDate_Tra							DATETIME
	DECLARE @EndDate_Tra								DATETIME				DECLARE @TrainingTypeID							INT
	DECLARE @TrainingPrice								DECIMAL(18,6)			DECLARE @ClaimedAmount							DECIMAL(18,6)
	DECLARE @FeesAmount									DECIMAL(18,6)			DECLARE @TrainingProgrammeID					INT

	DECLARE @BookingStatusID							VARCHAR(50)				DECLARE @BookingID								INT

	DECLARE	@ReceiptCurrencyID							VARCHAR(4)				DECLARE @ReceiptExchangeRate					DECIMAL(18,6)
	DECLARE @ReceiptAmount_T							DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount_T			DECIMAL(18,6)
	DECLARE @ReceiptAmount_Temp							DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount_Temp			DECIMAL(18,6)

	DECLARE @NetTotalAfterTax							DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @NetTotalBeforeTax							DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalBeforeTax			DECIMAL(18,6)

	DECLARE @TotalReceiptAmount							DECIMAL(18,6)			DECLARE @TotalMainCurrencyReceiptAmount			DECIMAL(18,6)

	DECLARE @LedgerAccountID_OUT						INT						DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE @AccountID									INT						DECLARE @FeesAccountID							INT

	DECLARE @Remaining_PS								DECIMAL(18,6)			DECLARE @MainCurrencyRemaining_PS				DECIMAL(18,6)

	DECLARE @VoucherID									VARCHAR(50)				DECLARE @DescriptionAr_Trans					NVARCHAR(250)
	DECLARE @DescriptionEn_Trans						VARCHAR(250)			DECLARE @ID_Journal_Trans						INT	
	DECLARE @ID_Journal									INT						DECLARE @ID_Journal_Trans_Cust					INT
	DECLARE @JournalNameID								INT						

	DECLARE @ReceiptCompanyID							INT
	DECLARE @ReferenceDocument							VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE	@Createduser								VARCHAR(50)				DECLARE @CreatedDate							DATE
	DECLARE @ReferenceTableName							VARCHAR(50)				DECLARE @ReferenceTableRecordID					INT

	DECLARE	@CustCustInvoiceDueDate						DATE					DECLARE @CashierStatusID						VARCHAR(50)
	DECLARE @ReceiptTransID								INT		

	DECLARE @ReferenceRecordTypeID						VARCHAR(50)				DECLARE @ReferenceRecordPackageID				INT
	DECLARE @InvoiceTransType							VARCHAR(50)				DECLARE @ReceiptAmount_Trans					DECIMAL(18,6)
	DECLARE @CashierMangaedByUser						INT						DECLARE @InvoiceReceiptAmount_Trans				DECIMAL(18,6)
	DECLARE @CashierEmpID								INT	
	DECLARE @SalesInvoiceNoSeqID						INT						DECLARE @ReferenceID							INT
	DECLARE @FeesAmountBeforeTax						DECIMAL(18,6)			DECLARE @ReferenceFeesRemaining					DECIMAL(18,6)
	DECLARE @MainCurrencyFeesAmountBeforeTax			DECIMAL(18,6)			DECLARE @MainCurrencyReferenceFeesRemaining		DECIMAL(18,6)
	DECLARE @InvoiceTransID								INT						DECLARE @RemainingFeesAmount					DECIMAL(18,6)

	DECLARE @FeesAmountBeforeTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyFeesAmountBeforeTax_T		DECIMAL(18,6)
	DECLARE @NetTotalBeforeTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalBeforeTax_T		DECIMAL(18,6)

	DECLARE @FeesAmountAfterTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyFeesAmountAfterTax_T		DECIMAL(18,6)
	DECLARE @NetTotalAfterTax_T							DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax_T			DECIMAL(18,6)

	DECLARE @TransDate_B								DATETIME
	DECLARE @NumberOfSessions							INT						DECLARE @PackageID								INT
	DECLARE @FromTime									DATETIME				DECLARE @ToTime									DATETIME
	DECLARE @DescriptionEn_B							VARCHAR(250)			DECLARE @DescriptionAr_B						NVARCHAR(250)	
	DECLARE @StartDate									DATETIME				DECLARE @EndDate								DATETIME	

	DECLARE @Remaining									DECIMAL(18,6)			DECLARE @Customers								NVARCHAR(MAX)

	DECLARE @ReferenceRecordTableName					VARCHAR(50)				DECLARE @Settled								DECIMAL(18,6)
	DECLARE @SecretCode									VARCHAR(50)				DECLARE @SentSMSCode							VARCHAR(50)
	DECLARE @ScheduleID									INT						DECLARE @ScheduleRemaining						DECIMAL(18,6)
	DECLARE @ScheduleMainCurrencyRemaining				DECIMAL(18,6)			DECLARE @ReferenceFeesAmount					DECIMAL(18,6)
	DECLARE @GracePeriodToPay							INT						DECLARE @ToDate									DATE
	DECLARE @FromDate									DATE					DECLARE @ToDate_Pay								DATE
	DECLARE @Seq										INT						DECLARE	@DifferenceDays							INT
	DECLARE @EnforceInvoiceSecretCode					BIT						DECLARE @MainCurrencyReferenceFeesAmount		DECIMAL(18,6)
	DECLARE @TaxAmount									DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount					DECIMAL(18,6)

	DECLARE @JournalTypeID								VARCHAR(50)				DECLARE @JournalDate							DATE
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)			DECLARE @ActualFreezingDays						INT
	DECLARE @TotalRevenueAmount							DECIMAL(18,6)			DECLARE @RevenueAmountPerDay					DECIMAL(18,6)
	DECLARE @MainCurrencyRevenueAmountPerDay			DECIMAL(18,6)			DECLARE @GymsubscriptionID						INT

	DECLARE @TransCount									INT						DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@TransCode					= TransCode							, @InvoiceNo						= InvoiceNo							,
			@TransStatusID				= TransStatusID						, @TransDate						= TransDate							, 
			@CustID						= CustID							, @VoucherID						= LedgerVoucherID					,
			@DescriptionEn				= DescriptionEn						, @DescriptionAr					= DescriptionAr						, 
			@CurrencyID					= CurrencyID						, @ReceiptMethodID					= ReceiptMethodID					,
			@ReceiptTypeID				= ReceiptTypeID						,
			@ReceiptMethodTypeID		= ReceiptMethodTypeID				, @ReceiptAccountID					= ReceiptAccountID					,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID				, @ReceiptAccountCode				= ReceiptAccountCode				,
			@CouponID					= CouponID							,
			@ExchangeRate				= ISNULL(ExchangeRate , 0)			, @MainCurrencyID					= MainCurrencyID					,
			@ReceiptAmount				= ISNULL(ReceiptAmount , 0)			, @MainCurrencyReceiptAmount		= MainCurrencyReceiptAmount			, 
			@CustPostingProfileID		= CustPostingProfileID				, @ReceiptCurrencyID				= ReceiptCurrencyID					,
			@ReceiptExchangeRate		= ISNULL(ReceiptExchangeRate , 0)	, @SecretCode						= SecretCode						,
			@NetTotalBeforeTax			= NetTotalBeforeTax					, @MainCurrencyNetTotalBeforeTax	= MainCurrencyNetTotalBeforeTax		,
			@NetTotalAfterTax			= NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax
		FROM GymInvoices
	WHERE ID = @ID

	IF @TransStatusID  = 'Requested'
	BEGIN
		
		-- ### ### ###	Validation ### ### ### -- START
		BEGIN
			
			IF @CustPostingProfileID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Customer Posting Profile is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل العميل غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM GymInvoiceTrans
			WHERE InvoiceID = @ID
			
			IF ISNULL(@TransCount , 0) = 0
			BEGIN

				SET @ErrorMessage = 'There is no records in invoice trans'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'لاتوجد حركات للفاتورة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		-- ### ### ###	Validation	### ### --End

		-- ### ### ###	OTP Validation ### ### ### -- START
		SELECT  @EnforceInvoiceSecretCode = ISNULL(EnforceInvoiceSecretCode , 0 )	,
				@JournalNameID				= SubscriptionJournalNameID				,
				@SalesInvoiceNoSeqID		= SalesInvoiceNoSeqID
			FROM GymParameter 
		WHERE ID = 1 
		
		IF @EnforceInvoiceSecretCode = 1 
		BEGIN

			IF @SecretCode IS NOT NULL 
			BEGIN 

				SELECT @SentSMSCode = SentSMSCode 
					FROM SysOtpLogs
				WHERE ReferenceTableName	= 'GymInvoices'
				AND ReferenceRecordID		= @ID 
				AND ReferenceUserID			= @CustID

				IF @SentSMSCode <> @SecretCode 
				BEGIN

					SET @ErrorMessage = 'The secret code entered and the secret code sent to the customer do not match '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الرمز السري الذي تم إدخاله والرمز السري المرسل للعميل غير متطابقين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE 
			BEGIN

				IF @SecretCode IS  NULL
				BEGIN

					SET @ErrorMessage = 'As the invoice secret code is enforced, you should send the secret code
											 to the customer by click (send secret code ) then entered it '

					IF @LanguageID = 2
						SET @ErrorMessage = 'بما ان تم فرض الرمز السري للفاتورة 
											، يجب عليك إرسال الرمز السري إلى العميل بالنقر فوق (إرسال الرمز السري) ثم إدخاله'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

		END

		-- ### ### ###	OTP Validation ### ### ### -- END

		--### ### ### CREATE JOURNAL	### ### ### START
		BEGIN
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @MainCurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note						= '-'
			SET @ReferenceDate				= NULL
			SET @ReferenceDocument			= NULL
			SET @CreatedDate				= GETDATE()
			SET @CreatedUser				= @UserID
			SET @ReferenceTableName			= 'GymInvoices'
			SET @ReferenceTableRecordID		= @ID

			IF @SalesInvoiceNoSeqID IS NOT NULL
				AND LTRIM(RTRIM(ISNULL(@InvoiceNo , ''))) = ''
			BEGIN
			
				EXECUTE SysSequences_GenerateSequence_NEW	@SalesInvoiceNoSeqID		, @TransDate				,
															NULL						, NULL						,
															NULL						, NULL						,
															NULL						, NULL						,
															NULL						, NULL						,
															@ReferenceTableName			, @ReferenceTableRecordID	,
															@InvoiceNo			OUTPUT	, 1							,
															@CompanyID					, @ErrorMessage		OUTPUT

			END

			IF @ID_Journal IS NULL
			BEGIN

				IF @JournalNameID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Journal name ID is NULL'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID = @InvoiceNo

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @TransDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionEn		, @DescriptionAr			, @MainCurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID		,
														@Note				, @ErrorMessage OUTPUT
			
			END
			ELSE
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @TransDate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END
		-- ### ### ### CREATE JOURNAL ### ### ### END

		 --### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --Start
		BEGIN

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Customer'						, @CustID								,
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
																''								,
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																@CompanyID						, @UserID								,
																@LanguageID						, @ErrorMessage					OUTPUT

			SET @ID_Journal_Trans_Cust = @ID_Journal_Trans

			EXECUTE AccountJournalTransDetails_CreateAutomatic	0									, @ID_Journal							,
																@NetTotalAfterTax					, 0										,
																@MainCurrencyNetTotalAfterTax		, 0										,
																@CurrencyID							, @ExchangeRate							,
																@ID_Journal_Trans_Cust				,
																@ReferenceTableName					, @ReferenceTableRecordID				,
																'Journal Trans'						, @ID_Journal_Trans_Cust				,
																NULL								,
																0									, ''									,
																0									, NULL									,
																@CustCustInvoiceDueDate				,
																0									, @CompanyID							,
																@UserID								, @LanguageID

		END
		 --### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --END

		 --### ### ### Receipts  ### ### ### Start
		BEGIN
			
			SET @ReceiptCompanyID = @CompanyID

			SET @TransCount	= 0

			SELECT @TransCount	= COUNT(ID)
				FROM GymInvoiceReceiptTrans
			WHERE InvoiceID = @ID

			IF ISNULL(@TransCount , 0) = 0
			AND (@ReceiptMethodID			IS NOT NULL
				OR @ReceiptMethodTypeID		IS NOT NULL
				OR @ReceiptAccountTypeID	IS NOT NULL
				OR @ReceiptAccountCode		IS NOT NULL
				OR @ReceiptAccountID		IS NOT NULL
				OR @ReceiptAmount			> 0			)
			BEGIN
				
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Customer'						, @CustID								, 
																	0								, @ReceiptAmount						, 
																	0								, @MainCurrencyReceiptAmount			, 
																	@ReceiptCurrencyID				, @ReceiptExchangeRate					,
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

				EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal					,
																	0								, @ReceiptAmount				,
																	0								, @MainCurrencyReceiptAmount	,
																	@ReceiptCurrencyID				, @ReceiptExchangeRate			,
																	@ID_Journal_Trans				, 								
																	@ReferenceTableName				, @ReferenceTableRecordID		,
																	'Journal Trans'					, @ID_Journal_Trans				,
																	@ID_Journal_Trans_Cust			,
																	0								, ''							,
																	0								, NULL							,
																	@CustCustInvoiceDueDate			,
																	0								, @CompanyID					,
																	@UserID							, @LanguageID

				EXECUTE CashReceiptMethods_FinalApproveAutomatic	@ID_Journal						, @VoucherID							,
																	@TransDate						, @ID_Journal_Trans				OUTPUT	,
																	@TransCode						,
																	@ReceiptTypeID					,
																	@ReceiptMethodID				, @ReceiptMethodTypeID					,
																	@ReceiptAccountTypeID			, @ReceiptAccountCode					,
																	@ReceiptAccountID				,
																	@ReceiptAmount					, @MainCurrencyReceiptAmount			,
																	@CurrencyID						, @ExchangeRate							,
																	@ReceiptAccountTypeID			, @ReceiptAccountCode					,
																	@ReceiptAccountID				, 
																	NULL							, NULL									,
																	NULL							, NULL									,
																	@CouponID						, NULL									,
																	@DescriptionEn					, @DescriptionAr						,
																	NULL 							,
																	0								, NULL									,
																	NULL							, NULL									,
																	NULL							, NULL									,
																	NULL							, NULL									,
																	'GymInvoices'					, @ID									,
																	NULL							,
																	'GymInvoices'					, @ID									,
																	NULL							,
																	@ReferenceTableName				, @ReferenceTableRecordID				,
																	NULL							, NULL									,
																	@ReceiptCompanyID		OUTPUT	, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT
												
			END

			IF ISNULL(@TransCount , 0) > 0
			BEGIN
				
				IF	@ReceiptMethodID			IS NOT NULL 
					OR	@ReceiptMethodTypeID	IS NOT NULL
					OR	@ReceiptAccountTypeID	IS NOT NULL
					OR	@ReceiptAccountCode		IS NOT NULL
					OR	@ReceiptAccountID		IS NOT NULL
				BEGIN
					
					SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
					
					IF @LanguageID = 2
						SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				SET @TransCount	= 0

				SELECT @TransCount	= COUNT(ReceiptCurrencyID)
					FROM GymInvoiceReceiptTrans
				WHERE InvoiceID			= @ID
				  AND ReceiptCurrencyID <> @CurrencyID

				IF ISNULL(@TransCount, 0) > 0
				BEGIN

					SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

					IF @LanguageID = 2
						SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT	@TotalReceiptAmount				= SUM(ISNULL(ReceiptAmount,0))					,
						@TotalMainCurrencyReceiptAmount	= SUM(ISNULL(MainCurrencyReceiptAmount , 0))
					FROM GymInvoiceReceiptTrans
				WHERE InvoiceID = @ID

				IF @TotalReceiptAmount <> @NetTotalAfterTax
				BEGIN

					SET @ErrorMessage = 'Receipt amount should be equal Net Total After Tax'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @TotalMainCurrencyReceiptAmount <> @MainCurrencyNetTotalAfterTax
				BEGIN

					SET @ErrorMessage = 'Main Currency Receipt amount should be equal Main Currency Net Total After Tax'
				
					IF @LanguageID = 2
						SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Customer'						, @CustID								, 
																	0								, @TotalReceiptAmount					,
																	0								, @TotalMainCurrencyReceiptAmount		, 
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

				EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal						,
																	0								, @TotalReceiptAmount				,
																	0								, @TotalMainCurrencyReceiptAmount	,
																	@ReceiptCurrencyID				, @ReceiptExchangeRate				,
																	@ID_Journal_Trans				, 								
																	@ReferenceTableName				, @ReferenceTableRecordID			,
																	'Journal Trans'					, @ID_Journal_Trans					,
																	@ID_Journal_Trans_Cust			,
																	0								, ''								,
																	0								, NULL								,
																	@CustCustInvoiceDueDate			,
																	0								, @CompanyID						,
																	@UserID							, @LanguageID

				DECLARE GymInvoiceReceiptTrans CURSOR FOR
					SELECT	ID						, ReceiptMethodID			, ReceiptMethodTypeID	,
							ReceiptAccountTypeID	, ReceiptAccountCode		, ReceiptAccountID		, 
							ReceiptAmount			, MainCurrencyReceiptAmount	, CouponID				,
							ReceiptCurrencyID		, ReceiptExchangeRate		, ReceiptTypeID
						FROM GymInvoiceReceiptTrans
							WHERE InvoiceID = @ID

				OPEN GymInvoiceReceiptTrans

				FETCH NEXT FROM GymInvoiceReceiptTrans INTO	@ReceiptTransID			, @ReceiptMethodID				, @ReceiptMethodTypeID	,
															@ReceiptAccountTypeID	, @ReceiptAccountCode			, @ReceiptAccountID		,
															@ReceiptAmount_T		, @MainCurrencyReceiptAmount_T	, @CouponID				,
															@ReceiptCurrencyID		, @ReceiptExchangeRate			, @ReceiptTypeID

				WHILE @@FETCH_STATUS = 0
				BEGIN
					
					SET @ReferenceTableName		= 'GymInvoiceReceiptTrans'
					SET @ReferenceTableRecordID	= @ReceiptTransID

					SET @DescriptionEn_Trans	= 'Receipt from customer : '		+ @TransCode	+ ', In : '		+
														CONVERT( VARCHAR(30) , @TransDate)
					SET @DescriptionAr_Trans	= 'الاستلام من العميل : '		+ @TransCode	+ ', بتاريخ : '	+ 
												CONVERT( VARCHAR(30) , @TransDate)

					IF ISNULL(@ReceiptAmount_T , 0) <= 0
					BEGIN
			
						SET @ErrorMessage = 'Receipt amount is zero'
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF ISNULL(@MainCurrencyReceiptAmount_T , 0) <= 0
					BEGIN
			
						SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE CashReceiptMethods_FinalApproveAutomatic	@ID_Journal						, @VoucherID							,
																		@TransDate						, @ID_Journal_Trans				OUTPUT	,
																		@TransCode						,
																		@ReceiptTypeID					,
																		@ReceiptMethodID				, @ReceiptMethodTypeID					,
																		@ReceiptAccountTypeID			, @ReceiptAccountCode					,
																		@ReceiptAccountID				,
																		@ReceiptAmount_T				, @MainCurrencyReceiptAmount_T			,
																		@ReceiptCurrencyID				, @ReceiptExchangeRate					,
																		@ReceiptAccountTypeID			, @ReceiptAccountCode					,
																		@ReceiptAccountID				, 
																		NULL							, NULL									,
																		NULL							, NULL									,
																		@CouponID						, NULL									,
																		@DescriptionEn_Trans			, @DescriptionAr_Trans					,
																		NULL 							, 
																		0								, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		'GymInvoices'					, @ID									,
																		@ReceiptTransID					,
																		'GymInvoices'					, @ID									,
																		@ReceiptTransID					,
																		@ReferenceTableName				, @ReferenceTableRecordID				,
																		NULL							, NULL									,
																		@ReceiptCompanyID		OUTPUT	, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT
																		
					FETCH NEXT FROM GymInvoiceReceiptTrans INTO	@ReceiptTransID			, @ReceiptMethodID				, @ReceiptMethodTypeID	,
																@ReceiptAccountTypeID	, @ReceiptAccountCode			, @ReceiptAccountID		,
																@ReceiptAmount_T		, @MainCurrencyReceiptAmount_T	, @CouponID				,
																@ReceiptCurrencyID		, @ReceiptExchangeRate			, @ReceiptTypeID

				END

				CLOSE GymInvoiceReceiptTrans   
				DEALLOCATE GymInvoiceReceiptTrans

			END

		END
		--### ### ### Receipts  ### ### ### END

		SET @ReferenceTableName = 'GymInvoiceTrans'

		DECLARE InvoiceTrans CURSOR FOR
			SELECT	ID					, ReferenceRecordTypeID				, ReferenceRecordTableName	,
					FeesAmountBeforeTax , MainCurrencyFeesAmountBeforeTax	, ReferenceRecordPackageID	,
					NetTotalBeforeTax	, MainCurrencyNetTotalBeforeTax
				FROM GymInvoiceTrans
					WHERE InvoiceID = @ID

		OPEN InvoiceTrans
			FETCH NEXT FROM InvoiceTrans INTO	@InvoiceTransID			, @ReferenceRecordTypeID				, @ReferenceRecordTableName	,
												@FeesAmountBeforeTax_T	, @MainCurrencyFeesAmountBeforeTax_T	, @ReferenceRecordPackageID	,
												@NetTotalBeforeTax_T	, @MainCurrencyNetTotalBeforeTax_T

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ReferenceTableRecordID	= @InvoiceTransID
			
			IF @ReferenceRecordTypeID = 'Subscription'
			BEGIN
			
				IF @ReferenceRecordTableName = 'GymSubscription'
				BEGIN

					SELECT	@AccountID		= PrepaidRevenueSubscriptionLedgerAccountID	,
							@FeesAccountID	= SubscriptionFeesAccountID
						FROM GymParameter
					WHERE ID = 1

				END

			END
			
			ELSE IF @ReferenceRecordTypeID = 'Subscription Journals'
			BEGIN
			
				IF @ReferenceRecordTableName = 'GymSubscriptionJournals'
				BEGIN
				
					SELECT @AccountID = LedgerAccountID
						FROM GymFreezingPackages
					WHERE ID = @ReferenceRecordPackageID

				END

			END

			ELSE IF @ReferenceRecordTypeID = 'Training'
			BEGIN

				SELECT	@AccountID		= PrepaidRevenueTrainingLedgerAccountID	,
						@FeesAccountID	= TrainingFeesAccountID
					FROM GymParameter
				WHERE ID = 1

			END

			ELSE IF @ReferenceRecordTypeID = 'Booking'
			BEGIN

				SELECT	@AccountID		= PrepaidRevenueBookingLedgerAccountID
					FROM GymParameter
				WHERE ID = 1

			END

			IF @FeesAmountBeforeTax_T > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @FeesAccountID						,
																	0								, @FeesAmountBeforeTax_T				,
																	0								, @MainCurrencyFeesAmountBeforeTax_T	,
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

			IF @NetTotalBeforeTax_T > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @AccountID							,
																	0								, @NetTotalBeforeTax_T					,
																	0								, @MainCurrencyNetTotalBeforeTax_T		,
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

			FETCH NEXT FROM InvoiceTrans INTO	@InvoiceTransID			, @ReferenceRecordTypeID				, @ReferenceRecordTableName	,
												@FeesAmountBeforeTax_T	, @MainCurrencyFeesAmountBeforeTax_T	, @ReferenceRecordPackageID	,
												@NetTotalBeforeTax_T	, @MainCurrencyNetTotalBeforeTax_T

		END

		CLOSE InvoiceTrans
		DEALLOCATE InvoiceTrans

		SET @ReferenceTableName		= 'GymInvoiceTrans'

		DECLARE GymInvoiceTrans CURSOR FOR
			SELECT	ID									, ReferenceRecordTypeID							,
					ReferenceRecordTableName			, ReferenceRecordTableRecordID					,
					ISNULL(NetTotalAfterTax		, 0)	, ISNULL(MainCurrencyNetTotalAfterTax	, 0)	,
					ISNULL(FeesAmountAfterTax	, 0)	, ISNULL(MainCurrencyFeesAmountAfterTax	, 0)	,
					TaxAmount							, MainCurrencyTaxAmount
				FROM GymInvoiceTrans
					WHERE InvoiceID	= @ID

		OPEN GymInvoiceTrans

		FETCH NEXT FROM GymInvoiceTrans INTO	@InvoiceTransID				, @InvoiceTransType					,
												@ReferenceRecordTableName	, @ReferenceID						,
												@NetTotalAfterTax_T			, @MainCurrencyNetTotalAfterTax_T	,
												@FeesAmountAfterTax_T		, @MainCurrencyFeesAmountAfterTax_T	,
												@TaxAmount					, @MainCurrencyTaxAmount

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ReferenceTableRecordID	= @InvoiceTransID

			IF @InvoiceTransType = 'Subscription'
			BEGIN

				IF @ReferenceRecordTableName = 'GymSubscription'
				BEGIN

					UPDATE GymSubscription
						SET Settled							= ISNULL(Settled, 0)							+ @NetTotalAfterTax_T				,
							Remaining						= ISNULL(Remaining, 0)							- @NetTotalAfterTax_T				,
							MainCurrencySettled				= ISNULL(MainCurrencySettled, 0)				+ @MainCurrencyNetTotalAfterTax_T	,
							MainCurrencyRemaining			= ISNULL(MainCurrencyRemaining, 0)				- @MainCurrencyNetTotalAfterTax_T	,
							SettledFeesAmount				= ISNULL(SettledFeesAmount, 0)					+ @FeesAmountAfterTax_T				,
							RemainingFeesAmount				= ISNULL(RemainingFeesAmount, 0)				- @FeesAmountAfterTax_T				,
							MainCurrencySettledFeesAmount	= ISNULL(MainCurrencySettledFeesAmount, 0)		+ @MainCurrencyFeesAmountAfterTax_T	,
							MainCurrencyRemainingFeesAmount	= ISNULL(MainCurrencyRemainingFeesAmount, 0)	- @MainCurrencyFeesAmountAfterTax_T
					WHERE ID = @ReferenceID

					SELECT	@SubscriptionStatusID_Sub		= SubscriptionStatusID		,  	 
							@StartDate_Sub					= StartDate					, @EndDate_Sub								= ISNULL(ExtendedEndDate,EndDate)	,	
							@SubscriptionTypeID_Sub			= SubscriptionTypeID		,
							@NetTotalBeforeDiscount_Sub		= NetTotalBeforeDiscount	, @NetTotalAfterTax_Sub						= NetTotalAfterTax					, 
							@Settled_Sub					= Settled					, @Remaining_Sub							= Remaining							,
							@TotalDiscount_Sub				= TotalDiscount				,
							@NetTotalAfterDiscount_Sub		= NetTotalAfterDiscount		, @TaxAmount_Sub							= TaxAmount							,
							@MainCurrencyAmount_Sub			= MainCurrencyAmount		, @MainCurrencyNetTotalAfterDiscount_Sub	= MainCurrencyNetTotalAfterDiscount	,
							@MainCurrencyTaxAmount_Sub		= MainCurrencyTaxAmount		, @RemainingFeesAmount						= RemainingFeesAmount				, 
							@DiscountPercentage_Sub			= DiscountPercentage
						FROM GymSubscription
					WHERE ID = @ReferenceID

					IF @SubscriptionStatusID_Sub = 'Approved'
					BEGIN

						IF ISNULL(@RemainingFeesAmount,0)	= 0
						AND ISNULL(@Remaining_Sub,0)		= 0
						BEGIN

							SELECT @SubscriptionLogID = MAX(ID)
								FROM GymSubscriptionLogs
							WHERE GymSubscriptionID = @ReferenceID

							IF @SubscriptionLogID IS NOT NULL
							BEGIN
							--MULTI PAYMENT SCHEDULE
								SELECT @SubscriptionActionID = SubscriptionActionID
									FROM GymSubscriptionLogs
								WHERE GymSubscriptionID = @ReferenceID
								  AND ID				= @SubscriptionLogID

								IF @SubscriptionActionID = 'Renewed'
								BEGIN

									UPDATE GymSubscription
										SET SubscriptionStatusID = 'Renew'
									WHERE ID = @ReferenceID

								END
							
								ELSE
								BEGIN
								--MULTI PAYMENT SCHEDULE
									UPDATE GymSubscription
										SET SubscriptionStatusID	= 'Active'	,
											LastUpdatedDate			= GETDATE()
									WHERE ID = @ReferenceID

								END

							END
							
							ELSE
							BEGIN
							--MULTI PAYMENT SCHEDULE
								UPDATE GymSubscription
									SET SubscriptionStatusID	= 'Active'	,
										LastUpdatedDate			= GETDATE()
								WHERE ID = @ReferenceID

							END

						END
					
						EXECUTE GymSubscription_LogAutomatic @CustID							, @ReferenceID								,
																@TransDate						, 'Active'									,
																@DescriptionEn					, @DescriptionAr							,
																NULL							, NULL										,
																@SubscriptionTypeID_Sub			, NULL										,
																@NetTotalAfterTax_Sub			, @StartDate_Sub							,
																@EndDate_Sub					, NULL										,
																NULL							, NULL										,
																@ErrorMessage	OUTPUT			, @LanguageID								,
																@ReferenceTableName				, @ReferenceTableRecordID					,
																@CreatedUser					, @CreatedDate								,
																@CompanyID						, @Note										,
																NULL							, NULL										,
																'Paid'							, NULL										,
																NULL							, @MenuID									,
																NULL							, @CurrencyID								,
																@NetTotalBeforeDiscount_Sub		, @TotalDiscount_Sub						,
																@NetTotalAfterDiscount_Sub		, @TaxAmount_Sub							,
																@NetTotalAfterTax				, @Remaining_Sub							,
																@MainCurrencyAmount_Sub			, @MainCurrencyNetTotalAfterDiscount_Sub	,
																@MainCurrencyNetTotalAfterTax	, @MainCurrencyTaxAmount_Sub				,
																@MainCurrencyID					, @Settled_Sub								,
																@ExchangeRate					, @DiscountPercentage_Sub					,
																NULL							, NULL

					END

					ELSE IF @SubscriptionStatusID_Sub IN ( 'Active' , 'Freezed' )
					BEGIN
					--MULTI PAYMENT SCHEDULE
						EXECUTE GymSubscription_LogAutomatic	@CustID							, @ReferenceID								,
																@TransDate						, 'Active'									,
																@DescriptionEn					, @DescriptionAr							,
																NULL							, NULL										,
																@SubscriptionTypeID_Sub			, NULL										,
																@NetTotalAfterTax_Sub			, @StartDate_Sub							,
																@EndDate_Sub					, @NetTotalAfterTax_T						,
																NULL							, NULL										,
																@ErrorMessage	OUTPUT			, @LanguageID								,
																@ReferenceTableName				, @ReferenceTableRecordID					,
																@CreatedUser					, @CreatedDate								,
																@CompanyID						, @Note										,
																NULL							, NULL										,
																'Paid'							, NULL										,
																NULL							, @MenuID									,
																NULL							, @CurrencyID								,
																@NetTotalBeforeDiscount_Sub		, @TotalDiscount_Sub						,
																@NetTotalAfterDiscount_Sub		, @TaxAmount_Sub							,
																@NetTotalAfterTax				, @Remaining_PS								,
																@MainCurrencyAmount_Sub			, @MainCurrencyNetTotalAfterDiscount_Sub	,
																@MainCurrencyNetTotalAfterTax	, NULL										,
																@MainCurrencyID					, @Settled_Sub								,
																@ExchangeRate					, @DiscountPercentage_Sub					,
																NULL							, NULL

					END

					SET @Remaining_PS				= 0
					SET @MainCurrencyRemaining_PS	= 0

					SELECT	@Remaining_PS				= SUM(Remaining)				,
							@MainCurrencyRemaining_PS	= SUM(MainCurrencyRemaining)
						FROM GymSubscriptionPaymentSchedule
					WHERE GymSubscriptionID = @ReferenceID
					  AND SubscriptionPaymentScheduleStatusID = 'Active'

					IF @Remaining_PS >= @NetTotalAfterTax_T
					BEGIN
					
						SET @ReceiptAmount_Temp				= @NetTotalAfterTax_T
						SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyNetTotalAfterTax_T

						DECLARE GymSubscriptionPaymentSchedule CURSOR FOR
							SELECT	ID						, Seq		, Remaining	, 
									MainCurrencyRemaining	, FromDate	, ToDate
								FROM GymSubscriptionPaymentSchedule
									WHERE GymSubscriptionID			= @ReferenceID
									  AND ISNULL(Remaining , 0)		> 0
									  AND PaymentSchedualeStatusID	IN ( 'Created' , 'Partially Paid' )
										ORDER BY Seq

						OPEN GymSubscriptionPaymentSchedule
						FETCH NEXT FROM GymSubscriptionPaymentSchedule INTO @ScheduleID						, @Seq					, @ScheduleRemaining	, 
																			@ScheduleMainCurrencyRemaining	, @FromDate				, @ToDate

						WHILE @@FETCH_STATUS = 0
						BEGIN

								IF @ReceiptAmount_Temp > 0
								BEGIN

									IF @ReceiptAmount_Temp >= @ScheduleRemaining
									BEGIN

										UPDATE GymSubscriptionPaymentSchedule
											SET PaymentSchedualeStatusID	= 'Fully Paid'														,
												Settled						= ISNULL(Settled, 0) + @ScheduleRemaining							,
												Remaining					= 0																	,
												MainCurrencySettled			= ISNULL(MainCurrencySettled, 0) + @ScheduleMainCurrencyRemaining	,
												MainCurrencyRemaining		= 0
										WHERE GymSubscriptionID	= @ReferenceID
										  AND ID				= @ScheduleID

										SET @ReceiptAmount_Temp				= @ReceiptAmount_Temp				- @ScheduleRemaining
										SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyReceiptAmount_Temp	- @ScheduleMainCurrencyRemaining

										IF @SubscriptionStatusID_Sub IN ( 'Approved' , 'Active' , 'Freezed' , 'InActive' )
										BEGIN
								
											UPDATE GymSubscription
												SET SubscriptionStatusID	= 'Active'	,
													EndDate					= @ToDate	,
													LastUpdatedDate			= GETDATE()
											WHERE ID = @ReferenceID

										END

									END

									ELSE IF @ReceiptAmount_Temp < @ScheduleRemaining
									BEGIN
							
										UPDATE GymSubscriptionPaymentSchedule
											SET PaymentSchedualeStatusID	= 'Partially Paid'														,
												Settled						= ISNULL(Settled				, 0) + @ReceiptAmount_Temp				,
												Remaining					= ISNULL(Remaining				, 0) - @ReceiptAmount_Temp				,
												MainCurrencySettled			= ISNULL(MainCurrencySettled	, 0) + @MainCurrencyReceiptAmount_Temp	,
												MainCurrencyRemaining		= ISNULL(MainCurrencyRemaining	, 0) - @MainCurrencyReceiptAmount_Temp
										WHERE GymSubscriptionID	= @ReferenceID
										  AND ID				= @ScheduleID

										SET @ReceiptAmount_Temp				= 0
										SET @MainCurrencyReceiptAmount_Temp	= 0

									END

								END

							FETCH NEXT FROM GymSubscriptionPaymentSchedule INTO @ScheduleID						, @Seq					, @ScheduleRemaining	, 
																				@ScheduleMainCurrencyRemaining	, @FromDate				, @ToDate

						END

						CLOSE GymSubscriptionPaymentSchedule
						DEALLOCATE GymSubscriptionPaymentSchedule

					END

					ELSE
					BEGIN

						SET @ErrorMessage = 'There are transactions receipt amount is more than the amount should be requested : ' + 
												CONVERT(VARCHAR(10),@ReferenceID)
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'يوجد حركات المبلغ المحصل من العميل اكثر من المبلغ الواجب تحصيله : ' + 
												CONVERT(VARCHAR(10),@ReferenceID)

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

			END
			
			ELSE IF @InvoiceTransType = 'Subscription Journals'
			BEGIN

				SELECT	@JournalTypeID				= JournalTypeID				,
						@JournalDate				= JournalDate				,
						@EndDate					= SJ.EndDate				,
						@GymsubscriptionID			= GymSubscriptionID			,
						@NetTotalAfterDiscount		= SJ.NetTotalAfterDiscount	,
						@NetTotalAfterDiscount_Sub	= S.NetTotalAfterDiscount	,
						@ActualFreezingDays			= ActualFreezingDays		,
						@TotalRevenueAmount			= TotalRevenueAmount
					FROM GymSubscriptionJournals	SJ
					INNER JOIN GymSubscription		S	ON S.ID = SJ.GymSubscriptionID
				WHERE SJ.ID = @ReferenceID

				IF @JournalTypeID = 'FDSales'
				BEGIN

					UPDATE GymSubscriptionFreezingPackages
						SET Settled					= ISNULL(Settled, 0)							+ @NetTotalAfterTax_T				,
							Remaining				= ISNULL(Remaining, 0)							- @NetTotalAfterTax_T				,
							MainCurrencySettled		= ISNULL(MainCurrencySettled, 0)				+ @MainCurrencyNetTotalAfterTax_T	,
							MainCurrencyRemaining	= ISNULL(MainCurrencyRemaining, 0)				- @MainCurrencyNetTotalAfterTax_T
					WHERE CustID					= @CustID
						AND ReferenceTableName		= 'GymSubscriptionJournals'
						AND ReferenceTableRecordID	= @ReferenceID

					SET @Remaining = 0

					SELECT @Remaining = Remaining
						FROM GymSubscriptionFreezingPackages
					WHERE CustID					= @CustID
						AND ReferenceTableName		= 'GymSubscriptionJournals'
						AND ReferenceTableRecordID	= @ReferenceID

					IF ISNULL(@Remaining,0) = 0
					BEGIN

						UPDATE GymSubscriptionFreezingPackages
							SET TransStatusID = 'Active'
						WHERE CustID					= @CustID
							AND ReferenceTableName		= 'GymSubscriptionJournals'
							AND ReferenceTableRecordID	= @ReferenceID

					END

				END

				ELSE
				IF @JournalTypeID = 'Upgrade'
				BEGIN

					SET @RevenueAmountPerDay				= ( ( @NetTotalAfterDiscount + @NetTotalAfterDiscount_Sub ) - @TotalRevenueAmount ) / 
																( DATEDIFF ( DAY , @JournalDate , DATEADD ( DAY , 1 , @EndDate ) ) - @ActualFreezingDays )

					SET @MainCurrencyRevenueAmountPerDay	= @RevenueAmountPerDay		* @ExchangeRate

					SET @RevenueAmountPerDay				= DBO.Currency_GetRoundedValue(@RevenueAmountPerDay					, @CurrencyID		, -1)
					SET @MainCurrencyRevenueAmountPerDay	= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmountPerDay		, @MainCurrencyID	, -1)

					UPDATE Gymsubscription
						SET EndDate							= @EndDate							,
							RevenueAmountPerDay				= @RevenueAmountPerDay				,
							MainCurrencyRevenueAmountPerDay	= @MainCurrencyRevenueAmountPerDay	,
							LastUpdatedDate					= GETDATE()
					WHERE ID = @GymsubscriptionID

				END

			END

			ELSE IF @InvoiceTransType = 'Training'
			BEGIN

				SELECT @TrainingProgrammeID = TrainingProgrammeID
					FROM GymTrainingRegistrations
				WHERE ID = @ReferenceID

				UPDATE GymTrainingRegistrations
					SET Settled							= ISNULL(Settled, 0)							+ @NetTotalAfterTax_T				,
						Remaining						= ISNULL(Remaining, 0)							- @NetTotalAfterTax_T				,
						MainCurrencySettled				= ISNULL(MainCurrencySettled, 0)				+ @MainCurrencyNetTotalAfterTax_T	,
						MainCurrencyRemaining			= ISNULL(MainCurrencyRemaining, 0)				- @MainCurrencyNetTotalAfterTax_T	,
						SettledFeesAmount				= ISNULL(SettledFeesAmount, 0)					+ @FeesAmountAfterTax_T				,
						RemainingFeesAmount				= ISNULL(RemainingFeesAmount, 0)				- @FeesAmountAfterTax_T				,
						MainCurrencySettledFeesAmount	= ISNULL(MainCurrencySettledFeesAmount, 0)		+ @MainCurrencyFeesAmountAfterTax_T	,
						MainCurrencyRemainingFeesAmount	= ISNULL(MainCurrencyRemainingFeesAmount, 0)	- @MainCurrencyFeesAmountAfterTax_T
				WHERE ID = @ReferenceID

				UPDATE GymTrainingProgrammes
					SET Settled					= ISNULL(Settled,0)					+ ( @NetTotalAfterTax_T				- @TaxAmount			 )	,
						Remaining				= ISNULL(Remaining,0)				- ( @NetTotalAfterTax_T				- @TaxAmount			 )	,
						MainCurrencySettled		= ISNULL(MainCurrencySettled,0)		+ ( @MainCurrencyNetTotalAfterTax_T	- @MainCurrencyTaxAmount )	,
						MainCurrencyRemaining	= ISNULL(MainCurrencyRemaining,0)	- ( @MainCurrencyNetTotalAfterTax_T	- @MainCurrencyTaxAmount )	
				WHERE ID = @TrainingProgrammeID

				SELECT	@TrainingStatusID_Tra	= TrainingRegistrationStatusID		, 
						@RemainingFeesAmount	= RemainingFeesAmount				,
						@Remaining				= Remaining
					FROM GymTrainingRegistrations
				WHERE ID = @ReferenceID

				IF @TrainingStatusID_Tra = 'Approved'
				BEGIN

					IF ISNULL(@RemainingFeesAmount,0)	= 0
					AND ISNULL(@Remaining,0)			= 0
					BEGIN

						UPDATE GymTrainingRegistrations
							SET TrainingRegistrationStatusID = 'Active'
						WHERE ID = @ReferenceID

					END

					--SELECT	@NetTotalBeforeDiscount_Tra				= NetTotalBeforeDiscount			,
					--		@TotalDiscount_Tra						= TotalDiscount						,
					--		@NetTotalAfterDiscount_Tra				= NetTotalAfterDiscount				,
					--		@TaxAmount_Tra							= TaxAmount							,
					--		@NetTotalAfterTax_Tra					= NetTotalAfterTax					,
					--		@Remaining_Tra							= Remaining							,
					--		@MainCurrencyAmount_Tra					= MainCurrencyAmount				,
					--		@MainCurrencyNetTotalAfterDiscount_Tra	= MainCurrencyNetTotalAfterDiscount	,
					--		@MainCurrencyNetTotalAfterTax_Tra		= MainCurrencyNetTotalAfterTax		,
					--		@MainCurrencyTaxAmount_Tra				= MainCurrencyTaxAmount				,
					--		@Settled_Tra							= Settled							,
					--		@DiscountPercentage_Tra					= DiscountPercentage				,
					--		@StartDate_Tra							= StartDate							,
					--		@EndDate_Tra							= EndDate							,
					--		@TrainingTypeID							= TrainingTypeID					,
					--		@TrainingPrice							= AMOUNT							,
					--		@FeesAmount								= ISNULL(FeesAmount,0)
					--	FROM GymTrainingRegistrations
					--WHERE ID = @ReferenceID
					
					--SET @Customers = CONVERT(NVARCHAR(MAX),@CustID)

					--EXECUTE GymTraining_LogAutomatic	@Customers							, NULL										,
					--									@ReferenceID						, @TrainingTypeID							,
					--									@TransDate							, 'Active'									,
					--									@DescriptionEn						, @DescriptionAr							,
					--									0									, 'Paid'									,
					--									@StartDate_Tra						, @EndDate_Tra								, 
					--									@ClaimedAmount						, @TrainingPrice							,
					--									@ErrorMessage			OUTPUT		, @LanguageID								,
					--									@ReferenceTableName					, @ReferenceTableRecordID					,
					--									@CreatedUser						, @CreatedDate								,
					--									@CompanyID							, @Note										,
					--									@FeesAmount							,
					--									0									, NULL										,
					--									@CurrencyID							, 
					--									@NetTotalBeforeDiscount_Tra			, @TotalDiscount_Tra						,
					--									@NetTotalAfterDiscount_Tra			, @TaxAmount_Tra							,
					--									@NetTotalAfterTax_Tra				, @Remaining_Tra							,
					--									@MainCurrencyAmount_Tra				, @MainCurrencyNetTotalAfterDiscount_Tra	,
					--									@MainCurrencyNetTotalAfterTax_Tra	, @MainCurrencyTaxAmount_Tra				,
					--									@MainCurrencyID						, @Settled_Tra								,
					--									@ExchangeRate						, @DiscountPercentage_Tra

				END

				SET @Remaining_PS				= 0
				SET @MainCurrencyRemaining_PS	= 0

				SELECT	@Remaining_PS				= SUM(Remaining)				,
						@MainCurrencyRemaining_PS	= SUM(MainCurrencyRemaining)
					FROM GymTrainingRegistrationPaymentSchedule
				WHERE TrainingRegistrationID			= @ReferenceID
				  AND TrainingPaymentScheduleStatusID	= 'Active'

				IF @Remaining_PS >= @NetTotalAfterTax_T
				BEGIN

					SET @ReceiptAmount_Temp				= @NetTotalAfterTax_T
					SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyNetTotalAfterTax_T

					DECLARE GymTrainingPaymentSchedule CURSOR FOR
						SELECT ID , Remaining , MainCurrencyRemaining
							FROM GymTrainingRegistrationPaymentSchedule
								WHERE TrainingRegistrationID	= @ReferenceID
								  AND ISNULL(Remaining , 0)		> 0
								  AND PaymentSchedualeStatusID	IN ( 'Created' , 'Partially Paid' )

					OPEN GymTrainingPaymentSchedule

					FETCH NEXT FROM GymTrainingPaymentSchedule INTO @ScheduleID , @ScheduleRemaining , @ScheduleMainCurrencyRemaining

					WHILE @@FETCH_STATUS = 0
					BEGIN

						IF @ReceiptAmount_Temp > 0
						BEGIN

							IF @ReceiptAmount_Temp >= @ScheduleRemaining
							BEGIN

								UPDATE GymTrainingRegistrationPaymentSchedule
									SET PaymentSchedualeStatusID	= 'Fully Paid'														,
										Settled						= ISNULL(Settled, 0) + @ScheduleRemaining							,
										Remaining					= 0																	,
										MainCurrencySettled			= ISNULL(MainCurrencySettled, 0) + @ScheduleMainCurrencyRemaining	,
										MainCurrencyRemaining		= 0
								WHERE TrainingRegistrationID	= @ReferenceID
								  AND ID						= @ScheduleID

								SET @ReceiptAmount_Temp				= @ReceiptAmount_Temp				- @ScheduleRemaining
								SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyReceiptAmount_Temp	- @ScheduleMainCurrencyRemaining

							END

							ELSE IF @ReceiptAmount_Temp < @ScheduleRemaining
							BEGIN

								UPDATE GymTrainingRegistrationPaymentSchedule
									SET PaymentSchedualeStatusID	= 'Partially Paid'														,
										Settled						= ISNULL(Settled				, 0) + @ReceiptAmount_Temp				,
										Remaining					= ISNULL(Remaining				, 0) - @ReceiptAmount_Temp				,
										MainCurrencySettled			= ISNULL(MainCurrencySettled	, 0) + @MainCurrencyReceiptAmount_Temp	,
										MainCurrencyRemaining		= ISNULL(MainCurrencyRemaining	, 0) - @MainCurrencyReceiptAmount_Temp
								WHERE TrainingRegistrationID	= @ReferenceID
								  AND ID						= @ScheduleID

								SET @ReceiptAmount_Temp				= 0
								SET @MainCurrencyReceiptAmount_Temp	= 0

							END

						END

						FETCH NEXT FROM GymTrainingPaymentSchedule INTO @ScheduleID , @ScheduleRemaining ,@ScheduleMainCurrencyRemaining

					END

					CLOSE GymTrainingPaymentSchedule
					DEALLOCATE GymTrainingPaymentSchedule

				END

				ELSE
				BEGIN

					SET @ErrorMessage = 'There are transactions receipt amount is more than the amount should be requested : ' + CONVERT(VARCHAR(10),@ReferenceID)

					IF @LanguageID = 2
						SET @ErrorMessage = 'يوجد حركات المبلغ المحصل من العميل اكثر من المبلغ الواجب تحصيله : ' + CONVERT(VARCHAR(10),@ReferenceID)

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @InvoiceTransType = 'Booking'
			BEGIN

				SELECT @BookingID = BookingID
					FROM GymBookingServices
				WHERE ID = @ReferenceID

				UPDATE GymBooking
					SET Settled							= ISNULL(Settled, 0)							+ @NetTotalAfterTax_T				,
						Remaining						= ISNULL(Remaining, 0)							- @NetTotalAfterTax_T				,
						MainCurrencySettled				= ISNULL(MainCurrencySettled, 0)				+ @MainCurrencyNetTotalAfterTax_T	,
						MainCurrencyRemaining			= ISNULL(MainCurrencyRemaining, 0)				- @MainCurrencyNetTotalAfterTax_T
				WHERE ID = @BookingID

				UPDATE GymBookingServices
					SET Settled					= ISNULL(Settled,0)					+ @NetTotalAfterTax_T				,
						Remaining				= ISNULL(Remaining,0)				- @NetTotalAfterTax_T				,
						MainCurrencySettled		= ISNULL(MainCurrencySettled,0)		+ @MainCurrencyNetTotalAfterTax_T	,
						MainCurrencyRemaining	= ISNULL(MainCurrencyRemaining,0)	- @MainCurrencyNetTotalAfterTax_T	
				WHERE BookingID = @BookingID
				  AND ID		= @ReferenceID

				SELECT	@BookingStatusID	= BookingStatusID		,
						@Remaining			= Remaining
					FROM GymBooking
				WHERE ID = @BookingID

				IF @BookingStatusID = 'Approved'
				BEGIN

					IF ISNULL(@Remaining,0) = 0
					BEGIN

						UPDATE GymBooking
							SET BookingStatusID = 'Active'
						WHERE ID = @BookingID

						UPDATE GymBookingScheduleAttendance
							SET SessionStatusID = 'Scheduled'
						WHERE BookingID	= @BookingID
						  AND FromTime	IS NOT NULL
						  AND EmpID		IS NOT NULL

					END

				END

				ELSE
				BEGIN

					SET @ErrorMessage = 'There are transactions receipt amount is more than the amount should be requested : ' + CONVERT(VARCHAR(10),@ReferenceID)

					IF @LanguageID = 2
						SET @ErrorMessage = 'يوجد حركات المبلغ المحصل من العميل اكثر من المبلغ الواجب تحصيله : ' + CONVERT(VARCHAR(10),@ReferenceID)

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT	@TransDate_B		= TransDate			,
						@NumberOfSessions	= NumberOfSessions	, @PackageID		= PackageID		,
						@FromTime			= FromTime			, @ToTime			= ToTime		,
						@DescriptionEn_B	= DescriptionEn		, @DescriptionAr_B	= DescriptionAr	,
						@StartDate			= StartDate			, @EndDate			= EndDate
					FROM GymBooking
				WHERE ID = @BookingID

				EXECUTE	GymBooking_LogAutomatic @CompanyID			,
												@BookingID			, 'Active'			,
												@CreatedDate		, @TransDate_B		,
												@NumberOfSessions	, @PackageID		,
												@FromTime			, @ToTime			,
												@DescriptionEn_B	, @DescriptionAr_B	,
												@StartDate			, @EndDate			,
												'Paid'				, NULL

			END
			
			FETCH NEXT FROM GymInvoiceTrans INTO	@InvoiceTransID				, @InvoiceTransType					,
													@ReferenceRecordTableName	, @ReferenceID						,
													@NetTotalAfterTax_T			, @MainCurrencyNetTotalAfterTax_T	,
													@FeesAmountAfterTax_T		, @MainCurrencyFeesAmountAfterTax_T	,
													@TaxAmount					, @MainCurrencyTaxAmount

		END

		CLOSE GymInvoiceTrans
		DEALLOCATE GymInvoiceTrans

		EXECUTE LedgerFeesTransactions_PostAutomatic	'GymInvoices'		, @ID		,  @ID_Journal	, 
														@VoucherID			, 'Posted'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID

		EXECUTE LedgerTaxTransactions_PostAutomatic	'GymInvoices_Fees'	, @ID		,  @ID_Journal	,
													@VoucherID			, 'Posted'	,
													NULL				, NULL		, NULL			,
													NULL				, NULL		, NULL			,
													@CompanyID			, @UserID	, @LanguageID

		EXECUTE LedgerTaxTransactions_PostAutomatic	'GymInvoices'	, @ID		,  @ID_Journal	,
													@VoucherID		, 'Posted'	,
													NULL			, NULL		, NULL			,
													NULL			, NULL		, NULL			,
													@CompanyID		, @UserID	, @LanguageID

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

		UPDATE GymInvoices
			SET TransStatusID		= 'Posted'		,
				InvoiceNo			= @InvoiceNo	,
				LedgerVoucherID		= @VoucherID	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymInvoices_FinalApprove_BackUp

CREATE PROCEDURE [dbo].[GymInvoices_FinalApprove_BACKUP]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TransCode									VARCHAR(50)				DECLARE @TransDate								DATETIME
	DECLARE @TransStatusID								VARCHAR(50)				

	DECLARE @CustID										INT						DECLARE @CurrencyID								VARCHAR(50)
	DECLARE @ReceiptMethodID							INT						DECLARE @ReceiptAccountID						INT
	DECLARE	@ReceiptMethodTypeID						VARCHAR(50)				DECLARE	@ReceiptAccountCode						VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID						VARCHAR(50)				DECLARE	@MainCurrencyID							VARCHAR(50)
	DECLARE @ExchangeRate								DECIMAL(18,6)			DECLARE @DescriptionEn							VARCHAR(250)
	DECLARE @ReceiptAmount								DECIMAL(18,6)			DECLARE @CustPostingProfileID					INT
	DECLARE @DescriptionAr								VARCHAR(250)			DECLARE @MainCurrencyReceiptAmount				DECIMAL(18,6)
	DECLARE @InvoiceNo									VARCHAR(50)				DECLARE @Note									VARCHAR(500)

	DECLARE @CouponID									INT
	DECLARE @CouponStatusID								VARCHAR(50)				DECLARE @CouponUserID							INT
	DECLARE @ExpireDate									DATE					DECLARE @ExpireDateCheck						DATE
	DECLARE @CouponCurrencyID							VARCHAR(4)				DECLARE @CouponPrintingDate						DATE
	DECLARE @PriceAmount								DECIMAL(18,6)			DECLARE @CouponChargeAmount						DECIMAL(18,6)
	DECLARE @RemainingAmount							DECIMAL(18,6)			DECLARE @UsedAmount								DECIMAL(18,6)
	DECLARE @SiteID										INT						DECLARE @StoreID								INT 
	DECLARE @DescriptionEn_L							VARCHAR(250)			DECLARE @DescriptionAr_L						NVARCHAR(250)

	DECLARE @SubscriptionStatusID_Sub					VARCHAR(50)
	DECLARE @StartDate_Sub								DATETIME				DECLARE @EndDate_Sub							DATETIME
	DECLARE @SubscriptionTypeID_Sub						INT
	DECLARE @NetTotalBeforeDiscount_Sub					DECIMAL(18,6)			DECLARE @NetTotalAfterTax_Sub					DECIMAL(18,6)
	DECLARE @Settled_Sub								DECIMAL(18,6)			DECLARE @Remaining_Sub							DECIMAL(18,6)
	DECLARE	@TotalDiscount_Sub							DECIMAL(18,6)			DECLARE	@NetTotalAfterDiscount_Sub				DECIMAL(18,6)
	DECLARE @TaxAmount_Sub								DECIMAL(18,6)			DECLARE @MainCurrencyAmount_Sub					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount_Sub		DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount_Sub				DECIMAL(18,6)			
	DECLARE @DiscountPercentage_Sub						DECIMAL(18,6)
	DECLARE @SubscriptionActionID						VARCHAR(50)				DECLARE @SubscriptionLogID						INT

	DECLARE @TrainingStatusID_Tra						VARCHAR(50)				DECLARE @NetTotalBeforeDiscount_Tra				DECIMAL(18,6)
	DECLARE @TotalDiscount_Tra							DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount_Tra				DECIMAL(18,6)
	DECLARE @TaxAmount_Tra								DECIMAL(18,6)			DECLARE @NetTotalAfterTax_Tra					DECIMAL(18,6)
	DECLARE	@Remaining_Tra								DECIMAL(18,6)			DECLARE @MainCurrencyAmount_Tra					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount_Tra		DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax_Tra		DECIMAL(18,6)
	DECLARE @MainCurrencyTaxAmount_Tra					DECIMAL(18,6)			DECLARE @Settled_Tra							DECIMAL(18,6)
	DECLARE @DiscountPercentage_Tra						DECIMAL(18,6)			DECLARE @StartDate_Tra							DATETIME
	DECLARE @EndDate_Tra								DATETIME				DECLARE @TrainingTypeID							INT
	DECLARE @TrainingPrice								DECIMAL(18,6)			DECLARE @ClaimedAmount							DECIMAL(18,6)
	DECLARE @FeesAmount									DECIMAL(18,6)			DECLARE @TrainingProgrammeID					INT

	DECLARE @BookingStatusID							VARCHAR(50)				DECLARE @BookingID								INT

	DECLARE	@ReceiptCurrencyID							VARCHAR(4)				DECLARE @ReceiptExchangeRate					DECIMAL(18,6)
	DECLARE @ReceiptAmount_T							DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount_T			DECIMAL(18,6)
	DECLARE @ReceiptAmount_Temp							DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount_Temp			DECIMAL(18,6)

	DECLARE @NetTotalAfterTax							DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @NetTotalBeforeTax							DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalBeforeTax			DECIMAL(18,6)

	DECLARE @TotalReceiptAmount							DECIMAL(18,6)			DECLARE @TotalMainCurrencyReceiptAmount			DECIMAL(18,6)

	DECLARE @PrepaidRevenueSubscriptionLedgerAccountID	INT						DECLARE @PrepaidRevenueTrainingLedgerAccountID	INT
	DECLARE @LedgerAccountID_OUT						INT						DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE @SubscriptionFeesAccountID					INT						DECLARE @TrainingFeesAccountID					INT
	DECLARE @AccountID									INT						DECLARE @FeesAccountID							INT
	DECLARE @PrepaidRevenueBookingLedgerAccountID		INT

	DECLARE @Remaining_PS								DECIMAL(18,6)			DECLARE @MainCurrencyRemaining_PS				DECIMAL(18,6)

	DECLARE @VoucherID									VARCHAR(50)				DECLARE @DescriptionAr_Trans					NVARCHAR(250)
	DECLARE @DescriptionEn_Trans						VARCHAR(250)			DECLARE @ID_Journal_Trans						INT	
	DECLARE @ID_Journal									INT						DECLARE @ID_Journal_Trans_Cust					INT
	DECLARE @JournalNameID								INT						

	DECLARE @ReceiptCompanyID							INT
	DECLARE @ReferenceDocument							VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE	@Createduser								VARCHAR(50)				DECLARE @CreatedDate							DATE
	DECLARE @ReferenceTableName							VARCHAR(50)				DECLARE @ReferenceTableRecordID					INT

	DECLARE	@CustCustInvoiceDueDate						DATE					DECLARE @CashierStatusID						VARCHAR(50)
	DECLARE @ReceiptTransID								INT		

	DECLARE @ReferenceRecordTypeID						VARCHAR(50)
	DECLARE @InvoiceTransType							VARCHAR(50)				DECLARE @ReceiptAmount_Trans					DECIMAL(18,6)
	DECLARE @CashierMangaedByUser						INT						DECLARE @InvoiceReceiptAmount_Trans				DECIMAL(18,6)
	DECLARE @CashierEmpID								INT	
	DECLARE @SalesInvoiceNoSeqID						INT						DECLARE @ReferenceID							INT
	DECLARE @FeesAmountBeforeTax						DECIMAL(18,6)			DECLARE @ReferenceFeesRemaining					DECIMAL(18,6)
	DECLARE @MainCurrencyFeesAmountBeforeTax			DECIMAL(18,6)			DECLARE @MainCurrencyReferenceFeesRemaining		DECIMAL(18,6)
	DECLARE @InvoiceTransID								INT						DECLARE @RemainingFeesAmount					DECIMAL(18,6)

	DECLARE @FeesAmountBeforeTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyFeesAmountBeforeTax_T		DECIMAL(18,6)
	DECLARE @NetTotalBeforeTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalBeforeTax_T		DECIMAL(18,6)

	DECLARE @FeesAmountAfterTax_T						DECIMAL(18,6)			DECLARE @MainCurrencyFeesAmountAfterTax_T		DECIMAL(18,6)
	DECLARE @NetTotalAfterTax_T							DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax_T			DECIMAL(18,6)

	DECLARE @TransDate_B								DATETIME
	DECLARE @NumberOfSessions							INT						DECLARE @PackageID								INT
	DECLARE @FromTime									DATETIME				DECLARE @ToTime									DATETIME
	DECLARE @DescriptionEn_B							VARCHAR(250)			DECLARE @DescriptionAr_B						NVARCHAR(250)	
	DECLARE @StartDate									DATETIME				DECLARE @EndDate								DATETIME	

	DECLARE @Remaining									DECIMAL(18,6)			DECLARE @Customers								NVARCHAR(MAX)

	DECLARE @ReferenceRecordTableName					VARCHAR(50)				DECLARE @Settled								DECIMAL(18,6)
	DECLARE @SecretCode									VARCHAR(50)				DECLARE @SentSMSCode							VARCHAR(50)
	DECLARE @ScheduleID									INT						DECLARE @ScheduleRemaining						DECIMAL(18,6)
	DECLARE @ScheduleMainCurrencyRemaining				DECIMAL(18,6)			DECLARE @ReferenceFeesAmount					DECIMAL(18,6)
	DECLARE @GracePeriodToPay							INT						DECLARE @ToDate									DATE
	DECLARE @FromDate									DATE					DECLARE @ToDate_Pay								DATE
	DECLARE @Seq										INT						DECLARE	@DifferenceDays							INT
	DECLARE @EnforceInvoiceSecretCode					BIT						DECLARE @MainCurrencyReferenceFeesAmount		DECIMAL(18,6)
	DECLARE @TaxAmount									DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount					DECIMAL(18,6)

	DECLARE @TransCount									INT						DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@TransCode					= TransCode							, @InvoiceNo						= InvoiceNo							,
			@TransStatusID				= TransStatusID						, @TransDate						= TransDate							, 
			@CustID						= CustID							, @VoucherID						= LedgerVoucherID					,
			@DescriptionEn				= DescriptionEn						, @DescriptionAr					= DescriptionAr						, 
			@CurrencyID					= CurrencyID						, @ReceiptMethodID					= ReceiptMethodID					,
			@ReceiptMethodTypeID		= ReceiptMethodTypeID				, @ReceiptAccountID					= ReceiptAccountID					,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID				, @ReceiptAccountCode				= ReceiptAccountCode				,
			@CouponID					= CouponID							,
			@ExchangeRate				= ISNULL(ExchangeRate , 0)			, @MainCurrencyID					= MainCurrencyID					,
			@ReceiptAmount				= ISNULL(ReceiptAmount , 0)			, @MainCurrencyReceiptAmount		= MainCurrencyReceiptAmount			, 
			@CustPostingProfileID		= CustPostingProfileID				, @ReceiptCurrencyID				= ReceiptCurrencyID					,
			@ReceiptExchangeRate		= ISNULL(ReceiptExchangeRate , 0)	, @SecretCode						= SecretCode						,
			@NetTotalBeforeTax			= NetTotalBeforeTax					, @MainCurrencyNetTotalBeforeTax	= MainCurrencyNetTotalBeforeTax		,
			@NetTotalAfterTax			= NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax
		FROM GymInvoices
	WHERE ID = @ID

	SELECT	@PrepaidRevenueSubscriptionLedgerAccountID	= PrepaidRevenueSubscriptionLedgerAccountID	,
			@SubscriptionFeesAccountID					= SubscriptionFeesAccountID					,
			@PrepaidRevenueTrainingLedgerAccountID		= PrepaidRevenueTrainingLedgerAccountID		,
			@TrainingFeesAccountID						= TrainingFeesAccountID						,
			@PrepaidRevenueBookingLedgerAccountID		= PrepaidRevenueBookingLedgerAccountID
		FROM GymParameter
	WHERE ID = 1

	IF @TransStatusID  = 'Requested'
	BEGIN
		
		-- ### ### ###	Validation ### ### ### -- START
		BEGIN
			
			IF @CustPostingProfileID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Customer Posting Profile is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل العميل غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM GymInvoiceTrans
			WHERE InvoiceID = @ID
			
			IF ISNULL(@TransCount , 0) = 0
			BEGIN

				SET @ErrorMessage = 'There is no records in invoice trans'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'لاتوجد حركات للفاتورة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		-- ### ### ###	Validation	### ### --End

		-- ### ### ###	OTP Validation ### ### ### -- START
		SELECT  @EnforceInvoiceSecretCode = ISNULL(EnforceInvoiceSecretCode , 0 ) 
			FROM GymParameter 
		WHERE ID = 1 

		IF @EnforceInvoiceSecretCode = 1 
		BEGIN

			IF @SecretCode IS NOT NULL 
			BEGIN 

				SELECT @SentSMSCode = SentSMSCode 
					FROM SysOtpLogs
				WHERE ReferenceTableName	= 'GymInvoices'
				AND ReferenceRecordID		= @ID 
				AND ReferenceUserID			= @CustID

				IF @SentSMSCode <> @SecretCode 
				BEGIN

					SET @ErrorMessage = 'The secret code entered and the secret code sent to the customer do not match '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الرمز السري الذي تم إدخاله والرمز السري المرسل للعميل غير متطابقين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE 
			BEGIN

				IF @SecretCode IS  NULL
				BEGIN

					SET @ErrorMessage = 'As the invoice secret code is enforced, you should send the secret code
											 to the customer by click (send secret code ) then entered it '

					IF @LanguageID = 2
						SET @ErrorMessage = 'بما ان تم فرض الرمز السري للفاتورة 
											، يجب عليك إرسال الرمز السري إلى العميل بالنقر فوق (إرسال الرمز السري) ثم إدخاله'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

		END

		-- ### ### ###	OTP Validation ### ### ### -- END

		--### ### ### CREATE JOURNAL	### ### ### START
		BEGIN
			
			SELECT	@JournalNameID			= SubscriptionJournalNameID	,
					@SalesInvoiceNoSeqID	= SalesInvoiceNoSeqID
				FROM GymParameter
			WHERE ID = 1

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @MainCurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note						= '-'
			SET @ReferenceDate				= NULL
			SET @ReferenceDocument			= NULL
			SET @CreatedDate				= GETDATE()
			SET @CreatedUser				= @UserID
			SET @ReferenceTableName			= 'GymInvoices'
			SET @ReferenceTableRecordID		= @ID

			IF @SalesInvoiceNoSeqID IS NOT NULL
				AND LTRIM(RTRIM(ISNULL(@InvoiceNo , ''))) = ''
			BEGIN
			
				EXECUTE SysSequences_GenerateSequence_NEW	@SalesInvoiceNoSeqID		, @TransDate				,
															NULL						, NULL						,
															NULL						, NULL						,
															NULL						, NULL						,
															NULL						, NULL						,
															@ReferenceTableName			, @ReferenceTableRecordID	,
															@InvoiceNo			OUTPUT	, 1							,
															@CompanyID					, @ErrorMessage		OUTPUT

			END

			IF @ID_Journal IS NULL
			BEGIN

				IF @JournalNameID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Journal name ID is NULL'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID = @InvoiceNo

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @TransDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionEn		, @DescriptionAr			, @MainCurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID		,
														@Note				, @ErrorMessage OUTPUT
			
			END
			ELSE
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @TransDate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END
		-- ### ### ### CREATE JOURNAL ### ### ### END

		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --Start
		BEGIN

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Customer'						, @CustID								,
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
																''								,
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																@CompanyID						, @UserID								,
																@LanguageID						, @ErrorMessage					OUTPUT

			SET @ID_Journal_Trans_Cust = @ID_Journal_Trans

			EXECUTE AccountJournalTransDetails_CreateAutomatic	0									, @ID_Journal							,
																@NetTotalAfterTax					, 0										,
																@MainCurrencyNetTotalAfterTax		, 0										,
																@CurrencyID							, @ExchangeRate							,
																@ID_Journal_Trans_Cust				,
																@ReferenceTableName					, @ReferenceTableRecordID				,
																'Journal Trans'						, @ID_Journal_Trans_Cust				,
																NULL								,
																0									, ''									,
																0									, NULL									,
																@CustCustInvoiceDueDate				,
																0									, @CompanyID							,
																@UserID								, @LanguageID

		END
		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --END

		 --### ### ### Receipts  ### ### ### Start
		BEGIN
			
			SET @TransCount	= 0

			SELECT @TransCount	= COUNT(ID)
				FROM GymInvoiceReceiptTrans
			WHERE InvoiceID = @ID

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
					OR @ReceiptCurrencyID		IS NULL
				BEGIN

					SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
					
					IF @LanguageID = 2
						SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @ReceiptCurrencyID <> @CurrencyID
				BEGIN

					SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

					IF @LanguageID = 2
						SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@ReceiptAmount , 0) <= 0
				BEGIN
			
					SET @ErrorMessage = 'Receipt amount is zero'
					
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

				IF @ReceiptAmount <> @NetTotalAfterTax
				BEGIN

					SET @ErrorMessage = 'Receipt amount should be equal Net Total After Tax'

					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
		
				IF @MainCurrencyReceiptAmount <> @MainCurrencyNetTotalAfterTax
				BEGIN

					SET @ErrorMessage = 'Main Currency Receipt amount should be equal Main Currency Net Total After Tax'
				
					IF @LanguageID = 2
						SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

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

					IF @ReceiptMethodTypeID = 'Bank Transfeer'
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

					ELSE IF @ReceiptMethodTypeID = 'Card'
					BEGIN
					
						IF @ReceiptAccountTypeID <> 'Ledger'
						BEGIN

							SET @ErrorMessage =  ' When Method Type is Card the Receipt Account Type must be Ledger'
							
							IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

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

					ELSE IF @ReceiptMethodTypeID = 'Coupon'
					BEGIN
		
						SET @ExpireDateCheck = GETDATE()

						SELECT	@CouponStatusID		= CouponStatusID	,
								@ExpireDate			= ExpiryDate		,
								@UsedAmount			= UsedAmount		,
								@RemainingAmount	= RemainingAmount	,
								@SiteID				= SiteID			,
								@PriceAmount		= CouponPriceAmount	,
								@CouponCurrencyID	= CurrencyID		,
								@CouponChargeAmount	= ChargeAmount		,
								@StoreID			= StoreID			,
								@CouponUserID		= UserID			,
								@CouponPrintingDate = GETDATE()
							FROM SalesCoupons
						WHERE ID = @CouponID

						IF CONVERT(DATE, @ExpireDate) <= CONVERT(DATE, @ExpireDateCheck)
						BEGIN

							SET @ErrorMessage = ' This Coupon is Expired '
			
							IF @LanguageID = 2
								SET @ErrorMessage = 'صلاحية هذا الكوبون منتهية'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN
						END

						SET @DescriptionEn_L	= ' Gym Invoice , Price: ' +  CONVERT( VARCHAR(50) , @ReceiptAmount) 
																				+' - In ' + CONVERT( VARCHAR(50) , @TransDate)
						SET @DescriptionAr_L	= ' Gym Invoice , Price: ' +  CONVERT( VARCHAR(50) , @ReceiptAmount) 
																				+' - In ' + CONVERT( VARCHAR(50) , @TransDate)

						EXECUTE SalesCouponLogs_CreateAutomatic	@CouponID			, @CouponStatusID			,
																@CouponPrintingDate	, @ExpireDate				,
																@DescriptionEn_L	, @DescriptionAr_L			,
																@PriceAmount		, @UsedAmount				,
																@RemainingAmount	, @CouponCurrencyID			,
																@SiteID				, @StoreID					,
																@CouponChargeAmount	,
																@ReferenceTableName	, @ReferenceTableRecordID	,
																NULL				, @CouponUserID				,
																NULL				, NULL						,
																@CompanyID			, @UserID					,
																@LanguageID			, @ErrorMessage	OUTPUT	

						UPDATE SalesCoupons
							SET	UsedAmount		 = ISNULL(UsedAmount		, 0) + @ReceiptAmount	,
								RemainingAmount	 = ISNULL(RemainingAmount	, 0) - @ReceiptAmount	
						WHERE ID = @CouponID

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
				IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier')
				BEGIN
				
					SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank or Cashier'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك او كاشير'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @DescriptionEn_Trans	= 'Receipt from customer : ' + @TransCode	+ ', In : '		+
													CONVERT( VARCHAR(30) , @TransDate)
				SET @DescriptionAr_Trans	= 'الاستلام من العميل : ' + @TransCode	+ ', بتاريخ : '	+ 
											CONVERT( VARCHAR(30) , @TransDate)

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@ReceiptAccountTypeID			, @ReceiptAccountID						,
																	@ReceiptAmount					, 0										,  
																	@MainCurrencyReceiptAmount		, 0										,
																	@ReceiptCurrencyID				, @ReceiptExchangeRate					,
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

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Customer'						, @CustID								, 
																	0								, @ReceiptAmount						, 
																	0								, @MainCurrencyReceiptAmount			, 
																	@ReceiptCurrencyID				, @ReceiptExchangeRate					,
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

				EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal					,
																	0								, @ReceiptAmount				,
																	0								, @MainCurrencyReceiptAmount	,
																	@ReceiptCurrencyID				, @ReceiptExchangeRate			,
																	@ID_Journal_Trans				, 								
																	@ReferenceTableName				, @ReferenceTableRecordID		,
																	'Journal Trans'					, @ID_Journal_Trans				,
																	@ID_Journal_Trans_Cust			,
																	0								, ''							,
																	0								, NULL							,
																	@CustCustInvoiceDueDate			,
																	0								, @CompanyID					,
																	@UserID							, @LanguageID

			END

			ELSE IF ISNULL(@TransCount , 0) > 0
			BEGIN
				
				IF	@ReceiptMethodID			IS NOT NULL 
					OR	@ReceiptMethodTypeID	IS NOT NULL
					OR	@ReceiptAccountTypeID	IS NOT NULL
					OR	@ReceiptAccountCode		IS NOT NULL
					OR	@ReceiptAccountID		IS NOT NULL
				BEGIN
					
					SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
					
					IF @LanguageID = 2
						SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				SET @TransCount	= 0

				SELECT @TransCount	= COUNT(ReceiptCurrencyID)
					FROM GymInvoiceReceiptTrans
				WHERE InvoiceID = @ID
				  AND ReceiptCurrencyID <> @CurrencyID

				IF ISNULL(@TransCount, 0) > 0
				BEGIN

					SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

					IF @LanguageID = 2
						SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT	@TotalReceiptAmount				= SUM(ISNULL(ReceiptAmount,0))					,
						@TotalMainCurrencyReceiptAmount	= SUM(ISNULL(MainCurrencyReceiptAmount , 0))
					FROM GymInvoiceReceiptTrans
				WHERE InvoiceID = @ID

				IF @TotalReceiptAmount <> @NetTotalAfterTax
				BEGIN

					SET @ErrorMessage = 'Receipt amount should be equal Net Total After Tax'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
		
				IF @TotalMainCurrencyReceiptAmount <> @MainCurrencyNetTotalAfterTax
				BEGIN

					SET @ErrorMessage = 'Main Currency Receipt amount should be equal Main Currency Net Total After Tax'
				
					IF @LanguageID = 2
						SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				DECLARE GymInvoiceReceiptTrans CURSOR FOR
					SELECT	ID						, ReceiptMethodID			, ReceiptMethodTypeID	,
							ReceiptAccountTypeID	, ReceiptAccountCode		, ReceiptAccountID		, 
							ReceiptAmount			, MainCurrencyReceiptAmount	, CouponID				,
							ReceiptCurrencyID		, ReceiptExchangeRate
						FROM GymInvoiceReceiptTrans
							WHERE InvoiceID = @ID

				OPEN GymInvoiceReceiptTrans

				FETCH NEXT FROM GymInvoiceReceiptTrans INTO	@ReceiptTransID			, @ReceiptMethodID				, @ReceiptMethodTypeID	,
															@ReceiptAccountTypeID	, @ReceiptAccountCode			, @ReceiptAccountID		,
															@ReceiptAmount_T		, @MainCurrencyReceiptAmount_T	, @CouponID				,
															@ReceiptCurrencyID		, @ReceiptExchangeRate

				WHILE @@FETCH_STATUS = 0
				BEGIN
					
					SET @ReferenceTableName		= 'GymInvoiceReceiptTrans'
					SET @ReferenceTableRecordID	= @ReceiptTransID

					SET @DescriptionEn_Trans	= 'Receipt from customer : '		+ @TransCode	+ ', In : '		+
														CONVERT( VARCHAR(30) , @TransDate)
					SET @DescriptionAr_Trans	= 'الاستلام من العميل : '		+ @TransCode	+ ', بتاريخ : '	+ 
												CONVERT( VARCHAR(30) , @TransDate)

					IF ISNULL(@ReceiptAmount_T , 0) <= 0
					BEGIN
			
						SET @ErrorMessage = 'Receipt amount is zero'
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF ISNULL(@MainCurrencyReceiptAmount_T , 0) <= 0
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

						IF @ReceiptMethodTypeID = 'Bank Transfeer'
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

						ELSE IF @ReceiptMethodTypeID = 'Card'
						BEGIN
					
							IF @ReceiptAccountTypeID <> 'Ledger'
							BEGIN

								SET @ErrorMessage =  ' When Method Type is Card the Receipt Account Type must be Ledger'
							
								IF @LanguageID = 2
									SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
								RAISERROR(@ErrorMessage , 18 , 1)
								RETURN

							END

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
						
						ELSE IF @ReceiptMethodTypeID = 'Coupon'
						BEGIN
		
							SET @ExpireDateCheck = GETDATE()

							SELECT	@CouponStatusID		= CouponStatusID	,
									@ExpireDate			= ExpiryDate		,
									@UsedAmount			= UsedAmount		,
									@RemainingAmount	= RemainingAmount	,
									@SiteID				= SiteID			,
									@PriceAmount		= CouponPriceAmount	,
									@CouponCurrencyID	= CurrencyID		,
									@CouponChargeAmount	= ChargeAmount		,
									@StoreID			= StoreID			,
									@CouponUserID		= UserID			,
									@CouponPrintingDate = GETDATE()
								FROM SalesCoupons
							WHERE ID = @CouponID

							IF CONVERT(DATE, @ExpireDate) <= CONVERT(DATE, @ExpireDateCheck)
							BEGIN

								SET @ErrorMessage = ' This Coupon is Expired '
			
								IF @LanguageID = 2
									SET @ErrorMessage = 'صلاحية هذا الكوبون منتهية'

								RAISERROR(@ErrorMessage , 18 , 1)
								RETURN
							END

							SET @DescriptionEn_L	= ' Gym Invoice , Price: ' +  CONVERT( VARCHAR(50) , @ReceiptAmount_T) 
																					+' - In ' + CONVERT( VARCHAR(50) , @TransDate)
							SET @DescriptionAr_L	= ' Gym Invoice , Price: ' +  CONVERT( VARCHAR(50) , @ReceiptAmount_T) 
																					+' - In ' + CONVERT( VARCHAR(50) , @TransDate)

							EXECUTE SalesCouponLogs_CreateAutomatic	@CouponID			, @CouponStatusID			,
																	@CouponPrintingDate	, @ExpireDate				,
																	@DescriptionEn_L	, @DescriptionAr_L			,
																	@PriceAmount		, @UsedAmount				,
																	@RemainingAmount	, @CouponCurrencyID			,
																	@SiteID				, @StoreID					,
																	@CouponChargeAmount	,
																	@ReferenceTableName	, @ReferenceTableRecordID	,
																	NULL				, @CouponUserID				,
																	NULL				, NULL						,
																	@CompanyID			, @UserID					,
																	@LanguageID			, @ErrorMessage	OUTPUT	

							UPDATE SalesCoupons
								SET	UsedAmount		 = ISNULL(UsedAmount		, 0) + @ReceiptAmount_T	,
									RemainingAmount	 = ISNULL(RemainingAmount	, 0) - @ReceiptAmount_T	
							WHERE ID = @CouponID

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
					IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier')
					BEGIN
				
						SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank or Cashier'
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك او كاشير'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		@ReceiptAccountTypeID			, @ReceiptAccountID						,
																		@ReceiptAmount_T				, 0										,  
																		@MainCurrencyReceiptAmount_T	, 0										,
																		@ReceiptCurrencyID				, @ReceiptExchangeRate					,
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

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Customer'						, @CustID								, 
																		0								, @ReceiptAmount_T						, 
																		0								, @MainCurrencyReceiptAmount_T			, 
																		@ReceiptCurrencyID				, @ReceiptExchangeRate					,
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

					EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal					,
																		0								, @ReceiptAmount_T				,
																		0								, @MainCurrencyReceiptAmount_T	,
																		@ReceiptCurrencyID				, @ReceiptExchangeRate			,
																		@ID_Journal_Trans				, 								
																		@ReferenceTableName				, @ReferenceTableRecordID		,
																		'Journal Trans'					, @ID_Journal_Trans				,
																		@ID_Journal_Trans_Cust			,
																		0								, ''							,
																		0								, NULL							,
																		@CustCustInvoiceDueDate			,
																		0								, @CompanyID					,
																		@UserID							, @LanguageID

					FETCH NEXT FROM GymInvoiceReceiptTrans INTO	@ReceiptTransID			, @ReceiptMethodID				, @ReceiptMethodTypeID	,
																@ReceiptAccountTypeID	, @ReceiptAccountCode			, @ReceiptAccountID		,
																@ReceiptAmount_T		, @MainCurrencyReceiptAmount_T	, @CouponID				,
																@ReceiptCurrencyID		, @ReceiptExchangeRate

				END

				CLOSE GymInvoiceReceiptTrans   
				DEALLOCATE GymInvoiceReceiptTrans

			END
			
		END
		--### ### ### Receipts  ### ### ### END

		SET @ReferenceTableName = 'GymInvoiceTrans'

		DECLARE InvoiceTrans CURSOR FOR
			SELECT	ID					, ReferenceRecordTypeID				,
					FeesAmountBeforeTax , MainCurrencyFeesAmountBeforeTax	, 
					NetTotalBeforeTax	, MainCurrencyNetTotalBeforeTax
				FROM GymInvoiceTrans
					WHERE InvoiceID = @ID

		OPEN InvoiceTrans
			FETCH NEXT FROM InvoiceTrans INTO	@InvoiceTransID			, @ReferenceRecordTypeID				,
												@FeesAmountBeforeTax_T	, @MainCurrencyFeesAmountBeforeTax_T	, 
												@NetTotalBeforeTax_T	, @MainCurrencyNetTotalBeforeTax_T

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ReferenceTableRecordID	= @ID
			
			IF @ReferenceRecordTypeID = 'Subscription'
			BEGIN

				SELECT	@AccountID		= PrepaidRevenueSubscriptionLedgerAccountID	,
						@FeesAccountID	= SubscriptionFeesAccountID
					FROM GymParameter
				WHERE ID = 1

			END

			ELSE IF @ReferenceRecordTypeID = 'Training'
			BEGIN
				
				SELECT	@AccountID		= PrepaidRevenueTrainingLedgerAccountID	,
						@FeesAccountID	= TrainingFeesAccountID
					FROM GymParameter
				WHERE ID = 1

			END
			
			ELSE IF @ReferenceRecordTypeID = 'Booking'
			BEGIN
				
				SELECT	@AccountID		= PrepaidRevenueBookingLedgerAccountID
					FROM GymParameter
				WHERE ID = 1

			END

			IF @FeesAmountBeforeTax_T > 0
			BEGIN
				
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @FeesAccountID						,
																	0								, @FeesAmountBeforeTax_T				,
																	0								, @MainCurrencyFeesAmountBeforeTax_T	,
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

			IF @NetTotalBeforeTax_T > 0
			BEGIN
				
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @AccountID							,
																	0								, @NetTotalBeforeTax_T					,
																	0								, @MainCurrencyNetTotalBeforeTax_T		,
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

			FETCH NEXT FROM InvoiceTrans INTO	@InvoiceTransID			, @ReferenceRecordTypeID				,
												@FeesAmountBeforeTax_T	, @MainCurrencyFeesAmountBeforeTax_T	, 
												@NetTotalBeforeTax_T	, @MainCurrencyNetTotalBeforeTax_T
		END

		CLOSE InvoiceTrans
		DEALLOCATE InvoiceTrans

		DECLARE GymInvoiceTrans CURSOR FOR
			SELECT	ID									, ReferenceRecordTypeID							,
					ReferenceRecordTableName			, ReferenceRecordTableRecordID					,
					ISNULL(NetTotalAfterTax		, 0)	, ISNULL(MainCurrencyNetTotalAfterTax	, 0)	,
					ISNULL(FeesAmountAfterTax	, 0)	, ISNULL(MainCurrencyFeesAmountAfterTax	, 0)	,
					TaxAmount							, MainCurrencyTaxAmount
				FROM GymInvoiceTrans
					WHERE InvoiceID	= @ID

		OPEN GymInvoiceTrans

		FETCH NEXT FROM GymInvoiceTrans INTO	@InvoiceTransID				, @InvoiceTransType					,
												@ReferenceRecordTableName	, @ReferenceID						,
												@NetTotalAfterTax_T			, @MainCurrencyNetTotalAfterTax_T	,
												@FeesAmountAfterTax_T		, @MainCurrencyFeesAmountAfterTax_T	,
												@TaxAmount					, @MainCurrencyTaxAmount

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @InvoiceTransType = 'Subscription'
			BEGIN
				
				UPDATE GymSubscription
					SET Settled							= ISNULL(Settled, 0)							+ @NetTotalAfterTax_T				,
						Remaining						= ISNULL(Remaining, 0)							- @NetTotalAfterTax_T				,
						MainCurrencySettled				= ISNULL(MainCurrencySettled, 0)				+ @MainCurrencyNetTotalAfterTax_T	,
						MainCurrencyRemaining			= ISNULL(MainCurrencyRemaining, 0)				- @MainCurrencyNetTotalAfterTax_T	,
						SettledFeesAmount				= ISNULL(SettledFeesAmount, 0)					+ @FeesAmountAfterTax_T				,
						RemainingFeesAmount				= ISNULL(RemainingFeesAmount, 0)				- @FeesAmountAfterTax_T				,
						MainCurrencySettledFeesAmount	= ISNULL(MainCurrencySettledFeesAmount, 0)		+ @MainCurrencyFeesAmountAfterTax_T	,
						MainCurrencyRemainingFeesAmount	= ISNULL(MainCurrencyRemainingFeesAmount, 0)	- @MainCurrencyFeesAmountAfterTax_T
				WHERE ID = @ReferenceID

				SELECT	@SubscriptionStatusID_Sub		= SubscriptionStatusID		,  	 
						@StartDate_Sub					= StartDate					, @EndDate_Sub								= ISNULL(ExtendedEndDate,EndDate)	,	
						@SubscriptionTypeID_Sub			= SubscriptionTypeID		,
						@NetTotalBeforeDiscount_Sub		= NetTotalBeforeDiscount	, @NetTotalAfterTax_Sub						= NetTotalAfterTax					, 
						@Settled_Sub					= Settled					, @Remaining_Sub							= Remaining							,
						@TotalDiscount_Sub				= TotalDiscount				,
						@NetTotalAfterDiscount_Sub		= NetTotalAfterDiscount		, @TaxAmount_Sub							= TaxAmount							,
						@MainCurrencyAmount_Sub			= MainCurrencyAmount		, @MainCurrencyNetTotalAfterDiscount_Sub	= MainCurrencyNetTotalAfterDiscount	,
						@MainCurrencyTaxAmount_Sub		= MainCurrencyTaxAmount		, @RemainingFeesAmount						= RemainingFeesAmount				, 
						@DiscountPercentage_Sub			= DiscountPercentage
					FROM GymSubscription
				WHERE ID = @ReferenceID

				IF @SubscriptionStatusID_Sub = 'Approved'
				BEGIN

					IF ISNULL(@RemainingFeesAmount,0)	= 0
					AND ISNULL(@Remaining_Sub,0)		= 0
					BEGIN

						SELECT @SubscriptionLogID = MAX(ID)
							FROM GymSubscriptionLogs
						WHERE GymSubscriptionID = @ReferenceID

						IF @SubscriptionLogID IS NOT NULL
						BEGIN
						--MULTI PAYMENT SCHEDULE
							SELECT @SubscriptionActionID = SubscriptionActionID
								FROM GymSubscriptionLogs
							WHERE GymSubscriptionID = @ReferenceID
							  AND ID				= @SubscriptionLogID

							IF @SubscriptionActionID = 'Renewed'
							BEGIN

								UPDATE GymSubscription
									SET SubscriptionStatusID = 'Renew'
								WHERE ID = @ReferenceID

							END
							
							--ELSE
							--BEGIN
							----MULTI PAYMENT SCHEDULE
							--	UPDATE GymSubscription
							--		SET SubscriptionStatusID = 'Active'
							--	WHERE ID = @ReferenceID

							--END

						END

						--ELSE
						--BEGIN
						----MULTI PAYMENT SCHEDULE
						--	UPDATE GymSubscription
						--		SET SubscriptionStatusID = 'Active'
						--	WHERE ID = @ReferenceID

						--END

					END
					
					EXECUTE GymSubscription_LogAutomatic @CustID							, @ReferenceID								,
															@TransDate						, 'Active'									,
															@DescriptionEn					, @DescriptionAr							,
															NULL							, NULL										,
															@SubscriptionTypeID_Sub			, NULL										,
															@NetTotalAfterTax_Sub			, @StartDate_Sub							,
															@EndDate_Sub					, NULL										,
															NULL							, NULL										,
															@ErrorMessage	OUTPUT			, @LanguageID								,
															@ReferenceTableName				, @ReferenceTableRecordID					,
															@CreatedUser					, @CreatedDate								,
															@CompanyID						, @Note										,
															NULL							, NULL										,
															'Paid'							, NULL										,
															NULL							, @MenuID									,
															NULL							, @CurrencyID								,
															@NetTotalBeforeDiscount_Sub		, @TotalDiscount_Sub						,
															@NetTotalAfterDiscount_Sub		, @TaxAmount_Sub							,
															@NetTotalAfterTax				, @Remaining_Sub							,
															@MainCurrencyAmount_Sub			, @MainCurrencyNetTotalAfterDiscount_Sub	,
															@MainCurrencyNetTotalAfterTax	, @MainCurrencyTaxAmount_Sub				,
															@MainCurrencyID					, @Settled_Sub								,
															@ExchangeRate					, @DiscountPercentage_Sub					,
															NULL							, NULL

				END

				ELSE IF @SubscriptionStatusID_Sub IN ( 'Active' , 'Freezed' )
				BEGIN
				--MULTI PAYMENT SCHEDULE
					EXECUTE GymSubscription_LogAutomatic	@CustID							, @ReferenceID								,
															@TransDate						, 'Active'									,
															@DescriptionEn					, @DescriptionAr							,
															NULL							, NULL										,
															@SubscriptionTypeID_Sub			, NULL										,
															@NetTotalAfterTax_Sub			, @StartDate_Sub							,
															@EndDate_Sub					, @NetTotalAfterTax_T						,
															NULL							, NULL										,
															@ErrorMessage	OUTPUT			, @LanguageID								,
															@ReferenceTableName				, @ReferenceTableRecordID					,
															@CreatedUser					, @CreatedDate								,
															@CompanyID						, @Note										,
															NULL							, NULL										,
															'Paid'							, NULL										,
															NULL							, @MenuID									,
															NULL							, @CurrencyID								,
															@NetTotalBeforeDiscount_Sub		, @TotalDiscount_Sub						,
															@NetTotalAfterDiscount_Sub		, @TaxAmount_Sub							,
															@NetTotalAfterTax				, @Remaining_PS								,
															@MainCurrencyAmount_Sub			, @MainCurrencyNetTotalAfterDiscount_Sub	,
															@MainCurrencyNetTotalAfterTax	, NULL										,
															@MainCurrencyID					, @Settled_Sub								,
															@ExchangeRate					, @DiscountPercentage_Sub					,
															NULL							, NULL

				END

				SET @Remaining_PS				= 0
				SET @MainCurrencyRemaining_PS	= 0

				SELECT	@Remaining_PS				= SUM(Remaining)				,
						@MainCurrencyRemaining_PS	= SUM(MainCurrencyRemaining)
					FROM GymSubscriptionPaymentSchedule
				WHERE GymSubscriptionID = @ReferenceID
				  AND SubscriptionPaymentScheduleStatusID = 'Active'

				IF @Remaining_PS >= @NetTotalAfterTax_T
				BEGIN
					
					SET @ReceiptAmount_Temp				= @NetTotalAfterTax_T
					SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyNetTotalAfterTax_T

					DECLARE GymSubscriptionPaymentSchedule CURSOR FOR
						SELECT	SPS.ID						, SPS.Seq		, SPS.Remaining , 
								SPS.MainCurrencyRemaining	, SPS.FromDate	, SPS.ToDate	, 
								STPS.GracePeriodToPay
							FROM GymSubscriptionPaymentSchedule					SPS
								INNER JOIN GymSubscription						S		ON S.ID		= SPS.GymSubscriptionID
								INNER JOIN GymSubscriptionTypes					ST		ON ST.ID	= S.SubscriptionTypeID
								INNER JOIN GymSubscriptionPaymentScheduleType	STPS	ON ST.ID	= STPS.SubscriptionTypeID
								WHERE SPS.GymSubscriptionID			= @ReferenceID
								  AND ISNULL(SPS.Remaining , 0)		> 0
								  AND SPS.PaymentSchedualeStatusID	IN ( 'Created' , 'Partially Paid' )
									ORDER BY SPS.Seq

					OPEN GymSubscriptionPaymentSchedule
					FETCH NEXT FROM GymSubscriptionPaymentSchedule INTO @ScheduleID						, @Seq					, @ScheduleRemaining	, 
																		@ScheduleMainCurrencyRemaining	, @FromDate				, @ToDate				, 
																		@GracePeriodToPay

					WHILE @@FETCH_STATUS = 0
					BEGIN

						SET @ToDate_Pay = CONVERT(DATE,DATEADD(DAY,@GracePeriodToPay,@FromDate))

						IF @ToDate_Pay <= CONVERT(DATE,GETDATE())
						BEGIN

							SET @DifferenceDays = DATEDIFF(DAY,@FromDate,CONVERT(DATE,GETDATE()))

							IF ISNULL(@DifferenceDays,0) > 0
							BEGIN

								UPDATE GymSubscriptionPaymentSchedule
									SET FromDate = DATEADD(DAY,@DifferenceDays,FromDate)	,
										ToDate	 = DATEADD(DAY,@DifferenceDays,ToDate)
								WHERE GymSubscriptionID	= @ReferenceID
								  AND Seq				> @Seq

								SET @ToDate = DATEADD(DAY,@DifferenceDays,@ToDate)

							END

							IF @ReceiptAmount_Temp > 0
							BEGIN

								IF @ReceiptAmount_Temp >= @ScheduleRemaining
								BEGIN

									UPDATE GymSubscriptionPaymentSchedule
										SET PaymentSchedualeStatusID	= 'Fully Paid'														,
											Settled						= ISNULL(Settled, 0) + @ScheduleRemaining							,
											Remaining					= 0																	,
											MainCurrencySettled			= ISNULL(MainCurrencySettled, 0) + @ScheduleMainCurrencyRemaining	,
											MainCurrencyRemaining		= 0
									WHERE GymSubscriptionID	= @ReferenceID
									  AND ID				= @ScheduleID

									SET @ReceiptAmount_Temp				= @ReceiptAmount_Temp				- @ScheduleRemaining
									SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyReceiptAmount_Temp	- @ScheduleMainCurrencyRemaining

									IF @SubscriptionStatusID_Sub IN ( 'Approved' , 'Active' , 'Freezed' , 'InActive' )
									BEGIN
								
										UPDATE GymSubscription
											SET SubscriptionStatusID	= 'Active'	,
												EndDate					= @ToDate	,
												LastUpdatedDate			= GETDATE()
										WHERE ID = @ReferenceID

									END

								END

								ELSE IF @ReceiptAmount_Temp < @ScheduleRemaining
								BEGIN
							
									UPDATE GymSubscriptionPaymentSchedule
										SET PaymentSchedualeStatusID	= 'Partially Paid'														,
											Settled						= ISNULL(Settled				, 0) + @ReceiptAmount_Temp				,
											Remaining					= ISNULL(Remaining				, 0) - @ReceiptAmount_Temp				,
											MainCurrencySettled			= ISNULL(MainCurrencySettled	, 0) + @MainCurrencyReceiptAmount_Temp	,
											MainCurrencyRemaining		= ISNULL(MainCurrencyRemaining	, 0) - @MainCurrencyReceiptAmount_Temp
									WHERE GymSubscriptionID	= @ReferenceID
									  AND ID				= @ScheduleID

									SET @ReceiptAmount_Temp				= 0
									SET @MainCurrencyReceiptAmount_Temp	= 0

								END

							END

						END

						ELSE
						BEGIN

							SET @ErrorMessage = 'Payment grace period has expired'

							IF @LanguageID = 2
								SET @ErrorMessage = 'انتهت فترة السماح للدفع'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						FETCH NEXT FROM GymSubscriptionPaymentSchedule INTO @ScheduleID						, @Seq					, @ScheduleRemaining	, 
																			@ScheduleMainCurrencyRemaining	, @FromDate				, @ToDate				, 
																			@GracePeriodToPay

					END

					CLOSE GymSubscriptionPaymentSchedule
					DEALLOCATE GymSubscriptionPaymentSchedule

				END

				ELSE
				BEGIN

					SET @ErrorMessage = 'There are transactions receipt amount is more than the amount should be requested : ' + 
											CONVERT(VARCHAR(10),@ReferenceID)
						
					IF @LanguageID = 2
						SET @ErrorMessage = 'يوجد حركات المبلغ المحصل من العميل اكثر من المبلغ الواجب تحصيله : ' + 
											CONVERT(VARCHAR(10),@ReferenceID)

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @InvoiceTransType = 'Training'
			BEGIN

				SELECT @TrainingProgrammeID = TrainingProgrammeID
					FROM GymTrainingRegistrations
				WHERE ID = @ReferenceID

				UPDATE GymTrainingRegistrations
					SET Settled							= ISNULL(Settled, 0)							+ @NetTotalAfterTax_T				,
						Remaining						= ISNULL(Remaining, 0)							- @NetTotalAfterTax_T				,
						MainCurrencySettled				= ISNULL(MainCurrencySettled, 0)				+ @MainCurrencyNetTotalAfterTax_T	,
						MainCurrencyRemaining			= ISNULL(MainCurrencyRemaining, 0)				- @MainCurrencyNetTotalAfterTax_T	,
						SettledFeesAmount				= ISNULL(SettledFeesAmount, 0)					+ @FeesAmountAfterTax_T				,
						RemainingFeesAmount				= ISNULL(RemainingFeesAmount, 0)				- @FeesAmountAfterTax_T				,
						MainCurrencySettledFeesAmount	= ISNULL(MainCurrencySettledFeesAmount, 0)		+ @MainCurrencyFeesAmountAfterTax_T	,
						MainCurrencyRemainingFeesAmount	= ISNULL(MainCurrencyRemainingFeesAmount, 0)	- @MainCurrencyFeesAmountAfterTax_T
				WHERE ID = @ReferenceID

				UPDATE GymTrainingProgrammes
					SET Settled					= ISNULL(Settled,0)					+ ( @NetTotalAfterTax_T				- @TaxAmount			 )	,
						Remaining				= ISNULL(Remaining,0)				- ( @NetTotalAfterTax_T				- @TaxAmount			 )	,
						MainCurrencySettled		= ISNULL(MainCurrencySettled,0)		+ ( @MainCurrencyNetTotalAfterTax_T	- @MainCurrencyTaxAmount )	,
						MainCurrencyRemaining	= ISNULL(MainCurrencyRemaining,0)	- ( @MainCurrencyNetTotalAfterTax_T	- @MainCurrencyTaxAmount )	
				WHERE ID = @TrainingProgrammeID

				SELECT	@TrainingStatusID_Tra	= TrainingRegistrationStatusID		, 
						@RemainingFeesAmount	= RemainingFeesAmount				,
						@Remaining				= Remaining
					FROM GymTrainingRegistrations
				WHERE ID = @ReferenceID

				IF @TrainingStatusID_Tra = 'Approved'
				BEGIN

					IF ISNULL(@RemainingFeesAmount,0)	= 0
					AND ISNULL(@Remaining,0)			= 0
					BEGIN

						UPDATE GymTrainingRegistrations
							SET TrainingRegistrationStatusID = 'Active'
						WHERE ID = @ReferenceID

					END

					--SELECT	@NetTotalBeforeDiscount_Tra				= NetTotalBeforeDiscount			,
					--		@TotalDiscount_Tra						= TotalDiscount						,
					--		@NetTotalAfterDiscount_Tra				= NetTotalAfterDiscount				,
					--		@TaxAmount_Tra							= TaxAmount							,
					--		@NetTotalAfterTax_Tra					= NetTotalAfterTax					,
					--		@Remaining_Tra							= Remaining							,
					--		@MainCurrencyAmount_Tra					= MainCurrencyAmount				,
					--		@MainCurrencyNetTotalAfterDiscount_Tra	= MainCurrencyNetTotalAfterDiscount	,
					--		@MainCurrencyNetTotalAfterTax_Tra		= MainCurrencyNetTotalAfterTax		,
					--		@MainCurrencyTaxAmount_Tra				= MainCurrencyTaxAmount				,
					--		@Settled_Tra							= Settled							,
					--		@DiscountPercentage_Tra					= DiscountPercentage				,
					--		@StartDate_Tra							= StartDate							,
					--		@EndDate_Tra							= EndDate							,
					--		@TrainingTypeID							= TrainingTypeID					,
					--		@TrainingPrice							= AMOUNT							,
					--		@FeesAmount								= ISNULL(FeesAmount,0)
					--	FROM GymTrainingRegistrations
					--WHERE ID = @ReferenceID
					
					--SET @Customers = CONVERT(NVARCHAR(MAX),@CustID)

					--EXECUTE GymTraining_LogAutomatic	@Customers							, NULL										,
					--									@ReferenceID						, @TrainingTypeID							,
					--									@TransDate							, 'Active'									,
					--									@DescriptionEn						, @DescriptionAr							,
					--									0									, 'Paid'									,
					--									@StartDate_Tra						, @EndDate_Tra								, 
					--									@ClaimedAmount						, @TrainingPrice							,
					--									@ErrorMessage			OUTPUT		, @LanguageID								,
					--									@ReferenceTableName					, @ReferenceTableRecordID					,
					--									@CreatedUser						, @CreatedDate								,
					--									@CompanyID							, @Note										,
					--									@FeesAmount							,
					--									0									, NULL										,
					--									@CurrencyID							, 
					--									@NetTotalBeforeDiscount_Tra			, @TotalDiscount_Tra						,
					--									@NetTotalAfterDiscount_Tra			, @TaxAmount_Tra							,
					--									@NetTotalAfterTax_Tra				, @Remaining_Tra							,
					--									@MainCurrencyAmount_Tra				, @MainCurrencyNetTotalAfterDiscount_Tra	,
					--									@MainCurrencyNetTotalAfterTax_Tra	, @MainCurrencyTaxAmount_Tra				,
					--									@MainCurrencyID						, @Settled_Tra								,
					--									@ExchangeRate						, @DiscountPercentage_Tra

				END

				SET @Remaining_PS				= 0
				SET @MainCurrencyRemaining_PS	= 0

				SELECT	@Remaining_PS				= SUM(Remaining)				,
						@MainCurrencyRemaining_PS	= SUM(MainCurrencyRemaining)
					FROM GymTrainingRegistrationPaymentSchedule
				WHERE TrainingRegistrationID			= @ReferenceID
				  AND TrainingPaymentScheduleStatusID	= 'Active'

				IF @Remaining_PS >= @NetTotalAfterTax_T
				BEGIN

					SET @ReceiptAmount_Temp				= @NetTotalAfterTax_T
					SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyNetTotalAfterTax_T

					DECLARE GymTrainingPaymentSchedule CURSOR FOR
						SELECT ID , Remaining , MainCurrencyRemaining
							FROM GymTrainingRegistrationPaymentSchedule
								WHERE TrainingRegistrationID	= @ReferenceID
								  AND ISNULL(Remaining , 0)		> 0
								  AND PaymentSchedualeStatusID	IN ( 'Created' , 'Partially Paid' )

					OPEN GymTrainingPaymentSchedule

					FETCH NEXT FROM GymTrainingPaymentSchedule INTO @ScheduleID , @ScheduleRemaining , @ScheduleMainCurrencyRemaining

					WHILE @@FETCH_STATUS = 0
					BEGIN

						IF @ReceiptAmount_Temp > 0
						BEGIN

							IF @ReceiptAmount_Temp >= @ScheduleRemaining
							BEGIN

								UPDATE GymTrainingRegistrationPaymentSchedule
									SET PaymentSchedualeStatusID	= 'Fully Paid'														,
										Settled						= ISNULL(Settled, 0) + @ScheduleRemaining							,
										Remaining					= 0																	,
										MainCurrencySettled			= ISNULL(MainCurrencySettled, 0) + @ScheduleMainCurrencyRemaining	,
										MainCurrencyRemaining		= 0
								WHERE TrainingRegistrationID	= @ReferenceID
								  AND ID						= @ScheduleID

								SET @ReceiptAmount_Temp				= @ReceiptAmount_Temp				- @ScheduleRemaining
								SET @MainCurrencyReceiptAmount_Temp	= @MainCurrencyReceiptAmount_Temp	- @ScheduleMainCurrencyRemaining

							END

							ELSE IF @ReceiptAmount_Temp < @ScheduleRemaining
							BEGIN

								UPDATE GymTrainingRegistrationPaymentSchedule
									SET PaymentSchedualeStatusID	= 'Partially Paid'														,
										Settled						= ISNULL(Settled				, 0) + @ReceiptAmount_Temp				,
										Remaining					= ISNULL(Remaining				, 0) - @ReceiptAmount_Temp				,
										MainCurrencySettled			= ISNULL(MainCurrencySettled	, 0) + @MainCurrencyReceiptAmount_Temp	,
										MainCurrencyRemaining		= ISNULL(MainCurrencyRemaining	, 0) - @MainCurrencyReceiptAmount_Temp
								WHERE TrainingRegistrationID	= @ReferenceID
								  AND ID						= @ScheduleID

								SET @ReceiptAmount_Temp				= 0
								SET @MainCurrencyReceiptAmount_Temp	= 0

							END

						END

						FETCH NEXT FROM GymTrainingPaymentSchedule INTO @ScheduleID , @ScheduleRemaining ,@ScheduleMainCurrencyRemaining

					END

					CLOSE GymTrainingPaymentSchedule
					DEALLOCATE GymTrainingPaymentSchedule

				END

				ELSE
				BEGIN

					SET @ErrorMessage = 'There are transactions receipt amount is more than the amount should be requested : ' + CONVERT(VARCHAR(10),@ReferenceID)

					IF @LanguageID = 2
						SET @ErrorMessage = 'يوجد حركات المبلغ المحصل من العميل اكثر من المبلغ الواجب تحصيله : ' + CONVERT(VARCHAR(10),@ReferenceID)

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @InvoiceTransType = 'Booking'
			BEGIN

				SELECT @BookingID = BookingID
					FROM GymBookingServices
				WHERE ID = @ReferenceID

				UPDATE GymBooking
					SET Settled							= ISNULL(Settled, 0)							+ @NetTotalAfterTax_T				,
						Remaining						= ISNULL(Remaining, 0)							- @NetTotalAfterTax_T				,
						MainCurrencySettled				= ISNULL(MainCurrencySettled, 0)				+ @MainCurrencyNetTotalAfterTax_T	,
						MainCurrencyRemaining			= ISNULL(MainCurrencyRemaining, 0)				- @MainCurrencyNetTotalAfterTax_T
				WHERE ID = @BookingID

				UPDATE GymBookingServices
					SET Settled					= ISNULL(Settled,0)					+ @NetTotalAfterTax_T				,
						Remaining				= ISNULL(Remaining,0)				- @NetTotalAfterTax_T				,
						MainCurrencySettled		= ISNULL(MainCurrencySettled,0)		+ @MainCurrencyNetTotalAfterTax_T	,
						MainCurrencyRemaining	= ISNULL(MainCurrencyRemaining,0)	- @MainCurrencyNetTotalAfterTax_T	
				WHERE BookingID = @BookingID
				  AND ID		= @ReferenceID

				SELECT	@BookingStatusID	= BookingStatusID		,
						@Remaining			= Remaining
					FROM GymBooking
				WHERE ID = @BookingID

				IF @BookingStatusID = 'Approved'
				BEGIN

					IF ISNULL(@Remaining,0) = 0
					BEGIN

						UPDATE GymBooking
							SET BookingStatusID = 'Active'
						WHERE ID = @BookingID

						UPDATE GymBookingScheduleAttendance
							SET SessionStatusID = 'Scheduled'
						WHERE BookingID	= @BookingID
						  AND FromTime	IS NOT NULL
						  AND EmpID		IS NOT NULL

					END

				END

				ELSE
				BEGIN

					SET @ErrorMessage = 'There are transactions receipt amount is more than the amount should be requested : ' + CONVERT(VARCHAR(10),@ReferenceID)

					IF @LanguageID = 2
						SET @ErrorMessage = 'يوجد حركات المبلغ المحصل من العميل اكثر من المبلغ الواجب تحصيله : ' + CONVERT(VARCHAR(10),@ReferenceID)

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT	@TransDate_B		= TransDate			,
						@NumberOfSessions	= NumberOfSessions	, @PackageID		= PackageID		,
						@FromTime			= FromTime			, @ToTime			= ToTime		,
						@DescriptionEn_B	= DescriptionEn		, @DescriptionAr_B	= DescriptionAr	,
						@StartDate			= StartDate			, @EndDate			= EndDate
					FROM GymBooking
				WHERE ID = @BookingID

				EXECUTE	GymBooking_LogAutomatic @CompanyID			,
												@BookingID			, 'Active'			,
												@CreatedDate		, @TransDate_B		,
												@NumberOfSessions	, @PackageID		,
												@FromTime			, @ToTime			,
												@DescriptionEn_B	, @DescriptionAr_B	,
												@StartDate			, @EndDate			,
												'Paid'				, NULL

			END

			FETCH NEXT FROM GymInvoiceTrans INTO	@InvoiceTransID				, @InvoiceTransType					,
													@ReferenceRecordTableName	, @ReferenceID						,
													@NetTotalAfterTax_T			, @MainCurrencyNetTotalAfterTax_T	,
													@FeesAmountAfterTax_T		, @MainCurrencyFeesAmountAfterTax_T	,
													@TaxAmount					, @MainCurrencyTaxAmount

		END

		CLOSE GymInvoiceTrans
		DEALLOCATE GymInvoiceTrans

		EXECUTE LedgerTaxTransactions_PostAutomatic	'GymInvoices_Fees'	, @ID		,  @ID_Journal	,
													@VoucherID			, 'Posted'	,
													NULL				, NULL		, NULL			,
													NULL				, NULL		, NULL			,
													@CompanyID			, @UserID	, @LanguageID

		EXECUTE LedgerTaxTransactions_PostAutomatic	'GymInvoices'	, @ID		,  @ID_Journal	,
													@VoucherID		, 'Posted'	,
													NULL			, NULL		, NULL			,
													NULL			, NULL		, NULL			,
													@CompanyID		, @UserID	, @LanguageID

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

		UPDATE GymInvoices
			SET TransStatusID		= 'Posted'		,
				InvoiceNo			= @InvoiceNo	,
				LedgerVoucherID		= @VoucherID	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymInvoices_FirstApprove


CREATE PROCEDURE [dbo].[GymInvoices_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @InvoiceID				INT					DECLARE @InvoiceNo			VARCHAR(50)
	DECLARE @TransStatusID			VARCHAR(50)			DECLARE @TransDate			DATE
	DECLARE @TransDate_Max			DATE
	
	DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@TransStatusID	= TransStatusID	,
			@TransDate		= TransDate		,
			@InvoiceNo		= InvoiceNo
		FROM GymInvoices
	WHERE ID = @ID 

	IF @TransStatusID = 'Fetched'
	BEGIN
		
		DELETE FROM GymInvoiceTrans
			WHERE InvoiceID						= @ID
			  AND ISNULL(Checked		, 0)	= 0
			  AND ISNULL(ReceiptAmount	, 0)	= 0

		UPDATE GymInvoices
			SET TransStatusID = 'Requested'
		WHERE ID = @ID

		IF @InvoiceNo IN ('****', NULL)
		BEGIN
			
			SET @InvoiceID = NULL

			SELECT @InvoiceID = MAX(ID)
				FROM GymInvoices
			WHERE InvoiceNo <> '****'

			SELECT @TransDate_Max = CONVERT(DATE, TransDate)
				FROM GymInvoices
			WHERE ID = @InvoiceID

			IF @TransDate_Max > CONVERT(DATE, @TransDate)
			BEGIN

				SET @ErrorMessage = 'There are invoice transactions that have been posted after this transaction, please check the transaction date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك حركات فوترة تم ترحيلها بعد هذه الحركة، يرجى التحقق من تاريخ الحركة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Gym invoice status should be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymInvoices_Reject

CREATE PROCEDURE [dbo].[GymInvoices_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ID_Journal				INT
	DECLARE @VoucherID				VARCHAR(50)

	DECLARE @TransStatusID			VARCHAR(50)
	
	DECLARE @ErrorMessage			VARCHAR(255)
		
	SELECT	@TransStatusID	= TransStatusID		,
			@VoucherID		= LedgerVoucherID
		FROM GymInvoices
	WHERE ID = @ID

	IF @TransStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT		, @VoucherID			,
													'GymInvoices'			, @ID					,
													@CompanyID				, @UserID				,
													@LanguageID				, @ErrorMessage	OUTPUT

		DELETE LedgerTaxTransactions
			WHERE ReferenceType		= 'GymInvoices'
			  AND ReferenceRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		UPDATE GymInvoices
			SET TransStatusID	= 'Rejected'	,
				PostedDate		= GETDATE()		,
				PostedUser		= @UserID
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Invoice status should be Fetched or Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب او منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymInvoices_Revoke

CREATE PROCEDURE [dbo].[GymInvoices_Revoke]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TransStatusID							VARCHAR(50)			DECLARE @ReceiptAmount							DECIMAL(18,6)
	DECLARE @GymTransactionsTypeID					VARCHAR(50)			DECLARE @CustID									INT
	DECLARE @TransDate								DATE

	DECLARE	@AccountJournalID						INT					DECLARE	@JournalStatusID						VARCHAR(50)
	DECLARE @VoucherID								VARCHAR(50)			DECLARE	@VoucherDate							DATE

	DECLARE @ReferenceRecordTypeID					VARCHAR(50)			DECLARE @ReferenceRecordTableRecordID			INT
	DECLARE @ReceiptAmount_Trans					DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount				DECIMAL(18,6)
	DECLARE @ReferenceRecordSettled					DECIMAL(18,6)		DECLARE @MainCurrencyReferenceRecordSettled		DECIMAL(18,6)
	DECLARE @ReferenceRecordRemaining				DECIMAL(18,6)		DECLARE @MainCurrencyReferenceRecordRemaining	DECIMAL(18,6)
	
	DECLARE @Seq									INT					DECLARE @LastRevenueRecognition					DATE
	DECLARE @Amount									DECIMAL(18,6)		DECLARE @MainCurrencyAmount						DECIMAL(18,6)
	DECLARE @Settled								DECIMAL(18,6)		DECLARE @MainCurrencyRemaining					DECIMAL(18,6)
	DECLARE @MainCurrencySettled					DECIMAL(18,6)

	DECLARE @ReceiptMethodTypeID					VARCHAR(50)			DECLARE @ReceiptMethodID						INT

	DECLARE @Note									VARCHAR(50)			DECLARE @CreatedUser							INT
	DECLARE @ReferenceDate							DATETIME			DECLARE @ReferenceTableName						VARCHAR(50)
	DECLARE @CreatedDate							DATETIME			DECLARE @ReferenceTableRecordID					INT
	
	DEClARE @GymSubscriptionID						INT
	DECLARE @SubscriptionTypeID						INT					DECLARE @SubscriptionStatusID					VARCHAR(50)
	DECLARE @StartDate								DATETIME			DECLARE @EndDate								DATETIME
	DECLARE @CurrencyID								VARCHAR(4)			DECLARE @NetTotalBeforeDiscount					DECIMAL(18,6)
	DECLARE @TotalDiscount							DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @TaxAmount								DECIMAL(18,6)		DECLARE @NetTotalAfterTax						DECIMAL(18,6)
	DECLARE @Remaining								DECIMAL(18,6)		DECLARE @MainCurrencyAmount_Sub					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)			
	DECLARE @ExchangeRate							DECIMAL(18,6)		DECLARE @DiscountPercentage_Sub					DECIMAL(18,6)

	DECLARE @InvoiceID								INT					DECLARE @TransDate_Max							DATETIME

	DECLARE @TransCount								INT					DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@TransStatusID			= TransStatusID				, @TransDate				= TransDate					,
			@GymTransactionsTypeID	= GymTransactionsTypeID		, @CustID					= CustID					,
			@VoucherID				= LedgerVoucherID			, @ReceiptAmount			= ISNULL(ReceiptAmount, 0)	,
			@ReceiptMethodTypeID	= ReceiptMethodTypeID		, @ReceiptMethodID			= ReceiptMethodID
		FROM GymInvoices
	WHERE ID = @ID

	IF @TransStatusID = 'Posted'
	BEGIN
		
		IF @GymTransactionsTypeID = 'Subscription'
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymInvoiceTrans
			WHERE ReferenceRecordTableName	<> 'GymSubscription'
			  AND InvoiceID					= @ID

			IF ISNULL( @TransCount , 0) > 0
			BEGIN

				SET @ErrorMessage = 'There are transactions are not as subscription'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك حركات ليست من نوع اشتراكات'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SELECT @ReferenceRecordTableRecordID = ReferenceRecordTableRecordID
				FROM GymInvoiceTrans
			WHERE InvoiceID				= @ID
				AND ReferenceRecordTypeID = 'Subscription'

			SELECT @LastRevenueRecognition = LastRevenueRecognition
				FROM GymSubscription
			WHERE ID = @ReferenceRecordTableRecordID

			IF @LastRevenueRecognition IS NOT NULL
			AND @LastRevenueRecognition >= CONVERT(DATE, @TransDate)
			BEGIN

				SET @ErrorMessage = 'There are revenue transactions generated on these invoice transactions'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك حركات إيرادات تم إنشاؤها على حركات الفاتورة هذه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		
		-------- VALIDATION (1) : IF THERE IS INVOICE FOR THIS CUSTOMER 

		--SELECT @TransCount = COUNT(I.ID)
		--		FROM GymInvoices I
		--			INNER JOIN GymInvoiceTrans IT ON I.ID	= IT.InvoiceID
		--			INNER JOIN GymSubscription GS ON GS.ID	= IT.ReferenceRecordTableRecordID
		--	WHERE TransStatusID						IN ('Posted' , 'Fetched')
		--	  AND I.CustID							= @CustID
		--	  AND CONVERT(DATE, TransDate)			> CONVERT(DATE, @TransDate)
		--	  AND @ReferenceRecordTableRecordID		IN (IT.ReferenceRecordTableRecordID )

		DECLARE GymInvoiceTrans CURSOR FOR
			SELECT ReferenceRecordTableRecordID
				FROM GymInvoiceTrans
					WHERE InvoiceID = @ID

		OPEN GymInvoiceTrans
		FETCH NEXT FROM GymInvoiceTrans INTO @ReferenceRecordTableRecordID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SELECT @TransCount = COUNT(I.ID)
				FROM GymInvoices I
					INNER JOIN GymInvoiceTrans IT ON I.ID	= IT.InvoiceID
					INNER JOIN GymSubscription GS ON GS.ID	= IT.ReferenceRecordTableRecordID
			WHERE TransStatusID						IN ('Posted' , 'Fetched')
				AND I.CustID							= @CustID
				AND CONVERT(DATE, TransDate)			> CONVERT(DATE, @TransDate)
				AND IT.ReferenceRecordTableRecordID	= @ReferenceRecordTableRecordID
			
			IF ISNULL( @TransCount , 0) > 0
			BEGIN

				SET @ErrorMessage = 'There are invoice transactions for this customer created after this invoice'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد حركات فوترة لهذا العميل منشأة بعد هذه الفاتورة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM GymInvoiceTrans INTO @ReferenceRecordTableRecordID
			
		END
		
		CLOSE GymInvoiceTrans
		DEALLOCATE GymInvoiceTrans
		
		DECLARE InvoiceTrans CURSOR FOR
			SELECT	ReferenceRecordTypeID		, ReferenceRecordTableRecordID			, 
					ReceiptAmount				, ReferenceRecordSettled				, ReferenceRecordRemaining				,
					MainCurrencyReceiptAmount	, MainCurrencyReferenceRecordSettled	, MainCurrencyReferenceRecordRemaining
				FROM GymInvoiceTrans
					WHERE InvoiceID = @ID
						AND Checked	= 1

		OPEN InvoiceTrans
		FETCH NEXT FROM InvoiceTrans INTO	@ReferenceRecordTypeID		, @ReferenceRecordTableRecordID			,
											@ReceiptAmount_Trans		, @ReferenceRecordSettled				, @ReferenceRecordRemaining				,
											@MainCurrencyReceiptAmount	, @MainCurrencyReferenceRecordSettled	, @MainCurrencyReferenceRecordRemaining	

		WHILE ( @@FETCH_STATUS = 0 )
		BEGIN

			IF @ReferenceRecordTypeID = 'Subscription'
			BEGIN

				SELECT @SubscriptionStatusID = SubscriptionStatusID
					FROM GymSubscription
				WHERE ID = @ReferenceRecordTableRecordID

				IF @SubscriptionStatusID NOT IN ( 'Active' , 'Renew' )
				BEGIN

					SET @ErrorMessage = 'Subscription status should be active'

					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الاشتراك لابد أن تكون فعالة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				SET @TransCount = 0

				SELECT @TransCount = COUNT ( ID )
					FROM GymSubscriptionJournals
				WHERE CustID = @CustID
					AND JournalsStatusID IN ( 'Fetched' , 'Approved' )
					AND GymSubscriptionID = @ReferenceRecordTableRecordID

				IF ISNULL ( @TransCount , 0 ) > 0
				BEGIN

					SET @ErrorMessage = 'There are journal transaction for this subscription'

					IF @LanguageID = 2
						SET @ErrorMessage = 'يوجد حركات تمت على هذا الاشتراك'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @TransCount = 0

				SELECT @TransCount = COUNT(I.ID)
					FROM GymInvoices I
						INNER JOIN GymInvoiceTrans IT ON I.ID = IT.InvoiceID
				WHERE I.ID								<> @ID
					AND I.TransStatusID					= 'Posted'
					AND IT.ReferenceRecordTableRecordID	= @ReferenceRecordTableRecordID

				IF ISNULL(@TransCount , 0 ) = 0
				BEGIN

					UPDATE GymSubscription
						SET SubscriptionStatusID = 'Approved'
					WHERE ID = @ReferenceRecordTableRecordID

				END

				UPDATE GymSubscription
					SET Settled					= Settled				- @ReceiptAmount_Trans				,
						Remaining				= Remaining				+ @ReceiptAmount_Trans				,
						MainCurrencySettled		= MainCurrencySettled	- @MainCurrencyReceiptAmount		,
						MainCurrencyRemaining	= MainCurrencyRemaining + @MainCurrencyReceiptAmount	
				WHERE ID = @ReferenceRecordTableRecordID

				SELECT	@SubscriptionTypeID					= SubscriptionTypeID				,
						@StartDate							= StartDate							, @EndDate							= ISNULL(ExtendedEndDate,EndDate)	, 
						@CurrencyID							= CurrencyID						, @NetTotalBeforeDiscount			= NetTotalBeforeDiscount			, 
						@TotalDiscount						= TotalDiscount						, @NetTotalAfterDiscount			= NetTotalAfterDiscount				, 
						@TaxAmount							= TaxAmount							, @NetTotalAfterTax					= NetTotalAfterTax					, 
						@Remaining							= Remaining							, @MainCurrencyAmount_Sub			= MainCurrencyAmount				, 
						@MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount	, @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax		, 
						@MainCurrencyID						= MainCurrencyID					, @Settled							= Settled							,
						@ExchangeRate						= ExchangeRate						, @DiscountPercentage_Sub			= DiscountPercentage
					FROM GymSubscription
				WHERE ID = @ReferenceRecordTableRecordID

				SET	@Note					= '-'
				SET @ReferenceDate			= NULL
				SET @CreatedDate			= GETDATE()
				SET @CreatedUser			= @UserID
				SET @ReferenceTableName		= 'GymInvoices'
				SET @ReferenceTableRecordID	= @ID

				EXECUTE GymSubscription_LogAutomatic	@CustID							, @ReferenceRecordTableRecordID			,
														@TransDate						, 'Active'								,
														'Revoke Invoice'				, 'الغاء فاتورة رقم'					,
														NULL							, NULL									,
														@SubscriptionTypeID				, NULL									,
														@NetTotalAfterTax				, @StartDate							,
														@EndDate						, NULL									,
														NULL							, NULL									,
														@ErrorMessage	OUTPUT			, @LanguageID							,
														@ReferenceTableName				, @ReferenceTableRecordID				,
														@CreatedUser					, @CreatedDate							,
														@CompanyID						, @Note									,
														NULL							, NULL									,
														'Revoke'						, NULL									,
														NULL							, @MenuID								,
														NULL							, @CurrencyID							,
														@NetTotalBeforeDiscount			, @TotalDiscount						,
														@NetTotalAfterDiscount			, @TaxAmount							,
														@NetTotalAfterTax				, @Remaining							,
														@MainCurrencyAmount_Sub			, @MainCurrencyNetTotalAfterDiscount	,
														@MainCurrencyNetTotalAfterTax	, NULL									,
														@MainCurrencyID					, @Settled								,
														@ExchangeRate					, @DiscountPercentage_Sub				,
														NULL							, NULL

				DECLARE SubscriptionPaymentSchedule CURSOR FOR
					SELECT	Seq		, Amount	, Settled	, MainCurrencyAmount	, MainCurrencyRemaining	, MainCurrencySettled
						FROM GymSubscriptionPaymentSchedule
							WHERE GymSubscriptionID						=  @ReferenceRecordTableRecordID
								AND SubscriptionPaymentScheduleStatusID	=  'Active'
								AND PaymentSchedualeStatusID			<> 'Created'
								AND ReferenceTableName					=	'GymSubscriptionTypes'
								--AND ReferenceTableRecordID				=	@ReferenceRecordTableRecordID
								ORDER BY SEQ DESC

				OPEN SubscriptionPaymentSchedule
				FETCH NEXT FROM SubscriptionPaymentSchedule INTO @Seq	, @Amount	, @Settled	, @MainCurrencyAmount	, @MainCurrencyRemaining , @MainCurrencySettled

				WHILE ( @@FETCH_STATUS = 0 )
				BEGIN

					IF @ReceiptAmount_Trans >= @Settled
					BEGIN

						UPDATE GymSubscriptionPaymentSchedule
							SET Settled						= 0						,
								Remaining					= @Amount				,
								MainCurrencySettled			= 0						,
								MainCurrencyRemaining		= @MainCurrencyAmount	,
								PaymentSchedualeStatusID	= 'Created'
						WHERE GymSubscriptionID	= @ReferenceRecordTableRecordID
							AND Seq				= @Seq

						SET @ReceiptAmount_Trans		= @ReceiptAmount_Trans - @Settled

						SET @MainCurrencyReceiptAmount	= @MainCurrencyReceiptAmount - @MainCurrencySettled

					END

					ELSE 
					IF	@ReceiptAmount_Trans < @Settled
					AND @ReceiptAmount_Trans > 0
					BEGIN

						UPDATE GymSubscriptionPaymentSchedule
							SET Settled						= Settled				- @ReceiptAmount_Trans 			,
								Remaining					= Remaining				+ @ReceiptAmount_Trans			,
								MainCurrencySettled			= MainCurrencySettled	- @MainCurrencyReceiptAmount	,
								MainCurrencyRemaining		= MainCurrencyRemaining + @MainCurrencyReceiptAmount	
						WHERE GymSubscriptionID	=  @ReferenceRecordTableRecordID
							AND Seq				= @Seq

						SET @ReceiptAmount_Trans = 0

						SET @MainCurrencyReceiptAmount	= 0

						SELECT @MainCurrencyRemaining = MainCurrencyRemaining
							FROM GymSubscriptionPaymentSchedule
						WHERE GymSubscriptionID	=  @ReferenceRecordTableRecordID
							AND Seq				= @Seq

						IF @MainCurrencyRemaining = @MainCurrencyAmount
						BEGIN

							UPDATE GymSubscriptionPaymentSchedule
								SET PaymentSchedualeStatusID = 'Created'
							WHERE GymSubscriptionID	= @ReferenceRecordTableRecordID
								AND Seq				= @Seq

						END

						ELSE IF @MainCurrencyRemaining < @MainCurrencyAmount
						BEGIN

							UPDATE GymSubscriptionPaymentSchedule
								SET PaymentSchedualeStatusID = 'Partially Paid'
							WHERE GymSubscriptionID	= @ReferenceRecordTableRecordID
								AND Seq				= @Seq

						END

					END

					FETCH NEXT FROM SubscriptionPaymentSchedule INTO @Seq	, @Amount , @Settled	, @MainCurrencyAmount , @MainCurrencyRemaining , @MainCurrencySettled
				END

				CLOSE SubscriptionPaymentSchedule
				DEALLOCATE SubscriptionPaymentSchedule

			END

			ELSE
			IF @ReferenceRecordTypeID = 'Subscription Journals'
			BEGIN

				SELECT @GymSubscriptionID = GymSubscriptionID
					FROM GymSubscriptionJournals
				WHERE ID = @ReferenceRecordTableRecordID

				UPDATE GymSubscription
					SET Settled					= Settled				- @ReceiptAmount_Trans			,
						Remaining				= Remaining				,--+ @ReceiptAmount_Trans			,
						MainCurrencySettled		= MainCurrencySettled	- @MainCurrencyReceiptAmount	,
						MainCurrencyRemaining	= MainCurrencyRemaining --+ @MainCurrencyReceiptAmount	
				WHERE ID = @GymSubscriptionID

				SELECT	@SubscriptionTypeID					= SubscriptionTypeID				,
						@StartDate							= StartDate							, @EndDate							= ISNULL(ExtendedEndDate,EndDate)	, 
						@CurrencyID							= CurrencyID						, @NetTotalBeforeDiscount			= NetTotalBeforeDiscount			, 
						@TotalDiscount						= TotalDiscount						, @NetTotalAfterDiscount			= NetTotalAfterDiscount				, 
						@TaxAmount							= TaxAmount							, @NetTotalAfterTax					= NetTotalAfterTax					, 
						@Remaining							= Remaining							, @MainCurrencyAmount_Sub			= MainCurrencyAmount				, 
						@MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount	, @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax		, 
						@MainCurrencyID						= MainCurrencyID					, @Settled							= Settled							,
						@ExchangeRate						= ExchangeRate						, @DiscountPercentage_Sub			= DiscountPercentage
					FROM GymSubscription
				WHERE ID = @GymSubscriptionID

				SET	@Note					= '-'
				SET @ReferenceDate			= NULL
				SET @CreatedDate			= GETDATE()
				SET @CreatedUser			= @UserID
				SET @ReferenceTableName		= 'GymInvoices'
				SET @ReferenceTableRecordID	= @ID

				EXECUTE GymSubscription_LogAutomatic	@CustID							, @GymSubscriptionID					,
														@TransDate						, 'Active'								,
														'Revoke Invoice'				, 'الغاء فاتورة رقم'					,
														NULL							, NULL									,
														@SubscriptionTypeID				, NULL									,
														@NetTotalAfterTax				, @StartDate							,
														@EndDate						, NULL									,
														NULL							, NULL									,
														@ErrorMessage	OUTPUT			, @LanguageID							,
														@ReferenceTableName				, @ReferenceTableRecordID				,
														@CreatedUser					, @CreatedDate							,
														@CompanyID						, @Note									,
														NULL							, NULL									,
														'Revoke'						, NULL									,
														NULL							, @MenuID								,
														NULL							, @CurrencyID							,
														@NetTotalBeforeDiscount			, @TotalDiscount						,
														@NetTotalAfterDiscount			, @TaxAmount							,
														@NetTotalAfterTax				, @Remaining							,
														@MainCurrencyAmount_Sub			, @MainCurrencyNetTotalAfterDiscount	,
														@MainCurrencyNetTotalAfterTax	, NULL									,
														@MainCurrencyID					, @Settled								,
														@ExchangeRate					, @DiscountPercentage_Sub				,
														NULL							, NULL

				DECLARE SubscriptionPaymentSchedule CURSOR FOR
					SELECT	Seq					, Amount				, Settled				, 
							MainCurrencyAmount	, MainCurrencyRemaining	, MainCurrencySettled
						FROM GymSubscriptionPaymentSchedule
							WHERE GymSubscriptionID						=	@GymSubscriptionID
								AND SubscriptionPaymentScheduleStatusID	=	'Canceled'
								AND PaymentSchedualeStatusID				<>	'Created'
								AND ReferenceTableName					=	'GymSubscriptionJournals'
								AND ReferenceTableRecordID				=	@ReferenceRecordTableRecordID
								ORDER BY SEQ DESC

				OPEN SubscriptionPaymentSchedule
				FETCH NEXT FROM SubscriptionPaymentSchedule INTO 
							@Seq				, @Amount					, @Settled				,
							@MainCurrencyAmount	, @MainCurrencyRemaining	, @MainCurrencySettled

				WHILE ( @@FETCH_STATUS = 0 )
				BEGIN

					IF @ReceiptAmount_Trans >= @Settled
					BEGIN

						UPDATE GymSubscriptionPaymentSchedule
							SET Settled						= 0						,
								Remaining					= @Amount				,
								MainCurrencySettled			= 0						,
								MainCurrencyRemaining		= @MainCurrencyAmount	,
								PaymentSchedualeStatusID	= 'Created'
						WHERE GymSubscriptionID	= @GymSubscriptionID
							AND Seq				= @Seq

						SET @ReceiptAmount_Trans		= @ReceiptAmount_Trans - @Settled

						SET @MainCurrencyReceiptAmount	= @MainCurrencyReceiptAmount - @MainCurrencySettled

					END

					ELSE 
					IF	@ReceiptAmount_Trans < @Settled
					AND @ReceiptAmount_Trans > 0
					BEGIN

						UPDATE GymSubscriptionPaymentSchedule
							SET Settled						= Settled				- @ReceiptAmount_Trans 			,
								Remaining					= Remaining				+ @ReceiptAmount_Trans			,
								MainCurrencySettled			= MainCurrencySettled	- @MainCurrencyReceiptAmount	,
								MainCurrencyRemaining		= MainCurrencyRemaining + @MainCurrencyReceiptAmount	
						WHERE GymSubscriptionID	= @GymSubscriptionID
							AND Seq				= @Seq

						SET @ReceiptAmount_Trans = 0

						SET @MainCurrencyReceiptAmount	= 0

						SELECT @MainCurrencyRemaining = MainCurrencyRemaining
							FROM GymSubscriptionPaymentSchedule
						WHERE GymSubscriptionID	=  @GymSubscriptionID
							AND Seq				= @Seq

						IF @MainCurrencyRemaining = @MainCurrencyAmount
						BEGIN

							UPDATE GymSubscriptionPaymentSchedule
								SET PaymentSchedualeStatusID = 'Created'
							WHERE GymSubscriptionID	= @GymSubscriptionID
								AND Seq				= @Seq

						END

						ELSE IF @MainCurrencyRemaining < @MainCurrencyAmount
						BEGIN

							UPDATE GymSubscriptionPaymentSchedule
								SET PaymentSchedualeStatusID = 'Partially Paid'
							WHERE GymSubscriptionID	= @GymSubscriptionID
								AND Seq				= @Seq

						END

					END

					FETCH NEXT FROM SubscriptionPaymentSchedule INTO @Seq	, @Amount , @Settled	, @MainCurrencyAmount , @MainCurrencyRemaining , @MainCurrencySettled
				END

				CLOSE SubscriptionPaymentSchedule
				DEALLOCATE SubscriptionPaymentSchedule

			END

			FETCH NEXT FROM InvoiceTrans INTO	@ReferenceRecordTypeID		, @ReferenceRecordTableRecordID			,
												@ReceiptAmount_Trans		, @ReferenceRecordSettled				, @ReferenceRecordRemaining				,
												@MainCurrencyReceiptAmount	, @MainCurrencyReferenceRecordSettled	, @MainCurrencyReferenceRecordRemaining	

		END

		CLOSE InvoiceTrans
		DEALLOCATE InvoiceTrans

		-------- VALIDATION (3) : Receipt Method >> Not supported, when the type of account paid has custody or Cheque
		--IF @ReceiptMethodID IS NOT NULL
		--BEGIN

		--	IF @ReceiptMethodTypeID <> 'Cash' 
		--	BEGIN

		--		SET @ErrorMessage = 'Not supported, when the type of account paid has custody , Cheque , Bank Transfer or Card'

		--		IF @LanguageID = 2
		--			SET @ErrorMessage = 'غير مدعوم ، عندما يكون نوع الحساب المدفوع له عهدة ، شيك ، تحويل بنكي او بطاقة'

		--		RAISERROR(@ErrorMessage , 18 , 1)
		--		RETURN

		--	END

		--END
		---------- VALIDATION (4) : Multi Receipt Method >> Not supported, when the type of account paid has custody or Cheque
		--ELSE IF @ReceiptMethodID IS NULL
		--BEGIN

		--	SET @TransCount = 0

		--	SELECT @TransCount = COUNT(ID)
		--		FROM GymInvoiceReceiptTrans
		--	WHERE InvoiceID = @ID
		--	  AND ReceiptMethodTypeID <> 'Cash' 

		--	IF @TransCount > 0
		--	BEGIN

		--		SET @ErrorMessage = 'Not supported, when the type of account paid has custody , Cheque , Bank Transfer or Card'

		--		IF @LanguageID = 2
		--			SET @ErrorMessage = 'غير مدعوم ، عندما يكون نوع الحساب المدفوع له عهدة ، شيك ، تحويل بنكي او بطاقة'

		--		RAISERROR(@ErrorMessage , 18 , 1)
		--		RETURN

		--	END

		--END

		--- VALIDATION (5) : Validate Voucher

		BEGIN

			SELECT	@AccountJournalID	= ID				,
					@JournalStatusID	= JournalStatusID	,
					@VoucherDate		= VoucherDate
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF DBO.LedgerPeriod_CheckStatus(@CompanyID , @VoucherDate) = 0
			BEGIN

				SET @ErrorMessage = ' Financial Year Stoped, Closed Or Not Exists'
									+ 'Voucher ID : ' + @VoucherID

				IF @LanguageID = 2
					SET @ErrorMessage = '  السنة المالية متوقفة، مغلقة أو غير موجودة '
										+ ' رقم القيد : ' + @VoucherID

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF DBO.LedgerPeriod_CheckStatus(@CompanyID , @VoucherDate) = 1
			BEGIN

				SET @ErrorMessage = ' Period Stoped, Closed Or Not Exists'
									+ 'Voucher ID : ' + @VoucherID

				IF @LanguageID = 2
					SET @ErrorMessage = ' الفترة متوقفة، مغلقة أو غير موجودة '
										+ ' رقم القيد : ' + @VoucherID

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM AccountJournalTrans
			WHERE AccountJournalID = @AccountJournalID
				AND ((DBO.LedgerPeriod_CheckStatus(TransCompanyID , @VoucherDate) = 0
				AND ISNULL(Closing , 0 ) = 0 AND ISNULL(Opening , 0 ) = 0)
				OR (DBO.LedgerPeriod_CheckStatus(TransCompanyID , @VoucherDate) = 1
					AND ISNULL(Closing , 0 ) = 0 AND ISNULL(Opening , 0 ) = 0))

			IF ISNULL(@TransCount, 0 ) > 0
			BEGIN

				SET @ErrorMessage = ' Period Stoped, Closed Or Not Exists'
											+ 'Voucher ID : ' + @VoucherID 
			
				IF @LanguageID = 2
					SET @ErrorMessage = ' الفترة متوقفة، مغلقة أو غير موجودة '
											+ ' رقم القيد : ' + @VoucherID 
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM AccountJournalTrans
			WHERE AccountJournalID		= @AccountJournalID
				AND BankReconciliation	= 1

			IF ISNULL(@TransCount, 0 ) > 0
			BEGIN

				SET @ErrorMessage = 'This Journal Has Bank Reconcilation'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هذا الدفتر له مصالحة بنكية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			-- #### #### Validate Voucher #### #### END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(D.ID)
				FROM AccountJournalTrans T
						INNER JOIN AccountJournalTransDetails D ON D.AccountJournalTransID = T.ID
			WHERE T.AccountJournalID	= @AccountJournalID
				AND T.AccountTypeID		= 'Customer'
				AND T.Settled				> 0
				AND D.ReferenceTableName NOT IN('GymInvoiceReceiptTrans' , 'GymInvoices')

			IF ISNULL(@TransCount, 0 ) > 0
			BEGIN

				SET @ErrorMessage = 'This Journal Has Settled Invoice'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هذا الدفتر به فواتير تسوية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			DELETE FROM Dimensions
				WHERE AccountJournalID	= @AccountJournalID

			DELETE FROM AccountJournalTransDetails
				WHERE AccountJournalID	= @AccountJournalID

			DELETE FROM AccountJournalTrans
				WHERE AccountJournalID	= @AccountJournalID

			DELETE FROM LedgerFeesTransactions
				WHERE AccountJournalID	= @AccountJournalID
			  
			EXECUTE LedgerTaxTransactions_RevokeAutomatic	'GymInvoices_Fees'	, @ID			, NULL			,
															NULL				, NULL			, NULL			,
															NULL				, NULL			, NULL			,
															@CompanyID			, @UserID		, @LanguageID
		
			EXECUTE LedgerTaxTransactions_RevokeAutomatic	'GymInvoices'	, @ID				, NULL			,
															NULL			, NULL				, NULL			,
															NULL			, NULL				, NULL			,
															@CompanyID		, @UserID			, @LanguageID

			UPDATE AccountJournals
				SET JournalStatusID = 'Created'	,
					PostedDate		= NULL		,
					PostedUser		= NULL
			WHERE VoucherID = @VoucherID

		END

		UPDATE GymInvoices
			SET TransStatusID	= 'Fetched'	,
				PostedUser		= NULL		,
				PostedDate		= NULL
		WHERE ID = @ID

		--EXECUTE GymInvoices_Clear NULL , @ID , @CompanyID , @UserID , @LanguageID
	
	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be posted'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مرحلة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymInvoices_SendSecretCode

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[GymInvoices_SendSecretCode]
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @TransCode						VARCHAR(50)
	DECLARE	@TransStatusID					VARCHAR(50)				DECLARE	@TransDate					DATE
	DECLARE	@CustID							INT						DECLARE	@ReceiptAmount				DECIMAL(18,6)				
	DECLARE	@SecretCode						VARCHAR(50)				DECLARE	@Mobile						VARCHAR(50)
	DECLARE @ErrorMessage					VARCHAR(255)			DECLARE @SMSCode					VARCHAR(255)
	DECLARE	@Date							DATE					DECLARE @CustomerName				VARCHAR(255)
	DECLARE @UserName						VARCHAR(255)
	DECLARE @OTPLogCount					INT

	SELECT	@TransStatusID			= TransStatusID					, @TransDate				= TransDate					, 
			@ReceiptAmount			= ISNULL(ReceiptAmount , 0)		, @CustID					= CustID					,
			@SecretCode				= SecretCode
		FROM GymInvoices
	WHERE ID = @ID

	-----VALIDATION (1) : CHECK CUSTOMER IS DEFINED 
	IF ISNULL(@CustID , '') = '' 
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ادخال العميل  ' 
		ELSE
			SET @ErrorMessage = 'Please Enter the Customer  ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	-----VALIDATION (2) : CHECK CUSTOMER MOBILE IS DEFINED 
	SELECT  @Mobile			 = Mobile		,
			@CustomerName	= DescriptionEn
		FROM CustTable
	WHERE ID = @CustID

	IF ISNULL(@Mobile , '') = '' 
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم العميل غير مدخل يرجى ادخاله  ' 
		ELSE
			SET @ErrorMessage = 'Please Enter Customer Mobile ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	ELSE
	BEGIN

		

		-----VALIDATION (3) : CHECK IF THERE IS OTP LOG(S) 
		SELECT @OTPLogCount = COUNT(ID) 
			FROM SysOtpLogs
		WHERE ReferenceTableName	= 'GymInvoices'
		AND ReferenceRecordID		= @ID 
		AND ReferenceUserID			= @CustID

		IF ISNULL(@OTPLogCount ,0) > 0
		BEGIN
			UPDATE SysOtpLogs
				SET LogStatusID = 'Closed'
			WHERE ReferenceTableName	= 'GymInvoices'
			AND ReferenceRecordID		= @ID 
			AND ReferenceUserID			= @CustID 
		END

		-------IF EVERY THING IS OK 
		SET @SMSCode	= (SELECT SUBSTRING( CONVERT(varchar(255), NEWID()), 0, 5))
		SET @Date		= (SELECT GETDATE())
		
		SELECT @UserName = UserName 
			FROM SysUser 
		WHERE ID = @UserID

		EXECUTE SysOtpLogs_CreateAutomatic
		 @CompanyID		, 'Created'		, 'GymInvoices'		, 
		 @ID			, 'Customer'	, @CustomerName		, 
		 @CustID		, @Date			, @Mobile			, 
		 @SMSCode		, Null			, Null				,
		 @UserID		, @UserName	
		
		
	END
END



-- SQL_STORED_PROCEDURE GymInvoices_Validate



CREATE PROCEDURE [dbo].[GymInvoices_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @TransStatusID								VARCHAR(50)				DECLARE @CurrencyID									VARCHAR(4)
	DECLARE @TransDate									DATETIME				DECLARE @PaymentTermID								INT
	DECLARE @GymTransactionsTypeID						VARCHAR(50)				DECLARE @ReceiptMethodTypeID						VARCHAR(50)
	DECLARE @ReceiptMethodID							INT						DECLARE @ReceiptAccountCode							VARCHAR(50)
	DECLARE @ReceiptAccountTypeID						VARCHAR(50)				DECLARE @ReceiptAccountID							INT
	DECLARE	@ReceiptCurrencyID							VARCHAR(4)				DECLARE @CouponID									INT

	DECLARE @CouponStatusID								VARCHAR(50)				DECLARE	@RemainingAmount							DECIMAL(18,6)
	DECLARE @ExpiryDate									DATE					DECLARE @ExpireDateCheck							DATE

	DECLARE @CashierID									INT						DECLARE @CashierStatusID							VARCHAR(50)
	DECLARE @CashierMangaedByUser						INT						DECLARE @CashierEmpID								INT			

	DECLARE	@CustodyStatusID							VARCHAR(50)				

	DECLARE @ReferenceRecordAmount						DECIMAL(18,6)			DECLARE @ReceiptAmount_Validation					DECIMAL(18,6)
	DECLARE @ReferenceRecordSettled						DECIMAL(18,6)			DECLARE @ReferenceRecordRemaining					DECIMAL(18,6)
	
	DECLARE @ReceiptPercentage							DECIMAL(18,2)
	DECLARE @NumberOfDays								INT						DECLARE @AutomaticReceipt							BIT

	DECLARE	@NetTotalAfterTax 							DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterTax 				DECIMAL(18,6)
	DECLARE @ReceiptAmount								DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount					DECIMAL(18,6)
	DECLARE @NetTotalAfterTax_Sum						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax_Sum			DECIMAL(18,6)
	DECLARE @FeesAmountAfterTax_Sum						DECIMAL(18,6)			DECLARE @MainCurrencyFeesAmountAfterTax_Sum			DECIMAL(18,6)
	DECLARE @TotalReceiptAmount							DECIMAL(18,6)			DECLARE @TotalMainCurrencyReceiptAmount				DECIMAL(18,6)

	DECLARE @TransID									INT
	DECLARE @TransCount									INT						DECLARE	@ErrorMessage								VARCHAR(250)

	SELECT	@TransStatusID					= TransStatusID							, @CurrencyID					= CurrencyID								,
			@TransDate						= TransDate								, @PaymentTermID				= PaymentTermID								,
			@GymTransactionsTypeID			= GymTransactionsTypeID					, @ReceiptMethodID				= ReceiptMethodID							,
			@ReceiptMethodTypeID			= ReceiptMethodTypeID					, @ReceiptAccountTypeID			= ReceiptAccountTypeID						,
			@ReceiptAccountCode				= ReceiptAccountCode					, @ReceiptAccountID				= ReceiptAccountID							,
			@ReceiptCurrencyID				= ReceiptCurrencyID						, @ReceiptAmount				= ReceiptAmount								,
			@NetTotalAfterTax				= ISNULL(NetTotalAfterTax, 0)			, @MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax,0)	, 
			@MainCurrencyReceiptAmount		= ISNULL(MainCurrencyReceiptAmount,0)	, @CouponID						= CouponID
		FROM GymInvoices
	WHERE ID = @ID

	IF @TransStatusID = 'Requested'
	BEGIN
		
		DELETE FROM GymInvoiceTrans
			WHERE InvoiceID						= @ID
			  AND ISNULL(Checked		, 0)	= 0
			  AND ISNULL(ReceiptAmount	, 0)	= 0
		   
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymInvoiceTrans
		WHERE InvoiceID			= @ID
		  AND ((Checked			= 1
			AND ReceiptAmount	= 0)
			OR (Checked			= 0
			AND ReceiptAmount	> 0))

		IF ISNULL(@TransCount , 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are transactions in which the amount of the receipt is zero'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد حركات مبلغ الاستلام فيها صفر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymInvoiceTrans
		WHERE InvoiceID			= @ID
		  AND Checked			= 1
		  AND ReceiptAmount		> TotalRemaining

		IF ISNULL(@TransCount , 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are transactions in which the amount of the receipt is greater than the amount remaining'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد حركات مبلغ الاستلام فيها اكثر من المبلغ المتبقي'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM GymInvoiceTrans
		WHERE InvoiceID = @ID
			
		IF ISNULL(@TransCount , 0) = 0
		BEGIN

			SET @ErrorMessage = 'There is no records in invoice trans'
				
			IF @LanguageID = 2
				SET @ErrorMessage = 'لاتوجد حركات للفاتورة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @NetTotalAfterTax_Sum				= 0
		SET @MainCurrencyNetTotalAfterTax_Sum	= 0

		SELECT	@NetTotalAfterTax_Sum				= SUM(ISNULL(NetTotalAfterTax				, 0))	,
				@MainCurrencyNetTotalAfterTax_Sum	= SUM(ISNULL(MainCurrencyNetTotalAfterTax	, 0))	,
				@FeesAmountAfterTax_Sum				= SUM(ISNULL(FeesAmountAfterTax				, 0))	,
				@MainCurrencyFeesAmountAfterTax_Sum	= SUM(ISNULL(MainCurrencyFeesAmountAfterTax	, 0))
			FROM GymInvoiceTrans
		WHERE InvoiceID			= @ID
		  AND Checked			= 1
		  AND ReceiptAmount		> 0

		IF ISNULL(@NetTotalAfterTax_Sum, 0) + ISNULL(@FeesAmountAfterTax_Sum, 0) <> ISNULL(@NetTotalAfterTax, 0)
		BEGIN

			SET @ErrorMessage = 'Net Total After Tax In Header Is Not Equal The Transaction Net Total After Tax'

			IF @LanguageID = 2
				SET @ErrorMessage = ' قيمة المبلغ الإجمالي بعد الضريبة بالرئيسي لاتساوى قيمة المبلغ الإجمالي بعد الضريبة بالحركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@MainCurrencyNetTotalAfterTax_Sum, 0) + ISNULL(@MainCurrencyFeesAmountAfterTax_Sum, 0) <> ISNULL(@MainCurrencyNetTotalAfterTax, 0)
		BEGIN

			SET @ErrorMessage = 'Main Currency Net Total After Tax In Header Is Not Equal The Transaction Main Currency Net Total After Tax'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة المبلغ الإجمالي بعد الضريبة بالعمله الرئيسيه بالرئيسي لاتساوى قيمة المبلغ الإجمالي بعد الضريبة  بالعمله الرئيسيه بالحركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount	= 0

		SELECT @TransCount	= COUNT(ID)
			FROM GymInvoiceReceiptTrans
		WHERE InvoiceID = @ID

		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			
			SELECT	@TotalReceiptAmount				= SUM(ISNULL(ReceiptAmount,0))					,
					@TotalMainCurrencyReceiptAmount	= SUM(ISNULL(MainCurrencyReceiptAmount , 0))
				FROM GymInvoiceReceiptTrans
			WHERE InvoiceID = @ID

			EXECUTE CustPaymentTerms_ReceiptMethodValidation	@PaymentTermID							, NULL									,
																@MainCurrencyNetTotalAfterTax			, @TotalMainCurrencyReceiptAmount		,
																@ReceiptAmount_Validation	OUTPUT		,
																@NumberOfDays				OUTPUT		, @ReceiptPercentage			OUTPUT	,
																@AutomaticReceipt			OUTPUT		,
																@CompanyID								, @UserID								,
																@LanguageID								, @ErrorMessage					OUTPUT
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @TotalReceiptAmount <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Receipt amount should be equal Net Total After Tax'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @TotalMainCurrencyReceiptAmount <> @MainCurrencyNetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Main Currency Receipt amount should be equal Main Currency Net Total After Tax'
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF ISNULL(@TransCount , 0) = 0 
		BEGIN
		
			EXECUTE CustPaymentTerms_ReceiptMethodValidation	@PaymentTermID						, NULL									,
																@MainCurrencyNetTotalAfterTax		, @MainCurrencyReceiptAmount			,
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

			IF @ReceiptAmount <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Receipt amount should be equal Net Total After Tax'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyReceiptAmount <> @MainCurrencyNetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Main Currency Receipt amount should be equal Main Currency Net Total After Tax'
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
		END

		SET @TransCount	= 0

		SELECT @TransCount = COUNT(ID)
			FROM GymInvoiceReceiptTrans
		WHERE InvoiceID	= @ID

		IF ISNULL(@TransCount , 0)			= 0 
			AND (  @ReceiptMethodID			IS NOT NULL 
				OR @ReceiptMethodTypeID		IS NOT NULL
				OR @ReceiptAccountTypeID	IS NOT NULL
				OR @ReceiptAccountCode		IS NOT NULL
				OR @ReceiptAccountID		IS NOT NULL
				OR @ReceiptAmount			> 0	)
		BEGIN
				
			IF @ReceiptMethodID				IS NULL 
				OR @ReceiptMethodTypeID		IS NULL
				OR @ReceiptAccountTypeID	IS NULL
				OR @ReceiptAccountCode		IS NULL
				OR @ReceiptAccountID		IS NULL
				OR @ReceiptAmount			<= 0
				OR @ReceiptCurrencyID		IS NULL
			BEGIN

				SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
				
				IF @LanguageID = 2
					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ReceiptCurrencyID <> @CurrencyID
			BEGIN

				SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

				IF @LanguageID = 2
					SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@ReceiptAmount , 0) <= 0
			BEGIN
			
				SET @ErrorMessage = 'Receipt Amount is Zero'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
			BEGIN
			
				SET @ErrorMessage = 'Main Currency Receipt Amount is Zero'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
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

				IF @ReceiptMethodTypeID = 'Cash'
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
				
				ELSE IF @ReceiptMethodTypeID = 'Coupon'
				BEGIN
					
					IF @ReceiptAccountTypeID <> 'Ledger'
					BEGIN

						SET @ErrorMessage =  ' When Method Type is Coupon the Receipt Account Type must be Ledger '
				
						IF @LanguageID = 2
							SET @ErrorMessage =  'عندما يكون نوع الاستلام كوبون يجب ان يكون نوع حساب الاستلام هو حسابات '
					
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
				
					IF @ReceiptMethodID IS NULL 
					BEGIN 

						IF @LanguageID = 1
							SET @ErrorMessage =  'Receipt Method is not defined'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage =  'طريقة الاستلام غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END 
			
					IF @CouponID IS NULL 
					BEGIN 
				
						SET @ErrorMessage =  'Please Select Coupon'
				
						IF @LanguageID = 2
							SET @ErrorMessage =  'الرجاء اختيار كوبون '
					
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					
					SET @ExpireDateCheck = GETDATE()

					SELECT	@CouponStatusID		= CouponStatusID	,
							@ExpiryDate			= ExpiryDate		,
							@RemainingAmount	= RemainingAmount
						FROM SalesCoupons
					WHERE ID = @CouponID

					IF CONVERT(DATE,@ExpiryDate) <= CONVERT(DATE,@ExpireDateCheck)
					BEGIN
			
						
						SET @ErrorMessage = ' This Coupon is Expired '
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'صلاحية هذا الكوبون منتهية'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF (@CouponStatusID ) <> 'Sold'
					BEGIN
						
						SET @ErrorMessage =  'This Coupon is not sold'
						
						IF @LanguageID = 2
							SET @ErrorMessage =  ' الكوبون غير مباع '
					
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @RemainingAmount < @ReceiptAmount
					BEGIN
						
						SET @ErrorMessage =  'Remainig Amount IN Coupon less than Receipt Amount '
						
						IF @LanguageID = 2
							SET @ErrorMessage =  'الرصيد المتبقي في الكوبون اقل من قيمة الشراء '
					
						RAISERROR(@ErrorMessage , 18 , 1)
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
			IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier')
			BEGIN
				
				SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank or Cashier'
					
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك او كاشير'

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
					
				SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
				
				IF @LanguageID = 2
					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount	= 0

			SELECT @TransCount = COUNT(ID)
				FROM GymInvoiceReceiptTrans
			WHERE InvoiceID			= @ID
			  AND ReceiptCurrencyID <> @CurrencyID
			
			IF ISNULL(@TransCount, 0) > 0
			BEGIN

				SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

				IF @LanguageID = 2
					SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			DECLARE GymInvoiceReceiptTrans CURSOR FOR  
				SELECT ID
					FROM GymInvoiceReceiptTrans
						WHERE InvoiceID = @ID

			OPEN GymInvoiceReceiptTrans

			FETCH NEXT FROM GymInvoiceReceiptTrans INTO @TransID
			
			WHILE @@FETCH_STATUS = 0   
			BEGIN
			
				EXECUTE GymInvoiceReceipts_Validate @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
				FETCH NEXT FROM GymInvoiceReceiptTrans INTO @TransID
			
			END

			CLOSE GymInvoiceReceiptTrans   
			DEALLOCATE GymInvoiceReceiptTrans
		
		END

	END

	ELSE 
	BEGIN

		SET @ErrorMessage = 'Gym Invoice status should be requested' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة فاتورة النادي لابد أن تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymModifications_Clear

CREATE PROCEDURE [dbo].[GymModifications_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ModificationStatusID	VARCHAR(50)

	DECLARE @ErrorMessage			NVARCHAR(250)

	SELECT	@ModificationStatusID = ModificationStatusID
		FROM GymSubscriptionModifications
	WHERE ID = @ID

	IF @ModificationStatusID  = 'Fetched'
	BEGIN

		UPDATE GymSubscriptionModifications
			SET ModificationStatusID = 'Created'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymModifications_Create


-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: < 4/3/2021 
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymModifications_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @CustID						INT					DECLARE @SubscriptionID				INT
	DECLARE @MedicalTestID				VARCHAR(50)			DECLARE @SubscriptionTypeID			INT
	DECLARE @DescriptionEn				VARCHAR(255)		DECLARE @DescriptionAr				NVARCHAR(255)
	DECLARE @OldStartDate				DATE				DECLARE @OldEndDate					DATE
	DECLARE @NewStartDate				DATE				DECLARE @NewEndDate					DATE

	DECLARE @SubscriptionStatusID		VARCHAR(50)			DECLARE @SubscriptionTypeID_Sub		INT
	DECLARE @StartDate					DATE				DECLARE @EndDate					DATE
	DECLARE @MedicalTest_Sub			BIT					DECLARE @NumberOfDays				INT

	DECLARE @CreatedDate				DATETIME			DECLARE @CreatedUser				INT
	DECLARE @ReferenceTableName			VARCHAR(50)			DECLARE @ReferenceTableRecordID		INT

	DECLARE @PeriodTypeID				VARCHAR(50)			DECLARE @PeriodValue				INT

	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@CustID			= CustID			, @SubscriptionTypeID	= SubscriptionTypeID	,
			@SubscriptionID	= SubscriptionID	, @MedicalTestID		= MedicalTestID			, 
			@DescriptionEn	= DescriptionEn		, @DescriptionAr		= DescriptionAr			,
			@OldStartDate	= OldStartDate		, @OldEndDate			= OldEndDate			, 
			@NewStartDate	= NewStartDate		, @NewEndDate			= NewEndDate
		FROM GymSubscriptionModifications
	WHERE ID = @ID

	--- (VALIDATION 1 ): CHECK IF THE CUSTOMER NOT DEFINED

	IF @CustID IS NULL
	BEGIN

		SET @ErrorMessage = 'Customer is not defined'

		IF @LanguageID = 2
			SET @ErrorMessage = ' العميل غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--- (VALIDATION 3 ): CHECK IF THE SUBSCRIPTION IS NOT ACTIVE

	SELECT	@SubscriptionStatusID	= SubscriptionStatusID				,
			@SubscriptionTypeID_Sub	= SubscriptionTypeID				,
			@StartDate				= StartDate							,
			@EndDate				= ISNULL(ExtendedEndDate,EndDate)	,
			@MedicalTest_Sub		= MedicalTest
		FROM GymSubscription
	WHERE ID = @SubscriptionID

	IF @SubscriptionTypeID_Sub <> @SubscriptionTypeID
		SET @SubscriptionTypeID = @SubscriptionTypeID_Sub

	IF @StartDate <> @OldStartDate
		SET @OldStartDate = @StartDate

	IF @EndDate <> @OldEndDate
		SET @OldEndDate = @EndDate

	--- (VALIDATION 4 ): CHECK IF THE SUBSCRIPTION IS ALREADY START

	IF	@NewStartDate	IS NOT NULL
	AND @OldStartDate	> CONVERT(DATE,GETDATE())
	BEGIN

		SELECT	@PeriodTypeID	= PeriodTypeID	,
				@PeriodValue	= PeriodValue
			FROM GymSubscriptionTypes  
		WHERE ID = @SubscriptionTypeID

		IF @PeriodTypeID = 'Daily'
			SET @NewEndDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @NewStartDate ) )

		ELSE IF @PeriodTypeID = 'Weekly'
			SET @NewEndDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @NewStartDate ) )

		ELSE IF @PeriodTypeID = 'Monthly'
			SET @NewEndDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @NewStartDate ) )

		ELSE IF @PeriodTypeID = 'Yearly'
			SET @NewEndDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @NewStartDate ) )

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymSubscriptionJournals
		WHERE GymSubscriptionID = @SubscriptionID
		  AND JournalTypeID IN ( 'Gift' , 'Punishment' )

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SELECT @NumberOfDays = SUM(NumberOfDays)
				FROM GymSubscriptionJournals
			WHERE GymSubscriptionID = @SubscriptionID
			  AND JournalTypeID		= 'Gift'
			  AND JournalsStatusID	= 'Approved'

			SET @NewEndDate = DATEADD(DAY,ISNULL(@NumberOfDays,0),@NewEndDate)

			SELECT @NumberOfDays = SUM(NumberOfDays)
				FROM GymSubscriptionJournals
			WHERE GymSubscriptionID = @SubscriptionID
			  AND JournalTypeID		= 'Punishment'
			  AND JournalsStatusID	= 'Approved'

			SET @NumberOfDays = @NumberOfDays * -1

			SET @NewEndDate = DATEADD(DAY,ISNULL(@NumberOfDays,0),@NewEndDate)

		END

		UPDATE GymSubscriptionModifications
			SET NewEndDate = @NewEndDate
		WHERE ID = @ID

	END

	UPDATE GymSubscriptionModifications
		SET ModificationStatusID = 'Fetched'
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GymModifications_FinalApprove


CREATE PROCEDURE [dbo].[GymModifications_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ModificationStatusID	VARCHAR(50)
	DECLARE @CustID					INT						DECLARE @SubscriptionTypeID		INT
	DECLARE @SubscriptionID			INT						DECLARE @MedicalTestID			VARCHAR(50)
	DECLARE @DescriptionEn			VARCHAR(250)			DECLARE @DescriptionAr			NVARCHAR(255)
	DECLARE @OldStartDate			DATE					DECLARE @OldEndDate				DATE
	DECLARE @NewStartDate			DATE					DECLARE @NewEndDate				DATE

	DECLARE @StartDate				DATE					DECLARE @EndDate				DATE
	DECLARE @MedicalTest_Sub		BIT

	DECLARE @CreatedDate			DATETIME				DECLARE @CreatedUser			INT
	DECLARE @ReferenceTableName		VARCHAR(250)			DECLARE @ReferenceTableRecordID	INT

	DECLARE @ErrorMessage			NVARCHAR(250)

	SELECT	@ModificationStatusID	= ModificationStatusID	,
			@CustID					= CustID				, @SubscriptionTypeID	= SubscriptionTypeID	,
			@SubscriptionID			= SubscriptionID		, @MedicalTestID		= MedicalTestID			, 
			@DescriptionEn			= DescriptionEn			, @DescriptionAr		= DescriptionAr			,
			@OldStartDate			= OldStartDate			, @OldEndDate			= OldEndDate			, 
			@NewStartDate			= NewStartDate			, @NewEndDate			= NewEndDate
		FROM GymSubscriptionModifications
	WHERE ID = @ID

	SELECT	@StartDate				= StartDate							,
			@EndDate				= ISNULL(ExtendedEndDate,EndDate)	,
			@MedicalTest_Sub		= MedicalTest
		FROM GymSubscription
	WHERE ID = @SubscriptionID

	IF @ModificationStatusID  = 'Requested'
	BEGIN

		IF	@NewStartDate	IS NOT NULL
		AND @OldStartDate	> CONVERT(DATE,GETDATE())
		BEGIN

			UPDATE GymSubscription
				SET StartDate		= @NewStartDate		,
					EndDate			= @NewEndDate		,
					LastUpdatedDate	= GETDATE()
			WHERE ID = @SubscriptionID

		END

		IF	@MedicalTestID		= 'Allow'
		AND @MedicalTest_Sub	= 0
		BEGIN

			UPDATE GymSubscription
				SET MedicalTest		= 1			,
					LastUpdatedDate	= GETDATE()
			WHERE ID = @SubscriptionID

		END

		ELSE IF	@MedicalTestID	= 'Ignore'
		AND @MedicalTest_Sub	= 1
		BEGIN

			UPDATE GymSubscription
				SET MedicalTest		= 0			,
					LastUpdatedDate	= GETDATE()
			WHERE ID = @SubscriptionID

		END

		UPDATE GymSubscriptionModifications
			SET ModificationStatusID = 'Approved'
		WHERE ID = @ID
		
		SET @CreatedDate			= GETDATE()
		SET @CreatedUser			= @UserID
		SET @ReferenceTableName		= 'GymSubscriptionModifications'
		SET @ReferenceTableRecordID	= @ID

		EXECUTE GymSubscription_LogAutomatic	@CustID						, @SubscriptionID			,	
												@CreatedDate				, 'Active'					,
												@DescriptionEn				, @DescriptionAr			,
												NULL						, NULL						,
												@SubscriptionTypeID			, NULL						,
												NULL						, @StartDate				,	
												@EndDate					, NULL						,	
												NULL						, NULL						,
												@ErrorMessage	OUTPUT		, @LanguageID				,
												@ReferenceTableName			, @ReferenceTableRecordID	,
												@CreatedUser				, @CreatedDate				,
												@CompanyID					, NULL						,
												NULL						, NULL						,
												'Modification'				, NULL						,
												NULL						, @MenuID					,
												NULL						, NULL						,
												NULL						, NULL						,
												NULL						, NULL						,
												NULL						, NULL						,
												NULL						, NULL						,
												NULL						, NULL						,
												NULL						, NULL						,
												NULL						, NULL						,
												NULL						, NULL

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymModifications_FirstApprove


CREATE PROCEDURE [dbo].[GymModifications_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ModificationStatusID	VARCHAR(50)

	DECLARE @ErrorMessage			NVARCHAR(250)

	SELECT	@ModificationStatusID = ModificationStatusID
		FROM GymSubscriptionModifications
	WHERE ID = @ID

	IF @ModificationStatusID  = 'Fetched'
	BEGIN

		UPDATE GymSubscriptionModifications
			SET ModificationStatusID = 'Requested'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymModifications_Validate


CREATE PROCEDURE [dbo].[GymModifications_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ModificationStatusID	VARCHAR(50)
	DECLARE @SubscriptionTypeID		INT
	DECLARE @SubscriptionID			INT
	DECLARE @OldStartDate			DATE
	DECLARE @OldEndDate				DATE
	DECLARE @NewStartDate			DATE

	DECLARE @SubscriptionStatusID	VARCHAR(50)

	DECLARE @ErrorMessage			NVARCHAR(250)

	SELECT	@ModificationStatusID	= ModificationStatusID	,
			@SubscriptionTypeID		= SubscriptionTypeID	,
			@SubscriptionID			= SubscriptionID		,
			@OldStartDate			= OldStartDate			, 
			@OldEndDate				= OldEndDate			,
			@NewStartDate			= NewStartDate
		FROM GymSubscriptionModifications
	WHERE ID = @ID

	IF @ModificationStatusID  = 'Requested'
	BEGIN

		IF @OldStartDate		IS NULL
		OR @OldEndDate			IS NULL
		OR @SubscriptionTypeID	IS NULL
		OR @SubscriptionID		IS NULL
		BEGIN

			SET @ErrorMessage = 'Please check subscription information, and check subscription into subscription screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى التحقق من معلومات الاشتراك ، والتحقق من الاشتراك في شاشة الاشتراكات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SELECT @SubscriptionStatusID = SubscriptionStatusID
			FROM GymSubscription
		WHERE ID = @SubscriptionID

		IF @SubscriptionStatusID <> 'Active'
		BEGIN

			SET @ErrorMessage = 'This subscription is not active'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا الاشتراك غير فعال'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF	@NewStartDate	IS NOT NULL
		AND @OldStartDate	<= CONVERT(DATE,GETDATE())
		BEGIN

			SET @ErrorMessage = 'This subscription has already started, the subscription start date cannot be modified'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا الاشتراك بدأ بالفعل، لا يمكن تعديل تاريخ بداية الاشتراك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymPackages_Create

CREATE PROCEDURE [dbo].[GymPackages_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @DescriptionEn			NVARCHAR(250)	DECLARE @DescriptionAr			NVARCHAR(250)
	DECLARE @Active					DECIMAL(18,6)	DECLARE @CalculatedPrice		DECIMAL(18,6)

	DECLARE @TotalPrice				INT

	SELECT @DescriptionEn	= DescriptionEn		, @DescriptionAr	= DescriptionAr		, 
		   @Active			= Active			, @CalculatedPrice	= CalculatedPrice	
		FROM GymPackages
	WHERE ID = @ID

	SELECT @TotalPrice = SUM(TotalPrice)
		FROM GymPackageServices
	WHERE PackageID = @ID

	UPDATE GymPackages
		SET CalculatedPrice = @TotalPrice
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GymPackageService_Create

CREATE PROCEDURE [dbo].[GymPackageService_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ProductID					INT						DECLARE @ProductID_K			INT
	DECLARE @Qty						INT						DECLARE @Qty_K					INT
	DECLARE @UnitPrice					DECIMAL(18,6)			DECLARE @UnitPrice_K			DECIMAL(18,6)
	DECLARE @TotalPrice					DECIMAL(18,6)			DECLARE @TotalPrice_K			DECIMAL(18,6)
	DECLARE @ProductKitID				INT						
	DECLARE @TimeService				BIT

	DECLARE @ProductTypeID				VARCHAR(50)
	DECLARE @CountID					INT

	DECLARE @ProductID_PSD				INT 
	DECLARE @SubProductID				INT

	DECLARE @PackageID					INT
	DECLARE @TotalPrice_D				DECIMAL(18,6)
	DECLARE @UnitPrice_D				DECIMAL(18,6)
	
	SELECT @ProductID		= ProductID		, 
		   @Qty				= Qty			, 
		   @UnitPrice		= UnitPrice		, 
		   @TotalPrice		= TotalPrice	, 
		   @ProductKitID	= ProductKitID	, 
		   @TimeService		= TimeService	,
		   @PackageID		= PackageID
		FROM GymPackageServices
	WHERE ID = @ID

	SELECT @ProductTypeID	= ProductTypeID	
		FROM InvProducts
	WHERE ID = @ProductID

	IF @ProductTypeID = 'Kit'
	BEGIN
		
		SELECT @CountID = COUNT(ID)
			FROM GymPackageServiceKits
		WHERE PackageServiceID	= @ID

		IF ISNULL(@CountID,0) = 0
		BEGIN

			INSERT INTO GymPackageServiceKits
				(	ProductID		, Qty			, UnitPrice		, TotalPrice				, PackageServiceID	, CompanyID	)

			SELECT	SubProductID	, Qty * @Qty	, SalesPrice	, Qty * @Qty * SalesPrice	, @ID				, @CompanyID
				FROM InvProductKitDetails
			WHERE ProductID = @ProductID

		END

		ELSE
		IF ISNULL(@CountID,0) > 0
		BEGIN
			
			SELECT @TotalPrice_D	= SUM(TotalPrice)	,
			   @UnitPrice_D		= SUM(UnitPrice)
			FROM GymPackageServiceKits
			WHERE PackageServiceID = @ID

		END

		DELETE FROM GymPackageServiceKits WHERE ID = 32

		SELECT @TotalPrice_D	= SUM(TotalPrice)	,
			   @UnitPrice_D		= SUM(UnitPrice)
		FROM GymPackageServiceKits
		WHERE PackageServiceID = @ID

		UPDATE GymPackageServices
			SET TotalPrice	= @TotalPrice_D		,
				UnitPrice	= @UnitPrice_D
		WHERE ID = @ID

	END
END

	--ELSE
	--IF @ProductTypeID <> 'Kit'
	--BEGIN
		
	--	SELECT @CountID = COUNT(ID)
	--		FROM GymPackageServiceKits
	--	WHERE PackageServiceID	= @ID
	--	AND   ProductID			= @ProductID
	--	AND	  ProductID			= (	SELECT SubProductID 
	--									FROM InvProductKitDetails
	--								WHERE ProductID = @ProductID )

	--	IF ISNULL(@CountID,0) = 0
	--	BEGIN

	--		INSERT INTO GymPackageServiceKits
	--				(	ProductID		, Qty	, UnitPrice		, TotalPrice	, PackageServiceID	, CompanyID		)

	--		VALUES	(	@ProductID		, @Qty	, @UnitPrice	, @TotalPrice	, @ID				, @CompanyID	)

	--	END
	--END

	--SELECT @TotalPrice = SUM(TotalPrice)
	--	FROM GymPackageServices
	--WHERE PackageID = @PackageID

	--UPDATE GymPackages
	--	SET CalculatedPrice = @TotalPrice
	--WHERE ID = @PackageID



-- SQL_STORED_PROCEDURE GymPackageServiceDetails_Create

CREATE PROCEDURE [dbo].[GymPackageServiceDetails_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ProductID			INT
	DECLARE @Qty				INT
	DECLARE @UnitPrice			DECIMAL(18,6)
	DECLARE @TotalPrice			DECIMAL(18,6)

	DECLARE @FromQty			INT
	DECLARE @ToQty				INT
	DECLARE @UnitPrice_PSDP		DECIMAL(18,6)

	SELECT @ProductID		= ProductID		, 
		   @Qty				= Qty			, 
		   @UnitPrice		= UnitPrice		, 
		   @TotalPrice		= TotalPrice
		FROM GymPackageServiceKits
	WHERE ID = @ID

	--DECLARE PackageServiceDetailsPrice CURSOR FOR
	--	SELECT FromQty		, ToQty		, UnitPrice
	--		FROM GymPackageServicePrices
	--			WHERE PackageServiceID = @ID

	--OPEN PackageServiceDetailsPrice

	--FETCH NEXT FROM PackageServiceDetailsPrice INTO @FromQty	, @ToQty	, @UnitPrice_PSDP

	--WHILE (@@FETCH_STATUS = 0)
	--BEGIN

	--	IF @Qty BETWEEN @FromQty AND @ToQty
	--	BEGIN

	--		UPDATE GymBookingServiceDetails
	--			SET UnitPrice	= @UnitPrice_PSDP			,
	--				TotalPrice	= @UnitPrice_PSDP * @Qty	
	--		WHERE ID = @ID

	--	END

	--	FETCH NEXT FROM PackageServiceDetailsPrice INTO @FromQty	, @ToQty	, @UnitPrice_PSDP

	--END

	--CLOSE PackageServiceDetailsPrice
	--DEALLOCATE PackageServiceDetailsPrice

END



-- SQL_STORED_PROCEDURE GymRevenue_Clear

CREATE PROCEDURE [dbo].[GymRevenue_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	DECLARE @SubRevenueStatus		VARCHAR(50)

	DECLARE @ErrorMessage			VARCHAR(255)

	SELECT @SubRevenueStatus	= RevenueStatusID 			
		FROM GymRevenues
	WHERE ID = @ID

	IF @SubRevenueStatus = 'Fetched' 
	BEGIN

		DELETE FROM GymRevenueTrans
			WHERE RevenueID = @ID 

		UPDATE GymRevenues
			SET RevenueStatusID					= 'Created'	,
				TotalRevenueAmount				= 0			,
				MainCurrencyTotalRevenueAmount	= 0 
		WHERE ID = @ID 

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Revenue status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لابد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
		
	END

END



-- SQL_STORED_PROCEDURE GymRevenue_Create

CREATE PROCEDURE [dbo].[GymRevenue_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @RevenueStatusID					VARCHAR(50)			DECLARE @RevenueCode						VARCHAR(50)		
	DECLARE @UntilDate							DATETIME			DECLARE @GymTransactionsTypeID				VARCHAR(50)

	DECLARE	@RevenueSeqID						INT

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyID						VARCHAR(4)

	DECLARE	@TotalRevenueAmount					DECIMAL(18,6)		DECLARE @MainCurrencyTotalRevenueAmount		DECIMAL(18,6)

	DECLARE @ErrorMessage						VARCHAR(255)

	SELECT	@RevenueCode			= RevenueCode				, 
			@RevenueStatusID		= RevenueStatusID			, 
			@UntilDate				= Untildate					,
			@GymTransactionsTypeID	= GymTransactionsTypeID		,
			@CurrencyID				= CurrencyID
		FROM GymRevenues
	WHERE ID = @ID

	IF @RevenueStatusID = 'Created' 
	BEGIN

		IF @RevenueCode = '****'
		BEGIN

			SELECT @RevenueSeqID = RevenueSeqID 
				FROM GymParameter
			WHERE ID = 1
				
			IF @RevenueSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Gym Revenue Sequence is not defined in Gym Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل ارباح الاشتراكات غير معرف فى متغيرات النادي' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@RevenueSeqID			,
													@CompanyID				, @UntilDate			, 
													@RevenueCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE GymRevenues
				SET RevenueCode = @RevenueCode					
			WHERE ID = @ID

		END

		IF CONVERT(DATE, @Untildate) > CONVERT(DATE, GETDATE())
		BEGIN

			SET @ErrorMessage = 'The date of making profits is greater than todays date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ تحقيق الارباح اكبر من تاريخ اليوم'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		--IF @GymTransactionsTypeID IN ( 'All' , 'Subscription' )
		--	EXECUTE GymRevenue_Fetch	NULL  , @ID  , @CompanyID  , @UserID  , @LanguageID

		--############# Currency ################# START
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @UntilDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GymRevenues
				SET MainCurrencyID	= @MainCurrencyID	,
					ExchangeRate	= @ExchangeRate
			WHERE ID = @ID

		END
		--### ### ### ### ### Currency ### ### ### ### ###  END

	END

	SET @TotalRevenueAmount				= 0
	SET @MainCurrencyTotalRevenueAmount = 0

	SELECT	@TotalRevenueAmount				= SUM(RevenueAmount)				, 
			@MainCurrencyTotalRevenueAmount = SUM(MainCurrencyRevenueAmount)
		FROM GymRevenueTrans
	WHERE RevenueID = @ID

	UPDATE GymRevenues
		SET TotalRevenueAmount				= @TotalRevenueAmount				,
			MainCurrencyTotalRevenueAmount	= @MainCurrencyTotalRevenueAmount
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GymRevenue_Fetch


CREATE PROCEDURE [dbo].[GymRevenue_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @UntilDate								DATE				DECLARE @RevenueStatusID						VARCHAR(50)
	DECLARE @CurrencyID								VARCHAR(4)			DECLARE @GymTransactionsTypeID					VARCHAR(50)
	
	DECLARE @LastRevenueRecognition					DATE				DECLARE @StartDate								DATE
	DECLARE @GymSubscriptionID						INT					DECLARE @ExchangeRate							DECIMAL(18,6)
	DECLARE @SubscriptionCode						VARCHAR(50)			DECLARE @SubscriptionStatusID					VARCHAR(50)
	DECLARE @LastFreezeFromDate						DATE				DECLARE @LastFreezeToDate						DATE
	DECLARE @EndDate								DATE				DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)		DECLARE @ActualFreezingDays						INT
	DECLARE @TotalRevenueAmount_Sub					DECIMAL(18,6)		DECLARE @MainCurrencyTotalRevenueAmount_Sub		DECIMAL(18,6)

	DECLARE @RevenueAmountPerDay					DECIMAL(18,6)		DECLARE @MainCurrencyRevenueAmountPerDay		DECIMAL(18,6)
	DECLARE @RevenueAmount							DECIMAL(18,6)		DECLARE @MainCurrencyRevenueAmount				DECIMAL(18,6)
	DECLARE @TotalRevenueAmount						DECIMAL(18,6)		DECLARE @MainCurrencyTotalRevenueAmount			DECIMAL(18,6)
	DECLARE @NumberOfDays_Rev						INT					DECLARE @MainCurrencyID							VARCHAR(4)

	DECLARE @UntilDate_Temp							DATE				DECLARE @FromDate								DATE
	DECLARE @UntilDate_Year							INT					DECLARE @LastRevenueRecognition_Year			INT

	DECLARE @ErrorMessage							VARCHAR(255)

	SELECT	@UntilDate				= CONVERT(DATE, UntilDate)	,
			@RevenueStatusID		= RevenueStatusID			,
			@CurrencyID				= CurrencyID				,
			@GymTransactionsTypeID	= GymTransactionsTypeID		,
			@MainCurrencyID			= MainCurrencyID
		FROM GymRevenues
	WHERE ID = @ID

	IF @RevenueStatusID = 'Created'
	BEGIN

		IF @GymTransactionsTypeID IN ('Subscription' , 'All')
		BEGIN

			SET @UntilDate_Year = YEAR(@UntilDate)

			DECLARE Subscriptions CURSOR FOR
				SELECT	S.ID								, CONVERT(DATE, LastRevenueRecognition)			, SubscriptionCode									,
						SubscriptionStatusID				, CONVERT(DATE, StartDate)						, CONVERT(DATE, EndDate)							,
						CONVERT(DATE, LastFreezeFromDate)	, CONVERT(DATE, LastFreezeToDate)				, ISNULL(ActualFreezingDays,0)						,
						ISNULL(S.RevenueAmountPerDay,0)		, ISNULL(S.MainCurrencyRevenueAmountPerDay,0)	, NetTotalAfterDiscount								,
						S.MainCurrencyNetTotalAfterDiscount	, ISNULL(S.TotalRevenueAmount,0)				, ISNULL(S.MainCurrencyTotalRevenueAmount,0)		,
						ExchangeRate
					FROM GymSubscription S
							INNER JOIN GymSubscriptionTypes ST ON ST.ID = S.SubscriptionTypeID
						WHERE SubscriptionStatusID																						IN('Active','Renew','Freezed','Closed')
						  AND CONVERT(DATE, ISNULL(LastRevenueRecognition, DATEADD (DAY,ISNULL(ST.GracePeriodToCancel, 0), StartDate)))	<= CONVERT(DATE, @UntilDate)
						  AND CONVERT(DATE, ISNULL(LastRevenueRecognition, DATEADD (DAY,ISNULL(ST.GracePeriodToCancel, 0), StartDate)))	< CONVERT(DATE, EndDate)
						  AND CurrencyID																								= @CurrencyID
						  AND NetTotalAfterDiscount																						> TotalRevenueAmount
			OPEN Subscriptions

			FETCH NEXT FROM Subscriptions INTO	@GymSubscriptionID					, @LastRevenueRecognition			, @SubscriptionCode						, 
												@SubscriptionStatusID				, @StartDate						, @EndDate								, 
												@LastFreezeFromDate					, @LastFreezeToDate					, @ActualFreezingDays					, 
												@RevenueAmountPerDay				, @MainCurrencyRevenueAmountPerDay	, @NetTotalAfterDiscount				,
												@MainCurrencyNetTotalAfterDiscount	, @TotalRevenueAmount_Sub			, @MainCurrencyTotalRevenueAmount_Sub	,
												@ExchangeRate

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @NumberOfDays_Rev					= 0
				SET @UntilDate_Temp						= @UntilDate
				SET @RevenueAmount						= 0
				SET @MainCurrencyRevenueAmount			= 0
				SET @TotalRevenueAmount					= 0
				SET @MainCurrencyTotalRevenueAmount		= 0

				SET @LastRevenueRecognition_Year = YEAR(DATEADD(DAY, 1, ISNULL(@LastRevenueRecognition, DATEADD(DAY, -1, @StartDate))))

				IF @LastRevenueRecognition_Year <> @UntilDate_Year
				BEGIN
					
					SET @ErrorMessage = 'The year of last revenue recognition not equal year of Until Date '

					IF @LanguageID = 2
						SET @ErrorMessage = 'The year of last revenue recognition not equal year of Until Date '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @LastRevenueRecognition IS NULL
					SET @FromDate = @StartDate
				ELSE
					SET @FromDate = DATEADD(DAY, 1, @LastRevenueRecognition)

				IF @UntilDate_Temp > @EndDate
					SET @UntilDate_Temp = @EndDate

				IF @LastFreezeToDate IS NOT NULL
				BEGIN
					
					IF @LastFreezeFromDate > @FromDate
					BEGIN
						
						IF @LastFreezeFromDate > @UntilDate_Temp
							SET @NumberOfDays_Rev = DATEDIFF(DAY, @FromDate, @UntilDate_Temp) + 1

						ELSE IF @UntilDate_Temp BETWEEN @LastFreezeFromDate AND @LastFreezeToDate
							SET @NumberOfDays_Rev = DATEDIFF(DAY, @FromDate, @LastFreezeFromDate)

						ELSE IF @UntilDate_Temp > @LastFreezeToDate
							SET @NumberOfDays_Rev = DATEDIFF(DAY, @FromDate, @LastFreezeFromDate) + DATEDIFF(DAY, @LastFreezeToDate, @UntilDate_Temp)

					END

					ELSE IF @FromDate BETWEEN @LastFreezeFromDate AND @LastFreezeToDate
					BEGIN
						
						IF @UntilDate_Temp BETWEEN @LastFreezeFromDate AND @LastFreezeToDate
							SET @NumberOfDays_Rev = 0

						ELSE IF @UntilDate_Temp > @LastFreezeToDate
							SET @NumberOfDays_Rev = DATEDIFF(DAY, @LastFreezeToDate, @UntilDate_Temp)

					END

					ELSE IF @FromDate > @LastFreezeToDate
						SET @NumberOfDays_Rev = DATEDIFF(DAY, @FromDate, @UntilDate_Temp) + 1
					
				END

				ELSE
				BEGIN

					SET @NumberOfDays_Rev = DATEDIFF(DAY, @FromDate, @UntilDate_Temp) + 1

				END

				IF @NumberOfDays_Rev > 0
				BEGIN
				
					IF @UntilDate_Temp >= @EndDate
					BEGIN

						SET @RevenueAmount				= @NetTotalAfterDiscount				- ISNULL(@TotalRevenueAmount_Sub, 0)
						SET @MainCurrencyRevenueAmount	= @MainCurrencyNetTotalAfterDiscount	- ISNULL(@MainCurrencyTotalRevenueAmount_Sub, 0)

					END

					ELSE
					BEGIN

						SET @RevenueAmount					= @NumberOfDays_Rev * @RevenueAmountPerDay
						SET @RevenueAmount					= DBO.Currency_GetRoundedValue(@RevenueAmount , @CurrencyID , -1)

						SET @MainCurrencyRevenueAmount		= @NumberOfDays_Rev * @MainCurrencyRevenueAmountPerDay
						SET @MainCurrencyRevenueAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmount , @MainCurrencyID	, -1)

					END

					INSERT INTO GymRevenueTrans
						(	CompanyID					, RevenueID						, CurrencyID					,
							RevenueAmount				, ExchangeRate					, MainCurrencyID				,
							MainCurrencyRevenueAmount	, NumberOfDays					, ReferenceRevenueAmountPerDay	,
							ReferenceRecordCode			,
							ReferenceRecordTypeID		, ReferenceRecordTableRecordID	, ReferenceRecordTableName		)

					VALUES
						(	@CompanyID					, @ID							, @CurrencyID					,
							@RevenueAmount				, @ExchangeRate					, @MainCurrencyID				,
							@MainCurrencyRevenueAmount	, @NumberOfDays_Rev				, @RevenueAmountPerDay			,
							@SubscriptionCode			,
							'Subscription'				, @GymSubscriptionID			, 'GymSubscription'				)

				END

				FETCH NEXT FROM Subscriptions INTO	@GymSubscriptionID					, @LastRevenueRecognition			, @SubscriptionCode						, 
													@SubscriptionStatusID				, @StartDate						, @EndDate								, 
													@LastFreezeFromDate					, @LastFreezeToDate					, @ActualFreezingDays					, 
													@RevenueAmountPerDay				, @MainCurrencyRevenueAmountPerDay	, @NetTotalAfterDiscount				,
													@MainCurrencyNetTotalAfterDiscount	, @TotalRevenueAmount_Sub			, @MainCurrencyTotalRevenueAmount_Sub	,
													@ExchangeRate

			END

			CLOSE Subscriptions
			DEALLOCATE Subscriptions

			DELETE FROM GymRevenueTrans
				WHERE RevenueID					= @ID
				  AND RevenueAmount				= 0
				  AND MainCurrencyRevenueAmount	= 0

		END
		
		SET @TotalRevenueAmount				= 0
		SET @MainCurrencyTotalRevenueAmount	= 0

		SELECT	@TotalRevenueAmount				= SUM(ISNULL(RevenueAmount				, 0))	, 
				@MainCurrencyTotalRevenueAmount	= SUM(ISNULL(MainCurrencyRevenueAmount	, 0))
			FROM GymRevenueTrans
		WHERE RevenueID = @ID
	
		SET @TotalRevenueAmount					= DBO.Currency_GetRoundedValue(@TotalRevenueAmount				, @CurrencyID		, -1)
		SET @MainCurrencyTotalRevenueAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyTotalRevenueAmount	, @MainCurrencyID	, -1)

		UPDATE GymRevenues
			SET RevenueStatusID					= 'Fetched'							,
				TotalRevenueAmount				= @TotalRevenueAmount				,
				MainCurrencyTotalRevenueAmount	= @MainCurrencyTotalRevenueAmount
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مُنشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymRevenue_FinalApprove

CREATE PROCEDURE [dbo].[GymRevenue_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @DescriptionAr							VARCHAR(250)			DECLARE @GymTransactionsTypeID						VARCHAR(50)
	DECLARE @DescriptionEn							VARCHAR(250)			DECLARE @Untildate									DATE
	DECLARE @ReferenceDate							DATE					DECLARE @RevenueStatusID							VARCHAR(50)
	DECLARE	@ReferenceJournalID						INT						DECLARE @CreatedDate								DATE
	DECLARE @ReferenceDocument						VARCHAR(50)				DECLARE @ReferenceTableRecordID						INT
	DECLARE	@Createduser							VARCHAR(50)				DECLARE @MainCurrencyTotalRevenueAmount				DECIMAL(18,6)
	DECLARE @ReferenceTableName						VARCHAR(50)				DECLARE @Note										VARCHAR(500)
	
	DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE @RevenueLedgerAccountID					INT						DECLARE @PrepaidRevenueSubscriptionLedgerAccountID	INT

	DECLARE @SubscriptionStatusID					VARCHAR(50)				DECLARE @LastFreezeToDate							DATE
	DECLARE @EndDate								DATE					DECLARE @LastRevenueRecognition						DATE
	DECLARE	@LastFreezeFromDate						DATE					DECLARE @StartDate									DATE

	DECLARE @ReferenceRecordTableName				VARCHAR(50)
	DECLARE @ReferenceRecordTypeID					VARCHAR(50)				DECLARE @ReferenceRecordTableRecordID				INT
	DECLARE @TotalRevenueAmount_Trans				DECIMAL(18,6)			DECLARE @MainCurrencyTotalRevenueAmount_Trans		DECIMAL(18,6)	
	DECLARE @RevenueAmount							DECIMAL(18,6)			DECLARE @MainCurrencyRevenueAmount					DECIMAL(18,6)

	DECLARE @Revenue								DECIMAL(18,6)			DECLARE @MainCurrencyRevenue						DECIMAL(18,6)
	DECLARE @RevenueCode							VARCHAR(50)				DECLARE @TotalRevenueAmount							DECIMAL(18,6)

	DECLARE @LedgerAccountID_OUT					INT
	DECLARE @ID_Journal								INT						DECLARE @ID_Journal_Trans							INT	
	DECLARE @JournalNameID							INT
	DECLARE @VoucherID								VARCHAR(50)
	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE	@ExchangeRate								DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)
	DECLARE @DescriptionEn_Trans					NVARCHAR(250)			DECLARE @DescriptionAr_Trans						NVARCHAR(250)	

	DECLARE @UntilDate_Temp							DATE					DECLARE @FromDate									DATE

	DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@RevenueCode			= RevenueCode			, @Untildate						= CONVERT(DATE, UntilDate)			,
			@TotalRevenueAmount		= TotalRevenueAmount	, @RevenueStatusID					= RevenueStatusID					,
			@CurrencyID				= CurrencyID			, @DescriptionAr					= DescriptionAr						,
			@DescriptionEn			= DescriptionEn			, @GymTransactionsTypeID			= GymTransactionsTypeID				,
			@VoucherID				= LedgerVoucherID		, @MainCurrencyTotalRevenueAmount	= MainCurrencyTotalRevenueAmount
		FROM GymRevenues
	WHERE ID = @ID

	SELECT	@RevenueLedgerAccountID						= RevenueSubscriptionLedgerAccountID			,
			@PrepaidRevenueSubscriptionLedgerAccountID	= PrepaidRevenueSubscriptionLedgerAccountID
		FROM GymParameter
	WHERE ID = 1

	IF @RevenueStatusID = 'Requested'
	BEGIN

		--### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= '-'
			SET @ReferenceDate			= NULL
			SET @ReferenceDocument		= NULL
			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymRevenues'
			SET @ReferenceTableRecordID	= @ID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT @JournalNameID = SubscriptionJournalNameID
					FROM GymParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal name ID is NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID = @RevenueCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @Untildate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			,
														@DescriptionEn		, @DescriptionAr			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT

			END

			ELSE
			BEGIN

				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @Untildate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @GymTransactionsTypeID IN ('Subscription','All')
		BEGIN

			SET @DescriptionAr_Trans = ISNULL(@DescriptionAr , ' ') + ' - ' + ' Gym Subscription revenue  : ' 
																+' - In ' + CONVERT( VARCHAR(50) , @Untildate)
				
			SET @DescriptionEn_Trans = ISNULL(@DescriptionEn , ' ') + ' - ' + ' ارباح اشتراك النادي  : ' 
																+' - في ' + CONVERT( VARCHAR(50) , @Untildate)

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal								, @VoucherID									,
																@ID_Journal_Trans		OUTPUT			, 0												,
																'Ledger'								, @RevenueLedgerAccountID						,
																0										, @TotalRevenueAmount							,
																0										, @MainCurrencyTotalRevenueAmount				,
																@CurrencyID								, @ExchangeRate									,
																NULL									, NULL											,
																NULL									, 
																@DescriptionEn_Trans					, @DescriptionAr_Trans							, 
																NULL									, NULL											, 
																NULL									, NULL											, 
																NULL									,
																NULL									, NULL											, 
																NULL									,
																0										, 0												,
																NULL									, 
																NULL									, NULL											,
																NULL									, NULL											,
																NULL									, NULL											,
																NULL									, NULL											,
																NULL									,
																@ReferenceTableName						, @ReferenceTableRecordID						,
																''										,
																@LedgerAccountID_OUT	OUTPUT			, @OffsetLedgerAccountID_OUT	OUTPUT			,
																@CompanyID								, @UserID										,
																@LanguageID								, @ErrorMessage					OUTPUT

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal								, @VoucherID									,
																@ID_Journal_Trans		OUTPUT			, 0												,
																'Ledger'								, @PrepaidRevenueSubscriptionLedgerAccountID	,
																@TotalRevenueAmount						, 0												,
																@MainCurrencyTotalRevenueAmount			, 0												,
																@CurrencyID								, @ExchangeRate									,
																NULL									, NULL											,
																NULL									, 
																@DescriptionEn_Trans					, @DescriptionAr_Trans							, 
																NULL									, NULL											, 
																NULL									, NULL											, 
																NULL									,
																NULL									, NULL											, 
																NULL									,
																0										, 0												,
																NULL									, 
																NULL									, NULL											,
																NULL									, NULL											, 
																NULL									, NULL											,
																NULL									, NULL											,
																NULL									,
																@ReferenceTableName						, @ReferenceTableRecordID						,
																''										,
																@LedgerAccountID_OUT	OUTPUT			, @OffsetLedgerAccountID_OUT	OUTPUT			,
																@CompanyID								, @UserID										,
																@LanguageID								, @ErrorMessage					OUTPUT

			DECLARE RevenueTrans CURSOR FOR
				SELECT ReferenceRecordTypeID , ReferenceRecordTableRecordID	, RevenueAmount , MainCurrencyRevenueAmount	, ReferenceRecordTableName
					FROM GymRevenueTrans
						WHERE RevenueID = @ID

			OPEN RevenueTrans
			FETCH NEXT FROM RevenueTrans INTO @ReferenceRecordTypeID , @ReferenceRecordTableRecordID , @RevenueAmount , @MainCurrencyRevenueAmount	, @ReferenceRecordTableName

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @UntilDate_Temp = @UntilDate

				IF @ReferenceRecordTableName = 'GymSubscription'
				BEGIN
					
					SELECT	@SubscriptionStatusID	= SubscriptionStatusID								,
							@StartDate				= CONVERT(DATE, StartDate						)	,
							@EndDate				= CONVERT(DATE, ISNULL(ExtendedEndDate,EndDate)	)	,
							@LastFreezeFromDate		= CONVERT(DATE, LastFreezeFromDate				)	,
							@LastFreezeToDate		= CONVERT(DATE, LastFreezeToDate				)	,
							@LastRevenueRecognition	= CONVERT(DATE, LastRevenueRecognition			)
						FROM GymSubscription
					WHERE ID = @ReferenceRecordTableRecordID

					IF @UntilDate_Temp > @EndDate
						SET @UntilDate_Temp = @EndDate

					UPDATE GymSubscription
						SET LastRevenueRecognition			= @UntilDate_Temp															,
							TotalRevenueAmount				= ISNULL(TotalRevenueAmount,0)				+ @RevenueAmount				,
							MainCurrencyTotalRevenueAmount	= ISNULL(MainCurrencyTotalRevenueAmount,0)	+ @MainCurrencyRevenueAmount
					WHERE ID = @ReferenceRecordTableRecordID

				END

				FETCH NEXT FROM RevenueTrans INTO @ReferenceRecordTypeID , @ReferenceRecordTableRecordID , @RevenueAmount , @MainCurrencyRevenueAmount	, @ReferenceRecordTableName

			END

			CLOSE RevenueTrans
			DEALLOCATE RevenueTrans

		END
		
		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

		UPDATE GymRevenues
			SET RevenueStatusID = 'Posted'		,
				LedgerVoucherID	= @VoucherID	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END
	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Revenue status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لابد ان تكون مطلوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
		
	END

END



-- SQL_STORED_PROCEDURE GymRevenue_FirstApprove


CREATE PROCEDURE [dbo].[GymRevenue_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @RevenueStatusID		VARCHAR(50)
	DECLARE @UntilDate				DATE

	DECLARE @TransCount				INT					DECLARE @ErrorMessage			VARCHAR(250)

	SELECT	@RevenueStatusID	= RevenueStatusID	,
			@UntilDate			= CONVERT(DATE,UntilDate)
			FROM GymRevenues
	WHERE ID = @ID

	IF @RevenueStatusID = 'Fetched'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymRevenues
		WHERE RevenueStatusID			= 'Posted'
		  AND CONVERT(DATE,UntilDate)	= @UntilDate

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'Revenue made today'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تم تحقيق الارباح لهذا اليوم'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE GymRevenues
			SET RevenueStatusID = 'Requested'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Revenue status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لابد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
		
	END

END



-- SQL_STORED_PROCEDURE GymRevenue_SQLGenerateAutomatic

CREATE PROCEDURE[dbo].[GymRevenue_SQLGenerateAutomatic] 

AS
BEGIN

	DECLARE @GymRevenueID		INT

	INSERT INTO GymRevenues
		(	CompanyID				, RevenueCode						, RevenueStatusID				,
			UntilDate				, GymTransactionsTypeID				, CurrencyID					,
			DescriptionEn			, 
			DescriptionAr			, 
			TotalRevenueAmount		, ExchangeRate						, 
			MainCurrencyID			, MainCurrencyTotalRevenueAmount	, 
			LedgerVoucherID			, CreatedUser						, CreatedDate					,
			PostedUser				, PostedDate						, Note							)

	VALUES 
		(	1						, '****'							, 'Created'						,
			CONVERT(DATE,GETDATE())	, 'Subscription'					, 'JOR'							,
			'Actual subscription revenue up to date: ' + CONVERT(VARCHAR(50),CONVERT(DATE,(GETDATE())))	,
			'ايرادات الاشتراكات الفعلية حتى تاريخ : ' + CONVERT(VARCHAR(50),CONVERT(DATE,(GETDATE())))	,
			0						, 1									,
			'JOR'					, 0									,
			NULL					, 1									, GETDATE()						,
			NULL					, NULL								, NULL							)

	SET @GymRevenueID = SCOPE_IDENTITY()

	EXECUTE GymRevenue_Create		NULL , @GymRevenueID , 1 , 1 , 1

	EXECUTE GymRevenue_Fetch		NULL , @GymRevenueID , 1 , 1 , 1

	EXECUTE GymRevenue_FirstApprove	NULL , @GymRevenueID , 1 , 1 , 1

	EXECUTE GymRevenue_Validate		NULL , @GymRevenueID , 1 , 1 , 1

	EXECUTE GymRevenue_FinalApprove	NULL , @GymRevenueID , 1 , 1 , 1

END



-- SQL_STORED_PROCEDURE GymRevenue_Validate

CREATE PROCEDURE [dbo].[GymRevenue_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @RevenueStatusID						VARCHAR(50)
	DECLARE @TotalRevenueAmount						DECIMAL(18,6)
	DECLARE @MainCurrencyTotalRevenueAmount			DECIMAL(18,6)

	DECLARE @TotalRevenue_Trans						DECIMAL(18,6)
	DECLARE @MainCurrencyTotalRevenue_Trans			DECIMAL(18,6)

	DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@RevenueStatusID				= RevenueStatusID									,
			@TotalRevenueAmount				= ISNULL ( TotalRevenueAmount				, 0 )	, 
			@MainCurrencyTotalRevenueAmount = ISNULL ( MainCurrencyTotalRevenueAmount	, 0 )
		FROM GymRevenues
	WHERE ID = @ID

	IF @RevenueStatusID = 'Requested'
	BEGIN

		SELECT	@TotalRevenue_Trans				= SUM ( ISNULL ( RevenueAmount 				, 0 ) ) , 
				@MainCurrencyTotalRevenue_Trans	= SUM ( ISNULL ( MainCurrencyRevenueAmount 	, 0 ) )
			FROM GymRevenueTrans
		WHERE RevenueID = @ID

		IF	@TotalRevenueAmount				<> @TotalRevenue_Trans
		 OR @MainCurrencyTotalRevenueAmount	<> @MainCurrencyTotalRevenue_Trans
		BEGIN

			SET @ErrorMessage = 'Total revenue amount in transactions not equal revenue in header'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع قيمة الارباح في التفاصيل لا تساوي قيمة الارباح في الرئيسية'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Revenue status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لابد ان تكون مطلوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
		
	END

END



-- SQL_STORED_PROCEDURE GymSubscription_Activate
CREATE PROCEDURE [dbo].[GymSubscription_Activate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @SubscriptionStatusID				VARCHAR(50)
	DECLARE @CustID								INT
	DECLARE @SubscriptionDate					DATETIME
	DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr						VARCHAR(250)
	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @StartDate_Sub						DATETIME				
	DECLARE @EndDate_Sub						DATETIME
	DECLARE @SubscriptionTypeID_Sub				INT
	DECLARE @Amount								DECIMAL(18,6)
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE	@MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @FeesAmount							DECIMAL(18,6)
	DECLARE @RemainingFeesAmount				DECIMAL(18,6)
	DECLARE @Remaining							DECIMAL(18,6)
	DECLARE	@MainCurrencyRemaining				DECIMAL(18,6)
	DECLARE @MainCurrencyRemainingFeesAmount	DECIMAL(18,6)

	DECLARE @TransferredFromSubscriptionID		INT
	DECLARE @JournalTypeID						VARCHAR(50)
	DECLARE @NetTotalAfterTax_Jur				DECIMAL(18,6)

	DECLARE @CretedDate							DATETIME
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@SubscriptionStatusID				= SubscriptionStatusID				,
			@Amount								= Amount							,
			@NetTotalAfterTax					= NetTotalAfterTax					,
			@MainCurrencyAmount					= MainCurrencyAmount				,
			@MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax		,
			@RemainingFeesAmount				= RemainingFeesAmount				,
			@Remaining							= Remaining							,
			@MainCurrencyRemaining				= MainCurrencyRemaining				,
			@MainCurrencyRemainingFeesAmount	= MainCurrencyRemainingFeesAmount	,
			@TransferredFromSubscriptionID		= TransferredFromSubscriptionID
		FROM GymSubscription
	WHERE ID = @ID

	IF	@Amount								= 0
	AND @NetTotalAfterTax					= 0
	AND @MainCurrencyAmount					= 0
	AND @MainCurrencyNetTotalAfterTax		= 0 
	BEGIN

		IF @SubscriptionStatusID = 'Approved'
		BEGIN

			UPDATE GymSubscription
				SET SubscriptionStatusID			= 'Active'	,
					Settled							= 0			,
					Remaining						= 0			,
					MainCurrencySettled				= 0			,
					MainCurrencyRemaining			= 0			,
					SettledFeesAmount				= 0			,
					RemainingFeesAmount				= 0			,
					MainCurrencySettledFeesAmount	= 0			,
					MainCurrencyRemainingFeesAmount	= 0
			WHERE ID = @ID

			UPDATE GymSubscriptionPaymentSchedule
				SET PaymentSchedualeStatusID	= 'Fully Paid'	,
					Settled						= 0				,
					Remaining					= 0				,
					MainCurrencySettled			= 0				,
					MainCurrencyRemaining		= 0
			WHERE GymSubscriptionID = @ID

			SELECT	@CustID					= CustID							,
					@SubscriptionDate		= SubscriptionDate					,
					@DescriptionEn			= DescriptionEn						,
					@DescriptionAr			= DescriptionAr						,
					@CurrencyID				= CurrencyID						,
					@MainCurrencyID			= MainCurrencyID					,
					@ExchangeRate			= ExchangeRate						,
					@StartDate_Sub			= StartDate							, 
					@EndDate_Sub			= ISNULL(ExtendedEndDate,EndDate)	,	
					@SubscriptionTypeID_Sub	= SubscriptionTypeID
				FROM GymSubscription
			WHERE ID = @ID

			SET @CretedDate = GETDATE()

			EXECUTE GymSubscription_LogAutomatic	@CustID							, @ID						,
													@SubscriptionDate				, 'Active'					,
													@DescriptionEn					, @DescriptionAr			,
													NULL							, NULL						,
													@SubscriptionTypeID_Sub			, NULL						,
													0								, @StartDate_Sub			,
													@EndDate_Sub					, NULL						,
													NULL							, NULL						,
													@ErrorMessage	OUTPUT			, @LanguageID				,
													'GymSubscription'				, @ID						,
													@UserID							, @CretedDate				,
													@CompanyID						, ''						,
													NULL							, NULL						,
													'Activate'						, NULL						,
													NULL							, @MenuID					,
													NULL							, @CurrencyID				,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													@MainCurrencyID					, 0							,
													@ExchangeRate					, 0							,
													NULL							, NULL

		END

		ELSE
		BEGIN

			SET @ErrorMessage = 'Subscription Status should be Approved'
						
			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة الاشتراك لا بد ان تكون موافقة' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	IF @TransferredFromSubscriptionID IS NOT NULL
	BEGIN
			
		SELECT	@NetTotalAfterTax_Jur	= NetTotalAfterTax	,
				@JournalTypeID			= JournalTypeID
			FROM GymSubscriptionJournals
		WHERE TransferredSubscriptionID = @ID

		IF	@SubscriptionStatusID	= 'Approved'
		AND @JournalTypeID			= 'Transfer'
		AND @NetTotalAfterTax_Jur	= 0
		AND @RemainingFeesAmount	= 0
		BEGIN

			UPDATE GymSubscription
				SET SubscriptionStatusID			= 'Active'	,
					SettledFeesAmount				= 0			,
					RemainingFeesAmount				= 0			,
					MainCurrencySettledFeesAmount	= 0			,
					MainCurrencyRemainingFeesAmount	= 0
			WHERE ID = @ID
			
			
			SELECT	@CustID					= CustID							,
					@SubscriptionDate		= SubscriptionDate					,
					@DescriptionEn			= DescriptionEn						,
					@DescriptionAr			= DescriptionAr						,
					@CurrencyID				= CurrencyID						,
					@MainCurrencyID			= MainCurrencyID					,
					@ExchangeRate			= ExchangeRate						,
					@StartDate_Sub			= StartDate							, 
					@EndDate_Sub			= ISNULL(ExtendedEndDate,EndDate)	,	
					@SubscriptionTypeID_Sub	= SubscriptionTypeID
				FROM GymSubscription
			WHERE ID = @ID

			SET @CretedDate = GETDATE()

			EXECUTE GymSubscription_LogAutomatic @CustID							, @ID						,
													@SubscriptionDate				, 'Active'					,
													@DescriptionEn					, @DescriptionAr			,
													NULL							, NULL						,
													@SubscriptionTypeID_Sub			, NULL						,
													0								, @StartDate_Sub			,
													@EndDate_Sub					, NULL						,
													NULL							, NULL						,
													@ErrorMessage	OUTPUT			, @LanguageID				,
													'GymSubscription'				, @ID						,
													@UserID							, @CretedDate				,
													@CompanyID						, ''						,
													NULL							, NULL						,
													'Activate'						, NULL						,
													NULL							, @MenuID					,
													NULL							, @CurrencyID				,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													@MainCurrencyID					, 0							,
													@ExchangeRate					, 0
		
		END
		
		ELSE
		BEGIN

			SET @ErrorMessage = 'Subscription Status should be Approved'
						
			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة الاشتراك لا بد ان تكون موافقة' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

END


-- SQL_STORED_PROCEDURE GymSubscription_ActivateFPSold
CREATE PROCEDURE [dbo].[GymSubscription_ActivateFPSold]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @JournalsStatusID					VARCHAR(50)
	DECLARE @JournalDate						DATE
	DECLARE @CustID								INT
	DECLARE @GymSubscriptionID					INT
	DECLARE @SubscriptionDate					DATETIME
	DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr						VARCHAR(250)
	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @StartDate_Sub						DATETIME				
	DECLARE @EndDate_Sub						DATETIME
	DECLARE @SubscriptionTypeID_Sub				INT
	DECLARE @ClaimedAmount						DECIMAL(18,6)
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @MainCurrencyClaimedAmount			DECIMAL(18,6)
	DECLARE	@MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @FeesAmount							DECIMAL(18,6)
	DECLARE @RemainingFeesAmount				DECIMAL(18,6)
	DECLARE @Remaining							DECIMAL(18,6)
	DECLARE	@MainCurrencyRemaining				DECIMAL(18,6)
	DECLARE @MainCurrencyRemainingFeesAmount	DECIMAL(18,6)

	DECLARE @TransferredFromSubscriptionID		INT
	DECLARE @JournalTypeID						VARCHAR(50)
	DECLARE @NetTotalAfterTax_Jur				DECIMAL(18,6)

	DECLARE @CretedDate							DATETIME
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@JournalsStatusID				= JournalsStatusID				,
			@JournalDate					= JournalDate					,
			@JournalTypeID					= JournalTypeID					,
			@DescriptionEn					= DescriptionEn					,
			@DescriptionAr					= DescriptionAr					,
			@GymSubscriptionID				= GymSubscriptionID				,
			@ClaimedAmount					= ClaimedAmount					,
			@NetTotalAfterTax				= NetTotalAfterTax				,
			@MainCurrencyClaimedAmount		= MainCurrencyClaimedAmount		,
			@MainCurrencyNetTotalAfterTax	= MainCurrencyNetTotalAfterTax
		FROM GymSubscriptionJournals
	WHERE ID = @ID

	IF	@NetTotalAfterTax					= 0
	AND @MainCurrencyNetTotalAfterTax		= 0 
	BEGIN

		IF @JournalsStatusID = 'Approved'
		BEGIN

			UPDATE GymSubscriptionFreezingPackages
				SET TransStatusID			= 'Active'	,
					Settled					= 0			,
					Remaining				= 0			,
					MainCurrencySettled		= 0			,
					MainCurrencyRemaining	= 0
			WHERE ReferenceTableRecordID	= @ID
			  AND GymSubscriptionID			= @GymSubscriptionID
			  AND ReferenceTableName		= 'GymSubscriptionJournals'

			SELECT	@CustID					= CustID							,
					@SubscriptionDate		= SubscriptionDate					,
					@CurrencyID				= CurrencyID						,
					@MainCurrencyID			= MainCurrencyID					,
					@ExchangeRate			= ExchangeRate						,
					@StartDate_Sub			= StartDate							, 
					@EndDate_Sub			= ISNULL(ExtendedEndDate,EndDate)	,	
					@SubscriptionTypeID_Sub	= SubscriptionTypeID
				FROM GymSubscription
			WHERE ID = @GymSubscriptionID

			SET @CretedDate = GETDATE()

			EXECUTE GymSubscription_LogAutomatic @CustID							, @GymSubscriptionID		,
													@JournalDate					, 'Active'					,
													@DescriptionEn					, @DescriptionAr			,
													NULL							, NULL						,
													@SubscriptionTypeID_Sub			, NULL						,
													0								, @StartDate_Sub			,
													@EndDate_Sub					, 0							,
													NULL							, NULL						,
													@ErrorMessage	OUTPUT			, @LanguageID				,
													'GymSubscriptionJournals'		, @ID						,
													@UserID							, @CretedDate				,
													@CompanyID						, ''						,
													0								, 0							,
													'Activate'						, 0							,
													0								, @MenuID					,
													NULL							, @CurrencyID				,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													0								, 0							,
													@MainCurrencyID					, 0							,
													@ExchangeRate					, 0							,
													NULL							, NULL

		END

		ELSE
		BEGIN

			SET @ErrorMessage = 'Journal Status should be Approved'
						
			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة الاشتراك لا بد ان تكون موافقة' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

END


-- SQL_STORED_PROCEDURE GymSubscription_Clear


CREATE PROCEDURE[dbo].[GymSubscription_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @GymSubscriptionID				INT				
	DECLARE @TransferredFromSubscriptionID	INT
	DECLARE	@ErrorMessage					VARCHAR(255)
	DECLARE	@SubscriptionStatusID			VARCHAR(50)
	
	SELECT	@SubscriptionStatusID			= SubscriptionStatusID			,
			@TransferredFromSubscriptionID	= TransferredFromSubscriptionID
		FROM GymSubscription
	WHERE ID = @ID

	IF	@SubscriptionStatusID			IN ( 'Fetched' , 'Created' ) 
	AND @TransferredFromSubscriptionID	IS NULL
	BEGIN

		DELETE FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID = @ID
	
		DELETE FROM GymSubscriptionFreezingPackages
			WHERE GymSubscriptionID = @ID
	
		UPDATE	GymSubscription
			SET	SubscriptionStatusID = 'Created'	
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد أن تكون الحالة جلب ' 

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
	
	END

END



-- SQL_STORED_PROCEDURE GymSubscription_Create
-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: < 4/3/2021 >
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymSubscription_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SubscriptionCode					VARCHAR(50)				DECLARE @SubscriptionDate					DATETIME	
	DECLARE @SubscriptionStatusID				VARCHAR(50)				DECLARE @CustID								INT
	DECLARE @StartDate							DATETIME				DECLARE @EndDate							DATETIME
	DECLARE @DiscountPercentage					INT						DECLARE @Locations							VARCHAR(250)
	DECLARE @CurrencyID							VARCHAR(4)				DECLARE @SubscriptionTypeID					INT
	DECLARE @SubscriptionCount					INT						DECLARE @SubscriptionCancelledCount			INT
	DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)			DECLARE @FromDate							DATETIME
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)			DECLARE @TaxGroupID							INT
	DECLARE @DescriptionAr						VARCHAR(250)			DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @Settled							DECIMAL(18,6)			DECLARE @Remaining							DECIMAL(18,6)
	DECLARE @TotalDiscount						DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)
	DECLARE	@TaxAmount							DECIMAL(18,6)			DECLARE	@PaymentTerm						INT
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE	@SubscriptionCountBasedOnType		INT
	DECLARE @Seq								INT						DECLARE @TransferredFromSubscriptionID		INT
	DECLARE @RevenueAmountPerDay				DECIMAL(18,6)			DECLARE @ActualFreezingDays					INT
	DECLARE @MCTotalDiscount					DECIMAL(18,6)			DECLARE @ReferenceTableRecordID				INT

	DECLARE @SubscriptionSeqID					INT						DECLARE @CountID							INT
	DECLARE @CountCancelledID					BIT						DECLARE @PeriodValue						INT
	DECLARE @ToDate								DATETIME				DECLARE @SubscriptionTypeToDate				INT
	DECLARE @PeriodTypeID						VARCHAR(50)				DECLARE @SeqToDate							INT
	DECLARE @Price								DECIMAL(18,6)			DECLARE @FreezingPackageID					INT
	DECLARE @GracePeriodToPay					INT						DECLARE @NumberOfDays						INT
	DECLARE @CountCustomerSubscriptions			INT						DECLARE @CountSubsPaymentID					INT
	DECLARE @MainCurrencyPrice					DECIMAL(18,6)
	DECLARE @EndDate_T							DATE

	DECLARE @PeriodTypeID_FD					VARCHAR(50)				DECLARE @PeriodValue_FD						INT
	DECLARE @TotalPrice_FD						DECIMAL(18,6)			DECLARE @TaxGroupID_FD						INT
	DECLARE @MaxCountOfFreezing_FD				INT						DECLARE @MaxFreezingPeriod_FD				INT
	DECLARE @MinFreezingPeriod_FD				INT

	DECLARE @MainCurrencyID						VARCHAR(4)				DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)			DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE	@MainCurrencyTaxAmount				DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @MainCurrencyRemaining				DECIMAL(18,6)			DECLARE @MainCurrencySettled				DECIMAL(18,6)
	DECLARE @MainCurrencyRevenueAmountPerDay	DECIMAL(18,6)

	DECLARE @PaymentScheduleID					INT						DECLARE @MaxActiveSubscriptions				INT
	DECLARE @Amount_T							DECIMAL(18,6)			DECLARE @InclusiveTax						BIT

	DECLARE @TransCount							INT						DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT	@SubscriptionCode					= SubscriptionCode					, @SubscriptionDate					= SubscriptionDate							,
			@SubscriptionStatusID				= SubscriptionStatusID				, @CustID							= CustID									, 	 
			@StartDate							= StartDate							, @EndDate							= CONVERT(DATE, EndDate)					,	
            @DiscountPercentage					= DiscountPercentage				, @Locations						= Locations									,
			@CurrencyID							= CurrencyID						, @SubscriptionTypeID				= SubscriptionTypeID						,
			@SubscriptionCount					= SubscriptionCount					, @SubscriptionCancelledCount		= SubscriptionCancelledCount				,
			@NetTotalBeforeDiscount				= NetTotalBeforeDiscount			, @FromDate							= CONVERT(DATE, StartDate)					,
			@NetTotalAfterTax					= NetTotalAfterTax					, @DescriptionEn					= DescriptionEn								, 
			@DescriptionAr						= DescriptionAr						, @TaxGroupID						= TaxGroupID								,
			@Settled							= Settled							,
			@TotalDiscount						= TotalDiscount						, @NetTotalAfterDiscount			= NetTotalAfterDiscount						, 
			@TaxAmount							= TaxAmount							, 
			@Amount								= Amount							, @SubscriptionCountBasedOnType		= SubscriptionCountBasedOnType				,
			@MainCurrencyID						= MainCurrencyID					, @MainCurrencyAmount				= MainCurrencyAmount						, 
			@MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount	, @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax				, 
			@MainCurrencyTaxAmount				= MainCurrencyTaxAmount				, @TransferredFromSubscriptionID	= ISNULL(TransferredFromSubscriptionID,0)	,
			@ActualFreezingDays					= ISNULL(ActualFreezingDays,0)
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubscriptionStatusID = 'Created'
	BEGIN

		------- (STEP 1) : GENERATE SEQUENSE -------------
		IF @SubscriptionCode = '****'
		BEGIN

			SELECT @SubscriptionSeqID = SubscriptionSeqID 
				FROM GymParameter
			WHERE ID = 1

			IF 	@SubscriptionSeqID IS NULL
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Subscription sequence is not defined in gym parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم الاشتراكات غير معرف فى متغيرات النادي' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			EXECUTE SysSequences_GenerateSequence	@SubscriptionSeqID				,
													@CompanyID						, @SubscriptionDate		, 
													@SubscriptionCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END	

			UPDATE GymSubscription
				SET SubscriptionCode		= @SubscriptionCode
			WHERE ID = @ID	

		END

		------- (STEP 2) : CHECK SOME VALIDATIONS  -------------
		--- (VALIDATION 1 ): CHECK IF THE CUSTOMER HAS SUBSCRIPTION

		SET @CountCustomerSubscriptions = 0

		SELECT @CountCustomerSubscriptions = COUNT(ID)
			FROM GymSubscription
		WHERE CustID				= @CustID
		  AND SubscriptionStatusID	IN  ( 'Active' , 'Freezed' , 'Approved' , 'Fetched' , 'Requested' )

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymSubscriptionLogs
		WHERE GymSubscriptionID		= @ID
		  AND SubscriptionActionID	= 'Renewed'

		IF	ISNULL(@CountCustomerSubscriptions	,0) > 0
		AND ISNULL(@TransCount					,0)	= 0
		BEGIN

			SET @ErrorMessage = 'This customer has already subscription'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا العميل لديه اشتراك بالفعل'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT	@MaxActiveSubscriptions = MaxActiveSubscriptions	,
				@InclusiveTax			= InclusiveTax				,
				@FreezingPackageID		= FreezingPackageID
			FROM GymSubscriptionTypes
		WHERE ID = @SubscriptionTypeID

		IF @MaxActiveSubscriptions IS NOT NULL
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscription
			WHERE ID					<> @ID
			  AND SubscriptionTypeID	= @SubscriptionTypeID
			  AND SubscriptionStatusID	<> 'Rejected'

			IF ISNULL(@TransCount,0) > @MaxActiveSubscriptions
			BEGIN

				SET @ErrorMessage = 'This subscription type is full'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك هذا ممتلئ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		--- (VALIDATION 2 ): CHECK IF THE CUSTOMER NOT DEFINED
		IF @CustID IS NULL
		BEGIN

			SET @ErrorMessage = 'Customer is not defined'

			IF @LanguageID = 2
				SET @ErrorMessage = ' العميل غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 3 ): CHECK IF THE CUREENCY IS NULL
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 4 ): CHECK IF THE MAIN CUREENCY IS NULL
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 5 ): CHECK IF THE EXCHANGE RATE IS NULL
		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @SubscriptionDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-------- (STEP 3) : UPDATE MAIN CURRENCY  -------------
		UPDATE GymSubscription
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate							
		WHERE ID = @ID

		SELECT	@PeriodTypeID	= PeriodTypeID	,
				@PeriodValue	= PeriodValue	
			FROM GymSubscriptionTypes  
		WHERE ID = @SubscriptionTypeID

		IF @PeriodTypeID = 'Daily'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @StartDate ) )

		ELSE IF @PeriodTypeID = 'Weekly'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @StartDate ) )

		ELSE IF @PeriodTypeID = 'Monthly'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @StartDate ) )

		ELSE IF @PeriodTypeID = 'Yearly'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @StartDate ) )
				
		IF	@EndDate IS NULL
		OR	@EndDate <> @EndDate_T
		BEGIN

			UPDATE GymSubscription
				SET EndDate = @EndDate
			WHERE ID = @ID

		END

		-------- (STEP 4) : FETCH PAYMENT SCHEDUALE -------------
		SET @CountSubsPaymentID = 0

		SELECT @CountSubsPaymentID = COUNT (ID)
			FROM GymSubscriptionPaymentSchedule
		WHERE GymsubscriptionID = @ID

		IF	ISNULL(	@CountSubsPaymentID , 0 )	= 0
		AND @SubscriptionStatusID				= 'Created'
		BEGIN
		
			DECLARE GymSubscriptionPaymentScheduleType CURSOR FOR
				SELECT	 Seq			, SubscriptionTypeID , Price				,
						 PeriodTypeID	, PeriodValue		 , GracePeriodToPay
					FROM GymSubscriptionPaymentScheduleType
						WHERE SubscriptionTypeID = @SubscriptionTypeID

			OPEN GymSubscriptionPaymentScheduleType

			FETCH NEXT FROM GymSubscriptionPaymentScheduleType INTO @SeqToDate		, @SubscriptionTypeToDate	, @Price			, 
																	@PeriodTypeID	, @PeriodValue				, @GracePeriodToPay

			WHILE (@@FETCH_STATUS = 0 )
			BEGIN
				
				SET @Price				= DBO.Currency_GetRoundedValue(@Price				, @CurrencyID	, -1)

				SET @MainCurrencyPrice	= 0

				SET @MainCurrencyPrice	= @Price * @ExchangeRate

				SET @MainCurrencyPrice	= DBO.Currency_GetRoundedValue(@MainCurrencyPrice	, @MainCurrencyID	, -1)

				BEGIN

					IF @PeriodTypeID = 'Daily'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Weekly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Monthly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Yearly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )

				END

				--IF MONTH(@ToDate) = 2 AND DAY(@ToDate) = 28
				--	SET @ToDate = @ToDate
				--ELSE
				--	SET @ToDate = DATEADD(DAY , -1 , @ToDate )

				IF	MONTH(@ToDate)	= 2 
				AND DAY(@ToDate)	<> ( SELECT DAY(ToDate)
											 FROM GymSubscriptionPaymentSchedule
										 WHERE GymSubscriptionID = @ID
										   AND Seq = @SeqToDate - 1 )
					SET @ToDate = DATEADD ( DAY , 1 , @ToDate )

				IF CONVERT(DATE, @ToDate) > CONVERT(DATE, @EndDate) 
					SET @ToDate = @EndDate

				SET @NumberOfDays = DATEDIFF(DAY , @FromDate , @ToDate ) + 1

				INSERT INTO GymSubscriptionPaymentSchedule
					(	CompanyID							, Seq						, 
						FromDate							, ToDate					, GymSubscriptionID		, 
						Amount								, Settled					, Remaining				,
						CurrencyID							, ExchangeRate				, MainCurrencyID		,
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID	)

				VALUES	
					(	@CompanyID							, @SeqToDate				,
						@FromDate							, @ToDate					, @ID					,
						@Price								, 0							, @Price				,
						@CurrencyID							, @ExchangeRate				, @MainCurrencyID		,
						@MainCurrencyPrice					, 0							, @MainCurrencyPrice	,
						'Created'							, @GracePeriodToPay			,
						'Active'							, @SubscriptionTypeID		, @NumberOfDays			,
						'GymSubscriptionTypes'				, @SubscriptionTypeID		)

				SET @FromDate = DATEADD (DD , 1 , @ToDate)

				FETCH NEXT FROM GymSubscriptionPaymentScheduleType INTO  @SeqToDate		, @SubscriptionTypeToDate ,	@Price					,
																		 @PeriodTypeID	, @PeriodValue			  , @GracePeriodToPay

			END

			CLOSE GymSubscriptionPaymentScheduleType
			DEALLOCATE GymSubscriptionPaymentScheduleType

		END

		SET @CountSubsPaymentID = 0

		SELECT @CountSubsPaymentID = COUNT(ID)
			FROM GymSubscriptionPaymentSchedule
		WHERE GymSubscriptionID = @ID

		IF ISNULL ( @CountSubsPaymentID , 0 ) = 0
		BEGIN

			SET @ErrorMessage = 'There are no transactions in the payment schedule screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد حركات في شاشة جدولة الدفع'

			RAISERROR(@ErrorMessage , 18 , 1)    
			RETURN

		END

		IF ISNULL(@TransferredFromSubscriptionID,0) = 0
		BEGIN

			DECLARE GymSubscriptionPaymentSchedule CURSOR FOR
				SELECT ID
					FROM GymSubscriptionPaymentSchedule
						WHERE GymSubscriptionID = @ID
							ORDER BY Seq

			OPEN GymSubscriptionPaymentSchedule

			FETCH NEXT FROM GymSubscriptionPaymentSchedule INTO @PaymentScheduleID

			WHILE (@@FETCH_STATUS = 0 )
			BEGIN

				EXECUTE GymSubscriptionPaymentSchedule_Create NULL , @PaymentScheduleID , @CompanyID , @UserID , @LanguageID

				FETCH NEXT FROM GymSubscriptionPaymentSchedule INTO  @PaymentScheduleID

			END

			CLOSE GymSubscriptionPaymentSchedule
			DEALLOCATE GymSubscriptionPaymentSchedule

		END

		-------- (STEP 5) : CALCULATIONS -------------
		
		SELECT @Amount_T = TotalPrice
			FROM GymSubscriptionTypes
		WHERE ID = @SubscriptionTypeID

		SET @Amount		= DBO.Currency_GetRoundedValue(@Amount		, @CurrencyID, -1)

		SET @Amount_T	= DBO.Currency_GetRoundedValue(@Amount_T	, @CurrencyID, -1)

		IF @Amount_T <> @Amount
		BEGIN

			SET @ErrorMessage = 'The amount defined in the Gym setup is not equal to the defined amount'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'المبلغ المعرف في اعدادات النادي لا يساوي المبلغ المعرف'

			RAISERROR(@ErrorMessage , 18 , 1)    
			RETURN

		END
		
		ELSE IF @Amount_T = @Amount
		BEGIN

			IF @Amount <= 0 
			BEGIN	

				SET @Amount				= 0
				SET @TotalDiscount		= 0
				SET	@DiscountPercentage	= 0
			
			END

			SET @NetTotalBeforeDiscount	= @Amount 

			SET @NetTotalBeforeDiscount	= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

			SET @TotalDiscount			= 0

			IF @Amount > 0 
			BEGIN

				IF ISNULL (@DiscountPercentage , 0 ) >= 0 
				BEGIN

					IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
					BEGIN

						SET @DiscountPercentage = 0
						SET @TotalDiscount = 0

					END

					SET @TotalDiscount = @NetTotalBeforeDiscount	* ISNULL (@DiscountPercentage , 0 ) / 100

				END

				ELSE IF @TotalDiscount > 0
				BEGIN

					IF @TotalDiscount > @NetTotalBeforeDiscount OR @TotalDiscount < 0
						SET @TotalDiscount = 0

					SET @DiscountPercentage = @TotalDiscount * 100	/ @NetTotalBeforeDiscount
				
				END
			
			END
			 
			SET @Amount								= DBO.Currency_GetRoundedValue(@Amount					, @CurrencyID, -1)
			SET @TotalDiscount						= DBO.Currency_GetRoundedValue(@TotalDiscount			, @CurrencyID, -1)

			SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @TotalDiscount
			SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

			SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue(@NetTotalAfterTax		, @CurrencyID, -1)

			SET @MainCurrencyAmount					= @Amount * @ExchangeRate
			SET	@MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate	
			SET	@MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount
			SET	@MainCurrencyTaxAmount				= @TaxAmount * @ExchangeRate

			SET @RevenueAmountPerDay				= @NetTotalAfterDiscount / (DATEDIFF(DAY, @StartDate, DATEADD(DAY , 1, @EndDate)) 
														- @ActualFreezingDays)
			SET @RevenueAmountPerDay				= DBO.Currency_GetRoundedValue(@RevenueAmountPerDay					, @CurrencyID		, 4)

			SET @MainCurrencyRevenueAmountPerDay	= @RevenueAmountPerDay * @ExchangeRate

			SET @Remaining							= DBO.Currency_GetRoundedValue(@Remaining							, @CurrencyID		, -1)
			SET @TaxAmount							= DBO.Currency_GetRoundedValue(@TaxAmount							, @CurrencyID		, -1)
			SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount					, @MainCurrencyID	, -1)
			SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)
			SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax		, @MainCurrencyID	, -1)
			SET @MainCurrencyTaxAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount				, @MainCurrencyID	, -1)

			-------- (STEP 6) : UPDATE SUBSCRIPTION -------------
			UPDATE GymSubscription
				SET TotalDiscount						= @TotalDiscount									,
					NetTotalBeforeDiscount				= @NetTotalBeforeDiscount							,
					NetTotalAfterDiscount				= @NetTotalAfterDiscount							,
					NetTotalBeforeTax					= @NetTotalAfterDiscount							,
					Settled								= ISNULL(Settled							, 0 )	,
					Remaining							= @NetTotalAfterTax									,
					MainCurrencySettled					= ISNULL(MainCurrencySettled				, 0	)	,
					MainCurrencyRemaining				= @MainCurrencyNetTotalAfterTax						,
					TaxAmount							= ISNULL(@TaxAmount							, 0 )	,
					DiscountPercentage					= ISNULL(@DiscountPercentage				, 0 )	,
					FeesAmount							= ISNULL(FeesAmount							, 0 )	,
					RemainingFeesAmount					= ISNULL(RemainingFeesAmount				, 0	)	,
					NetTotalAfterTax					= @NetTotalAfterDiscount							,
					SubscriptionStatusID				= 'Fetched'											,
					MainCurrencyAmount					= @MainCurrencyAmount								,
					MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount				,
					MainCurrencyNetTotalBeforeTax		= @MainCurrencyNetTotalAfterDiscount				,
					MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterTax						,
					MainCurrencyTaxAmount				= @MainCurrencyTaxAmount							,
					MainCurrencyFeesAmount				= ISNULL(MainCurrencyFeesAmount				, 0 )	,
					MainCurrencyRemainingFeesAmount		= ISNULL(MainCurrencyRemainingFeesAmount	, 0 )	,
					RevenueAmountPerDay					= @RevenueAmountPerDay								,
					MainCurrencyRevenueAmountPerDay		= @MainCurrencyRevenueAmountPerDay					,
					MedicalTest							= 0
			WHERE ID = @ID

		END
		
		SELECT	@PeriodTypeID_FD		= PeriodTypeID			, 
				@PeriodValue_FD			= PeriodValue			, 
				@TotalPrice_FD			= TotalPrice			, 
				@TaxGroupID_FD			= TaxGroupID			, 
				@MaxCountOfFreezing_FD	= MaxCountOfFreezing	, 
				@MaxFreezingPeriod_FD	= MaxFreezingPeriod		, 
				@MinFreezingPeriod_FD	= MinFreezingPeriod
			FROM GymFreezingPackages
		WHERE ID = @FreezingPackageID

		INSERT INTO GymSubscriptionFreezingPackages
			(	CompanyID				, DescriptionEn					, DescriptionAr						, 
				TransStatusID			, CustID						, GymSubscriptionID					, 
				TransDate				, FreezingPackageID				, SubscriptionTypeID				, 
				StartDate				, EndDate						, LastFreezeFromDate				, 
				LastFreezeToDate		, CountOfFreeze					, TotalFreezingDays					, 
				ActualFreezingDays		, RemainingFreezeDays			, Amount							, 
				Settled					, Remaining						, CurrencyID						, 
				DiscountPercentage		, NetTotalBeforeDiscount		, TotalDiscount						, 
				NetTotalAfterDiscount	, TotalTax						, NetTotalAfterTax					, 
				MainCurrencyID			, ExchangeRate					, MainCurrencyAmount				, 
				MainCurrencyRemaining	, MainCurrencySettled			, MainCurrencyNetTotalAfterDiscount	, 
				MainCurrencyTaxAmount	, MainCurrencyNetTotalAfterTax	, ReferenceTableName				, 
                ReferenceTableRecordID	)

		SELECT	@CompanyID				, DescriptionEn					, DescriptionAr						, 
				'Active'				, @CustID						, @ID								,
				@SubscriptionDate		, @FreezingPackageID			, @SubscriptionTypeID				,
				@StartDate				, @EndDate						, NULL								,
				NULL					, 0								, 0									,
				0						, PeriodValue					, 0									,
				0						, 0								, @CurrencyID						,
				0						, 0								, 0									,
				0						, 0								, 0									,
				@MainCurrencyID			, @ExchangeRate					, 0									,
				0						, 0								, 0									,
				0						, 0								, 'GymFreezingPackages'				,
				@FreezingPackageID
			FROM GymFreezingPackages
		WHERE ID = @FreezingPackageID

	END
	
	IF ISNULL(@TransferredFromSubscriptionID,0)	= 0
	BEGIN

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymSubscription'	, @ID			, NULL			,
														NULL				, NULL			, NULL			,
														NULL				, NULL			, NULL			,
														@CompanyID			, @UserID		, @LanguageID

		SELECT	@NetTotalAfterTax				= ISNULL(NetTotalAfterTax				, 0)	,
				@MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax	, 0)
			FROM GymSubscription
		WHERE ID = @ID

		UPDATE GymSubscription
			SET Remaining				= ISNULL(@NetTotalAfterTax				, 0)	,
				MainCurrencyRemaining	= ISNULL(@MainCurrencyNetTotalAfterTax	, 0)	,
				CountOfFreeze			= ISNULL(CountOfFreeze					, 0)	,
				TotalFreezeDays			= ISNULL(TotalFreezeDays				, 0)	,
				ActualFreezingDays		= ISNULL(ActualFreezingDays				, 0)
		WHERE ID = @ID
	
	END

	ELSE
	IF ISNULL(@TransferredFromSubscriptionID,0)	<> 0
	BEGIN
	
		EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymSubscription'	, @ID			, NULL			,
														NULL				, NULL			, NULL			,
														NULL				, NULL			, NULL			,
														@CompanyID			, @UserID		, @LanguageID

		SELECT @ReferenceTableRecordID = MAX(ReferenceTableRecordID)
			FROM GymSubscriptionLogs
		WHERE GymSubscriptionID		= @ID
		  AND SubscriptionActionID	= 'Transferred'
		  
		SELECT	@NetTotalAfterTax				= ISNULL(NetTotalAfterTax				, 0)	,
				@MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax	, 0)
			FROM GymSubscriptionJournals
		WHERE ID		= @ReferenceTableRecordID
		  AND ToCustID	= @CustID

		UPDATE GymSubscription
			SET RemainingFeesAmount				= ISNULL(@NetTotalAfterTax				, 0)	,
				MainCurrencyRemainingFeesAmount	= ISNULL(@MainCurrencyNetTotalAfterTax	, 0)
		WHERE ID = @ID

	END

	IF	ISNULL(@InclusiveTax,0)						= 0
	AND ISNULL(@TransferredFromSubscriptionID,0)	= 0
	BEGIN

		SELECT	@NetTotalAfterTax				= ISNULL(NetTotalAfterTax				, 0)	, 
				@MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax	, 0)	,
				@TaxAmount						= ISNULL(TaxAmount						, 0)	,
				@MainCurrencyTaxAmount			= ISNULL(MainCurrencyTaxAmount			, 0)	
			FROM GymSubscription
		WHERE ID = @ID

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymSubscriptionPaymentSchedule
		WHERE GymSubscriptionID = @ID

		IF ISNULL(@TransCount , 0 ) = 1
		BEGIN

			SELECT	@Price					= ISNULL(NetTotalAfterTax				, 0)	,
					@MainCurrencyPrice		= ISNULL(MainCurrencyNetTotalAfterTax	, 0)	,
					@Remaining				= ISNULL(Remaining						, 0)	,
					@MainCurrencyRemaining	= ISNULL(MainCurrencyRemaining			, 0)
				FROM GymSubscription
			WHERE ID = @ID

			UPDATE GymSubscriptionPaymentSchedule
				SET Amount					= @Price								,
					Settled					= ISNULL(Settled				, 0 )	,
					Remaining				= @Remaining							,
					MainCurrencyAmount		= @MainCurrencyPrice					,
					MainCurrencySettled		= ISNULL(MainCurrencySettled	, 0	)	,
					MainCurrencyRemaining	= @MainCurrencyRemaining 
			WHERE GymSubscriptionID = @ID
		
		END

		ELSE IF ISNULL(@TransCount , 0 ) > 1
		BEGIN
		
			IF @TotalDiscount = 0
			BEGIN

				SELECT	@Price				= SUM(ISNULL(Amount				, 0))	,
						@MainCurrencyPrice	= SUM(ISNULL(MainCurrencyAmount	, 0))
					FROM GymSubscriptionPaymentSchedule
				WHERE GymSubscriptionID = @ID

				IF	@Price							<> @NetTotalAfterTax
				AND @MainCurrencyNetTotalAfterTax	<> @MainCurrencyPrice
				BEGIN

					SELECT	@Amount					= Amount				,
							@Remaining				= Remaining				,
							@MainCurrencyAmount		= MainCurrencyAmount	,
							@MainCurrencyRemaining	= MainCurrencyRemaining
						FROM GymSubscriptionPaymentSchedule
					WHERE GymSubscriptionID = @ID
					  AND Seq				= 1

					UPDATE GymSubscriptionPaymentSchedule
						SET Amount					= @Amount					+ @TaxAmount				,
							Remaining				= @Amount					+ @TaxAmount				,
							MainCurrencyAmount		= @MainCurrencyAmount		+ @MainCurrencyTaxAmount	,
							MainCurrencyRemaining	= @MainCurrencyRemaining	+ @MainCurrencyTaxAmount
					WHERE GymSubscriptionID = @ID
					  AND Seq				= 1

				END

			END
		
			ELSE IF @TotalDiscount > 0
			BEGIN
		
				SELECT	@Price				= SUM(ISNULL(Amount				, 0))	,
						@MainCurrencyPrice	= SUM(ISNULL(MainCurrencyAmount	, 0))
					FROM GymSubscriptionPaymentSchedule
				WHERE GymSubscriptionID = @ID

				IF	@Price				<> @NetTotalAfterTax
				AND @MainCurrencyPrice	<> @MainCurrencyNetTotalAfterTax
				BEGIN

					SET @MCTotalDiscount = @TotalDiscount * @ExchangeRate
					SET @MCTotalDiscount = DBO.Currency_GetRoundedValue(@MCTotalDiscount	, @MainCurrencyID	, -1)

					UPDATE GymSubscriptionPaymentSchedule
						SET Amount					= Amount				+ @TaxAmount				- @TotalDiscount	,
							Remaining				= Remaining				+ @TaxAmount				- @TotalDiscount	,
							MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyTaxAmount	- @MCTotalDiscount	,
							MainCurrencyRemaining	= MainCurrencyRemaining	+ @MainCurrencyTaxAmount	- @MCTotalDiscount
					WHERE GymSubscriptionID = @ID
					  AND Seq				= 1

				END

			END

		END

		SELECT	@Remaining				= SUM(Remaining)				,
				@MainCurrencyRemaining	= SUM(MainCurrencyRemaining)	,
				@Settled				= SUM(Settled)					,
				@MainCurrencySettled	= SUM(MainCurrencySettled)
			FROM GymSubscriptionPaymentSchedule
		WHERE GymSubscriptionID = @ID

		UPDATE GymSubscription
			SET Remaining				= @Remaining				,
				MainCurrencyRemaining	= @MainCurrencyRemaining	,
				Settled					= @Settled					,
				MainCurrencySettled		= @MainCurrencySettled
		WHERE ID = @ID

	END

	ELSE 
	IF	ISNULL(@InclusiveTax,0)						= 1
	AND	ISNULL(@TransferredFromSubscriptionID,0)	= 0
	BEGIN

		SELECT	@NetTotalAfterTax				= ISNULL(NetTotalAfterTax				, 0)	, 
				@MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax	, 0)	,
				@TaxAmount						= ISNULL(TaxAmount						, 0)	,
				@MainCurrencyTaxAmount			= ISNULL(MainCurrencyTaxAmount			, 0)	
			FROM GymSubscription
		WHERE ID = @ID

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymSubscriptionPaymentSchedule
		WHERE GymSubscriptionID = @ID

		IF ISNULL(@TransCount , 0 ) = 1
		BEGIN

			SELECT	@Price					= ISNULL(NetTotalAfterTax				, 0)	,
					@MainCurrencyPrice		= ISNULL(MainCurrencyNetTotalAfterTax	, 0)	,
					@Remaining				= ISNULL(Remaining						, 0)	,
					@MainCurrencyRemaining	= ISNULL(MainCurrencyRemaining			, 0)
				FROM GymSubscription
			WHERE ID = @ID

			UPDATE GymSubscriptionPaymentSchedule
				SET Amount					= @Price								,
					Settled					= ISNULL(Settled				, 0 )	,
					Remaining				= @Remaining							,
					MainCurrencyAmount		= @MainCurrencyPrice					,
					MainCurrencySettled		= ISNULL(MainCurrencySettled	, 0	)	,
					MainCurrencyRemaining	= @MainCurrencyRemaining 
			WHERE GymSubscriptionID = @ID

		END


		ELSE IF ISNULL(@TransCount , 0 ) > 1
		BEGIN

			IF @TotalDiscount > 0
			BEGIN
		
				SELECT	@Price				= SUM(ISNULL(Amount				, 0))	,
						@MainCurrencyPrice	= SUM(ISNULL(MainCurrencyAmount	, 0))
					FROM GymSubscriptionPaymentSchedule
				WHERE GymSubscriptionID = @ID

				IF	@Price				<> @NetTotalAfterTax
				AND @MainCurrencyPrice	<> @MainCurrencyNetTotalAfterTax
				BEGIN

					SET @MCTotalDiscount = @TotalDiscount * @ExchangeRate
					SET @MCTotalDiscount = DBO.Currency_GetRoundedValue(@MCTotalDiscount	, @MainCurrencyID	, -1)

					UPDATE GymSubscriptionPaymentSchedule
						SET Amount					= Amount				- @TotalDiscount	,
							Remaining				= Remaining				- @TotalDiscount	,
							MainCurrencyAmount		= MainCurrencyAmount	- @MCTotalDiscount	,
							MainCurrencyRemaining	= MainCurrencyRemaining	- @MCTotalDiscount
					WHERE GymSubscriptionID = @ID
					  AND Seq				= 1

				END

			END

		END

	END

END



-- SQL_STORED_PROCEDURE GymSubscription_CreateInvoice

CREATE PROCEDURE [dbo].[GymSubscription_CreateInvoice]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @InvoiceID					INT
	DECLARE @Remaining					DECIMAL(18,6)
	DECLARE @SubscriptionStatusID		VARCHAR(50)
	DECLARE @RemainingFeesAmount		DECIMAL(18,6)
	DECLARE @SubscriptionPaymentScheduleID	INT
				
	DECLARE @TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@Remaining				= Remaining					,
			@SubscriptionStatusID	= SubscriptionStatusID		,
			@RemainingFeesAmount	= RemainingFeesAmount
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubscriptionStatusID NOT IN ( 'Fetched' , 'Created' , 'Canceled'  )
	BEGIN

		IF ISNULL(@Remaining			, 0)	> 0
		OR ISNULL(@RemainingFeesAmount	, 0)	> 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(IT.ID)
				FROM GymInvoiceTrans IT
					INNER JOIN	GymInvoices I ON I.ID = IT.InvoiceID
			WHERE IT.ReferenceRecordTableRecordID	= @ID
			  AND I.TransStatusID					NOT IN ('Posted' , 'Rejected')
			  AND IT.ReferenceRecordTableName		= 'GymSubscription'

			IF ISNULL(@TransCount, 0) = 0
			BEGIN
				
				SET @InvoiceID = NULL
				
				SELECT @SubscriptionPaymentScheduleID = MIN(ID)
					FROM GymSubscriptionPaymentSchedule
				WHERE GymSubscriptionID = @ID
				  AND PaymentSchedualeStatusID <> 'Fully Paid'

				SELECT	@Remaining = Remaining
					FROM GymSubscriptionPaymentSchedule
				WHERE ID = @SubscriptionPaymentScheduleID
 
				INSERT INTO GymInvoices
					(	CompanyID					, TransDate						, CustID				, DescriptionEn					, DescriptionAr			,	 
						GymTransactionsTypeID		, CustPostingProfileID			, InvoiceNo				, TransCode						, CurrencyID			,
						TransStatusID				, PaymentTermID					, ReceiptCurrencyID		, ReceiptTypeID					, 
						CustTaxGroupID				, ReceiptExchangeRate			, ReceiptAmount			, ReceiptMethodID				, ReceiptMethodTypeID	, 
						ReceiptAccountTypeID		, ReceiptAccountCode			, ReceiptAccountID		, NetTotalBeforeTax				, 
						TotalTax					, NetTotalAfterTax				, MainCurrencyID		, ExchangeRate					,
						MainCurrencyReceiptAmount	, MainCurrencyNetTotalBeforeTax	, MainCurrencyTotalTax	, MainCurrencyNetTotalAfterTax	, LedgerVoucherID		, 
						PostedUser					, PostedDate					, CreatedUser			, CreatedDate					, Note					)

				SELECT	@CompanyID					, GETDATE()						, GS.CustID				, GS.DescriptionEn				, GS.DescriptionAr		, 
						'Subscription'				, CT.CustPostingProfileID		, NULL					, '****'						, GS.CurrencyID			, 
						'Created'					, CT.PaymentTermID				, GS.CurrencyID			, 1								,
						CT.TaxGroupID				, 0								, 0						, NULL							, NULL					,
						NULL						, NULL							, NULL					, 0								,
						0							, 0								, MainCurrencyID		, 0								,
						0							, 0								, 0						, 0								, NULL					,
						NULL						, NULL							, @UserID				, GETDATE()						, GS.Note
					FROM GymSubscription GS
						INNER JOIN CustTable CT ON CT.ID = GS.CustID
				WHERE GS.ID = @ID

				SET @InvoiceID = SCOPE_IDENTITY()

				EXECUTE GymInvoices_Create	NULL , @InvoiceID , @CompanyID  , @UserID  , @LanguageID

				DELETE FROM GymInvoiceTrans
					WHERE InvoiceID						= @InvoiceID
					  AND ReferenceRecordTableName		= 'GymSubscription'
					  AND ReferenceRecordTableRecordID	<> @ID

				UPDATE GymInvoiceTrans
					SET Checked			= 1							,
						ReceiptAmount	= ISNULL(TotalRemaining, 0)
				WHERE InvoiceID						=  @InvoiceID
				  AND ReferenceRecordTableRecordID	<> @ID

				UPDATE GymInvoices
					SET ReceiptAmount = @Remaining + @RemainingFeesAmount
				WHERE ID = @InvoiceID

			END

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Subscription status is not active or approved'
					
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك ليست فعالة او موافقة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymSubscription_FinalApprove


CREATE PROCEDURE [dbo].[GymSubscription_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @SubscriptionStatusID	VARCHAR(50)				DECLARE @GymSubscriptionID		INT

	DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@SubscriptionStatusID = SubscriptionStatusID
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubscriptionStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		UPDATE GymSubscription
			SET SubscriptionStatusID	= 'Approved'	
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Subscription status should be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لابد أن تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymSubscription_FirstApprove


CREATE PROCEDURE [dbo].[GymSubscription_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SubscriptionStatusID			VARCHAR(50)				DECLARE @GymSubscriptionID				INT
	DECLARE @NumberOfDays					INT						DECLARE @SubscriptionTypeID				INT
	DECLARE @StartDate						DATETIME				DECLARE @EndDate						DATETIME
	DECLARE @TransferredFromSubscriptionID	INT
	DECLARE @PeriodTypeID					VARCHAR(50)				DECLARE @PeriodValue					INT						
	DECLARE @NumberOfDays_New				INT						DECLARE @NumberOfDays_Type				INT
	DECLARE @EndDate_Type					DATETIME				DECLARE @TotalFreezeDays				INT

	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@SubscriptionStatusID			= SubscriptionStatusID			,
			@SubscriptionTypeID				= SubscriptionTypeID			,
			@StartDate						= StartDate						,
			@EndDate						= EndDate						,
			@TotalFreezeDays				= ISNULL(TotalFreezeDays,0)		,
			@TransferredFromSubscriptionID	= TransferredFromSubscriptionID
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubscriptionStatusID NOT IN ( 'Fetched' , 'Created' )
	BEGIN

		SET @ErrorMessage = 'Subscription status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لابد أن تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
	IF ISNULL(@TransferredFromSubscriptionID,0) = 0
	BEGIN

		SELECT	@PeriodTypeID	= PeriodTypeID	, 
				@PeriodValue	= PeriodValue 
			FROM GymSubscriptionTypes
		WHERE ID = @SubscriptionTypeID

		IF @PeriodTypeID = 'Daily'
			SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(DAY , @PeriodValue , @StartDate ))

		ELSE IF @PeriodTypeID = 'Weekly'
			SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(WEEK , @PeriodValue , @StartDate ))

		ELSE IF @PeriodTypeID = 'Monthly'
			SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(MONTH , @PeriodValue , @StartDate ))

		ELSE IF @PeriodTypeID = 'Yearly'
			SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(YEAR , @PeriodValue , @StartDate ))

		SET @NumberOfDays_Type = DATEDIFF ( DAY , DATEADD ( DAY , -1 , @StartDate ) , @EndDate_Type )

		SELECT @NumberOfDays = SUM ( NumberOfDays ) + @TotalFreezeDays
			FROM GymSubscriptionPaymentSchedule
		WHERE GymSubscriptionID = @ID

		SET @NumberOfDays_New =  DATEDIFF (DAY , @StartDate , DATEADD ( DAY , 1 , @EndDate ) )
	
		IF @NumberOfDays_New <> @NumberOfDays
		BEGIN
		
			SET @ErrorMessage = 'Total number of days in the payment scheduling does not equal the number of subscription days'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع عدد الايام في جدولة الدفع لا يساوي عدد ايام الاشتراك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @NumberOfDays_New <> @NumberOfDays_Type
		BEGIN

			SET @ErrorMessage = 'Total number of days in the subscription type does not equal the number of subscription days'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع عدد الايام في شاشة انواع الاشتراكات لا يساوي عدد ايام الاشتراك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @NumberOfDays <> @NumberOfDays_Type
		BEGIN

			SET @ErrorMessage = 'Total number of days in the payment scheduling does not equal the number of subscription days in subscription type'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع عدد الايام في جدولة الدفع لا يساوي عدد ايام الاشتراك في شاشة انواع الاشتراكات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
	END

END



-- SQL_STORED_PROCEDURE GymSubscription_LogAutomatic


CREATE PROCEDURE [dbo].[GymSubscription_LogAutomatic]
	@CustID								INT						, @GymSubscriptionID					INT					,
	@LogDate							DATETIME				, @LogStatusID							VARCHAR(50)			,
	@DescriptionEn						VARCHAR(255)			, @DescriptionAr						NVARCHAR(255)		,
	@ToCustID							INT						, @ReturnAmount							DECIMAL(18, 6)		,
	@SubscriptionTypeID					INT						, @NewSubscriptionTypeID				INT					,
	@SubscriptionPrice					DECIMAL(18, 6)			, @StartDate							DATETIME			,
	@EndDate							DATETIME				, @ClaimedAmount						DECIMAL(18, 6)		,
	@FreezeFromDate						DATETIME				, @FreezeToDate							DATETIME			,
	@ErrorMessage						VARCHAR(250) OUTPUT		, @LanguageID							INT					,
	@ReferenceTableName					VARCHAR(250)			, @ReferenceTableRecordID				INT					,
	@CreatedUser						INT						, @CreatedDate							DATETIME			,
	@CompanyID							INT						, @Note									VARCHAR(255)		,
	@NumberOfFreezingDays				INT						, @ActualNumberOfFreezingDays			INT					,
	@SubscriptionActionID				VARCHAR(50)				, @FeesAmount							DECIMAL(18, 6)		,
	@SuggestedReturnAmount				DECIMAL(18, 6)			, @ReferenceMenuID						INT					,
	@ID									INT		OUTPUT			, @CurrencyID							VARCHAR(4)			,
	@NetTotalBeforeDiscount				DECIMAL(18, 6)			, @TotalDiscount						DECIMAL(18, 6)		, 
	@NetTotalAfterDiscount				DECIMAL(18, 6)			, @TotalTax								DECIMAL(18, 6)		, 
	@NetTotalAfterTax					DECIMAL(18, 6)			, @Remaining							DECIMAL(18, 6)		,
	@MainCurrencyAmount					DECIMAL(18, 6)			, @MainCurrencyNetTotalAfterDiscount	DECIMAL(18, 6)		,
	@MainCurrencyNetTotalAfterTax		DECIMAL(18, 6)			, @MainCurrencyTaxAmount				DECIMAL(18, 6)		,
	@MainCurrencyID						VARCHAR(4)				, @Settled								DECIMAL(18, 6)		,
	@ExchangeRate						DECIMAL(18, 6)			, @DiscountPercentage					DECIMAL(18, 6)		,
	@NewSubscriptionID					INT						, @OldSubscriptionID					INT

AS
BEGIN

	IF @CustID IS NULL
	BEGIN 

		SET @ErrorMessage = 'The customer is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'اسم العميل غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	INSERT INTO GymSubscriptionLogs
		(	CustID					, GymSubscriptionID		, LogStatusID						, LogDate							, DescriptionEn				, DescriptionAr					, 
			ToCustID				, ReturnAmount			, SubscriptionTypeID				, NewSubscriptionTypeID				, SubscriptionPrice			, StartDate						, 
			EndDate					, ClaimedAmount			, FreezeFromDate					, FreezeToDate						, ReferenceTableName		, ReferenceTableRecordID		,
			CreatedUser				, CreatedDate			, CompanyID							, Note								, TotalFreezingDays			, ActualFreezingDays			,
			SubscriptionActionID	, FeesAmount			, ReferenceMenuID					, SuggestedReturnAmount				, CurrencyID				, Settled						,
			NetTotalBeforeDiscount	, TotalDiscount			, NetTotalAfterDiscount				, TotalTax							, NetTotalAfterTax			, Remaining						,
			MainCurrencyAmount		, MainCurrencyID		, MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax		, MainCurrencyTaxAmount		, ExchangeRate					,
			DiscountPercentage		, NewSubscriptionID		, OldSubscriptionID					)

	VALUES	
		(	@CustID					, @GymSubscriptionID	, @LogStatusID						, @LogDate							, @DescriptionEn			, @DescriptionAr				, 
			@ToCustID				, @ReturnAmount			, @SubscriptionTypeID				, @NewSubscriptionTypeID			, @SubscriptionPrice		, @StartDate					, 
			@EndDate				, @ClaimedAmount		, @FreezeFromDate					, @FreezeToDate						, @ReferenceTableName		, @ReferenceTableRecordID		,
			@CreatedUser			, @CreatedDate			, @CompanyID						, @Note								, @NumberOfFreezingDays		, @ActualNumberOfFreezingDays	,
			@SubscriptionActionID	, @FeesAmount			, @ReferenceMenuID					, @SuggestedReturnAmount			, @CurrencyID				, @Settled						,
			@NetTotalBeforeDiscount	, @TotalDiscount		, @NetTotalAfterDiscount			, @TotalTax							, @NetTotalAfterTax			, @Remaining					,
			@MainCurrencyAmount		, @MainCurrencyID		, @MainCurrencyNetTotalAfterDiscount, @MainCurrencyNetTotalAfterTax		, @MainCurrencyTaxAmount	, @ExchangeRate					,
			@DiscountPercentage		, @NewSubscriptionID	, @OldSubscriptionID				)	

	SET @ID = SCOPE_IDENTITY()

END



-- SQL_STORED_PROCEDURE GymSubscription_Open


CREATE PROCEDURE[dbo].[GymSubscription_Open] 
	@MenuID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @GymSubscriptionID				INT			DECLARE @CountID				INT
	DECLARE @FromDate						DATETIME	DECLARE @ToDate					DATETIME
	DECLARE @PaymentOverDue					INT			DECLARE @CustID					INT
	DECLARE @NumberOfDaysToExpiration		INT			DECLARE @SubscriptionStatusID	VARCHAR(50)

	DECLARE GymSubscription CURSOR FOR
		SELECT ID , SubscriptionStatusID
			FROM GymSubscription
				WHERE SubscriptionStatusID NOT IN ('Approved' , 'Created' , 'Closed' )

	OPEN GymSubscription
	FETCH NEXT FROM GymSubscription INTO @GymSubscriptionID  , @SubscriptionStatusID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		BEGIN

			SELECT @CountID = COUNT(ID)	
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID			= @GymSubscriptionID
			  AND PaymentSchedualeStatusID	IN ('Created' , 'Partially Paid')

			IF @CountID > 0
			BEGIN

				SELECT @NumberOfDaysToExpiration = IIF ( DATEDIFF(DAY, GETDATE(), FromDate) < 0 , DATEDIFF(DAY, GETDATE(), FromDate) , 0 )
					FROM GymSubscriptionPaymentSchedule
				WHERE ID = (SELECT MIN(ID)
								FROM GymSubscriptionPaymentSchedule
									WHERE GymSubscriptionID			= @GymSubscriptionID
									  AND PaymentSchedualeStatusID	IN ('Created' , 'Partially Paid')) 

				UPDATE GymSubscription
					SET FollowUpTypeID			 = 'Payment Overdue'			,	
						NumberOfDaysToExpiration = @NumberOfDaysToExpiration
				WHERE ID = @GymSubscriptionID 

			END

		END

		BEGIN
			
			SELECT @CountID = COUNT(ID)	
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID			= @GymSubscriptionID
			  AND PaymentSchedualeStatusID	= ('Fully Paid')

			IF @CountID > 0
			BEGIN

				SELECT @NumberOfDaysToExpiration = IIF( DATEDIFF(DAY, GETDATE(), ToDate) > 0 , DATEDIFF(DAY, GETDATE(), ToDate) , 0 )
					FROM GymSubscriptionPaymentSchedule
				WHERE ID = (SELECT MAX(ID)
								FROM GymSubscriptionPaymentSchedule
									WHERE GymSubscriptionID			= @GymSubscriptionID
									  AND PaymentSchedualeStatusID	= 'Fully Paid')

				UPDATE GymSubscription
					SET FollowUpTypeID			 = 'Renew'						,	
						NumberOfDaysToExpiration = @NumberOfDaysToExpiration
				WHERE ID = @GymSubscriptionID
			END
		END

		FETCH NEXT FROM GymSubscription INTO @GymSubscriptionID , @SubscriptionStatusID

	END

	CLOSE GymSubscription
	DEALLOCATE GymSubscription

END




-- SQL_STORED_PROCEDURE GymSubscription_Reject

CREATE PROCEDURE [dbo].[GymSubscription_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SubscriptionStatusID	VARCHAR(50)
	
	DECLARE @ErrorMessage			VARCHAR(255)
		
	SELECT @SubscriptionStatusID = SubscriptionStatusID
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubscriptionStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		UPDATE GymSubscription
			SET SubscriptionStatusID = 'Rejected'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Subscription status should be Fetched or Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب او منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymSubscription_Revoke
CREATE PROCEDURE [dbo].[GymSubscription_Revoke]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SubscriptionStatusID			VARCHAR(50)
	DECLARE @CustID							INT
	DECLARE @TransferredFromSubscriptionID	INT

	DECLARE @TransCount						INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@SubscriptionStatusID			= SubscriptionStatusID			,
			@CustID							= CustID						,
			@TransferredFromSubscriptionID	= TransferredFromSubscriptionID
		FROM GymSubscription
	WHERE ID = @ID

	SET @TransCount = 0

	SELECT @TransCount = COUNT ( ID )
		FROM GymSubscriptionJournals
	WHERE CustID = @CustID
	  AND JournalsStatusID IN ( 'Fetched' , 'Approved' )
	  AND GymSubscriptionID = @ID
	  --AND JournalTypeID		IN ( 'Freezed' , 'Unfreeze' , 'Renew' )
	  
	IF ISNULL ( @TransCount , 0 ) > 0
	BEGIN

		SET @ErrorMessage = 'There are journal transaction for this subscription' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد حركات تمت على هذا الاشتراك' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--IF @TransferredFromSubscriptionID IS NOT NULL
	--BEGIN

	--	SET @TransCount = 0

	--	SELECT @TransCount = COUNT ( ID )
	--		FROM GymSubscriptionJournals
	--	WHERE JournalsStatusID IN ( 'Fetched' , 'Approved' )
	--	  AND GymSubscriptionID = @TransferredFromSubscriptionID
	--	  --AND JournalTypeID		IN ( 'Freezed' , 'Unfreeze' , 'Renew' )
	  
	--	IF ISNULL ( @TransCount , 0 ) > 0
	--	BEGIN

	--		SET @ErrorMessage = 'There are journal transaction for this subscription' 

	--		IF @LanguageID = 2
	--			SET @ErrorMessage = 'يوجد حركات تمت على هذا الاشتراك' 

	--		RAISERROR(@ErrorMessage , 18 , 1)
	--		RETURN

	--	END

	--END

	IF @SubscriptionStatusID = 'Approved'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(G.ID)
			FROM GymSubscription G
				INNER JOIN GymInvoiceTrans IT ON G.ID = IT.ReferenceRecordTableRecordID
				INNER JOIN GymInvoices I ON I.ID = IT.InvoiceID
		WHERE G.ID = @ID

		IF ISNULL ( @TransCount , 0 ) = 0
		BEGIN

			UPDATE GymSubscription
				SET SubscriptionStatusID	= 'Fetched'	,
					LastUpdatedDate			= GETDATE()
			WHERE ID = @ID

			IF @TransferredFromSubscriptionID  IS NULL
			BEGIN

				EXECUTE GymSubscription_Clear NULL , @ID , @CompanyID , @UserID , @LanguageID

			END

		END

		ELSE
		BEGIN

			SET @ErrorMessage = 'There are invoice transactions for this subscription please Revoke this transactions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد حركات فوترة على هذا الاشتراك، يرجى إلغاء هذه الحركات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Subscription Status should be Approved' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لابد ان تكون موافقة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymSubscription_Validate


CREATE PROCEDURE [dbo].[GymSubscription_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SubStatus						VARCHAR(50)			
	DECLARE @StartDate						DATETIME			
	DECLARE	@ErrorMessage					VARCHAR(250)		
	DECLARE @NetTotalAfterDiscount			DECIMAL(18,6)		
	DECLARE @SubDate						DATETIME
	DECLARE @EndDate						DATETIME 
	DECLARE @Price							DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)
	DECLARE @TransferredFromSubscriptionID	INT

	SELECT	@SubStatus						= SubscriptionStatusID				, 
			@EndDate						= CONVERT(DATE,EndDate)				, 
			@NetTotalAfterDiscount			= NetTotalAfterDiscount				, 
			@StartDate						= CONVERT(DATE,StartDate)			,
			@SubDate						= CONVERT(DATE,SubscriptionDate)	,
			@NetTotalAfterTax				= NetTotalAfterTax					,
			@TransferredFromSubscriptionID	= TransferredFromSubscriptionID
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubStatus IN ( 'Fetched' , 'Created' )
	BEGIN

		IF CONVERT(DATE,@SubDate) > CONVERT (DATE,@StartDate)
		BEGIN

			SET @ErrorMessage = 'Subscription date should be before start date'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ الاشتراك لابد ان يكون قبل بداية تفعيل الاشتراك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE,@StartDate) > CONVERT(DATE,@EndDate)
		BEGIN

			SET @ErrorMessage = 'End date should be after start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ انتهاء فاعلية الاشتارك لا بد أن يكون بعد بداية تفعيل الاشتراك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE,@StartDate)			< CONVERT(DATE,GETDATE())
		AND @TransferredFromSubscriptionID	IS NULL
		BEGIN

			SET @ErrorMessage = 'Start date should be after today date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ بداية فاعلية الاشتارك لا بد أن يكون مساوي لتاريخ اليوم او بعده'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @Price = 0

		SELECT @Price = SUM(Amount)
			FROM GymSubscriptionPaymentSchedule
		WHERE GymSubscriptionID = @ID

		IF @Price <> @NetTotalAfterTax
		BEGIN
		
			SET @ErrorMessage = 'Subscription price after calculating the tax is not equal to the sum of the price in the payment schedule'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'سعر الاشتراك بعد احتساب الضريبة لا يساوي مجموع السعر في جدولة الدفع'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Subscription status should be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لابد أن تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymSubscriptionJournal_Clear
CREATE PROCEDURE [dbo].[GymSubscriptionJournal_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @JournalsStatusID			VARCHAR(50)
	DECLARE @JournalTypeID				VARCHAR(50)
	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@JournalsStatusID	= JournalsStatusID	,
			@JournalTypeID		= JournalTypeID
		FROM GymSubscriptionJournals	
	WHERE ID = @ID

	IF @JournalsStatusID = 'Fetched'
	BEGIN

		DELETE FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID	= @ID

		IF @JournalTypeID = 'Transfer'
		BEGIN

			UPDATE GymSubscriptionJournals
				SET JournalsStatusID		= 'Created'
			WHERE ID = @ID

		END

		IF @JournalTypeID <> 'Transfer'
		BEGIN
		
			UPDATE GymSubscriptionJournals
				SET JournalsStatusID		= 'Created'	,
					NewSubscriptionTypeID	= NULL
			WHERE ID = @ID
		
		END 

	END

	ELSE IF @JournalsStatusID <> 'Fetched'
	BEGIN

		SET @ErrorMessage = 'Journal status not fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة ليست جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymSubscriptionJournal_Create

CREATE PROCEDURE [dbo].[GymSubscriptionJournal_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@JournalCode								VARCHAR(50)				DECLARE	@JournalTypeID								VARCHAR(250)
	DECLARE @CustID										INT						DECLARE @GymSubscriptionID							INT
	DECLARE @JournalsStatusID							VARCHAR(50)				DECLARE @JournalDate								DATETIME
	DECLARE @SubscriptionTypeID							INT						DECLARE	@NewSubscriptionTypeID						INT
	DECLARE @TaxGroupID									INT						DECLARE @SuggestedReturnAmount						DECIMAL(18,6)
	DECLARE @ReturnAmount								DECIMAL(18,6)			DECLARE @ToCustID									INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)			DECLARE @TotalDiscount								DECIMAL(18,6)
	DECLARE @CurrencyID									VARCHAR(4)				
	DECLARE @StartDate									DATETIME				DECLARE @EndDate									DATETIME
	DECLARE	@ExchangeRate								DECIMAL(18,6)			DECLARE @MainCurrencyID								VARCHAR(4)
	DECLARE @ClaimedAmount								DECIMAL(18,6)			DECLARE @MainCurrencyClaimedAmount					DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount						DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)
	DECLARE @TaxAmount									DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount						DECIMAL(18,6)
	DECLARE @NetTotalAfterTax							DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax				DECIMAL(18,6)
	DECLARE @FreezeFromDate								DATETIME				DECLARE @FreezeToDate								DATETIME
	DECLARE @FreezingPackageID							INT
	DECLARE	@SubscriptionJournalSeqID					INT						DECLARE @MainCurrencySuggestedReturnAmount			DECIMAL(18,6)
	DECLARE @MainCurrencyReturnAmount					DECIMAL(18,6)

	DECLARE @SeqToDate									INT						DECLARE @SubscriptionTypeToDate						INT
	DECLARE @Price										DECIMAL(18,6)			DECLARE @PeriodTypeID								VARCHAR(50)
	DECLARE @PeriodValue								INT						DECLARE @InclusiveTax								BIT
	DECLARE @FromDate									DATETIME				DECLARE @ToDate										DATETIME
	DECLARE @GracePeriodToPay							INT						DECLARE @MainCurrencyPrice							DECIMAL(18,6)

	DECLARE @Seq_J										INT	
	DECLARE @FromDate_J									DATETIME				DECLARE @ToDate_J									DATETIME
	DECLARE @PaymentSchedualeStatusID_J					VARCHAR(50)				DECLARE @Amount_J									DECIMAL(18,6)
	DECLARE @Remaining_J								DECIMAL(18,6)			DECLARE @Settled_J									DECIMAL(18,6)
	DECLARE @NumberOfDays_J								INT						DECLARE @GracePeriodToPay_J							DECIMAL(18,6)
	DECLARE @CurrencyID_J								VARCHAR(4)				DECLARE @MainCurrencyAmount_J						DECIMAL(18,6)
	DECLARE @MainCurrencySettled_J						DECIMAL(18,6)

	DECLARE @StartDate_Sub								DATETIME				DECLARE @EndDate_Sub								DATETIME
	DECLARE @NetTotalAfterTax_Sub						DECIMAL(18,6)			DECLARE @MainCurrencySettled_Sub					DECIMAL(18,6)
	DECLARE @Settled									DECIMAL(18,6)			DECLARE @Remaining									DECIMAL(18,6)
	DECLARE @MainCurrencyAmount_Sub						DECIMAL(18,6)			DECLARE @Amount										DECIMAL(18,6)

	DECLARE @RevenueAmountPerDay						DECIMAL(18,6)			DECLARE @ActualAmount_PerDay						DECIMAL(18,6)
	DECLARE @RevenueAmount								DECIMAL(18,6)			DECLARE @ActualFreezingDays							INT
	DECLARE @NewSubscriptionPrice						DECIMAL(18,6)			DECLARE @Seq										INT
	DECLARE @GracePeriodToRenew							INT

	DECLARE @ClaimedAmount_PS							DECIMAL(18,6)			DECLARE @MainCurrencyClaimedAmount_PS				DECIMAL(18,6)

	DECLARE @NumberOfDays								INT						DECLARE @PaymentScheduleID							INT

	DECLARE @TransCount									INT						DECLARE @ErrorMessage								VARCHAR(255)

	SELECT	@JournalCode			= JournalCode			, @JournalsStatusID			= JournalsStatusID			,
			@CustID					= CustID				, @JournalTypeID			= JournalTypeID				,
			@GymSubscriptionID		= GymSubscriptionID		, 
			@JournalDate			= JournalDate			, @NewSubscriptionTypeID	= NewSubscriptionTypeID		,
			@DiscountPercentage		= DiscountPercentage	, @TaxGroupID				= TaxGroupID				,
			@TotalDiscount			= TotalDiscount			, @TaxAmount				= TaxAmount					,
			@ClaimedAmount			= ClaimedAmount			,
			@NetTotalAfterDiscount	= NetTotalAfterDiscount	, @NetTotalAfterTax			= NetTotalAfterTax			,
			@CurrencyID				= CurrencyID			, @EndDate					= EndDate					,
			@StartDate				= StartDate				, @ReturnAmount				= ISNULL(ReturnAmount,0)	,
			@FreezeFromDate			= FreezeFromDate		, @FreezeToDate				= FreezeToDate				,
			@FreezingPackageID		= FreezingPackageID		,
			@ToCustID				= ToCustID				, @ReturnAmount				= ISNULL(ReturnAmount,0)
		FROM GymSubscriptionJournals
	WHERE ID = @ID

	SELECT	@StartDate_Sub				= StartDate				, @EndDate_Sub				= ISNULL(ExtendedEndDate,EndDate)	,
			@NetTotalAfterTax_Sub		= NetTotalAfterTax		, @Amount					= Amount							,
			@Remaining					= Remaining				, @Settled					= Settled							,
			@MainCurrencySettled_Sub	= MainCurrencySettled	, @MainCurrencyAmount_Sub	= MainCurrencyAmount				,
			@ActualFreezingDays			= ActualFreezingDays	, @SubscriptionTypeID		= SubscriptionTypeID
		FROM GymSubscription
	WHERE ID = @GymSubscriptionID

	SELECT	@NewSubscriptionPrice	= TotalPrice				,
			@PeriodTypeID			= PeriodTypeID				,
			@InclusiveTax			= ISNULL(InclusiveTax,0)
		FROM GymSubscriptionTypes
	WHERE ID = @NewSubscriptionTypeID

	SELECT @NumberOfDays = SUM(NumberOfDays)
		FROM GymSubscriptionPaymentSchedule
	WHERE GymSubscriptionID = @GymSubscriptionID

	SELECT @TaxGroupID = TaxGroupID 
		FROM CustTable 
	WHERE ID = @CustID

	IF @JournalsStatusID = 'Created'
	BEGIN

		------- (STEP 1) : GENERATE SEQUENSE -------------
		IF @JournalCode = '****'
		BEGIN

			SELECT @SubscriptionJournalSeqID = SubscriptionJournalSeqID 
				FROM GymParameter
			WHERE ID = 1

			IF 	@SubscriptionJournalSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Subscription journal sequence is not defined in gym parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل قيود الاشتراكات غير معرف فى متغيرات النادي'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			ENd

			EXECUTE SysSequences_GenerateSequence	@SubscriptionJournalSeqID		,
													@CompanyID						, @JournalDate			, 
													@JournalCode		 OUTPUT		, @ErrorMessage OUTPUT	, 1 

			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GymSubscriptionJournals
				SET JournalCode = @JournalCode					
			WHERE ID = @ID

		END

		--- (VALIDATION 1 ): CHECK IF THE MAIN CUREENCY , CUREENCY AND ExchangeRate IS NULL
		BEGIN
		
			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
			IF @CurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Currency iS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' لاتوجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
	
			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Main currency is NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @CurrencyID = @MainCurrencyID
				SET @ExchangeRate = 1
			ELSE
				SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @JournalDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GymSubscriptionJournals
				SET CurrencyID			= @CurrencyID		,
					MainCurrencyID		= @MainCurrencyID	,
					ExchangeRate		= @ExchangeRate							
			WHERE ID = @ID

		END

		------- (STEP 2) : CHECK ABOUT Journal Type -------------

		IF @JournalTypeID IN ( 'Freeze' , 'Unfreeze' )
		BEGIN

			IF @JournalTypeID = 'Freeze'
			BEGIN

				IF @FreezeFromDate	IS NULL
				OR @FreezeToDate	IS NULL
				BEGIN

					SET @ErrorMessage = 'Start freeze date or end freeze date not specified'

					IF @LanguageID = 2
						SET @ErrorMessage = 'تاريخ بدأ التجميد او انتهاء التجميد غير محدد' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			INSERT INTO GymSubscriptionJournalPaymentSchedule
					(	CompanyID							, Seq						, 
						FromDate							, ToDate					, SubscriptionJournalID	, 
						Amount								, Settled					, Remaining				,
						CurrencyID							, MainCurrencyID			,
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID	)

			SELECT		CompanyID							, Seq					,
						FromDate							, ToDate				, @ID					,
						Amount								, Settled				, Remaining				,
						CurrencyID							, MainCurrencyID		, 
						MainCurrencyAmount					, MainCurrencySettled	, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay		, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID	, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID						= @GymSubscriptionID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			UPDATE GymSubscriptionJournals
				SET EndDate		= @EndDate_Sub		,
					StartDate	= @StartDate_Sub
			WHERE ID = @ID

			SET @ClaimedAmount	= 0
			SET @ReturnAmount	= 0

		END

		ELSE IF @JournalTypeID = 'Renew' 
		BEGIN

			IF ISNULL ( @NewSubscriptionTypeID , 0 ) = 0
			BEGIN

				SET @ErrorMessage = 'Please specify new subscription type'

				IF @LanguageID = 2
					SET @ErrorMessage = 'الرجاء تحديد نوع الاشتراك الجديد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			INSERT INTO GymSubscriptionJournalPaymentSchedule
					(	CompanyID							, Seq					, 
						FromDate							, ToDate				, SubscriptionJournalID	, 
						Amount								, Settled				, Remaining				,
						CurrencyID							, MainCurrencyID		,
						MainCurrencyAmount					, MainCurrencySettled	, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay		, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID	, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID				)

			SELECT		CompanyID							, Seq					,
						FromDate							, ToDate				, @ID					,
						Amount								, Settled				, Remaining				,
						CurrencyID							, MainCurrencyID		, 
						MainCurrencyAmount					, MainCurrencySettled	, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay		, 
						'Closed'							, SubscriptionTypeID	, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID						= @GymSubscriptionID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			SELECT @StartDate = DATEADD(DAY,1,@StartDate_Sub)

			------- (STEP 2.1) : FETCH PAYMENT SCHEDUALE -------------
			DECLARE SubscriptionPaymentScheduleType CURSOR FOR
				SELECT	 Seq			, SubscriptionTypeID , Price			,
						 PeriodTypeID	, PeriodValue		 , GracePeriodToPay
					FROM GymSubscriptionPaymentScheduleType
						WHERE SubscriptionTypeID = @NewSubscriptionTypeID

			OPEN SubscriptionPaymentScheduleType
			FETCH NEXT FROM SubscriptionPaymentScheduleType INTO	@SeqToDate		, @SubscriptionTypeToDate	, @Price			, 
																	@PeriodTypeID	, @PeriodValue				, @GracePeriodToPay

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @Price				= DBO.Currency_GetRoundedValue(@Price				, @CurrencyID	, -1)

				SET @MainCurrencyPrice	= 0

				SET @MainCurrencyPrice	= @Price * @ExchangeRate

				SET @MainCurrencyPrice	= DBO.Currency_GetRoundedValue(@MainCurrencyPrice	, @MainCurrencyID	, -1)

				BEGIN

					IF @PeriodTypeID = 'Daily'
						SET @ToDate = DATEADD (DD , -1 , DATEADD(DAY , @PeriodValue , @StartDate ))

					ELSE IF @PeriodTypeID = 'Weekly'
						SET @ToDate = DATEADD (DD , -1 , DATEADD(WEEK , @PeriodValue , @StartDate ))

					ELSE IF @PeriodTypeID = 'Monthly'
						SET @ToDate = DATEADD (DD , -1 , DATEADD(MONTH , @PeriodValue , @StartDate ))

					ELSE IF @PeriodTypeID = 'Yearly'
						SET @ToDate = DATEADD (DD , -1 , DATEADD(YEAR , @PeriodValue , @StartDate ))

				END

				--IF MONTH(@ToDate) = 2 AND DAY(@ToDate) = 28
				--	SET @ToDate = @ToDate
				--ELSE
				--	SET @ToDate = DATEADD(DAY , -1 , @ToDate )
				
				--SELECT @SeqToDate = MAX(Seq) + 1
				--	FROM GymSubscriptionJournalPaymentSchedule
				--WHERE SubscriptionJournalID = @ID

				--IF	MONTH(@ToDate)	= 2 
				--AND DAY(@ToDate)	<> ( SELECT DAY(ToDate)
				--							 FROM GymSubscriptionPaymentSchedule
				--						 WHERE GymSubscriptionID = @ID
				--						   AND Seq = @SeqToDate - 1 )
				--	SET @ToDate = DATEADD ( DAY , 1 , @ToDate )

				--IF CONVERT(DATE, @ToDate) > CONVERT(DATE, @EndDate) 
				--	SET @ToDate = @EndDate
				--SET @NumberOfDays = DATEDIFF(DAY , @StartDate , @ToDate ) + 1

				INSERT INTO GymSubscriptionJournalPaymentSchedule
					(	CompanyID							, Seq						, 
						FromDate							, ToDate					, SubscriptionJournalID	, 
						Amount								, Settled					, Remaining				,
						CurrencyID							, MainCurrencyID			,
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID	)

				VALUES	
					(	@CompanyID							, @SeqToDate				,
						@StartDate							, @ToDate					, @ID					,
						@Price								, 0							, @Price				,
						@CurrencyID							, @MainCurrencyID			,
						@MainCurrencyPrice					, 0							, @MainCurrencyPrice	,
						'Created'							, @GracePeriodToPay			,
						'Active'							, @NewSubscriptionTypeID	, @NumberOfDays			,
						'GymSubscriptionJournals'			, @ID						)

				SET @StartDate = DATEADD (DD , 1 , @ToDate)

				FETCH NEXT FROM SubscriptionPaymentScheduleType INTO	@SeqToDate		, @SubscriptionTypeToDate	, @Price			, 
																		@PeriodTypeID	, @PeriodValue				, @GracePeriodToPay

			END

			CLOSE SubscriptionPaymentScheduleType
			DEALLOCATE SubscriptionPaymentScheduleType

			IF @SubscriptionTypeID = @NewSubscriptionTypeID
			BEGIN

				SELECT @ClaimedAmount = Amount
					FROM GymSubscription
				WHERE ID = @GymSubscriptionID

				SELECT @GracePeriodToRenew = ISNULL(GracePeriodToRenew,0)
					FROM GymSubscriptionTypes
				WHERE ID = @SubscriptionTypeID

				IF CONVERT( DATE, DATEADD(DAY,@GracePeriodToRenew,@EndDate_Sub) ) < CONVERT(DATE,@JournalDate)
				BEGIN

					SELECT @DiscountPercentage = RenewDiscountPercentage
						FROM GymSubscriptionTypes
					WHERE ID = @SubscriptionTypeID

				END

			END

			ELSE IF @SubscriptionTypeID <> @NewSubscriptionTypeID
			BEGIN

				SELECT @ClaimedAmount = TotalPrice
					FROM GymSubscriptionTypes
				WHERE ID = @NewSubscriptionTypeID
				
				SELECT @GracePeriodToRenew = ISNULL(GracePeriodToRenew,0)
					FROM GymSubscriptionTypes
				WHERE ID = @SubscriptionTypeID

				IF CONVERT( DATE, DATEADD(DAY,@GracePeriodToRenew,@EndDate_Sub) ) < CONVERT(DATE,@JournalDate)
				BEGIN

					SELECT @DiscountPercentage = RenewDiscountPercentage
						FROM GymSubscriptionTypes
					WHERE ID = @SubscriptionTypeID

				END

			END

			SET @ReturnAmount = 0

		END

		ELSE IF @JournalTypeID = 'Transfer' 
		BEGIN
			
			IF @ToCustID IS NULL
			BEGIN

				SET @ErrorMessage = 'Customer to whom the subscription will be transferred has not been specified or is not existe'

				IF @LanguageID = 2
					SET @ErrorMessage = 'العميل الذي سيتم تحويل الاشتراك له لم يتم تحديده او غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			INSERT INTO GymSubscriptionJournalPaymentSchedule
					(	CompanyID							, Seq						, 
						FromDate							, ToDate					, SubscriptionJournalID	, 
						Amount								, Settled					, Remaining				,
						CurrencyID							, MainCurrencyID			,
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID	)

			SELECT		CompanyID							, Seq						,
						FromDate							, ToDate					, @ID					,
						Amount								, Settled					, Remaining				,
						CurrencyID							, MainCurrencyID			, 
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID						= @GymSubscriptionID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			SELECT @ClaimedAmount = ISNULL(TransferFeesAmount , 0 )
				FROM GymSubscriptionTypes
			WHERE ID = @SubscriptionTypeID

			SELECT	@Seq = MAX(Seq) + 1
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID = @ID

			SET @ClaimedAmount				= DBO.Currency_GetRoundedValue(@ClaimedAmount				, @CurrencyID	, -1)

			SET @MainCurrencyClaimedAmount	= 0

			SET @MainCurrencyClaimedAmount	= @ClaimedAmount * @ExchangeRate

			SET @MainCurrencyClaimedAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyClaimedAmount	, @MainCurrencyID	, -1)

			UPDATE GymSubscriptionJournals
				SET NewSubscriptionTypeID	= @SubscriptionTypeID	,
					EndDate					= @EndDate_Sub			,
					StartDate				= @StartDate_Sub
			WHERE ID = @ID
			
			SET @NewSubscriptionTypeID	= @SubscriptionTypeID
			SET @ReturnAmount			= 0

		END

		ELSE IF @JournalTypeID = 'Upgrade' 
		BEGIN

			IF ISNULL ( @NewSubscriptionTypeID , 0 ) = 0
			BEGIN

				SET @ErrorMessage = 'Please specify new subscription type'

				IF @LanguageID = 2
					SET @ErrorMessage = 'الرجاء تحديد نوع الاشتراك الجديد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT	@Seq		= MAX(Seq) + 1							,
					@FromDate_J = DATEADD (DAY , 1 , MAX ( ToDate ) )
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID = @GymSubscriptionID

			IF @PeriodTypeID = 'Daily'
				SET @EndDate =	DATEADD ( DAY , ( SELECT DATEDIFF ( DAY, ISNULL(ExtendedEndDate, EndDate ) , EndDate) FROM GymSubscription WHERE ID = @GymSubscriptionID ) ,
								DATEADD	( DAY , ( SELECT ISNULL(ActualFreezingDays,0) FROM GymSubscription WHERE ID = @GymSubscriptionID ) , 
										( SELECT DATEADD ( DAY , -1 , ( SELECT DATEADD ( DAY , ( SELECT PeriodValue FROM GymSubscriptionTypes WHERE ID = @NewSubscriptionTypeID )  , @StartDate_Sub ) ) ) ) ) )

			ELSE IF @PeriodTypeID = 'Monthly'
				SET @EndDate =	DATEADD ( DAY , ( SELECT DATEDIFF ( DAY, ISNULL(ExtendedEndDate, EndDate ) , EndDate) FROM GymSubscription WHERE ID = @GymSubscriptionID ) ,
								DATEADD	( DAY , ( SELECT ISNULL(ActualFreezingDays,0) FROM GymSubscription WHERE ID = @GymSubscriptionID ) ,
										( SELECT DATEADD ( DAY , -1 , ( SELECT DATEADD(MONTH , (SELECT PeriodValue FROM GymSubscriptionTypes WHERE ID = @NewSubscriptionTypeID )  , @StartDate_Sub ) ) ) ) ) )

			SET @ClaimedAmount					= @NewSubscriptionPrice - @Amount

			SET @ClaimedAmount					= DBO.Currency_GetRoundedValue(@ClaimedAmount				, @CurrencyID, -1)

			SET @MainCurrencyClaimedAmount		= 0

			SET @MainCurrencyClaimedAmount		= @ClaimedAmount * @ExchangeRate

			SET @MainCurrencyClaimedAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyClaimedAmount	, @MainCurrencyID, -1)

			SET @ClaimedAmount_PS				= IIF ( ISNULL ( @NetTotalAfterTax , @NewSubscriptionPrice ) = @NewSubscriptionPrice ,
																 @NewSubscriptionPrice	- @MainCurrencyAmount_Sub	, 
																 @NetTotalAfterTax		- @NetTotalAfterTax_Sub		)

			SET @ClaimedAmount_PS				= DBO.Currency_GetRoundedValue(@ClaimedAmount_PS				, @CurrencyID, -1)

			SET @MainCurrencyClaimedAmount_PS	= 0

			SET @MainCurrencyClaimedAmount_PS	= @ClaimedAmount_PS * @ExchangeRate

			SET @MainCurrencyClaimedAmount_PS	= DBO.Currency_GetRoundedValue(@MainCurrencyClaimedAmount_PS	, @MainCurrencyID, -1)

			SET @GracePeriodToPay				= 1

			SET @NumberOfDays					= DATEDIFF ( DAY , @FromDate_J , @EndDate ) + 1

			INSERT INTO GymSubscriptionJournalPaymentSchedule
				(	CompanyID					, Seq						, FromDate								, 
					ToDate						, SubscriptionJournalID		, Amount								, 
					PaymentSchedualeStatusID	, Remaining					, GracePeriodToPay						,
					SubscriptionTypeID			, NumberOfDays				, Settled								, 
					ReferenceTableName			, ReferenceTableRecordID	, SubscriptionPaymentScheduleStatusID	, 
					MainCurrencyID				, MainCurrencyAmount		, MainCurrencySettled					, 
					MainCurrencyRemaining		, CurrencyID				)

			VALUES																										
				(	@CompanyID					, @Seq							, @FromDate_J						,
					@EndDate					, @ID							, @ClaimedAmount_PS					,
					'Created'					, @ClaimedAmount_PS				, @GracePeriodToPay					,
					@NewSubscriptionTypeID		, @NumberOfDays					, 0									,
					'GymSubscriptionJournals'	, @ID							, 'Active'							, 
					@MainCurrencyID				, @MainCurrencyClaimedAmount	, 0									, 
					@MainCurrencyClaimedAmount	, @CurrencyID					)

			UPDATE GymSubscriptionJournals
				SET StartDate	= @StartDate_Sub	,
					EndDate		= @EndDate
			WHERE ID = @ID

			SET @ReturnAmount = 0

		END

		ELSE IF @JournalTypeID = 'Cancel' 
		BEGIN

			INSERT INTO GymSubscriptionJournalPaymentSchedule
					(	CompanyID							, Seq						, 
						FromDate							, ToDate					, SubscriptionJournalID	,
						Amount								, Settled					, Remaining				,
						CurrencyID							, MainCurrencyID			,
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID	)

			SELECT		CompanyID							, Seq					,
						FromDate							, ToDate				, @ID					,
						Amount								, Settled				, Remaining				,
						CurrencyID							, MainCurrencyID		, 
						MainCurrencyAmount					, MainCurrencySettled	, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay		, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID	, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID						=	@GymSubscriptionID
			  AND SubscriptionPaymentScheduleStatusID	=	'Active'
			  AND PaymentSchedualeStatusID				<>	'Created'

			UPDATE GymSubscriptionJournals
				SET EndDate					= @EndDate_Sub			,
					StartDate				= @StartDate_Sub		,
					NewSubscriptionTypeID	= @SubscriptionTypeID
			WHERE ID = @ID

			SET @NewSubscriptionTypeID	= @SubscriptionTypeID

			IF @JournalDate < @StartDate_Sub
			BEGIN

				SET @SuggestedReturnAmount	= ISNULL(@Settled,0)

			END

			ELSE IF @StartDate_Sub < @JournalDate
			BEGIN

				SET @NumberOfDays = DATEDIFF(DAY, (CONVERT(DATE, @StartDate_Sub)), CONVERT(DATE, @JournalDate)) + 1
				
				SET @RevenueAmountPerDay = @NetTotalAfterTax_Sub / ( DATEDIFF(DAY, (CONVERT(DATE, @StartDate_Sub)), CONVERT(DATE, @EndDate_Sub)) + 1 - ISNULL(@ActualFreezingDays,0) )

				SET @SuggestedReturnAmount = ISNULL(@Settled - @RevenueAmountPerDay * @NumberOfDays , 0 )

			END

			SET @SuggestedReturnAmount	= DBO.Currency_GetRoundedValue(@SuggestedReturnAmount , @CurrencyID, -1)

			IF @ReturnAmount <= 0
			OR @ReturnAmount > @SuggestedReturnAmount
				SET @ReturnAmount = @SuggestedReturnAmount

			SET @ClaimedAmount = 0

		END

		ELSE IF @JournalTypeID = 'FDSales' 
		BEGIN

			IF @FreezingPackageID IS NULL
			BEGIN

				SET @ErrorMessage = 'Freezing package is empty please fill it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حزمة التجميد فارغة يرجى تحديد حزمة التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			INSERT INTO GymSubscriptionJournalPaymentSchedule
					(	CompanyID							, Seq						, 
						FromDate							, ToDate					, SubscriptionJournalID	, 
						Amount								, Settled					, Remaining				,
						CurrencyID							, MainCurrencyID			,
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID	)

			SELECT		CompanyID							, Seq						,
						FromDate							, ToDate					, @ID					,
						Amount								, Settled					, Remaining				,
						CurrencyID							, MainCurrencyID			, 
						MainCurrencyAmount					, MainCurrencySettled		, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay			, 
						SubscriptionPaymentScheduleStatusID	, SubscriptionTypeID		, NumberOfDays			,
						ReferenceTableName					, ReferenceTableRecordID
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID						= @GymSubscriptionID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			SELECT @ClaimedAmount = TotalPrice
				FROM GymFreezingPackages
			WHERE ID = @FreezingPackageID
			
			SET @ClaimedAmount				= DBO.Currency_GetRoundedValue(@ClaimedAmount				, @CurrencyID, -1)

			SET @MainCurrencyClaimedAmount	= 0

			SET @MainCurrencyClaimedAmount	= @ClaimedAmount * @ExchangeRate

			SET @MainCurrencyClaimedAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyClaimedAmount	, @MainCurrencyID, -1)

			SET @ReturnAmount = 0

		END

		SET @Amount = 0

		IF @ReturnAmount > 0 
		BEGIN
			
			SET @ReturnAmount	= DBO.Currency_GetRoundedValue(@ReturnAmount , @CurrencyID, -1)
			SET @Amount			= @ReturnAmount

		END

		ELSE IF @ClaimedAmount > 0 
		BEGIN
			
			SET @ClaimedAmount	= DBO.Currency_GetRoundedValue(@ClaimedAmount , @CurrencyID, -1)
			SET @Amount			= @ClaimedAmount

		END

		SET @NetTotalBeforeDiscount	= @Amount
		SET @TotalDiscount			= 0

		IF ISNULL (@DiscountPercentage , 0 ) >= 0 
		BEGIN

			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
			BEGIN

				SET @DiscountPercentage = 0
				SET @TotalDiscount		= 0

			END

			SET @TotalDiscount			 = @NetTotalBeforeDiscount	* ISNULL (@DiscountPercentage , 0 ) / 100
			SET @NetTotalAfterDiscount	 = @NetTotalBeforeDiscount	- @TotalDiscount
			
		END

		IF @TotalDiscount > 0
		BEGIN

			IF @TotalDiscount > @NetTotalBeforeDiscount OR @TotalDiscount < 0
				SET @TotalDiscount = 0

			SET @DiscountPercentage = @TotalDiscount * 100	/ @NetTotalBeforeDiscount
			
		END

		SET @NetTotalAfterDiscount					= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount				, @CurrencyID, -1)
		
		SET @SuggestedReturnAmount					= ISNULL(@SuggestedReturnAmount, 0)

		SET @MainCurrencySuggestedReturnAmount		= @SuggestedReturnAmount	* @ExchangeRate
		SET	@MainCurrencyReturnAmount				= @ReturnAmount				* @ExchangeRate
		SET @MainCurrencyClaimedAmount				= @ClaimedAmount			* @ExchangeRate
		SET	@MainCurrencyNetTotalAfterDiscount		= @NetTotalAfterDiscount	* @ExchangeRate

		SET @MainCurrencyReturnAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyReturnAmount			, @MainCurrencyID, -1)
		SET @MainCurrencySuggestedReturnAmount		= DBO.Currency_GetRoundedValue(@MainCurrencySuggestedReturnAmount	, @MainCurrencyID, -1)
		SET @MainCurrencyClaimedAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyClaimedAmount			, @MainCurrencyID, -1)
		SET @MainCurrencyNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID, -1)

		UPDATE GymSubscriptionJournals
			SET	JournalsStatusID					= 'Fetched'										,
				NewSubscriptionTypeID				= @NewSubscriptionTypeID						,
				ClaimedAmount						= ISNULL(@ClaimedAmount						,0)	,
				NetTotalBeforeDiscount				= ISNULL(@NetTotalBeforeDiscount			,0)	,
				DiscountPercentage					= ISNULL(@DiscountPercentage				,0)	,
				TotalDiscount						= ISNULL(@TotalDiscount						,0)	,
				NetTotalAfterDiscount				= ISNULL(@NetTotalAfterDiscount				,0)	,
				NetTotalBeforeTax					= ISNULL(@NetTotalAfterDiscount				,0)	,
				NetTotalAfterTax					= ISNULL(@NetTotalAfterDiscount				,0)	,
				TaxAmount							= 0												,
				SuggestedReturnAmount				= ISNULL(@SuggestedReturnAmount				,0)	,
				ReturnAmount						= ISNULL(@ReturnAmount						,0)	,
				MainCurrencyClaimedAmount			= ISNULL(@MainCurrencyClaimedAmount			,0)	,
				MainCurrencyNetTotalAfterDiscount	= ISNULL(@MainCurrencyNetTotalAfterDiscount	,0)	,
				MainCurrencyNetTotalBeforeTax		= ISNULL(@MainCurrencyNetTotalAfterDiscount	,0)	,
				MainCurrencyNetTotalAfterTax		= ISNULL(@MainCurrencyNetTotalAfterDiscount	,0)	,
				MainCurrencyTaxAmount				= 0												,
				MainCurrencySuggestedReturnAmount	= ISNULL(@MainCurrencySuggestedReturnAmount	,0)	,
				MainCurrencyReturnAmount			= ISNULL(@MainCurrencyReturnAmount			,0)	,
				TaxGroupID							= @TaxGroupID
		WHERE ID = @ID

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymSubscriptionJournals'			, @ID			, NULL			,
														NULL								, NULL			, NULL			,
														NULL								, NULL			, NULL			,
														@CompanyID							, @UserID		, @LanguageID
		
		EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymSubscriptionJournals_FDSales'	, @ID			, NULL			,
														NULL								, NULL			, NULL			,
														NULL								, NULL			, NULL			,
														@CompanyID							, @UserID		, @LanguageID

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymSubscriptionJournals_Returnd'	, @ID			, NULL			,
														NULL								, NULL			, NULL			,
														NULL								, NULL			, NULL			,
														@CompanyID							, @UserID		, @LanguageID

		IF ISNULL(@InclusiveTax,0) = 0
		BEGIN

			SELECT	@NetTotalAfterTax				= ISNULL(NetTotalAfterTax				, 0)	,
					@MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax	, 0)	,
					@TaxAmount						= ISNULL(TaxAmount						, 0)	,
					@MainCurrencyTaxAmount			= ISNULL(MainCurrencyTaxAmount			, 0)
				FROM GymSubscriptionJournals
			WHERE ID = @ID

			SET @TransCount = 0

			SELECT @TransCount = COUNT ( ID )
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID					= @ID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			IF @JournalTypeID = 'Renew'
			BEGIN

				SELECT @Seq = MIN(Seq)
					FROM GymSubscriptionJournalPaymentSchedule
				WHERE SubscriptionJournalID					= @ID
				  AND SubscriptionPaymentScheduleStatusID	= 'Active'

				IF ISNULL ( @TransCount , 0 ) = 1
				BEGIN

					UPDATE GymSubscriptionJournalPaymentSchedule
						SET Amount					= @NetTotalAfterTax				,
							Settled					= 0								,
							Remaining				= @NetTotalAfterTax				,
							MainCurrencyAmount		= @MainCurrencyNetTotalAfterTax	,
							MainCurrencySettled		= 0								,
							MainCurrencyRemaining	= @MainCurrencyNetTotalAfterTax	
					WHERE SubscriptionJournalID = @ID
					  AND SEQ = @Seq

				END

				ELSE IF ISNULL ( @TransCount , 0 ) > 1
				BEGIN

					SELECT	@Price				= SUM ( ISNULL ( Amount , 0 ) )				,
							@MainCurrencyPrice	= SUM ( ISNULL ( MainCurrencyAmount , 0 ) )
						FROM GymSubscriptionJournalPaymentSchedule
					WHERE SubscriptionJournalID = @ID

					IF	@Price				<> @NetTotalAfterTax
					AND @MainCurrencyPrice	<> @MainCurrencyNetTotalAfterTax
					BEGIN

						UPDATE GymSubscriptionJournalPaymentSchedule
							SET Amount					= Amount				+ @TaxAmount				,
								Remaining				= Remaining				+ @TaxAmount				,
								MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyTaxAmount	,
								MainCurrencyRemaining	= MainCurrencyRemaining + @MainCurrencyTaxAmount
						WHERE SubscriptionJournalID = @ID
						  AND SEQ					= @Seq

					END

				END

			END

			ELSE IF @JournalTypeID = 'Upgrade'
			BEGIN

				SELECT @Seq = MAX(Seq)
					FROM GymSubscriptionJournalPaymentSchedule
				WHERE SubscriptionJournalID = @ID
				  AND ReferenceTableName	= 'GymSubscriptionJournals'

				SELECT	@Price				= SUM ( ISNULL ( Amount , 0 ) )				,
						@MainCurrencyPrice	= SUM ( ISNULL ( MainCurrencyAmount , 0 ) )
					FROM GymSubscriptionJournalPaymentSchedule
				WHERE SubscriptionJournalID		= @ID
				  AND ReferenceTableName		= 'GymSubscriptionJournals'
				  AND ReferenceTableRecordID	= @ID

				IF	@Price				<> @NetTotalAfterTax
				AND @MainCurrencyPrice	<> @MainCurrencyNetTotalAfterTax
				BEGIN

					UPDATE GymSubscriptionJournalPaymentSchedule
						SET Amount					= Amount				+ @TaxAmount				,
							Remaining				= Remaining				+ @TaxAmount				,
							MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyTaxAmount	,
							MainCurrencyRemaining	= MainCurrencyRemaining + @MainCurrencyTaxAmount
					WHERE SubscriptionJournalID = @ID
					  AND ReferenceTableName		= 'GymSubscriptionJournals'
					  AND Seq						= @Seq
					  AND ReferenceTableRecordID	= @ID

				END

			END

		END

	END

END



-- SQL_STORED_PROCEDURE GymSubscriptionJournal_CreateInvoice

CREATE PROCEDURE [dbo].[GymSubscriptionJournal_CreateInvoice]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @InvoiceID					INT
	DECLARE @GymSubscriptionID			INT
	DECLARE @JournalsStatusID			VARCHAR(50)
	DECLARE @JournalCode				VARCHAR(50)
	DECLARE @JournalDate				DATE
	DECLARE @JournalTypeID				VARCHAR(50)
	DECLARE @Remaining					DECIMAL(18,6)
	DECLARE @CustID						INT
	DECLARE @CustPostingProfileID		INT
	DECLARE @CurrencyID					VARCHAR(4)
	DECLARE @Remaining_C				DECIMAL(18,6)
	DECLARE @Remaining_Cust				DECIMAL(18,6)

	DECLARE @TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@JournalsStatusID		= JournalsStatusID		,
			@JournalTypeID			= JournalTypeID			,
			@CustID					= CustID				,
			@CurrencyID				= CurrencyID			,
			@GymSubscriptionID		= GymSubscriptionID
		FROM GymSubscriptionJournals
	WHERE ID = @ID

	SELECT @CustPostingProfileID = CustPostingProfileID 
		FROM CustTable 
	WHERE ID = @CustID

	IF @JournalsStatusID = 'Approved'
	BEGIN

		IF @JournalTypeID = 'FDSales'
		BEGIN

			SELECT @Remaining = Remaining
				FROM GymSubscriptionFreezingPackages
			WHERE GymSubscriptionID			= @GymSubscriptionID
			  AND CustID					= @CustID
			  AND TransStatusID				= 'Created'
			  AND Remaining					> 0
			  AND ReferenceTableName		= 'GymSubscriptionJournals'
			  AND ReferenceTableRecordID	= @ID

			IF ISNULL(@Remaining, 0) > 0
			BEGIN

				SET @TransCount = 0

				SELECT @TransCount = COUNT(IT.ID)
					FROM GymInvoiceTrans IT
						INNER JOIN	GymInvoices I ON I.ID = IT.InvoiceID
				WHERE IT.ReferenceRecordTableRecordID	= @ID
					AND I.TransStatusID					NOT IN ('Posted' , 'Rejected')
					AND IT.ReferenceRecordTableName		= 'GymSubscriptionJournals'
					AND I.CustID						= @CustID

				IF	ISNULL(@TransCount, 0) = 0
				BEGIN

					SET @InvoiceID = NULL

					INSERT INTO GymInvoices
						(	CompanyID					, TransDate						, CustID				, DescriptionEn					, DescriptionAr			,
							GymTransactionsTypeID		, CustPostingProfileID			, InvoiceNo				, TransCode						, CurrencyID			,
							TransStatusID				, PaymentTermID					, ReceiptCurrencyID		,
							CustTaxGroupID				, ReceiptExchangeRate			, ReceiptAmount			, ReceiptMethodID				, ReceiptMethodTypeID	, 
							ReceiptAccountTypeID		, ReceiptAccountCode			, ReceiptAccountID		, NetTotalBeforeTax				, 
							TotalTax					, NetTotalAfterTax				, MainCurrencyID		, ExchangeRate					,
							MainCurrencyReceiptAmount	, MainCurrencyNetTotalBeforeTax	, MainCurrencyTotalTax	, MainCurrencyNetTotalAfterTax	, LedgerVoucherID		,
							PostedUser					, PostedDate					, CreatedUser			, CreatedDate					, Note					)

					SELECT	@CompanyID					, CONVERT(DATE,GETDATE())		, @CustID				, GTR.DescriptionEn				, GTR.DescriptionAr		, 
							'Subscription Journals'		, CT.CustPostingProfileID		, NULL					, '****'						, GTR.CurrencyID		, 
							'Created'					, CT.PaymentTermID				, GTR.CurrencyID		,
							GTR.TaxGroupID				, 0								, 0						, NULL							, NULL					,
							NULL						, NULL							, NULL					, 0								,
							0							, 0								, MainCurrencyID		, 0								,
							0							, 0								, 0						, 0								, NULL					,
							NULL						, NULL							, @UserID				, GETDATE()						, CT.Note
						FROM GymSubscriptionJournals GTR
						INNER JOIN CustTable CT ON CT.ID = @CustID
					WHERE GTR.ID		= @ID
					  AND GTR.CustID	= @CustID

					SET @InvoiceID = SCOPE_IDENTITY()

					EXECUTE GymInvoices_Create	NULL , @InvoiceID , @CompanyID  , @UserID  , @LanguageID

					DELETE FROM GymInvoiceTrans
						WHERE InvoiceID						= @InvoiceID
						  AND ReferenceRecordTableName		= 'GymSubscriptionJournals'
						  AND ReferenceRecordTableRecordID	<> @ID

					UPDATE GymInvoiceTrans
						SET Checked			= 1							,
							ReceiptAmount	= ISNULL(TotalRemaining, 0)
					WHERE InvoiceID						=  @InvoiceID
					  AND ReferenceRecordTableRecordID	= @ID

					UPDATE GymInvoices
						SET ReceiptAmount = @Remaining
					WHERE ID = @InvoiceID

				END

			END

		END

		ELSE
		IF @JournalTypeID = 'Upgrade'
		BEGIN

			SELECT @Remaining = Remaining
				FROM GymSubscriptionPaymentSchedule
			WHERE ReferenceTableName		= 'GymSubscriptionJournals'
			  AND ReferenceTableRecordID	= @ID

			IF ISNULL(@Remaining, 0) > 0
			BEGIN

				SET @TransCount = 0

				SELECT @TransCount = COUNT(IT.ID)
					FROM GymInvoiceTrans IT
						INNER JOIN	GymInvoices I ON I.ID = IT.InvoiceID
				WHERE IT.ReferenceRecordTableRecordID	= @ID
					AND I.TransStatusID					NOT IN ('Posted' , 'Rejected')
					AND IT.ReferenceRecordTableName		= 'GymSubscriptionJournals'
					AND I.CustID						= @CustID

				IF	ISNULL(@TransCount, 0) = 0
				BEGIN

					SET @InvoiceID = NULL

					INSERT INTO GymInvoices
						(	CompanyID					, TransDate						, CustID				, DescriptionEn					, DescriptionAr			,
							GymTransactionsTypeID		, CustPostingProfileID			, InvoiceNo				, TransCode						, CurrencyID			,
							TransStatusID				, PaymentTermID					, ReceiptCurrencyID		,
							CustTaxGroupID				, ReceiptExchangeRate			, ReceiptAmount			, ReceiptMethodID				, ReceiptMethodTypeID	, 
							ReceiptAccountTypeID		, ReceiptAccountCode			, ReceiptAccountID		, NetTotalBeforeTax				, 
							TotalTax					, NetTotalAfterTax				, MainCurrencyID		, ExchangeRate					,
							MainCurrencyReceiptAmount	, MainCurrencyNetTotalBeforeTax	, MainCurrencyTotalTax	, MainCurrencyNetTotalAfterTax	, LedgerVoucherID		,
							PostedUser					, PostedDate					, CreatedUser			, CreatedDate					, Note					)

					SELECT	@CompanyID					, CONVERT(DATE,GETDATE())		, @CustID				, GTR.DescriptionEn				, GTR.DescriptionAr		, 
							'Subscription Journals'		, CT.CustPostingProfileID		, NULL					, '****'						, GTR.CurrencyID		, 
							'Created'					, CT.PaymentTermID				, GTR.CurrencyID		,
							GTR.TaxGroupID				, 0								, 0						, NULL							, NULL					,
							NULL						, NULL							, NULL					, 0								,
							0							, 0								, MainCurrencyID		, 0								,
							0							, 0								, 0						, 0								, NULL					,
							NULL						, NULL							, @UserID				, GETDATE()						, CT.Note
						FROM GymSubscriptionJournals GTR
						INNER JOIN CustTable CT ON CT.ID = @CustID
					WHERE GTR.ID		= @ID
					  AND GTR.CustID	= @CustID

					SET @InvoiceID = SCOPE_IDENTITY()

					EXECUTE GymInvoices_Create	NULL , @InvoiceID , @CompanyID  , @UserID  , @LanguageID

					DELETE FROM GymInvoiceTrans
						WHERE InvoiceID						= @InvoiceID
						  AND ReferenceRecordTableName		= 'GymSubscriptionJournals'
						  AND ReferenceRecordTableRecordID	<> @ID

					UPDATE GymInvoiceTrans
						SET Checked			= 1							,
							ReceiptAmount	= ISNULL(TotalRemaining, 0)
					WHERE InvoiceID						=  @InvoiceID
					  AND ReferenceRecordTableRecordID	= @ID

					UPDATE GymInvoices
						SET ReceiptAmount = @Remaining
					WHERE ID = @InvoiceID

				END

			END

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Subscription journal status is not approved'
					
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة حركة الاشتراك ليست موافقة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymSubscriptionJournal_FinalApprove
CREATE PROCEDURE [dbo].[GymSubscriptionJournal_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @JournalCode								VARCHAR(50)				DECLARE	@JournalsStatusID						VARCHAR(50)
	DECLARE @JournalTypeID								VARCHAR(50)
	DECLARE @CustID										INT						DECLARE @GymSubscriptionID						INT
	DECLARE @DescriptionEn								VARCHAR(250)			DECLARE @DescriptionAr							NVARCHAR(250)
	DECLARE @CustCode									VARCHAR(50)				DECLARE @NumberOfDays							INT

	DECLARE	@JournalDate								DATETIME
	DECLARE	@SubscriptionTypeID							INT						
	DECLARE	@NewSubscriptionTypeID						INT						DECLARE	@NetTotalAfterTax						DECIMAL(18,6)
	DECLARE	@StartDate									DATETIME				DECLARE	@EndDate								DATETIME
	DECLARE @FreezeFromDate								DATETIME				DECLARE @FreezeToDate							DATETIME
	DECLARE @FreezingPackageID							INT						DECLARE @FreezingPackageID_Trans				INT
	DECLARE @DiscountPercentage							DECIMAL(18,6)			DECLARE @TaxGroupID								INT
	DECLARE @TotalDiscount								DECIMAL(18,6)			DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @ToCustID									INT						DECLARE @NetTotalBeforeDiscount					DECIMAL(18,6)
	DECLARE	@ReturnAmount								DECIMAL(18,6)			DECLARE	@SuggestedReturnAmount					DECIMAL(18,6)
	DECLARE @ClaimedAmount								DECIMAL(18,6)			DECLARE	@CurrencyID								VARCHAR(4)
	DECLARE @NetTotalAfterDiscount						DECIMAL(18,6)			DECLARE @MainCurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyClaimedAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterDiscount			DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount					DECIMAL(18,6)
	DECLARE @ExchangeRate_Sub							DECIMAL(18,6)			DECLARE @MainCurrencyReturnAmount				DECIMAL(18,6)

	DECLARE @StartDate_FD								DATE					DECLARE @EndDate_FD								DATE
	DECLARE @ExpiryPeriodValue							INT						DECLARE @LedgerAccountID						INT

	DECLARE @SubscriptionActionID						VARCHAR(50)
	DECLARE @FreezeToDate_Log							DATE

	DECLARE	@GracePeriodToFreeze						INT						DECLARE	@MaxCountOfFreezing						INT
	DECLARE @MaxFreezingPeriod							INT						DECLARE @MinFreezingPeriod						INT
	DECLARE @NumberOfFreezingDays						INT						DECLARE @GracePeriodToCancel					INT							
	DECLARE @TotalFreezingDays							INT						DECLARE @RemainingFreezeDays					INT
	DECLARE @GymSubscriptionFreezingPackageID			INT						DECLARE @GymSubscriptionFreezingPackageTransID	INT
	DECLARE @GracePeriodToCancel_Type					INT						DECLARE @GracePeriodToUpgrade					INT						
	DECLARE @PeriodTypeID								VARCHAR(50)				DECLARE @PeriodValue							INT
	DECLARE @LogTypeID									VARCHAR(50)				DECLARE @LogDate								DATETIME

	DECLARE @PeriodTypeID_New							VARCHAR(50)				DECLARE	@PeriodValue_New						INT
	DECLARE @TotalPrice_New								DECIMAL(18,6)			DECLARE @Active_New								BIT
	DECLARE @EndDate_T									DATE					DECLARE @StartDate_T							DATE
	DECLARE @RenewAddDays								INT

	DECLARE @LastRevenueRecognition						DATE					DECLARE @RevenueAmountPerDay					DECIMAL(18,6)

	DECLARE @SubscriptionStatusID						VARCHAR(50)
	DECLARE @StartDate_Sub								DATETIME				DECLARE @EndDate_Sub							DATETIME
	DECLARE	@DiscountPercentage_Sub						DECIMAL(18,6)			DECLARE @SubscriptionSeqID						INT
	DECLARE	@CurrencyID_Sub								VARCHAR(4)				DECLARE	@SubscriptionTypeID_Sub					INT
	DECLARE	@SubscriptionCount							INT						DECLARE @SubscriptionCode						VARCHAR(50)
	DECLARE	@NetTotalBeforeDiscount_Sub					DECIMAL(18,6)			DECLARE @SubscriptionCancelledCount				INT
	DECLARE @NetTotalAfterTax_Sub						DECIMAL(18,6)			DECLARE @DescriptionEn_Sub						VARCHAR(250)
	DECLARE @DescriptionAr_Sub							NVARCHAR(250)			DECLARE @ExtendedEndDate						DATE
	DECLARE @Settled									DECIMAL(18,6)			DECLARE @Remaining								DECIMAL(18,6)
	DECLARE @TotalDiscount_Sub							DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount_Sub				DECIMAL(18,6)
	DECLARE	@TaxAmount_Sub								DECIMAL(18,6)			DECLARE @MainCurrencyRemaining					DECIMAL(18,6)
	DECLARE @Settled_S									DECIMAL(18,6)			DECLARE @MainCurrencySettled_S					DECIMAL(18,6)
	DECLARE @TotalPrice									DECIMAL(18,6)			DECLARE @ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyAmount_Sub						DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount_Sub	DECIMAL(18,6)
	DECLARE	@MainCurrencyNetTotalAfterTax_Sub			DECIMAL(18,6)			DECLARE	@MainCurrencyTaxAmount_Sub				DECIMAL(18,6)
	DECLARE @MainCurrencyID_Sub							VARCHAR(4)				DECLARE @MainCurrencyRevenueAmountPerDay		DECIMAL(18,6)
	DECLARE @NumberOfDays_InActive						INT

	DECLARE @Price										DECIMAL(18,6)			DECLARE @TotalRevenueAmount						DECIMAL(18,6)
	DECLARE @Price_JPS									DECIMAL(18,6)

	DECLARE	@FromDate									DATETIME				DECLARE @ToDate									DATETIME
	DECLARE @PaymentSchedualeStatusID					VARCHAR(50)				DECLARE @SubscriptionJournalID					INT
	DECLARE @Seq										INT

	DECLARE @GymSubscriptionLogID						INT
	DECLARE @ReferenceTableName							VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @ID_Sub										INT						DECLARE @CountSubsPaymentID						INT
	DECLARE @ActualFreezingDays							INT						DECLARE @SubscriptionLogsID						INT
	DECLARE @NewSubscriptionID							INT						DECLARE @ExtendedEndDate_New					DATE
	DECLARE @SubscriptionTypeID_New						INT						DECLARE @StartDate_New							DATE
	DECLARE @EndDate_New								DATE

	DECLARE @PaymentOrderID								INT						DECLARE @BeneficiaryName						VARCHAR(250)

	DECLARE @VoucherID									VARCHAR(50)				DECLARE @ID_Journal								INT
	DECLARE @JournalNameID								INT						DECLARE @ID_Journal_Trans						INT
	DECLARE @LedgerAccountID_OUT						INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @PrepaidRevenueSubscriptionLedgerAccountID	INT

	DECLARE @Note										VARCHAR(MAX)
	DECLARE @CreatedUser								INT						DECLARE @CreatedDate							DATETIME

	DECLARE @TransCount									INT						DECLARE @ErrorMessage							VARCHAR(50)				

	SELECT	@JournalsStatusID					= JournalsStatusID								, @JournalCode							= JournalCode								,
			@JournalTypeID						= JournalTypeID									,
			@CustID								= CustID										, @GymSubscriptionID					= GymSubscriptionID							, 
			@DescriptionEn						= DescriptionEn									, @DescriptionAr						= DescriptionAr								, 
			@JournalDate						= JournalDate									, @NumberOfDays							= ISNULL(NumberOfDays,0)					,
			@SubscriptionTypeID					= SubscriptionTypeID							, @NewSubscriptionTypeID				= NewSubscriptionTypeID						,
			@StartDate							= StartDate										, @EndDate								= EndDate									, 
			@FreezeFromDate						= FreezeFromDate								, @FreezeToDate							= FreezeToDate								, 
			@FreezingPackageID					= FreezingPackageID								,
			@DiscountPercentage					= DiscountPercentage							, @TaxGroupID							= TaxGroupID								, 
			@TotalDiscount						= TotalDiscount									, @TaxAmount							= TaxAmount									, 
			@ToCustID							= ToCustID										,
			@ReturnAmount						= ReturnAmount									, @SuggestedReturnAmount				= SuggestedReturnAmount						, 
			@ClaimedAmount						= ClaimedAmount									, @NetTotalBeforeDiscount				= NetTotalBeforeDiscount					, 
			@NetTotalAfterDiscount				= NetTotalAfterDiscount							, @NetTotalAfterTax						= NetTotalAfterTax							, 
			@CurrencyID							= CurrencyID									, @MainCurrencyClaimedAmount			= ISNULL(MainCurrencyClaimedAmount,0)		,
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(MainCurrencyNetTotalAfterDiscount,0)	, @MainCurrencyNetTotalAfterTax			= ISNULL(MainCurrencyNetTotalAfterTax,0)	, 
			@MainCurrencyTaxAmount				= ISNULL(MainCurrencyTaxAmount,0)				, @MainCurrencyID						= MainCurrencyID							,
			@ExchangeRate						= ExchangeRate									, @MainCurrencyReturnAmount				= MainCurrencyReturnAmount					,
			@VoucherID							= LedgerVoucherID
		FROM GymSubscriptionJournals
	WHERE ID = @ID

	SELECT	@SubscriptionStatusID				= SubscriptionStatusID			,
			@StartDate_Sub						= StartDate						, @EndDate_Sub								= ISNULL(ExtendedEndDate,EndDate)	,	
            @DiscountPercentage_Sub				= DiscountPercentage			,
			@CurrencyID_Sub						= CurrencyID					, @SubscriptionTypeID_Sub					= SubscriptionTypeID				,
			@SubscriptionCount					= SubscriptionCount				, @ExtendedEndDate							= ExtendedEndDate					,
			@NetTotalBeforeDiscount_Sub			= NetTotalBeforeDiscount		, 
			@NetTotalAfterTax_Sub				= NetTotalAfterTax				, @DescriptionEn_Sub						= DescriptionEn						, 
			@DescriptionAr_Sub					= DescriptionAr					,
			@Settled							= Settled						, @Remaining								= Remaining							,
			@TotalDiscount_Sub					= TotalDiscount					, @NetTotalAfterDiscount_Sub				= NetTotalAfterDiscount				, 
			@TaxAmount_Sub						= TaxAmount						, 
			@TotalPrice							= Amount						, 
			@MainCurrencyAmount_Sub				= MainCurrencyAmount			, @MainCurrencyID_Sub						= MainCurrencyID					,		
			@MainCurrencyNetTotalAfterTax_Sub	= MainCurrencyNetTotalAfterTax	, @MainCurrencyNetTotalAfterDiscount_Sub	= MainCurrencyNetTotalAfterDiscount ,
			@MainCurrencyTaxAmount_Sub			= MainCurrencyTaxAmount			, @ExchangeRate_Sub							= ExchangeRate						,
			@ActualFreezingDays					= ISNULL(ActualFreezingDays,0)	, @TotalRevenueAmount						= ISNULL(TotalRevenueAmount,0)
		FROM GymSubscription
	WHERE ID = @GymSubscriptionID

	SELECT @GracePeriodToFreeze		= GracePeriodToFreeze	, @MaxCountOfFreezing		= MaxCountOfFreezing	,
		   @MaxFreezingPeriod		= MaxFreezingPeriod		, @MinFreezingPeriod		= MinFreezingPeriod		,
		   @GracePeriodToUpgrade	= GracePeriodToUpgrade	, @GracePeriodToCancel		= GracePeriodToCancel	,
		   @PeriodTypeID			= PeriodTypeID			, @PeriodValue				= PeriodValue
		FROM GymSubscriptionTypes
	WHERE ID = @SubscriptionTypeID

	SELECT @PeriodTypeID_New	= PeriodTypeID				,
		   @PeriodValue_New		= PeriodValue				,
		   @TotalPrice_New		= TotalPrice				,
		   @Active_New			= Active					,
		   @RenewAddDays		= ISNULL(RenewAddDays,0)
		FROM GymSubscriptionTypes
	WHERE ID = @NewSubscriptionTypeID

	SELECT	@PrepaidRevenueSubscriptionLedgerAccountID	= PrepaidRevenueSubscriptionLedgerAccountID
		FROM GymParameter
	WHERE ID = 1

	IF @JournalsStatusID = 'Requested'
	BEGIN

		IF @JournalTypeID = 'Freeze'
		BEGIN
		
			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF CONVERT ( DATE , @FreezeFromDate ) < CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Start freeze date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء التجميد قبل تاريخ اليوم، يرجى التأكد من تاريخ بدأ التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT	@SubscriptionActionID	= SubscriptionActionID	,
					@FreezeToDate_Log		= FreezeToDate
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID = @GymSubscriptionID
			  AND ID				= ( SELECT MAX ( ID )
											FROM GymSubscriptionLogs
										WHERE GymSubscriptionID = @GymSubscriptionID )

			IF	@SubscriptionActionID			= 'Freezed'
			AND CONVERT(DATE,@FreezeToDate_Log)	> CONVERT(DATE,@FreezeFromDate)
			BEGIN

				SET @ErrorMessage = 'Last transaction for this subscription was freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'الحركة الأخيرة لهذا الاشتراك هي التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @FreezeFromDate IS NULL OR @FreezeToDate IS NULL
			BEGIN

				SET @ErrorMessage = 'Freeze period start or end date is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'فترة التجميد تاريخ البداية او النهاية غير محدد ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @FreezingPackageID IS NULL
			BEGIN

				SET @ErrorMessage = 'Freezing package is empty please fill it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حزمة التجميد فارغة يرجى تحديد حزمة التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF CONVERT ( DATE , @FreezeFromDate ) < CONVERT ( DATE , @StartDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Start freeze date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء التجميد قبل تاريخ بدء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) < CONVERT ( DATE , @StartDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Journal date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة قبل تاريخ بدء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , @EndDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Journal date is after end subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة بعد تاريخ انتهاء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , @FreezeFromDate )
			BEGIN

				SET @ErrorMessage = 'Journal date after the date of the start of freezing the subscription'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة بعد تاريخ بدأ تجميد الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @LastRevenueRecognition IS NOT NULL
			BEGIN

				IF @LastRevenueRecognition BETWEEN @FreezeFromDate AND @FreezeToDate
				BEGIN

					SET @ErrorMessage = 'There are revenue transactions during the required freezing period, please check freeze from date and freeze to date'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هناك حركات تحقيق ارباح خلال فترة التجميد المطلوبة، يرجى التأكد من تاريخ بداية وانتهاء التجميد' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			
			IF @FreezingPackageID NOT IN (	SELECT FreezingPackageID 
												FROM GymSubscriptionFreezingPackages 
											WHERE CustID			= @CustID 
											  AND GymSubscriptionID = @GymSubscriptionID 
											  AND TransStatusID		= 'Active'	)
			BEGIN

				SET @ErrorMessage = 'Please choose the correct type of freezing for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يرجى اختيار نوع التجميد الصحيح التابع لهذا العميل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID
			SET @NumberOfFreezingDays	= DATEDIFF(DAY,@FreezeFromDate,@FreezeToDate)

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,	
													@JournalDate						, 'Active'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, NULL										,
													@SubscriptionTypeID_Sub				, NULL										,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,	
													@EndDate_Sub						, NULL										,	
													@FreezeFromDate						, @FreezeToDate								,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													@NumberOfFreezingDays				, NULL										,
													'Freezed'							, NULL										,
													NULL								, @MenuID									,
													NULL								, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													NULL								, NULL

			UPDATE GymSubscription
				SET EndDate					= DATEADD ( DAY , @NumberOfFreezingDays , @EndDate_Sub )	,
					TotalFreezeDays			= TotalFreezeDays + @NumberOfFreezingDays					,
					CountOfFreeze			= ISNULL(CountOfFreeze,0) + 1								,
					ActualFreezingDays		= ISNULL(ActualFreezingDays,0) + @NumberOfFreezingDays		,
					SubscriptionStatusID	= 'Freezed'													,
					LastUpdatedDate			= GETDATE()													,
					LastFreezeFromDate		= CONVERT(DATE,@FreezeFromDate)								,
					LastFreezeToDate		= CONVERT(DATE,@FreezeToDate)
			WHERE ID = @GymSubscriptionID

			IF @ExtendedEndDate IS NOT NULL
			BEGIN

				UPDATE GymSubscription
					SET ExtendedEndDate = DATEADD ( DAY , @NumberOfFreezingDays , @ExtendedEndDate )
				WHERE ID = @GymSubscriptionID

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID		= @GymSubscriptionID
			  AND SubscriptionActionID	= 'Renewed'

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SELECT @SubscriptionLogsID = MAX(ID)
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'

				SELECT @NewSubscriptionID = NewSubscriptionID
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'
				  AND ID					= @SubscriptionLogsID

				UPDATE GymSubscription
					SET EndDate					= DATEADD ( DAY , @NumberOfFreezingDays , EndDate )						,
						StartDate				= DATEADD ( DAY , @NumberOfFreezingDays , StartDate )					,
						LastRevenueRecognition	= DATEADD ( DAY , @NumberOfFreezingDays , LastRevenueRecognition	)
				WHERE ID = @NewSubscriptionID

				SELECT @ExtendedEndDate_New = ExtendedEndDate
					FROM GymSubscription
				WHERE ID = @NewSubscriptionID

				IF @ExtendedEndDate_New IS NOT NULL
				BEGIN

					UPDATE GymSubscription
						SET ExtendedEndDate = DATEADD ( DAY , @NumberOfFreezingDays , ExtendedEndDate )
					WHERE ID = @GymSubscriptionID

				END

			END

			SET @LogDate = GETDATE()
			
			SELECT @FreezingPackageID_Trans = ID
				FROM GymSubscriptionFreezingPackages
			WHERE CustID			= @CustID 
			  AND GymSubscriptionID = @GymSubscriptionID
			  AND TransStatusID		= 'Active'
			  AND FreezingPackageID	= @FreezingPackageID

			INSERT INTO GymSubscriptionFreezingPackageTrans
                (	CompanyID					, SubscriptionFreezingPackageID	, GymSubscriptionID		,
					FreezingPackageID			, LogDate						, LogTypeID				,
					DescriptionEn				, DescriptionAr					, FreezeFromDate		, 
					FreezeToDate				, TotalFreezingDays				, ActualFreezingDays	, 
					RemainingFreezeDays			)

			VALUES
				(	@CompanyID					, @FreezingPackageID_Trans		, @GymSubscriptionID	,
					@FreezingPackageID			, @LogDate						, 'Freezed'				,
					@DescriptionEn				, @DescriptionAr				, @FreezeFromDate		, 
					@FreezeToDate				, 0								, @NumberOfFreezingDays	, 
					@NumberOfFreezingDays		)

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE CustID				= @CustID
			  AND GymSubscriptionID		= @GymSubscriptionID
			  AND TransStatusID			= 'Active'
			  AND RemainingFreezeDays	> 0
			  AND FreezingPackageID		= @FreezingPackageID

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SELECT @GymSubscriptionFreezingPackageID = ID
					FROM GymSubscriptionFreezingPackages
				WHERE CustID				= @CustID
				  AND GymSubscriptionID		= @GymSubscriptionID
				  AND TransStatusID			= 'Active'
				  AND RemainingFreezeDays	> 0
				  AND FreezingPackageID		= @FreezingPackageID

				UPDATE GymSubscriptionFreezingPackages
					SET RemainingFreezeDays = ISNULL(RemainingFreezeDays,0) - ISNULL(@NumberOfFreezingDays,0)	,
						LastFreezeFromDate	= @FreezeFromDate													,
						LastFreezeToDate	= @FreezeToDate														,
						CountOfFreeze		= ISNULL(CountOfFreeze,0) + 1										,
						TotalFreezingDays	= ISNULL(TotalFreezingDays,0) + ISNULL(@NumberOfFreezingDays,0)		,
						ActualFreezingDays	= ISNULL(ActualFreezingDays,0) + ISNULL(@NumberOfFreezingDays,0)
				WHERE CustID				= @CustID
				  AND GymSubscriptionID		= @GymSubscriptionID
				  AND TransStatusID			= 'Active'
				  AND RemainingFreezeDays	> 0
				  AND FreezingPackageID		= @FreezingPackageID

			END

			ELSE
			BEGIN

				SET @ErrorMessage = 'There are no freezing packages active for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لا توجد حزم تجميد نشطة لهذا العميل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Unfreeze'
		BEGIN

			IF @SubscriptionStatusID <> 'Freezed'
			BEGIN

				SET @ErrorMessage = 'Subscription status is not freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير مجمدة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			SELECT @SubscriptionActionID = SubscriptionActionID
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID = @GymSubscriptionID
			  AND ID				= ( SELECT MAX ( ID )
											FROM GymSubscriptionLogs
										WHERE GymSubscriptionID = @GymSubscriptionID )

			IF @SubscriptionActionID <> 'Freezed'
			BEGIN

				SET @ErrorMessage = 'Last transaction for this subscription was not freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لم تكن المعاملة الأخيرة لهذا الاشتراك هي التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @SubscriptionLogsID = MAX ( ID )
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID		= @GymSubscriptionID
			  AND SubscriptionActionID	= 'Freezed'

			SELECT @FreezeFromDate	= CONVERT ( DATE , FreezeFromDate )	,
				   @FreezeToDate	= CONVERT ( DATE , FreezeToDate )
				FROM GymSubscriptionLogs
			WHERE SubscriptionActionID	= 'Freezed'
			  AND GymSubscriptionID		= @GymSubscriptionID
			  AND ID					= @SubscriptionLogsID

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID	
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID
			SET @NumberOfFreezingDays	= DATEDIFF ( DAY , @FreezeFromDate , @FreezeToDate )
			SET @ActualFreezingDays		= DATEDIFF ( DAY , @FreezeFromDate , @JournalDate )

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,
													@JournalDate						, 'Active'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, NULL										,
													@SubscriptionTypeID_Sub				, NULL										,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,	
													@EndDate_Sub						, NULL										,
													@FreezeFromDate						, @JournalDate								,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													@NumberOfFreezingDays				, @ActualFreezingDays						,
													'UnFreezed'							, NULL										,
													NULL								, @MenuID									,
													NULL								, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													NULL								, NULL

			UPDATE GymSubscription
				SET EndDate					= DATEADD ( DAY , ( @ActualFreezingDays - @NumberOfFreezingDays ) , EndDate )	,
					ActualFreezingDays		= ActualFreezingDays - ( @NumberOfFreezingDays - @ActualFreezingDays )			,
					TotalFreezeDays			= TotalFreezeDays - ( @NumberOfFreezingDays - @ActualFreezingDays )				,
					SubscriptionStatusID	= 'Active'																		,
					LastUpdatedDate			= GETDATE()																		,
					LastFreezeToDate		= CONVERT(DATE,@JournalDate)
			WHERE ID = @GymSubscriptionID

			IF @ExtendedEndDate IS NOT NULL
			BEGIN

				UPDATE GymSubscription
					SET ExtendedEndDate = DATEADD ( DAY , ( @ActualFreezingDays - @NumberOfFreezingDays ) , @ExtendedEndDate )
				WHERE ID = @GymSubscriptionID

			END

			UPDATE GymSubscriptionLogs
				SET LogStatusID = 'Closed'
			WHERE GymSubscriptionID		= @GymSubscriptionID
			  AND LogStatusID			= 'Active'
			  AND SubscriptionActionID	= 'Freezed'
			  AND ID					= @SubscriptionLogsID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID		= @GymSubscriptionID
			  AND SubscriptionActionID	= 'Renewed'

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SELECT @SubscriptionLogsID = MAX(ID)
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'

				SELECT @NewSubscriptionID = NewSubscriptionID
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'
				  AND ID					= @SubscriptionLogsID

				UPDATE GymSubscription
					SET EndDate					= DATEADD ( DAY , ( @ActualFreezingDays - @NumberOfFreezingDays ) , EndDate )					,
						StartDate				= DATEADD ( DAY , ( @ActualFreezingDays - @NumberOfFreezingDays ) , StartDate )					,
						LastRevenueRecognition	= DATEADD ( DAY , ( @ActualFreezingDays - @NumberOfFreezingDays ) , LastRevenueRecognition	)
				WHERE ID = @NewSubscriptionID
				
				SELECT @ExtendedEndDate_New = ExtendedEndDate
					FROM GymSubscription
				WHERE ID = @NewSubscriptionID

				IF @ExtendedEndDate_New IS NOT NULL
				BEGIN

					UPDATE GymSubscription
						SET ExtendedEndDate = DATEADD ( DAY , ( @ActualFreezingDays - @NumberOfFreezingDays ) , ExtendedEndDate )
					WHERE ID = @GymSubscriptionID

				END

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE CustID				= @CustID
			  AND GymSubscriptionID		= @GymSubscriptionID
			  AND TransStatusID			= 'Active'
			  AND RemainingFreezeDays	> 0

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SELECT @GymSubscriptionFreezingPackageTransID = MAX(ID)
					FROM GymSubscriptionFreezingPackageTrans
				WHERE GymSubscriptionID = @GymSubscriptionID

				SELECT	@GymSubscriptionFreezingPackageID	= SubscriptionFreezingPackageID	,
						@LogTypeID							= LogTypeID
					FROM GymSubscriptionFreezingPackageTrans
				WHERE ID = @GymSubscriptionFreezingPackageTransID

				IF @LogTypeID <> 'Freezed'
				BEGIN

					SET @ErrorMessage = 'Last transaction for this subscription was not freezed'

					IF @LanguageID = 2
						SET @ErrorMessage = 'لم تكن المعاملة الأخيرة لهذا الاشتراك هي التجميد' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				UPDATE GymSubscriptionFreezingPackages
					SET RemainingFreezeDays = ISNULL(RemainingFreezeDays,0) - ISNULL(@ActualFreezingDays,0)	,
						LastFreezeToDate	= CONVERT(DATE,@JournalDate)									,
						ActualFreezingDays	= ISNULL(@ActualFreezingDays,0)
				WHERE CustID				= @CustID
				  AND GymSubscriptionID		= @GymSubscriptionID
				  AND TransStatusID			= 'Active'
				  AND FreezingPackageID		= @FreezingPackageID

				SET @LogDate = GETDATE()

				SELECT	@FreezingPackageID_Trans	= FreezingPackageID									,
						@RemainingFreezeDays		= RemainingFreezeDays								,
						@FreezeFromDate				= LastFreezeFromDate								,
						@FreezeToDate				= LastFreezeToDate									,
						@TotalFreezingDays			= TotalFreezingDays									,
						@NumberOfFreezingDays		= DATEDIFF(DAY,LastFreezeFromDate,LastFreezeToDate)
					FROM GymSubscriptionFreezingPackages
				WHERE CustID				= @CustID
				  AND GymSubscriptionID		= @GymSubscriptionID
				  AND TransStatusID			= 'Active'
				  AND FreezingPackageID		= @FreezingPackageID

				INSERT INTO GymSubscriptionFreezingPackageTrans
					(	CompanyID					, SubscriptionFreezingPackageID		, GymSubscriptionID		,
						FreezingPackageID			, LogDate							, LogTypeID				,
						DescriptionEn				, DescriptionAr						, FreezeFromDate		, 
						FreezeToDate				, TotalFreezingDays					, ActualFreezingDays	, 
						RemainingFreezeDays			)

				VALUES
					(	@CompanyID					, @GymSubscriptionFreezingPackageID	, @GymSubscriptionID	,
						@FreezingPackageID_Trans	, @LogDate							, 'UnFreezed'			,
						@DescriptionEn				, @DescriptionAr					, @FreezeFromDate		, 
						@FreezeToDate				, @TotalFreezingDays				, @NumberOfFreezingDays	, 
						@RemainingFreezeDays		)

			END

		END

		ELSE IF @JournalTypeID = 'Renew'
		BEGIN
		
			SELECT @Remaining = SUM(Remaining)
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID = @GymSubscriptionID

			IF ISNULL(@Remaining,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are unpaid payments in the current subscription'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك دفعات لم يتم تسدديدها في الاشتراك الحالي' 
	
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @Active_New <> 1 
			BEGIN

				SET @ErrorMessage = 'New subscription type specified is not active'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك الجديد المحدد غير فعال' 
	
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Closed' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END
			
			SELECT @Price_JPS = SUM(Amount)
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID					= @ID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			IF @Price_JPS <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Total amount in the payment schedule does not equal the amount after calculating the tax'

				IF @LanguageID = 2
					SET @ErrorMessage = 'مجموع المبلغ في جدولة الدفع لا يساوي المبلغ بع احتساب الضريبة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GymSubscriptionPaymentSchedule
				SET SubscriptionPaymentScheduleStatusID = 'Closed'
			WHERE GymSubscriptionID = @GymSubscriptionID

			SET @StartDate_T = DATEADD(DAY,1,@EndDate_Sub)

			IF @PeriodTypeID_New = 'Daily'
				SET @EndDate_T = DATEADD( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue_New , @StartDate_T ) ) )

			ELSE IF @PeriodTypeID = 'Weekly'
				SET @EndDate_T = DATEADD( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue_New , @StartDate_T ) ) )

			ELSE IF @PeriodTypeID = 'Monthly'
				SET @EndDate_T = DATEADD( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue_New , @StartDate_T ) ) )

			ELSE IF @PeriodTypeID = 'Yearly'
				SET @EndDate_T = DATEADD( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue_New , @StartDate_T ) ) )

			SET @LastRevenueRecognition				= DATEADD ( DAY , -1 , CONVERT(DATE,@StartDate_T ) )
			SET @RevenueAmountPerDay				= @NetTotalAfterDiscount / DATEDIFF ( DAY , @StartDate_T , DATEADD ( DAY , 1 , @EndDate_T ) )

			SET @MainCurrencyRevenueAmountPerDay	= @RevenueAmountPerDay		* @ExchangeRate

			SET @RevenueAmountPerDay				= DBO.Currency_GetRoundedValue(@RevenueAmountPerDay					, @CurrencyID		, -1)
			SET @MainCurrencyRevenueAmountPerDay	= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmountPerDay		, @MainCurrencyID	, -1)

			INSERT INTO GymSubscription
				(	CompanyID								, SubscriptionCode						, SubscriptionDate							, SubscriptionStatusID				,
					SubscriptionTypeID						, CustID								, DescriptionEn								, DescriptionAr						, 
					StartDate								, EndDate								, CurrencyID								, MainCurrencyID					, 
					ExchangeRate							, Amount								, Settled									, Remaining							, 
					FeesAmount								, SettledFeesAmount						, RemainingFeesAmount						, ExtendedEndDate					,
					NetTotalBeforeDiscount					, DiscountPercentage					, TotalDiscount								, NetTotalAfterDiscount				, 
					TaxGroupID								, TaxAmount								, NetTotalAfterTax							, 
					MainCurrencyAmount						, MainCurrencyNetTotalAfterDiscount		, MainCurrencyTaxAmount						, 
					MainCurrencyNetTotalAfterTax			, MainCurrencySettled					, MainCurrencyRemaining						, 
					RevenueAmountPerDay						, TotalRevenueAmount					,
					MainCurrencyFeesAmount					, MainCurrencySettledFeesAmount			, MainCurrencyRemainingFeesAmount			,
					FeesAmountBeforeTax						, FeesTaxAmount							, FeesAmountAfterTax						, Locations							,
					MainCurrencyFeesAmountBeforeTax			, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax			, MainCurrencyRevenueAmountPerDay	,
					MainCurrencyTotalRevenueAmount			, SubscriptionCount						, SubscriptionCountBasedOnType				, SubscriptionCancelledCount		, 
					LastUpdatedDate							, LastFreezeFromDate					, LastFreezeToDate							, LastRevenueRecognition			, 
					TotalFreezeDays							, ActualFreezingDays					, CountOfFreeze								, TransferredFromSubscriptionID		,
					PreviousSubscriptionID					, CreatedUser							, CreatedDate								, Note								)

			SELECT	@CompanyID								, '****'								, @JournalDate								, 'Created'							,
					@NewSubscriptionTypeID					, @CustID								, @DescriptionEn							, @DescriptionAr					,
					@StartDate_T							, @EndDate_T							, @CurrencyID								, @MainCurrencyID					, 
					@ExchangeRate							, @ClaimedAmount						, 0											, @NetTotalAfterTax					,
					0										, 0										, 0											, NULL								,
					@NetTotalBeforeDiscount					, @DiscountPercentage					, @TotalDiscount							, @NetTotalAfterDiscount			,
					@TaxGroupID								, @TaxAmount							, @NetTotalAfterTax							, 
					@MainCurrencyClaimedAmount				, @MainCurrencyNetTotalAfterDiscount	, @MainCurrencyTaxAmount					,
					@MainCurrencyNetTotalAfterTax			, 0										, @NetTotalAfterTax							,
					@RevenueAmountPerDay					, 0										,
					0										, 0										, 0											,
					0										, 0										, 0											, NULL								,
					0										, 0										, 0											, @MainCurrencyRevenueAmountPerDay	,
					0										, 0										, 0											, 0									,
					NULL									, NULL									, NULL										, @LastRevenueRecognition			,
					NULL									, NULL									, NULL										, NULL								,
					@GymSubscriptionID						, @UserID								, GETDATE()									, @Note
				FROM GymSubscriptionJournals SJ
				INNER JOIN GymSubscriptionTypes		ST	ON ST.ID	= @NewSubscriptionTypeID
			WHERE SJ.ID = @ID

			SELECT @ID_Sub = SCOPE_IDENTITY()

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @ID_Sub								,
													@JournalDate						, 'Created'								,
													@DescriptionEn						, @DescriptionAr						,
													NULL								, NULL									,
													@SubscriptionTypeID_Sub				, @NewSubscriptionTypeID				,
													@NetTotalAfterTax					, @StartDate_T							,
													@EndDate_T							, @NetTotalAfterTax						,
													NULL								, NULL									,
													@ErrorMessage	OUTPUT				, @LanguageID							,
													@ReferenceTableName					, @ReferenceTableRecordID				,
													@CreatedUser						, @CreatedDate							,
													@CompanyID							, @Note									,
													NULL								, NULL									,
													'Renewed'							, NULL									,
													NULL								, @MenuID								,
													@GymSubscriptionLogID	OUTPUT		, @CurrencyID							,
													@NetTotalBeforeDiscount				, @TotalDiscount						,
													@NetTotalAfterDiscount				, @TaxAmount							,
													@NetTotalAfterTax					, @NetTotalAfterTax						,
													@MainCurrencyClaimedAmount			, @MainCurrencyNetTotalAfterDiscount	,
													@MainCurrencyNetTotalAfterTax		, @MainCurrencyTaxAmount				,
													@MainCurrencyID						, 0										,
													@ExchangeRate						, @DiscountPercentage					,
													@ID_Sub								, @GymSubscriptionID

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,
													@JournalDate						, 'Created'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, NULL										,
													@SubscriptionTypeID_Sub				, @NewSubscriptionTypeID					,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,
													@EndDate_Sub						, @NetTotalAfterTax							,
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'Renewed'							, NULL										,
													NULL								, @MenuID									,
													@GymSubscriptionLogID	OUTPUT		, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @NetTotalAfterTax							,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, 0											,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													@ID_Sub								, @GymSubscriptionID
													
			EXECUTE GymSubscription_Create		NULL		,	@ID_Sub		,	@CompanyID	,	@UserID		,	@LanguageID

		END

		ELSE IF @JournalTypeID = 'Transfer'
		BEGIN
		
			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Renew' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			SET @SubscriptionCount			= dbo.GymSubscription_CountCustomerSubscription				(@ToCustID)
			SET @SubscriptionCancelledCount	= dbo.GymSubscription_CountCustomerCancelledSubscription	(@ToCustID)

			INSERT INTO GymSubscription
				(	CompanyID								, SubscriptionCode						, SubscriptionDate							, SubscriptionStatusID				,
					SubscriptionTypeID						, CustID								, DescriptionEn								, DescriptionAr						, 
					StartDate								, EndDate								, CurrencyID								, MainCurrencyID					, 
					ExchangeRate							, Amount								, Settled									, Remaining							, 
					FeesAmount								, SettledFeesAmount						, RemainingFeesAmount						, ExtendedEndDate					,
					NetTotalBeforeDiscount					, DiscountPercentage					, TotalDiscount								, NetTotalAfterDiscount				, 
					TaxGroupID								, TaxAmount								, NetTotalAfterTax							, 
					MainCurrencyAmount						, MainCurrencyNetTotalAfterDiscount		, MainCurrencyTaxAmount						, 
					MainCurrencyNetTotalAfterTax			, MainCurrencySettled					, MainCurrencyRemaining						, 
					RevenueAmountPerDay						, TotalRevenueAmount					,
					MainCurrencyFeesAmount					, MainCurrencySettledFeesAmount			, MainCurrencyRemainingFeesAmount			,
					FeesAmountBeforeTax						, FeesTaxAmount							, FeesAmountAfterTax						, Locations							,
					MainCurrencyFeesAmountBeforeTax			, MainCurrencyFeesTaxAmount				, MainCurrencyFeesAmountAfterTax			, MainCurrencyRevenueAmountPerDay	,
					MainCurrencyTotalRevenueAmount			, SubscriptionCount						, SubscriptionCountBasedOnType				, SubscriptionCancelledCount		, 
					LastUpdatedDate							, LastFreezeFromDate					, LastFreezeToDate							, LastRevenueRecognition			, 
					TotalFreezeDays							, ActualFreezingDays					, CountOfFreeze								, TransferredFromSubscriptionID		,
					CreatedUser								, CreatedDate							, Note										)
			SELECT	@CompanyID								, '****'								, S.SubscriptionDate						, 'Created'							,
					S.SubscriptionTypeID					, SJ.ToCustID							, c.DescriptionEn							, C.DescriptionAr					,
					S.StartDate								, S.EndDate								, S.CurrencyID								, S.MainCurrencyID					, 
					S.ExchangeRate							, S.Amount								, S.Settled									, S.Remaining						,
					ISNULL(@NetTotalAfterTax,0)				, 0										, ISNULL(@NetTotalAfterTax,0)				, S.ExtendedEndDate					,
					S.NetTotalBeforeDiscount				, S.DiscountPercentage					, S.TotalDiscount							, S.NetTotalAfterDiscount			,
					S.TaxGroupID							, S.TaxAmount							, S.NetTotalAfterTax						, 
					S.MainCurrencyAmount					, S.MainCurrencyNetTotalAfterDiscount	, S.MainCurrencyTaxAmount					,
					S.MainCurrencyNetTotalAfterTax			, S.MainCurrencySettled					, S.MainCurrencyRemaining					,
					S.RevenueAmountPerDay					, S.TotalRevenueAmount					,
					ISNULL(@MainCurrencyNetTotalAfterTax,0)	, 0										, ISNULL(@MainCurrencyNetTotalAfterTax,0)	,
					@ClaimedAmount							, @TaxAmount							, @NetTotalAfterTax							, S.Locations						,
					@MainCurrencyClaimedAmount				, @MainCurrencyTaxAmount				, @MainCurrencyNetTotalAfterTax				, S.MainCurrencyRevenueAmountPerDay	,
					S.MainCurrencyTotalRevenueAmount		, @SubscriptionCount					, 0											, @SubscriptionCancelledCount		,
					S.LastUpdatedDate						, S.LastFreezeFromDate					, S.LastFreezeToDate						, S.LastRevenueRecognition			,
					S.TotalFreezeDays						, S.ActualFreezingDays					, S.CountOfFreeze							, @GymSubscriptionID				,
					@UserID									, GETDATE()								, S.Note
				FROM GymSubscription S
					INNER JOIN GymSubscriptionJournals SJ	ON SJ.ID	= @ID
					INNER JOIN CustTable C					ON C.ID		= SJ.ToCustID
			WHERE S.ID = @GymSubscriptionID

			SELECT @ID_Sub = SCOPE_IDENTITY()

			INSERT INTO GymSubscriptionPaymentSchedule
				 (	CompanyID							, GymSubscriptionID		, SubscriptionTypeID		,
					Seq									, FromDate				, ToDate					,
					NumberOfDays						, Amount				, PaymentSchedualeStatusID	,
					Settled								, Remaining				, CurrencyID				,
					GracePeriodToPay					, ReferenceTableName	, ReferenceTableRecordID	,
					SubscriptionPaymentScheduleStatusID	, MainCurrencyID		, MainCurrencyAmount		,
					MainCurrencySettled					, MainCurrencyRemaining	)

			SELECT	@CompanyID							, @ID_Sub				, SubscriptionTypeID		,
					Seq									, FromDate				, ToDate					,
					NumberOfDays						, Amount				, PaymentSchedualeStatusID	,
					Settled								, Remaining				, CurrencyID				,
					GracePeriodToPay					, ReferenceTableName	, ReferenceTableRecordID	,
					SubscriptionPaymentScheduleStatusID	, MainCurrencyID		, MainCurrencyAmount		,
					MainCurrencySettled					, MainCurrencyRemaining
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID = @GymSubscriptionID

			EXECUTE GymSubscription_Create		NULL		,	@ID_Sub		,	@CompanyID	,	@UserID		,	@LanguageID

			SELECT @Remaining = @Remaining + FeesAmount
				FROM GymSubscription
			WHERE ID = @ID_Sub

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,	
													@JournalDate						, 'Active'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													@ToCustID							, NULL										,
													@SubscriptionTypeID_Sub				, NULL										,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,	
													@EndDate_Sub						, 0											,	
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'Transferred'						, 0											,
													NULL								, @MenuID									,
													@GymSubscriptionLogID	OUTPUT		, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, 0											,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													@ID_Sub								, @GymSubscriptionID

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @ID_Sub									,	
													@JournalDate						, 'Created'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													@ToCustID							, NULL										,
													@SubscriptionTypeID_Sub				, NULL										,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,	
													@EndDate_Sub						, @NetTotalAfterTax							,	
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'Transferred'						, @NetTotalAfterTax							,
													NULL								, @MenuID									,
													@GymSubscriptionLogID	OUTPUT		, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													@ID_Sub								, @GymSubscriptionID

			UPDATE GymSubscription
				SET SubscriptionStatusID = 'Transferred'
			WHERE ID = @GymSubscriptionID

			UPDATE GymSubscription
				SET TransferredFromSubscriptionID = @GymSubscriptionID
			WHERE ID = @ID_Sub

			SET @Settled_S				= 0
			SET @MainCurrencySettled_S	= 0

			SELECT	@Settled_S				= SUM(ISNULL(Settled, 0))				,
					@MainCurrencySettled_S	= SUM(ISNULL(MainCurrencySettled, 0))
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID = @ID_Sub

			SET @Settled_S				= ISNULL(@Settled_S				, 0)
			SET @MainCurrencySettled_S	= ISNULL(@MainCurrencySettled_S	, 0)

			UPDATE GymSubscription
				SET FeesAmount						= @NetTotalAfterTax													,
					SettledFeesAmount				= 0																	,
					RemainingFeesAmount				= @NetTotalAfterTax													,
					MainCurrencyFeesAmount			= @MainCurrencyNetTotalAfterTax										,
					MainCurrencySettledFeesAmount	= 0																	,
					MainCurrencyRemainingFeesAmount	= @MainCurrencyNetTotalAfterTax										,
					Settled							= @Settled_S														,
					MainCurrencySettled				= @MainCurrencySettled_S											,
					Remaining						= ISNULL(NetTotalAfterTax, 0) - @Settled_S							,
					MainCurrencyRemaining			= ISNULL(MainCurrencyNetTotalAfterTax, 0) - @MainCurrencySettled_S
			WHERE ID = @ID_Sub

			UPDATE GymSubscriptionPaymentSchedule
				SET SubscriptionPaymentScheduleStatusID = 'Canceled'
			WHERE GymSubscriptionID			= @GymSubscriptionID
			  AND PaymentSchedualeStatusID	= 'Active'

		END

		ELSE IF @JournalTypeID = 'Upgrade'
		BEGIN

			IF @Active_New <> 1 
			BEGIN

				SET @ErrorMessage = 'This subscription type is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هذا النوع من الاشتراكات غير فعال'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Renew' ) 
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@ClaimedAmount,0) <= 0
			BEGIN

				SET @ErrorMessage = 'Amount required for the upgrade is zero or NOT specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المطلوب للترقية هو صفر او غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @StartDate IS NULL OR @EndDate IS NULL
			BEGIN

				SET @ErrorMessage = 'Start or end date for renew subscription is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء او انتهاء تجديد الاشتراك غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @Price_JPS = SUM(Amount)
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID		= @ID
			  AND ReferenceTableName		= 'Subscription Journals'
			  AND ReferenceTableRecordID	= @ID

			IF @Price_JPS <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Total amount in the payment schedule does not equal the amount after calculating the tax'

				IF @LanguageID = 2
					SET @ErrorMessage = 'مجموع المبلغ في جدولة الدفع لا يساوي المبلغ بع احتساب الضريبة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT	@Settled	= SUM ( Settled )	,
					@Remaining	= SUM ( Remaining )
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID	= @GymSubscriptionID

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,	
													@JournalDate						, 'Created'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, NULL										,
													@SubscriptionTypeID_Sub				, @NewSubscriptionTypeID					,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,	
													@EndDate_Sub						, @NetTotalAfterTax							,	
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'Upgraded'							, NULL										,
													NULL								, @MenuID									,
													@GymSubscriptionLogID	OUTPUT		, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													NULL								, NULL

			INSERT INTO GymSubscriptionPaymentSchedule
				 (	CompanyID							, GymSubscriptionID		, SubscriptionTypeID		,
					Seq									, FromDate				, ToDate					,
					NumberOfDays						, Amount				, PaymentSchedualeStatusID	,
					Settled								, Remaining				, CurrencyID				,
					GracePeriodToPay					, ReferenceTableName	, ReferenceTableRecordID	,
					SubscriptionPaymentScheduleStatusID	, MainCurrencyID		, MainCurrencyAmount		,
					MainCurrencySettled					, MainCurrencyRemaining	)

			SELECT	@CompanyID							, @GymSubscriptionID	, SubscriptionTypeID		,
					Seq									, FromDate				, ToDate					,
					NumberOfDays						, Amount				, PaymentSchedualeStatusID	,
					Settled								, Remaining				, CurrencyID				,
					GracePeriodToPay					, ReferenceTableName	, ReferenceTableRecordID	,
					SubscriptionPaymentScheduleStatusID	, MainCurrencyID		, MainCurrencyAmount		,
					MainCurrencySettled					, MainCurrencyRemaining
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID		= @ID
			  AND ReferenceTableName		= 'GymSubscriptionJournals'
			  AND ReferenceTableRecordID	= @ID

			SELECT	@Remaining				= SUM(ISNULL(Remaining,0))				,
					@MainCurrencyRemaining	= SUM(ISNULL(MainCurrencyRemaining,0))
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID = @ID

			IF CONVERT(DATE,@StartDate_Sub) > @JournalDate
			BEGIN

				--SET @RevenueAmountPerDay				= ( ( @NetTotalAfterDiscount + @NetTotalAfterDiscount_Sub ) - @TotalRevenueAmount ) / 
				--											( DATEDIFF ( DAY , @JournalDate , DATEADD ( DAY , 1 , @EndDate ) ) - @ActualFreezingDays )

				--SET @MainCurrencyRevenueAmountPerDay	= @RevenueAmountPerDay		* @ExchangeRate

				--SET @RevenueAmountPerDay				= DBO.Currency_GetRoundedValue(@RevenueAmountPerDay					, @CurrencyID		, -1)
				--SET @MainCurrencyRevenueAmountPerDay	= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmountPerDay		, @MainCurrencyID	, -1)

				UPDATE Gymsubscription
					SET --EndDate								= @EndDate																			,
						SubscriptionTypeID					= @NewSubscriptionTypeID															,
						Remaining							= Remaining							+ @Remaining									,
						Amount								= @TotalPrice_New																	,
						MainCurrencyRemaining				= MainCurrencyRemaining				+ @MainCurrencyRemaining						,
						NetTotalBeforeDiscount				= NetTotalBeforeDiscount			+ ISNULL(@NetTotalBeforeDiscount			,0)	,
						DiscountPercentage					= DiscountPercentage				+ ISNULL(@DiscountPercentage				,0)	,
						TotalDiscount						= TotalDiscount						+ ISNULL(@TotalDiscount						,0)	,
						NetTotalAfterDiscount				= NetTotalAfterDiscount				+ ISNULL(@NetTotalAfterDiscount				,0)	,
						TaxAmount							= TaxAmount							+ ISNULL(@TaxAmount							,0)	,
						NetTotalAfterTax					= NetTotalAfterTax					+ ISNULL(@NetTotalAfterTax					,0)	,
						MainCurrencyAmount					= MainCurrencyAmount				+ ISNULL(@MainCurrencyClaimedAmount			,0)	,
						MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount	+ ISNULL(@MainCurrencyNetTotalAfterDiscount	,0)	,
						MainCurrencyTaxAmount				= MainCurrencyTaxAmount				+ ISNULL(@MainCurrencyTaxAmount				,0)	,
						MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax		+ ISNULL(@MainCurrencyNetTotalAfterTax		,0)	,
						--RevenueAmountPerDay					= @RevenueAmountPerDay																,
						--MainCurrencyRevenueAmountPerDay		= @MainCurrencyRevenueAmountPerDay													,
						--LastUpdatedDate						= GETDATE()																			,
						DescriptionEn						= @DescriptionEn																	,
						DescriptionAr						= @DescriptionAr
				WHERE ID = @GymSubscriptionID

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'

				IF ISNULL(@TransCount,0) > 0
				BEGIN

					SELECT @SubscriptionLogsID = MAX(ID)
						FROM GymSubscriptionLogs
					WHERE GymSubscriptionID		= @GymSubscriptionID
					  AND SubscriptionActionID	= 'Renewed'

					SELECT @NewSubscriptionID = NewSubscriptionID
						FROM GymSubscriptionLogs
					WHERE GymSubscriptionID		= @GymSubscriptionID
					  AND SubscriptionActionID	= 'Renewed'
					  AND ID					= @SubscriptionLogsID

					UPDATE GymSubscription
						SET StartDate = DATEADD ( DAY , 1 , ( SELECT EndDate FROM GymSubscription WHERE ID = @GymSubscriptionID ) )
					WHERE ID = @NewSubscriptionID

					SELECT	@SubscriptionTypeID_New = SubscriptionTypeID	,
							@StartDate_New			= StartDate
						FROM GymSubscription
					WHERE ID = @NewSubscriptionID

					SELECT	@PeriodTypeID	= PeriodTypeID				,
							@PeriodValue	= PeriodValue				,
							@RenewAddDays	= ISNULL(RenewAddDays,0)
						FROM GymSubscriptionTypes
					WHERE ID = @SubscriptionTypeID_New

					IF @PeriodTypeID = 'Daily'
						SET @EndDate_New = DATEADD ( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @StartDate_New ) ) )

					ELSE IF @PeriodTypeID = 'Weekly'
						SET @EndDate_New = DATEADD ( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @StartDate_New ) ) )

					ELSE IF @PeriodTypeID = 'Monthly'
						SET @EndDate_New = DATEADD ( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @StartDate_New ) ) )

					ELSE IF @PeriodTypeID = 'Yearly'
						SET @EndDate_New = DATEADD ( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @StartDate_New ) ) )

					UPDATE GymSubscription
						SET EndDate					= @EndDate_New																					,
							LastRevenueRecognition	= DATEADD ( DAY , -1 , StartDate	)
					WHERE ID = @NewSubscriptionID

					SELECT @ExtendedEndDate_New = ExtendedEndDate
						FROM GymSubscription
					WHERE ID = @NewSubscriptionID

					IF @ExtendedEndDate_New IS NOT NULL
					BEGIN

						UPDATE GymSubscription
							SET ExtendedEndDate = DATEADD ( DAY , @NumberOfFreezingDays , ExtendedEndDate )
						WHERE ID = @GymSubscriptionID

					END

				END

			END

			ELSE
			BEGIN

				--SET @RevenueAmountPerDay				= ( @NetTotalAfterDiscount + @NetTotalAfterDiscount_Sub ) / 
				--											( DATEDIFF ( DAY , @StartDate , DATEADD ( DAY , 1 , @EndDate ) ) - @ActualFreezingDays )

				--SET @MainCurrencyRevenueAmountPerDay	= @RevenueAmountPerDay		* @ExchangeRate

				--SET @RevenueAmountPerDay				= DBO.Currency_GetRoundedValue(@RevenueAmountPerDay					, @CurrencyID		, -1)
				--SET @MainCurrencyRevenueAmountPerDay	= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmountPerDay		, @MainCurrencyID	, -1)

				UPDATE Gymsubscription
					SET --EndDate								= @EndDate																			,
						SubscriptionTypeID					= @NewSubscriptionTypeID															,
						Remaining							= Remaining							+ @Remaining									,
						Amount								= @TotalPrice_New																	,
						MainCurrencyRemaining				= MainCurrencyRemaining				+ @MainCurrencyRemaining						,
						NetTotalBeforeDiscount				= NetTotalBeforeDiscount			+ ISNULL(@NetTotalBeforeDiscount			,0)	,
						DiscountPercentage					= DiscountPercentage				+ ISNULL(@DiscountPercentage				,0)	,
						TotalDiscount						= TotalDiscount						+ ISNULL(@TotalDiscount						,0)	,
						NetTotalAfterDiscount				= NetTotalAfterDiscount				+ ISNULL(@NetTotalAfterDiscount				,0)	,
						TaxAmount							= TaxAmount							+ ISNULL(@TaxAmount							,0)	,
						NetTotalAfterTax					= NetTotalAfterTax					+ ISNULL(@NetTotalAfterTax					,0)	,
						MainCurrencyAmount					= MainCurrencyAmount				+ ISNULL(@MainCurrencyClaimedAmount			,0)	,
						MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount	+ ISNULL(@MainCurrencyNetTotalAfterDiscount	,0)	,
						MainCurrencyTaxAmount				= MainCurrencyTaxAmount				+ ISNULL(@MainCurrencyTaxAmount				,0)	,
						MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax		+ ISNULL(@MainCurrencyNetTotalAfterTax		,0)	,
						DescriptionEn						= @DescriptionEn																	,
						DescriptionAr						= @DescriptionAr
						--RevenueAmountPerDay					= @RevenueAmountPerDay																,
						--MainCurrencyRevenueAmountPerDay		= @MainCurrencyRevenueAmountPerDay													,
						--LastUpdatedDate						= GETDATE()
				WHERE ID = @GymSubscriptionID

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'

				IF ISNULL(@TransCount,0) > 0
				BEGIN

					SELECT @SubscriptionLogsID = MAX(ID)
						FROM GymSubscriptionLogs
					WHERE GymSubscriptionID		= @GymSubscriptionID
					  AND SubscriptionActionID	= 'Renewed'

					SELECT @NewSubscriptionID = NewSubscriptionID
						FROM GymSubscriptionLogs
					WHERE GymSubscriptionID		= @GymSubscriptionID
					  AND SubscriptionActionID	= 'Renewed'
					  AND ID					= @SubscriptionLogsID

					UPDATE GymSubscription
						SET StartDate	= DATEADD ( DAY , 1 , ( SELECT EndDate FROM GymSubscription WHERE ID = @GymSubscriptionID ) )
					WHERE ID = @NewSubscriptionID

					SELECT	@SubscriptionTypeID_New = SubscriptionTypeID	,
							@StartDate_New			= StartDate
						FROM GymSubscription
					WHERE ID = @NewSubscriptionID

					SELECT	@PeriodTypeID	= PeriodTypeID	,
							@PeriodValue	= PeriodValue	
						FROM GymSubscriptionTypes  
					WHERE ID = @SubscriptionTypeID_New

					IF @PeriodTypeID = 'Daily'
						SET @EndDate_New = DATEADD( DAY , @RenewAddDays ,DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @StartDate_New ) ) )

					ELSE IF @PeriodTypeID = 'Weekly'
						SET @EndDate_New = DATEADD( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @StartDate_New ) ) )

					ELSE IF @PeriodTypeID = 'Monthly'
						SET @EndDate_New = DATEADD( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @StartDate_New ) ) )

					ELSE IF @PeriodTypeID = 'Yearly'
						SET @EndDate_New = DATEADD( DAY , @RenewAddDays , DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @StartDate_New ) ) )

					UPDATE GymSubscription
						SET EndDate					= @EndDate_New									,
							LastRevenueRecognition = DATEADD ( DAY , -1 , CONVERT(DATE,StartDate ))
					WHERE ID = @NewSubscriptionID

					SELECT @ExtendedEndDate_New = ExtendedEndDate
						FROM GymSubscription
					WHERE ID = @NewSubscriptionID

					IF @ExtendedEndDate_New IS NOT NULL
					BEGIN

						UPDATE GymSubscription
							SET ExtendedEndDate = DATEADD ( DAY , @NumberOfFreezingDays , ExtendedEndDate )
						WHERE ID = @GymSubscriptionID

					END

				END

			END

		END

		ELSE IF @JournalTypeID = 'Cancel'
		BEGIN

			IF @SubscriptionStatusID NOT IN  ( 'Active' , 'Renew' , 'Freeze' ) 
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF	@SuggestedReturnAmount	< 0
			OR	@ReturnAmount			< 0
			BEGIN

				SET @ErrorMessage = 'The amount returned to the customer is less than zero'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المرتجع للعميل اقل من صفر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , DATEADD (DAY , @GracePeriodToCancel , @StartDate_Sub ) )
			BEGIN

				SET @ErrorMessage = 'Grace period to cancel subscription is expired'

				IF @LanguageID = 2
					SET @ErrorMessage = 'انتهت فترة السماح لإلغاء الاشتراك'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID	
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID
			SET @JournalsStatusID		= 'Canceld'

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,	
													@JournalDate						, 'Created'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, @ReturnAmount								,
													@SubscriptionTypeID_Sub				, NULL										,
													@TotalPrice							, @StartDate_Sub							,	
													@EndDate_Sub						, NULL										,	
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'Canceled'							, NULL										,
													@SuggestedReturnAmount				, @MenuID									,
													@GymSubscriptionLogID	OUTPUT		, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													NULL								, NULL

			UPDATE GymSubscription
				SET Remaining				= 0				,
					MainCurrencyRemaining	= 0				,
					SubscriptionStatusID	= 'Canceled'
			WHERE ID = @GymSubscriptionID

			UPDATE GymSubscriptionPaymentSchedule
				SET SubscriptionPaymentScheduleStatusID = 'Canceled'
			WHERE GymSubscriptionID = @GymSubscriptionID
			  AND Seq				IN ( SELECT Seq
											FROM GymSubscriptionJournalPaymentSchedule
										 WHERE SubscriptionJournalID = @ID )

			UPDATE GymSubscription
				SET SubscriptionStatusID	= 'Canceled'	,
					Remaining				= 0				,
					MainCurrencyRemaining	= 0
			WHERE ID = @GymSubscriptionID

			UPDATE GymSubscriptionJournalPaymentSchedule
				SET SubscriptionPaymentScheduleStatusID = 'Closed'
			WHERE SubscriptionJournalID = @ID

			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CreatedDate		= GETDATE()

			SELECT	@CustCode			= Code			,
					@BeneficiaryName	= DescriptionEn
				FROM CustTable
			WHERE ID = @CustID

			BEGIN

				SELECT @ID_Journal = ID
					FROM AccountJournals
				WHERE VoucherID = @VoucherID

				SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
				SET	@Note					= '-'
				SET @CreatedDate			= GETDATE()
				SET @CreatedUser			= @UserID
				SET @ReferenceTableName		= 'GymInvoices'
				SET @ReferenceTableRecordID	= @ID

				IF @ID_Journal IS NULL
				BEGIN
				
					SELECT @JournalNameID = SubscriptionJournalNameID
						FROM GymParameter
					WHERE ID = 1

					IF @JournalNameID IS NULL
					BEGIN

						SET @ErrorMessage = 'Journal name ID is NULL'

						IF @LanguageID = 2
							SET @ErrorMessage = 'اسم القيد غير موجود'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @VoucherID = @JournalCode

					EXECUTE AccountJournal_CreateAutomatic @JournalNameID		, @JournalDate				, 
															@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
															@DescriptionEn		, @DescriptionAr			, @MainCurrencyID	,
															NULL				, NULL						, 
															@ReferenceTableName	, @ReferenceTableRecordID	,
															@CreatedUser		, @CreatedDate				,
															@CompanyID			, @UserID					, @LanguageID		,
															@Note				, @ErrorMessage OUTPUT

				END
				ELSE
				BEGIN

					EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
																@ReferenceTableName		, @ReferenceTableRecordID	,
																@CompanyID				, @UserID					,
																@LanguageID				, @ErrorMessage	OUTPUT

					UPDATE AccountJournals
						SET VoucherDate		= @JournalDate		,
							DescriptionEn	= @DescriptionEn	,
							DescriptionAr	= @DescriptionAr	,
							CreatedDate		= @CreatedDate		,
							CreatedUser		= @CreatedUser
					WHERE ID = @ID_Journal

				END

			END

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																@ID_Journal_Trans		OUTPUT		, 0												,
																'Ledger'							, @PrepaidRevenueSubscriptionLedgerAccountID	,
																@NetTotalAfterDiscount				, 0												,
																@MainCurrencyNetTotalAfterDiscount	, 0												,
																@CurrencyID							, @ExchangeRate									,
																NULL								, NULL											,
																NULL								,
																@DescriptionEn						, @DescriptionAr								, 
																NULL								, NULL											, 
																NULL								, NULL											, 
																NULL								,
																NULL								, NULL											, 
																NULL								,
																0									, 0												,
																NULL								, 
																NULL								, NULL											,
																NULL								, NULL											,
																NULL								, NULL											,
																NULL								, NULL											,
																NULL								,
																@ReferenceTableName					, @ReferenceTableRecordID						,
																''									,
																@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT			,
																@CompanyID							, @UserID										,
																@LanguageID							, @ErrorMessage					OUTPUT

			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans		OUTPUT	, 0										,
																'Customer'						, @CustID								,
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
																''								,
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																@CompanyID						, @UserID								,
																@LanguageID						, @ErrorMessage					OUTPUT

			EXECUTE CashPaymentOrders_CreateAutomatic	@PaymentOrderID	OUTPUT		, NULL									, 
														@CreatedDate				,
														@DescriptionEn				, @DescriptionAr						,
														'Customer'					, @CustID								,
														@CustCode					, NULL									,
														NULL						, @BeneficiaryName						,
														NULL						, NULL									,
														@CurrencyID					, @MainCurrencyID						,
														0							, @ExchangeRate							,
														@NetTotalAfterTax			, @MainCurrencyNetTotalAfterTax			,
														NULL						, 0										,
														0							, 0										,
														NULL						, NULL									,
														NULL						,
														NULL						, NULL									,
														NULL						, NULL									,
														NULL						, NULL									,
														NULL						, NULL									,
														NULL						,
														'GymSubscriptionJournals'	, @ID									,
														@Note						, 
														@CompanyID					, @UserID								, 
														@LanguageID					, @ErrorMessage		OUTPUT
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'GymSubscriptionJournals_Returnd'	, @ID		,  @ID_Journal	,
														@VoucherID							, 'Posted'	,
														NULL								, NULL		, NULL			,
														NULL								, NULL		, NULL			,
														@CompanyID							, @UserID	, @LanguageID


		END

		ELSE IF @JournalTypeID = 'Gift'
		BEGIN

			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,	
													@JournalDate						, 'Active'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, NULL										,
													@SubscriptionTypeID_Sub				, NULL										,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,	
													@EndDate_Sub						, NULL										,	
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'Gift'								, NULL										,
													NULL								, @MenuID									,
													NULL								, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													NULL								, NULL

			UPDATE GymSubscription
				SET ExtendedEndDate = DATEADD(DAY,@NumberOfDays,ISNULL(@ExtendedEndDate,@EndDate_Sub))	,
					LastUpdatedDate	= GETDATE()
			WHERE ID = @GymSubscriptionID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID		= @GymSubscriptionID
			  AND SubscriptionActionID	= 'Renewed'

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SELECT @SubscriptionLogsID = MAX(ID)
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'

				SELECT @NewSubscriptionID = NewSubscriptionID
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'
				  AND ID					= @SubscriptionLogsID

				UPDATE GymSubscription
					SET EndDate					= DATEADD ( DAY , @NumberOfDays , EndDate )					,
						StartDate				= DATEADD ( DAY , @NumberOfDays , StartDate )				,
						LastRevenueRecognition	= DATEADD ( DAY , @NumberOfDays , LastRevenueRecognition)
				WHERE ID = @NewSubscriptionID

				SELECT @ExtendedEndDate_New = ExtendedEndDate
					FROM GymSubscription
				WHERE ID = @NewSubscriptionID

				IF @ExtendedEndDate_New IS NOT NULL
				BEGIN

					UPDATE GymSubscription
						SET ExtendedEndDate = DATEADD ( DAY , @NumberOfDays , ExtendedEndDate )
					WHERE ID = @GymSubscriptionID

				END

			END

		END

		ELSE IF @JournalTypeID = 'Punishment'
		BEGIN

			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID
			SET @NumberOfDays_InActive	= DATEDIFF(DAY, CONVERT(DATE,GETDATE()), @EndDate_Sub ) +1

			IF @NumberOfDays_InActive < @NumberOfDays
				SET @NumberOfDays = @NumberOfDays_InActive

			SET @NumberOfDays			= 0 - @NumberOfDays
			SET @ExtendedEndDate		= DATEADD(DAY,@NumberOfDays,ISNULL(@ExtendedEndDate,@EndDate_Sub))

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,
													@JournalDate						, 'Active'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, NULL										,
													@SubscriptionTypeID_Sub				, NULL										,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,
													@EndDate_Sub						, NULL										,
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'Punishment'						, NULL										,
													NULL								, @MenuID									,
													NULL								, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													NULL								, NULL

			UPDATE GymSubscription
				SET ExtendedEndDate = @ExtendedEndDate	,
					LastUpdatedDate	= GETDATE()
			WHERE ID = @GymSubscriptionID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID		= @GymSubscriptionID
			  AND SubscriptionActionID	= 'Renewed'

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SELECT @SubscriptionLogsID = MAX(ID)
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'

				SELECT @NewSubscriptionID = NewSubscriptionID
					FROM GymSubscriptionLogs
				WHERE GymSubscriptionID		= @GymSubscriptionID
				  AND SubscriptionActionID	= 'Renewed'
				  AND ID					= @SubscriptionLogsID

				UPDATE GymSubscription
					SET EndDate					= DATEADD ( DAY , ( @NumberOfDays ) , EndDate )				,
						StartDate				= DATEADD ( DAY , ( @NumberOfDays ) , StartDate )			,
						LastRevenueRecognition	= DATEADD ( DAY , @NumberOfDays , LastRevenueRecognition)
				WHERE ID = @NewSubscriptionID

				SELECT @ExtendedEndDate_New = ExtendedEndDate
					FROM GymSubscription
				WHERE ID = @NewSubscriptionID

				IF @ExtendedEndDate_New IS NOT NULL
				BEGIN

					UPDATE GymSubscription
						SET ExtendedEndDate = DATEADD ( DAY , ( @NumberOfDays ) , ExtendedEndDate )
					WHERE ID = @GymSubscriptionID

				END

			END

		END

		ELSE IF @JournalTypeID = 'FDSales' 
		BEGIN

			IF @FreezingPackageID IS NULL
			BEGIN

				SET @ErrorMessage = 'Freezing package is empty please fill it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حزمة التجميد فارغة يرجى تحديد حزمة التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @Active_New = ISNULL(Active,0)
				FROM GymFreezingPackages
			WHERE ID = @FreezingPackageID

			IF @Active_New = 0
			BEGIN

				SET @ErrorMessage = 'Freezing package should be active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يجب أن تكون حزمة التجميد فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE FreezingPackageID				= @FreezingPackageID
			  AND GymSubscriptionID				= @GymSubscriptionID
			  AND CustID						= @CustID
			  AND TransStatusID					= 'Active'
			  AND ISNULL(RemainingFreezeDays,0)	> 0

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There is a freezing packages active for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك حزم تجميد نشطة لهذا العميل'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT	@DescriptionEn		= DescriptionEn			, @DescriptionAr		= DescriptionAr			, 
					@PeriodTypeID		= PeriodTypeID			, @PeriodValue			= PeriodValue			,
					@TotalPrice			= TotalPrice			, @MaxCountOfFreezing	= MaxCountOfFreezing	, 
					@MaxFreezingPeriod	= MaxFreezingPeriod		, @MinFreezingPeriod	= MinFreezingPeriod
				FROM GymFreezingPackages
			WHERE ID = @FreezingPackageID

			SET @StartDate_FD = CONVERT(DATE,GETDATE())

			SET @EndDate_FD = DATEADD(DAY, ( @ExpiryPeriodValue + 1 ) , @StartDate_FD )

			SET @ReferenceTableName		= 'GymSubscriptionJournals'
			SET @ReferenceTableRecordID	= @ID

			INSERT INTO GymSubscriptionFreezingPackages
                (	CompanyID							, TransStatusID					, DescriptionEn					, DescriptionAr					,
					CustID								, GymSubscriptionID				,
					TransDate							, FreezingPackageID				, SubscriptionTypeID			, StartDate						, 
					EndDate								, LastFreezeFromDate			, LastFreezeToDate				, CountOfFreeze					, 
					TotalFreezingDays					, ActualFreezingDays			, RemainingFreezeDays			, Amount						,
					Settled								, Remaining						, CurrencyID					, DiscountPercentage			, 
					NetTotalBeforeDiscount				, TotalDiscount					, NetTotalAfterDiscount			, TotalTax						, 
					NetTotalAfterTax					, MainCurrencyID				, ExchangeRate					, MainCurrencyAmount			, 
					MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount			, MainCurrencyNetTotalAfterTax	, ReferenceTableName			, 
					ReferenceTableRecordID				, MainCurrencyRemaining			, MainCurrencySettled			)

			VALUES
				(	@CompanyID							, 'Created'						, @DescriptionEn				, @DescriptionAr				,
					@CustID								, @GymSubscriptionID			,
					GETDATE()							, @FreezingPackageID			, @SubscriptionTypeID			, @StartDate_FD					,
					@EndDate_FD							, NULL							, NULL							, 0								,
					0									, 0								, @PeriodValue					, @ClaimedAmount				,
					0									, @NetTotalAfterTax				, @CurrencyID					, @DiscountPercentage			, 
					@NetTotalBeforeDiscount				, @TotalDiscount				, @NetTotalAfterDiscount		, @TaxAmount					, 
					@NetTotalAfterTax					, @MainCurrencyID				, @ExchangeRate					, @MainCurrencyClaimedAmount	, 
					@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyTaxAmount		, @MainCurrencyNetTotalAfterTax	, @ReferenceTableName			, 
					@ReferenceTableRecordID				, @MainCurrencyNetTotalAfterTax	, 0								)

			EXECUTE GymSubscription_LogAutomatic	@CustID								, @GymSubscriptionID						,
													@JournalDate						, 'Active'									,
													@DescriptionEn_Sub					, @DescriptionAr_Sub						,
													NULL								, NULL										,
													@SubscriptionTypeID_Sub				, NULL										,
													@NetTotalAfterTax_Sub				, @StartDate_Sub							,
													@EndDate_Sub						, NULL										,
													NULL								, NULL										,
													@ErrorMessage	OUTPUT				, @LanguageID								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													@CreatedUser						, @CreatedDate								,
													@CompanyID							, @Note										,
													NULL								, NULL										,
													'FDSales'							, NULL										,
													NULL								, @MenuID									,
													NULL								, @CurrencyID								,
													@NetTotalBeforeDiscount_Sub			, @TotalDiscount_Sub						,
													@NetTotalAfterDiscount_Sub			, @TaxAmount_Sub							,
													@NetTotalAfterTax_Sub				, @Remaining								,
													@MainCurrencyAmount_Sub				, @MainCurrencyNetTotalAfterDiscount_Sub	,
													@MainCurrencyNetTotalAfterTax_Sub	, @MainCurrencyTaxAmount_Sub				,
													@MainCurrencyID_Sub					, @Settled									,
													@ExchangeRate_Sub					, @DiscountPercentage_Sub					,
													NULL								, NULL

		END

		UPDATE GymSubscriptionJournals
			SET JournalsStatusID			= 'Approved'		,
				LedgerVoucherID				= @VoucherID		,
				PostedUser					= @UserID			,
				PostedDate					= GETDATE()			,
				PaymentOrderID				= @PaymentOrderID	,
				TransferredSubscriptionID	= @ID_Sub
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymSubscriptionJournal_FirstApprove

CREATE PROCEDURE [dbo].[GymSubscriptionJournal_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@JournalTypeID					VARCHAR(250)			DECLARE @GymSubscriptionID				INT
	DECLARE @JournalsStatusID				VARCHAR(50)				DECLARE @JournalDate					DATETIME	
	DECLARE @CustID							INT
	DECLARE @SubscriptionTypeID				INT						DECLARE	@NewSubscriptionTypeID			INT
	DECLARE @StartDate						DATETIME				DECLARE @EndDate						DATETIME	
	DECLARE @FreezeFromDate					DATETIME				DECLARE @FreezeToDate					DATETIME	
	DECLARE @FreezingPackageID				INT
	DECLARE	@ToCustID						INT						DECLARE @ReturnAmount					DECIMAL(18,6)
	DECLARE @ClaimedAmount					DECIMAL(18,6)			DECLARE @NetTotalAfterTax				DECIMAL(18,6)
	DECLARE @SuggestedReturnAmount			DECIMAL(18,6)			

	DECLARE @SubscriptionStatusID			VARCHAR(50)				DECLARE @StartDate_Sub					DATETIME
	DECLARE @EndDate_Sub					DATETIME				DECLARE @SubscriptionActionID			VARCHAR(50)
	DECLARE @NetTotalAfterTax_Sub			DECIMAL(18,6)			DECLARE @TransferredFromSubscriptionID	INT
	DECLARE @LastRevenueRecognition			DATETIME

	DECLARE @Active_New						BIT						DECLARE @FreezeToDate_Log				DATETIME
	
	DECLARE @Price_JPS						DECIMAL(18,6)			DECLARE @Remaining						DECIMAL(18,6)

	DECLARE @PeriodTypeID					VARCHAR(50)				DECLARE @PeriodValue					INT
	DECLARE @EndDate_Type					DATETIME				DECLARE @NumberOfDays_Type				INT
	
	DECLARE @NumberOfDays_New				INT						DECLARE @NumberOfDays					INT

	DECLARE @TransCount						INT						DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@JournalTypeID				= JournalTypeID				, @GymSubscriptionID			= GymSubscriptionID			, 
			@JournalsStatusID			= JournalsStatusID			, @JournalDate					= JournalDate				,
			@CustID						= CustID					,
			@SubscriptionTypeID			= SubscriptionTypeID		, @NewSubscriptionTypeID		= NewSubscriptionTypeID		,
			@StartDate					= StartDate					, @EndDate						= EndDate					,
			@FreezeFromDate				= FreezeFromDate			, @FreezeToDate					= FreezeToDate				,
			@FreezingPackageID			= FreezingPackageID			,
			@ToCustID					= ToCustID					, @ReturnAmount					= ReturnAmount				,
			@ClaimedAmount				= ClaimedAmount				, @NetTotalAfterTax				= NetTotalAfterTax			,
			@SuggestedReturnAmount		= SuggestedReturnAmount		, @ReturnAmount					= ReturnAmount
		FROM GymSubscriptionJournals
	WHERE ID = @ID 

	SELECT	@EndDate_Sub					= ISNULL(ExtendedEndDate,EndDate)	,
			@SubscriptionStatusID			= SubscriptionStatusID				,
			@StartDate_Sub					= StartDate							,
			@NetTotalAfterTax_Sub			= NetTotalAfterTax					,
			@TransferredFromSubscriptionID	= TransferredFromSubscriptionID		,
			@LastRevenueRecognition			= LastRevenueRecognition
		FROM GymSubscription
	WHERE ID = @GymSubscriptionID

	SELECT @Active_New = Active
		FROM GymSubscriptionTypes
	WHERE ID = @NewSubscriptionTypeID

	IF @JournalsStatusID = 'Fetched'
	BEGIN
	
		IF @JournalTypeID = 'Freeze'
		BEGIN

			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			SELECT	@SubscriptionActionID	= SubscriptionActionID	,
					@FreezeToDate_Log		= FreezeToDate
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID = @GymSubscriptionID
			  AND ID				= ( SELECT MAX ( ID )
											FROM GymSubscriptionLogs
										WHERE GymSubscriptionID = @GymSubscriptionID )

			IF	@SubscriptionActionID			= 'Freezed'
			AND CONVERT(DATE,@FreezeToDate_Log)	> CONVERT(DATE,@FreezeFromDate)
			BEGIN

				SET @ErrorMessage = 'Last transaction for this subscription was freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'الحركة الأخيرة لهذا الاشتراك هي التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @FreezingPackageID IS NULL
			BEGIN

				SET @ErrorMessage = 'Freezing package is empty please fill it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حزمة التجميد فارغة يرجى تحديد حزمة التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @FreezeFromDate IS NULL OR @FreezeToDate IS NULL
			BEGIN

				SET @ErrorMessage = 'Freeze period start or end date is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'فترة التجميد تاريخ البداية او النهاية غير محدد ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @FreezeFromDate ) < CONVERT ( DATE , @StartDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Start freeze date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء التجميد قبل تاريخ بدء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) < CONVERT ( DATE , @StartDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Journal date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة قبل تاريخ بدء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , @EndDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Journal date is after end subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة بعد تاريخ انتهاء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , @FreezeFromDate )
			BEGIN

				SET @ErrorMessage = 'Journal date after the date of the start of freezing the subscription'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة بعد تاريخ بدأ تجميد الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @FreezeFromDate ) < CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Start freeze date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء التجميد قبل تاريخ اليوم، يرجى التأكد من تاريخ بدأ التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @LastRevenueRecognition IS NOT NULL
			BEGIN

				IF @LastRevenueRecognition BETWEEN @FreezeFromDate AND @FreezeToDate
				BEGIN

					SET @ErrorMessage = 'There are revenue transactions during the required freezing period, please check freeze from date and freeze to date'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هناك حركات تحقيق ارباح خلال فترة التجميد المطلوبة، يرجى التأكد من تاريخ بداية وانتهاء التجميد' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			IF @FreezingPackageID NOT IN ( SELECT FreezingPackageID 
												FROM GymSubscriptionFreezingPackages 
											WHERE CustID			= @CustID 
											  AND GymSubscriptionID = @GymSubscriptionID 
											  AND TransStatusID		= 'Active' )
			BEGIN

				SET @ErrorMessage = 'Please choose the correct type of freezing for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يرجى اختيار نوع التجميد الصحيح التابع لهذا العميل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE CustID				= @CustID
			  AND GymSubscriptionID		= @GymSubscriptionID
			  AND TransStatusID			= 'Active'
			  AND RemainingFreezeDays	> 0

			IF ISNULL(@TransCount,0) = 0
			BEGIN

				SET @ErrorMessage = 'There are no freezing packages active for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لا توجد حزم تجميد نشطة لهذا العميل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Unfreeze'
		BEGIN

			IF @SubscriptionStatusID <> 'Freezed'
			BEGIN

				SET @ErrorMessage = 'Subscription status is not freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير مجمدة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END 

			SELECT @SubscriptionActionID = SubscriptionActionID
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID = @GymSubscriptionID
			  AND ID				= ( SELECT MAX ( ID )
											FROM GymSubscriptionLogs
										WHERE GymSubscriptionID = @GymSubscriptionID )

			IF @SubscriptionActionID <> 'Freezed'
			BEGIN

				SET @ErrorMessage = 'Last transaction for this subscription was not freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لم تكن المعاملة الأخيرة لهذا الاشتراك هي التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Renew'
		BEGIN
			
			SELECT @Remaining = SUM(Remaining)
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID = @GymSubscriptionID

			IF ISNULL(@Remaining,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are unpaid payments in the current subscription'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك دفعات لم يتم تسدديدها في الاشتراك الحالي' 
	
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @Active_New <> 1 
			BEGIN

				SET @ErrorMessage = 'New subscription type specified is not active'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك الجديد المحدد غير فعال' 
	
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Closed' )  
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			IF @NewSubscriptionTypeID IS NULL 
			BEGIN

				SET @ErrorMessage = 'New subscription type is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك الجديد غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			--IF @StartDate IS NULL OR @EndDate IS NULL
			--BEGIN

			--	SET @ErrorMessage = 'Start or end date for renew subscription is not specified'

			--	IF @LanguageID = 2
			--		SET @ErrorMessage = 'تاريخ بدء او انتهاء تجديد الاشتراك غير محدد'

			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN

			--END

			SELECT @Price_JPS = SUM(Amount)
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID					= @ID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			IF @Price_JPS <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Total amount in the payment schedule does not equal the amount after calculating the tax'

				IF @LanguageID = 2
					SET @ErrorMessage = 'مجموع المبلغ في جدولة الدفع لا يساوي المبلغ بع احتساب الضريبة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		
		ELSE IF @JournalTypeID = 'Transfer'
		BEGIN

			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Renew' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			IF @ToCustID IS NULL
			BEGIN

				SET @ErrorMessage = 'customer to whom the subscription will be transferred has not been specified or is not existe'

				IF @LanguageID = 2
					SET @ErrorMessage = 'العميل الذي سيتم تحويل الاشتراك له لم يتم تحديده او غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@ClaimedAmount,0) = 0
			BEGIN

				SET @ErrorMessage = 'Claimed amount is zero or null'

				IF @LanguageID = 2
					SET @ErrorMessage = 'رسوم التحويل هي صفر او غير موجودة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Upgrade'
		BEGIN
		
			IF @Active_New <> 1 
			BEGIN

				SET @ErrorMessage = 'This subscription type is not active'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'هذا النوع من الاشتراكات غير فعال' 
	
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Renew' ) 
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @NewSubscriptionTypeID IS NULL 
			BEGIN

				SET @ErrorMessage = 'New subscription type is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك الجديد غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@ClaimedAmount,0) <= 0
			BEGIN

				SET @ErrorMessage = 'Amount required for the upgrade is zero or NOT specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المطلوب للترقية هو صفر او غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @StartDate IS NULL OR @EndDate IS NULL
			BEGIN

				SET @ErrorMessage = 'Start or end date for renew subscription is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء او انتهاء تجديد الاشتراك غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @Price_JPS = SUM(Amount)
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID		= @ID
			  AND referencetablename		= 'GymSubscriptionJournals'
			  AND ReferenceTableRecordID	= @ID

			IF @Price_JPS <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Total amount in the payment schedule does not equal the amount after calculating the tax'

				IF @LanguageID = 2
					SET @ErrorMessage = 'مجموع المبلغ في جدولة الدفع لا يساوي المبلغ بع احتساب الضريبة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Cancel'
		BEGIN
	
			IF @SubscriptionStatusID NOT IN  ( 'Active' , 'Renew' , 'Freeze' ) 
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF	@SuggestedReturnAmount	< 0
			OR	@ReturnAmount			< 0
			BEGIN

				SET @ErrorMessage = 'The amount returned to the customer is less than zero'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المرتجع للعميل اقل من صفر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		
		ELSE IF @JournalTypeID = 'FDSales'
		BEGIN
			
			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			IF @FreezingPackageID IS NULL
			BEGIN

				SET @ErrorMessage = 'Freezing package is empty please fill it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حزمة التجميد فارغة يرجى تحديد حزمة التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @Active_New = ISNULL(Active,0)
				FROM GymFreezingPackages
			WHERE ID = @FreezingPackageID

			IF @Active_New = 0
			BEGIN

				SET @ErrorMessage = 'Freezing package should be active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يجب أن تكون حزمة التجميد فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE FreezingPackageID				= @FreezingPackageID
			  AND GymSubscriptionID				= @GymSubscriptionID
			  AND CustID						= @CustID
			  AND TransStatusID					= 'Active'
			  AND ISNULL(RemainingFreezeDays,0)	> 0

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There is a freezing packages active for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك حزم تجميد نشطة لهذا العميل'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		UPDATE GymSubscriptionJournals
			SET JournalsStatusID = 'Requested'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة يجب ان تكون جلب' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymSubscriptionJournal_Validate
CREATE PROCEDURE [dbo].[GymSubscriptionJournal_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @JournalsStatusID				VARCHAR(50)
	DECLARE	@JournalTypeID					VARCHAR(250)			DECLARE @GymSubscriptionID				INT
	DECLARE @JournalDate					DATETIME				DECLARE @SubscriptionTypeID				INT
	DECLARE	@NewSubscriptionTypeID			INT						
	DECLARE @StartDate						DATE					DECLARE @EndDate						DATE
	DECLARE @ReturnAmount					DECIMAL(18,6)			DECLARE @SuggestedReturnAmount			DECIMAL(18,6)
	DECLARE @FreezeFromDate					DATE					DECLARE @FreezeToDate					DATE
	DECLARE @FreezingPackageID				INT
	DECLARE @LogTypeID						VARCHAR(50)				DECLARE @GymSubscriptionFreezingPackageTransID	INT
	DECLARE @CustID							INT						DECLARE @ToCustID						INT

	DECLARE @SubscriptionStatusID			VARCHAR(50)
	DECLARE @EndDate_Sub					DATE					DECLARE @StartDate_Sub					DATE
	DECLARE @TotalFreezeDays				INT						DECLARE @CountOfFreeze					INT
	DECLARE @NumberOfFreezingDays			INT						DECLARE @SubscriptionReceiptAmount		DECIMAL(18,6)
	DECLARE @LastRevenueRecognition			DATE					DECLARE @LastFreezeToDate				DATE
	DECLARE @LastFreezeFromDate				DATE
	
	DECLARE @Remaining						DECIMAL(18,6)
	DECLARE @Price_JPS						DECIMAL(18,6)			DECLARE @NetTotalAfterTax				DECIMAL(18,6)
	DECLARE @ClaimedAmount					DECIMAL(18,6)

	DECLARE @GracePeriodToFreeze			INT						DECLARE @MaxCountOfFreezing				INT
	DECLARE @MaxFreezingPeriod				INT						DECLARE @MinFreezingPeriod				INT
	DECLARE @GracePeriodToUpgrade			INT						DECLARE @GracePeriodToCancel			INT

	DECLARE @Active							BIT						DECLARE @MaxCountOfTransfer				INT
	DECLARE @AllowTransfer					BIT						DECLARE @GracePeriodToRenew				INT

	DECLARE @FreezeFromDate_Log				DATE					DECLARE @FreezeToDate_Log				DATE
	DECLARE @SubscriptionActionID			VARCHAR(50)

	DECLARE @TransCount						INT						DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@JournalsStatusID			= JournalsStatusID,
			@JournalTypeID				= JournalTypeID				, @GymSubscriptionID	= GymSubscriptionID		,
			@JournalDate				= JournalDate				, @SubscriptionTypeID	= SubscriptionTypeID	,
			@NewSubscriptionTypeID		= NewSubscriptionTypeID		, @ReturnAmount			= ReturnAmount			,
			@StartDate					= StartDate					, @FreezeFromDate		= FreezeFromDate		, 
			@FreezeToDate				= FreezeToDate				, @FreezingPackageID	= FreezingPackageID		,
			@CustID						= CustID					, 
			@ToCustID					= ToCustID					, @NetTotalAfterTax		= NetTotalAfterTax		,
			@ClaimedAmount				= ClaimedAmount				, @EndDate				= EndDate				,
			@SuggestedReturnAmount		= SuggestedReturnAmount
		FROM GymSubscriptionJournals
	WHERE ID = @ID

	SELECT	@SubscriptionStatusID		= SubscriptionStatusID				,
			@EndDate_Sub				= ISNULL(ExtendedEndDate,EndDate)	, 
			@StartDate_Sub				= StartDate							,
			@SubscriptionReceiptAmount	= Settled							,
			@TotalFreezeDays			= TotalFreezeDays					,
			@CountOfFreeze				= CountOfFreeze						,
			@LastRevenueRecognition		= LastRevenueRecognition			,
			@LastFreezeFromDate			= LastFreezeFromDate				,
			@LastFreezeToDate			= LastFreezeToDate
		FROM GymSubscription
	WHERE ID = @GymSubscriptionID

	SELECT	@GracePeriodToUpgrade	= GracePeriodToUpgrade	, @GracePeriodToCancel	= GracePeriodToCancel	,
		   @MaxCountOfTransfer		= MaxCountOfTransfer	,
		   @AllowTransfer			= AllowTransfer			, @GracePeriodToRenew	= GracePeriodToRenew
		FROM GymSubscriptionTypes
	WHERE ID = @SubscriptionTypeID

	SELECT @Active = Active
		FROM GymSubscriptionTypes
	WHERE ID = @NewSubscriptionTypeID

	IF @JournalsStatusID = 'Requested'
	BEGIN
	
		IF @JournalTypeID = 'Freeze'
		BEGIN
		
			IF @FreezingPackageID IS NULL
			BEGIN

				SET @ErrorMessage = 'Freezing package is empty please fill it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حزمة التجميد فارغة يرجى تحديد حزمة التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SELECT	@TotalFreezeDays		= ISNULL(TotalFreezingDays,0)	,
					@CountOfFreeze			= ISNULL(CountOfFreeze,0)
				FROM GymSubscriptionFreezingPackages
			WHERE GymSubscriptionID		= @GymSubscriptionID
			  AND CustID				= @CustID
			  AND FreezingPackageID		= @FreezingPackageID
			  AND TransStatusID			= 'Active'
			  AND RemainingFreezeDays	> 0

			SELECT @GracePeriodToFreeze	= PeriodValue			, @MaxCountOfFreezing	= MaxCountOfFreezing	,
				   @MaxFreezingPeriod	= MaxFreezingPeriod		, @MinFreezingPeriod	= MinFreezingPeriod
				FROM GymFreezingPackages
			WHERE ID = @FreezingPackageID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(TR.ID)
				FROM GymTrainingRegistrations			TR
				INNER JOIN GymTrainingProgrammes		TP	ON TP.ID					= TR.TrainingProgrammeID
				INNER JOIN GymTrainingProgrammeSchedule	TPS	ON TPS.TrainingProgrammeID	= TR.TrainingProgrammeID
			WHERE CustID						= @CustID
			  AND TrainingRegistrationStatusID	= 'Active'
			  AND ProgrammeStatusID				IN ( 'Approved' , 'Started' )
			  AND CONVERT(DATE,TPS.SessionDate)	BETWEEN CONVERT(DATE,@FreezeFromDate) AND CONVERT(DATE,@FreezeToDate)

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'This customer has a personal training, please review the personal training'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هذا العميل لديه تدريب شخصي، يرجى مراجعة التدريبات الشخصية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @GracePeriodToFreeze IS NULL
			BEGIN

				SET @ErrorMessage = 'Grace period to freeze is zero or not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'فترة السماح للتجميد هي صفر أو غير محددة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @MinFreezingPeriod IS NULL
			BEGIN

				SET @ErrorMessage = 'Minimum freezing period is zero or not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'أقل فترة للتجميد هي صفر غير محددة' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @MaxFreezingPeriod IS NULL
			BEGIN

				SET @ErrorMessage = 'Maximum freezing period is zero or not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'أكبر فترة للتجميد هي صفر غير محددة' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @MaxCountOfFreezing IS NULL
			BEGIN
			
				SET @ErrorMessage = 'Maximum count to freeze is zero or not specified'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'أقصى عدد مرات للتجميد هو صفر او غير محدد' 
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			SET @NumberOfFreezingDays = @TotalFreezeDays + DATEDIFF ( DAY , @FreezeFromDate , @FreezeToDate )

			IF @NumberOfFreezingDays > @GracePeriodToFreeze
			BEGIN

				SET @ErrorMessage = 'Number of specified freezing days in addition to the number of previous freezing days exceeds the permissible limit of freezing days for this subscription'

				IF @LanguageID = 2
					SET @ErrorMessage = 'عدد ايام التجميد المحددة بالاضافة الى عدد ايام التجميد السابقة تتجاوز الحد المسموح به لايام التجميد لهذا الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @CountOfFreeze = @MaxCountOfFreezing
			BEGIN

				SET @ErrorMessage = 'Number of permitted freezes has expired'

				IF @LanguageID = 2
					SET @ErrorMessage = 'انتهت عدد مرات التجميد المسموح بها' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @CountOfFreeze < @MaxCountOfFreezing
			BEGIN

				IF	@MinFreezingPeriod > DATEDIFF(DAY,@FreezeFromDate,@FreezeToDate) + 1
				AND @MinFreezingPeriod > @GracePeriodToFreeze - @TotalFreezeDays
				BEGIN

					SET @ErrorMessage = 'Freeze period specified is less than the minimum freeze period for this subscription'

					IF @LanguageID = 2
						SET @ErrorMessage = 'فترة التجميد المحددة هي أقل من أقل فترة تجميد لهذا الاشتراك' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				ELSE IF @MaxFreezingPeriod < DATEDIFF(DAY,@FreezeFromDate,@FreezeToDate)
				BEGIN

					SET @ErrorMessage = 'Freeze period specified is more than the maximum freeze period for this subscription'

					IF @LanguageID = 2
						SET @ErrorMessage = 'فترة التجميد المحددة هي أكبر من أكبر فترة تجميد لهذا الاشتراك' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
		
			IF CONVERT ( DATE , @JournalDate ) <> CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Journal date not equal today date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة لا يساوي تاريخ اليوم' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @LastRevenueRecognition IS NOT NULL
			BEGIN

				IF @LastFreezeToDate IS NOT NULL
				BEGIN

					IF CONVERT(DATE, @LastRevenueRecognition) < CONVERT(DATE, @LastFreezeToDate)
					AND DATEDIFF(DAY, CONVERT(DATE, @LastFreezeToDate), CONVERT(DATE, @FreezeFromDate)) > 1
					BEGIN
				
						SET @ErrorMessage = 'There is no revenue for this subscription, revenue from the subscription should be realized before the freezing process'

						IF @LanguageID = 2
							SET @ErrorMessage = 'لا يوجد تحقيق ارباح لهذا الاشتراك لا بد من تحقيق ارباح الاشتراك قبل عملية التجميد' 

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

			END

			IF @LastRevenueRecognition IS NULL
			BEGIN

				IF @LastFreezeToDate IS NOT NULL
				BEGIN

					SET @ErrorMessage = 'There is no revenue for this subscription, revenue from the subscription should be realized before the freezing process'

					IF @LanguageID = 2
						SET @ErrorMessage = 'لا يوجد تحقيق ارباح لهذا الاشتراك لا بد من تحقيق ارباح الاشتراك قبل عملية التجميد' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			SELECT	@SubscriptionActionID	= SubscriptionActionID	,
					@FreezeToDate_Log		= FreezeToDate
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID = @GymSubscriptionID
			  AND ID				= ( SELECT MAX ( ID )
											FROM GymSubscriptionLogs
										WHERE GymSubscriptionID = @GymSubscriptionID )

			IF	@SubscriptionActionID			= 'Freezed'
			AND CONVERT(DATE,@FreezeToDate_Log)	> CONVERT(DATE,@FreezeFromDate)
			BEGIN

				SET @ErrorMessage = 'Last transaction for this subscription was freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'الحركة الأخيرة لهذا الاشتراك هي التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @FreezeFromDate IS NULL OR @FreezeToDate IS NULL
			BEGIN

				SET @ErrorMessage = 'Freeze period start or end date is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'فترة التجميد تاريخ البداية او النهاية غير محدد ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @FreezeFromDate ) < CONVERT ( DATE , @StartDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Start freeze date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء التجميد قبل تاريخ بدء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) < CONVERT ( DATE , @StartDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Journal date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة قبل تاريخ بدء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , @EndDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Journal date is after end subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة بعد تاريخ انتهاء الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , @FreezeFromDate )
			BEGIN

				SET @ErrorMessage = 'Journal date after the date of the start of freezing the subscription'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة بعد تاريخ بدأ تجميد الاشتراك' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @FreezeFromDate ) < CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Start freeze date is before start subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء التجميد قبل تاريخ اليوم، يرجى التأكد من تاريخ بدأ التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @LastRevenueRecognition IS NOT NULL
			BEGIN

				IF @LastRevenueRecognition BETWEEN @FreezeFromDate AND @FreezeToDate
				BEGIN

					SET @ErrorMessage = 'There are revenue transactions during the required freezing period, please check freeze from date and freeze to date'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هناك حركات تحقيق ارباح خلال فترة التجميد المطلوبة، يرجى التأكد من تاريخ بداية وانتهاء التجميد' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			
			IF @FreezingPackageID NOT IN ( SELECT FreezingPackageID 
												FROM GymSubscriptionFreezingPackages 
											WHERE CustID			= @CustID 
											  AND GymSubscriptionID = @GymSubscriptionID 
											  AND TransStatusID		= 'Active' )
			BEGIN

				SET @ErrorMessage = 'Please choose the correct type of freezing for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يرجى اختيار نوع التجميد الصحيح التابع لهذا العميل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE CustID				= @CustID
			  AND FreezingPackageID		= @FreezingPackageID
			  AND GymSubscriptionID		= @GymSubscriptionID
			  AND TransStatusID			= 'Active'
			  AND RemainingFreezeDays	> 0

			IF ISNULL(@TransCount,0) = 0
			BEGIN

				SET @ErrorMessage = 'There are no freezing packages active for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لا توجد حزم تجميد نشطة لهذا العميل' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Unfreeze'
		BEGIN
		
			IF CONVERT ( DATE , @JournalDate ) < CONVERT ( DATE , @LastFreezeFromDate	)
			OR CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , @LastFreezeToDate		)
			BEGIN

				SET @ErrorMessage = 'Journal date not between date of the freeze start and date the freeze ends'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ حركة الغاء التجميد ليس بين تاريخ بدأ التجميد ونهايته'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) <> CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Journal date not equal today date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة لا يساوي تاريخ اليوم' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @SubscriptionStatusID <> 'Freezed'
			BEGIN

				SET @ErrorMessage = 'Subscription status is not freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير مجمدة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END 

			SELECT @SubscriptionActionID = SubscriptionActionID
				FROM GymSubscriptionLogs
			WHERE GymSubscriptionID = @GymSubscriptionID
			  AND ID				= ( SELECT MAX ( ID )
											FROM GymSubscriptionLogs
										WHERE GymSubscriptionID = @GymSubscriptionID )

			IF @SubscriptionActionID <> 'Freezed'
			BEGIN

				SET @ErrorMessage = 'Last transaction for this subscription was not freezed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لم تكن المعاملة الأخيرة لهذا الاشتراك هي التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Renew'
		BEGIN

			IF CONVERT ( DATE , @JournalDate ) <> CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Journal date not equal today date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة لا يساوي تاريخ اليوم' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			--IF CONVERT ( DATE , @JournalDate ) < CONVERT ( DATE , @EndDate_Sub )
			--BEGIN

			--	SET @ErrorMessage = 'Journal date less than end date subscription'

			--	IF @LanguageID = 2
			--		SET @ErrorMessage = 'تاريخ الحركة اقل من تاريخ نهاية تاريخ الاشتراك' 

			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN

			--END 

			--IF @Active <> 1 
			--BEGIN

			--	SET @ErrorMessage = 'This subscription type is not active'

			--	IF @LanguageID = 2
			--		SET @ErrorMessage = 'هذا النوع من الاشتراكات غير فعال' 

			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN

			--END
			
			IF @NewSubscriptionTypeID NOT IN (	SELECT NewSubscriptionTypeID 
													FROM GymSubscriptionTypeRenew 
														WHERE SubscriptionTypeID = @SubscriptionTypeID )
			BEGIN

				SET @ErrorMessage = 'This subscription type is not in new subscription types '

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك هذا ليس في أنواع الاشتراكات الجديدة' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @GracePeriodToRenew IS NULL
			BEGIN

				SET @ErrorMessage = 'Grace period to renew is zero or not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'فترة السماح للتجديد هي صفر أو لم يتم تحديدها' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT ( DATE , @JournalDate ) > DATEADD ( DAY , @GracePeriodToRenew , CONVERT ( DATE , @EndDate_Sub ) )
			BEGIN

				SET @ErrorMessage = 'Grace period to renew has expired'

				IF @LanguageID = 2
					SET @ErrorMessage = 'انتهت فترة السماح للتجديد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			--IF CONVERT (DATE , @StartDate ) <= CONVERT ( DATE , @EndDate_Sub )
			--BEGIN

			--	SET @ErrorMessage = 'There is an active subscription during the specified renewal period'

			--	IF @LanguageID = 2
			--		SET @ErrorMessage = 'يوجد اشتراك فعال خلال فترة التجديد المحدده' 

			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN

			--END
			
			SELECT @Remaining = SUM(Remaining)
				FROM GymSubscriptionPaymentSchedule
			WHERE GymSubscriptionID = @GymSubscriptionID

			IF ISNULL(@Remaining,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are unpaid payments in the current subscription'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك دفعات لم يتم تسدديدها في الاشتراك الحالي' 
	
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Closed' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			IF @NewSubscriptionTypeID IS NULL 
			BEGIN

				SET @ErrorMessage = 'New subscription type is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك الجديد غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @NewSubscriptionTypeID NOT IN (	SELECT NewSubscriptionTypeID
													FROM GymSubscriptionTypeRenew
												WHERE SubscriptionTypeID = @SubscriptionTypeID )
			BEGIN

				SET @ErrorMessage = 'This new subscription type does not allow to renew, please check subscription types'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لا يسمح نوع الاشتراك الجديد هذا بالتجديد ، يرجى التحقق من أنواع الاشتراك'

				--RAISERROR(@ErrorMessage , 18 , 1)
				--RETURN

			END

			--IF @StartDate IS NULL OR @EndDate IS NULL
			--BEGIN

			--	SET @ErrorMessage = 'Start or end date for renew subscription is not specified'

			--	IF @LanguageID = 2
			--		SET @ErrorMessage = 'تاريخ بدء او انتهاء تجديد الاشتراك غير محدد'

			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN

			--END

			SELECT @Price_JPS = SUM(Amount)
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID					= @ID
			  AND SubscriptionPaymentScheduleStatusID	= 'Active'

			IF @Price_JPS <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Total amount in the payment schedule does not equal the amount after calculating the tax'

				IF @LanguageID = 2
					SET @ErrorMessage = 'مجموع المبلغ في جدولة الدفع لا يساوي المبلغ بع احتساب الضريبة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Transfer'
		BEGIN

			IF @AllowTransfer <> 1
			BEGIN

				SET @ErrorMessage = 'This subscription type does not allow transfer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك هذا لا يسمح بالنقل'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AllowTransfer = 1
			BEGIN

				IF @CustID = @ToCustID
				BEGIN

					SET @ErrorMessage = 'Customer to whom the subscription will be transferred is the same as the subscribed customer'

					IF @LanguageID = 2
						SET @ErrorMessage = 'العميل الذي سيتم تحويل الاشتراك له هو نفس العميل المشترك'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				IF @MaxCountOfTransfer IS NULL
				BEGIN

					SET @ErrorMessage = 'Max count of transfer is not defined please check subscription types'

					IF @LanguageID = 2
						SET @ErrorMessage = 'الحد الأقصى لعدد التحويل غير معرف' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				ELSE IF @MaxCountOfTransfer <> 0
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = ISNULL ( COUNT ( ID ) , 0 ) 
						FROM GymSubscriptionLogs
					WHERE SubscriptionActionID = 'Transferred'
					  AND GymSubscriptionID = @GymSubscriptionID

					IF @TransCount >= @MaxCountOfTransfer
					BEGIN

						SET @ErrorMessage = 'Number of permitted transfers has expired'

						IF @LanguageID = 2
							SET @ErrorMessage = 'انتهت عدد مرات التحويل المسموح بها' 

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

				SET @TransCount = 0

				SELECT @TransCount = COUNT ( ID )
					FROM GymSubscription
				WHERE CustID							= @ToCustID
				  AND ISNULL(ExtendedEndDate, EndDate)	> @JournalDate
				  AND SubscriptionStatusID				= 'Active'

				IF @TransCount > 0
				BEGIN

					SET @ErrorMessage = 'Customer to whom the subscription will be transferred has an active subscription at the moment'

					IF @LanguageID = 2
						SET @ErrorMessage = 'العميل الذي سيتم تحويل الاشتراك إليه لديه اشتراك فعال في الوقت الحالي' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT @SubscriptionActionID = SubscriptionActionID
					FROM GymSubscriptionLogs
				WHERE ID = ( SELECT MAX ( ID )
								FROM GymSubscriptionLogs
							 WHERE GymSubscriptionID = @GymSubscriptionID )

				IF @SubscriptionActionID = 'Transferred'
				BEGIN

					SET @ErrorMessage = 'This subscription has already transferred to another customer'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هذا الاشتراك تم نقله من قبل لعميل اخر' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(TR.ID)
				FROM GymTrainingRegistrations TR
				INNER JOIN GymTrainingProgrammes TP ON TP.ID = TR.TrainingProgrammeID
			WHERE CustID						= @CustID
			  AND TrainingRegistrationStatusID	= 'Active'
			  AND ProgrammeStatusID				IN ( 'Approved' , 'Started' )

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'This customer has a personal training, please review the personal training'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'هذا العميل لديه تدريب شخصي، يرجى مراجعة التدريبات الشخصية' 
		
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Renew' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			IF @ToCustID IS NULL
			BEGIN

				SET @ErrorMessage = 'customer to whom the subscription will be transferred has not been specified or is not existe'

				IF @LanguageID = 2
					SET @ErrorMessage = 'العميل الذي سيتم تحويل الاشتراك له لم يتم تحديده او غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@ClaimedAmount,0) = 0
			BEGIN

				SET @ErrorMessage = 'Claimed amount is zero or null'

				IF @LanguageID = 2
					SET @ErrorMessage = 'رسوم التحويل هي صفر او غير موجودة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Upgrade'
		BEGIN

			IF CONVERT ( DATE , @JournalDate ) <> CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Journal date not equal today date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة لا يساوي تاريخ اليوم' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @Active <> 1 
			BEGIN

				SET @ErrorMessage = 'The new subscription type is not active, please check new subscription type'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك الجديد المحدد غير فعال، يرجى التأكد من نوع الاشتراك الجديد المحدد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @GracePeriodToUpgrade IS NULL
			BEGIN

				SET @ErrorMessage = 'Grace period to upgrade for this subscription is not limited or zero'

				IF @LanguageID = 2
					SET @ErrorMessage = 'فترة السماح لترقية هذا الاشتراك غير محددة او صفر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @GracePeriodToUpgrade < DATEDIFF ( DAY , @StartDate_Sub , @JournalDate )
			BEGIN

				SET @ErrorMessage = 'Grace period to upgrade for this subscription is done'

				IF @LanguageID = 2
					SET @ErrorMessage = 'فترة السماح لترقية هذا الاشتراك قد انتهت'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @NewSubscriptionTypeID NOT IN (	SELECT NewSubscriptionTypeID
													FROM GymSubscriptionTypeUpgrade
												WHERE SubscriptionTypeID = @SubscriptionTypeID )
			BEGIN

				SET @ErrorMessage = 'This subscription cannot be upgraded to the chosen new subscription type'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لا يمكن ترقية هذا الاشتراك لنوع الاشتراك الجديد الذي تم اختياره لانه ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT(DATE,@StartDate_Sub) < CONVERT(DATE,@JournalDate)
			AND ( @LastRevenueRecognition IS NULL
			   OR @LastRevenueRecognition <> CONVERT(DATE,@JournalDate) )
			BEGIN

				SET @ErrorMessage = 'There is no revenue for this subscription, revenue from the subscription should be realized before the upgrade process'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لا يوجد تحقيق ارباح لهذا الاشتراك لا بد من تحقيق ارباح الاشتراك قبل عملية الترقية' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @Active <> 1 
			BEGIN

				SET @ErrorMessage = 'This subscription type is not active'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'هذا النوع من الاشتراكات غير فعال' 
	
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN ( 'Active' , 'Renew' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @NewSubscriptionTypeID IS NULL 
			BEGIN

				SET @ErrorMessage = 'New subscription type is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاشتراك الجديد غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF ISNULL(@ClaimedAmount,0) <= 0
			BEGIN

				SET @ErrorMessage = 'Amount required for the upgrade is zero or NOT specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المطلوب للترقية هو صفر او غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @StartDate IS NULL OR @EndDate IS NULL
			BEGIN

				SET @ErrorMessage = 'Start or end date for renew subscription is not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بدء او انتهاء تجديد الاشتراك غير محدد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @Price_JPS = SUM(Amount)
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE SubscriptionJournalID		= @ID
			  AND referencetablename		= 'GymSubscriptionJournals'
			  AND ReferenceTableRecordID	= @ID

			IF @Price_JPS <> @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Total amount in the payment schedule does not equal the amount after calculating the tax'

				IF @LanguageID = 2
					SET @ErrorMessage = 'مجموع المبلغ في جدولة الدفع لا يساوي المبلغ بع احتساب الضريبة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Cancel'
		BEGIN

			IF CONVERT ( DATE , @JournalDate ) <> CONVERT ( DATE , GETDATE() )
			BEGIN

				SET @ErrorMessage = 'Journal date not equal today date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة لا يساوي تاريخ اليوم' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @GracePeriodToCancel IS NULL
			BEGIN 

				SET @ErrorMessage = 'Grace period to cancel is zero or not specified'

				IF @LanguageID = 2
					SET @ErrorMessage = 'الفترة المسموح بها للالغاء هي صفر او غير محددة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @GracePeriodToCancel >= 0
			BEGIN

				IF CONVERT ( DATE , @JournalDate ) > CONVERT ( DATE , DATEADD (DAY , @GracePeriodToCancel , @StartDate_Sub ) )
				BEGIN

					SET @ErrorMessage = 'Grace period to cancel subscription is expired'

					IF @LanguageID = 2
						SET @ErrorMessage = 'انتهت فترة السماح لإلغاء الاشتراك'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			IF @ReturnAmount > 0
			BEGIN

				IF @ReturnAmount > @SubscriptionReceiptAmount
				BEGIN

					SET @ErrorMessage = 'Return amount to the customer is higher than the amount received from the customer'

					IF @LanguageID = 2
						SET @ErrorMessage = 'المبلغ الذي سيتم ارجاعه للعميل هو أعلى من المبلغ الذي تم استلامه من العميل'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			--IF CONVERT(DATE,@JournalDate) NOT BETWEEN CONVERT(DATE , @StartDate_Sub ) AND CONVERT(DATE , @EndDate_Sub )
			--BEGIN

			--	SET @ErrorMessage = 'Journal date should be between start and end subscription date'

			--	IF @LanguageID = 2
			--		SET @ErrorMessage = 'يجب أن يكون تاريخ الحركة بين تاريخ بدء الاشتراك وانتهائه'

			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN

			--END

			IF CONVERT(DATE,@JournalDate) > CONVERT(DATE , @EndDate_Sub )
			BEGIN

				SET @ErrorMessage = 'Journal date should be after end subscription date'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يجب أن يكون تاريخ الحركة قبل تاريخ انتهاء الاشتراك'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @SubscriptionStatusID NOT IN  ( 'Active' , 'Renew' , 'Freeze' ) 
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF	@SuggestedReturnAmount	< 0
			OR	@ReturnAmount			< 0
			BEGIN

				SET @ErrorMessage = 'The amount returned to the customer is less than zero'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المرتجع للعميل اقل من صفر'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
	
		END
		
		ELSE IF @JournalTypeID = 'FDSales'
		BEGIN
			
			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
		
			END

			IF @FreezingPackageID IS NULL
			BEGIN

				SET @ErrorMessage = 'Freezing package is empty please fill it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حزمة التجميد فارغة يرجى تحديد حزمة التجميد' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SELECT @Active = ISNULL(Active,0)
				FROM GymFreezingPackages
			WHERE ID = @FreezingPackageID

			IF @Active = 0
			BEGIN

				SET @ErrorMessage = 'Freezing package should be active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يجب أن تكون حزمة التجميد فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionJournalPaymentSchedule
			WHERE ID		= @ID
			  AND Remaining > 0

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are transaction payment schedule more than zero'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد حركات جدولة دفع غير مدفوعة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymSubscriptionFreezingPackages
			WHERE FreezingPackageID				= @FreezingPackageID
			  AND GymSubscriptionID				= @GymSubscriptionID
			  AND CustID						= @CustID
			  AND TransStatusID					= 'Active'
			  AND ISNULL(RemainingFreezeDays,0)	> 0

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There is a freezing packages active for this customer'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك حزم تجميد نشطة لهذا العميل'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Gift'
		BEGIN

			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @JournalTypeID = 'Punishment'
		BEGIN

			IF @SubscriptionStatusID NOT IN ( 'Active' )
			BEGIN

				SET @ErrorMessage = 'Subscription status is not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة الاشتراك غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymSubscriptionJournalPaymentSchedule_Create

CREATE PROCEDURE [dbo].[GymSubscriptionJournalPaymentSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN	
	
	DECLARE @SubscriptionJournalID		INT

	DECLARE @Seq						INT					DECLARE @Seq_New					INT
	DECLARE @FromDate					DATE				DECLARE @ToDate						DATE
	DECLARE @FromDate_New				DATE				DECLARE @Amount						DECIMAL(18,6)
	DECLARE @Settled					DECIMAL(18,6)		DECLARE @Remaining					DECIMAL(18,6)
	
	DECLARE @CurrencyID					VARCHAR(4)			DECLARE @ExchangeRate				DECIMAL(18,6)
	DECLARE @MainCurrencyID				VARCHAR(4)			
	
	DECLARE @MainCurrencyAmount			DECIMAL(18,6)
	DECLARE @MainCurrencyRemaining		DECIMAL(18,6)
	DECLARE @MainCurrencySettled		DECIMAL(18,6)

	DECLARE @FromDate_PS				DATETIME			DECLARE @ToDate_PS					DATETIME

	DECLARE @JournalDate				DATETIME			DECLARE @EndDate					DATETIME
	DECLARE @StartDate					DATETIME

	DECLARE @CountSeq					INT					DECLARE @CountID					INT

	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@SubscriptionJournalID	= SubscriptionJournalID			,
			@Seq					= Seq							,
			@FromDate				= CONVERT ( DATE , FromDate )	,
			@ToDate					= CONVERT ( DATE , ToDate )		,
			@Amount					= Amount						,
			@Settled				= Settled						,
			@Remaining				= Remaining						,
			@CurrencyID				= CurrencyID					,
			@MainCurrencyID			= MainCurrencyID				
		FROM GymSubscriptionJournalPaymentSchedule
	WHERE ID = @ID

	SELECT	@JournalDate	= JournalDate	,
			@EndDate		= EndDate		,
			@StartDate		= StartDate
		FROM GymSubscriptionJournals
	WHERE ID = @SubscriptionJournalID

	IF @CurrencyID IS NULL
	BEGIN

		SET @ErrorMessage = ' Currency is not defined ' 
				
		IF @LanguageID = 2
			SET @ErrorMessage = ' لاتوجد عملة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--- (VALIDATION 4 ): CHECK IF THE MAIN CUREENCY IS NULL
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @MainCurrencyID IS NULL
	BEGIN

		SET @ErrorMessage = ' Main currency is not defined ' 
				
		IF @LanguageID = 2
			SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--- (VALIDATION 5 ): CHECK IF THE EXCHANGE RATE IS NULL
	SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @JournalDate)

	IF ISNULL(@ExchangeRate , 0) = 0
	BEGIN

		SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
		IF @LanguageID = 2
			SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @Seq IS NULL
	BEGIN

		SELECT @Seq = MAX(ISNULL(Seq, 0)) + 1
			FROM GymSubscriptionJournalPaymentSchedule
	WHERE SubscriptionJournalID = @SubscriptionJournalID

		UPDATE GymSubscriptionJournalPaymentSchedule
			SET Seq = @Seq
		WHERE ID = @ID

	END

	IF @FromDate > @ToDate
	BEGIN

		SET @ErrorMessage = 'There is are overlap in the payment scheduling date'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @ToDate > CONVERT ( DATE , @EndDate )	
	BEGIN

		SET @ErrorMessage = 'There is a payment schedule that expires after the subscription ends'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد جدولة دفع تنتهي بعد انتهاء الاشتراك'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @FromDate < CONVERT ( DATE , @StartDate )
	BEGIN

		SET @ErrorMessage = 'There is a payment scheduling that begins before the start of the subscription'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد جدولة دفع تبدأ قبل بدأ الاشتراك'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @Seq_New = @Seq + 1

	SELECT @FromDate_New = ISNULL( FromDate , NULL )
		FROM GymSubscriptionJournalPaymentSchedule
	WHERE SubscriptionJournalID = @SubscriptionJournalID
	  AND Seq				= @Seq_New

	IF @FromDate_New	IS NOT NULL
	AND @ToDate			>= @FromDate_New
	BEGIN

		SET @ErrorMessage = 'There are an overlap in the payment scheduling date'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF	@FromDate_New	IS NOT NULL
	AND @FromDate_New	<> DATEADD ( DAY , 1 , @ToDate ) 	
	BEGIN

		SET @ErrorMessage = 'There are an overlap in the payment scheduling date'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @MainCurrencyAmount		= @Amount		* @ExchangeRate
	SET	@MainCurrencyRemaining	= @Remaining	* @ExchangeRate	
	SET	@MainCurrencySettled	= @Settled		* @ExchangeRate	
	
	SET @Amount					= DBO.Currency_GetRoundedValue(@Amount					, @MainCurrencyID, -1)
	SET @Remaining				= DBO.Currency_GetRoundedValue(@Remaining				, @MainCurrencyID, -1)

	SET @MainCurrencyAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyAmount		, @MainCurrencyID, -1)
	SET @MainCurrencyRemaining	= DBO.Currency_GetRoundedValue(@MainCurrencyRemaining	, @MainCurrencyID, -1)
	SET @MainCurrencySettled	= DBO.Currency_GetRoundedValue(@MainCurrencySettled		, @MainCurrencyID, -1)

	UPDATE GymSubscriptionJournalPaymentSchedule
		SET MainCurrencyAmount		= @MainCurrencyAmount		,
			MainCurrencyRemaining	= @MainCurrencyRemaining	,
			MainCurrencySettled		= @MainCurrencySettled		,
			Amount					= @Amount					,
			Remaining				= @Remaining
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GymSubscriptionJournals_Reject
-- =============================================
-- Author:		<Abu Alhijaa,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymSubscriptionJournals_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @JournalsStatusID	VARCHAR(50)
	
	DECLARE @ErrorMessage			VARCHAR(255)

	SELECT @JournalsStatusID = JournalsStatusID
		FROM GymSubscriptionJournals
	WHERE ID = @ID

	IF @JournalsStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		UPDATE GymSubscriptionJournals
			SET JournalsStatusID = 'Rejected'
		WHERE ID = @ID

	END
	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Fetched or Created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب او منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymSubscriptionPaymentSchedule_Create


CREATE PROCEDURE [dbo].[GymSubscriptionPaymentSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN	
	
	DECLARE @GymSubscriptionID	INT

	DECLARE @Seq						INT					DECLARE @Seq_New					INT
	DECLARE @FromDate					DATE				DECLARE @ToDate						DATE
	DECLARE @FromDate_New				DATE				DECLARE @Amount						DECIMAL(18,6)
	DECLARE @Settled					DECIMAL(18,6)		DECLARE @Remaining					DECIMAL(18,6)
	
	DECLARE @CurrencyID					VARCHAR(4)			DECLARE @ExchangeRate				DECIMAL(18,6)
	DECLARE @MainCurrencyID				VARCHAR(4)			
	
	DECLARE @MainCurrencyAmount			DECIMAL(18,6)
	DECLARE @MainCurrencyRemaining		DECIMAL(18,6)
	DECLARE @MainCurrencySettled		DECIMAL(18,6)

	DECLARE @FromDate_PS				DATETIME			DECLARE @ToDate_PS					DATETIME

	DECLARE @SubscriptionDate			DATETIME			DECLARE @StartDate					DATETIME
	DECLARE @EndDate					DATETIME

	DECLARE @CountSeq					INT					DECLARE @CountID					INT

	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@GymSubscriptionID	= GymSubscriptionID				,
			@Seq				= Seq							,
			@FromDate			= CONVERT ( DATE , FromDate )	,
			@ToDate				= CONVERT ( DATE , ToDate )		,
			@Amount				= Amount						,
			@Settled			= Settled						,
			@Remaining			= Remaining						,
			@CurrencyID			= CurrencyID					,
			@MainCurrencyID		= MainCurrencyID				
		FROM GymSubscriptionPaymentSchedule
	WHERE ID = @ID

	SELECT  @SubscriptionDate	= SubscriptionDate					,
			@StartDate			= StartDate							,
			@EndDate			= ISNULL(ExtendedEndDate,EndDate)
		FROM GymSubscription
	WHERE ID = @GymSubscriptionID

	IF @CurrencyID IS NULL
	BEGIN

		SET @ErrorMessage = ' Currency is not defined ' 
				
		IF @LanguageID = 2
			SET @ErrorMessage = ' لاتوجد عملة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--- (VALIDATION 4 ): CHECK IF THE MAIN CUREENCY IS NULL
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @MainCurrencyID IS NULL
	BEGIN

		SET @ErrorMessage = ' Main currency is not defined ' 
				
		IF @LanguageID = 2
			SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--- (VALIDATION 5 ): CHECK IF THE EXCHANGE RATE IS NULL
	SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @SubscriptionDate)

	IF ISNULL(@ExchangeRate , 0) = 0
	BEGIN

		SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
		IF @LanguageID = 2
			SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @Seq IS NULL
	BEGIN

		SELECT @Seq = MAX(ISNULL(Seq, 0)) + 1
			FROM GymSubscriptionPaymentSchedule
		WHERE GymSubscriptionID = @GymSubscriptionID

		UPDATE GymSubscriptionPaymentSchedule
			SET Seq = @Seq
		WHERE ID = @ID

	END

	IF @FromDate > @ToDate
	BEGIN

		SET @ErrorMessage = 'There is are overlap in the payment scheduling date'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @ToDate > CONVERT ( DATE , @EndDate )
	BEGIN

		SET @ErrorMessage = 'There is a payment schedule that expires after the subscription ends'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد جدولة دفع تنتهي بعد انتهاء الاشتراك'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @FromDate < CONVERT ( DATE , @StartDate )
	BEGIN

		SET @ErrorMessage = 'There is a payment scheduling that begins before the start of the subscription'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد جدولة دفع تبدأ قبل بدأ الاشتراك'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @Seq_New = @Seq + 1

	SELECT @FromDate_New = ISNULL( FromDate , NULL )
		FROM GymSubscriptionPaymentSchedule
	WHERE GymSubscriptionID = @GymSubscriptionID
	  AND Seq				= @Seq_New

	IF @FromDate_New	IS NOT NULL 
	AND @ToDate			>= @FromDate_New
	BEGIN

		SET @ErrorMessage = 'There are an overlap in the payment scheduling date'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF	@FromDate_New	IS NOT NULL
	AND @FromDate_New	<> DATEADD ( DAY , 1 , @ToDate ) 	
	BEGIN

		SET @ErrorMessage = 'There are an overlap in the payment scheduling date'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	--SET @TransCount = 0

	--SELECT @TransCount = COUNT ( ID )
	--	FROM GymSubscriptionPaymentSchedule
	--WHERE ID = @ID

	--IF ISNULL ( @TransCount , 0 ) > 1
	--BEGIN

	--	DECLARE SubscriptionPaymentSchedule CURSOR FOR
	--		SELECT CONVERT ( DATE , FromDate ) , CONVERT ( DATE , ToDate )
	--			FROM GymSubscriptionPaymentSchedule
	--				WHERE GymSubscriptionID = @GymSubscriptionID
	--				  AND ID				<> @ID
	--					ORDER BY Seq

	--	OPEN SubscriptionPaymentSchedule
	--	FETCH NEXT FROM SubscriptionPaymentSchedule INTO @FromDate_PS , @ToDate_PS

	--	WHILE ( @@FETCH_STATUS = 0 )
	--	BEGIN

	--		IF	@FromDate_PS	<= @FromDate
	--		AND @FromDate_PS	<= @ToDate
	--		AND @ToDate_PS		>= @FromDate
	--		AND @ToDate_PS		>= @ToDate
	--		BEGIN

	--			SET @ErrorMessage = 'There are an overlap in the payment scheduling date'
			
	--			IF @LanguageID = 2
	--				SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END

	--		IF	@FromDate_PS	>= @FromDate
	--		AND @FromDate_PS	<= @ToDate
	--		AND @ToDate_PS		>= @FromDate
	--		AND @ToDate_PS		>= @ToDate
	--		BEGIN

	--			SET @ErrorMessage = 'There are an overlap in the payment scheduling date'
			
	--			IF @LanguageID = 2
	--				SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END

	--		IF	@FromDate_PS	<= @FromDate
	--		AND @FromDate_PS	<= @ToDate
	--		AND @ToDate_PS		>= @FromDate
	--		AND @ToDate_PS		<= @ToDate
	--		BEGIN

	--			SET @ErrorMessage = 'There are an overlap in the payment scheduling date'
			
	--			IF @LanguageID = 2
	--				SET @ErrorMessage = 'يوجد تداخل في تاريخ جدولة الدفع'

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END

	--		FETCH NEXT FROM SubscriptionPaymentSchedule INTO @FromDate_PS , @ToDate_PS

	--	END

	--	CLOSE SubscriptionPaymentSchedule
	--	DEALLOCATE SubscriptionPaymentSchedule

	--END

	SET @MainCurrencyAmount		= @Amount		* @ExchangeRate
	SET	@MainCurrencyRemaining	= @Remaining	* @ExchangeRate	
	SET	@MainCurrencySettled	= @Settled		* @ExchangeRate	
	
	SET @Amount					= DBO.Currency_GetRoundedValue(@Amount					, @CurrencyID		, -1)
	SET @Remaining				= DBO.Currency_GetRoundedValue(@Remaining				, @CurrencyID		, -1)

	SET @MainCurrencyAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyAmount		, @MainCurrencyID	, -1)
	SET @MainCurrencyRemaining	= DBO.Currency_GetRoundedValue(@MainCurrencyRemaining	, @MainCurrencyID	, -1)
	SET @MainCurrencySettled	= DBO.Currency_GetRoundedValue(@MainCurrencySettled		, @MainCurrencyID	, -1)

	UPDATE GymSubscriptionPaymentSchedule
		SET MainCurrencyAmount		= @MainCurrencyAmount		,
			MainCurrencyRemaining	= @MainCurrencyRemaining	,
			MainCurrencySettled		= @MainCurrencySettled		,
			Amount					= @Amount					,
			Remaining				= @Remaining
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GymSubscriptionRevenueTrans_Create

CREATE PROCEDURE [dbo].[GymSubscriptionRevenueTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@GymSubscriptionID				INT
	DECLARE @SubscriptionRevenueID			INT					DECLARE @SubscriptionReceiptID			INT

	DECLARE @UntilDate						DATETIME

	DECLARE	@RevenueAmount					DECIMAL(18, 0)		DECLARE	@TotalPrice						DECIMAL(18, 0)
	DECLARE	@ReceiptAmount					DECIMAL(18, 6)		
			
	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18, 6)

	DECLARE @MainCurrencyReceiptAmount		DECIMAL(18, 0)		DECLARE @MainCurrencyRevenueAmount		DECIMAL(18, 0)
	DECLARE	@MainCurrencyTotalPrice			DECIMAL(18, 0)			
	
	DECLARE @ErrorMessage					VARCHAR(255)		

	SELECT	@SubscriptionRevenueID	= SubscriptionRevenueID		, 
			@GymSubscriptionID		= GymSubscriptionID			, @SubscriptionReceiptID	= SubscriptionReceiptID		, 
			@RevenueAmount			= Revenue					, @ReceiptAmount			= ReceiptAmount				, 						
			@TotalPrice				= TotalPrice				, 
			@CurrencyID				= CurrencyID				, @MainCurrencyID			= MainCurrencyID			,
			@ExchangeRate			= ExchangeRate
		FROM GymSubscriptionRevenueTrans
	WHERE ID = @ID

	SELECT @UntilDate = Untildate
		FROM GymSubscriptionRevenue 
	WHERE ID = @SubscriptionRevenueID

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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @UntilDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE GymSubscriptionRevenueTrans
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate	
		WHERE ID = @ID

	END
	--### ### ### ### ### Currency ### ### ### ### ###


	SET @MainCurrencyRevenueAmount		= @RevenueAmount		* @ExchangeRate
	SET @MainCurrencyReceiptAmount		= @ReceiptAmount		* @ExchangeRate
	SET @MainCurrencyTotalPrice			= @TotalPrice			* @ExchangeRate
	
	SET @MainCurrencyTotalPrice			= DBO.Currency_GetRoundedValue(@MainCurrencyTotalPrice		, @MainCurrencyID	, -1	)
	SET @MainCurrencyRevenueAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmount	, @MainCurrencyID	, -1	)
	SET @MainCurrencyReceiptAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount	, @MainCurrencyID	, -1	)

	UPDATE GymSubscriptionRevenueTrans
		SET MainCurrencyRevenue			= @MainCurrencyRevenueAmount	,
			MainCurrencyReceiptAmount	= @MainCurrencyReceiptAmount	,
			MainCurrencyTotalPrice		= @MainCurrencyTotalPrice
	WHERE ID = @ID 

END



-- SQL_STORED_PROCEDURE GymSubscriptionSummary_Open

CREATE PROCEDURE[dbo].[GymSubscriptionSummary_Open] 
	@MenuID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DELETE FROM GymSubscriptionSummaryViewTemp

	INSERT INTO GymSubscriptionSummaryViewTemp
        (	CompanyID			, DescriptionEn			, DescriptionAr					, CustID								, 
			StartDate			, UntilDate				, TypeOfSubscriptionStatusID	, NumberOfDaysToExpiration				, 
			--SubscriptionTypeID	, 
			SubscriptionStatusID	, GymSubscriptionID				, 
			Note
		)	
	SELECT	@CompanyID			, DescriptionEn			, DescriptionAr					, CustID								, 
			StartDate			, PS.ToDate				, NULL							, DATEDIFF(DAY, GETDATE(), PS.ToDate)	, 
			--SubscriptionTypeID	,
			SubscriptionStatusID	, S.ID							, 
			Note
		FROM GymSubscription S
			LEFT JOIN GymSubscriptionPaymentSchedule PS ON PS.GymSubscriptionID				= S.ID
															AND PS.Seq						= (SELECT MIN(Seq) 
																									FROM GymSubscriptionPaymentSchedule 
																								WHERE GymSubscriptionID = S.ID )
															AND PaymentSchedualeStatusID	IN ('Created' , 'Partially Paid' )

	WHERE SubscriptionStatusID IN ('Active', 'Closed')

	UPDATE GymSubscriptionSummaryViewTemp
		SET TypeOfSubscriptionStatusID = 1
	WHERE NumberOfDaysToExpiration > 0

	INSERT INTO GymSubscriptionSummaryViewTemp
        (	CompanyID			, DescriptionEn			, DescriptionAr					, CustID								, 
			StartDate			, UntilDate				, TypeOfSubscriptionStatusID	, NumberOfDaysToExpiration				, 
			--SubscriptionTypeID	, 
			SubscriptionStatusID	, GymSubscriptionID				, 
			Note
		)	
	SELECT	@CompanyID			, DescriptionEn			, DescriptionAr					, CustID								, 
			StartDate			, PS.FromDate			, NULL							, DATEDIFF(DAY, GETDATE(), PS.FromDate)	, 
			--SubscriptionTypeID	, 
			SubscriptionStatusID	, S.ID							, 
			Note
		FROM GymSubscription S
			LEFT JOIN GymSubscriptionPaymentSchedule PS ON PS.GymSubscriptionID				= S.ID
															AND PS.Seq						= (SELECT MIN(Seq) 
																									FROM GymSubscriptionPaymentSchedule 
																								WHERE GymSubscriptionID = S.ID )
															AND PaymentSchedualeStatusID	IN ('Created' , 'Partially Paid' )

	--WHERE SubscriptionStatusID IN ('Active', 'Closed')
	ORDER BY StartDate	DESC

	--UPDATE GymSubscriptionSummaryViewTemp
	--	SET NumberOfDaysToExpiration = DATEDIFF(DAY, GETDATE(), UntilDate)
	--ORDER BY NumberOfDaysToExpiration	DES

	UPDATE GymSubscriptionSummaryViewTemp
		SET TypeOfSubscriptionStatusID = 2
	WHERE NumberOfDaysToExpiration <= 0

	DELETE FROM GymSubscriptionSummaryViewTemp
		WHERE UntilDate IS NULL
		
END


	--DECLARE	GymSubsSumm CURSOR FOR
	--SELECT	ID , DescriptionEn , DescriptionAr
	--	FROM GymSubscription

	--OPEN GymSubsSumm

	--FETCH NEXT FROM GymSubsSumm INTO @GymSubscriptionID , @DescriptionEn , @DescriptionAr
	--WHILE @@FETCH_STATUS = 0
	--BEGIN

		--SELECT	@CustID					=	SUB.CustID				,	@StartDate					=	SUB.StartDate								,
		--		@UntilDate				=	SUBP.ToDate				,	@NumberOfDaysToExpiration	=	DATEDIFF(DAY, GETDATE(), SUBP.ToDate)		,
		--		@SubscriptionTypeID		=	SUB.SubscriptionTypeID	,	@SubscriptionStatusID		=	SUB.SubscriptionStatusID					,
		--		@Note					=	SUB.Note	
				
		--	FROM  dbo.GymSubscription AS SUB LEFT OUTER JOIN
  --                dbo.GymSubscriptionPaymentSchedule AS SUBP ON SUB.ID = SUBP.GymSubscriptionID AND SUBP.ID =
  --                    (SELECT MAX(ID) AS Expr1

		--					 FROM dbo.GymSubscriptionPaymentSchedule AS S

  --                     WHERE (GymSubscriptionID = SUB.ID))

		--WHERE (	SUB.SubscriptionStatusID IN ('Active', 'Closed'))
		--AND		SUB.ID = @GymSubscriptionID

		--IF @NumberOfDaysToExpiration	>	0
		--BEGIN
		
		--	SELECT 
		--		FROM GymSubscriptionSummaryViewTemp
		--	WHERE 

			--DECLARE	@DescriptionEn				VARCHAR(250)		DECLARE	@DescriptionAr					NVARCHAR(250)
	--DECLARE @CustID						INT					DECLARE @StartDate						DATETIME
	--DECLARE @UntilDate					DATETIME			DECLARE @TypeOfSubscriptionStatusID		INT
	--DECLARE	@NumberOfDaysToExpiration	INT					DECLARE @SubscriptionTypeID				INT
	--DECLARE @SubscriptionStatusID		VARCHAR(50)			DECLARE @Note							VARCHAR(MAX)
	--DECLARE @GymSubscriptionID			INT					
	--DECLARE	@DescriptionEn_TOSS			VARCHAR(250)		DECLARE	@DescriptionAr_TOSS				NVARCHAR(250)
	--DECLARE @ToDate_Fully				DATETIME

--	DELETE FROM GymSubscriptionSummaryViewTemp

	--SELECT	@GymSubscriptionID		=	ID					,	@CustID					=	CustID					,
	--		@StartDate				=	StartDate			,	@DescriptionEn			=	DescriptionEn			,
	--		@DescriptionAr			=	DescriptionAr		,	
	--		@SubscriptionTypeID		=	SubscriptionTypeID	,	@SubscriptionStatusID	=	SubscriptionStatusID	,
	--		@Note					=	Note
	--	FROM GymSubscription
	--WHERE SubscriptionStatusID IN ('Active', 'Closed')

	--SELECT @UntilDate = ToDate		
	--	FROM GymSubscriptionPaymentSchedule
	--WHERE	ID							= @GymSubscriptionID
	--	AND PaymentSchedualeStatusID	IN ('Created' , 'Partially Paid' )
	--	AND Seq = (SELECT MAX (Seq)
	--					FROM GymSubscriptionPaymentSchedule
	--				WHERE	ID							= @GymSubscriptionID
	--				AND PaymentSchedualeStatusID	IN ('Created' , 'Partially Paid' ))

	--SELECT @ToDate_Fully	=	FromDate
	--	FROM GymSubscriptionPaymentSchedule
	--WHERE	ID							= @GymSubscriptionID
	--	AND	PaymentSchedualeStatusID	IN ('Fully Paid')
	--	AND Seq							= MAX (Seq)


	--IF ISNULL (DATEDIFF(DAY, @UntilDate, GETDATE()) , 0) <= 0
	--BEGIN

	--	SET @NumberOfDaysToExpiration	= DATEDIFF(DAY, @UntilDate, GETDATE())

	--	SELECT @TypeOfSubscriptionStatusID	= ID
	--		FROM GymSubsSummaryTypeOfStatus_View
	--	WHERE DescriptionEn = 'Payment Overdue'

	--END

	--IF ISNULL (DATEDIFF(DAY, @UntilDate, GETDATE()) , 0) > 0
	--BEGIN

	--	SET @NumberOfDaysToExpiration	= DATEDIFF(DAY, @UntilDate, GETDATE())

	--	SELECT @TypeOfSubscriptionStatusID	= ID
	--		FROM GymSubsSummaryTypeOfStatus_View
	--	WHERE DescriptionEn = 'Renew'

	--END



	--INSERT INTO GymSubscriptionSummaryViewTemp
	--		(	CompanyID	,	DescriptionEn				,	DescriptionAr				,	CustID				,	StartDate				,
	--			UntilDate	,	TypeOfSubscriptionStatusID	,	NumberOfDaysToExpiration	,	SubscriptionTypeID	,	SubscriptionStatusID	,
	--			Note		,	GymSubscriptionID	)

	--VALUES	(	@CompanyID	,	@DescriptionEn				,	@DescriptionAr				,	@CustID				,	@StartDate				,
	--			@UntilDate	,	@TypeOfSubscriptionStatusID	,	@NumberOfDaysToExpiration	,	@SubscriptionTypeID	,	@SubscriptionStatusID	,
	--			@Note		,	@GymSubscriptionID	)

	--SELECT	@DescriptionEn_TOSS	=	DescriptionEn	,	
	--		@DescriptionAr_TOSS	=	DescriptionAr
	--	FROM GymSubsSummaryTypeOfStatus_View
	--WHERE ID = @TypeOfSubscriptionStatusID




-- SQL_STORED_PROCEDURE GymSubscriptionSummaryRpt_Create

CREATE PROCEDURE[dbo].[GymSubscriptionSummaryRpt_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @UntilDate							DATETIME			DECLARE @EndDate							DATETIME
	DECLARE @NumberOfDaysToExpiration			INT
	
	DECLARE @SubscriptionTypes					VARCHAR(250)
	DECLARE @SubscriptionTypesDescriptionEn		VARCHAR(250)		DECLARE @SubscriptionTypesDescriptionAr		VARCHAR(250)

	DECLARE @Customers							VARCHAR(250)
	DECLARE @CustomersDescriptionEn				VARCHAR(250)		DECLARE @CustomersDescriptionAr				VARCHAR(250)

	DECLARE @SubscriptionStatusID				VARCHAR(250)
	DECLARE @SubscriptionStatusDescriptionEn	VARCHAR(250)		DECLARE @SubscriptionStatusDescriptionAr	VARCHAR(250)

	DECLARE @GymSubscriptions					VARCHAR(250)
	DECLARE @GymSubscriptionsDescriptionEn		VARCHAR(250)		DECLARE @GymSubscriptionsDescriptionAr		VARCHAR(250)

	SELECT  @UntilDate					=	UntilDate						,
		    @NumberOfDaysToExpiration	=	NumberOfDaysToExpiration		,
		    @GymSubscriptions			=	GymSubscriptions				,
		    @Customers					=	Customers						,
		    @SubscriptionTypes			=	SubscriptionTypes				,
		    @SubscriptionStatusID		=	SubscriptionStatusID
		FROM GymSubscriptionSummaryRpt
	WHERE ID = @ID

	--### Subscription
	SELECT @ID AS RptID , ID AS GymSubscriptionID , DescriptionEn , DescriptionAr	, PreviousSubscriptionID  INTO #Subscription
		FROM GymSubscription
	WHERE ISNULL(@GymSubscriptions , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@GymSubscriptions , CONVERT(VARCHAR(50) , ID))	= 1

	IF ISNULL(@GymSubscriptions , '') = ''
	BEGIN

		SET @GymSubscriptions				= NULL
		SET @GymSubscriptionsDescriptionEn	= 'All'
		SET @GymSubscriptionsDescriptionAr	= 'الكل'

	END

	ELSE
	BEGIN

		SET @GymSubscriptionsDescriptionEn = (	SELECT DescriptionEn + ' , '
													FROM #Subscription
												ORDER BY DescriptionEn
												FOR XML PATH(''))

		IF @LanguageID = 2
			SET @GymSubscriptionsDescriptionAr = (	SELECT DescriptionAr + ' , '
														FROM #Subscription
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### Customers
	SELECT @ID AS RptID , ID AS CustID , DescriptionEn , DescriptionAr  INTO #CustTable
		FROM CustTable
	WHERE ISNULL(@Customers , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Customers , CONVERT(VARCHAR(50) , ID))	= 1

	IF ISNULL(@Customers , '') = ''
	BEGIN

		SET @Customers				= NULL
		SET @CustomersDescriptionEn	= 'All'
		SET @CustomersDescriptionAr	= 'الكل'

	END

	ELSE
	BEGIN
	
		SET @CustomersDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #CustTable
										ORDER BY DescriptionEn
										FOR XML PATH(''))

		IF @LanguageID = 2
			SET @CustomersDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #CustTable
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### SubscriptionTypes
	SELECT @ID AS RptID , ID AS SubscriptionTypeID , DescriptionEn , DescriptionAr  INTO #SubscriptionTypes
		FROM GymSubscriptionTypes
	WHERE ISNULL(@SubscriptionTypes , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SubscriptionTypes , CONVERT(VARCHAR(50) , ID))	= 1

	IF ISNULL(@SubscriptionTypes , '') = ''
	BEGIN

		SET @SubscriptionTypes				= NULL
		SET @SubscriptionTypesDescriptionEn	= 'All'
		SET @SubscriptionTypesDescriptionAr	= 'الكل'

	END

	ELSE
	BEGIN

		SET @SubscriptionTypesDescriptionEn =	(SELECT DescriptionEn + ' , '
													FROM #SubscriptionTypes
												ORDER BY DescriptionEn
												FOR XML PATH(''))

		IF @LanguageID = 2
			SET @SubscriptionTypesDescriptionAr =	(SELECT DescriptionAr + ' , '
														FROM #SubscriptionTypes
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### SubscriptionStatus
	SELECT @ID AS RptID , ID AS SubscriptionStatusID , DescriptionEn , DescriptionAr  INTO #SubscriptionStatus
		FROM GymSubscriptionStatus
	WHERE ISNULL(@SubscriptionStatusID , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@SubscriptionStatusID , CONVERT(VARCHAR(50) , ID))	= 1

	IF ISNULL(@SubscriptionStatusID , '') = ''
	BEGIN

		SET @SubscriptionStatusID				= NULL
		SET @SubscriptionStatusDescriptionEn	= 'All'
		SET @SubscriptionStatusDescriptionAr	= 'الكل'

	END

	ELSE
	BEGIN

		SET @SubscriptionStatusDescriptionEn =	(SELECT DescriptionEn + ' , '
													FROM #SubscriptionStatus
												ORDER BY DescriptionEn
												FOR XML PATH(''))

		IF @LanguageID = 2
			SET @SubscriptionStatusDescriptionAr =	(SELECT DescriptionAr + ' , '
														FROM #SubscriptionStatus
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	UPDATE GymSubscriptionSummaryRpt
		SET GymSubscriptions				= @GymSubscriptions					,
			SubscriptionsDescriptionEn		= @GymSubscriptionsDescriptionEn	,
			SubscriptionsDescriptionAr		= @GymSubscriptionsDescriptionAr	,
			Customers						= @Customers						,
			CustomersDescriptionEn			= @CustomersDescriptionEn			,
			CustomersDescriptionAr			= @CustomersDescriptionAr			,
			SubscriptionTypes				= @SubscriptionTypes				,
			SubscriptionTypesDescriptionEn	= @SubscriptionTypesDescriptionEn	,
			SubscriptionTypesDescriptionAr	= @SubscriptionTypesDescriptionAr	,
			SubscriptionStatusID			= @SubscriptionStatusID				,
			SubscriptionStatusDescriptionEn	= @SubscriptionStatusDescriptionEn	,
			SubscriptionStatusDescriptionAr	= @SubscriptionStatusDescriptionAr		
	WHERE ID = @ID

	DELETE FROM GymSubscriptionSummaryTemp
		WHERE RptID = @ID

	INSERT INTO GymSubscriptionSummaryTemp
		(	CompanyID							, RptID									,
			UntilDate							, NumberOfDaysToExpiration				,
			CustID								, CustDescriptionEn						, CustDescriptionAr						,
			GymSubscriptionID					, GymSubscriptionsDescriptionEn			, GymSubscriptionsDescriptionAr			,
			SubscriptionTypeID					, SubscriptionTypesDescriptionEn		, SubscriptionTypesDescriptionAr		,
			SubscriptionStatusID				, SubscriptionStatusDescriptionEn		, SubscriptionStatusDescriptionAr		,
			PreviousSubscriptionID				, CustMobile							, CustEmail								,
			PreviousSubscriptionDescriptionEn	,
			PreviousSubscriptionDescriptionAr	)

	SELECT	@CompanyID							, @ID									,
			Sub.EndDate							, DATEDIFF(DAY ,GETDATE(), Sub.EndDate)	,
			Sub.CustID							, CT.DescriptionEn						, CT.DescriptionAr						,
			Sub.ID								, Sub.DescriptionEn						, Sub.DescriptionAr						,
			Sub.SubscriptionTypeID				, STyp.DescriptionEn					, STyp.DescriptionAr					,
			SubscriptionStatusID				, SS.DescriptionEn						, SS.DescriptionAr						,
			IIF(PreviousSubscriptionID IS NOT NULL , PreviousSubscriptionID , NULL)		, CT.mobile				, CT.email		,				
			IIF(PreviousSubscriptionID IS NOT NULL , 'Previous subscription '	+ CONVERT(NVARCHAR,Sub.ID)				+
													 ' was start in '			+ CONVERT(NVARCHAR,StartDate)			+
													 ' and end in '				+ CONVERT(NVARCHAR,EndDate)	, NULL )	,
			IIF(PreviousSubscriptionID IS NOT NULL , ' الاشتراك السابق '		+ CONVERT(NVARCHAR,Sub.ID)				+
													 ' بدأ في تاريخ '			+ CONVERT(NVARCHAR,StartDate)			+
													 ' وانتهى في تاريخ '		+ CONVERT(NVARCHAR,EndDate)	, NULL )
		FROM GymSubscription Sub
			INNER JOIN CustTable				CT		ON Sub.CustID					= CT.ID
			INNER JOIN GymSubscriptionTypes		STyp	ON Sub.SubscriptionTypeID		= STyp.ID
			INNER JOIN GymSubscriptionStatus	SS		ON Sub.SubscriptionStatusID		= SS.ID
	WHERE (@GymSubscriptions				IS NULL
		OR Sub.ID							IN (SELECT #Subscription.GymSubscriptionID				FROM #Subscription			WHERE RptID = @ID))
	  AND (@SubscriptionTypes				IS NULL
		OR Sub.SubscriptionTypeID			IN (SELECT #SubscriptionTypes.SubscriptionTypeID		FROM #SubscriptionTypes		WHERE RptID = @ID))	
	  AND (@SubscriptionStatusID			IS NULL
		OR Sub.SubscriptionStatusID			IN (SELECT #SubscriptionStatus.SubscriptionStatusID		FROM #SubscriptionStatus	WHERE RptID = @ID))
	   AND (@Customers						IS NULL
		OR Sub.CustID						IN (SELECT #CustTable.CustID							FROM #CustTable				WHERE RptID = @ID))	
	  AND EndDate							<= ISNULL(@UntilDate, Sub.EndDate)
	  AND DATEDIFF(DAY, GETDATE(), EndDate) <= ISNULL(@NumberOfDaysToExpiration, DATEDIFF(DAY, GETDATE(), EndDate))

	SELECT CustID , GymSubscriptionID
		INTO #SubscriptionSummaryTemp
		FROM GymSubscriptionSummaryTemp
	WHERE RptID = @ID
	  AND PreviousSubscriptionID IS NOT NULL

	DELETE FROM GymSubscriptionSummaryTemp
		WHERE RptID = @ID
		  AND CustID IN (	SELECT CustID 
								FROM #SubscriptionSummaryTemp	)
		  AND PreviousSubscriptionID IS NULL

	DROP TABLE #SubscriptionSummaryTemp

END



-- SQL_STORED_PROCEDURE GymSubscriptionType_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymSubscriptionType_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @PeriodTypeID			VARCHAR(250)
	DECLARE @PeriodValue			INT					DECLARE @TotalPrice			DECIMAL(18,6)

	DECLARE @NewDate				DATETIME			DECLARE @OldDate			DATETIME			

	DECLARE @PeriodTypeID_PS		VARCHAR(250)		DECLARE @Seq				INT
	DECLARE @PeriodValue_PS			INT					DECLARE @NewDate_PS			DATETIME
	DECLARE @TotalPrice_PS			DECIMAL(18,6)

	DECLARE @Period_Ps				DATETIME			DECLARE @Period				DATETIME

	DECLARE @GetDate				DATE

	DECLARE @TransCount				INT					DECLARE @ErrorMessage		VARCHAR(250)

	SELECT @PeriodTypeID	= PeriodTypeID	, 
		   @PeriodValue		= PeriodValue	, 
		   @TotalPrice		= TotalPrice
		FROM GymSubscriptionTypes
	WHERE ID = @ID

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymSubscriptionPaymentScheduleType
	WHERE SubscriptionTypeID = @ID

	IF ISNULL(@TransCount , 0 ) > 0
	BEGIN

		SELECT @TotalPrice_PS = ISNULL(SUM(Price),0)
			FROM GymSubscriptionPaymentScheduleType
		WHERE SubscriptionTypeID = @ID

		IF @TotalPrice <> @TotalPrice_PS
		BEGIN

			SET @ErrorMessage = 'Total price on main is not equal to the sum of the price in the payment schedule'

			IF @LanguageID = 2
				SET @ErrorMessage = 'السعر المعتمد في الرئيسية لا يساوي مجموع المبلغ في جدولة الدفع' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	
	SET @GetDate = CONVERT(DATE ,GETDATE())

	IF @PeriodTypeID = 'Daily'
		SET @NewDate = DATEADD (DAY , -1 , DATEADD(DAY , @PeriodValue , @GetDate ))

	ELSE IF @PeriodTypeID = 'Weekly'
		SET @NewDate = DATEADD (DAY , -1 , DATEADD(WEEK , @PeriodValue , @GetDate ))

	ELSE IF @PeriodTypeID = 'Monthly'
		SET @NewDate = DATEADD (DAY , -1 , DATEADD(MONTH , @PeriodValue , @GetDate ))

	ELSE IF @PeriodTypeID = 'Yearly'
		SET @NewDate = DATEADD (DAY , -1 , DATEADD(YEAR , @PeriodValue , @GetDate ))

	SET @OldDate = CONVERT(DATE ,GETDATE() )

	DECLARE SubscriptionPaymentScheduleType CURSOR FOR
		SELECT PeriodTypeID, PeriodValue
			FROM GymSubscriptionPaymentScheduleType
				WHERE SubscriptionTypeID = @ID

	OPEN SubscriptionPaymentScheduleType

	FETCH NEXT FROM SubscriptionPaymentScheduleType INTO @PeriodTypeID_PS , @PeriodValue_PS

	WHILE (@@FETCH_STATUS = 0 )
	BEGIN

		IF @PeriodTypeID_PS = 'Daily'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(DAY , @PeriodValue_PS , @OldDate ))

		ELSE IF @PeriodTypeID_PS = 'Weekly'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(WEEK , @PeriodValue_PS , @OldDate ))

		ELSE IF @PeriodTypeID_PS = 'Monthly'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(MONTH , @PeriodValue_PS , @OldDate ))

		ELSE IF @PeriodTypeID_PS = 'Yearly'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(YEAR , @PeriodValue_PS , @OldDate ))

		SET @OldDate = DATEADD( DAY , 1 , @NewDate_PS )

		FETCH NEXT FROM SubscriptionPaymentScheduleType INTO @PeriodTypeID_PS , @PeriodValue_PS

	END

	CLOSE SubscriptionPaymentScheduleType
	DEALLOCATE SubscriptionPaymentScheduleType

	SET @Period_Ps	= DATEDIFF ( DAY , @GetDate , @NewDate_PS	)
	SET @Period		= DATEDIFF ( DAY , @GetDate , @NewDate		)

	IF @Period <> @Period_Ps
	BEGIN

		SET @ErrorMessage = 'Period specified in the main is not equal to the sum of the period in the payment schedule screen'
				
		IF @LanguageID = 2
			SET @ErrorMessage = 'الفترة المحددة في الرئيسية لا تساوي مجموع الفترة في شاشة جدولة الدفع' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymSubscriptionTypePaymentSchedule_Create

CREATE PROCEDURE [dbo].[GymSubscriptionTypePaymentSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN	
	
	DECLARE @Seq					INT
	DECLARE @SubscriptionTypeID		INT
	DECLARE	@ErrorMessage			VARCHAR(250)
	DECLARE @CountSeq				INT

	SELECT	@SubscriptionTypeID = SubscriptionTypeID	,
			@Seq				= Seq
		FROM GymSubscriptionPaymentScheduleType
	WHERE ID = @ID

	IF @Seq IS NULL
	BEGIN

		SELECT @Seq = MAX(ISNULL(Seq, 0)) + 1
			FROM GymSubscriptionPaymentScheduleType
		WHERE SubscriptionTypeID = @SubscriptionTypeID

		UPDATE GymSubscriptionPaymentScheduleType
			SET Seq = @Seq
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE GymTrainingJournalReSchedule_Create
CREATE PROCEDURE [dbo].[GymTrainingJournalReSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @JournalStatusID	VARCHAR(50)
	DECLARE @TrainingJournalID	INT
	DECLARE @SessionDate		DATE
	DECLARE @FromTime			DATETIME
	DECLARE @ToTime				DATETIME
	DECLARE @EmpID				INT
	DECLARE @TrainingID			INT

	DECLARE @ErrorMessage		VARCHAR(250)			DECLARE @TransCount			INT
	
	SELECT	@TrainingJournalID	= TrainingJournalID	,
			@SessionDate		= SessionDate		, 
			@FromTime			= FromTime			, 
			@ToTime				= ToTime			,
			@EmpID				= EmpID
		FROM GymTrainingJournalReschedule
	WHERE ID = @ID
	
	SELECT	@JournalStatusID	= JournalStatusID	,
			@TrainingID			= TrainingID
		FROM GymTrainingJournals
	WHERE ID = @TrainingJournalID

	IF @JournalStatusID = 'Fetched'
	BEGIN
	
		DELETE FROM GymTrainingJournalReScheduleTrainerConflictTime
			WHERE TrainingSessionID = @ID

		SET @TransCount = 0

		SELECT @TransCount = COUNT(TS.ID)
			FROM GymTrainingSchedule TS
			INNER JOIN GymTraining T ON T.ID = TS.TrainingID
		WHERE EmpID					= @EmpID
		  AND T.TrainingStatusID	= 'Active'

		IF ISNULL(@TransCount,0) > 0
		BEGIN
		
			INSERT INTO GymTrainingJournalReScheduleTrainerConflictTime
				(	CompanyID					, SessionDate				,
					FromTime					, ToTime					, DurationInMinutes		,
					DurationInHours				, TrainingSessionID			, TrainingJournalID		)

			SELECT	@CompanyID					, SessionDate				,
					CONVERT(TIME,TS.FromTime)	, CONVERT(TIME,TS.ToTime)	, DurationInMinutes		,
					DurationInHours				, @ID						, @TrainingJournalID
				FROM GymTrainingSchedule TS
				INNER JOIN GymTraining T ON T.ID = TS.TrainingID
			WHERE EmpID					= @EmpID
			  AND SessionDate			= @SessionDate
			  --AND TrainingID			<> @TrainingID
			  AND T.TrainingStatusID	= 'Active'
			  AND TS.FromTime			IS NOT NULL
			  AND TS.ToTime				IS NOT NULL

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingJournalReScheduleTrainerConflictTime
		WHERE SessionDate									= @SessionDate
		  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
		    OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )
		  AND TrainingSessionID								= @ID

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			UPDATE GymTrainingJournalReSchedule
				SET ConflictTime = 0
			WHERE ID = @ID

		END

		ELSE IF ISNULL(@TransCount,0) > 0
		BEGIN

			UPDATE GymTrainingJournalReSchedule
				SET ConflictTime = 1
			WHERE ID = @ID

		END

		UPDATE GymTrainingJournalReSchedule
			SET EditRecord = 1
		WHERE ID = @ID

	END
	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Fetched'
						
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingJournalReScheduleTrainer_GetConflictTime






CREATE PROCEDURE [dbo].[GymTrainingJournalReScheduleTrainer_GetConflictTime]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT , @FieldValue VARCHAR(MAX)

AS
BEGIN
	
	DECLARE @JournalStatusID	VARCHAR(50)
	DECLARE @TrainingJournalID	INT
	DECLARE @EmpID				INT
	DECLARE @TrainingID			INT

	DECLARE @CountTrans			INT
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TrainingJournalID	= TrainingJournalID	,
			@EmpID				= EmpID
		FROM GymTrainingJournalReschedule
	WHERE ID = @ID

	SELECT	@JournalStatusID	= JournalStatusID	,
			@TrainingID			= TrainingID
		FROM GymTrainingJournals
	WHERE ID = @TrainingJournalID

	IF @JournalStatusID = 'Fetched'
	BEGIN

		DELETE FROM GymTrainingJournalReScheduleTrainerConflictTime
			WHERE TrainingSessionID = @ID

		SET @CountTrans = 0

		SELECT @CountTrans = COUNT(ID)
			FROM GymTrainingSchedule
		WHERE EmpID = @EmpID

		IF ISNULL(@CountTrans,0) > 0
		BEGIN

			INSERT INTO GymTrainingJournalReScheduleTrainerConflictTime
				(	CompanyID					, SessionDate				,
					FromTime					, ToTime					, DurationInMinutes		,
					DurationInHours				, TrainingSessionID			, TrainingJournalID		)

			SELECT	@CompanyID					, SessionDate				,
					CONVERT(TIME,TS.FromTime)	, CONVERT(TIME,TS.ToTime)	, DurationInMinutes		,
					DurationInHours				, @ID						, @TrainingJournalID
				FROM GymTrainingSchedule TS
				INNER JOIN GymTraining T ON T.ID = TS.TrainingID
			WHERE TS.EmpID				= @EmpID
			  AND SessionDate			= @FieldValue
			  AND TrainingID			<> @TrainingID
			  AND T.TrainingStatusID	= 'Active'
			  AND TS.FromTime			IS NOT NULL
			  AND TS.ToTime				IS NOT NULL

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Fetched'
						
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingJournals_Clear

CREATE PROCEDURE[dbo].[GymTrainingJournals_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @GymTrainingID			INT
	DECLARE	@JournalStatusID		VARCHAR(50)
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT @JournalStatusID = JournalStatusID
		FROM GymTrainingJournals
	WHERE ID = @ID

	IF @JournalStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		DELETE FROM GymTrainingJournalCusts
			WHERE TrainingJournalID = @ID

		DELETE FROM GymTrainingJournalReschedule
			WHERE TrainingJournalID = @ID

		DELETE FROM GymTrainingJournalTrainer
			WHERE TrainingJournalID = @ID

		UPDATE	GymTrainingJournals
			SET	JournalStatusID = 'Created'	,
				UntilDate		= NULL
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد أن تكون الحالة جلب '

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingJournals_Create

-- =============================================
-- Author:		<AbuALhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingJournals_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @JournalCode				VARCHAR(250)			DECLARE @CustID						INT
	DECLARE @EmpID						INT						DECLARE @UntilDate					DATE
	DECLARE	@JournalTypeID				VARCHAR(250)			DECLARE	@TrainingID					INT
	DECLARE	@DescriptionEn				VARCHAR(250)			DECLARE	@DescriptionAr				NVARCHAR(250)
	DECLARE	@JournalStatusID			VARCHAR(250)			DECLARE	@JournalDate				DATETIME
	DECLARE	@TrainingTypeID				VARCHAR(250)			DECLARE	@TrainingPrice				DECIMAL(18,6)
	DECLARE	@ReturnAmount				DECIMAL(18,6)			DECLARE	@SuggestedReturnAmount		DECIMAL(18,6)
	DECLARE	@StartDate					DATETIME				DECLARE	@EndDate					DATETIME

	DECLARE @GracePeriodToReSchedule	INT						DECLARE @TrainingJournalSeqID		INT
	DECLARE @TransDate					DATETIME

	DECLARE @GymSubscriptionID			INT						DECLARE @DaysToBeInactive			INT
	DECLARE @NumberOfSessions			INT						DECLARE @CommissionPercentage		DECIMAL(18,6)
	DECLARE @FromTime					TIME					DECLARE @ToTime						TIME
	DECLARE @DurationInMinutes			INT						DECLARE @DurationInHours			DECIMAL(18,6)

	DECLARE @ErrorMessage				VARCHAR(250)			DECLARE @TransCount					INT

	SELECT	@JournalCode		= JournalCode		, @CustID					= CustID					, 
			@EmpID				= EmpID				, @UntilDate				= UntilDate					,
			@JournalTypeID		= JournalTypeID		, @TrainingID				= TrainingID				, 
			@DescriptionEn		= DescriptionEn		, @DescriptionAr			= DescriptionAr				, 
			@JournalStatusID	= JournalStatusID	, @JournalDate				= JournalDate				, 
			@TrainingTypeID		= TrainingTypeID	, @TrainingPrice			= TrainingPrice				, 
			@ReturnAmount		= TrainingPrice		, @SuggestedReturnAmount	= SuggestedReturnAmount		, 
			@StartDate			= StartDate			, @EndDate					= EndDate
		FROM GymTrainingJournals
	WHERE ID = @ID
	
	IF @JournalStatusID = 'Created'
	BEGIN
		
		IF	@EmpID	IS NULL
		AND	@CustID	IS NULL
		BEGIN

			SET @ErrorMessage = 'The customer or employee is not defined, please select a customer or employee'
				
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم تعريف العميل او الموظف، يرجى تحديد عميل او موظف' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @JournalCode = '****'
		BEGIN

			SELECT @TrainingJournalSeqID = TrainingJournalSeqID
				FROM GymParameter
			WHERE ID = 1
				
			IF 	@TrainingJournalSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Fleet training journal sequence is not defined in gym parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم التدريب غير معرف فى متغيرات النادي' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@TrainingJournalSeqID		,
													@CompanyID					, @JournalDate			, 
													@JournalCode OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END	

			UPDATE GymTrainingJournals
				SET JournalCode	= @JournalCode
			WHERE ID = @ID

		END

		IF @CustID	IS NOT NULL
		BEGIN

			SELECT @TransDate = TransDate
				FROM GymTraining
			WHERE ID = @TrainingID

			SELECT @GracePeriodToReSchedule	= GracePeriodToReSchedule
				FROM GymTrainingTypes
			WHERE ID = @TrainingTypeID

			INSERT INTO GymTrainingJournalCusts
				(	CompanyID			, CustID			, GymSubscriptionID	, 
					DaysToBeInactive	, 
					TrainingJournalID	)

			SELECT	@CompanyID			, TC.CustID			, GymSubscriptionID	, 
					DATEDIFF(DAY ,CONVERT(DATE, GETDATE()) ,DATEADD(DAY ,1 , CONVERT(DATE,S.EndDate )))	, 
					@ID
				FROM GymTrainingCusts TC
				INNER JOIN GymTraining T		ON T.ID = TC.TrainingID
				INNER JOIN GymSubscription S	ON S.ID = TC.GymSubscriptionID
			WHERE TrainingID			= @TrainingID
			  AND T.TrainingStatusID	= 'Active'

			INSERT INTO GymTrainingJournalTrainer
				(	CompanyID									, EmpID									, NumberOfSessions			, 
					CommissionPercentage						, CommissionAmountPerSession			, TotalCommissionAmount		,
					MainCurrencyCommissionAmountPerSession		, MainCurrencyTotalCommissionAmount		,
					TrainingJournalID	)

			SELECT	@CompanyID									, TT.EmpID								, TT.NumberOfSessions		, 
					CommissionPercentage						, TT.CommissionAmountPerSession			, TT.TotalCommissionAmount	,
					TT.MainCurrencyCommissionAmountPerSession	,TT.MainCurrencyTotalCommissionAmount	,
					@ID
				FROM GymTrainingTrainer TT
			INNER JOIN GymTraining T ON T.ID = TT.TrainingID
			WHERE TrainingID			= @TrainingID
			  AND T.TrainingStatusID	= 'Active'
		  
			IF	CONVERT(DATE,@JournalDate)	= CONVERT(DATE,@TransDate)
			OR	CONVERT(DATE,@JournalDate)	< CONVERT(DATE,@StartDate)
				SET @GracePeriodToReSchedule = 0

			INSERT INTO GymTrainingJournalReschedule
				(	CompanyID			, EmpID				, Customers		,
					SessionDate			, FromTime			, ToTime		,
					DurationInMinutes	, DurationInHours	, ConflictTime	,
					ConflictNote		, TrainingSessionID	, TrainingID	, 
					TrainingJournalID	)

			SELECT	TS.CompanyID		, TS.EmpID			, TS.Customers	,
					TS.SessionDate		, TS.FromTime		, TS.ToTime		, 
					DurationInMinutes	, DurationInHours	, ConflictTime	, 
					ConflictNote		, TS.ID				, TS.TrainingID	, 
					@ID
				FROM GymTrainingSchedule TS
				INNER JOIN GymTraining T ON T.ID = TS.TrainingID
				INNER JOIN GymTrainingScheduleAttendance TSA ON TSA.TrainingSessionID = TS.ID
			WHERE TS.TrainingID					= @TrainingID
			  AND T.TrainingStatusID			= 'Active'
			  AND TSA.SessionStatusID			<> 'Posted'
			  AND CONVERT(DATE,TS.SessionDate)	>= CONVERT(DATE,DATEADD(DAY,@GracePeriodToReSchedule,CONVERT(DATE,GETDATE() ) ) )

		END

		ELSE IF @EmpID IS NOT NULL
		BEGIN

			INSERT INTO GymTrainingJournalReschedule
				(	CompanyID					, EmpID							, Customers			,
					SessionDate					, FromTime						, ToTime	  		,
					DurationInMinutes			, DurationInHours				, ConflictTime		,
					ConflictNote				, TrainingSessionID				, TrainingID  		, 
					TrainingJournalID	)

			SELECT	@CompanyID					, TSA.EmpID						, TSA.Customers		,
					SessionDate					, TSA.FromTime					, TSA.ToTime		,
					T.DurationSessionInMinutes	, T.DurationSessionInHours		, 0					,
					NULL						, TrainingSessionID				, TSA.TrainingID	, 
					@ID
				FROM GymTrainingScheduleAttendance	TSA
				INNER JOIN GymTraining				T	ON T.ID = TSA.TrainingID
			WHERE TSA.EmpID						 = @EmpID
			  AND T.TrainingStatusID			= 'Active'
			  AND CONVERT(DATE,SessionDate )	<= ISNULL ( @UntilDate,( SELECT MAX(CONVERT(DATE,SessionDate)) 
																			FROM GymTrainingScheduleAttendance 
																		 WHERE EmpID = @EmpID ))

		END

		UPDATE GymTrainingJournals
			SET JournalStatusID = 'Fetched'
		WHERE ID = @ID

	END

	IF @UntilDate IS NOT NULL
	BEGIN

		DELETE FROM GymTrainingJournalReschedule
			WHERE TrainingJournalID				= @ID
			  AND CONVERT(DATE,SessionDate )	> @UntilDate

	END

	--IF @UntilDate IS NULL
	--BEGIN

	--	INSERT INTO GymTrainingJournalReschedule
	--			(	CompanyID					, EmpID						,
	--				SessionDate					, FromTime					, ToTime	  		,
	--				DurationInMinutes			, DurationInHours			, ConflictTime		,
	--				ConflictNote				, TrainingSessionID			, TrainingID  		, 
	--				TrainingJournalID	)

	--		SELECT	@CompanyID					, @EmpID					,
	--				SessionDate					, TSA.FromTime				, TSA.ToTime		,
	--				T.DurationSessionInMinutes	, T.DurationSessionInHours	, 0					,
	--				NULL						, TrainingSessionID			, TSA.TrainingID	, 
	--				@ID
	--			FROM GymTrainingScheduleAttendance	TSA
	--			INNER JOIN GymTraining				T	ON T.ID = TSA.TrainingID
	--		WHERE TSA.EmpID						= @EmpID
	--		  AND CONVERT(DATE,SessionDate )	<= ( SELECT MAX(CONVERT(DATE,SessionDate))	FROM GymTrainingScheduleAttendance	WHERE EmpID				= @EmpID	)
	--		  AND SessionDate					NOT IN ( SELECT CONVERT(DATE,SessionDate)	FROM GymTrainingJournalReschedule	WHERE TrainingJournalID	= @ID		)

	--END

END


-- SQL_STORED_PROCEDURE GymTrainingJournals_FinalApprove

-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingJournals_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @JournalCode					VARCHAR(250)			DECLARE @CustID								INT
	DECLARE @EmpID							INT
	DECLARE @Customers						NVARCHAR(MAX)			DECLARE @Employees							NVARCHAR(MAX)
	DECLARE @JournalTypeID					VARCHAR(250)			DECLARE @TrainingID							INT
	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @DescriptionAr						NVARCHAR(250)
	DECLARE @JournalStatusID				VARCHAR(250)			DECLARE @JournalDate						DATETIME
	DECLARE @TrainingTypeID					INT						DECLARE @TrainingPrice						DECIMAL(18,6)
	DECLARE @ReturnAmount					DECIMAL(18,6)			DECLARE @SuggestedReturnAmount				DECIMAL(18,6)
	DECLARE @StartDate						DATETIME				DECLARE @EndDate							DATETIME
	DECLARE @ErrorMessage					VARCHAR(250)

	DECLARE @ClaimedAmount					DECIMAL(18,6)			DECLARE @FeesAmount							DECIMAL(18,6)
	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE @NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @TotalDiscount					DECIMAL(18,6)			DECLARE @TaxAmount							DECIMAL(18,6)
	DECLARE @Remaining_T					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @MainCurrencyTaxAmount			DECIMAL(18,6)			DECLARE @Settled_T							DECIMAL(18,6)		
	DECLARE @DiscountPercentage				DECIMAL(18,6)	
											
	DECLARE @StartDate_Tra					DATETIME				DECLARE @EndDate_Tra						DATETIME
	DECLARE @NumberOfSessions				INT						DECLARE @DurationSessionInHours				DECIMAL(18,6)
	DECLARE @DurationSessionInMinutes		INT						DECLARE @Settled							DECIMAL(18,6)
	DECLARE @CalculatedPrice				DECIMAL(18,6)			DECLARE @TotalCommissionPercentage			DECIMAL(18,6)
	DECLARE @Remaining						DECIMAL(18,6)

	DECLARE @Active							INT						DECLARE @NumberOfTrainer					INT
	DECLARE @NumberOfCust					INT						DECLARE @CommissionPercentageTrainers		DECIMAL(18,6)
	DECLARE @MaxCountOfReSchedule			INT						DECLARE @GracePeriodToCancel				INT

	DECLARE @TrainingLogID					INT

	DECLARE @TrainingSessionID				INT						DECLARE @SessionDate						DATETIME
	DECLARE @FromTime						DATETIME				DECLARE @ToTime								DATETIME
	DECLARE @ConflictTime					BIT						DECLARE @ConflictNote						NVARCHAR(50)

	DECLARE @CreatedUser					INT						DECLARE @CreatedDate						DATETIME
			
	SELECT	@JournalCode			= JournalCode			, @CustID					 = CustID					, 
			@EmpID					= EmpID					,
			@JournalTypeID			= JournalTypeID			, @TrainingID				 = TrainingID				, 
			@DescriptionEn			= DescriptionEn			, @DescriptionAr			 = DescriptionAr			, 
			@JournalStatusID		= JournalStatusID		, @JournalDate				 = JournalDate				, 
			@TrainingTypeID			= TrainingTypeID		, @TrainingPrice			 = TrainingPrice			, 
			@ReturnAmount			= ReturnAmount			, @SuggestedReturnAmount	 = SuggestedReturnAmount	, 
			@StartDate				= StartDate				, @EndDate					 = EndDate
		FROM GymTrainingJournals
	WHERE ID = @ID

	SELECT	@StartDate_Tra				= StartDate						, @EndDate_Tra					= EndDate					, 
			@NumberOfSessions			= NumberOfSessions				, 
			@DurationSessionInMinutes	= DurationSessionInMinutes		, @DurationSessionInHours		= DurationSessionInHours	, 
			@CalculatedPrice			= CalculatedAmount				, @Settled						= Settled					, 
			@Remaining					= Remaining						, @TotalCommissionPercentage	= TotalCommissionPercentage
		FROM GymTraining
	WHERE ID = @TrainingID

	SELECT	@Active					= Active				, @NumberOfTrainer					= NumberOfTrainer					, 
			@NumberOfCust			= NumberOfCust			, @CommissionPercentageTrainers		= TotalCommissionPercentageTrainers	, 
			@MaxCountOfReSchedule	= MaxCountOfReSchedule	, @GracePeriodToCancel				= GracePeriodToCancel
		FROM GymTrainingTypes
	WHERE ID = @TrainingTypeID

	IF @JournalStatusID = 'Requested'
	BEGIN

		IF @JournalTypeID = 'ReSchedule'
		BEGIN
			
			DELETE FROM GymTrainingJournalReschedule
				WHERE TrainingJournalID = @ID
				  AND ( EditRecord = 0
					OR  EditRecord IS NULL )

			IF @CustID IS NOT NULL
			BEGIN

				SET	@CreatedUser	= @UserID	
				SET	@CreatedDate	= GETDATE()

				SELECT CONVERT(NVARCHAR(MAX),CustID) AS Customers
					INTO #Customers
					FROM GymTrainingJournalCusts
				WHERE TrainingJournalID = @ID

				SELECT CONVERT(NVARCHAR(MAX),EmpID) AS Employees
					INTO #Employees
					FROM GymTrainingJournalTrainer
				WHERE TrainingJournalID = @ID

				SELECT @Customers = Customers
					FROM #Customers

				SELECT @Employees = Employees
					FROM #Employees

				SELECT	@ClaimedAmount					= ClaimedAmount						,
						@FeesAmount						= FeesAmount						, @TotalDiscount						= TotalDiscount							,
						@CurrencyID						= CurrencyID						, @TaxAmount							= TaxAmount								,
						@NetTotalBeforeDiscount			= NetTotalBeforeDiscount			, @Remaining_T							= Remaining								,
						@NetTotalAfterDiscount			= NetTotalAfterDiscount				, @MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount		,
						@NetTotalAfterTax				= NetTotalAfterTax					, @MainCurrencyTaxAmount				= MainCurrencyTaxAmount					,
						@MainCurrencyAmount				= MainCurrencyAmount				, @Settled_T							= Settled								,
						@MainCurrencyNetTotalAfterTax	= MainCurrencyNetTotalAfterTax		, @DiscountPercentage					= DiscountPercentage					,
						@MainCurrencyID					= MainCurrencyID					, @ExchangeRate							= ExchangeRate
					FROM GymTraining
				WHERE ID = @TrainingID

				EXECUTE GymTraining_LogAutomatic	@Customers							, @Employees							,
													@TrainingID							, @TrainingTypeID						,
													@JournalDate						, 'Active'								,
													@DescriptionEn						, @DescriptionAr						,
													0									, 'Reschedule'							,
													@StartDate_Tra						, @EndDate_Tra							,
													@ClaimedAmount						, @TrainingPrice						,
													@ErrorMessage			OUTPUT		, @LanguageID							,
													'GymTrainingJournals'				, @ID									,
													@CreatedUser						, @CreatedDate							,
													@CompanyID							, NULL									,
													@FeesAmount							,
													0									, @TrainingLogID OUTPUT					,
													@CurrencyID							,
													@NetTotalBeforeDiscount				, @TotalDiscount						,
													@NetTotalAfterDiscount				, @TaxAmount							,
													@NetTotalAfterTax					, @Remaining							,
													@MainCurrencyAmount					, @MainCurrencyNetTotalAfterDiscount	,
													@MainCurrencyNetTotalAfterTax		, @MainCurrencyTaxAmount				,
													@MainCurrencyID						, @Settled								,
													@ExchangeRate						, @DiscountPercentage

				DROP TABLE #Customers
				DROP TABLE #Employees

				INSERT INTO GymTrainingLogTrans
						(	CompanyID			, SessionDate		, 
							FromTime			, ToTime			,
							DurationInMinutes	, DurationInHours	, 
							TrainingID			, TrainingLogID		)

				SELECT		@CompanyID			, SessionDate		, 
							FromTime			, ToTime			,
							DurationInMinutes	, DurationInHours	, 
							@TrainingID			, @TrainingLogID
					FROM GymTrainingSchedule
				WHERE TrainingID = @TrainingID

			END

			DECLARE GymTrainingJournalReschedule CURSOR FOR
				SELECT TrainingSessionID , EmpID , Customers , CONVERT(DATE, SessionDate) , CONVERT(TIME,FromTime) , CONVERT(TIME,ToTime) , ConflictTime , ConflictNote , TrainingID
					FROM GymTrainingJournalReschedule
						WHERE TrainingJournalID = @ID
						  AND EditRecord		= 1

			OPEN GymTrainingJournalReschedule
			FETCH NEXT FROM GymTrainingJournalReschedule INTO @TrainingSessionID , @EmpID , @Customers , @SessionDate , @FromTime , @ToTime , @ConflictTime , @ConflictNote , @TrainingID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				UPDATE GymTrainingSchedule
					SET EmpID			= @EmpID		,
						Customers		= @Customers	,
						SessionDate		= @SessionDate	,
						FromTime		= @FromTime		,
						ToTime			= @ToTime		,
						ConflictTime	= @ConflictTime	,
						ConflictNote	= @ConflictNote
				WHERE ID			= @TrainingSessionID
				  AND TrainingID	= @TrainingID

				UPDATE GymTrainingScheduleAttendance
					SET EmpID			= @EmpID		,
						Customers		= @Customers	,
						SessionDate		= @SessionDate 	,
						FromTime		= @FromTime		,
						ToTime			= @ToTime		,
						SessionStatusID	= 'Scheduled'
				WHERE TrainingSessionID	= @TrainingSessionID
				  AND TrainingID		= @TrainingID
				  AND @FromTime			IS NOT NULL
				  AND @ToTime			IS NOT NULL

			FETCH NEXT FROM GymTrainingJournalReschedule INTO @TrainingSessionID , @EmpID , @Customers , @SessionDate  , @FromTime , @ToTime , @ConflictTime , @ConflictNote ,@TrainingID

			END

			CLOSE GymTrainingJournalReschedule
			DEALLOCATE GymTrainingJournalReschedule

			UPDATE GymTrainingJournals
				SET JournalStatusID = 'Approved'
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status is not Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة ليست مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingJournals_FirstApprove

-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingJournals_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @JournalTypeID		VARCHAR(250)
	DECLARE @JournalStatusID	VARCHAR(250)		
	DECLARE @JournalDate		DATETIME
	DECLARE @TrainingID			INT

	DECLARE @TransDate			DATETIME

	DECLARE @ErrorMessage		VARCHAR(250)
						
	SELECT	@JournalTypeID		= JournalTypeID		,
			@JournalStatusID	= JournalStatusID	,
			@JournalDate		= JournalDate		,
			@TrainingID			= TrainingID
		FROM GymTrainingJournals
	WHERE ID = @ID

	SELECT @TransDate = TransDate
		FROM GymTraining
	WHERE ID = @TrainingID

	IF @JournalStatusID = 'Fetched'
	BEGIN

		IF @JournalTypeID = 'ReSchedule'
		BEGIN

			IF CONVERT(DATE,@JournalDate) < CONVERT(DATE,@TransDate)
			BEGIN

				SET @ErrorMessage = 'Journal date should be after start training date'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة لا بد ان يكون بعد تاريخ بداية التدريب'
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF CONVERT(DATE,@JournalDate) <> CONVERT(DATE,GETDATE())
			BEGIN

				SET @ErrorMessage = 'Journal date should be today date'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ الحركة لا بد ان يكون في نفس تاريخ اليوم'
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			UPDATE GymTrainingJournals
				SET JournalStatusID = 'Requested'
			WHERE ID = @ID

		END

		ELSE
		BEGIN

			SET @ErrorMessage = 'Not Supported when journal type does not ReScheduled'
				
			IF @LanguageID = 2
				SET @ErrorMessage = 'غير مدعم عندما يكون نوع الحركة غير إعادة جدولة'
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingJournals_Validate

-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingJournals_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @JournalCode				VARCHAR(250)		DECLARE @CustID							INT
	DECLARE @JournalTypeID				VARCHAR(250)		DECLARE @TrainingID						INT
	DECLARE @DescriptionEn				VARCHAR(250)		DECLARE @DescriptionAr					NVARCHAR(250)
	DECLARE @JournalStatusID			VARCHAR(250)		DECLARE @JournalDate					DATETIME
	DECLARE @TrainingTypeID				INT					DECLARE @TrainingPrice					DECIMAL(18,6)
	DECLARE @ReturnAmount				DECIMAL(18,6)		DECLARE @SuggestedReturnAmount			DECIMAL(18,6)
	DECLARE @StartDate					DATETIME			DECLARE @EndDate						DATETIME
	DECLARE @EmpID						INT
	
	DECLARE @Day_Tra					DATETIME			DECLARE @FromTime_Tra					TIME
	DECLARE @ToTime_Tra					TIME				DECLARE @DurationInMinutes_Tra			INT
	DECLARE @DurationInHours_Tra		DECIMAL(18,6)		DECLARE @Locations_Tra					VARCHAR(250)

	DECLARE @SessionDate				DATE				DECLARE @FromTime						TIME
	DECLARE @ToTime						TIME

	DECLARE @TrainingStatusID			VARCHAR(50)
	DECLARE @StartDate_Tra				DATETIME			DECLARE @EndDate_Tra					DATETIME
	DECLARE @NumberOfSessions			INT					DECLARE @DurationSessionInHours			DECIMAL(18,6)
	DECLARE @DurationSessionInMinutes	INT					DECLARE @Settled						DECIMAL(18,6)
	DECLARE @CalculatedAmount			DECIMAL(18,6)		DECLARE @TotalCommissionPercentage		DECIMAL(18,6)
	DECLARE @Remaining					DECIMAL(18,6)		DECLARE @TrainingDate					DATETIME

	DECLARE @NumberOfTrainer			INT
	DECLARE @NumberOfCust				INT					DECLARE @CommissionPercentageTrainers	DECIMAL(18,6)
	DECLARE @MaxCountOfReSchedule		INT					DECLARE @GracePeriodToCancel			INT
	DECLARE @MaxCountSessionPerDay		INT					DECLARE @GracePeriodToReSchedule		INT

	DECLARE @EndDateSchedule			DATETIME			DECLARE @DaysToCancel					DATETIME

	DECLARE @TransCount_S				INT
	DECLARE @TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT	@JournalCode			= JournalCode			, @CustID						= CustID					, 
			@EmpID					= EmpID					,
			@JournalTypeID			= JournalTypeID			, @TrainingID					= TrainingID				, 
			@DescriptionEn			= DescriptionEn			, @DescriptionAr				= DescriptionAr				, 
			@JournalStatusID		= JournalStatusID		, @JournalDate					= JournalDate				, 
			@TrainingTypeID			= TrainingTypeID		, @TrainingPrice				= TrainingPrice				, 
			@ReturnAmount			= ReturnAmount			, @SuggestedReturnAmount		= SuggestedReturnAmount		, 
			@StartDate				= StartDate				, @EndDate						= EndDate
		FROM GymTrainingJournals
	WHERE ID = @ID

	IF	@TrainingID		IS NOT NULL
	AND @TrainingTypeID	IS NOT NULL
	BEGIN

		SELECT	@TrainingStatusID			= TrainingStatusID			, 
				@StartDate_Tra				= StartDate					, @EndDate_Tra					= EndDate					, 
				@NumberOfSessions			= NumberOfSessions			, @TrainingDate					= TransDate					,
				@DurationSessionInMinutes	= DurationSessionInMinutes	, @DurationSessionInHours		= DurationSessionInHours	, 
				@CalculatedAmount			= CalculatedAmount			, @Settled						= Settled					, 
				@Remaining					= Remaining					, @TotalCommissionPercentage	= TotalCommissionPercentage
			FROM GymTraining
		WHERE ID = @TrainingID

		SELECT	@NumberOfTrainer		= NumberOfTrainer			, @CommissionPercentageTrainers		= TotalCommissionPercentageTrainers	,
				@NumberOfCust			= NumberOfCust				, @GracePeriodToReSchedule			= GracePeriodToReSchedule			,
				@MaxCountOfReSchedule	= MaxCountOfReSchedule		, @GracePeriodToCancel				= GracePeriodToCancel				,
				@MaxCountSessionPerDay	= MaxCountOfSessionPerDay
			FROM GymTrainingTypes
		WHERE ID = @TrainingTypeID

	END

	IF @JournalStatusID = 'Requested'
	BEGIN

		IF @TrainingID IS NOT NULL
		BEGIN

			IF @TrainingStatusID <> 'Active'
			BEGIN

				SET @ErrorMessage = 'Training status should be active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة التدريب لا بد ان تكون فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		IF @JournalTypeID = 'ReSchedule'
		BEGIN
			
			IF	@CustID				IS NOT NULL
			AND ( @TrainingID		IS NULL
			   OR @TrainingTypeID	IS NULL )
			BEGIN

				SET @ErrorMessage = 'Please select the training and training type'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يرجى تحديد التدريب الشخصي ونوعه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @TrainingTypeID IS NOT NULL
			BEGIN

				IF @MaxCountSessionPerDay IS NULL
				BEGIN

					SET @ErrorMessage = 'Max count session per day is null, please check training type sctreen'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'الحد الأقصى للجلسات في اليوم الواحد فارغ، يرجى التحقق من شاشة انواع التدريب'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM GymTrainingJournalCusts
				WHERE TrainingJournalID = @ID

				IF ISNULL(@TransCount,0) <> @NumberOfCust
				BEGIN

					SET @ErrorMessage = 'Number of customers in customer screen does not equal number of customers in training types screen'

					IF @LanguageID = 2
						SET @ErrorMessage = 'عدد العملاء المحددين في شاشة العملاء لا يساوي عدد العملاء المعرف في شاشة انواع التدريبات'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM GymTrainingJournalTrainer
				WHERE TrainingJournalID = @ID

				IF ISNULL(@TransCount,0) <> @NumberOfTrainer
				BEGIN

					SET @ErrorMessage = 'Number of trainers in trainer screen does not equal number of trainers in training types screen'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'عدد العملاء المحددين في شاشة العملاء لا يساوي عدد العملاء المعرف في شاشة انواع التدريبات'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT COUNT(ID) TransCount
					INTO #TrainingJournalReschedule_SessionPerDay
					FROM GymTrainingJournalReschedule
				WHERE TrainingJournalID = @ID
				GROUP BY SessionDate

				SET @TransCount = 0

				SELECT @TransCount = COUNT(TransCount)
					FROM #TrainingJournalReschedule_SessionPerDay
				WHERE TransCount > @MaxCountSessionPerDay

				IF ISNULL(@TransCount,0) > 0
				BEGIN

					SET @ErrorMessage = 'Number of sessions per day exceeded the number of sessions allowed in the training types screen'

					IF @LanguageID = 2
						SET @ErrorMessage = 'عدد الحصص في اليوم الواحد تجاوزت عدد الحصص المسموح بها في شاشة انواع التدريب'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
 
				DROP TABLE #TrainingJournalReschedule_SessionPerDay
				
			END

			SELECT *
				INTO #TrainingJournalReschedule
				FROM GymTrainingJournalReschedule
			WHERE TrainingJournalID = @ID
			  AND FromTime			IS NOT NULL
			  AND ToTime			IS NOT NULL

			SELECT *
				INTO #GymTraining
				FROM GymTraining
			WHERE ID IN ( SELECT TrainingID FROM #TrainingJournalReschedule )

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM #GymTraining
			WHERE EndDate < ( SELECT MAX(SessionDate) FROM #TrainingJournalReschedule )

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are training sessions scheduled after the end of the allowed training period'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك جلسات تدريبية موعدها بعد انتهاء فترة التدريب المسموحة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			DECLARE GymTrainingJournalReschedule_ConflictTime CURSOR FOR
				SELECT FromTime , ToTime
					FROM GymTrainingJournalReschedule
				WHERE TrainingJournalID = @ID
				  AND FromTime			IS NOT NULL
				  AND ToTime			IS NOT NULL

			OPEN GymTrainingJournalReschedule_ConflictTime
			FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM #TrainingJournalReschedule
				WHERE SessionDate									= @SessionDate
				  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
					OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )

				IF ISNULL(@TransCount,0) > 1
				BEGIN

					SET @ErrorMessage = 'There are conflict time in scheduled sessions'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate

			END

			CLOSE GymTrainingJournalReschedule_ConflictTime
			DEALLOCATE GymTrainingJournalReschedule_ConflictTime

			IF @CustID IS NOT NULL
			BEGIN
				
				DECLARE GymTrainingSchedule CURSOR FOR
					SELECT EmpID
						FROM GymTrainingJournalTrainer
							WHERE TrainingJournalID = @ID

				OPEN GymTrainingSchedule
				FETCH NEXT FROM GymTrainingSchedule INTO @EmpID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SELECT @NumberOfSessions = NumberOfSessions
						FROM GymTrainingJournalTrainer
					WHERE TrainingJournalID	= @ID
					  AND EmpID				= @EmpID

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM GymTrainingJournalReschedule
					WHERE TrainingJournalID	= @ID
					  AND EmpID				= @EmpID

					SET @TransCount_S = 0

					SELECT @TransCount_S = COUNT(TS.ID)
						FROM GymTrainingSchedule TS
						INNER JOIN GymTraining T ON T.ID = TS.TrainingID
					WHERE TS.TrainingID					= @TrainingID
					  AND T.TrainingStatusID			= 'Active'
					  AND CONVERT(DATE,TS.SessionDate)	< CONVERT(DATE,DATEADD(DAY,@GracePeriodToReSchedule,CONVERT(DATE,GETDATE() ) ) )

					IF @NumberOfSessions <> ISNULL(@TransCount,0) + ISNULL(@TransCount_S,0)
					BEGIN

						SET @ErrorMessage = 'There are trainers whose number of sessions has been defined in the training schedule screen is not equal to the number of sessions in the trainers screen'

						IF @LanguageID = 2
							SET @ErrorMessage = 'هناك مدربين تم تعريف عدد الحصص لهم في شاشة جدولة التدريب لا يساوي عدد الحصص في شاشة المدربين'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					FETCH NEXT FROM GymTrainingSchedule INTO @EmpID

				END

				CLOSE GymTrainingSchedule
				DEALLOCATE GymTrainingSchedule

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM GymTrainingJournalReschedule
				WHERE TrainingJournalID = @ID
				  AND EmpID				NOT IN (SELECT EmpID FROM GymTrainingJournalTrainer WHERE TrainingJournalID = @ID)

				IF ISNULL(@TransCount,0) > 0
				BEGIN

					SET @ErrorMessage = 'There are trainers that have been identified in the training schedule screen that are not defined in the trainers screen'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هناك مدربين تم تحديدهم في شاشة جدولة التدريب لم يتم تعريفهم في شاشة المدربين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM #TrainingJournalReschedule
			WHERE TrainingJournalID		= @ID
			  AND ( DurationInMinutes	> @DurationSessionInMinutes
				OR	DurationInHours		> @DurationSessionInHours	)

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are training sessions in Schedule training screen have duration in minutes is more than the session duration approved in the main training contract'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك جلسات تدريبية مجدولة  في شاشة جدول التدريب مدة الجلسة بالدقائق أكثر من مدة الجلسة المعتمدة في عقد التدريب الرئيسي'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM #TrainingJournalReschedule
			WHERE TrainingJournalID			= @ID
			  AND CONVERT(DATE,SessionDate)	< CONVERT(DATE,GETDATE())

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are training sessions have date is lower than today date in Schedule training screen'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك موعد جلسات تدريبية مجدولة أقل من تاريخ اليوم في شاشة جدولة التدريب'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @EndDateSchedule = CONVERT(DATE,MAX(SessionDate))
				FROM #TrainingJournalReschedule
			WHERE TrainingJournalID = @ID

			IF @EmpID IS NULL
			BEGIN

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM #TrainingJournalReschedule
				WHERE TrainingJournalID = @ID
				  AND ConflictTime = 1

				IF ISNULL(@TransCount,0) > 0
				BEGIN

					SET @ErrorMessage = 'There are conflict time in scheduled sessions'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			
			END

			SELECT *
				INTO #GymTrainingCusts
				FROM GymTrainingCusts
			WHERE TrainingID IN ( SELECT TrainingID FROM #TrainingJournalReschedule )

			SELECT *
				INTO #GymSubscription
				FROM GymSubscription
			WHERE ID IN ( SELECT GymSubscriptionID FROM #GymTrainingCusts )

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM #GymSubscription
			WHERE CONVERT(DATE, EndDate) < @EndDateSchedule

			IF ISNULL(@TransCount , 0) > 0
			BEGIN

				SET @ErrorMessage = 'There are training sessions scheduled after the end of customer subscriptions'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك جلسات تدريبية موعدها بعد انتهاء اشتراكات العملاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			DROP TABLE #GymSubscription

			DROP TABLE #GymTrainingCusts

			DROP TABLE #TrainingJournalReschedule

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingJournals
			WHERE JournalTypeID		= 'ReSchedule'
			  AND JournalStatusID	= 'Approved'
			  AND TrainingID		= @TrainingID

			IF ISNULL(@TransCount,0) >= @MaxCountOfReSchedule
			BEGIN

				SET @ErrorMessage = 'Number of rescheduling times for this type of training has been exceeded '

				IF @LanguageID = 2
					SET @ErrorMessage = 'تم تجاوز عدد مرات اعادة الجدولة لهذا النوع من التدريبات'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(TC.ID)
				FROM GymTrainingCusts TC
				INNER JOIN GymSubscription S ON S.ID = TC.GymSubscriptionID
			WHERE TrainingID = @TrainingID
			  AND S.SubscriptionStatusID <> 'Active'

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are subscriptions does not active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك اشتراكات غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE
		IF @JournalTypeID = 'Cancel'
		BEGIN
		
			IF @GracePeriodToCancel IS NULL
			BEGIN

				SET @ErrorMessage = 'Grace period to cancel is null, please check training type sctreen'

				IF @LanguageID = 2
					SET @ErrorMessage = 'مدة الصلاحسة لالغاء التدريب فارغة، يرجى التأكد من شاشة أنواع التدريب'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF	ISNULL(@ReturnAmount,0)				<= 0
			 OR	ISNULL(@SuggestedReturnAmount,0)	<= 0
			BEGIN

				SET @ErrorMessage = 'Return amount to customer is zero or not exist'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المرتجع للعميل صفر أو غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @DaysToCancel = DATEDIFF (DAY , CONVERT(DATE,@StartDate_Tra) , CONVERT(DATE,GETDATE()) ) +1

			IF @DaysToCancel > @GracePeriodToCancel
			BEGIN

				SET @ErrorMessage = 'Number of days allowed for cancellation has been exceeded'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'تم تجاوز عدد الايام المسموح بها للالغاء'
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Journal status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الحركة لا بد ان تكون مطلوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END



-- SQL_STORED_PROCEDURE GymTrainingJournalTrainers_Create
CREATE PROCEDURE [dbo].[GymTrainingJournalTrainers_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @NumberOfSessions					INT			
	DECLARE @CommissionPercentage				DECIMAL(18,6)			DECLARE @CommissionAmountPerSession			DECIMAL(18,6)
	DECLARE @MCCommissionAmountPerSession		DECIMAL(18,6)			DECLARE @TrainingJournalID					INT

	DECLARE @TrainingID							INT						DECLARE @TrainingTypeID						INT
	DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE @MCNetTotalAfterDiscount			DECIMAL(18,6)
	DECLARE @CurrencyID							VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)

	SELECT	@NumberOfSessions			= NumberOfSessions		, 
			@CommissionPercentage		= CommissionPercentage	, @CommissionAmountPerSession	= CommissionAmountPerSession	, 
			@TrainingJournalID			= TrainingJournalID
		FROM GymTrainingJournalTrainer
	WHERE ID = @ID

	SELECT @TrainingID = TrainingID
		FROM GymTrainingJournals
	WHERE ID = @TrainingJournalID

	SELECT	@TrainingTypeID				= TrainingTypeID						, 
			@CurrencyID					= CurrencyID							,
			@MainCurrencyID				= MainCurrencyID						,
			@NetTotalAfterDiscount		= NetTotalAfterDiscount					,
			@MCNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount
		FROM GymTraining
	WHERE ID = @TrainingID

	SET @CommissionAmountPerSession		= @CommissionPercentage * @NetTotalAfterDiscount / 100 / @NumberOfSessions
	SET @MCCommissionAmountPerSession	= @CommissionPercentage * @MCNetTotalAfterDiscount / 100 / @NumberOfSessions

	SET @CommissionAmountPerSession		= DBO.Currency_GetRoundedValue(@CommissionAmountPerSession		, @CurrencyID, -1)
	SET @MCCommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@MCCommissionAmountPerSession	, @MainCurrencyID, -1)

	UPDATE GymTrainingJournalTrainer
		SET  CommissionAmountPerSession				= @CommissionAmountPerSession	,
			 MainCurrencyCommissionAmountPerSession	= @MCCommissionAmountPerSession
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE GymTrainingProgramme_LogAutomatic
CREATE PROCEDURE [dbo].[GymTrainingProgramme_LogAutomatic]
	@Employees							NVARCHAR(MAX)			, @TrainingProgrammeID					INT				,
	@TrainingTypeID						INT						, @NumberOfSessions						INT				,
	@LogDate							DATETIME				, @LogStatusID							VARCHAR(50)		,
	@DescriptionEn						VARCHAR(255)			, @DescriptionAr						NVARCHAR(255)	,
	@TrainingActionID					VARCHAR(50)				,
	@StartDate							DATETIME				, @EndDate								DATETIME		, 
	@ErrorMessage						VARCHAR(250) OUTPUT		, @LanguageID							INT				,
	@ReferenceTableName					VARCHAR(250)			, @ReferenceTableRecordID				INT				,
	@CreatedUser						INT						, @CreatedDate							DATETIME		,
	@CompanyID							INT						, @Note									VARCHAR(255)	,
	@ID									INT		OUTPUT			, @TrainingProgrammeLogID				INT

AS
BEGIN

	IF @Employees IS NULL
	BEGIN 

		SET @ErrorMessage = 'The employee are not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'اسم الموظف غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	INSERT INTO GymTrainingProgrammeLogs
		(	Employees				, TrainingTypeID	, NumberOfSessions		,
			LogStatusID				, LogDate			, DescriptionEn			, DescriptionAr		, 
			StartDate				, EndDate			, ReferenceTableName	, 
			ReferenceTableRecordID	, CreatedUser		, CreatedDate			, CompanyID			, 
			Note					, TrainingActionID	, TrainingProgrammeID	)

	VALUES	
		(	@Employees				, @TrainingTypeID	, @NumberOfSessions		,
			@LogStatusID			, @LogDate			, @DescriptionEn		, @DescriptionAr	, 
			@StartDate				, @EndDate			, @ReferenceTableName	,
			@ReferenceTableRecordID	, @CreatedUser		, @CreatedDate			, @CompanyID		, 
			@Note					, @TrainingActionID	, @TrainingProgrammeID	)

	SET @TrainingProgrammeLogID = SCOPE_IDENTITY()

	--RETURN @TrainingProgrammeLogID

	INSERT INTO GymTrainingProgrammeLogTrainners
		(	CompanyID				, EmpID						, NumberOfSessions		, 
			CommissionPercentage	, TrainingProgrammeLogID	, TrainingProgrammeID	)

	SELECT	@CompanyID				, EmpID						, NumberOfSessions		, 
			CommissionPercentage	, @TrainingProgrammeLogID	, @TrainingProgrammeID
		FROM GymTrainingProgrammeTrainers
	WHERE TrainingProgrammeID = @TrainingProgrammeID

	INSERT INTO GymTrainingProgrammeLogScheduleTraining
		(	CompanyID		, EmpID						, SessionDate			, 
			FromTime		, ToTime					, DurationInMinutes		, 
			DurationInHours	, TrainingProgrammeLogID	, TrainingProgrammeID	)

	SELECT	@CompanyID		, EmpID						, SessionDate			, 
			FromTime		, ToTime					, DurationInMinutes		, 
			DurationInHours	, @TrainingProgrammeLogID	, @TrainingProgrammeID
		FROM GymTrainingProgrammeSchedule
	WHERE TrainingProgrammeID = @TrainingProgrammeID

END



-- SQL_STORED_PROCEDURE GymTrainingProgrammes_Approve
CREATE PROCEDURE [dbo].[GymTrainingProgrammes_Approve]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ProgrammeStatusID					VARCHAR(50)
	DECLARE @TransDate							DATE
	DECLARE @StartDate							DATE
	DECLARE @EndDate							DATE
	DECLARE @TrainingTypeID						INT
	DECLARE @NumberOfSessions					INT
	DECLARE @CommissionPercentage				DECIMAL(18,6)
	DECLARE @DurationSessionInHours				DECIMAL(18,3)
	DECLARE @DurationSessionInMinutes			INT

	DECLARE @Active								BIT
	DECLARE @NumberOfSessions_Type				INT
	DECLARE @TotalCommissionPercentageTrainers	DECIMAL(18,6)
	DECLARE @DurationSessionInHours_Type		DECIMAL(18,3)
	DECLARE @DurationSessionInMinutes_Type		INT
	DECLARE @NumberOfTrainer					INT

	DECLARE @TotalNumberOfSessions				INT
	DECLARE @TotalCommissionPercentage			DECIMAL(18,6)
	DECLARE @EmpID								INT
	DECLARE @TrainingProgrammeScheduleID		INT

	DECLARE @FromTime							TIME
	DECLARE @ToTime								TIME
	DECLARE @SessionDate						DATE

	DECLARE @LogDate							DATE
	DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr						NVARCHAR(255)
	DECLARE @CreatedDate						DATETIME
	DECLARE @Employees							NVARCHAR(MAX)

	DECLARE @TransCount							INT					DECLARE @ErrorMessage						NVARCHAR(255)

	SELECT	@ProgrammeStatusID			= ProgrammeStatusID			,
			@TransDate					= TransDate					,
			@StartDate					= StartDate					,
			@EndDate					= EndDate					,
			@TrainingTypeID				= TrainingTypeID			,
			@NumberOfSessions			= NumberOfSessions			,
			@CommissionPercentage		= TotalCommissionPercentage	,
			@DurationSessionInHours		= DurationSessionInHours	,
			@DurationSessionInMinutes	= DurationSessionInMinutes
		FROM GymTrainingProgrammes
	WHERE ID = @ID

	SELECT	@Active								= ISNULL(Active, 0)					,
			@NumberOfTrainer					= NumberOfTrainer					,
			@TotalCommissionPercentageTrainers	= TotalCommissionPercentageTrainers	, @NumberOfSessions_Type		= NumberOfSessions			,
			@DurationSessionInMinutes_Type		= DurationSessionInMinutes			, @DurationSessionInHours_Type	= DurationSessionInHours
		FROM GymTrainingTypes
	WHERE ID = @TrainingTypeID

	IF @ProgrammeStatusID = 'Fetched'
	BEGIN

		IF CONVERT(DATE, @TransDate) > CONVERT (DATE, @StartDate)
		BEGIN

			SET @ErrorMessage = 'Transaction date should be before start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ حركة التدريب لابد ان يكون قبل بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE, @StartDate) > CONVERT(DATE, @EndDate)
		BEGIN

			SET @ErrorMessage = 'End date should be after start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ انتهاء فاعلية التدريب لا بد أن يكون بعد بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @Active <> 1
		BEGIN

			SET @ErrorMessage = 'This training type is not active'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا النوع من التدريبات غير فعال'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @NumberOfSessions <> @NumberOfSessions_Type
		BEGIN

			SET @ErrorMessage = 'Number of training sessions specified is not equal to the number of training sessions in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الحصص التدريبية المحددة لا يساوي عدد الحصص التدريبية في المعتمد في شاشة أنواع التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TotalCommissionPercentageTrainers <> @CommissionPercentage
		BEGIN

			SET @ErrorMessage = 'Total commission percentage for trainers specified is not equal to the total commission percentage in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع نسبة العمولة للمدربين المحدد لا يساوي مجموع نسبة العمولة المعتمد في شاشة أنواع التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @DurationSessionInHours_Type <> @DurationSessionInHours
		BEGIN

			SET @ErrorMessage = 'Duration session in hours is not equal to the duration session in hours in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مدة الجلسة الواحدة بالساعات لا يساوي مدة الجلسة المحددة بالساعات في شاشة انواع التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @DurationSessionInMinutes_Type <> @DurationSessionInMinutes
		BEGIN

			SET @ErrorMessage = 'Duration session in minutes is not equal to the duration session in hours in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مدة الجلسة الواحدة بالدقائق لا يساوي مدة الجلسة المحددة بالدقائق في شاشة انواع التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SELECT *
			INTO #GymTrainingProgrammeTrainers
			FROM GymTrainingProgrammeTrainers
		WHERE TrainingProgrammeID = @ID

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM #GymTrainingProgrammeTrainers
		WHERE TrainingProgrammeID = @ID

		IF ISNULL(@TransCount , 0) = 0 
		BEGIN

			SET @ErrorMessage = 'There are no trainers specified in the trainers screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد مدربين محددين في شاشة المدربين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TransCount <> @NumberOfTrainer
		BEGIN

			SET @ErrorMessage = 'Number of trainers specified does not equal the number of trainers approved for this type of training'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد المدربين المحددين لا يساوي عدد المدربين المعتمدين لهذا النوع من التدريبات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SELECT	@TotalCommissionPercentage	= SUM(CommissionPercentage)	,
				@TotalNumberOfSessions		= SUM(NumberOfSessions)
			FROM #GymTrainingProgrammeTrainers
		WHERE TrainingProgrammeID = @ID

		IF @TotalNumberOfSessions <> @NumberOfSessions
		BEGIN

			SET @ErrorMessage = 'Number of training sessions in the main is not equal to the total number of training sessions in the trainers screen '

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد حصص التدريب في الرئيسية لا يساوي مجموع عدد حصص التدريب في شاشة المدربين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TotalCommissionPercentage <> @CommissionPercentage 
		BEGIN

			SET @ErrorMessage = 'Total commission percentage for trainers in the main is not equal to the total commission percentage in the trainers screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع نسبة العمولة للمدربين في الرئيسية لا يساوي مجموع نسبة العمولة في شاشة المدربين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM #GymTrainingProgrammeTrainers TT
		WHERE TrainingProgrammeID = @ID
		  AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = TT.EmpID AND ET.EmpStatusID <> 'On Duty')

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are trainers specified in the trainers screen who are not on duty'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM GymTrainingProgrammeSchedule TT
		WHERE TrainingProgrammeID = @ID
			AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = TT.EmpID AND ET.EmpStatusID <> 'On Duty')

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are trainers specified in the trainers screen who are not on duty'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DROP TABLE #GymTrainingProgrammeTrainers
		
		DECLARE GymTrainingSchedule CURSOR FOR
			SELECT EmpID , ID
				FROM GymTrainingProgrammeSchedule
					WHERE TrainingProgrammeID = @ID

		OPEN GymTrainingSchedule
		FETCH NEXT FROM GymTrainingSchedule INTO @EmpID , @TrainingProgrammeScheduleID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SELECT @NumberOfSessions = NumberOfSessions
				FROM GymTrainingProgrammeTrainers
			WHERE TrainingProgrammeID	= @ID
			  AND EmpID					= @EmpID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID	= @ID
			  AND EmpID					= @EmpID

			IF @NumberOfSessions <> @TransCount
			BEGIN

				SET @ErrorMessage = 'There are trainers whose number of sessions has been defined in the training schedule screen is'
										+ ' not equal to the number of sessions in the trainers screen'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك مدربين تم تعريف عدد الحصص لهم في شاشة جدولة التدريب لا يساوي عدد الحصص في شاشة المدربين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE GymTrainingProgrammeSchedule_Create	NULL , @TrainingProgrammeScheduleID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM GymTrainingSchedule INTO @EmpID , @TrainingProgrammeScheduleID

		END

		CLOSE GymTrainingSchedule
		DEALLOCATE GymTrainingSchedule

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingProgrammeSchedule
		WHERE TrainingProgrammeID	= @ID
		  AND ConflictTime			 = 1

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There are conflict time in scheduled sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		DECLARE GymTrainingJournalReschedule_ConflictTime CURSOR FOR
			SELECT FromTime , ToTime , SessionDate
				FROM GymTrainingProgrammeSchedule
					WHERE TrainingProgrammeID	= @ID
					  AND FromTime				IS NOT NULL
					  AND ToTime				IS NOT NULL

		OPEN GymTrainingJournalReschedule_ConflictTime
		FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID							= @ID
			  AND FromTime										IS NOT NULL
			  AND ToTime										IS NOT NULL
			  AND SessionDate									= @SessionDate
			  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
			     OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )

			IF ISNULL(@TransCount,0) > 1
			BEGIN

				SET @ErrorMessage = 'There are conflict time in scheduled sessions'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate

		END

		CLOSE GymTrainingJournalReschedule_ConflictTime
		DEALLOCATE GymTrainingJournalReschedule_ConflictTime

		SELECT @Employees = Employees
			FROM GymTrainingProgrammes
		WHERE ID = @ID

		SET @LogDate		= CONVERT(DATE,GETDATE())
		SET @DescriptionEn	= 'Approved for Programme'
		SET @DescriptionAr	= 'موافقة على البرنامج'
		SET @CreatedDate	= GETDATE()

		EXECUTE GymTrainingProgramme_LogAutomatic	@Employees				, @ID						,
													@TrainingTypeID			, @NumberOfSessions			,
													@LogDate				, 'Active'					,
													@DescriptionEn			, @DescriptionAr			,
													'Approved'				,
													@StartDate				, @EndDate					,
													@ErrorMessage	OUTPUT	, @LanguageID				,
													'GymTrainingProgrammes'	, @ID						,
													@UserID					, @CreatedDate				,
													@CompanyID				, NULL						,
													NULL					, NULL

		UPDATE GymTrainingProgrammes
			SET ProgrammeStatusID = 'Approved'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE GymTrainingProgrammes_Cancel
CREATE PROCEDURE [dbo].[GymTrainingProgrammes_Cancel]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ProgrammeStatusID		VARCHAR(50)

	DECLARE @TransCount				INT
	DECLARE @ErrorMessage			NVARCHAR(255)

	SELECT @ProgrammeStatusID = ProgrammeStatusID
		FROM GymTrainingProgrammes
	WHERE ID = @ID

	IF @ProgrammeStatusID IN ( 'Fetched' , 'Approved' )
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingRegistrations
		WHERE TrainingProgrammeID = @ID
		  AND TrainingRegistrationStatusID <> 'Rejected'

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There are registrations in this programme'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك تسجيلات في هذا البرنامج'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE GymTrainingProgrammes
			SET ProgrammeStatusID = 'Canceled'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE GymTrainingProgrammes_Clear
CREATE PROCEDURE [dbo].[GymTrainingProgrammes_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ProgrammeStatusID	VARCHAR(50)

	SELECT @ProgrammeStatusID = ProgrammeStatusID
		FROM GymTrainingProgrammes
	WHERE ID = @ID

	IF @ProgrammeStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		DELETE FROM GymTrainingProgrammeTrainers
			WHERE TrainingProgrammeID = @ID

		DELETE FROM GymTrainingProgrammeScheduleTrainerConflictTime
			WHERE TrainingProgrammeSessionID IN ( SELECT ID FROM GymTrainingProgrammeSchedule WHERE TrainingProgrammeID = @ID )

		DELETE FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID = @ID

		DELETE FROM GymTrainingProgrammePaymentSchedule
			WHERE TrainingProgrammeID = @ID

		UPDATE GymTrainingProgrammes
			SET ProgrammeStatusID = 'Created'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE GymTrainingProgrammes_Create
CREATE PROCEDURE [dbo].[GymTrainingProgrammes_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ProgrammeStatusID					VARCHAR(50)				DECLARE @TransDate								DATE
	DECLARE @TrainingTypeID						INT						DECLARE @Employees								NVARCHAR(MAX)
	DECLARE @NumberOfSessions					INT						DECLARE @StartDate								DATE
	DECLARE @EndDate							DATE					DECLARE @FromTime								DATETIME
	DECLARE @ToTime								DATETIME				DECLARE @DurationSessionInMinutes				INT	
	DECLARE @DurationSessionInHours				DECIMAL(18,3)			DECLARE @Amount									DECIMAL(18,6)
	DECLARE @CurrencyID							VARCHAR(4)				DECLARE @TotalCommissionPercentage				DECIMAL(18,6)
	DECLARE @ExchangeRate						DECIMAL(18,6)			DECLARE @MainCurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @LocationID								INT

	DECLARE @DescriptionEn						VARCHAR(250)			DECLARE @DescriptionAr							NVARCHAR(255)

	DECLARE @EmployeesDescriptionEn				NVARCHAR(MAX)			DECLARE @EmployeesDescriptionAr					NVARCHAR(MAX)

	DECLARE @EmpID								INT						DECLARE @NumberOfSessions_PerEmp				INT

	DECLARE @ExpiryPeriodTypeID					VARCHAR(50)				DECLARE @ExpiryPeriodValue						INT
	DECLARE @TotalCommissionPercentageTrainers	DECIMAL(18,6)			DECLARE @CommissionPercentage_PerEmp			DECIMAL(18,6)

	DECLARE @ProgrammeSchedule					INT						DECLARE @TrainingProgrammeScheduleID			INT

	DECLARE @FromDate							DATE					DECLARE @ToDate									DATE
	DECLARE @PeriodTypeID						VARCHAR(50)				DECLARE @PeriodValue							INT

	DECLARE @Price								DECIMAL(18,6)			DECLARE @GracePeriodToPay						INT
	DECLARE @PeriodTypeID_PS					VARCHAR(50)				DECLARE @PeriodValue_PS							INT
	DECLARE @MainCurrencyPrice					DECIMAL(18,6)

	DECLARE @LogDate							DATETIME

	DECLARE @TransCount							INT						DECLARE @ErrorMessage							NVARCHAR(250)

	SELECT	@ProgrammeStatusID		= ProgrammeStatusID			, @TransDate					= TransDate					,
			@TrainingTypeID			= TrainingTypeID			, @Employees					= Employees					,
			@NumberOfSessions		= NumberOfSessions			, @StartDate					= StartDate					, 
			@EndDate				= EndDate					, @FromTime						= FromTime					, 
			@ToTime					= ToTime					, @DurationSessionInMinutes		= DurationSessionInMinutes	, 
			@DurationSessionInHours	= DurationSessionInHours	, @Amount						= Amount					,
			@CurrencyID				= CurrencyID				, @TotalCommissionPercentage	= TotalCommissionPercentage	,
			@LocationID				= LocationID
		FROM GymTrainingProgrammes
	WHERE ID = @ID
	
	SELECT	@ExpiryPeriodTypeID					= ExpiryPeriodTypeID							,
			@ExpiryPeriodValue					= ExpiryPeriodValue								,
			@TotalCommissionPercentageTrainers	= ISNULL(TotalCommissionPercentageTrainers,0)
		FROM GymTrainingTypes
	WHERE ID = @TrainingTypeID

	IF @ProgrammeStatusID = 'Created'
	BEGIN

		--- (VALIDATION 1 ): CHECK IF THE CUREENCY IS NULL
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 2 ): CHECK IF THE MAIN CUREENCY IS NULL
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 3 ): CHECK IF THE EXCHANGE RATE IS NULL
		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE GymTrainingProgrammes
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate
		WHERE ID = @ID

		--### @Employees
		SELECT @ID AS TrainingID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
			FROM HrEmpTable
		WHERE ISNULL(@Employees , '')													<> ''
		  AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	=  1

		IF ISNULL(@Employees , '') = ''
		BEGIN

			SET @Employees				= NULL
			SET @EmployeesDescriptionEn	= 'All'
			SET @EmployeesDescriptionAr	= 'الكل'

		END

		ELSE
		BEGIN
	
			SET @EmployeesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Employees
											ORDER BY DescriptionEn
											FOR XML PATH(''))

			IF @LanguageID = 2
				SET @EmployeesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #Employees
												ORDER BY DescriptionEn
												FOR XML PATH(''))

		END

		---- -------- (STEP 1 ) : FETCH EMPLOYEES --------- -----------
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(EmpID)
				FROM #Employees

			IF ISNULL(@TransCount,0) = 0
				SET @TransCount = 0

			SET @CommissionPercentage_PerEmp			= @TotalCommissionPercentageTrainers / @TransCount

			SET @NumberOfSessions_PerEmp				= @NumberOfSessions	/ @TransCount

			INSERT INTO GymTrainingProgrammeTrainers
				(	CompanyID						, EmpID					, NumberOfSessions			,
					CommissionPercentage			,TrainingProgrammeID	)

			SELECT	@CompanyID						, EmpID					, @NumberOfSessions_PerEmp	,
					@CommissionPercentage_PerEmp	, @ID
				FROM #Employees

		END

		---- -------- (STEP 2 ) : FETCH SESSIONS --------- -----------
		BEGIN

			SET @FromDate = @StartDate
			
			DECLARE Employees CURSOR FOR
				SELECT	EmpID
					FROM #Employees

			OPEN Employees

			FETCH NEXT FROM Employees INTO @EmpID

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				DECLARE GymTrainingTypesSessions CURSOR FOR
					SELECT	PeriodTypeID	, PeriodValue
						FROM GymTrainingTypeSessions
							WHERE TrainingTypeID = @TrainingTypeID

				OPEN GymTrainingTypesSessions

				FETCH NEXT FROM GymTrainingTypesSessions INTO @PeriodTypeID, @PeriodValue

				WHILE @@FETCH_STATUS = 0
				BEGIN

					IF @PeriodTypeID = 'Daily'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Weekly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Monthly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Yearly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )
					
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM GymTrainingProgrammeSchedule
					WHERE EmpID					= @EmpID
					  AND TrainingProgrammeID	= @ID

					IF ISNULL(@TransCount , 0) < @NumberOfSessions_PerEmp
					BEGIN

							INSERT INTO GymTrainingProgrammeSchedule
									(	CompanyID					, SessionDate				, ConflictTime			,
										DurationInMinutes			, DurationInHours			, EmpID					,
										FromTime					, ToTime					, LocationID			, 
										TrainingProgrammeID	)

							VALUES	(	@CompanyID					, @ToDate					, 0						,
										@DurationSessionInMinutes	, @DurationSessionInHours	, @EmpID				,
										@FromTime					, @ToTime					, @LocationID			, 
										@ID					)

						SET @FromDate = DATEADD (DAY , 1 , @ToDate)

						SET @TrainingProgrammeScheduleID = SCOPE_IDENTITY()

						EXECUTE GymTrainingProgrammeSchedule_Create	NULL , @TrainingProgrammeScheduleID , @CompanyID , @UserID , @LanguageID

					END

					SET @FromDate = @ToDate

					FETCH NEXT FROM GymTrainingTypesSessions INTO @PeriodTypeID, @PeriodValue

				END

				CLOSE GymTrainingTypesSessions
				DEALLOCATE GymTrainingTypesSessions
		
				FETCH NEXT FROM Employees INTO @EmpID

			END

			CLOSE Employees
			DEALLOCATE Employees
			
			DROP TABLE #Employees

		END

		DECLARE GymTrainingProgrammeSchedule CURSOR FOR
			SELECT ID
				FROM GymTrainingProgrammeSchedule
					WHERE TrainingProgrammeID = @ID

		OPEN GymTrainingProgrammeSchedule
		FETCH NEXT FROM GymTrainingProgrammeSchedule INTO @ProgrammeSchedule

		WHILE @@FETCH_STATUS = 0
		BEGIN

			EXECUTE GymTrainingProgrammeSchedule_Create NULL , @ProgrammeSchedule , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM GymTrainingProgrammeSchedule INTO @ProgrammeSchedule

		END

		CLOSE GymTrainingProgrammeSchedule
		DEALLOCATE GymTrainingProgrammeSchedule
		
		BEGIN

			DECLARE GymTrainingPaymentScheduleTypes CURSOR FOR
				SELECT	Price			,
						PeriodTypeID	, PeriodValue	, GracePeriodToPay
					FROM GymTrainingTypePaymentSchedule
						WHERE TrainingTypeID = @TrainingTypeID

			OPEN GymTrainingPaymentScheduleTypes

			FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@Price				, 
																	@PeriodTypeID_PS	, @PeriodValue_PS	, @GracePeriodToPay

			WHILE (@@FETCH_STATUS = 0 )
			BEGIN

				SET @Price	= DBO.Currency_GetRoundedValue(@Price				, @CurrencyID	, -1)

				INSERT INTO GymTrainingProgrammePaymentSchedule
					(	CompanyID		, Amount			, PeriodTypeID			, 
						PeriodValue		, GracePeriodToPay	, TrainingProgrammeID	)

				VALUES
					(	@CompanyID		, @Price			, @PeriodTypeID_PS		, 
						@PeriodValue_PS	, @GracePeriodToPay	, @ID					)

				FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@Price				,
																		@PeriodTypeID_PS	, @PeriodValue_PS	, @GracePeriodToPay

			END

			CLOSE GymTrainingPaymentScheduleTypes
			DEALLOCATE GymTrainingPaymentScheduleTypes

		END
		
		SET @Amount	= DBO.Currency_GetRoundedValue(@Amount	, @CurrencyID	, -1)

		SET @MainCurrencyAmount	= @Amount * @ExchangeRate
		SET @MainCurrencyAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount	, @MainCurrencyID	, -1)

		UPDATE GymTrainingProgrammes
			SET Amount									= @Amount					,
				ProgrammeStatusID						= 'Fetched'					,
				MainCurrencyAmount						= @MainCurrencyAmount		,
				EmployeesDescriptionEn					= @EmployeesDescriptionEn	,
				EmployeesDescriptionAr					= @EmployeesDescriptionAr	,
				TotalAmount								= 0							,
				Settled									= 0							,
				Remaining								= 0							,
				MainCurrencyTotalAmount					= 0							,
				MainCurrencySettled						= 0							,
				MainCurrencyRemaining					= 0							,
				MainCurrencyCommissionAmountPerSession	= 0							,
				MainCurrencyRevenueAmountPerSession		= 0							,
				MainCurrencyTotalCommissionAmount		= 0							,
				MainCurrencyTotalRevenueAmount			= 0
		WHERE ID = @ID

	END

END		


-- SQL_STORED_PROCEDURE GymTrainingProgrammes_Reschedule
CREATE PROCEDURE [dbo].[GymTrainingProgrammes_Reschedule]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ProgrammeStatusID				VARCHAR(50)

	DECLARE @SessionStatusID				VARCHAR(50)
	DECLARE @TrainingProgrammeScheduleID	INT
	DECLARE @EmpID							INT
	DECLARE @SessionDate					DATE
	DECLARE @FromTime						TIME
	DECLARE @ToTime							TIME

	DECLARE @GymSubscriptionID				INT
	DECLARE @SubscriptionStatusID			VARCHAR(50)
	DECLARE @CustID							INT
	DECLARE @EndDate_Sub					DATE
	DECLARE @EndDate_Pro					DATE

	DECLARE @TransCount						INT
	DECLARE @ErrorMessage					NVARCHAR(255)

	SELECT @ProgrammeStatusID = ProgrammeStatusID
		FROM GymTrainingProgrammes
	WHERE ID = @ID

	IF @ProgrammeStatusID IN ( 'Started' , 'Approved' )
	BEGIN

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM GymTrainingProgrammeSchedule TT
		WHERE TrainingProgrammeID = @ID
			AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = TT.EmpID AND ET.EmpStatusID <> 'On Duty')

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are trainers specified in the trainers screen who are not on duty'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM GymTrainingProgrammeTrainers TT
		WHERE TrainingProgrammeID = @ID
		  AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = TT.EmpID AND ET.EmpStatusID <> 'On Duty')

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are trainers specified in the trainers screen who are not on duty'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingProgrammeSchedule
		WHERE TrainingProgrammeID	= @ID
		  AND ConflictTime			 = 1

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There are conflict time in scheduled sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		DECLARE GymTrainingJournalReschedule_ConflictTime CURSOR FOR
			SELECT FromTime , ToTime , SessionDate
				FROM GymTrainingProgrammeSchedule
					WHERE TrainingProgrammeID	= @ID
					  AND FromTime				IS NOT NULL
					  AND ToTime				IS NOT NULL

		OPEN GymTrainingJournalReschedule_ConflictTime
		FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID							= @ID
			  AND FromTime										IS NOT NULL
			  AND ToTime										IS NOT NULL
			  AND SessionDate									= @SessionDate
			  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
			     OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )

			IF ISNULL(@TransCount,0) > 1
			BEGIN

				SET @ErrorMessage = 'There are conflict time in scheduled sessions'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate

		END

		CLOSE GymTrainingJournalReschedule_ConflictTime
		DEALLOCATE GymTrainingJournalReschedule_ConflictTime

		DECLARE TrainingProgrammeSchedule CURSOR FOR
			SELECT ID, EmpID, SessionDate, FromTime, ToTime
				FROM GymTrainingProgrammeSchedule
					WHERE TrainingProgrammeID = @ID

		OPEN TrainingProgrammeSchedule
		FETCH NEXT FROM TrainingProgrammeSchedule INTO @TrainingProgrammeScheduleID, @EmpID, @SessionDate, @FromTime, @ToTime

		WHILE @@FETCH_STATUS = 0
		BEGIN
		
			SELECT @SessionStatusID = SessionStatusID
				FROM GymTrainingScheduleAttendance
			WHERE ProgrammeSessionID = @TrainingProgrammeScheduleID

			IF @SessionStatusID IN ( 'Created' , 'Scheduled' )
			BEGIN

				UPDATE GymTrainingScheduleAttendance
					SET EmpID		= @EmpID		,
						SessionDate	= @SessionDate	,
						FromTime	= @FromTime		, 
						ToTime		= @ToTime
				WHERE ProgrammeSessionID = @TrainingProgrammeScheduleID

				IF	@FromTime	IS NOT NULL
				AND @ToTime		IS NOT NULL
				BEGIN

					UPDATE GymTrainingScheduleAttendance
						SET SessionStatusID = 'Scheduled'
					WHERE ProgrammeSessionID = @TrainingProgrammeScheduleID

				END

			END

			FETCH NEXT FROM TrainingProgrammeSchedule INTO @TrainingProgrammeScheduleID, @EmpID, @SessionDate, @FromTime, @ToTime

		END

		CLOSE TrainingProgrammeSchedule
		DEALLOCATE TrainingProgrammeSchedule

		SELECT @EndDate_Pro = MAX(SessionDate)
			FROM GymTrainingProgrammeSchedule
		WHERE TrainingProgrammeID = @ID 

		DECLARE TrainingRegistrations CURSOR FOR
			SELECT CustID
				FROM GymTrainingRegistrations
					WHERE TrainingProgrammeID = @ID

		OPEN TrainingRegistrations
		FETCH NEXT FROM TrainingRegistrations INTO @CustID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SELECT @GymSubscriptionID = MAX(ID)
				FROM GymSubscription
			WHERE CustID				= @CustID
			  AND SubscriptionStatusID	IN ( 'Active' , 'Freezed' )

			SELECT	@EndDate_Sub			= ISNULL(ExtendedEndDate , EndDate )	,
					@SubscriptionStatusID	= SubscriptionStatusID
				FROM GymSubscription
			WHERE ID = @GymSubscriptionID

			IF @SubscriptionStatusID = 'Freezed'
			BEGIN

				SELECT DATEDIFF(DAY,ISNULL(0-ActualFreezingDays,0),@EndDate_Sub)
					FROM GymSubscription
				WHERE ID = @GymSubscriptionID

			END

			IF @EndDate_Sub IS NULL
			BEGIN

				SET @ErrorMessage = 'There are subscriptions whose expiration date is before the date of the last training session'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك اشتراكات تاريخ انتهاء فاعليتها قبل تاريخ اخر حصة تدريبية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @EndDate_Sub < @EndDate_Pro
			BEGIN

				SET @ErrorMessage = 'There are subscriptions whose expiration date is before the date of the last training session'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك اشتراكات تاريخ انتهاء فاعليتها قبل تاريخ اخر حصة تدريبية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM TrainingRegistrations INTO @CustID

		END

		CLOSE TrainingRegistrations
		DEALLOCATE TrainingRegistrations

	END

END


-- SQL_STORED_PROCEDURE GymTrainingProgrammes_Start
CREATE PROCEDURE [dbo].[GymTrainingProgrammes_Start]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ProgrammeStatusID					VARCHAR(50)			DECLARE @TrainingTypeID					INT
	DECLARE @NumberOfSessions					INT					DECLARE @TransDate						DATE
	DECLARE @StartDate							DATE				DECLARE @EndDate						DATE
	DECLARE @CommissionPercentage				DECIMAL(18,6)		DECLARE @ActualStartDate				DATE
	DECLARE @DurationSessionInMinutes			INT					DECLARE @DurationSessionInHours			DECIMAL(18,6)
	DECLARE @ActualEndDate						DATE

	DECLARE @ValidationCheck					BIT					DECLARE @ValidationNote					NVARCHAR(MAX)

	DECLARE @Active								BIT
	DECLARE @MaxNumberOfCust					INT					DECLARE @MinNumberOfCust				INT
	DECLARE @NumberOfTrainer					INT
	DECLARE @TCPercentageTrainers				DECIMAL(18,6)		DECLARE @NumberOfSessions_Type			INT
	DECLARE @GracePeriodToCancel				INT					DECLARE @ExpiryPeriodValue				INT
	DECLARE @ExpiryPeriodTypeID					VARCHAR(50)			DECLARE @DurationSessionInHours_Type	DECIMAL(18,3)
	DECLARE @DurationSessionInMinutes_Type		INT					DECLARE @MaxCountOfSessionPerDay		INT
	DECLARE @PricePerOneHour					DECIMAL(18,6)		DECLARE @ForSubscribers					BIT

	DECLARE @GymSubscriptionID					INT					DECLARE @TrainingRegistrationID			INT
	DECLARE @CustID								INT

	DECLARE @FromTime							TIME				DECLARE @ToTime							TIME
	DECLARE @SessionDate						DATE

	DECLARE @ScheduleAttendanceID				INT					DECLARE @TrainingSessionID				INT

	DECLARE @EmpID								INT

	DECLARE @TrainingProgrammeScheduleID		INT

	DECLARE @TotalCommissionPercentage			DECIMAL(18,6)		DECLARE @TotalNumberOfSessions			INT

	DECLARE @TransCount							INT					DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@ProgrammeStatusID		= ProgrammeStatusID			, @TrainingTypeID			= TrainingTypeID			,
			@NumberOfSessions		= NumberOfSessions			, @TransDate				= TransDate					,
			@StartDate				= StartDate					, @EndDate					= EndDate					,
			@DurationSessionInHours	= DurationSessionInHours	, @DurationSessionInMinutes	= DurationSessionInMinutes	,
			@CommissionPercentage	= TotalCommissionPercentage	, @ActualStartDate			= ActualStartDate			,
			@ValidationNote			= ValidationNote			, @ValidationCheck			= ISNULL(ValidationCheck,0)
		FROM GymTrainingProgrammes
	WHERE ID = @ID

	IF @ProgrammeStatusID  = 'Approved'
	BEGIN

		SELECT	@Active							= ISNULL(Active, 0)					, @NumberOfTrainer			= NumberOfTrainer			, 
				@MaxNumberOfCust				= MaxNumberOfCust					, @MinNumberOfCust			= MinNumberOfCust			,
				@TCPercentageTrainers			= TotalCommissionPercentageTrainers	, @GracePeriodToCancel		= GracePeriodToCancel		, 
				@NumberOfSessions_Type			= NumberOfSessions					, 
				@ExpiryPeriodTypeID				= ExpiryPeriodTypeID				, @ExpiryPeriodValue		= ExpiryPeriodValue			, 
				@DurationSessionInMinutes_Type	= DurationSessionInMinutes			, @ForSubscribers			= ISNULL(ForSubscribers,0)	,
				@DurationSessionInHours_Type	= DurationSessionInHours			, 
				@PricePerOneHour				= PricePerOneHour					, @MaxCountOfSessionPerDay	= MaxCountOfSessionPerDay
			FROM GymTrainingTypes
		WHERE ID = @TrainingTypeID

		IF CONVERT(DATE, @TransDate) > CONVERT (DATE, @StartDate)
		BEGIN

			SET @ErrorMessage = 'Transaction date should be before start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ حركة التدريب لابد ان يكون قبل بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF CONVERT(DATE, @StartDate) > CONVERT(DATE, @EndDate)
		BEGIN

			SET @ErrorMessage = 'End date should be after start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ انتهاء فاعلية التدريب لا بد أن يكون بعد بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @Active <> 1
		BEGIN

			SET @ErrorMessage = 'This training type is not active'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا النوع من التدريبات غير فعال'
	
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @NumberOfSessions <> @NumberOfSessions_Type
		BEGIN

			SET @ErrorMessage = 'Number of training sessions specified is not equal to the number of training sessions in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الحصص التدريبية المحددة لا يساوي عدد الجلسات التدريبية في المعتمد في شاشة أنواع التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TCPercentageTrainers <> @CommissionPercentage
		BEGIN

			SET @ErrorMessage = 'Total commission percentage for trainers specified is not equal to the total commission percentage in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع نسبة العمولة للمدربين في المحدد لا يساوي مجموع نسبة العمولة المعتمد في شاشة أنواع التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @DurationSessionInHours_Type <> @DurationSessionInHours
		BEGIN

			SET @ErrorMessage = 'Duration session in hours is not equal to the duration session in hours in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مدة الجلسة الواحدة بالساعات لا يساوي مدة الجلسة المحددة بالساعات في شاشة انواع التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @DurationSessionInMinutes_Type <> @DurationSessionInMinutes
		BEGIN

			SET @ErrorMessage = 'Duration session in minutes is not equal to the duration session in hours in the training tyeps'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مدة الجلسة الواحدة بالدقائق لا يساوي مدة الجلسة المحددة بالدقائق في شاشة انواع التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @ForSubscribers = 1
		BEGIN

			SELECT *
				INTO #GymTrainingRegistrations
				FROM GymTrainingRegistrations
			WHERE TrainingProgrammeID = @ID

			DECLARE EndDate CURSOR FOR
				SELECT GymSubscriptionID , ID , CustID
					FROM #GymTrainingRegistrations

			OPEN EndDate
			FETCH NEXT FROM EndDate INTO @GymSubscriptionID , @TrainingRegistrationID , @CustID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SELECT @EndDate = CONVERT(DATE,EndDate)
					FROM GymSubscription
				WHERE ID = @GymSubscriptionID

				SET @ActualStartDate = CONVERT(DATE,GETDATE())

				IF @ExpiryPeriodTypeID = 'Daily'
				BEGIN

					SET @ActualEndDate = DATEADD(DAY,@ExpiryPeriodValue,@ActualStartDate)

				END

				ELSE
				IF @ExpiryPeriodTypeID = 'Monthly'
				BEGIN
				
					SET @ActualEndDate = DATEADD(MONTH,@ExpiryPeriodValue,@ActualStartDate)

				END

				IF	@EndDate			< @ActualEndDate
				AND @ValidationCheck	= 0
				AND @ValidationNote		IS NULL
				BEGIN

					SET @ErrorMessage = 'There are subscriptions have end date after end training programme'
											+ ' , are you sure to start programme? please check validation check'

					IF @LanguageID = 2
						SET @ErrorMessage = 'هناك اشتراكات لها تاريخ انتهاء بعد انتهاء برنامج التدريب'
											+ ' , هل أنت متأكد من بدء البرنامج? '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				FETCH NEXT FROM EndDate INTO @GymSubscriptionID , @TrainingRegistrationID , @CustID

			END

			CLOSE EndDate
			DEALLOCATE EndDate

			DROP TABLE #GymTrainingRegistrations

		END

		SELECT *
			INTO #GymTrainingProgrammeTrainers
			FROM GymTrainingProgrammeTrainers
		WHERE TrainingProgrammeID = @ID

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM #GymTrainingProgrammeTrainers
		WHERE TrainingProgrammeID = @ID

		IF ISNULL(@TransCount , 0) = 0 
		BEGIN

			SET @ErrorMessage = 'There are no trainers specified in the trainers screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد مدربين محددين في شاشة المدربين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@TransCount,0) <> @NumberOfTrainer
		BEGIN

			SET @ErrorMessage = 'Number of trainers specified does not equal the number of trainers approved for this type of training'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد المدربين المحددين لا يساوي عدد المدربين المعتمدين لهذا النوع من التدريبات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SELECT	@TotalCommissionPercentage	= SUM(CommissionPercentage)	,
				@TotalNumberOfSessions		= SUM(NumberOfSessions)
			FROM #GymTrainingProgrammeTrainers
		WHERE TrainingProgrammeID = @ID

		IF @TotalNumberOfSessions <> @NumberOfSessions
		BEGIN

			SET @ErrorMessage = 'Number of training sessions in the main is not equal to the total number of training sessions in the trainers screen '

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد حصص التدريب في الرئيسية لا يساوي مجموع عدد حصص التدريب في شاشة المدربين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TotalCommissionPercentage <> @CommissionPercentage 
		BEGIN

			SET @ErrorMessage = 'Total commission percentage for trainers in the main is not equal to the total commission percentage in the trainers screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع نسبة العمولة للمدربين في الرئيسية لا يساوي مجموع نسبة العمولة في شاشة المدربين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM #GymTrainingProgrammeTrainers TT
		WHERE TrainingProgrammeID = @ID
		  AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = TT.EmpID AND ET.EmpStatusID <> 'On Duty')

		IF ISNULL(@TransCount , 0) > 0 
		BEGIN

			SET @ErrorMessage = 'There are trainers specified in the trainers screen who are not on duty'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		DROP TABLE #GymTrainingProgrammeTrainers
		
		DECLARE GymTrainingSchedule CURSOR FOR
			SELECT EmpID
				FROM GymTrainingProgrammeSchedule
					WHERE TrainingProgrammeID = @ID

		OPEN GymTrainingSchedule
		FETCH NEXT FROM GymTrainingSchedule INTO @EmpID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SELECT @NumberOfSessions = NumberOfSessions
				FROM GymTrainingProgrammeTrainers
			WHERE TrainingProgrammeID	= @ID
			  AND EmpID					= @EmpID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID	= @ID
			  AND EmpID					= @EmpID

			IF @NumberOfSessions <> @TransCount
			BEGIN

				SET @ErrorMessage = 'There are trainers whose number of sessions has been defined in the training schedule screen is'
										+ ' not equal to the number of sessions in the trainers screen'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك مدربين تم تعريف عدد الحصص لهم في شاشة جدولة التدريب لا يساوي عدد الحصص في شاشة المدربين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM GymTrainingSchedule INTO @EmpID

		END

		CLOSE GymTrainingSchedule
		DEALLOCATE GymTrainingSchedule

		DECLARE GymTrainingJournalReschedule_ConflictTime CURSOR FOR
			SELECT FromTime , ToTime , SessionDate , ID
				FROM GymTrainingProgrammeSchedule
					WHERE TrainingProgrammeID = @ID

		OPEN GymTrainingJournalReschedule_ConflictTime
		FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate  , @TrainingProgrammeScheduleID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID							= @ID
			  AND FromTime										IS NOT NULL
			  AND ToTime										IS NOT NULL
			  AND SessionDate									= @SessionDate
			  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
			     OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )

			IF ISNULL(@TransCount,0) > 1
			BEGIN

				SET @ErrorMessage = 'There are conflict time in scheduled sessions'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT	@TransCount	= COUNT(ID)
				FROM GymTrainingProgrammeSchedule TT
			WHERE TrainingProgrammeID = @ID
			  AND EXISTS(SELECT 1 FROM HrEmpTable ET WHERE ET.ID = TT.EmpID AND ET.EmpStatusID <> 'On Duty')

			IF ISNULL(@TransCount , 0) > 0 
			BEGIN

				SET @ErrorMessage = 'There are trainers specified in the trainers screen who are not on duty'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد مدربين تم تحديدهم حالتهم ليست في الخدمة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID	= @ID
			  AND SessionDate			= @SessionDate

			IF ISNULL(@TransCount,0) > @MaxCountOfSessionPerDay
			BEGIN

				SET @ErrorMessage = 'The number of sessions allowed per day has been exceeded'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تم تجاوز عدد الجلسات المسموح بها في اليوم الواحد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingProgrammeSchedule
			WHERE TrainingProgrammeID							<> @ID
			  AND FromTime										IS NOT NULL
			  AND ToTime										IS NOT NULL
			  AND SessionDate									= @SessionDate
			  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
			     OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				UPDATE GymTrainingProgrammeSchedule
					SET ConflictTime = 1
				WHERE ID = @TrainingProgrammeScheduleID

			END

			EXECUTE GymTrainingProgrammeSchedule_Create	NULL , @TrainingProgrammeScheduleID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM GymTrainingJournalReschedule_ConflictTime INTO @FromTime , @ToTime , @SessionDate	, @TrainingProgrammeScheduleID

		END

		CLOSE GymTrainingJournalReschedule_ConflictTime
		DEALLOCATE GymTrainingJournalReschedule_ConflictTime
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingProgrammeSchedule
		WHERE TrainingProgrammeID	= @ID
		  AND ConflictTime			 = 1

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There are conflict time in scheduled sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك وقت تعارض في الجلسات المجدولة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingRegistrations
		WHERE TrainingProgrammeID			= @ID
		  AND TrainingRegistrationStatusID	= 'Active'

		IF ISNULL(@TransCount,0) < @MinNumberOfCust
		BEGIN

			SET @ErrorMessage = 'Number of registrations specified to start training for this program is less than what is permitted'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد التسجيلات المحددين لبدأ التدريب لهذا البرنامج اقل من المسموح به'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF ISNULL(@TransCount,0) > @MaxNumberOfCust
		BEGIN

			SET @ErrorMessage = 'Number of registrations specified to start training for this program is more than what is permitted'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد التسجيلات المحددين لبدأ التدريب لهذا البرنامج اكثر من المسموح به'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingRegistrations
		WHERE TrainingProgrammeID			= @ID
		  AND Remaining						> 0
		  AND TrainingRegistrationStatusID	IN ( 'Active' , 'Approved' )

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There are registrations has remaining amount more than zero '

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك تسجيلات لديها المبلغ المتبقي أكثر من الصفر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingScheduleAttendance
		WHERE TrainingProgrammeID = @ID

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			INSERT INTO GymTrainingScheduleAttendance
				(	CompanyID									, SessionStatusID										,
					EmpID										,
					SessionDate									, FromTime												, 
					ToTime										, DescriptionEn											, 
					DescriptionAr								, CurrencyID											, 
					ExchangeRate								, MainCurrencyID										,
					ProgrammeSessionID							, TrainingProgrammeID									, 
					CreatedDate									, CreatedUser											, 
					CommissionAmountPerSession					, RevenueAmountPerSession								,
					MainCurrencyCommissionAmountPerSession		, MainCurrencyRevenueAmountPerSession					,
					AllowanceInstallmentDate					)

			SELECT	@CompanyID									, IIF(TPS.FromTime IS NULL , 'Created' , 'Scheduled')	, 
					TPS.EmpID									,
					SessionDate									, TPS.FromTime											, 
					TPS.ToTime									, NULL													, 
					NULL										, TP.CurrencyID											, 
					TP.ExchangeRate								, TP.MainCurrencyID										,
					TPS.ID										, @ID													, 
					GETDATE()									, @UserID												, 
					TP.MainCurrencyCommissionAmountPerSession	, TP.MainCurrencyRevenueAmountPerSession				,
					TP.MainCurrencyCommissionAmountPerSession	, TP.MainCurrencyRevenueAmountPerSession				,
					SessionDate
				FROM GymTrainingProgrammeSchedule TPS
				INNER JOIN GymTrainingProgrammes TP		ON TP.ID = TPS.TrainingProgrammeID
			WHERE TPS.TrainingProgrammeID = @ID

			DECLARE GymTrainingScheduleAttendance CURSOR FOR
				SELECT ID , ProgrammeSessionID
					FROM GymTrainingScheduleAttendance
						WHERE TrainingProgrammeID = @ID

			OPEN GymTrainingScheduleAttendance
			FETCH NEXT FROM GymTrainingScheduleAttendance INTO @ScheduleAttendanceID , @TrainingSessionID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				INSERT INTO GymTrainingScheduleAttendanceCusts
					(	CompanyID				, CustID				, AttendanceTypeID		, 
						CustomerSignecher		, SubscriptionID		,
						ScheduleAttendanceID	, ProgrammeSessionID		, TrainingProgrammeID	)

				SELECT	@CompanyID				, CustID				, 'Attendance'			,
						NULL					, GymSubscriptionID		,
						@ScheduleAttendanceID	, @TrainingSessionID	, @ID
					FROM GymTrainingRegistrations
				WHERE TrainingProgrammeID			= @ID
				  AND TrainingRegistrationStatusID	= 'Active'

				FETCH NEXT FROM GymTrainingScheduleAttendance INTO @ScheduleAttendanceID , @TrainingSessionID

			END

			CLOSE GymTrainingScheduleAttendance
			DEALLOCATE GymTrainingScheduleAttendance

		END

		UPDATE GymTrainingProgrammes
			SET ProgrammeStatusID	= 'Started'					,
				ActualStartDate		= CONVERT(DATE,GETDATE())
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Programme status should be Approved'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة البرنامج لا بد ان تكون موافقة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GymTrainingProgrammeSchedule_Create
CREATE PROCEDURE [dbo].[GymTrainingProgrammeSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @EmpID					INT				DECLARE @SessionDate			DATE
	DECLARE @FromTime				TIME			DECLARE @ToTime					TIME
	DECLARE @DurationInMinutes		INT				DECLARE @DurationInHours		DECIMAL(18,6)
	DECLARE @ConflictTime			BIT				DECLARE @TrainingProgrammeID	INT
	DECLARE @LocationID				INT

	DECLARE @TransCount				INT

	SELECT	@EmpID				= EmpID				, @SessionDate			= SessionDate			,
			@FromTime			= FromTime			, @ToTime				= ToTime				,
			@DurationInMinutes	= DurationInMinutes	, @DurationInHours		= DurationInHours		,
			@ConflictTime		= ConflictTime		, @TrainingProgrammeID	= TrainingProgrammeID	,
			@LocationID			= LocationID
		FROM GymTrainingProgrammeSchedule
	WHERE ID = @ID

	SET @TransCount = 0

	SELECT @TransCount = COUNT(TS.ID)
		FROM GymTrainingProgrammeSchedule TS
		INNER JOIN GymTrainingProgrammes T ON T.ID = TS.TrainingProgrammeID 
	WHERE TrainingProgrammeID	<> @TrainingProgrammeID
	  AND SessionDate			= @SessionDate
	  AND ( EmpID				= @EmpID
		OR  TS.LocationID		= @LocationID )
	  AND T.ProgrammeStatusID	IN ( 'Started' , 'Approved' ) 

	IF ISNULL(@TransCount,0) > 0
	BEGIN

		DELETE FROM GymTrainingProgrammeScheduleTrainerConflictTime
			WHERE TrainingProgrammeSessionID = @ID

		INSERT INTO GymTrainingProgrammeScheduleTrainerConflictTime
			(	CompanyID					, EmpID							, SessionDate			,
				FromTime					, ToTime						, DurationInMinutes		,
				DurationInHours				, TrainingProgrammeSessionID	, TrainingProgrammeID	)

		SELECT	@CompanyID					, EmpID							, SessionDate			,
				CONVERT(TIME,TS.FromTime)	, CONVERT(TIME,TS.ToTime)		, DurationInMinutes		,
				DurationInHours				, @ID							, TrainingProgrammeID
			FROM GymTrainingProgrammeSchedule TS
			INNER JOIN GymTrainingProgrammes T ON T.ID = TS.TrainingProgrammeID
		WHERE TrainingProgrammeID	<> @TrainingProgrammeID
		  AND SessionDate			= @SessionDate
		  AND ( EmpID				= @EmpID
		    OR  TS.LocationID		= @LocationID )
		  AND T.ProgrammeStatusID	IN ( 'Started' , 'Approved' )
		  AND TS.FromTime			IS NOT NULL
		  AND TS.ToTime				IS NOT NULL

	END
	
	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymTrainingProgrammeScheduleTrainerConflictTime
	WHERE ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
		OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )
	  AND TrainingProgrammeSessionID					= @ID

	IF ISNULL(@TransCount,0) = 0
	BEGIN

		UPDATE GymTrainingProgrammeSchedule
			SET ConflictTime = 0
		WHERE ID = @ID

	END

	ELSE IF ISNULL(@TransCount,0) > 0
	BEGIN

		UPDATE GymTrainingProgrammeSchedule
			SET ConflictTime = 1
		WHERE ID = @ID

	END
	
END


-- SQL_STORED_PROCEDURE GymTrainingRegistration_Activate

CREATE PROCEDURE [dbo].[GymTrainingRegistration_Activate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TrainingRegistrationStatusID	VARCHAR(50)			
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)
	DECLARE @Settled						DECIMAL(18,6)

	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@TrainingRegistrationStatusID	= TrainingRegistrationStatusID	,
			@NetTotalAfterTax				= NetTotalAfterTax				,
			@Settled						= Settled
		FROM GymTrainingRegistrations
	WHERE ID = @ID

	IF	@TrainingRegistrationStatusID	= 'Approved'
	AND @NetTotalAfterTax				= 0
	AND @Settled						= 0
	BEGIN

		UPDATE GymTrainingRegistrations
			SET TrainingRegistrationStatusID = 'Active'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Training registration status should be Approved and net total after tax equal Zero'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة التسجيل للتدريب لابد أن تكون موافقة وقيمة المبلغ بعد احتساب الضريبة يساوي صفر'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_Clear
CREATE PROCEDURE[dbo].[GymTrainingRegistration_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @GymTrainingID			INT
	DECLARE	@TrainingStatusID		VARCHAR(50)
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT @TrainingStatusID = TrainingRegistrationStatusID
		FROM GymTrainingRegistrations
	WHERE ID = @ID

	IF @TrainingStatusID IN ( 'Fetched' , 'Created' )
	BEGIN
		
		DELETE FROM GymTrainingRegistrationPaymentSchedule
			WHERE TrainingRegistrationID = @ID

		UPDATE	GymTrainingRegistrations
			SET	TrainingRegistrationStatusID = 'Created'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد أن تكون الحالة جلب '

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
	
	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_Create
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingRegistration_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TrainingCode							VARCHAR(50)				DECLARE @TransDate								DATE	
	DECLARE	@TrainingRegistrationStatusID			VARCHAR(50)				DECLARE @TrainingTypeID							INT
	DECLARE @DescriptionEn							VARCHAR(250)			DECLARE @DescriptionAr							NVARCHAR(250)
	DECLARE @CustID									INT						DECLARE @TrainingProgrammeID					INT
	DECLARE	@StartDate								DATE					DECLARE @EndDate								DATE
	DECLARE @DurationSessionInHours					DECIMAL(18,6)
	DECLARE @Customers_Other						VARCHAR(MAX)			DECLARE @TrainingCustID							INT

	DECLARE @InclusiveTax							BIT

	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE @NumberOfSessions						INT
	DECLARE	@Amount									DECIMAL(18,6)
	DECLARE @CommissionPercentage					DECIMAL(18,6)			DECLARE @CommissionAmountPerSession				DECIMAL(18,6)
	DECLARE @Settled								DECIMAL(18,6)
	DECLARE	@FeesAmount								DECIMAL(18,6)			DECLARE @SettledFeesAmount						DECIMAL(18,6)
	DECLARE	@RemainingFeesAmount					DECIMAL(18,6)			DECLARE @Remaining								DECIMAL(18,6)
	DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)			DECLARE @DiscountPercentage						DECIMAL(18,6)
	DECLARE	@TotalDiscount							DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE	@TaxGroupID								INT						DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)			DECLARE @RevenueAmountPerSession				DECIMAL(18,6)
	DECLARE @MCTotalDiscount						DECIMAL(18,6)

	DECLARE	@ExchangeRate							DECIMAL(18,6)			DECLARE @MainCurrencyID							VARCHAR(4)			
	DECLARE	@MainCurrencyAmount						DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE	@MainCurrencyTaxAmount					DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @MainCurrencyRevenueAmountPerSession	DECIMAL(18,6)			DECLARE @MainCurrencyPrice						DECIMAL(18,6)
	DECLARE @MainCurrencyCommissionAmountPerSession	DECIMAL(18,6)			DECLARE @MCClaimedAmount						DECIMAL(18,6)

	DECLARE @MainCurrencyNetTotalBeforeDiscount		DECIMAL(18,6)			DECLARE @MainCurrencyTotalDiscount				DECIMAL(18,6)
	
	DECLARE	@TotalTaxAmount							DECIMAL(18,6)			DECLARE	@TotalMainCurrencyTaxAmount				DECIMAL(18,6)
	DECLARE	@TotalNetTotalAfterTax					DECIMAL(18,6)			DECLARE @TotalMainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE	@TotalRemaining							DECIMAL(18,6)			DECLARE @TotalMainCurrencyRemaining				DECIMAL(18,6)

	DECLARE @RegistrationPaymentSchedule			INT
	--DECLARE @Amount									DECIMAL(18,6)
	--DECLARE @MainCurrencyAmount						DECIMAL(18,6)			DECLARE	@MainCurrencyRemaining					DECIMAL(18,6)

	DECLARE @EndDate_T								DATE
	DECLARE	@NumberOfCust							INT						DECLARE	@NumberOfSessions_T						INT
	DECLARE	@DurationSessionInMinutes_T				INT						DECLARE	@DurationSessionInHours_T				DECIMAL(18,6)
	DECLARE	@PricePerOneHour						DECIMAL(18,6)			DECLARE @Amount_T								DECIMAL(18,6)
	DECLARE	@ExpiryPeriodTypeID						VARCHAR(50)				DECLARE	@ExpiryPeriodValue						INT
	DECLARE	@TotalCommissionPercentageTrainers		DECIMAL(18,6)			DECLARE	@TaxGroupID_T							INT

	DECLARE @SeqToDate								INT						DECLARE @Price									DECIMAL(18,6)
	DECLARE @PeriodTypeID							VARCHAR(50)				DECLARE @PeriodValue							INT
	DECLARE @GracePeriodToPay						INT

	DECLARE @TrainingSeqID							INT
	DECLARE @AfterSession							INT						DECLARE @Seq									INT
	DECLARE @FromDate								DATE					DECLARE @ToDate									DATE
	DECLARE @PercentageFromPrice					DECIMAL(18,6)			DECLARE @Amount_Ps								DECIMAL(18,6)

	DECLARE @TrainingSessionID						INT						DECLARE @SessionDate							DATETIME

	DECLARE @GymSubscriptionID						INT						DECLARE @EndDateSchedule						DATETIME
	DECLARE @EndDate_Sub							DATE					DECLARE @DaysToBeInactive						INT
	DECLARE @EndDateOfSubscription					DATETIME				DECLARE @ExtendedEndDate						DATE

	DECLARE @TransCount								INT						DECLARE @ErrorMessage							VARCHAR(255)

	SELECT	@TrainingCode					= Code							, @TransDate					= TransDate							, 
			@CustID							= CustID						, @TrainingProgrammeID			= TrainingProgrammeID				,
			@TrainingRegistrationStatusID	= TrainingRegistrationStatusID	,
			@DescriptionEn					= DescriptionEn					, @DescriptionAr				= DescriptionAr						,
			@StartDate						= CONVERT(DATE,StartDate)		, @EndDate						= CONVERT(DATE,EndDate)				, 
			@CurrencyID						= CurrencyID					, @NumberOfSessions				= NumberOfSessions					,  
			@CommissionPercentage			= TotalCommissionPercentage		,
			@Amount							= Amount						, @Settled						= Settled							, 
			@FeesAmount						= FeesAmount					, @SettledFeesAmount			= SettledFeesAmount					, 
			@RemainingFeesAmount			= RemainingFeesAmount			, @Remaining					= Remaining							, 
			@NetTotalBeforeDiscount			= NetTotalBeforeDiscount		, @DiscountPercentage			= ISNULL(DiscountPercentage,0)		, 
			@TotalDiscount					= TotalDiscount					, @NetTotalAfterDiscount		= NetTotalAfterDiscount				, 
			@NetTotalAfterTax				= NetTotalAfterTax				, @ExchangeRate					= ExchangeRate
		FROM GymTrainingRegistrations
	WHERE ID = @ID
	
	SELECT	@DurationSessionInMinutes_T			= DurationSessionInMinutes				,
			@NumberOfSessions_T					= NumberOfSessions						,
			@Amount_T							= AMOUNT								,
			@TotalCommissionPercentageTrainers	= ISNULL(TotalCommissionPercentage,0)	,
			@TrainingTypeID						= TrainingTypeID
		FROM GymTrainingProgrammes
	WHERE ID = @TrainingProgrammeID

	SELECT @InclusiveTax = InclusiveTax
		FROM GymTrainingTypes
	WHERE ID = @TrainingTypeID

	IF @TrainingRegistrationStatusID = 'Created'
	BEGIN

		IF @TrainingCode = '****'
		BEGIN

			SELECT @TrainingSeqID = TrainingSeqID
				FROM GymParameter
			WHERE ID = 1

			IF @TrainingSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Fleet training sequence is not defined in gym parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم التدريب غير معرف فى متغيرات النادي' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			EXECUTE SysSequences_GenerateSequence	@TrainingSeqID				,
													@CompanyID					, @TransDate			, 
													@TrainingCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END	

			UPDATE GymTrainingRegistrations
				SET Code = @TrainingCode
			WHERE ID = @ID

		END

		--- (VALIDATION 3 ): CHECK IF THE CUREENCY IS NULL
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 4 ): CHECK IF THE MAIN CUREENCY IS NULL
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 5 ): CHECK IF THE EXCHANGE RATE IS NULL
		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-------- (STEP 3) : UPDATE MAIN CURRENCY  -------------
		UPDATE GymTrainingRegistrations
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate							
		WHERE ID = @ID
		
		IF @NumberOfSessions_T <> @NumberOfSessions
			SET @NumberOfSessions = @NumberOfSessions_T

		-------- (STEP 5) : CALCULATIONS -------------
		BEGIN

			SET @DurationSessionInHours = @DurationSessionInMinutes_T / 60.00
			SET @DurationSessionInHours = ROUND(@DurationSessionInHours,3)

			SET @Amount		= DBO.Currency_GetRoundedValue(@Amount		, @CurrencyID, -1)
			SET @Amount_T	= DBO.Currency_GetRoundedValue(@Amount_T	, @CurrencyID, -1)

			IF @Amount_T <> @Amount
			BEGIN

				SET @ErrorMessage = 'The amount defined in the Gym setup is not equal to the defined amount in training screen'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المعرف في اعدادات النادي لا يساوي المبلغ المعرف على شاشة التدريب'

				RAISERROR(@ErrorMessage , 18 , 1)    
				RETURN

			END

			ELSE IF @Amount = @Amount_T
			BEGIN

				IF @Amount <= 0 
				BEGIN

					SET @Amount				= 0
					SET @TotalDiscount		= 0
					SET	@DiscountPercentage	= 0

				END

				SET @NetTotalBeforeDiscount	= @Amount 

				SET @NetTotalBeforeDiscount	= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

				SET @TotalDiscount = 0

				IF @Amount > 0 
				BEGIN

					IF ISNULL (@DiscountPercentage , 0 ) >= 0 
					BEGIN

						IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
						BEGIN

							SET @DiscountPercentage = 0
							SET @TotalDiscount		= 0

						END

						SET @TotalDiscount = @NetTotalBeforeDiscount * ISNULL (@DiscountPercentage , 0 ) / 100

					END

					IF @TotalDiscount > 0
					BEGIN

						IF @TotalDiscount > @NetTotalBeforeDiscount OR @TotalDiscount < 0
							SET @TotalDiscount = 0

						SET @DiscountPercentage = @TotalDiscount * 100	/ @NetTotalBeforeDiscount

					END

				END
				
				SET @Amount					= DBO.Currency_GetRoundedValue(@Amount	, @CurrencyID, -1)

				SET @MainCurrencyAmount		= @Amount * @ExchangeRate
				SET @MainCurrencyAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyAmount	, @MainCurrencyID, -1)

				SET @TotalDiscount	= DBO.Currency_GetRoundedValue(@TotalDiscount	, @CurrencyID, -1)
				
				SET @NetTotalAfterDiscount	= @NetTotalBeforeDiscount - @TotalDiscount
				SET @NetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

				SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
				SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)
				
				SET @RevenueAmountPerSession	= @NetTotalAfterDiscount * ( 100 - @TotalCommissionPercentageTrainers) / 100 / @NumberOfSessions
				SET @RevenueAmountPerSession	= DBO.Currency_GetRoundedValue(@RevenueAmountPerSession	, @CurrencyID	, -1)

				SET @MainCurrencyRevenueAmountPerSession	= @RevenueAmountPerSession * @ExchangeRate
				SET @MainCurrencyRevenueAmountPerSession	= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmountPerSession , @MainCurrencyID	, -1)

				SET @CommissionAmountPerSession				= @NetTotalAfterDiscount * @TotalCommissionPercentageTrainers / 100 / @NumberOfSessions
				SET @CommissionAmountPerSession				= DBO.Currency_GetRoundedValue(@CommissionAmountPerSession	, @CurrencyID, -1)

				SET @MainCurrencyCommissionAmountPerSession	= @CommissionAmountPerSession * @ExchangeRate
				SET @MainCurrencyCommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@MainCurrencyCommissionAmountPerSession	, @MainCurrencyID, -1)

				UPDATE GymTrainingRegistrations
					SET Amount									= ISNULL(@Amount									,0)	,
						NetTotalBeforeDiscount					= ISNULL(@NetTotalBeforeDiscount					,0)	,
						TotalDiscount							= ISNULL(@TotalDiscount								,0)	,
						NetTotalAfterDiscount					= ISNULL(@NetTotalAfterDiscount						,0)	,
						NetTotalBeforeTax						= ISNULL(@NetTotalAfterDiscount						,0)	,
						TaxAmount								= ISNULL(@TaxAmount									,0)	,
						NetTotalAfterTax						= ISNULL(@NetTotalAfterDiscount						,0)	,
						Settled									= 0														,
						FeesAmount								= 0														,
						SettledFeesAmount						= 0														,
						RemainingFeesAmount						= 0														,
						MainCurrencyAmount						= ISNULL(@MainCurrencyAmount						,0)	,
						MainCurrencySettled						= 0														,
						MainCurrencyNetTotalAfterDiscount		= ISNULL(@MainCurrencyNetTotalAfterDiscount			,0)	,
						MainCurrencyNetTotalBeforeTax			= ISNULL(@MainCurrencyNetTotalAfterDiscount			,0)	,
						MainCurrencyTaxAmount					= ISNULL(@MainCurrencyTaxAmount						,0)	,
						MainCurrencyNetTotalAfterTax			= ISNULL(@MainCurrencyNetTotalAfterTax				,0)	,
						MainCurrencyFeesAmount					= 0														,
						MainCurrencySettledFeesAmount			= 0														,
						MainCurrencyRemainingFeesAmount			= 0														,
						TotalRevenueAmount						= 0														,
						MainCurrencyTotalRevenueAmount			= 0														,
						RevenueAmountPerSession					= ISNULL(@RevenueAmountPerSession					,0)	,
						MainCurrencyRevenueAmountPerSession		= ISNULL(@MainCurrencyRevenueAmountPerSession		,0)	,
						CommissionAmountPerSession				= ISNULL(@CommissionAmountPerSession				,0)	,
						MainCurrencyCommissionAmountPerSession	= ISNULL(@MainCurrencyCommissionAmountPerSession	,0)	,
						TotalCommissionAmount					= 0														,
						MainCurrencyTotalCommissionAmount		= 0
				WHERE ID = @ID

			END
			
		END

		BEGIN

			SET @FromDate = @StartDate

			DECLARE GymTrainingPaymentScheduleTypes CURSOR FOR
				SELECT	Amount			,
						PeriodTypeID	, PeriodValue	, GracePeriodToPay
					FROM GymTrainingProgrammePaymentSchedule
						WHERE TrainingProgrammeID = @TrainingProgrammeID

			OPEN GymTrainingPaymentScheduleTypes

			FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@Price			, 
																	@PeriodTypeID	, @PeriodValue	, @GracePeriodToPay

			WHILE (@@FETCH_STATUS = 0 )
			BEGIN

				SET @Price				= DBO.Currency_GetRoundedValue(@Price				, @CurrencyID	, -1)

				SET @MainCurrencyPrice	= 0
				SET @MainCurrencyPrice	= @Price * @ExchangeRate
				SET @MainCurrencyPrice	= DBO.Currency_GetRoundedValue(@MainCurrencyPrice	, @MainCurrencyID	, -1)

				IF @PeriodTypeID = 'Daily'
					SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Weekly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Monthly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Yearly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )

				--IF	MONTH(@ToDate)	= 2 
				--AND DAY(@ToDate)	<> ( SELECT DAY(ToDate)
				--								FROM GymTrainingPaymentSchedule
				--							WHERE TrainingID	= @ID )
				--							  --AND Seq			= @SeqToDate - 1 )
				--	SET @ToDate = DATEADD ( DAY , 1 , @ToDate )

				--IF CONVERT(DATE, @ToDate) > CONVERT(DATE, @EndDate) 
				--	SET @ToDate = @EndDate

				INSERT INTO GymTrainingRegistrationPaymentSchedule
					(	CompanyID						, FromDate					, ToDate				, 
						TrainingRegistrationID			, Amount					, Settled				, 
						Remaining						, CurrencyID				, ExchangeRate			, 
						MainCurrencyID					, MainCurrencyAmount		, MainCurrencySettled	, 
						MainCurrencyRemaining			, PaymentSchedualeStatusID	, GracePeriodToPay		,
						TrainingPaymentScheduleStatusID	, PaymentScheduleSource		)

				VALUES
					(	@CompanyID						, @FromDate					, @ToDate				, 
						@ID								, @Price					, 0						, 
						@Price							, @CurrencyID				, @ExchangeRate			, 
						@MainCurrencyID					, @MainCurrencyPrice		, 0						, 
						@MainCurrencyPrice				, 'Created'					, @GracePeriodToPay		,
						'Active'						, 'Training Types'			)

				SET @FromDate = DATEADD (DAY , 1 , @ToDate)

				FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@Price			,
																		@PeriodTypeID	, @PeriodValue	, @GracePeriodToPay

			END

			CLOSE GymTrainingPaymentScheduleTypes
			DEALLOCATE GymTrainingPaymentScheduleTypes

		END
		
		UPDATE GymTrainingRegistrations
			SET TrainingRegistrationStatusID = 'Fetched'
		WHERE ID = @ID
		
		EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymTrainingRegistration'	, @ID			, NULL			,
														NULL						, NULL			, NULL			,
														NULL						, NULL			, NULL			,
														@CompanyID					, @UserID		, @LanguageID

		IF ISNULL(@InclusiveTax,0) = 0
		BEGIN

			SELECT	@TaxAmount						= TaxAmount						,
					@MainCurrencyTaxAmount			= MainCurrencyTaxAmount			,
					@NetTotalAfterTax				= NetTotalAfterTax				,
					@MainCurrencyNetTotalAfterTax	= MainCurrencyNetTotalAfterTax
				FROM GymTrainingRegistrations
			WHERE ID = @ID
		
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingRegistrationPaymentSchedule
			WHERE TrainingRegistrationID = @ID

			IF ISNULL(@TransCount , 0 ) = 1
			BEGIN

				SELECT	@Price					= ISNULL(NetTotalAfterTax				, 0)	,
						@MainCurrencyPrice		= ISNULL(MainCurrencyNetTotalAfterTax	, 0)
					FROM GymTrainingRegistrations
				WHERE ID = @ID

				UPDATE GymTrainingRegistrationPaymentSchedule
					SET Amount					= @Price				,
						Remaining				= @Price				,
						MainCurrencyRemaining	= @MainCurrencyPrice	,
						MainCurrencyAmount		= @MainCurrencyPrice
				WHERE TrainingRegistrationID = @ID
		
			END

			ELSE IF ISNULL(@TransCount , 0 ) > 1
			BEGIN
		
				IF @TotalDiscount = 0
				BEGIN

					SELECT	@Price				= SUM(ISNULL(Amount				, 0))	,
							@MainCurrencyPrice	= SUM(ISNULL(MainCurrencyAmount	, 0))
						FROM GymTrainingRegistrationPaymentSchedule
					WHERE TrainingRegistrationID = @ID

					IF	@Price				<> @NetTotalAfterTax
					AND @MainCurrencyPrice	<> @MainCurrencyNetTotalAfterTax
					BEGIN

						SELECT @RegistrationPaymentSchedule = MAX(ID)
							FROM GymTrainingRegistrationPaymentSchedule
						WHERE TrainingRegistrationID = @ID

						UPDATE GymTrainingRegistrationPaymentSchedule
							SET Amount					= Amount				+ @TaxAmount				,
								Remaining				= Amount				+ @TaxAmount				,
								MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyTaxAmount	,
								MainCurrencyRemaining	= MainCurrencyRemaining	+ @MainCurrencyTaxAmount
						WHERE TrainingRegistrationID	= @ID
						  AND ID						= @RegistrationPaymentSchedule

					END

				END
			
				ELSE IF @TotalDiscount > 0
				BEGIN
		
					SELECT	@Price				= SUM(ISNULL(Amount				, 0))	,
							@MainCurrencyPrice	= SUM(ISNULL(MainCurrencyAmount	, 0))
						FROM GymTrainingRegistrationPaymentSchedule
					WHERE TrainingRegistrationID = @ID

					IF	@Price				<> @NetTotalAfterTax
					AND @MainCurrencyPrice	<> @MainCurrencyNetTotalAfterTax
					BEGIN

						SELECT @RegistrationPaymentSchedule = MAX(ID)
							FROM GymTrainingRegistrationPaymentSchedule
						WHERE TrainingRegistrationID = @ID

						SET @MCTotalDiscount = @TotalDiscount * @ExchangeRate
						SET @MCTotalDiscount = DBO.Currency_GetRoundedValue(@MCTotalDiscount	, @MainCurrencyID	, -1)

						UPDATE GymTrainingRegistrationPaymentSchedule
							SET Amount					= Amount				+ @TaxAmount				- @TotalDiscount	,
								Remaining				= Remaining				+ @TaxAmount				- @TotalDiscount	,
								MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyTaxAmount	- @MCTotalDiscount	,
								MainCurrencyRemaining	= MainCurrencyRemaining	+ @MainCurrencyTaxAmount	- @MCTotalDiscount
						WHERE TrainingRegistrationID	= @ID
						  AND ID						= @RegistrationPaymentSchedule

					END

				END

			END

		END

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_Create_Backup
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTraining_Create_Backup]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TrainingCode							VARCHAR(50)				DECLARE @TransDate								DATE	
	DECLARE	@TrainingStatusID						VARCHAR(50)				DECLARE @TrainingTypeID							INT
	DECLARE @DescriptionEn							VARCHAR(250)			DECLARE @DescriptionAr							NVARCHAR(250)
	
	DECLARE	@Customers								NVARCHAR(MAX)			
	DECLARE @CustomersDescriptionEn					VARCHAR(250)			DECLARE @CustomersDescriptionAr					VARCHAR(250)
	
	DECLARE @Employees								NVARCHAR(MAX)
	DECLARE @EmployeesDescriptionEn					VARCHAR(250)			DECLARE @EmployeesDescriptionAr					VARCHAR(250)
	
	DECLARE	@StartDate								DATE					DECLARE @EndDate								DATE
	DECLARE @FromTime								DATETIME				DECLARE @ToTime									DATETIME
	DECLARE	@CurrencyID								VARCHAR(4)				DECLARE @NumberOfSessions						INT
	DECLARE	@DurationSessionInMinutes				INT						DECLARE @DurationSessionInHours					DECIMAL(18,6)
	DECLARE	@CalculatedAmount						DECIMAL(18,6)			
	DECLARE @CommissionPercentage					DECIMAL(18,6)			DECLARE @CommissionAmountPerSession				DECIMAL(18,6)
	DECLARE @Settled								DECIMAL(18,6)
	DECLARE	@FeesAmount								DECIMAL(18,6)			DECLARE @SettledFeesAmount						DECIMAL(18,6)
	DECLARE	@RemainingFeesAmount					DECIMAL(18,6)			DECLARE @Remaining								DECIMAL(18,6)
	DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)			DECLARE @DiscountPercentage						DECIMAL(18,6)
	DECLARE	@TotalDiscount							DECIMAL(18,6)			DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)
	DECLARE	@TaxGroupID								INT						DECLARE @TaxAmount								DECIMAL(18,6)
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)			DECLARE @RevenueAmountPerSession				DECIMAL(18,6)

	DECLARE	@ExchangeRate							DECIMAL(18,6)			DECLARE @MainCurrencyID							VARCHAR(4)			
	DECLARE	@MainCurrencyCalculatedAmount			DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE	@MainCurrencyTaxAmount					DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @MainCurrencyRevenueAmountPerSession	DECIMAL(18,6)			DECLARE @MainCurrencyPrice						DECIMAL(18,6)
	DECLARE @MainCurrencyCommissionAmountPerSession	DECIMAL(18,6)

	DECLARE @MainCurrencyNetTotalBeforeDiscount		DECIMAL(18,6)			DECLARE @MainCurrencyTotalDiscount				DECIMAL(18,6)
	
	DECLARE	@TotalTaxAmount							DECIMAL(18,6)			DECLARE	@TotalMainCurrencyTaxAmount				DECIMAL(18,6)
	DECLARE	@TotalNetTotalAfterTax					DECIMAL(18,6)			DECLARE @TotalMainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE	@TotalRemaining							DECIMAL(18,6)			DECLARE @TotalMainCurrencyRemaining				DECIMAL(18,6)

	DECLARE @EndDate_T								DATE
	DECLARE	@NumberOfCust							INT						DECLARE	@NumberOfSessions_T						INT
	DECLARE	@DurationSessionInMinutes_T				INT						DECLARE	@DurationSessionInHours_T				DECIMAL(18,6)
	DECLARE	@PricePerOneHour						DECIMAL(18,6)			DECLARE @CalculatedAmount_T						DECIMAL(18,6)
	DECLARE	@ExpiryPeriodTypeID						VARCHAR(50)				DECLARE	@ExpiryPeriodValue						INT
	DECLARE	@TotalCommissionPercentageTrainers		DECIMAL(18,6)			DECLARE	@TaxGroupID_T							INT

	DECLARE @SeqToDate								INT						DECLARE @Price									DECIMAL(18,6)
	DECLARE @PeriodTypeID							VARCHAR(50)				DECLARE @PeriodValue							INT
	DECLARE @GracePeriodToPay						INT

	DECLARE @TrainingSeqID							INT
	DECLARE @AfterSession							INT						DECLARE @Seq									INT
	DECLARE @FromDate								DATE					DECLARE @ToDate									DATE
	DECLARE @PercentageFromPrice					DECIMAL(18,6)			DECLARE @Amount_Ps								DECIMAL(18,6)

	DECLARE @TrainingSessionID						INT						DECLARE @SessionDate							DATETIME

	DECLARE @GymSubscriptionID						INT						DECLARE @EndDateSchedule						DATETIME
	DECLARE @EndDate_Sub							DATE					DECLARE @DaysToBeInactive						INT
	DECLARE @EndDateOfSubscription					DATETIME				DECLARE @ExtendedEndDate						DATE

	DECLARE @TransCount								INT						DECLARE @ErrorMessage							VARCHAR(255)

	SELECT	@TrainingCode				= TrainingCode					, @TransDate					= TransDate							, 
			@TrainingStatusID			= TrainingStatusID				, @TrainingTypeID				= TrainingTypeID					, 
			@DescriptionEn				= DescriptionEn					, @DescriptionAr				= DescriptionAr						,
			@Customers					= Customers						, @Employees					= Employees							, 
			@StartDate					= CONVERT(DATE,StartDate)		, @EndDate						= CONVERT(DATE,EndDate)				, 
			@FromTime					= CONVERT(TIME,FromTime)		, @ToTime						= CONVERT(TIME,ToTime)				,
			@CurrencyID					= CurrencyID					, @NumberOfSessions				= NumberOfSessions					, 
			@DurationSessionInMinutes	= DurationSessionInMinutes		, @DurationSessionInHours		= DurationSessionInHours			, 
			@CommissionPercentage		= TotalCommissionPercentage		,
			@CalculatedAmount			= CalculatedAmount				, @Settled						= Settled							, 
			@FeesAmount					= FeesAmount					, @SettledFeesAmount			= SettledFeesAmount					, 
			@RemainingFeesAmount		= RemainingFeesAmount			, @Remaining					= Remaining							, 
			@NetTotalBeforeDiscount		= NetTotalBeforeDiscount		, @DiscountPercentage			= ISNULL(DiscountPercentage,0)		, 
			@TotalDiscount				= TotalDiscount					, @NetTotalAfterDiscount		= NetTotalAfterDiscount				, 
			@TaxGroupID					= TaxGroupID					, @NetTotalAfterTax				= NetTotalAfterTax			
		FROM GymTraining
	WHERE ID = @ID

	IF @TrainingStatusID = 'Created'
	BEGIN

		IF @TrainingCode = '****'
		BEGIN

			SELECT @TrainingSeqID = TrainingSeqID
				FROM GymParameter
			WHERE ID = 1

			IF @TrainingSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Fleet training sequence is not defined in gym parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم التدريب غير معرف فى متغيرات النادي' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			EXECUTE SysSequences_GenerateSequence	@TrainingSeqID				,
													@CompanyID					, @TransDate			, 
													@TrainingCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END	

			UPDATE GymTraining
				SET TrainingCode = @TrainingCode
			WHERE ID = @ID

		END

		SELECT	@DurationSessionInMinutes_T			= DurationSessionInMinutes						,
				@ExpiryPeriodTypeID					= ExpiryPeriodTypeID							,
				@ExpiryPeriodValue					= ExpiryPeriodValue								,
				@TotalCommissionPercentageTrainers	= ISNULL(TotalCommissionPercentageTrainers,0)
			FROM GymTrainingTypes
		WHERE ID = @TrainingTypeID

		--### @Employees
		SELECT @ID AS TrainingID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
			FROM HrEmpTable
		WHERE ISNULL(@Employees , '')													<> ''
		  AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	=  1

		--### @Customers
		SELECT @ID AS TrainingID , ID AS CustID , DescriptionEn AS DescriptionEn , DescriptionAr AS DescriptionAr INTO #Customers
			FROM CustTable
		WHERE ISNULL(@Customers , '')													<> ''
		  AND DBO.Gen_MultiCheckBox_Compare (@Customers , CONVERT(VARCHAR(10) , ID))	=  1

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTraining
		WHERE Customers			= @Customers
		  AND TrainingStatusID	IN ( 'Active' , 'Freezed' , 'Approved' , 'Created' , 'Fetched' , 'Requested' )
		  AND ID				<> @ID

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'This customer has already training'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا العميل لديه تدريب بالفعل'

			--RAISERROR(@ErrorMessage , 18 , 1)
			--RETURN

		END
			
		SET @TransCount = 0

		SELECT @TransCount = COUNT(TC.ID)
			FROM GymTrainingCusts TC
			INNER JOIN GymTraining T ON T.ID = TC.TrainingID
		WHERE TC.CustID				= Customers
		  AND T.TrainingStatusID	IN ('Active' , 'Freezed' , 'Approved' , 'Created' , 'Fetched' , 'Requested' )
		  AND T.ID					<> @ID

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'This customer has already training'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا العميل لديه تدريب بالفعل'

			--RAISERROR(@ErrorMessage , 18 , 1)
			--RETURN

		END

		--- (VALIDATION 3 ): CHECK IF THE CUREENCY IS NULL
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 4 ): CHECK IF THE MAIN CUREENCY IS NULL
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main currency is not defined ' 
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--- (VALIDATION 5 ): CHECK IF THE EXCHANGE RATE IS NULL
		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-------- (STEP 3) : UPDATE MAIN CURRENCY  -------------
		UPDATE GymTraining
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate							
		WHERE ID = @ID

		IF @ExpiryPeriodTypeID = 'Daily'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(DAY , @ExpiryPeriodValue , @StartDate ) )

		ELSE IF @ExpiryPeriodTypeID = 'Weekly'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(WEEK , @ExpiryPeriodValue , @StartDate ) )

		ELSE IF @ExpiryPeriodTypeID = 'Monthly'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(MONTH , @ExpiryPeriodValue , @StartDate ) )

		ELSE IF @ExpiryPeriodTypeID = 'Yearly'
			SET @EndDate_T = DATEADD ( DAY , -1 , DATEADD(YEAR , @ExpiryPeriodValue , @StartDate ) )

		IF @EndDate <> CONVERT(DATE, @EndDate_T)
		BEGIN

			UPDATE GymTraining
				SET EndDate = @EndDate_T
			WHERE ID = @ID

		END

		IF @Employees IS NOT NULL
		BEGIN

			SET @CommissionAmountPerSession = @NetTotalAfterDiscount * @TotalCommissionPercentageTrainers / 100 / @NumberOfSessions
			SET @CommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@CommissionAmountPerSession	, @CurrencyID, -1)

			SET @MainCurrencyCommissionAmountPerSession	= @CommissionAmountPerSession * @ExchangeRate
			SET @MainCurrencyCommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@MainCurrencyCommissionAmountPerSession	, @MainCurrencyID, -1)

			INSERT INTO GymTrainingTrainer
				(	CompanyID				, EmpID								, NumberOfSessions							,
					CommissionPercentage	, CommissionAmountPerSession		, MainCurrencyCommissionAmountPerSession	,
					TotalCommissionAmount	, MainCurrencyTotalCommissionAmount	, TrainingID								)
			
			SELECT	@CompanyID				, EmpID								, @NumberOfSessions							,
					@CommissionPercentage	, @CommissionAmountPerSession		, @MainCurrencyCommissionAmountPerSession	,
					0						, 0									, @ID
				FROM #Employees

		END

		-------- (STEP 4) : FETCH SCHEDUALE TRAINING -------------
		BEGIN
				
			SET @FromDate = @StartDate

			DECLARE GymTrainingTypesSessions CURSOR FOR
				SELECT	PeriodTypeID	, PeriodValue
					FROM GymTrainingTypesSessions
						WHERE TrainingTypeID = @TrainingTypeID

			OPEN GymTrainingTypesSessions

			FETCH NEXT FROM GymTrainingTypesSessions INTO @PeriodTypeID, @PeriodValue

			WHILE @@FETCH_STATUS = 0
			BEGIN

				IF @PeriodTypeID = 'Daily'
					SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Weekly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Monthly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Yearly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )

				INSERT INTO GymTrainingSchedule
					(	CompanyID					, SessionDate				, ConflictTime	,
						DurationInMinutes			, DurationInHours			, EmpID			,
						FromTime					, ToTime					, TrainingID	)
				VALUES 
					(	@CompanyID					, @ToDate					, 0				,
						@DurationSessionInMinutes	, @DurationSessionInHours	, @Employees	,
						@FromTime					, @ToTime					, @ID			)

				SET @FromDate = DATEADD (DAY , 1 , @ToDate)

				FETCH NEXT FROM GymTrainingTypesSessions INTO @PeriodTypeID, @PeriodValue

			END

			CLOSE GymTrainingTypesSessions
			DEALLOCATE GymTrainingTypesSessions
			
			SELECT @EndDateSchedule = CONVERT(DATE,MAX(SessionDate))
				FROM GymTrainingSchedule
			WHERE TrainingID = @ID
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingCusts
			WHERE TrainingID							= @ID
			  AND CONVERT(DATE, EndDateOfSubscription)	< @EndDateSchedule

			IF ISNULL(@TransCount , 0) > 0
			BEGIN

				DECLARE GymTrainingCusts CURSOR FOR
					SELECT CONVERT(DATE,EndDateOfSubscription)
						FROM GymTrainingCusts
							WHERE TrainingID							= @ID
							  AND CONVERT(DATE, EndDateOfSubscription)	< @EndDateSchedule

				OPEN GymTrainingCusts
				FETCH NEXT FROM GymTrainingCusts INTO @EndDateOfSubscription 

				WHILE @@FETCH_STATUS = 0
				BEGIN

					UPDATE GymTrainingSchedule
						SET SessionDate	= @EndDateOfSubscription
					WHERE TrainingID	= @ID
					  AND SessionDate	> @EndDateOfSubscription

					FETCH NEXT FROM GymTrainingCusts INTO @EndDateOfSubscription

				END

				CLOSE GymTrainingCusts
				DEALLOCATE GymTrainingCusts

			END
			
		END

		BEGIN

			SET @FromDate = @StartDate

			DECLARE GymTrainingPaymentScheduleTypes CURSOR FOR
				SELECT	 Seq			, Price			,
						PeriodTypeID	, PeriodValue	, GracePeriodToPay
					FROM GymTrainingPaymentScheduleTypes
						WHERE TrainingTypeID = @TrainingTypeID

			OPEN GymTrainingPaymentScheduleTypes

			FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@SeqToDate		, @Price		, 
																	@PeriodTypeID	, @PeriodValue	, @GracePeriodToPay

			WHILE (@@FETCH_STATUS = 0 )
			BEGIN

				SET @Price				= DBO.Currency_GetRoundedValue(@Price				, @CurrencyID	, -1)

				SET @MainCurrencyPrice	= 0

				SET @MainCurrencyPrice	= @Price * @ExchangeRate

				SET @MainCurrencyPrice	= DBO.Currency_GetRoundedValue(@MainCurrencyPrice	, @MainCurrencyID	, -1)

				IF @PeriodTypeID = 'Daily'
					SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Weekly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Monthly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

				ELSE IF @PeriodTypeID = 'Yearly'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )

				IF	MONTH(@ToDate)	= 2 
				AND DAY(@ToDate)	<> ( SELECT DAY(ToDate)
												FROM GymTrainingPaymentSchedule
											WHERE TrainingID = @ID
											AND Seq = @SeqToDate - 1 )
					SET @ToDate = DATEADD ( DAY , 1 , @ToDate )

				IF CONVERT(DATE, @ToDate) > CONVERT(DATE, @EndDate) 
					SET @ToDate = @EndDate

				INSERT INTO GymTrainingPaymentSchedule
					(	CompanyID							, Seq					, 
						FromDate							, ToDate				, TrainingID			,
						Amount								, Settled				, Remaining				,
						CurrencyID							, ExchangeRate			, MainCurrencyID		,
						MainCurrencyAmount					, MainCurrencySettled	, MainCurrencyRemaining	,
						PaymentSchedualeStatusID			, GracePeriodToPay		, 
						TrainingPaymentScheduleStatusID		, TrainingTypeID		, PaymentScheduleSource	)
				VALUES	
					(	@CompanyID							, @SeqToDate			,
						@FromDate							, @ToDate				, @ID					,
						@Price								, 0						, @Price				,
						@CurrencyID							, @ExchangeRate			, @MainCurrencyID		,
						@MainCurrencyPrice					, 0						, @MainCurrencyPrice	,
						'Created'							, @GracePeriodToPay		,
						'Active'							, @TrainingTypeID		, 'Training Types'		)

				SET @FromDate = DATEADD (DAY , 1 , @ToDate)
				
				FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@SeqToDate		, @Price		,
																		@PeriodTypeID	, @PeriodValue	, @GracePeriodToPay

			END

			CLOSE GymTrainingPaymentScheduleTypes
			DEALLOCATE GymTrainingPaymentScheduleTypes
		
			-- ################################# In Validate procedure
			--SET @TransCount = 0

			--SELECT @TransCount = COUNT(ID)
			--	FROM GymTrainingPaymentSchedule
			--WHERE TrainingID = @ID

			--IF ISNULL ( @TransCount , 0 ) = 0
			--BEGIN

			--	SET @ErrorMessage = 'There are no transactions in the payment schedule screen'
			
			--	IF @LanguageID = 2
			--		SET @ErrorMessage = 'لا يوجد حركات في شاشة جدولة الدفع'

			--	RAISERROR(@ErrorMessage , 18 , 1)    
			--	RETURN

			--END

		END

		-------- (STEP 5) : CALCULATIONS -------------
		BEGIN

			SELECT @DurationSessionInHours = @DurationSessionInMinutes_T / 60.00
			SELECT @DurationSessionInHours = ROUND(@DurationSessionInHours,3)

			SELECT @CalculatedAmount_T = PricePerOneHour * NumberOfSessions * @DurationSessionInHours
				FROM GymTrainingTypes
			WHERE ID = @TrainingTypeID

			SET @CalculatedAmount		= DBO.Currency_GetRoundedValue(@CalculatedAmount	, @CurrencyID, -1)
			SET @CalculatedAmount_T		= DBO.Currency_GetRoundedValue(@CalculatedAmount_T	, @CurrencyID, -1)

			IF @CalculatedAmount_T <> @CalculatedAmount
			BEGIN

				SET @ErrorMessage = 'The amount defined in the Gym setup is not equal to the defined amount in training screen'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المعرف في اعدادات النادي لا يساوي المبلغ المعرف على شاشة التدريب'

				RAISERROR(@ErrorMessage , 18 , 1)    
				RETURN

			END

			ELSE IF @CalculatedAmount = @CalculatedAmount_T
			BEGIN

				IF @CalculatedAmount <= 0 
				BEGIN

					SET @CalculatedAmount	= 0
					SET @TotalDiscount		= 0
					SET	@DiscountPercentage	= 0

				END

				SET @NetTotalBeforeDiscount	= @CalculatedAmount 

				SET @NetTotalBeforeDiscount	= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

				SET @TotalDiscount			= 0

				IF @CalculatedAmount > 0 
				BEGIN

					IF ISNULL (@DiscountPercentage , 0 ) >= 0 
					BEGIN

						IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
						BEGIN

							SET @DiscountPercentage = 0
							SET @TotalDiscount		= 0

						END

						SET @TotalDiscount = @NetTotalBeforeDiscount	* ISNULL (@DiscountPercentage , 0 ) / 100

					END

					ELSE IF @TotalDiscount > 0
					BEGIN

						IF @TotalDiscount > @NetTotalBeforeDiscount OR @TotalDiscount < 0
							SET @TotalDiscount = 0

						SET @DiscountPercentage = @TotalDiscount * 100	/ @NetTotalBeforeDiscount
				
					END
			
				END

				SET @CalculatedAmount						= DBO.Currency_GetRoundedValue(@CalculatedAmount		, @CurrencyID, -1)
				SET @TotalDiscount							= DBO.Currency_GetRoundedValue(@TotalDiscount			, @CurrencyID, -1)

				SET @NetTotalAfterDiscount					= @NetTotalBeforeDiscount - @TotalDiscount
				SET @NetTotalAfterDiscount					= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

				SET @NetTotalAfterTax						= DBO.Currency_GetRoundedValue(@NetTotalAfterTax		, @CurrencyID, -1)

				SET @MainCurrencyCalculatedAmount			= @CalculatedAmount * @ExchangeRate
				SET	@MainCurrencyNetTotalAfterDiscount		= @NetTotalAfterDiscount * @ExchangeRate	
				SET	@MainCurrencyNetTotalAfterTax			= @MainCurrencyNetTotalAfterDiscount
				SET	@MainCurrencyTaxAmount					= @TaxAmount * @ExchangeRate

				SET @CommissionAmountPerSession				= @NetTotalAfterDiscount * @TotalCommissionPercentageTrainers / 100 / @NumberOfSessions
				SET @CommissionAmountPerSession				= DBO.Currency_GetRoundedValue(@CommissionAmountPerSession	, @CurrencyID, -1)

				SET @MainCurrencyCommissionAmountPerSession	= @CommissionAmountPerSession * @ExchangeRate
				SET @MainCurrencyCommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@MainCurrencyCommissionAmountPerSession	, @MainCurrencyID, -1)

				SET @RevenueAmountPerSession				= @NetTotalAfterDiscount * ( 100 - @TotalCommissionPercentageTrainers) / 100 / @NumberOfSessions
				SET @RevenueAmountPerSession				= DBO.Currency_GetRoundedValue(@RevenueAmountPerSession	, @CurrencyID	, 4)

				SET @MainCurrencyRevenueAmountPerSession	= @RevenueAmountPerSession * @ExchangeRate

				SET @Remaining								= DBO.Currency_GetRoundedValue(@Remaining							, @CurrencyID		, -1)
				SET @TaxAmount								= DBO.Currency_GetRoundedValue(@TaxAmount							, @CurrencyID		, -1)
				SET @MainCurrencyCalculatedAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyCalculatedAmount		, @MainCurrencyID	, -1)
				SET @MainCurrencyNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)
				SET @MainCurrencyNetTotalAfterTax			= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax		, @MainCurrencyID	, -1)
				SET @MainCurrencyTaxAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount				, @MainCurrencyID	, -1)
				SET @MainCurrencyRevenueAmountPerSession	= DBO.Currency_GetRoundedValue(@MainCurrencyRevenueAmountPerSession , @MainCurrencyID	, -1)

				UPDATE GymTraining
					SET TrainingStatusID						= 'Fetched'											,
						NetTotalBeforeDiscount					= @NetTotalBeforeDiscount							,
						DiscountPercentage						= ISNULL(@DiscountPercentage				, 0 )	,
						TotalDiscount							= @TotalDiscount									,
						NetTotalAfterDiscount					= @NetTotalAfterDiscount							,
						TaxGroupID								= @TaxGroupID										,
						TaxAmount								= ISNULL(@TaxAmount							, 0 )	,
						NetTotalAfterTax						= @NetTotalAfterDiscount							,
						Settled									= ISNULL(Settled							, 0 )	,
						Remaining								= @NetTotalAfterTax									,
						MainCurrencySettled						= ISNULL(MainCurrencySettled				, 0	)	,
						MainCurrencyRemaining					= @MainCurrencyNetTotalAfterTax						,
						FeesAmount								= ISNULL(FeesAmount							, 0 )	,
						SettledFeesAmount						= ISNULL(SettledFeesAmount					, 0 )	,
						RemainingFeesAmount						= ISNULL(RemainingFeesAmount				, 0	)	,
						RevenueAmountPerSession					= @RevenueAmountPerSession							,
						MainCurrencyAmount						= @MainCurrencyCalculatedAmount						,
						MainCurrencyNetTotalAfterDiscount		= @MainCurrencyNetTotalAfterDiscount				,
						MainCurrencyNetTotalAfterTax			= @MainCurrencyNetTotalAfterTax						,
						MainCurrencyTaxAmount					= @MainCurrencyTaxAmount							,
						MainCurrencyFeesAmount					= ISNULL(MainCurrencyFeesAmount				, 0 )	,
						MainCurrencySettledFeesAmount			= ISNULL(MainCurrencySettledFeesAmount		, 0 )	,
						MainCurrencyRemainingFeesAmount			= ISNULL(MainCurrencyRemainingFeesAmount	, 0 )	,
						MainCurrencyRevenueAmountPerSession		= @MainCurrencyRevenueAmountPerSession				,
						TotalRevenueAmount						= ISNULL(TotalRevenueAmount					, 0 )	,
						MainCurrencyTotalRevenueAmount			= ISNULL(MainCurrencyTotalRevenueAmount		, 0 )	,
						CommissionAmountPerSession				= @CommissionAmountPerSession						,
						MainCurrencyCommissionAmountPerSession	= @MainCurrencyCommissionAmountPerSession			,
						TotalCommissionAmount					= ISNULL(TotalCommissionAmount				, 0 )	,
						MainCurrencyTotalCommissionAmount		= ISNULL(MainCurrencyTotalCommissionAmount	, 0 )
				WHERE ID = @ID

				UPDATE GymTrainingTrainer
					SET CommissionAmountPerSession				= @CommissionAmountPerSession				,
						MainCurrencyCommissionAmountPerSession	= @MainCurrencyCommissionAmountPerSession
				WHERE TrainingID	= @ID
				  AND EmpID			= @Employees

			END

		END

		BEGIN

			-------- (STEP 4) : FETCH CUSTOMERS -------------
			BEGIN

				SELECT @GymSubscriptionID = MAX(ID)
					FROM GymSubscription
				WHERE CustID				= @Customers
				  AND SubscriptionStatusID	= 'Active'

				SELECT	@EndDate_Sub		= CONVERT(DATE, ISNULL(ExtendedEndDate,EndDate))
					FROM GymSubscription
				WHERE CustID	= @Customers
				  AND ID		= @GymSubscriptionID

				SET @DaysToBeInactive				= DATEDIFF(DAY ,CONVERT(DATE, GETDATE()) ,DATEADD(DAY ,1 , @EndDate_Sub ))

				SET @CalculatedAmount				= DBO.Currency_GetRoundedValue(@CalculatedAmount				, @CurrencyID, -1)
					
				SET @MainCurrencyCalculatedAmount	= @CalculatedAmount * @ExchangeRate

				SET @MainCurrencyCalculatedAmount	= DBO.Currency_GetRoundedValue(@MainCurrencyCalculatedAmount	, @CurrencyID, -1)

				INSERT INTO GymTrainingCusts
					(	CompanyID						, CustID																, GymSubscriptionID				,
						EndDateOfSubscription			, DaysToBeInactive														, CurrencyID					,
						DescriptionEn					, DescriptionAr															, Amount						,
						MainCurrencyID					, ExchangeRate															, Settled						,
						Remaining						, NetTotalBeforeDiscount												, DiscountPercentage			,
						TotalDiscount					, NetTotalAfterDiscount													, 
						TaxGroupID						, TaxAmount																, NetTotalAfterTax				,
						MainCurrencyAmount				, MainCurrencyNetTotalAfterDiscount										, MainCurrencyTaxAmount			,
						MainCurrencyNetTotalAfterTax	, MainCurrencySettled													, MainCurrencyRemaining			,
						TrainingID						)
				SELECT @CompanyID						, CT.CustID																, S.ID							,
						S.EndDate 						, DATEDIFF(DAY ,CONVERT(DATE, GETDATE()) ,DATEADD(DAY ,1 , S.EndDate ))	, @CurrencyID					,
						@DescriptionEn					, @DescriptionAr														, @CalculatedAmount				,
						@MainCurrencyID					, @ExchangeRate															, 0								,
						@NetTotalAfterTax				, @CalculatedAmount														, @DiscountPercentage			,
						@TotalDiscount					, @NetTotalAfterDiscount												, 
						@TaxGroupID						, @TaxAmount															, @NetTotalAfterTax				,
						@MainCurrencyCalculatedAmount	, @MainCurrencyNetTotalAfterDiscount									, @MainCurrencyTaxAmount		,
						@MainCurrencyNetTotalAfterTax	, 0																		, @MainCurrencyNetTotalAfterTax	,
						@ID
					FROM #Customers CT
					INNER JOIN GYMSUBSCRIPTION S ON CT.CustID = S.CustID

				--VALUES
				--	(	@CompanyID						, @Customers							, @GymSubscriptionID			,
				--		@EndDate_Sub 					, @DaysToBeInactive						, @CurrencyID					,
				--		@DescriptionEn					, @DescriptionAr						, @CalculatedAmount				,
				--		@MainCurrencyID					, @ExchangeRate							, 0								,
				--		@NetTotalAfterTax				, @CalculatedAmount						, @DiscountPercentage			,
				--		@TotalDiscount					, @NetTotalAfterDiscount				, 
				--		@TaxGroupID						, @TaxAmount							, @NetTotalAfterTax				,
				--		@MainCurrencyCalculatedAmount	, @MainCurrencyNetTotalAfterDiscount	, @MainCurrencyTaxAmount		,
				--		@MainCurrencyNetTotalAfterTax	, 0										, @MainCurrencyNetTotalAfterTax	,
				--		@ID								)

			END

		END

	END

	-- ### ### When Status Fetched ### ### START
	BEGIN

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymTraining'	, @ID			, NULL			,
														NULL			, NULL			, NULL			,
														NULL			, NULL			, NULL			,
														@CompanyID		, @UserID		, @LanguageID
		
		UPDATE GymTrainingCusts
			SET Remaining					= NetTotalAfterTax				,
				MainCurrencyRemaining		= MainCurrencyNetTotalAfterTax
		WHERE TrainingID = @ID

		SELECT	@TotalRemaining						= SUM(Remaining)					,
				@TotalMainCurrencyRemaining			= SUM(MainCurrencyRemaining)		,
				@TotalTaxAmount						= SUM(TaxAmount)					,
				@TotalNetTotalAfterTax				= SUM(NetTotalAfterTax)				,
				@TotalMainCurrencyTaxAmount			= SUM(MainCurrencyTaxAmount)		,
				@TotalMainCurrencyNetTotalAfterTax	= SUM(MainCurrencyNetTotalAfterTax)
			FROM GymTrainingCusts
		WHERE TrainingID = @ID

		 -- Round in all up

		 SET @TotalRemaining					= DBO.Currency_GetRoundedValue(@TotalRemaining						, @CurrencyID, -1)
		 SET @TotalMainCurrencyRemaining		= DBO.Currency_GetRoundedValue(@TotalMainCurrencyRemaining			, @CurrencyID, -1)
		 SET @TotalTaxAmount					= DBO.Currency_GetRoundedValue(@TotalTaxAmount						, @CurrencyID, -1)
		 SET @TotalNetTotalAfterTax				= DBO.Currency_GetRoundedValue(@TotalNetTotalAfterTax				, @CurrencyID, -1)
		 SET @TotalMainCurrencyTaxAmount		= DBO.Currency_GetRoundedValue(@TotalMainCurrencyTaxAmount			, @CurrencyID, -1)
		 SET @TotalMainCurrencyNetTotalAfterTax	= DBO.Currency_GetRoundedValue(@TotalMainCurrencyNetTotalAfterTax	, @CurrencyID, -1)

		UPDATE GymTraining
			SET TaxAmount						= @TotalTaxAmount						,
				NetTotalAfterTax				= @TotalNetTotalAfterTax				,
				MainCurrencyNetTotalAfterTax	= @TotalMainCurrencyNetTotalAfterTax	,
				MainCurrencyTaxAmount			= @TotalMainCurrencyTaxAmount			,
				Remaining						= @TotalRemaining						,
				MainCurrencyRemaining			= @TotalMainCurrencyRemaining
		WHERE ID = @ID

		SET @Amount_Ps = 0

		SELECT @Amount_Ps = SUM(ISNULL(Amount, 0))
			FROM GymTrainingPaymentSchedule
		where TrainingID = @ID

		SELECT	@NetTotalAfterTax		= NetTotalAfterTax		,
				@TaxAmount				= TaxAmount				,
				@MainCurrencyTaxAmount	= MainCurrencyTaxAmount
			FROM GymTraining
		WHERE ID = @ID

		IF ISNULL(@Amount_Ps, 0) <> ISNULL(@NetTotalAfterTax, 0)
		BEGIN
			
			SET @MainCurrencyNetTotalBeforeDiscount = @TotalDiscount * @ExchangeRate
			SET @MainCurrencyNetTotalBeforeDiscount = DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalBeforeDiscount	, @MainCurrencyID, -1)

			SET @MainCurrencyTotalDiscount			= @MainCurrencyNetTotalAfterDiscount - @MainCurrencyNetTotalBeforeDiscount
			SET @MainCurrencyTotalDiscount			= DBO.Currency_GetRoundedValue(@MainCurrencyTotalDiscount	, @MainCurrencyID, -1)

			UPDATE GymTrainingPaymentSchedule
				SET Amount					= Amount				+ @TaxAmount				- @TotalDiscount				,
					MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyTaxAmount	- @MainCurrencyTotalDiscount	,
					Remaining				= Remaining				+ @TaxAmount				- @TotalDiscount				,
					MainCurrencyRemaining	= MainCurrencyRemaining	+ @MainCurrencyTaxAmount	- @MainCurrencyTotalDiscount
			WHERE TrainingID	= @ID
			  AND Seq			= 1

		END

	END
	---- ### ### When Status Fetched ### ### END

	DECLARE GymTrainingSchedule_Conflict CURSOR FOR
		SELECT ID , SessionDate , FromTime , ToTime
			FROM GymTrainingSchedule
				WHERE TrainingID	= @ID
				  AND EmpID			= @Employees

	OPEN GymTrainingSchedule_Conflict

	FETCH NEXT FROM GymTrainingSchedule_Conflict INTO @TrainingSessionID , @SessionDate , @FromTime , @ToTime

	WHILE @@FETCH_STATUS = 0
	BEGIN

		SET @TransCount = 0
		
		SELECT @TransCount = COUNT(TS.ID)
			FROM GymTrainingSchedule TS
			INNER JOIN GymTraining T ON T.ID = TS.TrainingID
		WHERE TS.EmpID											= @Employees
			AND CONVERT(DATE,SessionDate)						= CONVERT(DATE, @SessionDate)
			AND (DATEADD(MINUTE,1,CONVERT(TIME,TS.FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
			 OR	DATEADD(MINUTE,-1,CONVERT(TIME,TS.ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )
			AND TrainingID										<> @ID
			AND T.TrainingStatusID								= 'Active'

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			UPDATE GymTrainingSchedule
				SET ConflictTime = 1
			WHERE TrainingID	= @ID
			  AND ID			= @TrainingSessionID

		END

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			UPDATE GymTrainingSchedule
				SET ConflictTime = 0
			WHERE TrainingID	= @ID
			  AND ID			= @TrainingSessionID

		END

		FETCH NEXT FROM GymTrainingSchedule_Conflict INTO @TrainingSessionID , @SessionDate , @FromTime , @ToTime

	END

	CLOSE GymTrainingSchedule_Conflict
	DEALLOCATE GymTrainingSchedule_Conflict

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_CreateInvoice

CREATE PROCEDURE [dbo].[GymTrainingRegistration_CreateInvoice]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @InvoiceID					INT
	DECLARE @Remaining					DECIMAL(18,6)
	DECLARE @TrainingStatusID			VARCHAR(50)
	DECLARE @RemainingFeesAmount		DECIMAL(18,6)
	DECLARE @CustID						INT
	DECLARE @CustPostingProfileID		INT
	DECLARE @CurrencyID					VARCHAR(4)
	DECLARE @Remaining_C				DECIMAL(18,6)
	DECLARE @Remaining_Cust				DECIMAL(18,6)
	DECLARE @DescriptionEn 			    VARCHAR(255)
	DECLARE @DescriptionAr			    NVARCHAR(250)


	DECLARE @TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@Remaining				= Remaining						,
			@TrainingStatusID		= TrainingRegistrationStatusID	,
			@RemainingFeesAmount	= RemainingFeesAmount			,
			@CustID					= CustID						,
			@CurrencyID				= CurrencyID
		FROM GymTrainingRegistrations
	WHERE ID = @ID

	IF @TrainingStatusID IN ( 'Approved' , 'Active' )
	BEGIN

		IF ISNULL(@Remaining			, 0)	> 0
		OR ISNULL(@RemainingFeesAmount	, 0)	> 0
		BEGIN
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(IT.ID)
				FROM GymInvoiceTrans IT
					INNER JOIN	GymInvoices I ON I.ID = IT.InvoiceID
			WHERE IT.ReferenceRecordTableRecordID	= @ID
				AND I.TransStatusID					NOT IN ('Posted' , 'Rejected')
				AND IT.ReferenceRecordTableName		= 'GymTrainingRegistrations'
				AND I.CustID						= @CustID

			IF	ISNULL(@TransCount, 0)	= 0
			BEGIN

				SET @InvoiceID = NULL

				INSERT INTO GymInvoices
					(	CompanyID					, TransDate						, CustID				, DescriptionEn					, DescriptionAr			,
						GymTransactionsTypeID		, CustPostingProfileID			, InvoiceNo				, TransCode						, CurrencyID			,
						TransStatusID				, PaymentTermID					, ReceiptCurrencyID		,
						CustTaxGroupID				, ReceiptExchangeRate			, ReceiptAmount			, ReceiptMethodID				, ReceiptMethodTypeID	, 
						ReceiptAccountTypeID		, ReceiptAccountCode			, ReceiptAccountID		, NetTotalBeforeTax				, 
						TotalTax					, NetTotalAfterTax				, MainCurrencyID		, ExchangeRate					,
						MainCurrencyReceiptAmount	, MainCurrencyNetTotalBeforeTax	, MainCurrencyTotalTax	, MainCurrencyNetTotalAfterTax	, LedgerVoucherID		,
						PostedUser					, PostedDate					, CreatedUser			, CreatedDate					, Note					)

				SELECT	@CompanyID					, CONVERT(DATE,GETDATE())		, @CustID				, GTR.DescriptionEn				, GTR.DescriptionAr		, 
						'Training'					, CT.CustPostingProfileID		, NULL					, '****'						, GTR.CurrencyID		, 
						'Created'					, CT.PaymentTermID				, GTR.CurrencyID		,
						GTR.TaxGroupID				, 0								, 0						, NULL							, NULL					,
						NULL						, NULL							, NULL					, 0								,
						0							, 0								, MainCurrencyID		, 0								,
						0							, 0								, 0						, 0								, NULL					,
						NULL						, NULL							, @UserID				, GETDATE()						, CT.Note
					FROM GymTrainingRegistrations GTR
					INNER JOIN CustTable CT ON CT.ID = @CustID
				WHERE GTR.ID		= @ID
				  AND GTR.CustID	= @CustID

				SET @InvoiceID = SCOPE_IDENTITY()

				EXECUTE GymInvoices_Create	NULL , @InvoiceID , @CompanyID  , @UserID  , @LanguageID

				DELETE FROM GymInvoiceTrans
					WHERE InvoiceID						= @InvoiceID
					  AND ReferenceRecordTableName		= 'GymTrainingRegistrations'
					  AND ReferenceRecordTableRecordID	<> @ID

				UPDATE GymInvoiceTrans
					SET Checked			= 1							,
						ReceiptAmount	= ISNULL(TotalRemaining, 0)
				WHERE InvoiceID						=  @InvoiceID
				  AND ReferenceRecordTableRecordID	= @ID

				UPDATE GymInvoices
					SET ReceiptAmount = @Remaining
				WHERE ID = @InvoiceID

			END

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Training status is not active or approved'
					
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك ليست فعالة او موافقة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_Fetch

CREATE PROCEDURE [dbo].[GymTrainingRegistration_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Employees							NVARCHAR(MAX)
	DECLARE @CustID								INT					DECLARE @EmpID									INT
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE @DescriptionAr							NVARCHAR(MAX)
	DECLARE @TrainingTypeID						INT					DECLARE @NumberOfSessions						INT
	DECLARE @StartDate							DATE				DECLARE @EndDate								DATE
	DECLARE @DurationSessionInMinutes			INT					DECLARE @DurationSessionInHours					DECIMAL(18,6)		
	DECLARE @FromTime							DATETIME			DECLARE @ToTime									DATETIME
	DECLARE @CurrencyID							VARCHAR(4)			DECLARE @ExchangeRate							DECIMAL(18,6)
	DECLARE @MainCurrencyID						VARCHAR(4)			DECLARE @TotalDiscount							DECIMAL(18,6)
	DECLARE @CommissionAmountPerSession			DECIMAL(18,6)		DECLARE @MCCommissionAmountPerSession			DECIMAL(18,6)
	DECLARE @ClaimedAmount						DECIMAL(18,6)		DECLARE @MCClaimedAmount						DECIMAL(18,6)

	DECLARE @TaxGroupID							INT
	DECLARE @ClaimedAmount_C					DECIMAL(18,6)		DECLARE @ClaimedAmount_R						DECIMAL(18,6)
	DECLARE @GymTrainingCusts					INT					DECLARE @TotalDiscount_C						DECIMAL(18,6)

	DECLARE @GymSubscriptionID					INT					DECLARE @EndDate_Sub							DATE
	DECLARE @DaysToBeInactive					INT
	DECLARE @CalculatedAmount					DECIMAL(18,6)		DECLARE @MainCurrencyCalculatedAmount			DECIMAL(18,6)

	DECLARE @CommissionPercentage_PerEmp		DECIMAL(18,6)		DECLARE @NumberOfSessions_PerEmp				DECIMAL(18,6)
	DECLARE	@CommissionAmountPerSession_PerEmp	DECIMAL(18,6)		DECLARE @MCCommissionAmountPerSession_PerEmp	DECIMAL(18,6)
	
	DECLARE @Amount								DECIMAL(18,6)		DECLARE @MainCurrencyAmount					DECIMAL(18,6)
	DECLARE @TrainingPaymentScheduleID			INT

	DECLARE @Amount_R							DECIMAL(18,6)		DECLARE @MainCurrencyAmount_R				DECIMAL(18,6)

	DECLARE @TrainingCusts						INT

	DECLARE @EndDate_T							DATE
	DECLARE	@ExpiryPeriodTypeID					VARCHAR(50)			DECLARE	@ExpiryPeriodValue						INT
	DECLARE @TotalCommissionPercentageTrainers	DECIMAL(18,6)

	DECLARE @FromDate							DATE				DECLARE @ToDate									DATE
	DECLARE @PeriodTypeID						VARCHAR(50)			DECLARE @PeriodValue							INT
	DECLARE @SeqToDate							INT					DECLARE @GracePeriodToPay						INT
	DECLARE @Price								DECIMAL(18,6)		DECLARE @MainCurrencyPrice						DECIMAL(18,6)
	DECLARE @EndDateSchedule					DATE				DECLARE @EndDateOfSubscription					DATE

	DECLARE @ErrorMessage						NVARCHAR(250)		DECLARE @TransCount								INT

	DECLARE @TransCount_PS						DECIMAL(18,6)

	SELECT	@CustID						= CustID							, @Employees				= Employees					,
			@DescriptionEn				= DescriptionEn						, @DescriptionAr			= DescriptionAr				,
			@TrainingTypeID				= TrainingTypeID					, @NumberOfSessions			= NumberOfSessions			,
			@StartDate					= CONVERT(DATE,StartDate)			, @EndDate					= CONVERT(DATE,EndDate)		,
			@DurationSessionInMinutes	= DurationSessionInMinutes			, @DurationSessionInHours	= DurationSessionInHours	, 
			@FromTime					= CONVERT(TIME,FromTime)			, @ToTime					= CONVERT(TIME,ToTime)		,
			@CurrencyID					= CurrencyID						, @ExchangeRate				= ExchangeRate				,
			@ClaimedAmount				= ClaimedAmount						, @MCClaimedAmount			= MainCurrencyClaimedAmount	,
			@TotalDiscount				= CalculatedAmount - ClaimedAmount	, @MainCurrencyID			= MainCurrencyID
		FROM GymTrainingRegistrations
	WHERE ID = @ID
	
	SELECT @TaxGroupID = TaxGroupID
		FROM CustTable
	WHERE ID = @CustID

	SELECT	@ExpiryPeriodTypeID					= ExpiryPeriodTypeID							,
			@ExpiryPeriodValue					= ExpiryPeriodValue								,
			@TotalCommissionPercentageTrainers	= ISNULL(TotalCommissionPercentageTrainers,0)
		FROM GymTrainingTypes
	WHERE ID = @TrainingTypeID

	--### @Employees
	SELECT @ID AS TrainingID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
		FROM HrEmpTable
	WHERE ISNULL(@Employees , '')													<> ''
	  AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	=  1

	--### @Customers
	--SELECT @ID AS TrainingID , ID AS CustID , DescriptionEn AS DescriptionEn , DescriptionAr AS DescriptionAr , TaxGroupID AS TaxGroupID INTO #Customers
	--	FROM CustTable
	--WHERE ISNULL(@Customers , '')													<> ''
	--  AND DBO.Gen_MultiCheckBox_Compare (@Customers , CONVERT(VARCHAR(10) , ID))	=  1
	  
	------ -------- (STEP 1 ) : FETCH CUSTOMERS --------- -----------
	BEGIN
		
		SET @TransCount = 1

		--SELECT @TransCount = COUNT(CustID)
		--	FROM #Customers

		IF ISNULL(@TransCount,0) = 0
			SET @TransCount = 0
			
		SET @ClaimedAmount_C	= @ClaimedAmount / @TransCount
		SET @ClaimedAmount_C	= DBO.Currency_GetRoundedValue(@ClaimedAmount_C				, @CurrencyID, -1)
		
		SET @MCClaimedAmount	= @ClaimedAmount_C * @ExchangeRate
		SET @MCClaimedAmount	= DBO.Currency_GetRoundedValue(@MCClaimedAmount	, @MainCurrencyID, -1)
		
		SET @TotalDiscount_C	= ISNULL(@TotalDiscount,0) / @TransCount
					
		--DECLARE Customers CURSOR FOR
		--	SELECT CustID
		--		FROM #Customers

		--OPEN Customers
		--FETCH NEXT FROM Customers INTO @CustID

		--WHILE @@FETCH_STATUS = 0
		--BEGIN
			
			SELECT @GymSubscriptionID = MAX(ID)
				FROM GymSubscription
			WHERE CustID				= @CustID
			  AND SubscriptionStatusID	= 'Active'

			SELECT	@EndDate_Sub = CONVERT(DATE, ISNULL(ExtendedEndDate,EndDate))
				FROM GymSubscription
			WHERE CustID	= @CustID
			  AND ID		= @GymSubscriptionID

			SET @DaysToBeInactive	= DATEDIFF(DAY ,CONVERT(DATE, GETDATE()) ,DATEADD(DAY ,1 , @EndDate_Sub ))

			INSERT INTO GymTrainingRegistrationCusts
				(	CompanyID						, CustID								, GymSubscriptionID				,
					EndDateOfSubscription			, DaysToBeInactive						, CurrencyID					,
					DescriptionEn					, DescriptionAr							, Amount						,
					MainCurrencyID					, ExchangeRate							, Settled						,
					Remaining						, NetTotalBeforeDiscount				, DiscountPercentage			,
					TotalDiscount					, NetTotalAfterDiscount					,
					TaxGroupID						, TaxAmount								, NetTotalAfterTax				,
					MainCurrencyAmount				, MainCurrencyNetTotalAfterDiscount		, MainCurrencyTaxAmount			,
					MainCurrencyNetTotalAfterTax	, MainCurrencySettled					, MainCurrencyRemaining			,
					TrainingID						)

			VALUES
				(	@CompanyID						, @CustID								, @GymSubscriptionID			,
					@EndDate_Sub 					, @DaysToBeInactive						, @CurrencyID					,
					@DescriptionEn					, @DescriptionAr						, @ClaimedAmount_C				,
					@MainCurrencyID					, @ExchangeRate							, 0								,
					0								, @ClaimedAmount_C						, 0								,
					0								, @ClaimedAmount_C						,
					@TaxGroupID						, 0										, @ClaimedAmount_C				,
					@MCClaimedAmount				, @MCClaimedAmount						, 0								,
					@MCClaimedAmount				, 0										, @MCClaimedAmount				,
					@ID								)
			--	FROM #Customers
			--WHERE CustID = @CustID

			BEGIN

				SET @FromDate = @StartDate

				SET @TransCount_PS = 0

				SELECT @TransCount_PS = COUNT(ID)
					FROM GymTrainingTypePaymentSchedule
				WHERE TrainingTypeID = @TrainingTypeID

				DECLARE GymTrainingPaymentScheduleTypes CURSOR FOR
					SELECT	 Seq			, Price			,
							PeriodTypeID	, PeriodValue	, GracePeriodToPay
						FROM GymTrainingTypePaymentSchedule
							WHERE TrainingTypeID = @TrainingTypeID

				OPEN GymTrainingPaymentScheduleTypes

				FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@SeqToDate		, @Price		, 
																		@PeriodTypeID	, @PeriodValue	, @GracePeriodToPay

				WHILE (@@FETCH_STATUS = 0 )
				BEGIN

					SET @Price				= @Price / @TransCount
					SET @Price				= @Price - ( @TotalDiscount_C / @TransCount_PS )
					SET @Price				= DBO.Currency_GetRoundedValue(@Price				, @CurrencyID	, -1)

					SET @MainCurrencyPrice	= 0
					SET @MainCurrencyPrice	= @Price * @ExchangeRate
					SET @MainCurrencyPrice	= DBO.Currency_GetRoundedValue(@MainCurrencyPrice	, @MainCurrencyID	, -1)

					IF @PeriodTypeID = 'Daily'
						SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Weekly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Monthly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

					ELSE IF @PeriodTypeID = 'Yearly'
							SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )

					--IF	MONTH(@ToDate)	= 2 
					--AND DAY(@ToDate)	<> ( SELECT DAY(ToDate)
					--								FROM GymTrainingPaymentSchedule
					--							WHERE TrainingID	= @ID )
					--							  --AND Seq			= @SeqToDate - 1 )
					--	SET @ToDate = DATEADD ( DAY , 1 , @ToDate )

					--IF CONVERT(DATE, @ToDate) > CONVERT(DATE, @EndDate) 
					--	SET @ToDate = @EndDate

					SELECT CustID AS C , ID
						INTO #TrainingCustomers
						FROM GymTrainingRegistrationCusts
					WHERE TrainingID = @ID

					INSERT INTO GymTrainingRegistrationPaymentSchedule
						(	CompanyID							, CustID				,
							FromDate							, ToDate				, TrainingID			,
							Amount								, Settled				, Remaining				,
							CurrencyID							, ExchangeRate			, MainCurrencyID		,
							MainCurrencyAmount					, MainCurrencySettled	, MainCurrencyRemaining	,
							PaymentSchedualeStatusID			, GracePeriodToPay		, TrainingCustID		,
							TrainingPaymentScheduleStatusID		, TrainingTypeID		, PaymentScheduleSource	)

					SELECT	@CompanyID							, @CustID				,
							@FromDate							, @ToDate				, @ID					,
							@Price								, 0						, @Price				,
							@CurrencyID							, @ExchangeRate			, @MainCurrencyID		,
							@MainCurrencyPrice					, 0						, @MainCurrencyPrice	,
							'Created'							, @GracePeriodToPay		, ID					,
							'Active'							, @TrainingTypeID		, 'Training Types'
						FROM #TrainingCustomers
					WHERE C = @CustID

					SET @FromDate = DATEADD (DAY , 1 , @ToDate)

					DROP TABLE #TrainingCustomers
					
					FETCH NEXT FROM GymTrainingPaymentScheduleTypes INTO	@SeqToDate		, @Price		,
																			@PeriodTypeID	, @PeriodValue	, @GracePeriodToPay

				END

				CLOSE GymTrainingPaymentScheduleTypes
				DEALLOCATE GymTrainingPaymentScheduleTypes

			END

		--	FETCH NEXT FROM Customers INTO @CustID

		--END

		--CLOSE Customers
		--DEALLOCATE Customers
		
		SELECT	@Amount				= SUM(Amount)				, 
				@MainCurrencyAmount	= SUM (MainCurrencyAmount)	,
				@GymTrainingCusts	= MAX(ID)
			FROM GymTrainingRegistrationCusts
		WHERE TrainingID = @ID 

		SET @ClaimedAmount_R		= @ClaimedAmount	- @Amount
		SET @MainCurrencyAmount_R	= @MCClaimedAmount	- @MainCurrencyAmount

		SET @ClaimedAmount_R		= DBO.Currency_GetRoundedValue(@ClaimedAmount_R			, @CurrencyID, -1)
		SET @MainCurrencyAmount_R	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount_R	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationCusts
			SET Amount					= Amount				+ @ClaimedAmount_R		,
				MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyAmount_R	,
				Remaining				= Remaining				+ @ClaimedAmount_R		,
				MainCurrencyRemaining	= MainCurrencyRemaining	+ @MainCurrencyAmount_R
		WHERE ID = @GymTrainingCusts

		SELECT	@Amount						= SUM(Amount)				, 
				@MainCurrencyAmount			= SUM (MainCurrencyAmount)	,
				@TrainingPaymentScheduleID	= MAX(ID)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingID = @ID

		SELECT @Price = SUM(Price)
			FROM GymTrainingTypePaymentSchedule
		WHERE TrainingTypeID = @TrainingTypeID

		SET @Amount_R				= @Price - @Amount - @TotalDiscount
		SET @MainCurrencyAmount_R	= @Amount_R * @ExchangeRate

		SET @Amount_R				= DBO.Currency_GetRoundedValue(@Amount_R				, @CurrencyID, -1)
		SET @MainCurrencyAmount_R	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount_R	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationPaymentSchedule
			SET Amount					= Amount				+ @Amount_R				,
				MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyAmount_R	,
				Remaining				= Remaining				+ @Amount_R				,
				MainCurrencyRemaining	= MainCurrencyRemaining	+ @MainCurrencyAmount_R
		WHERE TrainingID	= @ID
		  AND ID			= @TrainingPaymentScheduleID

		SELECT @TrainingCusts = MAX(ID)
			FROM GymTrainingRegistrationCusts
		WHERE TrainingID = @ID

		UPDATE GymTrainingRegistrationCusts
			SET Amount				= Amount				+ @Amount_R					,
				MainCurrencyAmount	= MainCurrencyAmount	+ @MainCurrencyAmount_R
		WHERE ID = @TrainingCusts

	END

	---- -------- (STEP 2 ) : FETCH EMPLOYEES --------- -----------
	BEGIN
	
		SET @TransCount = 0

		SELECT @TransCount = COUNT(EmpID)
			FROM #Employees

		IF ISNULL(@TransCount,0) = 0
			SET @TransCount = 0

		SET @CommissionPercentage_PerEmp			= @TotalCommissionPercentageTrainers / @TransCount

		SET @NumberOfSessions_PerEmp				= @NumberOfSessions	/ @TransCount

		SET @CommissionAmountPerSession_PerEmp		= @ClaimedAmount * @TotalCommissionPercentageTrainers / 100 / @NumberOfSessions
		SET @CommissionAmountPerSession_PerEmp		= DBO.Currency_GetRoundedValue(@CommissionAmountPerSession_PerEmp	, @CurrencyID, -1)

		SET @MCCommissionAmountPerSession_PerEmp	= @CommissionAmountPerSession_PerEmp * @ExchangeRate
		SET @MCCommissionAmountPerSession_PerEmp	= DBO.Currency_GetRoundedValue(@MCCommissionAmountPerSession_PerEmp	, @MainCurrencyID, -1)

		INSERT INTO GymTrainingRegistrationTrainer
			(	CompanyID						, EmpID									, NumberOfSessions							,
				CommissionPercentage			, CommissionAmountPerSession			, MainCurrencyCommissionAmountPerSession	,
				TotalCommissionAmount			, MainCurrencyTotalCommissionAmount		, TrainingID								)

		SELECT	@CompanyID						, EmpID									, @NumberOfSessions_PerEmp					,
				@CommissionPercentage_PerEmp	, @CommissionAmountPerSession_PerEmp	, @MCCommissionAmountPerSession_PerEmp		,
				0								, 0										, @ID
			FROM #Employees

	END

	-------- ------ (STEP 3 ) : FETCH SCHEDUALE TRAINING -------------
	BEGIN

		SET @FromDate = @StartDate

		DECLARE GymTrainingTypesSessions CURSOR FOR
			SELECT	PeriodTypeID	, PeriodValue
				FROM GymTrainingTypeSessions
					WHERE TrainingTypeID = @TrainingTypeID

		OPEN GymTrainingTypesSessions

		FETCH NEXT FROM GymTrainingTypesSessions INTO @PeriodTypeID, @PeriodValue

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @PeriodTypeID = 'Daily'
				SET @ToDate = DATEADD ( DAY , -1 , DATEADD(DAY , @PeriodValue , @FromDate ) )

			ELSE IF @PeriodTypeID = 'Weekly'
					SET @ToDate = DATEADD ( DAY , -1 , DATEADD(WEEK , @PeriodValue , @FromDate ) )

			ELSE IF @PeriodTypeID = 'Monthly'
					SET @ToDate = DATEADD ( DAY , -1 , DATEADD(MONTH , @PeriodValue , @FromDate ) )

			ELSE IF @PeriodTypeID = 'Yearly'
					SET @ToDate = DATEADD ( DAY , -1 , DATEADD(YEAR , @PeriodValue , @FromDate ) )
					
			DECLARE Employees CURSOR FOR
				SELECT	EmpID
					FROM #Employees

			OPEN Employees

			FETCH NEXT FROM Employees INTO @EmpID

			WHILE @@FETCH_STATUS = 0
			BEGIN
					
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM GymTrainingRegistrationSchedule
				WHERE EmpID			= @EmpID
					AND TrainingID	= @ID

				IF @TransCount < @NumberOfSessions_PerEmp
				BEGIN

						INSERT INTO GymTrainingRegistrationSchedule
								(	CompanyID					, SessionDate				, ConflictTime	,
									DurationInMinutes			, DurationInHours			, EmpID			,
									Customers					,
									FromTime					, ToTime					, TrainingID	)

						VALUES	(	@CompanyID					, @ToDate					, 0				,
									@DurationSessionInMinutes	, @DurationSessionInHours	, @EmpID		,
									@CustID						,
									@FromTime					, @ToTime					, @ID			)

					SET @FromDate = DATEADD (DAY , 1 , @ToDate)

				END
			
				FETCH NEXT FROM Employees INTO @EmpID

			END

			CLOSE Employees
			DEALLOCATE Employees
			
			FETCH NEXT FROM GymTrainingTypesSessions INTO @PeriodTypeID, @PeriodValue

		END

		CLOSE GymTrainingTypesSessions
		DEALLOCATE GymTrainingTypesSessions
		
		--DROP TABLE #Customers
		
		DROP TABLE #Employees

		SELECT @EndDateSchedule = CONVERT(DATE,MAX(SessionDate))
			FROM GymTrainingRegistrationSchedule
		WHERE TrainingID = @ID
			
		DECLARE GymTrainingCusts CURSOR FOR
			SELECT CONVERT(DATE,EndDateOfSubscription)
				FROM GymTrainingRegistrationCusts
					WHERE TrainingID							= @ID
					  AND CONVERT(DATE, EndDateOfSubscription)	< @EndDateSchedule

		OPEN GymTrainingCusts
		FETCH NEXT FROM GymTrainingCusts INTO @EndDateOfSubscription 

		WHILE @@FETCH_STATUS = 0
		BEGIN

			UPDATE GymTrainingRegistrationSchedule
				SET SessionDate	= @EndDateOfSubscription
			WHERE TrainingID	= @ID
			  AND SessionDate	> @EndDateOfSubscription

			FETCH NEXT FROM GymTrainingCusts INTO @EndDateOfSubscription

		END

		CLOSE GymTrainingCusts
		DEALLOCATE GymTrainingCusts

	END
	
	UPDATE GymTrainingRegistrations
		SET TrainingRegistrationStatusID = 'Fetched'
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_FinalApprove
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingRegistration_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TrainingStatusID				VARCHAR(50)			DECLARE @SessionID						INT
	DECLARE @Employees						NVARCHAR(MAX)		DECLARE @ProgrammeStatusID				VARCHAR(50)
	DECLARE @CurrencyID						VARCHAR(4)			DECLARE @ExchangeRate					DECIMAL(18,6)
	DECLARE @MainCurrencyID					VARCHAR(50)

	DECLARE @TrainingProgrammeID			INT					
	DECLARE @Amount							DECIMAL(18,6)		DECLARE @MainCurrencyAmount				DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)		DECLARE @MainCurrencyRemaining			DECIMAL(18,6)
	DECLARE @MCCommissionAmountPerSession	DECIMAL(18,6)		DECLARE @MCRevenueAmountPerSession		DECIMAL(18,6)	

	DECLARE @ScheduleAttendanceID			INT					DECLARE @TrainingSessionID				INT

	DECLARE @TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@TrainingStatusID				= TrainingRegistrationStatusID				,
			@TrainingProgrammeID			= TrainingProgrammeID						,
			@Amount							= Amount									,
			@NetTotalAfterTax				= NetTotalAfterTax							,
			@MainCurrencyAmount				= MainCurrencyAmount						,
			@MainCurrencyRemaining			= MainCurrencyRemaining						,
			@MCCommissionAmountPerSession	= MainCurrencyCommissionAmountPerSession	,
			@MCRevenueAmountPerSession		= MainCurrencyRevenueAmountPerSession		,
			@CurrencyID						= CurrencyID								,
			@ExchangeRate					= ExchangeRate								,
			@MainCurrencyID					= MainCurrencyID
		FROM GymTrainingRegistrations
	WHERE ID = @ID

	IF @TrainingStatusID = 'Requested'
	BEGIN

		SELECT @ProgrammeStatusID = ProgrammeStatusID
			FROM GymTrainingProgrammes
		WHERE ID = @TrainingProgrammeID

		IF @ProgrammeStatusID <> 'Approved'
		BEGIN

			SET @ErrorMessage = 'Training Programme status should be Approved'

			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة البرنامج التدريبي لابد أن تكون موافقة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE
		BEGIN

			UPDATE GymTrainingRegistrations
				SET TrainingRegistrationStatusID = 'Approved'
			WHERE ID = @ID

			UPDATE GymTrainingProgrammes
				SET TotalAmount								= ISNULL(TotalAmount							,0)	+ @Amount						,
					Remaining								= ISNULL(Remaining								,0)	+ @Amount						,
					MainCurrencyCommissionAmountPerSession	= ISNULL(MainCurrencyCommissionAmountPerSession	,0)	+ @MCCommissionAmountPerSession	,
					MainCurrencyRevenueAmountPerSession		= ISNULL(MainCurrencyRevenueAmountPerSession	,0)	+ @MCRevenueAmountPerSession	,
					MainCurrencyTotalAmount					= ISNULL(MainCurrencyTotalAmount				,0)	+ @MainCurrencyAmount			, 
					MainCurrencyRemaining					= ISNULL(MainCurrencyRemaining					,0)	+ @MainCurrencyAmount
			WHERE ID = @TrainingProgrammeID

		END

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Training status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة البرنامج لابد أن تكون مطلوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_FirstApprove

CREATE PROCEDURE [dbo].[GymTrainingRegistration_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TrainingRegistrationStatusID	VARCHAR(50)			
	
	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT @TrainingRegistrationStatusID = TrainingRegistrationStatusID
		FROM GymTrainingRegistrations
	WHERE ID = @ID

	IF @TrainingRegistrationStatusID = 'Fetched'
	BEGIN

		UPDATE GymTrainingRegistrations
			SET TrainingRegistrationStatusID = 'Requested'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Training registration status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لابد أن تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_Reject

CREATE PROCEDURE [dbo].[GymTrainingRegistration_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TrainingRegistrationStatusID	VARCHAR(50)

	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT @TrainingRegistrationStatusID = TrainingRegistrationStatusID
		FROM GymTrainingRegistrations
	WHERE ID = @ID

	IF @TrainingRegistrationStatusID IN ( 'Fetched' , 'Created' )
	BEGIN

		UPDATE GymTrainingRegistrations
			SET TrainingRegistrationStatusID = 'Rejected'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Training registration status should be Fetched or Created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لابد أن تكون جلب او منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_Validate



CREATE PROCEDURE [dbo].[GymTrainingRegistration_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @TrainingStatusID						VARCHAR(50)			DECLARE @TransDate						DATE
	DECLARE @StartDate								DATE				DECLARE @TrainingTypeID					INT
	DECLARE @NetTotalAfterDiscount					DECIMAL(18,6)		DECLARE @EndDate						DATE
	DECLARE @NetTotalAfterTax						DECIMAL(18,6)		DECLARE @TaxAmount						DECIMAL(18,6)
	DECLARE @NumberOfSessions						INT					DECLARE @CommissionPercentage			DECIMAL(18,6)
	DECLARE @DurationSessionInHours					DECIMAL(18,6)		DECLARE @DurationSessionInMinutes		DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(4)			DECLARE @Amount							DECIMAL(18,6)
	DECLARE @CustID									INT					DECLARE @TrainingProgrammeID			INT

	DECLARE @ForSubscribers							BIT					DECLARE	@ValidateEndDate				BIT

	DECLARE @EndDate_Sub							DATE				DECLARE @GymSubscriptionID				INT	
	DECLARE @SubscriptionStatusID					VARCHAR(50)
	DECLARE @NumberOfSessions_InActive				INT					DECLARE @NumberOfDays_InActive			INT

	DECLARE @TotalCommissionPercentageTrainers		DECIMAL(18,6)		DECLARE @MaxCountOfReSchedule			INT
	DECLARE @NumberOfSessions_Prog					INT
	DECLARE @PricePerOneHour						DECIMAL(18,6)
	DECLARE @Amount_Prog							DECIMAL(18,6)		DECLARE @MaxCountOfSessionPerDay		INT
	DECLARE @MaxNumberOfCust						INT

	DECLARE @EmpID									INT					DECLARE @EmpStatusID					VARCHAR(50)

	DECLARE @Day									DATE
	DECLARE @FromTime								DATETIME			DECLARE @ToTime							DATETIME

	DECLARE @TotalAmount_PS							DECIMAL(18,6)		DECLARE @EndDate_Prog					DATE
	DECLARE @FromDate								DATE				DECLARE @ToDate							DATE
	DECLARE @NumberOfDays_New						INT					DECLARE @NumberOfDays_Prog				INT
	DECLARE @DurationSessionInMinutes_Prog			INT					DECLARE @DurationSessionInHours_Prog	DECIMAL(18,6)

	DECLARE @TotalCommissionPercentage				DECIMAL(18,6)		DECLARE @TotalNumberOfSessions			INT

	DECLARE @TotalNetTotalAfterDiscount				DECIMAL(18,6)
	DECLARE @TotalNetTotalAfterTax					DECIMAL(18,6)		DECLARE @TotalTaxAmount					DECIMAL(18,6)
	DECLARE @DaysToBeInactive						INT
	DECLARE @EndDateOfSubscription					DATE				DECLARE @EndDateSchedule				DATE	

	DECLARE @TransCount								INT					DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@TrainingStatusID			= TrainingRegistrationStatusID	,
			@TransDate					= CONVERT(DATE,TransDate)		, @StartDate				= CONVERT(DATE,StartDate)	,
			@EndDate					= CONVERT(DATE,EndDate)			, @NetTotalAfterDiscount	= NetTotalAfterDiscount		,
			@NetTotalAfterTax			= NetTotalAfterTax				, @TrainingProgrammeID		= TrainingProgrammeID		,
			@TaxAmount					= TaxAmount						, @NumberOfSessions			= NumberOfSessions			,
			@CommissionPercentage		= TotalCommissionPercentage		, @DurationSessionInHours	= DurationSessionInHours	,
			@DurationSessionInMinutes	= DurationSessionInMinutes		, @MainCurrencyID			= MainCurrencyID			,
			@Amount						= Amount						, @CustID					= CustID					,
			@GymSubscriptionID			= GymSubscriptionID
		FROM GymTrainingRegistrations
	WHERE ID = @ID

	IF @TrainingStatusID = 'Requested'
	BEGIN
		
		SELECT	@TrainingTypeID						= TrainingTypeID			, 
				@TotalCommissionPercentageTrainers	= TotalCommissionPercentage	,
				@NumberOfSessions_Prog				= NumberOfSessions			,
				@DurationSessionInMinutes_Prog		= DurationSessionInMinutes	, 
				@DurationSessionInHours_Prog		= DurationSessionInHours	,
				@Amount_Prog						= Amount
			FROM GymTrainingProgrammes
		WHERE ID = @TrainingProgrammeID

		SELECT @EndDate_Prog = MAX(SessionDate)
			FROM GymTrainingProgrammeSchedule
		WHERE TrainingProgrammeID = @TrainingProgrammeID

		SELECT	@MaxCountOfSessionPerDay	= ISNULL(MaxCountOfSessionPerDay,0)	,
				@MaxNumberOfCust			= ISNULL(MaxNumberOfCust,0)			,
				@ForSubscribers				= ISNULL(ForSubscribers,0)			,
				@ValidateEndDate			= ISNULL(ValidateEndDate,0)
			FROM GymTrainingTypes
		WHERE ID = @TrainingTypeID

		SELECT	@TotalAmount_PS = SUM(Amount)		,
				@FromDate		= MIN(FromDate )	,
				@ToDate			= MAX(ToDate)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingRegistrationID = @ID

		IF CONVERT(DATE, @TransDate) > CONVERT (DATE, @StartDate)
		BEGIN

			SET @ErrorMessage = 'Transaction date should be before start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ حركة التدريب لابد ان يكون قبل بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF	@NetTotalAfterTax > 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GymTrainingRegistrationPaymentSchedule
			WHERE TrainingRegistrationID = @ID

			IF ISNULL ( @TransCount , 0 ) = 0
			BEGIN

				SET @ErrorMessage = 'There are no transactions in the payment schedule screen'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لا يوجد حركات في شاشة جدولة الدفع'

				RAISERROR(@ErrorMessage , 18 , 1)    
				RETURN

			END

		END

		IF CONVERT(DATE, @StartDate) > CONVERT(DATE, @EndDate)
		BEGIN

			SET @ErrorMessage = 'End date should be after start date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ انتهاء فاعلية التدريب لا بد أن يكون بعد بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingRegistrations
		WHERE TrainingProgrammeID			= @TrainingProgrammeID
		  AND TrainingRegistrationStatusID	= 'Active'

		IF ISNULL(@TransCount,0) >= @MaxNumberOfCust
		BEGIN

			SET @ErrorMessage = 'Number of customers for this programme is full'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد العملاء لهذا البرنامج ممتلئ'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @ForSubscribers = 1
		BEGIN

			SELECT @GymSubscriptionID = ID
				FROM GymSubscription
			WHERE CustID				= @CustID
			  AND SubscriptionStatusID	= 'Active'
			  AND ID					= (	SELECT MAX(ID)
												FROM GymSubscription
													WHERE CustID				= @CustID
													  AND SubscriptionStatusID	= 'Active' )

			IF @GymSubscriptionID IS NOT NULL
			BEGIN

				SELECT	@EndDate_Sub			= ISNULL(ExtendedEndDate,EndDate)	, 
						@SubscriptionStatusID	= SubscriptionStatusID
					FROM GymSubscription
				WHERE ID = @GymSubscriptionID

				IF @SubscriptionStatusID <> 'Active'
				BEGIN

					SET @ErrorMessage = 'Subscription status for customer is inactive'

					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة اشتراك العميل غير فعالة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @ValidateEndDate = 1
				BEGIN

					IF @EndDate_Sub < @EndDate_Prog
					BEGIN

						SET @ErrorMessage = 'End date of subscription before end date of programme, please check programme and subscription end date'

						IF @LanguageID = 2
							SET @ErrorMessage = 'تاريخ انتهاء الاشتراك قبل تاريخ انتهاء البرنامج ، يرجى التحقق من تاريخ انتهاء الاشتراك والبرنامج'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

			END

			ELSE IF @GymSubscriptionID IS NULL
			BEGIN

				SET @ErrorMessage = 'Subscription status for customer is inactive'

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة اشتراك العميل غير فعالة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		SET @NumberOfDays_InActive = DATEDIFF ( DAY , @TransDate , @EndDate_Sub )

		SET @NumberOfSessions_InActive = @NumberOfDays_InActive * @MaxCountOfSessionPerDay

		IF @NumberOfSessions > @NumberOfSessions_InActive
		BEGIN

			SET @ErrorMessage = 'It is not possible to complete the number of sessions specified for the specified customers' 
									+' according to the expiry date of the subscriptions for customers, '
									+'please choose a number of quotas less than the specified'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يمكن اكمال عدد الحصص المحددة للعملاء المحددين ' 
									+'حسب تاريخ انتهاء الاشتراكات للعملاء، يرجى اختيار عدد حصص اقل من المحدد'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @NumberOfSessions <> @NumberOfSessions_Prog
		BEGIN

			SET @ErrorMessage = 'Number of training sessions specified is not equal to the number of training sessions in the training programmes'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الحصص التدريبية المحددة لا يساوي عدد الحصص التدريبية في المعتمد في شاشة برامج التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TotalCommissionPercentageTrainers <> @CommissionPercentage
		BEGIN

			SET @ErrorMessage = 'Total commission percentage for trainers specified is not equal to the total commission percentage in the training programmes'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع نسبة العمولة للمدربين المحدد لا يساوي مجموع نسبة العمولة المعتمد في شاشة برامج التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @DurationSessionInHours_Prog <> @DurationSessionInHours
		BEGIN

			SET @ErrorMessage = 'Duration session in hours is not equal to the duration session in hours in the training programmes'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مدة الجلسة الواحدة بالساعات لا يساوي مدة الجلسة المحددة بالساعات في شاشة برامج التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @DurationSessionInMinutes_Prog <> @DurationSessionInMinutes
		BEGIN

			SET @ErrorMessage = 'Duration session in minutes is not equal to the duration session in hours in the training programmes'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مدة الجلسة الواحدة بالدقائق لا يساوي مدة الجلسة المحددة بالدقائق في شاشة برامج التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @Amount_Prog <> @Amount
		BEGIN

			SET @ErrorMessage = 'Calculated amount in the main does not equal the calculated amount in the training programmes screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'المبلغ المحسوب في الرئيسية لا يساوي المبلغ المحسوب في شاشة برامج التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TotalAmount_PS = 0

		SELECT @TotalAmount_PS = SUM(Amount)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingRegistrationID = @ID

		IF @TotalAmount_PS <> @NetTotalAfterTax
		BEGIN

			SET @ErrorMessage = 'Training amount after calculating the tax is not equal to the sum of the amount in the payment schedule'

			IF @LanguageID = 2
				SET @ErrorMessage = 'سعر التدريب بعد احتساب الضريبة لا يساوي مجموع السعر في جدولة الدفع'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE, @FromDate) <> CONVERT(DATE, @StartDate)
		BEGIN

			SET @ErrorMessage = 'Date of the first payment in the payment scheduling screen does not equal the date of the start of the training '

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ اول دفعة في شاشة جدولة الدفع لا يساوي تاريخ بدأ التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE,@ToDate) <> CONVERT(DATE,@EndDate)
		BEGIN

			SET @ErrorMessage = 'Date of the last payment in the payment scheduling screen does not equal the end date of the training '

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ اخر دفعة في شاشة جدولة الدفع لا يساوي تاريخ نهاية التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Training registration status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة التسجيل للتدريب لابد أن تكون مطلوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistration_Validate_Backup



-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTraining_Validate_Backup]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@TrainingTypeID					VARCHAR(250)			DECLARE	@TrainingStatusID					VARCHAR(50)	
	DECLARE	@TransDate						DATETIME
	DECLARE	@StartDate						DATETIME				DECLARE	@EndDate							DATETIME
	DECLARE	@TaxGroupID						INT						DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)
	DECLARE	@TotalDiscount					DECIMAL(18,6)			DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)
	DECLARE	@TotalTax						DECIMAL(18,6)			DECLARE	@NetTotalAfterTax					DECIMAL(18,6)
	DECLARE	@PaymentTermID					INT						DECLARE	@NumberOfSessions					INT
	DECLARE	@DurationSessionInMinutes		INT						DECLARE	@DurationSessionInHours				DECIMAL(18,6)
	DECLARE	@TotalPrice						DECIMAL(18,6)			DECLARE	@Settled							DECIMAL(18,6)
	DECLARE	@Remaining						DECIMAL(18,6)			DECLARE	@TotalCommissionPercentage			DECIMAL(18,6)
	DECLARE	@CreatedUser					VARCHAR(50)				DECLARE	@CreatedDate						DATE
	DECLARE	@Note							VARCHAR(50)				DECLARE @TrainingSeqID						INT

	DECLARE @CountID						INT						DECLARE @AmountToBePaid						DECIMAL(18,6)
	DECLARE @CustID							INT						DECLARE @CountCustID						INT
	DECLARE @CountTrainerID					INT						DECLARE @NumberOfSessions_Trainer			INT
	DECLARE @NumberOfTrainer				INT						DECLARE @TotalCommissionPercentageTrainers	DECIMAL(18,6)
	DECLARE @NumberOfCust					INT						DECLARE	@GracePeriodToCancel				INT	
	DECLARE @MaxCountOfReSchedule			INT						DECLARE @DaysToBeInActive					INT
	DECLARE @CommissionPercentage			DECIMAL(18,6)			DECLARE @MinDurationInMinutes				DECIMAL(18,6)
	DECLARE @MinDurationInHours				DECIMAL(18,6)			DECLARE @CountScheduleID					INT
	DECLARE @DurationInMinutes_Schedule		DECIMAL(18,6)			DECLARE @DurationInHours_Schedule			DECIMAL(18,6)
	DECLARE @MaxDurationInHours				DECIMAL(18,6)			DECLARE @MaxDurationInMinutes				DECIMAL(18,6)
					
	DECLARE @ExpiryPeriodTypeID				VARCHAR(50)				DECLARE @ExpiryPeriodValue					INT
	DECLARE @Seq							INT						DECLARE @EndDate_Type						DATETIME
	DECLARE @FromDate						DATETIME				DECLARE @ToDate								DATETIME
	DECLARE @Price							DECIMAL(18,6)			DECLARE @TotalPrice_Schedule				DECIMAL(18,6)

	DECLARE @NumberOfDays_New				INT						DECLARE @NumberOfDays_Type					INT

	DECLARE @ErrorMessage					VARCHAR(255)

	SELECT	@TrainingTypeID				= TrainingTypeID				, @TrainingStatusID				= TrainingStatusID				,
			@TransDate					= TransDate						,
			@StartDate					= StartDate						, @EndDate						= EndDate						,
			@NetTotalBeforeDiscount		= NetTotalBeforeDiscount		,
			@TotalDiscount				= TotalDiscount					, @NetTotalAfterDiscount		= NetTotalAfterDiscount			,
			@TotalTax					= TaxAmount						, @NetTotalAfterTax				= NetTotalAfterTax				,
			@NumberOfSessions			= NumberOfSessions				,
			@DurationSessionInMinutes	= DurationSessionInMinutes		, @DurationSessionInHours		= DurationSessionInHours		,
			@TotalPrice					= CalculatedAmount				, @Settled						= Settled						,
			@Remaining					= Remaining						, @TotalCommissionPercentage	= TotalCommissionPercentage		,
			@CreatedUser				= CreatedUser					, @CreatedDate					= CreatedDate					,
			@FromDate					= StartDate
		FROM GymTraining
	WHERE ID = @ID

	IF @TrainingStatusID = 'Requested'
	BEGIN
	
		SELECT	@NumberOfTrainer					= NumberOfTrainer					, @NumberOfCust			= NumberOfCust			, 
				@TotalCommissionPercentageTrainers	= TotalCommissionPercentageTrainers	, @MaxCountOfReSchedule	= MaxCountOfReSchedule	, 
				@GracePeriodToCancel				= GracePeriodToCancel				,
				@ExpiryPeriodTypeID					= ExpiryPeriodTypeID				, @ExpiryPeriodValue	= ExpiryPeriodValue
			FROM GymTrainingTypes
		WHERE ID = @TrainingTypeID

		SELECT	@FromDate	= MAX(FromDate )	,
				@ToDate		= MAX(ToDate)
			FROM GymTrainingPaymentSchedule
		WHERE TrainingID = @ID

		IF @ExpiryPeriodTypeID = 'Daily'
			SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(DAY , @ExpiryPeriodValue , @StartDate ))

		ELSE IF @ExpiryPeriodTypeID = 'Weekly'
				SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(WEEK , @ExpiryPeriodValue , @StartDate ))

		ELSE IF @ExpiryPeriodTypeID = 'Monthly'
				SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(MONTH , @ExpiryPeriodValue , @StartDate ))

		ELSE IF @ExpiryPeriodTypeID = 'Yearly'
				SET @EndDate_Type = DATEADD (DAY , -1 , DATEADD(YEAR , @ExpiryPeriodValue , @StartDate ))

		SET @NumberOfDays_Type = DATEDIFF ( DAY , DATEADD ( DAY , -1 , @StartDate ) , @EndDate_Type )

		SET @NumberOfDays_New =  DATEDIFF (DAY , @StartDate , DATEADD ( DAY , 1 , @EndDate ) )

		IF @NumberOfDays_New <> @NumberOfDays_Type
		BEGIN

			SET @ErrorMessage = 'Total number of days in the subscription type does not equal the number of subscription days'

			IF @LanguageID = 2
				SET @ErrorMessage = 'مجموع عدد الايام في شاشة انواع الاشتراكات لا يساوي عدد ايام الاشتراك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @FromDate <> @StartDate
		BEGIN

			SET @ErrorMessage = ''

			IF @LanguageID = 2
				SET @ErrorMessage = ''

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @ToDate <> @EndDate
		BEGIN

			SET @ErrorMessage = ''

			IF @LanguageID = 2
				SET @ErrorMessage = ''

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE,@TransDate) > CONVERT (DATE,@StartDate)
		BEGIN

			SET @ErrorMessage = 'Training date should be before start date'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ التدريب لابد ان يكون قبل بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF CONVERT(DATE,@StartDate) < CONVERT(DATE,@EndDate)
		BEGIN

			SET @ErrorMessage = 'End date should be after start date'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ انتهاء فاعلية التدريب لا بد أن يكون بعد بداية تفعيل التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		
		SELECT	@CountCustID	= COUNT(ID)				--, 
				--@AmountToBePaid	= SUM(AmountToBePaid)
			FROM GymTrainingCusts
		WHERE TrainingID = @ID

		IF ISNULL(@CountCustID , 0) > 0 
		BEGIN

			IF @AmountToBePaid <> @NetTotalAfterDiscount
			BEGIN

				SET @ErrorMessage = 'Amount customers have to pay is not equal to the total amount for the training'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ الذي سيتم دفعه من العملاء لا يساوي المبلغ الإجمالي للتدريب' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @CountCustID <> @NumberOfCust
			BEGIN

				SET @ErrorMessage = 'Number of customers specified does not equal the number of customers approved for this type of training'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'عدد العملاء المحددين لا يساوي عدد العملاء المعتمدين لهذا النوع من التدريبات'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE
			BEGIN

				DECLARE DaysToBeInActive CURSOR FOR
					SELECT DaysToBeInactive
						FROM GymTrainingCusts
							WHERE TrainingID = @ID

				OPEN DaysToBeInActive

				FETCH NEXT FROM DaysToBeInActive INTO @DaysToBeInactive
				
				WHILE (@@FETCH_STATUS = 0 )
				BEGIN

					IF @DaysToBeInactive <= 0
					BEGIN

						SET @ErrorMessage = 'There are inactive subscriptions for selected customers'
		
						IF @LanguageID = 2
							SET @ErrorMessage = 'يوجد اشتراكات غير فعالة للعملاء المحددين'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					FETCH NEXT FROM DaysToBeInActive INTO @DaysToBeInactive

				END
				CLOSE DaysToBeInActive
				DEALLOCATE DaysToBeInActive

			END

		END

		ELSE IF ISNULL(@CountCustID , 0) = 0 
		BEGIN

			SET @ErrorMessage = 'Number of customers specified does not equal the number of customers approved for this type of training'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد العملاء المحددين لا يساوي عدد العملاء المعتمدين لهذا النوع من التدريبات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @CountTrainerID = COUNT(ID)
			FROM GymTrainingTrainer
		WHERE TrainingID = @ID

		IF ISNULL(@CountTrainerID,0) > 0
		BEGIN

			IF @CountTrainerID <> @NumberOfTrainer
			BEGIN

				SET @ErrorMessage = 'Number of trainers specified does not equal the number of trainers approved for this type of training'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'عدد المدربين المحددين لا يساوي عدد المدربين المعتمدين لهذا النوع من التدريبات'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE
			BEGIN

				SELECT @NumberOfSessions_Trainer = SUM(NumberOfSessions)	, @CommissionPercentage = SUM(CommissionPercentage)
					FROM GymTrainingTrainer
				WHERE TrainingID = @ID

				IF @NumberOfSessions_Trainer > @NumberOfSessions
				BEGIN

					SET @ErrorMessage = 'Number of sessions requested by the customers is not equal to the number of sessions specified for the trainers'
		
					IF @LanguageID = 2
						SET @ErrorMessage = 'عدد الحصص التي طلبها العميل لا تساوي عدد الحصص المحدد للمدربين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @CommissionPercentage <> @TotalCommissionPercentageTrainers
				BEGIN

					SET @ErrorMessage = 'Total commission percentage for trainers is not equal to the percentage specified in this type of training'
		
					IF @LanguageID = 2
						SET @ErrorMessage = 'مجموع نسبة العمولة للمدربين لا يساوي النسبة المحددة في هذا النوع من التدريبات'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			END
		END

		ELSE IF ISNULL(@CountTrainerID,0) = 0
		BEGIN

			SET @ErrorMessage = 'Number of trainers specified does not equal the number of trainers approved for this type of training'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد المدربين المحددين لا يساوي عدد المدربين المعتمدين لهذا النوع من التدريبات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @CountScheduleID = COUNT(ID)	
			FROM GymTrainingSchedule
		WHERE TrainingID = @ID

		IF ISNULL(@CountScheduleID,0) > 0
		BEGIN

			IF @CountScheduleID <> @NumberOfSessions
			BEGIN

				SET @ErrorMessage = 'Number of days specified for training is more than the number of sessions required by the customer'
		
				IF @LanguageID = 2
					SET @ErrorMessage = 'عدد الايام المحددة للتدريب اكثر من عدد الحصص المطلوبة من العميل'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			DECLARE DurationOfSession CURSOR FOR
				SELECT DurationInMinutes , DurationInHours
					FROM GymTrainingSchedule
						WHERE TrainingID = @ID

			OPEN DurationOfSession

			FETCH NEXT FROM DurationOfSession INTO @DurationInMinutes_Schedule , @DurationInHours_Schedule

			WHILE (@@FETCH_STATUS = 0 )
			BEGIN

				IF @DurationInMinutes_Schedule <> @DurationSessionInMinutes
				BEGIN

					SET @ErrorMessage = 'Duration of one session per minute in the training schedule is not equal to the duration of the session in the main'
		
					IF @LanguageID = 2
						SET @ErrorMessage = 'مدة الحصة الواحدة بالدقائق في جدول التدريب لا تساوي مدة الحصة المعتمدة في الرئيسية'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @DurationInHours_Schedule <> @DurationSessionInHours
				BEGIN

					SET @ErrorMessage = 'Duration of one session per minute in the training schedule is not equal to the duration of the session in the main'
		
					IF @LanguageID = 2
						SET @ErrorMessage = 'مدة الحصة الواحدة بالساعات في جدول التدريب لا تساوي مدة الحصة المعتمدة في الرئيسية'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			END
		END

		ELSE
		BEGIN

			SET @ErrorMessage = 'Number of days specified for training is more than the number of sessions required by the customer'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الايام المحددة للتدريب اكثر من عدد الحصص المطلوبة من العميل'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
	END
	
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Training status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة التدريب لابد أن تكون مطلوب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistrationCusts_Create

CREATE PROCEDURE [dbo].[GymTrainingRegistrationCusts_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TrainingID						INT					DECLARE @GymSubscriptionID					INT
	DECLARE @CustID							INT					DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr					NVARCHAR(250)		DECLARE @Amount								DECIMAL(18,6)
	DECLARE @Settled						DECIMAL(18,6)		DECLARE @Remaining							DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)		DECLARE @DiscountPercentage					DECIMAL(18,6)
	DECLARE @TotalDiscount					DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)
	DECLARE @TaxGroupID						INT					DECLARE @TaxAmount							DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)		DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @EndDateOfSubscription			DATE				DECLARE @DaysToBeInactive					INT
	DECLARE @MainCurrencyAmount				DECIMAL(18,6)		DECLARE @MainCurrencySettled				DECIMAL(18,6)
	DECLARE @MainCurrencyRemaining			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @MainCurrencyTaxAmount			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @MainCurrencyTotalDiscount		DECIMAL(18,6)

	DECLARE @Amount_C						DECIMAL(18,6)		DECLARE @MainCurrencyAmount_C				DECIMAL(18,6)
	
	DECLARE @Amount_PS						DECIMAL(18,6)		DECLARE @MainCurrencyAmount_PS				DECIMAL(18,6)

	DECLARE @GymTrainingPaymentSchedule		INT					DECLARE @GymTrainingPaymentSchedule_Max		INT
	DECLARE @Amount_R						DECIMAL(18,6)		DECLARE @MainCurrencyAmount_R				DECIMAL(18,6)

	DECLARE @NetTotalAfterTax_P				DECIMAL(18,6)		DECLARE @NetTotalAfterTax_C					DECIMAL(18,6)
	DECLARE @EditRecord						BIT

	DECLARE @TransCount						INT					DECLARE @ErrorMessage					VARCHAR(250)

	SELECT  @TrainingID				= TrainingID				, @GymSubscriptionID					= GymSubscriptionID					, 
			@CustID					= CustID					, @DescriptionEn						= DescriptionEn						, 
			@DescriptionAr			= DescriptionAr				, @Amount								= Amount							, 
			@Settled				= Settled					, @Remaining							= Remaining							, 
			@NetTotalBeforeDiscount	= NetTotalBeforeDiscount	, @DiscountPercentage					= DiscountPercentage				, 
			@TotalDiscount			= TotalDiscount				, @NetTotalAfterDiscount				= NetTotalAfterDiscount				, 
			@TaxGroupID				= TaxGroupID				, @TaxAmount							= TaxAmount							, 
            @NetTotalAfterTax		= NetTotalAfterTax			, @CurrencyID							= CurrencyID						, 
			@MainCurrencyID			= MainCurrencyID			, @ExchangeRate							= ExchangeRate						, 
			@EndDateOfSubscription	= EndDateOfSubscription		, @DaysToBeInactive						= DaysToBeInactive					, 
			@MainCurrencyAmount		= MainCurrencyAmount		, @MainCurrencySettled					= MainCurrencySettled				, 
			@MainCurrencyRemaining	= MainCurrencyRemaining		, @MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount	, 
            @MainCurrencyTaxAmount	= MainCurrencyTaxAmount		, @MainCurrencyNetTotalAfterTax			= MainCurrencyNetTotalAfterTax		,
			@EditRecord				= ISNULL(EditRecord,0)
		FROM GymTrainingRegistrationCusts
	WHERE ID = @ID

	BEGIN

		IF @Amount <= 0 
		BEGIN

			SET @Amount				= 0
			SET @TotalDiscount		= 0
			SET	@DiscountPercentage	= 0

		END

		SET @NetTotalBeforeDiscount	= @Amount 

		SET @NetTotalBeforeDiscount	= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount	, @CurrencyID, -1)

		SET @TotalDiscount			= 0

		IF @Amount > 0 
		BEGIN

			IF ISNULL (@DiscountPercentage , 0 ) >= 0 
			BEGIN

				IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
				BEGIN

					SET @DiscountPercentage = 0
					SET @TotalDiscount		= 0

				END

				SET @TotalDiscount = @NetTotalBeforeDiscount	* ISNULL (@DiscountPercentage , 0 ) / 100

			END

			IF @TotalDiscount > 0
			BEGIN

				IF @TotalDiscount > @NetTotalBeforeDiscount OR @TotalDiscount < 0
					SET @TotalDiscount = 0

				SET @DiscountPercentage = @TotalDiscount * 100	/ @NetTotalBeforeDiscount

			END

		END

		SET @TotalDiscount						= DBO.Currency_GetRoundedValue(@TotalDiscount	, @CurrencyID, -1)

		SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @TotalDiscount
		SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount	, @CurrencyID, -1)

		SET @MainCurrencyAmount					= @Amount * @ExchangeRate
		SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyAmount	, @MainCurrencyID	, -1)

		SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
		SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationCusts
			SET NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
				TotalDiscount						= @TotalDiscount						,
				NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
				MainCurrencyAmount					= @MainCurrencyAmount					,
				MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount
		WHERE ID = @ID

	END

	EXECUTE LedgerTaxTransactions_CreateAutomatic	'GymTrainingCusts'	, @ID			, NULL			,
													NULL				, NULL			, NULL			,
													NULL				, NULL			, NULL			,
													@CompanyID			, @UserID		, @LanguageID

	SELECT	@NetTotalAfterTax					= NetTotalAfterTax											,
			@TaxAmount							= TaxAmount													,
			@MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax								,
			@MainCurrencyTaxAmount				= MainCurrencyTaxAmount										,
			@NetTotalBeforeDiscount				= NetTotalBeforeDiscount									,	
			@TotalDiscount						= TotalDiscount												,
			@NetTotalAfterDiscount				= NetTotalAfterDiscount										,
			@MainCurrencyAmount					= MainCurrencyAmount										,	
			@MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount							,
			@MainCurrencyTotalDiscount			= MainCurrencyAmount - MainCurrencyNetTotalAfterDiscount
		FROM GymTrainingRegistrationCusts
	WHERE ID = @ID

	UPDATE GymTrainingRegistrationCusts
		SET Remaining				= @NetTotalAfterTax				,
			Settled					= 0								,
			MainCurrencyRemaining	= @MainCurrencyNetTotalAfterTax	,
			MainCurrencySettled		= 0
	WHERE ID = @ID

	SELECT	@GymTrainingPaymentSchedule_Max	= MAX(ID)		,
			@Amount_PS						= SUM(Amount)
		FROM GymTrainingRegistrationPaymentSchedule
	WHERE TrainingCustID = @ID

	IF @NetTotalAfterTax <> @Amount_PS
	BEGIN

		UPDATE GymTrainingRegistrationPaymentSchedule
			SET	Amount					= Amount				+ @TaxAmount				,
				MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyTaxAmount	,
				Remaining				= Remaining				+ @TaxAmount				,
				MainCurrencyRemaining	= MainCurrencyRemaining	+ @MainCurrencyTaxAmount
		WHERE TrainingCustID	= @ID
		  AND ID				= @GymTrainingPaymentSchedule_Max
		  
		SELECT	@GymTrainingPaymentSchedule_Max	= MAX(ID)		,
				@Amount_PS						= SUM(Amount)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingCustID = @ID

		SET @Amount_R				= @NetTotalAfterTax - @Amount_PS
		SET @Amount_R				= DBO.Currency_GetRoundedValue(@Amount_R				, @CurrencyID, -1)

		SET @MainCurrencyAmount_R	= @Amount_R * @ExchangeRate
		SET @MainCurrencyAmount_R	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount_R	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationPaymentSchedule
			SET Amount					= Amount				+ @Amount_R				,
				MainCurrencyAmount		= MainCurrencyAmount	+ @MainCurrencyAmount_R	,
				Remaining				= Remaining				+ @Amount_R				,
				MainCurrencyRemaining	= MainCurrencyRemaining + @MainCurrencyAmount_R
		WHERE TrainingCustID	= @ID
		  AND ID				= @GymTrainingPaymentSchedule_Max

	END

	IF @TotalDiscount > 0
	BEGIN

		SET @TransCount = 0

		SELECT	@TransCount					= COUNT(ID)		,
				@GymTrainingPaymentSchedule	= MAX(ID)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingCustID = @ID

		SET @Amount_C				= @NetTotalAfterTax / @TransCount
		SET @Amount_C				= DBO.Currency_GetRoundedValue(@Amount_C				, @CurrencyID, -1)

		SET @MainCurrencyAmount_C	= @Amount_C * @ExchangeRate	
		SET @MainCurrencyAmount_C	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount_C	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationPaymentSchedule
			SET Amount					= @Amount_C				,
				MainCurrencyAmount		= @MainCurrencyAmount_C	,
				Remaining				= @Amount_C				,
				MainCurrencyRemaining	= @MainCurrencyAmount_C
		WHERE TrainingCustID = @ID

		SELECT	@Amount_PS				 = SUM(Amount)				,
				@MainCurrencyAmount_PS	 = SUM(MainCurrencyAmount)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingCustID = @ID

		SET @Amount_R				= @NetTotalAfterTax - @Amount_PS
		SET @Amount_R				= DBO.Currency_GetRoundedValue(@Amount_R				, @CurrencyID, -1)

		SET @MainCurrencyAmount_R	= @Amount_R * @ExchangeRate
		SET @MainCurrencyAmount_R	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount_R	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationPaymentSchedule
			SET Amount					= @Amount_C				+ @Amount_R				,
				MainCurrencyAmount		= @MainCurrencyAmount_C	+ @MainCurrencyAmount_R	,
				Remaining				= @Amount_C				+ @Amount_R				,
				MainCurrencyRemaining	= @MainCurrencyAmount_C + @MainCurrencyAmount_R
		WHERE TrainingCustID	= @ID
		  AND ID				= @GymTrainingPaymentSchedule

		UPDATE GymTrainingRegistrationCusts
			SET EditRecord = 1
		WHERE ID = @ID

	END

	ELSE 
	IF @EditRecord = 1
	BEGIN

		SET @TransCount = 0

		SELECT	@TransCount					= COUNT(ID)		,
				@GymTrainingPaymentSchedule	= MAX(ID)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingCustID = @ID

		SET @Amount_C				= @NetTotalAfterTax / @TransCount
		SET @Amount_C				= DBO.Currency_GetRoundedValue(@Amount_C				, @CurrencyID, -1)

		SET @MainCurrencyAmount_C	= @Amount_C * @ExchangeRate	
		SET @MainCurrencyAmount_C	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount_C	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationPaymentSchedule
			SET Amount					= @Amount_C				,
				MainCurrencyAmount		= @MainCurrencyAmount_C	,
				Remaining				= @Amount_C				,
				MainCurrencyRemaining	= @MainCurrencyAmount_C
		WHERE TrainingCustID = @ID

		SELECT	@Amount_PS				 = SUM(Amount)				,
				@MainCurrencyAmount_PS	 = SUM(MainCurrencyAmount)
			FROM GymTrainingRegistrationPaymentSchedule
		WHERE TrainingCustID = @ID

		SET @Amount_R				= @NetTotalAfterTax - @Amount_PS
		SET @Amount_R				= DBO.Currency_GetRoundedValue(@Amount_R				, @CurrencyID, -1)

		SET @MainCurrencyAmount_R	= @Amount_R * @ExchangeRate
		SET @MainCurrencyAmount_R	= DBO.Currency_GetRoundedValue(@MainCurrencyAmount_R	, @MainCurrencyID, -1)

		UPDATE GymTrainingRegistrationPaymentSchedule
			SET Amount					= @Amount_C				+ @Amount_R				,
				MainCurrencyAmount		= @MainCurrencyAmount_C	+ @MainCurrencyAmount_R	,
				Remaining				= @Amount_C				+ @Amount_R				,
				MainCurrencyRemaining	= @MainCurrencyAmount_C + @MainCurrencyAmount_R
		WHERE TrainingCustID	= @ID
		  AND ID				= @GymTrainingPaymentSchedule

	END

END



-- SQL_STORED_PROCEDURE GymTrainingRegistrationTrainers_Create
CREATE PROCEDURE [dbo].[GymTrainingTrainers_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @NumberOfSessions					INT			
	DECLARE @CommissionPercentage				DECIMAL(18,6)			DECLARE @CommissionAmountPerSession			DECIMAL(18,6)
	DECLARE @MCCommissionAmountPerSession		DECIMAL(18,6)			DECLARE @TrainingJournalID					INT

	DECLARE @TrainingID							INT
	DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE @MCNetTotalAfterDiscount			DECIMAL(18,6)
	DECLARE @CurrencyID							VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)

	SELECT	@NumberOfSessions			= NumberOfSessions						, 
			@CommissionPercentage		= CommissionPercentage					, 
			@CommissionAmountPerSession	= CommissionAmountPerSession			,
			@TrainingID					= TrainingID
		FROM GymTrainingTrainer
	WHERE ID = @ID

	SELECT	@CurrencyID					= CurrencyID							,
			@MainCurrencyID				= MainCurrencyID						,
			@NetTotalAfterDiscount		= NetTotalAfterDiscount					,
			@MCNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount
		FROM GymTraining
	WHERE ID = @TrainingID

	SET @CommissionAmountPerSession		= @CommissionPercentage * @NetTotalAfterDiscount / 100 / @NumberOfSessions
	SET @MCCommissionAmountPerSession	= @CommissionPercentage * @MCNetTotalAfterDiscount / 100 / @NumberOfSessions

	SET @CommissionAmountPerSession		= DBO.Currency_GetRoundedValue(@CommissionAmountPerSession		, @CurrencyID, -1)
	SET @MCCommissionAmountPerSession	= DBO.Currency_GetRoundedValue(@MCCommissionAmountPerSession	, @MainCurrencyID, -1)

	UPDATE GymTrainingTrainer
		SET  CommissionAmountPerSession				= @CommissionAmountPerSession	,
			 MainCurrencyCommissionAmountPerSession	= @MCCommissionAmountPerSession
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE GymTrainingSchedule_Create
CREATE PROCEDURE [dbo].[GymTrainingSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @TrainingStatusID	VARCHAR(50)
	DECLARE @TrainingID			INT
	DECLARE @SessionDate		DATE
	DECLARE @FromTime			DATETIME
	DECLARE @ToTime				DATETIME
	DECLARE @EmpID				INT

	DECLARE @ErrorMessage		VARCHAR(250)		DECLARE @TransCount			INT
	
	SELECT	@TrainingID		= TrainingID	,
			@SessionDate	= SessionDate	, 
			@FromTime		= FromTime		, 
			@ToTime			= ToTime		,
			@EmpID			= EmpID
		FROM GymTrainingSchedule
	WHERE ID = @ID
	
	SELECT @TrainingStatusID = TrainingStatusID
		FROM GymTraining
	WHERE ID = @TrainingID

	IF @TrainingStatusID = 'Fetched'
	BEGIN
	
		DELETE FROM GymTrainingScheduleTrainerConflictTime
			WHERE TrainingSessionID = @ID

		SET @TransCount = 0

		SELECT @TransCount = COUNT(TS.ID)
			FROM GymTrainingSchedule TS
			INNER JOIN GymTraining T ON T.ID = TS.TrainingID
		WHERE TS.EmpID				= @EmpID
		  AND T.TrainingStatusID	= 'Active'

		IF ISNULL(@TransCount,0) > 0
		BEGIN
		
			INSERT INTO GymTrainingScheduleTrainerConflictTime
				(	CompanyID					, EmpID						, SessionDate		,
					FromTime					, ToTime					, DurationInMinutes	,
					DurationInHours				, TrainingSessionID			, TrainingID		)

			SELECT	@CompanyID					, @EmpID					, SessionDate		,
					CONVERT(TIME,TS.FromTime)	, CONVERT(TIME,TS.ToTime)	, DurationInMinutes	,
					DurationInHours				, @ID						, @TrainingID
				FROM GymTrainingSchedule TS
				INNER JOIN GymTraining T ON T.ID = TS.TrainingID
			WHERE TS.EmpID				= @EmpID
			  AND SessionDate			= @SessionDate
			  AND TrainingID			<> @TrainingID
			  AND T.TrainingStatusID	= 'Active'
			  AND TS.FromTime			IS NOT NULL
			  AND TS.ToTime				IS NOT NULL

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingScheduleTrainerConflictTime
		WHERE EmpID											= @EmpID
		  AND SessionDate									= @SessionDate
		  AND ( DATEADD(MINUTE,1,CONVERT(TIME,FromTime))	BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime)
		    OR	DATEADD(MINUTE,-1,CONVERT(TIME,ToTime))		BETWEEN CONVERT(TIME,@FromTime) AND CONVERT(TIME,@ToTime) )
		  AND TrainingSessionID								= @ID

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			UPDATE GymTrainingSchedule
				SET ConflictTime = 0
			WHERE ID = @ID

		END

		ELSE IF ISNULL(@TransCount,0) > 0
		BEGIN

			UPDATE GymTrainingSchedule
				SET ConflictTime = 1
			WHERE ID = @ID

		END

	END
	
	ELSE
	BEGIN

		SET @ErrorMessage = 'Training status should be Fetched'
						
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة التدريب لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingScheduleAttendance_Create
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingScheduleAttendance_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @SessionStatusID					VARCHAR(50)		DECLARE @SessionCode		VARCHAR(50)
	DECLARE @TrainingScheduleAttendanceSeqID	INT				DECLARE @SessionDate		DATE

	DECLARE @TransCount							INT				DECLARE	@ErrorMessage		VARCHAR(250)

	SELECT	@SessionStatusID	= SessionStatusID	,
			@SessionDate		= SessionDate
		FROM GymTrainingScheduleAttendance
	WHERE ID = @ID

	IF @SessionStatusID = 'Created'
	BEGIN

		SELECT @TrainingScheduleAttendanceSeqID = TrainingScheduleAttendanceSeqID
			FROM GymParameter
		WHERE ID = 1

	END

END



-- SQL_STORED_PROCEDURE GymTrainingScheduleAttendance_FinalApprove
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingScheduleAttendance_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @SessionStatusID				VARCHAR(50)				DECLARE @Code										VARCHAR(50)
	DECLARE @ReceiptDate					DATE					DECLARE @AllowanceInstallmentDate					DATE

	DECLARE @EmpID							INT						DECLARE @CurrencyID									VARCHAR(4)
	DECLARE @SessionDate					DATE					DECLARE @VoucherID									VARCHAR(50)
	DECLARE @TrainingProgrammeID			INT						DECLARE @TrainingTypeID								INT
	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @DescriptionAr								NVARCHAR(250)
	DECLARE @ExchangeRate					DECIMAL(18,6)			DECLARE @MainCurrencyID								VARCHAR(4)
	DECLARE @CommissionAmountPerSession		DECIMAL(18,6)			DECLARE @RevenueAmountPerSession					DECIMAL(18,6)
	DECLARE @MCRevenueAmountPerSession		DECIMAL(18,6)			DECLARE @MCCommissionAmountPerSession				DECIMAL(18,6)
	DECLARE @ProgrammeSessionID				INT

	DECLARE @DescriptionEn_Emp				VARCHAR(250)			DECLARE @DescriptionAr_Emp							NVARCHAR(255)

	DECLARE @TotalAmount					DECIMAL(18,6)			DECLARE @MainCurrencyTotalAmount					DECIMAL(18,6)
	
	DECLARE @CreatedDate					DATE					DECLARE @CreatedUser								INT
	DECLARE @ReferenceTableName				VARCHAR(50)				DECLARE @ReferenceTableRecordID						INT

	DECLARE @LedgerAccountID_OUT			INT						DECLARE @OffsetLedgerAccountID_OUT					INT
	DECLARE @ID_Journal						INT						DECLARE @JournalNameID								INT
	DECLARE @ID_Journal_Trans				INT
	DECLARE @ReferenceDate					DATE					DECLARE @ReferenceDocument							VARCHAR(50)
	DECLARE @Note							NVARCHAR(50)

	DECLARE @RevenueLedgerAccountID			INT						DECLARE @PrepaidRevenueLedgerAccountID				INT

	DECLARE @EmpTransID_Out					INT						DECLARE @AllowanceTypeID							INT

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage								VARCHAR(250)

	SELECT	@SessionStatusID				= SessionStatusID								, 
			@AllowanceInstallmentDate		= ISNULL(AllowanceInstallmentDate,SessionDate)	, @SessionDate					= SessionDate				, 
			@EmpID							= EmpID											,
			@VoucherID						= LedgerVoucherID								, @DescriptionEn				= DescriptionEn				,
			@DescriptionAr					= DescriptionAr									, @CurrencyID					= CurrencyID				,
			@ExchangeRate					= ExchangeRate									, @RevenueAmountPerSession		= RevenueAmountPerSession	,
			@CommissionAmountPerSession		= CommissionAmountPerSession					, @ReceiptDate					= SessionDate				,
			@MCCommissionAmountPerSession	= MainCurrencyCommissionAmountPerSession		, @TrainingProgrammeID			= TrainingProgrammeID		,
			@MCRevenueAmountPerSession		= MainCurrencyRevenueAmountPerSession			, @ProgrammeSessionID			= ProgrammeSessionID
		FROM GymTrainingScheduleAttendance
	WHERE ID = @ID

	SELECT @TrainingTypeID = TrainingTypeID
		FROM GymTrainingProgrammes
	WHERE ID = @TrainingProgrammeID

	SELECT @AllowanceTypeID = AllowanceTypeID
		FROM GymTrainingTypes
	WHERE ID = @TrainingTypeID

	SELECT	@RevenueLedgerAccountID			= RevenueTrainingLedgerAccountID		,
			@PrepaidRevenueLedgerAccountID	= PrepaidRevenueTrainingLedgerAccountID
		FROM GymParameter
	WHERE ID = 1

	IF @SessionStatusID = 'Requested'
	BEGIN

		--### ### ### CREATE JOURNAL	### ### ### START
		BEGIN

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CreatedDate			= GETDATE()
			SET @CreatedUser			= @UserID
			SET @ReferenceTableName		= 'GymTrainingScheduleAttendance'
			SET @ReferenceTableRecordID	= @ID
			SET	@Note					= '-'
			SET @ReferenceDate			= NULL
			SET @ReferenceDocument		= NULL

			IF @ID_Journal IS NULL
			BEGIN
				
				SELECT @JournalNameID = TrainingAttendanceJournalNameID
					FROM GymParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal name ID is NULL'

					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم القيد غير موجود'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @SessionDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionEn		, @DescriptionAr			, @MainCurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID		,
														@Note				, @ErrorMessage OUTPUT
			
			END
			ELSE
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @SessionDate		,
						DescriptionEn	= @DescriptionEn	,
						DescriptionAr	= @DescriptionAr	,
						CreatedDate		= @CreatedDate		,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END

		END
		-- ### ### ### CREATE JOURNAL ### ### ### END
		
		IF @AllowanceTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Allowance type is null, please check training type screen'

			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع المخصص غير موجود ، يرجى التحقق من شاشة انواع التدريب'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TotalAmount				= @RevenueAmountPerSession + @CommissionAmountPerSession

		SET @MainCurrencyTotalAmount	= @MCCommissionAmountPerSession + @MCRevenueAmountPerSession

		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
															@ID_Journal_Trans		OUTPUT	, 0										,
															'Ledger'						, @PrepaidRevenueLedgerAccountID		,
															@TotalAmount					, 0										,
															@MainCurrencyTotalAmount		, 0										,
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

		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
															@ID_Journal_Trans		OUTPUT	, 0										,
															'Ledger'						, @RevenueLedgerAccountID				,
															0								, @RevenueAmountPerSession				,
															0								, @MCRevenueAmountPerSession			,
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
												
		SELECT	@DescriptionEn_Emp	= FullNameEn	,
				@DescriptionAr_Emp	= FullNameAr
			FROM HrEmpTable
		WHERE ID = @EmpID

		EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID_Out		OUTPUT		, '****'						, 
													@EmpID							, @ReceiptDate					,
													@DescriptionEn					, @DescriptionAr				, 
													@AllowanceTypeID				, NULL							, 
													'Manual'						, @CommissionAmountPerSession	, 
													@AllowanceInstallmentDate		, 1								,
													0								,
													@CommissionAmountPerSession		, 0								, 
													@CommissionAmountPerSession		,
													NULL							, NULL							,
													NULL							, @VoucherID					,
													NULL							, NULL							, 
													NULL							, NULL							, 
													NULL							, NULL							,
													NULL							, NULL							, 
													@CurrencyID						,
													@ReferenceTableName				, @ReferenceTableRecordID		,
													''								,
													@CompanyID						, @UserID						, 
													@LanguageID						, @ErrorMessage			OUTPUT
		
		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

		UPDATE GymTrainingScheduleAttendance
			SET SessionStatusID = 'Posted'			,
				LedgerVoucherID	= @VoucherID		,
				EmpTransID		= @EmpTransID_Out	,
				PostedUser		= @UserID			,
				PostedDate		= GETDATE()
		WHERE ID = @ID

		UPDATE GymTrainingProgrammes
			SET MainCurrencyTotalRevenueAmount		= ISNULL(MainCurrencyTotalRevenueAmount		,0)	+ ISNULL(@MainCurrencyTotalAmount		,0)	,
				MainCurrencyTotalCommissionAmount	= ISNULL(MainCurrencyTotalCommissionAmount	,0)	+ ISNULL(@MCCommissionAmountPerSession	,0)
		WHERE ID = @TrainingProgrammeID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Session status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجلسة لا بد ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingScheduleAttendance_FirstApprove
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingScheduleAttendance_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @SessionStatusID					VARCHAR(50)		DECLARE @SessionCode		VARCHAR(50)
	DECLARE @TrainingScheduleAttendanceSeqID	INT				DECLARE @SessionDate		DATE

	DECLARE @TransCount							INT				DECLARE	@ErrorMessage		VARCHAR(250)

	SELECT	@SessionStatusID	= SessionStatusID	,
			@SessionDate		= SessionDate
		FROM GymTrainingScheduleAttendance
	WHERE ID = @ID

	IF @SessionStatusID = 'Scheduled'
	BEGIN

		UPDATE GymTrainingScheduleAttendance
			SET SessionStatusID	= 'Requested'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Session status should be Scheduled'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجلسة لا بد ان تكون مجدولة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingScheduleAttendance_Reject
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingScheduleAttendance_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@ErrorMessage		VARCHAR(250)
	
	SET @ErrorMessage = 'You cannot reject this transaction, you should defined attendance type'
				
	IF @LanguageID = 2
		SET @ErrorMessage = 'لا يمكنك رفض هذه المعاملة ، يجب تحديد نوع الحضور' 

	RAISERROR(@ErrorMessage , 18 , 1)
	RETURN

END



-- SQL_STORED_PROCEDURE GymTrainingScheduleAttendance_Validate
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GymTrainingScheduleAttendance_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @SessionStatusID		VARCHAR(50)
	DECLARE @SessionDate			DATE			DECLARE @ReasonForChangeDateSession		NVARCHAR(MAX)
	DECLARE @FromTime				DATETIME		DECLARE @ToTime							DATETIME
	DECLARE @TrainingProgrammeID	INT				DECLARE @ProgrammeSessionID				INT

	DECLARE @SubscriptionStatusID	VARCHAR(50)		DECLARE @SubscriptionID					INT

	DECLARE @Day_TS					DATETIME
	DECLARE @FromTime_TS			DATETIME		DECLARE @ToTime_TS						DATETIME

	DECLARE @TransCount				INT				DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@SessionStatusID			= SessionStatusID				,
			@SessionDate				= CONVERT(DATE,SessionDate)		,
			@FromTime					= CONVERT(TIME,FromTime)		,
			@ToTime						= CONVERT(TIME,ToTime)			,
			@TrainingProgrammeID		= TrainingProgrammeID			,
			@ProgrammeSessionID			= ProgrammeSessionID			,
			@ReasonForChangeDateSession	= ReasonForChangeDateSession
		FROM GymTrainingScheduleAttendance
	WHERE ID = @ID

	IF @SessionStatusID = 'Requested'
	BEGIN
		
		SELECT	@Day_TS			= CONVERT(DATE,SessionDate)	,
				@FromTime_TS	= CONVERT(TIME,FromTime)	,
				@ToTime_TS		= CONVERT(TIME,ToTime)
			FROM GymTrainingProgrammeSchedule
		WHERE ID					= @ProgrammeSessionID
		  AND TrainingProgrammeID	= @TrainingProgrammeID

		IF @SessionDate > CONVERT(DATE,GETDATE())
		BEGIN

			SET @ErrorMessage = 'The date for the session has not yet come, please reschedule sessions'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يحن موعد الجلسة بعد ، يرجى إعادة جدولة الجلسات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @SessionDate <> @Day_TS
		BEGIN

			SET @ErrorMessage = 'The specified day is not the same day that was agreed upon in the training schedule'

			IF @LanguageID = 2
				SET @ErrorMessage = 'اليوم المحدد ليس هو نفس اليوم الذي تم الاتفاق عليه في جدول التدريب' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF	@FromTime					<> @FromTime_TS
		AND @ReasonForChangeDateSession	IS NULL
		BEGIN

			SET @ErrorMessage = 'Please specify the reason for changing the agreed training session time'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى تحديد سبب تغيير وقت الجلسة التدريبية المتفق عليه' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF	@ToTime 					<> @ToTime
		AND @ReasonForChangeDateSession	IS NULL
		BEGIN

			SET @ErrorMessage = 'Please specify the reason for changing the agreed training session time'

			IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى تحديد سبب تغيير وقت الجلسة التدريبية المتفق عليه' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--IF @FromTime < DATEADD(HOUR,1,CONVERT(TIME,GETDATE())

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingScheduleAttendanceCusts
		WHERE ScheduleAttendanceID	= @ID
		  AND AttendanceTypeID		= 'Attendance'
		  AND CustomerSignecher		IS NULL

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There are customers who are registered as attendees but their attendance is not signed, please check customer signecher'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك عملاء تم تسجيلهم كحضور ولكن لم يتم التوقيع على حضورهم، يرجى التأكد من توقيع حضور العملاء' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(TC.ID)
			FROM GymTrainingScheduleAttendanceCusts	TC
				INNER JOIN GymSubscription			SC	ON SC.CustID = TC.CustID
		WHERE SC.ID						= (	SELECT MAX(ID)
												FROM GymSubscription
													WHERE CustID = TC.CustID )
		  AND SubscriptionStatusID		NOT IN ( 'Active' , 'Renew' , 'Closed' )
		  AND TC.ScheduleAttendanceID	= @ID

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'There is customer has inactive subscription'

			IF @LanguageID = 2
				SET @ErrorMessage = 'هناك عملاء لديهم اشتراكات غير فعالة' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--DECLARE GymTrainingScheduleAttendanceCusts CURSOR FOR
		--	SELECT SubscriptionID
		--		FROM GymTrainingScheduleAttendanceCusts
		--			WHERE ScheduleAttendanceID = @ID

		--OPEN GymTrainingScheduleAttendanceCusts
		--FETCH NEXT FROM GymTrainingScheduleAttendanceCusts INTO @SubscriptionID

		--WHILE @@FETCH_STATUS = 0
		--BEGIN

		--	SELECT @SubscriptionStatusID = SubscriptionStatusID
		--		FROM GymSubscription
		--	WHERE ID = @SubscriptionID

		--	IF @SubscriptionStatusID <> 'Active'
		--	BEGIN

		--		SET @ErrorMessage = 'There is customer has inactive subscription'

		--		IF @LanguageID = 2
		--			SET @ErrorMessage = 'هناك عملاء لديهم اشتراكات غير فعالة' 

		--		RAISERROR(@ErrorMessage , 18 , 1)
		--		RETURN

		--	END

		--	FETCH NEXT FROM GymTrainingScheduleAttendanceCusts INTO @SubscriptionID

		--END

		--CLOSE GymTrainingScheduleAttendanceCusts
		--DEALLOCATE GymTrainingScheduleAttendanceCusts

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Session status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجلسة لا بد ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingScheduleTrainer_GetConflictTime
CREATE PROCEDURE [dbo].[GymTrainingScheduleTrainer_GetConflictTime]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT , @FieldValue VARCHAR(MAX)

AS
BEGIN
	
	DECLARE @TrainingStatusID	VARCHAR(50)
	DECLARE @TrainingID			INT
	DECLARE @EmpID				INT

	DECLARE @CountTrans			INT
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TrainingID = TrainingID	,
			@EmpID		= EmpID
		FROM GymTrainingSchedule
	WHERE ID = @ID

	SELECT @TrainingStatusID = TrainingStatusID
		FROM GymTraining
	WHERE ID = @TrainingID

	IF @TrainingStatusID = 'Fetched'
	BEGIN

		DELETE FROM GymTrainingScheduleTrainerConflictTime
			WHERE TrainingSessionID = @ID

		SET @CountTrans = 0

		SELECT @CountTrans = COUNT(ID)
			FROM GymTrainingSchedule
		WHERE EmpID = @EmpID

		IF ISNULL(@CountTrans,0) > 0
		BEGIN

			INSERT INTO GymTrainingScheduleTrainerConflictTime
				(	CompanyID					, EmpID						, SessionDate		,
					FromTime					, ToTime					, DurationInMinutes	,
					DurationInHours				, TrainingSessionID			, TrainingID		)

			SELECT	@CompanyID					, @EmpID					, SessionDate		,
					CONVERT(TIME,TS.FromTime)	, CONVERT(TIME,TS.ToTime)	, DurationInMinutes	,
					DurationInHours				, @ID						, @TrainingID
				FROM GymTrainingSchedule TS
				INNER JOIN GymTraining T ON T.ID = TS.TrainingID
			WHERE TS.EmpID				= @EmpID
			  AND SessionDate			= @FieldValue
			  AND TrainingID			<> @TrainingID
			  AND T.TrainingStatusID	= 'Active'
			  AND TS.FromTime			IS NOT NULL
			  AND TS.ToTime				IS NOT NULL

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Training status should be Fetched'
						
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة التدريب لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingTypePaymentSchedule_Create






CREATE PROCEDURE [dbo].[GymTrainingTypePaymentSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN	
	
	DECLARE @Seq				INT
	DECLARE @TrainingTypeID		INT

	SELECT	@TrainingTypeID = TrainingTypeID	,
			@Seq				= Seq
		FROM GymTrainingTypePaymentSchedule
	WHERE ID = @ID

	IF @Seq IS NULL
	BEGIN

		SELECT @Seq = MAX(ISNULL(Seq, 0)) + 1
			FROM GymTrainingTypePaymentSchedule
		WHERE TrainingTypeID = @TrainingTypeID

		UPDATE GymTrainingTypePaymentSchedule
			SET Seq = @Seq
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE GymTrainingTypes_Create

CREATE PROCEDURE [dbo].[GymTrainingTypes_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @ExpiryPeriodTypeID		VARCHAR(250)		DECLARE @NumberOfSessions	INT
	DECLARE @ExpiryPeriodValue		INT					DECLARE @PricePerOneHour	DECIMAL(18,6)
					
	DECLARE @NewDate				DATETIME			DECLARE @OldDate			DATE			

	DECLARE @PeriodTypeID_PS		VARCHAR(250)		DECLARE @Seq				INT
	DECLARE @PeriodValue_PS			INT					DECLARE @NewDate_PS			DATETIME
	DECLARE @PricePerOneHour_Ps		DECIMAL(18,6)

	DECLARE @Period_Ps				DATETIME			DECLARE @Period				DATETIME

	DECLARE @GetDate				DATE				DECLARE @TotalPrice			DECIMAL(18,6)

	DECLARE @Period_Session			INT					DECLARE @NumberOfDays		INT

	DECLARE @SessionID				INT

	DECLARE @TransCount				INT					DECLARE @ErrorMessage		VARCHAR(250)

	SELECT @ExpiryPeriodTypeID	= ExpiryPeriodTypeID	,
		   @ExpiryPeriodValue	= ExpiryPeriodValue		,
		   @PricePerOneHour		= PricePerOneHour		,
		   @NumberOfSessions	= NumberOfSessions
		FROM GymTrainingTypes
	WHERE ID = @ID

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymTrainingTypePaymentSchedule
	WHERE TrainingTypeID = @ID

	IF ISNULL(@TransCount , 0 ) > 0
	BEGIN

		SELECT @PricePerOneHour_Ps = ISNULL(SUM(Price),0)
			FROM GymTrainingTypePaymentSchedule
		WHERE TrainingTypeID = @ID

		SELECT @TotalPrice = PricePerOneHour * NumberOfSessions * DurationSessionInHours
			FROM GymTrainingTypes
		WHERE ID = @ID

		IF @TotalPrice <> @PricePerOneHour_Ps
		BEGIN

			SET @ErrorMessage = 'Total price on main is not equal to the sum of the price in the payment schedule'

			IF @LanguageID = 2
				SET @ErrorMessage = 'السعر المعتمد في الرئيسية لا يساوي مجموع المبلغ في جدولة الدفع' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymTrainingTypeSessions
	WHERE TrainingTypeID = @ID

	IF ISNULL(@TransCount , 0 ) > 0
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GymTrainingTypeSessions
		WHERE TrainingTypeID = @ID

		IF	ISNULL(@TransCount , 0 ) > 0
		AND ISNULL(@TransCount , 0 ) <> @NumberOfSessions
		BEGIN

			SET @ErrorMessage = 'Number of sessions in sessions screen not equal number of sessions in main'

			IF @LanguageID = 2
				SET @ErrorMessage = 'عدد الجلسات المحددة في شاشة الجلسات لا يساوي عدد الجلسات في الرئيسية' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @TotalPrice <> @PricePerOneHour_Ps
		BEGIN

			SET @ErrorMessage = 'Total price on main is not equal to the sum of the price in the payment schedule'

			IF @LanguageID = 2
				SET @ErrorMessage = 'السعر المعتمد في الرئيسية لا يساوي مجموع المبلغ في جدولة الدفع' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	SET @GetDate = CONVERT(DATE ,GETDATE())

	IF @ExpiryPeriodTypeID = 'Daily'
	BEGIN

		SET @NewDate		= DATEADD (DAY , -1 , DATEADD(DAY , @ExpiryPeriodValue , @GetDate ))
		SET @Period_Session	= @ExpiryPeriodValue / @NumberOfSessions
		
	END

	ELSE IF @ExpiryPeriodTypeID = 'Weekly'
	BEGIN
	
		SET @NewDate		= DATEADD (DAY , -1 , DATEADD(WEEK , @ExpiryPeriodValue , @GetDate ))
		SET @NumberOfDays	= DATEDIFF ( DAY , DATEADD (DAY , -1 , @NewDate ) , @GetDate )
		SET @Period_Session	= @NumberOfDays / @NumberOfSessions
		
	END

	ELSE IF @ExpiryPeriodTypeID = 'Monthly'
	BEGIN

		SET @NewDate		= DATEADD (DAY , -1 , DATEADD(MONTH , @ExpiryPeriodValue , @GetDate ))
		SET @NumberOfDays	= DATEDIFF ( DAY , DATEADD (DAY , -1 , @NewDate ) , @GetDate )
		SET @Period_Session	= @NumberOfDays / @NumberOfSessions

	END

	ELSE IF @ExpiryPeriodTypeID = 'Yearly'
	BEGIN

		SET @NewDate		= DATEADD (DAY , -1 , DATEADD(YEAR , @ExpiryPeriodValue , @GetDate ))
		SET @NumberOfDays	= DATEDIFF ( DAY , DATEADD (DAY , -1 , @NewDate ) , @GetDate )
		SET @Period_Session	= @NumberOfDays / @NumberOfSessions

	END

	SET @OldDate = CONVERT(DATE ,GETDATE())

	DECLARE TrainingPaymentScheduleTypes CURSOR FOR
		SELECT PeriodTypeID, PeriodValue
			FROM GymTrainingTypePaymentSchedule
				WHERE TrainingTypeID = @ID

	OPEN TrainingPaymentScheduleTypes
	FETCH NEXT FROM TrainingPaymentScheduleTypes INTO @PeriodTypeID_PS , @PeriodValue_PS

	WHILE (@@FETCH_STATUS = 0 )
	BEGIN

		IF @PeriodTypeID_PS = 'Daily'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(DAY ,@PeriodValue_PS ,@OldDate ))

		ELSE IF @PeriodTypeID_PS = 'Weekly'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(WEEK ,@PeriodValue_PS ,@OldDate ))

		ELSE IF @PeriodTypeID_PS = 'Monthly'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(MONTH ,@PeriodValue_PS ,@OldDate ))

		ELSE IF @PeriodTypeID_PS = 'Yearly'
			SET @NewDate_PS = DATEADD (DAY , -1 , DATEADD(YEAR ,@PeriodValue_PS ,@OldDate ))

		SET @OldDate = DATEADD(DAY ,1 ,@NewDate_PS )

		FETCH NEXT FROM TrainingPaymentScheduleTypes INTO @PeriodTypeID_PS , @PeriodValue_PS

	END

	CLOSE TrainingPaymentScheduleTypes
	DEALLOCATE TrainingPaymentScheduleTypes

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GymTrainingTypeSessions
	WHERE TrainingTypeID = @ID

	DECLARE @Counter INT
		SET @Counter = ISNULL(@TransCount,0)
	
	WHILE ( @Counter < @NumberOfSessions )
	BEGIN
		
		INSERT INTO GymTrainingTypeSessions
			(	CompanyID		, Seq				, PeriodTypeID	, 
				PeriodValue		, TrainingTypeID	)

		VALUES 
			(	@CompanyID		, NULL				, 'Daily'		,
				@Period_Session	, @ID				) 

		SET @SessionID = SCOPE_IDENTITY()

		EXECUTE GymTrainingTypeSchedule_Create NULL , @SessionID , @CompanyID , @UserID , @LanguageID

		SET @Counter  = @Counter  + 1

	END

	SET @Period_Ps	= DATEDIFF (DAY ,@GetDate ,@NewDate_PS	)
	SET @Period		= DATEDIFF (DAY ,@GetDate ,@NewDate		)

	IF @Period <> @Period_Ps
	BEGIN

		SET @ErrorMessage = 'Period specified in the main is not equal to the sum of the period in the payment schedule screen'
				
		IF @LanguageID = 2
			SET @ErrorMessage = 'الفترة المحددة في الرئيسية لا تساوي مجموع الفترة في شاشة جدولة الدفع' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymTrainingTypeSchedule_Create






CREATE PROCEDURE [dbo].[GymTrainingTypeSchedule_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN	
	
	DECLARE @Seq				INT
	DECLARE @TrainingTypeID		INT

	SELECT	@TrainingTypeID = TrainingTypeID	,
			@Seq			= Seq
		FROM GymTrainingTypeSessions
	WHERE ID = @ID

	IF @Seq IS NULL
	BEGIN

		SELECT @Seq = MAX(ISNULL(Seq, 0)) + 1
			FROM GymTrainingTypeSessions
		WHERE TrainingTypeID = @TrainingTypeID

		UPDATE GymTrainingTypeSessions
			SET Seq = @Seq
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE GymUpdateMedicalTest_Allow

CREATE PROCEDURE [dbo].[GymUpdateMedicalTest_Allow]

	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @SubscriptionStatusID	VARCHAR(50)
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT @SubscriptionStatusID = SubscriptionStatusID
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubscriptionStatusID IN ( 'Active' , 'Renew' , 'Freezed' )
	BEGIN

		UPDATE GymSubscription
			SET MedicalTest		= 1			,
				LastUpdatedDate = GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Subscription status should be Active'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لا بد ان تكون فعال'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GymUpdateMedicalTest_Ignore

CREATE PROCEDURE [dbo].[GymUpdateMedicalTest_Ignore]

	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @SubscriptionStatusID	VARCHAR(50)
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT @SubscriptionStatusID = SubscriptionStatusID
		FROM GymSubscription
	WHERE ID = @ID

	IF @SubscriptionStatusID IN ( 'Active' , 'Renew' , 'Freezed' )
	BEGIN

		UPDATE GymSubscription
			SET MedicalTest		= 0			,
				LastUpdatedDate = GETDATE()
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Subscription status should be Active'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الاشتراك لا بد ان تكون فعال'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END


