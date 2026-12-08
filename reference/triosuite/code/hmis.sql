-- SQL_STORED_PROCEDURE HmisAdmissions_Create




-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisAdmissions_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE	@Code					VARCHAR(50)					DECLARE	@PatientAdmissionStatusID				VARCHAR(50)
	DECLARE	@PatientID				INT							DECLARE	@GetDate								DATE	
	DECLARE	@PatientVisitID			INT							DECLARE	@RoomID									INT
	DECLARE	@BedID					INT							DECLARE	@AdmissionDate							DATE

	DECLARE @AdmissionSeqID			INT

	DECLARE	@ErrorMessage			NVARCHAR(255)				DECLARE	@Count									INT

	SELECT	@Code						= Code				,
			@PatientAdmissionStatusID	= AdmissionStatusID	,
			@PatientVisitID				= PatientVisitID	,
			@RoomID						= RoomID			,
			@BedID						= BedID				,
			@AdmissionDate				= AdmissionDate		,
			@PatientVisitID				= PatientVisitID
		FROM HmisAdmissions
	WHERE ID = @ID

	IF @PatientAdmissionStatusID	= 'Created'
	BEGIN
		IF @Code = '****'
		BEGIN
			SELECT	@AdmissionSeqID	= AdmissionSeqID
				FROM HmisParameter
			WHERE ID = 1

			IF ISNULL(@AdmissionSeqID, 0)	= 0
			BEGIN
				SET @ErrorMessage = '$Hmis-0005$'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			SET @GetDate = GETDATE()

			EXECUTE SysSequences_GenerateSequence	@AdmissionSeqID		, @CompanyID			,	
													@GetDate			, 
													@Code OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE HmisAdmissions
				SET Code	= @Code
			WHERE ID = @ID

		END

		SET @Count	= 0

		SELECT @Count = COUNT(ID)
			FROM HmisAdmissions
		WHERE CONVERT(DATE, AdmissionDate)	= @AdmissionDate
		  AND RoomID						= @RoomID		
		  AND BedID							= @BedID

		IF @Count > 0
		BEGIN
			SET @ErrorMessage = '$Hmis-0006$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		SET @Count = 0

		SELECT  @Count	= COUNT(ID)
			FROM HmisAdmissions
		WHERE PatientVisitID	= @PatientVisitID

		IF @Count > 1
		BEGIN
			SET @ErrorMessage = '$Hmis-0012$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END
		

	END

	--Get all patient's services from the visit and the admission or only from the visit if theis patient is not converted to Admission
	--convert status to 'fetched'
END



-- SQL_STORED_PROCEDURE HmisDischarges_Create




-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisDischarges_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@Code						VARCHAR(50)					DECLARE	@GetDate					DATE
	DECLARE	@PatientID					INT							DECLARE	@VisitID					INT
	DECLARE	@AdmissionID				INT							DECLARE	@DischargeDate				DATE
	DECLARE	@DischargeStatusID			VARCHAR(50)

	DECLARE @DischargeSeqID				INT

	DECLARE	@ErrorMessage				NVARCHAR(255)				DECLARE	@Count						INT

	SELECT	@Code				= Code				, 
			@DischargeStatusID	= DischargeStatusID	,
			@PatientID			= PatientID			,
			@DischargeDate		= DischargeDate		,
			@VisitID			= VisitID			,
			@AdmissionID		= AdmissionID
		FROM HmisDischarges
	WHERE ID = @ID

	IF @DischargeStatusID = 'Created'
	BEGIN
		IF @Code = '****'
		BEGIN
			SELECT	@DischargeSeqID	= DischargeSeqID
				FROM HmisParameter
			WHERE ID = 1

			IF ISNULL(@DischargeSeqID, 0) = 0
			BEGIN
				SET @ErrorMessage = '$Hmis-0007$'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			SET @GetDate = GETDATE()

			EXECUTE SysSequences_GenerateSequence	@DischargeSeqID		, @CompanyID			,	
													@GetDate			, 
													@Code OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE HmisDischarges
				SET Code	= @Code
			WHERE ID = @ID
		END
	END
	
END



-- SQL_STORED_PROCEDURE HmisDischarges_FinalApprove
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisDischarges_FinalApprove] 
	-- Add the parameters for the stored procedure here
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
--Get all patient's services from the visit and the admission or only from the visit if this patient is not converted to Admission
--create two invoices for the type Insurance one for the patient and the other for insurance company
--create one invoice for the type cash , just for the patient 
--for insurance type patients check the percentage for each patient and insurance and check if the patient percentage is calculated from the original 
--price or the after insurance price (check price flag)
--Close service journal record for the patint
--convert admissionStatus and VisitStatus to closed

	DECLARE @DischargeStatusID					VARCHAR(50)			DECLARE	@PatientInsuranceID					INT
	DECLARE	@PatientID							INT					DECLARE	@VisitID							INT
	DECLARE	@AdmissionID						INT					DECLARE	@DischargeDate						DATE

	DECLARE	@CustNameEn							VARCHAR(250)		DECLARE	@CustNameAr							VARCHAR(250)
	DECLARE	@PaymentTermID						INT					DECLARE	@CustPostingProfileID				INT
	DECLARE	@ReceiptMethodID					INT					DECLARE	@Qty								DECIMAL(18,0)

	DECLARE	@InvoiceDescriptionEn				NVARCHAR(255)		DECLARE	@InvoiceDescriptionAr				NVARCHAR(255)
	DECLARE	@CustInvoiceID						INT

	DECLARE	@MainCurrencyID						VARCHAR(4)			

	DECLARE	@PatientPercentage					DECIMAL(18,6)		DECLARE	@InsuranceTotalAmount				DECIMAL(18,4)
	DECLARE	@InsurancePercentage				DECIMAL(18,6)		DECLARE	@PatientTotalAmount					DECIMAL(18,4)

	DECLARE	@TransPatientTotalAmount			DECIMAL(18,4)		DECLARE	@TransInsuranceTotalAmount			DECIMAL(18,4)

	DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT @DischargeStatusID	= DischargeStatusID		,
			@PatientID			= PatientID				,
			@VisitID			= VisitID				,
			@AdmissionID		= AdmissionID			,
			@DischargeDate		= DischargeDate
		FROM HmisDischarges 
	WHERE ID = @ID

	SELECT	@PatientInsuranceID	= PatientInsuranceID
		FROM HmisMedicalRecords
	WHERE PatientID	= @PatientID

	IF (@DischargeStatusID='Created')
	BEGIN
		
		SELECT	@CustNameEn				= DescriptionEn			,
				@CustNameAr				= DescriptionAr			,
				@CustPostingProfileID	= CustPostingProfileID	,
				@PaymentTermID			= PaymentTermID			,
				@ReceiptMethodID		= ReceiptMethodID		
			FROM CustTable
		WHERE ID = @PatientID

		SELECT	@PatientTotalAmount		= SUM(PatientTotalAmount)	,
				@InsuranceTotalAmount	= SUM(InsuranceTotalAmount)
			FROM HmisServiceJournalTrans
		WHERE DischargeID	= @ID

		IF ISNULL(@PatientTotalAmount, 0) > 0
		BEGIN
			
			SELECT	@CustNameEn				= DescriptionEn			,
					@CustNameAr				= DescriptionAr			,
					@CustPostingProfileID	= CustPostingProfileID	,
					@PaymentTermID			= PaymentTermID			,
					@ReceiptMethodID		= ReceiptMethodID		
				FROM CustTable
			WHERE ID = @PatientID

			SET @InvoiceDescriptionEn	= 'Patient Invoice For Customer - ' + @CustNameEn
			SET @InvoiceDescriptionAr	= 'فاتورة مريض للمريض - ' + @CustNameAr

			INSERT INTO CustInvoices
			(
				Code							, CustInvoiceDate					, CustInvoiceStatusID	,
				CustID							, DescriptionEn						, DescriptionAr			,
				CustPostingProfileID			, PaymentTermID						, CustInvoiceDueDate	,
				CustInstallmentTypeID			, TaxGroupID						, TaxExemptionNumber	,
				ProjectID						, NetTotalBeforeDiscount			, DiscountTotal			,
				NetTotalAfterDiscount			, TotalTax							, NetTotalAfterTax		,
				CurrencyID						, MainCurrencyID					, ExchangeRate			,
				ExchangeRateManual				, MainCurrencyNetTotalAfterDiscount	, MainCurrencyTotalTax	,
				MainCurrencyNetTotalAfterTax	, ReferenceDocument					, ReferenceDate			,
				ReceiptAmount					, MainCurrencyReceiptAmount			, ReceiptMethodID		,
				ReceiptMethodTypeID				, ReceiptAccountTypeID				, ReceiptAccountID		,
				ReceiptAccountCode				, ReceiptBankNameID					, ReceiptChequeID		,
				ReceiptChequeNumber				, ReceiptChequeDate					, CashierID				,
				CashBookID						, LedgerVoucherID					, CreatedUser			,
				CreatedDate						, PostedUser						, PostedDate			, 
				Note							)
			VALUES
			(
				'****'							, GETDATE()							, 'Created'				,
				@PatientID						, @InvoiceDescriptionEn				, @InvoiceDescriptionEn	,
				@CustPostingProfileID			, @PaymentTermID				, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, @PatientTotalAmount				, NULL					,
				@PatientTotalAmount				, NULL								, @PatientTotalAmount	,
				@MainCurrencyID					, @MainCurrencyID					, 1						,
				NULL							, @PatientTotalAmount				, NULL					,
				@PatientTotalAmount				, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, @UserID				,
				GETDATE()						, NULL								, NULL					,
				NULL							)

			SET @CustInvoiceID	= 0
			SET @CustInvoiceID	= SCOPE_IDENTITY()

			SET @TransPatientTotalAmount	= 0
			SET @TransInsuranceTotalAmount	= 0

			DECLARE HmisServiceJournalTrans CURSOR FOR
				SELECT	PatientTotalAmount , InsuranceTotalAmount , Qty							
					FROM HmisServiceJournalTrans
				WHERE DischargeID	= @ID
			OPEN HmisServiceJournalTrans
			
			FETCH NEXT FROM HmisServiceJournalTrans INTO @TransPatientTotalAmount , @TransInsuranceTotalAmount , @Qty

			WHILE @@FETCH_STATUS = 0
			BEGIN

				INSERT INTO CustInvoiceTrans
				(
					CompanyID						, TransCompanyID					, CustInvoiceID				,
					CustInvoiceTransTypeID			, LedgerAccountID					, DescriptionEn				,
					DescriptionAr					, ProjectID							, Qty						, 
					Amount							, NetTotalBeforeDiscount			, DiscountTypeID			,
					DiscountPerUnit					, DiscountTotal						, NetTotalAfterDiscount		,
					TaxGroupID						, TaxAmount							, NetTotalAfterTax			,
					CurrencyID						, ExchangeRate						, MainCurrencyID			,
					MainCurrencyAmount				, MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount		,
					MainCurrencyNetTotalAfterTax	, InstallmentCount					, InstallmentFeePercentage	,
					InstallmentFeeAmount			, Note								)
				VALUES
				(
					@CompanyID						, NULL								, @CustInvoiceID			,
					'General Sales'					, NULL								, 'Service Transaction'		,
					NULL							, NULL								, @Qty						,
					@TransPatientTotalAmount		, @TransPatientTotalAmount			, NULL						,
					NULL							, NULL								, @TransPatientTotalAmount	,
					NULL							, NULL								, @TransPatientTotalAmount	,
					@MainCurrencyID					, @MainCurrencyID					, 1							,
					@TransPatientTotalAmount		, @TransPatientTotalAmount			, NULL						,
					@TransPatientTotalAmount		, NULL								, NULL						,
					NULL							, NULL								)

				FETCH NEXT FROM HmisServiceJournalTrans INTO @TransPatientTotalAmount , @TransInsuranceTotalAmount , @Qty

			END

			CLOSE HmisServiceJournalTrans
			DEALLOCATE HmisServiceJournalTrans

		END

		IF ISNULL(@InsuranceTotalAmount, 0) > 0
		BEGIN
			
			SET @CustNameAr				= ''
			SET @CustNameEn				= ''
			SET @PaymentTermID		= 0
			SET @CustPostingProfileID	= 0
			SET @ReceiptMethodID		= 0

			SELECT	@CustNameEn				= DescriptionEn			,
					@CustNameAr				= DescriptionAr			,
					@CustPostingProfileID	= CustPostingProfileID	,
					@PaymentTermID		= PaymentTermID		,
					@ReceiptMethodID		= ReceiptMethodID		
				FROM CustTable
			WHERE ID = @PatientInsuranceID

			SET @InvoiceDescriptionEn	= 'Insurance Invoice For Customer - ' + @CustNameEn
			SET @InvoiceDescriptionAr	= 'فاتورة تأمين للتأمين - ' + @CustNameAr

			INSERT INTO CustInvoices
			(
				Code							, CustInvoiceDate					, CustInvoiceStatusID	,
				CustID							, DescriptionEn						, DescriptionAr			,
				CustPostingProfileID			, PaymentTermID					, CustInvoiceDueDate	,
				CustInstallmentTypeID			, TaxGroupID					, TaxExemptionNumber	,
				ProjectID						, NetTotalBeforeDiscount			, DiscountTotal			,
				NetTotalAfterDiscount			, TotalTax							, NetTotalAfterTax		,
				CurrencyID						, MainCurrencyID					, ExchangeRate			,
				ExchangeRateManual				, MainCurrencyNetTotalAfterDiscount	, MainCurrencyTotalTax	,
				MainCurrencyNetTotalAfterTax	, ReferenceDocument					, ReferenceDate			,
				ReceiptAmount					, MainCurrencyReceiptAmount			, ReceiptMethodID		,
				ReceiptMethodTypeID				, ReceiptAccountTypeID				, ReceiptAccountID		,
				ReceiptAccountCode				, ReceiptBankNameID					, ReceiptChequeID		,
				ReceiptChequeNumber				, ReceiptChequeDate					, CashierID				,
				CashBookID						, LedgerVoucherID					, CreatedUser			,
				CreatedDate						, PostedUser						, PostedDate			, 
				Note	
			)
			VALUES
			(
				'****'							, GETDATE()							, 'Created'				,
				@PatientInsuranceID				, @InvoiceDescriptionEn				, @InvoiceDescriptionEn	,
				@CustPostingProfileID			, @PaymentTermID				, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, @InsuranceTotalAmount				, NULL					,
				@InsuranceTotalAmount			, NULL								, @InsuranceTotalAmount	,
				@MainCurrencyID					, @MainCurrencyID					, 1						,
				NULL							, @InsuranceTotalAmount				, NULL					,
				@InsuranceTotalAmount			, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, NULL					,
				NULL							, NULL								, @UserID				,
				GETDATE()						, NULL								, NULL					,
				NULL 
			)

			SET @CustInvoiceID = 0
			SET @CustInvoiceID	= SCOPE_IDENTITY()

			SET @TransInsuranceTotalAmount	= 0
			SET @TransPatientTotalAmount	= 0

			DECLARE HmisServiceJournalTrans CURSOR FOR
				SELECT	PatientTotalAmount			, InsuranceTotalAmount			,
						Qty							
					FROM HmisServiceJournalTrans
				WHERE DischargeID	= @ID
			OPEN HmisServiceJournalTrans
			FETCH NEXT FROM HmisServiceJournalTrans INTO 
						@TransPatientTotalAmount	, @TransInsuranceTotalAmount	,
						@Qty
			WHILE @@FETCH_STATUS = 0
			BEGIN
				INSERT INTO CustInvoiceTrans
				(
					CompanyID						, TransCompanyID					, CustInvoiceID				,
					CustInvoiceTransTypeID			, LedgerAccountID					, DescriptionEn				,
					DescriptionAr					, ProjectID							, Qty						, 
					Amount							, NetTotalBeforeDiscount			, DiscountTypeID			,
					DiscountPerUnit					, DiscountTotal						, NetTotalAfterDiscount		,
					TaxGroupID						, TaxAmount							, NetTotalAfterTax			,
					CurrencyID						, ExchangeRate						, MainCurrencyID			,
					MainCurrencyAmount				, MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount		,
					MainCurrencyNetTotalAfterTax	, InstallmentCount					, InstallmentFeePercentage	,
					InstallmentFeeAmount			, Note	
				)
				VALUES
				(
					@CompanyID						, NULL								, @CustInvoiceID				,
					'General Sales'					, NULL								, 'Service Transaction'			,
					NULL							, NULL								, @Qty							,
					@TransInsuranceTotalAmount		, @TransInsuranceTotalAmount		, NULL							,
					NULL							, NULL								, @TransInsuranceTotalAmount	,
					NULL							, NULL								, @TransInsuranceTotalAmount	,
					@MainCurrencyID					, @MainCurrencyID					, 1								,
					@TransInsuranceTotalAmount		, @TransInsuranceTotalAmount		, NULL							,
					@TransInsuranceTotalAmount		, NULL								, NULL							,
					NULL							, NULL			
				)

				FETCH NEXT FROM HmisServiceJournalTrans INTO 
						@TransPatientTotalAmount	, @TransInsuranceTotalAmount	,
						@Qty

			END
			CLOSE HmisServiceJournalTrans
			DEALLOCATE HmisServiceJournalTrans

		END
		UPDATE HmisDischarges 
			SET DischargeStatusID	= 'Approved'
		WHERE ID = @ID

		UPDATE HmisPatientVisits
			SET VisitStatusID = 'Closed'
		WHERE ID = @VisitID

		UPDATE HmisAdmissions
			SET AdmissionStatusID = 'Closed'
		WHERE ID = @AdmissionID

	END
	ELSE
	BEGIN
		IF @LanguageID=1
			SET @ErrorMessage = 'Status should be Created'
		ELSE IF @LanguageID=2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	RAISERROR('H', 18, 1)
	RETURN
END



-- SQL_STORED_PROCEDURE HmisDischarges_Validate

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisDischarges_Validate] 
	-- Add the parameters for the stored procedure here
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE	@PatientID					INT							DECLARE	@VisitID					INT
	DECLARE	@AdmissionID				INT							DECLARE	@DischargeDate				DATE
	DECLARE	@DischargeStatusID			VARCHAR(50)

	DECLARE	@AdmissionDate				DATE						DECLARE	@VisitDate					DATE

	DECLARE	@ErrorMessage				NVARCHAR(255)				DECLARE	@Count						INT

	SELECT	@PatientID			= PatientID			,
			@VisitID			= VisitID			,
			@AdmissionID		= AdmissionID		,
			@DischargeDate		= DischargeDate		,
			@DischargeStatusID	= DischargeStatusID 
		FROM HmisDischarges
	WHERE ID = @ID

	SELECT	@VisitDate	= VisitDate
		FROM HmisPatientVisits
	WHERE ID = @VisitID

	SELECT	@AdmissionDate	= AdmissionDate
		FROM HmisAdmissions
	WHERE ID = @AdmissionID

	IF @DischargeStatusID	= 'Created'
	BEGIN

		IF @VisitID IS NULL AND @AdmissionID IS NULL
		BEGIN
			SET @ErrorMessage = '$Hmis-0008$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		IF ISNULL(@VisitID, 0) > 0
		BEGIN
			SET @Count = 0

			SELECT @Count	= COUNT(ID)
				FROM HmisAdmissions
			WHERE PatientID					= @PatientID
			  AND PatientVisitID			= @VisitID

			IF @Count > 0 
			BEGIN
				IF @AdmissionID IS NULL
				BEGIN
					SET @ErrorMessage = '$Hmis-0009$'
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END
				ELSE
				BEGIN
					SET @Count = 0
			
					SELECT @Count	= COUNT(ID)
						FROM HmisAdmissions
					WHERE ID				= @AdmissionID
					  AND PatientVisitID	= @VisitID
					  AND PatientID			= @PatientID

					IF @Count = 0
					BEGIN
						SET @ErrorMessage = '$Hmis-0009$'
						RAISERROR(@ErrorMessage, 18, 1)
						RETURN
					END
				END
			
			END
		END
	
		IF ISNULL(@AdmissionID, 0) > 0
		BEGIN
			SET @Count = 0

			SELECT @Count	= COUNT(ID)
				FROM HmisAdmissions
			WHERE ID						= @AdmissionID
			  AND PatientID					= @PatientID
			  AND ISNULL(PatientVisitID, 0) > 0

			IF @Count > 0
			BEGIN
				IF @VisitID IS NULL
				BEGIN
					SET @ErrorMessage = '$Hmis-0010$'
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END
				ELSE
				BEGIN
					SET @Count	= 0

					SELECT @Count	= COUNT(ID)
						FROM HmisAdmissions
					WHERE ID				= @AdmissionID
					  AND PatientVisitID	= @VisitID
					  AND PatientID			= @PatientID

					IF @Count = 0
					BEGIN
						SET @ErrorMessage = '$Hmis-0010$'
						RAISERROR(@ErrorMessage, 18, 1)
						RETURN
					END

				END
			END

		END

		IF @DischargeDate < @VisitDate
		BEGIN
			SET @ErrorMessage = '$Hmis-0013$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		IF @DischargeDate < @AdmissionDate
		BEGIN
			SET @ErrorMessage = '$Hmis-0014$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		UPDATE HmisServiceJournalTrans
				SET DischargeID	= @ID
			WHERE ServiceJournalID =	(
											SELECT ID 
												FROM HmisServiceJournal
											WHERE VisitID		= @VisitID
											  AND AdmissionID	= @AdmissionID
										)
		
		SET @Count = 0

		SELECT	@Count = COUNT(ID)
			FROM HmisServiceJournalTrans
		WHERE AdmissionID = @ID

		IF @Count = 0
		BEGIN
			SET @ErrorMessage = 'There must be at least one service given to the patient before discharging him'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

	END
END



-- SQL_STORED_PROCEDURE HmisMedicalRecords_Create



-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisMedicalRecords_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)				DECLARE	@GetDate				DATE
	DECLARE	@FileNumber						VARCHAR(255)

	DECLARE @MedicalRecordSeqID				INT			

	DECLARE	@IsNumber						INT

	DECLARE	@ErrorMessage					VARCHAR(255)	

	SELECT	@Code		= Code
		FROM HmisMedicalRecords
	WHERE ID = @ID

	IF @Code = '****'
	BEGIN
		SELECT @MedicalRecordSeqID	= MedicalRecordSeqID
			FROM HmisParameter
		WHERE ID = 1

		IF ISNULL(@MedicalRecordSeqID, 0) = 0
		BEGIN
			SET @ErrorMessage = 'Medical Record Seq ID Is Not Defind In Hmis Parameter $Hmis-0002$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		SET @GetDate = GETDATE()

		EXECUTE SysSequences_GenerateSequence	@MedicalRecordSeqID	, @CompanyID			, 
												@GetDate			, 
												@Code OUTPUT		, @ErrorMessage OUTPUT	, 1 

		IF @ErrorMessage <> 'OK'
		BEGIN
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		UPDATE HmisMedicalRecords
			SET Code	= @Code
		WHERE ID = @ID

	END
END



-- SQL_STORED_PROCEDURE HmisPatients_Create



-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisPatients_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)						DECLARE	@PatientStatusID				VARCHAR(50)
	DECLARE	@PatientGroupID					INT								DECLARE	@PatientSeqID					INT
	DECLARE	@GetDate						DATE							DECLARE	@ParentID						INT	
	DECLARE	@GenderID						INT								DECLARE	@DescriptionEn					NVARCHAR(255)
	DECLARE	@DescriptionAr					NVARCHAR(255)
	
	DECLARE	@MedicalRecordDescriptionEn		NVARCHAR(255)					DECLARE	@MedicalRecordDescriptionAr		NVARCHAR(255)

	DECLARE	@ErrorMessage					VARCHAR(250)					DECLARE	@Count							INT

	SELECT	@PatientStatusID	= AccountStatusID	, 
			@Code				= Code				,
			@PatientGroupID		= CustGroupID		,
			@ParentID			= ParentID			,
			@DescriptionEn		= DescriptionEn		,
			@DescriptionAr		= DescriptionAr
		FROM CustTable
	WHERE ID = @ID

	IF @PatientStatusID	=	'Created'
	BEGIN
		-- #### ### ## # Validations # ## ### #### --
		BEGIN
			IF( @Code = '****') 
			BEGIN
				SELECT @PatientSeqID	= CustSeqID
					FROM CustGroups
				WHERE ID = @PatientGroupID

				IF @PatientSeqID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Patient ID Sequence Is Not Defined In Customer groups'
					
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'تسلسل رقم المريش غير معرف فى مجموعات العملاء' 
					
					RAISERROR(@ErrorMessage, 18 , 1 )
					RETURN
				END

				SET @GetDate = GETDATE()

				EXECUTE SysSequences_GenerateSequence	@PatientSeqID		, @CompanyID			,	
														@GetDate			, 
														@Code OUTPUT		, @ErrorMessage OUTPUT	, 1 
				IF @ErrorMessage <> 'OK'
				BEGIN
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				UPDATE CustTable
					SET Code = @Code
				WHERE ID = @ID
			END
		END

		EXECUTE CustTable_Create @MenuID	, @ID	, @CompanyID	, @UserID	, @LanguageID

		SET @Count = 0

		SELECT	@Count	= COUNT(ID)
			FROM HmisMedicalRecords
		WHERE PatientID	= @ID

		SET @MedicalRecordDescriptionEn	= 'Medical Record For Patient - ' + @DescriptionEn
		SET @MedicalRecordDescriptionAr	= 'ملف المريض - ' + @DescriptionAr

		IF @Count = 0
		BEGIN
			INSERT INTO HmisMedicalRecords
			(
				Code			, CompanyID						, EntryDate						, 
				PatientID		, DescriptionEn					, DescriptionAr					, PatientInsuranceID	, 
				GenderID		, BirthDate						, MaritalStatusID				, ReligionID			, 
				BloodTypeID		, CreatedUser					, CreatedDate					, Note	
			)	
			VALUES
			(
				'****'			, @CompanyID					, GETDATE()						, 
				@ID				, @MedicalRecordDescriptionEn	, @MedicalRecordDescriptionAr	, @ParentID			, 
				NULL			, NULL							, NULL							, NULL				, 
				NULL			, @UserID						, GETDATE()						, NULL
			)
		END

	END
	--Create 'Medical Record' automatically with (MedicalRecordSeqID) if he doesnt already have one (MedicalRecordSeqID)
	--



END



-- SQL_STORED_PROCEDURE HmisPatients_FinalApprove



-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisPatients_FinalApprove] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)						DECLARE	@PatientStatusID					VARCHAR(50)
	DECLARE	@PatientGroupID					INT								DECLARE	@PatientSeqID						INT
	DECLARE	@GetDate						DATE							DECLARE	@ParentID							INT	
	DECLARE	@GenderID						INT								DECLARE	@DescriptionEn						NVARCHAR(255)
	DECLARE	@DescriptionAr					NVARCHAR(255)

	DECLARE	@MedicalRecordDescriptionEn		NVARCHAR(255)					DECLARE	@MedicalRecordDescriptionAr			NVARCHAR(255)
	
	DECLARE	@ErrorMessage					VARCHAR(250)					DECLARE	@Count								INT

	SELECT	@PatientStatusID	= AccountStatusID	, 
			@Code				= Code				,
			@PatientGroupID		= CustGroupID		,
			@ParentID			= ParentID			,
			@DescriptionEn		= DescriptionEn		,
			@DescriptionAr		= DescriptionAr
		FROM CustTable
	WHERE ID = @ID


	IF @PatientStatusID	=	'Created'
	BEGIN
		-- #### ### ## # Validations # ## ### #### --

		EXECUTE CustTable_FinalApprove @MenuID	, @ID	, @CompanyID	, @UserID	, @LanguageID

	END
	--Create 'Medical Record' automatically if he doesnt already have one



END



-- SQL_STORED_PROCEDURE HmisPatientVisits_ConvertToAdmission

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisPatientVisits_ConvertToAdmission] 
	-- Add the parameters for the stored procedure here
		@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	--Make admission record for this patient in the visits table
	DECLARE @VisitStatusID				VARCHAR(50)					DECLARE	@PatientID					INT
	DECLARE	@VisitDate					DATE						DECLARE	@VisitTime					TIME
	DECLARE	@DescriptionEn				NVARCHAR(255)				DECLARE	@DescriptionAr				NVARCHAR(255)
	DECLARE	@DoctorID					INT

	DECLARE	@CustNameEn					NVARCHAR(255)				DECLARE	@CustNameAr					NVARCHAR(255)
	DECLARE	@PatientInsuranceID			INT							DECLARE	@MedicalRecordID			INT
	DECLARE	@InsuranceNumber			VARCHAR(255)

	DECLARE	@ErrorMessage				VARCHAR(255)


		SELECT	@VisitStatusID	= VisitStatusID	, 
				@PatientID		= PatientID		, 
				@VisitDate		= VisitDate		,
				@VisitTime		= VisitTime		,
				@DoctorID		= DoctorID
			FROM HmisPatientVisits
		WHERE ID = @ID

		SELECT	@MedicalRecordID	= ID					,
				@PatientInsuranceID	= PatientInsuranceID
			FROM HmisMedicalRecords
		WHERE PatientID	= @PatientID

		IF (@VisitStatusID='Scheduled')
		BEGIN
			
			SELECT	@CustNameEn			= DescriptionEn	, 
					@CustNameAr			= DescriptionAr	
				FROM CustTable
			WHERE ID = @PatientID

			UPDATE HmisPatientVisits 
				SET VisitStatusID	= 'Converted To Admission'
			WHERE ID = @ID

			SET @DescriptionEn	= 'Patient Admission Transaction For Patient - ' + @CustNameEn
			SET @DescriptionAr	= 'حركة ادخال المريض للمريض - ' + @CustNameAr

			INSERT INTO HmisAdmissions
			(
				Code			, AdmissionStatusID			, AdmissionDate		, PatientVisitFlag	, 
				DescriptionEn	, DescriptionAr				, PatientVisitID	, RoomID			,
				PatientID		, PatientInsuranceID		, BedID				, InsuranceNumber	,
				DoctorID		, PatientAdmissionTypeID	, MedicalRecordID	, CreatedUser		, 
				CreatedDate		, Note						, CompanyID
			)
			VALUES
			(
				'****'			, 'Created'					, @VisitDate		, 1					,
				@DescriptionEn	, @DescriptionAr			, @ID				, NULL				,
				@PatientID		, @PatientInsuranceID		, NULL				, NULL				,
				@DoctorID		, NULL						, @MedicalRecordID	, @UserID			,
				GETDATE()		, NULL						, @CompanyID
			)


		END
		ELSE
		BEGIN
			IF @LanguageID=1
				SET @ErrorMessage = 'Status should be Scheduled'
			ELSE IF @LanguageID=2
				SET @ErrorMessage = 'الحاله يجب ان تكون منشأة'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
END



-- SQL_STORED_PROCEDURE HmisPatientVisits_Create




-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[HmisPatientVisits_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	--convert status to 'Scheduled'

	DECLARE	@PatientVisitStatusID					VARCHAR(50)					DECLARE	@PatientVisitDate				DATE
	DECLARE	@Code									VARCHAR(50)					DECLARE	@PatientID						INT
	DECLARE	@PatientVisitTime						TIME

	DECLARE	@PatientVisitSeqID						INT							

	DECLARE	@ErrorMessage							VARCHAR(255)				DECLARE	@Count							INT

	SELECT	@PatientVisitStatusID	= VisitStatusID	, 
			@PatientVisitDate		= VisitDate		,
			@PatientID				= PatientID		, 
			@Code					= Code			,
			@PatientVisitTime		= VisitTime
		FROM HmisPatientVisits
	WHERE ID = @ID

	IF @PatientVisitStatusID	= 'Created'
	BEGIN	
		
		IF @Code = '****'
		BEGIN
			SELECT	@PatientVisitSeqID	= PatientVisitSeqID 
				FROM HmisParameter
			WHERE ID = 1

			IF ISNULL(@PatientVisitSeqID, 0) = 0
			BEGIN
				SET @ErrorMessage = 'Patient Visit Seq ID Is Not Defined $Hmis-0001$ '
				
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence	@PatientVisitSeqID		, @CompanyID			,	
													@PatientVisitDate		, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE HmisPatientVisits
				SET Code			= @Code			,
					VisitStatusID	= 'Scheduled'
			WHERE ID = @ID
		END

		SELECT	@Count	= COUNT(ID)
			FROM HmisPatientVisits
		WHERE CONVERT(DATE, VisitDate)	= @PatientVisitDate
		  AND CONVERT(TIME, VisitTime)	= @PatientVisitTime
		  AND VisitStatusID				<> 'Closed'

		IF @Count > 1
		BEGIN
			SET @ErrorMessage = '$Hmis-0003$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

	END
END



-- SQL_STORED_PROCEDURE HmisServiceJournal_Create










-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<>
-- =============================================
CREATE PROCEDURE [dbo].[HmisServiceJournal_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@Code						VARCHAR(50)						DECLARE	@ServiceJournalStatusID					VARCHAR(50)
	DECLARE	@GetDate					DATE

	DECLARE	@ServiceJournalSeqID		INT				

	DECLARE	@TransID					INT

	DECLARE	@ErrorMessage				NVARCHAR(255)

	SELECT	@Code					= Code						,
			@ServiceJournalStatusID	= ServiceJournalStatusID
		FROM HmisServiceJournal
	WHERE ID = @ID

	IF @ServiceJournalStatusID	= 'Created'
	BEGIN
		IF @Code = '****'
		BEGIN
			
			SELECT	@ServiceJournalSeqID	= ServiceJournalSeqID 
				FROM HmisParameter
			WHERE ID = 1

			IF ISNULL(@serviceJournalSeqID, 0) = 0
			BEGIN
				SET @ErrorMessage = '$Hmis-0011$'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			SET @GetDate = GETDATE()

			EXECUTE SysSequences_GenerateSequence	@ServiceJournalSeqID		, @CompanyID			,	
													@GetDate					, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE HmisServiceJournal
				SET Code = @Code
			WHERE ID = @ID
		END

		DECLARE ServiceJournalTrans CURSOR FOR 
			SELECT ID
				FROM HmisServiceJournalTrans
			WHERE ServiceJournalID	= @ID
		
		OPEN ServiceJournalTrans

		FETCH NEXT FROM ServiceJournalTrans INTO
				@TransID
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			EXECUTE HmisServiceJournalTrans_Create	@MenuID	, @TransID	, @CompanyID	, @UserID	, @LanguageID

			FETCH NEXT FROM ServiceJournalTrans INTO
				@TransID
		END

		CLOSE ServiceJournalTrans
		DEALLOCATE ServiceJournalTrans

	END

END











-- SQL_STORED_PROCEDURE HmisServiceJournal_FinalApprove
-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<>
CREATE PROCEDURE [dbo].[HmisServiceJournal_FinalApprove] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@PatientID							INT						DECLARE	@ServiceJournalDate					DATE
	DECLARE	@VisitID							INT						DECLARE	@AdmissionID						INT
	DECLARE	@SiteID								INT						DECLARE	@StoreID							INT
	DECLARE	@ServiceJournalID					INT						DECLARE	@DescriptionAr						NVARCHAR(255)
	DECLARE	@DescriptionEn						NVARCHAR(255)			DECLARE	@ServiceJournalCode					VARCHAR(50)
	DECLARE	@DescriptionEn_SJ					NVARCHAR(255)			DECLARE	@DescriptionAr_SJ					NVARCHAR(255)

	DECLARE	@CustNameAr							VARCHAR(250)			DECLARE	@CustNameEn							VARCHAR(250)

	DECLARE	@CurrencyID							VARCHAR(4)

	DECLARE	@LocationID							INT						DECLARE	@RackID								INT		
	DECLARE	@ShelfID							INT						DECLARE	@BinID								INT

	DECLARE	@ServiceJournalTransID				INT
	DECLARE	@ServiceID							INT						DECLARE	@TransDescriptionEn					NVARCHAR(255)
	DECLARE	@TransDescriptionAr					NVARCHAR(255)			DECLARE	@Qty								DECIMAL(18,0)
	DECLARE	@PatientPercentage					DECIMAL(18,6)			DECLARE	@PatientTotalAmount					DECIMAL(18,4)
	DECLARE	@InsurancePercentage				DECIMAL(18,6)			DECLARE	@InsuranceTotalAmount				DECIMAL(18,4)
	DECLARE	@TotalServiceAmount					DECIMAL(18,4)			DECLARE	@Amount								DECIMAL(18,4)
	DECLARE	@Note								NVARCHAR(255)

	DECLARE @UOMID								INT
	DECLARE @MainUOMID							INT						DECLARE @MainUOMConversion					DECIMAL(18 , 6)			
	DECLARE @MainUOMQty							DECIMAL(18 , 6)			DECLARE @MainUOMAmount						DECIMAL(18 , 6)

	DECLARE	@BatchControlAtSales				BIT						DECLARE	@SerialControlAtSales				BIT
		
	DECLARE	@InvPostingProfileID				VARCHAR(100)			DECLARE	@Count_Perpetual					INT
	
	DECLARE	@ProductCode						VARCHAR(50)
	DECLARE	@CountingTypeID						VARCHAR(50)				DECLARE	@ProductTypeID						VARCHAR(50)

	DECLARE @JournalNameID						INT						DECLARE @VoucherID							VARCHAR(50)				

	DECLARE @JournalStatusID					VARCHAR(50)			
	DECLARE @ReferenceDocument					VARCHAR(50)				DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						VARCHAR(50)				DECLARE @CreatedDate						DATE			
	DECLARE @ID_Journal							INT						DECLARE @ID_Journal_Trans					INT

	DECLARE @LedgerAccountID_OUT				INT						DECLARE @OffsetLedgerAccountID_OUT			INT
		
	DECLARE	@StockQtyID							INT						DECLARE	@StockQtyTransID					INT
	DECLARE	@In_Qty								DECIMAL(18 , 6)			DECLARE	@In_Amount							DECIMAL(18 , 6)
	DECLARE	@In_TotalAmount						DECIMAL(18 , 6)					
	DECLARE	@ReferenceJournalID					INT						DECLARE	@ReferenceJournalTransID			INT					
	DECLARE	@StockTransactionTypeID				VARCHAR(50)
		
	DECLARE	@BatchTempID						INT						DECLARE	@BatchTempTransID					INT
	DECLARE	@BatchID							INT						DECLARE	@BarCode							VARCHAR(50)
	DECLARE	@BatchCode							VARCHAR(50)
	DECLARE	@ManufacturingDate					DATE					DECLARE	@ExpiryDate							DATE
	DECLARE	@BatchesQty							DECIMAL(18 , 6)			DECLARE	@BatchesMainUOMQty					INT					

	DECLARE	@SerialTempID						INT						DECLARE	@SerialTempTransID					INT
	DECLARE	@SerialID							INT						DECLARE	@SN									VARCHAR(50)

	DECLARE	@MainCurrencyCostPerUnit			DECIMAL(18 , 6)			DECLARE	@MainCurrencyCostTotal				DECIMAL(18 , 6)

	DECLARE	@SerialsCount						INT
		
	DECLARE @CashBookID							INT						DECLARE @CashBookStatusID					VARCHAR(50)
	DECLARE @CashierID							INT						DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @TempVoucherID						VARCHAR(50)
	DECLARE @CustCreditLimit					DECIMAL(18 , 6)			DECLARE @CustCreditBalance					DECIMAL(18 , 6)
	DECLARE @CustDebitAmount					DECIMAL(18 , 6)	
	DECLARE @CashPaymentMethod					INT						DECLARE @CreditBlocked						BIT
	DECLARE @SalesInvoicePaymentID				INT						DECLARE @ChequeTransCount					INT
		
	DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18 , 6)
	DECLARE @ID_Journal_Trans_Cust				INT
	DECLARE @CustomPaymentAccountJournalTransID INT						
	DECLARE @ReferenceTableName					VARCHAR(100)			DECLARE @ReferenceTableRecordID				INT
	DECLARE @SalesDivisionID					INT						DECLARE @CardTypeTransCount					INT
	DECLARE @ApprovalNumber						VARCHAR(50)

	DECLARE @LedgerAccountID					INT
	
	DECLARE	@ErrorMessage						NVARCHAR(255)			DECLARE	@Count								INT
	DECLARE	@TransCount							INT

	SELECT	@ServiceJournalID	= ID					,
			@PatientID			= PatientID				,
			@ServiceJournalDate	= ServiceJournalDate	,
			@VisitID			= VisitID				,
			@AdmissionID		= AdmissionID			,
			@SiteID				= SiteID				,
			@StoreID			= StoreID				,
			@DescriptionEn_SJ	= DescriptionEn			,
			@DescriptionAr_SJ	= DescriptionAr
		FROM HmisServiceJournal
	WHERE ID = @ID

	SELECT	@CustNameAr			= DescriptionAr		,
			@CustNameEn			= DescriptionEn
		FROM CustTable
	WHERE ID = @PatientID

	SET @CurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	SET @TotalServiceAmount = 0

	SELECT @TotalServiceAmount	= SUM(ISNULL(Amount, 0))
		FROM HmisServiceJournalTrans
	WHERE ServiceJournalID	= @ID	

	SET @Count = 0

	SELECT @Count	= COUNT(ID)
		FROM HmisServiceJournalTrans
	WHERE ServiceJournalID	= @ID

	IF @Count = 0
	BEGIN
		SET @ErrorMessage = 'Add at least one transaction in the transaction tab'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	BEGIN
		
		SELECT @JournalNameID = ServiceJournalID 					
			FROM HmisParameter
		WHERE ID = 1

		IF( @JournalNameID IS NULL )
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Journal Name ID IS NULL'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'اسم القيد غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		SET @JournalStatusID		= 'Created'
		SET	@Note					= ''
		SET @ReferenceDocument		= NULL				SET @ReferenceDate		= NULL 
		SET @CreatedUser			= @UserID			SET @CreatedDate		= GETDATE()

		SET @DescriptionAr = ISNULL(@DescriptionAr_SJ , ' ') + ' - ' + ' قيد الي لفاتورة مبيعات مباشره للعميل ' + @CustNameAr +
							' بتاريخ ' + CONVERT( VARCHAR(50) , @ServiceJournalDate)
			
		SET @DescriptionEn = ISNULL(@DescriptionEn_SJ , ' ') + ' - ' + 'Automatic Direct Sales Invoices Journal For Customer ' + @CustNameEn +
							' In ' + CONVERT( VARCHAR(50) , @ServiceJournalDate)

		SET @ReferenceTableName		= 'HmisServiceJournals'
		SET @ReferenceTableRecordID	= @ServiceJournalID

		EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @ServiceJournalDate		, 
												@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
												@DescriptionAr		, @DescriptionEn			, @CurrencyID	, 
												@ReferenceDocument	, @ReferenceDate			, 
												@ReferenceTableName	, @ReferenceTableRecordID	,
												@CreatedUser		, @CreatedDate				, @CompanyID	, 
												@UserID				, @LanguageID				,
												@Note				, @ErrorMessage OUTPUT

		END

	BEGIN
		DECLARE HmisServiceJournalTrans CURSOR FOR
			SELECT	ID						, 
					ServiceID				, DescriptionAr			, DescriptionEn			, Qty					, 
					Amount					, Note					, PatientPercentage		, PatientTotalAmount	, InsurancePercentage	, 
					InsuranceTotalAmount	
				FROM HmisServiceJournalTrans
			WHERE ServiceJournalID = @ServiceJournalID
			ORDER BY ID
		
		OPEN HmisServiceJournalTrans
				
		FETCH NEXT FROM HmisServiceJournalTrans INTO 
				@ServiceJournalTransID		,
				@ServiceID					, @TransDescriptionAr	, @TransDescriptionEn	, @Qty					, 
				@Amount						, @Note					, @PatientPercentage	, @PatientTotalAmount	, @InsurancePercentage	,
				@InsuranceTotalAmount	
						
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			SELECT	@MainUOMID			= UOMID				,
					@CountingTypeID		= CountingTypeID					
				FROM InvProducts 
			WHERE ID = @ServiceID

			SET @ReferenceTableName		= 'HmisServiceJournalTrans'
			SET @ReferenceTableRecordID	= @ServiceJournalTransID
										
			SET @BatchControlAtSales		= 0
			SET @SerialControlAtSales		= 0
			
			SELECT	@ProductCode				= Code										,
					@ProductTypeID				= ProductTypeID								,
					@BatchControlAtSales		= ISNULL(BatchControlAtSales		, 0)	,
					@SerialControlAtSales		= ISNULL(SerialControlAtSales		, 0)
				FROM InvProducts
			WHERE ID = @ServiceID

			-- Validate "CheckStoreDimensions"
			SET @ErrorMessage = DBO.Inv_CheckStoreDimensions
								(@SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID )
			
			IF @ErrorMessage <> 'OK'
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ServiceID)
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID) 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
			
			
			-- Validate "CheckProductLevelValidation"
			SET @ErrorMessage = DBO.InvProduct_CheckLevelValidation
				(@ServiceID , @SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID)
	
			IF @ErrorMessage <> 'OK'
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ServiceID) 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID)

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
					
			-- Validate "CheckProductCountingType"
			SET @ErrorMessage = DBO.InvProduct_CheckCountingType(@ServiceID)
			
			IF @ErrorMessage <> 'OK'
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ServiceID)
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID)

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
					
			--### @Description
			SET @DescriptionAr = 'فاتورة مبيعات مباشرة رقم ' + @ServiceJournalCode + ' بتاريخ '+ CONVERT( VARCHAR(50) , @ServiceJournalDate) +
									' للمنتج رقم ' + CONVERT(VARCHAR(50) , @ServiceID )
					
			SET @DescriptionEn = 'Dir SInv No. ' + @ServiceJournalCode + ' In '+ CONVERT( VARCHAR(50) , @ServiceJournalDate) +
									' For Product No. ' + CONVERT(VARCHAR(50) , @ServiceID )			
			--### @Description
			
			--### ### Create Sales Line ### ### START
			IF(@TotalServiceAmount > 0 )
			BEGIN
				
				-- Fetch GL Account
				SET @InvPostingProfileID = 'Sales'
				SET @LedgerAccountID = DBO.InvProduct_GetLedgerAccountID(@ServiceID , @InvPostingProfileID)
				IF @LedgerAccountID IS NULL
				BEGIN
					IF @LanguageID=1
						SET @ErrorMessage = 'Sales - Not Related Ledger Account ID With ' + CONVERT(VARCHAR(50) , @ServiceID )
					ELSE IF @LanguageID=2
						SET @ErrorMessage = 'المبيعات - غير مرتبط بحساب للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID )

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END
					
				EXECUTE AccountJournalTrans_CreateAutomatic 
						0								, @ID_Journal							, @VoucherID				, 'Ledger'			,
						@LedgerAccountID				, 0										, @TotalServiceAmount		,
						0								, 0										, @CurrencyID				, 1					,
						NULL							, NULL									, NULL						,
						@DescriptionAr					, @DescriptionEn						, NULL						, NULL				,
						NULL							, @ReferenceTableName					, @ReferenceTableRecordID	, ''				,
						NULL							, @CompanyID							, @UserID					, @LanguageID		, 
						@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
						@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			END
			--### ### Create Tax Line ### ### End

			-- ### -- ### -- ### --- ### Product Costing -- ### -- ### -- ### --- ### ---
					
			SET @ReferenceJournalTransID	= NULL
			SET @MainCurrencyCostPerUnit	= 0
			SET @MainCurrencyCostTotal		= 0

			-- ### ### Create "Inventory Sold in Direct Sales Invoice"
			--			AND "Gost of Good Sold in Direct Sales Invoice" Line ### ### Start
					
			--IF @CreatedJournal = 1 OR (@CountingTypeID = 'Perpetual'  AND @ProductTypeID <> 'Service')
					
			IF ISNULL(@CountingTypeID , '-') <> 'Perpetual'
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Counting Type is not Perpetual - IS NOT SUPPORTED ' + CONVERT(VARCHAR(10) , @ServiceID)
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'Counting Type is not Perpetual - IS NOT SUPPORTED ' + CONVERT(VARCHAR(10) , @ServiceID)
							
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @CountingTypeID = 'Perpetual'  AND @ProductTypeID <> 'Service'
			BEGIN
						
				-- ### GetProductCosting START
				EXECUTE InvProducts_GetCosting_NEW	@ServiceID							, @MainUOMQty						, @SiteID		, @StoreID			,
													0									, @ServiceJournalDate				, 
													@CompanyID							, @UserID							, @LanguageID	, 
													@MainCurrencyCostPerUnit	OUTPUT	, @MainCurrencyCostTotal	OUTPUT	,
													@ErrorMessage				OUTPUT

				--SET	@MainCurrencyCostTotal	= @MainCurrencyCostPerUnit * @MainUOMQty
				-- ### GetProductCosting END

				IF( ISNULL(@MainCurrencyCostTotal , -1 ) < 0 )
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'The Cost Not Found For ' + CONVERT(VARCHAR(50) , @ServiceID )
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'التكلفة غير موجودة للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID )

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END
				ELSE IF @MainCurrencyCostTotal > 0
				BEGIN 
							
					IF ABS(@MainCurrencyCostPerUnit)		< 0.001 SET @MainCurrencyCostPerUnit = 0
					SET	@MainCurrencyCostPerUnit			= CAST (@MainCurrencyCostPerUnit AS NUMERIC(18,2))
	
					IF ABS(@MainCurrencyCostTotal)			< 0.001 SET @MainCurrencyCostTotal = 0
					SET	@MainCurrencyCostTotal				= CAST (@MainCurrencyCostTotal AS NUMERIC(18,2))
										 						
					-- ### Line 1 ### -- START

					-- Fetch GL Account
					SET @InvPostingProfileID = 'COGS'
							
					SET @LedgerAccountID = DBO.InvProduct_GetLedgerAccountID(@ServiceID , @InvPostingProfileID)
							
					IF @LedgerAccountID IS NULL
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage = 'COGS - Not Related Ledger Account ID With ' + CONVERT(VARCHAR(50) , @ServiceID )
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'COGS - غير مرتبط بحساب للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID )

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN
					END
					--############################################################
					IF @MainCurrencyCostTotal > 0
					BEGIN
						
						EXECUTE AccountJournalTrans_CreateAutomatic 
							0						, @ID_Journal				, @VoucherID				, 'Ledger'			,
							@LedgerAccountID		, @MainCurrencyCostTotal	, 0							,
							0						, 0							, @CurrencyID				, 1					,
							NULL					, NULL						, NULL						,
							@DescriptionAr			, @DescriptionEn			, NULL						, NULL				,
							NULL					, @ReferenceTableName		, @ReferenceTableRecordID	, ''				,
							NULL					, @CompanyID				, @UserID					, @LanguageID		, 
							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

						-- ### Line 1 ### -- END
				
						-- ### Line 2 ### -- START
							
						-- Fetch GL Account
							
						
						SET @InvPostingProfileID = 'SO-INV'
						SET @ErrorMessage = 'SO-INV - '
				
						SET @LedgerAccountID = DBO.InvProduct_GetLedgerAccountID(@ServiceID , @InvPostingProfileID)
							
						IF @LedgerAccountID IS NULL
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = @ErrorMessage + 'Not Related Ledger Account ID With ' + CONVERT(VARCHAR(50) , @ServiceID )
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = @ErrorMessage + ' غير مرتبط بحساب للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID )

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN
						END

						EXECUTE AccountJournalTrans_CreateAutomatic 
							0						, @ID_Journal				, @VoucherID				, 'Ledger'			,
							@LedgerAccountID		, 0							, @MainCurrencyCostTotal	,
							0						, 0							, @CurrencyID				, 1					,
							NULL					, NULL						, NULL				,
							@DescriptionAr			, @DescriptionEn			, NULL						, NULL				,
							NULL					, @ReferenceTableName		, @ReferenceTableRecordID	, ''				,
							NULL					, @CompanyID				, @UserID					, @LanguageID		, 
							@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
							@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
							
						SET @ReferenceJournalTransID	= @ID_Journal_Trans
					END
					-- ### Line 2 ### -- END
				END
			END

			SET @ErrorMessage = ''

			EXECUTE	InvProductStockQty_Create_New 
					@ServiceID				, @SiteID					, @StoreID					, 
					@LocationID				, @RackID					, 
					@ShelfID				, @BinID					, 
					@UOMID					, @Qty						,
					@MainUOMID				, @MainUOMQty				, 
					@MainCurrencyCostPerUnit, @MainCurrencyCostTotal	, 
					0						, 0							, 
					0						, 0							,
					@StockTransactionTypeID	, 
					'SalesInvoice'			, @ServiceJournalID			, 
					@ServiceJournalTransID	, 0							, 
					@ReferenceJournalID		, @ReferenceJournalTransID	, @ServiceJournalDate	, 
					@StockQtyID		OUTPUT	, @StockQtyTransID	OUTPUT	,
					@CompanyID				, @UserID					, @LanguageID	,
					@ErrorMessage	

			SET @In_Amount = @In_TotalAmount / @MainUOMQty

		BEGIN
			-- ### ### ### Serials ### ### ### 
			BEGIN
				SET @SerialTempID = NULL

				SELECT @SerialTempID = ID
					FROM InvProductSerialTemp
				WHERE LinkedRecordID	= @ServiceJournalTransID
					AND LinkedTable		= 'HmisServiceJournalTrans'
				
				DELETE InvProductSerialTemp
					WHERE LinkedRecordID	= @ServiceJournalTransID
						AND LinkedTable		= 'HmisServiceJournalTrans'
						AND NOT EXISTS (SELECT ID FROM InvProductSerialTempTrans 
										WHERE SerialTempID = InvProductSerialTemp.ID)
				-- ### #### Serial VALIDATION ### ### --
			
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM InvProductSerialTempTrans
				WHERE SerialTempID = @SerialTempID
				GROUP BY SN

				IF @TransCount > 1
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = 'Product in Line ' --+ CONVERT(VARCHAR(10) , 0) 
												+ ' Serials Duplicates Not Allowed'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' --+ CONVERT(VARCHAR(10) , 0) 
												+ ' تكرار التسلسل غير مسموح'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN
				END
			
				IF ( @SerialControlAtSales = 1 )
				BEGIN
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

					IF (@SerialTempID IS NULL OR @TransCount = 0)
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage = 'Product in Line ' --+ CONVERT(VARCHAR(10) , 0) 
													+ ' Should Have Serials.'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' --+ CONVERT(VARCHAR(10) , 0) 
													+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN
					END
					ELSE
					BEGIN
						SELECT @SerialsCount = COUNT(ID)
							FROM InvProductSerialTempTrans
						WHERE SerialTempID = @SerialTempID
					
						IF (@SerialsCount <> @Qty)
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), 0) + 'For ServiceID: ' + CONVERT(VARCHAR , @ServiceID) 
														+ ' Should Equal The Number Of Serials.'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'كمية المنتج فى الصف : ' + CONVERT(VARCHAR(10), 0) 
														+ ' لابد ان تساوي نفس كمية الرقم التسلسلي خاصته'

							RAISERROR (@ErrorMessage, 18, 2)
							RETURN
						END
					END
				END
				ELSE
				BEGIN
							
					DELETE InvProductSerialTempTrans
						WHERE SerialTempID = @SerialTempID
								
					DELETE InvProductSerialTemp
						WHERE ID = @SerialTempID
				END
				-- ### #### Serial VALIDATION ### ### --

				-- ### #### Serial INSERT ### ### --
				DECLARE InvProductSerialTempTrans CURSOR FOR 
					SELECT ID , SerialID , SN
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

				OPEN InvProductSerialTempTrans 
		
				FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SerialID , @SN
			
				WHILE @@FETCH_STATUS = 0 
				BEGIN
					IF @SerialID IS NULL
					BEGIN
						EXECUTE InvProductSerials_Create
									@SerialID	OUTPUT	,
									@ServiceID			, @SN			, NULL		,
									NULL				, 
									NULL				, NULL			, NULL				,
									NULL				, NULL			, NULL				,
									NULL				,
									@CompanyID			, @UserID		, @LanguageID

						UPDATE InvProductSerialTempTrans
							SET SerialID = @SerialID
						WHERE ID = @SerialTempTransID
						
						EXECUTE InvProductStockQtyTransSerials_Create
									@StockQtyID					, @StockQtyTransID			,
									@ServiceID					, @SiteID					, @StoreID				, @LocationID	, 
									@RackID						, @ShelfID					, @BinID				, 
									@SerialID					, @In_Amount				, 'Received'			, 
									'RetailDirectSalesInvoice'	, @ServiceJournalID			, 0						,
									@ReferenceJournalID			, @ReferenceJournalTransID	, @ServiceJournalDate	,
									@CompanyID					, @UserID					, @LanguageID			,
									NULL

					END
							
					FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SerialID , @SN
		
				END
		 
				CLOSE InvProductSerialTempTrans 
				DEALLOCATE InvProductSerialTempTrans

				--////////////////////////////////////////////////////
				DECLARE InvProductSerialTempTransIssued CURSOR FOR 
					SELECT ID , SerialID , SN
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

				OPEN InvProductSerialTempTransIssued 
		
				FETCH NEXT FROM InvProductSerialTempTransIssued INTO @SerialTempTransID , @SerialID , @SN
			
				WHILE @@FETCH_STATUS = 0 
				BEGIN
													
					EXECUTE InvProductStockQtyTransSerials_Create
								@StockQtyID					, @StockQtyTransID			,
								@ServiceID					, @SiteID					, @StoreID				, @LocationID	, 
								@RackID						, @ShelfID					, @BinID				, 
								@SerialID					, @In_Amount				, 'Issued'				, 
								'RetailDirectSalesInvoice'	, @ServiceJournalID			, 0						,
								@ReferenceJournalID			, @ReferenceJournalTransID	, @ServiceJournalDate	,
								@CompanyID					, @UserID					, @LanguageID			,
								NULL

					FETCH NEXT FROM InvProductSerialTempTransIssued INTO @SerialTempTransID , @SerialID , @SN
		
				END
		 
				CLOSE InvProductSerialTempTransIssued 
				DEALLOCATE InvProductSerialTempTransIssued
				--///////////////////////////////////////////////////
				-- ### #### Serial INSERT ### ### --
			END
			-- ### ### ### Serials ### ### ###

			-- ### ### ### Batches ### ### ### 
			BEGIN
				SET @BatchTempID = NULL

				SELECT @BatchTempID = ID
					FROM InvProductBatchTemp
				WHERE LinkedRecordID	= @ServiceJournalTransID
					AND LinkedTable		= 'HmisServiceJournalTrans'
				
				DELETE InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID
						AND ( BatchID							IS NULL 
							OR ISNULL(Qty			, 0)	<= 0 
							OR ISNULL(MainUOMQty	, 0)	<= 0 )

				DELETE InvProductBatchTemp
					WHERE LinkedRecordID	= @ServiceJournalTransID
						AND LinkedTable		= 'HmisServiceJournalTrans'
						AND NOT EXISTS (SELECT ID FROM InvProductBatchTempTrans 
										WHERE BatchTempID = InvProductBatchTemp.ID)
				-- ### #### Batches VALIDATION ### ### --
			
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM InvProductBatchTempTrans
				WHERE BatchTempID = @BatchTempID
				GROUP BY BatchCode
			
				IF @TransCount > 1
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , 0) 
												+ ' Batches Duplicates Not Allowed'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , 0) 
												+ ' تكرار الباتش غير مسموح'

					RAISERROR (@ErrorMessage, 18 , 2)
					RETURN
				END

				IF ( @BatchControlAtSales = 1 )
				BEGIN
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID
							
					IF (@BatchTempID IS NULL OR @TransCount = 0)
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , 0) + ' Should Have Batch'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , 0) + ' لابد من وجود رقم الباتش خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN
					END
					ELSE
					BEGIN
						
						SET @BatchesQty			= 0
						SET @BatchesMainUOMQty	= 0

						SELECT @BatchesQty = ISNULL(SUM(Qty) , 0 ) , @BatchesMainUOMQty = ISNULL(SUM(MainUOMQty) , 0)
							FROM InvProductBatchTempTrans
						WHERE BatchTempID = @BatchTempID
					
						IF (@BatchesQty <> @MainUOMQty OR @BatchesMainUOMQty <> @MainUOMQty )
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), 0) 
														+ ' Should be same batches MainUOM Qty.'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'كمية المنتج بالوحدة الاساسية فى الصف : ' + CONVERT(VARCHAR(10), 0) 
														+ ' لابد ان تساوي كمية الباتش خاصته'

							RAISERROR (@ErrorMessage, 18, 2)
							RETURN
						END
					END
				END
				ELSE
				BEGIN
					DELETE InvProductBatchTemp
						WHERE ID = @BatchTempID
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

						SET @In_Qty			= @MainUOMQty
						SET @In_TotalAmount = @In_Amount * @MainUOMQty

						SET @ErrorMessage			= ''
							
						EXECUTE InvProductStockQtyTransBatches_Create
									@StockQtyID				, @StockQtyTransID			,
									@ServiceID				, @SiteID					, @StoreID			, @LocationID	, 
									@RackID					, @ShelfID					, @BinID			, 
									@BatchID				, 
									@In_Qty					, @In_Amount				, @In_TotalAmount	, @StockTransactionTypeID		, 
									'SalesInvoice'			, @ServiceJournalID			, 0					,
									@ReferenceJournalID		, @ReferenceJournalTransID	, @ServiceJournalDate		,
									@CompanyID				, @UserID					, @LanguageID		,
									NULL					, @ErrorMessage
					
						FETCH NEXT FROM InvProductBatchTempTrans INTO	@BatchTempTransID	, @BatchID		, @BarCode	, @BatchCode	,
																		@ManufacturingDate	, @ExpiryDate	, @Qty		, @MainUOMQty
										
					END
		 
					CLOSE InvProductBatchTempTrans 
					DEALLOCATE InvProductBatchTempTrans

					-- ### #### Batch INSERT ### ### --
					FETCH NEXT FROM HmisServiceJournalTrans INTO	@ServiceJournalTransID		,
																	@ServiceID					, @TransDescriptionAr	, @TransDescriptionEn	, @Qty					, 
																	@Amount						, @Note					, @PatientPercentage	, @PatientTotalAmount	, @InsurancePercentage	,
																	@InsuranceTotalAmount	
				END 
				
				CLOSE HmisServiceJournalTrans 
				DEALLOCATE HmisServiceJournalTrans
			END
		END
	END
END











-- SQL_STORED_PROCEDURE HmisServiceJournal_Validate










-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<>
-- =============================================
CREATE PROCEDURE [dbo].[HmisServiceJournal_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@ServiceJournalStatusID				VARCHAR(50)				DECLARE	@PatientID					INT
	DECLARE	@VisitID							INT						DECLARE	@AdmissionID				INT
	DECLARE	@ServiceJournalDate					DATE					

	DECLARE	@AdmissionVisit						INT						DECLARE	@VisitAdmission				INT

	DECLARE	@AdmissionDate						DATE					DECLARE	@VisitDate					DATE

	DECLARE	@ErrorMessage						NVARCHAR(255)			DECLARE	@Count						INT

	SELECT	@ServiceJournalStatusID	= ServiceJournalStatusID	,
			@VisitID				= VisitID					,
			@AdmissionID			= AdmissionID				,
			@ServiceJournalDate		= ServiceJournalDate		,
			@PatientID				= PatientID
		FROM HmisServiceJournal
	WHERE ID = @ID

	SELECT	@VisitDate	= VisitDate
		FROM HmisPatientVisits
	WHERE ID = @VisitID

	SELECT	@AdmissionDate	= AdmissionDate
		FROM HmisAdmissions
	WHERE ID = @AdmissionID

	IF @ServiceJournalStatusID	= 'Created'
	BEGIN
		IF @VisitID IS NULL AND @AdmissionID IS NULL
		BEGIN
			SET @ErrorMessage = '$Hmis-0008$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		IF ISNULL(@VisitID, 0) > 0
		BEGIN
			
			SET @Count = 0

			SELECT @VisitAdmission	= ID
				FROM HmisAdmissions
			WHERE PatientID			= @PatientID
			  AND PatientVisitID	= @VisitID

			IF @VisitAdmission > 0 
			BEGIN

				IF ISNULL(@AdmissionID, 0) <> ISNULL(@VisitAdmission, 0)
				BEGIN

					SET @ErrorMessage = '$Hmis-0009$'
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END
			END
		END
	
		IF ISNULL(@AdmissionID, 0) > 0
		BEGIN
			SET @Count = 0

			SELECT @AdmissionVisit	= PatientVisitID
				FROM HmisAdmissions
			WHERE ID						= @AdmissionID
			  AND PatientID					= @PatientID
			  AND ISNULL(PatientVisitID, 0) > 0

			IF @AdmissionVisit > 0
			BEGIN
				IF @VisitID <> @AdmissionVisit
				BEGIN
					SET @ErrorMessage = '$Hmis-0010$'
					RAISERROR(@ErrorMessage, 18, 1)
					RETURN
				END
			END

		END

		IF @ServiceJournalDate < @VisitDate
		BEGIN
			SET @ErrorMessage = '$Hmis-0013$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		IF @ServiceJournalDate < @AdmissionDate
		BEGIN
			SET @ErrorMessage = '$Hmis-0014$'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END
	END
END











-- SQL_STORED_PROCEDURE HmisServiceJournalTrans_Create
-- =============================================
-- Author:		<>
-- Create date: <>
-- Description:	<>
-- =============================================
CREATE PROCEDURE [dbo].[HmisServiceJournalTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	
	DECLARE	@ServiceID							INT						DECLARE	@Qty								DECIMAL(18,0)
	DECLARE	@PatientPercentage					DECIMAL(18,6)			DECLARE	@PatientTotalAmount					DECIMAL(18,6)
	DECLARE	@Amount								DECIMAL(18,4)			DECLARE	@InsuranceCompanyPercentege			DECIMAL(18,6)
	DECLARE	@InsuranceTotalAmount				DECIMAL(18,4)
	DECLARE	@OriginalAmount						DECIMAL(18,4)
				
	DECLARE	@ServiceJournalID					INT						DECLARE	@ServiceJournalDate					DATE
	DECLARE	@PatientID							INT						DECLARE	@PatientPrice						DECIMAL(18,4)
		
	DECLARE	@PatientInsuranceID					INT						DECLARE	@InsuranceContractID				INT
	DECLARE	@OriginalPriceFlag					BIT						DECLARE	@OriginalPrice						DECIMAL(18,4)

	DECLARE	@InsuranceServicePrice				DECIMAL(18,4)

	DECLARE	@MainCurrencyID						VARCHAR(4)

	DECLARE @UOMID								INT						DECLARE	@AvailableQty						DECIMAL(18,6)

	DECLARE @DiscountTypeID						INT
	DECLARE	@DiscountPercentage					DECIMAL(18,6)			DECLARE @DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@DiscountTotal						DECIMAL(18,6)			
	DECLARE	@NetTotal							DECIMAL(18,6)			DECLARE	@AmountAfterFee						DECIMAL(18,6)
	
	DECLARE	@MainUOMQty							DECIMAL(18,6)			DECLARE	@MainUOMID							INT
	DECLARE	@MainUOMAmount						DECIMAL(18,6)			DECLARE	@MainUOMConversion					DECIMAL(18,6)
		
	DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount					DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotal				DECIMAL(18,6)
		
	DECLARE	@CountingTypeID						VARCHAR(50)
	DECLARE @SiteID								INT						DECLARE @StoreID							INT
	DECLARE @LocationID							INT						DECLARE @RackID								INT
	DECLARE @ShelfID							INT						DECLARE @BinID								INT
	
	DECLARE	@BatchTempID						INT						DECLARE @SalesPrice							DECIMAL(18,6)									

	DECLARE	@MainCurrencyCostPerUnit			DECIMAL(18,6)			DECLARE	@MainCurrencyCostTotal				DECIMAL(18,6)

	DECLARE	@ErrorMessage						NVARCHAR(255)			DECLARE	@Count								INT

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT	@ServiceID				= ServiceID				,
			@Qty					= Qty					,
			@Amount					= Amount				,
			@PatientTotalAmount		= PatientTotalAmount	,
			@InsuranceTotalAmount	= InsuranceTotalAmount	,
			@ServiceJournalID		= ServiceJournalID		,
			@OriginalAmount			= OriginalAmount		
		FROM HmisServiceJournalTrans
	WHERE ID = @ID

	SELECT	@SiteID				= SiteID				, 
			@StoreID			= StoreID				,
			@ServiceJournalDate	= ServiceJournalDate	,
			@PatientID			= PatientID
		FROM HmisServiceJournal
	WHERE ID = @ServiceJournalID
	
	SELECT	@PatientInsuranceID		= PatientInsuranceID	,
			@InsuranceContractID	= InsuranceContractID 
		FROM HmisMedicalRecords
	WHERE PatientID	= @PatientID

	SELECT	@PatientPercentage			= PatientPercentege				,
			@InsuranceCompanyPercentege	= InsuranceCompanyPercentege	
		--	@OriginalPriceFlag			= OriginalPriceFlag
		FROM HmisInsuranceContracts
	WHERE ID = @InsuranceContractID

	SELECT	@InsuranceServicePrice	= Price
		FROM InvProductContactCodes
	WHERE InsuranceCompanyID	= @PatientInsuranceID
	  AND ProductID				= @ServiceID

	SELECT	@MainUOMID			= UOMID				,
			@CountingTypeID		= CountingTypeID	,
			@SalesPrice			= SalesPrice					
		FROM InvProducts 
	WHERE ID = @ServiceID
	
	SET @ErrorMessage = DBO.Inv_CheckStoreDimensions(@SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID )
						
	IF @ErrorMessage <> 'OK'
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ServiceID )+ ' - Line ' + CONVERT(VARCHAR(50) , 0 )
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = @ErrorMessage + ' للمنتج ' + CONVERT(VARCHAR(50) , @ServiceID )+ ' - الصف ' + CONVERT(VARCHAR(50) , 0 )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	IF ISNULL(@Amount, 0) = 0
	BEGIN
		IF @InsuranceServicePrice	> 0
		BEGIN
			SET @Amount					= @InsuranceServicePrice
			SET @InsuranceTotalAmount	= ((@Amount	* @Qty) * @InsuranceCompanyPercentege) / 100
			SET @PatientTotalAmount		= ((@Amount * @Qty) * @PatientPercentage) / 100

		END
		ELSE
		BEGIN
			SELECT	@OriginalPrice	= DBO.Currency_GetRoundedValue(ISNULL( SalesPrice , 0 ) , @MainCurrencyID , -1)
				FROM InvProducts 
			WHERE ID = @ServiceID

			SET @Amount	= @OriginalPrice
			SET @InsuranceTotalAmount	= ((@Amount	* @Qty) * @InsuranceCompanyPercentege) / 100
			SET @PatientTotalAmount		= ((@Amount * @Qty) * @PatientPercentage)/100

		END
	END

	IF @OriginalAmount > 0 AND @Amount = 0
	BEGIN
		SET @Amount = @OriginalAmount
	END

	IF ISNULL(@InsuranceCompanyPercentege, 0) > 0
	BEGIN
		SET @InsuranceTotalAmount	= ((@Amount	* @Qty) * @InsuranceCompanyPercentege) / 100
		SET @PatientTotalAmount		= ((@Amount * @Qty) * @PatientPercentage) / 100
	END
	ELSE
	BEGIN
		SET @PatientTotalAmount = @Amount * @Qty
	END

	IF @Amount <= 0
	BEGIN
		SET @ErrorMessage = 'Amount for product in line - ' + CONVERT(VARCHAR(50), 0) + ' is zero'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

	IF @Qty	<= 0
	BEGIN
		SET @Qty = 0
	END

	SET @NetTotal	= @Amount * @Qty
	
	SET @MainCurrencyAmount		= @Amount * @ExchangeRate
	SET @MainCurrencyNetTotal	= @NetTotal * @ExchangeRate

	-- ### UOM ###

	IF(@MainUOMID = @UOMID)
	BEGIN
		SET @MainUOMConversion	= 1
		SET @MainUOMQty			= @Qty
		SET @MainUOMAmount		= @Amount
	END
	
	ELSE IF(@MainUOMID <> @UOMID)
	BEGIN
		SELECT @MainUOMConversion = Factor 
			FROM InvUOMConversion
		WHERE UOMIDFrom = @UOMID 
		  AND UOMIDTO	= @MainUOMID
		
		IF(ISNULL(@MainUOMConversion , 0 ) = 0 )
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'The UOM Conversion Factor IS NULL Or Zero For ' + CONVERT(VARCHAR(30) , @ServiceID )
									+ ' - Line ' + CONVERT(VARCHAR(30) , 0 )
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'معامل التحويل لوحدة القياس فارغ أو يساوى صفر للمنتج : ' + CONVERT(VARCHAR(30) , @ServiceID )
									+ ' الصف : ' + CONVERT(VARCHAR(30) , 0 )

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		
		SET @MainUOMQty			= @Qty		* @MainUOMConversion
		SET @MainUOMAmount		= @Amount	/ @MainUOMConversion
	END
	
	-- ### UOM ###
	
	--### ### AvailableQty
	SET @AvailableQty = 0

	SELECT @AvailableQty = DBO.InvProduct_GetAvailableQty(	@ServiceID	, @SiteID	, @StoreID	, @LocationID			, 
															@RackID		, @ShelfID	, @BinID	, @ServiceJournalDate	, 
															@CompanyID	)
	
	IF @AvailableQty IS NULL	SET @AvailableQty = 0
	--### ### AvailableQty

	IF ABS(@Qty)								< 0.00001 SET @Qty = 0
	SET	@Qty									= CAST (@Qty AS NUMERIC(18,4))
	
	IF ABS(@AvailableQty)						< 0.00001 SET @AvailableQty = 0
	SET	@AvailableQty							= CAST (@AvailableQty AS NUMERIC(18,4))

	IF ABS(@Amount)								< 0.0000001 SET @Amount = 0
	SET	@Amount									= CAST (@Amount AS NUMERIC(18,6))
	
	IF ABS(@NetTotal)							< 0.0000001 SET @NetTotal = 0
	SET	@NetTotal								= CAST (@NetTotal AS NUMERIC(18,6))
	

	
	--IF ABS(@MainCurrencyNetTotal)				< 0.001 SET @MainCurrencyNetTotal = 0
	--SET	@MainCurrencyNetTotal					= CAST (@MainCurrencyNetTotal AS NUMERIC(18,2))
	SET @MainCurrencyNetTotal					= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotal, @MainCurrencyID, -1)
	
	IF ABS(@MainUOMConversion)					< 0.0000001 SET @MainUOMConversion = 0
	SET	@MainUOMConversion						= CAST (@MainUOMConversion AS NUMERIC(18,6))
	
	IF ABS(@MainUOMQty)							< 0.00001 SET @MainUOMQty = 0
	SET	@MainUOMQty								= CAST (@MainUOMQty AS NUMERIC(18,4))
	
	IF ABS(@MainUOMAmount)						< 0.0000001 SET @MainUOMAmount = 0
	SET	@MainUOMAmount							= CAST (@MainUOMAmount AS NUMERIC(18,6))
	
	IF @MainCurrencyAmount < @SalesPrice
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Amount Is Less Than Sales Price In Line : ' + CONVERT(VARCHAR(30), 0)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' المبلغ أقل من سعر البيع فى الصف : ' + CONVERT(VARCHAR(30), 0)

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END	
	
	EXECUTE InvProducts_GetCosting_NEW	@ServiceID							, @MainUOMQty			, 
										@SiteID								, @StoreID				,
										0									, @ServiceJournalDate	, 
										@CompanyID							, @UserID				, @LanguageID	, 
										@MainCurrencyCostPerUnit	OUTPUT	,
										@MainCurrencyCostTotal		OUTPUT	, @ErrorMessage OUTPUT

	-- Validate "CheckProductCountingType"
	SET @ErrorMessage = DBO.InvProduct_CheckCountingType(@ServiceID)

	IF @ErrorMessage <> 'OK'
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ServiceID) + ' - Line ' 
												+ CONVERT(VARCHAR(50) , 0 )
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ServiceID) + ' - الصف : ' 
												+ CONVERT(VARCHAR(50) , 0 )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	-- Validate "CheckProductCountingType"
	
	-- ### ### #### Batch #### ### ###
	BEGIN

		SELECT @BatchTempID = ID
			FROM InvProductBatchTemp
		WHERE LinkedRecordID	= @ID
		  AND LinkedTable		= 'ServiceJournalTrans'

		UPDATE InvProductBatchTemp
			SET ProductID	= @ServiceID	,
				UOMID		= @UOMID			
		WHERE ID = @BatchTempID

		DELETE InvProductBatchTempTrans
			WHERE BatchTempID	= @BatchTempID
			  AND ProductID		<> @ServiceID
	
		UPDATE InvProductBatchTempTrans
			SET UOMID				= @UOMID			,
				MainUOMID			= @MainUOMID		,
				MainUOMConversion	= @MainUOMConversion,
				MainUOMQty			= Qty		* @MainUOMConversion	,
				MainUOMAmount		= Amount	/ @MainUOMConversion
		WHERE BatchTempID	= @BatchTempID
	END

	UPDATE HmisServiceJournalTrans
		SET PatientPercentage		= @PatientPercentage			,
			PatientTotalAmount		= @PatientTotalAmount			,
			InsurancePercentage		= @InsuranceCompanyPercentege	,
			InsuranceTotalAmount	= @InsuranceTotalAmount			,
			Amount					= @Amount
	WHERE ID = @ID

END










