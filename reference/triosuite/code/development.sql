-- SQL_STORED_PROCEDURE API_CreateCustomer

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_CreateCustomer]	@CompanyID INT, @CustName VARCHAR, @Telephone VARCHAR
AS
BEGIN
	DECLARE @ID					INT		
	DECLARE @ErrorMassege		VARCHAR(200)

	--INSERT INTO CustTable


	RETURN NULL
	
END



-- SQL_STORED_PROCEDURE DevImport_Clear
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevImport_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ImportType				Varchar(50)			DECLARE @TransStatus			VARCHAR(50)

	DECLARE	@DescriptionEn			VARCHAR(250)		DECLARE	@DescriptionAr			VARCHAR(250)
	
	DECLARE @CustID					INT					DECLARE @CustCode				VARCHAR(50)
	DECLARE @VendID					INT					DECLARE @VendCode				VARCHAR(50)
	DECLARE @EmpID					INT					DECLARE @EmpCode				VARCHAR(50)
	DECLARE @ProductID				INT					DECLARE @ProductCode			VARCHAR(50)
	
	DECLARE @TransCount				INT					DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	@DescriptionEn	= DescriptionEn	, 
			@DescriptionAr	= DescriptionAr	, 
			@TransStatus	= Status		,
			@ImportType		= ImportType
		FROM  DevImport
	WHERE ID	= @ID
	
	IF @TransStatus = 'Created'
	BEGIN
		
		--### Customers
		IF @ImportType = 'Customers'
		BEGIN
			DELETE FROM DevImportCustomers
				WHERE ImportID = @ID
		END

		--### Vendor
		ELSE IF @ImportType = 'Vendors'
		BEGIN
			DELETE FROM DevImportVendors
				WHERE ImportID = @ID
		END

		--### Products
		ELSE IF @ImportType = 'Products'
		BEGIN
			DELETE FROM DevImportProducts
				WHERE ImportID = @ID
		END

		---##Employees
		ELSE IF @ImportType = 'Employees'
		BEGIN
			DELETE FROM DevImportEmployee
				WHERE ImportID = @ID
		END

		ELSE IF @ImportType = 'Users'
		BEGIN
			DELETE FROM DevImportUsers
				WHERE ImportID = @ID
		END
		ELSE IF @ImportType = 'Service schedules'
		BEGIN

			DELETE FROM DevImportServiceEquipmentSchedules
				WHERE ImportID = @ID
		END
		ELSE IF @ImportType = 'Subscriptions'
		BEGIN
			
			DELETE FROM DevImportSubscriptionDeviceDetailsAddition
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionDeviceAdditions
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionDeviceDetails
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionDevices
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionServices
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionContractBOQ
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptions
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionContracts
				WHERE ImportID = @ID
			
		END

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

END


-- SQL_STORED_PROCEDURE DevImport_Reject
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
create PROCEDURE [dbo].[DevImport_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ImportType				Varchar(50)			DECLARE @TransStatus			VARCHAR(50)

	DECLARE	@DescriptionEn			VARCHAR(250)		DECLARE	@DescriptionAr			VARCHAR(250)
	
	DECLARE @CustID					INT					DECLARE @CustCode				VARCHAR(50)
	DECLARE @VendID					INT					DECLARE @VendCode				VARCHAR(50)
	DECLARE @EmpID					INT					DECLARE @EmpCode				VARCHAR(50)
	DECLARE @ProductID				INT					DECLARE @ProductCode			VARCHAR(50)
	
	DECLARE @TransCount				INT					DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	@DescriptionEn	= DescriptionEn	, 
			@DescriptionAr	= DescriptionAr	, 
			@TransStatus	= Status		,
			@ImportType		= ImportType
		FROM  DevImport
	WHERE ID	= @ID
	
	IF @TransStatus = 'Created'
	BEGIN
		
		--### Customers
		IF @ImportType = 'Customers'
		BEGIN
			DELETE FROM DevImportCustomers
				WHERE ImportID = @ID
		END

		--### Vendor
		ELSE IF @ImportType = 'Vendors'
		BEGIN
			DELETE FROM DevImportVendors
				WHERE ImportID = @ID
		END

		--### Products
		ELSE IF @ImportType = 'Products'
		BEGIN
			DELETE FROM DevImportProducts
				WHERE ImportID = @ID
		END

		---##Employees
		ELSE IF @ImportType = 'Employees'
		BEGIN
			DELETE FROM DevImportEmployee
				WHERE ImportID = @ID
		END

		ELSE IF @ImportType = 'Users'
		BEGIN
			DELETE FROM DevImportUsers
				WHERE ImportID = @ID
		END

		ELSE IF @ImportType = 'Subscriptions'
		BEGIN
			
			DELETE FROM DevImportSubscriptionDeviceDetailsAddition
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionDeviceAdditions
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionDeviceDetails
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionDevices
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionServices
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionContractBOQ
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptions
				WHERE ImportID = @ID

			DELETE FROM DevImportSubscriptionContracts
				WHERE ImportID = @ID
			
		END


		update DevImport
			SET Status ='Rejected'
		WHERE ID	= @ID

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

END


-- SQL_STORED_PROCEDURE DevImportServiceSchedules_FinalApprove
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevImportServiceSchedules_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ImportType				Varchar(50)			DECLARE @TransStatus			VARCHAR(50)

	DECLARE	@DescriptionEn			VARCHAR(250)		DECLARE	@DescriptionAr			VARCHAR(250)
	
	DECLARE @CustID					INT					DECLARE @CustCode				VARCHAR(50)
	DECLARE @VendID					INT					DECLARE @VendCode				VARCHAR(50)
	DECLARE @EmpID					INT					DECLARE @EmpCode				VARCHAR(50)
	DECLARE @ProductID				INT					DECLARE @ProductCode			VARCHAR(50)
	
	DECLARE @TransCount				INT					DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	@DescriptionEn	= DescriptionEn	, 
			@DescriptionAr	= DescriptionAr	, 
			@TransStatus	= Status		,
			@ImportType		= ImportType
		FROM DevImport
	WHERE ID	= @ID
	
	IF @TransStatus = 'Created'
	BEGIN
		
		IF @ImportType = 'Service schedules'
		BEGIN
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM DevImportServiceEquipmentSchedules 
			WHERE ImportID = @ID 
			 
			 IF ISNULL(@TransCount , 0) = 0
			 BEGIN

				SET @ErrorMessage = 'Ther is no Transaction'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Ther is no Transaction'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			 END

			 SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM DevImportServiceEquipmentSchedules 
			WHERE ImportID		= @ID 
			  AND ValidateCheck	= 0
			 
			 IF ISNULL(@TransCount , 0 ) > 0
			 BEGIN

				SET @ErrorMessage = 'Ther is Error in Transaction'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Ther is Error in Transaction'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			 END

			 INSERT INTO ServiceEquipmentSchedule
                (	CompanyID						, EquipmentID						, FAID				, ServiceTemplateID						, 
					ServiceCheckListTemplateID		, DescriptionEn						, DescriptionAr		, 
					OdometerTypeID					, CheckEveryOdometerValue			, LastOdometerValue	, 
					NextOdometerValue				, PeriodTypeID						, NextServiceDate	, CheckEveryPeriodValue					, 
					LastServiceDate					, DevImportTransID					, DevImportID		,
					Note
				)
			SELECT	@CompanyID						, EquipmentID						, FAID				, ServiceTemplateID						, 
					ServiceCheckListTemplateID		, DescriptionEn						, DescriptionAr		, 
					OdometerTypeID					, ISNULL(CheckEveryOdometerValue	, 0)				, ISNULL(LastOdometerValue ,0 )			, 
					ISNULL(NextOdometerValue ,0)	, PeriodTypeID						, NextServiceDate	,  ISNULL(CheckEveryPeriodValue , 0)	, 
					LastServiceDate					, ID								, @ID				,
					Note
				FROM DevImportServiceEquipmentSchedules
			WHERE ImportID = @ID 
				
		END
		
		UPDATE DevImport
			SET Status = 'Published'
		WHERE ID = @ID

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

END


-- SQL_STORED_PROCEDURE DevImportServiceSchedules_ImportXLS
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevImportServiceSchedules_ImportXLS]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ImportType				Varchar(50)			DECLARE @TransStatus			VARCHAR(50)

	DECLARE	@DescriptionEn			VARCHAR(250)		DECLARE	@DescriptionAr			VARCHAR(250)
	
	DECLARE @CustID					INT					DECLARE @CustCode				VARCHAR(50)
	DECLARE @VendID					INT					DECLARE @VendCode				VARCHAR(50)
	DECLARE @EmpID					INT					DECLARE @EmpCode				VARCHAR(50)
	DECLARE @ProductID				INT					DECLARE @ProductCode			VARCHAR(50)
	
	DECLARE @TransCount				INT					DECLARE	@ErrorMessage			VARCHAR(255)
	
	SELECT	@DescriptionEn	= DescriptionEn	, 
			@DescriptionAr	= DescriptionAr	, 
			@TransStatus	= Status		,
			@ImportType		= ImportType
		FROM DevImport
	WHERE ID	= @ID
	
	IF @TransStatus = 'Created'
	BEGIN
		
		IF @ImportType = 'Service schedules'
		BEGIN
			
			UPDATE DevImportServiceEquipmentSchedules
				SET CompanyID		= @CompanyID	,
					ValidateCheck	= 1				,
					ValidateNote	= ''
			WHERE ImportID	= @ID

			SELECT	ImportID								ImportID									,
					ID										TransID										,
					EquipmentCode							EquipmentCode								,
					EquipmentID								EquipmentID									,
					ServiceCheckListTemplateDescriptionEn	ServiceCheckListTemplateDescriptionEn		,
					ServiceCheckListTemplateID				ServiceCheckListTemplateID					,
					FAID									FAID										,
					ServiceTemplateID						ServiceTemplateID							,
					PeriodTypeID							PeriodTypeID								,
					ValidateCheck							ValidateCheck								,	
					ValidateNote							ValidateNote
				INTO #ImportServiceEquipmentSchedules
				FROM DevImportServiceEquipmentSchedules
			WHERE ImportID = @ID  

			SELECT T.ID
				FROM #ImportServiceEquipmentSchedules	ES
					INNER JOIN ServiceCheckListTemplates T ON T.DescriptionEn = ES.ServiceCheckListTemplateDescriptionEn
			
			UPDATE ES
				SET ES.EquipmentID = E.ID
				FROM #ImportServiceEquipmentSchedules	ES
					INNER JOIN ServiceEquipments E ON E.Code = ES.EquipmentCode
			WHERE ES.ImportID		= @ID
			  AND ES.EquipmentID	IS NULL 

			UPDATE ES
				SET ES.EquipmentCode = E.Code
				FROM #ImportServiceEquipmentSchedules	ES
					INNER JOIN ServiceEquipments E ON E.ID = ES.EquipmentID
			WHERE ES.ImportID	= @ID
			  AND EquipmentCode	IS NULL 

			
			UPDATE ES
				SET ES.ServiceCheckListTemplateID = T.ID
				FROM #ImportServiceEquipmentSchedules	ES
					INNER JOIN ServiceCheckListTemplates T ON T.DescriptionEn = ES.ServiceCheckListTemplateDescriptionEn
			WHERE ES.ImportID					= @ID
			  AND ES.ServiceCheckListTemplateID	IS NULL 


			UPDATE #ImportServiceEquipmentSchedules
				SET ValidateCheck	= 0																	,
					ValidateNote	= ValidateNote	+ 'Equipment is not defined' + CHAR(13) + CHAR(10)
			WHERE ImportID		= @ID 
			  AND EquipmentID	IS NULL

			UPDATE #ImportServiceEquipmentSchedules
				SET ValidateCheck	= 0																	,
					ValidateNote	= ValidateNote	+ 'Service Check List Template is not defined' + CHAR(13) + CHAR(10)
			WHERE ImportID						= @ID 
			  AND ServiceCheckListTemplateID	IS NULL

			UPDATE #ImportServiceEquipmentSchedules
				SET ValidateCheck	= 0																	,
					ValidateNote	= ValidateNote	+ 'Equipment is not defined' + CHAR(13) + CHAR(10)
			WHERE ImportID		= @ID 
			  AND NOT EXISTS (SELECT 1 FROM ServiceEquipments E WHERE E.ID = #ImportServiceEquipmentSchedules.EquipmentID)

			UPDATE T1
				SET ValidateCheck	= 0																	,
					ValidateNote	= ValidateNote	+ 'Ther is Diblicate In Period Type And CheckList Template IS Equipment' + CHAR(13) + CHAR(10)
				FROM #ImportServiceEquipmentSchedules T1
			WHERE ImportID	= @ID 
			  AND EXISTS ( SELECT 1 
							FROM #ImportServiceEquipmentSchedules T2 
								WHERE T2.EquipmentID				= T1.EquipmentID
								  AND T2.PeriodTypeID				= T1.PeriodTypeID
								  AND T2.ServiceCheckListTemplateID	= T1.ServiceCheckListTemplateID
								  AND T2.TransID					<> T1.TransID
						)

			UPDATE IES
				SET IES.EquipmentID					= Temp.EquipmentID					,
					IES.EquipmentCode				= Temp.EquipmentCode				,
					IES.ServiceCheckListTemplateID	= Temp.ServiceCheckListTemplateID	,
					IES.ValidateCheck				= Temp.ValidateCheck				,
					IES.ValidateNote				= Temp.ValidateNote
				FROM DevImportServiceEquipmentSchedules	IES
					INNER JOIN #ImportServiceEquipmentSchedules Temp ON IES.ID = Temp.TransID
			WHERE IES.ImportID	= @ID 

		END
	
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

END


-- SQL_STORED_PROCEDURE DevImportSubacriptions_FinalApprove

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevImportSubacriptions_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ImportType							VARCHAR(50)			DECLARE @TransStatus								VARCHAR(50)

	DECLARE	@DescriptionEn						VARCHAR(250)		DECLARE	@DescriptionAr								VARCHAR(250)

	DECLARE @SubscriptionContractID				INT					DECLARE @ContractCode								VARCHAR(50)
	DECLARE @SubscriptionID						INT					DECLARE @SubscriptionDeviceID						INT
	DECLARE @SubscriptionDeviceDetailsID		INT

	DECLARE @ContractID_Trans					INT					DECLARE @ContractSeqID								INT	
	DECLARE @ContractCode_Trans					VARCHAR(50)			DECLARE @TransDate									DATE

	DECLARE @CustID								INT					DECLARE @CustCode									VARCHAR(50)
	DECLARE @OriginalCustID						INT					DECLARE @OriginalContractID							INT
	DECLARE @SubID_Trans						INT					DECLARE @OriginalCustCode							VARCHAR(50)
	DECLARE @OriginalSubscriptionID				INT					DECLARE @OriginalDeviceID							INT
	DECLARE @OriginalDeviceDetailsID			INT

	DECLARE @DeviceID_Trans						INT
	DECLARE @AccID_Trans						INT
	DEClARE @MachineNumber						INT

	DECLARE @SubscriptionServiceVisitGroupID	INT					DECLARE @SubscriptionServiceAlertVisitGroupID		INT

	DECLARE @TransCount_Contract				INT					DECLARE @TransCount_BOQ								INT
	DECLARE @TransCount_Sub						INT					DECLARE @TransCount_Service							INT
	DECLARE @TransCount_Device					INT					DECLARE @TransCount_Acc								INT
	DECLARE @TransCount_DevAdd					INT					DECLARE @TransCount_AccAdd							INT

	DECLARE @TransCount							INT					DECLARE	@ErrorMessage								VARCHAR(255)

	SELECT	@DescriptionEn	= DescriptionEn	,
			@DescriptionAr	= DescriptionAr	,
			@TransStatus	= Status		,
			@ImportType		= ImportType
		FROM DevImport
	WHERE ID = @ID

	IF @TransStatus = 'Created'	
	BEGIN

		IF @ImportType = 'Subscriptions'
		BEGIN
		
			SET @TransCount_Contract = 0

			SELECT @TransCount_Contract = COUNT(ID)
				FROM DevImportSubscriptionContracts
			WHERE ImportID = @ID

			-- ### ### Contracts ### ### START
			IF ISNULL(@TransCount_Contract, 0) > 0
			BEGIN
				
				UPDATE DSC
					SET DSC.CustID = CT.ID
				FROM DevImportSubscriptionContracts DSC
						LEFT JOIN CustTable CT ON CT.ID = DSC.CustID OR CT.Code = DSC.CustCode
				WHERE ImportID		= @ID
				  AND DSC.CustID	IS NULL

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM DevImportSubscriptionContracts
				WHERE ImportID = @ID
				  AND ((CustID					IS NULL
							AND CustCode		IS NULL)
						OR ContractTypeID		IS NULL
						OR PackageTypeID		IS NULL
						OR PeriodTypeID			IS NULL
						--OR ISNULL(Qty, 0)		<= 0
						OR StartDate			IS NULL
						OR ActualStartDate		IS NULL 
						OR CurrencyID			IS NULL)
			
				IF ISNULL(@TransCount, 0) > 0
				BEGIN
					
					SET @ErrorMessage = 'Must be fill in Contracts (CustID or CustCode , ContractTypeID, PackageTypeID, PeriodTypeID, Qty, StartDate, ActualStartDate, CurrencyID) '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Must be fill in Contracts (CustID or CustCode , ContractTypeID, PackageTypeID, PeriodTypeID, Qty, StartDate, ActualStartDate , CurrencyID) '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT	DSC.ID											TransID							, ISNULL(DSC.CompanyID, @CompanyID)				CompanyID				, 
						@ID												ImportID						, ContractID									ContractID				, 
						ISNULL(DSC.ContractCode, '****')				ContractCode					, ISNULL(ContractDate , GETDATE())				ContractDate			, 
						ISNULL(ContractStatusID,'Created')				ContractStatusID				, CustID										CustID					,
						CT.ID											OriginalCustID					, CustCode										CustCode				,
						CT.Code											OriginalCustCode				, ISNULL(DSC.LegalName, CT.LegalName)			LegalName				, 
						ISNULL(DSC.DescriptionEn, CT.DescriptionEn)		DescriptionEn					, ISNULL(DSC.DescriptionAr, CT.DescriptionAr)	DescriptionAr			,
						CT.InvoiceCustID								InvoiceCustID					, DSC.ContractTypeID							ContractTypeID			, 
						DSC.PackageTypeID								PackageTypeID					, DSC.PeriodTypeID								PeriodTypeID			, 
						DSC.PlanTypeID									PlanTypeID						, ISNULL(DSC.PlanTypeValue, 0)					PlanTypeValue			, 
						ISNULL(DSC.Qty, 0)								Qty								, ISNULL(DSC.AdditionQty, 0)					AdditionQty				, 
						ISNULL(DSC.CanceledQty, 0)						CanceledQty						, 
						ISNULL(DSC.Qty, 0) +ISNULL(DSC.AdditionQty, 0) - ISNULL(DSC.CanceledQty, 0)														NetQty					, 
						DSC.CurrencyID									CurrencyID						, 
						DSC.StartDate									StartDate						, DSC.EndDate									EndDate					, 
						DSC.ActualStartDate								ActualStartDate					, DSC.ActualEndDate								ActualEndDate			, 
						CT.TaxGroupID									CustTaxGroupID					,
						CT.CustPostingProfileID							CustPostingProfileID			, 
						DSC.DiscountTypeID								DiscountTypeID					, ISNULL(DSC.DiscountPercentage, 0)				DiscountPercentage		, 
						DSC.DiscountEndDate								DiscountEndDate					, DSC.SalesDivisionID							SalesDivisionID			, 
						DSC.SalesManID									SalesManID						, ISNULL(DSC.DemoFlag	, 0)					DemoFlag				, 
						ISNULL(DSC.ISPContract, 0)						ISPContract						, DSC.ValidDemoDate								ValidDemoDate			, 
						DSC.LastCalculationDate							LastCalculationDate				, ISNULL(DSC.ValidationSimCardFlag, 0)			ValidationSimCardFlag	, 
						ISNULL(DSC.TempDeInstallDiscountPercentage, 0)	TempDeInstallDiscountPercentage	, NULL											OriginalContractID
					INTO #SubscriptionContracts
					FROM DevImportSubscriptionContracts DSC
						LEFT JOIN CustTable CT ON CT.ID = DSC.CustID OR CT.Code = DSC.CustCode
				WHERE ImportID = @ID

				SELECT @ContractSeqID = ContractSeqID 
					FROM SubscriptionParameters
				WHERE ID = 1
			
				IF 	@ContractSeqID IS NULL
				BEGIN
					
					SET @ErrorMessage = 'Subscription Contract Sequence Is Not Defined In Subscription Parameter'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'تسلسل رقم عقد الاشتراك غير معرف فى متغيرات الأشتراكات' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @TransDate	= GETDATE()

				DECLARE DevImportSubscriptionContracts CURSOR FOR
					SELECT TransID , ContractCode , CustID	, CustCode	, OriginalCustID , OriginalCustCode
						FROM #SubscriptionContracts
							WHERE ImportID = @ID

				OPEN DevImportSubscriptionContracts
		
				FETCH NEXT FROM DevImportSubscriptionContracts INTO @ContractID_Trans , @ContractCode_Trans , @CustID , @CustCode , @OriginalCustID , @OriginalCustCode

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @SubscriptionContractID		= NULL
					SET @ContractCode				= NULL

					IF @OriginalCustID IS NULL AND @OriginalCustCode IS NULL
					BEGIN
				
						SET @ErrorMessage = ' There not exist Customer Number : ' + CONVERT(VARCHAR(50), @CustCode)
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' لا يوجد عميل رقمه ؛  ' + CONVERT(VARCHAR(50), @CustCode)

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
				
					IF @ContractCode_Trans = '****'
					BEGIN

						EXECUTE SysSequences_GenerateSequence	@ContractSeqID				,
																@CompanyID					, @TransDate			, 
																@ContractCode_Trans OUTPUT	, @ErrorMessage OUTPUT	, 1 
						IF @ErrorMessage <> 'OK'
						BEGIN

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

					INSERT INTO SubscriptionContracts
						(	CompanyID			, Code					, ContractDate			, ContractStatusID		, 
							CustID				, CustCode				, LegalName				, 
							DescriptionEn		, DescriptionAr			, InvoiceCustID			, 
							ContractTypeID		, PackageTypeID			, PeriodTypeID			, PlanTypeID			, PlanTypeValue			, 
							Qty					, AdditionQty			, CanceledQty			, NetQty				, 
							CurrencyID			, StartDate				, EndDate				, ActualStartDate		, ActualEndDate			,
							DiscountTypeID		, DiscountPercentage	, DiscountEndDate		, TempDeInstallDiscountPercentage				,
							SalesDivisionID		, SalesManID			, DemoFlag				, ISPContract			, 
							ValidDemoDate		, ApproveBelowBudget	, LastCalculationDate	, TaxGroupID			, CustPostingProfileID	, 
							SalesQuotationID	, ContractWizardID		, ContractWizardTransID	, ValidationSimCardFlag	, TrainingID			, 
							CreatedUser			, CreatedDate			, PostedUser			, PostedDate			, Note					)
					SELECT	CompanyID			, @ContractCode_Trans	, ContractDate			, ContractStatusID		, 
							CustID				, CustCode				, LegalName				, 
							DescriptionEn		, DescriptionAr			, InvoiceCustID			, 
							ContractTypeID		, PackageTypeID			, PeriodTypeID			, PlanTypeID			, PlanTypeValue			, 
							Qty					, AdditionQty			, CanceledQty			, NetQty				, 
							CurrencyID			, StartDate				, EndDate				, ActualStartDate		, ActualEndDate			,
							DiscountTypeID		, DiscountPercentage	, DiscountEndDate		, TempDeInstallDiscountPercentage				,
							SalesDivisionID		, SalesManID			, DemoFlag				, ISPContract			, 
							ValidDemoDate		, 0						, LastCalculationDate	, CustTaxGroupID		, CustPostingProfileID	, 
							NULL				, NULL					, NULL					, ValidationSimCardFlag	, NULL					, 
							@UserID				, GETDATE()				, NULL					, NULL					, NULL
						FROM #SubscriptionContracts
					WHERE ImportID	= @ID
					  AND TransID	= @ContractID_Trans

					SET @SubscriptionContractID = SCOPE_IDENTITY()

					IF @SubscriptionContractID IS NULL
					BEGIN

						SET @ErrorMessage = ' Subscription Contract is not genereate '
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' لم يتم انشاء عقد إشتراك '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE DevImportSubscriptionContracts
						SET ContractCode		= @ContractCode_Trans		,
							OriginalContractID	= @SubscriptionContractID
					WHERE ID = @ContractID_Trans

					FETCH NEXT FROM DevImportSubscriptionContracts INTO @ContractID_Trans , @ContractCode_Trans , @CustID , @CustCode , @OriginalCustID , @OriginalCustCode
	
				END
				CLOSE DevImportSubscriptionContracts
				DEALLOCATE DevImportSubscriptionContracts
			END
			-- ### ### Contracts ### ### END

			-- ### ### BOQ ### ### START
			SET @TransCount_BOQ = 0

			SELECT @TransCount_BOQ = COUNT(ID)
				FROM DevImportSubscriptionContractBOQ
			WHERE ImportID = @ID

			IF ISNULL(@TransCount_BOQ, 0) > 0
			BEGIN
			
				SELECT CONVERT(INT,NULL) TransID , * 
					INTO #SubscriptionContractBOQ
					FROM DevImportSubscriptionContractBOQ
				WHERE 1 = 2

				IF ISNULL(@TransCount_Contract, 0)	> 0
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionContractBOQ
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NULL
							AND ContractCode			IS NULL)
							OR ContractTypeID			IS NULL
							OR PackageTypeID			IS NULL
							OR PeriodTypeID				IS NULL
							OR (ProductID				IS NULL
								AND ProductTemplateID	IS NULL)
							OR CurrencyID				IS NULL)
			
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = ' Must be fill in BOQ (ProductTemplateID or ProductID , ContractID, ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Must be fill in BOQ (ProductTemplateID or ProductID , ContractID, ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					INSERT INTO #SubscriptionContractBOQ
						(	TransID							, CompanyID											, ImportID			, 
							OriginalContractID				, ContractID										, ContractCode		, 
							ProductTemplateID				, ProductID											, 
							DescriptionEn																							, 
							DescriptionAr																							, 
							ContractTypeID					, PackageTypeID										, PeriodTypeID		, 
							ProductClassificationID																					, 
							ProductGroupID																							, 
							ProductCategoryID																						, 
							UOMID																				, 
							Qty								, AllocatedQty										, 
							RemainingQty																		, 
							AmountPerUnit					, TotalAmount										, CurrencyID		,
							WarrantyMonthPeriod				)
					SELECT	BOQ.ID							, ISNULL(BOQ.CompanyID, @CompanyID)					, @ID				, 
							DSC.OriginalContractID			, BOQ.ContractID									, BOQ.ContractCode	,
							BOQ.ProductTemplateID			, BOQ.ProductID										, 
							IIF(BOQ.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)								, 
							IIF(BOQ.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)								, 
							BOQ.ContractTypeID				, BOQ.PackageTypeID									, BOQ.PeriodTypeID	, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.ProductClassificationID , InvPT.ProductClassificationID )			, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.ProductGroupID , InvPT.ProductGroupID)								, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.ProductCategoryID , InvPT.ProductCategoryID)						, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.UOMID , InvPT.UOMID )							, 
							ISNULL(BOQ.Qty, 0)				, ISNULL(BOQ.AllocatedQty, 0)						, 
							ISNULL(BOQ.Qty, 0) - ISNULL(BOQ.AllocatedQty, 0)									, 
							ISNULL(BOQ.AmountPerUnit, 0)	, ISNULL(BOQ.AmountPerUnit, 0) * ISNULL(BOQ.Qty, 1)	, BOQ.CurrencyID	,
							ISNULL(BOQ.WarrantyMonthPeriod, 0)
						FROM DevImportSubscriptionContractBOQ BOQ
								INNER JOIN DevImportSubscriptionContracts	DSC		ON ISNULL(DSC.ContractID, -1)		= ISNULL(BOQ.ContractID, -1)
																					OR ISNULL(DSC.ContractCode, '-')	= ISNULL(BOQ.ContractCode, '-')
								LEFT JOIN InvProducts						InvP	ON InvP.ID							= BOQ.ProductID
								LEFT JOIN InvProductTemplates				InvPT	ON InvPT.ID							= BOQ.ProductTemplateID
					WHERE BOQ.ImportID = @ID

				END
				ELSE
				BEGIN
				
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionContractBOQ
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NULL
							AND ContractCode			IS NULL
							AND OriginalContractID		IS NULL)
							OR ContractTypeID			IS NULL
							OR PackageTypeID			IS NULL
							OR PeriodTypeID				IS NULL
							OR (ProductID				IS NULL 
								AND ProductTemplateID	IS NULL)
							OR CurrencyID				IS NULL)

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = ' Must be fill in BOQ (ProductTemplateID or ProductID , (ContractID , OriginalContractID or ContractCode) , '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Must be fill in BOQ (ProductTemplateID or ProductID , (ContractID , OriginalContractID or ContractCode) , '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionContractBOQ BOQ
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NOT NULL
								AND OriginalContractID	IS NOT NULL
									AND ContractID		<> OriginalContractID)
							OR (ContractID				IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE BOQ.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE BOQ.OriginalContractID = SC.ID))
							OR (ContractID				IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE BOQ.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE BOQ.OriginalContractID = SC.ID))
							OR (ContractCode			IS NOT NULL
									AND NOT EXISTS		(SELECT Code FROM SubscriptionContracts SC WHERE BOQ.ContractCode = SC.Code)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract - BOQ'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract - BOQ'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE BOQ
						SET OriginalContractID	= ContractID	,
							ContractCode		= (SELECT Code FROM SubscriptionContracts SC WHERE BOQ.ContractID = SC.ID)
						FROM DevImportSubscriptionContractBOQ BOQ
					WHERE ImportID = @ID
					  AND ContractID IS NOT NULL
					  AND ( ContractCode			IS NULL
							OR OriginalContractID	IS NULL)

					UPDATE BOQ
						SET ContractID		= OriginalContractID	,
							ContractCode	= (SELECT Code FROM SubscriptionContracts SC WHERE BOQ.OriginalContractID = SC.ID)
						FROM DevImportSubscriptionContractBOQ BOQ
					WHERE ImportID = @ID
					  AND OriginalContractID IS NOT NULL
					   AND ( ContractCode	IS NULL
							OR ContractID	IS NULL)

					UPDATE BOQ
						SET ContractID			= (SELECT ID FROM SubscriptionContracts SC WHERE BOQ.ContractCode = SC.Code)	,
							OriginalContractID	= (SELECT ID FROM SubscriptionContracts SC WHERE BOQ.ContractCode = SC.Code)
						FROM DevImportSubscriptionContractBOQ BOQ
					WHERE ImportID = @ID
					  AND ContractCode IS NOT NULL
					   AND ( ContractID				IS NULL
							OR OriginalContractID	IS NULL)

					INSERT INTO #SubscriptionContractBOQ
						(	TransID							, CompanyID											, ImportID			, 
							OriginalContractID				, ContractID										, ContractCode		, 
							ProductTemplateID				, ProductID											, 
							DescriptionEn																							, 
							DescriptionAr																							, 
							ContractTypeID					, PackageTypeID										, PeriodTypeID		, 
							ProductClassificationID																					, 
							ProductGroupID																							, 
							ProductCategoryID																						, 
							UOMID																				, 
							Qty								, AllocatedQty										, 
							RemainingQty																		, 
							AmountPerUnit					, TotalAmount										, CurrencyID		,
							WarrantyMonthPeriod
						)
					SELECT	BOQ.ID							, ISNULL(BOQ.CompanyID, @CompanyID)					, @ID				, 
							BOQ.OriginalContractID			, BOQ.ContractID									, BOQ.ContractCode	,
							BOQ.ProductTemplateID			, BOQ.ProductID										, 
							IIF(BOQ.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)								, 
							IIF(BOQ.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)								, 
							BOQ.ContractTypeID				, BOQ.PackageTypeID									, BOQ.PeriodTypeID	, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.ProductClassificationID , InvPT.ProductClassificationID )			, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.ProductGroupID , InvPT.ProductGroupID)								, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.ProductCategoryID , InvPT.ProductCategoryID)						, 
							IIF(BOQ.ProductID IS NOT NULL , InvP.UOMID , InvPT.UOMID )							, 
							ISNULL(BOQ.Qty, 0)				, ISNULL(BOQ.AllocatedQty, 0)						, 
							ISNULL(BOQ.Qty, 0) - ISNULL(BOQ.AllocatedQty, 0)									, 
							ISNULL(BOQ.AmountPerUnit, 0)	, ISNULL(BOQ.AmountPerUnit, 0) * ISNULL(BOQ.Qty, 1)	, BOQ.CurrencyID	,
							ISNULL(BOQ.WarrantyMonthPeriod, 0)
						FROM DevImportSubscriptionContractBOQ BOQ
								LEFT JOIN InvProducts			InvP	ON InvP.ID	= BOQ.ProductID
								LEFT JOIN InvProductTemplates	InvPT	ON InvPT.ID	= BOQ.ProductTemplateID
					WHERE BOQ.ImportID = @ID

				END
			
				INSERT INTO SubscriptionContractBOQ
					(	CompanyID				, SubscriptionContractID	, 
						ProductTemplateID		, ProductID					, DescriptionEn		, DescriptionAr				, 
						ContractTypeID			, PackageTypeID				, PeriodTypeID		, 
						ProductClassificationID	, ProductGroupID			, ProductCategoryID	, 
						Qty						, AllocatedQty				, RemainingQty		, 
						UOMID					, AmountPerUnit				, TotalAmount		, WarrantyMonthPeriod		,
						SalesQuotationID		, SalesQuotationTransID		, ContractWizardID	, ContractWizardTransBOQID	, 
						AdditionID				, AdditionTransID			, CurrencyID		, Note						)
				SELECT	CompanyID				, OriginalContractID		, 
						ProductTemplateID		, ProductID					, DescriptionEn		, DescriptionAr				, 
						ContractTypeID			, PackageTypeID				, PeriodTypeID		, 
						ProductClassificationID	, ProductGroupID			, ProductCategoryID	, 
						Qty						, AllocatedQty				, RemainingQty		, 
						UOMID					, AmountPerUnit				, TotalAmount		, WarrantyMonthPeriod		,
						NULL					, NULL						, NULL				, NULL						, 
						NULL					, NULL						, CurrencyID		, NULL					
					FROM #SubscriptionContractBOQ
				WHERE ImportID = @ID

			END
			-- ### ### BOQ ### ### END

			-- ### ### Subscriptions ### ### START
			SET @TransCount_Sub = 0

			SELECT @TransCount_Sub = COUNT(ID)
				FROM DevImportSubscriptions
			WHERE ImportID = @ID

			IF ISNULL(@TransCount_Sub, 0) > 0
			BEGIN
			
				SELECT	CONVERT(INT,NULL)			TransID			, 
						CONVERT(INT,NULL)			CustID			, 
						CONVERT(VARCHAR(50),NULL)	CustCode		, 
						CONVERT(NVARCHAR(250),NULL) CustomerName	, 
						Sub.* 
						INTO #DevImportSubscriptions
					FROM DevImportSubscriptions Sub
				WHERE 1 = 2

				IF ISNULL(@TransCount_Contract, 0) > 0
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptions
					WHERE ImportID							= @ID
					  AND (	(ContractID						IS NULL
							AND ContractCode				IS NULL)
							OR ContractTypeID				IS NULL
							OR PackageTypeID				IS NULL
							OR PeriodTypeID					IS NULL
							OR (ProductID					IS NULL 
								AND ProductTemplateID		IS NULL)
							OR CurrencyID					IS NULL
							OR (ActualStartDate				IS NULL
								AND SubscriptionStatusID	= 'Active'))
			
					IF ISNULL(@TransCount, 0) > 0
					BEGIN

						SET @ErrorMessage = 'Must be fill in Subscription (ProductTemplateID or ProductID , ContractID, '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID , ActualStartDate) - Subscriptions'

						IF @LanguageID = 2
							SET @ErrorMessage = 'Must be fill in Subscription (ProductTemplateID or ProductID , ContractID, '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID , ActualStartDate) - Subscriptions'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptions Sub
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Sub.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Sub.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE Sub
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptions Sub
								INNER JOIN SubscriptionMachines SM ON Sub.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND Sub.PlateNumber	IS NOT NULL

					-- يجب عمل تحقق من وجود اشتراكات غير مرتبطة في عقود ليست موجودة في رفع العقود

					INSERT INTO #DevImportSubscriptions
						(	TransID								, CompanyID									, ImportID			, SubscriptionID					,
							OriginalContractID					, OriginalSubscriptionID					, ContractID		, ContractCode						, 
							ProductTemplateID					, ProductID									, 
							MachineNumber						, PlateNumber								,
							BatteryType							, BatteryStatus								, FuelType			,
							SubscriptionStatusID															, SubscriptionInstallationStatusID						,
							DescriptionEn																						, 
							DescriptionAr																						, UserAccess						, 
							ContractTypeID						, PackageTypeID								, PeriodTypeID		, LastCalculationDate				,
							Amount								, DetailsAmount								, TotalAmount											, 
							CurrencyID							, StartDate									, EndDate			, ServerName						, 
							ActualStartDate						, ActualEndDate								,
							WarrantyMonthPeriod					, WarrantyEndDate							,
							ProductClassificationID																				, 
							ProductGroupID																						, 
							ProductCategoryID					)
					SELECT	Sub.ID								, ISNULL(Sub.CompanyID, @CompanyID)			, @ID				, Sub.SubscriptionID				,
							DSC.OriginalContractID				, NULL										, Sub.ContractID	, Sub.ContractCode					,
							Sub.ProductTemplateID				, Sub.ProductID								, 
							Sub.MachineNumber					, Sub.PlateNumber							, 
							BatteryType							, BatteryStatus								, FuelType			, 
							ISNULL(SubscriptionStatusID, 'Created')											, ISNULL(SubscriptionInstallationStatusID, 'Created')	,
							IIF(Sub.ProductID IS NOT NULL		, InvP.DescriptionEn , InvPT.DescriptionEn)						, 
							IIF(Sub.ProductID IS NOT NULL		, InvP.DescriptionAr , InvPT.DescriptionAr)						, UserAccess						, 
							Sub.ContractTypeID					, 'Rent'									, Sub.PeriodTypeID	, Sub.LastCalculationDate			,
							ISNULL(Sub.Amount, 0)				, ISNULL(Sub.DetailsAmount, 0)				, ISNULL(Sub.Amount, 0) + ISNULL(Sub.DetailsAmount, 0)	, 
							Sub.CurrencyID						, Sub.StartDate								, Sub.EndDate		, Sub.ServerName					, 
							Sub.ActualStartDate					, Sub.ActualEndDate							,
							ISNULL(Sub.WarrantyMonthPeriod,0)	, Sub.WarrantyEndDate						,
							IIF(Sub.ProductID IS NOT NULL , InvP.ProductClassificationID , InvPT.ProductClassificationID )	, 
							IIF(Sub.ProductID IS NOT NULL , InvP.ProductGroupID , InvPT.ProductGroupID)						, 
							IIF(Sub.ProductID IS NOT NULL , InvP.ProductCategoryID , InvPT.ProductCategoryID)					
						FROM DevImportSubscriptions Sub
								INNER JOIN DevImportSubscriptionContracts	DSC		ON ISNULL(DSC.ContractID, -1)		= ISNULL(Sub.ContractID, -1)
																					OR ISNULL(DSC.ContractCode, '-')	= ISNULL(Sub.ContractCode, '-')
								LEFT JOIN InvProducts						InvP	ON InvP.ID							= Sub.ProductID
								LEFT JOIN InvProductTemplates				InvPT	ON InvPT.ID							= Sub.ProductTemplateID
					WHERE Sub.ImportID = @ID

				END
				ELSE
				BEGIN
				
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptions
					WHERE ImportID							= @ID
					  AND (	(ContractID						IS NULL
							AND ContractCode				IS NULL
							AND OriginalContractID			IS NULL)
							OR ContractTypeID				IS NULL
							OR PackageTypeID				IS NULL
							OR PeriodTypeID					IS NULL
							OR (ProductID					IS NULL 
								AND ProductTemplateID		IS NULL)
							OR CurrencyID					IS NULL
							OR (ActualStartDate				IS NULL
								AND SubscriptionStatusID	= 'Active'))

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = ' Must be fill (ProductTemplateID or ProductID , (ContractID , OriginalContractID or ContractCode) , '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID , ActualStartDate) - Subscriptions'
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Must be fill (ProductTemplateID or ProductID , (ContractID , OriginalContractID or ContractCode) , '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID , ActualStartDate) - Subscriptions'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptions Sub
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NOT NULL
								AND OriginalContractID	IS NOT NULL
									AND ContractID		<> OriginalContractID)
							OR (ContractID				IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE Sub.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE Sub.OriginalContractID = SC.ID))
							OR (ContractID				IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE Sub.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE Sub.OriginalContractID = SC.ID))
							OR (ContractCode			IS NOT NULL
									AND NOT EXISTS		(SELECT Code FROM SubscriptionContracts SC WHERE Sub.ContractCode = SC.Code)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptions Sub
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Sub.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Sub.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE Sub
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptions Sub
								INNER JOIN SubscriptionMachines SM ON Sub.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND Sub.PlateNumber	IS NOT NULL

					UPDATE Sub
						SET OriginalContractID	= ContractID	,
							ContractCode		= (SELECT Code FROM SubscriptionContracts SC WHERE Sub.ContractID = SC.ID)
						FROM DevImportSubscriptions Sub
					WHERE ImportID = @ID
					  AND ContractID IS NOT NULL
					  AND ( ContractCode			IS NULL
							OR OriginalContractID	IS NULL)

					UPDATE Sub
						SET ContractID		= OriginalContractID	,
							ContractCode	= (SELECT Code FROM SubscriptionContracts SC WHERE Sub.OriginalContractID = SC.ID)
						FROM DevImportSubscriptions Sub
					WHERE ImportID = @ID
					  AND OriginalContractID IS NOT NULL
					   AND ( ContractCode	IS NULL
							OR ContractID	IS NULL)

					UPDATE Sub
						SET ContractID			= (SELECT ID FROM SubscriptionContracts SC WHERE Sub.ContractCode = SC.Code)	,
							OriginalContractID	= (SELECT ID FROM SubscriptionContracts SC WHERE Sub.ContractCode = SC.Code)
						FROM DevImportSubscriptions Sub
					WHERE ImportID = @ID
					  AND ContractCode IS NOT NULL
					   AND ( ContractID				IS NULL
							OR OriginalContractID	IS NULL)

					INSERT INTO #DevImportSubscriptions
						(	TransID							, CompanyID									, ImportID			, SubscriptionID					,
							OriginalContractID				, OriginalSubscriptionID					, ContractID		, ContractCode						, 
							ProductTemplateID				, ProductID									, 
							MachineNumber					, PlateNumber								,
							BatteryType						, BatteryStatus								, FuelType			,
							SubscriptionStatusID														, SubscriptionInstallationStatusID						,
							DescriptionEn																					, 
							DescriptionAr																					, UserAccess						, 
							ContractTypeID					, PackageTypeID								, PeriodTypeID		, LastCalculationDate				,
							Amount							, DetailsAmount								, TotalAmount											, 
							CurrencyID						, StartDate									, EndDate			, ServerName						,
							ActualStartDate					, ActualEndDate								,
							WarrantyMonthPeriod				, WarrantyEndDate							,
							ProductClassificationID																			, 
							ProductGroupID																					, 
							ProductCategoryID				)
					SELECT	Sub.ID							, ISNULL(Sub.CompanyID, @CompanyID)			, @ID				, Sub.SubscriptionID				,
							Sub.OriginalContractID			, NULL										, Sub.ContractID	, Sub.ContractCode					,
							Sub.ProductTemplateID			, Sub.ProductID								, 
							Sub.MachineNumber				, Sub.PlateNumber							, 
							BatteryType						, BatteryStatus								, FuelType			,
							ISNULL(SubscriptionStatusID, 'Created')										, ISNULL(SubscriptionInstallationStatusID, 'Created')	,
							IIF(Sub.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)						, 
							IIF(Sub.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)						, UserAccess						, 
							Sub.ContractTypeID				, 'Rent'									, Sub.PeriodTypeID	, Sub.LastCalculationDate			,
							ISNULL(Sub.Amount, 0)			, ISNULL(Sub.DetailsAmount, 0)				, ISNULL(Sub.Amount, 0) + ISNULL(Sub.DetailsAmount, 0)	, 
							Sub.CurrencyID					, Sub.StartDate								, Sub.EndDate		, Sub.ServerName					,
							Sub.ActualStartDate				, Sub.ActualEndDate							,
							ISNULL(WarrantyMonthPeriod,0)	, Sub.WarrantyEndDate						,
							IIF(Sub.ProductID IS NOT NULL , InvP.ProductClassificationID , InvPT.ProductClassificationID )	, 
							IIF(Sub.ProductID IS NOT NULL , InvP.ProductGroupID , InvPT.ProductGroupID)						, 
							IIF(Sub.ProductID IS NOT NULL , InvP.ProductCategoryID , InvPT.ProductCategoryID)					
						FROM DevImportSubscriptions Sub
								LEFT JOIN InvProducts			InvP	ON InvP.ID	= Sub.ProductID
								LEFT JOIN InvProductTemplates	InvPT	ON InvPT.ID	= Sub.ProductTemplateID
					WHERE Sub.ImportID = @ID

				END

				UPDATE Sub
					SET CustID			= CT.ID				,
						CustCode		= CT.Code			,
						CustomerName	= CT.DescriptionEn
					FROM #DevImportSubscriptions Sub
							INNER JOIN SubscriptionContracts	SC	ON Sub.OriginalContractID	= SC.ID
							INNER JOIN CustTable				CT	ON CT.ID					= SC.CustID
																	OR CT.Code					= SC.CustCode
				WHERE ImportID = @ID
			
				DECLARE DevImportSubscriptions CURSOR FOR
					SELECT TransID , OriginalContractID
						FROM #DevImportSubscriptions
							WHERE ImportID = @ID

				OPEN DevImportSubscriptions
		
				FETCH NEXT FROM DevImportSubscriptions INTO @SubID_Trans , @OriginalContractID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @SubscriptionID		= NULL

					IF @OriginalContractID IS NULL
					BEGIN
				
						SET @ErrorMessage = ' Orginal Contract is not Defind - Subscription Line : ' + CONVERT(VARCHAR(50), @SubID_Trans)
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Orginal Contract is not Defind - Subscription Line : ' + CONVERT(VARCHAR(50), @SubID_Trans)

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					INSERT INTO Subscriptions
						(	CompanyID				, ContractID			, ContractCode			,
							CustID					, CustCode				, CustomerName			,
							ProductTemplateID		, ProductID				, MachineNumber			, ChassisNumber			, 
							BatteryType				, BatteryStatus			, FuelType				,
							SubscriptionStatusID	, SubscriptionInstallationStatusID				,
							DescriptionEn			, DescriptionAr			, UserAccess			,
							ContractTypeID			, PackageTypeID			, PeriodTypeID			, 
							Amount					, DetailsAmount			, TotalAmount			, CurrencyID			,
							StartDate				, EndDate				, ServerName			, 
							ActualStartDate			, ActualEndDate			, WarrantyMonthPeriod	, WarrantyEndDate		,
							ProductClassificationID	, ProductGroupID		, ProductCategoryID		,
							SalesQuotationID		, SalesQuotationTransID	, ContractWizardID		, ContractWizardTransID	,
							LastCalculationDate		, AdditionID			, AdditionTransID		, DevSubscriptionID		,
							CreatedUser				, CreatedDate			, PostedUser			, PostedDate			,
							Note					)
					SELECT	CompanyID				, OriginalContractID	, ContractCode			,
							CustID					, CustCode				, CustomerName			,
							ProductTemplateID		, ProductID				, MachineNumber			, MachineNumber			,
							BatteryType				, BatteryStatus			, FuelType				,
							SubscriptionStatusID	, SubscriptionInstallationStatusID				,
							DescriptionEn			, DescriptionAr			, UserAccess			,
							ContractTypeID			, PackageTypeID			, PeriodTypeID			,
							Amount					, DetailsAmount			, TotalAmount			, CurrencyID			,
							StartDate				, EndDate				, ServerName			,
							ActualStartDate			, ActualEndDate			, WarrantyMonthPeriod	, WarrantyEndDate		,
							ProductClassificationID	, ProductGroupID		, ProductCategoryID		, 
							NULL					, NULL					, NULL					, NULL					,
							LastCalculationDate		, NULL					, NULL					, SubscriptionID		,
							@UserID					, GETDATE()				, NULL					, NULL					,
							NULL
						FROM #DevImportSubscriptions
					WHERE ImportID	= @ID
					  AND TransID	= @SubID_Trans

					SET @SubscriptionID = SCOPE_IDENTITY()

					IF @SubscriptionID IS NULL
					BEGIN

						SET @ErrorMessage = ' Subscription is not genereate '
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' لم يتم انشاء إشتراك '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					--EXECUTE SubscriptionContracts_Create NULL , @SubscriptionID , @CompanyID , @UserID , @LanguageID

					UPDATE DevImportSubscriptions
						SET OriginalSubscriptionID	= @SubscriptionID
					WHERE ID = @SubID_Trans
			
					FETCH NEXT FROM DevImportSubscriptions INTO @SubID_Trans , @OriginalContractID
	
				END
				CLOSE DevImportSubscriptions
				DEALLOCATE DevImportSubscriptions

			END
			-- ### ### Subscriptions ### ### END

			-- ### ### Services ### ### START
			SET @TransCount_Service = 0

			SELECT @TransCount_Service = COUNT(ID)
				FROM DevImportSubscriptionServices
			WHERE ImportID = @ID

			IF ISNULL(@TransCount_Service, 0) > 0
			BEGIN
			
				SELECT	CONVERT(INT,NULL)				TransID			, 
						CONVERT(INT,NULL)				CustID			, 
						CONVERT(VARCHAR(50),NULL)		CustCode		, 
						CONVERT(NVARCHAR(250),NULL)		CustomerName	, 
						Srv.* 
					INTO #SubscriptionServices
					FROM DevImportSubscriptionServices Srv
				WHERE 1 = 2

				IF ISNULL(@TransCount_Sub, 0)	> 0
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionServices
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NULL
							AND ContractCode			IS NULL)
							OR SubscriptionID			IS NULL
							OR ContractTypeID			IS NULL
							OR PackageTypeID			IS NULL
							OR PeriodTypeID				IS NULL
							OR (ProductID				IS NULL 
								AND ProductTemplateID	IS NULL)
							OR CurrencyID				IS NULL)
			
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = ' Must be fill in Services (ProductTemplateID or ProductID , ContractID, SubscriptionID , '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Must be fill in Services (ProductTemplateID or ProductID , ContractID, SubscriptionID , '
													+ 'ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionServices Srv
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Srv.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Srv.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE Srv
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptionServices Srv
								INNER JOIN SubscriptionMachines SM ON Srv.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND Srv.PlateNumber	IS NOT NULL

					INSERT INTO #SubscriptionServices
						(	TransID							, CompanyID									, ImportID							, 
							OriginalContractID				, OriginalSubscriptionID					, 
							ContractID						, ContractCode								, SubscriptionID					, 
							ProductTemplateID				, ProductID									, 
							DescriptionEn					,
							DescriptionAr					, LastCalculationDate						,
							MachineNumber					, PlateNumber								, TransStatusID						, 
							VisitFlag						, ActiveOnNotification						, ActiveOnSms						, 
							ContractTypeID					, PackageTypeID								, PeriodTypeID						, 
							Amount							, CurrencyID								, Details							,
							ProductClassificationID			,
							ProductGroupID					,
							ProductCategoryID				)
					SELECT	Srv.ID							, ISNULL(Srv.CompanyID, @CompanyID)			, @ID								,
							Sub.OriginalContractID			, Sub.OriginalSubscriptionID				,
							Srv.ContractID					, Srv.ContractCode							, Srv.SubscriptionID				,
							Srv.ProductTemplateID			, Srv.ProductID								,
							IIF(Srv.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)										,
							IIF(Srv.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)	, Srv.LastCalculationDate			,
							Srv.MachineNumber				, Srv.PlateNumber							, ISNULL(TransStatusID, 'Created')	,
							ISNULL(Srv.VisitFlag, 0)		, ISNULL(Srv.ActiveOnNotification, 0)		, ISNULL(Srv.ActiveOnSms, 0)		,
							Srv.ContractTypeID				, Srv.PackageTypeID							, Srv.PeriodTypeID					,
							ISNULL(Srv.Amount , 0)			, Srv.CurrencyID							, Srv.Details						,
							IIF(Srv.ProductID IS NOT NULL , InvP.ProductClassificationID , InvPT.ProductClassificationID )					,
							IIF(Srv.ProductID IS NOT NULL , InvP.ProductGroupID , InvPT.ProductGroupID)										,
							IIF(Srv.ProductID IS NOT NULL , InvP.ProductCategoryID , InvPT.ProductCategoryID)
						FROM DevImportSubscriptionServices Srv
								INNER JOIN DevImportSubscriptions	Sub		ON Sub.SubscriptionID	= Srv.SubscriptionID
								LEFT JOIN InvProducts				InvP	ON InvP.ID				= Srv.ProductID
								LEFT JOIN InvProductTemplates		InvPT	ON InvPT.ID				= Srv.ProductTemplateID
					WHERE Srv.ImportID = @ID

				END
				ELSE
				BEGIN
				
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionServices
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NULL
							AND ContractCode			IS NULL
							AND OriginalContractID		IS NULL)
							OR (SubscriptionID			IS NULL
							AND OriginalSubscriptionID	IS NULL)
							OR ContractTypeID			IS NULL
							OR PackageTypeID			IS NULL
							OR PeriodTypeID				IS NULL
							OR (ProductID				IS NULL 
								AND ProductTemplateID	IS NULL)
							OR CurrencyID				IS NULL)

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = ' Must be fill in Services (ProductTemplateID or ProductID , (ContractID , OriginalContractID or ContractCode) , '
													+ '(SubscriptionID or OriginalSubscriptionID) , ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Must be fill in Services (ProductTemplateID or ProductID , (ContractID , OriginalContractID or ContractCode) , '
													+ '(SubscriptionID or OriginalSubscriptionID) , ContractTypeID, PackageTypeID, PeriodTypeID, CurrencyID) '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN
					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionServices Srv
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Srv.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE Srv.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Subscription Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE Srv
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptionServices Srv
								INNER JOIN SubscriptionMachines SM ON Srv.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND Srv.PlateNumber	IS NOT NULL

					UPDATE Srv
						SET OriginalSubscriptionID	= Sub.ID
						FROM DevImportSubscriptionServices Srv
								INNER JOIN Subscriptions Sub ON Srv.SubscriptionID		= Sub.DevSubscriptionID
															AND Sub.DevSubscriptionID	IS NOT NULL
					WHERE ImportID					= @ID
					  AND SubscriptionID			IS NOT NULL
					  --AND (SubscriptionID			IS NOT NULL
							--AND NOT EXISTS			(SELECT ID FROM Subscriptions Sub WHERE Srv.SubscriptionID = Sub.ID ))
					  AND OriginalSubscriptionID	IS NULL

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionServices Srv
					WHERE ImportID							= @ID
					  AND (	(ContractID						IS NOT NULL
								AND OriginalContractID		IS NOT NULL
									AND ContractID			<> OriginalContractID)
							OR (ContractID					IS NOT NULL
								AND ContractCode			IS NOT NULL
									AND ContractCode		<> (SELECT Code FROM SubscriptionContracts SC WHERE Srv.ContractID = SC.ID))
							OR (OriginalContractID			IS NOT NULL
								AND ContractCode			IS NOT NULL
									AND ContractCode		<> (SELECT Code FROM SubscriptionContracts SC WHERE Srv.OriginalContractID = SC.ID))
							OR (ContractID					IS NOT NULL
									AND NOT EXISTS			(SELECT ID FROM SubscriptionContracts SC WHERE Srv.ContractID = SC.ID))
							OR (OriginalContractID			IS NOT NULL
									AND NOT EXISTS			(SELECT ID FROM SubscriptionContracts SC WHERE Srv.OriginalContractID = SC.ID))
							OR (ContractCode				IS NOT NULL
									AND NOT EXISTS			(SELECT Code FROM SubscriptionContracts SC WHERE Srv.ContractCode = SC.Code))
							OR (OriginalSubscriptionID		IS NOT NULL
									AND NOT EXISTS			(SELECT ID FROM Subscriptions Sub WHERE Srv.OriginalSubscriptionID = Sub.ID)))

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist in Services (Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract) '
													+ 'OR (Subscription ID not equal Original Subscription ID or Some not exist in Subscriptions) '
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist in Services (Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract) '
													+ 'OR (Subscription ID not equal Original Subscription ID or Some not exist in Subscriptions) '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE Srv
						SET OriginalContractID	= SC.ID		,
							ContractCode		= SC.Code
						FROM DevImportSubscriptionServices Srv
								INNER JOIN SubscriptionContracts SC ON Srv.ContractID = SC.ID
					WHERE ImportID = @ID
					  AND ContractID IS NOT NULL
					  AND ( ContractCode			IS NULL
							OR OriginalContractID	IS NULL)

					UPDATE Srv
						SET ContractID		= SC.ID		,
							ContractCode	= SC.Code
						FROM DevImportSubscriptionServices Srv
								INNER JOIN SubscriptionContracts SC ON Srv.OriginalContractID = SC.ID
					WHERE ImportID = @ID
					  AND OriginalContractID IS NOT NULL
					   AND ( ContractCode	IS NULL
							OR ContractID	IS NULL)

					UPDATE Srv
						SET ContractID			= SC.ID		,
							OriginalContractID	= SC.ID
						FROM DevImportSubscriptionServices Srv
								INNER JOIN SubscriptionContracts SC ON Srv.ContractCode = SC.Code
					WHERE ImportID = @ID
					  AND ContractCode IS NOT NULL
					   AND ( ContractID				IS NULL
							OR OriginalContractID	IS NULL)

					INSERT INTO #SubscriptionServices
						(	TransID							, CompanyID									, ImportID							, 
							OriginalContractID				, OriginalSubscriptionID					, 
							ContractID						, ContractCode								, SubscriptionID					, 
							ProductTemplateID				, ProductID									, 
							DescriptionEn					, 
							DescriptionAr					, LastCalculationDate						,
							MachineNumber					, PlateNumber								, TransStatusID						, 
							VisitFlag						, ActiveOnNotification						, ActiveOnSms						, 
							ContractTypeID					, PackageTypeID								, PeriodTypeID						, 
							Amount							, CurrencyID								, Details							,
							ProductClassificationID			, 
							ProductGroupID					, 
							ProductCategoryID				)
					SELECT	Srv.ID							, ISNULL(Srv.CompanyID, @CompanyID)			, @ID								, 
							Srv.OriginalContractID			, Srv.OriginalSubscriptionID				, 
							Srv.ContractID					, Srv.ContractCode							, Srv.SubscriptionID				, 
							Srv.ProductTemplateID			, Srv.ProductID								, 
							IIF(Srv.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)										, 
							IIF(Srv.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)	, Srv.LastCalculationDate			,
							Srv.MachineNumber				, Srv.PlateNumber							, ISNULL(TransStatusID, 'Created')	, 
							ISNULL(Srv.VisitFlag, 0)		, ISNULL(Srv.ActiveOnNotification, 0)		, ISNULL(Srv.ActiveOnSms, 0)		, 
							Srv.ContractTypeID				, Srv.PackageTypeID							, Srv.PeriodTypeID					, 
							ISNULL(Srv.Amount , 0)			, Srv.CurrencyID							, Srv.Details						,
							IIF(Srv.ProductID IS NOT NULL , InvP.ProductClassificationID , InvPT.ProductClassificationID )					, 
							IIF(Srv.ProductID IS NOT NULL , InvP.ProductGroupID , InvPT.ProductGroupID)										, 
							IIF(Srv.ProductID IS NOT NULL , InvP.ProductCategoryID , InvPT.ProductCategoryID)
						FROM DevImportSubscriptionServices Srv
								LEFT JOIN InvProducts			InvP	ON InvP.ID	= Srv.ProductID
								LEFT JOIN InvProductTemplates	InvPT	ON InvPT.ID	= Srv.ProductTemplateID
					WHERE Srv.ImportID = @ID

				END
			
				UPDATE Sub
					SET CustID			= SC.CustID			,
						CustCode		= CT.Code			,
						CustomerName	= CT.DescriptionEn
					FROM #SubscriptionServices Sub
							INNER JOIN SubscriptionContracts	SC ON Sub.OriginalContractID	= SC.ID
							INNER JOIN CustTable				CT ON CT.ID						= SC.CustID
				WHERE ImportID = @ID

				SELECT  @SubscriptionServiceVisitGroupID		= SubscriptionServiceVisitGroupID		, 
						@SubscriptionServiceAlertVisitGroupID	= SubscriptionServiceAlertVisitGroupID
					FROM SubscriptionParameters
				WHERE ID = 1

				UPDATE #SubscriptionServices
					SET VisitFlag = 1
				WHERE ImportID			= @ID
				  AND ProductGroupID	IN( @SubscriptionServiceVisitGroupID, @SubscriptionServiceAlertVisitGroupID)

				INSERT INTO SubscriptionServices
					(	CompanyID				, ContractID			, SubscriptionID			, 
						VisitFlag				, ProductTemplateID		, ProductID					, DescriptionEn			, DescriptionAr			, 
						MachineNumber			, ChassisNumber			, TransStatusID				, ActiveOnNotification	, ActiveOnSms			, 
						ContractTypeID			, PackageTypeID			, PeriodTypeID				, Amount				, Details				, 
						ProductClassificationID	, ProductGroupID		, ProductCategoryID			, 
						ContractCode			, CustID				, CustCode					, CustomerName			, CurrencyID			, 
						AdditionID				, AdditionSubscriptionID, AdditionServiceID			, DevSubscriptionID		, LastCalculationDate	, 
						CreatedUser				, CreatedDate			, PostedUser				, PostedDate			, 
						Note					)
				SELECT	CompanyID				, OriginalContractID	, OriginalSubscriptionID	, 
						VisitFlag				, ProductTemplateID		, ProductID					, DescriptionEn			, DescriptionAr			, 
						MachineNumber			, MachineNumber			, TransStatusID				, ActiveOnNotification	, ActiveOnSms			, 
						ContractTypeID			, PackageTypeID			, PeriodTypeID				, Amount				, Details				, 
						ProductClassificationID	, ProductGroupID		, ProductCategoryID			, 
						ContractCode			, CustID				, CustCode					, CustomerName			, CurrencyID			, 
						NULL					, NULL					, NULL						, SubscriptionID		, LastCalculationDate	, 
						@UserID					, GETDATE()				, NULL						, NULL					, 
						NULL
					FROM #SubscriptionServices
				WHERE ImportID	= @ID

			END
			-- ### ### Services ### ### END

			-- ### ### Devices ### ### START
			SET @TransCount_Device = 0

			SELECT @TransCount_Device = COUNT(ID)
				FROM DevImportSubscriptionDevices
			WHERE ImportID = @ID

			IF ISNULL(@TransCount_Device, 0) > 0
			BEGIN

				SELECT CONVERT(INT,NULL) TransID , SD.* INTO #SubscriptionDevices
					FROM DevImportSubscriptionDevices SD
				WHERE 1 = 2

				IF ISNULL(@TransCount_Sub, 0) > 0
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices
					WHERE ImportID							= @ID
					  AND (	(ContractID						IS NULL
							AND ContractCode				IS NULL)
							OR SubscriptionID				IS NULL
							OR PackageTypeID				IS NULL
							OR PeriodTypeID					IS NULL
							OR (ProductID					IS NULL 
								AND ProductTemplateID		IS NULL)
							OR StatusID						IS NULL)
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'Must be fill in Devices (ProductTemplateID or ProductID , ContractID, '
													+ 'PackageTypeID, PeriodTypeID , StatusID)'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'Must be fill in Devices (ProductTemplateID or ProductID , ContractID, '
													+ 'PackageTypeID, PeriodTypeID , StatusID)'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices SD
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Devices Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Devices Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices SD
					WHERE ImportID				= @ID
					  AND (	(ProductSN			IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.ProductSN = PS.SN AND SD.ProductID = PS.ProductID ))
							OR (SerialID		IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.SerialID = PS.ID AND SD.ProductID = PS.ProductID)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Devices Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Devices Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices SD
					WHERE ImportID						= @ID
					  AND (	(SimNumber					IS NOT NULL
								AND  (SimProviderID		IS NULL 
										OR SimOwnerID	IS NULL)
								AND (NOT EXISTS			(SELECT ID FROM SubscriptionSimCard SM	WHERE SD.SimNumber		= SM.SimNumber 
																								  AND SD.SimProviderID	= SM.SimProviderID
																								  AND SD.SimOwnerID		= SM.SimCardOwnerID)))
							OR (SimID				IS NOT NULL
								AND  (SimProviderID		IS NULL 
										OR SimOwnerID	IS NULL)
								AND NOT EXISTS		(SELECT ID FROM SubscriptionSimCard SM	WHERE SD.SimID = SM.ID
																							  AND SD.SimProviderID	= SM.SimProviderID
																							  AND SD.SimOwnerID		= SM.SimCardOwnerID)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist (Sim Number not Exist ) OR (not same SimProviderID and SimCardOwnerID)  in Subscription Sim Card - Devices Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist (Sim Number not Exist ) OR (not same SimProviderID and SimCardOwnerID)  in Subscription Sim Card - Devices Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE SD
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN SubscriptionMachines SM ON SD.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND SD.PlateNumber	IS NOT NULL

					UPDATE SD
						SET SerialID = PS.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN InvProductSerials PS ON SD.ProductSN = PS.SN
					WHERE ImportID		= @ID
					  AND SD.ProductSN	IS NOT NULL

					UPDATE SD
						SET SimID = SM.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN SubscriptionSimCard SM ON SD.SimNumber = SM.SimNumber
					WHERE ImportID		= @ID
					  AND SD.SimNumber	IS NOT NULL

					-- يجب عمل تحقق من وجود اشتراكات غير مرتبطة في عقود ليست موجودة في رفع العقود

					INSERT INTO #SubscriptionDevices
						(	TransID							, CompanyID									, ImportID						, SubscriptionID		,
							OriginalContractID				, OriginalSubscriptionID					, ContractID					, ContractCode			, 
							ProductTemplateID				, ProductID									, ProductSN						, SerialID				,
							SimOwnerID						, SimProviderID								, SimID							, SimNumber				,
							MachineNumber					, PlateNumber								,
							DescriptionEn																, 
							DescriptionAr																, StatusID						, 
							PackageTypeID					, PeriodTypeID								, Qty							,
							Amount							, TotalAmount								, 
							StartDate						, EndDate									, InstallPlace					, AuthorizationNumber	,
							DeviceID						)
					SELECT	SD.ID							, ISNULL(SD.CompanyID, @CompanyID)			, @ID							, SD.SubscriptionID		,
							Sub.OriginalContractID			, Sub.OriginalSubscriptionID				, Sub.ContractID				, Sub.ContractCode		,
							SD.ProductTemplateID			, SD.ProductID								, SD.ProductSN					, SD.SerialID			,
							SD.SimOwnerID					, SD.SimProviderID							, SD.SimID						, SD.SimNumber			,
							SD.MachineNumber				, SD.PlateNumber							, 
							IIF(SD.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)	, 
							IIF(SD.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)	, ISNULL(SD.StatusID,'Created')	,
							SD.PackageTypeID				, SD.PeriodTypeID							, ISNULL(SD.Qty, 0)				,
							ISNULL(SD.Amount, 0)			, ISNULL(SD.Amount, 0) * ISNULL(SD.Qty, 1)	, 
							SD.StartDate					, SD.EndDate								, SD.InstallPlace				, AuthorizationNumber	,
							DeviceID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN DevImportSubscriptions		Sub		ON Sub.SubscriptionID	= SD.SubscriptionID 
								LEFT JOIN InvProducts					InvP	ON InvP.ID				= SD.ProductID
								LEFT JOIN InvProductTemplates			InvPT	ON InvPT.ID				= SD.ProductTemplateID
					WHERE SD.ImportID = @ID

				END
				ELSE
				BEGIN
				
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NULL
							AND ContractCode			IS NULL
							AND OriginalContractID		IS NULL)
							OR (SubscriptionID			IS NULL
							AND OriginalSubscriptionID	IS NULL)
							OR PackageTypeID			IS NULL
							OR PeriodTypeID				IS NULL
							OR (ProductID				IS NULL 
								AND ProductTemplateID	IS NULL)
							OR StatusID					IS NULL)

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'Must be fill in Devices (ProductTemplateID or ProductID , ContractID, '
													+ 'OriginalContractID , PackageTypeID, PeriodTypeID , StatusID)'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'Must be fill in Devices (ProductTemplateID or ProductID , ContractID, '
													+ 'OriginalContractID , PackageTypeID, PeriodTypeID , StatusID)'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE SD
						SET OriginalSubscriptionID	= Sub.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN Subscriptions Sub ON SD.SubscriptionID		= Sub.DevSubscriptionID
															AND Sub.DevSubscriptionID	IS NOT NULL
					WHERE ImportID					= @ID
					  AND SD.SubscriptionID			IS NOT NULL
					  --AND (SD.SubscriptionID		IS NOT NULL
							--AND NOT EXISTS			(SELECT ID FROM Subscriptions Sub_New WHERE SD.SubscriptionID = Sub.ID ))
					  AND OriginalSubscriptionID	IS NULL

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices SD
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NOT NULL
								AND OriginalContractID	IS NOT NULL
									AND ContractID		<> OriginalContractID)
							OR (ContractID				IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE SD.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE SD.OriginalContractID = SC.ID))
							OR (ContractID				IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE SD.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE SD.OriginalContractID = SC.ID))
							OR (ContractCode			IS NOT NULL
									AND NOT EXISTS		(SELECT Code FROM SubscriptionContracts SC WHERE SD.ContractCode = SC.Code))
							OR (OriginalSubscriptionID	IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM Subscriptions Sub WHERE SD.OriginalSubscriptionID = Sub.ID)))

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist in Devices (Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract) '
													+ 'OR (Subscription ID not equal Original Subscription ID or Some not exist in Subscriptions) '
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist in Devices (Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract) '
													+ 'OR (Subscription ID not equal Original Subscription ID or Some not exist in Subscriptions) '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices SD
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Devices Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Devices Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices SD
					WHERE ImportID					= @ID
					  AND (	(ProductSN			IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.ProductSN = PS.SN AND SD.ProductID = PS.ProductID ))
							OR (SerialID		IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.SerialID = PS.ID AND SD.ProductID = PS.ProductID)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Devices Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Devices Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDevices SD
					WHERE ImportID						= @ID
					  AND (	(SimNumber					IS NOT NULL
								AND  (SimProviderID		IS NULL 
										OR SimOwnerID	IS NULL)
								AND (NOT EXISTS			(SELECT ID FROM SubscriptionSimCard SM	WHERE SD.SimNumber		= SM.SimNumber 
																								  AND SD.SimProviderID	= SM.SimProviderID
																								  AND SD.SimOwnerID		= SM.SimCardOwnerID)))
							OR (SimID				IS NOT NULL
								AND  (SimProviderID		IS NULL 
										OR SimOwnerID	IS NULL)
								AND NOT EXISTS		(SELECT ID FROM SubscriptionSimCard SM	WHERE SD.SimID = SM.ID
																							  AND SD.SimProviderID	= SM.SimProviderID
																							  AND SD.SimOwnerID		= SM.SimCardOwnerID)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist (Sim Number not Exist ) OR (not same SimProviderID and SimCardOwnerID)  in Subscription Sim Card - Devices Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist (Sim Number not Exist ) OR (not same SimProviderID and SimCardOwnerID)  in Subscription Sim Card - Devices Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE SD
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN SubscriptionMachines SM ON SD.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND SD.PlateNumber	IS NOT NULL

					UPDATE SD
						SET SerialID = PS.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN InvProductSerials PS ON SD.ProductSN = PS.SN
					WHERE ImportID		= @ID
					  AND SD.ProductSN	IS NOT NULL

					UPDATE SD
						SET SimID = SM.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN SubscriptionSimCard SM ON SD.SimNumber = SM.SimNumber
					WHERE ImportID		= @ID
					  AND SD.SimNumber	IS NOT NULL

					UPDATE SD
						SET OriginalContractID	= SC.ID		,
							ContractCode		= SC.Code
						FROM DevImportSubscriptionDevices SD
								INNER JOIN SubscriptionContracts SC ON SD.ContractID = SC.ID
					WHERE ImportID = @ID
					  AND ContractID IS NOT NULL
					  AND ( ContractCode			IS NULL
							OR OriginalContractID	IS NULL)

					UPDATE SD
						SET ContractID		= SC.ID		,
							ContractCode	= SC.Code
						FROM DevImportSubscriptionDevices SD
								INNER JOIN SubscriptionContracts SC ON SD.OriginalContractID = SC.ID
					WHERE ImportID = @ID
					  AND OriginalContractID IS NOT NULL
					   AND ( ContractCode	IS NULL
							OR ContractID	IS NULL)

					UPDATE SD
						SET ContractID			= SC.ID		,
							OriginalContractID	= SC.ID
						FROM DevImportSubscriptionDevices SD
								INNER JOIN SubscriptionContracts SC ON SD.ContractCode = SC.Code
					WHERE ImportID = @ID
					  AND ContractCode IS NOT NULL
					   AND ( ContractID				IS NULL
							OR OriginalContractID	IS NULL)

					INSERT INTO #SubscriptionDevices
						(	TransID							, CompanyID									, ImportID						, SubscriptionID		,
							OriginalContractID				, OriginalSubscriptionID					, ContractID					, ContractCode			,
							ProductTemplateID				, ProductID									, ProductSN						, SerialID				,
							SimOwnerID						, SimProviderID								, SimID							, SimNumber				,
							MachineNumber					, PlateNumber								,
							DescriptionEn																,
							DescriptionAr																, StatusID						,
							PackageTypeID					, PeriodTypeID								, Qty							,
							Amount							, TotalAmount								, 
							StartDate						, EndDate									, InstallPlace					, AuthorizationNumber	,
							DeviceID						)
					SELECT	SD.ID							, ISNULL(SD.CompanyID, @CompanyID)			, @ID							, SD.SubscriptionID		,
							SD.OriginalContractID			, SD.OriginalSubscriptionID					, SD.ContractID					, SD.ContractCode		,
							SD.ProductTemplateID			, SD.ProductID								, SD.ProductSN					, SD.SerialID			,
							SD.SimOwnerID					, SD.SimProviderID							, SD.SimID						, SD.SimNumber			,
							SD.MachineNumber				, SD.PlateNumber							, 
							IIF(SD.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)	, 
							IIF(SD.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)	, ISNULL(SD.StatusID,'Created')	,
							SD.PackageTypeID				, SD.PeriodTypeID							, ISNULL(SD.Qty, 0)				,
							ISNULL(SD.Amount, 0)			, ISNULL(SD.Amount, 0) * ISNULL(SD.Qty, 1)	, 
							SD.StartDate					, SD.EndDate								, SD.InstallPlace				, AuthorizationNumber	,
							DeviceID
						FROM DevImportSubscriptionDevices SD
								LEFT JOIN InvProducts			InvP	ON InvP.ID	= SD.ProductID
								LEFT JOIN InvProductTemplates	InvPT	ON InvPT.ID	= SD.ProductTemplateID
					WHERE SD.ImportID = @ID

				END
	
				DECLARE SubscriptionDevices CURSOR FOR
					SELECT TransID , OriginalContractID , OriginalSubscriptionID , MachineNumber
						FROM #SubscriptionDevices
							WHERE ImportID = @ID

				OPEN SubscriptionDevices
		
				FETCH NEXT FROM SubscriptionDevices INTO @DeviceID_Trans , @OriginalContractID , @OriginalSubscriptionID , @MachineNumber

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @SubscriptionDeviceID = NULL

					IF @OriginalSubscriptionID IS NULL
					BEGIN
				
						SET @ErrorMessage = ' Orginal Subscription is not Defind - Devices Line : ' + CONVERT(VARCHAR(50), @DeviceID_Trans)
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Orginal Subscription is not Defind - Devices Line : ' + CONVERT(VARCHAR(50), @DeviceID_Trans)

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					INSERT INTO SubscriptionDevices
						(	CompanyID				, ContractID			, ContractCode			, SubscriptionID			, 
							ProductTemplateID		, ProductID				, ProductSN				,
							SimOwnerID				, SimProviderID			, SimNumber				, 
							MachineNumber			, ChassisNumber			, DescriptionEn			, DescriptionAr				, 
							StatusID				, PackageTypeID			, PeriodTypeID			, 
							Qty						, Amount				, TotalAmount			,
							StartDate				, EndDate				, InstallPlace			, AuthorizationNumber		,
							DevSubscriptionID		, DevDeviceID			,
							AdditionID				, AdditionSubscriptionID, AdditionDeviceID		,
							CreatedUser				, CreatedDate			, PostedUser			, PostedDate				, 
							Note					)
					SELECT	CompanyID				, ContractID			, ContractCode			, OriginalSubscriptionID	, 
							ProductTemplateID		, ProductID				, SerialID				,
							SimOwnerID				, SimProviderID			, SimID					, 
							MachineNumber			, MachineNumber			, DescriptionEn			, DescriptionAr				, 
							StatusID				, PackageTypeID			, PeriodTypeID			, 
							Qty						, Amount				, TotalAmount			,
							StartDate				, EndDate				, InstallPlace			, AuthorizationNumber		,
							SubscriptionID			, DeviceID				,
							NULL					, NULL					, NULL					,
							@UserID					, GETDATE()				, NULL					, NULL						, 
							NULL
						FROM #SubscriptionDevices
					WHERE ImportID	= @ID
					  AND TransID	= @DeviceID_Trans

					SET @SubscriptionDeviceID = SCOPE_IDENTITY()

					IF @SubscriptionDeviceID IS NULL
					BEGIN

						SET @ErrorMessage = ' Devices is not genereate '
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' لم يتم انشاء اجهزة '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE DevImportSubscriptionDevices
						SET OriginalDeviceID = @SubscriptionDeviceID
					WHERE ID = @DeviceID_Trans
				
					UPDATE Subscriptions
						SET MachineNumber	= @MachineNumber	,
							ChassisNumber	= @MachineNumber
					WHERE ID = @OriginalSubscriptionID

					-- تعديل على الاشتراك ان ياخذ نفس السيارة

					FETCH NEXT FROM SubscriptionDevices INTO @DeviceID_Trans , @OriginalContractID , @OriginalSubscriptionID , @MachineNumber
	
				END
				CLOSE SubscriptionDevices
				DEALLOCATE SubscriptionDevices

			END
			-- ### ### Devices ### ### END

			-- ### ### Accessories ### ### START
			SET @TransCount_Acc = 0

			SELECT @TransCount_Acc = COUNT(ID)
				FROM DevImportSubscriptionDeviceDetails
			WHERE ImportID = @ID

			IF ISNULL(@TransCount_Acc, 0) > 0
			BEGIN
			
				SELECT CONVERT(INT, NULL) TransID , SD.* INTO #SubscriptionDeviceDetails
					FROM DevImportSubscriptionDeviceDetails SD
				WHERE 1 = 2

				IF ISNULL(@TransCount_Sub, 0) > 0
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDeviceDetails
					WHERE ImportID							= @ID
					  AND (	(ContractID						IS NULL
							AND ContractCode				IS NULL)
							OR SubscriptionID				IS NULL
							OR DeviceID						IS NULL
							OR PackageTypeID				IS NULL
							OR PeriodTypeID					IS NULL
							OR (ProductID					IS NULL 
								AND ProductTemplateID		IS NULL))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'Must be fill in Accessories (ProductTemplateID or ProductID , ContractID, '
													+ 'SubscriptionID , DeviceID , PackageTypeID, PeriodTypeID)'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'Must be fill in Accessories (ProductTemplateID or ProductID , ContractID, '
													+ 'SubscriptionID , DeviceID , PackageTypeID, PeriodTypeID)'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDeviceDetails SD
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Accessories Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Accessories Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDeviceDetails SD
					WHERE ImportID					= @ID
					  AND (	(ProductSN			IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.ProductSN = PS.SN AND SD.ProductID = PS.ProductID ))
							OR (SerialID		IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.SerialID = PS.ID AND SD.ProductID = PS.ProductID)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Accessories Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Accessories Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE SD
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptionDeviceDetails SD
								INNER JOIN SubscriptionMachines SM ON SD.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND SD.PlateNumber	IS NOT NULL

					UPDATE SD
						SET SerialID = PS.ID
						FROM DevImportSubscriptionDeviceDetails SD
								INNER JOIN InvProductSerials PS ON SD.ProductSN = PS.SN
					WHERE ImportID		= @ID
					  AND SD.ProductSN	IS NOT NULL

					-- يجب عمل تحقق من وجود اشتراكات غير مرتبطة في عقود ليست موجودة في رفع العقود
					-- جملة تعديل اذا كانت package type nd period and contract type is null ان ياخذ نفس العقد

					INSERT INTO #SubscriptionDeviceDetails
						(	TransID							, CompanyID									, ImportID							, 
							OriginalContractID				, OriginalSubscriptionID					, OriginalDeviceID					, OriginalDeviceDetailsID		, 
							ContractID						, ContractCode								, SubscriptionID					, DeviceID						,
							ProductTemplateID				, ProductID									, ProductSN							, SerialID						,
							MachineNumber					, PlateNumber								, StatusID							, 
							DescriptionEn																, 
							DescriptionAr																,
							PackageTypeID					, PeriodTypeID								, Qty								,
							Amount							, TotalAmount								, 
							StartDate						, EndDate									, AuthorizationNumber				)
					SELECT	SDD.ID							, ISNULL(SDD.CompanyID, @CompanyID)			, @ID								, 
							SD.OriginalContractID			, SD.OriginalSubscriptionID					, SD.OriginalDeviceID				, SDD.OriginalDeviceDetailsID	,
							SD.ContractID					, SD.ContractCode							, SDD.SubscriptionID				, SDD.DeviceID					,
							SDD.ProductTemplateID			, SDD.ProductID								, SDD.ProductSN						, SDD.SerialID					,
							SDD.MachineNumber				, SDD.PlateNumber							, ISNULL(SDD.StatusID,'Created')	,
							IIF(SDD.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)	, 
							IIF(SDD.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)	, 
							SDD.PackageTypeID				, SDD.PeriodTypeID							, ISNULL(SDD.Qty, 0)				,
							ISNULL(SDD.Amount, 0)			, ISNULL(SDD.Amount, 0) * ISNULL(SDD.Qty, 1), 
							SDD.StartDate					, SDD.EndDate								, SDD.AuthorizationNumber
						FROM DevImportSubscriptionDeviceDetails SDD
								INNER JOIN DevImportSubscriptionDevices		SD		ON	SD.SubscriptionID	= SDD.SubscriptionID
																					AND SD.DeviceID			= SDD.DeviceID
								LEFT JOIN InvProducts						InvP	ON InvP.ID				= SDD.ProductID
								LEFT JOIN InvProductTemplates				InvPT	ON InvPT.ID				= SDD.ProductTemplateID
					WHERE SDD.ImportID = @ID

				END
				ELSE
				BEGIN
				
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDeviceDetails
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NULL
							AND ContractCode			IS NULL
							AND OriginalContractID		IS NULL)
							OR (SubscriptionID			IS NULL
							AND OriginalSubscriptionID	IS NULL)
							OR (DeviceID				IS NULL
							AND OriginalDeviceID		IS NULL)
							OR PackageTypeID			IS NULL
							OR PeriodTypeID				IS NULL
							OR (ProductID				IS NULL 
								AND ProductTemplateID	IS NULL))

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'Must be fill in Accessories (ProductTemplateID or/and ProductID) , (ContractID or/and OriginalContractID) '
													+ ', (SubscriptionID or/and OriginalSubscriptionID) , (DeviceID or/and OriginalDeviceID) , PackageTypeID, PeriodTypeID)'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'Must be fill in Accessories (ProductTemplateID or/and ProductID) , (ContractID or/and OriginalContractID) '
													+ ', (SubscriptionID or/and OriginalSubscriptionID) , (DeviceID or/and OriginalDeviceID) , PackageTypeID, PeriodTypeID)'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE SDD
						SET OriginalDeviceID		= SD.ID				,
							OriginalSubscriptionID	= SD.SubscriptionID
						FROM DevImportSubscriptionDeviceDetails SDD
								INNER JOIN SubscriptionDevices SD	ON	SDD.DeviceID	= SD.DevDeviceID
																	AND SD.DevDeviceID	IS NOT NULL
					WHERE ImportID			= @ID
					  AND SDD.DeviceID		IS NOT NULL
					  --AND (SDD.DeviceID		IS NOT NULL
							--AND NOT EXISTS	(SELECT ID FROM SubscriptionDevices SD WHERE SDD.DeviceID = SD.ID ))
					  AND OriginalDeviceID	IS NULL

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDeviceDetails SDD
					WHERE ImportID						= @ID
					  AND (	(ContractID					IS NOT NULL
								AND OriginalContractID	IS NOT NULL
									AND ContractID		<> OriginalContractID)
							OR (ContractID				IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE SDD.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
								AND ContractCode		IS NOT NULL
									AND ContractCode	<> (SELECT Code FROM SubscriptionContracts SC WHERE SDD.OriginalContractID = SC.ID))
							OR (ContractID				IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE SDD.ContractID = SC.ID))
							OR (OriginalContractID		IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionContracts SC WHERE SDD.OriginalContractID = SC.ID))
							OR (ContractCode			IS NOT NULL
									AND NOT EXISTS		(SELECT Code FROM SubscriptionContracts SC WHERE SDD.ContractCode = SC.Code))
							OR (OriginalSubscriptionID	IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM Subscriptions Sub WHERE SDD.OriginalSubscriptionID = Sub.ID))
							OR (OriginalDeviceID		IS NOT NULL
									AND NOT EXISTS		(SELECT ID FROM SubscriptionDevices SD WHERE SDD.OriginalDeviceID = SD.ID)))

					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist in Accessories (Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract) '
													+ 'OR (Subscription ID not equal Original Subscription ID or Some not exist in Subscriptions) '
													+ 'OR (DeviceID ID not equal Original Device ID or Some not exist in Devices) '
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist in Accessories (Contract ID not equal Original Contract ID or Contract Code or Some not exist in Subscription Contract) '
													+ 'OR (Subscription ID not equal Original Subscription ID or Some not exist in Subscriptions) '
													+ 'OR (DeviceID ID not equal Original Device ID or Some not exist in Devices) '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDeviceDetails SD
					WHERE ImportID					= @ID
					  AND (	(MachineNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.MachineNumber = SM.ID))
							OR (PlateNumber			IS NOT NULL
								AND NOT EXISTS		(SELECT ID FROM SubscriptionMachines SM WHERE SD.PlateNumber = SM.PlateNumber)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Accessories Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Machine not Exist in Subscription Machines - Accessories Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM DevImportSubscriptionDeviceDetails SD
					WHERE ImportID					= @ID
					  AND (	(ProductSN			IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.ProductSN = PS.SN AND SD.ProductID = PS.ProductID ))
							OR (SerialID		IS NOT NULL
								AND NOT EXISTS	(SELECT ID FROM InvProductSerials PS WHERE SD.SerialID = PS.ID AND SD.ProductID = PS.ProductID)))
				
					IF ISNULL(@TransCount, 0) > 0
					BEGIN
						
						SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Accessories Import'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'There is Exist Product SN not Exist in Product Serials or Does not Same Product - Accessories Import'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE SD
						SET MachineNumber = SM.ID
						FROM DevImportSubscriptionDeviceDetails SD
								INNER JOIN SubscriptionMachines SM ON SD.PlateNumber = SM.PlateNumber
					WHERE ImportID			= @ID
					  AND SD.PlateNumber	IS NOT NULL

					UPDATE SD
						SET SerialID = PS.ID
						FROM DevImportSubscriptionDeviceDetails SD
								INNER JOIN InvProductSerials PS ON SD.ProductSN = PS.SN
					WHERE ImportID		= @ID
					  AND SD.ProductSN	IS NOT NULL

					UPDATE SD
						SET OriginalContractID	= SC.ID		,
							ContractCode		= SC.Code
						FROM DevImportSubscriptionDeviceDetails SD
								INNER JOIN SubscriptionContracts SC ON SD.ContractID = SC.ID
					WHERE ImportID				= @ID
					  AND ContractID			IS NOT NULL
					  AND (ContractCode			IS NULL
						OR OriginalContractID	IS NULL)

					UPDATE SD
						SET ContractID		= SC.ID		,
							ContractCode	= SC.Code
						FROM DevImportSubscriptionDeviceDetails SD
								INNER JOIN SubscriptionContracts SC ON SD.OriginalContractID = SC.ID
					WHERE ImportID				= @ID
					  AND OriginalContractID	IS NOT NULL
					  AND (ContractCode			IS NULL
						OR ContractID			IS NULL)

					UPDATE SD
						SET ContractID			= SC.ID		,
							OriginalContractID	= SC.ID
						FROM DevImportSubscriptionDeviceDetails SD
								INNER JOIN SubscriptionContracts SC ON SD.ContractCode = SC.Code
					WHERE ImportID				= @ID
					  AND ContractCode			IS NOT NULL
					  AND (ContractID			IS NULL
						OR OriginalContractID	IS NULL)

					INSERT INTO #SubscriptionDeviceDetails
						(	TransID							, CompanyID									, ImportID						, 
							OriginalContractID				, OriginalSubscriptionID					, OriginalDeviceID				, OriginalDeviceDetailsID		, 
							ContractID						, ContractCode								, SubscriptionID				, DeviceID						,
							ProductTemplateID				, ProductID									, ProductSN						, SerialID						,
							MachineNumber					, PlateNumber								, StatusID						, 
							DescriptionEn																, 
							DescriptionAr																,
							PackageTypeID					, PeriodTypeID								, Qty							,
							Amount							, TotalAmount								, 
							StartDate						, EndDate									, AuthorizationNumber			)
					SELECT	SDD.ID							, ISNULL(SDD.CompanyID, @CompanyID)			, @ID							,
							SDD.OriginalContractID			, SDD.OriginalSubscriptionID				, SDD.OriginalDeviceID			, SDD.OriginalDeviceDetailsID	,
							SDD.ContractID					, SDD.ContractCode							, SDD.SubscriptionID			, SDD.DeviceID					,
							SDD.ProductTemplateID			, SDD.ProductID								, SDD.ProductSN					, SDD.SerialID					,
							SDD.MachineNumber				, SDD.PlateNumber							, ISNULL(SDD.StatusID,'Created'),
							IIF(SDD.ProductID IS NOT NULL	, InvP.DescriptionEn , InvPT.DescriptionEn)	, 
							IIF(SDD.ProductID IS NOT NULL	, InvP.DescriptionAr , InvPT.DescriptionAr)	, 
							SDD.PackageTypeID				, SDD.PeriodTypeID							, ISNULL(SDD.Qty, 0)			,
							ISNULL(SDD.Amount, 0)			, ISNULL(SDD.Amount, 0) * ISNULL(SDD.Qty, 1), 
							SDD.StartDate					, SDD.EndDate								, SDD.AuthorizationNumber
						FROM DevImportSubscriptionDeviceDetails SDD
								LEFT JOIN InvProducts			InvP	ON InvP.ID	= SDD.ProductID
								LEFT JOIN InvProductTemplates	InvPT	ON InvPT.ID	= SDD.ProductTemplateID
					WHERE SDD.ImportID = @ID

				END

				DECLARE SubscriptionDeviceDetails CURSOR FOR
					SELECT SDD.TransID , SDD.OriginalContractID , SDD.OriginalSubscriptionID , SDD.OriginalDeviceID , SD.MachineNumber
						FROM #SubscriptionDeviceDetails SDD
								LEFT JOIN SubscriptionDevices SD ON SD.ID = SDD.OriginalDeviceID
							WHERE ImportID = @ID

				OPEN SubscriptionDeviceDetails
		
				FETCH NEXT FROM SubscriptionDeviceDetails INTO @AccID_Trans , @OriginalContractID , @OriginalSubscriptionID , @OriginalDeviceID , @MachineNumber

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @SubscriptionDeviceDetailsID = NULL

					IF @OriginalSubscriptionID IS NULL
					BEGIN

						SET @ErrorMessage = 'Orginal Subscription is not Defind - Accessories Line : ' + CONVERT(VARCHAR(50), @AccID_Trans)

						IF @LanguageID = 2
							SET @ErrorMessage = 'Orginal Subscription is not Defind - Accessories Line : ' + CONVERT(VARCHAR(50), @AccID_Trans)

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @OriginalDeviceID IS NULL
					BEGIN
				
						SET @ErrorMessage = ' Orginal Device is not Defind - Accessories Line : ' + CONVERT(VARCHAR(50), @AccID_Trans)
						
						IF @LanguageID = 2
							SET @ErrorMessage = ' Orginal Device is not Defind - Accessories Line : ' + CONVERT(VARCHAR(50), @AccID_Trans)

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					INSERT INTO SubscriptionDeviceDetails
						(	CompanyID				, ContractID			, ContractCode			,
							SubscriptionID			, DeviceID				,
							ProductTemplateID		, ProductID				, ProductSN				,
							MachineNumber			, ChassisNumber			, DescriptionEn			, DescriptionAr			,
							StatusID				, PackageTypeID			, PeriodTypeID			,
							Qty						, Amount				, TotalAmount			,
							StartDate				, EndDate				, AuthorizationNumber	,
							DevSubscriptionID		, DevDeviceID			, DevDeviceDetailsID	,
							AdditionID				, AdditionSubscriptionID, AdditionAccessoriesID	,
							CreatedUser				, CreatedDate			, PostedUser			, PostedDate			,
							Note					)
					SELECT	CompanyID				, ContractID			, ContractCode			,
							OriginalSubscriptionID	, OriginalDeviceID		,
							ProductTemplateID		, ProductID				, SerialID				,
							MachineNumber			, MachineNumber			, DescriptionEn			, DescriptionAr			,
							StatusID				, PackageTypeID			, PeriodTypeID			,
							Qty						, Amount				, TotalAmount			,
							StartDate				, EndDate				, AuthorizationNumber	,
							SubscriptionID			, DeviceID				, NULL					,
							NULL					, NULL					, NULL					,
							@UserID					, GETDATE()				, NULL					, NULL					,
							NULL
						FROM #SubscriptionDeviceDetails
					WHERE ImportID	= @ID
					  AND TransID	= @AccID_Trans

					SET @SubscriptionDeviceDetailsID = SCOPE_IDENTITY()

					IF @SubscriptionDeviceDetailsID IS NULL
					BEGIN

						SET @ErrorMessage = ' Accessories is not genereate '

						IF @LanguageID = 2
							SET @ErrorMessage = ' لم يتم انشاء اكسسوارات '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					UPDATE DevImportSubscriptionDeviceDetails
						SET OriginalDeviceDetailsID = @SubscriptionDeviceDetailsID
					WHERE ID = @AccID_Trans

					UPDATE SubscriptionDeviceDetails
						SET MachineNumber	= @MachineNumber	,
							ChassisNumber	= @MachineNumber
					WHERE ID = @SubscriptionDeviceDetailsID

					FETCH NEXT FROM SubscriptionDeviceDetails INTO @AccID_Trans , @OriginalContractID , @OriginalSubscriptionID , @OriginalDeviceID , @MachineNumber
	
				END
				CLOSE SubscriptionDeviceDetails
				DEALLOCATE SubscriptionDeviceDetails

			END
			-- ### ### Accessories ### ### END

			-- ### ### Device Additions ### ### START
			SET @TransCount_DevAdd = 0

			SELECT @TransCount_DevAdd = COUNT(ID)
				FROM DevImportSubscriptionDeviceAdditions
			WHERE ImportID = @ID

			IF ISNULL(@TransCount_DevAdd, 0) > 0
			BEGIN

				SET @ErrorMessage = 'Under Development - Device Additions'

				IF @LanguageID = 2
					SET @ErrorMessage = 'Under Development - Device Additions'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			-- ### ### Device Additions ### ### END

			-- ### ### Accessorie Additions ### ### START
			SET @TransCount_AccAdd = 0

			SELECT @TransCount_AccAdd = COUNT(ID)
				FROM DevImportSubscriptionDeviceDetailsAddition
			WHERE ImportID = @ID

			IF ISNULL(@TransCount_AccAdd, 0) > 0
			BEGIN

				SET @ErrorMessage = 'Under Development - Accessorie Additions'

				IF @LanguageID = 2
					SET @ErrorMessage = 'Under Development - Accessorie Additions'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			-- ### ### Accessorie Additions ### ### END

		END

		UPDATE DevImport
			SET Status = 'Published'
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


-- SQL_STORED_PROCEDURE DevImportUsers_FinalApprove

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevImportUsers_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ImportType				Varchar(50)			DECLARE @TransStatus			VARCHAR(50)
	DECLARE	@DescriptionEn			VARCHAR(250)		DECLARE	@DescriptionAr			VARCHAR(250)		

	DECLARE @SentUserID				INT	
	DECLARE @UserCode				VARCHAR(50)
	DECLARE @UserName				VARCHAR(50)
	DECLARE @UserPassword			VARCHAR(50)
	DECLARE @Active					BIT						
	DECLARE @UserType				VARCHAR(50)
	DECLARE @UserGroupID			INT	
	DECLARE @Email					VARCHAR(50)
	DECLARE @Mobile					VARCHAR(50)
	DECLARE @Address				VARCHAR(50)

	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT	@DescriptionEn	= DescriptionEn	,
			@DescriptionAr	= DescriptionAr	,
			@TransStatus	= Status		,
			@ImportType		= ImportType
		FROM DevImport
	WHERE ID	= @ID

	IF @TransStatus = 'Created'	
	BEGIN

		IF @ImportType = 'Users'
		BEGIN

			DECLARE DevImportUsers CURSOR FOR
				SELECT UserID, UserCode, UserName, UserPassword, Active, UserType, UserGroupID, Email, Mobile, Address
				FROM DevImportUsers WHERE ImportID = @ID

			OPEN DevImportUsers
		
			FETCH NEXT FROM DevImportUsers INTO @SentUserID, @UserCode, @UserName, @UserPassword, @Active, @UserType, @UserGroupID, @Email, @Mobile, @Address

			WHILE @@FETCH_STATUS = 0
			BEGIN
								
				EXECUTE SysUser_Create 	@SentUserID		, @UserCode			, @UserName			,
										@UserPassword	, @UserType			, @UserGroupID		, 
										@Active			, @CompanyID		, @LanguageID		, 
										@Mobile			, @Email			, @Address			,
										NULL			, @DescriptionEn
		
				
				FETCH NEXT FROM DevImportUsers INTO @SentUserID, @UserCode, @UserName, @UserPassword, @Active, @UserType, @UserGroupID, @Email, @Mobile, @Address
	
			END
			CLOSE DevImportUsers
			DEALLOCATE DevImportUsers
		END

		UPDATE DevImport
			SET Status = 'Published'
		WHERE ID = @ID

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

END



-- SQL_STORED_PROCEDURE DevTestWF_Approve



-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWF_Approve] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID					INT		
	Declare @RecStatus		varchar(255)
	Declare @ErrorMessage		varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus
		FROM DevTestWF
	WHERE ID = @ID


	

		IF @LanguageID = 1
			SET @ErrorMessage = 'status should be Newwwwww error' 	

		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN

	

	Update DevTestWF set RecStatus = 'InProcess' where ID = @ID

END



-- SQL_STORED_PROCEDURE DevTestWF_Check






-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWF_Check] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID					INT		
	Declare @RecStatus		varchar(255)
	Declare @ErrorMessage		varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus
		FROM DevTestWF
	WHERE ID = @ID


	IF @RecStatus != 'First Approve'
	BEGIN
		INSERT INTO DevTestWfTrans
          (CompanyID, DevTestID, DescriptionEn, DescriptionAr)
		VALUES 
		(1,@ID ,'Tset before','Test before ') 

		--Update DevTestWF set RecStatus = 'Updated' where ID = @ID

		IF @LanguageID = 1
			SET @ErrorMessage = 'status should be First Approve' 
		
		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

		INSERT INTO DevTestWfTrans
          (CompanyID, DevTestID, DescriptionEn, DescriptionAr)
		VALUES 
		(1,@ID ,'Tset after','Test after')

		Update DevTestWF set RecStatus = ' Aapprove' where ID = @ID

	END

		INSERT INTO DevTestWfTrans
          (CompanyID, DevTestID, DescriptionEn, DescriptionAr)
		VALUES 
		(1,@ID ,'Tset outer','Test outer')
END



-- SQL_STORED_PROCEDURE DevTestWF_Create


-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWF_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID				INT		
	Declare @RecStatus			varchar(255)
	Declare @ErrorMessage		varchar(255)
	Declare @Code				varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus , @Code = Code
		FROM DevTestWF
	WHERE ID = @ID

	--IF @LanguageID=1
	--		SET @ErrorMessage = 'Status should be Created' 	
	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN


	IF @RecStatus is null
	BEGIN

		--IF @LanguageID = 1
		--	SET @ErrorMessage = 'status is 1st Approval error' 		

		--RAISERROR(@ErrorMessage, 18 , 1)
		--RETURN

		INSERT INTO DevTestWfTrans
		( CompanyID, DevTestID, DescriptionEn, DescriptionAr, SelectFlag)
		VALUES
		( 1, @ID, 'Record1', 'Record1', 1)


			INSERT INTO DevTestWfTrans
		( CompanyID, DevTestID, DescriptionEn, DescriptionAr, SelectFlag)
		VALUES
		( 1, @ID, 'Record2', 'Record2', 1)
		Update DevTestWF set RecStatus = 'New' where ID = @ID

		IF  ISNULL(@Code , '') = '****'
		BEGIN
			Update DevTestWF set Code = '121232' where ID = @ID 
		END
	END
	 --EXECUTE [dbo].[DevTestWF_Check] @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 
END



-- SQL_STORED_PROCEDURE DevTestWF_FinalApprove





-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWF_FinalApprove] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID					INT		
	Declare @RecStatus		varchar(255)
	Declare @ErrorMessage		varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus
		FROM DevTestWF
	WHERE ID = @ID


	--IF @RecStatus != '   First Approve'
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'status should be First Approve' 
		
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN

	END

	Update DevTestWF set RecStatus = 'Final Aapprove' where ID = @ID

END



-- SQL_STORED_PROCEDURE DevTestWF_Reject




-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWF_Reject] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID					INT		
	Declare @RecStatus		varchar(255)
	Declare @ErrorMessage		varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus
		FROM DevTestWF
	WHERE ID = @ID


	IF @RecStatus = 'Final Approve'
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'status is Final Approval error' 
		
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN

	END

	Update DevTestWF set RecStatus = 'Rejected' where ID = @ID

END



-- SQL_STORED_PROCEDURE DevTestWF_Return





-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWF_Return] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID					INT		
	Declare @RecStatus		varchar(255)
	Declare @ErrorMessage		varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus
		FROM DevTestWF
	WHERE ID = @ID


	IF @RecStatus = 'Final Approve'
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'status is Final Approval error' 
		
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN

	END

	Update DevTestWF 
	set RecStatus = 'Returned' ,
	DescriptionEn = 'ALL '
	where ID = @ID

END



-- SQL_STORED_PROCEDURE DevTestWF_Return_begin





-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
create PROCEDURE [dbo].[DevTestWF_Return_begin] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID					INT		
	Declare @RecStatus		varchar(255)
	Declare @ErrorMessage		varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus
		FROM DevTestWF
	WHERE ID = @ID


	

	Update DevTestWF 
	set RecStatus = 'Returned' ,
	code  = 'Begin '
	where ID = @ID

END



-- SQL_STORED_PROCEDURE DevTestWF_Revesre




-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWF_Revesre] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID					INT		
	Declare @RecStatus		varchar(255)
	Declare @ErrorMessage		varchar(255)

	SELECT	@RecID = ID, @RecStatus = RecStatus
		FROM DevTestWF
	WHERE ID = @ID


	IF @RecStatus = 'Final Aapprove'
	BEGIN

		--IF @LanguageID = 1
		--	SET @ErrorMessage = 'status is Final Approval error' 
		
		--RAISERROR(@ErrorMessage, 18 , 1)
		--RETURN
	
	Update DevTestWF set RecStatus = 'Reverse' where ID = @ID
	END



END



-- SQL_STORED_PROCEDURE DevTestWFTrans_Create


-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevTestWFTrans_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@RecID				INT	
	DECLARE	@SelectFlag				INT		
		
	Declare @DescriptionEn		varchar(255)
	Declare @ErrorMessage		varchar(255)
	Declare @Code				varchar(255)

	SELECT	@SelectFlag= SelectFlag
		FROM DevTestWfTrans
	WHERE ID = @ID

	--IF @LanguageID = 1
	--	SET @ErrorMessage = 'Test Error' 
	
	--RAISERROR(@ErrorMessage, 18 , 1)
	--RETURN

END


