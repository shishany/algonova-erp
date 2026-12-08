-- SQL_STORED_PROCEDURE Backup_Create



CREATE PROCEDURE [dbo].[Backup_Create]
AS
BEGIN
	DECLARE	@DB				VARCHAR(50)
	DECLARE @Name			VARCHAR(250)
	DECLARE @LocationPath	VARCHAR(1000)
	DECLARE @Path			VARCHAR(1000)
	DECLARE @Path2			VARCHAR(1000)
	DECLARE	@Year			VARCHAR(4)			DECLARE	@Month			VARCHAR(2)
	DECLARE	@Day			VARCHAR(2)
	DECLARE	@Hour			VARCHAR(2)			DECLARE	@Minute			VARCHAR(2)
	DECLARE	@Second			VARCHAR(2)

	SELECT	@Year	= CONVERT(VARCHAR(4) , YEAR(GETDATE()))

	SELECT	@DB		= DB_NAME()

	SELECT	@Month	= CASE WHEN  MONTH(GETDATE()) < 10 
						THEN '0' +	CONVERT(VARCHAR(2) , MONTH(GETDATE()))
							ELSE	CONVERT(VARCHAR(2) , MONTH(GETDATE())) END

	SELECT	@Day	= CASE WHEN  DAY(GETDATE()) < 10 
						THEN '0' +	CONVERT(VARCHAR(4) , DAY(GETDATE()))
							ELSE	CONVERT(VARCHAR(4) , DAY(GETDATE())) END 
	
	SELECT	@Hour	= CASE WHEN  (DATEPART(HOUR , GETDATE())) < 10 
						THEN '0' +	CONVERT(VARCHAR(4) , (DATEPART(HOUR , GETDATE())))
							ELSE	CONVERT(VARCHAR(4) , (DATEPART(HOUR , GETDATE()))) END
	
	SELECT	@Minute	= CASE WHEN  (DATEPART(MINUTE , GETDATE())) < 10 
						THEN '0' +	CONVERT(VARCHAR(4) , DATEPART(MINUTE , GETDATE()))
							ELSE	CONVERT(VARCHAR(4) , DATEPART(MINUTE , GETDATE())) END 

	SELECT	@Second	= CASE WHEN  (DATEPART(SECOND , GETDATE())) < 10 
						THEN '0' +	CONVERT(VARCHAR(4) , DATEPART(SECOND , GETDATE()))
							ELSE	CONVERT(VARCHAR(4) , DATEPART(SECOND , GETDATE())) END 
	
	select @LocationPath = BackupPath from Sys_AppParameters

	--SET @LocationPath = 'E:\\DB Backup\DevSql2019\'

	SET @Path = @LocationPath + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
							+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.bak' 
	--SET @Path = 'C:\Solutions\DB Backup\' + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
	--						+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.bak' 
		
	SET @Name = @DB + '-Full Database Backup'

	BACKUP DATABASE @DB TO  DISK = @Path
			WITH NOFORMAT, INIT,  NAME = @Name,
			 SKIP, NOREWIND, NOUNLOAD

	-- Rar the file
	SET @Path2 = '""C:\Program Files\WinRAR\Rar.exe" a "' + @LocationPath + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
							+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.rar" "' 
					+ @LocationPath + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
							+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.bak""' 
	
	--SET @Path2 = '""C:\Program Files\WinRAR\Rar.exe" a ' + '"F:\DB Backup\SqlSrv\' + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
	--						+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.rar" ' 
	--				+ ' "F:\DB Backup\SqlSrv\' + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
	--						+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.bak""' 

	--SET @Path2 = '""C:\Program Files\WinRAR\Rar.exe" a ' + '"' + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
	--						+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.rar" ' 
	--				+ ' "C:\Solutions\DB Backup\' + @DB + '_D_' + @Year + '_' + @Month + '_' + @Day 
	--						+ '_T_' + @Hour + '_' + @Minute + '_' + @Second + '.bak""' 

	EXEC master.dbo.xp_cmdshell @Path2

	-- Delete backup file since we already rar it
	DECLARE @cmd NVARCHAR(MAX) = 'xp_cmdshell ''del "' + @Path + '"''';
	EXEC (@cmd)

END



-- SQL_STORED_PROCEDURE DevImport_FinalApprove
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DevImport_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ImportType				Varchar(50)			DECLARE @TransStatus			VARCHAR(50)

	DECLARE	@DescriptionEn			VARCHAR(250)		DECLARE	@DescriptionAr			VARCHAR(250)
	
	DECLARE @CustID					INT					DECLARE @CustCode				VARCHAR(50)
	DECLARE @VendID					INT					DECLARE @VendCode				VARCHAR(50)
	DECLARE @EmpID					INT					DECLARE @EmpCode				VARCHAR(50)
	DECLARE @ProductID				INT					DECLARE @ProductCode			VARCHAR(50)
	
	DECLARE @CustID_Trans			INT					DECLARE @VendID_Trans			INT
	DECLARE @ProductID_Trans		INT					DECLARE @EmpID_Trans			INT
	DECLARE @ProductPriceID			INT

	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT	@DescriptionEn	= DescriptionEn	,
			@DescriptionAr	= DescriptionAr	,
			@TransStatus	= Status		,
			@ImportType		= ImportType
		FROM DevImport
	WHERE ID	= @ID

	IF @TransStatus = 'Created'	
	BEGIN 

		--### Customers
		IF @ImportType = 'Customers'
		BEGIN

			DECLARE DevCustomers CURSOR FOR
				SELECT ID
					FROM DevImportCustomers
						WHERE ImportID = @ID

			OPEN DevCustomers
		
			FETCH NEXT FROM DevCustomers INTO @CustID_Trans

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @CustID		= NULL
				SET @CustCode	= NULL

				INSERT INTO CustTable
					(	CompanyID					, ParentID					, Code					, CustGroupID			, CustTypeID				,
						DescriptionEn				, DescriptionAr				, InvoiceCustID			, CustUserID			,
						AccountStatusID				, IndustryID				, CustPostingProfileID	, PaymentTermID		, ReceiptMethodID			, 
						InvestorTypeID				, IgnoreCreditLimit			, CurrencyID			, CreditLimit			, CreditLimitExceed			, 
						AllowInvoicesTransactions	, AllowReceiptsTransactions	, ConsiderParentCredit	, CreditBlocked			, AllowOverdue				, 
						ExpiryDate					, Tel						, Mobile				, Fax					, WebSite					,
						Logo						, Email						, MapUrl				, SalesManID			, OrgCategoryID				,
						Address						, CountryID					, CityID				, RegistrationNumber	, RegistrationCityOfIssue	,
						TaxNumber					, TaxGroupID				, TaxExemptionNumber	, VendID				, CreatedUser				, 
						CreatedDate					, Note						, LegalName				)
				SELECT	CompanyID					, ParentID					, ISNULL(Code , '****')	, CustGroupID			, CustTypeID				,
						DescriptionEn				, DescriptionAr				, InvoiceCustID			, CustUserID			,
						AccountStatusID				, IndustryID				, CustPostingProfileID	, PaymentTermID		, ReceiptMethodID			, 
						InvestorTypeID				, IgnoreCreditLimit			, CurrencyID			, CreditLimit			, CreditLimitExceed			,
						AllowInvoicesTransactions	, AllowReceiptsTransactions	, ConsiderParentCredit	, CreditBlocked			, AllowOverdue				, 
						ExpiryDate					, Tel						, Mobile				, Fax					, WebSite					,
						Logo						, Email						, MapUrl				, SalesManID			, OrgCategoryID				,
						Address						, CountryID					, CityID				, RegistrationNumber	, RegistrationCityOfIssue	,
						TaxNumber					, TaxGroupID				, TaxExemptionNumber	, VendID				, @UserID					,
						GETDATE()					, Note						, LegalName				
					FROM DevImportCustomers
				WHERE ID = @CustID_Trans

				SET @CustID = SCOPE_IDENTITY()

				EXECUTE CustTable_Create NULL , @CustID , @CompanyID , @UserID , @LanguageID

				SELECT @CustCode = Code
					FROM CustTable
				WHERE ID = @CustID

				UPDATE DevImportCustomers
					SET Code = @CustCode
				WHERE ID = @CustID_Trans
			
				FETCH NEXT FROM DevCustomers INTO @CustID_Trans
	
			END
			CLOSE DevCustomers
			DEALLOCATE DevCustomers
		END

		--### Vendor
		ELSE IF @ImportType = 'Vendors'
		BEGIN
			DECLARE DevVendors CURSOR FOR
				SELECT ID
					FROM DevImportVendors
					 WHERE ImportID = @ID

			OPEN DevVendors
		
			FETCH NEXT FROM DevVendors INTO @VendID_Trans 

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @VendID		= NULL
				SET @VendCode	= NULL

				INSERT INTO VendTable
					(	CompanyID			, Code						, ParentID				, VendGroupID					, DescriptionEn				,
						DescriptionAr		, InvoiceVendID				, VendUserID			, AccountStatusID				,
						IndustryID			, VendPostingProfileID		, PaymentTermID			, PaymentMethodID				, CurrencyID				, 
						IgnoreCreditLimit	, CreditLimit				, CreditLimitExceed		, AllowInvoicesTransactions		, AllowPaymentsTransactions	,
						RegistrationNumber	, RegistrationCityOfIssue	, Tel					, Fax							, WebSite					, 
						Logo				, EmailPO					, EmailInvoice			, MapUrl						, CountryID					, 
						CityID				, Address					, TaxNumber				, TaxGroupID					, TaxExemptionNumber		,
						CreatedUser			, CreatedDate				)
				SELECT  CompanyID			, ISNULL(Code, '****')		, ParentID				, VendGroupID					, DescriptionEn				,
						DescriptionAr		, InvoiceVendID				, VendUserID			, AccountStatusID				, 
						IndustryID			, VendPostingProfileID		, PaymentTermID			, PaymentMethodID				, CurrencyID				, 
						IgnoreCreditLimit	, CreditLimit				, CreditLimitExceed		, AllowInvoicesTransactions		, AllowPaymentsTransactions	, 
						RegistrationNumber	, RegistrationCityOfIssue	, Tel					, Fax							, WebSite					,
						Logo				, EmailPO					, EmailInvoice			, MapUrl						, CountryID					,
						CityID				, Address					, TaxNumber				, TaxGroupID					, TaxExemptionNumber		,
						@UserID				, GETDATE()				
					FROM  DevImportVendors
				 WHERE ID = @VendID_Trans

				SET @VendID = SCOPE_IDENTITY()

				EXECUTE VendTable_Create NULL , @VendID , @CompanyID , @UserID , @LanguageID

				SELECT @VendCode = Code
					FROM VendTable
				WHERE ID = @VendID

				UPDATE DevImportVendors
					SET Code = @VendCode
				WHERE ID = @VendID_Trans
		
			FETCH NEXT FROM DevVendors INTO @VendID_Trans 
	
			END
			CLOSE DevVendors
			DEALLOCATE DevVendors
		END

		--### Products
		ELSE IF @ImportType = 'Products'
		BEGIN

			DECLARE DevProducts CURSOR FOR
				SELECT ID
					FROM DevImportProducts
						WHERE ImportID = @ID

			OPEN DevProducts
			FETCH NEXT FROM DevProducts INTO @ProductID_Trans

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ProductID		= NULL
				SET @ProductCode	= NULL

				INSERT INTO InvProducts
					(	CompanyID					, Code					, ProductTemplateID			, ProductTypeID				, ProductClassificationID	,
						ProductGroupID				, ProductCategoryID		, DescriptionEn				, DescriptionAr				, LongDescription			,
						InvStatusID					, UOMID					, SecondaryUOMID			, SecondaryUOMFactor		, PrintingGroupID			, 
						TargetGroupID				, ShowInCompany			, Sites						, Stores					, StatisticalUnit			, 
						SerialControlAtPurchase		, SerialControlAtSales	, BatchControlAtPurchase	, ConfigSNValidation		, BatchControlAtSales		,
						LocationLevelValidation		, RackLevelValidation	, ShelfLevelValidation		, BinLevelValidation		, InvDimensionValidation	,
						PurchaseLeadTime			, SalesLeadTime			, ManufactureLeadTime		, ProductImage				, SizeID					,
						ColorID						, StyleID				, BrandID					, BarCode					, BarcodeTemplateID			, 
						ModelNumber					, TaxGroupID			, TaxExemptionNumber		, CostingPerID				, CostingTypeID				,
						CostingMethodID				, CountingTypeID		, CostPrice					, PurchasePrice				, 
						SalesPrice					, SalesDiscount			, SalesDeliveryPosting		, AllowOverSalesDelivery	, PurchaseDeliveryPosting	,
						AllowOverPurchaseDelivery	, LastSales				, LastCost					, LastPurchase				, ActivateApprovedVendor	,
						TotalQty					, AvgCost				, ProductManagerID			, WarrantyMonthPeriods		, CountryOfOriginID			, 
						Height						, Length				, Width						, Area						, AreaCube					, 
						Weight						, Density				, StrengthID				, FamilyID					, ClassID					, 
						ComponentValue				, ComponentID			, FA						, LedgerAccountID			,
						CreatedUser					, CreatedDate			, ParentProductID			, LongDescriptionAr			, SEOTitle					,
						SEODescription				, SEOKeywords			, QualityTestTemplateID
					)
				SELECT	CompanyID					, ISNULL(Code, '****')	, ProductTemplateID			, ProductTypeID				, ProductClassificationID	, 
						ProductGroupID				, ProductCategoryID		, DescriptionEn				, DescriptionAr				, LongDescription			, 
						InvStatusID					, UOMID					, SecondaryUOMID			, SecondaryUOMFactor		, PrintingGroupID			, 
						TargetGroupID				, ShowInCompany			, Sites						, Stores					, StatisticalUnit			, 
						SerialControlAtPurchase		, SerialControlAtSales	, BatchControlAtPurchase	, ConfigSNValidation		, BatchControlAtSales		, 
						LocationLevelValidation		, RackLevelValidation	, ShelfLevelValidation		, BinLevelValidation		, InvDimensionValidation	,
						PurchaseLeadTime			, SalesLeadTime			, ManufactureLeadTime		, ProductImage				, SizeID,
						ColorID						, StyleID				, BrandID					, BarCode					, BarcodeTemplateID			, 
						ModelNumber					, TaxGroupID			, TaxExemptionNumber		, CostingPerID				, CostingTypeID				, 
						CostingMethodID				, CountingTypeID		, CostPrice					, PurchasePrice				, 
						SalesPrice					, SalesDiscount			, SalesDeliveryPosting		, AllowOverSalesDelivery	, PurchaseDeliveryPosting	, 
						AllowOverPurchaseDelivery	, LastSales				, LastCost					, LastPurchase				, ActivateApprovedVendor	, 
						TotalQty					, AvgCost				, ProductManagerID			, WarrantyMonthPeriods		, CountryOfOriginID			,
						Height						, Length				, Width						, Area						, AreaCube					,
						Weight						, Density				, StrengthID				, FamilyID					, ClassID					,
						ComponentValue				, ComponentID			, FA						, LedgerAccountID			,
						@UserID						, GETDATE()				, ParentProductID			, LongDescriptionAr			, SEOTitle					,
						SEODescription				, SEOKeywords			, QualityTestTemplateID
					FROM DevImportProducts
				WHERE ID = @ProductID_Trans

				SET @ProductID	= SCOPE_IDENTITY()

				EXECUTE InvProducts_Create NULL , @ProductID , @CompanyID , @UserID , @LanguageID

				SELECT @ProductCode = Code
					FROM InvProducts
				WHERE ID = @ProductID

				UPDATE DevImportProducts
					SET Code = @ProductCode
				WHERE ID = @ProductID_Trans

			FETCH NEXT FROM DevProducts INTO @ProductID_Trans 
	
			END

			CLOSE DevProducts
			DEALLOCATE DevProducts
		END

		ELSE IF @ImportType = 'Product Prices'
		BEGIN

			DECLARE DevImportProductPrices CURSOR FOR
				SELECT ID
					FROM DevImportProductPrices
						WHERE ImportID = @ID
					
			OPEN DevImportProductPrices
			FETCH NEXT FROM DevImportProductPrices INTO @ProductID_Trans

			WHILE @@FETCH_STATUS = 0
			BEGIN

				INSERT INTO InvProductPrices
					(	CompanyID						, ProductTemplateID		, ProductID				, InvDimensionID			, SiteID						,
						StoreID							, CustGroupID			, CustID				, PeriodTypeID				, SubscriptionPackageTypeID		,
						StartDate						, EndDate				, MinimumQty			, SalesPrice				, PromotedSalesPrice			,
						DiscountPercentage				, Offer
					)
				SELECT	@CompanyID						, ProductTemplateID		, ProductID				, InvDimensionID			, SiteID						,
						StoreID							, CustGroupID			, CustID				, PeriodTypeID				, PackageTypeID					,
						StartDate						, EndDate				, ISNULL(MinimumQty, 0)	, ISNULL(SalesPrice, 0)		, ISNULL(PromotedSalesPrice, 0)	,
						ISNULL(DiscountPercentage, 0)	, ISNULL(Offer, 0)
					FROM DevImportProductPrices
				WHERE ID = @ProductID_Trans

				FETCH NEXT FROM DevImportProductPrices INTO @ProductID_Trans 
	
			END

			CLOSE DevImportProductPrices
			DEALLOCATE DevImportProductPrices
		END

		---##Employees
		ELSE IF @ImportType = 'Employees'
		BEGIN
			DECLARE DevEmployee CURSOR FOR
				SELECT ID
					FROM DevImportEmployee
					 WHERE ImportID = @ID

			OPEN DevEmployee
		
			FETCH NEXT FROM DevEmployee INTO @EmpID_Trans 

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @EmpID		= NULL
				SET @EmpCode	= NULL

				INSERT INTO HrEmpTable
					(	CompanyID					, Code						, NationalID					, UserID					, EmpCompanyID				,
						CurrencyID					, EmpStatusID				, PayrollSuspended				, UnderLayoffProcessing		,
						FullNameAr					, FirstNameAr				, SecondNameAr					, ThirdNameAr				, FamilyNameAr				, 
						FullNameEn					, FirstNameEn				, SecondNameEn					, ThirdNameEn				, FamilyNameEn				,
						OrgID						, PositionID				, EmpGroupID					, ProjectID					, CalendarID				,
						AutoFillTimeSheet			, TimesheetManagerID		, ApplicantID					, InterviewID				, RankID					, 
						GradeID, GradeUpdated		, ContractNo				, ContractDate					, ContractTypeID			, 
						ContractDurationID			, ContractDuration			, ContractStartDate				, ContractEndDate			,	 
						ContractValidUntil			, StartWorkDateExpected		, StartWorkDate					, ProbationDurationID		, PermanentDate				,
						BasicSalary					, TotalPackage				, WorkingHours					, HourlyRate				, BussTripGroupID			, 
						LeaveTypeID					, OverTimeTypeID			, LayoffTypeID					, VacationGroupID			, TicketsNumber				, 
						TicketRouteDestinationID	, TicketClassID				, TicketsEveryYears				, TicketsAllowEncash		, TicketsFixedPaidAmount	, 
						TicketsPaidPercentage		, EOSDaysDuration			, EOSAmountDuration				, EOSLastDateCalculation	, 
						EOSExcludedDuration			, EOSPaid					, EOSLastPaidDate				, LastUpdate				, LastCalculatedSalary		, 
						LayoffDate					, NationalityID				, DateOfBirth					, CountryOfBirth			, ReligionID				,
						GenderID					, BloodTypeID				, MaritalStatusID				, NonSmoker					, SponsorID					,
						HomeCountryID				, HomeCountryAddress		, HomeCountryPhone				, HomeCountryMobile			, HomeCountryEmail			,
						WorkCountryID				, WorkCountryAddress		, WorkCountryPhone				, WorkCountryMobile			, WorkCountryEmail			,
						SocialSecurityNumber		, SocialSecurityJoinDate	, SocialSecurityCanceledDate	, SocialSecurityNote		, EntryNo					,
						EntryDate					, EntryPortPassID			, ExitDate						, SalaryPaymentMethodID		, SalaryTransferFeesAmount	,
						IqamaProfessionID			, TicketsBalanceNumber		, TicketsBalanceAmount			, LayoffID					, FinalClearanceID			, 
						AllowWebCheckin				, Image						, CreatedUser					, CreatedDate				, 
						PostedUser					, PostedDate				)
				SELECT	CompanyID					, ISNULL(Code, '****')		, NationalID					, UserID					, EmpCompanyID				,
						CurrencyID					, EmpStatusID				, PayrollSuspended				, UnderLayoffProcessing		,
						FullNameAr					, FirstNameAr				, SecondNameAr					, ThirdNameAr				, FamilyNameAr				, 
						FullNameEn					, FirstNameEn				, SecondNameEn					, ThirdNameEn				, FamilyNameEn				,
						OrgID						, PositionID				, EmpGroupID					, ProjectID					, CalendarID				,
						AutoFillTimeSheet			, TimesheetManagerID		, ApplicantID					, InterviewID				, RankID					, 
						GradeID, GradeUpdated		, ContractNo				, ContractDate					, ContractTypeID			, 
						ContractDurationID			, ContractDuration			, ContractStartDate				, ContractEndDate			,	 
						ContractValidUntil			, StartWorkDateExpected		, StartWorkDate					, ProbationDurationID		, PermanentDate				,
						BasicSalary					, TotalPackage				, WorkingHours					, HourlyRate				, BussTripGroupID			, 
						LeaveTypeID					, OverTimeTypeID			, LayoffTypeID					, VacationGroupID			, TicketsNumber				, 
						TicketRouteDestinationID	, TicketClassID				, TicketsEveryYears				, TicketsAllowEncash		, TicketsFixedPaidAmount	, 
						TicketsPaidPercentage		, EOSDaysDuration			, EOSAmountDuration				, EOSLastDateCalculation	, 
						EOSExcludedDuration			, EOSPaid					, EOSLastPaidDate				, LastUpdate				, LastCalculatedSalary		, 
						LayoffDate					, NationalityID				, DateOfBirth					, CountryOfBirth			, ReligionID				,
						GenderID					, BloodTypeID				, MaritalStatusID				, NonSmoker					, SponsorID					,
						HomeCountryID				, HomeCountryAddress		, HomeCountryPhone				, HomeCountryMobile			, HomeCountryEmail			,
						WorkCountryID				, WorkCountryAddress		, WorkCountryPhone				, WorkCountryMobile			, WorkCountryEmail			,
						SocialSecurityNumber		, SocialSecurityJoinDate	, SocialSecurityCanceledDate	, SocialSecurityNote		, EntryNo					,
						EntryDate					, EntryPortPassID			, ExitDate						, SalaryPaymentMethodID		,SalaryTransferFeesAmount	,
						IqamaProfessionID			, TicketsBalanceNumber		, TicketsBalanceAmount			, LayoffID					, FinalClearanceID			, 
						AllowWebCheckin				, Image						, @UserID						, GETDATE()					,
						PostedUser					, PostedDate
					FROM DevImportEmployee
				WHERE ID = @EmpID_Trans

				SET @EmpID	= SCOPE_IDENTITY()

				EXECUTE HrEmpTable_Create NULL , @EmpID , @CompanyID , @UserID , @LanguageID

				SELECT @EmpCode = Code
					FROM InvProducts
				WHERE ID = @EmpID

				UPDATE DevImportEmployee
					SET Code = @EmpCode
				WHERE ID = @EmpID_Trans

				FETCH NEXT FROM DevEmployee INTO @EmpID_Trans 
	
			END
			CLOSE DevEmployee
			DEALLOCATE DevEmployee
		END

		UPDATE DevImport
			SET Status = 'Published'
		WHERE ID = @ID

	END
	ELSE	
	BEGIN

		SET @ErrorMessage = 'Status should be Created'
		
		IF @LanguageID=2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenCostsheetAssets_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostsheetAssets_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID							INT						DECLARE @JobRoleID				INT
	DECLARE @FAID									INT						DECLARE @BOQCategoryID			INT
	DECLARE @CostsheetStatusID						VARCHAR(50)

	DECLARE @Qty									DECIMAL(18,6)			DECLARE @UnitCost				DECIMAL(18,6)
	DECLARE @TotalCost								DECIMAL(18, 6)			DECLARE @DepreciationCost		DECIMAL(18, 6)		
	DECLARE @EstimatedHours							DECIMAL(18, 6)			DECLARE @TotalAllocatedCost		DECIMAL(18, 6)
	DECLARE @EstimatedDays							DECIMAL(18, 6)			DECLARE @Usage					DECIMAL(18, 6)
	DECLARE @DepreciationYears						DECIMAL(18,6)			DECLARE @AcquisitionAmount		DECIMAL(18,6)
	DECLARE @RemainingQty							DECIMAL(18,6)			DECLARE @RemainingAmount		DECIMAL(18,6)
	DECLARE @ConsumedQty							DECIMAL(18,6)			DECLARE @ConsumedAmount			DECIMAL(18,6)
	DECLARE	@MainCurrencyTotalAllocatedCost			DECIMAL(18,6)

	DECLARE @NetTotal								DECIMAL(18, 6)			
	DECLARE @SiteID									INT						DECLARE @StoreID				INT

	DECLARE @NetTotal_Details						DECIMAL(18, 6)			DECLARE @Qty_Details			DECIMAL(18,6)

	DECLARE @DescriptionEn							VARCHAR(50)				DECLARE	@DescriptionAr			VARCHAR(50)

	DECLARE @EstimationDate							DATE	
			
	DECLARE @CurrencyID								VARCHAR(4)				DECLARE	@MainCurrencyID			VARCHAR(4)
	DECLARE @ExchangeRate							DECIMAL(18,6)

	DECLARE	@TransID								INT						DECLARE	@CountID				INT	
		
	DECLARE @ErrorMessage							VARCHAR(250)	

	SELECT	@CostSheetID		= CostSheetID					, @JobRoleID		= JobRoleID					, 
			@FAID				= FAID							, @Qty				= ISNULL(Qty,0)				, 
			@UnitCost			= ISNULL(UnitCost,0)			, @TotalCost		= ISNULL(TotalCost,0)		, 
			@EstimatedHours		= ISNULL(EstimatedHours,0)		, @Usage			= ISNULL(Usage,0)			, 
			@DepreciationCost	= ISNULL(DepreciationCost,0)	, @EstimatedDays	= ISNULL(EstimatedDays,0)	, 
			@DescriptionEn		= DescriptionEn					, @DescriptionAr	= DescriptionAr				,
			@ConsumedQty		= ISNULL(ConsumedQty,0)			, @ConsumedAmount	= ISNULL(ConsumedAmount,0)	,
			@TotalAllocatedCost	= ISNULL(TotalAllocatedCost	,0)	, @CurrencyID		= CurrencyID
		FROM GenCostsheetAssets
	WHERE ID = @ID

	SELECT @EstimationDate = EstimationDate
		FROM GencostSheets 
	WHERE ID = @CostSheetID

	SET @DepreciationYears = 0
	SET @AcquisitionAmount = 0

	SELECT	@DepreciationYears	= ISNULL(DepreciationYears,0)	,
			@AcquisitionAmount	= ISNULL(AcquisitionAmount,0)
		FROM FATable
	WHERE ID = @FAID

	IF @UnitCost = 0
		SET @UnitCost = @AcquisitionAmount

	IF @Usage = 0
		SET @Usage = @DepreciationYears * 360

	SET @TotalCost		= 0

	SET @TotalCost		= ISNULL(@UnitCost,0) * ISNULL(@Qty,0)

	IF @ConsumedQty <= 0
		SET @ConsumedQty = 0

	IF @ConsumedAmount <= 0
		SET @ConsumedAmount = 0


	SET @DepreciationCost	= 0
	SET @DepreciationCost	= @TotalCost / @Usage

	SET @TotalAllocatedCost	= 0

	SET @TotalAllocatedCost	= @DepreciationCost * @EstimatedDays

	SET @TotalCost				= DBO.Currency_GetRoundedValue(@TotalCost			, @CurrencyID, -1)

	SET @DepreciationCost		= DBO.Currency_GetRoundedValue(@DepreciationCost	, @CurrencyID, -1)

	SET @TotalAllocatedCost		= DBO.Currency_GetRoundedValue(@TotalAllocatedCost	, @CurrencyID, -1)

	SET @RemainingQty		= @Qty - @ConsumedQty
	SET @RemainingAmount	= @TotalCost - @ConsumedAmount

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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @EstimationDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE GenCostsheetAssets
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate				
		WHERE ID = @ID

	END
	--############# Currency #################

	SET @MainCurrencyTotalAllocatedCost = 0
	SET @MainCurrencyTotalAllocatedCost = @TotalAllocatedCost * @ExchangeRate

	UPDATE GenCostsheetAssets
		SET TotalCost						= ISNULL(@TotalCost			,0)	,
			RemainingQty					= ISNULL(@RemainingQty		,0)	,
			RemainingAmount					= ISNULL(@RemainingAmount	,0)	,
			ConsumedQty						= ISNULL(@ConsumedQty		,0)	,
			ConsumedAmount					= ISNULL(@ConsumedAmount	,0)	,
			Usage							= ISNULL(@Usage				,0)	,
			UnitCost						= ISNULL(@UnitCost			,0)	,
			DepreciationCost				= ISNULL(@DepreciationCost	,0)	,
			TotalAllocatedCost				= ISNULL(@TotalAllocatedCost,0)	,
			MainCurrencyTotalAllocatedCost	= @MainCurrencyTotalAllocatedCost
	WHERE ID = @ID

	--## GenCostsheetAssetsDetails ##-- START
		
		UPDATE GenCostsheetAssetsDetails
			SET	--FAID			= @FAID				,
				--JobRoleID		= @JobRoleID		,	
				--DescriptionEn	= @DescriptionEn	,
			--	DescriptionAr	= @DescriptionAr	,
				CostsheetID		= @CostSheetID
		WHERE CostsheetAssetID = @ID

		DECLARE GenCostsheetAssetsDetails CURSOR FOR 
		SELECT  ID 
			FROM GenCostsheetAssetsDetails
		WHERE CostsheetAssetID = @ID
				
		OPEN GenCostsheetAssetsDetails 
		FETCH NEXT FROM GenCostsheetAssetsDetails INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			EXECUTE GenCostsheetAssetsDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM GenCostsheetAssetsDetails INTO @TransID

		END
		CLOSE GenCostsheetAssetsDetails
		DEALLOCATE GenCostsheetAssetsDetails
		--## GenCostsheetAssetsDetails ##-- END	

		SET @CountID = 0

		SELECT  @CountID = COUNT(ID) 
			FROM GenCostsheetAssetsDetails
		WHERE CostsheetAssetID = @ID

		IF ISNULL(@CountID,0) > 0
		BEGIN

			SET @TotalCost						= 0
			SET @RemainingQty					= 0
			SET @RemainingAmount				= 0
			SET @ConsumedQty					= 0
			SET @ConsumedAmount					= 0
			SET @Usage							= 0
			SET @UnitCost						= 0
			SET @DepreciationCost				= 0
			SET @TotalAllocatedCost				= 0
			SET @MainCurrencyTotalAllocatedCost	= 0
													
			SELECT	@TotalCost						= ISNULL( SUM(TotalCost						) ,0)	,
					@RemainingQty					= ISNULL( SUM(RemainingQty					) ,0)	,
					@RemainingAmount				= ISNULL( SUM(RemainingAmount				) ,0)	,
					@ConsumedQty					= ISNULL( SUM(ConsumedQty					) ,0)	,
					@ConsumedAmount					= ISNULL( SUM(ConsumedAmount				) ,0)	,
					@Usage							= ISNULL( SUM(Usage							) ,0)	,
					@UnitCost						= ISNULL( SUM(UnitCost						) ,0)	,
					@DepreciationCost				= ISNULL( SUM(DepreciationCost				) ,0)	,
					@TotalAllocatedCost				= ISNULL( SUM(TotalAllocatedCost			) ,0)	,
					@MainCurrencyTotalAllocatedCost	= ISNULL( SUM(MainCurrencyTotalAllocatedCost) ,0)	,
					@Qty							= ISNULL( SUM(Qty							) ,0)
				FROM GenCostsheetAssetsDetails 						
			WHERE CostsheetAssetID = @ID 

			UPDATE GenCostsheetAssets
				SET TotalCost						= ISNULL(@TotalCost							,0)		,
					RemainingQty					= ISNULL(@RemainingQty						,0)		,
					RemainingAmount					= ISNULL(@RemainingAmount					,0)		,
					ConsumedQty						= ISNULL(@ConsumedQty						,0)		,
					ConsumedAmount					= ISNULL(@ConsumedAmount					,0)		,
					Usage							= ISNULL(@Usage								,0)		,
					UnitCost						= ISNULL(@UnitCost							,0)		,
					DepreciationCost				= ISNULL(@DepreciationCost					,0)		,
					TotalAllocatedCost				= ISNULL(@TotalAllocatedCost				,0)		,
					MainCurrencyTotalAllocatedCost	= ISNULL( @MainCurrencyTotalAllocatedCost	,0)		,
					Qty								= @Qty
			WHERE ID = @ID

		END

END



-- SQL_STORED_PROCEDURE GenCostsheetAssetsDetails_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostsheetAssetsDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID			INT						DECLARE @JobRoleID				INT
	DECLARE @FAID					INT						DECLARE @BOQCategoryID			INT
	DECLARE @CostsheetStatusID		VARCHAR(50)

	DECLARE @Qty					DECIMAL(18,6)			DECLARE @UnitCost				DECIMAL(18,6)
	DECLARE @TotalCost				DECIMAL(18, 6)			DECLARE @DepreciationCost		DECIMAL(18, 6)		
	DECLARE @EstimatedHours			DECIMAL(18, 6)			DECLARE @TotalAllocatedCost		DECIMAL(18, 6)
	DECLARE @EstimatedDays			DECIMAL(18, 6)			DECLARE @Usage					DECIMAL(18, 6)
	DECLARE @DepreciationYears		DECIMAL(18,6)			DECLARE @AcquisitionAmount		DECIMAL(18,6)

	DECLARE @NetTotal				DECIMAL(18, 6)			
	DECLARE @SiteID					INT						DECLARE @StoreID				INT
	DECLARE @RemainingQty			DECIMAL(18,6)			DECLARE @RemainingAmount		DECIMAL(18,6)
	DECLARE @ConsumedQty			DECIMAL(18,6)			DECLARE @ConsumedAmount			DECIMAL(18,6)

	DECLARE @EstimatedStartDate		DATE					DECLARE @EstimatedEndDate		DATE

	DECLARE @CurrencyID				VARCHAR(4)				DECLARE	@MainCurrencyID			VARCHAR(4)
	DECLARE @TransCount				INT	

	DECLARE @CostsheetAssetID		INT	
			
	DECLARE @ErrorMessage			VARCHAR(250)	

	SELECT	@CostSheetID			= CostSheetID						, @JobRoleID			= JobRoleID					, 
			@FAID					= FAID								, @Qty					= ISNULL(Qty,0)				, 
			@UnitCost				= ISNULL(UnitCost,0)				, @TotalCost			= ISNULL(TotalCost,0)		, 
			@EstimatedHours			= ISNULL(EstimatedHours,0)			, @Usage				= ISNULL(Usage,0)			, 
			@DepreciationCost		= ISNULL(DepreciationCost,0)		, @EstimatedDays		= ISNULL(EstimatedDays,0)	, 
			@EstimatedStartDate		= EstimatedStartDate				, @EstimatedEndDate		= EstimatedEndDate			,
			@CostsheetAssetID		= CostsheetAssetID					,
			@ConsumedQty			= ISNULL(ConsumedQty,0)				, @ConsumedAmount		= ISNULL(ConsumedAmount,0)	,
			@TotalAllocatedCost		= ISNULL(TotalAllocatedCost	,0)		, @CurrencyID			= CurrencyID
		FROM GenCostsheetAssetsDetails
	WHERE ID = @ID

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Please Fill Estimated Start Date And Estimated End Date ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetAssetsDetails
	WHERE CostsheetAssetID							= @CostsheetAssetID
		AND ID										<> @ID
		AND ( CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	--IF ISNULL(@TransCount, 0) > 0
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetAssetID)
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets  :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetAssetID)

	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID										= @CostSheetID
		AND (	CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting WithMain Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @DepreciationYears = 0
	SET @AcquisitionAmount = 0

	SELECT	@DepreciationYears	= ISNULL(DepreciationYears,0)	,
			@AcquisitionAmount	= ISNULL(AcquisitionAmount,0)
		FROM FATable
	WHERE ID = @FAID

	IF @UnitCost = 0
		SET @UnitCost = @AcquisitionAmount

	IF @Usage = 0
		SET @Usage = @DepreciationYears * 360

	SET @TotalCost		= 0

	SET @TotalCost		= ISNULL(@UnitCost,0) * ISNULL(@Qty,0)

	SET @DepreciationCost	= 0
	SET @DepreciationCost	= @TotalCost / @Usage

	SET @TotalAllocatedCost	= 0

	SET @TotalAllocatedCost	= @DepreciationCost * @EstimatedDays

	SET @TotalCost				= DBO.Currency_GetRoundedValue(@TotalCost			, @CurrencyID, -1)

	SET @DepreciationCost		= DBO.Currency_GetRoundedValue(@DepreciationCost	, @CurrencyID, -1)

	SET @TotalAllocatedCost		= DBO.Currency_GetRoundedValue(@TotalAllocatedCost	, @CurrencyID, -1)

	IF @ConsumedQty <= 0
		SET @ConsumedQty = 0
	IF @ConsumedAmount <= 0
		SET @ConsumedAmount = 0

	SET @RemainingQty		= @Qty - @ConsumedQty
	SET @RemainingAmount	= @TotalCost - @ConsumedAmount

	UPDATE GenCostsheetAssetsDetails
		SET TotalCost			= ISNULL(@TotalCost			,0)	,
			Usage				= ISNULL(@Usage				,0)	,
			UnitCost			= ISNULL(@UnitCost			,0)	,
			RemainingQty		= ISNULL(@RemainingQty		,0)	,
			RemainingAmount		= ISNULL(@RemainingAmount	,0)	,
			ConsumedQty			= ISNULL(@ConsumedQty		,0)	,
			ConsumedAmount		= ISNULL(@ConsumedAmount	,0)	,
			DepreciationCost	= ISNULL(@DepreciationCost	,0)	,
			TotalAllocatedCost	= ISNULL(@TotalAllocatedCost,0)
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GenCostsheetBOQ_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetBOQ_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID								INT							DECLARE @ProductGroupID			INT
	DECLARE @ProductID									INT							DECLARE @BOQCategoryID			INT
	DECLARE @CostsheetStatusID							VARCHAR(50)

	DECLARE @Qty										DECIMAL(18,6)							
	DECLARE @InvProductCost								DECIMAL(18, 6)				DECLARE @InvTotalProductCost	DECIMAL(18, 6)
	DECLARE @ProductCost								DECIMAL(18, 6)				DECLARE @TotalProductCost		DECIMAL(18, 6)		
	DECLARE @NetTotalCost								DECIMAL(18, 6)				DECLARE @CostsheetDate			DATE
	DECLARE @NetTotal									DECIMAL(18, 6)				DECLARE @SaleAmount				DECIMAL(18, 6)
	DECLARE @MarkupPercentage							DECIMAL(18, 6)				DECLARE @DiscountAmount			DECIMAL(18, 6)	
	DECLARE @CostsheetMarkup							DECIMAL(18, 6)				DECLARE @MarkupAmount			DECIMAL(18, 6)	
	DECLARE @NetTotalSalesAfterDiscount					DECIMAL(18, 6)				DECLARE @NetTotalSales			DECIMAL(18,6)
	DECLARE @MarginPercentage							DECIMAL(18,6)				DECLARE @MarkupPercentage_PG	DECIMAL(18,6)		
	DECLARE @SiteID										INT							DECLARE @StoreID				INT
	DECLARE @CRMAccountID								INT							DECLARE @CustID					INT
	DECLARE @MainCurrencyNetTotalSalesAfterDiscount		DECIMAL(18, 6)

	DECLARE	@DiscountPercentage							DECIMAL(18,6)				DECLARE @DiscountPerUnit		DECIMAL(18,6)
	DECLARE	@DiscountTotal								DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount						DECIMAL(18,6)				DECLARE	@NetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @Qty_Details								DECIMAL(18,6)

	DECLARE @AvailableQty								DECIMAL(18,6)
	DECLARE @LocationID									INT							DECLARE @RackID					INT
	DECLARE @ShelfID									INT							DECLARE @BinID					INT
	DECLARE @UOMID										INT					

	DECLARE @SalesMarginAmount							DECIMAL(18,6)				DECLARE @ManualMarkup			BIT
	
	DECLARE @EstimationDate								DATE	

	DECLARE @CurrencyID									VARCHAR(4)					DECLARE	@MainCurrencyID			VARCHAR(4)
	DECLARE @ExchangeRate								DECIMAL(18,6)

	DECLARE	@WBSCode									VARCHAR(50)	
	DECLARE @DescriptionEn								VARCHAR(50)					DECLARE	@DescriptionAr			VARCHAR(50)

	DECLARE	@TransID									INT							DECLARE @CountID				INT
				
	DECLARE @ErrorMessage								VARCHAR(250)	

	SELECT	@CostSheetID			= CostSheetID							, @ProductGroupID		= ProductGroupID						, 
			@ProductID				= ProductID								, @BOQCategoryID		= BOQCategoryID							, 
			@Qty					= ISNULL( Qty,0)						, @ProductCost			= ISNULL(ProductCost,0)				, 
			@SiteID					= SiteID								, @StoreID				= StoreID								,
			@NetTotalCost			= ISNULL( NetTotalCost,0)				, @MarkupPercentage		= ISNULL(CSR.MarkupPercentage,0)		,
			@CostsheetMarkup		= ISNULL(CS.MarkupPercentage,0)			, 			 
			@MarkupAmount			= ISNULL(MarkupAmount,0)				, --@DiscountAmount		= ISNULL(DiscountAmount,0)				, 
			@CostsheetStatusID		= Cs.CostsheetStatusID					, @SaleAmount			= ISNULL(SaleAmount,0)					,
			@DiscountPercentage		= ISNULL(CSR.DiscountPercentage	, 0)	, @DiscountPerUnit		= ISNULL(CSR.DiscountPerUnit	, 0)	,	
			@DiscountTotal			= ISNULL(CSR.DiscountTotal		, 0)	, @WBSCode				= WBSCode								 ,
			@CurrencyID				= CSR.CurrencyID	
		FROM GenCostsheetBOQ CSR
			INNER JOIN GenCostsheets CS ON CSR.CostsheetID = CS.ID 
	WHERE CSR.ID = @ID

	SELECT @EstimationDate = EstimationDate
		FROM GencostSheets 
	WHERE ID = @CostSheetID

	SET @CostsheetDate = GETDATE()

	--UPDATE SOW
	--	SET SOW.MarkupPercentage	= ISNULL(PG.MarkupPercentage,0)
	--		FROM GenCostsheetBOQ			SOW 
	--			INNER JOIN InvProductGroups PG ON SOW.ProductGroupID = PG.ID
	--WHERE SOW.ID						= @ID
	--  AND ISNULL(@CostsheetMarkup,0)	= 0
	--  AND ISNULL(ManualMarkup,0)		= 0
	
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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @EstimationDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE GenCostsheetBOQ
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate				
		WHERE ID = @ID

	END
	--############# Currency #################

	SET @InvProductCost			= 0
	SET @InvTotalProductCost	= 0
	SET @TotalProductCost		= 0

	IF @ProductID IS NOT NULL
	BEGIN

		EXECUTE InvProducts_GetCosting_NEW	@ProductID			, @Qty			, @SiteID				,
											@StoreID			, 0				, @CostsheetDate		,
											@CompanyID			, @UserID		, @LanguageID			,
											@InvProductCost		OUTPUT		,
											@TotalProductCost	OUTPUT		, @ErrorMessage OUTPUT
	
		SET @AvailableQty = 0

		SELECT @AvailableQty = DBO.InvProduct_GetAvailableQtyByUOM	(	@ProductID		, @SiteID		, @StoreID	, @LocationID	, 
																		@RackID			, @ShelfID		, @BinID	, @UOMID		,
																		@CostsheetDate	, @CompanyID
																	)
	END

	IF @ProductCost > 0 
	BEGIN
		SET @TotalProductCost = 0
		SET @TotalProductCost = @ProductCost * @Qty
	END

	IF @ProductCost <= 0
		SET @ProductCost = @InvProductCost

	SET @NetTotalBeforeDiscount	= 0
	SET @NetTotalAfterDiscount	= 0

	IF @SaleAmount <= 0 
	BEGIN

		SET	@SaleAmount			= 0
		SET	@MarkupPercentage	= 0 
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END

	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET	@MarkupPercentage	= 0 

	END

	SET @NetTotalBeforeDiscount	= @SaleAmount * @Qty
	SET @DiscountTotal			= 0

	IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
		SET @DiscountPercentage = 0

	IF @SaleAmount > 0 AND @Qty > 0 AND (@DiscountPerUnit > 0 OR @DiscountPercentage > 0)
	BEGIN

		IF @DiscountPercentage > 0
			SET @DiscountPerUnit = 0

		IF @DiscountPerUnit > 0 AND @DiscountPercentage = 0
		BEGIN
		
			SET @DiscountPercentage = @DiscountPerUnit * 100 / @SaleAmount
			
		END	
		ELSE IF @DiscountPercentage > 0 AND @DiscountPerUnit = 0
		BEGIN
			
			SET @DiscountPerUnit = @SaleAmount * @DiscountPercentage / 100
			
		END

	END

	SET @DiscountTotal				= @DiscountPerUnit	* @Qty
	SET @NetTotalSalesAfterDiscount = @NetTotalBeforeDiscount - @DiscountTotal

	--SET @MarkupPercentage = 0

	--SET @MarkupPercentage	= ((@NetTotalBeforeDiscount - @TotalProductCost ) / @TotalProductCost ) * 100

	--IF ISNULL(@MarkupPercentage, 0) > 0
	--	SET @MarkupAmount = (@MarkupPercentage / 100) * @TotalProductCost
		
	--SET @NetTotalSalesAfterDiscount = (@MarkupAmount + @NetTotalBeforeDiscount) - @DiscountTotal

	--IF @NetTotalSalesAfterDiscount	> 0
	--	SET @MarginPercentage	= (ISNULL(@NetTotalSalesAfterDiscount,0) - ISNULL(@TotalProductCost,0)) / ISNULL(@NetTotalSalesAfterDiscount,0) * 100 


	--SET @SalesMarginAmount		= ISNULL(@MarginPercentage,0) * ISNULL(@NetTotalSalesAfterDiscount,0)	/100
	

	IF ABS(@AvailableQty)		< 0.001	SET @AvailableQty = 0
			SET @AvailableQty	= CAST(@AvailableQty AS NUMERIC(18, 6))
	
	IF ABS(@DiscountPerUnit)		< 0.0000001 SET @DiscountPerUnit = 0
			SET	@DiscountPerUnit	= CAST (@DiscountPerUnit AS NUMERIC(18,6))

	SET @MainCurrencyNetTotalSalesAfterDiscount = 0
	SET @MainCurrencyNetTotalSalesAfterDiscount	= @NetTotalSalesAfterDiscount * @ExchangeRate

	SET @SaleAmount									= DBO.Currency_GetRoundedValue(@SaleAmount, @CurrencyID, -1)

	SET @TotalProductCost							= DBO.Currency_GetRoundedValue(@TotalProductCost, @CurrencyID, -1)	

	SET @DiscountPercentage							= DBO.Currency_GetRoundedValue(@DiscountPercentage					, @CurrencyID,-1)

	--SET @DiscountPerUnit							= DBO.Currency_GetRoundedValue(@DiscountPerUnit						, @CurrencyID, 6)

	SET @DiscountTotal								= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID,-1)

	SET @NetTotalBeforeDiscount						= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID,-1)

	SET @NetTotalSalesAfterDiscount					= DBO.Currency_GetRoundedValue(@NetTotalSalesAfterDiscount, @MainCurrencyID, -1)

	SET @MarginPercentage							= DBO.Currency_GetRoundedValue(@MarginPercentage, @MainCurrencyID, -1)

	SET @SalesMarginAmount							= DBO.Currency_GetRoundedValue(@SalesMarginAmount, @MainCurrencyID, -1)

	SET @MainCurrencyNetTotalSalesAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalSalesAfterDiscount, @MainCurrencyID, -1)

	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Discount Total Must Be Less Or Equal Net Total Before Discount - Line ' 
									+ CONVERT(VARCHAR(30) , @ID )
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الإجمالى قبل الخصم فى الصف : ' 
									+ CONVERT(VARCHAR(30) , @ID )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE GenCostsheetBOQ
		SET MarkupAmount							= ISNULL(@MarkupAmount,0)					,
			NetTotalSales							= @NetTotalBeforeDiscount					,
			NetTotalSalesAfterDiscount				= @NetTotalSalesAfterDiscount				,
		--	MarginPercentage						= @MarginPercentage							,
		--	MarkupPercentage						= @MarkupPercentage							, 
			SalesMarginAmount						= @SalesMarginAmount						,
			AvailableQty							= @AvailableQty								,
			DiscountPerUnit							= @DiscountPerUnit							,
			DiscountPercentage						= @DiscountPercentage						,
			DiscountTotal							= @DiscountTotal							, 
			NetTotalCost							= @TotalProductCost							,
			ProductCost								= @ProductCost								,
			ManualMarkup							= ISNULL(ManualMarkup, 0)					,
			MainCurrencyNetTotalSalesAfterDiscount	= @MainCurrencyNetTotalSalesAfterDiscount
	WHERE ID = @ID

	--UPDATE GenCostsheetBOQDetails
	--	SET	--BOQCategoryID	= @BOQCategoryID				,	
	--		--ProductID		= @ProductID					,
	--		--ProductGroupID	= @ProductGroupID				,
	--		--ManualMarkup	= ISNULL(ManualMarkup, 0)		,
	--		--DescriptionEn	= @DescriptionEn				,
	--	--	DescriptionAr	= @DescriptionAr				,
	--		CostsheetID		= @CostSheetID					,
	--		WBSCode			= @WBSCode
	--WHERE CostsheetBOQID = @ID

	DECLARE GenCostsheetBOQDetails CURSOR FOR 
	SELECT  ID 
		FROM GenCostsheetBOQDetails
			WHERE CostsheetBOQID = @ID
				
	OPEN GenCostsheetBOQDetails 
	FETCH NEXT FROM GenCostsheetBOQDetails INTO @TransID 
			
	WHILE @@FETCH_STATUS = 0 
	BEGIN	
			
		EXECUTE GenCostsheetBOQDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
		FETCH NEXT FROM GenCostsheetBOQDetails INTO @TransID

	END
	CLOSE GenCostsheetBOQDetails
	DEALLOCATE GenCostsheetBOQDetails

	SET @CountID		= 0

	SELECT @CountID	 = COUNT(ID)
		FROM GenCostsheetBOQDetails
	WHERE CostsheetBOQID = @ID

	IF @CountID > 0
	BEGIN

		SET @MarkupAmount					= 0
		SET @NetTotalSales					= 0
		SET @NetTotalSalesAfterDiscount		= 0
		SET @MarginPercentage				= 0
		SET @MarkupPercentage				= 0
		SET @SalesMarginAmount				= 0
		SET @AvailableQty					= 0
		SET @DiscountPerUnit				= 0
		SET @DiscountPercentage				= 0
		SET @DiscountTotal					= 0
		SET @NetTotalCost					= 0
		SET @ProductCost					= 0
		SET @ManualMarkup					= 0
		SET @MainCurrencyNetTotalSalesAfterDiscount = 0

		SELECT	@MarkupAmount							= ISNULL(SUM(MarkupAmount				) ,0)				,
				@NetTotalSales							= ISNULL(SUM(NetTotalSales				) ,0)				,
				@NetTotalSalesAfterDiscount				= ISNULL(SUM(NetTotalSalesAfterDiscount	) ,0)				,
				@MarginPercentage						= ISNULL(SUM(MarginPercentage			) ,0)				,
				@MarkupPercentage						= ISNULL(SUM(MarkupPercentage			) ,0)				, 
				@SalesMarginAmount						= ISNULL(SUM(SalesMarginAmount			) ,0)				,
				@AvailableQty							= ISNULL(SUM(AvailableQty				) ,0)				,
				@DiscountPerUnit						= ISNULL(SUM(DiscountPerUnit			) ,0)				,
				@DiscountPercentage						= ISNULL(SUM(DiscountPercentage			) ,0)				,
				@DiscountTotal							= ISNULL(SUM(DiscountTotal				) ,0)				, 
				@NetTotalCost							= ISNULL(SUM(NetTotalCost				) ,0)				,
				@ProductCost							= ISNULL(SUM(ProductCost				) ,0)				,
				@MainCurrencyNetTotalSalesAfterDiscount	= ISNULL(SUM(MainCurrencyNetTotalSalesAfterDiscount),0)		,
				@Qty									= ISNULL(SUM(Qty),0)	
			FROM GenCostsheetBOQDetails
		WHERE CostsheetBOQID = @ID
		
		UPDATE GenCostsheetBOQ
			SET MarkupAmount							= ISNULL(@MarkupAmount,0)					,
				NetTotalSales							= @NetTotalSales							,
				NetTotalSalesAfterDiscount				= @NetTotalSalesAfterDiscount				,
				MarginPercentage						= @MarginPercentage							,
				MarkupPercentage						= @MarkupPercentage							, 
				SalesMarginAmount						= @SalesMarginAmount						,
				AvailableQty							= @AvailableQty								,
				DiscountPerUnit							= @DiscountPerUnit							,
				DiscountPercentage						= @DiscountPercentage						,
				DiscountTotal							= @DiscountTotal							, 
				NetTotalCost							= @TotalProductCost							,
				ProductCost								= @ProductCost								,
				ManualMarkup							= ISNULL(ManualMarkup, 0)					,
				MainCurrencyNetTotalSalesAfterDiscount	= @MainCurrencyNetTotalSalesAfterDiscount	,
				Qty										= @Qty
		WHERE ID = @ID

	END
	--IF ISNULL(@Qty_Details,0) > ISNULL(@Qty,0)
	--BEGIN
			
	--	IF @LanguageID = 1
	--		SET @ErrorMessage = ' Qty In Details Is grater than Qty in main Cost sheet SOW  ' 
										
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = ' Qty In Details Is grater than Qty in main Cost sheet SOW  ' 
										
	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END


END




-- SQL_STORED_PROCEDURE GenCostsheetBOQDetails_Create


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetBOQDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID						INT							DECLARE @ProductGroupID			INT
	DECLARE @ProductID							INT							DECLARE @BOQCategoryID			INT
	DECLARE @CostsheetStatusID					VARCHAR(50)

	DECLARE @Qty								DECIMAL(18,6)							
	DECLARE @InvProductCost						DECIMAL(18, 6)				DECLARE @InvTotalProductCost	DECIMAL(18, 6)
	DECLARE @ProductCost						DECIMAL(18, 6)				DECLARE @TotalProductCost		DECIMAL(18, 6)		
	DECLARE @NetTotalCost						DECIMAL(18, 6)				DECLARE @CostsheetDate			DATE
	DECLARE @NetTotal							DECIMAL(18, 6)				DECLARE @SaleAmount				DECIMAL(18, 6)
	DECLARE @MarkupPercentage					DECIMAL(18, 6)				DECLARE @DiscountAmount			DECIMAL(18, 6)	
	DECLARE @CostsheetMarkup					DECIMAL(18, 6)				DECLARE @MarkupAmount			DECIMAL(18, 6)	
	DECLARE @NetTotalSalesAfterDiscount			DECIMAL(18, 6)				DECLARE @NetTotalSales			DECIMAL(18,6)
	DECLARE @MarginPercentage					DECIMAL(18,6)				DECLARE @MarkupPercentage_PG	DECIMAL(18,6)		
	DECLARE @SiteID								INT							DECLARE @StoreID				INT
	DECLARE @CRMAccountID						INT							DECLARE @CustID					INT

	DECLARE	@DiscountPercentage					DECIMAL(18,6)				DECLARE @DiscountPerUnit		DECIMAL(18,6)
	DECLARE	@DiscountTotal						DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)				DECLARE	@NetTotalAfterDiscount	DECIMAL(18,6)

	DECLARE @EstimatedStartDate					DATE						DECLARE @EstimatedEndDate		DATE

	DECLARE @AvailableQty						DECIMAL(18,6)
	DECLARE @LocationID							INT							DECLARE @RackID					INT
	DECLARE @ShelfID							INT							DECLARE @BinID					INT
	DECLARE @UOMID								INT

	DECLARE @SalesMarginAmount					DECIMAL(18,6)				DECLARE @ManualMarkup			BIT
	DECLARE @CurrencyID							VARCHAR(4)					DECLARE	@MainCurrencyID			VARCHAR(4)
						
	DECLARE @TransCount							INT							DECLARE @CostsheetBOQID			INT
	
	DECLARE	@WBSCode							VARCHAR(50)	
		
	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@CostSheetID			= CostSheetID							, @ProductGroupID		= ProductGroupID						, 
			@ProductID				= ProductID								, @BOQCategoryID		= BOQCategoryID							, 
			@Qty					= ISNULL( Qty,0)						, @ProductCost			= ISNULL(ProductCost,0)					, 
			@SiteID					= SiteID								, @StoreID				= StoreID								,
			@NetTotalCost			= ISNULL( NetTotalCost,0)				, @MarkupPercentage		= ISNULL(CSR.MarkupPercentage,0)		,
			@CostsheetMarkup		= ISNULL(CS.MarkupPercentage,0)			, 
			@EstimatedStartDate		= CSR.EstimatedStartDate				, @EstimatedEndDate		= CSR.EstimatedEndDate					,			 
			@MarkupAmount			= ISNULL(MarkupAmount,0)				, --@DiscountAmount		= ISNULL(DiscountAmount,0)				, 
			@CostsheetStatusID		= Cs.CostsheetStatusID					, @SaleAmount			= ISNULL(SaleAmount,0)					,
			@DiscountPercentage		= ISNULL(CSR.DiscountPercentage	, 0)	, @DiscountPerUnit		= ISNULL(CSR.DiscountPerUnit	, 0)	,	
			@DiscountTotal			= ISNULL(CSR.DiscountTotal		, 0)	, @CostsheetBOQID		= CostsheetBOQID						,
			@CurrencyID				= CSR.CurrencyID						, @WBSCode				= CS.WBSCode	
		FROM GenCostsheetBOQDetails CSR
			INNER JOIN GenCostsheets CS ON CSR.CostSheetID = CS.ID 
	WHERE CSR.ID = @ID

	SET @CostsheetDate = GETDATE()

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Please Fill Estimated Start Date And Estimated End Date ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetBOQDetails
	WHERE CostsheetBOQID							= @CostsheetBOQID
		AND ID										<> @ID
		AND ( CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	--IF ISNULL(@TransCount, 0) > 0
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetBOQID)
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets  :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetBOQID)

	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID										= @CostSheetID
		AND (	CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And  Estimated End Date  In SOW conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date In SOW conflicting WithMain Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END


	UPDATE SOW
		SET SOW.MarkupPercentage = ISNULL(PG.MarkupPercentage,0)
			FROM GenCostsheetBOQDetails		SOW 
				INNER JOIN InvProductGroups PG ON SOW.ProductGroupID = PG.ID
	WHERE SOW.ID						= @ID
	  AND ISNULL(@CostsheetMarkup,0)	= 0
	  AND ISNULL(ManualMarkup,0)		= 0
	
	
	--UPDATE GenCostsheetBOQ
	--	SET MarkupPercentage = ISNULL(@CostsheetMarkup,0)		
	--WHERE ID = @ID
	--  AND ISNULL(@CostsheetMarkup,0)	> 0
	--  AND ISNULL(ManualMarkup,0)		= 0
		
	--SELECT @MarkupPercentage = ISNULL(MarkupPercentage,0) 
	--	FROM GenCostsheetBOQ 
	--WHERE ID = @ID

	SET @InvProductCost			= 0
	SET @InvTotalProductCost	= 0
	SET @TotalProductCost		= 0

	EXECUTE InvProducts_GetCosting_NEW			@ProductID			, @Qty			, @SiteID				,
												@StoreID			, 0				, @CostsheetDate		,
												@CompanyID			, @UserID		, @LanguageID			,
												@InvProductCost			OUTPUT		,
												@TotalProductCost		OUTPUT		, @ErrorMessage OUTPUT
	
	SET @AvailableQty = 0

	SELECT @AvailableQty = DBO.InvProduct_GetAvailableQtyByUOM	(	@ProductID		, @SiteID		, @StoreID	, @LocationID	, 
																	@RackID			, @ShelfID		, @BinID	, @UOMID		,
																	@CostsheetDate	, @CompanyID
																)
	
	IF @ProductCost > 0 
	BEGIN
		SET @TotalProductCost = 0
		SET @TotalProductCost = @ProductCost * @Qty
	END

	IF @ProductCost <= 0
		SET @ProductCost = @InvProductCost

	SET @NetTotalBeforeDiscount	= 0
	SET @NetTotalAfterDiscount	= 0

	IF @SaleAmount <= 0 
	BEGIN

		SET	@SaleAmount			= 0
		SET	@MarkupPercentage	= 0 
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END

	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET	@MarkupPercentage	= 0 

	END

	SET @NetTotalBeforeDiscount	= @SaleAmount * @Qty
	SET @DiscountTotal			= 0

	IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
		SET @DiscountPercentage = 0

	IF @SaleAmount > 0 AND @Qty > 0 AND (@DiscountPerUnit > 0 OR @DiscountPercentage > 0)
	BEGIN

		IF @DiscountPercentage > 0
			SET @DiscountPerUnit = 0

		IF @DiscountPerUnit > 0 AND @DiscountPercentage = 0
		BEGIN
		
			SET @DiscountPercentage = @DiscountPerUnit * 100 / @SaleAmount
			
		END	
		ELSE IF @DiscountPercentage > 0 AND @DiscountPerUnit = 0
		BEGIN
			
			SET @DiscountPerUnit = @SaleAmount * @DiscountPercentage / 100
			
		END

	END

	SET @DiscountTotal				= @DiscountPerUnit	* @Qty
	SET @NetTotalSalesAfterDiscount = @NetTotalBeforeDiscount - @DiscountTotal
	------Stooped by samah 
	--SET @MarkupPercentage = 0

	--SET @MarkupPercentage	= ((@NetTotalBeforeDiscount - @TotalProductCost ) / @TotalProductCost ) * 100

	--IF ISNULL(@MarkupPercentage, 0) > 0
	--	SET @MarkupAmount = (@MarkupPercentage / 100) * @TotalProductCost
		
	----SET @NetTotalSalesAfterDiscount = (@MarkupAmount + @NetTotalBeforeDiscount) - @DiscountTotal

	--IF @NetTotalSalesAfterDiscount	> 0
	--	SET @MarginPercentage	= (ISNULL(@NetTotalSalesAfterDiscount,0) - ISNULL(@TotalProductCost,0)) / ISNULL(@NetTotalSalesAfterDiscount,0) * 100 


	--SET @SalesMarginAmount		= ISNULL(@MarginPercentage,0) * ISNULL(@NetTotalSalesAfterDiscount,0)	/100
	------------------

	IF ABS(@AvailableQty)		< 0.001	SET @AvailableQty = 0
			SET @AvailableQty	= CAST(@AvailableQty AS NUMERIC(18, 6))
	
	IF ABS(@DiscountPerUnit)		< 0.0000001 SET @DiscountPerUnit = 0
			SET	@DiscountPerUnit	= CAST (@DiscountPerUnit AS NUMERIC(18,6))

	SET @SaleAmount						= DBO.Currency_GetRoundedValue(@SaleAmount, @CurrencyID, -1)

	SET @TotalProductCost				= DBO.Currency_GetRoundedValue(@TotalProductCost, @CurrencyID, -1)	

	SET @DiscountPercentage				= DBO.Currency_GetRoundedValue(@DiscountPercentage					, @CurrencyID,-1)

	--SET @DiscountPerUnit				= DBO.Currency_GetRoundedValue(@DiscountPerUnit						, @CurrencyID, 6)

	SET @DiscountTotal					= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID,-1)

	SET @NetTotalBeforeDiscount			= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID,-1)

	SET @NetTotalSalesAfterDiscount		= DBO.Currency_GetRoundedValue(@NetTotalSalesAfterDiscount, @MainCurrencyID, -1)

	SET @MarginPercentage				= DBO.Currency_GetRoundedValue(@MarginPercentage, @MainCurrencyID, -1)

	SET @SalesMarginAmount				= DBO.Currency_GetRoundedValue(@SalesMarginAmount, @MainCurrencyID, -1)

	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Discount Total Must Be Less Or Equal Net Total Before Discount - Line ' 
									+ CONVERT(VARCHAR(30) , @ID )
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الإجمالى قبل الخصم فى الصف : ' 
									+ CONVERT(VARCHAR(30) , @ID )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE GenCostsheetBOQDetails
		SET MarkupAmount				= ISNULL(@MarkupAmount,0)		,
			NetTotalSales				= @NetTotalBeforeDiscount		,
			NetTotalSalesAfterDiscount	= @NetTotalSalesAfterDiscount	,
	--		MarginPercentage			= @MarginPercentage				,
	--		MarkupPercentage			= @MarkupPercentage				, 
			SalesMarginAmount			= @SalesMarginAmount			,
			AvailableQty				= @AvailableQty					,
			DiscountPerUnit				= @DiscountPerUnit				,
			DiscountPercentage			= @DiscountPercentage			,
			DiscountTotal				= @DiscountTotal				, 
			NetTotalCost				= @TotalProductCost				,
			ProductCost					= @ProductCost					,
			ManualMarkup				= ISNULL(ManualMarkup, 0)		--,
		---	WBSCode						= @WBSCode
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE GenCostsheetBOQDetailsBackup_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
Create  PROCEDURE[dbo].[GenCostsheetBOQDetailsBackup_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID						INT							DECLARE @ProductGroupID			INT
	DECLARE @ProductID							INT							DECLARE @BOQCategoryID			INT
	DECLARE @CostsheetStatusID					VARCHAR(50)

	DECLARE @Qty								DECIMAL(18,6)							
	DECLARE @InvProductCost						DECIMAL(18, 6)				DECLARE @InvTotalProductCost	DECIMAL(18, 6)
	DECLARE @ProductCost						DECIMAL(18, 6)				DECLARE @TotalProductCost		DECIMAL(18, 6)		
	DECLARE @NetTotalCost						DECIMAL(18, 6)				DECLARE @CostsheetDate			DATE
	DECLARE @NetTotal							DECIMAL(18, 6)				DECLARE @SaleAmount				DECIMAL(18, 6)
	DECLARE @MarkupPercentage					DECIMAL(18, 6)				DECLARE @DiscountAmount			DECIMAL(18, 6)	
	DECLARE @CostsheetMarkup					DECIMAL(18, 6)				DECLARE @MarkupAmount			DECIMAL(18, 6)	
	DECLARE @NetTotalSalesAfterDiscount			DECIMAL(18, 6)				DECLARE @NetTotalSales			DECIMAL(18,6)
	DECLARE @MarginPercentage					DECIMAL(18,6)				DECLARE @MarkupPercentage_PG	DECIMAL(18,6)		
	DECLARE @SiteID								INT							DECLARE @StoreID				INT
	DECLARE @CRMAccountID						INT							DECLARE @CustID					INT

	DECLARE	@DiscountPercentage					DECIMAL(18,6)				DECLARE @DiscountPerUnit		DECIMAL(18,6)
	DECLARE	@DiscountTotal						DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)				DECLARE	@NetTotalAfterDiscount	DECIMAL(18,6)

	DECLARE @EstimatedStartDate					DATE						DECLARE @EstimatedEndDate		DATE

	DECLARE @AvailableQty						DECIMAL(18,6)
	DECLARE @LocationID							INT							DECLARE @RackID					INT
	DECLARE @ShelfID							INT							DECLARE @BinID					INT
	DECLARE @UOMID								INT

	DECLARE @SalesMarginAmount					DECIMAL(18,6)				DECLARE @ManualMarkup			BIT
	DECLARE @CurrencyID							VARCHAR(4)					DECLARE	@MainCurrencyID			VARCHAR(4)
						
	DECLARE @TransCount							INT							DECLARE @CostsheetBOQID			INT
	
	DECLARE	@WBSCode							VARCHAR(50)	
		
	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@CostSheetID			= CostSheetID							, @ProductGroupID		= ProductGroupID						, 
			@ProductID				= ProductID								, @BOQCategoryID		= BOQCategoryID							, 
			@Qty					= ISNULL( Qty,0)						, @ProductCost			= ISNULL(ProductCost,0)					, 
			@SiteID					= SiteID								, @StoreID				= StoreID								,
			@NetTotalCost			= ISNULL( NetTotalCost,0)				, @MarkupPercentage		= ISNULL(CSR.MarkupPercentage,0)		,
			@CostsheetMarkup		= ISNULL(CS.MarkupPercentage,0)			, 
			@EstimatedStartDate		= CSR.EstimatedStartDate				, @EstimatedEndDate		= CSR.EstimatedEndDate					,			 
			@MarkupAmount			= ISNULL(MarkupAmount,0)				, --@DiscountAmount		= ISNULL(DiscountAmount,0)				, 
			@CostsheetStatusID		= Cs.CostsheetStatusID					, @SaleAmount			= ISNULL(SaleAmount,0)					,
			@DiscountPercentage		= ISNULL(CSR.DiscountPercentage	, 0)	, @DiscountPerUnit		= ISNULL(CSR.DiscountPerUnit	, 0)	,	
			@DiscountTotal			= ISNULL(CSR.DiscountTotal		, 0)	, @CostsheetBOQID		= CostsheetBOQID						,
			@CurrencyID				= CSR.CurrencyID						, @WBSCode				= CS.WBSCode	
		FROM GenCostsheetBOQDetails CSR
			INNER JOIN GenCostsheets CS ON CSR.CostSheetID = CS.ID 
	WHERE CSR.ID = @ID

	SET @CostsheetDate = GETDATE()

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Please Fill Estimated Start Date And Estimated End Date ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetBOQDetails
	WHERE CostsheetBOQID							= @CostsheetBOQID
		AND ID										<> @ID
		AND ( CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	--IF ISNULL(@TransCount, 0) > 0
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetBOQID)
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets  :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetBOQID)

	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID										= @CostSheetID
		AND (	CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And  Estimated End Date  In SOW conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date In SOW conflicting WithMain Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END


	UPDATE SOW
		SET SOW.MarkupPercentage = ISNULL(PG.MarkupPercentage,0)
			FROM GenCostsheetBOQDetails		SOW 
				INNER JOIN InvProductGroups PG ON SOW.ProductGroupID = PG.ID
	WHERE SOW.ID						= @ID
	  AND ISNULL(@CostsheetMarkup,0)	= 0
	  AND ISNULL(ManualMarkup,0)		= 0
	
	
	--UPDATE GenCostsheetBOQ
	--	SET MarkupPercentage = ISNULL(@CostsheetMarkup,0)		
	--WHERE ID = @ID
	--  AND ISNULL(@CostsheetMarkup,0)	> 0
	--  AND ISNULL(ManualMarkup,0)		= 0
		
	--SELECT @MarkupPercentage = ISNULL(MarkupPercentage,0) 
	--	FROM GenCostsheetBOQ 
	--WHERE ID = @ID

	SET @InvProductCost			= 0
	SET @InvTotalProductCost	= 0
	SET @TotalProductCost		= 0

	EXECUTE InvProducts_GetCosting_NEW			@ProductID			, @Qty			, @SiteID				,
												@StoreID			, 0				, @CostsheetDate		,
												@CompanyID			, @UserID		, @LanguageID			,
												@InvProductCost			OUTPUT		,
												@TotalProductCost		OUTPUT		, @ErrorMessage OUTPUT
	
	SET @AvailableQty = 0

	SELECT @AvailableQty = DBO.InvProduct_GetAvailableQtyByUOM	(	@ProductID		, @SiteID		, @StoreID	, @LocationID	, 
																	@RackID			, @ShelfID		, @BinID	, @UOMID		,
																	@CostsheetDate	, @CompanyID
																)
	
	IF @ProductCost > 0 
	BEGIN
		SET @TotalProductCost = 0
		SET @TotalProductCost = @ProductCost * @Qty
	END

	IF @ProductCost <= 0
		SET @ProductCost = @InvProductCost

	SET @NetTotalBeforeDiscount	= 0
	SET @NetTotalAfterDiscount	= 0

	IF @SaleAmount <= 0 
	BEGIN

		SET	@SaleAmount			= 0
		SET	@MarkupPercentage	= 0 
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END

	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET	@MarkupPercentage	= 0 

	END

	SET @NetTotalBeforeDiscount	= @SaleAmount * @Qty
	SET @DiscountTotal			= 0

	IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
		SET @DiscountPercentage = 0

	IF @SaleAmount > 0 AND @Qty > 0 AND (@DiscountPerUnit > 0 OR @DiscountPercentage > 0)
	BEGIN

		IF @DiscountPercentage > 0
			SET @DiscountPerUnit = 0

		IF @DiscountPerUnit > 0 AND @DiscountPercentage = 0
		BEGIN
		
			SET @DiscountPercentage = @DiscountPerUnit * 100 / @SaleAmount
			
		END	
		ELSE IF @DiscountPercentage > 0 AND @DiscountPerUnit = 0
		BEGIN
			
			SET @DiscountPerUnit = @SaleAmount * @DiscountPercentage / 100
			
		END

	END

	SET @DiscountTotal				= @DiscountPerUnit	* @Qty
	SET @NetTotalSalesAfterDiscount = @NetTotalBeforeDiscount - @DiscountTotal

	SET @MarkupPercentage = 0

	SET @MarkupPercentage	= ((@NetTotalBeforeDiscount - @TotalProductCost ) / @TotalProductCost ) * 100

	IF ISNULL(@MarkupPercentage, 0) > 0
		SET @MarkupAmount = (@MarkupPercentage / 100) * @TotalProductCost
		
	--SET @NetTotalSalesAfterDiscount = (@MarkupAmount + @NetTotalBeforeDiscount) - @DiscountTotal

	IF @NetTotalSalesAfterDiscount	> 0
		SET @MarginPercentage	= (ISNULL(@NetTotalSalesAfterDiscount,0) - ISNULL(@TotalProductCost,0)) / ISNULL(@NetTotalSalesAfterDiscount,0) * 100 


	SET @SalesMarginAmount		= ISNULL(@MarginPercentage,0) * ISNULL(@NetTotalSalesAfterDiscount,0)	/100
	

	IF ABS(@AvailableQty)		< 0.001	SET @AvailableQty = 0
			SET @AvailableQty	= CAST(@AvailableQty AS NUMERIC(18, 6))
	
	IF ABS(@DiscountPerUnit)		< 0.0000001 SET @DiscountPerUnit = 0
			SET	@DiscountPerUnit	= CAST (@DiscountPerUnit AS NUMERIC(18,6))

	SET @SaleAmount						= DBO.Currency_GetRoundedValue(@SaleAmount, @CurrencyID, -1)

	SET @TotalProductCost				= DBO.Currency_GetRoundedValue(@TotalProductCost, @CurrencyID, -1)	

	SET @DiscountPercentage				= DBO.Currency_GetRoundedValue(@DiscountPercentage					, @CurrencyID,-1)

	--SET @DiscountPerUnit				= DBO.Currency_GetRoundedValue(@DiscountPerUnit						, @CurrencyID, 6)

	SET @DiscountTotal					= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID,-1)

	SET @NetTotalBeforeDiscount			= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID,-1)

	SET @NetTotalSalesAfterDiscount		= DBO.Currency_GetRoundedValue(@NetTotalSalesAfterDiscount, @MainCurrencyID, -1)

	SET @MarginPercentage				= DBO.Currency_GetRoundedValue(@MarginPercentage, @MainCurrencyID, -1)

	SET @SalesMarginAmount				= DBO.Currency_GetRoundedValue(@SalesMarginAmount, @MainCurrencyID, -1)

	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Discount Total Must Be Less Or Equal Net Total Before Discount - Line ' 
									+ CONVERT(VARCHAR(30) , @ID )
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الإجمالى قبل الخصم فى الصف : ' 
									+ CONVERT(VARCHAR(30) , @ID )

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE GenCostsheetBOQDetails
		SET MarkupAmount				= ISNULL(@MarkupAmount,0)		,
			NetTotalSales				= @NetTotalBeforeDiscount		,
			NetTotalSalesAfterDiscount	= @NetTotalSalesAfterDiscount	,
	--		MarginPercentage			= @MarginPercentage				,
	--		MarkupPercentage			= @MarkupPercentage				, 
			SalesMarginAmount			= @SalesMarginAmount			,
			AvailableQty				= @AvailableQty					,
			DiscountPerUnit				= @DiscountPerUnit				,
			DiscountPercentage			= @DiscountPercentage			,
			DiscountTotal				= @DiscountTotal				, 
			NetTotalCost				= @TotalProductCost				,
			ProductCost					= @ProductCost					,
			ManualMarkup				= ISNULL(ManualMarkup, 0)	
			
			--WBSCode						= @WBSCode
	WHERE ID = @ID

END




-- SQL_STORED_PROCEDURE GenCostsheetCashFlow_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetCashFlow_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @CashflowCategoryID				INT				DECLARE @YearID						INT	
	DECLARE @CostsheetID					INT					
	DECLARE @Jan							DECIMAL(18, 2)	DECLARE @Feb							DECIMAL(18, 2)
	DECLARE @March							DECIMAL(18, 2)	DECLARE @April							DECIMAL(18, 2)
	DECLARE @May							DECIMAL(18, 2)	DECLARE @Jun							DECIMAL(18, 2)
	DECLARE @July							DECIMAL(18, 2)	DECLARE @Aug							DECIMAL(18, 2)
	DECLARE @Sep							DECIMAL(18, 2)	DECLARE @Oct							DECIMAL(18, 2)
	DECLARE @Nov							DECIMAL(18, 2)	DECLARE @Dec							DECIMAL(18, 2)
	DECLARE @Total							DECIMAL(18, 2)

	DECLARE @JanCumulativeCashIn			DECIMAL(18, 2)	DECLARE @FebCumulativeCashIn			DECIMAL(18, 2)
	DECLARE @MarchCumulativeCashIn			DECIMAL(18, 2)	DECLARE @AprilCumulativeCashIn			DECIMAL(18, 2)
	DECLARE @MayCumulativeCashIn			DECIMAL(18, 2)	DECLARE @JunCumulativeCashIn			DECIMAL(18, 2)
	DECLARE @JulyCumulativeCashIn			DECIMAL(18, 2)	DECLARE @AugCumulativeCashIn			DECIMAL(18, 2)
	DECLARE @SepCumulativeCashIn			DECIMAL(18, 2)	DECLARE @OctCumulativeCashIn			DECIMAL(18, 2)
	DECLARE @NovCumulativeCashIn			DECIMAL(18, 2)	DECLARE @DecCumulativeCashIn			DECIMAL(18, 2)
	
	DECLARE @JanCumulativeCashOut			DECIMAL(18, 2)	DECLARE @FebCumulativeCashOut			DECIMAL(18, 2)
	DECLARE @MarchCumulativeCashOut			DECIMAL(18, 2)	DECLARE @AprilCumulativeCashOut			DECIMAL(18, 2)
	DECLARE @MayCumulativeCashOut			DECIMAL(18, 2)	DECLARE @JunCumulativeCashOut			DECIMAL(18, 2)
	DECLARE @JulyCumulativeCashOut			DECIMAL(18, 2)	DECLARE @AugCumulativeCashOut			DECIMAL(18, 2)
	DECLARE @SepCumulativeCashOut			DECIMAL(18, 2)	DECLARE @OctCumulativeCashOut			DECIMAL(18, 2)
	DECLARE @NovCumulativeCashOut			DECIMAL(18, 2)	DECLARE @DecCumulativeCashOut			DECIMAL(18, 2)
	
	DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@CostsheetID		= CostsheetID		,
			@CashflowCategoryID = CashflowCategoryID,							
			@YearID				= YearID			,									
			@Jan				= Jan				,
			@Feb				= Feb				,
			@March				= March				,
			@April				= April				,
			@May				= May				,
			@Jun				= Jun				,
			@July				= July				,
			@Aug				= Aug				,
			@Sep				= Sep				,
			@Oct				= Oct				,
			@Nov				= Nov				,
			@Dec				= Dec				,
			@Total				= Total
		FROM GenCostsheetCashflow
	WHERE ID = @ID
							----------------------------------- CashIn --------------------------------------
	SELECT	@CostsheetID		= CostsheetID		,
			@CashflowCategoryID = CashflowCategoryID,							
			@YearID				= YearID			,									
			@Jan				= Jan				,
			@Feb				= Feb				,
			@March				= March				,
			@April				= April				,
			@May				= May				,
			@Jun				= Jun				,
			@July				= July				,
			@Aug				= Aug				,
			@Sep				= Sep				,
			@Oct				= Oct				,
			@Nov				= Nov				,
			@Dec				= Dec				,
			@Total				= Total
		FROM GenCostsheetCashflow
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 1

	UPDATE GenCostsheetCashflow
		SET Jan				= ISNULL(@Jan	, 0)	,
			Feb				= ISNULL(@Feb	, 0)	,
			March			= ISNULL(@March	, 0)	,
			April			= ISNULL(@April , 0)	,
			May				= ISNULL(@May	, 0)	,
			Jun				= ISNULL(@Jun	, 0)	,
			July			= ISNULL(@July	, 0)	,
			Aug				= ISNULL(@Aug	, 0)	,
			Sep				= ISNULL(@Sep	, 0)	,
			Oct				= ISNULL(@Oct	, 0)	,
			Nov				= ISNULL(@Nov	, 0)	,
			Dec				= ISNULL(@Dec	, 0)	,
			Total			= ISNULL(@Jan, 0) + ISNULL(@Feb	, 0) + ISNULL(@March, 0) + ISNULL(@April, 0)+ ISNULL(@May, 0) +
							  ISNULL(@Jun	, 0)+ ISNULL(@July, 0)+ ISNULL(@Aug, 0)+ ISNULL(@Sep, 0)+ ISNULL(@Oct, 0)+ ISNULL(@Nov, 0)
							 +ISNULL(@Dec	, 0) 
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 1

							----------------------------------- CashOut --------------------------------------
	SELECT	@CostsheetID		= CostsheetID		,
			@CashflowCategoryID = CashflowCategoryID,							
			@YearID				= YearID			,									
			@Jan				= Jan				,
			@Feb				= Feb				,
			@March				= March				,
			@April				= April				,
			@May				= May				,
			@Jun				= Jun				,
			@July				= July				,
			@Aug				= Aug				,
			@Sep				= Sep				,
			@Oct				= Oct				,
			@Nov				= Nov				,
			@Dec				= Dec				,
			@Total				= Total
		FROM GenCostsheetCashflow
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 2

	UPDATE GenCostsheetCashflow
		SET Jan				= ISNULL(@Jan	, 0)	,
			Feb				= ISNULL(@Feb	, 0)	,
			March			= ISNULL(@March	, 0)	,
			April			= ISNULL(@April , 0)	,
			May				= ISNULL(@May	, 0)	,
			Jun				= ISNULL(@Jun	, 0)	,
			July			= ISNULL(@July	, 0)	,
			Aug				= ISNULL(@Aug	, 0)	,
			Sep				= ISNULL(@Sep	, 0)	,
			Oct				= ISNULL(@Oct	, 0)	,
			Nov				= ISNULL(@Nov	, 0)	,
			Dec				= ISNULL(@Dec	, 0)	,
			Total			= ISNULL(@Jan, 0) + ISNULL(@Feb	, 0) + ISNULL(@March, 0) + ISNULL(@April, 0)+ ISNULL(@May, 0) +
							  ISNULL(@Jun	, 0)+ ISNULL(@July, 0)+ ISNULL(@Aug, 0)+ ISNULL(@Sep, 0)+ ISNULL(@Oct, 0)+ ISNULL(@Nov, 0)
							 +ISNULL(@Dec	, 0) 
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 2

							------------------------------- Cumulative CashIn --------------------------------
	SELECT  @JanCumulativeCashIn	= ISNULL(Jan,0) ,
			@FebCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 ),
			@MarchCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0)  ,
			@AprilCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0)  ,
			@MayCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + ISNULL(May,0) 	,
			@JunCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) ,
			@JulyCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) ,
			@AugCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0)  ,
			@SepCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) ,
			@OctCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) + ISNULL(Oct,0) ,
			@NovCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) + ISNULL(Oct,0) + ISNULL(Nov,0) ,
			@DecCumulativeCashIn	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) + ISNULL(Oct,0) + ISNULL(Nov,0) + ISNULL(Dec,0)
		 FROM GenCostsheetCashflow
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 1

	UPDATE GenCostsheetCashflow
		SET Jan				= @JanCumulativeCashIn				,
			Feb				= @FebCumulativeCashIn				,
			March			= @MarchCumulativeCashIn			,
			April			= @AprilCumulativeCashIn			,
			May				= @MayCumulativeCashIn				,
			Jun				= @JunCumulativeCashIn				,
			July			= @JulyCumulativeCashIn				,
			Aug				= @AugCumulativeCashIn				,
			Sep				= @SepCumulativeCashIn				,
			Oct				= @OctCumulativeCashIn				,
			Nov				= @NovCumulativeCashIn				,
			Dec				= @DecCumulativeCashIn				,
			Total			= @DecCumulativeCashIn
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 3

							------------------------------- Cumulative CashOut --------------------------------
	SELECT  @JanCumulativeCashOut	= ISNULL(Jan,0) ,
			@FebCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 ),
			@MarchCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0)  ,
			@AprilCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0)  ,
			@MayCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + ISNULL(May,0) 	,
			@JunCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) ,
			@JulyCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) ,
			@AugCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0)  ,
			@SepCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) ,
			@OctCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) + ISNULL(Oct,0) ,
			@NovCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) + ISNULL(Oct,0) + ISNULL(Nov,0) ,
			@DecCumulativeCashOut	= ISNULL(Jan,0) + ISNULL(Feb,0 )+ ISNULL(March,0) + ISNULL(April,0) + 
									  ISNULL(May,0) + ISNULL(Jun,0) + ISNULL(July,0) + ISNULL(Aug,0) + ISNULL(Sep,0) + ISNULL(Oct,0) + ISNULL(Nov,0) + ISNULL(Dec,0)
		 FROM GenCostsheetCashflow
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 2

	UPDATE GenCostsheetCashflow
		SET Jan				= @JanCumulativeCashOut				,
			Feb				= @FebCumulativeCashOut				,
			March			= @MarchCumulativeCashOut			,
			April			= @AprilCumulativeCashOut			,
			May				= @MayCumulativeCashOut				,
			Jun				= @JunCumulativeCashOut				,
			July			= @JulyCumulativeCashOut			,
			Aug				= @AugCumulativeCashOut				,
			Sep				= @SepCumulativeCashOut				,
			Oct				= @OctCumulativeCashOut				,
			Nov				= @NovCumulativeCashOut				,
			Dec				= @DecCumulativeCashOut				,
			Total			= @DecCumulativeCashOut
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 4

							------------------------------- Delta (CashOut - CashIn)-----------------------------
	UPDATE GenCostsheetCashflow
		SET Jan				= @JanCumulativeCashIn - @JanCumulativeCashOut				,
			Feb				= @FebCumulativeCashIn- @FebCumulativeCashOut				,
			March			= @MarchCumulativeCashIn - @MarchCumulativeCashOut			,
			April			= @AprilCumulativeCashIn - @AprilCumulativeCashOut			,
			May				= @MayCumulativeCashIn - @MayCumulativeCashOut				,
			Jun				= @JunCumulativeCashIn - @JunCumulativeCashOut				,
			July			= @JulyCumulativeCashIn - @JulyCumulativeCashOut			,
			Aug				= @AugCumulativeCashIn - @AugCumulativeCashOut				,
			Sep				= @SepCumulativeCashIn - @SepCumulativeCashOut				,
			Oct				= @OctCumulativeCashIn - @OctCumulativeCashOut				,
			Nov				= @NovCumulativeCashIn -  @NovCumulativeCashOut				,
			Dec				= @DecCumulativeCashIn - @DecCumulativeCashOut				
			--Total			= ISNULL(Jan, 0) + ISNULL(Feb , 0) + ISNULL(March, 0) + ISNULL(April, 0)+ ISNULL(May, 0) +
			--				  ISNULL(Jun, 0)+ ISNULL(July, 0)+ ISNULL(Aug, 0)+ ISNULL(Sep, 0)+ ISNULL(Oct, 0)+ ISNULL(Nov, 0)
			--				 +ISNULL(Dec, 0) 
	WHERE YearID = @YearID 
	AND CostsheetID = @CostsheetID 
	AND CashflowCategoryID = 5
	
END


-- SQL_STORED_PROCEDURE GenCostsheetExpenses_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostsheetExpenses_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID				INT						DECLARE @JobRoleID				INT
	DECLARE @FAID						INT						DECLARE @ExpenseTypeID			INT
	DECLARE @CostCode					VARCHAR(50)

	DECLARE @Qty						DECIMAL(18,6)			DECLARE @UnitCost				DECIMAL(18,6)
	DECLARE @Amount						DECIMAL(18, 6)			DECLARE @DepreciationCost		DECIMAL(18, 6)		
	DECLARE @EstimatedHours				DECIMAL(18, 6)			DECLARE @TotalAllocatedCost		DECIMAL(18, 6)
	DECLARE @EstimatedDays				DECIMAL(18, 6)			DECLARE @Usage					DECIMAL(18, 6)
	DECLARE @DepreciationYears			DECIMAL(18,6)			DECLARE @AcquisitionAmount		DECIMAL(18,6)

	DECLARE @NetTotal					DECIMAL(18, 6)			
	DECLARE @AllocateCostOnProducts		BIT						DECLARE @StoreID				INT
	DECLARE @MainCurrencyNetTotal		DECIMAL(18, 6)			

	DECLARE @RemainingQty				DECIMAL(18,6)			DECLARE @RemainingAmount		DECIMAL(18,6)
	DECLARE @ConsumedQty				DECIMAL(18,6)			DECLARE @ConsumedAmount			DECIMAL(18,6)

	DECLARE @DescriptionEn				VARCHAR(50)				DECLARE	@DescriptionAr			VARCHAR(50)

	DECLARE @EstimationDate				DATE	

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID			VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)
	
	DECLARE	@WBSCode					VARCHAR(50)	
	DECLARE	@TransID					INT						DECLARE	@CountID				INT	
		
	DECLARE @ErrorMessage				VARCHAR(250)	

	SELECT  @CostSheetID		= CostSheetID				, @CostCode					= CostCode					, 
			@ExpenseTypeID		= ExpenseTypeID				, @Qty						= ISNULL(Qty,0)				, 
			@Amount				= Amount					, 
			@DescriptionEn		= DescriptionEn				, @DescriptionAr			= DescriptionAr				,
			@ConsumedQty		= ISNULL(ConsumedQty,0)		, @ConsumedAmount			= ISNULL(ConsumedAmount,0)	,
			@CurrencyID			= CurrencyID				, @AllocateCostOnProducts	= AllocateCostOnProducts
		FROM GenCostsheetExpenses
	WHERE ID = @ID 

	SELECT @EstimationDate = EstimationDate
		FROM GencostSheets 
	WHERE ID = @CostSheetID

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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @EstimationDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE GenCostsheetExpenses
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate				
		WHERE ID = @ID

	END
	--############# Currency #################

	SET @NetTotal = ISNULL(@Amount,0) * ISNULL(@Qty,0)

	SET @NetTotal		= DBO.Currency_GetRoundedValue(@NetTotal		, @CurrencyID, -1)

	IF @ConsumedQty <= 0
		SET @ConsumedQty = 0

	IF @ConsumedAmount <= 0
		SET @ConsumedAmount = 0
	
	SET @RemainingQty		= @Qty - @ConsumedQty
	SET @RemainingAmount	= @NetTotal - @ConsumedAmount

	SET @MainCurrencyNetTotal = 0
	SET @MainCurrencyNetTotal = @NetTotal * @ExchangeRate

	UPDATE GenCostsheetExpenses
		SET NetTotal				= @NetTotal						,
			RemainingQty			= ISNULL(@RemainingQty		,0)	,
			RemainingAmount			= ISNULL(@RemainingAmount	,0)	,
			ConsumedQty				= ISNULL(@ConsumedQty		,0)	,
			ConsumedAmount			= ISNULL(@ConsumedAmount	,0)	,
			AllocateCostOnProducts	= ISNULL(AllocateCostOnProducts,0)	,
			MainCurrencyNetTotal	= @MainCurrencyNetTotal			
	WHERE ID = @ID

	--## GenCostsheetAssetsDetails ##-- START
		
		--UPDATE GenCostsheetExpensesDetails
		--	SET	CostsheetID		= @CostSheetID	,
		--		WBSCode			= @WBSCode
		--WHERE CostsheetExpenseID = @ID

		DECLARE GenCostsheetExpensesDetails CURSOR FOR 
		SELECT  ID 
			FROM GenCostsheetExpensesDetails
		WHERE CostsheetExpenseID = @ID
				
		OPEN GenCostsheetExpensesDetails 
		FETCH NEXT FROM GenCostsheetExpensesDetails INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			EXECUTE GenCostsheetExpensesDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM GenCostsheetExpensesDetails INTO @TransID

		END
		CLOSE GenCostsheetExpensesDetails
		DEALLOCATE GenCostsheetExpensesDetails
		--## GenCostsheetAssetsDetails ##-- END	

		SET @CountID			= 0

	
		SET @NetTotal					= 0
		SET @RemainingQty				= 0
		SET @RemainingAmount			= 0
		SET @ConsumedQty				= 0
		SET @ConsumedAmount				= 0
		SET @AllocateCostOnProducts		= 0
		SET @MainCurrencyNetTotal		= 0
		SET @Amount						= 0
		SET @Qty						= 0 

		SET @CountID = 0

		SELECT	@CountID = COUNT(ID)	
			FROM GenCostsheetExpensesDetails 				
		WHERE CostsheetExpenseID = @ID

		IF ISNULL(@CountID,0) > 0
		BEGIN

			SELECT	@NetTotal				= ISNULL(SUM(NetTotal				),0)	,
					@RemainingQty			= ISNULL(SUM(RemainingQty			),0)	,
					@RemainingAmount		= ISNULL(SUM(RemainingAmount		),0)	,
					@ConsumedQty			= ISNULL(SUM(ConsumedQty			),0)	,
					@ConsumedAmount			= ISNULL(SUM(ConsumedAmount			),0)	,
					@MainCurrencyNetTotal	= ISNULL(SUM(MainCurrencyNetTotal	),0)	,
					@Amount					= ISNULL(SUM(Amount					),0)	,
					@Qty					=  ISNULL(SUM(Qty					),0)	
				FROM GenCostsheetExpensesDetails 				
			WHERE CostsheetExpenseID = @ID

			UPDATE GenCostsheetExpenses
				SET Amount					= @Amount							,
					Qty						= @Qty								,
					NetTotal				= ISNULL(@NetTotal			,0)		,
					RemainingQty			= ISNULL(@RemainingQty		,0)		,
					RemainingAmount			= ISNULL(@RemainingAmount	,0)		,
					ConsumedQty				= ISNULL(@ConsumedQty		,0)		,
					ConsumedAmount			= ISNULL(@ConsumedAmount	,0)		,
					AllocateCostOnProducts	= ISNULL(AllocateCostOnProducts,0)	,
					MainCurrencyNetTotal	= ISNULL(@MainCurrencyNetTotal,0)			
			WHERE ID = @ID

		END
END



-- SQL_STORED_PROCEDURE GenCostsheetExpensesDetails_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostsheetExpensesDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostsheetAssetID			INT	
	DECLARE @CostSheetID				INT						DECLARE @JobRoleID					INT
	DECLARE @FAID						INT						DECLARE @ExpenseTypeID				INT
	DECLARE @CostCode					VARCHAR(50)				DECLARE @AllocateCostOnProducts		BIT		

	DECLARE @Qty						DECIMAL(18,6)			DECLARE @UnitCost					DECIMAL(18,6)
	DECLARE @Amount						DECIMAL(18, 6)			DECLARE @NetTotal					DECIMAL(18, 6)	
			
	DECLARE @RemainingQty				DECIMAL(18,6)			DECLARE @RemainingAmount			DECIMAL(18,6)
	DECLARE @ConsumedQty				DECIMAL(18,6)			DECLARE @ConsumedAmount				DECIMAL(18,6)

	DECLARE @EstimatedStartDate			DATE					DECLARE @EstimatedEndDate			DATE

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID				VARCHAR(4)
	
	DECLARE	@TransID					INT						DECLARE @TransCount					INT	

	DECLARE @ErrorMessage				VARCHAR(250)			
				
	SELECT  @CostSheetID		= CostSheetID			, @CostCode					= CostCode					, 
			@ExpenseTypeID		= ExpenseTypeID			, @Qty						= Qty						, 
			@Amount				= Amount				, 
			@EstimatedStartDate	= EstimatedStartDate	, @EstimatedEndDate			= EstimatedEndDate			,
			@ConsumedQty		= ISNULL(ConsumedQty,0)	, @ConsumedAmount			= ISNULL(ConsumedAmount,0)	,
			@CurrencyID			= CurrencyID			, @AllocateCostOnProducts	= AllocateCostOnProducts
		FROM GenCostsheetExpensesDetails

	WHERE ID = @ID 

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Please Fill Estimated Start Date And Estimated End Date ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END


	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetExpensesDetails
	WHERE CostsheetExpenseID		= @CostsheetAssetID
		AND ID						<> @ID
		AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	--IF ISNULL(@TransCount, 0) > 0
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetAssetID)
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Assets :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetAssetID)

	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID			= @CostSheetID
		AND (	CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting WithMain Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @NetTotal = ISNULL(@Amount,0) * ISNULL(@Qty,0)

	SET @NetTotal		= DBO.Currency_GetRoundedValue(@NetTotal		, @CurrencyID, -1)

	IF @ConsumedQty <= 0
		SET @ConsumedQty = 0

	IF @ConsumedAmount <= 0
		SET @ConsumedAmount = 0
	
	SET @RemainingQty		= @Qty - @ConsumedQty
	SET @RemainingAmount	= @NetTotal - @ConsumedAmount

	UPDATE GenCostsheetExpensesDetails
		SET NetTotal				= ISNULL(@NetTotal				,0)	,
			RemainingQty			= ISNULL(@RemainingQty			,0)	,
			RemainingAmount			= ISNULL(@RemainingAmount		,0)	,
			ConsumedQty				= ISNULL(@ConsumedQty			,0)	,
			ConsumedAmount			= ISNULL(@ConsumedAmount		,0)	,
			AllocateCostOnProducts	= ISNULL(AllocateCostOnProducts	,0)					
	WHERE ID = @ID

	
END



-- SQL_STORED_PROCEDURE GenCostsheetPaymentSchedule_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetPaymentSchedule_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
		
	DECLARE @PaymentID							INT					DECLARE @CostsheetID						INT
	DECLARE @Percentage							DECIMAL(18,6)		DECLARE @DueDate							DATETIME
	DECLARE @SowNetTotalSales					DECIMAL(18,6)		DECLARE	@CostsheetStatusID					VARCHAR(50)	
	DECLARE @PaymentPercentage					DECIMAL(18,6)		DECLARE @CopyFromCostsheetID				INT

	DECLARE @ProjectTaskID						INT

	DECLARE @CurrencyID							VARCHAR(4)			DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate						DECIMAL(18,6)
	
	DECLARE @TaxCodeID							INT					DECLARE @TaxPercentage						DECIMAL(18,3)

	DECLARE @ScheduledAmount					DECIMAL(18,6)		DECLARE @ScheduledMainCurrencyAmount		DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)		DECLARE @ScheduledAmountAfterTax			DECIMAL(18,6)
	DECLARE @MainScheduledAmountAfterTax		DECIMAL(18,6)		DECLARE @TotalScheduledAmount				DECIMAL(18,6)


	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@PaymentID			= PS.ID							, @PaymentPercentage	= ISNULL(Percentage,0)			,
		--	@SowNetTotalSales	= ISNULL(CS.TotalSalesPrice,0)	, 
			@CostsheetStatusID	= CostsheetStatusID				,
			@CostsheetID		= Ps.CostsheetID				, @ProjectTaskID		= ProjectTaskID					,
			@TaxCodeID			= TaxCodeID						, @CopyFromCostsheetID	= CopyFromCostsheetID			,
			@DueDate			= DueDate						, @ScheduledAmount		= ISNULL(ScheduledAmount,0)		,
			@CurrencyID			= PS.CurrencyID					, @ExchangeRate			= ISNULL(PS.ExchangeRate, 0)
		FROM GenCostsheetPaymentSchedule	PS
			INNER JOIN GenCostsheets		CS	ON PS.CostsheetID	= CS.ID
	WHERE PS.ID = @ID

	SET @SowNetTotalSales = 0 
		
	SELECT @SowNetTotalSales	= ISNULL (SUM(MainCurrencyNetTotalSalesAfterDiscount), 0)
		FROM GenCostsheetBOQ
	WHERE CostsheetID = @CostsheetID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN
		
		IF @ScheduledAmount = 0
		BEGIN
			
			SET @ScheduledAmount = 0
			SET @ScheduledAmount = @SowNetTotalSales * @PaymentPercentage / 100 
			
			UPDATE GenCostsheetPaymentSchedule
				SET ScheduledAmount = @ScheduledAmount
			WHERE ID = @PaymentID

		END

		SET @TotalScheduledAmount = 0

		SELECT @TotalScheduledAmount = ISNULL (SUM(ScheduledAmount), 0)
			FROM GenCostsheetPaymentSchedule
		WHERE CostsheetID = @CostsheetID

		IF ISNULL (@TotalScheduledAmount, 0) > ISNULL (@SowNetTotalSales, 0) AND @CopyFromCostsheetID IS NULL 
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Scheduled Amount Should be Equal Or less Net Total Sales'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' Scheduled Amount Should be Equal Or less Net Total Sales'

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END


		SELECT @Percentage = ISNULL(SUM(Percentage) , 0)
			FROM GenCostsheetPaymentSchedule
		WHERE CostsheetID = @CostsheetID 

		--############# Currency #################
		BEGIN

			SET @ExchangeRate = 0

			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
			SET @ExchangeRate	= dbo.Currency_GetExchangeRateByCurrency( @CompanyID , @CurrencyID , @MainCurrencyID , 0 , @DueDate)

		END

		SET @ScheduledMainCurrencyAmount = dbo.Currency_GetAmountByCurrency(@CompanyID,@ScheduledAmount ,@CurrencyID, NULL ,NULL, @DueDate  )

		--############# Currency #################

		IF @Percentage < 0
		BEGIN

			SET @ErrorMessage = 'You should enter The Percentage value in Positive  NUMBER.'
			RAISERROR(@ErrorMessage,18,1)
			RETURN

		END
		ELSE IF @Percentage > 100
		BEGIN

			SET @ErrorMessage = 'Percentage exceeded 100.'
			RAISERROR(@ErrorMessage,18,1)
			RETURN

		END

		-- ### ### Calculate Tax ### ### START
		SET @TaxPercentage				= 0
		SET @TaxAmount					= 0
		SET @ScheduledAmountAfterTax	= 0

		SELECT @TaxPercentage = ISNULL(TaxPercentage, 0) 
			FROM LedgerTaxCodes
		WHERE ID = @TaxCodeID

		SET @TaxAmount						= ISNULL(@ScheduledAmount , 0) * ISNULL(@TaxPercentage , 0) / 100 
		SET @TaxAmount						= DBO.Currency_GetRoundedValue(@TaxAmount , @CurrencyID , -1)

		SET @ScheduledAmountAfterTax		= ISNULL(@ScheduledAmount , 0) + ISNULL(@TaxAmount , 0)
		SET @ScheduledAmountAfterTax		= DBO.Currency_GetRoundedValue(@ScheduledAmountAfterTax , @CurrencyID , -1)

		SET @MainScheduledAmountAfterTax	= ISNULL(@ScheduledAmountAfterTax, 0) * @ExchangeRate
		SET @MainScheduledAmountAfterTax	= DBO.Currency_GetRoundedValue(@MainScheduledAmountAfterTax , @MainCurrencyID , -1)

		-- ### ### Calculate Tax ### ### END

		UPDATE GenCostsheetPaymentSchedule
			SET CurrencyID							= @CurrencyID						,
				MainCurrencyID						= @MainCurrencyID					,
				ExchangeRate						= @ExchangeRate						,
				ScheduledAmount						= @ScheduledAmount					,
				ScheduledMainCurrencyAmount			= @ScheduledMainCurrencyAmount		,
				TaxAmount							= @TaxAmount						,
				ScheduledAmountAfterTax				= @ScheduledAmountAfterTax			,
				ScheduledMainCurrencyAmountAfterTax	= @MainScheduledAmountAfterTax
		WHERE ID = @ID


	END

END



-- SQL_STORED_PROCEDURE GenCostsheetProducts_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetProducts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @CostSheetID				INT							DECLARE @ProductGroupID			INT
	DECLARE @ProductID					INT							DECLARE @BOQCategoryID			INT
	DECLARE @CostsheetStatusID			VARCHAR(50)

	DECLARE @Qty						DECIMAL(18,6)				DECLARE @AvailableQty			DECIMAL(18,6)
	DECLARE @LocationID					INT							DECLARE @RackID					INT
	DECLARE @ShelfID					INT							DECLARE @BinID					INT
	DECLARE @UOMID						INT

	DECLARE @InvProductCost				DECIMAL(18, 6)				DECLARE @InvTotalProductCost	DECIMAL(18, 6)

	DECLARE @ProductCost				DECIMAL(18, 6)				DECLARE @TotalProductCost		DECIMAL(18, 6)		
	DECLARE @TotalAmount				DECIMAL(18, 6)				DECLARE @CostsheetDate			DATE
	DECLARE @ExtraCost					DECIMAL(18, 6)				

	DECLARE @RemainingQty				DECIMAL(18,6)				DECLARE @RemainingAmount		DECIMAL(18,6)
	DECLARE @ConsumedQty				DECIMAL(18,6)				DECLARE @ConsumedAmount			DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotal		DECIMAL(18, 6)				DECLARE @MainCurrencyAmount			DECIMAL(18,6)
	DECLARE @NetTotal					DECIMAL(18, 6)				DECLARE @NetTotal_Details		DECIMAL(18, 6)
	DECLARE @Qty_Details				DECIMAL(18,6)

	DECLARE @SiteID						INT							DECLARE @StoreID				INT
	DECLARE @RFQTransID					INT
	DECLARE @DescriptionEn				VARCHAR(50)					DECLARE	@DescriptionAr			VARCHAR(50)
	DECLARE @EstimationDate				DATE	

	DECLARE @CurrencyID					VARCHAR(4)					DECLARE	@MainCurrencyID			VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)
	DECLARE	@CountID					INT							DECLARE	@TransID				INT	
	DECLARE @ErrorMessage				VARCHAR(250)	

	SELECT	@CostSheetID		= CostSheetID				, @ProductID			= ProductID					,
			@Qty				= ISNULL( Qty,0)			, @ExtraCost			= CSR.ExtraCost				,
			@ProductCost		= ISNULL(Amount,0)			, 
			@SiteID				= SiteID					, @StoreID				= StoreID					,			 
			@CostsheetStatusID	= Cs.CostsheetStatusID		, @RFQTransID			= RFQTransID				,
			@DescriptionEn		= CSR.DescriptionEn			, @DescriptionAr		= CSR.DescriptionAr			,
			@ConsumedQty		= ISNULL(ConsumedQty,0)		, @ConsumedAmount		= ISNULL(ConsumedAmount,0)	,
			@CurrencyID			= CSR.CurrencyID			, @NetTotal				= NetTotal						
		FROM GenCostsheetProducts CSR
			INNER JOIN GenCostsheets CS ON CSR.CostsheetID = CS.ID 
	WHERE CSR.ID = @ID

	SET @CostsheetDate = GETDATE()

	----------- VALIDATION (1) : CHECK CURRENCY -----------
	BEGIN
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Currency is not defined ' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		
		IF @MainCurrencyID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Main currency is not defined  ' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @EstimationDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange rate is not defined  or equal zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		
		UPDATE GenCostsheetProducts
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate				
		WHERE ID = @ID

	END

	----------- STEP (1) : IF THE COST SHEET FROM RFQ -----------
	IF @RFQTransID IS NULL
	BEGIN

		SET @InvProductCost			= 0
		SET @InvTotalProductCost	= 0
		SET @TotalProductCost		= 0

		EXECUTE InvProducts_GetCosting_NEW			@ProductID			, @Qty			, @SiteID				,
													@StoreID			, 0				, @CostsheetDate		,
													@CompanyID			, @UserID		, @LanguageID			,
													@InvProductCost 			OUTPUT		,
													@TotalProductCost		OUTPUT		, @ErrorMessage OUTPUT

		SET @AvailableQty = 0

		SELECT @AvailableQty = DBO.InvProduct_GetAvailableQtyByUOM	(	@ProductID		, @SiteID		, @StoreID	, @LocationID	, 
																		@RackID			, @ShelfID		, @BinID	, @UOMID		,
																		@CostsheetDate	, @CompanyID	)

		IF @ProductCost > 0 
		BEGIN
			SET @TotalProductCost	 = 0
			SET @TotalProductCost	= @ProductCost * @Qty
		END

		IF @ProductCost				<= 0
			SET @ProductCost		= @InvProductCost

		IF @ConsumedQty				<= 0
			SET @ConsumedQty		= 0

		IF @ConsumedAmount			<= 0
			SET @ConsumedAmount		= 0

		IF ABS(@AvailableQty)		< 0.001	SET @AvailableQty = 0
				SET @AvailableQty	= CAST(@AvailableQty AS NUMERIC(18, 6))

		SET @TotalAmount			= ISNULL(@Qty,0) * ISNULL(@productCost,0)
		SET @NetTotal				= @TotalAmount + ISNULL(@ExtraCost,0)	

		SET @MainCurrencyNetTotal	= 0
		SET @MainCurrencyNetTotal	= @NetTotal * @ExchangeRate

		SET @MainCurrencyAmount		= ISNULL( @MainCurrencyNetTotal,0) /  ISNULL(@Qty,0)

		SET @ProductCost			= DBO.Currency_GetRoundedValue(@ProductCost, @CurrencyID, -1)
		SET @TotalProductCost		= DBO.Currency_GetRoundedValue(@TotalProductCost, @CurrencyID, -1)	
		SET @TotalAmount			= DBO.Currency_GetRoundedValue(@TotalAmount, @CurrencyID, -1)
		SET @NetTotal				= DBO.Currency_GetRoundedValue(@NetTotal, @CurrencyID, -1)
		SET @MainCurrencyNetTotal	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotal, @MainCurrencyID, -1)

		--UPDATE GenCostsheetProducts
		--	SET ProductCost		= @ProductCost			,
		--		AvailableQty	= @AvailableQty			,
		--		Amount			= @TotalAmount				,
		--		NetTotal		= @TotalAmount + @ExtraCost	
		--WHERE ID = @ID

		IF @ConsumedQty <= 0
			SET @ConsumedQty			= 0

		IF @ConsumedAmount <= 0
			SET @ConsumedAmount			= 0
		SET @RemainingQty				= ISNULL(@Qty,0) - ISNULL(@ConsumedQty,0)
		SET @RemainingAmount			= ISNULL(@NetTotal,0) - ISNULL(@ConsumedAmount,0)
		SET @MainCurrencyAmount			= ISNULL( @MainCurrencyNetTotal,0) /  ISNULL(@Qty,0)

		UPDATE GenCostsheetProducts
			SET AvailableQty			= @AvailableQty					,
				Amount					= @productCost					,
				TotalAmount				= @TotalAmount					,
				NetTotal				= @NetTotal						,
				RemainingQty			= ISNULL(@RemainingQty		,0)	,
				RemainingAmount			= ISNULL(@RemainingAmount	,0)	,
				ConsumedQty				= ISNULL(@ConsumedQty		,0)	,
				ConsumedAmount			= ISNULL(@ConsumedAmount	,0)	,
				SelectForRFQ			= ISNULL(SelectForRFQ		,0)	,
				ExtraCost				= ISNULL(ExtraCost			,0)	,
				RFQExtraCost			= ISNULL(RFQExtraCost		,0)	,
				MainCurrencyNetTotal	= @MainCurrencyNetTotal			,
				MainCurrencyAmount		= @MainCurrencyAmount			,
				International			= ISNULL(International,0)		
		WHERE ID = @ID

	END
	----------- STEP (2) : IF THE COST SHEET NOT FROM RFQ -----------
	ELSE
	BEGIN
		
		SET @NetTotal					= 0
		SET @NetTotal					= @TotalAmount + ISNULL(@ExtraCost,0)	
		SET @MainCurrencyNetTotal		= 0
		SET @MainCurrencyNetTotal		= @NetTotal * @ExchangeRate

		SET @TotalAmount				= DBO.Currency_GetRoundedValue(@TotalAmount			, @CurrencyID		, -1)
		SET @NetTotal					= DBO.Currency_GetRoundedValue(@NetTotal			, @CurrencyID		, -1)
		SET @MainCurrencyNetTotal		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotal, @MainCurrencyID	, -1)
	

		--UPDATE GenCostsheetProducts
		--	SET ProductCost				= @ProductCost									,
		--		AvailableQty			= @AvailableQty									,
		--		Amount					= @TotalAmount									,
		--		NetTotal				= @TotalAmount + @ExtraCost	
		--WHERE ID = @ID

		SET @MainCurrencyAmount			= ISNULL( @MainCurrencyNetTotal,0) /  ISNULL(@Qty,0)
		SET @RemainingQty				= ISNULL(@Qty,0) - ISNULL(@ConsumedQty,0)
		SET @RemainingAmount			= ISNULL(@NetTotal,0) - ISNULL(@ConsumedAmount,0)

		UPDATE GenCostsheetProducts
			SET TotalAmount				= @TotalAmount					,
				NetTotal				= @NetTotal						,
				RemainingQty			= ISNULL(@RemainingQty		,0)	,
				RemainingAmount			= ISNULL(@RemainingAmount	,0)	,
				ConsumedQty				= ISNULL(@ConsumedQty		,0)	,
				ConsumedAmount			= ISNULL(@ConsumedAmount	,0)	,
				SelectForRFQ			= ISNULL(SelectForRFQ		,0)	,
				ExtraCost				= ISNULL(ExtraCost			,0)	,
				RFQExtraCost			= ISNULL(RFQExtraCost		,0)	,
				MainCurrencyAmount		= @MainCurrencyAmount			,
				MainCurrencyNetTotal	= @MainCurrencyNetTotal			,
				International			= ISNULL(International,0)		
		WHERE ID = @ID
		
		----------- STEP (2.1) : Gen Costsheet Products Details -----------
		
		--UPDATE GenCostsheetProductsDetails
		--	SET	ProductID			= @ProductID		,
		--		DescriptionEn		= @DescriptionEn	,
		--		DescriptionAr		= @DescriptionAr	,
		--		LongDescription		= @DescriptionEn	,
		--		CostsheetID			= @CostSheetID		
		--WHERE CostsheetProductID	= @ID

		DECLARE GenCostsheetProductsDetails CURSOR FOR 
		SELECT  ID 
			FROM GenCostsheetProductsDetails
		WHERE CostsheetProductID = @ID
				
		OPEN GenCostsheetProductsDetails 
		FETCH NEXT FROM GenCostsheetProductsDetails INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			EXECUTE GenCostsheetProductsDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM GenCostsheetProductsDetails INTO @TransID

		END
		CLOSE GenCostsheetProductsDetails
		DEALLOCATE GenCostsheetProductsDetails	

		SELECT	@CountID = COUNT(ID)	
			FROM GenCostsheetProductsDetails 
		WHERE CostsheetProductID = @ID

		IF ISNULL(@CountID,0) > 0
		BEGIN

			SET @productCost			= 0
			SET @TotalAmount			= 0
			SET @NetTotal				= 0
			SET @RemainingQty			= 0
			SET @RemainingAmount		= 0
			SET @ConsumedQty			= 0
			SET @ConsumedAmount			= 0
			SET @MainCurrencyNetTotal	= 0
			SET @MainCurrencyAmount		= 0


			SELECT	@AvailableQty			= ISNULL(SUM(AvailableQty			),0)	,
					@productCost			= ISNULL(SUM(Amount					) ,0)	,
					@TotalAmount			= ISNULL(SUM(TotalAmount			) ,0)	,
					@NetTotal				= ISNULL(SUM(NetTotal				) ,0)	,
					@RemainingQty			= ISNULL(SUM(RemainingQty			) ,0)	,
					@RemainingAmount		= ISNULL(SUM(RemainingAmount		) ,0)	,
					@ConsumedQty			= ISNULL(SUM(ConsumedQty			) ,0)	,
					@ConsumedAmount			= ISNULL(SUM(ConsumedAmount			) ,0)	,
					@MainCurrencyNetTotal	= ISNULL(SUM(MainCurrencyNetTotal	) ,0)	,
					@MainCurrencyAmount		= ISNULL(SUM(MainCurrencyAmount		) ,0)	,
					@Qty					= ISNULL(SUM(Qty) ,0)
				FROM GenCostsheetProductsDetails 
			WHERE CostsheetProductID = @ID
		
			UPDATE GenCostsheetProducts
				SET AvailableQty			= ISNULL(@AvailableQty			,0)		,
					Amount					= ISNULL(@productCost			,0)		,
					TotalAmount				= ISNULL(@TotalAmount			,0)		,
					NetTotal				= ISNULL(@NetTotal				,0)		,
					RemainingQty			= ISNULL(@RemainingQty			,0)		,
					RemainingAmount			= ISNULL(@RemainingAmount		,0)		,
					ConsumedQty				= ISNULL(@ConsumedQty			,0)		,
					ConsumedAmount			= ISNULL(@ConsumedAmount		,0)		,
					SelectForRFQ			= ISNULL(SelectForRFQ			,0)		,
					MainCurrencyNetTotal	= ISNULL(@MainCurrencyNetTotal	,0)		,
					MainCurrencyAmount		= ISNULL(@MainCurrencyAmount	,0)		,
					Qty						= ISNULL(@Qty					,0)
			WHERE ID = @ID

		END

	END

END



-- SQL_STORED_PROCEDURE GenCostsheetProductsDetails_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetProductsDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @CostSheetID				INT							DECLARE @ProductGroupID			INT
	DECLARE @ProductID					INT							DECLARE @BOQCategoryID			INT
	DECLARE @CostsheetStatusID			VARCHAR(50)

	DECLARE @Qty						DECIMAL(18,6)				DECLARE @AvailableQty			DECIMAL(18,6)
	DECLARE @LocationID					INT							DECLARE @RackID					INT
	DECLARE @ShelfID					INT							DECLARE @BinID					INT
	DECLARE @UOMID						INT

	DECLARE @InvProductCost				DECIMAL(18, 6)				DECLARE @InvTotalProductCost	DECIMAL(18, 6)
	DECLARE @ProductCost				DECIMAL(18, 6)				DECLARE @TotalProductCost		DECIMAL(18, 6)		
	DECLARE @Amount						DECIMAL(18, 6)				DECLARE @CostsheetDate			DATE
	DECLARE @ExtraCost					DECIMAL(18, 6)

	DECLARE @NetTotal					DECIMAL(18, 6)				
	DECLARE @SiteID						INT							DECLARE @StoreID				INT
	DECLARE @RFQTransID					INT

	DECLARE @RemainingQty				DECIMAL(18,6)				DECLARE @RemainingAmount		DECIMAL(18,6)
	DECLARE @ConsumedQty				DECIMAL(18,6)				DECLARE @ConsumedAmount			DECIMAL(18,6)

	DECLARE @EstimatedStartDate			DATE						DECLARE @EstimatedEndDate		DATE

	DECLARE @CurrencyID					VARCHAR(4)					DECLARE	@MainCurrencyID			VARCHAR(4)
	
	DECLARE @TransCount					INT							DECLARE @CostsheetProductID		INT	

	DECLARE @ErrorMessage				VARCHAR(250)	

	SELECT	@CostSheetID		= CostSheetID						, @ProductID			= ProductID				,
			@Qty				= ISNULL( Qty,0)					, @ExtraCost			= CSR.ExtraCost			,
			@SiteID				= SiteID							, @StoreID				= StoreID				,			 
			@CostsheetStatusID	= Cs.CostsheetStatusID				, @RFQTransID			= RFQTransID			,
			@EstimatedStartDate	= CSR.EstimatedStartDate			, @EstimatedEndDate		= CSR.EstimatedEndDate	,
			@CostsheetProductID	= CostsheetProductID				,
			@ConsumedQty		= ISNULL(ConsumedQty,0)				, @ConsumedAmount		= ISNULL(ConsumedAmount,0)	,
			@CurrencyID			= CSR.CurrencyID					, @MainCurrencyID		= CSR.MainCurrencyID						
		FROM GenCostsheetProductsDetails CSR
			INNER JOIN GenCostsheets CS ON CSR.CostsheetID = CS.ID 
	WHERE CSR.ID = @ID

	SET @CostsheetDate = GETDATE()

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN
		SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		IF @LanguageID = 2
			SET @ErrorMessage = 'يرجة تعريف تاريخ البدء وتاريخ الانتهاء المتوقع  ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetProductsDetails
	WHERE CostsheetProductID	= @CostsheetProductID
		AND ID					<> @ID
		AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	--IF ISNULL(@TransCount, 0) > 0
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another  Costsheet Products :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetProductID)
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another For Costsheet Products :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetProductID)

	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID			= @CostSheetID
		AND (	CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		 IF @LanguageID = 2
			SET @ErrorMessage = 'تاريخ المقدر للبداية وتاريخ المقدر للانتهاء يتعارض مع ورقة التكلفة الرئيسية   ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	--IF @RFQTransID IS NULL
	--BEGIN
		
		SET @InvProductCost			= 0
		SET @InvTotalProductCost	= 0
		SET @TotalProductCost		= 0

		EXECUTE InvProducts_GetCosting_NEW			@ProductID			, @Qty			, @SiteID				,
													@StoreID			, 0				, @CostsheetDate		,
													@CompanyID			, @UserID		, @LanguageID			,
													@InvProductCost			OUTPUT		,
													@TotalProductCost		OUTPUT		, @ErrorMessage OUTPUT
	
		SET @AvailableQty = 0

		SELECT @AvailableQty = DBO.InvProduct_GetAvailableQtyByUOM	(	@ProductID		, @SiteID		, @StoreID	, @LocationID	, 
																		@RackID			, @ShelfID		, @BinID	, @UOMID		,
																		@CostsheetDate	, @CompanyID	)
		
		IF @ProductCost > 0 
		BEGIN
			SET @TotalProductCost = 0
			SET @TotalProductCost = @ProductCost * @Qty
		END

		IF @ProductCost <= 0
			SET @ProductCost = @InvProductCost

		IF @ConsumedQty <= 0
			SET @ConsumedQty = 0

		IF @ConsumedAmount <= 0
			SET @ConsumedAmount = 0

		IF ABS(@AvailableQty)		< 0.001	SET @AvailableQty = 0
				SET @AvailableQty	= CAST(@AvailableQty AS NUMERIC(18, 6))

		SET @Amount				= ISNULL(@Qty,0) * ISNULL(@productCost,0)
		SET @NetTotal			= @Amount + ISNULL(@ExtraCost,0)	
	
		SET @ProductCost		= DBO.Currency_GetRoundedValue(@ProductCost, @CurrencyID, -1)
		SET @TotalProductCost	= DBO.Currency_GetRoundedValue(@TotalProductCost, @CurrencyID, -1)	
		SET @Amount				= DBO.Currency_GetRoundedValue(@Amount, @MainCurrencyID, -1)
		SET @NetTotal			= DBO.Currency_GetRoundedValue(@NetTotal, @MainCurrencyID, -1)

		SET @RemainingQty		= ISNULL(@Qty		,0)	- ISNULL(@ConsumedQty		,0)
		SET @RemainingAmount	= ISNULL(@NetTotal	,0) - ISNULL(@ConsumedAmount	,0)

		UPDATE GenCostsheetProductsDetails
			SET AvailableQty	= @AvailableQty					,
				Amount			= @productCost					,
				TotalAmount		= @Amount						,
				NetTotal		= @NetTotal						,
				RemainingQty	= ISNULL(@RemainingQty		,0)	,
				RemainingAmount	= ISNULL(@RemainingAmount	,0)	,
				ConsumedQty		= ISNULL(@ConsumedQty		,0)	,
				ConsumedAmount	= ISNULL(@ConsumedAmount	,0)	,
				SelectForRFQ	= ISNULL(SelectForRFQ		,0)
		WHERE ID = @ID

	--END

END



-- SQL_STORED_PROCEDURE GenCostsheetResource_Clear
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResource_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @ResourceID					INT		
	DECLARE @CostsheetID				INT
	DECLARE @RankID						INT	
	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@ResourceID			= ID		,
			@RankID				= JobRoleRankID 
		FROM GenCostsheetResource
		WHERE ID = @ID

	IF @RankID IS Not Null
	BEGIN 
		
		DELETE GenCostsheetResourceAllowances
			WHERE CostSheetResourceID	= @ID

		DELETE GenCostSheetResourceOverheadCost
			WHERE CostSheetResourceID	= @ID
		
		UPDATE GenCostsheetResource
			SET BasicSalaryDailyCost			= 0 ,
				TotalBasicSalaryAmount			= 0	,
				TotalAllocatedBasicSalaryAmount	= 0	,
				AllowancesDailyCost				= 0	,
				TotalAllowancesAmount			= 0	,
				TotalAllocatedAllowancesAmount	= 0	,
				OverheadDailyCost				= 0	,
				TotalOverheadAmount				= 0	,
				TotalAllocatedOverheadAmount	= 0	,
				TotalAllocatedCost				= 0	,
				TotalPackageAmount				= 0
		WHERE ID = @ID 

		
	END
	--ELSE
	--BEGIN
		
	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Must Be Select Rank'
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'يجب اختيار رتبة'

	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN

	--END

END



-- SQL_STORED_PROCEDURE GenCostsheetResource_Create


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResource_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ResourceID							INT							DECLARE @TotalResourceCount					INT
	DECLARE @BasicSalaryAmount					DECIMAL(18, 6)				DECLARE @TotalAllowancesAmount				DECIMAL(18, 6)
	DECLARE @TotalPackageAmount					DECIMAL(18, 6)				DECLARE @NetTotal							DECIMAL(18, 6)	
	DECLARE @TotalAllocatedCost					DECIMAL(18,6)				DECLARE @EstimatedDays						DECIMAL(18, 6)	
	DECLARE @TotalAllocatedAllowance			DECIMAL(18,6)				DECLARE @TotalAllocatedBasicSalary			DECIMAL(18, 6)	
	DECLARE @TotalAllocatedOverHead				DECIMAL(18, 6)				DECLARE @ActualDaysInMonth					DECIMAL(18, 6)	
		
	DECLARE @DaysNumber							INT

	DECLARE @CostsheetID						INT							DECLARE @JobRoleID							INT
	DECLARE @JobRoleRankID						INT							DECLARE @TotalBasicSalaryAmount				DECIMAL(18,6)
	DECLARE @CostsheetStatusID					VARCHAR(50)					DECLARE @TotalAllowanceAmount				DECIMAL(18, 6)
	DECLARE @CountAllowanceTras					INT							DECLARE @CountOverHeadTras					INT
	DECLARE @MaxBS								DECIMAL(18, 6)				DECLARE @MinBS								DECIMAL(18, 6)				
	
	DECLARE @DescriptionEn						VARCHAR(50)					DECLARE	@DescriptionAr						VARCHAR(50)
	DECLARE @NetTotalOverHeadCost_W				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_C				DECIMAL(18, 6)
	DECLARE @NetTotalOverHeadCost				DECIMAL(18, 6)				
	DECLARE @AllowancesDailyCost				DECIMAL(18, 6)				DECLARE @OverheadDailyCost					DECIMAL(18, 6)
	DECLARE @BasicSalaryDailyCost				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_E				DECIMAL(18, 6)
	DECLARE @Nationalities						VARCHAR(250)				DECLARE @EOSType							VARCHAR(250)
	DECLARE @NumberOfWives						VARCHAR(250)				DECLARE @NumberOfChildren					VARCHAR(250)
	DECLARE @MaxNumberOfWives					VARCHAR(250)				DECLARE @MaxNumberOfChildren				VARCHAR(250)
	DECLARE @ContractDurationTo					VARCHAR(250)				DECLARE @ContractDurationFrom				VARCHAR(250)
	DECLARE @SponsorTransfereApplicable			BIT							DECLARE	@MainCurrencyID						VARCHAR(4)	
	DECLARE	@CurrencyID							VARCHAR(4)	

	DECLARE @TotalBasicSalaryAmount_Details		DECIMAL(18, 6)				DECLARE @TotalAllowancesAmount_Details		DECIMAL(18, 6)
	DECLARE @TotalOverheadAmount_Details		DECIMAL(18, 6)				DECLARE @TotalEstimatedHours_Details		DECIMAL(18, 6)
	DECLARE @TotalPackageAmount_Details			DECIMAL(18, 6)				DECLARE @TotalPackageDailyCost				DECIMAL(18,6)
	
	DECLARE @AllowanceAmount					DECIMAL(18,6)				DECLARE @TotalAllocatedAmount				DECIMAL(18,6)
	DECLARE @AllowanceAmountDailyCost			DECIMAL(18,6)
	DECLARE @BasicSalaryAmount_Details			DECIMAL(18,6)
	DECLARE @OnJobCount							DECIMAL(18,6)				DECLARE @RecruitmentCount					DECIMAL(18,6)
	DECLARE @BuyOutCount						DECIMAL(18,6)				DECLARE @ReferenceCostheetID				INT 
	DECLARE @HousingAllowance					DECIMAL(18,6)
	DECLARE @OverheadAmount						DECIMAL(18,6)				
	DECLARE @OverheadAmountDailyCost			DECIMAL(18,6)
	DECLARE @transportationAllowance			DECIMAL(18,6)
	DECLARE	@TransID							INT							DECLARE @CountID							INT
	DECLARE @EstimatedDays_Details 							DECIMAL(18,6)						
	DECLARE @TotalAllocatedCost_Details						DECIMAL(18,6)	
	DECLARE @ActualDaysInMonth_Details 						DECIMAL(18,6)	
	DECLARE @TotalAllocatedBasicSalaryAmount_Details 		DECIMAL(18,6)	
	DECLARE @TotalAllocatedAllowancesAmount_Details 		DECIMAL(18,6)	
	DECLARE @TotalAllocatedOverheadAmount_Details 			DECIMAL(18,6)	
	DECLARE @BasicSalaryDailyCost_Details 					DECIMAL(18,6)	
	DECLARE @AllowancesDailyCost_Details 					DECIMAL(18,6)	
	DECLARE @OverheadDailyCost_Details						DECIMAL(18,6)	

	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@CostsheetID					= CostsheetID								,
		--	@TotalResourceCount				= TotalResourceCount						,
			@BasicSalaryAmount				= ISNULL(CSR.BasicSalaryAmount,0)			,
			@OnJobCount						= ISNULL(OnJobCount	,0)						,
			@RecruitmentCount				= ISNULL(RecruitmentCount	,0)				,
			@BuyOutCount					= ISNULL(BuyOutCount	,0)					,
			@TotalAllowancesAmount			= TotalAllowancesAmount						,
			--@NetTotal						= NetTotal									,
			@TotalPackageAmount				= TotalPackageAmount						,
			@CostsheetStatusID				= CS.CostsheetStatusID						,
			@JobRoleID						= CSR.JobRoleID								,
			@Nationalities					= CSR.Nationalities							,
			@NumberOfWives					= ISNULL(CSR.NumberOfWifes,0)				,
			@NumberOfChildren				= ISNULL(CSR.NumberOfChildren,0)			,
			@EOSType						= CSR.EOSType								,
			@ContractDurationTo				= CSR.ContractDurationTo					,
			@ContractDurationFrom			= CSR.ContractDurationFrom					,
			@SponsorTransfereApplicable		= ISNULL(CSR.SponsorTransfereApplicable,0)	,
			@JobRoleRankID					= CSR.JobRoleRankID							,
			@DescriptionEn					= CSR.DescriptionEn							,
			@DescriptionAr					= CSR.DescriptionAr							,
			@MainCurrencyID					= MainCurrencyID							,
			@CurrencyID						= CSR.CurrencyID							,
			@EstimatedDays					= ISNULL(EstimatedDays		,0)				,
			@ActualDaysInMonth				= ISNULL(ActualDaysInMonth,0)				, 
			@ReferenceCostheetID			= ReferenceCostheetID
		FROM GenCostsheetResource CSR
			INNER JOIN GenCostsheets CS ON CS.ID = CSR.CostsheetID
	WHERE CSR.ID = @ID
	
	/*-- Added By Samah - 26-12-2021 --*/
	Select @HousingAllowance = IsNULL(Amount,0)
	  From GenCostsheetResourceAllowances
	 WHERE CostSheetResourceID = @ID
	   AND AllowanceTypeID = 22
	/*-- End of Code Added By Samah - 26-12-2021 --*/
	SELECT @transportationAllowance =  IsNULL(Amount,0)
	  From GenCostsheetResourceAllowances
	 WHERE CostSheetResourceID = @ID
	   AND AllowanceTypeID = 21

		SET @TotalResourceCount = 0 
		SET @TotalResourceCount	= ISNULL(@OnJobCount	,0) + ISNULL(@RecruitmentCount	,0)	 + ISNULL(@BuyOutCount	,0)	

		SELECT @MaxBS = ISNULL(MaximumBS,0)	,
			   @MinBS = ISNULL(MinimumBS,0)
			FROM HrJobRoleRanks	JR
				INNER JOIN HrOrgRanks	R ON JR.RankID = R.ID 
		WHERE JR.ID = @JobRoleRankID

		------ VALIDATION: Check If the basic salary between minimum basic salary and maximum basic salary 
		IF (ISNULL(@BasicSalaryAmount,0) NOT BETWEEN ISNULL(@MinBS,0) AND ISNULL(@MaxBS,0)) AND @JobRoleRankID IS NOT NULL AND @ReferenceCostheetID IS NULL 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Basic salary Should be between Maximum '+ CONVERT(VARCHAR(50),@MaxBS) +
									' and Minimum Basic salary ' + CONVERT(VARCHAR(50),@MinBS) + 'According To the selected Rank '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراَ! يجب ان يكون الراتب الاساسي بين الحد الادنى '+ CONVERT(VARCHAR(50),@MinBS) +
									'والحد الاعلى للراتب الاساسي '+ CONVERT(VARCHAR(50),@MaxBS) +'وفقا للدرجة المحددة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-------------------------------------------------------------------------------------		
		-----1: Update GOSI Calculation 
		---(BS + Housing Allowance) * 2% OR 22% 
		UPDATE GenCostSheetResourceOverheadCost 
		SET MonthlyAmount = (@BasicSalaryAmount +@HousingAllowance) *  Case @Nationalities when 'NON' Then 0.02 when 'SAU' Then 0.22 End
		WHERE ExpenseTypeID = 83
		AND CostSheetResourceID= @ID

		---2: Update EOS  Calculation 
		---(BS + Transportation + Housing Allowance) * 2% OR 22% 
		UPDATE GenCostSheetResourceOverheadCost 
		SET MonthlyAmount =  Case @EOSType when 1  Then (@BasicSalaryAmount +@HousingAllowance + @transportationAllowance)/12 when 2  Then (@BasicSalaryAmount +@HousingAllowance + @transportationAllowance)/24 End
		WHERE ExpenseTypeID = 22
		AND CostSheetResourceID= @ID
		--------------------------------------------------------------------------------------

		--IF ISNULL(@NumberOfChildren,0) > 0
		--BEGIN

			SELECT @MaxNumberOfChildren = ISNULL(MaxQty,0)
				FROM HrOrgRankOverheadCost RO
					LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
					LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
			WHERE JR.ID				= @JobRoleRankID
				AND RO.IssuedFor	= 'Children'

		
			SELECT @MaxNumberOfWives = MaxQty
				FROM HrOrgRankOverheadCost RO
					LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
					LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
			WHERE JR.ID			= @JobRoleRankID
				AND RO.IssuedFor	= 'Wife'



		UPDATE GenCostsheetResourceAllowances
			SET CostSheetID = @CostsheetID
		WHERE CostSheetResourceID = @ID
		
		UPDATE GenCostSheetResourceOverheadCost
			SET CostSheetID = @CostsheetID
		WHERE CostSheetResourceID = @ID
		
		UPDATE GenCostsheetResourceAllowances	
			SET Amount = (CalculationTypeAmount / 100) * @BasicSalaryAmount
		WHERE CostSheetResourceID	= @ID
		  AND CalculationTypeID		= 'BS Percentage'

		 UPDATE GenCostsheetResourceAllowances	
			SET Amount = CalculationTypeAmount 
		WHERE CostSheetResourceID	= @ID
		  AND CalculationTypeID		= 'Manual'

		DECLARE GenCostsheetResourceAllowances CURSOR FOR 
			SELECT  ID , ISNULL(Amount,0)
				FROM GenCostsheetResourceAllowances
					WHERE CostsheetResourceID	= @ID
					  AND ISNULL(Amount	,0)		> 0
				
		OPEN GenCostsheetResourceAllowances

		FETCH NEXT FROM GenCostsheetResourceAllowances INTO @TransID , @AllowanceAmount
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @TotalAllocatedAmount	= 0
			SET @TotalAllocatedAmount	= ISNULL(ISNULL(@AllowanceAmount, 0) / ISNULL(@ActualDaysInMonth,0), 0) * @EstimatedDays
			SET @TotalAllocatedAmount	= DBO.Currency_GetRoundedValue(@TotalAllocatedAmount, @CurrencyID, -1)

			UPDATE GenCostsheetResourceAllowances
				SET AllocatedAmount			= ISNULL(@TotalAllocatedAmount, 0)								,
					TotalAllocatedAmount	= ISNULL(@TotalAllocatedAmount, 0)	* ISNULL(@TotalResourceCount , 0 )	,
					TotalResourceCount		= ISNULL(@TotalResourceCount , 0 )
			WHERE ID = @TransID

			FETCH NEXT FROM GenCostsheetResourceAllowances INTO @TransID , @AllowanceAmount

		END
		CLOSE GenCostsheetResourceAllowances
		DEALLOCATE GenCostsheetResourceAllowances

		DECLARE GenCostSheetResourceOverheadCost CURSOR FOR 
			SELECT  ID , ISNULL(MonthlyAmount,0) 
				FROM GenCostSheetResourceOverheadCost
				WHERE CostsheetResourceID		= @ID
				  AND ISNULL(MonthlyAmount, 0)	> 0
				
		OPEN GenCostSheetResourceOverheadCost 
		FETCH NEXT FROM GenCostSheetResourceOverheadCost INTO @TransID , @OverheadAmount
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
		
			SET @TotalAllocatedAmount	= 0
			SET @TotalAllocatedAmount	= ISNULL(ISNULL(@OverheadAmount, 0) / ISNULL(@ActualDaysInMonth,0), 0) * @EstimatedDays
			SET @TotalAllocatedAmount	= DBO.Currency_GetRoundedValue(@TotalAllocatedAmount, @CurrencyID, -1)

			UPDATE GenCostSheetResourceOverheadCost
				SET AllocatedAmount			= ISNULL(@TotalAllocatedAmount,0)								,
					TotalAllocatedAmount	= ISNULL(@TotalAllocatedAmount, 0)	* ISNULL(@TotalResourceCount , 0 )	,
					TotalResourceCount		= ISNULL(@TotalResourceCount , 0 )
			WHERE ID = @TransID

			FETCH NEXT FROM GenCostSheetResourceOverheadCost INTO @TransID , @OverheadAmount

		END
		CLOSE GenCostSheetResourceOverheadCost
		DEALLOCATE GenCostSheetResourceOverheadCost

		UPDATE GenCostsheetResourceAllowances
			SET AllocatedAmount = ISNULL(AllocatedAmount, 0)
		WHERE CostSheetResourceID	= @ID

		UPDATE GenCostSheetResourceOverheadCost
			SET AllocatedAmount = ISNULL(AllocatedAmount, 0)
		WHERE CostSheetResourceID	= @ID

		SET @TotalAllowanceAmount		= 0
		SET @TotalAllocatedAllowance	= 0
		SET @NetTotalOverHeadCost_W		= 0
		SET @TotalAllocatedOverHead		= 0
		SET @NetTotalOverHeadCost_C		= 0
		SET @NetTotalOverHeadCost_E		= 0

		SELECT	@TotalAllowanceAmount		= SUM(ISNULL(Amount,0))			,
				@TotalAllocatedAllowance	= SUM(ISNULL(AllocatedAmount,0)) 
			FROM GenCostsheetResourceAllowances
		WHERE CostSheetResourceID = @ID

		SELECT	@NetTotalOverHeadCost_W	= SUM (ISNULL(MonthlyAmount,0))
			FROM GenCostsheetResourceOverheadCost
		WHERE CostSheetResourceID	= @ID
		  AND IssuedFor				= 'Wife'

		SELECT @NetTotalOverHeadCost_C = SUM (ISNULL(MonthlyAmount,0))
			FROM GenCostsheetResourceOverheadCost
		WHERE CostSheetResourceID	= @ID
		  AND IssuedFor				= 'Children'

		SELECT @NetTotalOverHeadCost_E = SUM (ISNULL(MonthlyAmount,0))
			FROM GenCostsheetResourceOverheadCost
		WHERE CostSheetResourceID	= @ID
		  AND IssuedFor				= 'Employee'
		
		-- abubaker
		SET @TotalAllowanceAmount		= DBO.Currency_GetRoundedValue(@TotalAllowanceAmount	, @CurrencyID, -1)
		SET @NetTotalOverHeadCost_W		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_W	, @CurrencyID, -1)
		SET @NetTotalOverHeadCost_C		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_C	, @CurrencyID, -1)
		SET @NetTotalOverHeadCost_C		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_C	, @CurrencyID, -1)
		SET @NetTotalOverHeadCost_E		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_E	, @CurrencyID, -1)

		
		IF @NetTotalOverHeadCost_E > 0
			SET @NetTotalOverHeadCost_E	= ISNULL(@NetTotalOverHeadCost_E, 0) * ISNULL(@TotalResourceCount, 0)

		SET @NetTotalOverHeadCost		= ISNULL(@NetTotalOverHeadCost_W, 0) + ISNULL(@NetTotalOverHeadCost_C, 0) + ISNULL(@NetTotalOverHeadCost_E, 0)

		SET @TotalAllowanceAmount		= ISNULL(@TotalAllowanceAmount, 0) * ISNULL(@TotalResourceCount, 0)

		SET @TotalAllowanceAmount		= DBO.Currency_GetRoundedValue(@TotalAllowanceAmount, @CurrencyID, -1)

		SET @NetTotalOverHeadCost		= @NetTotalOverHeadCost * ISNULL(@TotalResourceCount, 0)

		SET @NetTotalOverHeadCost		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost, @CurrencyID, -1)

		SET @TotalBasicSalaryAmount		= 0
		SET @TotalBasicSalaryAmount		= @BasicSalaryAmount * ISNULL(@TotalResourceCount,1)	

		SET @TotalBasicSalaryAmount		= DBO.Currency_GetRoundedValue(@TotalBasicSalaryAmount, @CurrencyID, -1)

		SET @TotalPackageAmount			= ISNULL(@TotalBasicSalaryAmount,0) + ISNULL(@TotalAllowanceAmount,0) + ISNULL(@NetTotalOverHeadCost,0)
		
		SET @TotalPackageAmount			= DBO.Currency_GetRoundedValue(@TotalPackageAmount, @CurrencyID, -1)

		UPDATE GenCostsheetResource
			SET TotalAllowancesAmount	= @TotalAllowanceAmount							,
				TotalOverheadAmount		= @NetTotalOverHeadCost							,
				TotalPackageAmount		= @TotalPackageAmount							,
				TotalResourceCount		= @TotalResourceCount						,
			--	NetTotal				= @TotalPackageAmount	* @TotalResourceCount	,
				TotalBasicSalaryAmount	= @TotalBasicSalaryAmount	
		WHERE ID = @ID
		AND ReferenceCostheetID IS NULL 

			--?????
		SELECT @TotalAllocatedOverHead	= SUM(ISNULL(AllocatedAmount,0)) 
			FROM GenCostsheetResourceOverheadCost
		WHERE CostSheetResourceID	= @ID

		SET @DaysNumber	= DAY(EOMONTH(GETDATE())) 

		IF ISNULL(@ActualDaysInMonth,0) > 0
		BEGIN
			
			SET @TotalPackageDailyCost		= 0
			SET @TotalPackageDailyCost		= ISNULL(@TotalPackageAmount,0)		/ @ActualDaysInMonth

			SET	@AllowancesDailyCost		= 0
			SET @AllowancesDailyCost		= ISNULL(@TotalAllowanceAmount,0)	/ @ActualDaysInMonth

			SET	@BasicSalaryDailyCost		= 0
			SET @BasicSalaryDailyCost		= ISNULL(@TotalBasicSalaryAmount,0) / @ActualDaysInMonth

			SET	@OverheadDailyCost			= 0
			SET @OverheadDailyCost			= ISNULL(@NetTotalOverHeadCost,0)	/ @ActualDaysInMonth

		END
		
		--SET @TotalAllocatedAllowance	= 0
		SET @TotalAllocatedAllowance	= ISNULL(@TotalAllocatedAllowance,0)	* @TotalResourceCount
		
		SET @TotalAllocatedAllowance	= DBO.Currency_GetRoundedValue(@TotalAllocatedAllowance	, @CurrencyID, -1)

		SET @TotalAllocatedBasicSalary	= 0
		SET @TotalAllocatedBasicSalary	= ISNULL(@BasicSalaryDailyCost,0)	* @EstimatedDays

		SET @TotalAllocatedBasicSalary	= DBO.Currency_GetRoundedValue(@TotalAllocatedBasicSalary	, @CurrencyID, -1)

		--SET @TotalAllocatedOverHead		= 0
		SET @TotalAllocatedOverHead		= ISNULL(@TotalAllocatedOverHead,0)		* @TotalResourceCount

		SET @TotalAllocatedOverHead		= DBO.Currency_GetRoundedValue(@TotalAllocatedOverHead	, @CurrencyID, -1)

		SET @TotalAllocatedCost			= 0
		SET @TotalAllocatedCost			= ISNULL(@TotalAllocatedAllowance,0) + ISNULL(@TotalAllocatedBasicSalary,0) + ISNULL(@TotalAllocatedOverHead,0)
		
		SET @TotalAllocatedCost			= DBO.Currency_GetRoundedValue(@TotalAllocatedCost	, @CurrencyID, -1)

		UPDATE GenCostsheetResource
			SET TotalAllocatedCost				= @TotalAllocatedCost			,
				AllowancesDailyCost				= @AllowancesDailyCost			,
				BasicSalaryDailyCost			= @BasicSalaryDailyCost			,
				OverheadDailyCost				= @OverheadDailyCost			,
				TotalAllocatedAllowancesAmount	= @TotalAllocatedAllowance		,
				TotalAllocatedBasicSalaryAmount	= @TotalAllocatedBasicSalary	,
				TotalAllocatedOverheadAmount	= @TotalAllocatedOverHead
		WHERE ID = @ID



		UPDATE GenCostsheetResourceDetails
			SET	CostsheetID		= @CostsheetID
		WHERE CostsheetResourceID = @ID


	
		DECLARE GenCostsheetResourceDetails CURSOR FOR 
			SELECT  ID 
				FROM GenCostsheetResourceDetails
					WHERE CostsheetResourceID = @ID
				
		OPEN GenCostsheetResourceDetails
		FETCH NEXT FROM GenCostsheetResourceDetails INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
		
			EXECUTE GenCostsheetResourceDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM GenCostsheetResourceDetails INTO @TransID

		END
		CLOSE GenCostsheetResourceDetails
		DEALLOCATE GenCostsheetResourceDetails

		--## GenCostsheetResourceDetails ##-- END	

		SET @TotalBasicSalaryAmount_Details	   = 0
		SET @TotalAllowancesAmount_Details	   = 0
		SET @TotalEstimatedHours_Details	   = 0
		SET @TotalOverheadAmount_Details	   = 0
		SET @TotalPackageAmount_Details		   = 0

		SET @CountID = 0

		SELECT @CountID = COUNT(ID)
			FROM GenCostsheetResourceDetails 
		WHERE CostsheetResourceID = @ID
		 
		IF @CountID > 0
		BEGIN
			SELECT
			@BasicSalaryAmount_Details							= ISNULL(SUM(BasicSalaryAmount						),0)	,
			@TotalBasicSalaryAmount_Details 					= ISNULL(SUM(TotalBasicSalaryAmount					),0)	,
			@TotalAllowancesAmount_Details 						= ISNULL(SUM(TotalAllowancesAmount					),0)	,
			@TotalOverheadAmount_Details 						= ISNULL(SUM(TotalOverheadAmount					),0)	,
			@TotalPackageAmount_Details 						= ISNULL(SUM(TotalPackageAmount						),0)	,
			@TotalEstimatedHours_Details 						= ISNULL(SUM(TotalEstimatedHours					),0)	,
			@EstimatedDays_Details 								= ISNULL(SUM(EstimatedDays							),0)	,
			@TotalAllocatedCost_Details							= ISNULL(SUM(TotalAllocatedCost						),0)	,	
			@ActualDaysInMonth_Details 							= ISNULL(SUM(ActualDaysInMonth						),0)	,
			@TotalAllocatedBasicSalaryAmount_Details 			= ISNULL(SUM(TotalAllocatedBasicSalaryAmount		),0)	,
			@TotalAllocatedAllowancesAmount_Details 			= ISNULL(SUM(TotalAllocatedAllowancesAmount			),0)	,
			@TotalAllocatedOverheadAmount_Details 				= ISNULL(SUM(TotalAllocatedOverheadAmount			),0)	,
			@BasicSalaryDailyCost_Details 						= ISNULL(SUM(BasicSalaryDailyCost					),0)	,
			@AllowancesDailyCost_Details 						= ISNULL(SUM(AllowancesDailyCost					),0)	,
			@OverheadDailyCost_Details							= ISNULL(SUM(OverheadDailyCost						),0)	
				FROM GenCostsheetResourceDetails
			WHERE CostsheetResourceID = @ID
				
			SET @BasicSalaryAmount_Details						=  DBO.Currency_GetRoundedValue(@BasicSalaryAmount_Details						, @CurrencyID, -1)
			SET @TotalBasicSalaryAmount_Details 				=  DBO.Currency_GetRoundedValue(@TotalBasicSalaryAmount_Details 				, @CurrencyID, -1)
			SET @TotalAllowancesAmount_Details 					=  DBO.Currency_GetRoundedValue(@TotalAllowancesAmount_Details 					, @CurrencyID, -1)
			SET @TotalOverheadAmount_Details 					=  DBO.Currency_GetRoundedValue(@TotalOverheadAmount_Details 					, @CurrencyID, -1)
			SET @TotalPackageAmount_Details 					=  DBO.Currency_GetRoundedValue(@TotalPackageAmount_Details 					, @CurrencyID, -1)
			SET @TotalEstimatedHours_Details 					=  DBO.Currency_GetRoundedValue(@TotalEstimatedHours_Details 					, @CurrencyID, -1)
			SET @EstimatedDays_Details 							=  DBO.Currency_GetRoundedValue(@EstimatedDays_Details 							, @CurrencyID, -1)
			SET @TotalAllocatedCost_Details						=  DBO.Currency_GetRoundedValue(@TotalAllocatedCost_Details						, @CurrencyID, -1)
			SET @ActualDaysInMonth_Details 						=  DBO.Currency_GetRoundedValue(@ActualDaysInMonth_Details 						, @CurrencyID, -1)
			SET @TotalAllocatedBasicSalaryAmount_Details 		=  DBO.Currency_GetRoundedValue(@TotalAllocatedBasicSalaryAmount_Details 		, @CurrencyID, -1)
			SET @TotalAllocatedAllowancesAmount_Details 		=  DBO.Currency_GetRoundedValue(@TotalAllocatedAllowancesAmount_Details 		, @CurrencyID, -1)
			SET @TotalAllocatedOverheadAmount_Details 			=  DBO.Currency_GetRoundedValue(@TotalAllocatedOverheadAmount_Details 			, @CurrencyID, -1)
			SET @BasicSalaryDailyCost_Details 					=  DBO.Currency_GetRoundedValue(@BasicSalaryDailyCost_Details 					, @CurrencyID, -1)
			SET @AllowancesDailyCost_Details 					=  DBO.Currency_GetRoundedValue(@AllowancesDailyCost_Details 					, @CurrencyID, -1)
			SET @OverheadDailyCost_Details						=  DBO.Currency_GetRoundedValue(@OverheadDailyCost_Details						, @CurrencyID, -1)


		UPDATE GenCostsheetResource		
			SET  BasicSalaryAmount							= @BasicSalaryAmount_Details						, 			
			 TotalBasicSalaryAmount							= @TotalBasicSalaryAmount_Details 					, 
			 TotalAllowancesAmount							= @TotalAllowancesAmount_Details 					, 
			 TotalOverheadAmount							= @TotalOverheadAmount_Details 						, 
			 TotalPackageAmount								= @TotalPackageAmount_Details 						, 
			 TotalEstimatedHours							= @TotalEstimatedHours_Details 						, 
			 EstimatedDays									= @EstimatedDays_Details 							, 
			 TotalAllocatedCost								= @TotalAllocatedCost_Details						, 
			 ActualDaysInMonth								= @ActualDaysInMonth_Details 						, 
			 TotalAllocatedBasicSalaryAmount				= @TotalAllocatedBasicSalaryAmount_Details 			, 
			 TotalAllocatedAllowancesAmount					= @TotalAllocatedAllowancesAmount_Details 			, 
			 TotalAllocatedOverheadAmount					= @TotalAllocatedOverheadAmount_Details 			, 
			 BasicSalaryDailyCost							= @BasicSalaryDailyCost_Details 					, 
			 AllowancesDailyCost							= @AllowancesDailyCost_Details 						, 
			 OverheadDailyCost								= @OverheadDailyCost_Details						
			 
		WHERE ID = @ID


		END

	END
	




-- SQL_STORED_PROCEDURE GenCostsheetResource_Duplicate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResource_Duplicate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ResourceID					INT		
	DECLARE @CostsheetID				INT
	DECLARE @RankID						INT	
	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@CostsheetID		= CostsheetID	,
			@ResourceID			= ID			,
			@RankID				= JobRoleRankID 
		FROM GenCostsheetResource
	WHERE ID = @ID

	INSERT INTO GenCostsheetResource
        (	CompanyID						, CostsheetID						, ReferenceCostheetID			,		 
			JobRoleID						, JobRoleRankID						, DescriptionEn					, DescriptionAr				, 
			OnJobCount						, RecruitmentCount					, BuyOutCount					, TotalResourceCount		, 
			ContractDurationFrom			, ContractDurationTo				, NumberOfWifes					, NumberOfChildren			, 
			Nationalities					, EOSType							, SponsorTransfereApplicable	, BasicSalaryAmount			, 
			TotalBasicSalaryAmount			, TotalAllowancesAmount				, TotalOverheadAmount			, 
			TotalPackageAmount				, EstimatedHours					, TotalEstimatedHours			, EstimatedDays				, 
			TotalAllocatedCost				, CurrencyID						, ActualDaysInMonth				, 
			TotalAllocatedBasicSalaryAmount	, TotalAllocatedAllowancesAmount	, TotalAllocatedOverheadAmount	, 
			BasicSalaryDailyCost			, AllowancesDailyCost				, OverheadDailyCost				, 
			Note							, CreatedUser						, CreatedDate					, 
			ContractTypeID					, NatureOfWorkID
		)
	SELECT	@CompanyID						, @CostsheetID						, NULL							,		 
			JobRoleID						, JobRoleRankID						, DescriptionEn					, DescriptionAr				, 
			OnJobCount						, RecruitmentCount					, BuyOutCount					, TotalResourceCount		, 
			0								, 0									, 0								, 0							, 
			NULL							, NULL								, 0								, BasicSalaryAmount			, 
			0								, 0									, 0								, 
			0								, EstimatedHours					, TotalEstimatedHours			, EstimatedDays				, 
			0								, CurrencyID						, ActualDaysInMonth				, 
			0								, 0									, 0								, 
			0								, 0									, 0								, 
			Note							, @UserID							, GETDATE()						, 
			ContractTypeID					, NatureOfWorkID
		FROM GenCostsheetResource
	WHERE ID = @ID 
	
END



-- SQL_STORED_PROCEDURE GenCostsheetResource_Fetch

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResource_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ResourceID							INT							DECLARE @TotalResourceCount					INT
	DECLARE @BasicSalaryAmount					DECIMAL(18, 6)				DECLARE @TotalAllowancesAmount				DECIMAL(18, 6)
	DECLARE @TotalPackageAmount					DECIMAL(18, 6)				DECLARE @NetTotal							DECIMAL(18, 6)	
	DECLARE @CostsheetID							INT						DECLARE @JobRoleID							INT
	DECLARE @JobRoleRankID						INT
	DECLARE @CostsheetStatusID					VARCHAR(50)					DECLARE @TotalAllowanceAmount				DECIMAL(18, 6)
	DECLARE @CountAllowanceTras					INT							DECLARE @CountOverHeadTras					INT
	DECLARE @MaxBS								DECIMAL(18, 6)				DECLARE @MinBS								DECIMAL(18, 6)				
			
	DECLARE @NetTotalOverHeadCost_W				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_C				DECIMAL(18, 6)
	DECLARE @NetTotalOverHeadCost				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_E				DECIMAL(18, 6)
	DECLARE @Nationalities						VARCHAR(MAX)				DECLARE @EOSType							VARCHAR(250)
	DECLARE @NumberOfWives						VARCHAR(250)				DECLARE @NumberOfChildren					VARCHAR(250)
	DECLARE @MaxNumberOfWives					VARCHAR(250)				DECLARE @MaxNumberOfChildren				VARCHAR(250)
	DECLARE @ContractDurationTo					VARCHAR(250)				DECLARE @ContractDurationFrom				VARCHAR(250)
	DECLARE @SponsorTransfereApplicable			BIT							DECLARE	@MainCurrencyID						VARCHAR(4)	
	DECLARE @NatureOfWorkID						INT							DECLARE @ContractTypeID						INT
	DECLARE @RankID								INT							DECLARE @NationalityID						VARCHAR(MAX)

	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@TotalResourceCount				= TotalResourceCount							,
			@BasicSalaryAmount				= ISNULL(CSR.BasicSalaryAmount , 0 )			,
			@TotalAllowancesAmount			= TotalAllowancesAmount							,
			--@NetTotal						= NetTotal										,
			@TotalPackageAmount				= TotalPackageAmount							,
			@CostsheetStatusID				= CS.CostsheetStatusID							,
			@JobRoleID						= CSR.JobRoleID									,
			@NationalityID					= CSR.Nationalities								,
			@NumberOfWives					= ISNULL(CSR.NumberOfWifes , 0 )				,
			@NumberOfChildren				= ISNULL(CSR.NumberOfChildren , 0 )				,
			@EOSType						= CSR.EOSType									,
			@ContractDurationTo				= CSR.ContractDurationTo						,
			@ContractDurationFrom			= CSR.ContractDurationFrom						,
			@NatureOfWorkID					= NatureOfWorkID								,
			@ContractTypeID					= CSR.ContractTypeID							,
			@SponsorTransfereApplicable		= ISNULL(CSR.SponsorTransfereApplicable , 0 )	,
			@JobRoleRankID					= CSR.JobRoleRankID								,
			@MainCurrencyID					= MainCurrencyID										
		FROM GenCostsheetResource CSR
			INNER JOIN GenCostsheets CS ON CS.ID = CSR.CostsheetID
	WHERE CSR.ID = @ID

	IF @CostsheetStatusID = 'Created' 
	BEGIN
		
		SELECT @MaxBS = ISNULL(MaximumBS , 0 )	,
			   @MinBS = ISNULL(MinimumBS , 0 )
			FROM HrJobRoleRanks	JR
				INNER JOIN HrOrgRanks	R ON JR.RankID = R.ID 
		WHERE JR.ID = @JobRoleRankID

		------ VALIDATION: Check If the basic salary between minimum basic salary and maximum basic salary 
		IF (ISNULL(@BasicSalaryAmount , 0 ) NOT BETWEEN ISNULL(@MinBS , 0 ) AND ISNULL(@MaxBS , 0 ) ) AND @JobRoleRankID IS NOT NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Basic salary Should be between Maximum and Minimum Basic salary According To the selected Rank '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراَ! يجب ان يكون الراتب الاساسي بين الحد الادنى والحد الاعلى للراتب الاساسي وفقا للدرجة المحددة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE GenCostsheetResourceAllowances
			WHERE CostSheetResourceID = @ID

		INSERT INTO GenCostsheetResourceAllowances
			(	CompanyID				, RankID				, AllowanceTypeID			, DescriptionEn			,
				DescriptionAr			, CalculationTypeID		, CalculationTypeAmount		, Amount				,
				TotalAllocatedAmount	, Note					, CostSheetResourceID	, CostSheetID
			)
		SELECT	@CompanyID				,  R.ID					, AllowanceTypeID			, RA.DescriptionEn		, 
				RA.DescriptionAr		, CalculationTypeID		, CalculationTypeAmount		, 0						, 
				0						, RA.Note				, @ID					, @CostsheetID
			FROM  HrOrgRankAllowances RA
				LEFT JOIN HrOrgRanks		R	ON R.ID			= RA.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
		WHERE JR.ID					= @JobRoleRankID
		  AND (RA.NatureOfWorkID	IS NULL 
			OR RA.NatureOfWorkID	= ISNULL(@NatureOfWorkID , RA.NatureOfWorkID ))
		   AND (RA.ContractTypeID	IS NULL 
			OR RA.ContractTypeID	= ISNULL(@ContractTypeID , RA.ContractTypeID ))
		
		SET @CountOverHeadTras = 0

		SELECT @CountOverHeadTras = COUNT(ID) 
			FROM GenCostsheetResourceOverheadCost
		WHERE CostSheetResourceID = @ID
			
		DELETE GenCostsheetResourceOverheadCost
			WHERE CostSheetResourceID = @ID
				
		SELECT	@ID							OverheadID		,
				R.ID						RankID			, 
				ExpenseTypeID				ExpenseTypeID	, 
				RO.DescriptionEn			DescriptionEn	, 
				RO.DescriptionAr			DescriptionAr	, 
				IssuedFor					IssuedFor		,
				ISNULL(MonthlyAmount ,0 )	MonthlyAmount	,
				ISNULL(MaxQty		,0 )	MaxQty			,
				Notes						Notes			
				INTO #HrOrgRankOverheadCost
			FROM HrOrgRankOverheadCost		RO
				LEFT JOIN HrOrgRanks		R	 ON R.ID		= RO.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
			--	CROSS JOIN (SELECT ID NatID FROM DBO.GenConvertListToVarcharArray(@NationalityID)) Nationality 
		WHERE JR.ID									= @JobRoleRankID
		  AND (RO.EOSTypes							IS NULL 
		  	OR ISNULL(RO.EOSTypes,0)				= ISNULL(@EOSType , ISNULL(RO.EOSTypes , 0)	)
		  AND (ISNULL(RO.ContractDurationFrom,0)	= 0
		  	OR ISNULL(RO.ContractDurationFrom,0)	= ISNULL(@ContractDurationFrom , RO.ContractDurationFrom	))
		  AND (ISNULL(RO.ContractDurationTo,0)		= 0
		  	OR ISNULL(RO.ContractDurationTo,0)		= ISNULL(@ContractDurationTo , RO.ContractDurationTo	))
		  AND (RO.SponsorTransfereApplicable		IS NULL 
		  	OR RO.SponsorTransfereApplicable		= ISNULL(@SponsorTransfereApplicable , RO.SponsorTransfereApplicable))) 
		  AND( @NationalityID						IS NULL 
			OR @NationalityID						IN (SELECT ID NatID FROM DBO.GenConvertListToVarcharArray(RO.Nationalities)))


			----------------------
	---	Bazy Where statment
			--WHERE JR.ID									= @JobRoleRankID
		 -- AND ((RO.EOSTypes							IS NULL 
		 -- 	OR ISNULL(RO.EOSTypes,0)				= ISNULL(@EOSType , ISNULL(RO.EOSTypes , 0)	))
			----added by samah 
			--AND (RO.ContractTypeID		IS NULL 
		 -- 	OR RO.ContractTypeID		= ISNULL(@ContractTypeID , RO.ContractTypeID)) 
		 -- AND( @NationalityID						IS NULL 
			--OR @NationalityID						IN (SELECT ID NatID FROM DBO.GenConvertListToVarcharArray(RO.Nationalities)))
			--)
			----------------------
		INSERT INTO GenCostsheetResourceOverheadCost
			(	CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
				DescriptionAr		, IssuedFor				, MonthlyAmount		, 
				Notes				, CostSheetResourceID	, CostSheetID
			)
		SELECT DISTINCT	
				@CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
				DescriptionAr		, IssuedFor				, MonthlyAmount		, 
				Notes				, @ID					, @CostsheetID
			FROM #HrOrgRankOverheadCost
		WHERE IssuedFor = 'Employee'

		IF ISNULL(@NumberOfChildren , 0 ) > 0
		BEGIN
				
			UPDATE #HrOrgRankOverheadCost
				SET MonthlyAmount = MonthlyAmount * MaxQty
			WHERE OverheadID		= @ID
			  AND @NumberOfChildren	>= MaxQty
			  AND IssuedFor			= 'Children'

			UPDATE #HrOrgRankOverheadCost
				SET MonthlyAmount = MonthlyAmount * @NumberOfChildren
			WHERE OverheadID		= @ID
			  AND @NumberOfChildren	< MaxQty
			  AND IssuedFor			= 'Children'

			INSERT INTO GenCostsheetResourceOverheadCost
				(	CompanyID			, RankID					, ExpenseTypeID		, DescriptionEn		, 
					DescriptionAr		, IssuedFor				, MonthlyAmount		, 
					Notes				, CostSheetResourceID	, CostSheetID
				)
			SELECT	DISTINCT
					@CompanyID			, RankID					, ExpenseTypeID		, DescriptionEn		, 
					DescriptionAr		, IssuedFor				, MonthlyAmount		, 
					Notes				, @ID					, @CostsheetID
				FROM #HrOrgRankOverheadCost
			WHERE IssuedFor	= 'Children'
			
		END

		IF ISNULL(@NumberOfWives , 0 ) > 0
		BEGIN

			UPDATE #HrOrgRankOverheadCost
				SET MonthlyAmount = MonthlyAmount * MaxQty
			WHERE OverheadID		= @ID
			  AND @NumberOfWives	>= MaxQty
			  AND IssuedFor			= 'Wife'

			UPDATE #HrOrgRankOverheadCost
				SET MonthlyAmount = MonthlyAmount * @NumberOfWives
			WHERE OverheadID		= @ID
			  AND @NumberOfWives	< MaxQty
			  AND IssuedFor			= 'Wife'

			INSERT INTO GenCostsheetResourceOverheadCost
				(	CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
					DescriptionAr		, IssuedFor				, MonthlyAmount		, 
					Notes				, CostSheetResourceID	, CostSheetID
				)
			SELECT	DISTINCT
					@CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
					DescriptionAr		, IssuedFor				, MonthlyAmount		, 
					Notes				, @ID					, @CostsheetID
				FROM #HrOrgRankOverheadCost
			WHERE IssuedFor	= 'Wife'

		END
				
	END

END


-- SQL_STORED_PROCEDURE GenCostsheetResource_Fetch_Backup

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResource_Fetch_Backup] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ResourceID							INT							DECLARE @TotalResourceCount					INT
	DECLARE @BasicSalaryAmount					DECIMAL(18, 6)				DECLARE @TotalAllowancesAmount				DECIMAL(18, 6)
	DECLARE @TotalPackageAmount					DECIMAL(18, 6)				DECLARE @NetTotal							DECIMAL(18, 6)	
	DECLARE @CostsheetID						INT							DECLARE @JobRoleID							INT
	DECLARE @JobRoleRankID						INT
	DECLARE @CostsheetStatusID					VARCHAR(50)					DECLARE @TotalAllowanceAmount				DECIMAL(18, 6)
	DECLARE @CountAllowanceTras					INT							DECLARE @CountOverHeadTras					INT
	DECLARE @MaxBS								DECIMAL(18, 6)				DECLARE @MinBS								DECIMAL(18, 6)				
			
	DECLARE @NetTotalOverHeadCost_W				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_C				DECIMAL(18, 6)
	DECLARE @NetTotalOverHeadCost				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_E				DECIMAL(18, 6)
	DECLARE @Nationalities						VARCHAR(MAX)				DECLARE @EOSType							VARCHAR(250)
	DECLARE @NumberOfWives						VARCHAR(250)				DECLARE @NumberOfChildren					VARCHAR(250)
	DECLARE @MaxNumberOfWives					VARCHAR(250)				DECLARE @MaxNumberOfChildren				VARCHAR(250)
	DECLARE @ContractDurationTo					VARCHAR(250)				DECLARE @ContractDurationFrom				VARCHAR(250)
	DECLARE @SponsorTransfereApplicable			BIT							DECLARE	@MainCurrencyID						VARCHAR(4)	
	DECLARE @NatureOfWorkID						INT							DECLARE @ContractTypeID						INT
	DECLARE @RankID								INT							DECLARE @NationalityID						VARCHAR(MAX)

	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@TotalResourceCount				= TotalResourceCount						,
			@BasicSalaryAmount				= ISNULL(CSR.BasicSalaryAmount,0)			,
			@TotalAllowancesAmount			= TotalAllowancesAmount						,
			--@NetTotal						= NetTotal									,
			@TotalPackageAmount				= TotalPackageAmount						,
			@CostsheetStatusID				= CS.CostsheetStatusID						,
			@JobRoleID						= CSR.JobRoleID								,
			@NationalityID					= CSR.Nationalities							,
			@NumberOfWives					= ISNULL(CSR.NumberOfWifes,0)				,
			@NumberOfChildren				= ISNULL(CSR.NumberOfChildren,0)			,
			@EOSType						= CSR.EOSType								,
			@ContractDurationTo				= CSR.ContractDurationTo					,
			@ContractDurationFrom			= CSR.ContractDurationFrom					,
			@NatureOfWorkID					= NatureOfWorkID							,
			@ContractTypeID					= CSR.ContractTypeID						,
			@SponsorTransfereApplicable		= ISNULL(CSR.SponsorTransfereApplicable,0)	,
			@JobRoleRankID					= CSR.JobRoleRankID							,
			@MainCurrencyID					= MainCurrencyID										
		FROM GenCostsheetResource CSR
			INNER JOIN GenCostsheets CS ON CS.ID = CSR.CostsheetID
	WHERE CSR.ID = @ID

	IF @CostsheetStatusID = 'Created' 
	BEGIN
		
		--11### @@NationalityID
		--SELECT @ID AS ID , ID AS NationalityID , DescriptionEn , DescriptionAr INTO #Nationalities_H
		--	FROM GenCountries
		--WHERE ISNULL(@NationalityID , '')													<>''
		--	AND DBO.Gen_MultiCheckBox_Compare (@NationalityID , CONVERT(VARCHAR(50) , ID))	= 1

		--IF ISNULL(@NationalityID , '') = ''
		--BEGIN
		
		--	SET @NationalityID	= NULL
	
		--END

		SELECT @MaxBS = ISNULL(MaximumBS,0)	,
			   @MinBS = ISNULL(MinimumBS,0)
			FROM HrJobRoleRanks	JR
				INNER JOIN HrOrgRanks	R ON JR.RankID = R.ID 
		WHERE JR.ID = @JobRoleRankID

		------ VALIDATION: Check If the basic salary between minimum basic salary and maximum basic salary 
		IF (ISNULL(@BasicSalaryAmount,0) NOT BETWEEN ISNULL(@MinBS,0) AND ISNULL(@MaxBS,0)) AND @JobRoleRankID IS NOT NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Basic salary Should be between Maximum and Minimum Basic salary According To the selected Rank '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراَ! يجب ان يكون الراتب الاساسي بين الحد الادنى والحد الاعلى للراتب الاساسي وفقا للدرجة المحددة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE GenCostsheetResourceAllowances
			WHERE CostSheetResourceID = @ID

		INSERT INTO GenCostsheetResourceAllowances
			(	CompanyID			, RankID				, AllowanceTypeID			, DescriptionEn			,
				DescriptionAr		, CalculationTypeID		, CalculationTypeAmount		, Amount				,
				Note				, CostSheetResourceID	, CostSheetID
			)
		SELECT	@CompanyID			,  R.ID					, AllowanceTypeID			, RA.DescriptionEn		, 
				RA.DescriptionAr	, CalculationTypeID		, CalculationTypeAmount		, 0						, 
				RA.Note				, @ID					, @CostsheetID
			FROM  HrOrgRankAllowances RA
				LEFT JOIN HrOrgRanks		R	ON R.ID			= RA.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
		WHERE JR.ID							= @JobRoleRankID
		  AND (RA.NatureOfWorkID			IS NULL 
			  	OR RA.NatureOfWorkID		= ISNULL(@NatureOfWorkID,RA.NatureOfWorkID))
		   AND (RA.ContractTypeID			IS NULL 
			  	OR RA.ContractTypeID		= ISNULL(@ContractTypeID,RA.ContractTypeID))
		
		SET @CountOverHeadTras = 0

		SELECT @CountOverHeadTras = COUNT(ID) 
			FROM GenCostsheetResourceOverheadCost
		WHERE CostSheetResourceID = @ID
			
		DELETE GenCostsheetResourceOverheadCost
			WHERE CostSheetResourceID = @ID

		SELECT	R.ID				RankID			, 
				ExpenseTypeID		ExpenseTypeID	, 
				RO.DescriptionEn	DescriptionEn	, 
				RO.DescriptionAr	DescriptionAr	, 
				IssuedFor			IssuedFor		,
				MonthlyAmount		MonthlyAmount	, 
				Notes				Notes			
				INTO #HrOrgRankOverheadCost
			FROM HrOrgRankOverheadCost		RO
				LEFT JOIN HrOrgRanks		R	 ON R.ID		= RO.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
				CROSS JOIN (SELECT ID NatID FROM DBO.GenConvertListToVarcharArray(@NationalityID)) Nationality 
		WHERE JR.ID								= @JobRoleRankID
		  AND (RO.EOSTypes						IS NULL 
		  	OR ISNULL(RO.EOSTypes,0)			= ISNULL(@EOSType,ISNULL(RO.EOSTypes,0)	)
		  AND (RO.ContractDurationFrom			IS NULL 
		  	OR RO.ContractDurationFrom			= ISNULL(@ContractDurationFrom,RO.ContractDurationFrom	))
		  AND (RO.ContractDurationTo			IS NULL 
		  	OR RO.ContractDurationTo			= ISNULL(@ContractDurationTo,RO.ContractDurationTo	))
		  AND (RO.SponsorTransfereApplicable	IS NULL 
		  	OR RO.SponsorTransfereApplicable	= ISNULL(@SponsorTransfereApplicable,RO.SponsorTransfereApplicable))) 
		  AND  Nationality.NatID				IN (SELECT ID NatID FROM DBO.GenConvertListToVarcharArray(RO.Nationalities))

		INSERT INTO GenCostsheetResourceOverheadCost
			(	CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
				DescriptionAr		, IssuedFor				, MonthlyAmount		, 
				Notes				, CostSheetResourceID	, CostSheetID
			)
		SELECT DISTINCT	
				@CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
				DescriptionAr		, IssuedFor				, MonthlyAmount		, 
				Notes				, @ID					, @CostsheetID
			FROM #HrOrgRankOverheadCost
		WHERE IssuedFor	= 'Employee'

		IF ISNULL(@NumberOfChildren,0) > 0
		BEGIN

			SELECT @MaxNumberOfChildren = ISNULL(MaxQty,0)
				FROM HrOrgRankOverheadCost RO
					LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
					LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
			WHERE JR.ID			= @JobRoleRankID
				AND RO.IssuedFor	= 'Children'

			IF ISNULL(@NumberOfChildren,0) > ISNULL(@MaxNumberOfChildren,0)
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Sorry! Number Of Children Is Greater Than Maximum Nmber of children at OverHead Cost which Equal'' @MaxNumberOfChildren '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'عذراَ! عدد الاطفال المحدد اكبر من الحد الاعلى لعدد الاطفال في التكاليف العامة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END 
			ELSE
			BEGIN
				
				INSERT INTO GenCostsheetResourceOverheadCost
					(	CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
						DescriptionAr		, IssuedFor				, MonthlyAmount		, 
						Notes				, CostSheetResourceID	, CostSheetID
					)
				SELECT	DISTINCT
						@CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
						DescriptionAr		, IssuedFor				, MonthlyAmount		, 
						Notes				, @ID					, @CostsheetID
					FROM #HrOrgRankOverheadCost
				WHERE IssuedFor	= 'Children'
			
			END
		
		END

		IF ISNULL(@NumberOfWives,0) > 0
		BEGIN

			SELECT @MaxNumberOfWives = MaxQty
				FROM HrOrgRankOverheadCost RO
					LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
					LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
			WHERE JR.ID				= @JobRoleRankID
				AND RO.IssuedFor	= 'Wife'

			IF  ISNULL(@NumberOfWives,0) > ISNULL(@MaxNumberOfWives,0) 
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Sorry! Number Of Wives Is Greater Than Maximum Nmber of Wives at OverHead Cost which Equal'' @MaxNumberOfChildren '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'عذراَ! عدد الزوجات المحدد اكبر من الحد الاعلى لعدد الزوجات في التكاليف العامة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END 
			ELSE
			BEGIN
				
				INSERT INTO GenCostsheetResourceOverheadCost
					(	CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
						DescriptionAr		, IssuedFor				, MonthlyAmount		, 
						Notes				, CostSheetResourceID	, CostSheetID
					)
				SELECT	DISTINCT
						@CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
						DescriptionAr		, IssuedFor				, MonthlyAmount		, 
						Notes				, @ID					, @CostsheetID
					FROM #HrOrgRankOverheadCost
				WHERE IssuedFor	= 'Wife'

			
			END

		END
						
	END
	
END




-- SQL_STORED_PROCEDURE GenCostsheetResourceDetails_Clear
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResourceDetails_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @ResourceID					INT		
	DECLARE @CostsheetID				INT
	DECLARE @RankID						INT	
	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@ResourceID			= ID		,
			@RankID				= JobRoleRankID 
		FROM GenCostsheetResourceDetails
		WHERE ID = @ID

	IF @RankID IS Not Null
	BEGIN 
		
		DELETE GenCostsheetResourceAllowancesDetails
			WHERE CostSheetResourceDetailsID	= @ID

		DELETE GenCostSheetResourceOverheadCostDetails
			WHERE CostSheetResourceDetailsID	= @ID
		
		UPDATE GenCostsheetResourceDetails
			SET BasicSalaryAmount			= 0		, 
				TotalBasicSalaryAmount		= 0		, 
				TotalAllowancesAmount		= 0		, 
                TotalOverheadAmount			= 0		, 
				TotalPackageAmount			= 0		, 
				EstimatedHours				= 0		, 
				TotalEstimatedHours			= 0		
		WHERE ID = @ID 

		UPDATE GenCostsheetResourceDetails
			SET BasicSalaryDailyCost			= 0 ,
				TotalBasicSalaryAmount			= 0	,
				TotalAllocatedBasicSalaryAmount	= 0	,
				AllowancesDailyCost				= 0	,
				TotalAllowancesAmount			= 0	,
				TotalAllocatedAllowancesAmount	= 0	,
				OverheadDailyCost				= 0	,
				TotalOverheadAmount				= 0	,
				TotalAllocatedOverheadAmount	= 0	,
				TotalAllocatedCost				= 0	,
				TotalPackageAmount				= 0	
		WHERE ID = @ID 
		
	END
	--ELSE
	--BEGIN
		
	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Must Be Select Rank'
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'يجب اختيار رتبة'

	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN

	--END

END



-- SQL_STORED_PROCEDURE GenCostsheetResourceDetails_Create


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResourceDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ResourceID							INT							DECLARE @TotalResourceCount					INT
	DECLARE @BasicSalaryAmount					DECIMAL(18, 6)				DECLARE @TotalAllowancesAmount				DECIMAL(18, 6)
	DECLARE @TotalPackageAmount					DECIMAL(18, 6)				DECLARE @NetTotal							DECIMAL(18, 6)
		
	DECLARE @CostsheetID						INT							DECLARE @JobRoleID							INT
	DECLARE @JobRoleRankID						INT							DECLARE @TotalBasicSalaryAmount				DECIMAL(18,6)
	DECLARE @CostsheetStatusID					VARCHAR(50)					DECLARE @TotalAllowanceAmount				DECIMAL(18, 6)
	DECLARE @CountAllowanceTras					INT							DECLARE @CountOverHeadTras					INT
	DECLARE @MaxBS								DECIMAL(18, 6)				DECLARE @MinBS								DECIMAL(18, 6)				
			
	DECLARE @EstimatedStartDate					DATE						DECLARE @EstimatedEndDate					DATE

	DECLARE @NetTotalOverHeadCost_W				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_C				DECIMAL(18, 6)
	DECLARE @NetTotalOverHeadCost				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_E				DECIMAL(18, 6)
	DECLARE @Nationalities						VARCHAR(250)				DECLARE @EOSType							VARCHAR(250)
	DECLARE @NumberOfWives						VARCHAR(250)				DECLARE @NumberOfChildren					VARCHAR(250)
	DECLARE @MaxNumberOfWives					VARCHAR(250)				DECLARE @MaxNumberOfChildren				VARCHAR(250)
	DECLARE @ContractDurationTo					VARCHAR(250)				DECLARE @ContractDurationFrom				VARCHAR(250)
	DECLARE @SponsorTransfereApplicable			BIT							DECLARE	@MainCurrencyID						VARCHAR(4)	

	DECLARE @TotalAllocatedCost					DECIMAL(18,6)				DECLARE @EstimatedDays						DECIMAL(18, 6)
	DECLARE @TotalAllocatedAllowance			DECIMAL(18,6)				DECLARE @TotalAllocatedBasicSalary			DECIMAL(18, 6)	
	DECLARE @TotalAllocatedOverHead				DECIMAL(18, 6)				DECLARE @ActualDaysInMonth					DECIMAL(18, 6)	
	DECLARE @AllowancesDailyCost				DECIMAL(18, 6)				DECLARE @OverheadDailyCost					DECIMAL(18, 6)
	DECLARE @BasicSalaryDailyCost				DECIMAL(18, 6)				DECLARE @TotalPackageDailyCost				DECIMAL(18,6)

	DECLARE @AllowanceAmount					DECIMAL(18,6)				DECLARE @TotalAllocatedAmount				DECIMAL(18,6)
	DECLARE @AllowanceAmountDailyCost			DECIMAL(18,6)

	DECLARE @OverheadAmount						DECIMAL(18,6)				DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @OverheadAmountDailyCost			DECIMAL(18,6)

	DECLARE @OnJobCount							DECIMAL(18,6)

	DECLARE @DaysNumber							DECIMAL(18,6)

	DECLARE @TransCount							INT							DECLARE @CostsheetResourceID				INT
		
	DECLARE @TransID							INT							DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@TotalResourceCount				= TotalResourceCount			, @BasicSalaryAmount			= ISNULL(CSR.BasicSalaryAmount,0)			,
			@TotalAllowancesAmount			= TotalAllowancesAmount			, @OnJobCount					= OnJobCount								,
			@TotalPackageAmount				= TotalPackageAmount			,
			@JobRoleID						= CSR.JobRoleID					, @Nationalities				= CSR.Nationalities							,
			@NumberOfWives					= ISNULL(CSR.NumberOfWifes,0)	, @NumberOfChildren				= ISNULL(CSR.NumberOfChildren,0)			,
			@EOSType						= CSR.EOSType					, @ContractDurationTo			= CSR.ContractDurationTo					,
			@ContractDurationFrom			= CSR.ContractDurationFrom		, @SponsorTransfereApplicable	= ISNULL(CSR.SponsorTransfereApplicable,0)	,
			@EstimatedStartDate				= CSR.EstimatedStartDate		, @EstimatedEndDate				= CSR.EstimatedEndDate						,
			@JobRoleRankID					= CSR.JobRoleRankID				, @CostsheetResourceID			= CostsheetResourceID						,
			@EstimatedDays					= ISNULL(EstimatedDays		,0)	, @ActualDaysInMonth			= ISNULL(ActualDaysInMonth,0)				
		FROM GenCostsheetResourceDetails CSR
	WHERE CSR.ID = @ID

	SELECT  @CostSheetID = CostSheetID		,
			@CurrencyID	= CurrencyID
		FROM GenCostsheetResource
	WHERE ID = @CostsheetResourceID

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Please Fill Estimated Start Date And Estimated End Date ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetResourceDetails
	WHERE CostsheetResourceID	= @CostsheetResourceID
		AND ID					<> @ID
		AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	--IF ISNULL(@TransCount, 0) > 0
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Resource :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetResourceID)
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Assets For Costsheet Resource :  ' 
	--								+ CONVERT(VARCHAR(10), @CostsheetResourceID)

	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID			= @CostSheetID
		AND ( CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting WithMain Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SELECT @MaxBS = ISNULL(MaximumBS,0)	,
			@MinBS = ISNULL(MinimumBS,0)
		FROM HrJobRoleRanks	JR
			INNER JOIN HrOrgRanks	R ON JR.RankID = R.ID 
	WHERE JR.ID = @JobRoleRankID

	------ VALIDATION: Check If the basic salary between minimum basic salary and maximum basic salary 
	--IF (ISNULL(@BasicSalaryAmount,0) NOT BETWEEN ISNULL(@MinBS,0) AND ISNULL(@MaxBS,0)) AND @JobRoleRankID IS NOT NULL
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Sorry! Basic salary Should be between Maximum and Minimum Basic salary According To the selected Rank '
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'عذراَ! يجب ان يكون الراتب الاساسي بين الحد الادنى والحد الاعلى للراتب الاساسي وفقا للدرجة المحددة'

	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN

	--END

		
	IF ISNULL(@NumberOfChildren,0) > 0
	BEGIN

		SELECT @MaxNumberOfChildren = ISNULL(MaxQty,0)
			FROM HrOrgRankOverheadCost RO
				LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
		WHERE JR.ID			= @JobRoleRankID
			AND RO.IssuedFor	= 'Children'

				
		IF ISNULL(@NumberOfChildren,0) > ISNULL(@MaxNumberOfChildren,0)
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Number Of Children Is Greater Than Maximum Nmber of children at OverHead Cost which Equal'' @MaxNumberOfChildren '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراَ! عدد الاطفال المحدد اكبر من الحد الاعلى لعدد الاطفال في التكاليف العامة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END 
	END
				
	IF ISNULL(@NumberOfWives,0) > 0
	BEGIN

		SELECT @MaxNumberOfWives = MaxQty
			FROM HrOrgRankOverheadCost RO
				LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
		WHERE JR.ID			= @JobRoleRankID
			AND RO.IssuedFor	= 'Wife'

		IF  ISNULL(@NumberOfWives,0) > ISNULL(@MaxNumberOfWives,0) 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Number Of Wives Is Greater Than Maximum Nmber of Wives at OverHead Cost which Equal'' @MaxNumberOfChildren '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراَ! عدد الزوجات المحدد اكبر من الحد الاعلى لعدد الزوجات في التكاليف العامة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END 
				
	END
				 
	UPDATE GenCostsheetResourceAllowancesDetails	
		SET Amount = (CalculationTypeAmount / 100) * @TotalBasicSalaryAmount
	WHERE CostSheetResourceDetailsID	= @ID
	  AND CalculationTypeID				= 'BS Percentage'
	
	 UPDATE GenCostsheetResourceAllowancesDetails	
		SET Amount = CalculationTypeAmount 
	WHERE CostSheetResourceDetailsID	= @ID
	  AND CalculationTypeID				= 'Manual'

	SET @DaysNumber	= DAY(EOMONTH(GETDATE())) 

	DECLARE GenCostsheetResourceAllowances CURSOR FOR 
		SELECT  ID , ISNULL(Amount,0) 
			FROM GenCostsheetResourceAllowancesDetails
		WHERE CostSheetResourceDetailsID	= @ID
		  AND ISNULL(Amount	,0)				> 0
				
		OPEN GenCostsheetResourceAllowances 

		FETCH NEXT FROM GenCostsheetResourceAllowances INTO @TransID , @AllowanceAmount
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			SET @TotalAllocatedAmount	= 0
			SET @TotalAllocatedAmount	= ISNULL(ISNULL(@AllowanceAmount, 0) / ISNULL(@ActualDaysInMonth,0), 0) * @EstimatedDays
			SET @TotalAllocatedAmount	= DBO.Currency_GetRoundedValue(@TotalAllocatedAmount, @CurrencyID, -1)

			UPDATE GenCostsheetResourceAllowancesDetails
				SET AllocatedAmount			= ISNULL(@TotalAllocatedAmount,0)	,
					TotalAllocatedAmount	= ISNULL(@TotalAllocatedAmount, 0)	* ISNULL(@TotalResourceCount , 0 )	,
					TotalResourceCount		= ISNULL(@TotalResourceCount , 0 )
			WHERE ID = @TransID

			FETCH NEXT FROM GenCostsheetResourceAllowances INTO @TransID , @AllowanceAmount

		END
		CLOSE GenCostsheetResourceAllowances
		DEALLOCATE GenCostsheetResourceAllowances

		DECLARE GenCostsheetResourceAllowances CURSOR FOR 
		SELECT  ID , ISNULL(MonthlyAmount,0) 
			FROM GenCostSheetResourceOverheadCostDetails
		WHERE CostSheetResourceDetailsID	= @ID
		  AND ISNULL(MonthlyAmount,0)		> 0
				
		OPEN GenCostsheetResourceAllowances 
		FETCH NEXT FROM GenCostsheetResourceAllowances INTO @TransID , @OverheadAmount
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			SET @TotalAllocatedAmount	= 0
			SET @TotalAllocatedAmount	= ISNULL(ISNULL(@OverheadAmount, 0) / ISNULL(@ActualDaysInMonth,0), 0) * @EstimatedDays
			SET @TotalAllocatedAmount	= DBO.Currency_GetRoundedValue(@TotalAllocatedAmount, @CurrencyID, -1)

			UPDATE GenCostSheetResourceOverheadCostDetails
				SET AllocatedAmount			= ISNULL(@TotalAllocatedAmount,0)								,
					TotalAllocatedAmount	= ISNULL(@TotalAllocatedAmount, 0)	* ISNULL(@TotalResourceCount , 0 )	,
					TotalResourceCount		= ISNULL(@TotalResourceCount , 0 )
			WHERE ID = @TransID

			FETCH NEXT FROM GenCostsheetResourceAllowances INTO @TransID , @OverheadAmount

		END
		CLOSE GenCostsheetResourceAllowances
		DEALLOCATE GenCostsheetResourceAllowances

		UPDATE GenCostsheetResourceAllowances
			SET AllocatedAmount = ISNULL(AllocatedAmount, 0)
		WHERE CostSheetResourceID	= @ID

		UPDATE GenCostSheetResourceOverheadCost
			SET AllocatedAmount = ISNULL(AllocatedAmount, 0)
		WHERE CostSheetResourceID	= @ID

		SET @TotalAllowanceAmount = 0
	SET @NetTotalOverHeadCost_W		= 0
	SET @TotalAllocatedOverHead		= 0
	SET @NetTotalOverHeadCost_C		= 0
	SET @NetTotalOverHeadCost_E		= 0

	SELECT	@TotalAllowanceAmount		= SUM(ISNULL(Amount,0)) ,
			@TotalAllocatedAllowance	= SUM(ISNULL(AllocatedAmount,0)) 
		FROM GenCostsheetResourceAllowancesDetails
	WHERE CostSheetResourceDetailsID = @ID

	SET @NetTotalOverHeadCost_W = 0

	SELECT @NetTotalOverHeadCost_W = SUM (ISNULL(MonthlyAmount,0))
		FROM GenCostsheetResourceOverheadCostDetails
	WHERE CostSheetResourceDetailsID	= @ID
		AND IssuedFor					= 'Wife'

	SET @NetTotalOverHeadCost_C = 0

	SELECT @NetTotalOverHeadCost_C = SUM (ISNULL(MonthlyAmount,0))
		FROM GenCostsheetResourceOverheadCostDetails
	WHERE CostSheetResourceDetailsID	= @ID
		AND IssuedFor					= 'Children'

	SET @NetTotalOverHeadCost_E = 0

	SELECT @NetTotalOverHeadCost_E = SUM (ISNULL(MonthlyAmount,0))
		FROM GenCostsheetResourceOverheadCostDetails
	WHERE CostSheetResourceDetailsID	= @ID
		AND IssuedFor					= 'Employee'
	
	SELECT @TotalAllocatedOverHead	= SUM(ISNULL(AllocatedAmount,0)) 
		FROM GenCostsheetResourceOverheadCost
	WHERE CostSheetResourceID	= @ID


	SET @TotalAllowanceAmount		= DBO.Currency_GetRoundedValue(@TotalAllowanceAmount	, @CurrencyID, -1)
	SET @NetTotalOverHeadCost_W		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_W	, @CurrencyID, -1)
	SET @NetTotalOverHeadCost_C		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_C	, @CurrencyID, -1)
	SET @NetTotalOverHeadCost_C		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_C	, @CurrencyID, -1)
	SET @NetTotalOverHeadCost_E		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost_E	, @CurrencyID, -1)
	-------------------------------------------------------------Stooped by samah  بناءا على طلب السيد ايمن  حيث يجب تحمل كافه التكاليف بغض النظر عن عدد الاطفال الي رح يغطيهم المشروع  --------------------------------------------------------------------------------------------------
	--IF @NetTotalOverHeadCost_W > 0
	--	SET @NetTotalOverHeadCost_W	= ISNULL(@NetTotalOverHeadCost_W, 0) * ISNULL(@NumberOfWives, 0)

	--IF @NetTotalOverHeadCost_C > 0
	--	SET @NetTotalOverHeadCost_C	= ISNULL(@NetTotalOverHeadCost_C, 0) * ISNULL(@NumberOfChildren, 0)	---------------------------------------------------------------------------------------------------------------------------------------------------------------
		---------------------------------------------------------------------------------------------------------------------------------------------------------------

	--IF @NetTotalOverHeadCost_E > 0
	--	SET @NetTotalOverHeadCost_E	= ISNULL(@NetTotalOverHeadCost_E, 0) * ISNULL(@TotalResourceCount, 0)

	SET @NetTotalOverHeadCost		= ISNULL(@NetTotalOverHeadCost_W, 0) + ISNULL(@NetTotalOverHeadCost_C, 0) + ISNULL(@NetTotalOverHeadCost_E, 0)

	SET @TotalAllowanceAmount		= ISNULL(@TotalAllowanceAmount, 0) * ISNULL(@TotalResourceCount, 0)

	SET @TotalAllowanceAmount		= DBO.Currency_GetRoundedValue(@TotalAllowanceAmount, @CurrencyID, -1)

	SET @NetTotalOverHeadCost		= @NetTotalOverHeadCost * ISNULL(@TotalResourceCount, 0)

	SET @NetTotalOverHeadCost		= DBO.Currency_GetRoundedValue(@NetTotalOverHeadCost, @CurrencyID, -1)

	SET @TotalBasicSalaryAmount		= 0
	SET @TotalBasicSalaryAmount		= @BasicSalaryAmount * ISNULL(@TotalResourceCount,1)	

	SET @TotalBasicSalaryAmount		= DBO.Currency_GetRoundedValue(@TotalBasicSalaryAmount, @CurrencyID, -1)

	SET @TotalPackageAmount			= ISNULL(@TotalBasicSalaryAmount,0) + ISNULL(@TotalAllowanceAmount,0) + ISNULL(@NetTotalOverHeadCost,0)
		
	SET @TotalPackageAmount			= DBO.Currency_GetRoundedValue(@TotalPackageAmount, @CurrencyID, -1)

	UPDATE GenCostsheetResourceDetails
		SET TotalAllowancesAmount	= @TotalAllowanceAmount							,
			TotalOverheadAmount		= @NetTotalOverHeadCost							,
			TotalPackageAmount		= @TotalPackageAmount							,
		--	NetTotal				= @TotalPackageAmount	* @TotalResourceCount	,
			TotalBasicSalaryAmount	= @TotalBasicSalaryAmount						,
			CostsheetID				= @CostsheetID
	WHERE ID = @ID
	AND ReferenceCostheetID IS NULL 


	SET @DaysNumber	= DAY(EOMONTH(GETDATE())) 

	IF ISNULL(@ActualDaysInMonth,0) > 0
	BEGIN
			
		SET @TotalPackageDailyCost		= 0
		SET @TotalPackageDailyCost		= ISNULL(@TotalPackageAmount,0)		/ @ActualDaysInMonth

		SET	@AllowancesDailyCost		= 0
		SET @AllowancesDailyCost		= ISNULL(@TotalAllowanceAmount,0)	/ @ActualDaysInMonth

		SET	@BasicSalaryDailyCost		= 0
		SET @BasicSalaryDailyCost		= ISNULL(@TotalBasicSalaryAmount,0) / @ActualDaysInMonth

		SET	@OverheadDailyCost			= 0
		SET @OverheadDailyCost			= ISNULL(@NetTotalOverHeadCost,0)	/ @ActualDaysInMonth

	END
		
	--SET @TotalAllocatedAllowance	= 0
	SET @TotalAllocatedAllowance	= ISNULL(@TotalAllocatedAllowance,0)	* @TotalResourceCount
		
	SET @TotalAllocatedAllowance	= DBO.Currency_GetRoundedValue(@TotalAllocatedAllowance	, @CurrencyID, -1)

	SET @TotalAllocatedBasicSalary	= 0
	SET @TotalAllocatedBasicSalary	= ISNULL(@BasicSalaryDailyCost,0)	* @EstimatedDays

	SET @TotalAllocatedBasicSalary	= DBO.Currency_GetRoundedValue(@TotalAllocatedBasicSalary	, @CurrencyID, -1)

	--SET @TotalAllocatedOverHead		= 0
	SET @TotalAllocatedOverHead		= ISNULL(@TotalAllocatedOverHead,0)		* @TotalResourceCount

	SET @TotalAllocatedOverHead		= DBO.Currency_GetRoundedValue(@TotalAllocatedOverHead	, @CurrencyID, -1)

	SET @TotalAllocatedCost			= 0
	SET @TotalAllocatedCost			= ISNULL(@TotalAllocatedAllowance,0) + ISNULL(@TotalAllocatedBasicSalary,0) + ISNULL(@TotalAllocatedOverHead,0)
		
	SET @TotalAllocatedCost			= DBO.Currency_GetRoundedValue(@TotalAllocatedCost	, @CurrencyID, -1)
	
	UPDATE GenCostsheetResourceDetails
		SET TotalAllocatedCost				= @TotalAllocatedCost			,
			AllowancesDailyCost				= @AllowancesDailyCost			,
			BasicSalaryDailyCost			= @BasicSalaryDailyCost			,
			OverheadDailyCost				= @OverheadDailyCost			,
			TotalAllocatedAllowancesAmount	= @TotalAllocatedAllowance		,
			TotalAllocatedBasicSalaryAmount	= @TotalAllocatedBasicSalary	,
			TotalAllocatedOverheadAmount	= @TotalAllocatedOverHead
	WHERE ID = @ID
	AND ReferenceCostheetID IS NULL 
	
END




-- SQL_STORED_PROCEDURE GenCostsheetResourceDetails_Fetch

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetResourceDetails_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ResourceID							INT							DECLARE @TotalResourceCount					INT
	DECLARE @BasicSalaryAmount					DECIMAL(18, 6)				DECLARE @TotalAllowancesAmount				DECIMAL(18, 6)
	DECLARE @TotalPackageAmount					DECIMAL(18, 6)				DECLARE @NetTotal							DECIMAL(18, 6)	
	DECLARE @CostsheetID						INT							DECLARE @JobRoleID							INT
	DECLARE @JobRoleRankID						INT
	DECLARE @CostsheetStatusID					VARCHAR(50)					DECLARE @TotalAllowanceAmount				DECIMAL(18, 6)
	DECLARE @CountAllowanceTras					INT							DECLARE @CountOverHeadTras					INT
	DECLARE @MaxBS								DECIMAL(18, 6)				DECLARE @MinBS								DECIMAL(18, 6)				
	
	DECLARE @CostsheetResourceID				INT		

	DECLARE @NetTotalOverHeadCost_W				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_C				DECIMAL(18, 6)
	DECLARE @NetTotalOverHeadCost				DECIMAL(18, 6)				DECLARE @NetTotalOverHeadCost_E				DECIMAL(18, 6)
	DECLARE @Nationalities						VARCHAR(250)				DECLARE @EOSType							VARCHAR(250)
	DECLARE @NumberOfWives						VARCHAR(250)				DECLARE @NumberOfChildren					VARCHAR(250)
	DECLARE @MaxNumberOfWives					VARCHAR(250)				DECLARE @MaxNumberOfChildren				VARCHAR(250)
	DECLARE @ContractDurationTo					VARCHAR(250)				DECLARE @ContractDurationFrom				VARCHAR(250)
	DECLARE @SponsorTransfereApplicable			BIT							DECLARE	@MainCurrencyID						VARCHAR(4)	
	DECLARE @RankID								INT							DECLARE @NationalityID						VARCHAR(MAX)

	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@TotalResourceCount				= TotalResourceCount						,
			@CostsheetResourceID			= CostsheetResourceID						 ,
			@BasicSalaryAmount				= ISNULL(CSR.BasicSalaryAmount,0)			,
			@TotalAllowancesAmount			= TotalAllowancesAmount						,
			--@NetTotal						= NetTotal									,
			@TotalPackageAmount				= TotalPackageAmount						,
			@CostsheetStatusID				= CS.CostsheetStatusID						,
			@JobRoleID						= CSR.JobRoleID								,
			@NationalityID					= CSR.Nationalities							,
			@NumberOfWives					= ISNULL(CSR.NumberOfWifes,0)				,
			@NumberOfChildren				= ISNULL(CSR.NumberOfChildren,0)			,
			@EOSType						= CSR.EOSType								,
			@ContractDurationTo				= CSR.ContractDurationTo					,
			@ContractDurationFrom			= CSR.ContractDurationFrom					,
			@SponsorTransfereApplicable		= ISNULL(CSR.SponsorTransfereApplicable,0)	,
			@JobRoleRankID					= CSR.JobRoleRankID							,
			@MainCurrencyID					= MainCurrencyID				
		FROM GenCostsheetResourceDetails CSR
			INNER JOIN GenCostsheets CS ON CS.ID = CSR.CostsheetID
	WHERE CSR.ID = @ID

	SELECT @MaxBS = ISNULL(MaximumBS,0)	,
			@MinBS = ISNULL(MinimumBS,0)
		FROM HrJobRoleRanks	JR
			INNER JOIN HrOrgRanks	R ON JR.RankID = R.ID 
	WHERE JR.ID = @JobRoleRankID

	------ VALIDATION: Check If the basic salary between minimum basic salary and maximum basic salary 
	IF (ISNULL(@BasicSalaryAmount,0) NOT BETWEEN ISNULL(@MinBS,0) AND ISNULL(@MaxBS,0)) AND @JobRoleRankID IS NOT NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry! Basic salary Should be between Maximum and Minimum Basic salary According To the selected Rank '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراَ! يجب ان يكون الراتب الاساسي بين الحد الادنى والحد الاعلى للراتب الاساسي وفقا للدرجة المحددة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @CountAllowanceTras = 0

	SELECT @CountAllowanceTras = COUNT(ID) 
		FROM GenCostsheetResourceAllowancesDetails
	WHERE CostSheetResourceDetailsID = @ID
		
	DELETE GenCostsheetResourceAllowancesDetails
		WHERE CostSheetResourceID = @ID

	INSERT INTO GenCostsheetResourceAllowancesDetails
		(	CompanyID				, RankID				, AllowanceTypeID			, DescriptionEn			,
			DescriptionAr			, CalculationTypeID		, CalculationTypeAmount		, Amount				,
			TotalAllocatedAmount	, Note				, CostSheetResourceID	, CostSheetResourceDetailsID
		)
	SELECT	@CompanyID			,  R.ID					, AllowanceTypeID			, RA.DescriptionEn		, 
			RA.DescriptionAr	, CalculationTypeID		, CalculationTypeAmount		, 0						, 
			0					, RA.Note				, @CostsheetResourceID	, @ID 
		FROM  HrOrgRankAllowances RA
			LEFT JOIN HrOrgRanks		R	ON R.ID			= RA.RankID
			LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
	WHERE JR.ID = @JobRoleRankID

	SELECT	R.ID				RankID			, 
			ExpenseTypeID		ExpenseTypeID	, 
			RO.DescriptionEn	DescriptionEn	, 
			RO.DescriptionAr	DescriptionAr	, 
			IssuedFor			IssuedFor		,
			MonthlyAmount		MonthlyAmount	, 
			Notes				Notes			
			INTO #HrOrgRankOverheadCost
		FROM HrOrgRankOverheadCost		RO
			LEFT JOIN HrOrgRanks		R	 ON R.ID		= RO.RankID
			LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
			CROSS JOIN (SELECT ID NatID FROM DBO.GenConvertListToVarcharArray(@NationalityID)) Nationality 
	WHERE JR.ID								= @JobRoleRankID
	  AND (RO.EOSTypes						IS NULL 
		OR ISNULL(RO.EOSTypes,0)			= ISNULL(@EOSType,ISNULL(RO.EOSTypes,0)	)
	  AND (RO.ContractDurationFrom			IS NULL 
		OR RO.ContractDurationFrom			= ISNULL(@ContractDurationFrom,RO.ContractDurationFrom	))
	  AND (RO.ContractDurationTo			IS NULL 
		OR RO.ContractDurationTo			= ISNULL(@ContractDurationTo,RO.ContractDurationTo	))
	  AND (RO.SponsorTransfereApplicable	IS NULL 
		OR RO.SponsorTransfereApplicable	= ISNULL(@SponsorTransfereApplicable,RO.SponsorTransfereApplicable))) 
	  AND  Nationality.NatID				IN (SELECT ID NatID FROM DBO.GenConvertListToVarcharArray(RO.Nationalities))

	DELETE GenCostsheetResourceOverheadCostDetails
		WHERE CostSheetResourceID = @ID

	INSERT INTO GenCostsheetResourceOverheadCostDetails
		(	CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn		, 
			DescriptionAr		, IssuedFor				, MonthlyAmount		, 
			Notes				, CostSheetResourceID	, CostSheetResourceDetailsID
		)
	SELECT	@CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn	, 
			DescriptionAr		, IssuedFor				, MonthlyAmount		, 
			Notes				, @CostSheetResourceID	, @ID
		FROM #HrOrgRankOverheadCost
	WHERE IssuedFor	= 'Employee'
				
	IF ISNULL(@NumberOfChildren,0) > 0
	BEGIN

		SELECT @MaxNumberOfChildren = ISNULL(MaxQty,0)
			FROM HrOrgRankOverheadCost RO
				LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
		WHERE JR.ID				= @JobRoleRankID
			AND RO.IssuedFor	= 'Children'

		IF ISNULL(@NumberOfChildren,0) > ISNULL(@MaxNumberOfChildren,0)
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Number Of Children Is Greater Than Maximum Nmber of children at OverHead Cost which Equal'' @MaxNumberOfChildren '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراَ! عدد الاطفال المحدد اكبر من الحد الاعلى لعدد الاطفال في التكاليف العامة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END 
		ELSE
		BEGIN
					
			INSERT INTO GenCostsheetResourceOverheadCostDetails
				(	CompanyID			, RankID				, ExpenseTypeID					, DescriptionEn		, 
					DescriptionAr		, IssuedFor				, MonthlyAmount					, 
					Notes				, CostSheetResourceID	, CostSheetResourceDetailsID
				)
			SELECT	@CompanyID			, RankID				, ExpenseTypeID					, DescriptionEn	, 
					DescriptionAr		, IssuedFor				, MonthlyAmount					, 
					Notes				, @CostSheetResourceID	, @ID	
				FROM #HrOrgRankOverheadCost
			WHERE IssuedFor	= 'Children'
									
		END

	END

	IF ISNULL(@NumberOfWives,0) > 0
	BEGIN

		SELECT @MaxNumberOfWives = MaxQty
			FROM HrOrgRankOverheadCost RO
				LEFT JOIN HrOrgRanks		R	ON R.ID			= RO.RankID
				LEFT JOIN HrJobRoleRanks	JR	ON JR.RankID	= R.ID
		WHERE JR.ID			= @JobRoleRankID
		  AND RO.IssuedFor	= 'Wife'

		IF  ISNULL(@NumberOfWives,0) > ISNULL(@MaxNumberOfWives,0) 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Number Of Wives Is Greater Than Maximum Nmber of Wives at OverHead Cost which Equal'' @MaxNumberOfChildren '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراَ! عدد الزوجات المحدد اكبر من الحد الاعلى لعدد الزوجات في التكاليف العامة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END 
		ELSE
		BEGIN
				
			INSERT INTO GenCostsheetResourceOverheadCostDetails
				(	CompanyID			, RankID				, ExpenseTypeID					, DescriptionEn		, 
					DescriptionAr		, IssuedFor				, MonthlyAmount					, 
					Notes				, CostSheetResourceID	, CostSheetResourceDetailsID
				)
			SELECT	@CompanyID			, RankID				, ExpenseTypeID					, DescriptionEn		, 
					DescriptionAr		, IssuedFor				, MonthlyAmount					, 
					Notes				, @CostSheetResourceID	, @ID
				FROM #HrOrgRankOverheadCost
			WHERE IssuedFor	= 'Wife'
						
		END

	END
				
END




-- SQL_STORED_PROCEDURE GenCostSheetRisks_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostSheetRisks_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID				INT						DECLARE	@Response					VARCHAR(50)		

	DECLARE @NetTotal					DECIMAL(18, 6)			
	DECLARE @NetTotal_Details			DECIMAL(18, 6)

	DECLARE @Propability				DECIMAL(18,6)
	DECLARE @Impact						DECIMAL(18,6)			DECLARE @RiskRating					DECIMAL(18,6)
	DECLARE @Cost						DECIMAL(18,6)			DECLARE @RiskTime					DECIMAL(18,6)	
	DECLARE @ExpectedMonitoryValueCost	DECIMAL(18, 6)			DECLARE @ExpectedMonitoryValueTime	DECIMAL(18, 6)

	DECLARE @DescriptionEn				VARCHAR(50)				DECLARE	@DescriptionAr				VARCHAR(50)
	DECLARE @ImpactDescription			VARCHAR(50)

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID				VARCHAR(4)
	
	DECLARE	@TransID					INT						DECLARE	@CountID					INT	
		
	DECLARE @ErrorMessage				VARCHAR(250)	

	SELECT  @CostSheetID				= CostSheetID					, 
			@DescriptionEn				= DescriptionEn					, @DescriptionAr				= DescriptionAr					,
			@ImpactDescription			= ImpactDescription				, @Response						= Response						, 
			@Propability				= Propability					, @Impact						= Impact						, 
			@RiskRating					= RiskRating					, @Cost							= Cost							, 
			@RiskTime					= RiskTime						,
			@ExpectedMonitoryValueTime	= ExpectedMonitoryValueTime		, @CurrencyID					= CurrencyID
		FROM GenCostSheetRisks
	WHERE ID = @ID 

	SET @ExpectedMonitoryValueCost = ISNull( @Propability , 0)  * ISNull( @Cost , 0) /100 

	SET	@RiskTime	= ISNull( @Propability , 0)  * ISNull( @RiskTime , 0)/100
	SET	@Impact		= ISNull( @Propability , 0)  * ISNull( @Impact , 0) /100

	SET @ExpectedMonitoryValueCost	= DBO.Currency_GetRoundedValue(@ExpectedMonitoryValueCost		, @CurrencyID, -1)

	UPDATE GenCostsheetRisks
		SET ExpectedMonitoryValueCost = ISNull( @ExpectedMonitoryValueCost , 0)  
		--*	RiskTime				  = ISNull( @RiskTime , 0)/100				,
		--*	Impact					  = ISNull( @Impact , 0) /100
	WHERE ID = @ID

	--## GenCostsheetRisksDetails ##-- START
		
		--UPDATE GenCostsheetRisksDetails
		--	SET	Response		= @Response			,
		--		DescriptionEn	= @DescriptionEn	,
		--		DescriptionAr	= @DescriptionAr	,
		--		CostsheetID		= @CostSheetID
		--WHERE CostSheetRisksID = @ID

		DECLARE GenCostsheetRisksDetails CURSOR FOR 
		SELECT  ID 
			FROM GenCostsheetRisksDetails
				WHERE CostSheetRisksID		= @ID
				
		OPEN GenCostsheetRisksDetails
		 
		FETCH NEXT FROM GenCostsheetRisksDetails INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			EXECUTE GenCostsheetRisksDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM GenCostsheetRisksDetails INTO @TransID

		END
		CLOSE GenCostsheetRisksDetails
		DEALLOCATE GenCostsheetRisksDetails
		--## GenCostsheetRisksDetails ##-- END	

		SET @NetTotal_Details	= 0
		SET @CountID			= 0

		SELECT @CountID			= ISNULL(COUNT(ID),0)
			FROM GenCostsheetRisksDetails
		WHERE CostSheetRisksID = @ID

		IF ISNULL(@CountID,0) > 0
		BEGIN
			
			SET @ExpectedMonitoryValueCost     = 0
			SET @RiskTime				  	   = 0
			SET @Impact						   = 0

			SELECT @ExpectedMonitoryValueCost   = ISNULL(SUM(ExpectedMonitoryValueCost	) ,0)		,
				   @RiskTime				  	= ISNULL(SUM(RiskTime					) ,0)		,
				   @Impact						= ISNULL(SUM(Impact						) ,0)		,
				   @Propability					= ISNULL(SUM( Propability				) ,0)
				FROM GenCostsheetRisksDetails
			WHERE CostSheetRisksID = @ID  		  

			UPDATE GenCostsheetRisks
				SET ExpectedMonitoryValueCost	= ISNull( @ExpectedMonitoryValueCost , 0)	,
				--*	RiskTime					= ISNull( @RiskTime , 0)/100				,
				--*	Impact						= ISNull( @Impact , 0) /100					,
					Propability					= ISNull( @Propability , 0)
			WHERE ID = @ID

		END

END



-- SQL_STORED_PROCEDURE GenCostsheetRisksDetails_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostsheetRisksDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID				INT						DECLARE	@Response					VARCHAR(50)		

	DECLARE @NetTotal					DECIMAL(18, 6)			
	DECLARE @NetTotal_Details			DECIMAL(18, 6)

	DECLARE @Propability				DECIMAL(18,6)
	DECLARE @Impact						DECIMAL(18,6)			DECLARE @RiskRating					DECIMAL(18,6)
	DECLARE @Cost						DECIMAL(18,6)			DECLARE @RiskTime					DECIMAL(18,6)	
	DECLARE @ExpectedMonitoryValueCost	DECIMAL(18, 6)			DECLARE @ExpectedMonitoryValueTime	DECIMAL(18, 6)

	DECLARE @DescriptionEn				VARCHAR(50)				DECLARE	@DescriptionAr				VARCHAR(50)
	DECLARE @ImpactDescription			VARCHAR(50)

	DECLARE @EstimatedStartDate			DATE					DECLARE @EstimatedEndDate			DATE

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID				VARCHAR(4)
	
	DECLARE	@CostSheetRisksID			INT		
	
	DECLARE @TransCount					INT	
	DECLARE	@TransID					INT						DECLARE	@CountID					INT	
		
	DECLARE @ErrorMessage				VARCHAR(250)	

	SELECT  @CostSheetID				= CostSheetID					, 
			@DescriptionEn				= DescriptionEn					, @DescriptionAr		= DescriptionAr		,
			@EstimatedStartDate			= EstimatedStartDate			, @EstimatedEndDate		= EstimatedEndDate	,
			@ImpactDescription			= ImpactDescription				, @Response				= Response			, 
			@Propability				= Propability					, @Impact				= Impact			, 
			@RiskRating					= RiskRating					, @Cost					= Cost				, 
			@RiskTime					= RiskTime						, @CostSheetRisksID		= CostSheetRisksID	,
			@ExpectedMonitoryValueTime	= ExpectedMonitoryValueTime		, @CurrencyID			= CurrencyID
		FROM GenCostsheetRisksDetails
	WHERE ID = @ID 

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Please Fill Estimated Start Date And Estimated End Date ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END


	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetRisksDetails
	WHERE CostSheetRisksID		= @CostSheetRisksID
		AND ID						<> @ID
		AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Sub contract For Costsheet Risks :  ' 
									+ CONVERT(VARCHAR(10), @CostSheetRisksID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Sub contract For Costsheet Risks :  ' 
									+ CONVERT(VARCHAR(10), @CostSheetRisksID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID			= @CostSheetID
		AND (	CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting WithMain Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END


	SET @ExpectedMonitoryValueCost = ISNull( @Propability , 0)  * ISNull( @Cost , 0) /100 

	SET	@RiskTime	= ISNull( @Propability , 0)  * ISNull( @RiskTime , 0)/100
	SET	@Impact		= ISNull( @Propability , 0)  * ISNull( @Impact , 0) /100

	SET @ExpectedMonitoryValueCost	= DBO.Currency_GetRoundedValue(@ExpectedMonitoryValueCost		, @CurrencyID, -1)

	UPDATE GenCostsheetRisksDetails
		SET ExpectedMonitoryValueCost = ISNull( @ExpectedMonitoryValueCost , 0)  ,
			RiskTime				  = ISNull( @RiskTime , 0)/100				,
			Impact					  = ISNull( @Impact , 0) /100
	WHERE ID = @ID

	
END



-- SQL_STORED_PROCEDURE GenCostsheets_AllocateCost

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_AllocateCost] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ProductID						INT
	DECLARE	@CostsheetStatusID				VARCHAR(50)
	
	DECLARE @CurrencyID						VARCHAR(4)			DECLARE @AllocateCostOnProducts			BIT
	DECLARE @CostCode						VARCHAR(50)			DECLARE @NetTotal						DECIMAL(18,6)
	DECLARE @SalesTotal						DECIMAL(18,6)
	DECLARE @Count							INT					DECLARE @AllocationTypeID				VARCHAR(50)
	DECLARE @ExtraCost						DECIMAL(18,6)		DECLARE @Qty							DECIMAL(18,6)
	DECLARE @Amount							DECIMAL(18,6)		DECLARE @SUM							DECIMAL(18,6)
	DECLARE @Qty_SUM						DECIMAL(18,6)		DECLARE @CostsheetSalesMarkup			DECIMAL(18,6)

	DECLARE @TotalProductCosts				DECIMAL(18,6)		DECLARE @ProductCost					DECIMAL(18,6)	
	DECLARE @SalesMarkup					DECIMAL(18,6)		DECLARE @SalesPrice						DECIMAL(18,6)

	DECLARE @EstimatedStartDate				DATE				DECLARE @EstimatedEndDate				DATE

	DECLARE @ExpenseTypeID					INT					DECLARE @ExchangeRate					INT
	DECLARE @ProductCostSheetID				INT 
	DECLARE @DescriptionEn					VARCHAR(50)			DECLARE @DescriptionAr					VARCHAR(50)

	DECLARE @CostSheetProductExpenses		INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@CostsheetStatusID			= CostsheetStatusID				,
			@CurrencyID					= CurrencyID					,
			@CostsheetSalesMarkup		= ISNULL(MarkupPercentage, 0)	,
			@AllocationTypeID			= AllocationTypeID				,
			@ExchangeRate				= ExchangeRate				
		FROM GenCostsheets
	WHERE ID = @ID

	SELECT @AllocateCostOnProducts	= ISNULL(AllocateCostOnProducts ,0)
		FROM GenCostsheetExpenses
	WHERE CostsheetID = @ID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN
		
		DELETE FROM GenCostSheetProductExpenses
			WHERE CostsheetID = @ID

		DECLARE GenCostsheetProducts CURSOR FOR
			SELECT	GCP.ID , GCP.ProductID , GCP.Qty , GCP.Amount , CostCode
				FROM GenCostsheetProducts		GCP 
					INNER JOIN GenCostsheets	GC	ON GCP.CostsheetID	= GC.ID
					WHERE CostsheetID =	@ID 		
						ORDER BY ID

		OPEN GenCostsheetProducts

		FETCH NEXT FROM GenCostsheetProducts INTO @TransID , @ProductID , @Qty , @Amount , @CostCode

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			DELETE FROM GenCostSheetProductExpenses
				WHERE CostsheetID		 = @ID
				  AND ProductCostSheetID = @TransID

			SET @Count = 0

			SELECT @Count = COUNT(ID)
				FROM GenCostsheetProducts
			WHERE CostsheetID			= @ID
				AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

			SET @SUM = 0

			SELECT @SUM = SUM(ISNULL(Amount,0) * ISNULL(Qty,0))
				FROM GenCostsheetProducts
			WHERE CostsheetID			= @ID
				AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
			
			SET @Qty_SUM = 0

			SELECT @Qty_SUM =  SUM(ISNULL(Qty,0))
				FROM GenCostsheetProducts
			WHERE CostsheetID			= @ID
			  AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

			SET @SalesTotal	= 0
			SET @SalesTotal = ISNULL(@Amount,0) * ISNULL(@Qty,0)

			UPDATE GenCostsheetProducts
				SET ExtraCost	= 0		,
					NetTotal	= 0
			WHERE ID = @TransID

			DECLARE GenCostsheetExpenses CURSOR FOR 
			SELECT  NetTotal , ExpenseTypeID , DescriptionEn , DescriptionAr
				FROM GenCostsheetExpenses
					WHERE CostsheetID = @ID
					  AND ISNULL(AllocateCostOnProducts,0)	= 1
					  AND ISNULL(CostCode,'')				= ISNULL(@CostCode,'')
				
			OPEN GenCostsheetExpenses 

			FETCH NEXT FROM GenCostsheetExpenses INTO @NetTotal , @ExpenseTypeID , @DescriptionEn , @DescriptionAr
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN
				
				IF @AllocationTypeID = 'Fixed'
				BEGIN

					SET @ExtraCost	= 0
					SET @ExtraCost	= ISNULL(@NetTotal,0) / ISNULL(@Count,1)

					UPDATE GenCostsheetProducts
						SET ExtraCost = ExtraCost + (@ExtraCost	)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

					UPDATE GenCostsheetProducts
						SET NetTotal = ISNULL(Amount,0) + ISNULL(ExtraCost,0)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
				
					INSERT INTO GenCostSheetProductExpenses
						(	CostsheetID			, CostCode			, ExpenseTypeID	, DescriptionEn	, 
							DescriptionAr		, TotalExtraCost	, CurrencyID	, 
							ProductCostSheetID	
						)
					VALUES
						(	@ID					, @CostCode			, @ExpenseTypeID	, @DescriptionEn	, 
							@DescriptionAr		, @ExtraCost		, @CurrencyID		, 
							@TransID
						)
				

				END
				ELSE IF @AllocationTypeID  = 'Per Total'
				BEGIN
								
					SET @ExtraCost	= 0
					SET @ExtraCost	= (@SalesTotal / @SUM) * @NetTotal

					UPDATE GenCostsheetProducts
						SET ExtraCost = ISNULL(@ExtraCost,0)	
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

					UPDATE GenCostsheetProducts
						SET NetTotal = ISNULL(Amount,0) + ISNULL(ExtraCost,0)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
					
					INSERT INTO GenCostSheetProductExpenses
						(	CostsheetID			, CostCode			, ExpenseTypeID	, DescriptionEn	, 
							DescriptionAr		, TotalExtraCost	, CurrencyID	, 
							ProductCostSheetID	
						)
					VALUES
						(	@ID					, @CostCode			, @ExpenseTypeID	, @DescriptionEn	, 
							@DescriptionAr		, @ExtraCost		, @CurrencyID		, 
							@TransID
						)
				
				END
				ELSE IF @AllocationTypeID = 'Per Qty'
				BEGIN
					
					SET @ExtraCost = 0

					SET @ExtraCost = (@Qty / @Qty_SUM) * @NetTotal

					UPDATE GenCostsheetProducts
						SET ExtraCost = ExtraCost + @ExtraCost	 
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

					UPDATE GenCostsheetProducts
						SET NetTotal = ISNULL(Amount,0) + ISNULL(ExtraCost,0)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
					
					INSERT INTO GenCostSheetProductExpenses
						(	CostsheetID			, CostCode			, ExpenseTypeID	, DescriptionEn	, 
							DescriptionAr		, TotalExtraCost	, CurrencyID	, 
							ProductCostSheetID	
						)
					VALUES
						(	@ID					, @CostCode			, @ExpenseTypeID	, @DescriptionEn	, 
							@DescriptionAr		, @ExtraCost		, @CurrencyID		, 
							@TransID
						)
				
				END

				FETCH NEXT FROM GenCostsheetExpenses INTO  @NetTotal ,  @ExpenseTypeID , @DescriptionEn , @DescriptionAr

			END
			CLOSE GenCostsheetExpenses
			DEALLOCATE GenCostsheetExpenses

			FETCH NEXT FROM GenCostsheetProducts	INTO @TransID , @ProductID , @Qty , @Amount 	, @CostCode

		END
		CLOSE GenCostsheetProducts
		DEALLOCATE GenCostsheetProducts

		--- ### ### ### GenCostsheetProductsDetails ### ### ### --- START

		DELETE FROM GenCostSheetProductExpensesDetails
			WHERE CostsheetID = @ID

		DECLARE GenCostsheetProductsDetails CURSOR FOR
			SELECT	GCP.ID , GCP.ProductID , GCP.Qty , GCP.Amount , CostCode ,
					GCP.EstimatedStartDate	, GCP.EstimatedEndDate , CostsheetProductID
				FROM GenCostsheetProductsDetails		GCP 
					INNER JOIN GenCostsheets	GC	ON GCP.CostsheetID	= GC.ID
					WHERE CostsheetID =	@ID 		
						ORDER BY ID

		OPEN GenCostsheetProductsDetails

		FETCH NEXT FROM GenCostsheetProductsDetails INTO @TransID , @ProductID , @Qty , @Amount , @CostCode ,
															@EstimatedStartDate	, @EstimatedEndDate , @ProductCostSheetID

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			DELETE FROM GenCostSheetProductExpensesDetails
				WHERE CostsheetID		 = @ID
				  AND ProductCostSheetID = @TransID

			SET @Count = 0

			SELECT @Count = COUNT(ID)
				FROM GenCostsheetProductsDetails
			WHERE CostsheetID			= @ID
			  AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
			  AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
					OR CONVERT(DATE, @EstimatedEndDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)) 

			SET @SUM = 0

			SELECT @SUM = SUM(ISNULL(Amount,0) * ISNULL(Qty,0))
				FROM GenCostsheetProductsDetails
			WHERE CostsheetID			= @ID
				AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
			  AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
							OR CONVERT(DATE, @EstimatedEndDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)) 

			SET @Qty_SUM = 0

			SELECT @Qty_SUM =  SUM(ISNULL(Qty,0))
				FROM GenCostsheetProductsDetails
			WHERE CostsheetID			= @ID
			  AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
			  AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
					OR CONVERT(DATE, @EstimatedEndDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)) 

			SET @SalesTotal	= 0
			SET @SalesTotal = ISNULL(@Amount,0) * ISNULL(@Qty,0)

			UPDATE GenCostsheetProductsDetails
				SET ExtraCost	= 0		,
					NetTotal	= 0
			WHERE ID = @TransID

			DECLARE GenCostsheetExpensesDetails CURSOR FOR 
			SELECT  NetTotal , ExpenseTypeID , DescriptionEn , DescriptionAr 
				FROM GenCostsheetExpensesDetails
					WHERE CostsheetID						= @ID
					  AND ISNULL(AllocateCostOnProducts,0)	= 1
					  AND ISNULL(CostCode,'')				= ISNULL(@CostCode,'')
					  AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
							OR CONVERT(DATE, @EstimatedEndDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)) 
				
			OPEN GenCostsheetExpensesDetails 

			FETCH NEXT FROM GenCostsheetExpensesDetails INTO @NetTotal , @ExpenseTypeID , @DescriptionEn , @DescriptionAr 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN
				
				IF @AllocationTypeID = 'Fixed'
				BEGIN

					SET @ExtraCost	= 0
					SET @ExtraCost	= ISNULL(@NetTotal,0) / ISNULL(@Count,1)

					UPDATE GenCostsheetProductsDetails
						SET ExtraCost = ExtraCost + (@ExtraCost	)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

					UPDATE GenCostsheetProductsDetails
						SET NetTotal = ISNULL(Amount,0) + ISNULL(ExtraCost,0)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
				
					INSERT INTO GenCostSheetProductExpensesDetails
						(	CostsheetID			, CostCode			, ExpenseTypeID	, DescriptionEn	, 
							DescriptionAr		, TotalExtraCost	, CurrencyID	, 
							ProductCostSheetDetailsID	, ProductCostSheetID
						)
					VALUES
						(	@ID					, @CostCode			, @ExpenseTypeID	, @DescriptionEn	, 
							@DescriptionAr		, @ExtraCost		, @CurrencyID		, 
							@TransID			, @ProductCostSheetID
						)
				

				END
				ELSE IF @AllocationTypeID  = 'Per Total'
				BEGIN
								
					SET @ExtraCost	= 0
					SET @ExtraCost	= (@SalesTotal / @SUM) * @NetTotal

					UPDATE GenCostsheetProductsDetails
						SET ExtraCost = ISNULL(@ExtraCost,0)	
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

					UPDATE GenCostsheetProductsDetails
						SET NetTotal = ISNULL(Amount,0) + ISNULL(ExtraCost,0)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
					
					INSERT INTO GenCostSheetProductExpensesDetails
						(	CostsheetID			, CostCode			, ExpenseTypeID	, DescriptionEn	, 
							DescriptionAr		, TotalExtraCost	, CurrencyID	, 
							ProductCostSheetDetailsID	, ProductCostSheetID
						)
					VALUES
						(	@ID					, @CostCode			, @ExpenseTypeID	, @DescriptionEn	, 
							@DescriptionAr		, @ExtraCost		, @CurrencyID		, 
							@TransID			, @ProductCostSheetID
						)
				
				END
				ELSE IF @AllocationTypeID = 'Per Qty'
				BEGIN
					
					SET @ExtraCost = 0

					SET @ExtraCost = (@Qty / @Qty_SUM) * @NetTotal

					UPDATE GenCostsheetProductsDetails
						SET ExtraCost = ExtraCost + @ExtraCost	 
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')

					UPDATE GenCostsheetProductsDetails
						SET NetTotal = ISNULL(Amount,0) + ISNULL(ExtraCost,0)
					WHERE ID					= @TransID
						AND ISNULL(CostCode,'')	= ISNULL(@CostCode,'')
					
					INSERT INTO GenCostSheetProductExpensesDetails
						(	CostsheetID					, CostCode				, ExpenseTypeID		, DescriptionEn		, 
							DescriptionAr				, TotalExtraCost		, CurrencyID		, 
							ProductCostSheetDetailsID	, ProductCostSheetID
						)
					VALUES
						(	@ID							, @CostCode				, @ExpenseTypeID	, @DescriptionEn	, 
							@DescriptionAr				, @ExtraCost			, @CurrencyID		, 
							@TransID					, @ProductCostSheetID
						)
				
				END

				FETCH NEXT FROM GenCostsheetExpensesDetails INTO  @NetTotal ,  @ExpenseTypeID , @DescriptionEn , @DescriptionAr

			END
			CLOSE GenCostsheetExpensesDetails
			DEALLOCATE GenCostsheetExpensesDetails

			FETCH NEXT FROM GenCostsheetProductsDetails INTO @TransID , @ProductID , @Qty , @Amount , @CostCode ,
																@EstimatedStartDate	, @EstimatedEndDate , @ProductCostSheetID

		END
		CLOSE GenCostsheetProductsDetails
		DEALLOCATE GenCostsheetProductsDetails

		--- ### ### ### GenCostsheetProductsDetails ### ### ### --- END

	END
END


-- SQL_STORED_PROCEDURE GenCostsheets_Approve



-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
 CREATE PROCEDURE[dbo].[GenCostsheets_Approve] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
				
	DECLARE	@CostsheetStatusID				VARCHAR(50)			DECLARE @ParentCostsheetID				INT		
	DECLARE @EstimatedStartDate				DATE				DECLARE @EstimatedEndDate				DATE
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn					VARCHAR(250)
	DECLARE @WBSCode						VARCHAR(50)

	DECLARE @ProductID						INT
	DECLARE @FAID							INT					DECLARE @VendID							INT
	DECLARE	@ExpenseTypeID					INT					DECLARE @BOQCategoryID					INT
	DECLARE	@JobRoleID						INT					DECLARE	@JobRoleRankID					INT
	
	DECLARE	@CountID						INT
	DECLARE	@TransID						INT					DECLARE @TransDetailsID					INT 

	DECLARE	@CosheetProductID				INT					DECLARE @CostsheetAssetID				INT 
	DECLARE	@CostsheetSubcontractID			INT					DECLARE @CostsheetExpensesID			INT 
	DECLARE	@CostsheetBOQID					INT					DECLARE @CostsheetResourceID			INT 

	DECLARE @ParentID						INT
	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@CostsheetStatusID		= CostsheetStatusID		, 
			@ParentCostsheetID		= ParentID				,
			@EstimatedStartDate		= EstimatedStartDate	, 
			@EstimatedEndDate		= EstimatedEndDate		,
			@WBSCode					= WBSCode
		FROM GenCostsheets
	WHERE ID = @ID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN
		
		WHILE @ParentCostsheetID IS NOT NULL
		BEGIN

			SELECT * INTO #GenCostsheetProducts 
				FROM GenCostsheetProducts OP
			WHERE OP.CostsheetID = @ID
			  AND NOT EXISTS ( SELECT 1 
									FROM GenCostsheetProducts CSP 
										WHERE CSP.ProductID		= OP.ProductID 
										  AND CSP.CurrencyID	= OP.CurrencyID 
										  AND CSP.CostsheetID	= @ParentCostsheetID)
		
			SELECT * INTO #GenCostsheetProductsDetails 
				FROM GenCostsheetProducts OP
			WHERE OP.CostsheetID = @ID
			  --AND EXISTS ( SELECT 1 
					--				FROM GenCostsheetProducts CSP 
					--					WHERE CSP.ProductID		= OP.ProductID 
					--					  AND CSP.CurrencyID	= OP.CurrencyID 
					--					  AND CSP.CostsheetID	= @ParentCostsheetID)
		
			
			SELECT * INTO #GenCostsheetResource
				FROM GenCostsheetResource BOQ
			WHERE BOQ.CostsheetID = @ID
			  AND NOT EXISTS ( SELECT 1 
							FROM GenCostsheetResource CSP 
								WHERE CSP.JobRoleID					= BOQ.JobRoleID 
									--AND ISNULL(CSP.JobRoleRankID,0)	= ISNULL(BOQ.JobRoleRankID ,CSP.JobRoleRankID)
									AND CSP.CurrencyID				= BOQ.CurrencyID 
									AND CSP.CostsheetID				= @ParentCostsheetID)

			SELECT * INTO #GenCostsheetResourceDetails
				FROM GenCostsheetResource BOQ
			WHERE BOQ.CostsheetID = @ID
			  --AND NOT EXISTS ( SELECT 1 
					--		FROM GenCostsheetResource CSP 
					--			WHERE CSP.JobRoleID			= BOQ.JobRoleID 
					--				AND CSP.JobRoleRankID	= BOQ.JobRoleRankID 
					--				AND CSP.CurrencyID		= BOQ.CurrencyID 
					--				AND CSP.CostsheetID		= @ParentCostsheetID)
		
			SELECT * INTO #GenCostsheetAssets
				FROM GenCostsheetAssets OP
			WHERE OP.CostsheetID = @ID
			  AND NOT EXISTS ( SELECT 1 
									FROM GenCostsheetAssets CSP 
										WHERE CSP.FAID			= OP.FAID 
										  AND CSP.CurrencyID	= OP.CurrencyID 
										  AND CSP.CostsheetID	= @ParentCostsheetID)
		
			SELECT * INTO #GenCostsheetAssetsDetails 
				FROM GenCostsheetAssets OP
			WHERE OP.CostsheetID = @ID
			  --AND EXISTS ( SELECT 1 
					--				FROM GenCostsheetAssets CSP 
					--					WHERE CSP.FAID			= OP.FAID 
					--					  AND CSP.CurrencyID	= OP.CurrencyID 
					--					  AND CSP.CostsheetID	= @ParentCostsheetID)
		
			SELECT * INTO #GenCostsheetSubcontract
				FROM GenCostsheetSubcontract OP
			WHERE OP.CostsheetID = @ID
			  AND NOT EXISTS ( SELECT 1 
									FROM GenCostsheetSubcontract CSP 
										WHERE CSP.VendID		= OP.VendID 
										  AND CSP.CurrencyID	= OP.CurrencyID 
										  AND CSP.CostsheetID	= @ParentCostsheetID)
		
			SELECT * INTO #GenCostsheetSubcontractDetails 
				FROM GenCostsheetSubcontract OP
			WHERE OP.CostsheetID = @ID
			  --AND EXISTS ( SELECT 1 
					--				FROM GenCostsheetSubcontract CSP 
					--					WHERE CSP.VendID		= OP.VendID 
					--					  AND CSP.CurrencyID	= OP.CurrencyID 
					--					  AND CSP.CostsheetID	= @ParentCostsheetID)

		
			SELECT * INTO #GenCostsheetExpenses
				FROM GenCostsheetExpenses CE
			WHERE CE.CostsheetID = @ID
			  AND NOT EXISTS (  SELECT 1 
								FROM GenCostsheetExpenses CSP 
									WHERE CSP.ExpenseTypeID	= CE.ExpenseTypeID 
										AND CSP.CurrencyID	= CE.CurrencyID 
										AND CSP.CostsheetID	= @ParentCostsheetID)
		
			SELECT * INTO #GenCostsheetExpensesDetails 
				FROM GenCostsheetExpenses CE
			WHERE CE.CostsheetID = @ID
			  --AND EXISTS ( SELECT 1 
					--			FROM GenCostsheetExpenses CSP 
					--				WHERE CSP.ExpenseTypeID	= CE.ExpenseTypeID 
					--					AND CSP.CurrencyID	= CE.CurrencyID 
					--					AND CSP.CostsheetID	= @ParentCostsheetID)
		

			SELECT * INTO #GenCostsheetBOQ
				FROM GenCostsheetBOQ BOQ
			WHERE BOQ.CostsheetID = @ID
			  AND NOT EXISTS ( SELECT 1 
							FROM GenCostsheetBOQ CSP 
								WHERE CSP.ProductID				= BOQ.ProductID 
									AND CSP.CurrencyID				= BOQ.CurrencyID 
									AND CSP.CostsheetID				= @ParentCostsheetID)
			
			--SELECT * INTO #GenCostsheetBOQ
			--	FROM GenCostsheetBOQ BOQ
			--WHERE BOQ.CostsheetID = @ID
			--  AND NOT EXISTS ( SELECT 1 
			--				FROM GenCostsheetBOQ CSP 
			--					WHERE CSP.ProductID	= BOQ.ProductID 
			--						AND CSP.CurrencyID	= BOQ.CurrencyID 
			--						AND CSP.CostsheetID	= @ParentCostsheetID)

			SELECT * INTO #GenCostsheetBOQDetails
				FROM GenCostsheetBOQ BOQ
			WHERE BOQ.CostsheetID = @ID
			  --AND EXISTS ( SELECT 1 
					--		FROM GenCostsheetBOQ CSP 
					--			WHERE CSP.BOQCategoryID	= BOQ.BOQCategoryID 
					--				AND CSP.ProductID	= BOQ.ProductID 
					--				AND CSP.CurrencyID	= BOQ.CurrencyID 
					--				AND CSP.CostsheetID	= @ParentCostsheetID)
			

			SELECT * INTO #GenCostsheetRisks
				FROM GenCostsheetRisks BOQ
			WHERE BOQ.CostsheetID = @ID
			  AND NOT EXISTS ( SELECT 1 
							FROM GenCostsheetRisks CSP 
								WHERE CSP.DescriptionEn		LIKE '%'+BOQ.DescriptionEn+'%'
									AND CSP.CurrencyID		= BOQ.CurrencyID 
									AND CSP.CostsheetID		= @ParentCostsheetID)
		
			SELECT * INTO #GenCostsheetRisksDetails
				FROM GenCostsheetRisks BOQ
			WHERE BOQ.CostsheetID = @ID
			  --AND EXISTS ( SELECT 1 
					--		FROM GenCostsheetBOQ CSP 
					--			WHERE CSP.BOQCategoryID	= BOQ.BOQCategoryID 
					--				AND CSP.ProductID	= BOQ.ProductID 
					--				AND CSP.CurrencyID	= BOQ.CurrencyID 
					--				AND CSP.CostsheetID	= @ParentCostsheetID)
			
			-- ### ### GenCostsheetProducts ### ### -- START
			INSERT INTO GenCostsheetProducts
				(	CompanyID			, CostsheetID			, CostCode					, ProductID				, 
					DescriptionEn		, DescriptionAr			, LongDescription			, ProductCode			,
					Qty					, Amount				, TotalAmount				, ExtraCost				, 
					RFQExtraCost		, NetTotal				, CurrencyID				, AvailableQty			, 
					UOMID				, SelectForRFQ			, RFQTransID				, RemainingQty			, 
					RemainingAmount		, ConsumedQty			, ConsumedAmount			, ReferenceCostheetID	, 
					MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal		,
					Note				, CreatedUser			, CreatedDate
				)
			SELECT  @CompanyID			, @ParentCostsheetID	, OP.CostCode				, OP.ProductID			, 
					OP.DescriptionEn	, OP.DescriptionAr		, OP.LongDescription		, OP.ProductCode		,
					OP.Qty				, OP.Amount				, OP.TotalAmount			, OP.ExtraCost			, 
					OP.RFQExtraCost		, OP.NetTotal			, OP.CurrencyID				, OP.AvailableQty		, 
					OP.UOMID			, OP.SelectForRFQ		, OP.RFQTransID				, OP.RemainingQty		, 
					OP.RemainingAmount	, OP.ConsumedQty		, OP.ConsumedAmount			, @ID					,
					OP.MainCurrencyID	, OP.ExchangeRate		, OP.MainCurrencyNetTotal	,
					OP.Note				, @UserID				, GETDATE()
				FROM #GenCostsheetProducts OP
			WHERE CostsheetID = @ID

			INSERT INTO GenCostsheetProductsDetails
				(	CompanyID			, CostsheetID			, CostsheetProductID		, 
					EstimatedStartDate	, EstimatedEndDate		, CostCode					, ProductID				, 
					DescriptionEn		, DescriptionAr			, LongDescription			, 
					Qty					, Amount				, TotalAmount				, ExtraCost				, 
					RFQExtraCost		, NetTotal				, CurrencyID				, AvailableQty			, 
					UOMID				, SelectForRFQ			, RFQTransID				, RemainingQty			, 
					RemainingAmount		, ConsumedQty			, ConsumedAmount			, ReferenceCostheetID	, 
					MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal		, WBSCode				,
					Note				, CreatedUser			, CreatedDate
				)
			SELECT  @CompanyID			, @ParentCostsheetID	, CP.ID						, 
					@EstimatedStartDate	, @EstimatedEndDate		, OP.CostCode				, OP.ProductID			, 
					OP.DescriptionEn	, OP.DescriptionAr		, OP.LongDescription		, 
					OP.Qty				, OP.Amount				, OP.TotalAmount			, OP.ExtraCost			, 
					OP.RFQExtraCost		, OP.NetTotal			, OP.CurrencyID				, OP.AvailableQty		, 
					OP.UOMID			, OP.SelectForRFQ		, OP.RFQTransID				, OP.RemainingQty		, 
					OP.RemainingAmount	, OP.ConsumedQty		, OP.ConsumedAmount			, @ID					,
					OP.MainCurrencyID	, OP.ExchangeRate		, OP.MainCurrencyNetTotal	, @WBSCode				,
					OP.Note				, @UserID				, GETDATE()
				FROM #GenCostsheetProductsDetails OP
						INNER JOIN GenCostsheetProducts	 CP	ON OP.ProductID	= CP.ProductID
																	AND OP.CurrencyID	= CP.CurrencyID
			WHERE CP.CostsheetID = @ParentCostsheetID
			-- ### ### GenCostsheetProducts ### ### -- END
			
			-- ### ### GenCostsheetAssets ### ### -- START	
			INSERT INTO GenCostsheetAssets
				(	CompanyID			, CostsheetID			, JobRoleID							, 
					FAID				, 
					DescriptionEn		, DescriptionAr			, Qty								, UnitCost			, 
					TotalCost			, EstimatedHours		, EstimatedDays						, Usage				, 
					DepreciationCost	, TotalAllocatedCost	, RemainingQty						, RemainingAmount	, 
					ConsumedQty			, ConsumedAmount		, ReferenceCostheetID				, 
					MainCurrencyID		, ExchangeRate			, MainCurrencyTotalAllocatedCost	,
					CurrencyID			, Note					, CreatedUser						, CreatedDate
				)	
			SELECT	@CompanyID			, @ParentCostsheetID	, JobRoleID							, 
					FAID				, 
					DescriptionEn		, DescriptionAr			, Qty								, UnitCost			, 
					TotalCost			, EstimatedHours		, EstimatedDays						, Usage				, 
					DepreciationCost	, TotalAllocatedCost	, RemainingQty						, RemainingAmount	, 
					ConsumedQty			, ConsumedAmount		, @ID								,
					MainCurrencyID		, ExchangeRate			, MainCurrencyTotalAllocatedCost	,
					CurrencyID			, Note					, @UserID							, GETDATE()
				FROM #GenCostsheetAssets OP
			WHERE CostsheetID = @ID
			 
			INSERT INTO GenCostsheetAssetsDetails
				(	CompanyID			, CostsheetID			, CostsheetAssetID					, JobRoleID			, 
					EstimatedStartDate	, EstimatedEndDate		, FAID								, 
					DescriptionEn		, DescriptionAr			, Qty								, UnitCost			, 
					TotalCost			, EstimatedHours		, EstimatedDays						, Usage				, 
					DepreciationCost	, TotalAllocatedCost	, RemainingQty						, RemainingAmount	, 
					ConsumedQty			, ConsumedAmount		, ReferenceCostheetID				, WBSCode			,
					MainCurrencyID		, ExchangeRate			, MainCurrencyTotalAllocatedCost	,
					CurrencyID			, Note					, CreatedUser						, CreatedDate
				)	
			SELECT	@CompanyID			, @ParentCostsheetID	, CA.ID								, OP.JobRoleID			, 
					@EstimatedStartDate	, @EstimatedEndDate		, OP.FAID							, 
					OP.DescriptionEn	, OP.DescriptionAr		, OP.Qty							, OP.UnitCost			, 
					OP.TotalCost		, OP.EstimatedHours		, OP.EstimatedDays					, OP.Usage				, 
					OP.DepreciationCost	, OP.TotalAllocatedCost	, OP.RemainingQty					, OP.RemainingAmount	, 
					OP.ConsumedQty		, OP.ConsumedAmount		, @ID								, @WBSCode				,
					OP.MainCurrencyID	, OP.ExchangeRate		, OP.MainCurrencyTotalAllocatedCost	,
					OP.CurrencyID		, OP.Note				, @UserID							, GETDATE()
				FROM #GenCostsheetAssetsDetails OP	
					INNER JOIN GenCostsheetAssets CA ON CA.FAID				= OP.FAID
														AND CA.CurrencyID	= OP.CurrencyID
			WHERE CA.CostsheetID = @ParentCostsheetID
			-- ### ### GenCostsheetAssets ### ### -- END	

			-- ### ### GenCostsheetSubcontract ### ### -- START			
			INSERT INTO GenCostsheetSubcontract
				(	CompanyID			, CostsheetID			, 
					VendID				, 
					DescriptionEn		, DescriptionAr			, Qty					, Amount				, 
					NetTotal			, CurrencyID			, RemainingQty			, 
					RemainingAmount		, ConsumedQty			, ConsumedAmount		, ReferenceCostheetID	, 
					MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal	,
					Note				, CreatedUser			, CreatedDate
				)
			SELECT	@CompanyID			, @ParentCostsheetID	,
					VendID				, 
					DescriptionEn		, DescriptionAr			, Qty					, Amount				, 
					NetTotal			, CurrencyID			, RemainingQty			, 
					RemainingAmount		, ConsumedQty			, ConsumedAmount		, @ID					,
					MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal	,
					Note				, @UserID				, GETDATE()
				FROM #GenCostsheetSubcontract CS
			WHERE CostsheetID = @ID
		
			INSERT INTO GenCostsheetSubcontractDetails
				(	CompanyID			, CostsheetID			, SubcontractID				, 
					EstimatedStartDate	, EstimatedEndDate		, VendID					, 
					DescriptionEn		, DescriptionAr			, Qty						, Amount				, 
					NetTotal			, CurrencyID			, RemainingQty				, 
					RemainingAmount		, ConsumedQty			, ConsumedAmount			, ReferenceCostheetID	, 
					MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal		, WBSCode				,
					Note				, CreatedUser			, CreatedDate
				)

			SELECT	@CompanyID			, @ParentCostsheetID	, Sc.ID						, 
					@EstimatedStartDate	, @EstimatedEndDate		, CS.VendID					, 
					CS.DescriptionEn	, CS.DescriptionAr		, CS.Qty					, CS.Amount				, 
					CS.NetTotal			, CS.CurrencyID			, CS.RemainingQty			, 
					CS.RemainingAmount	, CS.ConsumedQty		, CS.ConsumedAmount			, @ID					,
					CS.MainCurrencyID	, CS.ExchangeRate		, CS.MainCurrencyNetTotal	, @WBSCode				,
					CS.Note				, @UserID				, GETDATE()
				FROM #GenCostsheetSubcontractDetails CS
						INNER JOIN GenCostsheetSubcontract	SC ON CS.VendID				= SC.VendID
																	AND CS.CurrencyID	= SC.CurrencyID
			WHERE SC.CostsheetID = @ParentCostsheetID
			-- ### ### GenCostsheetSubcontract ### ### -- END		

			-- ### ### GenCostsheetExpenses ### ### -- START		
			INSERT INTO GenCostsheetExpenses
				(	CompanyID			, CostsheetID				, 
					CostCode			, ExpenseTypeID				, 
					DescriptionEn		, DescriptionAr				, Qty						, Amount				, 
					NetTotal			, CurrencyID				, AllocateCostOnProducts	, RemainingQty			, 
					RemainingAmount		, ConsumedQty				, ConsumedAmount			, ReferenceCostheetID	, 
					MainCurrencyID		, ExchangeRate				, MainCurrencyNetTotal		,
					Note				, CreatedUser				, CreatedDate
				)
			SELECT  @CompanyID			, @ParentCostsheetID		, 
					CostCode			, ExpenseTypeID				, 
					DescriptionEn		, DescriptionAr				, Qty						, Amount				, 
					NetTotal			, CurrencyID				, AllocateCostOnProducts	, RemainingQty			, 
					RemainingAmount		, ConsumedQty				, ConsumedAmount			, @ID					,
					MainCurrencyID		, ExchangeRate				, MainCurrencyNetTotal		,
					Note				, @UserID					, GETDATE()
				FROM #GenCostsheetExpenses CE
			WHERE CostsheetID = @ID
			 
			INSERT INTO GenCostsheetExpensesDetails
				(	CompanyID			, CostsheetID				, CostsheetExpenseID		, 
					EstimatedStartDate	, EstimatedEndDate			, CostCode					, ExpenseTypeID			, 
					DescriptionEn		, DescriptionAr				, Qty						, Amount				, 
					NetTotal			, CurrencyID				, AllocateCostOnProducts	, RemainingQty			, 
					RemainingAmount		, ConsumedQty				, ConsumedAmount			, ReferenceCostheetID	, 
					MainCurrencyID		, ExchangeRate				, MainCurrencyNetTotal		, WBSCode				,
					Note				, CreatedUser				, CreatedDate
				)
			SELECT  @CompanyID			, @ParentCostsheetID		, E.ID						, 
					@EstimatedStartDate	, @EstimatedEndDate			, CE.CostCode				, CE.ExpenseTypeID		, 
					CE.DescriptionEn	, CE.DescriptionAr			, CE.Qty					, CE.Amount				, 
					CE.NetTotal			, CE.CurrencyID				, CE.AllocateCostOnProducts	, CE.RemainingQty		, 
					CE.RemainingAmount	, CE.ConsumedQty			, CE.ConsumedAmount			, @ID					,
					CE.MainCurrencyID	, CE.ExchangeRate			, CE.MainCurrencyNetTotal	, @WBSCode				,
					CE.Note				, @UserID					, GETDATE()
				FROM #GenCostsheetExpensesDetails CE
						INNER JOIN GenCostsheetExpenses E ON CE.ExpenseTypeID		= E.ExpenseTypeID
																AND CE.CurrencyID	= E.CurrencyID
			WHERE E.CostsheetID = @ParentCostsheetID
			-- ### ### GenCostsheetExpenses ### ### -- END

			-- ### ### GenCostsheetBOQ ### ### -- START
			INSERT INTO GenCostsheetBOQ
				(	CompanyID				, CostSheetID			, 
					ProductGroupID			, ProductID				, 
					DescriptionEn			, DescriptionAr			, LongDescription							, BOQCategoryID			, 
					Qty						, ProductCost			, NetTotalCost								, SaleAmount			, 
					NetTotalSales			, MarkupPercentage		, MarkupAmount								, DiscountPercentage	, 
					DiscountPerUnit			, DiscountTotal			, NetTotalSalesAfterDiscount				, ReferenceCostheetID	, 
					MarginPercentage		, SalesMarginAmount		, ManualMarkup								, 
					AvailableQty			, UOMID					, CurrencyID								, 
					MainCurrencyID			, ExchangeRate			, MainCurrencyNetTotalSalesAfterDiscount	,
					CreatedUser				, CreatedDate			, Note
				)
			SELECT	@CompanyID				, @ParentCostsheetID	,
					ProductGroupID			, ProductID				, 
					DescriptionEn			, DescriptionAr			, LongDescription							, BOQCategoryID			, 
					Qty						, ProductCost			, NetTotalCost								, SaleAmount			, 
					NetTotalSales			, MarkupPercentage		, MarkupAmount								, DiscountPercentage	, 
					DiscountPerUnit			, DiscountTotal			, NetTotalSalesAfterDiscount				, @ID					,
					MarginPercentage		, SalesMarginAmount		, ManualMarkup								, 
					AvailableQty			, UOMID					, CurrencyID								,
					MainCurrencyID			, ExchangeRate			, MainCurrencyNetTotalSalesAfterDiscount	, 
					@UserID					, GETDATE()				, Note
				FROM #GenCostsheetBOQ BOQ
			WHERE CostSheetID = @ID
			
			INSERT INTO GenCostsheetBOQDetails
				(	CompanyID					, CostSheetID				, CostsheetBOQID								, 
					EstimatedStartDate			, EstimatedEndDate			, ProductGroupID								, ProductID				, 
					DescriptionEn				, DescriptionAr				, LongDescription								, BOQCategoryID			, 
					Qty							, ProductCost				, NetTotalCost									, SaleAmount			, 
					NetTotalSales				, MarkupPercentage			, MarkupAmount									, DiscountPercentage	, 
					DiscountPerUnit				, DiscountTotal				, NetTotalSalesAfterDiscount					, ReferenceCostheetID	, 
					MarginPercentage			, SalesMarginAmount			, ManualMarkup									, WBSCode				,
					AvailableQty				, UOMID						, CurrencyID									, 
					MainCurrencyID				, ExchangeRate				, MainCurrencyNetTotalSalesAfterDiscount		,
					CreatedUser					, CreatedDate				, Note
				)
			SELECT	@CompanyID					, @ParentCostsheetID		, B.ID											, 
					@EstimatedStartDate			, @EstimatedEndDate			, BOQ.ProductGroupID							, BOQ.ProductID				, 
					BOQ.DescriptionEn			, BOQ.DescriptionAr			, BOQ.LongDescription							, BOQ.BOQCategoryID			, 
					BOQ.Qty						, BOQ.ProductCost			, BOQ.NetTotalCost								, BOQ.SaleAmount			, 
					BOQ.NetTotalSales			, BOQ.MarkupPercentage		, BOQ.MarkupAmount								, BOQ.DiscountPercentage	, 
					BOQ.DiscountPerUnit			, BOQ.DiscountTotal			, BOQ.NetTotalSalesAfterDiscount				, @ID						,
					BOQ.MarginPercentage		, BOQ.SalesMarginAmount		, BOQ.ManualMarkup								, @WBSCode					,
					BOQ.AvailableQty			, BOQ.UOMID					, BOQ.CurrencyID								,
					BOQ.MainCurrencyID			, BOQ.ExchangeRate			, BOQ.MainCurrencyNetTotalSalesAfterDiscount	, 
					@UserID						, GETDATE()					, BOQ.Note
				FROM #GenCostsheetBOQDetails BOQ
						INNER JOIN	GenCostsheetBOQ	B	ON BOQ.ProductID			= B.ProductID
															--AND BOQ.BOQCategoryID	= B.BOQCategoryID
															AND BOQ.CurrencyID		= B.CurrencyID
			WHERE B.CostSheetID = @ParentCostsheetID
			-- ### ### GenCostsheetBOQ ### ### -- END

			-- ### ### GenCostsheetResource ### ### -- START
			INSERT INTO GenCostsheetResource
                (	CompanyID						, CostsheetID						, ReferenceCostheetID				, 
					JobRoleID						, JobRoleRankID						, DescriptionEn						, DescriptionAr				, 
					OnJobCount						, RecruitmentCount					, BuyOutCount						, TotalResourceCount		, 
					ContractDurationTo				, NumberOfWifes						, NumberOfChildren					, Nationalities				, 
					EOSType							, SponsorTransfereApplicable		, BasicSalaryAmount					, TotalBasicSalaryAmount	, 
					TotalAllowancesAmount			, TotalOverheadAmount				, TotalPackageAmount				, EstimatedHours			, 
					TotalEstimatedHours				, EstimatedDays						, TotalAllocatedCost				, CurrencyID				, 
					ActualDaysInMonth				, TotalAllocatedBasicSalaryAmount	, TotalAllocatedAllowancesAmount	, ContractDurationFrom		, 
					TotalAllocatedOverheadAmount	, BasicSalaryDailyCost				, AllowancesDailyCost				, OverheadDailyCost			, 
					Note							, CreatedUser						, CreatedDate						, ContractTypeID			, 
					NatureOfWorkID
				)
			SELECT	@CompanyID						, @ParentCostsheetID				, @ID								, 
					JobRoleID						, JobRoleRankID						, DescriptionEn						, DescriptionAr				, 
					OnJobCount						, RecruitmentCount					, BuyOutCount						, TotalResourceCount		, 
					ContractDurationTo				, NumberOfWifes						, NumberOfChildren					, Nationalities				, 
					EOSType							, SponsorTransfereApplicable		, BasicSalaryAmount					, TotalBasicSalaryAmount	, 
					TotalAllowancesAmount			, TotalOverheadAmount				, TotalPackageAmount				, EstimatedHours			, 
					TotalEstimatedHours				, EstimatedDays						, TotalAllocatedCost				, CurrencyID				, 
					ActualDaysInMonth				, TotalAllocatedBasicSalaryAmount	, TotalAllocatedAllowancesAmount	, ContractDurationFrom		, 
					TotalAllocatedOverheadAmount	, BasicSalaryDailyCost				, AllowancesDailyCost				, OverheadDailyCost			, 
					Note							,  @UserID							, GETDATE()							, ContractTypeID			, 
					NatureOfWorkID
				FROM #GenCostsheetResource
			WHERE CostsheetID = @ID
				
			INSERT INTO GenCostsheetResourceDetails
                (	CompanyID							, CostsheetID						, CostsheetResourceID				, ReferenceCostheetID		, 
					EstimatedStartDate					, EstimatedEndDate					, JobRoleID							, JobRoleRankID				,
					DescriptionEn						, DescriptionAr						, OnJobCount						, RecruitmentCount			, 
					BuyOutCount							, TotalResourceCount				, ContractDurationFrom				, ContractDurationTo		, 
					NumberOfWifes						, NumberOfChildren					, Nationalities						, EOSType					, 
					SponsorTransfereApplicable			, BasicSalaryAmount					, TotalBasicSalaryAmount			, TotalAllowancesAmount		, 
					TotalOverheadAmount					, TotalPackageAmount				, EstimatedHours					, TotalEstimatedHours		, 
					EstimatedDays						, TotalAllocatedCost				, ActualDaysInMonth					, 
					TotalAllocatedBasicSalaryAmount		, TotalAllocatedAllowancesAmount	, TotalAllocatedOverheadAmount		, BasicSalaryDailyCost		, 
					AllowancesDailyCost					, OverheadDailyCost					, CurrencyID						, WBSCode					,
					Note								, CreatedUser						, CreatedDate
				)
			SELECT	@CompanyID							, @ParentCostsheetID				, R.ID								, @ID							, 
					@EstimatedStartDate					, @EstimatedEndDate					, CR.JobRoleID						, CR.JobRoleRankID				,
					CR.DescriptionEn					, CR.DescriptionAr					, CR.OnJobCount						, CR.RecruitmentCount			, 
					CR.BuyOutCount						, CR.TotalResourceCount				, CR.ContractDurationFrom			, CR.ContractDurationTo			, 
					CR.NumberOfWifes					, CR.NumberOfChildren				, CR.Nationalities					, CR.EOSType					, 
					CR.SponsorTransfereApplicable		, CR.BasicSalaryAmount				, CR.TotalBasicSalaryAmount			, CR.TotalAllowancesAmount		, 
					CR.TotalOverheadAmount				, CR.TotalPackageAmount				, CR.EstimatedHours					, CR.TotalEstimatedHours		, 
					CR.EstimatedDays					, CR.TotalAllocatedCost				, CR.ActualDaysInMonth				, 
					CR.TotalAllocatedBasicSalaryAmount	, CR.TotalAllocatedAllowancesAmount	, CR.TotalAllocatedOverheadAmount	, CR.BasicSalaryDailyCost		, 
					CR.AllowancesDailyCost				, CR.OverheadDailyCost				, CR.CurrencyID						, @WBSCode						,
					CR.Note								, @UserID							, GETDATE() 
				FROM #GenCostsheetResourceDetails		CR
						INNER JOIN GenCostsheetResource	R ON CR.JobRoleID			= R.JobRoleID 
														--	AND CR.JobRoleRankID	= R.JobRoleRankID 
															AND CR.CurrencyID		= R.CurrencyID 
			WHERE R.CostsheetID = @ParentCostsheetID

			-- ### ### GenCostsheetResource ### ### -- END

			-- ### ### GenCostSheetRisks ### ### -- START

			INSERT INTO GenCostSheetRisks
				(	CompanyID					, CostsheetID				,
					DescriptionEn				, DescriptionAr				, 
					ImpactDescription			, Response					, Propability			, Impact			, 
					RiskRating					, Cost						, RiskTime				, 
					ExpectedMonitoryValueCost	, ExpectedMonitoryValueTime	, ReferenceCostheetID	, 
					CurrencyID					, Note						, CreatedUser			, CreatedDate
				)
			SELECT	@CompanyID					, @ParentCostsheetID		,
					DescriptionEn				, DescriptionAr				, 
					ImpactDescription			, Response					, Propability			, Impact			, 
					RiskRating					, Cost						, RiskTime				, 
					ExpectedMonitoryValueCost	, ExpectedMonitoryValueTime	, @ID					,
					CurrencyID					, Note						, @UserID				, GETDATE() 
				FROM #GenCostsheetRisks
			WHERE CostsheetID = @ID

			INSERT INTO GenCostSheetRisksDetails
				(	CompanyID						, CostsheetID					, CostSheetRisksID		, WBSCode				,
					EstimatedStartDate				, EstimatedEndDate				, DescriptionEn			, DescriptionAr			, 
					ImpactDescription				, Response						, Propability			, Impact				, 
					RiskRating						, Cost							, RiskTime				, 
					ExpectedMonitoryValueCost		, ExpectedMonitoryValueTime		, ReferenceCostheetID	, 
					CurrencyID						, Note							, CreatedUser			, CreatedDate
				)
			SELECT	@CompanyID						, @ParentCostsheetID			, BOQ.ID				, @WBSCode				,
					@EstimatedStartDate				, @EstimatedEndDate				, CSP.DescriptionEn		, CSP.DescriptionAr		, 
					CSP.ImpactDescription			, CSP.Response					, CSP.Propability		, CSP.Impact			, 
					CSP.RiskRating					, CSP.Cost						, CSP.RiskTime			, 
					CSP.ExpectedMonitoryValueCost	, CSP.ExpectedMonitoryValueTime	, @ID					,
					CSP.CurrencyID					, CSP.Note						, @UserID				, GETDATE() 
				FROM #GenCostsheetRisksDetails			CSP
						INNER JOIN GenCostSheetRisks BOQ ON CSP.DescriptionEn		LIKE '%'+BOQ.DescriptionEn+'%'
															AND CSP.CurrencyID		= BOQ.CurrencyID 
			WHERE BOQ.CostsheetID = @ParentCostsheetID

			-- ### ### GenCostSheetRisks ### ### -- END
		
			--## GenCostsheetResource Fetch ##-- START
			--------------------------------------------------------------------------------------- STOPPED BY SAMAH -----------------------------------------------------------------
			------DECLARE GenCostsheetResource_Fetch CURSOR FOR 
			------SELECT ID 
			------	FROM GenCostsheetResource 
			------		WHERE CostsheetID = @ParentCostsheetID
				
			------OPEN GenCostsheetResource_Fetch 

			------FETCH NEXT FROM GenCostsheetResource_Fetch INTO @TransID 
			
			------WHILE @@FETCH_STATUS = 0 
			------BEGIN
				
			--------	EXECUTE GenCostsheetsResource_Fetch NULL , @TransID , @CompanyID , @UserID , @LanguageID

			------	DECLARE GenCostsheetResourceDetails CURSOR FOR 
			------	SELECT ID 
			------		FROM GenCostsheetResourceDetails 
			------			WHERE CostsheetResourceID = @TransID
				
			------	OPEN GenCostsheetResourceDetails 

			------	FETCH NEXT FROM GenCostsheetResourceDetails INTO @TransDetailsID 
			
			------	WHILE @@FETCH_STATUS = 0 
			------	BEGIN

			------	---------TESSTTTTTTTTTTT 	EXECUTE GenCostsheetResourceDetails_Fetch NULL , @TransDetailsID , @CompanyID , @UserID , @LanguageID
			
			------		FETCH NEXT FROM GenCostsheetResourceDetails INTO @TransDetailsID 

			------	END
			------	CLOSE GenCostsheetResourceDetails
			------	DEALLOCATE GenCostsheetResourceDetails

			------	FETCH NEXT FROM GenCostsheetResource_Fetch INTO @TransID 

			------END
			------CLOSE GenCostsheetResource_Fetch
			------DEALLOCATE GenCostsheetResource_Fetch
			--------## GenCostsheetResource Fetch ##-- END

			EXECUTE GenCostsheets_Create NULL , @ParentCostsheetID , @CompanyID  , @UserID  , @LanguageID 

			SET @ParentID			= NULL
			SET @ParentID			= @ParentCostsheetID 
			SET @ParentCostsheetID = NULL

			SELECT @ParentCostsheetID = ParentID		
				FROM GenCostsheets
			WHERE ID = @ParentID

			DROP TABLE #GenCostsheetAssets
			DROP TABLE #GenCostsheetAssetsDetails
			DROP TABLE #GenCostsheetBOQ
			DROP TABLE #GenCostsheetBOQDetails
			DROP TABLE #GenCostsheetProducts
			DROP TABLE #GenCostsheetProductsDetails
			DROP TABLE #GenCostsheetExpenses
			DROP TABLE #GenCostsheetExpensesDetails
			DROP TABLE #GenCostsheetResource
			DROP TABLE #GenCostsheetResourceDetails
			DROP TABLE #GenCostsheetSubcontract
			DROP TABLE #GenCostsheetSubcontractDetails
			DROP TABLE #GenCostsheetRisks
			DROP TABLE #GenCostsheetRisksDetails

		END

		UPDATE GenCostsheets
			SET CostsheetStatusID = 'UnderReview'
		WHERE ID = @ID

	END

END




-- SQL_STORED_PROCEDURE GenCostsheets_Clear

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
 CREATE PROCEDURE[dbo].[GenCostsheets_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CostsheetStatusID		VARCHAR(50)
	DECLARE @ParentCostsheetID		INT				DECLARE @ParentID				INT

	DECLARE @CountID				INT	

	DECLARE @TransID				INT				DECLARE	@ErrorMessage			VARCHAR(250)
	
	SELECT	@CostsheetStatusID	= CostsheetStatusID	,
			@ParentCostsheetID	= ParentID					
		FROM GenCostsheets	
	WHERE ID = @ID

	IF @CostsheetStatusID IN('Created', 'UnderReview' )
	BEGIN
	
		DELETE FROM GenCostsheetProductsDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetProducts
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetAssetsDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetAssets
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetSubcontractDetails
			WHERE CostsheetID = @ID
		
		DELETE FROM GenCostsheetSubcontract
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetExpensesDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetExpenses
			WHERE CostsheetID = @ID

		DELETE FROM GenCostSheetRisksDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetBOQ
			WHERE CostsheetID = @ID
		
		DELETE FROM GenCostsheetBOQDetails
			WHERE CostsheetID = @ID
		
		DECLARE GenCostsheetResource CURSOR FOR 
		SELECT ID 
			FROM GenCostsheetResourceDetails  
				WHERE CostsheetID = @ID
				
		OPEN GenCostsheetResource 

		FETCH NEXT FROM GenCostsheetResource INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN

			DELETE FROM GenCostsheetResourceAllowancesDetails
				WHERE CostSheetResourceDetailsID	= @TransID

			DELETE FROM GenCostSheetResourceOverheadCostDetails
				WHERE CostSheetResourceDetailsID	= @TransID

			FETCH NEXT FROM GenCostsheetResource INTO @TransID 

		END
		CLOSE GenCostsheetResource
		DEALLOCATE GenCostsheetResource

		DELETE FROM GenCostsheetResourceDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetResource
			WHERE CostsheetID = @ID
		
		DELETE FROM GenCostsheetPlan
			WHERE CostsheetID = @ID 
		
		DELETE FROM GenCostSheetRisks
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetCashflow
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetPaymentSchedule
			WHERE CostsheetID = @ID

		EXECUTE GenCostsheets_Create NULL , @ID , @CompanyID , @UserID , @LanguageID 
		
		UPDATE GenCostsheets
			SET CostsheetStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status must be UnderReview'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status must be UnderReview'
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GenCostsheets_ConvertToProject

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_ConvertToProject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostsheetID					INT					DECLARE	@CostsheetStatusID			VARCHAR(50)	
	DECLARE @ProductID						INT			
	DECLARE @Qty							INT					DECLARE @Amount						DECIMAL(18,6)
	DECLARE @SalesMarginAmount				DECIMAL(18,6)
	DECLARE @CustID							INT					DECLARE @PaymentTermID				INT
	DECLARE @SalesMargin					DECIMAL(18,6)		DECLARE @MarkupPercentage			DECIMAL(18,6)
	DECLARE @TaxGroupID						INT					DECLARE @TotalSalesAmount			DECIMAL(18,6)
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn				VARCHAR(250)
	DECLARE @ProjectID_H					INT

	DECLARE @CRMAccountID					INT					DECLARE @CRMCustID					INT

	DECLARE @EstimatedStartDate				VARCHAR(250)		DECLARE @EstimatedEndDate			VARCHAR(250)
	
	DECLARE @CostAmount						DECIMAL(18,6)		DECLARE @NetTotalCost				DECIMAL(18,6)
	DECLARE @NetTotalSales					DECIMAL(18,6)		DECLARE @AvailableQty				INT	
	DECLARE @UOMID							INT					DECLARE @SiteID						INT	
	DECLARE @StoreID						INT					DECLARE @SalesDivisionID			INT

	DECLARE @CurrencyID						VARCHAR(4)			DECLARE @AllocationTypeID			VARCHAR(50)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate				DECIMAL(18,6)
	DECLARE @ParentProjectID				INT
	DECLARE @ProjectID						INT					DECLARE @VersionID					INT
	DECLARE @Note							VARCHAR(250)		DECLARE @CostsheetParentID			INT
	DECLARE	@CountID						INT					DECLARE	@ErrorMessage				VARCHAR(250)
	DECLARE @ProjectTypeID					VARCHAR(50)			DECLARE @ProjectPortfolioID			VARCHAR(50)
	DECLARE @ProjectPostingTypeID			VARCHAR(50)		

	SELECT	@CostsheetID		= ID					,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr		= DescriptionAr			,
			@CustID				= CustID				, @CostsheetStatusID	= CostsheetStatusID		, 
			@SalesMargin		= MarginPercentage		, @MarkupPercentage		= MarkupPercentage		,
			@CurrencyID			= CurrencyID			, @SalesDivisionID		= SalesDivisionID		,
			@SiteID				= SiteID				, @StoreID				= StoreID				,
			@EstimatedStartDate	= EstimatedStartDate	, @EstimatedEndDate		= EstimatedEndDate		,
			@MainCurrencyID		= MainCurrencyID		, @ExchangeRate			= ExchangeRate			,
			@CRMAccountID		= AccountID				, @ProjectID			= ProjectID				,
			@SalesMarginAmount	= SalesMarginAmount		, @AllocationTypeID		= AllocationTypeID		,
			@ProjectID_H		= ProjectID				, @CostsheetParentID	= ParentID				,
			@ProjectTypeID		= ProjectTypeID			, @ProjectPortfolioID	= ProjectPortfolioID	,
			@TotalSalesAmount	= TotalSalesPrice
		FROM GenCostsheets
	WHERE ID = @ID

	SELECT	@PaymentTermID	= PaymentTermID	, 
			@TaxGroupID		= TaxGroupID
		FROM CustTable
	WHERE ID = @CustID


	SELECT @ParentProjectID = ProjectID
		FROM GenCostsheets
	WHERE ID = @CostsheetParentID

	IF @CostsheetStatusID = 'UnderReview'
	BEGIN
		
		IF @ProjectID_H IS NULL
		BEGIN

			SET @Note			= ISNULL(@Note, ' ') + ' Created From Cost Sheet. ' 

			IF @CRMAccountID IS NOT NULL
			BEGIN
					
				SELECT @CustID = CustID 
					FROM CRMAccounts 
				WHERE ID = @CRMAccountID

				IF @CustID IS NULL
				BEGIN

					EXECUTE CRMAccounts_CreateCustomer NULL , @CRMAccountID , @CompanyID , @UserID , @LanguageID

					SELECT @CustID = CustID 
						FROM CRMAccounts 
					WHERE ID = @CRMAccountID

					IF @CustID IS NULL
					BEGIN
						SET @ErrorMessage = 'There Is No Customer Defined For This Account'
					
						RAISERROR(@ErrorMessage,18,1)
						RETURN
					END
				END

				--UPDATE GenCostsheets
				--	SET CustID = @CustID
				--WHERE ID = @ID

				UPDATE CRMAccounts
					SET AccountTypeID = 'Customer'
				WHERE ID = @CRMAccountID

			END

			IF @ProjectTypeID IS NULL
			BEGIN 
				SET @ErrorMessage = 'When convert the cost sheet to project, the Project type should be defined'
				
				IF @LanguageID = 2
				SET @ErrorMessage = 'عند تحويل ورقة التكلفة الى مشروع ، يجب تعريف نوع المشروع'

				RAISERROR(@ErrorMessage,18,1)
				RETURN
			END 

			IF @ProjectPortfolioID IS NULL
			BEGIN 
				SET @ErrorMessage = 'When convert the cost sheet to project, the Project Portfolio should be defined'
				
				IF @LanguageID = 2
				SET @ErrorMessage = 'عند تحويل ورقة التكلفة الى مشروع ، يجب تعريف محفظة المشروع'

				RAISERROR(@ErrorMessage,18,1)
				RETURN
			END
			ELSE 
			BEGIN
				SELECT @ProjectPostingTypeID = PostingTypeID
					FROM ProjectPortfolios
				WHERE ID = @ProjectPortfolioID

			END

			SET @ProjectID = NULL

			INSERT INTO ProjectTable
				(	CompanyID			, Code							, DescriptionEn			, DescriptionAr			, 
					ProjectStatusID		, ParentProjectID				, ProjectTypeID			, ProjectPortfolioID	, 
					CostsheetID			, CustID						, EstimatedStartDate	, EstimatedEndDate		, 
					ActualStartDate		, ActualEndDate					, ProjectAmount			, PostingTypeID			, 
					InvoiceEvery		, PeriodTypeID					, CurrencyID			, ExchangeRate			, 
					MainCurrencyID		, MainCurrencyProjectAmount		, LastInvoiceDate		, 
					SiteID				, StoreID						, BankNameID			, 
					ResourceControlFlag	, MaterialControlFlag			, ReleaseProductID		, PropertyID			, 
					SalesQuotationID	, CreatedUser					, CreatedDate			, Note
				)
			VALUES 
				(	@CompanyID			, '****'						, @DescriptionEn		, @DescriptionAr		,
					'Created'			, @ParentProjectID				, @ProjectTypeID		, @ProjectPortfolioID	,
					@ID					, @CustID						, @EstimatedStartDate	, @EstimatedEndDate		, 
					NULL				, NULL							, @TotalSalesAmount		, @ProjectPostingTypeID	,
					NULL				, NULL							, @CurrencyID			, @ExchangeRate			, 
					@MainCurrencyID		, 0								, NULL					, 
					@SiteID				, @StoreID						, NULL					, 
					0					, 0								, NULL					, NULL					, 
					NULL				, @UserID						, GETDATE()				, ''
				)

			SET @ProjectID = SCOPE_IDENTITY()
		
			EXECUTE ProjectTable_Create NULL  , @ProjectID  , @CompanyID , @UserID  , @LanguageID 

			SET @CountID = 0

			SELECT @CountID = ISNULL(COUNT(ID),0) 
				FROM GenCostsheetBOQ
			WHERE CostSheetID = @ID

			IF ISNULL(@CountID,0)  > 0
			BEGIN
			
				INSERT INTO ProjectBOQ
					(	CompanyID					, ProjectID				, ProductID							, RequiredProduct	, 
						RequiredDate				, DescriptionEn			, DescriptionAr						, 
						BOQCategoryID				, Bill					, SubBill							, Page				, 
						Qty							, AvailableQty			, UOMID								, CostAmount		, 
						NetTotalCost				, SalesAmount			, NetTotalSales						, 
						SiteID						, StoreID				, CurrencyID						, ExchangeRate		, 
						MainCurrencyID				, MainUOMID				, MainUOMConversion					, MainUOMQty		, 
						MainUOMReturnQty			, MainUOMAvailableQty	, MainUOMAmount						, 
						MainCurrencyCostPerUnit		, MainCurrencyCostTotal	, MainCurrencyCostPerUnit_Temp		, 
						MainCurrencyCostTotal_Temp	, CreatedUser			, CreatedDate						, 
						Note
					)
				SELECT  CompanyID					, @ProjectID			, ProductID							, 0					,
						GETDATE()					, DescriptionEn			, DescriptionAr						,  
						BOQCategoryID				, NULL					, NULL								, NULL				, 
						Qty							, AvailableQty			, UOMID								, ProductCost		, 
						NetTotalCost				, SaleAmount			, NetTotalSales						, 
						@SiteID						, @StoreID				, CurrencyID						, @ExchangeRate		, 
						@MainCurrencyID				, NULL					, NULL								, NULL				, 
						NULL						, NULL					, NULL								, 
						NULL						, NULL					, NULL								, 
						NULL						, @UserID				, GETDATE()							, 
						Note
					FROM GenCostsheetBOQ
				WHERE CostSheetID = @CostsheetID
			
			END

			INSERT INTO ProjectProducts
				(	CompanyID					, ProjectID							, ProjectBOQID					, ProjectTaskID				, 
					ProductID					, CostCode							, EstimatedDeliveryDate			, 
					DescriptionEn				, DescriptionAr						, UOMID							, AvailableQty				, 
					EstimatedQTY				, ConsumedQty						, RemainingQty					, 
					EstimatedCostUnitAmount		, EstimatedCostTotalAmount			, EstimatedSalesUnitAmount		, 
					EstimatedSalesTotalAmount	, ConsumedTotalAmount				, RemainingTotalAmount			, 
					SiteID						, StoreID							, LocationID					, RackID					, 
					ShelfID						, BinID								, MainUOMID						, MainUOMConversion			, 
					MainUOMQty					, MainUOMReturnQty					, MainUOMAvailableQty			, MainUOMAmount				, 
					CurrencyID					, ExchangeRate						, MainCurrencyID				, MainCurrencyCostPerUnit	, 
					MainCurrencyCostTotal		, MainCurrencyCostPerUnit_Temp		, MainCurrencyCostTotal_Temp	, 
					CreatedUser					, CreatedDate						, Note
				)
			SELECT  CompanyID					, @ProjectID						, NULL							, NULL						, 
					ProductID					, CostCode							, NULL							, 
					DescriptionEn				, DescriptionAr						, UOMID							, AvailableQty				, 
					Qty							, 0									, 0								, 
					Amount						, TotalAmount						, 0								, 
					0							, 0									, 0								, 
					@SiteID						, @StoreID							, NULL							, NULL						, 
					NULL						, NULL								, NULL							, 0							, 
					0							, 0									, 0								, 0							, 
					CurrencyID					, @ExchangeRate						, @MainCurrencyID				, 0							, 
					Amount						, 0									, 0								, 
					@UserID						, GETDATE()							,  Note
				FROM GenCostsheetProducts
			WHERE CostSheetID = @CostsheetID

			INSERT INTO ProjectExpenses
				(	CompanyID					, ProjectID						, ProjectBOQID					, ProjectTaskID				, 
					CostCode					, ExpenseTypeID					, DescriptionEn					, DescriptionAr				, 
					EstimatedQTY				, ConsumedQty					, RemainingQty					, EstimatedCostUnitAmount	, 
					EstimatedCostTotalAmount	, EstimatedSalesUnitAmount		, EstimatedSalesTotalAmount		, 
					ConsumedTotalAmount			, RemainingTotalAmount			, CurrencyID					, 
					ExchangeRate				, MainCurrencyID				, MainCurrencyCostPerUnit		, 
					MainCurrencyCostTotal		, CreatedUser					, CreatedDate					, 
					Note
				)
			SELECT  CompanyID					, @ProjectID					, NULL							, NULL						,
					CostCode					, ExpenseTypeID					, DescriptionEn					, DescriptionAr				, 
					Qty							, 0								, 0								, Amount					, 
					NetTotal					, 0								, 0								, 
					0							, 0								, CurrencyID					,
					@ExchangeRate				, @MainCurrencyID				, 0								,
					0							, @UserID						, GETDATE()						,
					''	
				FROM GenCostsheetExpenses
			WHERE CostSheetID = @CostsheetID

			INSERT INTO ProjectResources
				(	CompanyID			, ProjectID					, Active					, ProjectRoleID		, 
					EmpID				, DescriptionEn				, DescriptionAr				, ProjectManager	, 
					StartDate			, EndDate					, TotalResourceCount		, HourlySalesPrice	, 
					HourlyCost			, TotalEstimatedHours		, TotalActualHours			, RemainingHours	, 
					CurrencyID			, InPlaceOf					,
					CreatedUser			, CreatedDate				, Note
				)
			SELECT  @CompanyID			, @ProjectID				, 0							, JobRoleID			, 
					NULL				, DescriptionEn				, DescriptionAr				, 0					,
					NULL				, NULL						, TotalResourceCount		, 0					,
					TotalEstimatedHours	, TotalEstimatedHours		, 0							, 0					,
					CurrencyID			, NULL						,
					@UserID				, GETDATE()					, ''		
				FROM GenCostsheetResource
			WHERE CostSheetID = @CostsheetID

			INSERT INTO ProjectAssets
				(	CompanyID			, ProjectID					, Active					, FAID				, 
					DescriptionEn		, DescriptionAr				, StartDate					, EndDate			, 
					HourlySalesPrice	, HourlyCost				, TotalEstimatedHours		, TotalActualHours	, 
					RemainingHours		, CurrencyID				, CreatedUser				, CreatedDate		, 
					Note
				)
			SELECT  @CompanyID			, @ProjectID				, 0							, FAID				, 
					DescriptionEn		, DescriptionAr				, NULL						, NULL				,
					0					, 0							, 0							, 0					, 
					0					, CurrencyID				, @UserID					, GETDATE()			, 
					''
				FROM GenCostsheetAssets
			WHERE CostSheetID = @CostsheetID

			INSERT INTO ProjectSubcontracts
				(	CompanyID				, ProjectID			, Active					, VendID		, 
					DescriptionEn			, DescriptionAr		, StartDate					, EndDate		, 
					ContractAmount			, CurrencyID		, HourlyCostAmount			, 
					TotalEstimatedHours		, TotalActualHours	, RemainingHours			, 
					CreatedUser				, CreatedDate		, CostsheetSubcontractID	,
					Note
				)
			SELECT  @CompanyID				, @ProjectID		, 0							, VendID		, 
					DescriptionEn			, DescriptionAr		, NULL						, NULL			,
					0						, CurrencyID		, Amount					, 
					Qty						, 0					, 0							,
					@UserID					, GETDATE()			, ID						,
					''			
				FROM GenCostsheetSubcontract
			WHERE CostSheetID = @CostsheetID

			INSERT INTO ProjectPaymentSchedule
				(	CompanyID			, Seq							, PaymentStatus							, ProjectID		,
					ProjectTaskID		, DescriptionEn					, DescriptionAr							, 
					LedgerPeriodYear	, InvoicedDate					, DueDate								, Percentage	, 
					ScheduledAmount		, ScheduledAmountAfterTax		, CurrencyID							, 
					ExchangeRate		, ScheduledMainCurrencyAmount	, ScheduledMainCurrencyAmountAfterTax	, 
					TaxAmount			, MainCurrencyID				, InvoiceCode							, TaxCodeID		, 
					LedgerVoucherID		, ProjectInvoiceID				, InvoicedAmount						, 
					CreatedUser			, CreatedDate					, PostedUser							, PostedDate	,
					Note				 
				)
			SELECT  @CompanyID			, Seq							, 'Created'								, @ProjectID	, 
					ProjectTaskID		, DescriptionEn					, DescriptionAr							, 
					NULL				, NULL							, DueDate								, Percentage	, 
					ScheduledAmount		, ScheduledAmountAfterTax		, CurrencyID							, 
					ExchangeRate		, ScheduledMainCurrencyAmount	, ScheduledMainCurrencyAmountAfterTax	, 
					TaxAmount			, MainCurrencyID				, NULL									, TaxCodeID		, 
					NULL				, NULL							, 0										, 
					@UserID				, GETDATE()						, NULL									, NULL			,
					''
				FROM GenCostsheetPaymentSchedule
			WHERE CostSheetID = @CostsheetID

			INSERT INTO ProjectRisks
				(	CompanyID		, ProjectID		, DescriptionEn		, 
					DescriptionAr	, CreatedBy		, CreatedDate
				)
			SELECT	@CompanyID		, @ProjectID	, DescriptionEn		,
					DescriptionAr	, @UserID		, GETDATE()		 
				 FROM GenCostSheetRisks
			WHERE CostSheetID = @CostsheetID

			UPDATE GenCostsheets
				SET ProjectID = @ProjectID
			WHERE ID = @ID

		END

		ELSE 
		BEGIN 
			SET @ErrorMessage = 'The cost sheet is Already converted to a project'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تم بالفعل تحويل ورقة التكلفة إلى مشروع ' 
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
	END
	
END


-- SQL_STORED_PROCEDURE GenCostsheets_ConvertToSQ

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_ConvertToSQ] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostsheetID					INT					DECLARE	@CostsheetStatusID			VARCHAR(50)	
	DECLARE @ProductID						INT			
	DECLARE @Qty							INT					DECLARE @Amount						DECIMAL(18,6)
	DECLARE @SalesMarginAmount				DECIMAL(18,6)
	DECLARE @CustID							INT					DECLARE @PaymentTermID				INT
	DECLARE @SalesMargin					DECIMAL(18,6)		DECLARE @MarkupPercentage			DECIMAL(18,6)
	DECLARE @TaxGroupID						INT
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn				VARCHAR(250)
	
	DECLARE @CostAmount						DECIMAL(18,6)		DECLARE @NetTotalCost				DECIMAL(18,6)
	DECLARE @NetTotalSales					DECIMAL(18,6)		DECLARE @AvailableQty				INT	
	DECLARE @UOMID							INT					DECLARE @SiteID						INT	
	DECLARE @StoreID						INT					DECLARE @SalesDivisionID			INT
	DECLARE @AccountID						INT	

	DECLARE @CurrencyID						VARCHAR(4)			DECLARE @AllocationTypeID			VARCHAR(50)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate				DECIMAL(18,6)

	DECLARE @SalesQuotationsID				INT					DECLARE @VersionID					INT
	DECLARE @Note							VARCHAR(250)
	DECLARE	@CountID						INT					DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@CostsheetID		= ID					,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr		= DescriptionAr			,
			@CustID				= CustID				, @CostsheetStatusID	= CostsheetStatusID		, 
			@SalesMargin		= MarginPercentage		, @MarkupPercentage		= MarkupPercentage		,
			@CurrencyID			= CurrencyID			, @SalesDivisionID		= SalesDivisionID		,
			@SiteID				= SiteID				, @StoreID				= StoreID				,
			@MainCurrencyID		= MainCurrencyID		, @ExchangeRate			= ExchangeRate			,
			@SalesMarginAmount	= SalesMarginAmount		, @AllocationTypeID		= AllocationTypeID		,
			@AccountID			= AccountID
		FROM GenCostsheets
	WHERE ID = @ID

	SELECT	@PaymentTermID	= PaymentTermID	, 
			@TaxGroupID		= TaxGroupID
		FROM CustTable
	WHERE ID = @CustID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN
		
		SET @Note			= ISNULL(@Note, ' ') + ' Created From Cost Sheet. ' 
		SET @DescriptionEn	= @Note
		SET @DescriptionAr	= ' Created From Cost Sheet' 

		SET @SalesQuotationsID = NULL
			
		INSERT INTO SalesQuotations
            (	CompanyID						, Code									, AccountID					, CustID					, 
				CustContactID					, CustDeptID							, CustTelephone				, AllocationTypeID			, 
				SalesTemplateID					, SubscriptionContractID				, ContractTypeID			, PackageTypeID				, 
				PeriodTypeID					, DescriptionEn							, DescriptionAr				, PaymentTermID				, 
				ReceiptMethodID					, CustLCID								, TaxGroupID				, ConvertTo					, 
				SalesQuotationVersionID			, SalesQuotationStatusID				, SalesQuotationDate		, TargetQuotationDate		, 
				ValidUntil						, PriorityID							, SubmissionDate			,
				DeliveryLocation				, CurrencyID							, ExchangeRate				, NetTotalBeforeDiscount	, 
				DiscountTotal					, NetTotalAfterDiscount					, MaxAdditionalDiscount		, TotalTax					, 
				NetTotalAfterTax				, TotalExtraCost						, NetTotal					, MainCurrencyID			, 
				MainCurrencyNetTotalAfterTax	, MainCurrencyNetTotalAfterDiscount		, TotalCost					, SalesMargin				, 
				PurchRFQID						, DeliveryDate							, DeliveryAddress			, SiteID					, 
				StoreID							, SalesDivisionID						, SalesManID				, SalesCoordinatorID		, 
				CustRFQNumber					, DeliveryPeriod						, SalesInvoiceID			, HideItemPrice				, 
				HideTotalAmount					, LostReason							, ExwLocation				, Round						, 
				SendForCreditApproval			, SendForApproval						, DemoFlag					, CreditLimit				, 
                CreditBalance					, CompetitorID							, LossNote					, CompetitorDifference		, 
				CompititorDeliveryPeriod		, CollectiveNote						, Attention					, CreatedUser				, 
				CreatedDate						, CostsheetID							)
		VALUES  
			(	@CompanyID						, '****'								, @AccountID				, @CustID					, 
				NULL							, NULL									, NULL						, @AllocationTypeID			, 
				NULL							, NULL									, NULL						, NULL						, 
				NULL							, @DescriptionEn						, @DescriptionAr			, @PaymentTermID			, 
				NULL							, NULL									, @TaxGroupID				, NULL						, 
				NULL							, 'Created'								, GETDATE()					, NULL						, 
				NULL							, NULL									, NULL						,
				NULL							, @CurrencyID							, @ExchangeRate				, 0							, 
				0								, 0										, 0							, 0							, 
				0								, 0										, @SalesMarginAmount		, @MainCurrencyID			, 
				0								, 0										, 0							, @SalesMargin				, 
				NULL							, NULL									, NULL						, @SiteID					, 
				@StoreID						, NULL									, NULL						, NULL						, 
				NULL							, @SalesDivisionID						, NULL						, 0							, 
				0								, NULL									, NULL						, 0							, 
				NULL							, NULL									, 0							, 0							, 
                0								, NULL									, NULL						, 0							, 
				0								, NULL									, NULL						, @UserID					, 
				GETDATE()						, @CostsheetID							)

		SET @SalesQuotationsID = SCOPE_IDENTITY()
		
		EXECUTE SalesQuotations_Create @MenuID  , @SalesQuotationsID  , @CompanyID , @UserID  , @LanguageID 

		SELECT @VersionID = SalesQuotationVersionID
			FROM SalesQuotations
		WHERE ID = @SalesQuotationsID
		SET @CountID = 0

		SELECT @CountID = ISNULL(COUNT(ID),0) 
			FROM GenCostsheetBOQ
		WHERE CostSheetID = @ID

		IF ISNULL(@CountID,0)  > 0
		BEGIN

			INSERT INTO SalesQuotationTrans
                (	CompanyID					, SalesQuotationID			, SalesQuotationVersionID	, SubscriptionContractID		, 
					ProductTemplateID			, ProductID					, DescriptionEn				, DescriptionAr					, 
					ContractTypeID				, PackageTypeID				, PeriodTypeID				, ProductClassificationID		, 
					ProductGroupID				, ProductCategoryID			, BrandID					, ClassID						, 
					SizeID						, ColorID					, StyleID					, StrengthID					, 
					ComponentValue				, ComponentID				, Qty						, AvailableQty					, 
					UOMID						, MainAmount				, OriginalAmount			, SalesAmount					, 
					Amount						, RentAmount				, NetTotalBeforeDiscount	, ProductTotalCost				, 
					DiscountPercentage			, DiscountPerUnit			, AdditionalDiscount		, DiscountTotal					, 
					NetTotalAfterDiscount		, MainNetTotalAfterDiscount	, TaxAmount					, NetTotalAfterTax				, 
					CurrencyID					, ExchangeRate				, MainCurrencyID			, MainCurrencyNetTotalAfterTax	, 
					WarrantyMonthPeriod			, ProductCost				, RFQExtraCost				, ExtraCost						, 
					Markup						,
					TotalCost					, SalesMargin				, MainUOMID					, MainUOMConversion				, 
					MainUOMQty					, MainUOMAvailableQty		, MainUOMAmount				, DeliveryDays					, 
					DelivaryDate				, DelivaryAddress			, SiteID					, StoreID						, 
					LocationID					, RackID					, ShelfID					, BinID							, 
					MaterialSourcingTypeID		, AdditionalCost			, RFQTransID				, CostsheetTransID				, 
					Note						)
			SELECT  @CompanyID					, @SalesQuotationsID		, @VersionID				, NULL							 , 
					NULL						, ProductID					, DescriptionEn				, DescriptionAr					, 
					NULL						, NULL						, NULL						, NULL							,
					NULL						, NULL						, NULL						, NULL							,
					NULL						, NULL						, NULL						, NULL							,
					NULL						, NULL						, Qty						, AvailableQty					, 
					UOMID						, ProductCost				, NetTotalCost				, 0								, 
					ProductCost					, 0							, 0							, 0								, 
					0							, 0							, 0							, DiscountTotal					, 
					0							, 0							, 0							, 0								, 
					CurrencyID					, 0							, CurrencyID				, 0								, 
					0							, 0							, 0							, 0								, 
					MarkupPercentage			,
					0							, MarginPercentage			, NULL						, NULL							, 
					0							, 0							, 0							, 0								, 
					0							, NULL						, @SiteID					, @StoreID						, 
					NULL						, NULL						, NULL						, NULL							, 
					NULL						, NULL						, NULL						, ID							, 
					''															
				FROM GenCostsheetBOQ
			WHERE CostSheetID = @CostsheetID

		END

		UPDATE GenCostsheets
			SET SalesQuotationID = @SalesQuotationsID
		WHERE ID = @ID
	--	EXECUTE SalesQuotations_Create @MenuID  , @SalesQuotationsID  , @CompanyID , @UserID  , @LanguageID 
		
	END
	
END




-- SQL_STORED_PROCEDURE GenCostsheets_CopyFromCostsheet


-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_CopyFromCostsheet] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT 
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)			DECLARE	@CostsheetStatusID				VARCHAR(50)
	DECLARE @ProductID						INT					DECLARE @CopyFromCostsheetID			INT
	
	DECLARE @TransID						INT					DECLARE @NTransID						INT	
	DECLARE @TransID_Details				INT					DECLARE @NTransID_Details				INT	

	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@CostsheetStatusID		= CostsheetStatusID		,
			@CopyFromCostsheetID	= CopyFromCostsheetID			
		FROM GenCostsheets
	WHERE ID = @ID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN
		
		---### GenCostsheetProductGroups ###-- START

		DELETE FROM GenCostsheetProductGroups
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetProductGroups
            (	CompanyID	, DescriptionEn	, DescriptionAr	, MarkupPercentage	, 
				CostsheetID	, CreatedUser	, CreatedDate	, ProductGroupID
			)
		SELECT	@CompanyID	, DescriptionEn	, DescriptionAr	, MarkupPercentage	, 
				@ID			, @UserID		, GETDATE()		, ProductGroupID 
			FROM GenCostsheetProductGroups
		WHERE CostsheetID = @CopyFromCostsheetID

		---### GenCostsheetProductGroups ###--- END

		---### GenCostsheetProducts ###--- START

		DELETE FROM GenCostsheetProductsDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetProducts
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetProducts
            (	CompanyID			, CostsheetID			, CostCode					, ProductID				, 
				DescriptionEn		, DescriptionAr			, LongDescription			, ProductCode			,
				Qty					, Amount				, TotalAmount				, ExtraCost				, 
				RFQExtraCost		, NetTotal				, CurrencyID				, AvailableQty			, 
				UOMID				, SelectForRFQ			, RFQTransID				, RemainingQty			, 
				RemainingAmount		, ConsumedQty			, ConsumedAmount			, ReferenceCostheetID	, 
				MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal		,
				Note				, CreatedUser			, CreatedDate
			)
		SELECT  @CompanyID			, @ID					, CostCode					, ProductID				, 
				DescriptionEn		, DescriptionAr			, LongDescription			, ProductCode			,
				Qty					, Amount				, TotalAmount				, ExtraCost				, 
				0					, NetTotal				, CurrencyID				, AvailableQty			, 
				UOMID				, 0						, NULL						, RemainingQty			, 
				RemainingAmount		, ConsumedQty			, ConsumedAmount			, NULL					, 
				MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal		,
				Note				, @UserID				, GETDATE() 			
			FROM GenCostsheetProducts
		WHERE CostsheetID = @CopyFromCostsheetID

		---### GenCostsheetProducts ###--- END

		---### GenCostsheetBOQ ###--- START

		DELETE FROM GenCostsheetBOQDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetBOQ
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetBOQ
            (	CompanyID				, CostSheetID			, 
				ProductGroupID			, ProductID				, 
				DescriptionEn			, DescriptionAr			, LongDescription							, BOQCategoryID			, 
				Qty						, ProductCost			, NetTotalCost								, SaleAmount			, 
				NetTotalSales			, MarkupPercentage		, MarkupAmount								, DiscountPercentage	, 
				DiscountPerUnit			, DiscountTotal			, NetTotalSalesAfterDiscount				, ReferenceCostheetID	, 
				MarginPercentage		, SalesMarginAmount		, ManualMarkup								, 
				AvailableQty			, UOMID					, CurrencyID								, 
				MainCurrencyID			, ExchangeRate			, MainCurrencyNetTotalSalesAfterDiscount	,
				CreatedUser				, CreatedDate			, Note
			)
		SELECT	@CompanyID				, @ID					, 
				ProductGroupID			, ProductID				, 
				DescriptionEn			, DescriptionAr			, LongDescription							, BOQCategoryID			, 
				Qty						, ProductCost			, NetTotalCost								, SaleAmount			, 
				NetTotalSales			, MarkupPercentage		, MarkupAmount								, DiscountPercentage	, 
				DiscountPerUnit			, DiscountTotal			, NetTotalSalesAfterDiscount				, NULL					, 
				MarginPercentage		, SalesMarginAmount		, ManualMarkup								, 
				AvailableQty			, UOMID					, CurrencyID								, 
				MainCurrencyID			, ExchangeRate			, MainCurrencyNetTotalSalesAfterDiscount	,
				@UserID					, GETDATE() 			, Note
			FROM GenCostsheetBOQ
		WHERE CostSheetID = @CopyFromCostsheetID

		---### GenCostsheetBOQ ###--- END 

		---### GenCostsheetAssets ###--- START

		DELETE FROM GenCostsheetAssetsDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetAssets
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetAssets
           (	CompanyID			, CostsheetID			, JobRoleID							, 
				FAID				, 
				DescriptionEn		, DescriptionAr			, Qty								, UnitCost			, 
				TotalCost			, EstimatedHours		, EstimatedDays						, Usage				, 
				DepreciationCost	, TotalAllocatedCost	, RemainingQty						, RemainingAmount	, 
				ConsumedQty			, ConsumedAmount		, ReferenceCostheetID				, 
				MainCurrencyID		, ExchangeRate			, MainCurrencyTotalAllocatedCost	,
				CurrencyID			, Note					, CreatedUser						, CreatedDate
			)	
		SELECT	CompanyID			, @ID					, JobRoleID							, 
				FAID				, 
				DescriptionEn		, DescriptionAr			, Qty								, UnitCost			, 
				TotalCost			, EstimatedHours		, EstimatedDays						, Usage				, 
				DepreciationCost	, TotalAllocatedCost	, RemainingQty						, RemainingAmount	, 
				ConsumedQty			, ConsumedAmount		, NULL								, 
				MainCurrencyID		, ExchangeRate			, MainCurrencyTotalAllocatedCost	,
				CurrencyID			, Note					, @UserID							, GETDATE() 				
			FROM GenCostsheetAssets
		WHERE CostsheetID = @CopyFromCostsheetID

		---### GenCostsheetAssets ###--- END 

		---### GenCostsheetResource ###--- START

		--DELETE FROM GenCostsheetResourceDetails
		--	WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetResource
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetResourceAllowances
			WHERE CostsheetID = @ID

		DELETE FROM GenCostSheetResourceOverheadCost
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetResource
            (	CompanyID						, CostsheetID							, ReferenceCostheetID			, JobRoleID							, 
				JobRoleRankID					, DescriptionEn							, DescriptionAr					, OnJobCount						, 
				RecruitmentCount				, BuyOutCount							, TotalResourceCount			, ContractDurationFrom				, 
				ContractDurationTo				, NumberOfWifes							, NumberOfChildren				, Nationalities						, 
				EOSType							, SponsorTransfereApplicable			, BasicSalaryAmount				, ReferenceRescourceID				,
				TotalBasicSalaryAmount			, TotalAllowancesAmount					, TotalOverheadAmount			, 
				TotalPackageAmount				, EstimatedHours						, TotalEstimatedHours			, EstimatedDays						, 
				TotalAllocatedCost				, CurrencyID							, ActualDaysInMonth				, TotalAllocatedBasicSalaryAmount	, 
				TotalAllocatedAllowancesAmount	, TotalAllocatedOverheadAmount			, BasicSalaryDailyCost			, AllowancesDailyCost				, 
				OverheadDailyCost				, Note									, CreatedUser					, CreatedDate						, 
				ContractTypeID					, NatureOfWorkID
			)
		SELECT 	@CompanyID						, @ID									, NULL							, JobRoleID							, 
				JobRoleRankID					, DescriptionEn							, DescriptionAr					, OnJobCount						, 
				RecruitmentCount				, BuyOutCount							, TotalResourceCount			, ContractDurationFrom				, 
				ContractDurationTo				, NumberOfWifes							, NumberOfChildren				, Nationalities						, 
				EOSType							, ISNULL(SponsorTransfereApplicable,0)	, BasicSalaryAmount				, ID								,
				TotalBasicSalaryAmount			, TotalAllowancesAmount					, TotalOverheadAmount			, 
				TotalPackageAmount				, EstimatedHours						, TotalEstimatedHours			, EstimatedDays						, 
				TotalAllocatedCost				, CurrencyID							, ActualDaysInMonth				, TotalAllocatedBasicSalaryAmount	, 
				TotalAllocatedAllowancesAmount	, TotalAllocatedOverheadAmount			, BasicSalaryDailyCost			, AllowancesDailyCost				, 
				OverheadDailyCost				, Note									, @UserID						, GETDATE() 						, 
				ContractTypeID					, NatureOfWorkID
			FROM GenCostsheetResource
		WHERE CostsheetID = @CopyFromCostsheetID 
		 
		INSERT INTO GenCostsheetResourceAllowances
			(	CompanyID			, RankID				, AllowanceTypeID			, DescriptionEn			,
				DescriptionAr		, CalculationTypeID		, CalculationTypeAmount		, 
				Amount				, AllocatedAmount		,				
				Note				, CostSheetResourceID	, CostSheetID
			)
		SELECT	@CompanyID			, RankID				, AllowanceTypeID			, RA.DescriptionEn		,
				RA.DescriptionAr	, CalculationTypeID		, CalculationTypeAmount		, 
				Amount				, RA.AllocatedAmount	,		
				RA.Note				, R.ID					, @ID
			FROM GenCostsheetResourceAllowances RA
				INNER JOIN GenCostsheetResource	R	ON RA.CostSheetResourceID = R.ReferenceRescourceID
		WHERE RA.CostSheetID	= @CopyFromCostsheetID
		  AND R.CostsheetID		= @ID

		INSERT INTO GenCostsheetResourceOverheadCost
			(	CompanyID			, RankID				, ExpenseTypeID		, DescriptionEn			, 
				DescriptionAr		, IssuedFor				, MonthlyAmount		,  AllocatedAmount		,
				Notes				, CostSheetResourceID	, CostSheetID
			)
		SELECT	@CompanyID			, RankID				, ExpenseTypeID		, RA.DescriptionEn		,
				RA.DescriptionAr	, IssuedFor				, MonthlyAmount		,  AllocatedAmount		,
				RA.Notes			, R.ID					, @ID
			FROM GenCostsheetResourceOverheadCost RA
				INNER JOIN GenCostsheetResource	R	ON RA.CostSheetResourceID = R.ReferenceRescourceID
		WHERE RA.CostSheetID	= @CopyFromCostsheetID
		  AND R.CostsheetID		= @ID
		
		
		DELETE FROM GenCostsheetResourceAllowancesDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostSheetResourceOverheadCostDetails
			WHERE CostsheetID = @ID

		---### GenCostsheetResource ###--- END

		---### GenCostsheetExpenses ###--- START

		DELETE FROM GenCostsheetExpensesDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetExpenses
			WHERE CostsheetID = @ID
		
		INSERT INTO GenCostsheetExpenses
           (	CompanyID			, CostsheetID				, 
				CostCode			, ExpenseTypeID				, 
				DescriptionEn		, DescriptionAr				, Qty						, Amount				, 
				NetTotal			, CurrencyID				, AllocateCostOnProducts	, RemainingQty			, 
				RemainingAmount		, ConsumedQty				, ConsumedAmount			, ReferenceCostheetID	, 
				MainCurrencyID		, ExchangeRate				, MainCurrencyNetTotal		,
				Note				, CreatedUser				, CreatedDate
			)
		SELECT	@CompanyID			, @ID						, 
				CostCode			, ExpenseTypeID				, 
				DescriptionEn		, DescriptionAr				, Qty						, Amount				, 
				NetTotal			, CurrencyID				, AllocateCostOnProducts	, RemainingQty			, 
				RemainingAmount		, ConsumedQty				, ConsumedAmount			, NULL					, 
				MainCurrencyID		, ExchangeRate				, MainCurrencyNetTotal		,
				Note				, @UserID		, GETDATE()
			FROM GenCostsheetExpenses
		WHERE CostsheetID = @CopyFromCostsheetID
		
		---### GenCostsheetExpenses ###--- END

		---### GenCostsheetSubcontract ###--START

		DELETE FROM GenCostsheetSubcontractDetails
			WHERE CostsheetID = @ID

		DELETE FROM GenCostsheetSubcontract
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetSubcontract
			(	CompanyID			, CostsheetID			, 
				VendID				, 
				DescriptionEn		, DescriptionAr			, Qty					, Amount				, 
				NetTotal			, CurrencyID			, RemainingQty			, 
				RemainingAmount		, ConsumedQty			, ConsumedAmount		, ReferenceCostheetID	, 
				MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal	,
				Note				, CreatedUser			, CreatedDate
			)
		SELECT	@CompanyID			, @ID					, 
				VendID				, 
				DescriptionEn		, DescriptionAr			, Qty					, Amount				, 
				NetTotal			, CurrencyID			, RemainingQty			, 
				RemainingAmount		, ConsumedQty			, ConsumedAmount		, NULL					, 
				MainCurrencyID		, ExchangeRate			, MainCurrencyNetTotal	,
				Note				,  @UserID				, GETDATE() 
			FROM GenCostsheetSubcontract
		WHERE CostsheetID = @CopyFromCostsheetID 
		
		--INSERT INTO GenCostsheetSubcontractServices
		--		(	CompanyID	, CostsheetID	, CostsheetSubcontractID	, 
		--			VendID		, ProductID		, DescriptionEn				, DescriptionAr	, 
		--			Qty			, Amount		, NetTotal
		--		)
		--	SELECT	@CompanyID	, @ID			, CS.ID						, 
		--			SS.VendID	, ProductID		, SS.DescriptionEn			, SS.DescriptionAr	, 
		--			SS.Qty		, SS.Amount		, SS.NetTotal
		--		FROM GenCostsheetSubcontractServices	SS
		--				INNER JOIN GenCostsheetSubcontract	CS ON SS.CostsheetID = CS.ReferenceCostheetID
		--	WHERE CS.CostsheetID		= @ID
		--   AND SS.CostsheetID	= @CopyFromCostsheetID

		---### GenCostsheetSubcontract ###--- START

		DELETE FROM GenCostsheetPlan
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetPlan
            (	CompanyID		, CostsheetID		, TaskTypeID				, ParentTaskID				, 
				PhaseTypeID		, TaskPriorityID	, DependentTaskID			, AssignedToResourceID		, 
				DescriptionEn	, DescriptionAr		, MilestoneTask				, Deliverable				, 
				EstimatedStart	, EstimatedFinish	, EstimatedDays				, 
				CreatedUser		, CreatedDate
			)
		SELECT	@CompanyID		, @ID				, TaskTypeID				, ParentTaskID				, 
				PhaseTypeID		, TaskPriorityID	, DependentTaskID			, AssignedToResourceID		, 
				DescriptionEn	, DescriptionAr		, ISNULL(MilestoneTask,0)	, ISNULL(Deliverable,0)		, 
				EstimatedStart	, EstimatedFinish	, EstimatedDays				, 
				@UserID			, GETDATE() 
			FROM GenCostsheetPlan
		WHERE CostsheetID = @CopyFromCostsheetID 

		---### GenCostsheetSubcontract ###--- END

		---### GenCostSheetRisks ###--- START

		--DELETE FROM GenCostSheetRisksDetails
		--	WHERE CostsheetID = @ID

		DELETE FROM GenCostSheetRisks
			WHERE CostsheetID = @ID

		INSERT INTO GenCostSheetRisks
           (	CompanyID					, CostsheetID				,
				DescriptionEn				, DescriptionAr				, 
				ImpactDescription			, Response					, Propability			, Impact			, 
				RiskRating					, Cost						, RiskTime				, 
				ExpectedMonitoryValueCost	, ExpectedMonitoryValueTime	, ReferenceCostheetID	, 
				CurrencyID					, Note						, CreatedUser			, CreatedDate
			)
		SELECT	@CompanyID					, @ID						,
				DescriptionEn				, DescriptionAr				, 
				ImpactDescription			, Response					, Propability			, Impact			, 
				RiskRating					, Cost						, RiskTime				, 
				ExpectedMonitoryValueCost	, ExpectedMonitoryValueTime	, NULL					, 
				CurrencyID					, Note						, @UserID				, GETDATE()
			FROM GenCostSheetRisks
		WHERE CostsheetID = @CopyFromCostsheetID 

		---### GenCostSheetRisks ###--- END

		---### GenCostsheetCashflow ###--- START

		DELETE FROM GenCostsheetCashflow
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetCashflow
           (	CompanyID	, CostsheetID	, CashflowCategoryID	, YearID		,	
				Jan			, Feb			, March					, April			, 
				May			, Jun			, July					, Aug			, 
				Sep			, Oct			, Nov					, Dec			,
				Total
			)
		SELECT	@CompanyID	, @ID			, CashflowCategoryID	, YearID		,	
				Jan			, Feb			, March					, April			, 
				May			, Jun			, July					, Aug			, 
				Sep			, Oct			, Nov					, Dec			,
				Total
			FROM GenCostsheetCashflow
		WHERE CostsheetID = @CopyFromCostsheetID

		---### GenCostsheetCashflow ###--- END 

		---### GenCostsheetPaymentSchedule ###---START

		DELETE FROM GenCostsheetPaymentSchedule
			WHERE CostsheetID = @ID

		INSERT INTO GenCostsheetPaymentSchedule
            (	CompanyID							, Seq				, DescriptionEn					, DescriptionAr		, 
				DueDate								, Percentage		, ScheduledAmount				, Note				, 
				CostsheetID							, ProjectTaskID		, ScheduledAmountAfterTax		, 
				CurrencyID							, ExchangeRate		, ScheduledMainCurrencyAmount	, 
				ScheduledMainCurrencyAmountAfterTax	, TaxAmount			, MainCurrencyID				, TaxCodeID			, 
				CreatedUser, CreatedDate
			)
		SELECT	@CompanyID							, Seq				, DescriptionEn					, DescriptionAr		, 
				DueDate								, Percentage		, ScheduledAmount				, Note				, 
				@ID									, ProjectTaskID		, ScheduledAmountAfterTax		, 
				CurrencyID							, ExchangeRate		, ScheduledMainCurrencyAmount	, 
				ScheduledMainCurrencyAmountAfterTax	, TaxAmount			, MainCurrencyID				, TaxCodeID			, 
				CreatedUser, CreatedDate
			FROM GenCostsheetPaymentSchedule
		WHERE CostsheetID = @CopyFromCostsheetID

		---### GenCostsheetPaymentSchedule ###--- END

		---### GenCostSheetProductExpenses ###--- START

		DELETE FROM GenCostSheetProductExpenses 
			WHERE CostsheetID = @ID
	
		--DECLARE GenCostsheetProducts CURSOR FOR 
		--SELECT GPO.ID , Gp.ID
		--	FROM GenCostsheets GPN
		--			INNER JOIN GenCostsheetProducts GPO ON GPN.ID			= GPO.CostsheetID
		--			INNER JOIN GenCostsheetProducts GP	ON GPO.ProductID	= GP.ProductID
		--		WHERE GPN.ID = @CopyFromCostsheetID
				
		--OPEN GenCostsheetProducts 

		--FETCH NEXT FROM GenCostsheetProducts INTO @TransID , @NTransID
			
		--WHILE @@FETCH_STATUS = 0 
		--BEGIN
			
		--	INSERT INTO GenCostSheetProductExpenses
		--		(	CostsheetID		, CostCode			, ExpenseTypeID		, DescriptionEn			, 
		--			DescriptionAr	, TotalExtraCost	, CurrencyID		, ProductCostSheetID
		--		)
		--	SELECT	@ID				, CostCode			, ExpenseTypeID		, DescriptionEn			, 
		--			DescriptionAr	, TotalExtraCost	, CurrencyID		, @NTransID
		--		FROM GenCostSheetProductExpenses
		--	WHERE ProductCostSheetID	= @TransID
		--	  AND CostsheetID			= @CopyFromCostsheetID

		--	FETCH NEXT FROM GenCostsheetProducts INTO @TransID , @NTransID

		--END
		--CLOSE GenCostsheetProducts
		--DEALLOCATE GenCostsheetProducts

		---### GenCostSheetProductExpenses ###--- END 

		--DECLARE GenCostsheetProducts CURSOR FOR 
		--SELECT GPO.ID , Gp.ID
		--	FROM GenCostsheets GPN
		--			INNER JOIN GenCostsheetSubcontract GPO ON GPN.ID			= GPO.CostsheetID
		--			INNER JOIN GenCostsheetSubcontract GP	ON GPO.VendID		= GP.VendID
		--		WHERE GPN.ID			= @CopyFromCostsheetID
		--		  AND GP.CostsheetID	= @ID
				
		--OPEN GenCostsheetProducts 

		--FETCH NEXT FROM GenCostsheetProducts INTO @TransID , @NTransID
			
		--WHILE @@FETCH_STATUS = 0 
		--BEGIN
			
		--	INSERT INTO GenCostsheetSubcontractServices
		--		(	CompanyID	, CostsheetID	, CostsheetSubcontractID	, 
		--			VendID		, ProductID		, DescriptionEn				, DescriptionAr	, 
		--			Qty			, Amount		, NetTotal
		--		)
		--	SELECT	CompanyID	, @ID			, @NTransID					, 
		--			VendID		, ProductID		, DescriptionEn				, DescriptionAr	, 
		--			Qty			, Amount		, NetTotal
		--		FROM GenCostsheetSubcontractServices
		--	WHERE CostsheetSubcontractID	= @TransID
		--	  AND CostsheetID				= @CopyFromCostsheetID


		--	FETCH NEXT FROM GenCostsheetProducts INTO @TransID , @NTransID

		--END
		--CLOSE GenCostsheetProducts
		--DEALLOCATE GenCostsheetProducts

		---### GenCostSheetProductExpenses ###--- END 

		---### GenCostsheetResource Fetch Trans ###--- START

		--DECLARE GenCostsheetResource CURSOR FOR 
		--SELECT ID 
		--	FROM GenCostsheetResource 
		--		WHERE CostsheetID	= @CopyFromCostsheetID
		--		-- AND CostsheetID	= @ID 
				
		--OPEN GenCostsheetResource 

		--FETCH NEXT FROM GenCostsheetResource INTO @Resource 
			
		--WHILE @@FETCH_STATUS = 0 
		--BEGIN
			
			--DECLARE GenCostsheetResource CURSOR FOR 
			--SELECT ID 
			--	FROM GenCostsheetResource 
			--		WHERE CostsheetID = @ID
				
			--OPEN GenCostsheetResource 

			--FETCH NEXT FROM GenCostsheetResource INTO @TransID 
			
			--WHILE @@FETCH_STATUS = 0 
			--BEGIN

			----EXECUTE GenCostsheetsResource_Fetch NULL , @TransID , @CompanyID , @UserID , @LanguageID
			
			--	FETCH NEXT FROM GenCostsheetResource INTO @TransID 

			--END
			--CLOSE GenCostsheetResource
			--DEALLOCATE GenCostsheetResource


		--	FETCH NEXT FROM GenCostsheetResource INTO @Resource 

		--END
		--CLOSE GenCostsheetResource
		--DEALLOCATE GenCostsheetResource

		--### GenCostsheetResource Fetch Trans ###--- END

	--	EXECUTE GenCostsheets_Create NULL , @ID , @CompanyID,@UserID , @LanguageID

	END

END




-- SQL_STORED_PROCEDURE GenCostsheets_Create

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Code									VARCHAR(50)			DECLARE	@CostsheetStatusID					VARCHAR(50)
	DECLARE @ProductID								INT					DECLARE @CopyFromCostsheetID				INT
	DECLARE @ParentCostsheetID						INT					DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr							VARCHAR(250)		DECLARE @WBSCode							VARCHAR(50)
	DECLARE @PreviousParentID						INT					DECLARE @CodeNumber							INT
	DECLARE @WBSCodePrevious						VARCHAR(50)			DECLARE @WBSCode_Parent						VARCHAR(50)
	DECLARE @TempCode								VARCHAR(50)
	DECLARE @Qty									INT					DECLARE @Amount								DECIMAL(18,6)
	DECLARE @EstimatedStartDate						DATE				DECLARE @EstimatedEndDate					DATE

	DECLARE	@TotalProductCost						DECIMAL(18,6)		DECLARE @TotalAssetsCost					DECIMAL(18,6)
	DECLARE	@TotalResourceCost						DECIMAL(18, 6)		DECLARE	@TotalSubcontractCost				DECIMAL(18,6)		
	DECLARE	@TotalExpensesCost						DECIMAL(18,6)		DECLARE	@MainCurrencyTotalCosts				DECIMAL(18,6)		
	DECLARE @EstimatedDays							DECIMAL(18,6)		DECLARE @UnitCost							DECIMAL(18,6)	
	DECLARE @DepreciationCost						DECIMAL(18,6)		DECLARE	@TotalCosts							DECIMAL(18,6)
	DECLARE @SowNetTotalSales						DECIMAL(18,6)		DECLARE @SalesMarginAmount					DECIMAL(18,6)
	DECLARE @MarkupPercentage						DECIMAL(18,6)		DECLARE @MarginPercentage					DECIMAL(18,6)
	DECLARE @MainCurrencySowTotalSales				DECIMAL(18,6)		DECLARE @NetTotalCost						DECIMAL(18,6)
	DECLARE	@CurrencyID								VARCHAR(4)			DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE	@MainCurrencyID							VARCHAR(4)			
	
	DECLARE @CRMAccountID							INT					DECLARE @CustID								INT
	DECLARE @RelatedProjectID						INT
	DECLARE @Percentage								DECIMAL(18,6)		DECLARE @ScheduledAmount					DECIMAL(18,6)
	DECLARE	@TotalFACost							DECIMAL(18,6)		DECLARE @Usage								DECIMAL(18,6)		
	DECLARE @TotalRisks								DECIMAL(18,6)
	DECLARE @Propability							DECIMAL(18,6)		DECLARE @EstimatedHours						DECIMAL(18,6)

	DECLARE @Cost									DECIMAL(18,6)		DECLARE @RiskRating							DECIMAL(18,6)
	DECLARE @Impact									DECIMAL(18,6)		DECLARE @ExpectedMonitoryValueTime			DECIMAL(18,6)
	DECLARE @RiskTime								DECIMAL(18,6)		DECLARE @DiscountAmount						DECIMAL(18,6)
	DECLARE @productCost							DECIMAL(18,6)		DECLARE @ExtraCost							DECIMAL(18,6)	
	DECLARE @OnJobCount								INT					DECLARE @RecruitmentCount					INT
	DECLARE @BuyOutCount							INT					DECLARE @TotalResourceCount					INT
	DECLARE @BasicSalaryAmount						DECIMAL(18,6)		DECLARE @TotalAllowancesAmount				DECIMAL(18,6)
	DECLARE @TotalPackageAmount						DECIMAL(18,6)		DECLARE @TotalOverheadAmount				DECIMAL(18,6)
	DECLARE @RiskAvg								DECIMAL(18,6)		DECLARE @GeneralandAdminExpense				DECIMAL(18,6)
	DECLARE @TotalCostAfterGandA					DECIMAL(18,6)		DECLARE @GeneralandAdminExpenseCost			DECIMAL(18,6)

	DECLARE @RiskManagementReservePercentage		DECIMAL(18,6)		DECLARE @TotalCostRiskManagementReserve		DECIMAL(18,6)
	DECLARE @TotalCostAfterRiskManagementReserve	DECIMAL(18,6)		DECLARE @TotalGrossProfitAmountPercentage	DECIMAL(18,6)
	DECLARE @TotalGrossProfitAmount					DECIMAL(18,6)		
	DECLARE @BUOverheadPercentage					DECIMAL(18,6)		DECLARE @BUOverheadCost						DECIMAL(18,6)
	DECLARE @TotalCostAfterOverheadCost				DECIMAL(18,6)		DECLARE @TotalProfitAmount					DECIMAL(18,6)
	DECLARE @TotalProfitPercentage					DECIMAL(18,6)		
	DECLARE @TotalProfitAmountAfterGAndA			DECIMAL(18,6)		DECLARE @TotalProfitPercentageAfterGAndA	DECIMAL(18,6)

	DECLARE @TransCount								INT					DECLARE @CountRisks							INT
	DECLARE	@TransID								INT					DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@CostsheetStatusID				= CostsheetStatusID					, 
			@ParentCostsheetID				= ParentID							, @PreviousParentID			= PreviousParentID						, 
			@CodeNumber						= CodeNumber						,
			@Code							= Code								, @WBSCodePrevious			= WBSCode								,
			@CopyFromCostsheetID			= CopyFromCostsheetID				,
			@MarkupPercentage				= MarkupPercentage					, @GeneralandAdminExpense	= ISNULL(GeneralandAdminExpense,0)		,
			@CurrencyID						= CurrencyID						, 
			@EstimatedStartDate				= EstimatedStartDate				, @EstimatedEndDate			= EstimatedEndDate						,
			@CRMAccountID					= AccountID							, @CustID					= CustID								,
			@RiskManagementReservePercentage = RiskManagementReservePercentage	, @BUOverheadPercentage		= BUOverheadPercentage					
		FROM GenCostsheets	
	WHERE ID = @ID
	
	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	SET @WBSCode_Parent = NULL

	SELECT @WBSCode_Parent = WBSCode
		FROM GenCostsheets 
	WHERE ID = @ParentCostsheetID

	IF @CostsheetStatusID IN( 'Created' ,'Approved')
	BEGIN
		----------   VALIDATION (1) : Check if the parent is the same ID ----------  
		IF @ID = @ParentCostsheetID
		BEGIN
			SET @ErrorMessage = '{0} : Parent ID is same as of Cost sheet ID $ lbl1 $ ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		----------  VALIDATION (2) :  ----------  
		SET @TransCount = 0
	
		SELECT @TransCount = COUNT(ID)
			FROM GenCostsheets
		WHERE WBSCode	LIKE @WBSCodePrevious + '%'
		  AND ID		= @ParentCostsheetID
	
		IF @TransCount > 0
		BEGIN
			SET @ErrorMessage = @Code + ' - ' + ' Error'
			
			IF @LanguageID = 2
				SET @ErrorMessage = @Code + ' - ' + ' Error'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		
		IF @ParentCostsheetID IS NULL
		BEGIN

			IF @CodeNumber IS NULL OR ISNULL(@PreviousParentID, -1) <> ISNULL(@ParentCostsheetID, -1)
			BEGIN
				SELECT @CodeNumber = MAX(ISNULL(CodeNumber, 0))
					FROM GenCostsheets
				WHERE ParentID	IS NULL
				  AND ID		<> @ID

				SET @CodeNumber = @CodeNumber + 1

				SET @Code		= CONVERT(VARCHAR(10), @CodeNumber)
			END

			ELSE IF @Code IS NULL
			BEGIN
				SET @Code = CONVERT(VARCHAR(10), @CodeNumber)
			END

			SET @WBSCode = ISNULL(@Code ,'') + '.'

			UPDATE GenCostsheets
				SET WBSCode				= @WBSCode				,
					Code				= @Code					,
					CodeNumber			= @CodeNumber			,
					PreviousParentID	= @ParentCostsheetID
			WHERE ID = @ID

		END
		ELSE
		BEGIN

			IF @CodeNumber IS NULL OR ISNULL(@PreviousParentID, -1) <> ISNULL(@ParentCostsheetID, -1)
			BEGIN
				
				SELECT @CodeNumber = MAX(ISNULL(CodeNumber, 0))
					FROM GenCostsheets
				WHERE ParentID	= @ParentCostsheetID
				  AND ID		<> @ID
				  
				SET @CodeNumber = ISNULL(@CodeNumber, 0) + 1

				SET @Code		= CONVERT(VARCHAR(10), @CodeNumber)

			END

			ELSE IF @Code IS NULL
			BEGIN
				SET @Code = CONVERT(VARCHAR(10), @CodeNumber)
			END

			SET @WBSCode = ISNULL(@WBSCode_Parent, '') + ISNULL(@Code ,'') + '.'

			UPDATE GenCostsheets
				SET WBSCode				= @WBSCode				,
					Code				= @Code					,
					CodeNumber			= @CodeNumber			,
					PreviousParentID	= @ParentCostsheetID
			WHERE ID = @ID
		END

		----------  VALIDATION (3) : NOT SUPPORTED SYMBOL ----------  
		IF @Code LIKE '%-%'
		BEGIN
		
			SET @ErrorMessage = 'The code should not contain "-" '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرمز غير مسموح به يحتوي على "-" '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		------------  VALIDATION (4) : Check The Code  ----------  when the code was manually entered
		--SET @TransCount = 0
	
		--SELECT @TransCount = COUNT(ID)
		--	FROM GenCostsheets
		--WHERE Code			= @Code 
		--  AND ParentID		= ISNULL(@ParentCostsheetID , 0 )
		--  AND ID			<> @ID
	
		--IF @TransCount > 0
		--BEGIN
		--	SET @ErrorMessage = @Code + ' - ' + ' Error - 2'
			
		--	IF @LanguageID = 2
		--		SET @ErrorMessage = @Code + ' - ' + ' Error - 2'

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN
		--END

		--SET @TransCount = 0

		--SELECT @TransCount = COUNT(ID) 
		--	FROM GenCostsheets
		--WHERE Code		= @Code
		--  AND ID			<> @ID
		--  AND ParentID	=  @ParentCostsheetID

		--IF ISNULL(@TransCount,0) > 0
		--BEGIN
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = @Code + ' - ' + 'This Code Is Already Used In Cost sheets'
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = @Code + ' - ' + 'هذا الكود مستخدم بالفعل فى أوراق التكاليف -- LedgerTable'

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN
		--END

		----------  VALIDATION (5) : CHECK the Account or Customer one of them is defined  ----------    
		IF @CustID IS NOT NULL AND @CRMAccountID IS NOT NULL
		BEGIN
			SET @ErrorMessage = 'You Should Choose Customer or Account '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يجب اختيار عميل او حساب معين وليس كلاهما'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		ELSE IF @CustID IS NULL AND @CRMAccountID IS NULL
		BEGIN
			SET @ErrorMessage = 'You Should Choose Customer Or Account Not Both'
			
			IF @LanguageID = 2
				SET @ErrorMessage =  'يجب اختيار عميل او حساب معين وليس كلاهما'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		----------  VALIDATION (6) : CHECK the Esimated End Date is defined  ----------
		IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
		BEGIN
			SET @ErrorMessage = 'Pleas Enter Estimated Start Date and Estimated End Date ' 
										
			IF @LanguageID = 2
				SET @ErrorMessage = 'يجب اختيار الوقت المقدر للانتهاء ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END

		----------  VALIDATION (7) : Check the Selected period is not conflict with parent cost sheet - if exist-  ----------
		IF @ParentCostsheetID IS NOT NULL 
		BEGIN 	
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM GenCostsheets
			WHERE ID										= @ParentCostsheetID
				AND ( CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
					OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

			IF ISNULL(@TransCount, 0) > 0
			BEGIN
				SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
										+ CONVERT(VARCHAR(10), @ID)
				IF @LanguageID = 2
					SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
											+ CONVERT(VARCHAR(10), @ID)
				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END
		END 

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenCostsheets
		WHERE ParentID									= @ParentCostsheetID
			AND ( CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
				OR CONVERT(DATE, @EstimatedEndDate)		BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))
		  AND ID										<> @ID
		--IF ISNULL(@TransCount, 0) > 0
		--BEGIN
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Another Parent Costsheet  :  ' 
		--								+ CONVERT(VARCHAR(10), @ID)
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Another Parent Costsheet  :  ' 
		--								+ CONVERT(VARCHAR(10), @ID)

		--	RAISERROR( @ErrorMessage , 18 , 1 )
		--	RETURN
		--END


		--------- VALIDATION (8) :  CHECK CURRENCY  ---------- 
		BEGIN
			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
			IF @CurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Currency is not defined ' 
				IF @LanguageID = 2
				 SET @ErrorMessage = ' لا توجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		
			IF @MainCurrencyID IS NULL
			BEGIN
				SET @ErrorMessage = ' Main currency is not defined ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , GETDATE())
			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
				SET @ErrorMessage = ' Exchange rate is not defined or equal zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		END
		
		UPDATE GenCostsheets
			SET CurrencyID		= @CurrencyID		,
			--MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate
		WHERE ID = @ID

		--------- SETP (1) :  Cost sheet Products  ----------
		DECLARE GenCostsheetProducts CURSOR FOR
		SELECT ID , Qty , Amount, ExtraCost
			FROM GenCostsheetProducts
				WHERE CostsheetID = @ID
				
		OPEN GenCostsheetProducts
		FETCH NEXT FROM GenCostsheetProducts INTO @TransID , @Qty , @Amount , @ExtraCost
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			EXECUTE GenCostsheetProducts_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID
					
			FETCH NEXT FROM GenCostsheetProducts INTO @TransID , @Qty , @Amount , @ExtraCost
		END
		CLOSE GenCostsheetProducts
		DEALLOCATE GenCostsheetProducts
	
		
		--------- SETP (2) :  Cost sheet Assets  ---------- 
		DECLARE GenCostsheetAssets CURSOR FOR 
		SELECT  ID , Qty, UnitCost, TotalCost, EstimatedHours, Usage, DepreciationCost
			FROM   GenCostsheetAssets
		WHERE CostsheetID = @ID
				
		OPEN GenCostsheetAssets 
		FETCH NEXT FROM GenCostsheetAssets INTO @TransID , @Qty, @UnitCost, @TotalFACost, @EstimatedHours, @Usage, @DepreciationCost
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			EXECUTE GenCostsheetAssets_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM GenCostsheetAssets INTO @TransID , @Qty, @UnitCost, @TotalFACost, @EstimatedHours, @Usage, @DepreciationCost
		END
		CLOSE GenCostsheetAssets
		DEALLOCATE GenCostsheetAssets
		

		--------- SETP (3) :  Cost sheet Subcontract  ---------- 
		DECLARE GenCostsheetSubcontract CURSOR FOR 
		SELECT ID , Qty , Amount
			FROM GenCostsheetSubcontract
				WHERE CostsheetID = @ID
				
		OPEN GenCostsheetSubcontract 
		FETCH NEXT FROM GenCostsheetSubcontract INTO @TransID , @Qty , @Amount
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
				--UPDATE GenCostsheetSubcontract
				--	SET NetTotal = ISNULL(@Qty,0) * ISNULL(@Amount,0)
				--WHERE ID = @TransID
				EXECUTE GenCostsheetSubcontract_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 

			FETCH NEXT FROM GenCostsheetSubcontract INTO @TransID , @Qty , @Amount
		END
		CLOSE GenCostsheetSubcontract
		DEALLOCATE GenCostsheetSubcontract
	
		
		--------- SETP (4) :  Cost Sheet Expenses  ---------- 
		DECLARE GenCostsheetExpenses CURSOR FOR 
		SELECT ID , Qty , Amount
			FROM GenCostsheetExpenses
		WHERE CostsheetID = @ID
						
		OPEN GenCostsheetExpenses 

		FETCH NEXT FROM GenCostsheetExpenses INTO @TransID , @Qty , @Amount
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
				EXECUTE GenCostsheetExpenses_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 

			FETCH NEXT FROM GenCostsheetExpenses INTO @TransID , @Qty , @Amount
		END
		CLOSE GenCostsheetExpenses
		DEALLOCATE GenCostsheetExpenses

		
		--------- SETP (5) :  Cost Sheet Risks  ---------- 
		DECLARE GenCostsheetRisks CURSOR FOR 
		SELECT ID 
			FROM GenCostsheetRisks
				WHERE CostsheetID = @ID
				
		OPEN GenCostsheetRisks 

		FETCH NEXT FROM GenCostsheetRisks INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
				--UPDATE GenCostsheetRisks
				--	SET ExpectedMonitoryValueCost = ( CAST(ISNull( @Propability , 0) AS DECIMAL(18,0)) * ISNull( @Cost , 0)) /100 ,
				--		RiskTime				  = ( CAST(ISNull( @Propability , 0) AS DECIMAL(18,0)) * ISNull( @RiskTime , 0)) /100 ,
				--		Impact					  = ( CAST(ISNull( @Propability , 0) AS DECIMAL(18,0)) * ISNull( @Impact , 0) )/100
				--WHERE ID = @TransID

				EXECUTE GenCostsheetRisks_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
					
			FETCH NEXT FROM GenCostsheetRisks INTO @TransID 
		END
		CLOSE GenCostsheetRisks
		DEALLOCATE GenCostsheetRisks
		
		--------- SETP (6) :  Cost Sheet Product Groups  ---------- 
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenCostsheetProductGroups
		WHERE CostsheetID = @ID

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			INSERT INTO GenCostsheetProductGroups
				(	CompanyID			, DescriptionEn		, DescriptionAr	,
					ProductgroupID		, MarkupPercentage	, CostsheetID	,
					CreatedUser			, CreatedDate
				 )
			SELECT	@CompanyID			, DescriptionEn		, DescriptionAr	,
					ID					, MarkupPercentage	, @ID			,
					@UserID				, GETDATE()
				FROM InvProductGroups

		END

		--------- SETP (6) :  Cost Sheet BOQ  ----------
		DECLARE GenCostsheetBOQ CURSOR FOR 
		SELECT ID
			FROM GenCostsheetBOQ
		WHERE CostsheetID = @ID
				
		OPEN GenCostsheetBOQ 
		FETCH NEXT FROM GenCostsheetBOQ INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			EXECUTE	GenCostsheetBOQ_Create 	NULL  , @TransID , @CompanyID  , @UserID  , @LanguageID 
					
			FETCH NEXT FROM GenCostsheetBOQ INTO @TransID 
		END
		CLOSE GenCostsheetBOQ
		DEALLOCATE GenCostsheetBOQ
		
		
		--------- SETP (7) :  Cost Sheet Payment Schedule  ----------
		DECLARE GenCostsheetPaymentSchedule CURSOR FOR 
		SELECT ID
			FROM GenCostsheetPaymentSchedule
				WHERE CostsheetID = @ID
				
		OPEN GenCostsheetPaymentSchedule 
		FETCH NEXT FROM GenCostsheetPaymentSchedule INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			EXECUTE	GenCostsheetPaymentSchedule_Create 	NULL  , @TransID , @CompanyID  , @UserID  , @LanguageID 
					
			FETCH NEXT FROM GenCostsheetPaymentSchedule INTO @TransID 
		END
		CLOSE GenCostsheetPaymentSchedule
		DEALLOCATE GenCostsheetPaymentSchedule
		

		--------- SETP (8) :  CALCULATION   ----------
		SET @TotalAssetsCost = 0 

		SELECT @TotalAssetsCost = ISNULL(SUM(MainCurrencyTotalAllocatedCost) ,0)
			FROM GenCostsheetAssets
		WHERE CostsheetID = @ID 

		SET @TotalExpensesCost = 0 

		SELECT @TotalExpensesCost	= ISNULL(SUM(MainCurrencyNetTotal) ,0)
			FROM GenCostsheetExpenses
		WHERE CostsheetID = @ID 
		  AND ISNULL(AllocateCostOnProducts,0) = 0

		SET @TotalProductCost = 0 

		SELECT @TotalProductCost = ISNULL(SUM(MainCurrencyNetTotal) ,0) 
			FROM GenCostsheetProducts
		WHERE CostsheetID = @ID 

		SET @TotalResourceCost = 0 

		SELECT @TotalResourceCost = ISNULL(SUM(TotalAllocatedCost) ,0) 
			FROM GenCostsheetResource
		WHERE CostsheetID = @ID 

		SET @TotalSubcontractCost = 0

		SELECT @TotalSubcontractCost = ISNULL(SUM(MainCurrencyNetTotal ) ,0) 
			FROM GenCostsheetSubcontract
		WHERE CostsheetID = @ID 

		SET @TotalRisks = 0

		SELECT @TotalRisks = ISNULL (SUM(ExpectedMonitoryValueCost), 0)
			FROM GenCostsheetRisks
		WHERE CostsheetID = @ID

		SET @EstimatedDays = 0

		SET @EstimatedDays	= DATEDIFF(DAY,@EstimatedStartDate,@EstimatedEndDate)

		--SELECT @EstimatedDays = ISNULL (SUM(EstimatedDays), 0)
		--	FROM GenCostsheetPlan
		--WHERE CostsheetID = @ID

		SET @NetTotalCost = 0 

		SELECT @NetTotalCost = ISNULL (SUM(NetTotalCost), 0)
			FROM GenCostsheetBOQ
		WHERE CostsheetID = @ID

		SET @SowNetTotalSales = 0 
		
		SELECT @SowNetTotalSales	= ISNULL (SUM(MainCurrencyNetTotalSalesAfterDiscount), 0)--	,
			--	@MarginPercentage	= ISNULL (SUM( MarginPercentage), 0)	
			FROM GenCostsheetBOQ
		WHERE CostsheetID = @ID

		SET @SalesMarginAmount = 0 

		SELECT @SalesMarginAmount = ISNULL (SUM(SalesMarginAmount), 0)
			FROM GenCostsheetBOQ
		WHERE CostsheetID = @ID

		SET @RiskRating = 0 
		SET @CountRisks = 0 
		SET @RiskAvg	= 0 

		SELECT	@RiskRating	= SUM(ISNULL(RiskRating,0)	) ,
				@CountRisks	= COUNT(ID)			
			FROM GenCostSheetRisks
		WHERE CostsheetID = @ID
		
		IF @CountRisks > 0
			SET @RiskAvg = ISNULL(@RiskRating,0) / ISNULL(@CountRisks,0) 

		SET @TotalCosts				= 0
		SET @MainCurrencyTotalCosts = 0

		SET @TotalAssetsCost		= DBO.Currency_GetRoundedValue(@TotalAssetsCost		, @CurrencyID, -1)
		SET @TotalExpensesCost		= DBO.Currency_GetRoundedValue(@TotalExpensesCost	, @CurrencyID, -1)
		SET @TotalProductCost		= DBO.Currency_GetRoundedValue(@TotalProductCost	, @CurrencyID, -1)
		SET @TotalResourceCost		= DBO.Currency_GetRoundedValue(@TotalResourceCost	, @CurrencyID, -1)
		SET @TotalSubcontractCost	= DBO.Currency_GetRoundedValue(@TotalSubcontractCost, @CurrencyID, -1)
		SET @TotalRisks				= DBO.Currency_GetRoundedValue(@TotalRisks			, @CurrencyID, -1)
		SET @SowNetTotalSales		= DBO.Currency_GetRoundedValue(@SowNetTotalSales	, @CurrencyID, -1)
		SET @NetTotalCost			= DBO.Currency_GetRoundedValue(@NetTotalCost		, @CurrencyID, -1)
		
		
		--IF ISNULL(@MarkupPercentage, 0) > 0
		--	SET @MarkupAmount = (@MarkupPercentage / 100) * @TotalProductCost

		IF @SowNetTotalSales > 0
			SET @MarginPercentage					= (ISNULL(@SowNetTotalSales,0) - ISNULL(@NetTotalCost,0) ) / ISNULL(@SowNetTotalSales,0) * 100

			--ADDED BY ALI--
		SET @TotalCosts								= @TotalAssetsCost + @TotalExpensesCost + @TotalProductCost + @TotalResourceCost 
															+ @TotalSubcontractCost + @TotalRisks

		SET @RiskManagementReservePercentage			= (@RiskManagementReservePercentage/100)
		SET @TotalCostRiskManagementReserve			= (@TotalCosts * @RiskManagementReservePercentage)

		SET @TotalCostAfterRiskManagementReserve	= @TotalCosts + @TotalCostRiskManagementReserve
		SET @TotalGrossProfitAmount					= @SowNetTotalSales - @TotalCostAfterRiskManagementReserve

		IF @SowNetTotalSales > 0
			SET @TotalGrossProfitAmountPercentage	= @TotalGrossProfitAmount / @SowNetTotalSales

		SET @BUOverheadPercentage					= @BUOverheadPercentage/100
		SET @BUOverheadCost							= @BUOverheadPercentage	* @SowNetTotalSales

		SET @TotalCostAfterOverheadCost				= @TotalCostAfterRiskManagementReserve + @BUOverheadCost
		SET @TotalProfitAmount						= @SowNetTotalSales - @TotalCostAfterOverheadCost

		IF @SowNetTotalSales > 0
			SET @TotalProfitPercentage				= @TotalProfitAmount / @SowNetTotalSales

		SET @TotalProfitAmountAfterGAndA			= @SowNetTotalSales - @TotalCostAfterGandA

		SET @GeneralandAdminExpenseCost				= 0

		IF @GeneralandAdminExpense > 0
			SET @GeneralandAdminExpenseCost			=  ((@GeneralandAdminExpense / 100) * @SowNetTotalSales ) 
			--SET @GeneralandAdminExpenseCost		=  ((@GeneralandAdminExpense / 100) * @TotalCosts ) 

		SET @TotalCostAfterGandA					= 0
		--SET @TotalCostAfterGandA					= @GeneralandAdminExpenseCost + @TotalCosts
		SET @TotalCostAfterGandA					= @GeneralandAdminExpenseCost + @TotalCostAfterOverheadCost

		--ALI-
		SET @TotalProfitAmountAfterGAndA			= @SowNetTotalSales - @TotalCostAfterGandA
		IF @SowNetTotalSales > 0
			SET @TotalProfitPercentageAfterGAndA	= @TotalProfitAmountAfterGAndA / @SowNetTotalSales

		--SET @MarkupPercentage						= 0
		----SET @MarkupPercentage					= ((@TotalCostAfterGandA - @SowNetTotalSales ) / @SowNetTotalSales ) * 100
		--IF @TotalCostAfterGandA > 0
		--	SET @MarkupPercentage					= ((@SowNetTotalSales - @TotalCostAfterGandA  ) / @TotalCostAfterGandA ) * 100

		SET @TotalCosts								= DBO.Currency_GetRoundedValue(@TotalCosts, @CurrencyID, -1)
		
		SET @MainCurrencyTotalCosts					= @TotalCosts * @ExchangeRate
		SET @MainCurrencySowTotalSales				= @SowNetTotalSales * @ExchangeRate
		
		SET @MainCurrencyTotalCosts					= DBO.Currency_GetRoundedValue(@MainCurrencyTotalCosts, @MainCurrencyID, -1)
		SET @MainCurrencySowTotalSales				= DBO.Currency_GetRoundedValue(@MainCurrencySowTotalSales, @MainCurrencyID, -1)
		------------------------
		
		UPDATE GenCostsheets
			SET TotalAssetCost										= @TotalAssetsCost									,
				TotalExpenseCost									= @TotalExpensesCost								,
				TotalProductCost									= @TotalProductCost									,
				TotalResourceCost									= @TotalResourceCost								,
				TotalSubcontractCost								= @TotalSubcontractCost								, 
				TotalSalesPrice										= @SowNetTotalSales									,
				MainCurrencyTotalSalesPrice							= @MainCurrencySowTotalSales						,
				SalesMarginAmount									= @SalesMarginAmount								,
				MarginPercentage									= @MarginPercentage									,
				TotalCosts											= @TotalCosts										,
				TotalCostRiskManagementReserve						= @TotalCostRiskManagementReserve					,
				TotalCostAfterRiskManagementReserve					= @TotalCostAfterRiskManagementReserve				,
				TotalGrossProfitAmount								= @TotalGrossProfitAmount							,
				TotalGrossProfitAmountPercentage					= @TotalGrossProfitAmountPercentage	* 100			,
				BUOverheadCost										= @BUOverheadCost									,
				TotalCostAfterOverheadCost							= @TotalCostAfterOverheadCost						,
				TotalProfitAmount									= @TotalProfitAmount								,
				TotalProfitPercentage								= @TotalProfitPercentage		* 100				,
				MainCurrencyTotalCosts								= @MainCurrencyTotalCosts							,
				EstimatedDeliveryDays								= @EstimatedDays									,
				TotalRisks											= @TotalRisks										,
				RiskPercentage										= @RiskAvg											,
				GeneralandAdminExpenseCost							= @GeneralandAdminExpenseCost						,
				TotalCostAfterGandA									= @TotalCostAfterGandA								,
				TotalProfitAmountAfterGeneralAndAdministration		= @TotalProfitAmountAfterGAndA						,
				TotalProfitPercentageAfterGeneralAndAdministration	= @TotalProfitPercentageAfterGAndA	*100			,
				MarkupPercentage									= @MarkupPercentage
		WHERE ID = @ID

	END
	
END


-- SQL_STORED_PROCEDURE GenCostsheets_CreateRFQ

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_CreateRFQ] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CostsheetStatusID				VARCHAR(50)			DECLARE @CustID							INT
	DECLARE @CopyFromCostsheetID			INT
	DECLARE @SiteID							INT					DECLARE @StoreID						INT
	DECLARE @SalesDivisionID				INT					DECLARE @AllocationTypeID				VARCHAR(250)
	
	DECLARE @Qty							INT					DECLARE @Amount								DECIMAL(18,6)

	DECLARE	@TotalSalesPrice				DECIMAL(18,6)		DECLARE	@MarkupPercentage				DECIMAL(18,6)
	DECLARE	@MainCurrencyTotalSalesPrice	DECIMAL(18,6)		DECLARE	@MainCurrencyTotalCosts			DECIMAL(18,6)
	DECLARE	@MarginPercentage				DECIMAL(18,6)		DECLARE	@SalesMarginAmount				DECIMAL(18,6)
	DECLARE	@TotalCosts						DECIMAL(18,6)

	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE	@MainCurrencyID					VARCHAR(4)			
	
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @Note							VARCHAR(500)

	DECLARE @PurchRFQDate					DATE				DECLARE @PurchRFQID						INT
	DECLARE @PurchRFQCode					VARCHAR(50)			DECLARE @PurchRFQSeqID					INT
	DECLARE @PurchRFQStatusID				VARCHAR(50)
	
	DECLARE @TransCount						INT

	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@CopyFromCostsheetID			= CopyFromCostsheetID			, @CustID					= CustID					, 
			@SiteID							= SiteID						, @StoreID					= StoreID					, 
			@SalesDivisionID				= SalesDivisionID				, @CostsheetStatusID		= CostsheetStatusID			, 
			@AllocationTypeID				= AllocationTypeID				, @MarkupPercentage			= MarkupPercentage			, 
			@MarginPercentage				= MarginPercentage				, @SalesMarginAmount		= SalesMarginAmount			, 
			@TotalSalesPrice				= TotalSalesPrice				, @MainCurrencyTotalCosts	= MainCurrencyTotalCosts	, 
			@MainCurrencyTotalSalesPrice	= MainCurrencyTotalSalesPrice	, 
			@CurrencyID						= CurrencyID					, @MainCurrencyID			= MainCurrencyID			,			 
			@ExchangeRate					= ExchangeRate					, 
			@Note							= Note							, @TotalCosts	= TotalCosts
		FROM GenCostsheets
	WHERE ID = @ID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN
		
		SELECT @PurchRFQSeqID = PurchRFQSeqID
			FROM PurchaseParameter
		WHERE ID = 1

		IF @PurchRFQSeqID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Purchase RFQ ID Sequence Not Defined In Purchuse Parameter '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'تسلسل رقم طلب عرض الشراء غير معرف فى متغيرات الشراء'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		SET @PurchRFQDate		= GETDATE()
		SET @PurchRFQStatusID	= 'Created'

		EXECUTE SysSequences_GenerateSequence	@PurchRFQSeqID			, @CompanyID			, 
												@PurchRFQDate			, @PurchRFQCode OUTPUT	, 
												@ErrorMessage OUTPUT	, 1

		IF @ErrorMessage <> 'OK'
		BEGIN
			RAISERROR(@ErrorMessage , 18 , 1)

			RETURN
		END

		SET @Note			= ISNULL(@Note, ' ') + ' Created From Cost Sheet. ' 
		SET @DescriptionEn	= @Note
		SET @DescriptionAr	= ' Created From Cost Sheet' 
		
		INSERT INTO PurchaseRFQ
            (	CompanyID		, Code						, DescriptionEn		, DescriptionAr, 
				PurchRFQDate	, PurchRFQStatusID			, SiteID			, StoreID, 
				DelivaryAddress	, SalesQuotationID			, SalesOrderID		, ProjectID, 
				ProjectMRPID	, MaterialRequisitionID		, DelivaryPeriod	, DelivaryPeriodValue, 
				TargetReplyDate	, CostsheetID				 , CreatedUser				, CreatedDate		, 
				PostedUser		, PostedDate				, Note
			)
		VALUES       
			(	@CompanyID		, @PurchRFQCode				, @DescriptionEn	, @DescriptionAr	,
				@PurchRFQDate	, @PurchRFQStatusID			, @SiteID			, @StoreID			,
				NULL			, NULL						, NULL				, NULL				,
				NULL			, NULL						, NULL				, 0					,
				NULL			, @ID						, @UserID			, GETDATE()			, 
				NULL			, NULL						, @Note				
			)

		SET @PurchRFQID = SCOPE_IDENTITY()

		INSERT INTO PurchaseRFQTrans
             (	CompanyID		, PurchRFQID	, ProductID			, 
				DescriptionEn	, DescriptionAr	, Qty				, UOMID						, 
				SiteID			, StoreID		, LocationID		, RackID					, 
				ShelfID			, BinID			, DelivaryAddress	, SalesQuotationTransID		, 
				Note
			)
		SELECT  CompanyID		, @PurchRFQID	, ProductID			, 
				DescriptionEn	, DescriptionAr	, Qty				, UOMID						, 
				@SiteID			, @StoreID		, NULL				, NULL						, 
				NULL			, NULL			, NULL				, NULL						,
				Note		             
			FROM GenCostsheetProducts
		WHERE CostsheetID				= @ID
		  AND ISNULL(SelectForRFQ,0)	= 1
	END
	
END




-- SQL_STORED_PROCEDURE GenCostsheets_FinalApprove


-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
 CREATE PROCEDURE[dbo].[GenCostsheets_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
				
	DECLARE	@CostsheetStatusID				VARCHAR(50)			DECLARE @ParentCostsheetID				INT		
	DECLARE @EstimatedStartDate				DATE				DECLARE @EstimatedEndDate				DATE
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn					VARCHAR(250)

	DECLARE	@ErrorMessage					VARCHAR(250)
	DECLARE	@ConvertTo						VARCHAR(50)
	DECLARE @ProjectTypeID					VARCHAR(50)			DECLARE @ProjectPortfolioID			VARCHAR(50)

	SELECT	@CostsheetStatusID		= CostsheetStatusID		, 
			@ParentCostsheetID		= ParentID				,
			@EstimatedStartDate		= EstimatedStartDate	, 
			@EstimatedEndDate		= EstimatedEndDate		, 
			@ConvertTo				= ConvertTo				,
			@ProjectTypeID			= ProjectTypeID			,
			@ProjectPortfolioID		= ProjectPortfolioID	
		FROM GenCostsheets
	WHERE ID = @ID

	IF @CostsheetStatusID = 'UnderReview' 
	BEGIN
		IF @ConvertTo IS NULL 
		BEGIN 
			SET @ErrorMessage = 'Convert to should be defined'
			
			IF @LanguageID = 2
			SET @ErrorMessage = 'يجب تعريف نوع التحويل '

			RAISERROR(@ErrorMessage,18,1)
			RETURN
		END

		ELSE 
		IF @ConvertTo = 'Project'
		BEGIN
			
			IF @ProjectTypeID IS NULL
			BEGIN 
				SET @ErrorMessage = 'When convert the cost sheet to project, the Project type should be defined'
				
				IF @LanguageID = 2
				SET @ErrorMessage = 'عند تحويل ورقة التكلفة الى مشروع ، يجب تعريف نوع المشروع'

				RAISERROR(@ErrorMessage,18,1)
				RETURN
			END 

			IF @ProjectPortfolioID IS NULL
			BEGIN 
				SET @ErrorMessage = 'When convert the cost sheet to project, the Project Portfolio should be defined'
				
				IF @LanguageID = 2
				SET @ErrorMessage = 'عند تحويل ورقة التكلفة الى مشروع ، يجب تعريف محفظة المشروع'

				RAISERROR(@ErrorMessage,18,1)
				RETURN
			END
		
			EXECUTE [dbo].[GenCostsheets_ConvertToProject] 	@MenuID , @ID , @CompanyID , @UserID , @LanguageID 
		END

		UPDATE GenCostsheets
			SET CostsheetStatusID = 'Approved'
		WHERE ID = @ID

	END

END




-- SQL_STORED_PROCEDURE GenCostsheets_GenerateCashFlows

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_GenerateCashFlows] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@CostsheetStatusID				VARCHAR(50)				
	DECLARE @CashflowCategoryID				INT					DECLARE @CountCashflowCategory			INT
	DECLARE @ProductID						INT
	DECLARE @CashflowStartYear				INT					DECLARE @CashflowEndYear				INT
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn					VARCHAR(250)
	
	DECLARE	@CountID						INT					DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT @CostsheetStatusID	= CostsheetStatusID ,		
		   @CashflowStartYear	= CashflowStartYear ,		
		   @CashflowEndYear		= CashflowEndYear 		
		FROM GenCostsheets
	WHERE ID = @ID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN

		IF @CashflowEndYear < @CashflowStartYear
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Cash flow Start Year is Greater than Cash flow End Year	 '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'عذراً ! سنة بداية التدفق النقدي اكبر من سنة نهاية التدفق النقدي '

			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		SELECT @CountCashflowCategory = COUNT(ID) 
			FROM GenCostsheetCashFlowCategories

		WHILE @CashflowStartYear  <= @CashflowEndYear
		BEGIN
			
			SET @CountID = 1

			WHILE @CountID <= @CountCashflowCategory
			BEGIN

				INSERT INTO GenCostsheetCashflow
					(	CompanyID			, CostsheetID	, CashflowCategoryID	, 
						YearID				, Jan			, Feb					, March		, 
						April				, May			, Jun					, July		, 
						Aug					, Sep			, Oct					, Nov		, 
						Dec					, Total
					)
				VALUES
					(	@CompanyID			, @ID			, @CountID				,
						@CashflowStartYear	, 0				, 0						, 0			,
						0					, 0				, 0						, 0			,
						0					, 0				, 0						, 0			,
						0					, 0			
					)

				SET @CountID = @CountID + 1

			END

			SET @CashflowStartYear = @CashflowStartYear + 1

		END
	END
END


-- SQL_STORED_PROCEDURE GenCostsheets_ImportMaterials

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_ImportMaterials] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID						INT							DECLARE @ProductGroupID			INT
	DECLARE @ProductID							INT							DECLARE @BOQCategoryID			INT
	DECLARE @ProductCode						VARCHAR(50)
				
	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@ProductCode	= ProductCode
		FROM GenCostsheetProducts
	WHERE ID = @ID

	UPDATE BOQ
			SET BOQ.ProductID = P.ID
		FROM GenCostsheetProducts		BOQ
			INNER JOIN InvProducts P ON BOQ.ProductCode = P.Code
	WHERE BOQ.CostSheetID	= @ID
	  AND BOQ.ProductID		IS NULL
	  AND BOQ.ProductCode	IS NOT NULL


	UPDATE BOQ
		SET BOQ.ProductCode		= P.Code			,
			BOQ.DescriptionEn	= P.DescriptionEn	,
			BOQ.DescriptionAr	= P.DescriptionAr	,
			BOQ.UOMID			= P.UOMID				
		FROM GenCostsheetProducts		BOQ
			INNER JOIN InvProducts	P ON BOQ.ProductID = P.ID
	WHERE BOQ.CostSheetID	= @ID
	  AND BOQ.ProductID		IS NOT NULL

	UPDATE GenCostsheetProducts
		SET CreatedDate	= GETDATE()	,
			CreatedUser	= @UserID
	WHERE CostSheetID = @ID

	UPDATE GenCostsheetProducts
		SET Amount	= CAST(Amount	AS NUMERIC(18,6))	,
			Qty		= CAST(Qty		AS NUMERIC(18,4))	
	WHERE CostSheetID = @ID

	UPDATE GenCostsheetProducts
		SET NetTotal	= Amount * Qty	,
			CreatedDate	= GETDATE()		,
			CreatedUser	= @UserID
	WHERE CostSheetID = @ID

	
END




-- SQL_STORED_PROCEDURE GenCostsheets_ImportSOW

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_ImportSOW] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID						INT							DECLARE @ProductGroupID			INT
	DECLARE @ProductID							INT							DECLARE @BOQCategoryID			INT
	DECLARE @ProductCode						VARCHAR(50)
				
	DECLARE @ErrorMessage						VARCHAR(250)	

	SELECT	@ProductCode	= ProductCode
		FROM GenCostsheetBOQ 
	WHERE ID = @ID

	UPDATE BOQ
			SET BOQ.ProductID = P.ID
		FROM GenCostsheetBOQ		BOQ
			INNER JOIN InvProducts P ON BOQ.ProductCode = P.Code
	WHERE BOQ.CostSheetID	= @ID
	  AND BOQ.ProductID		IS NULL
	  AND BOQ.ProductCode	IS NOT NULL


	UPDATE BOQ
		SET BOQ.ProductCode		= P.Code			,
			BOQ.DescriptionEn	= P.DescriptionEn	,
			BOQ.DescriptionAr	= P.DescriptionAr	,
			BOQ.UOMID			= P.UOMID				
		FROM GenCostsheetBOQ		BOQ
			INNER JOIN InvProducts	P ON BOQ.ProductID = P.ID
	WHERE BOQ.CostSheetID	= @ID
	  AND BOQ.ProductID		IS NOT NULL

	UPDATE GenCostsheetBOQ
		SET ProductCost	= CAST(ProductCost	AS NUMERIC(18,6))	,
			SaleAmount	= CAST(SaleAmount	AS NUMERIC(18,6))	,	
			Qty			= CAST(Qty		AS NUMERIC(18,4))	
	WHERE CostSheetID = @ID

	UPDATE GenCostsheetBOQ
		SET NetTotalCost	= ProductCost	* Qty	,
			NetTotalSales	= SaleAmount	* Qty	,
			CreatedDate		= GETDATE()				,
			CreatedUser		= @UserID
	WHERE CostSheetID = @ID

END


-- SQL_STORED_PROCEDURE GenCostsheets_Reject

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CostsheetStatusID		VARCHAR(50)
	DECLARE @ParentCostsheetID		INT				DECLARE @ParentID				INT

	DECLARE @CountID				INT	

	DECLARE @TransID				INT				DECLARE	@ErrorMessage			VARCHAR(250)
	
	SELECT	@CostsheetStatusID	= CostsheetStatusID	,
			@ParentCostsheetID	= ParentID					
		FROM GenCostsheets	
	WHERE ID = @ID

	IF @CostsheetStatusID IN ('Created', 'UnderReview' )
	BEGIN
		
		WHILE @ParentCostsheetID IS NOT NULL
		BEGIN

			DELETE FROM GenCostsheetProductsDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetProducts
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetAssetsDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetAssets
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetSubcontractDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DELETE FROM GenCostsheetSubcontract
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetExpensesDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetExpenses
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostSheetRisksDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetBOQ
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DELETE FROM GenCostsheetBOQDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DECLARE GenCostsheetResource CURSOR FOR 
			SELECT ID 
				FROM GenCostsheetResourceDetails  
					WHERE CostsheetID			= @ParentCostsheetID
					  AND ReferenceCostheetID	= @ID
				
			OPEN GenCostsheetResource 

			FETCH NEXT FROM GenCostsheetResource INTO @TransID 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN

				DELETE FROM GenCostsheetResourceAllowancesDetails
					WHERE CostSheetResourceDetailsID	= @TransID

				DELETE FROM GenCostSheetResourceOverheadCostDetails
					WHERE CostSheetResourceDetailsID	= @TransID

				FETCH NEXT FROM GenCostsheetResource INTO @TransID 

			END
			CLOSE GenCostsheetResource
			DEALLOCATE GenCostsheetResource

			DELETE FROM GenCostsheetResourceDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetResource
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			EXECUTE GenCostsheets_Create NULL , @ParentCostSheetID , @CompanyID , @UserID , @LanguageID 
			
			SET @ParentID			= NULL
			SET @ParentID			= @ParentCostsheetID 
			SET @ParentCostsheetID = NULL

			SELECT @ParentCostsheetID = ParentID		
				FROM GenCostsheets
			WHERE ID = @ParentID

		END

		UPDATE GenCostsheets
			SET CostsheetStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be UnderReview'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد المراجعهة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE GenCostsheets_Return


-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_Return] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CostsheetStatusID		VARCHAR(50)
	DECLARE @ParentCostsheetID		INT				DECLARE @ParentID				INT

	DECLARE @CountID				INT	

	DECLARE @TransID				INT				DECLARE	@ErrorMessage			VARCHAR(250)
	
	SELECT	@CostsheetStatusID	= CostsheetStatusID	,
			@ParentCostsheetID	= ParentID					
		FROM GenCostsheets	
	WHERE ID = @ID

	IF @CostsheetStatusID = 'UnderReview' 
	BEGIN
		
		WHILE @ParentCostsheetID IS NOT NULL
		BEGIN

			DELETE FROM GenCostsheetProductsDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetProducts
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetAssetsDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetAssets
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetSubcontractDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DELETE FROM GenCostsheetSubcontract
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetExpensesDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetExpenses
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostSheetRisksDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostSheetRisks
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetBOQ
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DELETE FROM GenCostsheetBOQDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DECLARE GenCostsheetResource CURSOR FOR 
			SELECT ID 
				FROM GenCostsheetResourceDetails  
					WHERE CostsheetID			= @ParentCostsheetID
					  AND ReferenceCostheetID	= @ID
				
			OPEN GenCostsheetResource 

			FETCH NEXT FROM GenCostsheetResource INTO @TransID 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN

				DELETE FROM GenCostsheetResourceAllowancesDetails
					WHERE CostSheetResourceDetailsID	= @TransID

				DELETE FROM GenCostSheetResourceOverheadCostDetails
					WHERE CostSheetResourceDetailsID	= @TransID

				FETCH NEXT FROM GenCostsheetResource INTO @TransID 

			END
			CLOSE GenCostsheetResource
			DEALLOCATE GenCostsheetResource

			DELETE FROM GenCostsheetResourceDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetResource
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			EXECUTE GenCostsheets_Create NULL , @ParentCostSheetID , @CompanyID , @UserID , @LanguageID 
			
			SET @ParentID			= NULL
			SET @ParentID			= @ParentCostsheetID 
			SET @ParentCostsheetID = NULL

			SELECT @ParentCostsheetID = ParentID		
				FROM GenCostsheets
			WHERE ID = @ParentID

		END

		UPDATE GenCostsheets
			SET CostsheetStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be UnderReview'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون قيد المراجعهة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE GenCostsheets_Revoke

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
  CREATE PROCEDURE[dbo].[GenCostsheets_Revoke] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CostsheetStatusID		VARCHAR(50)
	DECLARE @ParentCostsheetID		INT				DECLARE @ParentID				INT

	DECLARE @CountID				INT	

	DECLARE @TransID				INT				DECLARE	@ErrorMessage			VARCHAR(250)
	
	SELECT	@CostsheetStatusID	= CostsheetStatusID	,
			@ParentCostsheetID	= ParentID					
		FROM GenCostsheets	
	WHERE ID = @ID

	IF @CostsheetStatusID = 'Approved' 
	BEGIN
		
		WHILE @ParentCostsheetID IS NOT NULL
		BEGIN

			DELETE FROM GenCostsheetProductsDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetProducts
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetAssetsDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetAssets
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetSubcontractDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DELETE FROM GenCostsheetSubcontract
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetExpensesDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetExpenses
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostSheetRisksDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetBOQ
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DELETE FROM GenCostsheetBOQDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			DECLARE GenCostsheetResource CURSOR FOR 
			SELECT ID 
				FROM GenCostsheetResourceDetails  
					WHERE CostsheetID			= @ParentCostsheetID
					  AND ReferenceCostheetID	= @ID
				
			OPEN GenCostsheetResource 

			FETCH NEXT FROM GenCostsheetResource INTO @TransID 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN

				DELETE FROM GenCostsheetResourceAllowancesDetails
					WHERE CostSheetResourceDetailsID	= @TransID

				DELETE FROM GenCostSheetResourceOverheadCostDetails
					WHERE CostSheetResourceDetailsID	= @TransID

				FETCH NEXT FROM GenCostsheetResource INTO @TransID 

			END
			CLOSE GenCostsheetResource
			DEALLOCATE GenCostsheetResource

			DELETE FROM GenCostsheetResourceDetails
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID

			DELETE FROM GenCostsheetResource
				WHERE CostsheetID			= @ParentCostsheetID
				  AND ReferenceCostheetID	= @ID
		
			EXECUTE GenCostsheets_Create NULL , @ParentCostSheetID , @CompanyID , @UserID , @LanguageID 
			
			SET @ParentID			= NULL
			SET @ParentID			= @ParentCostsheetID 
			SET @ParentCostsheetID = NULL

			SELECT @ParentCostsheetID = ParentID		
				FROM GenCostsheets
			WHERE ID = @ParentID

		END

		UPDATE GenCostsheets
			SET CostsheetStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Approved'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون تم الموافقة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE GenCostsheets_UpdateSQ
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheets_UpdateSQ] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostsheetID					INT					DECLARE	@CostsheetStatusID			VARCHAR(50)	
	DECLARE @ProductID						INT			
	DECLARE @Qty							INT					DECLARE @Amount						DECIMAL(18,6)
	DECLARE @SalesMarginAmount				DECIMAL(18,6)
	DECLARE @CustID							INT					DECLARE @PaymentTermID				INT
	DECLARE @SalesMargin					DECIMAL(18,6)		DECLARE @MarkupPercentage			DECIMAL(18,6)
	DECLARE @TaxGroupID						INT
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn				VARCHAR(250)
	
	DECLARE @CostAmount						DECIMAL(18,6)		DECLARE @NetTotalCost				DECIMAL(18,6)
	DECLARE @NetTotalSales					DECIMAL(18,6)		DECLARE @AvailableQty				INT	
	DECLARE @UOMID							INT					DECLARE @SiteID						INT	
	DECLARE @StoreID						INT	

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate				DECIMAL(18,6)

	DECLARE @SalesQuotationID				INT					DECLARE @VersionID					INT

	DECLARE	@CountID						INT					DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@CostsheetID		= ID					,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr		= DescriptionAr			,
			@CustID				= CustID				, @CostsheetStatusID	= CostsheetStatusID		, 
			@SalesMargin		= MarginPercentage		, @MarkupPercentage		= MarkupPercentage		,
			@CurrencyID			= CurrencyID			, 
			@SiteID				= SiteID				, @StoreID				= StoreID				,
			@MainCurrencyID		= MainCurrencyID		, @ExchangeRate			= ExchangeRate			,
			@SalesMarginAmount	= SalesMarginAmount		, @SalesQuotationID		= SalesQuotationID
		FROM GenCostsheets
	WHERE ID = @ID

	IF @CostsheetStatusID	 = 'Created' 
	BEGIN
		
		SET @CountID = 0

		SELECT @CountID = Count(ID)
			FROM GenCostsheetBOQ
		WHERE CostSheetID			= @ID 
		  AND NetTotalCost			< 0

		IF @CountID > 0
		BEGIN
			
			SET @ErrorMessage = 'There Is SOW Product with  Amount = 0 To Update Sales Quotation '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @CountID = Count(ID)
			FROM GenCostsheetBOQ
		WHERE CostSheetID	= @ID 
		  AND Qty			< 0

		IF @CountID > 0
		BEGIN
			
			SET @ErrorMessage = 'There Is  SOW Product with  Qty = 0 To Update Sales Quotation '
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE SalesQuotations
		 SET TotalCost = i.TotalCosts
		FROM (	SELECT ID , TotalCosts
					FROM GenCostsheets
				WHERE ID = @ID 
			) i
	WHERE i.ID = SalesQuotations.CostsheetID
		AND SalesQuotations.ID = @SalesQuotationID

		UPDATE SalesQuotationTrans
		 SET ProductCost		= i.ProductCost															,
			 ProductTotalCost	= SalesQuotationTrans.ExtraCost	+ i.ProductCost	+ RFQExtraCost						,
			-- TotalCost			= SalesQuotationTrans.ProductCost + RFQExtraCost + ProductTotalCost		,
			 Markup				= i.MarkupPercentage														,
			 SalesMargin		= i.MarginPercentage													,
			 RfQTransID			= i.ID
		FROM (	SELECT ProductID, ID, NetTotalCost ,ProductCost , MarkupPercentage, MarginPercentage
					FROM GenCostsheetBOQ
				WHERE CostSheetID	= @ID 
			) i
	WHERE i.ProductID = SalesQuotationTrans.ProductID 
		AND SalesQuotationTrans.SalesQuotationID = @SalesQuotationID

	UPDATE SalesQuotationTrans
		SET TotalCost = ProductTotalCost * Qty
	WHERE SalesQuotationID = @SalesQuotationID

	END
	
END




-- SQL_STORED_PROCEDURE GenCostsheetsReport_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetsReport_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @CostsheetID				INT
	DECLARE @TotalProductCost			DECIMAL(18, 6)		DECLARE @TotalAssetCost			DECIMAL(18, 6) 
	DECLARE @TotalExpenseCost			DECIMAL(18, 6)		DECLARE @TotalResourceCost		DECIMAL(18, 6)
	DECLARE @TotalSubcontractCost		DECIMAL(18, 6)		DECLARE @AllocatedBasicSalary	DECIMAL(18,6)

	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@CostsheetID		= ID				, @TotalProductCost		= TotalProductCost		, 
			@TotalAssetCost		= TotalAssetCost	, @TotalExpenseCost		= TotalExpenseCost		, 
			@TotalResourceCost	= TotalResourceCost	, @TotalSubcontractCost = TotalSubcontractCost
		FROM Gencostsheets
	WHERE ID = @ID

	DELETE FROM GenCostsheetsTemp
		WHERE CostsheetID = @ID

	SELECT	@ID								CostsheetID				,
			AllowanceTypeID					AllowanceTypeID			,
			A.DescriptionEn					DescriptionEn			,
			A.DescriptionAr					DescriptionAr			,
			SUM(RA.TotalAllocatedAmount)	Amount					
			INTO #CostsheetResourceAllowances	
		FROM GenCostsheetResource						R
			INNER JOIN GenCostsheetResourceAllowances	RA	ON R.ID	= RA.CostSheetResourceID
			INNER JOIN HrEmpAllowanceTypes				A	ON A.ID	= RA.AllowanceTypeID
	WHERE R.CostsheetID = @CostsheetID
	GROUP BY AllowanceTypeID , A.DescriptionEn , A.DescriptionAr 

	SELECT	@ID								CostsheetID				,
			E.DescriptionEn					DescriptionEn			, 
			E.DescriptionAr					DescriptionAr			, 
			ExpenseTypeID					ExpenseTypeID			,
			SUM(RA.TotalAllocatedAmount)	Amount							
			INTO #CostsheetResourceeOverheadCost	
		FROM GenCostsheetResource						R
			INNER JOIN GenCostSheetResourceOverheadCost	RA	ON R.ID	= RA.CostSheetResourceID
			INNER JOIN CashExpenseTypes					E	ON E.ID	= RA.ExpenseTypeID
	WHERE R.CostsheetID = @CostsheetID
	GROUP BY ExpenseTypeID	, E.DescriptionEn , E.DescriptionAr

	SELECT	@ID					CostsheetID,
			ExpenseTypeID		ExpenseTypeID	,
			R.DescriptionEn		DescriptionEn	,
			R.DescriptionAr		DescriptionAr	,
			SUM(R.NetTotal)		Amount			
			INTO #GenCostsheetExpenses	
		FROM GenCostsheetExpenses						R
			INNER JOIN CashExpenseTypes	RA	ON R.ExpenseTypeID	= RA.ID		
	WHERE R.CostsheetID = @CostsheetID
	GROUP BY ExpenseTypeID , R.DescriptionEn , R.DescriptionAr

	SET @AllocatedBasicSalary = 0

	SELECT @AllocatedBasicSalary = ISNULL(SUM(TotalAllocatedBasicSalaryAmount),0)
		FROM GenCostsheetResource
	WHERE CostsheetID = @CostsheetID

	INSERT INTO GenCostsheetsTemp
		(	CostsheetID		, DescriptionEn		, DescriptionAr		, Amount				, Temp	)
	VALUES
		(	@CostsheetID	, 'Material'		, 'المواد'			, @TotalProductCost		, 1		)	,
		(	@CostsheetID	, 'Tools'			, 'المعدات'		, @TotalAssetCost		, 2		)	,
		--(	@CostsheetID	, 'Expenses'		, 'المصاريف'		, @TotalExpenseCost		, 3		)	,
		--(	@CostsheetID	, 'Resources'		, 'الموارد'		, @TotalResourceCost	, 4		)	,
		(	@CostsheetID	, 'Salaries'		, ' الرواتب'		, @AllocatedBasicSalary	, 5		)	,
		(	@CostsheetID	, 'Subcontracts'	, 'عقود الباطن'	, @TotalSubcontractCost	, 6		)

	INSERT INTO GenCostsheetsTemp
		(	CostsheetID		, DescriptionEn	, DescriptionAr, Amount	, Temp	)
	SELECT	@CostsheetID	, DescriptionEn	, DescriptionAr, Amount	, 7
		FROM #CostsheetResourceeOverheadCost
	WHERE CostsheetID	= @ID

	INSERT INTO GenCostsheetsTemp
		(	CostsheetID		, DescriptionEn	, DescriptionAr, Amount	, Temp	)
	SELECT	@CostsheetID	, DescriptionEn	, DescriptionAr, Amount	, 8
		FROM #CostsheetResourceAllowances
	WHERE CostsheetID	= @ID

	INSERT INTO GenCostsheetsTemp
		(	CostsheetID		, DescriptionEn	, DescriptionAr, Amount	,  Temp	)
	SELECT	@CostsheetID	, DescriptionEn	, DescriptionAr, Amount	, 9
		FROM #GenCostsheetExpenses
	WHERE CostsheetID	= @ID

	DROP TABLE #CostsheetResourceeOverheadCost
	DROP TABLE #CostsheetResourceAllowances
	DROP TABLE #GenCostsheetExpenses

END



-- SQL_STORED_PROCEDURE GenCostsheetsResourceReport_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[GenCostsheetsResourceReport_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @CostsheetID				INT
	DECLARE @TotalProductCost			DECIMAL(18, 6)		DECLARE @TotalAssetCost			DECIMAL(18, 6) 
	DECLARE @TotalExpenseCost			DECIMAL(18, 6)		DECLARE @TotalResourceCost		DECIMAL(18, 6)
	DECLARE @TotalSubcontractCost		DECIMAL(18, 6)		DECLARE @AllocatedBasicSalary	DECIMAL(18,6)
	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@CostsheetID		= ID				, @TotalProductCost		= TotalProductCost		, 
			@TotalAssetCost		= TotalAssetCost	, @TotalExpenseCost		= TotalExpenseCost		, 
			@TotalResourceCost	= TotalResourceCost	, @TotalSubcontractCost = TotalSubcontractCost
		FROM Gencostsheets
	WHERE ID = @ID

	DELETE FROM GenCostsheetsTemp
		WHERE CostsheetID = @ID

	SELECT	@ID										CostsheetID				,
			R.ID									CostsheetResourceID		,
			AllowanceTypeID							AllowanceTypeID			,
			A.DescriptionEn							DescriptionEn			,
			A.DescriptionAr							DescriptionAr			,
			ISNULL(SUM(RA.Amount)			, 0 )	Amount					,
			ISNULL(SUM(AllocatedAmount)		, 0 )	AllocatedAmount			,
			ISNULL(SUM(TotalAllocatedAmount), 0 )	TotalAllocatedAmount	,
			ISNULL(SUM(RA.TotalResourceCount), 0 )	TotalResourceCount
			INTO #CostsheetResourceAllowances	
		FROM GenCostsheetResource						R
			INNER JOIN GenCostsheetResourceAllowances	RA	ON R.ID	= RA.CostSheetResourceID
			INNER JOIN HrEmpAllowanceTypes				A	ON A.ID	= RA.AllowanceTypeID
	WHERE R.CostsheetID = @CostsheetID
	GROUP BY AllowanceTypeID , A.DescriptionEn , A.DescriptionAr , R.ID

	SELECT	@ID										CostsheetID				,
			R.ID									CostsheetResourceID		,
			E.DescriptionEn							DescriptionEn			, 
			E.DescriptionAr							DescriptionAr			, 
			ExpenseTypeID							ExpenseTypeID			,
			ISNULL(SUM(RA.MonthlyAmount)	, 0 )	Amount					,
			ISNULL(SUM(AllocatedAmount)		, 0 )	AllocatedAmount			,
			ISNULL(SUM(TotalAllocatedAmount), 0 )	TotalAllocatedAmount	,
			ISNULL(SUM(RA.TotalResourceCount), 0 )	TotalResourceCount
			INTO #CostsheetResourceeOverheadCost	
		FROM GenCostsheetResource						R
			INNER JOIN GenCostSheetResourceOverheadCost	RA	ON R.ID	= RA.CostSheetResourceID
			INNER JOIN CashExpenseTypes					E	ON E.ID	= RA.ExpenseTypeID
	WHERE R.CostsheetID = @CostsheetID
	GROUP BY ExpenseTypeID	, E.DescriptionEn , E.DescriptionAr , R.ID

	SET @AllocatedBasicSalary = 0

	SELECT @AllocatedBasicSalary = ISNULL(SUM(TotalAllocatedBasicSalaryAmount),0)
		FROM GenCostsheetResource
	WHERE CostsheetID = @CostsheetID

	--INSERT INTO GenCostsheetsTemp
	--	(	CostsheetID		, DescriptionEn		, DescriptionAr		, Amount				, Temp	)
	--VALUES
	--	(	@CostsheetID	, 'Material'		, 'المواد'			, @TotalProductCost		, 1		)	,
	--	(	@CostsheetID	, 'Tools'			, 'المعدات'		, @TotalAssetCost		, 2		)	,
	--	(	@CostsheetID	, 'Expenses'		, 'المصاريف'		, @TotalExpenseCost		, 3		)	,
	--	--(	@CostsheetID	, 'Resources'		, 'الموارد'		, @TotalResourceCost	, 4		)	,
	--	(	@CostsheetID	, 'Salaries'		, ' الرواتب'		, @AllocatedBasicSalary	, 5		)	,
	--	(	@CostsheetID	, 'Subcontracts'	, 'عقود الباطن'	, @TotalSubcontractCost	, 6		)

	INSERT INTO GenCostsheetsTemp
		(	CostsheetID			, DescriptionEn		, DescriptionAr			, Amount				, 
			TotalResourceCount	, AllocatedAmount	, TotalAllocatedAmount	, CostsheetResourceID	, 
			Temp	)
	SELECT	@CostsheetID		, DescriptionEn		, DescriptionAr			, Amount				, 
			TotalResourceCount	, AllocatedAmount	, TotalAllocatedAmount	, CostsheetResourceID	, 
			1
		FROM #CostsheetResourceeOverheadCost
	WHERE CostsheetID	= @ID

	INSERT INTO GenCostsheetsTemp
		(	CostsheetID			, DescriptionEn	, DescriptionAr, Amount	, 
			TotalResourceCount	, AllocatedAmount	, TotalAllocatedAmount	, CostsheetResourceID	, 
			Temp	)
	SELECT	@CostsheetID		, DescriptionEn		, DescriptionAr			, Amount				, 
			TotalResourceCount	, AllocatedAmount	, TotalAllocatedAmount	, CostsheetResourceID	, 
			2
		FROM #CostsheetResourceAllowances
	WHERE CostsheetID	= @ID

	DROP TABLE #CostsheetResourceAllowances
	DROP TABLE #CostsheetResourceeOverheadCost

END



-- SQL_STORED_PROCEDURE GenCostsheetSubcontract_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostsheetSubcontract_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @CostSheetID				INT						DECLARE @JobRoleID						INT
	DECLARE @FAID						INT						DECLARE @VendID							INT
	DECLARE @CostCode					VARCHAR(50)

	DECLARE @Qty						DECIMAL(18,6)			DECLARE @UnitCost						DECIMAL(18,6)
	DECLARE @Amount						DECIMAL(18, 6)			DECLARE @DepreciationCost				DECIMAL(18, 6)		
	DECLARE @EstimatedHours				DECIMAL(18, 6)			DECLARE @TotalAllocatedCost				DECIMAL(18, 6)
	DECLARE @EstimatedDays				DECIMAL(18, 6)			DECLARE @Usage							DECIMAL(18, 6)
	DECLARE @DepreciationYears			DECIMAL(18,6)			DECLARE @AcquisitionAmount				DECIMAL(18,6)

	DECLARE @NetTotal					DECIMAL(18, 6)			
	DECLARE @AllocateCostOnProducts		BIT						DECLARE @StoreID						INT
	DECLARE @MainCurrencyNetTotal		DECIMAL(18, 6)

	DECLARE @RemainingQty				DECIMAL(18,6)			DECLARE @RemainingAmount				DECIMAL(18,6)
	DECLARE @ConsumedQty				DECIMAL(18,6)			DECLARE @ConsumedAmount					DECIMAL(18,6)


	DECLARE @DescriptionEn				VARCHAR(50)				DECLARE	@DescriptionAr					VARCHAR(50)

	DECLARE @EstimationDate				DATE	

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)
	
	DECLARE	@TransID					INT						DECLARE	@CountID						INT	

	DECLARE @SubCSDiscountPercentage	DECIMAL(18,6)			DECLARE @SubCSDiscountPerUnit			DECIMAL(18,6)
	DECLARE @SubCSNetTotal				DECIMAL(18,6)			DECLARE @SubCSTotalDiscount				DECIMAL(18,6)
	DECLARE @DiscountPercentage			DECIMAL(18,6)			DECLARE @SubCSNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @SubCSAmount				DECIMAL(18,6)	
			
	DECLARE @DiscountPerUnit			DECIMAL(18,6)
	DECLARE @TotalDiscount				DECIMAL(18,6)			DECLARE @TotalAfterDiscount				DECIMAL(18,6)
	
	DECLARE @ErrorMessage				VARCHAR(250)	

	SELECT  @CostSheetID		= CostSheetID				, 
			@VendID				= VendID					, @Qty					= ISNULL(Qty,0)				, 
			@Amount				= Amount					, 
			@DescriptionEn		= DescriptionEn				, @DescriptionAr		= DescriptionAr				,
			@ConsumedQty		= ISNULL(ConsumedQty,0)		, @ConsumedAmount		= ISNULL(ConsumedAmount,0)	,
			@CurrencyID			= CurrencyID				, @DiscountPercentage	= DiscountPercentage		,
			@DiscountPerUnit	= DiscountPerUnit
		FROM GenCostsheetSubcontract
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

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @EstimationDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE GenCostsheetSubcontract
			SET CurrencyID			= @CurrencyID			,
				MainCurrencyID		= @MainCurrencyID		,
				ExchangeRate		= @ExchangeRate				
		WHERE ID = @ID

	END

	--############# Currency #################

	SET @NetTotal = ISNULL(@Amount,0) * ISNULL(@Qty,0)

	SET @NetTotal		= DBO.Currency_GetRoundedValue(@NetTotal		, @CurrencyID, -1)

	IF ISNULL(@DiscountPercentage,0)  <> 0
	BEGIN
		SET @DiscountPercentage = @DiscountPercentage /100
		SET @DiscountPerUnit = @Amount * @DiscountPercentage
	END
	ELSE 
	BEGIN
		SET @DiscountPercentage = @DiscountPerUnit/@Amount
		
	END

	SET @DiscountPercentage = @DiscountPercentage	* 100

	SET @TotalDiscount = ISNULL(@DiscountPerUnit,0) * @Qty

	SET @TotalAfterDiscount = @NetTotal-@TotalDiscount


	IF @ConsumedQty <= 0
		SET @ConsumedQty = 0

	IF @ConsumedAmount <= 0
		SET @ConsumedAmount = 0

	SET @RemainingQty		= @Qty - @ConsumedQty
	SET @RemainingAmount	= @NetTotal - @ConsumedAmount

	SET @MainCurrencyNetTotal = 0
	SET @MainCurrencyNetTotal = @NetTotal * @ExchangeRate


	UPDATE GenCostsheetSubcontract
		SET NetTotal				= @NetTotal							,
			RemainingQty			= ISNULL(@RemainingQty			,0)	,
			RemainingAmount			= ISNULL(@RemainingAmount		,0)	,
			ConsumedQty				= ISNULL(@ConsumedQty			,0)	,
			ConsumedAmount			= ISNULL(@ConsumedAmount		,0)	,
			DiscountPercentage		= ISNULL(@DiscountPercentage 	,0) ,
			DiscountPerUnit			= ISNULL(@DiscountPerUnit 		,0)	,
			TotalDiscount			= ISNULL(@TotalDiscount			,0) ,
			TotalAfterDiscount		= ISNULL( @TotalAfterDiscount	,0) ,
			MainCurrencyNetTotal	= @MainCurrencyNetTotal								
	WHERE ID = @ID

	UPDATE GenCostsheetSubcontractServices
		SET CostsheetID = @CostSheetID
	WHERE CostsheetSubcontractID = @ID 

	--## GenCostsheetAssetsDetails ##-- START
		
		--UPDATE GenCostsheetSubcontractDetails
		--	SET	VendID			= @VendID			,
		--		DescriptionEn	= @DescriptionEn	,
		--		DescriptionAr	= @DescriptionAr	,
		--		CostsheetID		= @CostSheetID
		--WHERE SubcontractID = @ID

		--#########################GenCostsheetSubcontractServices#########################
		DECLARE GenCostsheetSubcontractServices CURSOR FOR 

		SELECT  ID , Qty , Amount, DiscountPercentage,DiscountPerUnit
			FROM GenCostsheetSubcontractServices
		WHERE CostsheetSubcontractID = @ID
				
		OPEN GenCostsheetSubcontractServices
		 
		FETCH NEXT FROM GenCostsheetSubcontractServices INTO @TransID , @Qty , @SubCSAmount, @SubCSDiscountPercentage, @SubCSDiscountPerUnit
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			IF ISNULL(@SubCSDiscountPercentage ,0) > 0
			BEGIN
				SET @SubCSDiscountPercentage = @SubCSDiscountPercentage /100

				SET @SubCSDiscountPerUnit = @SubCSAmount * @SubCSDiscountPercentage
			END

			ELSE IF ISNULL(@SubCSDiscountPerUnit ,0) > 0
			BEGIN
				SET @SubCSDiscountPercentage = @SubCSDiscountPerUnit/@SubCSAmount
			END

			SET @SubCSNetTotal	= @Qty * @SubCSAmount
			SET @SubCSTotalDiscount = ISNULL(@SubCSDiscountPerUnit,0) *  @Qty
			
			SET @SubCSNetTotalAfterDiscount =@SubCSNetTotal- @SubCSTotalDiscount
			SET @SubCSDiscountPercentage = @SubCSDiscountPercentage	* 100

			UPDATE GenCostsheetSubcontractServices
				SET NetTotal				= ISNULL(@SubCSNetTotal					,0)	,
					DiscountPerUnit			= ISNULL(@SubCSDiscountPerUnit			,0)	,
					DiscountPercentage		= ISNULL(@SubCSDiscountPercentage		,0)	,
					TotalDiscount			= ISNULL(@SubCSTotalDiscount			,0)	,
					NetTotalAfterDiscount	= ISNULL(@SubCSNetTotalAfterDiscount	,0)
			WHERE ID = @TransID
							
			FETCH NEXT FROM GenCostsheetSubcontractServices INTO @TransID , @Qty , @SubCSAmount, @SubCSDiscountPercentage , @SubCSDiscountPerUnit

		END
		CLOSE GenCostsheetSubcontractServices
		DEALLOCATE GenCostsheetSubcontractServices

		--#########################GenCostsheetSubcontractDetails#########################
		DECLARE GenCostsheetSubcontractDetails CURSOR FOR 
		SELECT  ID 
			FROM GenCostsheetSubcontractDetails
		WHERE SubcontractID = @ID
				
		OPEN GenCostsheetSubcontractDetails
		 
		FETCH NEXT FROM GenCostsheetSubcontractDetails INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN	
			
			EXECUTE GenCostsheetSubcontractDetails_Create NULL  , @TransID  , @CompanyID  , @UserID  , @LanguageID 
				
			FETCH NEXT FROM GenCostsheetSubcontractDetails INTO @TransID

		END
		CLOSE GenCostsheetSubcontractDetails
		DEALLOCATE GenCostsheetSubcontractDetails
		--## GenCostsheetAssetsDetails ##-- END	

		SET @CountID			= 0

		SELECT @CountID			= ISNULL(COUNT(ID),0)
			FROM GenCostsheetSubcontractDetails 
		WHERE SubcontractID = @ID 


		IF ISNULL(@CountID,0) > 0
		BEGIN
			
			SET @Amount				=  0
			SET @Qty				=  0
			SET @NetTotal			=  0
			SET @RemainingQty		=  0
			SET @RemainingAmount	=  0
			SET @ConsumedQty		=  0
			SET @ConsumedAmount		=  0

			SELECT	@Amount				= ISNULL(SUM(Amount				),0)	, 
					@Qty				= ISNULL(SUM(Qty				),0)	, 
					@NetTotal			= ISNULL(SUM(NetTotal			),0)	,
					@RemainingQty		= ISNULL(SUM(RemainingQty		),0)	,
					@RemainingAmount	= ISNULL(SUM(RemainingAmount	),0)	,
					@ConsumedQty		= ISNULL(SUM(ConsumedQty		),0)	,
					@ConsumedAmount		= ISNULL(SUM(ConsumedAmount		),0)	
				FROM GenCostsheetSubcontractDetails 					
			WHERE SubcontractID = @ID

			UPDATE GenCostsheetSubcontract
				SET Amount			= @Amount						,
					Qty				= @Qty							,
					NetTotal		= ISNULL(@NetTotal			,0)	,
					RemainingQty	= ISNULL(@RemainingQty		,0)	,
					RemainingAmount	= ISNULL(@RemainingAmount	,0)	,
					ConsumedQty		= ISNULL(@ConsumedQty		,0)	,
					ConsumedAmount	= ISNULL(@ConsumedAmount	,0)						
			WHERE ID = @ID

		END


		SELECT @CountID			= ISNULL(COUNT(ID),0)
			FROM GenCostsheetSubcontractServices 
		WHERE CostsheetSubcontractID = @ID 

		IF ISNULL(@CountID,0) > 0 
		BEGIN

			SET @Amount				=  0
			SET @Qty				=  0
			SET @NetTotal			=  0
			SET @RemainingQty		=  0
			SET @RemainingAmount	=  0

			SELECT 
					@Qty				= ISNULL(SUM(Qty			),0)	, 
					@NetTotal			= ISNULL(SUM(NetTotal		),0)	,
					@RemainingQty		= ISNULL(SUM(Qty			),0)	,
					@TotalDiscount		= ISNULL(SUM(TotalDiscount	),0)	,
					@RemainingAmount	= ISNULL(SUM(Amount			),0)	
				FROM GenCostsheetSubcontractServices 					
			WHERE CostsheetSubcontractID = @ID

			SET	@Amount			= @NetTotal	/ @Qty
			SET @TotalAfterDiscount= @NetTotal - @TotalDiscount

			SET @DiscountPercentage = (@TotalDiscount / (@Qty * @Amount)) *100
			SET @DiscountPerUnit = (@DiscountPercentage / 100) *@Amount

			UPDATE GenCostsheetSubcontract
			SET Amount				= ISNULL(@Amount				,0)	,
				Qty					= ISNULL(@Qty					,0)	,
				DiscountPercentage	= ISNULL(@DiscountPercentage	,0)	,
				DiscountPerUnit		= ISNULL(@DiscountPerUnit		,0)	,
				NetTotal			= ISNULL(@NetTotal				,0)	,
				RemainingQty		= ISNULL(@RemainingQty			,0)	,
				TotalDiscount		= ISNULL( @TotalDiscount		,0)	,
				TotalAfterDiscount	= ISNULL( @TotalAfterDiscount	,0)	,
				RemainingAmount		= ISNULL(@RemainingAmount		,0)	
			WHERE ID = @ID
		END
END



-- SQL_STORED_PROCEDURE GenCostsheetSubcontractDetails_Create

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE[dbo].[GenCostsheetSubcontractDetails_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	

	DECLARE @CostSheetID				INT						DECLARE @JobRoleID				INT
	DECLARE @FAID						INT						DECLARE @VendID					INT
	DECLARE @CostCode					VARCHAR(50)

	DECLARE @Qty						DECIMAL(18,6)			DECLARE @UnitCost				DECIMAL(18,6)
	DECLARE @Amount						DECIMAL(18, 6)			

	DECLARE @NetTotal					DECIMAL(18, 6)			
	DECLARE @AllocateCostOnProducts		BIT						DECLARE @StoreID				INT

	DECLARE @RemainingQty				DECIMAL(18,6)			DECLARE @RemainingAmount		DECIMAL(18,6)
	DECLARE @ConsumedQty				DECIMAL(18,6)			DECLARE @ConsumedAmount			DECIMAL(18,6)

	DECLARE @EstimatedStartDate			DATE					DECLARE @EstimatedEndDate		DATE

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID			VARCHAR(4)
	
	DECLARE	@TransID					INT	
		
	DECLARE @TransCount					INT						DECLARE @SubcontractID			INT	
	
	DECLARE @SubCSDiscountPercentage	DECIMAL(18,6)			DECLARE @SubCSDiscountPerUnit			DECIMAL(18,6)
	DECLARE @SubCSNetTotal				DECIMAL(18,6)			DECLARE @SubCSTotalDiscount				DECIMAL(18,6)
	DECLARE @DiscountPercentage			DECIMAL(18,6)			DECLARE @SubCSNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @SubCSAmount				DECIMAL(18,6)	
			
	DECLARE @DiscountPerUnit			DECIMAL(18,6)
	DECLARE @TotalDiscount				DECIMAL(18,6)			DECLARE @TotalAfterDiscount				DECIMAL(18,6)

	DECLARE @ErrorMessage				VARCHAR(250)			
				

	SELECT  @CostSheetID		= CostSheetID					, @SubcontractID		= SubcontractID				,
			@VendID				= VendID						, @Qty					= Qty						, 
			@Amount				= Amount						, @EstimatedStartDate	= EstimatedStartDate		,
			@EstimatedEndDate	= EstimatedEndDate				, @ConsumedQty			= ISNULL(ConsumedQty,0)		,
			@ConsumedAmount		= ISNULL(ConsumedAmount,0)		, @CurrencyID			= CurrencyID				,
			@DiscountPercentage	= ISNULL(DiscountPercentage,0)	, @DiscountPerUnit		= ISNULL(DiscountPerUnit,0)	

		FROM GenCostsheetSubcontractDetails
	WHERE ID = @ID 

	IF @EstimatedStartDate IS NULL OR @EstimatedEndDate IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Please Fill Estimated Start Date And Estimated End Date ' 
									
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Please Fill Estimated Start Date And Estimated End Date ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END


	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheetSubcontractDetails
	WHERE SubcontractID		= @SubcontractID
		AND ID						<> @ID
		AND (	CONVERT(DATE, @EstimatedStartDate)	BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	--IF ISNULL(@TransCount, 0) > 0
	--BEGIN

	--	IF @LanguageID = 1
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Sub contract For Costsheet Sub contract :  ' 
	--								+ CONVERT(VARCHAR(10), @SubcontractID)
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With another Sub contract For Costsheet Sub contract :  ' 
	--								+ CONVERT(VARCHAR(10), @SubcontractID)

	--	RAISERROR( @ErrorMessage , 18 , 1 )
	--	RETURN

	--END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM GenCostsheets
	WHERE ID			= @CostSheetID
		AND (	CONVERT(DATE, @EstimatedStartDate)	NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate)
			OR CONVERT(DATE, @EstimatedEndDate)		NOT BETWEEN CONVERT(DATE, EstimatedStartDate) AND CONVERT(DATE, EstimatedEndDate))

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting With Main Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Estimated Start Date And Estimated End Date conflicting WithMain Costsheet  :  ' 
									+ CONVERT(VARCHAR(10), @ID)

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @NetTotal = ISNULL(@Amount,0) * ISNULL(@Qty,0)

	SET @NetTotal		= DBO.Currency_GetRoundedValue(@NetTotal		, @CurrencyID, -1)
	
	--SET @DiscountPercentage = @DiscountPercentage /100

	--SET @DiscountPerUnit = @Amount * @DiscountPercentage

	IF ISNULL(@DiscountPercentage,0)  <> 0
	BEGIN
		SET @DiscountPercentage = @DiscountPercentage /100
		SET @DiscountPerUnit = @Amount * @DiscountPercentage
	END

	ELSE 
	BEGIN
		SET @DiscountPercentage = @DiscountPerUnit/@Amount
	END

	SET @DiscountPercentage = @DiscountPercentage	* 100
	SET @TotalDiscount = @DiscountPerUnit * @Qty

	SET @TotalAfterDiscount = @NetTotal-@TotalDiscount

	IF @ConsumedQty <= 0
		SET @ConsumedQty = 0

	IF @ConsumedAmount <= 0
		SET @ConsumedAmount = 0

	SET @RemainingQty		= @Qty - @ConsumedQty
	SET @RemainingAmount	= @NetTotal - @ConsumedAmount

	UPDATE GenCostsheetSubcontractDetails
		SET NetTotal			= @NetTotal							,
			RemainingQty		= ISNULL(@RemainingQty			,0)	,
			RemainingAmount		= ISNULL(@RemainingAmount		,0)	,
			ConsumedQty			= ISNULL(@ConsumedQty			,0)	,
			DiscountPerUnit		= ISNULL(@DiscountPerUnit		,0)	,
			DiscountPercentage	= ISNULL(@DiscountPercentage	,0)	,
			TotalDiscount		= ISNULL(@TotalDiscount			,0) ,
			TotalAfterDiscount	= ISNULL( @TotalAfterDiscount	,0) ,
			ConsumedAmount		= ISNULL(@ConsumedAmount		,0)						
	WHERE ID = @ID


	SELECT @TransCount			= ISNULL(COUNT(ID),0)
		FROM GenCostsheetSubcontractServicesDetails
	WHERE CostsheetSubcontractDetailsID = @ID 

	IF ISNULL(@TransCount,0) > 0 
	BEGIN
		SET @Amount				=  0
		SET @Qty				=  0
		SET @NetTotal			=  0
		SET @RemainingQty		=  0
		SET @RemainingAmount	=  0

		SELECT 
					@Qty				= ISNULL(SUM(Qty				),0)	, 
					@NetTotal			= ISNULL(SUM(NetTotal			),0)	,
					@RemainingQty		= ISNULL(SUM(Qty				),0)	,
					@TotalDiscount		= ISNULL(SUM(TotalDiscount		),0)	,
					@RemainingAmount	= ISNULL(SUM(Amount				),0)	
			FROM GenCostsheetSubcontractServicesDetails 					
		WHERE CostsheetSubcontractDetailsID = @ID

		SET	@Amount			=@NetTotal	/@Qty
		SET @TotalAfterDiscount=@NetTotal- @TotalDiscount

		SET @DiscountPercentage = (@TotalDiscount/(@Qty *@Amount)) *100
		SET @DiscountPerUnit = (@DiscountPercentage/100) *@Amount

		UPDATE GenCostsheetSubcontract
		SET Amount				= ISNULL(@Amount				,0)	,
			Qty					= ISNULL(@Qty					,0)	,
			DiscountPercentage	= ISNULL(@DiscountPercentage	,0)	,
			DiscountPerUnit		= ISNULL(@DiscountPerUnit		,0)	,
			NetTotal			= ISNULL(@NetTotal				,0)	,
			RemainingQty		= ISNULL(@RemainingQty			,0)	,
			TotalDiscount		= ISNULL( @TotalDiscount		,0)	,
			TotalAfterDiscount	= ISNULL( @TotalAfterDiscount	,0)	,
			RemainingAmount		= ISNULL(@RemainingAmount		,0)						
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE GenLeasingBilling_Clear
CREATE PROCEDURE [dbo].[GenLeasingBilling_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)			DECLARE @LeasingBillingSeq			INT

	DECLARE @LeasingContractID						INT					DECLARE @InvoiceDate				DATE
	DECLARE	@InvoiceStatusID				VARCHAR(50)			DECLARE @MainCurrencyNetTotal		DECIMAL(18 ,6)

	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT			
			@InvoiceStatusID		= InvoiceStatusID
	FROM GenLeasingBilling
	WHERE ID = @ID

	IF @InvoiceStatusID = 'Fetched'
	BEGIN
		
		DELETE GenLeasingBillingContractsEquipmentSlices
			WHERE BillID = @ID

		DELETE GenLeasingBillingContractsEquipment
			WHERE BillID = @ID

		DELETE GenLeasingBillingContracts
			WHERE BillID = @ID

		UPDATE GenLeasingBilling
			SET	InvoiceStatusID = 'Created'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة الحركات'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenLeasingBilling_Create
CREATE PROCEDURE [dbo].[GenLeasingBilling_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE @LeasingBillingSeq			INT

	DECLARE @LeasingContractID				INT					DECLARE @InvoiceDate				DATE
	DECLARE	@InvoiceStatusID				VARCHAR(50)			DECLARE @MainCurrencyNetTotal		DECIMAL(18 ,6)
	DECLARE @CustID							INT		

	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@Code					= Code						, @LeasingContractID	= LeasingContractID	,
			@InvoiceStatusID		= InvoiceStatusID			, @InvoiceDate	= CONVERT(DATE,InvoiceDate)	,
			@CustID					= CustID	
	FROM GenLeasingBilling
	WHERE ID = @ID

	IF ISNULL(@CustID , '') = '' 
	BEGIN

		SET @ErrorMessage = 'Please Enter the Customer'

		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ادخال العميل  ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	IF @InvoiceStatusID = 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @LeasingBillingSeq = LeasingBillingSeq
				FROM AdminParameter
			WHERE ID = 1

			IF @LeasingBillingSeq IS NULL
			BEGIN

				SET @ErrorMessage = 'Leasing Billing Sequence Is Not Defined In Admin Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم  فاتورة التأجير غير معرف فى متغيرات الأشتراكات' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@LeasingBillingSeq		,
													@CompanyID				, @InvoiceDate				,
													@Code			OUTPUT	, @ErrorMessage OUTPUT		, 1

			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GenLeasingBilling
				SET Code = @Code
			WHERE ID = @ID

		END

		EXECUTE	GenLeasingBilling_Fetch	NULL , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END

		SET @MainCurrencyNetTotal	= 0

	SELECT @MainCurrencyNetTotal = ISNULL(SUM(ISNULL(MainCurrencyNetTotalAfterTax, 0) ), 0)
		FROM GenLeasingBillingContracts
	WHERE BillID = @ID

	UPDATE GenLeasingBilling
		SET	MainCurrencyNetTotal = @MainCurrencyNetTotal
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE GenLeasingBilling_Fetch
-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: < 17/11/2021>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingBilling_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@InvoiceStatusID				VARCHAR(50)					DECLARE @InvoiceDate				DATE
	DECLARE @CustID							INT							DECLARE @LeasingContractID			INT	
	DECLARE @LeasingContractTransID			INT

	DECLARE	@CurrencyID						VARCHAR(4)					DECLARE	@MainCurrencyID				VARCHAR(4)
	DECLARE @MainCurrencyNetTotal			DECIMAL(18 ,6)				DECLARE	@ExchangeRate				DECIMAL(18,6)

	DECLARE	@ToDate_S						DATE						DECLARE @CompanyID_S				INT
	DECLARE	@FromDate_S						DATE						DECLARE @LeasingContractID_S		INT
	DECLARE @PeriodTypeID_S					VARCHAR(50)					DECLARE @CurrencyID_S				VARCHAR(4)
	DECLARE	@FromDate_Temp					DATE						DECLARE @TotalAmount				DECIMAL(18 ,6)
	DECLARE @LeasingContractAmount			DECIMAL(18 ,6)				DECLARE @Amount_S					DECIMAL(18 ,6)
	DECLARE	@BillEquipmentID				INT							DECLARE	@BillContractID				INT	
	DECLARE @SubscriptionID_S				INT							DECLARE @ServiceAmount				DECIMAL(18 ,6)

	DECLARE	@FromDate						DATE						DECLARE	@PeriodDay					INT
	DECLARE	@ToDate							DATE						DECLARE	@MonthDays					INT
	DECLARE	@AmountPerDay					DECIMAL(18,6 )				DECLARE @Amount_STotal				DECIMAL(18,6)

	DECLARE @NoOfDays						INT

	DECLARE	@ErrorMeLBCESage					VARCHAR(255)

	SELECT  @LeasingContractID	= LeasingContractID		, @InvoiceDate	= CONVERT(DATE,InvoiceDate)		,
			@InvoiceStatusID	= InvoiceStatusID		, @ToDate		= CONVERT(DATE,TransactionDate)	,
			@LeasingContractID	= LeasingContractID		, @CustID		= CustID						,
			@CurrencyID			= CurrencyID
		FROM GenLeasingBilling
	WHERE ID = @ID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @InvoiceStatusID = 'Created'
	BEGIN

		IF @InvoiceDate IS NULL
		BEGIN
			
			SET @ErrorMeLBCESage = 'Invoice Contracts Date is not Defined'
			
			IF @LanguageID = 2
				SET @ErrorMeLBCESage = 'تاريخ فاتورةالعقود غير محدد'

			RAISERROR( @ErrorMeLBCESage , 18 , 1 )
			RETURN

		END
		
		IF @ToDate IS NULL
		BEGIN
			
			SET @ErrorMeLBCESage = 'Invoice Contracts To Date is not Defined'
			
			IF @LanguageID = 2
				SET @ErrorMeLBCESage = 'تاريخ انتهاء فاتورة العقود غير محددة'

			RAISERROR( @ErrorMeLBCESage , 18 , 1 )
			RETURN

		END

		DELETE GenLeasingBillingContracts
			WHERE BillID = @ID

		DELETE GenLeasingBillingContractsEquipment
			WHERE BillID = @ID

		DELETE GenLeasingBillingContractsEquipmentSlices
			WHERE BillID = @ID

		SELECT	LC.*												,
				CT.CustPostingProfileID		CustPostingProfileID
			INTO #GenLeasingContracts_Temp
			FROM GenLeasingContracts LC
				INNER JOIN CustTable					CT	ON CT.ID	= LC.CustID
				INNER JOIN GenLeasingContractsTrans		LCT ON LC.ID	= LCT.LeasingContractID
		WHERE LC.CustID			= @CustID
		  AND LC.ID				= ISNULL(@LeasingContractID, LC.ID)
		  AND TransStatusID		IN ('Delivered', 'Received')
		  AND LC.CurrencyID		= @CurrencyID
		  AND NOT EXISTS(SELECT 1
							FROM GenLeasingBillingContracts GLBC
									INNER JOIN GenLeasingBilling GLB ON GLB.ID = GLBC.BillID
								WHERE GLBC.LeasingContractID	= LC.ID
								  AND GLB.InvoiceStatusID		NOT IN('Posted','Rejected'))

		INSERT INTO GenLeasingBillingContracts
			(	CompanyID			, BillID							, CustID				,
				TaxGroupID			, LeasingContractID					, ContractCode			, 
				DescriptionEn		, DescriptionAr						, FromDate				, ToDate						,
				Amount				, NetTotalBeforeDiscount			, DiscountTotal			, NetTotalAfterDiscount			,
				TaxAmount			, NetTotalAfterTax					, CurrencyID			, ExchangeRate					,
				MainCurrencyID		, MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount	, MainCurrencyNetTotalAfterTax	,
				InvoiceStatusID		, CustPostingProfileID				,
				CreatedUser			, CreatedDate						, Note					)
		SELECT	LC.CompanyID		, @ID								, CustID				,
				LC.TaxGroupID		, LC.ID								, LC.Code				,
				LC.DescriptionEn	, LC.DescriptionAr					, LC.StartDate			, LC.EndDate					,
				0					, 0									, 0						, 0								,
				0					, 0									, LC.CurrencyID			, LC.ExchangeRate				,
				LC.MainCurrencyID	, 0									, 0						, 0								,
				LC.ContractStatusID	, CustPostingProfileID				,
				@UserID				, GETDATE()							, NULL
			FROM #GenLeasingContracts_Temp LC
				INNER JOIN GenLeasingContractsTrans		LCT ON LC.ID	= LCT.LeasingContractID
		WHERE LC.BillingTypeID	= 'Receipt'

		INSERT INTO GenLeasingBillingContracts
			(	CompanyID			, BillID							, CustID				,
				TaxGroupID			, LeasingContractID					, ContractCode			,
				DescriptionEn		, DescriptionAr						, FromDate				, ToDate						,
				Amount				, NetTotalBeforeDiscount			, DiscountTotal			, NetTotalAfterDiscount			,
				TaxAmount			, NetTotalAfterTax					, CurrencyID			, ExchangeRate					,
				MainCurrencyID		, MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount	, MainCurrencyNetTotalAfterTax	,
				InvoiceStatusID		, CustPostingProfileID				,
				CreatedUser			, CreatedDate						, Note					)
		SELECT	LC.CompanyID		, @ID								, CustID				,
				LC.TaxGroupID		, LC.ID								, LC.Code				,
				LC.DescriptionEn	, LC.DescriptionAr					, LTJ.FromDate			, LTJ.ToDate					,
				0					, 0									, 0						, 0								,
				0					, 0									, LC.CurrencyID			, LC.ExchangeRate				,
				LC.MainCurrencyID	, 0									, 0						, 0								,
				LC.ContractStatusID	, CustPostingProfileID				,
				@UserID				, GETDATE()							, NULL
			FROM #GenLeasingContracts_Temp LC
				INNER JOIN GenLeasingTimesheetJournals	LTJ ON LC.ID = LTJ.LeasingContractID
		WHERE LC.BillingTypeID	= 'Timesheet'

		INSERT INTO GenLeasingBillingContractsEquipment
			(	CompanyID				, BillID							, BillContractID				, LeasingContractID			,
				EquipmentTypeID			, EquipmentCode						, EquipmentID					, LeasingContractTransID	,
				DescriptionEn			, DescriptionAr						, NoOfDays						, 
				StartDate				,
				EndDate					,
				CurrencyID				, ExchangeRate						, MainCurrencyID				,
				TotalAmount				, NetTotalBeforeDiscount			, DiscountTotal					,
                NetTotalAfterDiscount	, MainCurrencyNetTotalAfterDiscount	, 
				TaxAmount				, NetTotalAfterTax					, MainCurrencyNetTotalAfterTax	, MainCurrencyTotalTax	,
				CreatedUser				, CreatedDate						, Note							)
		SELECT	@CompanyID				, @ID								, LBC.ID						, LC.ID					,
				LCT.EquipmentTypeID		, LCT.EquipmentCode					, LCT.EquipmentID				, LCT.ID				,
				LCT.DescriptionEn		, LCT.DescriptionAr					, 0								,
				ISNULL(CONVERT(DATE, DATEADD(DAY, 1 , LCT.LastInvoiceDate)), CONVERT(DATE, LCT.ActualStartDate))					,
				IIF( LCT.ActualEndDate IS NOT NULL , CONVERT(DATE, LCT.ActualEndDate) , CONVERT(DATE, @ToDate))						,
				LC.CurrencyID			, LC.ExchangeRate					, LC.MainCurrencyID				,
				0						, 0									, 0								,
                0						, 0									,
				0						, 0									, 0								, 0						,
				@UserID					, GETDATE()							, NULL
		FROM GenLeasingBillingContracts LBC
				INNER JOIN GenLeasingContracts		LC ON LC.ID		= LBC.LeasingContractID
				INNER JOIN GenLeasingContractsTrans LCT ON LC.ID	= LCT.LeasingContractID
		WHERE LBC.BillID = @ID
		  AND (ISNULL(CONVERT(DATE, LCT.LastInvoiceDate), CONVERT(DATE, LCT.ActualStartDate))	< CONVERT(DATE, @ToDate)
			OR  CONVERT(DATE, LCT.ActualEndDate)												< CONVERT(DATE, @ToDate))

		SELECT *
			INTO #EquipmentSlices
			FROM GenLeasingBillingContractsEquipmentSlices
		WHERE 1 = 2

		DECLARE GenLeasingBillingContractsEquipment CURSOR FOR
			SELECT  LBCE.ID						, LBCE.CompanyID				, BillID			,
					BillContractID				, LBCE.LeasingContractID		, LCT.ID			,
					CONVERT(DATE,StartDate)		, CONVERT(DATE,EndDate)			, NoOfDays			,
                    LCT.NetTotalAfterDiscount	, LBCE.CurrencyID				, LCT.PeriodTypeID
				FROM GenLeasingBillingContractsEquipment  LBCE
					INNER JOIN GenLeasingContractsTrans LCT ON LCT.ID = LBCE.LeasingContractTransID
				WHERE BillID								= @ID
				  AND ISNULL(LCT.NetTotalAfterDiscount, 0)	> 0
				
		OPEN GenLeasingBillingContractsEquipment

		FETCH NEXT FROM GenLeasingBillingContractsEquipment INTO @BillEquipmentID			, @CompanyID_S			, @ID						,
																 @BillContractID			, @LeasingContractID_S	, @LeasingContractTransID	,
																 @FromDate_S				, @ToDate_S				, @NoOfDays					,
																 @LeasingContractAmount		, @CurrencyID_S			, @PeriodTypeID_S
																				 
		WHILE @@FETCH_STATUS = 0 
		BEGIN

			SET @Amount_S		= @LeasingContractAmount
			SET @FromDate_Temp	= @FromDate_S

			WHILE @FromDate_Temp <= @ToDate_S
			BEGIN

				SET @AmountPerDay	= 0
				SET @Amount_STotal	= 0
				SET @PeriodDay		= 0

				IF @PeriodTypeID_S = 'Daily'
				BEGIN

					SET	@FromDate	= @FromDate_Temp
					SET @ToDate		= @FromDate_Temp
					IF @ToDate > @ToDate_S
						SET @ToDate = @ToDate_S

					SET @FromDate_Temp	= DATEADD (DAY, 1 , @FromDate_Temp)
					SET @MonthDays		= DAY(EOMONTH(@FromDate))
	
					IF @Amount_S > 0
						SET @AmountPerDay = @Amount_S / @MonthDays

					SET @AmountPerDay	= DBO.Currency_GetRoundedValue(@AmountPerDay , @CurrencyID_S, 6)
					SET @Amount_STotal	= @AmountPerDay
					SET @PeriodDay		= 1


				END
				ELSE
				BEGIN

					SET	@FromDate	= @FromDate_Temp
					SET @ToDate		= EOMONTH(@FromDate_Temp)
					IF @ToDate > @ToDate_S
						SET @ToDate = @ToDate_S

					SET @FromDate_Temp	= DATEADD(DAY, 1, EOMONTH(@FromDate_Temp))
					SET @MonthDays		= DAY(EOMONTH(@FromDate))
	
					IF @Amount_S > 0
						SET @AmountPerDay = @Amount_S / @MonthDays

					IF MONTH(@FromDate) = MONTH(@ToDate) AND YEAR(@FromDate) = YEAR(@ToDate)
						SET @PeriodDay	= DAY(@ToDate) - DAY(@FromDate) + 1
					ELSE
						SET @PeriodDay = @MonthDays - DAY(@FromDate) + 1

					SET @AmountPerDay = DBO.Currency_GetRoundedValue(@AmountPerDay, @CurrencyID_S, 6)

					SET @Amount_STotal = @AmountPerDay * @PeriodDay

				END

				SET @NoOfDays	=  DATEDIFF(DAY,@FromDate , @ToDate ) + 1

				SET @Amount_STotal = DBO.Currency_GetRoundedValue(@Amount_STotal , @CurrencyID_S , -1)

				IF @Amount_STotal > @Amount_S
					SET @Amount_STotal = @Amount_S

				INSERT INTO #EquipmentSlices
					(	CompanyID				, BillID							,
						BillContractID			, BillEquipmentID					, LeasingContractID			,
						FromDate				, ToDate							, NoOfDays					,
						AmountPerDay			, TotalAmount						, NetTotalBeforeDiscount	,
						DiscountPercentage		, DiscountTotal						, NetTotalAfterDiscount		,
						MainCurrencyTotalAmount	, MainCurrencyNetTotalAfterDiscount	)
				VALUES
					(	@CompanyID				, @ID								,
						@BillContractID			, @BillEquipmentID					, @LeasingContractID_S		,
						@FromDate				, @ToDate							, @NoOfDays				,
						@AmountPerDay			, @Amount_STotal					, @Amount_STotal			,
						0						, 0									, @Amount_STotal			,
						0						, 0									)

			END

			FETCH NEXT FROM GenLeasingBillingContractsEquipment INTO @BillEquipmentID			, @CompanyID_S			, @ID						,
																	 @BillContractID			, @LeasingContractID_S	, @LeasingContractTransID	,
																	 @FromDate_S				, @ToDate_S				, @NoOfDays					,
																	 @LeasingContractAmount		, @CurrencyID_S			, @PeriodTypeID_S
		
		END

		CLOSE GenLeasingBillingContractsEquipment
		DEALLOCATE GenLeasingBillingContractsEquipment

		UPDATE ES
			SET ES.MainCurrencyTotalAmount			 = DBO.Currency_GetRoundedValue(ES.TotalAmount * LBC.ExchangeRate , @MainCurrencyID	, -1) 	,
				ES.MainCurrencyNetTotalAfterDiscount = DBO.Currency_GetRoundedValue(ES.NetTotalAfterDiscount * LBC.ExchangeRate, @MainCurrencyID	, -1)
			FROM #EquipmentSlices ES
					INNER JOIN GenLeasingBillingContracts LBC ON LBC.ID = ES.BillContractID
		WHERE ES.BillID = @ID

		INSERT INTO GenLeasingBillingContractsEquipmentSlices
			(	CompanyID				, BillID							,
				BillContractID			, BillEquipmentID					, LeasingContractID			,
				FromDate				, ToDate							, NoOfDays					,
				AmountPerDay			, TotalAmount						, NetTotalBeforeDiscount	,
				DiscountPercentage		, DiscountTotal						, NetTotalAfterDiscount		,
				MainCurrencyTotalAmount	, MainCurrencyNetTotalAfterDiscount	)
			SELECT CompanyID			, BillID							,
				BillContractID			, BillEquipmentID					, LeasingContractID			,
				FromDate				, ToDate							, NoOfDays					,
				AmountPerDay			, TotalAmount						, NetTotalBeforeDiscount	,
				DiscountPercentage		, DiscountTotal						, NetTotalAfterDiscount		,
				MainCurrencyTotalAmount	, MainCurrencyNetTotalAfterDiscount
			FROM #EquipmentSlices
		WHERE BillID = @ID

		DROP TABLE #EquipmentSlices

		SELECT	@ID																			BillID								,
				BillContractID																BillContractID						,
				BillEquipmentID																BillEquipmentID						,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(NetTotalBeforeDiscount			, 0)))	NetTotalBeforeDiscount				,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(DiscountTotal						, 0)))	DiscountTotal						,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(NetTotalAfterDiscount				, 0)))	NetTotalAfterDiscount				,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(MainCurrencyTotalAmount			, 0)))	MainCurrencyTotalAmount				,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(MainCurrencyNetTotalAfterDiscount	, 0)))	MainCurrencyNetTotalAfterDiscount
			INTO #GenLeasingBillingContractsEquipmentSlices
			FROM GenLeasingBillingContractsEquipmentSlices
		WHERE BillID = @ID
		GROUP BY BillContractID , BillEquipmentID

		UPDATE LBCE
			SET LBCE.NetTotalBeforeDiscount				= ISNULL(LBCES.NetTotalBeforeDiscount				, 0)	,
				LBCE.DiscountTotal						= ISNULL(LBCES.DiscountTotal						, 0)	,
				LBCE.NetTotalAfterDiscount				= ISNULL(LBCES.NetTotalAfterDiscount				, 0)	,
				LBCE.TaxAmount							= 0															,
				LBCE.NetTotalAfterTax					= ISNULL(LBCES.NetTotalAfterDiscount				, 0)	,
				LBCE.TotalAmount						= ISNULL(LBCES.NetTotalAfterDiscount				, 0)	,
				LBCE.MainCurrencyNetTotalAfterDiscount	= ISNULL(LBCES.MainCurrencyNetTotalAfterDiscount	, 0)	,
				LBCE.MainCurrencyNetTotalAfterTax		= ISNULL(LBCES.MainCurrencyNetTotalAfterDiscount	, 0)	,
				LBCE.NoOfDays = @NoOfDays
			FROM GenLeasingBillingContractsEquipment LBCE
					INNER JOIN #GenLeasingBillingContractsEquipmentSlices LBCES ON	LBCES.BillEquipmentID	= LBCE.ID
																				AND LBCES.BillContractID	= LBCE.BillContractID
																				AND LBCES.BillID			= LBCE.BillID
		WHERE LBCE.BillID = @ID

		DROP TABLE #GenLeasingBillingContractsEquipmentSlices

		SELECT	@ID																			BillID								,
				BillContractID																BillContractID						,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(NetTotalBeforeDiscount			, 0)))	NetTotalBeforeDiscount				,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(DiscountTotal						, 0)))	DiscountTotal						,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(NetTotalAfterDiscount				, 0)))	NetTotalAfterDiscount				,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(TotalAmount						, 0)))	TotalAmount							,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(MainCurrencyNetTotalAfterDiscount	, 0)))	MainCurrencyNetTotalAfterDiscount
			INTO #GenLeasingBillingContractsEquipment
			FROM GenLeasingBillingContractsEquipment
		WHERE BillID = @ID
		GROUP BY BillContractID

		UPDATE LBC
			SET LBC.Amount								= DBO.Currency_GetRoundedValue(LBCE.NetTotalAfterDiscount				, LBC.CurrencyID	, -1)	,
				LBC.NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(LBCE.NetTotalAfterDiscount				, LBC.CurrencyID	, -1)	,
				LBC.DiscountTotal						= DBO.Currency_GetRoundedValue(LBCE.DiscountTotal						, LBC.CurrencyID	, -1)	,
				LBC.NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(LBCE.NetTotalAfterDiscount				, LBC.CurrencyID	, -1)	,
				LBC.TaxAmount							= 0																								,
				LBC.NetTotalAfterTax					= DBO.Currency_GetRoundedValue(LBCE.NetTotalAfterDiscount				, LBC.CurrencyID	, -1)	,
				LBC.MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(LBCE.MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)	,
				LBC.MainCurrencyTaxAmount				= 0										,
				LBC.MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(LBCE.MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)
			FROM GenLeasingBillingContracts LBC
					INNER JOIN #GenLeasingBillingContractsEquipment LBCE	ON	LBCE.BillContractID = LBC.ID
																			AND LBCE.BillID			= LBC.BillID
		WHERE LBC.BillID = @ID

		UPDATE GenLeasingBilling
			SET InvoiceStatusID = 'Fetched'
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN

		SET @ErrorMeLBCESage = 'Status should be created'

		IF @LanguageID = 2
			SET @ErrorMeLBCESage = 'الحاله يجب ان تكون منشأة'

		RAISERROR(@ErrorMeLBCESage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenLeasingBilling_FinalApprove


CREATE PROCEDURE[dbo].[GenLeasingBilling_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @InvoiceStatusID	VARCHAR(50)
	DECLARE	@ErrorMessage		VARCHAR(255)

	SELECT	@InvoiceStatusID = InvoiceStatusID
		FROM GenLeasingBilling
	WHERE ID = @ID 

	IF @InvoiceStatusID = 'Requsted'
	BEGIN

		--UPDATE SubC
		--	SET SubC.LastCalculationDate = InvCon.ToDate
		--	FROM SubscriptionContracts SubC
		--			INNER JOIN SubscriptionInvoiceProposalContracts InvCon ON InvCon.ContractID = SubC.ID
		--WHERE InvCon.InvoiceID	= @ID



		--UPDATE GenLeasingContractsTrans
		--	SET LastInvoiceDate = 
		--	FROM GenLeasingContractsTrans

 		UPDATE GenLeasingBilling
			SET InvoiceStatusID = 'Approved' 
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Requsted'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenLeasingBilling_FirstApprove


CREATE PROCEDURE[dbo].[GenLeasingBilling_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @InvoiceStatusID	VARCHAR(50)				DECLARE	@TransCount		INT
	DECLARE	@ErrorMessage		VARCHAR(255)

	SELECT	@InvoiceStatusID = InvoiceStatusID
		FROM GenLeasingBilling
	WHERE ID = @ID 

	IF @InvoiceStatusID = 'Created'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingBillingContracts
		WHERE BillID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @ErrorMessage = ' There is no Contract '

			IF @LanguageID = 2
				SET @ErrorMessage = ' لا يوجد أي عقود '

			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END
		ELSE

 		UPDATE GenLeasingBilling
			SET InvoiceStatusID = 'Requsted' 
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = ' Status should Be Created ' 

		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون منشأة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenLeasingBilling_Reject


CREATE PROCEDURE[dbo].[GenLeasingBilling_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @InvoiceStatusID	VARCHAR(50)			DECLARE	@ErrorMessage		VARCHAR(255)

	SELECT	@InvoiceStatusID = InvoiceStatusID
		FROM GenLeasingBilling
	WHERE ID = @ID 

	IF @InvoiceStatusID IN( 'Fetched' , 'Requested')
	BEGIN

		DELETE FROM GenLeasingBillingContracts
			WHERE BillID = @ID

		UPDATE GenLeasingBilling
			SET	InvoiceStatusID		 = 'Rejected'	,
				MainCurrencyNetTotal = 0
		WHERE ID = @ID

	END

	ELSE
	BEGIN
 
		SET @ErrorMessage = 'Leasing Billing Status Should Be Fetched Or Requested ' 

		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مسحوبةأو مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenLeasingBilling_Validate


CREATE PROCEDURE[dbo].[GenLeasingBilling_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @InvoiceStatusID	VARCHAR(50)				DECLARE	@TransCount		INT
	DECLARE	@ErrorMessage		VARCHAR(255)

	SELECT	@InvoiceStatusID = InvoiceStatusID
		FROM GenLeasingBilling
	WHERE ID = @ID 

	IF @InvoiceStatusID = 'Requested'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingBillingContracts
		WHERE BillID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @ErrorMessage = ' There is no Contract '

			IF @LanguageID = 2
				SET @ErrorMessage = ' لا يوجد أي عقود '

			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END

	ELSE
	BEGIN

		SET @ErrorMessage = ' tatus should be Requested ' 

		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	END

END


-- SQL_STORED_PROCEDURE GenLeasingContracts_Create

-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingContracts_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ContractStatusID					VARCHAR(50)				DECLARE @Code									VARCHAR(50)	
	DECLARE @LeasingContractseqID				INT						DECLARE @TechnicalSpecificationTemplateID		INT
	DECLARE @ContractDate						DATE						
	
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE @VehicleID								INT
	DECLARE @TaxGroupID							INT						DECLARE @ContractID								INT

	DECLARE @DiscountTypeID						INT
	DECLARE	@ManualDiscount						BIT						DECLARE	@DiscountPercentage_DiscountType		DECIMAL(18,6)
	DECLARE @DiscountPerUnit					DECIMAL(18,6)			DECLARE	@DiscountTotal							DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)			
	DECLARE @DiscountPercentage					DECIMAL(18,6)			

	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)

	DECLARE	@CurrencyID							VARCHAR(4)				DECLARE	@MainCurrencyID							VARCHAR(4)
	DECLARE	@ExchangeRate						DECIMAL(18,6)

	DECLARE @AgreementTotalAmount				DECIMAL(18,6)			DECLARE @TransCount								INT

	DECLARE @CountID							INT						DECLARE @TransID								INT				
	DECLARE	@ErrorMessage						VARCHAR(255)

	DECLARE @TransStatusID						Varchar(50)
	
	SELECT	@Code					= Code					, @ContractStatusID			= ContractStatusID		, 
			@ContractDate			= ContractDate			, @CurrencyID				= CurrencyID					
		FROM GenLeasingContracts
	WHERE ID = @ID

	IF @ContractStatusID =  'Created'
	BEGIN

		IF @Code = '****'
		BEGIN
	
			SELECT @LeasingContractseqID  = LeasingContractSeqID 
				FROM AdminParameter
			WHERE ID = 1
			
			IF  @LeasingContractseqID  IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Leasing  Contract Sequence Is Not Defined In Admin  Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقود الايجار غير معرف فى متغيرات الشئون الاداريه' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@LeasingContractseqid		,
													@CompanyID					, @ContractDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GenLeasingContracts
				SET Code = @Code
			WHERE ID = @ID
						
		END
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

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency( @CompanyID , @CurrencyID , @MainCurrencyID , null ,@ContractDate  )

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

	END

	UPDATE GenLeasingContractsTrans
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate
	WHERE LeasingContractID = @ID
		
	DECLARE GenLeasingContractsTrans CURSOR FOR 
		SELECT ID
			FROM GenLeasingContractsTrans
				WHERE LeasingContractID = @ID

	OPEN GenLeasingContractsTrans 
	FETCH NEXT FROM GenLeasingContractsTrans INTO @TransID

	WHILE @@FETCH_STATUS = 0 
	BEGIN

		EXECUTE GenLeasingContractsTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

		FETCH NEXT FROM GenLeasingContractsTrans INTO @TransID

	END

	CLOSE GenLeasingContractsTrans 
	DEALLOCATE GenLeasingContractsTrans

	SET @NetTotalBeforeDiscount = 0

	SELECT	@NetTotalBeforeDiscount				= SUM(ISNULL(NetTotalBeforeDiscount				, 0))	,
			@DiscountTotal						= SUM(ISNULL(DiscountTotal						, 0))	,
			@NetTotalAfterDiscount				= SUM(ISNULL(NetTotalAfterDiscount				, 0))	,
			@NetTotalAfterTax					= SUM(ISNULL(NetTotalAfterTax					, 0))	,
			@MainCurrencyNetTotalAfterDiscount	= SUM(ISNULL(MainCurrencyNetTotalAfterDiscount	, 0))	,
			@MainCurrencyNetTotalAfterTax		= SUM(ISNULL(MainCurrencyNetTotalAfterTax		, 0))
		FROM GenLeasingContractsTrans
	WHERE LeasingContractID = @ID

	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID		, -1)
	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount				, @CurrencyID		, -1)
	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID		, -1)
	SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue(@NetTotalAfterTax					, @CurrencyID		, -1)
	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)
	SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax		, @MainCurrencyID	, -1)

	UPDATE GenLeasingContracts
		SET NetTotalBeforeDiscount				= ISNULL(@NetTotalBeforeDiscount			, 0)	,
			DiscountTotal						= ISNULL(@DiscountTotal						, 0)	,
			NetTotalAfterDiscount				= ISNULL(@NetTotalAfterDiscount				, 0)	,
			NetTotalAfterTax					= ISNULL(@NetTotalAfterTax					, 0)	,
			MainCurrencyNetTotalAfterDiscount	= ISNULL(@MainCurrencyNetTotalAfterDiscount	, 0)	,
			MainCurrencyNetTotalAfterTax		= ISNULL(@MainCurrencyNetTotalAfterTax		, 0)	,
			ExchangeRate						= ISNULL(@ExchangeRate						, 0)	,
			MainCurrencyID						= @MainCurrencyID
	WHERE ID = @ID
	
END


-- SQL_STORED_PROCEDURE GenLeasingContracts_FinalApprove



-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: < 12/10/2021>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingContracts_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ContractStatusID					VARCHAR(50)				DECLARE @Code									VARCHAR(50)	
	DECLARE @LeasingContractseqID				INT						DECLARE @TechnicalSpecificationTemplateID				INT
	DECLARE @ContractDate						DATE					DECLARE @LeasingContractID								INT
	DECLARE @LeasingContractTransID				INT
	
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE @VehicleID								INT
	DECLARE @TaxGroupID							INT						DECLARE @PeriodValue							DECIMAL(18,6)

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

	DECLARE @EquipmentID						INT						DECLARE @EquipmentTypeID						VARCHAR (255)					
	DECLARE	@EquipmentCode						VARCHAR (255)			DECLARE @LeasingTemplateID						INT
					
	DECLARE @CountID							INT						DECLARE	@ErrorMessage							VARCHAR(255)
	
	SELECT	@ContractStatusID = ContractStatusID						
		FROM GenLeasingContracts 
	WHERE ID = @ID

		IF @ContractStatusID =  'Requsted' 
	BEGIN


 		UPDATE GenLeasingContracts
			SET ContractStatusID = 'Approved' 
		WHERE ID = @ID
		
	END

END



-- SQL_STORED_PROCEDURE GenLeasingContracts_FirstApprove

-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: < 12/10/2021>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingContracts_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ContractStatusID					VARCHAR(50)				DECLARE @Code									VARCHAR(50)	
	DECLARE @LeasingContractseqID				INT						DECLARE @TechnicalSpecificationTemplateID				INT
	DECLARE @ContractDate						DATE					DECLARE @LeasingContractID								INT
	DECLARE @LeasingContractTransID				INT
	
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE @VehicleID								INT
	DECLARE @TaxGroupID							INT						DECLARE @PeriodValue							DECIMAL(18,6)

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

	DECLARE @EquipmentID						INT						DECLARE @EquipmentTypeID						VARCHAR (255)					
	DECLARE	@EquipmentCode						VARCHAR (255)			DECLARE @LeasingTemplateID						INT
					
	DECLARE @CountID							INT						DECLARE	@ErrorMessage							VARCHAR(255)
	DECLARE @TransCount							INT
	
	SELECT	@ContractStatusID = ContractStatusID	,		@ContractDate	  =	ContractDate
		FROM GenLeasingContracts 
	WHERE ID = @ID

	IF @ContractStatusID = 'Created'
	BEGIN

	SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingContractsTrans
		WHERE LeasingContractID		= @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @ErrorMessage = ' There is no transactions '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لا يوجد أي معاملات '

			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END
		ELSE

 		UPDATE GenLeasingContracts
			SET ContractStatusID = 'Requsted' 
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = ' Status should Be Created ' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون منشأة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GenLeasingContracts_Reject



-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: < 12/10/2021>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingContracts_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ContractStatusID					VARCHAR(50)				DECLARE @Code									VARCHAR(50)	
	DECLARE @LeasingContractseqID				INT						DECLARE @TechnicalSpecificationTemplateID				INT
	DECLARE @ContractDate						DATE					DECLARE @LeasingContractID								INT
	DECLARE @LeasingContractTransID				INT
	
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE @VehicleID								INT
	DECLARE @TaxGroupID							INT						DECLARE @PeriodValue							DECIMAL(18,6)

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

	DECLARE @EquipmentID						INT						DECLARE @EquipmentTypeID						VARCHAR (255)					
	DECLARE	@EquipmentCode						VARCHAR (255)			DECLARE @LeasingTemplateID						INT
					
	DECLARE @CountID							INT						DECLARE	@ErrorMessage							VARCHAR(255)
	
	SELECT	@ContractStatusID = ContractStatusID							
		FROM GenLeasingContracts 
	WHERE ID = @ID

		IF @ContractStatusID IN( 'Requested',  'Created', 'Fetched')
	BEGIN

 		UPDATE GenLeasingContracts
			SET ContractStatusID = 'Rejected' 
		WHERE ID = @ID
	
	END
	
END



-- SQL_STORED_PROCEDURE GenLeasingContracts_SendSecretCode

-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingContracts_SendSecretCode]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ContractStatusID				VARCHAR(50)				DECLARE @Code						VARCHAR(50)	
	DECLARE @OtpCode						INT						DECLARE @UserName					VARCHAR(50)
	DECLARE @ContractDate					DATE					DECLARE @Date						DATE	
	DECLARE	@CustomerName					VARCHAR(255)
	DECLARE @SMSCode						VARCHAR(255)			DECLARE	@Mobile						VARCHAR(50)
	DECLARE @OTPLogCount					INT						DECLARE @TransStatusID				Varchar(50)							
	DECLARE	@ErrorMessage					VARCHAR(255)			DECLARE @CustID						INT

	SELECT	@CustID			= CustID		,  @OtpCode = OtpCode	, 
			@ContractDate	= ContractDate 			
		FROM GenLeasingContracts
	WHERE ID = @ID

	IF ISNULL(@CustID , '') = '' 
	BEGIN

		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ادخال العميل  ' 
		ELSE
			SET @ErrorMessage = 'Please Enter the Customer  ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	SELECT	@Mobile		  = Mobile		,
			@CustomerName = DescriptionEn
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

		SELECT @OTPLogCount = COUNT(ID)
			FROM SysOtpLogs
		WHERE ReferenceTableName = 'GenLeasingContracts'
		AND ReferenceRecordID	 = @ID 
		AND ReferenceUserID		 = @CustID

		IF @OTPLogCount IS NOT NULL
		BEGIN

			UPDATE SysOtpLogs
				SET LogStatusID	= 'Closed'
			WHERE ReferenceTableName	= 'GenLeasingContracts'
			AND ReferenceRecordID		= @ID 
			AND ReferenceUserID			= @CustID 
		END
 
  			SET @SMSCode = (SELECT SUBSTRING( CONVERT(varchar(255), NEWID()), 0, 5))
			SET @Date	 = GETDATE ()

		SELECT @UserName = UserName 
			FROM SysUser 
		WHERE ID = @UserID

		EXECUTE SysOtpLogs_CreateAutomatic
		 @CompanyID		, 'Created'		,'GenLeasingContracts'	, 
		 @ID			, 'Customer'	, @CustomerName			, 
		 @CustID		, @Date			, @Mobile				, 
		 @SMSCode		, NULL			, NULL					,
		 @UserID		, @UserName	
		
	END
			
END
			
			




			


-- SQL_STORED_PROCEDURE GenLeasingContracts_Validate



-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: < 12/10/2021>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingContracts_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @LeasingContractseqID				INT						DECLARE @TechnicalSpecificationTemplateID		INT
	DECLARE @ContractDate						DATE					DECLARE @LeasingContractID						INT
	DECLARE @LeasingContractTransID				INT						DECLARE @CustID									INT
	DECLARE @OtpCode							VARCHAR(50)				
	DECLARE @SentSMSCode						VARCHAR(50)				DECLARE @SentEmailCode							VARCHAR(50)
	DECLARE @CountID							INT						DECLARE	@ErrorMessage							VARCHAR(255)
	
	SELECT	@OtpCode = OtpCode		, @CustID = CustID	
		FROM GenLeasingContracts 
	WHERE ID = @ID


	IF @OtpCode	IS NOT NULL 
	BEGIN 

		SELECT	@SentSMSCode	= SentSMSCode	,
				@SentEmailCode	= SentEmailCode
			FROM SysOtpLogs
		WHERE ReferenceTableName = 'GenLeasingContracts'
		  AND ReferenceRecordID	 = @ID 
		  AND ReferenceUserID	 = @CustID

		IF @SentSMSCode <> @OtpCode
		BEGIN

			SET @ErrorMessage = 'The code you entered is different from the code sent to you'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرمز الذي ادخلته مختلف عن الرمز المرسل اليك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE
		IF @SentEmailCode <> @OtpCode
		BEGIN

			SET @ErrorMessage = 'The code you entered is different from the code sent to you'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرمز الذي ادخلته مختلف عن الرمز المرسل اليك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE
	IF @OtpCode IS NULL
	BEGIN

		SET @ErrorMessage = 'Send the OTP code to the customer'

		IF @LanguageID = 2
			SET @ErrorMessage = 'قم بإرسال رمز التحقق للعميل'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END



-- SQL_STORED_PROCEDURE GenLeasingContractsTrans_Create
-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: < 10/10/2021>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingContractsTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransStatusID					VARCHAR(50)					DECLARE @Code									VARCHAR(50)	
	DECLARE @LeasingContractseqID				INT						DECLARE @TechnicalSpecificationTemplateID		INT
	DECLARE @ContractDate						DATE					DECLARE @LeasingContractID						INT
	DECLARE @LeasingContractTransID				INT
	
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE @VehicleID								INT
	DECLARE @TaxGroupID							INT						DECLARE @PeriodValue							DECIMAL(18,6)

	DECLARE @DiscountTypeID						INT
	DECLARE	@ManualDiscount						BIT						DECLARE	@DiscountPercentage_DiscountType		DECIMAL(18,6)
	DECLARE @DiscountPerUnit					DECIMAL(18,6)			DECLARE	@DiscountTotal							DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)
	DECLARE @DiscountPercentage					DECIMAL(18,6)			

	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)

	DECLARE	@NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)			DECLARE	@TotalTax								DECIMAL(18,6)

	DECLARE	@CurrencyID							VARCHAR(4)				DECLARE	@MainCurrencyID							VARCHAR(4)
	DECLARE	@ExchangeRate						DECIMAL(18,6)			DECLARE @AgreementTotalAmount					DECIMAL(18,6)

	DECLARE @AvailableToPromiseDate				DATE					DECLARE @StarDate								DATE

	DECLARE @EquipmentID						INT						DECLARE @EquipmentTypeID						VARCHAR (255)
	DECLARE	@EquipmentCode						VARCHAR (255)			DECLARE @LeasingTemplateID						INT

	DECLARE @TransCount							INT						DECLARE	@ErrorMessage							VARCHAR(255)

	SELECT	@Amount				= ISNULL(Amount		 , 0)	, @DiscountPerUnit			= ISNULL(DiscountPerUnit	, 0)	,
			@PeriodValue		= ISNULL(PeriodValue , 0)	, @DiscountPercentage		= ISNULL(DiscountPercentage	, 0)	,
			@LeasingContractID	= LeasingContractID			, @EquipmentID				= EquipmentID						,
			@EquipmentCode		= EquipmentCode				, @EquipmentTypeID			= EquipmentTypeID					,
			@TransStatusID		= TransStatusID				, @CurrencyID				= CurrencyID						,
			@ExchangeRate		= ISNULL(ExchangeRate, 0)	, @MainCurrencyID			= MainCurrencyID
		FROM GenLeasingContractsTrans
	WHERE ID = @ID

	SELECT @StarDate = StartDate
		FROM GenLeasingContracts
	WHERE ID = @LeasingContractID

	---##Check the equipment if it is available or not---

	SELECT @AvailableToPromiseDate = MAX(EndDate)
		FROM GenLeasingContractsTrans T
			INNER JOIN GenLeasingContracts H ON H.ID = T.LeasingContractID
	WHERE EquipmentTypeID		 = @EquipmentTypeID
	  AND EquipmentID			 = @EquipmentID
	  AND T.LeasingContractID	<> @LeasingContractID
	  AND H.ContractStatusID	 = 'Approved'
	GROUP BY EquipmentTypeID , EquipmentID 
	
	UPDATE GenLeasingContractsTrans
		SET AvailableToPromiseDate = ISNULL(@AvailableToPromiseDate , @StarDate)
	WHERE EquipmentTypeID	= @EquipmentTypeID
		AND EquipmentID		= @EquipmentID

	---#END Check---

	IF ISNULL(@Amount , 0 ) <= 0
	BEGIN

		SET @Amount				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END

	IF ISNULL(@PeriodValue , 0 ) <= 0
	BEGIN

		SET	@PeriodValue				= 0
		SET	@NetTotalBeforeDiscount		= 0
		SET	@DiscountTotal				= 0
		SET	@NetTotalAfterDiscount		= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount * @PeriodValue
	SET @NetTotalBeforeDiscount	= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount, @CurrencyID	, -1)

	IF @DiscountPercentage > 0
		SET @DiscountPerUnit = 0

	IF @Amount > 0 AND @PeriodValue > 0
	BEGIN

		IF @DiscountPerUnit > 0
		BEGIN
		
			IF @DiscountPerUnit > @Amount OR @DiscountPerUnit < 0
				SET @DiscountPerUnit = 0

			SET @DiscountPercentage = @DiscountPerUnit * 100 / @Amount
			SET @DiscountTotal		= @DiscountPerUnit * @PeriodValue
			
		END

		ELSE IF @DiscountPercentage > 0
		BEGIN

			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
				SET @DiscountPercentage = 0

			SET @DiscountPerUnit	= @Amount					* @DiscountPercentage / 100
			SET @DiscountTotal		= @NetTotalBeforeDiscount	* @DiscountPercentage / 100

		END

	END

	--- #Round ---

	IF ABS(@DiscountPerUnit)				< 0.0000001 SET @DiscountPerUnit = 0
	SET	@DiscountPerUnit					= CAST (@DiscountPerUnit AS DECIMAL(18,6))

	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal, @CurrencyID	, -1)

	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - ISNULL(@DiscountTotal, 0)

	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID	, -1)

	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID	, -1)

	IF ISNULL(@DiscountTotal,0) > @NetTotalBeforeDiscount
	BEGIN
		
		SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

	UPDATE GenLeasingContractsTrans
		SET Amount								= ISNULL(@Amount							, 0)	,
			PeriodValue							= ISNULL(@PeriodValue						, 0)	,
			NetTotalBeforeDiscount				= ISNULL(@NetTotalBeforeDiscount			, 0)	,
			DiscountPercentage					= ISNULL(@DiscountPercentage				, 0)	,
			DiscountPerUnit						= ISNULL(@DiscountPerUnit					, 0)	,
			DiscountTotal						= ISNULL(@DiscountTotal						, 0)	,
			NetTotalAfterDiscount				= ISNULL(@NetTotalAfterDiscount				, 0)	,
			TaxAmount							= 0													,
			NetTotalAfterTax					= ISNULL(@NetTotalAfterDiscount				, 0)	,
			MainCurrencyTotalTax				= 0													,
			MainCurrencyNetTotalAfterDiscount	= ISNULL(@MainCurrencyNetTotalAfterDiscount	, 0)	,
			MainCurrencyNetTotalAfterTax		= ISNULL(@MainCurrencyNetTotalAfterDiscount	, 0)
	WHERE ID = @ID
	
------- INSERT TechnicalSpecifications ----

	IF @EquipmentTypeID = 'FA'
	BEGIN

		SELECT @LeasingTemplateID = LeasingTemplateID
			FROM FATable
		WHERE ID = @EquipmentID

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingContractsTechnicalSpecifications 
		WHERE LeasingContractTransID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			INSERT INTO GenLeasingContractsTechnicalSpecifications
				(	CompanyID		, LeasingContractID		, LeasingContractTransID	,
					DescriptionEn	, DescriptionAr			, SpecificationValue		, Note )
			SELECT	@CompanyID		, @LeasingContractID	, @ID						,
					DescriptionEn	, DescriptionAr			, NULL						, NULL
				FROM GenLeasingTechnicalSpecificationTemplateTrans
			WHERE TemplateID = @LeasingTemplateID

		END

	END

END


-- SQL_STORED_PROCEDURE GenLeasingDelivery_Clear

CREATE PROCEDURE [dbo].[GenLeasingDelivery_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT  @TransactionStatusID = TransactionStatusID
		FROM GenLeasingDelivery
	WHERE ID =@ID
		
	IF @TransactionStatusID = 'Fetched'
	BEGIN

		DELETE FROM GenLeasingDeliveryTrans
			WHERE DeliveryID = @ID

		Update GenLeasingDelivery
			SET	TransactionStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة الحركات'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END	



-- SQL_STORED_PROCEDURE GenLeasingDelivery_Create



CREATE PROCEDURE [dbo].[GenLeasingDelivery_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR(50)				DECLARE @TransactionDate				DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID			INT		

	DECLARE @SelectFlag					BIT						DECLARE @DeliveryID						INT

	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID				VARCHAR (255)					
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID				INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID						INT
	
	DECLARE @CountID					INT						DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@Code					= Code					, @TransactionDate		= TransactionDate	,
			@TransactionStatusID	= TransactionStatusID	, @LeasingContractID	= LeasingContractID

		FROM GenLeasingDelivery
	WHERE ID =@ID

	IF @TransactionStatusID =  'Created'
	BEGIN

		IF @Code = '****'
		BEGIN
	
			SELECT @LeasingDeliverySeqID  = LeasingDeliverySeqID
				FROM AdminParameter
			WHERE ID = 1
			
			IF  @LeasingDeliverySeqID  IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Delivery  Contract Sequence Is Not Defined In Admin  Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم توصيل الايجار غير معرف فى متغيرات الشئون الاداريه' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@LeasingDeliverySeqID		,
													@CompanyID					, @TransactionDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GenLeasingDelivery
				SET Code = @Code
			WHERE ID = @ID

		END

		EXECUTE GenLeasingDelivery_Fetch @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END

END



-- SQL_STORED_PROCEDURE GenLeasingDelivery_Fetch


CREATE PROCEDURE [dbo].[GenLeasingDelivery_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR(50)				DECLARE @TransactionDate				DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID			INT		

	DECLARE @SelectFlag					BIT						DECLARE @DeliveryID						INT

	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID				VARCHAR (255)					
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID				INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID						INT
	
	DECLARE @CountID					INT						DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@Code					= Code					, @TransactionDate		= TransactionDate	,
			@TransactionStatusID	= TransactionStatusID	, @LeasingContractID	= LeasingContractID
		FROM GenLeasingDelivery
	WHERE ID = @ID

	IF @TransactionStatusID = 'Created'
	BEGIN

		DELETE GenLeasingDeliveryTrans
			WHERE DeliveryID = @ID

		INSERT INTO GenLeasingDeliveryTrans  
			(	CompanyID			, DeliveryID				,
				LeasingContractID	, LeasingContractTransID	,
				SelectFlag			, EquipmentTypeID			, EquipmentCode			,
				EquipmentID			, DescriptionEn				, DescriptionAr			)
		SELECT	@CompanyID			, @ID						,
				LeasingContractID	, ID						,
				0					, EquipmentTypeID			, EquipmentCode			,
				EquipmentID			, DescriptionEn				, DescriptionAr
			FROM GenLeasingContractsTrans CTS
		WHERE LeasingContractID	= @LeasingContractID
		  AND TransStatusID		= 'Created'
		  AND NOT EXISTS(SELECT 1
							FROM GenLeasingDeliveryTrans GLST
									INNER JOIN GenLeasingDelivery GLD ON GLD.ID = GLST.DeliveryID
								WHERE CTS.ID = GLST.LeasingContractTransID
								  AND GLD.TransactionStatusID NOT IN ('Rejected','Approved'))
		
		UPDATE GenLeasingDelivery
			SET TransactionStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END



-- SQL_STORED_PROCEDURE GenLeasingDelivery_FinalApprove

CREATE PROCEDURE [dbo].[GenLeasingDelivery_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR (50)			DECLARE @TransactionDate		DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID	INT	

	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID		VARCHAR (255)
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID		INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID				INT

	DECLARE @TransCount					INT						DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT	@TransactionStatusID	= TransactionStatusID	,
			@TransactionDate		= TransactionDate 
		FROM GenLeasingDelivery
	WHERE ID = @ID

	IF @TransactionStatusID = 'Requested'
	BEGIN

		DELETE GenLeasingDeliveryTrans
			WHERE DeliveryID				= @ID
			  AND ISNULL (SelectFlag , 0)	= 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingDeliveryTrans
		WHERE DeliveryID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @ErrorMessage = 'There is no transactions '

			IF @LanguageID = 2
				SET @ErrorMessage = ' لا يوجد أي معاملات'

			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END

		UPDATE LCT
			SET	TransStatusID	= 'Delivered'		,
				ActualStartDate = @TransactionDate
			FROM  GenLeasingContractsTrans LCT
					INNER JOIN GenLeasingDeliveryTrans LDT ON LDT.LeasingContractTransID = LCT.ID
		WHERE LDT.DeliveryID = @ID

		UPDATE FA
			SET	AvailabilityStatusID = 'Available'
			FROM FATable FA
					INNER JOIN GenLeasingReceiveTrans LDT ON LDT.EquipmentID = FA.ID
		WHERE LDT.ReceiveID			= @ID
		  AND LDT.EquipmentTypeID	= 'FA'

		UPDATE GenLeasingDelivery
			SET TransactionStatusID = 'Approved' 
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenLeasingDelivery_FirstApprove


CREATE PROCEDURE [dbo].[GenLeasingDelivery_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR (50)			DECLARE @TransactionDate			DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID		INT	

	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID			VARCHAR (255)					
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID			INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID					INT
	
	DECLARE @TransCount					INT						DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@TransactionStatusID	= TransactionStatusID	,
			@TransactionDate		= TransactionDate
		FROM GenLeasingDelivery
	WHERE ID = @ID

	IF @TransactionStatusID = 'Fetched'
	BEGIN
		
		DELETE GenLeasingDeliveryTrans
			WHERE DeliveryID	= @ID
			  AND SelectFlag	= 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingDeliveryTrans
		WHERE DeliveryID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @ErrorMessage = ' There is no transactions '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لا يوجد أي معاملات '

			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END
		ELSE

 		UPDATE GenLeasingDelivery
			SET TransactionStatusID  = 'Requested' 
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = ' Status should Be Fetched ' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مستوردة البيانات ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END
	
END



-- SQL_STORED_PROCEDURE GenLeasingDelivery_SendSecretCode

-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingDelivery_SendSecretCode]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(50)				DECLARE @TransactionDate				DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID			INT		
	DECLARE @OtpCode					INT						DECLARE @UserName						VARCHAR(50)
	DECLARE @SelectFlag					BIT						DECLARE @DeliveryID						INT
	DECLARE @CustID						INT						DECLARE @SMSCode						VARCHAR(255)
					
	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID				VARCHAR (255)					
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID				INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID						INT
	DECLARE	@Mobile						VARCHAR(50)
	DECLARE @OTPLogCount				INT						DECLARE	@ErrorMessage					VARCHAR(255)
	DECLARE @StartDate					DATETIME				DECLARE @EndDate						DATETIME
	DECLARE @AvailableToPromiseDate		DATETIME				DECLARE @PeriodTypeID					VARCHAR(50)
	DECLARE @Date						TIME					DECLARE @CustomerName					VARCHAR(255)

	SELECT	@Code					= Code					, @TransactionDate		= TransactionDate	,
			@TransactionStatusID	= TransactionStatusID	, @LeasingContractID	= LeasingContractID
		FROM GenLeasingDelivery
	WHERE ID = @ID

	SELECT	@CustID		= CustID	
		FROM GenLeasingContracts
	WHERE ID = @LeasingContractID

	IF ISNULL(@CustID , '') = '' 
	BEGIN

		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ادخال العميل  ' 
		ELSE
			SET @ErrorMessage = 'Please Enter the Customer  ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	SELECT	@Mobile			= Mobile		,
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

		SELECT @OTPLogCount = COUNT(ID) 
			FROM SysOtpLogs
		WHERE ReferenceTableName	= 'GenLeasingDelivery'
		AND ReferenceRecordID		= @ID 
		AND ReferenceUserID			= @CustID

		IF @OTPLogCount IS NOT NULL
		BEGIN

			UPDATE SysOtpLogs
				SET LogStatusID	= 'Closed'
			WHERE ReferenceTableName	= 'GenLeasingDelivery'
			AND ReferenceRecordID		= @ID 
			AND ReferenceUserID			= @CustID 

		END

  			SET @SMSCode	= (SELECT SUBSTRING( CONVERT(varchar(255), NEWID()), 0, 5))
			SET @Date		= GETDATE()

		SELECT @UserName = UserName 
			FROM SysUser 
		WHERE ID = @UserID

		EXECUTE SysOtpLogs_CreateAutomatic
		 @CompanyID		, 'Created'			,'GenLeasingDelivery'	, 
		 @ID			, 'Customer'		, @CustomerName			, 
		 @CustID		, @Date				, @Mobile				, 
		 @SMSCode		, NULL				, NULL					,
		 @UserID		, @UserName	

	END

END








	
	

		


			

			








-- SQL_STORED_PROCEDURE GenLeasingDelivery_Validate

-- =============================================
-- Author:		<M_alabade,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenLeasingDelivery_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(50)				DECLARE @TransactionDate				DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID			INT	

	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID				VARCHAR (255)
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID				INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID						INT
	DECLARE @SentSMSCode				VARCHAR(50)				DECLARE @SentEmailCode					VARCHAR(50)
	DECLARE @CustID						INT
	DECLARE @TransCountID				INT						DECLARE @OtpCode						VARCHAR(50)
	DECLARE @CountID					INT						DECLARE	@ErrorMessage					VARCHAR(255)
	DECLARE @StartDate					DATETIME				DECLARE @EndDate						DATETIME
	DECLARE @AvailableToPromiseDate		DATETIME				DECLARE @PeriodTypeID					VARCHAR(50)

	SELECT	@Code					= Code					, @TransactionDate		= TransactionDate	,
			@TransactionStatusID	= TransactionStatusID	, @LeasingContractID	= LeasingContractID ,
			@OtpCode				= OtpCode
		FROM GenLeasingDelivery
	WHERE ID = @ID

	--##Validate _EquiAvailableToPromiseDate_Equipment

	DECLARE GenLeasingContractsTrans CURSOR FOR 

	SELECT EquipmentTypeID , EquipmentID
		FROM GenLeasingContractsTrans
	WHERE LeasingContractID = @LeasingContractID

	OPEN GenLeasingContractsTrans 
	FETCH NEXT FROM GenLeasingContractsTrans INTO @EquipmentTypeID , @EquipmentID

	WHILE @@FETCH_STATUS = 0 
	BEGIN

		SELECT	@EndDate = EndDate 
			FROM GenLeasingContracts LC
				INNER JOIN GenLeasingContractsTrans LCT ON LC.ID = LCT.LeasingContractID
		WHERE LCT.LeasingContractID = @LeasingContractID
		  AND EquipmentTypeID		= @EquipmentTypeID
		  AND EquipmentID			= @EquipmentID	
		  
		SET @TransCountID = 0

		SELECT @TransCountID = COUNT(LCT.ID) 
			FROM GenLeasingContractsTrans LCT
		 INNER JOIN GenLeasingContracts LC ON LC.ID = LCT.LeasingContractID
		WHERE LCT.LeasingContractID <> @LeasingContractID
		  AND EquipmentTypeID		= @EquipmentTypeID
		  AND EquipmentID			= @EquipmentID
		  AND TransStatusID			= 'Delivered'
		 
		IF ISNULL(@TransCountID, 0) > 0
		BEGIN

			SET @ErrorMessage = 'This equipment is not available now, it will be available on the date:'+ CONVERT (VARCHAR(20) , @EndDate)
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'هذه المعدات غير متاحة الان , ستكون متاحة في تاريخ :' + CONVERT (VARCHAR(20) , @EndDate)
				
			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END

		FETCH NEXT FROM GenLeasingContractsTrans INTO @EquipmentTypeID , @EquipmentID

	END

	CLOSE GenLeasingContractsTrans 
	DEALLOCATE GenLeasingContractsTrans

		--##END Validate---

	--- ##Validate_OTP

	SELECT @CustID = CustID
		FROM GenLeasingContracts
	WHERE ID = @LeasingContractID

	IF @OtpCode	IS NOT NULL
	BEGIN 

		SELECT	@SentSMSCode	= SentSMSCode	,
				@SentEmailCode	= SentEmailCode
			FROM SysOtpLogs
		WHERE ReferenceTableName = 'GenLeasingContracts'
		  AND ReferenceRecordID	 = @ID 
		  AND ReferenceUserID	 = @CustID

		IF @SentSMSCode	<> @OtpCode
		BEGIN

			SET @ErrorMessage = 'The code you entered is different from the code sent to you'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرمز الذي ادخلته مختلف عن الرمز المرسل اليك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @SentEmailCode <> @OtpCode
		BEGIN

			SET @ErrorMessage = 'The code you entered is different from the code sent to you'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرمز الذي ادخلته مختلف عن الرمز المرسل اليك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END

	ELSE IF @OtpCode IS  NULL
	BEGIN

		SET @ErrorMessage = 'Send the OTP code to the customer'

		IF @LanguageID = 2
			SET @ErrorMessage = 'قم بإرسال رمز التحقق للعميل'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END








	
	

		


			

			








-- SQL_STORED_PROCEDURE GenLeasingInvoices_Create


CREATE   PROCEDURE [dbo].[GenLeasingInvoices_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @TransCode									VARCHAR(50)
	DECLARE	@TransStatusID								VARCHAR(50)				DECLARE	@TransDate							DATE
	DECLARE	@CustID										INT						DECLARE	@InvoiceSeqID						INT
	DECLARE	@CustPostingProfileID						INT

	DECLARE	@ReceiptMethodID							INT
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

	SELECT	@TransCode				= Code							,
			@TransStatusID			= InvoiceStatusID				, @TransDate					= InvoiceDate					, 
			@ReceiptAmount			= ISNULL(ReceiptAmount , 0)		, @CustID					= CustID					,
			@ReceiptMethodID		= ReceiptMethodID				,
			@ReceiptMethodTypeID	= ReceiptMethodTypeID			, @ReceiptAccountID			= ReceiptAccountID			,
			@ReceiptAccountTypeID	= ReceiptAccountTypeID			, @ReceiptAccountCode		= ReceiptAccountCode		,
			@CurrencyID				= CurrencyID					, @ExchangeRate				= ExchangeRate				, 
			@MainCurrencyID			= MainCurrencyID				
		FROM GenLeasingInvoices
	WHERE ID = @ID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @TransStatusID = 'Created'
	BEGIN

		IF @TransCode = '****'
		BEGIN

			SELECT @InvoiceSeqID = LeasingInvoiceSeqID
				FROM AdminParameter
			WHERE ID = 1
		
			IF 	@InvoiceSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Leasing Invoice  sequence is not defined in gym parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل فواتير  غير معرف فى متغيرات الشئون الاداريه' 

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
	
			UPDATE GenLeasingInvoices
				SET Code = @TransCode
			WHERE ID = @ID
	
		END

		END 
		END 
	--	IF @CustID IS NULL
	--	BEGIN

	--		SET @ErrorMessage = 'Customer ID is not defined'
			
	--		IF @LanguageID = 2
	--			SET @ErrorMessage = 'رقم العميل غير معرف'

	--		RAISERROR(@ErrorMessage , 18 , 1)
	--		RETURN

	--	END

	--	-- ### ### Currency ### ### Start
	--	BEGIN
		
	--		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
	--		IF @CurrencyID IS NULL
	--		BEGIN

	--			SET @ErrorMessage = ' Currency iS NULL ' 
				
	--			IF @LanguageID = 2
	--			 SET @ErrorMessage = ' لاتوجد عملة '

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END
	
	--		IF @MainCurrencyID IS NULL
	--		BEGIN

	--			SET @ErrorMessage = ' Main currency iS NULL ' 
				
	--			IF @LanguageID = 2
	--				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END

	--		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @TransDate)

	--		IF ISNULL(@ExchangeRate , 0) = 0
	--		BEGIN
			
	--			SET @ErrorMessage = ' Exchange rate iS NULL or equal zero '
				
	--			IF @LanguageID = 2
	--				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END

	--		UPDATE GymInvoices
	--			SET CurrencyID		= @CurrencyID		,
	--				MainCurrencyID	= @MainCurrencyID	,
	--				ExchangeRate	= @ExchangeRate		
	--		WHERE ID = @ID

	--	END
	--	-- ### ### Currency ### ### END

	--	EXECUTE GymInvoices_Fetch @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	--END

	---- ### #### ##### Receipts ### #### ##### START
	--BEGIN
		
	--	SET @TransCount	= 0

	--	SELECT @TransCount	= COUNT(ID)
	--		FROM GymInvoiceReceiptTrans
	--	WHERE InvoiceID = @ID

	--	IF ISNULL(@TransCount, 0) > 0
	--	BEGIN

	--		SET @TransCount	= 0

	--		SELECT @TransCount = COUNT(ID)
	--			FROM GymInvoiceReceiptTrans
	--		WHERE InvoiceID			= @ID
	--		  AND ReceiptCurrencyID <> @CurrencyID
			
	--		IF ISNULL(@TransCount, 0) > 0
	--		BEGIN

	--			SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

	--			IF @LanguageID = 2
	--				SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END

	--		DECLARE GymInvoiceReceiptTrans CURSOR FOR  
	--			SELECT ID
	--				FROM GymInvoiceReceiptTrans
	--					WHERE InvoiceID = @ID

	--		OPEN GymInvoiceReceiptTrans

	--		FETCH NEXT FROM GymInvoiceReceiptTrans INTO @TransID
			
	--		WHILE @@FETCH_STATUS = 0
	--		BEGIN
			
	--			EXECUTE GymInvoiceReceiptTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID
			
	--			FETCH NEXT FROM GymInvoiceReceiptTrans INTO @TransID
			
	--		END

	--		CLOSE GymInvoiceReceiptTrans   
	--		DEALLOCATE GymInvoiceReceiptTrans

	--		SET @ReceiptAmount				= 0
	--		SET @MainCurrencyReceiptAmount	= 0
	--		SET @ReceiptMethodID			= NULL
	--		SET @ReceiptMethodTypeID		= NULL
	--		SET @ReceiptAccountTypeID		= NULL
	--		SET @ReceiptAccountID			= NULL
	--		SET @ReceiptAccountCode			= NULL
		
	--	END

	--	ELSE IF ISNULL(@TransCount , 0) = 0 
	--	BEGIN
			
	--		IF @ReceiptCurrencyID <> @CurrencyID
	--		BEGIN

	--			SET @ErrorMessage = 'Not supported - when the customer currency differs from the receipt currency'

	--			IF @LanguageID = 2
	--				SET @ErrorMessage = 'غير مدعم - عند اختلاف عملة العميل عن عملة الاستلام'

	--			RAISERROR(@ErrorMessage , 18 , 1)
	--			RETURN

	--		END

	--		SET @MainCurrencyReceiptAmount	= 0

	--		IF	@ReceiptMethodID			IS NOT NULL 
	--			OR @ReceiptMethodTypeID		IS NOT NULL
	--			OR @ReceiptAccountTypeID	IS NOT NULL
	--			OR @ReceiptAccountCode		IS NOT NULL
	--			OR @ReceiptAccountID		IS NOT NULL
	--			OR @ReceiptAmount			> 0
	--		BEGIN

	--			IF @ReceiptMethodID				IS NULL 
	--				OR @ReceiptMethodTypeID		IS NULL
	--				OR @ReceiptAccountTypeID	IS NULL
	--				OR @ReceiptAccountCode		IS NULL
	--				OR @ReceiptAccountID		IS NULL
	--				OR @ReceiptAmount			<= 0
	--			BEGIN

	--				SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
					
	--				IF @LanguageID = 2
	--					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

	--				RAISERROR(@ErrorMessage , 18 , 1)
	--				RETURN

	--			END

	--			-- ### ### Receipt Currency ### ### Start
	--			BEGIN

	--				IF @ReceiptCurrencyID IS NULL
	--				BEGIN

	--					SET @ErrorMessage = ' Receipt Currency iS NULL ' 
				
	--					IF @LanguageID = 2
	--					 SET @ErrorMessage = ' لاتوجد عملة '

	--					RAISERROR(@ErrorMessage , 18 , 1)
	--					RETURN

	--				END
	
	--				SET @ReceiptExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @ReceiptCurrencyID , @MainCurrencyID , 0 , @TransDate)

	--				IF ISNULL(@ReceiptExchangeRate , 0) = 0
	--				BEGIN
			
	--					SET @ErrorMessage = 'Receipt Exchange rate iS NULL or equal zero '
				
	--					IF @LanguageID = 2
	--						SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

	--					RAISERROR(@ErrorMessage , 18 , 1)
	--					RETURN

	--				END

	--			END
	--			-- ### ### Receipt Currency ### ### END

	--			SET @MainCurrencyReceiptAmount		= @ReceiptAmount * @ReceiptExchangeRate

	--			SET @MainCurrencyReceiptAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount, @MainCurrencyID, -1)

	--		END
		
	--	END

	--	DECLARE InvoiceTrans CURSOR FOR
	--		SELECT ID , ReceiptAmount , ReferenceFeesRemaining
	--			FROM GymInvoiceTrans
	--				WHERE InvoiceID					= @ID
	--				  AND ISNULL(ReceiptAmount, 0)	> 0

	--	OPEN InvoiceTrans
	--	FETCH NEXT FROM InvoiceTrans INTO @TransID , @ReceiptAmount_T , @ReferenceFeesRemaining

	--	WHILE @@FETCH_STATUS = 0
	--	BEGIN
			
	--		SET @ReceiptAmount_Temp = @ReceiptAmount_T

	--		IF @ReferenceFeesRemaining > 0
	--		BEGIN

	--			IF @ReferenceFeesRemaining >= @ReceiptAmount_Temp
	--			BEGIN

	--				SET @FeesAmountBeforeTax				= @ReceiptAmount_Temp
	--				SET @FeesAmountAfterTax					= @ReceiptAmount_Temp
	--				SET @MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)
	--				SET @MainCurrencyFeesAmountAfterTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)

	--				SET @ReceiptAmount_Temp = 0

	--			END

	--			ELSE IF @ReferenceFeesRemaining < @ReceiptAmount_Temp
	--			BEGIN

	--				SET @FeesAmountBeforeTax				= @ReferenceFeesRemaining
	--				SET @FeesAmountAfterTax					= @ReferenceFeesRemaining
	--				SET @MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(@ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)
	--				SET @MainCurrencyFeesAmountAfterTax		= DBO.Currency_GetRoundedValue(@ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)

	--				SET @ReceiptAmount_Temp = @ReceiptAmount_Temp - @ReferenceFeesRemaining

	--			END

	--			IF @ReceiptAmount_Temp > 0
	--			BEGIN

	--				SET @NetTotalBeforeTax					= @ReceiptAmount_Temp
	--				SET @NetTotalAfterTax					= @ReceiptAmount_Temp
	--				SET @MainCurrencyNetTotalBeforeTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)
	--				SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)

	--			END

	--		END
	--		ELSE
	--		BEGIN

	--			SET @NetTotalBeforeTax					= @ReceiptAmount_Temp
	--			SET @NetTotalAfterTax					= @ReceiptAmount_Temp
	--			SET @MainCurrencyNetTotalBeforeTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)
	--			SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@ReceiptAmount_Temp	* @ExchangeRate	, @MainCurrencyID	, -1)

	--		END

	--		UPDATE GymInvoiceTrans
	--			SET NetTotalBeforeTax				= ISNULL(@NetTotalBeforeTax, 0)														,
	--				TaxAmount						= 0																					,
	--				NetTotalAfterTax				= ISNULL(@NetTotalAfterTax, 0)														,
	--				MainCurrencyNetTotalBeforeTax	= ISNULL(@MainCurrencyNetTotalBeforeTax, 0)											,
	--				MainCurrencyTaxAmount			= 0																					,
	--				MainCurrencyNetTotalAfterTax	= ISNULL(@MainCurrencyNetTotalAfterTax	, 0)										,
	--				MainCurrencyReceiptAmount		= DBO.Currency_GetRoundedValue(ReceiptAmount * @ExchangeRate, @MainCurrencyID, -1)	,
	--				FeesAmountBeforeTax				= ISNULL(@FeesAmountBeforeTax, 0)													,
	--				FeesTaxAmount					= 0																					,
	--				FeesAmountAfterTax				= ISNULL(@FeesAmountAfterTax, 0)													,
	--				MainCurrencyFeesAmountBeforeTax	= ISNULL(@MainCurrencyFeesAmountBeforeTax, 0)										,
	--				MainCurrencyFeesTaxAmount		= 0																					,
	--				MainCurrencyFeesAmountAfterTax	= ISNULL(@MainCurrencyFeesAmountAfterTax, 0)
	--		WHERE ID = @TransID

	--		FETCH NEXT FROM InvoiceTrans INTO @TransID , @ReceiptAmount_T , @ReferenceFeesRemaining

	--	END

	--	CLOSE InvoiceTrans
	--	DEALLOCATE InvoiceTrans

	--END
	---- ### #### ##### Receipts ### #### ##### END

	----UPDATE GymInvoiceTrans
	----	SET NetTotalBeforeTax				= ISNULL(ReceiptAmount, 0)																			,
	----		TaxAmount						= 0																									,
	----		NetTotalAfterTax				= ISNULL(ReceiptAmount, 0)																			,
	----		MainCurrencyNetTotalBeforeTax	= DBO.Currency_GetRoundedValue(ReceiptAmount			* @ExchangeRate	, @MainCurrencyID	, -1)	,
	----		MainCurrencyTaxAmount			= 0																									,
	----		MainCurrencyNetTotalAfterTax	= DBO.Currency_GetRoundedValue(ReceiptAmount			* @ExchangeRate	, @MainCurrencyID	, -1)	,
	----		MainCurrencyReceiptAmount		= DBO.Currency_GetRoundedValue(ReceiptAmount			* @ExchangeRate	, @MainCurrencyID	, -1)	
	----		--FeesAmountBeforeTax				= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining					, @CurrencyID		, -1)	,
	----		--FeesTaxAmount					= 0																									,
	----		--FeesAmountAfterTax				= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining					, @CurrencyID		, -1)	,
	----		--MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)	,
	----		--MainCurrencyFeesTaxAmount		= 0																									,
	----		--MainCurrencyFeesAmountAfterTax	= DBO.Currency_GetRoundedValue(ReferenceFeesRemaining	* @ExchangeRate	, @MainCurrencyID	, -1)
	----WHERE InvoiceID = @ID

	--EXECUTE LedgerTaxTransactions_CreateAutomatic 	'GymInvoices_Fees'	, @ID			, NULL			,
	--												NULL				, NULL			, NULL			,
	--												NULL				, NULL			, NULL			,
	--												@CompanyID			, @UserID		, @LanguageID

	--EXECUTE LedgerTaxTransactions_CreateAutomatic 	'GymInvoices'		, @ID			, NULL			,
	--												NULL				, NULL			, NULL			,
	--												NULL				, NULL			, NULL			,
	--												@CompanyID			, @UserID		, @LanguageID

	--SELECT	@NetTotalBeforeTax					= ISNULL(SUM(NetTotalBeforeTax					) , 0)	,
	--		@TaxAmount							= ISNULL(SUM(TaxAmount							) , 0)	,
	--		@NetTotalAfterTax					= ISNULL(SUM(NetTotalAfterTax					) , 0)	,
	--		@MainCurrencyNetTotalBeforeTax		= ISNULL(SUM(MainCurrencyNetTotalBeforeTax		) , 0)	,
	--		@MainCurrencyTaxAmount				= ISNULL(SUM(MainCurrencyTaxAmount				) , 0)	,
	--		@MainCurrencyNetTotalAfterTax		= ISNULL(SUM(MainCurrencyNetTotalAfterTax		) , 0)	,
	--		@FeesAmountBeforeTax				= ISNULL(SUM(FeesAmountBeforeTax				) , 0)	,
	--		@FeesTaxAmount						= ISNULL(SUM(FeesTaxAmount						) , 0)	,
	--		@FeesAmountAfterTax					= ISNULL(SUM(FeesAmountAfterTax					) , 0)	,
	--		@MainCurrencyFeesAmountBeforeTax	= ISNULL(SUM(MainCurrencyFeesAmountBeforeTax	) , 0)	,
	--		@MainCurrencyFeesTaxAmount			= ISNULL(SUM(MainCurrencyFeesTaxAmount			) , 0)	,
	--		@MainCurrencyFeesAmountAfterTax		= ISNULL(SUM(MainCurrencyFeesAmountAfterTax		) , 0)	
	--	FROM GymInvoiceTrans
	--WHERE InvoiceID = @ID
	--  AND Checked	= 1

	--SET @NetTotalBeforeTax					= DBO.Currency_GetRoundedValue(@NetTotalBeforeTax				, @CurrencyID		, -1)
	--SET @TaxAmount							= DBO.Currency_GetRoundedValue(@TaxAmount						, @CurrencyID		, -1)
	--SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue(@NetTotalAfterTax				, @CurrencyID		, -1)
	--SET @MainCurrencyNetTotalBeforeTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalBeforeTax	, @MainCurrencyID	, -1)
	--SET @MainCurrencyTaxAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount			, @MainCurrencyID	, -1)
	--SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax	, @MainCurrencyID	, -1)

	--SET @FeesAmountBeforeTax				= DBO.Currency_GetRoundedValue(@FeesAmountBeforeTax				, @CurrencyID		, -1)
	--SET @FeesTaxAmount						= DBO.Currency_GetRoundedValue(@FeesTaxAmount					, @CurrencyID		, -1)
	--SET @FeesAmountAfterTax					= DBO.Currency_GetRoundedValue(@FeesAmountAfterTax				, @CurrencyID		, -1)
	--SET @MainCurrencyFeesAmountBeforeTax	= DBO.Currency_GetRoundedValue(@MainCurrencyFeesAmountBeforeTax	, @MainCurrencyID	, -1)
	--SET @MainCurrencyFeesTaxAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyFeesTaxAmount		, @MainCurrencyID	, -1)
	--SET @MainCurrencyFeesAmountAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyFeesAmountAfterTax	, @MainCurrencyID	, -1)

	--UPDATE GymInvoices
	--	SET NetTotalBeforeTax				= @NetTotalBeforeTax				+ @FeesAmountBeforeTax				,
	--		TotalTax						= @TaxAmount						+ @FeesTaxAmount					,
	--		NetTotalAfterTax				= @NetTotalAfterTax					+ @FeesAmountAfterTax				,
	--		MainCurrencyNetTotalBeforeTax	= @MainCurrencyNetTotalBeforeTax	+ @MainCurrencyFeesAmountBeforeTax	,
	--		MainCurrencyTotalTax			= @MainCurrencyTaxAmount			+ @MainCurrencyFeesTaxAmount		,
	--		MainCurrencyNetTotalAfterTax	= @MainCurrencyNetTotalAfterTax		+ @MainCurrencyFeesAmountAfterTax	,
	--		ExchangeRate					= @ExchangeRate															,
	--		ReceiptMethodID					= @ReceiptMethodID														,
	--		ReceiptMethodTypeID				= @ReceiptMethodTypeID													,
	--		ReceiptAccountTypeID			= @ReceiptAccountTypeID													,
	--		ReceiptAccountID				= @ReceiptAccountID														,
	--		ReceiptAccountCode				= @ReceiptAccountCode													,
	--		ReceiptAmount					= @ReceiptAmount														,
	--		ReceiptExchangeRate				= @ReceiptExchangeRate													,
	--		MainCurrencyReceiptAmount		= @MainCurrencyReceiptAmount
	--WHERE ID = @ID





-- SQL_STORED_PROCEDURE GenLeasingReceive_Clear

CREATE PROCEDURE [dbo].[GenLeasingReceive_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT  @TransactionStatusID = TransactionStatusID
		FROM GenLeasingReceive
	WHERE ID =@ID
		
	IF @TransactionStatusID = 'Fetched'
	BEGIN

		DELETE FROM GenLeasingReceiveTrans
			WHERE ReceiveID = @ID

			DELETE FROM GenLeasingReceiveTechnicalSpecifications
			WHERE ReceiveID = @ID

		Update GenLeasingReceive
			SET	TransactionStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة الحركات'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END	



-- SQL_STORED_PROCEDURE GenLeasingReceive_Create



CREATE PROCEDURE [dbo].[GenLeasingReceive_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR (50)			DECLARE @TransactionDate				DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingReceiveSeqID			INT		
						
	DECLARE @CountID					INT						DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@Code					= Code					, @TransactionDate		= TransactionDate	,
			@TransactionStatusID	= TransactionStatusID	

		FROM GenLeasingReceive
	WHERE ID =@ID

	IF @TransactionStatusID =  'Created'
	BEGIN

		IF @Code = '****'
		BEGIN
	
			SELECT @LeasingReceiveSeqID  = LeasingReceiveSeqID 
				FROM AdminParameter
			WHERE ID = 1
			
			IF  @LeasingReceiveSeqID  IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Receive  Contract Sequence Is Not Defined In Admin  Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم استلام الايجار غير معرف فى متغيرات الشئون الاداريه' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@LeasingReceiveSeqID		, 
													@CompanyID					, @TransactionDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GenLeasingReceive
				SET Code = @Code
			WHERE ID = @ID

		END

		EXECUTE GenLeasingReceive_Fetch @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END

END



-- SQL_STORED_PROCEDURE GenLeasingReceive_Fetch

CREATE PROCEDURE [dbo].[GenLeasingReceive_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR(50)				DECLARE @TransactionStatusID		VARCHAR (50)
				
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID						INT	
	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID				VARCHAR (255)					
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @SelectFlag						BIT	
	DECLARE @LeasingContractTransID		INT						DECLARE @TransID						INT
	
	DECLARE @CountID					INT						DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@TransactionStatusID	= TransactionStatusID		, @Code		= Code	,		
			@LeasingContractID		= LeasingContractID
	FROM GenLeasingReceive			
	WHERE ID = @ID

	SELECT @LeasingContractTransID = LeasingContractTransID
	FROM GenLeasingContractsTechnicalSpecifications
	WHERE LeasingContractID = @LeasingContractID

	IF @TransactionStatusID = 'Created'
	BEGIN

		DELETE GenLeasingReceiveTrans
			WHERE ReceiveID = @ID

		INSERT INTO GenLeasingReceiveTrans
			(	CompanyID			, ReceiveID					,
				LeasingContractID	, LeasingContractTransID	,
				SelectFlag			, EquipmentTypeID			, EquipmentCode			,
				EquipmentID			, DescriptionEn				, DescriptionAr			)
		SELECT	@CompanyID			, @ID												,
				LeasingContractID	, ID						,
				0					, EquipmentTypeID			, EquipmentCode			,
				EquipmentID			, DescriptionEn				, DescriptionAr
			FROM GenLeasingContractsTrans CTS
		WHERE LeasingContractID	= @LeasingContractID
		  AND TransStatusID		= 'Delivered'
			AND NOT EXISTS(SELECT 1
							FROM GenLeasingReceiveTrans GLRT
									INNER JOIN GenLeasingReceive GLR ON GLR.ID = GLRT.ReceiveID
								WHERE CTS.ID = GLRT.LeasingContractTransID
								  AND GLR.TransactionStatusID NOT IN ('Rejected','Approved'))
		
		INSERT INTO GenLeasingReceiveTechnicalSpecifications
			(	CompanyID						, ReceiveID						, ReceiveTransID	,
				LeasingContractID				, LeasingContractTransID		,
				DescriptionEn					, DescriptionAr					, Note				, 
				PreviousSpecificationValue		, CurrentSpecificationValue		)
		SELECT	@CompanyID						, ReceiveID						, LRT.ID			,
				LRT.LeasingContractID			, LRT.LeasingContractTransID	,
				LCTS.DescriptionEn				, LCTS.DescriptionAr			, Note				, 
				LCTS.SpecificationValue			, NULL
			FROM GenLeasingContractsTechnicalSpecifications LCTS
					INNER JOIN GenLeasingReceiveTrans LRT ON LCTS.LeasingContractTransID = LRT.LeasingContractTransID
		WHERE LRT.ReceiveID = @ID

		UPDATE GenLeasingReceive
			SET TransactionStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END




-- SQL_STORED_PROCEDURE GenLeasingReceive_FinalApprove

CREATE PROCEDURE [dbo].[GenLeasingReceive_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR (50)			DECLARE @TransactionDate		DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID	INT	

	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID		VARCHAR (255)
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID		INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID				INT

	DECLARE @TransCount					INT						DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT	@TransactionStatusID	= TransactionStatusID	,
			@TransactionDate		= TransactionDate
		FROM GenLeasingReceive
	WHERE ID = @ID

	IF @TransactionStatusID = 'Requested'
	BEGIN

 		UPDATE GenLeasingReceive
			SET TransactionStatusID = 'Approved' 
		WHERE ID = @ID

		DELETE GenLeasingReceiveTrans
			WHERE ReceiveID	= @ID
			  AND ISNULL (SelectFlag , 0) = 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingReceiveTrans
		WHERE ReceiveID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @ErrorMessage = 'There is no transactions '

			IF @LanguageID = 2
				SET @ErrorMessage = ' لا يوجد أي معاملات'

			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END

		UPDATE LCT
			SET	TransStatusID = 'Received' ,
				ActualEndDate = @TransactionDate
			FROM  GenLeasingContractsTrans LCT
					INNER JOIN GenLeasingReceiveTrans LRT ON LRT.LeasingContractTransID = LCT.ID
		WHERE LRT.ReceiveID = @ID

		UPDATE FA
			SET	AvailabilityStatusID = 'Available'
			FROM FATable FA
					INNER JOIN GenLeasingReceiveTrans LDT ON LDT.EquipmentID = FA.ID								
		WHERE LDT.ReceiveID			= @ID
		  AND LDT.EquipmentTypeID	= 'FA'

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE GenLeasingReceive_FirstApprove


CREATE PROCEDURE [dbo].[GenLeasingReceive_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR (50)			DECLARE @TransactionDate			DATE
	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE @LeasingDeliverySeqID		INT	

	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID			VARCHAR (255)					
	DECLARE	@EquipmentCode				VARCHAR (255)			DECLARE @LeasingTemplateID			INT
	DECLARE @LeasingContractID			INT						DECLARE @DelivaryID					INT
	
	DECLARE @TransCount					INT						DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@TransactionStatusID	= TransactionStatusID	,
			@TransactionDate		= TransactionDate
		FROM GenLeasingReceive
	WHERE ID = @ID

	IF @TransactionStatusID = 'Fetched'
	BEGIN
		
		DELETE GenLeasingReceiveTrans
			WHERE ReceiveID	= @ID
			  AND SelectFlag	= 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM GenLeasingReceiveTrans
		WHERE ReceiveID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN

			SET @ErrorMessage = ' There is no transactions '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لا يوجد أي معاملات '

			RAISERROR(@ErrorMessage,18, 2)
			RETURN

		END
		ELSE

 		UPDATE GenLeasingReceive
			SET TransactionStatusID  = 'Requested' 
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = ' Status should Be Fetched ' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مستوردة البيانات ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END
	
END



-- SQL_STORED_PROCEDURE GenLeasingReceive_SendSecretCode

CREATE PROCEDURE [dbo].[GenLeasingReceive_SendSecretCode]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE	@ErrorMessage				VARCHAR(255)
	DECLARE @OtpCode					INT						DECLARE @UserName					VARCHAR(50)
	DECLARE @CustID						INT						DECLARE @CustomerName				VARCHAR(255)
	DECLARE	@Mobile						VARCHAR(50)				DECLARE @LeasingContractID			INT
	DECLARE @Date						DATE					DECLARE @SMSCode					VARCHAR(255)
	DECLARE @OTPLogCount				INT

	SELECT	@TransactionStatusID	= TransactionStatusID		, @OtpCode = OtpCode ,
			@LeasingContractID		= LeasingContractID
		FROM GenLeasingReceive
	WHERE ID =@ID

	SELECT	@CustID	= CustID
		FROM GenLeasingContracts
	WHERE ID = @LeasingContractID

	IF ISNULL(@CustID , '') = ''
	BEGIN

		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ادخال العميل  ' 
		ELSE
			SET @ErrorMessage = 'Please Enter the Customer  ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	SELECT	@Mobile			= Mobile		,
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

		SELECT @OTPLogCount = COUNT(ID) 
			FROM SysOtpLogs
		WHERE ReferenceTableName	= 'GenLeasingReceive'
		AND ReferenceRecordID		= @ID 
		AND ReferenceUserID			= @CustID

		IF @OTPLogCount IS NOT NULL
		BEGIN

			UPDATE SysOtpLogs
				SET LogStatusID	= 'Closed'
			WHERE ReferenceTableName	= 'GenLeasingReceive'
			AND ReferenceRecordID		= @ID 
			AND ReferenceUserID			= @CustID

		END

 		SET @SMSCode	= (SELECT SUBSTRING( CONVERT(varchar(255), NEWID()), 0, 5))
		SET @Date		= GETDATE()

		SELECT @UserName = UserName 
			FROM SysUser 
		WHERE ID = @UserID

		EXECUTE SysOtpLogs_CreateAutomatic
		 @CompanyID		, 'Created'			,'GenLeasingReceive'	, 
		 @ID			, 'Customer'		, @CustomerName			, 
		 @CustID		, @Date				, @Mobile				, 
		 @SMSCode		, NULL				, NULL					,
		 @UserID		, @UserName	

	END

END



-- SQL_STORED_PROCEDURE GenLeasingReceive_Validate

CREATE PROCEDURE [dbo].[GenLeasingReceive_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TransactionStatusID		VARCHAR (50)			DECLARE	@ErrorMessage				VARCHAR(255)
	DECLARE @OtpCode					INT						DECLARE @UserName					VARCHAR(50)
	DECLARE @CustID						INT						DECLARE @CustomerName				VARCHAR(255)
	DECLARE	@Mobile						VARCHAR(50)				DECLARE @LeasingContractID			INT
	DECLARE @Date						DATE					DECLARE @SMSCode					VARCHAR(255)	
	DECLARE @OTPLogCount				INT
	DECLARE @SentSMSCode				VARCHAR(50)				DECLARE @SentEmailCode					VARCHAR(50)

	SELECT	@TransactionStatusID	= TransactionStatusID		, @OtpCode = OtpCode ,
			@LeasingContractID		= LeasingContractID
		FROM GenLeasingReceive
	WHERE ID =@ID

	SELECT	@CustID		= CustID	
		FROM GenLeasingContracts
	WHERE ID = @ID

	IF @OtpCode	IS NOT NULL 
	BEGIN 

		SELECT	@SentSMSCode	= SentSMSCode	,
				@SentEmailCode	= SentEmailCode
			FROM SysOtpLogs
		WHERE ReferenceTableName = 'GenLeasingContracts'
		  AND ReferenceRecordID	 = @ID 
		  AND ReferenceUserID	 = @CustID

		IF @SentSMSCode	  <> @OtpCode 
		BEGIN

			SET @ErrorMessage = 'The code you entered is different from the code sent to you'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرمز الذي ادخلته مختلف عن الرمز المرسل اليك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE
		IF @SentEmailCode <> @OtpCode
		BEGIN

			SET @ErrorMessage = 'The code you entered is different from the code sent to you'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرمز الذي ادخلته مختلف عن الرمز المرسل اليك'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	ELSE
	IF @OtpCode IS  NULL
	BEGIN

		SET @ErrorMessage = 'Send the OTP code to the customer'

		IF @LanguageID = 2
			SET @ErrorMessage = 'قم بإرسال رمز التحقق للعميل'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GenLeasingTimesheetJournals_Clear



CREATE PROCEDURE [dbo].[GenLeasingTimesheetJournals_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN


	DECLARE @JournalStatusID			VARCHAR (50)				
						
	DECLARE @CountID					INT						DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@JournalStatusID	= JournalStatusID	
		FROM GenLeasingTimesheetJournals
	WHERE ID =@ID

	IF @JournalStatusID = 'Fetched'
	BEGIN

		DELETE FROM GenLeasingTimesheetJournalsTrans
			WHERE JournalID = @ID

		Update GenLeasingTimesheetJournals
			SET	JournalStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب ان تكون مجلوبة الحركات'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GenLeasingTimesheetJournals_Create



CREATE PROCEDURE [dbo].[GenLeasingTimesheetJournals_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)				DECLARE @JournalStatusID					VARCHAR (50)				
	DECLARE @TransactionDate				DATE					DECLARE @LeasingTimeSheetJournalSeqID		INT

	DECLARE	@ErrorMessage					VARCHAR(255)
	
	SELECT	@JournalStatusID	= JournalStatusID	,	@Code		= Code ,
			@TransactionDate	= TransactionDate	
		FROM GenLeasingTimesheetJournals			
	WHERE ID =@ID

	IF @JournalStatusID =  'Created'
	BEGIN
	
		IF @Code = '****'
		BEGIN
	
			SELECT @LeasingTimeSheetJournalSeqID  = LeasingTimeSheetJournalSeqID
				FROM AdminParameter
			WHERE ID = 1
			
			IF  @LeasingTimeSheetJournalSeqID  IS NULL
			BEGIN
				
				SET @ErrorMessage = 'TimeSheet Journals Sequence Is Not Defined In Admin  Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقمال مجلات الزمنية للتأجير غير معرف فى متغيرات الشئون الاداريه' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END			

			EXECUTE SysSequences_GenerateSequence	@LeasingTimeSheetJournalSeqID	,
													@CompanyID						, @TransactionDate		, 
													@Code OUTPUT					, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE GenLeasingTimesheetJournals
				SET Code = @Code
			WHERE ID = @ID

			END

		EXECUTE GenLeasingTimesheetJournals_Fetch @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID

	END

END



-- SQL_STORED_PROCEDURE GenLeasingTimesheetJournals_Fetch


CREATE PROCEDURE [dbo].[GenLeasingTimesheetJournals_Fetch]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @LeasingContractID			INT						DECLARE @JournalStatusID			VARCHAR (50)
	DECLARE @FromDate					DATE					DECLARE @ToDate						DATE
	DECLARE @EquipmentID				INT						DECLARE @EquipmentTypeID			VARCHAR (255)

	DECLARE @CountID					INT						DECLARE	@ErrorMessage				VARCHAR(255)

	SELECT	@JournalStatusID	= JournalStatusID   ,	@LeasingContractID		= LeasingContractID		,
			@FromDate			= FromDate			,	@ToDate					= ToDate
		FROM GenLeasingTimesheetJournals				
	WHERE ID = @ID


	IF @JournalStatusID = 'Created'
	BEGIN

		DELETE GenLeasingTimesheetJournalsTrans
			WHERE JournalID = @ID

		INSERT INTO GenLeasingTimesheetJournalsTrans
			(	CompanyID					, JournalID					, LeasingContractID			,
				LeasingContractTransID		, EquipmentTypeID			, EquipmentCode				,
				EquipmentID					, DescriptionEn				, DescriptionAr				,
				FromDate					, ToDate					,
				PeriodValue					, PeriodTypeID				)
		SELECT	@CompanyID					, @ID						, LeasingContractID			,
				ID							, EquipmentTypeID			, EquipmentCode				,
				EquipmentID					, DescriptionEn				, DescriptionAr				,
				@FromDate					, @ToDate					,
				PeriodValue					, PeriodTypeID
			FROM GenLeasingContractsTrans LCT
		WHERE LeasingContractID	= @LeasingContractID
		  AND TransStatusID		= 'Delivered'
		  AND NOT EXISTS(SELECT 1
							FROM GenLeasingTimesheetJournalsTrans LTJT
								--WHERE LCT.ID						=		LTJT.LeasingContractTransID
								  --AND LTJ.JournalStatusID			=		'Fetched'
								WHERE EquipmentTypeID				=		LCT.EquipmentTypeID
								  AND EquipmentID					=		LCT.EquipmentID
								  AND CONVERT(DATE, FromDate)	BETWEEN		@FromDate AND @ToDate 
								  AND CONVERT(DATE, ToDate)		BETWEEN		@FromDate AND @ToDate )

		UPDATE GenLeasingTimesheetJournals
			SET JournalStatusID = 'Fetched'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenLeasingTransaction_Create


-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <
-- Description:	<Serial,,>
-- =============================================
CREATE   PROCEDURE [dbo].[GenLeasingTransaction_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransactionStatusID					VARCHAR(50)				DECLARE @Code									VARCHAR(50)	
	DECLARE @leasingTransactionSeqID				INT						DECLARE @TechnicalSpecificationTemplateID				INT
	DECLARE @TransDate								DATE				
	DECLARE @ErrorMessage							VARCHAR(500)

	
	SELECT	@Code					= Code					, @TransactionStatusID						  = TransactionStatusID		, 
			@TransDate			= TransactionDate			
		FROM GenLeasingTransactions
	WHERE ID = @ID
	
		

	IF @TransactionStatusID =  'Created'
	BEGIN

	--- Genrate code for rent contract -- 
		IF @Code = '****'
		BEGIN
	
			SELECT @leasingTransactionSeqID  = LeasingTransactionSeqID 
				FROM AdminParameter
			WHERE ID = 1
			
			IF 	@leasingTransactionSeqID  IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Leasing  Transaction  Sequence Is Not Defined In Admin  Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم حركات الايجار غير معرف فى متغيرات الشئون الاداريه' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			
			EXECUTE SysSequences_GenerateSequence	@leasingTransactionSeqID		,
													@CompanyID					, @TransDate			, 
													@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE GenLeasingTransactions
				SET Code = @Code
			WHERE ID = @ID
						
		END
		
	END


END



-- SQL_STORED_PROCEDURE GenTicket_Approve

-- =============================================
-- Author:		<Yazen,,Marwa>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Approve] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
		
	DECLARE	@TicketPriority		VARCHAR(50)				DECLARE	@TicketDueDate		DATETIME
	DECLARE	@TicketStatusID		VARCHAR(50)				DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE	@ActualDate			DATETIME
		
	SELECT	@TicketStatusID		= TicketStatusID		,
			@TicketPriority		= TicketPriorityID		,
			@TicketDueDate		= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TicketStatusID = 'InProcess'
	BEGIN
			
		UPDATE GenTickets 
			SET TicketStatusID	= 'Completed' 				
		WHERE ID = @ID

	END
	ELSE 
	BEGIN	

		IF @LanguageID = 1
			SET @ErrorMessage = 'The Ticket is not Started, Status Should be InProcess '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'التذكرة لم تبدأ ، الحالة يجب ان تكون تحت التحضير'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END


-- SQL_STORED_PROCEDURE GenTicket_Create

-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TicketPriorityID		VARCHAR(50)				DECLARE	@TicketDueDate			DATETIME
	DECLARE	@TicketStatusID			VARCHAR(50)				DECLARE	@TicketActionTypeID		VARCHAR(50)
	DECLARE @ReAssignedToUsers		VARCHAR(250)
	DECLARE @AssignedToOrgs			VARCHAR(250)			DECLARE @AssignedToUsers		VARCHAR(250)
	DECLARE @CCOrganizaions			VARCHAR(250)			DECLARE @CCEmployees			VARCHAR(250)

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT @TicketStatusID			= TicketStatusID		, @TicketPriorityID		= TicketPriorityID		,
		   @TicketDueDate			= DueDate				, @TicketActionTypeID	= TicketActionTypeID	,
		   @ReAssignedToUsers		= ReAssignedToUsers		,
		   @AssignedToOrgs			= AssignedToOrgs		, @AssignedToUsers		= AssignedToUsers		,
		   @CCOrganizaions			= CCOrganizaions		, @CCEmployees			= CCEmployees
		FROM GenTickets
	WHERE ID = @ID

	IF ISNULL(@AssignedToOrgs, '') = ''
		SET @AssignedToOrgs = NULL

	IF ISNULL(@AssignedToUsers, '') = ''
		SET @AssignedToUsers = NULL

	IF ISNULL(@ReAssignedToUsers, '') = ''
		SET @ReAssignedToUsers = NULL

	IF ISNULL(@CCOrganizaions, '') = ''
		SET @CCOrganizaions = NULL

	IF ISNULL(@CCEmployees, '') = ''
		SET @CCEmployees = NULL

	IF @TicketStatusID = 'Created'
	BEGIN 

		EXECUTE dbo.GenTicket_Log @CompanyID , @ID  , @UserID

	END

	IF @TicketStatusID = 'Sent'
	BEGIN 

		IF @TicketActionTypeID = 'ReAssign' AND @ReAssignedToUsers IS NULL
		BEGIN 

			IF @LanguageID = 1
				SET @ErrorMessage = 'Please Choose The Re Assigned User(s)'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يرجى اختيار المستخدم/ين المعاد توجيه له '

			RAISERROR(@ErrorMessage, 18, 1)
			RETURN

		END

		EXECUTE dbo.GenTicket_Log @CompanyID , @ID  , @UserID

	END

	UPDATE GenTickets
		SET AssignedToOrgs		= @AssignedToOrgs		,
			AssignedToUsers		= @AssignedToUsers		,
			ReAssignedToUsers	= @ReAssignedToUsers	,
			CCOrganizaions		= @CCOrganizaions		, 
			CCEmployees			= @CCEmployees
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE GenTicket_CreateLog
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_CreateLog] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ReturnedWebResult		VARCHAR(max)
	DECLARE	@MaxActionID			INT
	DECLARE	@ErrorMessage			VARCHAR(max)

	--SELECT	@MaxActionID =  MAX(ID) 			
	--	FROM SysActionLogs		
	--WHERE MenuID = @MenuID and RecordID = @ID  and ActionID = 89

	--SELECT	@ReturnedWebResult	= ReturnedWebResult				
	--	FROM SysActionLogs		
	--WHERE MenuID = @MenuID and RecordID = @ID  and ActionID = 89
	--and ID = @MaxActionID

    --Select specific data from the SysParseJSON
	--SELECT @ErrorMessage =  StringValue From SysParseJSON (@ReturnedWebResult) 

	--SET @ErrorMessage = ( SELECT SUBSTRING(@ReturnedWebResult, 
	--						CHARINDEX('[{"ReturnedSQL":"', @ReturnedWebResult) + LEN('[{"ReturnedSQL":"'), 
	--						CHARINDEX('"}]', @ReturnedWebResult) 
	--						- CHARINDEX('[{"ReturnedSQL":"', @ReturnedWebResult) - LEN('[{"ReturnedSQL":"')))
	--IF @ErrorMessage IS NOT NULL 
	--BEGIN
	--	--SET @ErrorMessage = 'TEST'
	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN
	--END 

	--ELSE 
	BEGIN
		EXECUTE dbo.GenTicket_Log @CompanyID , @ID  , @UserID
	END
END


-- SQL_STORED_PROCEDURE GenTicket_FinalApprove


-- =============================================
-- Author:		<Yazen,,Marwa>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TicketPriority		VARCHAR(50)				DECLARE	@TicketDueDate		DATETIME
	DECLARE	@TicketStatusID		VARCHAR(50)				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TicketStatusID		= TicketStatusID		,
			@TicketPriority		= TicketPriorityID		,
			@TicketDueDate		= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TicketStatusID IN ('Completed', 'Sent')
	BEGIN
		UPDATE GenTickets
			SET TicketStatusID = 'Closed'
		WHERE ID = @ID
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Completed or Sent'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مكتملة أو مرسلة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
		
END


-- SQL_STORED_PROCEDURE GenTicket_FirstApprove
-- =============================================
-- Author:		<Yazen,,Marwa>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TicketPriority		VARCHAR(50)				DECLARE	@TicketDueDate		DATETIME
	DECLARE	@TicketStatusID		VARCHAR(50)				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TicketStatusID		= TicketStatusID	,
			@TicketPriority		= TicketPriorityID	,
			@TicketDueDate		= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TicketStatusID = 'Created'
	BEGIN

		UPDATE GenTickets 
			SET TicketStatusID = 'Sent'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأه' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END













-- SQL_STORED_PROCEDURE GenTicket_Log
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Log] 
	@CompanyID  INT , @TicketID	INT , @UserID		INT
AS
BEGIN

	DECLARE	@TicketPriorityID		VARCHAR(50)				DECLARE	@TicketDueDate		DATETIME
	DECLARE	@TicketStatusID			VARCHAR(50)				DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE	@TicketActionTypeID		VARCHAR(50)				DECLARE @TicketNote			VARCHAR(MAX)
	DECLARE @ReAssignedToUsers		varchar(250)
	DECLARE @AssignedToUsers		varchar(250)
	DECLARE @AssignedToOrgs			varchar(250)
	DECLARE @LastAssignedToUsers	varchar(250)
	DECLARE @LastAssignedToOrgs		varchar(250)
	DECLARE @Count					INT

	SELECT @TicketStatusID		 = TicketStatusID		,
		   @TicketPriorityID	 = TicketPriorityID		,
		   @TicketDueDate		 = DueDate				,
		   @TicketActionTypeID	 = TicketActionTypeID	,
		   @ReAssignedToUsers	 = ReAssignedToUsers	,
		   @AssignedToUsers		 = AssignedToUsers		,
		   @AssignedToOrgs		 = AssignedToOrgs		,
		   @TicketNote			 = TicketNote
		FROM GenTickets
	WHERE ID = @TicketID

	IF @TicketStatusID = 'Created'
	BEGIN
		
		SET @Count = 0

		SELECT @Count = COUNT(ID)
			FROM GenTicketLogs
		WHERE TicketStatusID	= 'Created'
		  AND TicketID			= @TicketID

		IF @Count = 0
		BEGIN

			INSERT INTO GenTicketLogs
				(	CompanyID		, TicketID			, DescriptionEn			, DescriptionAr		, 
					TicketStatusID	, AssignedToOrgs	, AssignedToUsers		, CreatedUser		,
					CreatedDate		, TicketNote
				)
			VALUES
				(	@CompanyID		, @TicketID			, 'Ticket is Created '	, 'تم انشاء تذكرة '	,
					'Created'		, @AssignedToOrgs	, @AssignedToUsers		,  @UserID				, 
					GETDATE()		, @TicketNote
				)

		END

	END

	IF @TicketStatusID = 'Sent'
	BEGIN

		IF @TicketActionTypeID = 'ReAssign'
		BEGIN
			
			SET @Count = 0 

			SELECT @Count = COUNT(ID)
				FROM GenTicketLogs
			WHERE TicketStatusID = 'ReAssign'
			  AND TicketID = @TicketID

			IF @Count = 0
			BEGIN 

				INSERT INTO GenTicketLogs
					(	CompanyID		, TicketID			, DescriptionEn			, DescriptionAr						,	
						TicketStatusID	, AssignedToOrgs	, AssignedToUsers		, CreatedUser						, 
						CreatedDate		, TicketNote
					)
				VALUES
					(	@CompanyID		, @TicketID			, 'ReAssigned The Tiacket '	, 'تم اعادة توجيه التذكرة '	, 
						'ReAssign'		, ''				, @ReAssignedToUsers		,  @UserID						, 
						GetDate()		, @TicketNote
					)

			END

		END

		IF @TicketActionTypeID = 'Completed'
		BEGIN
			
			SET @Count = 0 

			SELECT @Count = COUNT(ID)
				FROM GenTicketLogs
			WHERE TicketStatusID = 'Completed'
			  AND TicketID = @TicketID

			IF @Count = 0
			BEGIN

				INSERT INTO GenTicketLogs
					(	CompanyID		, TicketID			, DescriptionEn				, DescriptionAr				, 
						TicketStatusID	, AssignedToOrgs	, AssignedToUsers			, CreatedUser				, 
						CreatedDate		, TicketNote
					)
				VALUES
					(	@CompanyID		, @TicketID			, ' Ticket Is Completed '	, 'تم الانتهاء من التذكرة '	, 
						'Completed'		, ''				, @AssignedToUsers			,  @UserID					, 
						GetDate()		, @TicketNote
					)

			END

		END

		IF @TicketActionTypeID = 'InCompleted'
		BEGIN
			
			SET @Count = 0 

			SELECT @Count = COUNT(ID)
				FROM GenTicketLogs
			WHERE TicketStatusID = 'Completed'
			  AND TicketID = @TicketID
			
			IF @Count = 0
			BEGIN 
				
				INSERT INTO GenTicketLogs
					(	CompanyID		, TicketID			, DescriptionEn		, DescriptionAr		, 
						TicketStatusID	, AssignedToOrgs	, AssignedToUsers	, CreatedUser		, 
						CreatedDate 	, TicketNote
					)
				VALUES
					(	@CompanyID		, @TicketID			, ' Ticket Is InCompleted '	, 'التذكرة لم  تنتهي '	, 
						'InCompleted'	, ''				, @AssignedToUsers			,  @UserID				, 
						GetDate()		, @TicketNote
					)

			END

		END

	END 
	
END


-- SQL_STORED_PROCEDURE GenTicket_Recall
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Recall] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TaskStatusID		VARCHAR(50)				DECLARE	@TaskDueDate		DATE
					
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TaskStatusID	= TicketStatusID	,
			@TaskDueDate	= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TaskStatusID IN('Sent', 'InProcess')
	BEGIN

		UPDATE GenTickets 
			SET TicketStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE IF @TaskStatusID = 'Completed'
	BEGIN

		UPDATE GenTickets
			SET TicketStatusID = 'InProcess'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Sent Or Completed' + @TaskStatusID
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مرسله او مكتملة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenTicket_Reject
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Priority		VARCHAR(50)				DECLARE	@DueDate		DATETIME
	DECLARE	@StatusID		VARCHAR(50)				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@StatusID	= TicketStatusID		,
			@Priority	= TicketPriorityID	,
			@DueDate	= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @StatusID IN ('Created' , 'Completed')
	BEGIN

		UPDATE GenTickets 
			SET TicketStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Created Or Completed'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون منشأه او مكتملة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	
END












-- SQL_STORED_PROCEDURE GenTicket_Return
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Return] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TaskStatusID		VARCHAR(50)				DECLARE	@TaskDueDate		DATE
					
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TaskStatusID	= TicketStatusID	,
			@TaskDueDate	= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TaskStatusID IN('Sent', 'InProcess')
	BEGIN

		UPDATE GenTickets 
			SET TicketStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE IF @TaskStatusID = 'Completed'
	BEGIN

		UPDATE GenTickets
			SET TicketStatusID = 'InProcess'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Sent Or Completed' + @TaskStatusID
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مرسله او مكتملة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenTicket_ReturnBeginStep
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TaskStatusID		VARCHAR(50)				DECLARE	@TaskDueDate		DATETIME
					
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TaskStatusID	= TicketStatusID	,
			@TaskDueDate	= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TaskStatusID IN ('Sent' , 'Completed')
	BEGIN

		UPDATE GenTickets 
			SET TicketStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Sent Or Completed'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مرسله او مكتملة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END












-- SQL_STORED_PROCEDURE GenTicket_ReturnLastStep
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_ReturnLastStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TaskStatusID		VARCHAR(50)				DECLARE	@TaskDueDate		DATE
					
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@TaskStatusID	= TicketStatusID	,
			@TaskDueDate	= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TaskStatusID = 'Sent'
	BEGIN

		UPDATE GenTickets 
			SET TicketStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Status must be Sent Or Completed' + @TaskStatusID
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مرسله او مكتملة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE GenTicket_SendToTrio

-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_SendToTrio] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN


	UPDATE GenTickets
		SET TrioTicketStatus	= 'SentToTrio'
	WHERE ID = @ID
END



-- SQL_STORED_PROCEDURE GenTicket_Start
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Start] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TicketPriorityID		VARCHAR(50)				DECLARE	@TicketDueDate		DATETIME
	DECLARE	@TicketStatusID		VARCHAR(50)				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT @TicketStatusID		= TicketStatusID		,
		   @TicketPriorityID	= TicketPriorityID ,
		   @TicketDueDate		= DueDate
		FROM GenTickets
	WHERE ID = @ID

	IF @TicketStatusID = 'Sent'
	BEGIN
		UPDATE GenTickets
			SET TicketStatusID  = 'InProcess' 
		WHERE ID = @ID
	END
	
END













-- SQL_STORED_PROCEDURE GenTicket_Update
-- =============================================
-- Author:		<Yazen,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenTicket_Update] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ReturnedWebResult		VARCHAR(max)
	DECLARE	@MaxActionID			INT
	DECLARE	@Value					VARCHAR(max)

	SELECT	@MaxActionID =  MAX(ID) 			
		FROM SysActionLogs		
	WHERE MenuID = @MenuID and RecordID = @ID  and ActionID = 72

	SELECT	@ReturnedWebResult	= ReturnedWebResult				
		FROM SysActionLogs		
	WHERE ID = @MaxActionID

    --Select specific data from the SysParseJSON
	--SELECT @Value =  StringValue From SysParseJSON (@ReturnedWebResult) 

	SET @Value = ( SELECT SUBSTRING(@ReturnedWebResult, 
							CHARINDEX('[{"TrioTicketStatus":"', @ReturnedWebResult) + LEN('[{"TrioTicketStatus":"'), 
							CHARINDEX('"}]', @ReturnedWebResult) 
							- CHARINDEX('[{"TrioTicketStatus":"', @ReturnedWebResult) - LEN('[{"TrioTicketStatus":"')))

	UPDATE GenTickets
		SET TrioTicketStatus = @Value
	WHERE ID = @ID
	

END


-- SQL_STORED_PROCEDURE GenTmsBatchDailyLogs
CREATE PROCEDURE [dbo].[GenTmsBatchDailyLogs]

AS
BEGIN

	DECLARE @GenTmsBulkDataID		INT					DECLARE @DataString				VARCHAR(MAX)
	DECLARE @TransDate				DATE				DECLARE @GymTMSID				INT

	DECLARE @UserID					VARCHAR(50)			DECLARE @UserID_Len				INT
	DECLARE @CustName				NVARCHAR(250)		DECLARE @GymSubscriptionID		INT
	DECLARE @DescriptionEn			VARCHAR(500)		DECLARE @DescriptionAr			NVARCHAR(500)

	DECLARE	@DeviceID				INT					DECLARE	@TaCode					INT
	DECLARE @Datetime				DATETIME			DECLARE @DeviceName				NVARCHAR(MAX)
	DECLARE @NumberOfCheckIn		INT

	DECLARE @GymTmsDailyLogID		INT					DECLARE @TransCount				INT

	DECLARE GenTmsBulkData CURSOR FOR
		SELECT ID , DataString , CONVERT(DATE,TransDate)
			FROM GenTmsBulkData
				WHERE SyncStatusID	= 'Created'

	OPEN GenTmsBulkData
	FETCH NEXT FROM GenTmsBulkData INTO	@GenTmsBulkDataID	, @DataString , @TransDate

	WHILE @@FETCH_STATUS = 0
	BEGIN

		SELECT	*
			INTO #DataString
			FROM OPENJSON(@DataString)
				WITH (
				ID			NVARCHAR(50)	'$.Id'			,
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

				IF @UserID IN ( SELECT ID FROM HrEmpTable )
				BEGIN

					INSERT INTO HrTmsDailyLogs
						(	CompanyID			, CompanyBranchID	, EmpID								,
							LogStatusID			, LogType			,
							LogDateTime			, ServerLogDateTime	, MapUrl							, 
							Barcode				, DeviceID			, TMSEmpCode						,
							ImportID			, TmsEmployeeID		, OfflineFlag						,
							ValidateCheck		, ValidateNote		, ValidateNoteAr					,
							Note				)

					VALUES
						(	1					, 1					, @UserID							,
							'Created'			, IIF(@TaCode IN ( 0 , 1 ) , 'CheckIn' , 'CheckOut' )	,
							@Datetime			, NULL				, NULL								,
							NULL				, @DeviceID			, NULL								,
							NULL				, NULL				, NULL								,
							NULL				, NULL				, NULL								,
							NULL				)

				END

			END

			ELSE IF @UserID LIKE 'C%'
			BEGIN

				SET @UserID_Len = LEN(@UserID)
				SET @UserID		= SUBSTRING( @UserID , 2 , @UserID_Len )

				IF @UserID IN ( SELECT ID FROM CustTable )
				BEGIN

					SELECT	@GymSubscriptionID	= ID			,
							@DescriptionEn		= DescriptionEn	,
							@DescriptionAr		= DescriptionAr
						FROM GymSubscription
					WHERE CustID				= @UserID
					  AND SubscriptionStatusID	= 'Active'

					SELECT @CustName = DescriptionEn
						FROM CustTable
					WHERE ID = @UserID

					INSERT INTO GymTmsDailyLogs
						(	CompanyID		, CustID			, CustName							,
							LogStatusID		, LogType			,
							DescriptionEn	, DescriptionAr		, GymSubscriptionID					,
							LogDate			, LogTime			, TaCode							,
							DeviceID		, DeviceName		, Note								)

					VALUES
						(	1				, @UserID			, @CustName							,
							'Created'		, IIF(@TaCode IN ( 0 , 1 ) , 'CheckIn', 'CheckOut' )	,
							@DescriptionEn	, @DescriptionAr	, @GymSubscriptionID				,
							@Datetime		, @Datetime			, @TaCode							, 
							@DeviceID		, @DeviceName		, NULL								)

					SET @GymTmsDailyLogID = SCOPE_IDENTITY()

					IF @TaCode = 1
					BEGIN

						SET @TransCount = 0

						SELECT @TransCount = COUNT(ID)
							FROM GymTMS
						WHERE CustID				= @UserID
						  AND LogStatusID			= 'CheckIn'
						  AND TaCode				= 1
						  AND CONVERT(DATE,LogDate)	= CONVERT(DATE, @Datetime)

						IF ISNULL(@TransCount,0) = 0
						BEGIN

							INSERT INTO GymTMS
								(	CompanyID			, LogStatusID		, LogDate				,
									CustID				, CustName			,
									DescriptionEn		, DescriptionAr		, NumberOfCheckIn		,
									CheckInDateTime		, CheckOutDateTime	, GymSubscriptionID		,
									TaCode				, DeviceID			, DeviceName			,
									GymTmsDailyLogID	, Note				)

							VALUES
								(	1					, 'CheckIn'			, @Datetime				,
									@UserID				, @CustName			,
									@DescriptionEn		, @DescriptionAr	, 1						,
									@Datetime			, NULL				, @GymSubscriptionID	,
									@TaCode				, @DeviceID			, @DeviceName			,
									@GymTmsDailyLogID	, NULL				)

						END

					END

					ELSE IF @TaCode = 2
					BEGIN

						UPDATE GymTmsDailyLogs
							SET LogStatusID = 'Synced'
						WHERE ID = @GymTmsDailyLogID

						SET @TransCount = 0

						SELECT @TransCount = ISNULL(COUNT(ID),0) + 1
							FROM GymTmsDailyLogs
						WHERE CustID				= @UserID
						  AND LogType				= 'CheckIn'
						  AND TaCode				= 1
						  AND CONVERT(DATE,LogDate)	= CONVERT(DATE,@Datetime)
						  AND LogStatusID			= 'Synced'

						SELECT @GymTMSID = MAX(ID)
							FROM GymTMS
						WHERE CustID						= @UserID
						  AND LogStatusID					= 'CheckIn'
						  AND TaCode						= 1
						  AND CONVERT(DATE,CheckInDateTime)	= CONVERT(DATE,@Datetime)

						SELECT @GymTmsDailyLogID = GymTmsDailyLogID
							FROM GymTMS
						WHERE ID = @GymTMSID

						SET @TransCount = IIF(ISNULL(@TransCount,1)	= 0 , 1 , @TransCount )

						UPDATE GymTMS
							SET CheckOutDateTime	= @Datetime												,
								DurationInMinutes	= DATEDIFF(MINUTE,CheckINDateTime,@Datetime)			,
								DurationInHours		= DATEDIFF(MINUTE,CheckINDateTime,@Datetime) / 60.00	,
								NumberOfCheckIn		= @TransCount										,
								LogStatusID			= 'CheckOut'
						WHERE ID = @GymTMSID

						UPDATE GymTmsDailyLogs
							SET LogStatusID = 'Synced'
						WHERE ID = @GymTmsDailyLogID

					END
					
					ELSE IF @TaCode = 0
					BEGIN
					
						SET @TransCount = 0

						SELECT @TransCount = COUNT(ID)
							FROM GymTMS
						WHERE CustID				= @UserID
						  AND LogStatusID			= 'CheckIn'
						  AND TaCode				= 0
						  AND CONVERT(DATE,LogDate)	= CONVERT(DATE,@Datetime)
						  
						SET @NumberOfCheckIn = 0

						SELECT @NumberOfCheckIn = ISNULL(COUNT(ID),0) + 1
							FROM GymTmsDailyLogs
						WHERE CustID				= @UserID
						  AND LogType				= 'CheckIn'
						  AND TaCode				= 0
						  AND CONVERT(DATE,LogDate)	= CONVERT(DATE,@Datetime)

						SET @NumberOfCheckIn = IIF(ISNULL(@NumberOfCheckIn,1) = 0 , 1 , @NumberOfCheckIn )

						IF ISNULL(@TransCount,0) = 0
						BEGIN

							INSERT INTO GymTMS
								(	CompanyID			, LogStatusID		, LogDate			,
									CustID				, CustName			,
									DescriptionEn		, DescriptionAr		, NumberOfCheckIn	,
									CheckInDateTime		, CheckOutDateTime	, GymSubscriptionID	,
									TaCode				, DeviceID			, DeviceName		,
									GymTmsDailyLogID	, Note				)

							VALUES
								(	1					, 'CheckIn'			, @Datetime				,
									@UserID				, @CustName			,
									@DescriptionEn		, @DescriptionAr	, @NumberOfCheckIn		,
									@Datetime			, @Datetime			, @GymSubscriptionID	,
									@TaCode				, @DeviceID			, @DeviceName			,
									@GymTmsDailyLogID	, NULL				)

						END

					END

				END

			END

			FETCH NEXT FROM DataString INTO	@UserID	, @Datetime	, @DeviceID	, @DeviceName	, @TaCode

		END

		CLOSE DataString
		DEALLOCATE DataString

		UPDATE GenTmsBulkData
			SET SyncStatusID = 'Synced'
		WHERE ID = @GenTmsBulkDataID

		DROP TABLE #DataString

		FETCH NEXT FROM GenTmsBulkData INTO	@GenTmsBulkDataID	, @DataString , @TransDate

	END

	CLOSE GenTmsBulkData
	DEALLOCATE GenTmsBulkData

END


-- SQL_STORED_PROCEDURE GenUsers_ActivateUser

-- =============================================
-- Author:		<Walaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[GenUsers_ActivateUser]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TrioUserID			INT					DECLARE	@StudentCode		VARCHAR(50)						
	DECLARE	@UserName			VARCHAR(150)		DECLARE	@DescriptionEn		VARCHAR(255)
	DECLARE	@Mobile				VARCHAR(255)		DECLARE @Email				VARCHAR(255)					
	DECLARE @Address			NVARCHAR(255)		DECLARE	@UserImage			VARBINARY(MAX)					
	DECLARE	@Note				NVARCHAR(255)		DECLARE	@UserGroupID		INT
	DECLARE @GenderID			INT 				DECLARE @LastUserID			INT
	DECLARE @NationalityID		VARCHAR(150)		DECLARE @Password			VARCHAR(255)
	DECLARE @DateOfBirth		DATETIME			DECLARE	@ErrorMessage		VARCHAR(255)
	
	SELECT	@TrioUserID		= TrioUserID	, @UserName 		= UserName		, 
			@UserGroupID	= UserGroupID	, @NationalityID	= NationalityID	,
			@DateOfBirth	= DateOfBirth	, @GenderID			= GenderID		, 
			@Email			= Email			, @Mobile			= Mobile		,
			@Password		= Password		, @UserImage		= UserImage		, 
			@Note			= Note
		FROM GenUsers
	WHERE ID = @ID

	IF @TrioUserID IS NOT NULL
	BEGIN

		UPDATE GenUsers
			SET Active	= 1
		WHERE ID = @ID

		UPDATE SysUser
			SET Active	= 1
		WHERE ID = @TrioUserID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'There is no user to activate it'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لا يوجد مستخدم ليتم تنشيطه'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GenUsers_CreateTrioUser

-- =============================================
-- Author:		<Walaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[GenUsers_CreateTrioUser] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TrioUserID			INT						DECLARE	@StudentCode		VARCHAR(50)						
	DECLARE	@UserName			VARCHAR(150)			DECLARE	@DescriptionEn		VARCHAR(255)
	DECLARE	@Mobile				VARCHAR(255)			DECLARE @Email				VARCHAR(255)					
	DECLARE @Address			NVARCHAR(255)			DECLARE	@UserImage			VARBINARY(MAX)					
	DECLARE	@Note				NVARCHAR(255)			DECLARE	@UserGroupID		INT
	DECLARE @GenderID			INT 					DECLARE @LastUserID			INT
	DECLARE @NationalityID		VARCHAR(150)			DECLARE @Password			VARCHAR(255)
	DECLARE @DateOfBirth		DATETIME				DECLARE	@ErrorMessage		VARCHAR(255)

	SELECT	@TrioUserID		= TrioUserID	, @UserName 		= UserName				, 
			@UserGroupID	= UserGroupID	, @NationalityID	= NationalityID			,
			@DateOfBirth	= DateOfBirth	, @GenderID			= GenderID				, 
			@Email			= Email			, @Mobile			= Mobile				,
			@Password		= Password		, @UserImage		= UserImage				, 
			@Note			= Note
		FROM GenUsers
	WHERE ID = @ID

	SELECT	@LastUserID	= MAX(ID)
		FROM TrioUsers

	SET @LastUserID = @LastUserID + 1

	IF @TrioUserID IS NULL
	BEGIN

		EXECUTE SysUser_Create 	@LastUserID		, @Email			, @UserName			,
								@Password		, 'External'		, @UserGroupID		,
								1				, @CompanyID		, @LanguageID		, 
								@Mobile			, @Email			, @Address			,
								@UserImage		, @Note

		UPDATE GenUsers
			SET TrioUserID	= @LastUserID
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'User has already been created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'تم إنشاء المستخدم بالفعل'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GenUsers_DeActivateUser

-- =============================================
-- Author:		<Walaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[GenUsers_DeActivateUser] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TrioUserID					INT						DECLARE	@StudentCode				VARCHAR(50)						
	DECLARE	@UserName					VARCHAR(150)			DECLARE	@DescriptionEn				VARCHAR(255)
	DECLARE	@Mobile						VARCHAR(255)			DECLARE @Email						VARCHAR(255)					
	DECLARE @Address					NVARCHAR(255)			DECLARE	@UserImage					VARBINARY(MAX)					
	DECLARE	@Note						NVARCHAR(255)			DECLARE	@UserGroupID				INT
	DECLARE @GenderID					INT 					DECLARE @LastUserID					INT
	DECLARE @NationalityID				VARCHAR(150)			DECLARE @Password					VARCHAR(255)
	DECLARE @DateOfBirth				DATETIME				DECLARE	@ErrorMessage				VARCHAR(255)
	DECLARE	@ApplicationID			INT

	SELECT	@TrioUserID		= TrioUserID	, @UserName 		= UserName			, 
			@UserGroupID	= UserGroupID	, @NationalityID	= NationalityID		,
			@DateOfBirth	= DateOfBirth	, @GenderID			= GenderID			, 
			@Email			= Email			, @Mobile			= Mobile			,
			@Password		= Password		, @UserImage		= UserImage			, 
			@Note			= Note
		FROM GenUsers
	WHERE ID = @ID


	
	SELECT @ApplicationID = ID
		FROM TrioApplications 
	WHERE DBName = DB_NAME()

	IF @TrioUserID IS NOT NULL
	BEGIN

		UPDATE GenUsers
			SET Active	= 0
		WHERE ID = @ID

		UPDATE SysUser
			SET Active	= 0
		WHERE ID = @TrioUserID

		UPDATE  TrioUserApplications 
			SET SecurityCode = NULL 
		WHERE UserID = @TrioUserID
		AND ApplicationID =  @ApplicationID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'There is no user to deactivate it'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لا يوجد مستخدم لإلغاء تنشيطه'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE GenUsers_RefreshDashboard

-- =============================================
-- Author:		<Walaa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[GenUsers_RefreshDashboard] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TrioUserID					INT						
	DECLARE	@UserGroupID				INT
	DECLARE @SysDashboardTemplateID		INT

	SELECT	@TrioUserID		= TrioUserID	, 
			@UserGroupID	= UserGroupID
		FROM GenUsers
	WHERE ID = @ID

	SELECT @SysDashboardTemplateID = MAX(ID)
		FROM SysDashboardTemplates
	WHERE @UserGroupID IN ( SELECT * FROM ConvertFromStringToIntArray ( SysDashboardTemplates.AssignedToUserGroups ) )

	INSERT INTO SysDashboardUsers
		(	CompanyID			, UserID		, DashboardID	, 
			DashboardPosition	, DashboardSize	)

	SELECT	@CompanyID			, @TrioUserID	, DashboardID	,
			DashboardPosition	, DashboardSize
		FROM SysDashboardTemplateDetails
	WHERE TemplateID	= @SysDashboardTemplateID
	  AND DashboardID	NOT IN (SELECT DashboardID
									FROM SysDashboardUsers
								WHERE UserID = @TrioUserID )

END



-- SQL_STORED_PROCEDURE sp_alterdiagram

	CREATE PROCEDURE dbo.sp_alterdiagram
	(
		@diagramname 	sysname,
		@owner_id	int	= null,
		@version 	int,
		@definition 	varbinary(max)
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
	
		declare @theId 			int
		declare @retval 		int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
		declare @ShouldChangeUID	int
	
		if(@diagramname is null)
		begin
			RAISERROR ('Invalid ARG', 16, 1)
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID();	 
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		revert;
	
		select @ShouldChangeUID = 0
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		
		if(@DiagId IS NULL or (@IsDbo = 0 and @theId <> @UIDFound))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1);
			return -3
		end
	
		if(@IsDbo <> 0)
		begin
			if(@UIDFound is null or USER_NAME(@UIDFound) is null) -- invalid principal_id
			begin
				select @ShouldChangeUID = 1 ;
			end
		end

		-- update dds data			
		update dbo.sysdiagrams set definition = @definition where diagram_id = @DiagId ;

		-- change owner
		if(@ShouldChangeUID = 1)
			update dbo.sysdiagrams set principal_id = @theId where diagram_id = @DiagId ;

		-- update dds version
		if(@version is not null)
			update dbo.sysdiagrams set version = @version where diagram_id = @DiagId ;

		return 0
	END
	


-- SQL_STORED_PROCEDURE sp_creatediagram

	CREATE PROCEDURE dbo.sp_creatediagram
	(
		@diagramname 	sysname,
		@owner_id		int	= null, 	
		@version 		int,
		@definition 	varbinary(max)
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
	
		declare @theId int
		declare @retval int
		declare @IsDbo	int
		declare @userName sysname
		if(@version is null or @diagramname is null)
		begin
			RAISERROR (N'E_INVALIDARG', 16, 1);
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID(); 
		select @IsDbo = IS_MEMBER(N'db_owner');
		revert; 
		
		if @owner_id is null
		begin
			select @owner_id = @theId;
		end
		else
		begin
			if @theId <> @owner_id
			begin
				if @IsDbo = 0
				begin
					RAISERROR (N'E_INVALIDARG', 16, 1);
					return -1
				end
				select @theId = @owner_id
			end
		end
		-- next 2 line only for test, will be removed after define name unique
		if EXISTS(select diagram_id from dbo.sysdiagrams where principal_id = @theId and name = @diagramname)
		begin
			RAISERROR ('The name is already used.', 16, 1);
			return -2
		end
	
		insert into dbo.sysdiagrams(name, principal_id , version, definition)
				VALUES(@diagramname, @theId, @version, @definition) ;
		
		select @retval = @@IDENTITY 
		return @retval
	END
	


-- SQL_STORED_PROCEDURE sp_dropdiagram

	CREATE PROCEDURE dbo.sp_dropdiagram
	(
		@diagramname 	sysname,
		@owner_id	int	= null
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
		declare @theId 			int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
	
		if(@diagramname is null)
		begin
			RAISERROR ('Invalid value', 16, 1);
			return -1
		end
	
		EXECUTE AS CALLER;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		REVERT; 
		
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1)
			return -3
		end
	
		delete from dbo.sysdiagrams where diagram_id = @DiagId;
	
		return 0;
	END
	


-- SQL_STORED_PROCEDURE sp_helpdiagramdefinition

	CREATE PROCEDURE dbo.sp_helpdiagramdefinition
	(
		@diagramname 	sysname,
		@owner_id	int	= null 		
	)
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		set nocount on

		declare @theId 		int
		declare @IsDbo 		int
		declare @DiagId		int
		declare @UIDFound	int
	
		if(@diagramname is null)
		begin
			RAISERROR (N'E_INVALIDARG', 16, 1);
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner');
		if(@owner_id is null)
			select @owner_id = @theId;
		revert; 
	
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname;
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId ))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1);
			return -3
		end

		select version, definition FROM dbo.sysdiagrams where diagram_id = @DiagId ; 
		return 0
	END
	


-- SQL_STORED_PROCEDURE sp_helpdiagrams

	CREATE PROCEDURE dbo.sp_helpdiagrams
	(
		@diagramname sysname = NULL,
		@owner_id int = NULL
	)
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		DECLARE @user sysname
		DECLARE @dboLogin bit
		EXECUTE AS CALLER;
			SET @user = USER_NAME();
			SET @dboLogin = CONVERT(bit,IS_MEMBER('db_owner'));
		REVERT;
		SELECT
			[Database] = DB_NAME(),
			[Name] = name,
			[ID] = diagram_id,
			[Owner] = USER_NAME(principal_id),
			[OwnerID] = principal_id
		FROM
			sysdiagrams
		WHERE
			(@dboLogin = 1 OR USER_NAME(principal_id) = @user) AND
			(@diagramname IS NULL OR name = @diagramname) AND
			(@owner_id IS NULL OR principal_id = @owner_id)
		ORDER BY
			4, 5, 1
	END
	


-- SQL_STORED_PROCEDURE sp_renamediagram

	CREATE PROCEDURE dbo.sp_renamediagram
	(
		@diagramname 		sysname,
		@owner_id		int	= null,
		@new_diagramname	sysname
	
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
		declare @theId 			int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
		declare @DiagIdTarg		int
		declare @u_name			sysname
		if((@diagramname is null) or (@new_diagramname is null))
		begin
			RAISERROR ('Invalid value', 16, 1);
			return -1
		end
	
		EXECUTE AS CALLER;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		REVERT;
	
		select @u_name = USER_NAME(@owner_id)
	
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1)
			return -3
		end
	
		-- if((@u_name is not null) and (@new_diagramname = @diagramname))	-- nothing will change
		--	return 0;
	
		if(@u_name is null)
			select @DiagIdTarg = diagram_id from dbo.sysdiagrams where principal_id = @theId and name = @new_diagramname
		else
			select @DiagIdTarg = diagram_id from dbo.sysdiagrams where principal_id = @owner_id and name = @new_diagramname
	
		if((@DiagIdTarg is not null) and  @DiagId <> @DiagIdTarg)
		begin
			RAISERROR ('The name is already used.', 16, 1);
			return -2
		end		
	
		if(@u_name is null)
			update dbo.sysdiagrams set [name] = @new_diagramname, principal_id = @theId where diagram_id = @DiagId
		else
			update dbo.sysdiagrams set [name] = @new_diagramname where diagram_id = @DiagId
		return 0
	END
	


-- SQL_STORED_PROCEDURE sp_upgraddiagrams

	CREATE PROCEDURE dbo.sp_upgraddiagrams
	AS
	BEGIN
		IF OBJECT_ID(N'dbo.sysdiagrams') IS NOT NULL
			return 0;
	
		CREATE TABLE dbo.sysdiagrams
		(
			name sysname NOT NULL,
			principal_id int NOT NULL,	-- we may change it to varbinary(85)
			diagram_id int PRIMARY KEY IDENTITY,
			version int,
	
			definition varbinary(max)
			CONSTRAINT UK_principal_name UNIQUE
			(
				principal_id,
				name
			)
		);


		/* Add this if we need to have some form of extended properties for diagrams */
		/*
		IF OBJECT_ID(N'dbo.sysdiagram_properties') IS NULL
		BEGIN
			CREATE TABLE dbo.sysdiagram_properties
			(
				diagram_id int,
				name sysname,
				value varbinary(max) NOT NULL
			)
		END
		*/

		IF OBJECT_ID(N'dbo.dtproperties') IS NOT NULL
		begin
			insert into dbo.sysdiagrams
			(
				[name],
				[principal_id],
				[version],
				[definition]
			)
			select	 
				convert(sysname, dgnm.[uvalue]),
				DATABASE_PRINCIPAL_ID(N'dbo'),			-- will change to the sid of sa
				0,							-- zero for old format, dgdef.[version],
				dgdef.[lvalue]
			from dbo.[dtproperties] dgnm
				inner join dbo.[dtproperties] dggd on dggd.[property] = 'DtgSchemaGUID' and dggd.[objectid] = dgnm.[objectid]	
				inner join dbo.[dtproperties] dgdef on dgdef.[property] = 'DtgSchemaDATA' and dgdef.[objectid] = dgnm.[objectid]
				
			where dgnm.[property] = 'DtgSchemaNAME' and dggd.[uvalue] like N'_EA3E6268-D998-11CE-9454-00AA00A3F36E_' 
			return 2;
		end
		return 1;
	END
	


-- SQL_STORED_PROCEDURE spHTTPRequest
 
--drop proc [dbo].[spHTTPRequest] ;

--exec  [dbo].[spHTTPRequest];

    
    CREATE proc [dbo].[spHTTPRequest]     
          @URI varchar(2000) = 'http://localhost:58738/testws.asmx/HelloWorld',          
          @methodName varchar(50) = 'Get',     
          @requestBody varchar(8000) = ''  
         -- @SoapAction varchar(255),     
         -- @UserName nvarchar(100), -- Domain\UserName or UserName     
         -- @Password nvarchar(100),     
           
    as    
    SET NOCOUNT ON    
	declare  @responseText varchar(8000)   
    IF    @methodName = ''    
    BEGIN    
          select FailPoint = 'Method Name must be set'    
          return    
    END    
    set   @responseText = 'FAILED'    
    DECLARE @objectID int    
    DECLARE @hResult int    
    DECLARE @source varchar(255), @desc varchar(255)     
    --EXEC @hResult = sp_OACreate 'MSXML2.ServerXMLHTTP', @objectID OUT    
	EXEC @hResult = sp_OACreate 'Msxml2.ServerXMLHTTP', @objectID OUT    
    IF @hResult <> 0     
    BEGIN    
          EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT    
          SELECT      hResult = convert(varbinary(4), @hResult),     
                      source = @source,     
                      description = @desc,     
                      FailPoint = 'Create failed',     
                      MedthodName = @methodName     
          goto destroy     
          return    
    END    
    -- open the destination URI with Specified method     
    EXEC @hResult = sp_OAMethod @objectID, 'open', null, @methodName, @URI, 'false' --, @UserName, @Password    
    IF @hResult <> 0     
    BEGIN    
          EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT    
          SELECT      hResult = convert(varbinary(4), @hResult),     
                source = @source,     
                description = @desc,     
                FailPoint = 'Open failed',     
                MedthodName = @methodName     
          goto destroy     
          return    
    END    
    -- set request headers     
    EXEC @hResult = sp_OAMethod @objectID, 'setRequestHeader', null, 'Content-Type', 'text/xml;charset=UTF-8'    
    IF @hResult <> 0     
    BEGIN    
          EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT    
          SELECT      hResult = convert(varbinary(4), @hResult),     
                source = @source,     
                description = @desc,     
                FailPoint = 'SetRequestHeader failed1',     
                MedthodName = @methodName     
          goto destroy     
          return    
    END    
    -- set soap action     
    /*EXEC @hResult = sp_OAMethod @objectID, 'setRequestHeader', null, 'SOAPAction', @SoapAction     
    IF @hResult <> 0     
    BEGIN    
          EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT    
          SELECT      hResult = convert(varbinary(4), @hResult),     
                source = @source,     
                description = @desc,     
                FailPoint = 'SetRequestHeader failed',     
                MedthodName = @methodName     
          goto destroy     
          return    
    END */   
    declare @len int    
    set @len = len(@requestBody)     
    EXEC @hResult = sp_OAMethod @objectID, 'setRequestHeader', null, 'Content-Length', @len     
    IF @hResult <> 0     
    BEGIN    
          EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT    
          SELECT      hResult = convert(varbinary(4), @hResult),     
                source = @source,     
                description = @desc,     
                FailPoint = 'SetRequestHeader failed3',     
                MedthodName = @methodName     
          goto destroy     
          return    
    END    
    /*    
    -- if you have headers in a table called RequestHeader you can go through them with this    
    DECLARE @HeaderKey varchar(500), @HeaderValue varchar(500)    
    DECLARE RequestHeader CURSOR   
    LOCAL FAST_FORWARD    
    FOR   
          SELECT      HeaderKey, HeaderValue    
          FROM RequestHeaders    
          WHERE       Method = @methodName    
    OPEN RequestHeader    
    FETCH NEXT FROM RequestHeader    
    INTO @HeaderKey, @HeaderValue    
    WHILE @@FETCH_STATUS = 0    
    BEGIN   
          --select @HeaderKey, @HeaderValue, @methodName    
          EXEC @hResult = sp_OAMethod @objectID, 'setRequestHeader', null, @HeaderKey, @HeaderValue    
          IF @hResult <> 0    
          BEGIN   
                EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT   
                SELECT      hResult = convert(varbinary(4), @hResult),    
                      source = @source,    
                      description = @desc,    
                      FailPoint = 'SetRequestHeader failed',    
                      MedthodName = @methodName    
                goto destroy    
                return   
          END   
          FETCH NEXT FROM RequestHeader    
          INTO @HeaderKey, @HeaderValue    
    END   
    CLOSE RequestHeader    
    DEALLOCATE RequestHeader    
    */     
    -- send the request     
    EXEC @hResult = sp_OAMethod @objectID, 'send', null, @requestBody     
    IF    @hResult <> 0     
    BEGIN    
          EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT    
          SELECT      hResult = convert(varbinary(4), @hResult),     
                source = @source,     
                description = @desc,     
                FailPoint = 'Send failed',     
                MedthodName = @methodName     
          goto destroy     
          return    
    END    
    declare @statusText varchar(1000), @status varchar(1000)     
    -- Get status text     
    exec sp_OAGetProperty @objectID, 'StatusText', @statusText out    
    exec sp_OAGetProperty @objectID, 'Status', @status out    
    select @status, @statusText, @methodName     
    -- Get response text     
    exec sp_OAGetProperty @objectID, 'responseText', @responseText out    
    IF @hResult <> 0     
    BEGIN    
          EXEC sp_OAGetErrorInfo @objectID, @source OUT, @desc OUT    
          SELECT      hResult = convert(varbinary(4), @hResult),     
                source = @source,     
                description = @desc,     
                FailPoint = 'ResponseText failed',     
                MedthodName = @methodName     
          goto destroy     
          return    
    END    
    destroy:     
          exec sp_OADestroy @objectID     
    SET NOCOUNT OFF    
         



-- SQL_STORED_PROCEDURE Sys_AppModules_DeleteTransTables

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[Sys_AppModules_DeleteTransTables] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @ModuleID					INT
	DECLARE @TableName					VARCHAR(250)
	DECLARE @DeleteQuery				VARCHAR(Max)
	DECLARE	@DeleteTablesPassword		VARCHAR(50)

	SELECT	@ModuleID				= ID								, 
			@DeleteTablesPassword	= ISNULL(DeleteTablesPassword , '-')
		FROM Sys_AppModules
	WHERE ID = @ID

	--IF @DeleteTablesPassword <> 'P@ssw0rd'
	--BEGIN
	--	RAISERROR('Password Is Wrong' , 18 , 1 )
	--	RETURN
	--END
	
	DECLARE TransactionalTable CURSOR FOR  
		SELECT TableName
			FROM Sys_AppModuleTables
				WHERE ISNULL(SetupTableflag, 'False') = 'False'
				  AND ModuleID = @ModuleID
				Order By TableSeq
			
	OPEN TransactionalTable
	FETCH NEXT FROM TransactionalTable INTO @TableName
	
	WHILE @@FETCH_STATUS = 0   
	BEGIN   
		
		SET @DeleteQuery = 'Delete ' + @TableName
		
		EXECUTE (@DeleteQuery)
		
		FETCH NEXT FROM TransactionalTable INTO @TableName
	END   
	
	CLOSE TransactionalTable   
	DEALLOCATE TransactionalTable

	UPDATE Sys_AppModules
		SET DeleteTablesPassword = NULL
END



-- SQL_STORED_PROCEDURE Sys_AppModules_FetchAllTables

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE[dbo].[Sys_AppModules_FetchAllTables]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ModuleID				INT
	DECLARE	@TableName				VARCHAR(250)
	DECLARE	@Prefix					VARCHAR(10)

	SELECT @ModuleID = ID
		FROM Sys_AppModules
	WHERE ID = @ID

	DECLARE Sys_AppModulePrefix CURSOR FOR  
		SELECT ModuleID, Prefix
			FROM Sys_AppModulePrefix
		WHERE ModuleID = ISNULL(@ModuleID , ModuleID)
		ORDER BY Seq
				
	OPEN Sys_AppModulePrefix
	
	FETCH NEXT FROM Sys_AppModulePrefix INTO @ModuleID, @Prefix
	
	WHILE @@FETCH_STATUS = 0   
	BEGIN

		DECLARE Sys_TablesList CURSOR FOR  
			SELECT TableName
				FROM Sys_TablesList
			WHERE TableName LIKE @Prefix + '%'
			  AND TableName NOT IN (SELECT TableName FROM Sys_AppModuleTables)
			ORDER BY TableName
				
			OPEN Sys_TablesList
			
			FETCH NEXT FROM Sys_TablesList INTO @TableName
			
			WHILE @@FETCH_STATUS = 0   
			BEGIN  
				
				INSERT INTO Sys_AppModuleTables
						(ModuleID	, TableName		, TableSeq	, SetupTableFlag	, MasterTableFlag)
				VALUES
						(@ModuleID	, @TableName	, 0			, 1					, 0)
				
				FETCH NEXT FROM Sys_TablesList INTO @TableName
			END   
			
			CLOSE Sys_TablesList   
			DEALLOCATE Sys_TablesList
			
		FETCH NEXT FROM Sys_AppModulePrefix INTO @ModuleID, @Prefix
	END

	CLOSE Sys_AppModulePrefix   
	DEALLOCATE Sys_AppModulePrefix

END


-- SQL_STORED_PROCEDURE Sys_GetErrorInfo












-- ALTER PROCEDURE to retrieve error information.
CREATE PROCEDURE[dbo].[Sys_GetErrorInfo]
AS
SELECT
    ERROR_NUMBER() AS ErrorNumber
    ,ERROR_SEVERITY() AS ErrorSeverity
    ,ERROR_STATE() AS ErrorState
    ,ERROR_PROCEDURE() AS ErrorProcedure
    ,ERROR_LINE() AS ErrorLine
    ,ERROR_MESSAGE() AS ErrorMessage;














-- SQL_STORED_PROCEDURE Sys_HttpRequest




-- =============================================
-- Author:		<emad,,Name>
-- Create date: <2019-06-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[Sys_HttpRequest] 
@URL VARCHAR(250) , @MESSAGETEMP NVARCHAR(MAX) OUTPUT
AS
BEGIN
DECLARE @HR		INT		, @OBJECT		AS INT				
DECLARE	@RESPONSE AS TABLE(Json_Table NVARCHAR(MAX))

		Exec @HR= sp_OACreate 'MSXML2.ServerXMLHTTP', @OBJECT OUT;
		IF(@HR <> 0) 
		BEGIN
			SET @MESSAGETEMP =('step 1, create ''ServerXMLHTTP'' error.');
			RETURN
		END
		Exec @HR= sp_OAMethod @OBJECT, 'open', NULL, 'get', @URL , 'false'
		IF(@HR <> 0) 
		BEGIN
			SET @MESSAGETEMP =('step 2, no type was found that matches the controller named.' );
			RETURN
		END
		Exec @HR= sp_OAMethod @OBJECT, 'send'
		IF(@HR <> 0)
		BEGIN
			SET @MESSAGETEMP =('step 3, send request to '' URI '' error.');
			RETURN
		END
		Exec @HR= sp_OAMethod @OBJECT, 'responseText', @Response OUTPUT
		
		INSERT into @RESPONSE (Json_Table) exec sp_OAGetProperty @OBJECT, 'responseText'
		SET @MESSAGETEMP = (SELECT * FROM @RESPONSE);
		
	
		EXEC sp_OADestroy @OBJECT

END





-- SQL_STORED_PROCEDURE Sys_ReIndexDatabase_UpdateStats











CREATE PROCEDURE[dbo].[Sys_ReIndexDatabase_UpdateStats]
AS
DECLARE @MyTable VARCHAR(255)
DECLARE myCursor
CURSOR FOR
SELECT table_name
FROM information_schema.tables
WHERE table_type = 'base table'
OPEN myCursor
FETCH NEXT
FROM myCursor INTO @MyTable
WHILE @@FETCH_STATUS = 0
BEGIN
PRINT 'Reindexing Table:  ' + @MyTable
DBCC DBREINDEX(@MyTable, '', 80)
FETCH NEXT
FROM myCursor INTO @MyTable
END
CLOSE myCursor
DEALLOCATE myCursor
EXEC sp_updatestats















-- SQL_STORED_PROCEDURE SysChangeWF_FinalApproval





















-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysChangeWF_FinalApproval] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @FromUserID				VARCHAR(500)
	DECLARE @ToUserID				VARCHAR(500)
	DECLARE @TransID				INT
	DECLARE @UserQuery				VARCHAR(1000)
	DECLARE @ReplacedUserQuery		VARCHAR(1000)
	DECLARE @SplitUserID			VARCHAR(50)

	DECLARE @PostedDate				Datetime
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT	@FromUserID = FromUserID	,
			@ToUserID	= ToUserID		,
			@PostedDate = PostedDate
		FROM SysChangeWF	
	WHERE ID = @ID

	IF(@PostedDate is null) 
	BEGIN
		IF ISNULL(@FromUserID , '') = ''
		BEGIN
			SET @ErrorMessage = 'From user id is null '
			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END
		IF ISNULL(@ToUserID , '') = ''
		BEGIN
			SET @ErrorMessage = 'To user id is null '
			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END

		-- Insert into Details from Workflow Trans to be used in the reverse
		INSERT INTO SysChangeWfDetails (CompanyID, ChangeWfID, WorkflowTransID, OldUserID) 
			SELECT @CompanyID , @ID , a.ID, a.UserID
				FROM SysWorkflowTrans a inner join SysWorkflows b  on a.WorkflowID = b.ID  
			WHERE b.WorkflowStatus in('Created', 'InProcess')
			AND a.TransType IN ('User Action' , 'Pass') and a.WorkflowTransStatus = 'Created' and a.AssignedToType in ('User', 'User Query')
			AND ', ' + CONVERT(VARCHAR(50),UserID) + ',' LIKE '%, ' + CONVERT(VARCHAR(50),@FromUserID) + ',%'
			--and (UserID = @FromUserID or UserID like @FromUserID + ', %' or UserID like '% ' + @FromUserID + ', %' or UserID like '%, ' + @FromUserID)	

		DECLARE SysWorkflowTrans CURSOR FOR  
			SELECT A.ID	, A.UserID
				FROM SysWorkflowTrans A 
					INNER JOIN SysWorkflows B  ON A.WorkflowID = B.ID  
			WHERE B.WorkflowStatus in('Created', 'InProcess')
				AND A.TransType = 'User Action' 
				AND A.WorkflowTransStatus in ('Created', 'InProcess') 
				AND ', ' + CONVERT(VARCHAR(50),UserID) + ',' LIKE '%, ' + CONVERT(VARCHAR(50),@FromUserID) + ',%'
		OPEN SysWorkflowTrans   
		FETCH NEXT FROM SysWorkflowTrans INTO @TransID	, @UserQuery			
		WHILE @@FETCH_STATUS = 0   
		BEGIN
			SET @ReplacedUserQuery = NULL
			IF PATINDEX(', '+@UserQuery+',',', '+ @FromUserID +',') > 0
			BEGIN
				SELECT @ReplacedUserQuery = REPLACE(@UserQuery, @FromUserID ,@ToUserID)
			END
			ELSE
			BEGIN
				DECLARE SysWorkflowTrans_User CURSOR FOR
					SELECT Element
						FROM dbo.func_split(@UserQuery, ',')
				OPEN SysWorkflowTrans_User   
				FETCH NEXT FROM SysWorkflowTrans_User INTO @SplitUserID
					WHILE @@FETCH_STATUS = 0   
					BEGIN
						IF @SplitUserID = @FromUserID
						BEGIN
							SET @SplitUserID = @ToUserID
						END
						IF @ReplacedUserQuery IS NULL
						BEGIN
							SET @ReplacedUserQuery = @SplitUserID
						END
						ELSE
						BEGIN
							SET @ReplacedUserQuery = @ReplacedUserQuery + ', ' +@SplitUserID
						END
					FETCH NEXT FROM SysWorkflowTrans_User INTO @SplitUserID			
					END   
				CLOSE SysWorkflowTrans_User   
				DEALLOCATE SysWorkflowTrans_User
			END
			UPDATE SysWorkflowTrans 
				SET UserID = @ReplacedUserQuery
			WHERE ID = @TransID
			FETCH NEXT FROM SysWorkflowTrans INTO @TransID	, @UserQuery
			
		END   
		CLOSE SysWorkflowTrans   
		DEALLOCATE SysWorkflowTrans

		-- Update the Workflow Trans	
		--UPDATE SysWorkflowTrans
		--	SET UserID	= replace(@ToUserID, '','')		
		--FROM SysWorkflowTrans a inner join SysWorkflows b  ON a.WorkflowID = b.ID  
		--	WHERE b.WorkflowStatus in('Created', 'InProcess')
		--		AND a.TransType = 'User Action' 
		--		AND a.WorkflowTransStatus in ('Created', 'InProcess') 
		--		AND ', ' + CONVERT(VARCHAR(50),UserID) + ',' LIKE '%, ' + CONVERT(VARCHAR(50),@FromUserID) + ',%'

		--and (UserID = @FromUserID or UserID like @FromUserID + ', %' or UserID like '% ' + @FromUserID + ', %' or UserID like '%, ' + @FromUserID)		

		-- Update SysChangeWF
		Update SysChangeWF set PostedDate = Getdate(), PostedUser = @UserID WHERE ID = @ID
	END
END










































-- SQL_STORED_PROCEDURE SysChangeWF_Revoke

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysChangeWF_Revoke] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @FromUserID				VARCHAR(500)
	DECLARE @ToUserID				VARCHAR(500)
	DECLARE @TransID				INT
	DECLARE @UserQuery				VARCHAR(1000)
	DECLARE @ReplacedUserQuery		VARCHAR(1000)
	DECLARE @SplitUserID			VARCHAR(50)

	DECLARE @PostedDate				Datetime
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT	@FromUserID = FromUserID	,
			@ToUserID	= ToUserID		,
			@PostedDate = PostedDate
		FROM SysChangeWF	
	WHERE ID = @ID

	IF(@PostedDate is not null) 
	BEGIN
		
		UPDATE A SET A.UserID = B.OldUserID
		--SELECT A.WorkflowTransID	, A.OldUserID
			FROM SysWorkflowTrans  A
				INNER JOIN SysChangeWfDetails B ON B.WorkflowTransID = A.ID
		WHERE B.ChangeWfID = @ID AND A.WorkflowTransStatus = 'Created'
	
		-- Update SysChangeWF
		Update SysChangeWF set PostedDate = NULL, PostedUser = NULL WHERE ID = @ID
		DELETE  SysChangeWfDetails WHERE ChangeWfID = @ID
				
	END
END










































-- SQL_STORED_PROCEDURE SysSequences_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[SysSequences_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS 
BEGIN
	
	DECLARE @SequenceID				INT			
	
	DECLARE	@YearID					INT			DECLARE @Year					INT
	DECLARE	@StartYear				INT			DECLARE	@EndYear				INT
	
	DECLARE @CompanyFlag			BIT			--DECLARE @CompanyID				INT
	DECLARE @CompanyID_C			INT

	DECLARE @TransCount				INT
	
	SELECT	@SequenceID			= ID							, 
			@CompanyFlag		= ISNULL(CompanyFlag	, 0 )
		FROM SysSequences
	WHERE ID = @ID
	
	UPDATE SysSequences
		SET MonthSeparator	= ISNULL(MonthSeparator	, '' )	,
			YearSeparator	= ISNULL(YearSeparator  , '' )	,
			YearFlag		= ISNULL(YearFlag		, 0 )	, 
			MonthFlag		= ISNULL(MonthFlag		, 0 )		
	WHERE ID = @ID
	
	SET @CompanyID				= 1

	SET @TransCount = 0
	
	IF @CompanyFlag = 1
		SET @CompanyID = NULL
		
	DECLARE Sys_CompanyInfo CURSOR FOR  
		SELECT ID	
			FROM Sys_CompanyInfo
				WHERE ID = ISNULL( @CompanyID , ID)

	OPEN Sys_CompanyInfo
		
	FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_C
		
	WHILE @@FETCH_STATUS = 0   
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM SysSequenceCompanies
		WHERE SequenceID	= @SequenceID
		  AND CompanyID		= @CompanyID_C

		IF ISNULL( @TransCount , 0 ) = 0
		BEGIN
			
			INSERT INTO SysSequenceCompanies
				(CompanyID		, SequenceID	, NextSequence)
			VALUES
				(@CompanyID_C	, @SequenceID	, 1)

		END

		FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_C
	
	END
	CLOSE Sys_CompanyInfo   
	DEALLOCATE Sys_CompanyInfo

	DECLARE LedgerPeriodYears CURSOR FOR  
		SELECT ID , YEAR(StartPeriodDate) , YEAR(EndPeriodDate)
			FROM LedgerPeriodYears 
		WHERE LedgerPeriodStatusID = 'Created'

	OPEN LedgerPeriodYears
	
	FETCH NEXT FROM LedgerPeriodYears INTO @YearID , @StartYear , @EndYear
	
	WHILE @@FETCH_STATUS = 0   
	BEGIN
		
		SET @Year = @StartYear
		
		WHILE @Year <= @EndYear
		BEGIN
			--EXECUTE SysSequences_CreateSequencesYear @ID , @CompanyID , @UserID , @LanguageID , @Year
			EXECUTE SysSequences_CreateSequencesYear NULL , @ID , @Year

			SET @Year = @Year + 1 
		END

		FETCH NEXT FROM LedgerPeriodYears INTO @YearID , @StartYear , @EndYear

	END   
	CLOSE LedgerPeriodYears   
	DEALLOCATE LedgerPeriodYears

	UPDATE SysSequencesYear
		SET CompanyFlag		= ISNULL(CompanyFlag		, 0	)	,
			CompanySeparator= ISNULL(CompanySeparator  , '')	,
			YearFlag		= ISNULL(YearFlag			, 0 )	,
			YearSeparator	= ISNULL(YearSeparator		, '')	,
			MonthSeparator	= ISNULL(MonthSeparator		, '')	,
			MonthFlag		= ISNULL(MonthFlag			, 0 )	,
			NextSequence	= ISNULL(NextSequence		, 1 )
	WHERE SequenceID = @SequenceID

	UPDATE SysSequencesMonth
		SET CompanyFlag		= ISNULL(CompanyFlag		, 0	)	,
			CompanySeparator= ISNULL(CompanySeparator  , '')	,
			YearFlag		= ISNULL(YearFlag			, 0 )	,
			YearSeparator	= ISNULL(YearSeparator		, '')	,
			MonthSeparator	= ISNULL(MonthSeparator		, '')	,
			MonthFlag		= ISNULL(MonthFlag			, 0 )	,
			NextSequence	= ISNULL(NextSequence		, 1 )
	WHERE SequenceID = @SequenceID
END












-- SQL_STORED_PROCEDURE SysSequences_CreateSequencesYear

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[SysSequences_CreateSequencesYear]
		--@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT , @Year INT 
		@MenuID INT , @ID INT , @Year INT 
AS
BEGIN

	DECLARE @SequenceID				INT					DECLARE	@SequenceYearID			INT			
	DECLARE @Prefix					VARCHAR(20)
	DECLARE @NumberLength			VARCHAR(20)		
	
	DECLARE @CompanySeparator		VARCHAR(1)			DECLARE @CompanyFlag			BIT
	DECLARE @YearSeparator			VARCHAR(1)			DECLARE @YearFlag				BIT
	DECLARE @MonthSeparator			VARCHAR(1)			DECLARE @MonthFlag				BIT
	
	DECLARE	@NextsSeqType			VARCHAR(20)

	DECLARE	@Month					INT					DECLARE @TransCount				INT

	DECLARE @CompanyID				INT					DECLARE @CompanyID_C			INT
	
	SET @CompanyID				= 1

	SELECT	@SequenceID			= ID								, 
			@Prefix				= ISNULL(Prefix				, '')	,
			@NumberLength		= NumberLength						, 
			@CompanyFlag		= ISNULL(CompanyFlag		, 0 )	, 
			@CompanySeparator	= ISNULL(CompanySeparator  , '')	,
			@YearFlag			= ISNULL(YearFlag			, 0 )	, 
			@YearSeparator		= ISNULL(YearSeparator		, '')	,
			@MonthFlag			= ISNULL(MonthFlag			, 0	)	,
			@MonthSeparator		= ISNULL(MonthSeparator		, '')	,
			@NextsSeqType		= NextsSeqType
		FROM SysSequences
	WHERE ID = @ID
	
	SET @TransCount = 0
		
	IF @CompanyFlag = 1
		SET @CompanyID = NULL
		
	DECLARE Sys_CompanyInfo CURSOR FOR  
		SELECT ID	
			FROM Sys_CompanyInfo
				WHERE ID = ISNULL( @CompanyID , ID)

	OPEN Sys_CompanyInfo
		
	FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_C
		
	WHILE @@FETCH_STATUS = 0   
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM SysSequenceCompanies
		WHERE SequenceID	= @SequenceID
		  AND CompanyID		= @CompanyID_C

		IF ISNULL( @TransCount , 0 ) = 0
		BEGIN
			
			INSERT INTO SysSequenceCompanies
				(CompanyID		, SequenceID	, NextSequence)
			VALUES
				(@CompanyID_C	, @SequenceID	, 1)

		END

		SET @TransCount	= 0

		SELECT @TransCount = COUNT(SequenceID) 
			FROM SysSequencesYear
		WHERE SequenceID	= @SequenceID
		  AND YEAR			= @Year
		  AND CompanyID		= @CompanyID_C
			
		IF( ISNULL( @TransCount , 0 ) = 0 )
		BEGIN
			INSERT INTO SysSequencesYear
				(	SequenceID	, CompanyID			, 
					Year		, Prefix			, NumberLength , 
					CompanyFlag	, CompanySeparator	, 
					YearFlag	, YearSeparator		,
					MonthFlag	, MonthSeparator	, 
					NextSequence , LastMask )
			VALUES 
				(	@SequenceID , @CompanyID_C		, 
					@Year		, @Prefix			, @NumberLength ,
					@CompanyFlag, @CompanySeparator	, 
					@YearFlag	, @YearSeparator	,
					@MonthFlag	, @MonthSeparator	, 
					1			, NULL		)
			
			SELECT @SequenceYearID = ID
				FROM SysSequencesYear
			WHERE SequenceID	= @SequenceID
			  AND Year			= @Year
			  AND CompanyID		= @CompanyID_C

			SET @Month = 1
			
			WHILE ( @Month < 13 )
			BEGIN
			
				INSERT INTO SysSequencesMonth
					(	SequenceID	, SequenceYearID	, 
						CompanyID	, Year				, Month , 
						Prefix		, NumberLength		, 
						CompanyFlag	, CompanySeparator	, 
						YearFlag	, YearSeparator		,
						MonthFlag	, MonthSeparator	, 
						NextSequence, LastMask)
				VALUES
					(	@SequenceID , @SequenceYearID	, 
						@CompanyID_C, @Year				, @Month ,
						@Prefix		, @NumberLength		, 
						@CompanyFlag, @CompanySeparator	, 
						@YearFlag	, @YearSeparator	,
						@MonthFlag	, @MonthSeparator	, 
						1			, NULL		)

				SET @Month = @Month + 1
				
			END
		END

		FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_C

	END
	   
	CLOSE Sys_CompanyInfo   
	DEALLOCATE Sys_CompanyInfo

END


-- SQL_STORED_PROCEDURE SysSequences_GenerateSequence
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE[dbo].[SysSequences_GenerateSequence]
	@SequenceID			INT					,
	@CompanyID			INT					, @Date				DATE				, 
	@SequenceMask		VARCHAR(250) OUTPUT	, @ErrorMessage		VARCHAR(250) OUTPUT	, @NewNextSequence	BIT
AS 
BEGIN
	
	DECLARE @Prefix				VARCHAR(50)		DECLARE @NumberLength		INT
	
	DECLARE @CompanyFlag		BIT				DECLARE @CompanySeparator	VARCHAR(50)
	DECLARE @CompanyPrefix		VARCHAR(250)

	DECLARE @YearFlag			BIT				DECLARE @YearSeparator		VARCHAR(50)
	DECLARE @MonthFlag			BIT				DECLARE @MonthSeparator		VARCHAR(50)
	
	DECLARE @NextSequence		INT				DECLARE @SequenceNo			VARCHAR(50)
	DECLARE	@NextsSeqType		VARCHAR(50)		
	
	DECLARE	@Year				INT				DECLARE @Month				INT
	DECLARE	@Year_V				VARCHAR(4)		DECLARE @Month_V			VARCHAR(2)

	DECLARE	@PreviousSequence	INT				
	DECLARE	@PreviousMask		VARCHAR(50)		DECLARE	@CurrentMask		VARCHAR(50)
	DECLARE @TransCount			INT

	DECLARE	@ErrorMessage_Log	VARCHAR(250)

	SET @Date = CONVERT(DATE , @Date)

	IF @Date IS NOT NULL
	BEGIN

		SET @Month = MONTH(@Date)
		
		IF @Month > 0 AND @Month < 10
			SET @Month_V = '0' + CONVERT( VARCHAR(1) , @Month )
		ELSE
			SET @Month_V = CONVERT( VARCHAR(2) , @Month )

		SET @Year	= YEAR(@Date)
		SET @Year_V	= CONVERT( VARCHAR(4) , @Year )
		
		SET @ErrorMessage = 'OK'

		SELECT	@NextsSeqType	= NextsSeqType				,
				@CompanyFlag	= ISNULL(CompanyFlag , 0 )	
			FROM SysSequences
		WHERE ID = @SequenceID
		
		IF @CompanyFlag = 0
			SET @CompanyID = 1

		SELECT @CompanyPrefix = CompanyPrefix 
			FROM Sys_CompanyInfo
		WHERE ID = ISNULL( @CompanyID , 1 )

		SET @TransCount = 0

		SELECT @TransCount = ID
			FROM LedgerPeriodYears
		WHERE @Date		>= CONVERT(DATE , StartPeriodDate	)
		  AND @Date		<= CONVERT(DATE , EndPeriodDate		)
		  AND CompanyID	= @CompanyID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN
			
			SET @ErrorMessage = 'Fiscal Year is not defind - Year : ' + CONVERT(VARCHAR , @Year)

		END
		
		ELSE IF @NextsSeqType IS NULL
		BEGIN

			SET @ErrorMessage = 'Next Sequences Type Error'

		END
		
		ELSE IF @NextsSeqType = 'Monthly'
		BEGIN

			SELECT	@Prefix			= ISNULL(Prefix	, '')		, @NumberLength		= NumberLength		, 
					@NextSequence	= ISNULL(NextSequence , 1 )	, 
					@CompanyFlag	= CompanyFlag				, @CompanySeparator	= CompanySeparator	,
					@YearFlag		= YearFlag					, @YearSeparator	= YearSeparator		,
					@MonthFlag		= MonthFlag					, @MonthSeparator	= MonthSeparator	,
					@PreviousMask	= LastMask
				FROM SysSequencesMonth
			WHERE SequenceID	= @SequenceID
			  AND Year			= @Year
			  AND Month			= @Month
			  AND CompanyID		= @CompanyID

		END
		ELSE IF @NextsSeqType = 'Yearly'
		BEGIN

			SELECT	@Prefix			= ISNULL(Prefix	, '')		, @NumberLength		= NumberLength		, 
					@NextSequence	= ISNULL(NextSequence , 1 )	, 
					@CompanyFlag	= CompanyFlag				, @CompanySeparator	= CompanySeparator	,
					@YearFlag		= YearFlag					, @YearSeparator	= YearSeparator		,
					@MonthFlag		= MonthFlag					, @MonthSeparator	= MonthSeparator	,
					@PreviousMask	= LastMask
				FROM SysSequencesYear
			WHERE SequenceID	= @SequenceID
			  AND Year			= @Year
			  AND CompanyID		= @CompanyID

		END
		ELSE IF @NextsSeqType = 'Continues'
		BEGIN

			SELECT	@Prefix			= ISNULL(Prefix	, '')		, @NumberLength		= NumberLength		, 
					@NextSequence	= ISNULL(NextSequence , 1 )	, 
					@CompanyFlag	= CompanyFlag				, @CompanySeparator	= CompanySeparator	,
					@YearFlag		= YearFlag					, @YearSeparator	= YearSeparator		,
					@MonthFlag		= MonthFlag					, @MonthSeparator	= MonthSeparator	,
					@PreviousMask	= LastMask
				FROM SysSequences
			WHERE ID = @SequenceID

			IF @CompanyFlag = 1
			BEGIN

				SELECT @NextSequence = ISNULL(NextSequence , 1)
					FROM SysSequenceCompanies
				WHERE SequenceID	= @SequenceID
				  AND CompanyID		= @CompanyID

			END

		END

		IF @ErrorMessage = 'OK' AND ISNULL(@NextSequence , 0 ) = 0
		BEGIN

			SET @ErrorMessage = ' Next Sequences Equal 0 or IS NULL '

		END

		ELSE IF @ErrorMessage = 'OK' AND LEN(@NextSequence ) > @NumberLength
		BEGIN

			SET @ErrorMessage = CONVERT(VARCHAR(20) , LEN(@NextSequence ) ) + ' - - - ' + 
								CONVERT(VARCHAR(20) , LEN(@NextSequence ) ) + ' - - - ' + ' Next Sequence Is Grater Than Number Length ' +
								' In Seq ID: ' + CONVERT(VARCHAR(20) , LEN(@SequenceID ) ) 
		END
		
		ELSE IF @ErrorMessage = 'OK'
		BEGIN

			SET @SequenceNo			=  RIGHT('000000000'+ CONVERT(VARCHAR(20), @NextSequence),@NumberLength)
			SET @PreviousSequence	= @NextSequence
			SET @NextSequence		= @NextSequence + 1

			SET @SequenceMask = ISNULL(@Prefix , '')
			
			IF ISNULL(@CompanyFlag , 0 ) = 1
				SET @SequenceMask	= @SequenceMask + @CompanyPrefix + ISNULL(@CompanySeparator , '-' )
			
			IF(ISNULL(@MonthFlag , 0 ) = 1 )
				SET @SequenceMask	= @SequenceMask + @Month_V + ISNULL(@MonthSeparator , '' )
				
			IF(ISNULL(@YearFlag  , 0 ) = 1 )
				SET @SequenceMask	= @SequenceMask + @Year_V  + ISNULL(@YearSeparator , '' )
			
			SET @SequenceMask	= @SequenceMask + @SequenceNo

		END
				
		--IF( @ErrorMessage = 'OK' AND @NewNextSequence = 1 )
		BEGIN

			UPDATE SysSequences
				SET	NextSequence = @NextSequence	,--ISNULL( NextSequence , 0 ) + 1 ,
					LastMask	 = @SequenceMask
			WHERE ID = @SequenceID
			
			IF @CompanyFlag = 1
			BEGIN
				UPDATE SysSequenceCompanies
					SET NextSequence	= @NextSequence,--ISNULL( NextSequence , 0 ) + 1 ,
						LastMask		= @SequenceMask
				WHERE SequenceID	= @SequenceID
				  AND CompanyID		= @CompanyID

			END

			UPDATE SysSequencesYear
				SET	NextSequence	= @NextSequence,--ISNULL( NextSequence , 0 ) + 1 ,
					LastMask		= @SequenceMask
			WHERE SequenceID	= @SequenceID
			  AND YEAR			= @Year
			  AND CompanyID		= @CompanyID

			UPDATE SysSequencesMonth
				SET	NextSequence	= @NextSequence,--ISNULL( NextSequence , 0 ) + 1 ,
					LastMask		= @SequenceMask
			WHERE SequenceID	= @SequenceID
			  AND YEAR			= @Year
			  AND MONTH			= @Month
			  AND CompanyID		= @CompanyID
		END

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Transaction Date should be fill'

	END

	IF ISNULL(@CompanyID , 0)  = 0 
	BEGIN

		SET @ErrorMessage = @ErrorMessage + ' - Company ID Is Null'

	END
	
	IF @ErrorMessage = 'OK' AND (@SequenceMask IS NULL OR @SequenceMask = '')
		SET @ErrorMessage = @ErrorMessage + ' - ' + ISNULL(@SequenceMask , 'N') + ' - Sequence Generated Is NULL'
	
	SET @ErrorMessage_Log = @ErrorMessage
	
	IF @ErrorMessage_Log = 'OK'
		SET @ErrorMessage_Log = NULL

	INSERT INTO SysSequenceLogs
           (SequenceID	, CompanyID	, PreviousSequence	, CurrentSequence	, NextSequence	, PreviousMask	, CurrentMask	, ErrorMessage		, CompanyFlag	, Date)
     VALUES
           (@SequenceID	, @CompanyID, @NewNextSequence	, @PreviousSequence , @NextSequence	, @PreviousMask	, @SequenceMask , @ErrorMessage_Log , @CompanyFlag	, @Date)

END


-- SQL_STORED_PROCEDURE SysTableRecordCountsLog_Run
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysTableRecordCountsLog_Run] 
	@MenuID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN
	
	DECLARE @TableName					VARCHAR(100)		
	DECLARE @RecordCounts				INT	
	DECLARE @CreatedDate				DATETIME
	DECLARE @SQLString					NVARCHAR(500)
	DECLARE @ParamDefinition			NVARCHAR(500)
	
	-- DELETE SysTableRecordCountsLog

	DECLARE MainCursor CURSOR FOR  	
		SELECT name FROM sys.tables ORDER BY name

	OPEN MainCursor			
	
	FETCH NEXT FROM MainCursor INTO @TableName			
	
	WHILE @@FETCH_STATUS = 0   
	BEGIN   					   
		
		SET @SQLString			= 'SELECT @Count = Count(*) FROM ' + @TableName 
		SET @ParamDefinition	= '@Count int OUTPUT' 
		SET @CreatedDate		= GETDATE()
			  
		EXECUTE sys.sp_executesql @SQLString, @ParamDefinition, @RecordCounts OUTPUT 

		INSERT INTO SysTableRecordCountsLog 
			(TableName, RecordCounts, CreatedDate)
		VALUES
			(@TableName, @RecordCounts, @CreatedDate)

	FETCH NEXT FROM MainCursor INTO @TableName
	
	END  
	
	CLOSE MainCursor   
	DEALLOCATE MainCursor		

END



-- SQL_STORED_PROCEDURE SysUser_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysUser_Create] 
	@ID				INT				, @UserCode		VARCHAR(255)	, @UserName		NVARCHAR(255)	,  
	@UserPassword	NVARCHAR(255)	, @UserType		VARCHAR(50)		, @Group		VARCHAR(255)	, 
	@Active			BIT				, @CompanyID	INT				, @LanguageID	INT				, 
	@Mobile			VARCHAR(255)	, @Email		VARCHAR(255)	, @Address		NVARCHAR(255)	,
	@UserImage		VARBINARY(MAX)	, @Note			NVARCHAR(255)	
AS
BEGIN
	
	DECLARE	@ApplicationID			INT
	DECLARE	@ErrorMessage			VARCHAR(250)
	
	-- Insert into User and company table in this application
	INSERT INTO SysUser
		(	CompanyID			, UserCode		, UserName				, ID				,
			Active				, UserType		, UserGroupID			, FullInquiriesFlag	, 
			SettingAdminFlag	, FullAdminFlag	, DeveloperFlag			, LanguageID		,
			Email				, Mobile		, Address				, ShowCloseMessage	,
			DoubleClick			, UserImage		, Note					, LocalIPaddress	,
			GlobalIPaddress		, MachineName	, SecondAuthByEmail		, SentEmailCode		, 
			MobileSN			, StartDate		, EndDate				, StartTime			, 
			EndTime				, MobileAccess	, AllowChangeSetting	, FontSize			,
			GridFontSize		)
	VALUES
		(	@CompanyID			, @UserCode		, @UserName				, @ID				,
			ISNULL(@Active, 0)	, @UserType		, @Group				, 0					,
			0					, 0				, 0						, @LanguageID		,
			@Email				, @Mobile		, @Address				, NULL				,
			NULL				, @UserImage	, @Note					, NULL				,
			NULL				, NULL			, NULL					, NULL				,
			NULL				, NULL			, NULL					, NULL				,
			NULL				, NULL			, NULL					, NULL				,
			NULL				)

	INSERT INTO TrioERP.DBO.SysUserCompanies
		(	UserID	, CompanyID		)
	VALUES
		(	@ID		, @CompanyID	)

	-------- Insert Into TrioBase (Should be handled from TrioService web service)

	SELECT @ApplicationID = ID
		FROM TrioApplications 
	WHERE DBName = DB_NAME()

	INSERT INTO TrioUsers
		(	UserName	, UserCode		, Password		,
			ID			, ActiveDirUser					)
	VALUES
		(	@UserName	, @UserCode		, @UserPassword	,
			@ID			, @UserCode						)

	INSERT INTO TrioUserApplications
		(	UserID	, ApplicationID	)
	VALUES
		(	@ID	, @ApplicationID	)
END


-- SQL_STORED_PROCEDURE SysUserRegistration
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysUserRegistration] 	
	 @UserName	VARCHAR(255)	, @RegistrationUserType	VARCHAR(255)	,
	 @Email		VARCHAR(255)	, @Mobile				VARCHAR(30)		,
	 @Address	NVARCHAR(MAX)	, @UserImage			VARBINARY(MAX)	,
	 @Note		TEXT			, @SpecialCode			VARCHAR(250)

AS
BEGIN

	DECLARE @ID					INT					DECLare @CompanyID			INT
	DECLare @UserGroupID		INT					DECLare @UserType			VARCHAR(250)
	
	DECLARE @CustGroupID		INT					DECLare @VendGroupID		INT
	DECLARE @CustMainID			INT					DECLARE @VendMainID			INT
	
	DECLARE @ErrorMessage		VARCHAR(250)

	SET @CompanyID		= 1
	
	SET @CustGroupID	= 1
	
	SET @VendGroupID	= 1

	-- Get Max UserID
	SELECT @ID = MAX(ID)
		FROM SysUser
		
	SET @ID = ISNULL(@ID , 0) + 1

	-- Get UserGroup based on Type
	IF @RegistrationUserType = 'Employee'
	BEGIN

		SET @UserGroupID	= 133
		SET @UserType		= 'Full'

	END

	ELSE IF @RegistrationUserType = 'Customer'
	BEGIN

		SET @UserGroupID	= 147
		SET @UserType		= 'External'

	END
	
	ELSE IF @RegistrationUserType = 'Supplier'
	BEGIN

		SET @UserGroupID	= 148
		SET @UserType		= 'External'

	END
	
	-- Insert User
	INSERT INTO SysUser
		(	ID			, UserName		, UserCode		, SelfRegistered,
			UserType	, UserGroupID	,
			Email		, Mobile		, Address		, Note			,
			UserImage	)
	SELECT	@ID			, @UserName		, @SpecialCode	, 1				,
			@UserType	, @UserGroupID	,
			@Email		, @Mobile		, @Address		, @Note			,
			@UserImage
			
	-- Insert User Company			
	INSERT INTO SysUserCompanies
		(UserID	, CompanyID)
	VALUES
		(@ID	, @CompanyID)

	-- Insert Customer and Vendor. Then assign inserted user to it
	IF @RegistrationUserType = 'Customer'
	BEGIN
			
		INSERT INTO CustTable			
			(	CompanyID			, Code						, CustGroupID			, AccountStatusID,
				DescriptionEn,		CustUserID, 			CustPostingProfileID		, PaymentTermID		,
				ReceiptMethodID		, IgnoreCreditLimit	, AllowInvoicesTransactions	, AllowReceiptsTransactions	,
				AllowOverdue, Tel, Email, Address, TaxGroupID, CreatedDate)

		SELECT	@CompanyID			, '****'		, @CustGroupID	, 'Created'	,
				@UserName			, @ID			, CustPostingProfileID	 , PaymentTermID,
				ReceiptMethodID, IgnoreCreditLimit, AllowInvoicesTransactions, AllowReceiptsTransactions,
				AllowOverdue, @Mobile, @Email, @Address, TaxGroupID, GETDATE()
			FROM CustGroups
		WHERE ID = @CustGroupID

		SET @CustMainID = SCOPE_IDENTITY()

		IF @CustMainID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Customer Not Created'
			
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
	
		EXECUTE CustTable_Create		1 , @CustMainID , @CompanyID , 1 , 1
		EXECUTE CustTable_FinalApprove	1 , @CustMainID , @CompanyID , 1 , 1

	End
	
	--Else if @RegistrationUserType = 'Supplier'
	--	Begin
			

	--	End

END



-- SQL_STORED_PROCEDURE SysWorkflowMyTeamRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[SysWorkflowMyTeamRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT 
AS
BEGIN	

	DECLARE	@StartDate					DATE			
	DECLARE	@EndDate					DATE
	DECLARE	@Employee					VARCHAR(250)
	

	DECLARE @MyTeam						BIT	
	DECLARE @ErrorMessage				VARCHAR(250)
			
   UPDATE SysWorkflowMyTeamRpt		
		SET CompanyID	= @CompanyID 
	WHERE ID = @ID 
	


	SELECT  @StartDate	= CONVERT(DATE , StartDate	)	,
			@EndDate	= CONVERT(DATE , EndDate	)	,
			@MyTeam		= MyTeam
		FROM SysWorkflowMyTeamRpt
	WHERE ID = @ID

	DELETE SysWorkflowMyTeamTemp 
		WHERE ID = @ID

    IF @MyTeam = 1 
	--select count(10) from SysWorkflowTrans where UserID = '2384' or (', '+  UserID + ','  LIKE  + '%, ' + CONVERT(VARCHAR,2384) + ',%')

		INSERT INTO SysWorkflowMyTeamTemp
			(	ID, CompanyID ,WorkflowID , TransType , WorkflowTransStatus , CreatedBy , CreatedDate , CreatedDescription , 
				AssignedToType , UserID , UserName , ActionDate , ActionDescription , WorkflowStepID , ReportID ,
				ReportFormat ,ReportFilter  ,ReportStream , SendEmail ,EmailSubject, EmailAddress, EmailMessage , SendSMS ,
				MobileNumber , MobileMessage , NotificationSent , ErrorNotes , DeletedBySystem , MenuID , ReturnedDate , ReturnedDescription ,
				RevokedDate , RevokedDescription , SwapNote , WaitAnotherWorkflow , WaitingNotes , ReverseDescription , ReversedDate , ReversedBy ,
				RevokedBy , SplitedUserID )
		SELECT
				@ID , @CompanyID , a.WorkflowID , a.TransType , a.WorkflowTransStatus , a.CreatedBy , a.CreatedDate , a.CreatedDescription , 
					a.AssignedToType , a.UserID , a.UserName , a.ActionDate , a.ActionDescription , a.WorkflowStepID , a.ReportID ,
					a.ReportFormat ,a.ReportFilter  ,a.ReportStream , a.SendEmail ,a.EmailSubject, a.EmailAddress, a.EmailMessage , a.SendSMS ,
					a.MobileNumber , a.MobileMessage , a.NotificationSent , a.ErrorNotes , a.DeletedBySystem , a.MenuID , a.ReturnedDate , a.ReturnedDescription ,
					a.RevokedDate , a.RevokedDescription , a.SwapNote , a.WaitAnotherWorkflow , a.WaitingNotes , a.ReverseDescription , a.ReversedDate , a.ReversedBy ,
					a.RevokedBy , a.SplitedUserID
		FROM SysWorkflowTrans_Splited a 
			INNER JOIN HrMyTeam b on a.SplitedUserID = b.UserID
			INNER JOIN  SysUser c on c.ID  = a.SplitedUserID
			WHERE a.TransType						= 'User Action'
			  AND (CONVERT(VARCHAR, a.UserID)		=  CONVERT(VARCHAR, @UserID) 
				OR (', '+  CONVERT(VARCHAR, a.UserID) + ','  LIKE  + '%, ' + CONVERT(VARCHAR, @UserID) + ',%'))
			  AND CONVERT(DATE , a.CreatedDate)		>= @StartDate 
			  AND CONVERT(DATE , a.CreatedDate)		<= @EndDate
			  AND c.UserCode						IN (SELECT Code FROM HrEmpTable
															WHERE EmpStatusID ='On Duty' AND UnderLayoffProcessing = 0
															  AND ID IN(SELECT UserIDs FROM DBO.HrEmp_GetTeamUsersSplit((SELECT DBO.HrEmp_GetDirectTeamUsers(@UserID, '')), ',')))	
	ELSE
		
		INSERT INTO SysWorkflowMyTeamTemp
			(	ID, CompanyID ,WorkflowID , TransType , WorkflowTransStatus , CreatedBy , CreatedDate , CreatedDescription , 
				AssignedToType , UserID , UserName , ActionDate , ActionDescription , WorkflowStepID , ReportID ,
			    ReportFormat ,ReportFilter  ,ReportStream , SendEmail ,EmailSubject, EmailAddress, EmailMessage , SendSMS ,
				MobileNumber , MobileMessage , NotificationSent , ErrorNotes , DeletedBySystem , MenuID , ReturnedDate , ReturnedDescription ,
				RevokedDate , RevokedDescription , SwapNote , WaitAnotherWorkflow , WaitingNotes , ReverseDescription , ReversedDate , ReversedBy ,
				RevokedBy , SplitedUserID )
		SELECT @ID , @CompanyID , a.WorkflowID , a.TransType , a.WorkflowTransStatus , a.CreatedBy , a.CreatedDate , a.CreatedDescription , 
				a.AssignedToType , a.UserID , a.UserName , a.ActionDate , a.ActionDescription , a.WorkflowStepID , a.ReportID ,
			    a.ReportFormat ,a.ReportFilter  ,a.ReportStream , a.SendEmail ,a.EmailSubject, a.EmailAddress, a.EmailMessage , a.SendSMS ,
				a.MobileNumber , a.MobileMessage , a.NotificationSent , a.ErrorNotes , a.DeletedBySystem , a.MenuID , a.ReturnedDate , a.ReturnedDescription ,
				a.RevokedDate , a.RevokedDescription , a.SwapNote , a.WaitAnotherWorkflow , a.WaitingNotes , a.ReverseDescription , a.ReversedDate , a.ReversedBy ,
				a.RevokedBy , a.SplitedUserID
		FROM SysWorkflowTrans_Splited a 
			INNER JOIN HrMyTeam b on a.SplitedUserID = b.UserID
			INNER JOIN  SysUser c on c.ID   = a.SplitedUserID
		WHERE a.TransType						 = 'User Action'
		  AND (CONVERT(VARCHAR, a.UserID)		 =  CONVERT(VARCHAR, @UserID) 
			OR (', '+  CONVERT(VARCHAR, a.UserID) + ','  LIKE  + '%, ' + CONVERT(VARCHAR, @UserID) + ',%'))
		  AND CONVERT(DATE , a.CreatedDate)		>= @StartDate
		  AND CONVERT(DATE , a.CreatedDate)		<= @EndDate

END


-- SQL_STORED_PROCEDURE SysWorkflows_CreateAndAssign






















-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysWorkflows_CreateAndAssign] 
	@MenuID INT , @RecordID VARCHAR , @ToUserID VARCHAR , @ToUserName VARCHAR , @CompanyID INT, @Description VARCHAR
AS
BEGIN			
	DECLARE	@ErrorMessage			VARCHAR(255)
	DECLARE	@WfDescription			VARCHAR(255)
	DECLARE	@WorkflowID				int

	IF(@MenuID > 0 and @RecordID is not null and @ToUserID is not null) 
	BEGIN
		
		SET @WfDescription = @Description
		IF (@Description = '')
		BEGIN
			SET @WfDescription = 'Created from Procedure.'
		END

		INSERT INTO [dbo].[SysWorkflows]
           ([CompanyID]
           ,[MenuWorkflowID]
           ,[MenuID]
           ,[RecordID]
           ,[Description]
           ,[CreatedBy]
           ,[CreatedDate]           
           ,[WorkflowStatus]) 
		   Values
		   (@CompanyID, NULL, @MenuID, @RecordID, @WfDescription, NULL, getdate(), 'Created')

		   SET @WorkflowID = (SELECT SCOPE_IDENTITY())		
		
		INSERT INTO [dbo].[SysWorkflowTrans]
           ([CompanyID]
           ,[WorkflowID]
           ,[TransType]
           ,[WorkflowTransStatus]
           ,[CreatedBy]
           ,[CreatedDate]
           ,[CreatedDescription]
           ,[AssignedToType]
           ,[UserID]
           ,[UserName]
		   ,[MenuID]) values
		   (@CompanyID, @WorkflowID, 'User Action', 'Created', NULL, getdate(), @WfDescription, 'User', @ToUserID, @ToUserName, @MenuID)

	END
END











































-- SQL_STORED_PROCEDURE UserPrintLog_Create




CREATE PROCEDURE[dbo].[UserPrintLog_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @LogCount					INT
	DECLARE @ReferenceTableRecordID		INT

	SET @ReferenceTableRecordID = @ID

	SELECT @LogCount = COUNT(ID) 
		FROM SysUserPrintLog 
	WHERE MenuID					= @MenuID
	  AND ReferenceTableRecordID	= @ReferenceTableRecordID

	IF ISNULL(@LogCount , 0) = 0
	BEGIN

		INSERT INTO SysUserPrintLog
		(
			 [CompanyID]
			,[MenuID]
			,[UserID]
			,[ReferenceTableRecordID]
			,[PrintCount]
			,[ActionDate]
		)
		VALUES
		(
			@CompanyID,
			@MenuID	,
			@UserID	,
			@ReferenceTableRecordID	,
			0 ,
			GETDATE()	
		)
	 END
	 ELSE
	 BEGIN
	
		UPDATE SysUserPrintLog
			SET	PrintCount				= PrintCount + 1 ,
				ActionDate				= GETDATE()		,
				ReferenceTableRecordID	= @ReferenceTableRecordID
		WHERE MenuID					= @MenuID
		  AND ReferenceTableRecordID	= @ReferenceTableRecordID
	
	 END
	
END




