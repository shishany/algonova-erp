-- SQL_STORED_PROCEDURE CRMAccountConflictRpt_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMAccountConflictRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
					
	DECLARE	@DescriptionEn						VARCHAR(250)		DECLARE	@DescriptionAr						VARCHAR(250)				

	DECLARE	@Mobile								VARCHAR(100)		DECLARE	@Tel								VARCHAR(100)

	DECLARE @DescriptionFlag					BIT					DECLARE @MobileFlag							BIT
	DECLARE @TelFlag							BIT					DECLARE @CustomerFlag						BIT 
	DECLARE @AccountFlag						BIT

	DECLARE	@AccountID							INT					DECLARE @CustID								INT			

	SELECT	@DescriptionEn			= DescriptionEn					, @DescriptionAr		= DescriptionAr					, 
			@Mobile					= Mobile						, @Tel					= Tel							, 
			@DescriptionFlag		= ISNULL(DescriptionFlag , 0)	, 
			@MobileFlag				= ISNULL(MobileFlag , 0)		, @TelFlag				= ISNULL(TelFlag , 0)			,
			@CustomerFlag			= ISNULL(CustomerFlag , 0)		, @AccountFlag			= ISNULL(AccountFlag , 0)	
		FROM CRMAccountConflictRpt  
	WHERE ID = @ID
	
	IF @DescriptionFlag = 0 OR ISNULL(@DescriptionEn , '') = ''
		SET @DescriptionEn = NULL

	IF @DescriptionFlag = 0 OR ISNULL(@DescriptionAr , '') = ''
		SET @DescriptionAr = NULL

	IF @MobileFlag = 0 OR ISNULL(@Mobile , '') = ''
		SET @Mobile = NULL

	IF @TelFlag = 0 OR ISNULL(@Tel , '') = ''
		SET @Tel = NULL

	-- Delete Temp Table
	DELETE FROM CRMAccountConflictTemp
		WHERE RptID = @ID

	INSERT INTO CRMAccountConflictTemp
		(	CompanyID		, RptID			, 
			Type			, CustID		, AccountID		, 
			DescriptionEn	, DescriptionAr	, Tel 			, Mobile
		)
	SELECT	@CompanyID		, @ID			,
			'Customer'		, ID			, NULL			,
			DescriptionEn	, DescriptionAr , Tel			, Mobile
		FROM CustTable
	WHERE ( @DescriptionEn		IS NULL	
			OR DescriptionEn	LIKE '%' + @DescriptionEn	+ '%' )
	  AND ( @DescriptionAr		IS NULL	
			OR DescriptionAr	LIKE '%' + @DescriptionAr	+ '%' )
	  AND ( @Tel				IS NULL	
			OR Tel				LIKE '%' + @Tel				+ '%')
	  AND ( @Mobile				IS NULL	
			OR Mobile			LIKE '%' + @Mobile			+ '%')
	  AND @CustomerFlag			= 1

	UNION

	SELECT	@CompanyID		, @ID			,
			'Account'		, CustID		, ID AccountID	, 
			DescriptionEn	, DescriptionAr , Telephone		, Mobile
		FROM CRMAccounts
	WHERE ( @DescriptionEn		IS NULL	
			OR DescriptionEn	LIKE '%' + @DescriptionEn	+ '%' )
	  AND ( @DescriptionAr		IS NULL	
			OR DescriptionAr	LIKE '%' + @DescriptionAr	+ '%' )
	  AND ( @Tel				IS NULL	
			OR Telephone		LIKE '%' + @Tel				+ '%')
	  AND ( @Mobile				IS NULL	
			OR Mobile			LIKE '%' + @Mobile			+ '%')
	  AND @AccountFlag			= 1

END



-- SQL_STORED_PROCEDURE CRMAccounts_Create

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMAccounts_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE	@AccountID					INT					DECLARE	@AccountTypeID				VARCHAR(50)
	DECLARE	@CustID						INT					DECLARE	@IndustryID					INT	
	DECLARE @DescriptionEn				VARCHAR(250)		DECLARE @DescriptionAr				VARCHAR(250)
	DECLARE @Telephone					VARCHAR(50)			DECLARE @Mobile						VARCHAR(50)
	DECLARE @RegistrationNumber			VARCHAR(20)

	DECLARE @CountryDialingCodes		VARCHAR(10)
	DECLARE	@TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@AccountID			= ID					, @AccountTypeID	 = AccountTypeID		, 
			@DescriptionEn		= DescriptionEn			, @DescriptionAr	 = DescriptionAr		, 
			@CustID				= CustID				, @IndustryID		 = IndustryID			, 
			@Telephone			= Telephone				, @Mobile			 = Mobile				,
			@RegistrationNumber	= RegistrationNumber
		FROM CRMAccounts
	WHERE ID = @ID

	SELECT @CountryDialingCodes = CountryDialingCodes 
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID

	SET @CountryDialingCodes = ISNULL(@CountryDialingCodes , '')

	-- ### ### Validation ### ### START
	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CRMAccounts
	WHERE ID							<> @ID
	 -- AND DescriptionEn					LIKE '%' + @DescriptionEn	+ '%' -- For TrakLink - Please do'not clear
	  AND DescriptionEn					= @DescriptionEn
	  AND ISNULL(DescriptionEn	, '')	<> ''

	IF @TransCount > 0
	BEGIN

		SET @ErrorMessage = 'Account Name English already registered to another Accounts' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'أسم الحساب بالفعل مسجله لحساب اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CustTable
	WHERE DescriptionEn					= @DescriptionEn
		--DescriptionEn					LIKE '%' + @DescriptionEn	+ '%' -- For TrakLink - Please do'not clear
	  AND ISNULL(DescriptionEn	, '')	<> ''

	IF @TransCount > 0
	BEGIN

		SET @ErrorMessage = 'Account Name English already registered to another Customer' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'أسم الحساب بالفعل مسجله لعميل اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CRMAccounts
	WHERE ID							<> @ID
	  AND DescriptionAr					= @DescriptionAr
	  --AND DescriptionAr					LIKE '%' + @DescriptionAr	+ '%' -- For TrakLink - Please do'not clear
	  AND ISNULL(DescriptionAr	, '')	<> ''

	IF @TransCount > 0
	BEGIN

		SET @ErrorMessage = 'Account Name Arabic already registered to another Accounts' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'أسم الحساب بالفعل مسجله لحساب اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CustTable
	WHERE DescriptionAr					= @DescriptionAr
		--DescriptionAr					LIKE '%' + @DescriptionAr	+ '%' -- For TrakLink - Please do'not clear
	  AND ISNULL(DescriptionAr	, '')	<> ''

	IF @TransCount > 0
	BEGIN

		SET @ErrorMessage = 'Account Name Arabic already registered to another Customer' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'أسم الحساب بالفعل مسجله لعميل اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CRMAccounts
	WHERE ID					<> @ID
	  --AND Mobile				LIKE '%' + @Mobile	+ '%' -- For TrakLink - Please do'not clear
	  AND Mobile				= @Mobile
	  AND Mobile				<> @CountryDialingCodes
	  AND ISNULL(Mobile	, '')	<> ''

	IF @TransCount > 0
	BEGIN
		
		SET @ErrorMessage = 'Mobile Number already registered to another Accounts' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم الموبايل بالفعل مسجله لحساب اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CustTable
	WHERE Mobile				= @Mobile
		--Mobile				LIKE '%' + @Mobile	+ '%' -- For TrakLink - Please do'not clear
	  AND Mobile				<> @CountryDialingCodes
	  AND ISNULL(Mobile	, '')	<> ''

	IF @TransCount > 0
	BEGIN

		SET @ErrorMessage = 'Mobile Number already registered to another Customer' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم الموبايل بالفعل مسجله لعميل اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CRMAccounts
	WHERE ID						<> @ID
	  AND Telephone					= @Telephone 
	 -- AND Telephone					LIKE '%' + @Telephone + '%' -- For TrakLink - Please do'not clear
	  AND Telephone					<> @CountryDialingCodes
	  AND ISNULL(Telephone	, '')	<> ''

	IF @TransCount > 0
	BEGIN
		
		SET @ErrorMessage = 'Telephone Number already registered to another Accounts' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم الهاتف بالفعل مسجله لحساب اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM CustTable
	WHERE Tel					= @Telephone 
	  AND Tel					<> @CountryDialingCodes
		--Tel					LIKE '%' + @Telephone + '%' -- For TrakLink - Please do'not clear
	  AND ISNULL(Tel	, '')	<> ''

	IF @TransCount > 0
	BEGIN

		SET @ErrorMessage = 'Telephone Number already registered to another Customer' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم الهاتف بالفعل مسجله لعميل اخر ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	IF @Telephone = @Mobile AND ISNULL(@Mobile, '') NOT IN (@CountryDialingCodes, '')
	BEGIN
		
		SET @ErrorMessage = 'You cannot enter the same Number for Telephone and Mobile' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لا يجوز ادخال نفس الرقم للتلفون و الموبايل ' 

		RAISERROR(@ErrorMessage, 18 , 2)
		RETURN

	END

	IF @RegistrationNumber IS NOT NULL
	BEGIN
		
		IF LEN(@RegistrationNumber) > 10 OR LEN(@RegistrationNumber) < 10
		BEGIN 
			
			SET @ErrorMessage = 'Registratione Number Should be 10 Digits ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Registratione Number Should be 10 Digits ' 

			RAISERROR(@ErrorMessage, 18 , 2)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM CustTable
		WHERE RegistrationNumber	= @RegistrationNumber
		 -- AND ISNULL(RegistrationNumber	, '')	<> ''

		IF @TransCount > 0
		BEGIN

			SET @ErrorMessage = 'Registration Number already registered to another Customer' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'السجل التجاري بالفعل مسجل لعميل اخر ' 

			RAISERROR(@ErrorMessage, 18 , 2)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM CRMAccounts
		WHERE ID					<> @ID
		  AND RegistrationNumber	= @RegistrationNumber

		IF @TransCount > 0
		BEGIN

			SET @ErrorMessage = 'Registration Number already registered to another Accounts' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'السجل التجاري بالفعل مسجل لحساب اخر ' 

			RAISERROR(@ErrorMessage, 18 , 2)
			RETURN

		END

	END
	-- ### ### Validation ### ### END

END


-- SQL_STORED_PROCEDURE CRMAccounts_CreateCustomer

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,19-7-2015,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[CRMAccounts_CreateCustomer]
	 @MenuID INT , @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE @CustID							INT						DECLARE @DescriptionAr					VARCHAR(250)
	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @ReceiptMethodID				INT						
	DECLARE @Address						VARCHAR(255)			DECLARE @Note							VARCHAR(255)			
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate					DATE			
	DECLARE @SiteID							INT						DECLARE @StoreID						INT
	DECLARE @Location						VARCHAR(250)
	DECLARE @AccountID						INT						DECLARE @AccountManager					INT						
	DECLARE @AccountTypeID					VARCHAR (50)			DECLARE @CustMainID						INT						
	DECLARE @Code							VARCHAR(50)				DECLARE @CustTelephone					VARCHAR(250)
	DECLARE @CountryID						VARCHAR(250)			DECLARE @CityID							INT
	DECLARE @IndustryID						INT						DECLARE @Fax							VARCHAR(250)
	DECLARE @WebSite						VARCHAR(250)			DECLARE @ContactName					NVARCHAR(250)
	DECLARE	@PrimaryContact					BIT						DECLARE @Telephone						VARCHAR(250)			
	DECLARE @Mobile							VARCHAR(250)			DECLARE @Email							VARCHAR(250)			
	DECLARE @NoteTrans						VARCHAR(250)			DECLARE @ParentID						INT
	DECLARE @PaymnetTerm					INT						DECLARE @CustGroupID					INT
	DECLARE @TaxGroupID						INT
	DECLARE @DescriptionEn_C				VARCHAR(250)			DECLARE @DescriptionAr_C				VARCHAR(250)
	DECLARE @RoleID							INT						DECLARE @ContactReferenceTypeID			INT

	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@AccountTypeID			= AccountTypeID				, 
			@ParentID				= ParentID					, @PaymnetTerm			= PaymentTermID				,
			@DescriptionEn			= DescriptionEn				, @DescriptionAr		= DescriptionAr				,
			@CustID					= CustID					, @IndustryID			= IndustryID				,
			@CustGroupID			= CustGroupID				, @TaxGroupID			= TaxGroupID				, 
			@CountryID				= CountryID					, @CityID				= CityID					, 
			@AccountManager			= AccountManagerID			, @CustTelephone		= Telephone					,
			@Fax					= Fax						, @WebSite				= WebSite					, 
			@Address				= Address					, @Location				= Location					, 
			@Note					= Note							
		FROM CRMAccounts
	WHERE ID = @ID

	IF @CustID IS NOT NULL
	BEGIN
		 SET @ErrorMessage = 'Customer Already Created - Account : ' + CONVERT(VARCHAR(10) , @ID)
		
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN
	END

	IF @CustGroupID IS NULL
	BEGIN
		 SET @ErrorMessage = 'Kindly go to the  accounts  table and choose customer group for this account : ' + CONVERT(VARCHAR(10) , @ID)
		
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN
	END
	
	SET @CustMainID = NULL

	INSERT INTO CustTable
		(	CompanyID					, ParentID								, Code							, CustGroupID				,
			CustTypeID					, DescriptionEn							, DescriptionAr					, InvoiceCustID				, 
			CustUserID					, AccountStatusID						, CustPostingProfileID			, 
			PaymentTermID														, ReceiptMethodID				, InvestorTypeID			, 
			IgnoreCreditLimit			, CreditLimit							, CreditLimitExceed				, 
			AllowInvoicesTransactions	, AllowReceiptsTransactions				, ConsiderParentCredit			, 
			CreditBlocked				, AllowOverdue							, ExpiryDate					, 
			Tel							, Fax									, WebSite						, Mobile					,
			Logo						, Email									, MapUrl						, 
			SalesManID					, OrgCategoryID							, Address						, 
			CountryID					, CityID								, RegistrationNumber			, RegistrationCityOfIssue	,	
			TaxNumber					, TaxGroupID							, TaxExemptionNumber			,
			VendID						, CreatedUser							, CreatedDate					, Note						)
	SELECT	@CompanyID					, CA.ParentID							, '****'						, @CustGroupID				,
			NULL						, CA.DescriptionEn						, CA.DescriptionAr				, NULL						,
			NULL						, 'Created'								, CG.CustPostingProfileID		, 
			ISNULL(CA.PaymentTermID		, CG.PaymentTermID)						, CG.ReceiptMethodID			, CG.InvestorTypeID			, 
			CG.IgnoreCreditLimit		, 0										, 0								, 
			CG.AllowInvoicesTransactions, CG.AllowReceiptsTransactions			, NULL							, 
			NULL						, CG.AllowOverdue						, NULL							, 
			CA.Telephone				, CA.Fax								, CA.WebSite					, CA.Mobile					,
			NULL						, NULL									, NULL							,
			CA.AccountManagerID			, NULL									, CA.Address					, 
			CA.CountryID				, CA.CityID								, NULL							, NULL						,
			NULL						, ISNULL(@TaxGroupID , CG.TaxGroupID)	, NULL							, 
			NULL						, @UserID								, GETDATE()						, CA.Note
		FROM CRMAccounts CA
				INNER JOIN CustGroups CG ON  CG.ID = CA.CustGroupID
	WHERE CA.ID = @ID
		
	SET @CustMainID = SCOPE_IDENTITY()

	IF @CustMainID IS NULL
	BEGIN
		SET @ErrorMessage = 'Customer Not Created'
			
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN
	END

	INSERT INTO CustContacts
		(	CompanyID		, CustID		, DescriptionEn				, DescriptionAr		, 
			PrimaryContact	, RoleID		, ContactReferenceTypeID	, 
			Telephone		, Mobile		, Fax						, Email				, 
			Address			, Note			)
	SELECT	@CompanyID		, @CustMainID	, DescriptionEn				, DescriptionAr		,
			PrimaryContact	, RoleID		, ContactReferenceTypeID	, 
			Telephone		, Mobile		, NULL						, Email				, 
			NULL			, Note
		FROM CRMAccountContacts
	WHERE AccountID = @ID

	EXECUTE CustTable_Create		NULL , @CustMainID , @CompanyID , @UserID , @LanguageID
	EXECUTE CustTable_FinalApprove	NULL , @CustMainID , @CompanyID , @UserID , @LanguageID
		

	UPDATE CRMAccounts
		SET CustID = @CustMainID
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE CRMActivities_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMActivities_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @ActivityTypeID					INT						DECLARE @ActivityStatusID					VARCHAR(50)			
	DECLARE @AccountID						INT						DECLARE @CustID								INT
	DECLARE @OpportunityID					INT						DECLARE @CampaignID							INT					
	DECLARE @ContactID						INT						DECLARE @CustID_A							INT
	DECLARE @ActivityReferenceID			INT						DECLARE @ActivityDate						DATETIME			
	DECLARE @ResultTypeID					INT
	DECLARE @PriorityID						VARCHAR(50)				DECLARE @AssignedFrom						INT					
	DECLARE @AssignedTo						VARCHAR(250)
	DECLARE @Note							NVARCHAR(1500)			DECLARE @ActionTypeID						INT					
	DECLARE @ActionNote						NVARCHAR(1500)
	DECLARE @ActionDate						DATETIME				DECLARE @ActionTime							DATETIME			
	DECLARE @LastUpdateDate					DATETIME
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate						DATETIME
	DECLARE	@DescriptionEn					VARCHAR(250)			DECLARE	@DescriptionAr						NVARCHAR(250)		
	DECLARE @AccountManager					INT
	DECLARE @LeadSourceID					INT						DECLARE @ActivityTypeActionID				INT
	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT	@ActivityTypeID			= ActivityTypeID			, @ActivityStatusID				= ActivityStatusID			, 
			@AccountID				= AccountID					, @CustID						= CustID					,
			@OpportunityID			= OpportunityID				, @CampaignID					= CampaignID				, 
			@ContactID				= ContactID					, @ActivityReferenceID			= ActivityReferenceID		, 
			@ActivityDate			= ActivityDate				, @ResultTypeID					= ResultTypeID				, 
			@PriorityID				= PriorityID				, 
			@AssignedFrom			= AssignedFrom				, @AssignedTo					= AssignedTo				, 
			@ActionTypeID			= ActionTypeID				, @ActionNote					= ActionNote				,
			@ActionDate				= ActionDate				, @ActionTime					= ActionTime				, 
			@LastUpdateDate			= LastUpdateDate
		FROM CRMActivities
	WHERE ID = @ID
	
	IF @ActivityStatusID = 'Created' 
	BEGIN	
		
		IF (@AccountID IS NULL AND @CustID IS NULL)
			OR (@AccountID IS NOT NULL AND @CustID IS NOT NULL)
		BEGIN
			SET @ErrorMessage = 'You Should Choose Customer Or Account Not Both'
		
			RAISERROR(@ErrorMessage,18,1)
			RETURN	
		END

		IF @AccountID IS NOT NULL
		BEGIN
			SELECT @CustID_A = CustID
				FROM CRMAccounts
			WHERE ID = @AccountID

			IF @CustID_A IS NOT NULL
			BEGIN
				SET @ErrorMessage = 'This account is Customer Number : ' + CONVERT(VARCHAR(10) , @CustID_A)
		
				RAISERROR(@ErrorMessage,18,1)
				RETURN
				
			END

		END

		IF @ActionDate IS NOT NULL AND CONVERT(DATE,@ActivityDate) > CONVERT(DATE,@ActionDate)
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = ' Activity Date Must Be Less Than Or Equal Action Date '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ النشاط لابد أن يكون أقل من أو يساوى تاريخ الاجراء التالي'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

	END
END


-- SQL_STORED_PROCEDURE CRMActivities_CreateOpportunity

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,19-7-2015,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMActivities_CreateOpportunity]
	 @MenuID INT , @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN
	
	DECLARE @ActivityTypeID				INT						DECLARE @ActivityStatusID			VARCHAR(50)			
	DECLARE @AccountID					INT						DECLARE @CustID						INT
	DECLARE @OpportunityID				INT						DECLARE @CampaignID					INT					
	DECLARE @ContactID					INT						DECLARE @CustID_A					INT
	DECLARE @ActivityReferenceID		INT						DECLARE @ActivityDate				DATETIME			
	DECLARE @ResultTypeID				INT						DECLARE @PriorityID					VARCHAR(50)				
	DECLARE @AssignedFrom				INT						DECLARE @AssignedTo					VARCHAR(250)
	DECLARE @ActionTypeID				INT						DECLARE @ActionNote					NVARCHAR(500)
	DECLARE @ActionDate					DATETIME				DECLARE @ActionTime					DATETIME			
	DECLARE @LastUpdateDate				DATETIME				DECLARE @Note						NVARCHAR(500)			
	DECLARE @CreatedUser				INT						DECLARE @CreatedDate				DATETIME
	DECLARE	@DescriptionEn				VARCHAR(250)			DECLARE	@DescriptionAr				NVARCHAR(250)		
	DECLARE @AccountManager				INT						DECLARE @LeadSourceID				INT					
	
	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@ActivityTypeID			= ActivityTypeID			, @ActivityStatusID				= ActivityStatusID			, 
			@AccountID				= AccountID					, @CustID						= CustID					,
			@OpportunityID			= OpportunityID				, @CampaignID					= CampaignID				, 
			@ContactID				= ContactID					, @ActivityReferenceID			= ActivityReferenceID		, 
			@ActivityDate			= ActivityDate				, @ResultTypeID					= ResultTypeID				, 
			@PriorityID				= PriorityID				, 
			@AssignedFrom			= AssignedFrom				, @AssignedTo					= AssignedTo				, 
			@ActionTypeID			= ActionTypeID				, @ActionNote					= ActionNote				,
			@ActionDate				= ActionDate				, @ActionTime					= ActionTime				, 
			@LastUpdateDate			= LastUpdateDate
		FROM CRMActivities
	WHERE ID = @ID

	--IF @ActivityStatusID NOT IN ('Completed','Rejected')   --It's not obilgatory to be incomplete. it's supposed to be complete. (Marwa)
	IF @ActivityStatusID NOT IN ('Rejected')
	BEGIN 
		
		IF (@AccountID IS NULL AND @CustID IS NULL)
			OR (@AccountID IS NOT NULL AND @CustID IS NOT NULL)
		BEGIN
			SET @ErrorMessage = 'You Should Choose Customer Or Account Not Both'
		
			RAISERROR(@ErrorMessage,18,1)
			RETURN	
		END

		IF @AccountID IS NOT NULL
		BEGIN
			SELECT @CustID_A = CustID
				FROM CRMAccounts
			WHERE ID = @AccountID

			IF @CustID_A IS NOT NULL
			BEGIN
				SET @ErrorMessage = 'This account is Customer Number : ' + CONVERT(VARCHAR(10) , @CustID_A)
		
				RAISERROR(@ErrorMessage,18,1)
				RETURN
				
			END

		END

		SELECT	@LeadSourceID	= LeadSourceID		,
				@AccountManager	= AccountManagerID
			 FROM CRMAccounts
		WHERE ID = @AccountID
		
		IF @OpportunityID IS NOT NULL
		BEGIN
			SET @ErrorMessage = 'There IS Opportunity For This Activity '
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END 
		
		SET @DescriptionEn = 'Created From Activity : ' + Convert(VARCHAR(250) , @ID)
		SET @DescriptionAr = 'انشأت من نشاط رقم  : '	+ Convert(VARCHAR(250) , @ID)

		INSERT INTO CRMOpportunities
			(	CompanyID			, SalesQuotationID	, CustID				, AccountID							, 
				ProductID			, DescriptionEn		, DescriptionAr			, 
				OpportunityTypeID	, StageID			, LeadSourceID,
				--AccountManager		, OpportunityOwnerID	,
				 OpportunityValue	, CustomerBudgetAmount	, EstimatedClosingDate				, 
				SiteID				, StoreID			, NextStepNote			, 
				CostingAmount		, LastUpdatedDate	, CreatedUser			, CreatedDate						, 
				Note
			)
		VALUES
			(	@CompanyID			, NULL				, @CustID				, @AccountID						, 
				NULL				, @DescriptionEn	, @DescriptionAr		, 
				NULL				, 1					,  @LeadSourceID		,
				--@AccountManager		, NULL				, 
				 0					, 0						, ISNULL(@ActionDate, GETDATE())	, 
				NULL				, NULL				, @ActionNote			, 
				0					, GETDATE()			, @UserID				, GETDATE()							, 
				@Note
			)

		SET @OpportunityID = SCOPE_IDENTITY()

		UPDATE CRMActivities
			SET OpportunityID = @OpportunityID
		WHERE ID = @ID

	END
	ELSE 
	BEGIN
		--SET @ErrorMessage = 'Status Should Not Be [Completed] OR [Rejected] '
		SET @ErrorMessage = 'Status Should Not Be [Rejected] '
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END 		
END



-- SQL_STORED_PROCEDURE CRMActivities_DelegateActivity

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMActivities_DelegateActivity] 
	@ID as INT
	
AS
BEGIN
	Declare @NewActivityID int
	
	--select @NewActivityID = MAX(ActivityID)+1 from ProspectActivities 
	--	where ProspectID = (select top 1 ProspectID from ProspectActivities where [ID] = @ID)
	
	---- create new activity
	--insert ProspectActivities 
	--	(ActivityID,ReferenceID,ProspectID,OpportunityID,ContactID_ID,ActivityTypeID,
	--	ActivityDate,Priority,AssignedFrom,AssignedTo,Note,
	--	DueDate,ActivityStatusID,LastUpdateDate,ID,ParentActivityID) 
	--select 
	--	@NewActivityID,ReferenceID,ProspectID,OpportunityID,ContactID_ID,ActivityTypeID,
	--	GETDATE(),Priority,System_user,DelegatedTo,DelegatedNote, 
	--	getdate(), 'Created',getdate(),newid(),ActivityID 
	--	from ProspectActivities where [ID] = @ID
	
	---- Update Current Activity (status = Completed) (delegatedate = today)
	--update ProspectActivities 
	--	set ActivityStatusID = 'Completed',DelegatedDate = getdate() where [ID] = @ID
END











































-- SQL_STORED_PROCEDURE CRMActivities_FinalApprove
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMActivities_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @ActivityTypeID					INT						DECLARE @ActivityStatusID					VARCHAR(50)			
	DECLARE @AccountID						INT						DECLARE @CustID								INT
	DECLARE @OpportunityID					INT						DECLARE @CampaignID							INT					
	DECLARE @ContactID						INT						DECLARE @AssignedFrom_Emp					INT
	DECLARE @ActivityReferenceID			INT						DECLARE @ActivityDate						DATETIME			
	DECLARE @ResultTypeID					INT
	DECLARE @PriorityID						VARCHAR(50)				DECLARE @AssignedFrom						INT					
	DECLARE @AssignedTo						VARCHAR(250)
	DECLARE @Note							NVARCHAR(1500)			DECLARE @ActionTypeID						INT					
	DECLARE @ActionNote						NVARCHAR(1500)
	DECLARE @ActionDate						DATETIME				DECLARE @ActionTime							DATETIME			
	DECLARE @LastUpdateDate					DATETIME
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate						DATETIME
	DECLARE	@DescriptionEn					VARCHAR(250)			DECLARE	@DescriptionAr						NVARCHAR(250)		
	DECLARE @AccountManager					INT
	DECLARE @LeadSourceID					INT						DECLARE @ActivityTypeActionID				INT
	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT	@ActivityTypeID				= ActivityTypeID			, @ActivityStatusID			= ActivityStatusID		, 
			@AccountID	 				= AccountID					, @CustID					= CustID				,
			@OpportunityID				= OpportunityID				, @CampaignID				= CampaignID			, 
			@ContactID					= ContactID					, 							  
			@ActivityReferenceID		= ActivityReferenceID		, @ActivityDate				= ActivityDate			, 
			@ResultTypeID				= ResultTypeID				, @PriorityID				= PriorityID			, 
			@AssignedFrom				= AssignedFrom				, @AssignedTo				= AssignedTo			, 
			@ActionTypeID				= ActionTypeID				, @ActionNote				= ActionNote			,
			@ActionDate					= ActionDate				, @ActionTime				= ActionTime			, 
			@LastUpdateDate				= LastUpdateDate			, @Note						= Note
		FROM CRMActivities
	WHERE ID = @ID
	
	----Added by samah : to get the @Assigned from 
	SELECT @AssignedFrom_Emp			= ID
		FROM HrEmpTable	
	WHERE UserID = @UserID


	IF @ActivityStatusID = 'InProcess' 
	BEGIN	
		IF (@AccountID IS NULL		AND @CustID IS NULL)
		OR (@AccountID IS NOT NULL  AND @CustID IS NOT NULL)
		BEGIN
			SET @ErrorMessage = 'You Should Choose Customer Or Account Not Both'
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN	
		END

		SELECT @ActivityTypeActionID = ActivityTypeID 
			FROM CRMActivityActionTypes
		WHERE ID = @ActionTypeID	

		IF ISNULL(@ActivityTypeActionID,0) > 0 OR @ActivityTypeActionID IS NOT NULL
		BEGIN

			IF @ActionDate IS NULL OR CONVERT(DATE,@ActivityDate) > CONVERT(DATE,@ActionDate)
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = ' Activity Date Must Be Less Than Or Equal Action Date '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ النشاط لابد أن يكون أقل من أو يساوى تاريخ الاجراء التالي'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			INSERT INTO CRMActivities
				(	CompanyID		, ActivityTypeID		, ActivityStatusID						, 
					AccountID		, CustID				, ActivityDate							, 
					OpportunityID	, CampaignID			, ContactID								, ActivityReferenceID	, 
					ResultTypeID	, PriorityID			, AssignedFrom							, OldActivityID			,
					AssignedTo		, Note					, 
					CreatedUser			, 
					CreatedDate		)
					
			SELECT	@CompanyID		, @ActivityTypeActionID	, 'Created'								, 
					@AccountID		, @CustID				, @ActionDate							,
					@OpportunityID	, @CampaignID			, @ContactID							, @ActivityReferenceID	,
					@ResultTypeID	, @PriorityID			, @AssignedFrom_Emp						, @ID					,
					NULL			, @Note					, 
					@UserID				,
					GETDATE()			
		END 

		UPDATE CRMActivities
			SET ActivityStatusID = 'Completed'
		WHERE ID = @ID
	END
END


-- SQL_STORED_PROCEDURE CRMActivities_FirstApprove




-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMActivities_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ActivityStatusID				VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE @CustID							INT
	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@ActivityStatusID	= ActivityStatusID	,
			@AccountID			= AccountID			, 
			@CustID				= CustID
		FROM CRMActivities	
	WHERE ID = @ID
	
	IF @ActivityStatusID = 'Created'
	BEGIN
		
		IF (@AccountID IS NULL AND @CustID IS NULL)
			OR (@AccountID IS NOT NULL AND @CustID IS NOT NULL)
		BEGIN
			SET @ErrorMessage = 'You Should Choose Customer Or Account Not Both'
		
			RAISERROR(@ErrorMessage,18,1)
			RETURN	
		END

		UPDATE CRMActivities
			SET ActivityStatusID	= 'InProcess'			
		WHERE ID = @ID
		
	END
END







































-- SQL_STORED_PROCEDURE CRMActivities_Reject

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMActivities_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @ActivityStatusID				VARCHAR(50)
	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@ActivityStatusID = ActivityStatusID
		FROM CRMActivities	
	WHERE ID = @ID

	IF @ActivityStatusID = 'Created'
	BEGIN		
		UPDATE CRMActivities
			SET ActivityStatusID	= 'Rejected'
		WHERE ID = @ID
	END
END








































-- SQL_STORED_PROCEDURE CRMActivities_Revoke
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMActivities_Revoke] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @ActivityTypeID					INT						DECLARE @ActivityStatusID					VARCHAR(50)			
	DECLARE @AccountID						INT						DECLARE @CustID								INT
	DECLARE @OpportunityID					INT						DECLARE @CampaignID							INT					
	DECLARE @ContactID						INT
	DECLARE @ActivityReferenceID			INT						DECLARE @ActivityDate						DATETIME			
	DECLARE @ResultTypeID					INT
	DECLARE @PriorityID						VARCHAR(50)				DECLARE @AssignedFrom						INT					
	DECLARE @AssignedTo						VARCHAR(250)
	DECLARE @Note							NVARCHAR(1500)			DECLARE @ActionTypeID						INT					
	DECLARE @ActionNote						NVARCHAR(1500)
	DECLARE @ActionDate						DATETIME				DECLARE @ActionTime							DATETIME			
	DECLARE @LastUpdateDate					DATETIME
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate						DATETIME
	DECLARE	@DescriptionEn					VARCHAR(250)			DECLARE	@DescriptionAr						NVARCHAR(250)		
	DECLARE @AccountManager					INT
	DECLARE @LeadSourceID					INT						DECLARE @ActivityTypeActionID				INT
	DECLARE @TransCount						INT						DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@ActivityTypeID			= ActivityTypeID		, @ActivityStatusID	= ActivityStatusID		, 
			@AccountID	 			= AccountID				, @CustID			= CustID				,
			@OpportunityID			= OpportunityID			, @CampaignID		= CampaignID			, 
			@ContactID				= ContactID				, 					  
			@ActivityReferenceID	= ActivityReferenceID	, @ActivityDate		= ActivityDate			, 
			@ResultTypeID			= ResultTypeID			, @PriorityID		= PriorityID			, 
			@AssignedFrom			= AssignedFrom			, @AssignedTo		= AssignedTo			, 
			@ActionTypeID			= ActionTypeID			, @ActionNote		= ActionNote			,
			@ActionDate				= ActionDate			, @ActionTime		= ActionTime			, 
			@LastUpdateDate			= LastUpdateDate		, @Note				= Note
		FROM CRMActivities
	WHERE ID = @ID
	
	IF @ActivityStatusID = 'Completed' 
	BEGIN	

		
		IF @OpportunityID IS NOT NULL
		BEGIN

			SET @TransCount = 0 

			SELECT @TransCount = COUNT(ID) 
				FROM CRMOpportunities 
			WHERE ID		= @OpportunityID 
			  AND SalesQuotationID IS NOT NULL

			IF ISNULL(@TransCount,0) > 0
			BEGIN
			
				SET @ErrorMessage = 'Opportunity Created SQ ' 
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'Opportunity Created SQ ' 
				 
				RAISERROR(@ErrorMessage,18,1)
				RETURN

			END

			DELETE FROM CRMOpportunities 
				WHERE ID = @OpportunityID 
		END 

		SET @TransCount = 0 

		SELECT @TransCount = COUNT(ID) 
			FROM CRMActivities 
		WHERE OldActivityID		= @ID 
		  AND ActivityStatusID	<> 'Created'
		
		IF ISNULL(@TransCount,0) > 0
		BEGIN
			
			SET @ErrorMessage = 'New Activity Status Should be Created ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'New Activity Status Should be Created  ' 
				 
			RAISERROR(@ErrorMessage,18,1)
			RETURN

		END

		DELETE FROM CRMActivities 
			WHERE OldActivityID = @ID 

		UPDATE CRMActivities
			SET ActivityStatusID	= 'Created'	,
				OpportunityID		= NULL
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE CRMActivitiesGrandTotalRpt_Create


-- =============================================
-- Author:		<,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[CRMActivitiesGrandTotalRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID				VARCHAR(50)				DECLARE @Employees					VARCHAR(250)
	DECLARE @FromDate					DATE					DECLARE @ToDate						DATE
	DECLARE @ActivityTypeID				INT

	DECLARE @Companies					VARCHAR(250)			
	DECLARE @CompaniesDescriptionEn		VARCHAR(250)			DECLARE @CompaniesDescriptionAr		VARCHAR(250)
	DECLARE @EmployeesDescriptionEn		VARCHAR(250)			DECLARE @EmployeesDescriptionAr		VARCHAR(250)
	DECLARE @EmpID						INT						DECLARE @EmpCode					VARCHAR(50)
	DECLARE @EmpDescriptionEn			VARCHAR(250)			DECLARE @EmpDescriptionAr			VARCHAR(250)
	DECLARE @AccountID					INT						DECLARE @AccountDescriptionEn		VARCHAR(250)
	DECLARE @AccountDescriptionAr		VARCHAR(250)
	DECLARE @Customers					VARCHAR(250)			DECLARE @ServerName					VARCHAR(250)
	DECLARE @CustomersDescriptionEn		VARCHAR(250)			DECLARE @CustomersDescriptionAr		VARCHAR(250)
	DECLARE @ContactID					INT						DECLARE @ContactDescriptionEn		NVARCHAR(255)
	DECLARE	@ErrorMessage				VARCHAR(255)			DECLARE @ContactDescriptionAr		NVARCHAR(255)

	SELECT	
			@PeriodRangeID		= PeriodRangeID		,
			@FromDate			= FromDate			, 
			@ToDate				= ToDate	   		,
			@Employees			= Employees			
		FROM CRMActivitiesGrandTotalRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate		= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate			= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	
	--### @Employees
	SELECT @ID AS RptID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
		FROM HrEmpTable
	WHERE @Employees LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Employees LIKE			CONVERT(VARCHAR(10) , ID)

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
	

	UPDATE CRMActivitiesGrandTotalRpt 
		SET	FromDate				= @FromDate					,
			ToDate					= @ToDate					,
			EmpCode					= @EmpCode					,
			Employees				= @Employees				,
			EmpDescriptionEn		= @EmployeesDescriptionEn	,
			EmpDescriptionAr		= @EmployeesDescriptionAr	
	WHERE ID = @ID

	-- Delete temp table
	DELETE FROM CRMActivitiesGrandTotalTemp
		WHERE RptID = @ID

	SELECT	ActivityTypeID		, CompanyID			, AssignedFrom									,
			COUNT(ActivityTypeID) AS NumOfActivity	--, CONVERT(DATE,ActivityDate)	AS ActivityDate 
		INTO #Activities
		FROM CRMActivities
	WHERE ActivityStatusID	= 'Completed'
	  AND CONVERT(DATE, ActivityDate)	>= CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE, ActivityDate)	<= CONVERT(DATE , @ToDate)
	GROUP BY ActivityTypeID		, CompanyID	, AssignedFrom	--, 
	--		CONVERT(DATE,ActivityDate)
--	ORDER BY CONVERT(DATE,ActivityDate) DESC; 

	INSERT INTO CRMActivitiesGrandTotalTemp
		(	CompanyID					, RptID						, EmpID				, EmpCode		, 
			EmpDescriptionEn			, EmpDescriptionAr			, ActivityTypeID	, ActivityDate	,
			ActivityTypeDescriptionEn	, ActivityTypeDescriptionAr	, Qty				, 
			GrandTotal
		)
	SELECT @CompanyID					, @ID						, AssignedFrom		, ET.Code		,
			ET.FullNameEn				, ET.FullNameAr				, ActivityTypeID	, NULL	,
			ATyp.DescriptionEn			, ATyp.DescriptionAr		, NumOfActivity		, 
			0
		FROM #Activities					CRMA
			INNER JOIN HrEmpTable			ET		ON ET.ID		        = CRMA.AssignedFrom
			INNER JOIN CRMActivityTypes		ATyp	ON ATyp.ID		        = CRMA.ActivityTypeID
	WHERE (@Employees					IS NULL 
				OR ET.ID				IN (SELECT #Employees.EmpID	 FROM #Employees	WHERE RptID = @ID	))
	  --AND CONVERT(DATE, ActivityDate)	>= CONVERT(DATE , @FromDate)
	  --AND CONVERT(DATE, ActivityDate)	<= CONVERT(DATE , @ToDate)

	DROP TABLE #Activities

END



-- SQL_STORED_PROCEDURE CRMCampaigns_Create




-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMCampaigns_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN	
	DECLARE @Status		NVARCHAR(20)

	SELECT @STATUS	= CampaignStatusID
		FROM CRMCampaigns
			WHERE id = @ID

	IF @Status = 'Created'			
	BEGIN
		Exec CRMCampaigns_GetAccounts @MenuID , @ID , @CompanyID , @UserID , @LanguageID 
	END
END











































-- SQL_STORED_PROCEDURE CRMCampaigns_GetAccounts

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMCampaigns_GetAccounts] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @TargetedIndustries	NVARCHAR(50)
	DECLARE @Status				NVARCHAR(20)

	SELECT	@TargetedIndustries	= TargetedIndustries	,
			@Status				= CampaignStatusID
		FROM CRMCampaigns
	WHERE ID = @ID

	SELECT @ID AS ID , ID AS IndustryID , DescriptionEn , DescriptionAr INTO #TargetedIndustries
		FROM CRMIndustries
	WHERE @TargetedIndustries LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @TargetedIndustries LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @TargetedIndustries LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @TargetedIndustries LIKE			CONVERT(VARCHAR(10) , ID)

	IF ISNULL(@TargetedIndustries , '') = ''
		SET @TargetedIndustries = NULL

	IF @Status = 'Created'			
	BEGIN

		DELETE FROM CRMCampaignAccounts
			WHERE CampaignID = @ID
		
		INSERT INTO CRMCampaignAccounts
			(	CompanyID		, CampaignID	, AccountID			, 
				AccountTypeID	, IndustryID	, MainContactEmail	, MainContactTel
			)
		Select	@CompanyID		, @ID			, CRMA.ID			,
				AccountTypeID	, IndustryID	, ARMAC.Email		, ARMAC.Mobile
			FROM CRMAccounts CRMA
					LEFT OUTER JOIN CRMAccountContacts ARMAC ON ARMAC.AccountID = CRMA.ID
		WHERE @TargetedIndustries	IS NULL 
				OR EXISTS(SELECT Tind.IndustryID FROM #TargetedIndustries Tind WHERE Tind.IndustryID = CRMA.IndustryID )

	END
END


-- SQL_STORED_PROCEDURE CRMCampaigns_Start

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMCampaigns_Start] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @Status					NVARCHAR(50)
	DECLARE @TransCount				INT
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT @STATUS	= CampaignStatusID
		FROM CRMCampaigns
	WHERE ID = @ID

	IF @Status = 'Created'			
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM CRMCampaignAccounts
		WHERE CampaignID = @ID

		IF ISNULL(@TransCount , 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Not Exist Accounts'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد حسابات'
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE CRMCampaigns 
			SET CampaignStatusID = 'Started'
		WHERE ID = @ID

	END
END











































-- SQL_STORED_PROCEDURE CRMDailyActivitiesRpt_Create

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,12-16-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[CRMDailyActivitiesRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID				VARCHAR(50)				DECLARE @Employees					VARCHAR(250)
	DECLARE @FromDate					DATE					DECLARE @ToDate						DATE
	DECLARE @ActivityTypes				VARCHAR(250)

	DECLARE @Companies					VARCHAR(250)			
	DECLARE @CompaniesDescriptionEn		VARCHAR(250)			DECLARE @CompaniesDescriptionAr		VARCHAR(250)
	DECLARE @EmployeesDescriptionEn		VARCHAR(250)			DECLARE @EmployeesDescriptionAr		VARCHAR(250)
	DECLARE @EmpID						INT						DECLARE @EmpCode					VARCHAR(50)
	DECLARE @EmpDescriptionEn			VARCHAR(250)			DECLARE @EmpDescriptionAr			VARCHAR(250)
	DECLARE @AccountID					INT						DECLARE @AccountDescriptionEn		VARCHAR(250)
	DECLARE @AccountDescriptionAr		VARCHAR(250)
	DECLARE @Customers					VARCHAR(250)			DECLARE @ServerName					VARCHAR(250)
	DECLARE @CustomersDescriptionEn		VARCHAR(250)			DECLARE @CustomersDescriptionAr		VARCHAR(250)
	DECLARE @ContactID					INT						DECLARE @ContactDescriptionEn		NVARCHAR(255)
	DECLARE	@ErrorMessage				VARCHAR(255)			DECLARE @ContactDescriptionAr		NVARCHAR(255)

	SELECT	@Companies			= Companies			,
			@PeriodRangeID		= PeriodRangeID		,
			@FromDate			= FromDate			, 
			@ToDate				= ToDate	   		,
			@Employees			= Employees			,
			@Customers			= Customers			,
			@AccountID			= AccountID			,
			@ActivityTypes		= ActivityTypes
		FROM CRMDailyActivitiesRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate		= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate			= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE ISNULL(@Companies , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare(@Companies , CONVERT(VARCHAR(10) , ID))	= 1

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

	--### @Employees
	SELECT @ID AS RptID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
		FROM HrEmpTable
	WHERE ISNULL(@Employees , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare(@Employees , CONVERT(VARCHAR(10) , ID))	= 1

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
		--### @Customers
	SELECT @ID AS RptID , ID AS CustID , DescriptionEn , DescriptionAr INTO #Customers
		FROM CustTable
	WHERE ISNULL(@Customers , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare(@Customers , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Customers , '') = ''
	BEGIN
		SET @Customers				= NULL
		SET @CustomersDescriptionEn = 'All'
		SET @CustomersDescriptionAr = 'الكل'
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
	
	--1### @EmpCompanies
	SELECT @ID AS ID , ID AS ActivityTypeID , DescriptionEn , DescriptionAr INTO #CRMActivityTypes
		FROM CRMActivityTypes
	WHERE ISNULL(@ActivityTypes , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare(@ActivityTypes , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ActivityTypes , '') = ''
		SET @ActivityTypes = NULL

	IF @AccountID IS NOT NULL
	BEGIN
		SELECT	@AccountDescriptionEn	= DescriptionEn		,
				@AccountDescriptionAr	= DescriptionAr
			FROM CRMAccounts 
		WHERE ID = @AccountID	
	END

	UPDATE CRMDailyActivitiesRpt 
		SET Companies				= @Companies				,
			CompaniesDescriptionEn	= @CompaniesDescriptionEn	,
			CompaniesDescriptionAr	= @CompaniesDescriptionAr	,
			FromDate				= @FromDate					,
			ToDate					= @ToDate					,
			EmpCode					= @EmpCode					,
			Employees				= @Employees				,
			EmpDescriptionEn		= @EmployeesDescriptionEn	,
			EmpDescriptionAr		= @EmployeesDescriptionAr	,
			Customers				= @Customers				,
			CustomersDescriptionEn	= @CustomersDescriptionEn	, 
			CustomersDescriptionAr	= @CustomersDescriptionAr	,
			AccountDescriptionEn	= @AccountDescriptionEn		,
			AccountDescriptionAr 	= @AccountDescriptionAr		
	WHERE ID = @ID

	SELECT	ActivityTypeID		, AccountID			, CompanyID				,
			AssignedFrom							, ActivityStatusID			, ResultTypeID			,
			CustID				, ContactID			, ActionTypeID				, Note					,
			COUNT(ActionTypeID)	AS ActionType		, CONVERT(DATE,ActivityDate)	AS ActivityDate 
		INTO #Activities
		FROM CRMActivities
	WHERE ActivityStatusID	= 'Completed'
	GROUP BY ActivityTypeID		, AccountID			, CompanyID	,
			 AssignedFrom		 					, ActivityStatusID	, ResultTypeID	 , 
			 CustID				, CONVERT(DATE,ActivityDate)			, Note			, 
			 ContactID			, ActionTypeID
	ORDER BY CONVERT(DATE,ActivityDate) DESC;
	
	-- Delete temp table
	DELETE FROM CRMDailyActivitiesTemp
		WHERE RptID = @ID

	INSERT INTO CRMDailyActivitiesTemp
		(	CompanyID						, RptID									, ActivityDate					, 
			CustID							, CustDescriptionEn						, CustDescriptionAr				, 
			ActivityTypeID					, ActivityTypeDescriptionEn				, ActivityTypeDescriptionAr		, 
			EmpID							, EmpCode								, EmpDescriptionEn				, EmpDescriptionAr		  ,
			ActivityStatusID				, ActivityStatusDescriptionEn			, ActivityStatusDescriptionAr	, Note					  ,
			AccountID						, AccountDescriptionEn					, AccountDescriptionAr			, ContactID				  ,
			ActionTypeID					, ActionTypeDescriptionEn				, ActionTypeDescriptionAr		,
			ResultTypeID					, ResultTypeDescriptionEn				, ResultTypeDescriptionAr		, NumberOfActivity		,
			ContactDescriptionAr			, 
			ContactDescriptionEn
		)
	SELECT	DISTINCT
			@CompanyID						 , @ID									, CONVERT(DATE,ActivityDate)	,
			CT.ID							 , CT.DescriptionEn						, CT.DescriptionAr				,
			CRMA.ActivityTypeID				 , ATyp.DescriptionEn					, ATyp.DescriptionAr			, 
			ET.ID							 , ET.Code								, ET.FullNameEn					, ET.FullNameAr			, 
			ActivityStatusID				 , CRMAS.DescriptionEn					, CRMAS.DescriptionAr			, CRMA.Note	     		,
			CRMA.AccountID					 , CRMAC.DescriptionEn					, CRMAC.DescriptionAr			, CRMA.ContactID		,
			ActionTypeID					 , AATyp.DescriptionEn					, AATyp.DescriptionAr			, 
			ResultTypeID					 , ARTyp.DescriptionEn					, ARTyp.DescriptionAr			, CRMA.ActionType		,
			IIF(CAC.DescriptionAr IS NOT NULL, CAC.DescriptionAr, CC.DescriptionAr) , 
			IIF(CAC.DescriptionEn IS NOT NULL, CAC.DescriptionEn, CC.DescriptionEn) 
			--COUNT(CRMA.ID)
		FROM #Activities CRMA
			INNER JOIN HrEmpTable				ET		ON ET.ID		    = CRMA.AssignedFrom
			INNER JOIN CRMActivityTypes			ATyp	ON ATyp.ID		    = CRMA.ActivityTypeID
			LEFT  JOIN CustTable				CT		ON CT.ID		    = CRMA.CustID	
			LEFT  JOIN CRMActivityActionTypes	AATyp	ON AATyp.ID		    = CRMA.ActionTypeID
			LEFT  JOIN CRMActivityResultTypes	ARTyp	ON ARTyp.ID		    = CRMA.ResultTypeID
			LEFT  JOIN CRMActivityStatus		CRMAS	ON CRMAS.ID		    = CRMA.ActivityStatusID
			LEFT  JOIN CRMAccounts				CRMAC	ON CRMAC.ID		    = CRMA.AccountID
			LEFT JOIN  CRMAccountContacts		CAC		ON	CAC.AccountID	= CRMA.AccountID 
														AND CAC.ID			= CRMA.ContactID
			LEFT JOIN  CustContacts				CC		ON	CC.CustID		= CRMA.CustID 
														AND CC.ID			= CRMA.ContactID
	WHERE ISNULL(ET.ID, 0)				= ISNULL(@EmpID , ISNULL(ET.ID, 0))
	 AND (@ActivityTypes				IS NULL 
		OR CRMA.ActivityTypeID			IN (SELECT #CRMActivityTypes.ActivityTypeID FROM #CRMActivityTypes WHERE #CRMActivityTypes.ID = @ID))
	  AND (@Companies					IS NULL 
		OR CRMA.CompanyID				IN (SELECT #Companies.CompanyID				FROM #Companies	WHERE RptID = @ID	))
	  AND (@Customers					IS NULL 
		OR CT.ID						IN (SELECT #Customers.CustID				FROM #Customers	WHERE RptID = @ID	))
	  AND (@Employees					IS NULL 
		OR ET.ID						IN (SELECT #Employees.EmpID					FROM #Employees	WHERE RptID = @ID	))
	  AND CONVERT(DATE, ActivityDate)	>= CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE, ActivityDate)	<= CONVERT(DATE , @ToDate)
	  --OR AccountID = ISNULL( @AccountID,AccountID)
	ORDER BY ET.ID 

	DROP TABLE #Activities

END



-- SQL_STORED_PROCEDURE CRMEmailAccountTypeList


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMEmailAccountTypeList]

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT  ID,DescriptionEn from CRMAccountTypes
END



-- SQL_STORED_PROCEDURE CRMEmailContactRoleList


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMEmailContactRoleList]

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT  ID,DescriptionEn from CRMContactRoles
END



-- SQL_STORED_PROCEDURE CRMEmailCountryList


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMEmailCountryList]
	-- Add the parameters for the stored procedure here
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

   SELECT ID , DescriptionEn  FROM GenCountries  
END



-- SQL_STORED_PROCEDURE CRMEmailIndustrtFilter


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMEmailIndustrtFilter]
    @SelectedIDs Varchar(Max) = null
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    Declare @SQL AS NVarchar(MAX);

   SET @SQL = 'select count(CRMAccountContacts.Email) from CRMAccountContacts,CRMAccounts,CRMContactRoles,CRMAccountTypes WHERE  IndustryID IN (' + @SelectedIDs + ')AND CustID = CRMAccountContacts.ID AND CRMAccountContacts.RoleID = CRMContactRoles.ID AND CRMAccounts.AccountTypeID = CRMAccountTypes.ID'
    Exec (@SQL)
END



-- SQL_STORED_PROCEDURE CRMEmailIndustryList


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMEmailIndustryList] 

	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

select ID,DescriptionEn from CRMIndustries
END



-- SQL_STORED_PROCEDURE CRMMyActivities_Approve

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMMyActivities_Approve] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @ActivityStatusID				VARCHAR(50)
	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@ActivityStatusID = ActivityStatusID
		FROM CRMActivities	
	WHERE ID = @ID

	IF(@ActivityStatusID = 'InProcess') 
	BEGIN		
		UPDATE CRMActivities
			SET ActivityStatusID	= 'Completed'
		WHERE ID = @ID

	END
END








































-- SQL_STORED_PROCEDURE CRMMyActivities_Reject

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMMyActivities_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @ActivityStatusID				VARCHAR(50)
	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@ActivityStatusID = ActivityStatusID
		FROM CRMActivities	
	WHERE ID = @ID

	IF @ActivityStatusID = 'InProcess'
	BEGIN		
		UPDATE CRMActivities
			SET @ActivityStatusID	= 'Rejected'
		WHERE ID = @ID
	END

END









































-- SQL_STORED_PROCEDURE CRMNewCustomerFollowUpRpt_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <Create Date,03-15-2020,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[CRMNewCustomerFollowUpRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID				VARCHAR(50)				
	DECLARE @FromDate					DATE					DECLARE @ToDate						DATE
	
	DECLARE @AccountID					INT						
	DECLARE @AccountDescriptionEn		VARCHAR(250)			DECLARE @AccountDescriptionAr		VARCHAR(250)

	DECLARE @Companies					VARCHAR(250)			DECLARE @EmpCode					VARCHAR(50)
	DECLARE @CompaniesDescriptionEn		VARCHAR(250)			DECLARE @CompaniesDescriptionAr		VARCHAR(250)

	DECLARE @Employees					VARCHAR(250)
	DECLARE @EmployeesDescriptionEn		VARCHAR(250)			DECLARE @EmployeesDescriptionAr		VARCHAR(250)

	SELECT	@Companies			= Companies			,
			@PeriodRangeID		= PeriodRangeID		,
			@FromDate			= FromDate			, 
			@ToDate				= ToDate	   		,
			@Employees			= Employees			,
			@AccountID			= AccountID				
		FROM CRMNewCustomerFollowUpRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate		= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate			= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(10) , ID)
	   OR ISNULL(@Companies , '0')	= '0'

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

	--### @Employees
	SELECT @ID AS RptID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr , Code INTO #Employees
		FROM HrEmpTable
	WHERE @Employees LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Employees LIKE			CONVERT(VARCHAR(10) , ID)

	IF ISNULL(@Employees , '') = ''
	BEGIN
		SET @Employees				= NULL
		SET @EmployeesDescriptionEn = 'All'
		SET @EmployeesDescriptionAr = 'الكل'
		SET @EmpCode				= NULL
	END
	ELSE
	BEGIN
		
		SET @EmpCode		 = (SELECT Code + ' , '
												FROM #Employees
											ORDER BY DescriptionEn
											FOR XML PATH(''))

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

	IF @AccountID IS NOT NULL
	BEGIN
		SELECT	@AccountDescriptionEn	= DescriptionEn		,
				@AccountDescriptionAr	= DescriptionAr
			FROM CRMAccounts 
		WHERE ID = @AccountID	
	END

	UPDATE CRMNewCustomerFollowUpRpt 
		SET Companies				= @Companies				,
			CompaniesDescriptionEn	= @CompaniesDescriptionEn	,
			CompaniesDescriptionAr	= @CompaniesDescriptionAr	,
			FromDate				= @FromDate					,
			ToDate					= @ToDate					,
			EmpCode					= @EmpCode					,
			Employees				= @Employees				,
			EmpDescriptionEn		= @EmployeesDescriptionEn	,
			EmpDescriptionAr		= @EmployeesDescriptionAr	,
			AccountDescriptionEn	= @AccountDescriptionEn		,
			AccountDescriptionAr 	= @AccountDescriptionAr		
	WHERE ID = @ID

	SELECT	ActivityTypeID		, AccountID						, CompanyID		,
			AssignedFrom		, ActivityStatusID				, ResultTypeID	,
			CustID				, CONVERT(DATE,ActivityDate)	AS ActivityDate	, Note		 ,
			COUNT(ActionTypeID)			AS ActionTypeID	 , ContactID
		INTO #Activities
		FROM CRMActivities
	WHERE ActivityStatusID	= 'Completed'
	GROUP BY ActivityTypeID		, AccountID							, CompanyID	,
			 AssignedFrom		, ActivityStatusID					, ResultTypeID	    , 
			 CustID				, CONVERT(DATE,ActivityDate)		, Note				, ContactID
	ORDER BY CONVERT(DATE,ActivityDate) DESC;

	
	-- Delete temp table
	DELETE FROM CRMNewCustomerFollowUpTemp
		WHERE RptID = @ID

	INSERT INTO CRMNewCustomerFollowUpTemp
         (	CompanyID					, RptID						, EmpID					, EmpCode					, 
			EmpDescriptionEn			, EmpDescriptionAr			, AccountID				, AccountDescriptionEn		, 
			AccountDescriptionAr		, Mobile					, LeadSourceID			, LeadSourceDescriptionAr	, 
			LeadSourceDescriptionEn		, IndustryID				, IndustryDescriptionAr	, IndustryDescriptionEn		, 
			Qty, ActivityDate			, ActivityStatusID			, ActivityTypeID		, 
			ActivityTypeDescriptionEn	, ActivityTypeDescriptionAr	, Note
		)
	SELECT	@CompanyID					, @ID						, ET.ID					, ET.Code					, 
			ET.FullNameEn				, ET.FullNameAr				, Ac.ID					, Ac.DescriptionEn			, 
			Ac.DescriptionAr			, Mobile					, LeadSourceID			, LS.DescriptionAr			, 
			LS.DescriptionEn			, IndustryID				, I.DescriptionAr		, I.DescriptionEn			, 
			0							, ActivityDate				, ActivityStatusID		, CRMA.ActivityTypeID		, 
			AATyp.DescriptionEn			, AATyp.DescriptionAr		, CRMA.Note
		FROM CRMActivities						CRMA
			LEFT JOIN CRMAccounts				AC		ON CRMA.AccountID		= Ac.ID
			LEFT JOIN HrEmpTable				ET		ON CRMA.AssignedFrom	= ET.ID
			LEFT JOIN CRMLeadSources			LS		ON AC.LeadSourceID		= LS.ID
			LEFT JOIN CRMIndustries				I		ON AC.IndustryID		= I.ID
			LEFT  JOIN CRMActivityActionTypes	AATyp	ON AATyp.ID		        = CRMA.ActionTypeID
	WHERE (@Companies					IS NULL 
				OR CRMA.CompanyID		IN (SELECT #Companies.CompanyID		FROM #Companies	WHERE RptID = @ID	))
	  AND (@Employees					IS NULL 
				OR ET.ID				IN (SELECT #Employees.EmpID			FROM #Employees	WHERE RptID = @ID	))
	  AND CONVERT(DATE, ActivityDate)	>= CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE, ActivityDate)	<= CONVERT(DATE , @ToDate)
	  AND ( @AccountID					IS NULL	
				OR AC.ID				= @AccountID	)
		
END



-- SQL_STORED_PROCEDURE CRMOpportunities_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMOpportunities_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OppID							INT
	DECLARE @AccountID						INT						DECLARE @CustID								INT
	DECLARE @ContactID						INT						DECLARE @CustID_A							INT
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)
	DECLARE @ErrorMessage					VARCHAR(250)
	DECLARE @MainCurrencyOpportunityValue	DECIMAL(18, 6)
	DECLARE @OpportunityValue				DECIMAL(18, 6)

	SELECT	@OppID							= ID							, @AccountID			= AccountID						, 
			@CustID							= CustID						, @MainCurrencyID		= MainCurrencyID				,
			@CurrencyID						= CurrencyID					, @ExchangeRate			= ExchangeRate					,
			@MainCurrencyOpportunityValue	= MainCurrencyOpportunityValue	, @OpportunityValue		= ISNULL(OpportunityValue,0)
		FROM CRMOpportunities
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
	--############# Currency #################

	SET @MainCurrencyOpportunityValue	= @OpportunityValue * @ExchangeRate
	SET @MainCurrencyOpportunityValue	= DBO.Currency_GetRoundedValue(@MainCurrencyOpportunityValue , @MainCurrencyID , -1)

	IF (@AccountID IS NULL AND @CustID IS NULL)
		OR (@AccountID IS NOT NULL AND @CustID IS NOT NULL)
	BEGIN
		SET @ErrorMessage = 'Sorry! You Should Choose Customer Or Account Not Both'
		
		RAISERROR(@ErrorMessage,18,1)
		RETURN	
	END

	UPDATE CRMOpportunities
		SET CurrencyID						= @CurrencyID						,
			MainCurrencyID					= @MainCurrencyID					,
			MainCurrencyOpportunityValue	= @MainCurrencyOpportunityValue		,
			ExchangeRate					= @ExchangeRate
	WHERE ID = @ID
	
END


-- SQL_STORED_PROCEDURE CRMOpportunities_CreateSQ

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,19-7-2015,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[CRMOpportunities_CreateSQ]
	 @MenuID INT , @ID INT, @CompanyID INT, @UserID INT, @LanguageID INT
AS
BEGIN

	DECLARE @SalesOrderID					INT						DECLARE @SalesOrderStatusID				VARCHAR(50)
	DECLARE @SalesQuotationID				INT						DECLARE	@SalesQuotationStatusID			VARCHAR(50)
	DECLARE @SalesQuotationCode				VARCHAR(50)				DECLARE @CustID							INT
	DECLARE @CustContactID					INT						DECLARE @SalesQuotationDate				DATE
	DECLARE @ValidUntil						DATE					DECLARE @DescriptionAr					VARCHAR(250)
	DECLARE @ProductDescriptionAr			VARCHAR(250)			DECLARE @ProductDescriptionEn			VARCHAR(250)
	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE @DiscountTotal					DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE @ReferenceDocument				VARCHAR(50)
	DECLARE @ReferenceDate					DATE					DECLARE @TargetQuotationDate			DATE						
	DECLARE @TargetReplyDate				DATE
	DECLARE @ReceiptMethodID				INT						DECLARE @DelivaryAddress				VARCHAR(255)
	DECLARE @Note							VARCHAR(255)			DECLARE @CreatedDate					DATE
	DECLARE @CreatedUser					INT						DECLARE @SalesManID						INT	
	
	DECLARE @LedgerVoucherID				VARCHAR(50)
	DECLARE @ID_SO							INT						DECLARE @ErrorMessage					VARCHAR(250)
	DECLARE @ProductTemplateID				INT						DECLARE @ProductID						INT
	DECLARE @Qty							DECIMAL(18,6)			DECLARE @UOMID							INT
	DECLARE @Amount							DECIMAL(18,6)			DECLARE	@DiscountPercentage				DECIMAL(18,6)
	DECLARE @DiscountPerUnit				DECIMAL(18,6)			
	DECLARE @SiteID							INT						DECLARE @StoreID						INT
	DECLARE @LocationID						INT						DECLARE @RackID							INT
	DECLARE @ShelfID						INT						DECLARE @BinID							INT
	DECLARE @MainUOMQty						DECIMAL(18,6)			DECLARE @MainUOMID						INT
	DECLARE @MainUOMAmount					DECIMAL(18,6)			DECLARE @MainUOMConversion				DECIMAL(18,6)
	DECLARE @ExchangeRate					DECIMAL(18,6)			DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ID_SO_T						INT						DECLARE @AvailableQty					DECIMAL(18,6)
	DECLARE @AccountID						INT						DECLARE @SalesQuotationVersionID		INT
	DECLARE @AccountManager					INT
	DECLARE @Date							DATE					DECLARE @QuotationID					INT
	DECLARE @VersionID						INT
	DECLARE @Code							VARCHAR(50)				DECLARE @QuotationSeqID					INT
	DECLARE @SqTransID						INT						DECLARE @QuotationStatusID				VARCHAR(50)
	DECLARE @LastUpdatedDate				DATETIME				DECLARE @CustomerBudgetAmount			DECIMAL(18,6)
	DECLARE @TotalSizeValue					DECIMAL(18,6)			DECLARE @OpportunityValue				DECIMAL(18,6)
	DECLARE @EstimatedClosingDate			DATETIME				DECLARE @Hunter							INT
	DECLARE @CostingAmount					decimal(18,6)			DECLARE @PaymentTermID					INT
	DECLARE @TaxGroupID						INT						DECLARE @SalesDivisionID				INT
	DECLARE @CustTelephone					VARCHAR(250)			DECLARE @ProductClassificationID		INT
	DECLARE @ProductGroupID					INT						DECLARE @SalesPrice						DECIMAL(18,6)
	
	SELECT	@AccountID					= AccountID					, @CustID					= CustID				,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr			= DescriptionAr			,
			@SalesManID					= SalesManID				, @OpportunityValue			= OpportunityValue		,
			@EstimatedClosingDate		= EstimatedClosingDate		,
            @CostingAmount				= CostingAmount				, @CreatedDate				= CreatedDate			, 
			@LastUpdatedDate			= LastUpdatedDate			, @CustomerBudgetAmount		= CustomerBudgetAmount	, 
			@SalesQuotationID			= SalesQuotationID			,
			@SalesDivisionID			= SalesDivisionID			, 
			@SiteID						= SiteID					,	
			@StoreID					= StoreID					
		FROM  CRMOpportunities
	WHERE ID = @ID

	IF @SalesQuotationID IS NOT NULL
	BEGIN
		SET @ErrorMessage = 'Sales Quotation Already Created'
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN
	END

	SELECT @QuotationSeqID = SalesQuotationSeqID
		FROM SalesParameter
	WHERE ID = 1

	IF @QuotationSeqID IS NULL
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = ' Sales Quotation ID Sequence Not Defined In SalesParameter '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'تسلسل رقم طلب عرض الشراء غير معرف فى تسعير المبيعات'
		
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN
	END
	 
	SET @Date				= GETDATE()
	SET @QuotationStatusID	= 'Created'

	EXECUTE SysSequences_GenerateSequence	@QuotationSeqID			, @CompanyID			, 
											@Date					, @Code			OUTPUT	, 
											@ErrorMessage OUTPUT	, 1

	IF (@ErrorMessage <> 'OK')
	BEGIN
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN
	END

	SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
	SET @Note				= ISNULL(@Note, ' ') + ' Created From Markiting Opportunities ID NO. ' + CONVERT (VARCHAR(250),@ID)
	SET @DescriptionEn		= @Note
	SET @DescriptionAr		= ISNULL(@DescriptionAr, ' ') + 'تم إنشاء هذا الطلب من فرص التسويق' + CONVERT (VARCHAR(250),@ID)

	SELECT	@PaymentTermID	= PaymentTermID		,	
			@TaxGroupID	= TaxGroupID		,	
			@CustTelephone	= Tel 
		FROM CustTable 
	WHERE ID = @CustID

	IF @SiteID IS NULL
	BEGIN 
		SELECT TOP 1 @SiteID = SiteID 
			FROM InvPositionStores 
		WHERE PositionID				IN (SELECT PositionID FROM HrEmpTable WHERE UserID = @UserID) 
		  AND ISNULL(DefaultRecord,0)	= 1
	END

	IF @StoreID IS NULL
	BEGIN 
	SELECT TOP 1 @StoreID = StoreID 
		FROM InvPositionStores 
	WHERE PositionID			IN (SELECT PositionID FROM HrEmpTable WHERE UserID = @UserID) 
	AND ISNULL(DefaultRecord,0)	= 1 
	AND SiteID					= ISNULL(@SiteID,0)
	END

	--#### Sales Division and sales Man will be Fetched Direct from Opportunities
	--SELECT @SalesDivisionID= SalesDivisions.ID 
	--	FROM SalesDivisions 
	--		INNER JOIN	SalesDivisionPositions	ON SalesDivisionPositions.SalesDivisionID = SalesDivisions.ID 
	--WHERE SalesDivisionPositions.PositionID = (SELECT PositionID FROM HrEmpTable WHERE UserID = @AccountManager) 
	--  AND ISNULL(SalesDivisions.Active , 0) = 1

	--SELECT top 1 @Hunter=  ID
	--	 FROM HrEmpTable 
	--WHERE ID IN (SELECT ID FROM HrEmpTable WHERE EmpStatusID = 'On Duty'
	-- AND  PositionID IN (SELECT PositionID FROM SalesDivisionPositions WHERE SalesDivisionID = @SalesDivisionID AND ISNULL(SalesMan,0) = 1))

	INSERT INTO SalesQuotations
		(	CompanyID						, Code					, 
			AccountID						, CustID				, DescriptionEn				, DescriptionAr			, 
			PaymentTermID					, ConvertTo				, SalesQuotationStatusID	, SalesQuotationDate	, 
			TargetQuotationDate				, ValidUntil			, 
			CurrencyID						, MainCurrencyID		, TaxGroupID				, 
			SiteID							, StoreID				, SalesDivisionID			, SalesManID			, 
			CustTelephone					, CreatedUser			, CreatedDate				, Note					, 
			AllocationTypeID				)
	VALUES 
		(	@CompanyID						, @Code					, 
			@AccountID						, @CustID				, @DescriptionEn			, @DescriptionAr		, 
			ISNULL(@PaymentTermID , 1)		, NULL					, @QuotationStatusID		, GETDATE()				, 
			@CreatedDate					, ISNULL(@EstimatedClosingDate,GETDATE())			,
			@MainCurrencyID					, @MainCurrencyID		, @TaxGroupID				, 
			@SiteID							, @StoreID				, @SalesDivisionID			, @SalesManID			, 
			@CustTelephone					, @UserID				, GETDATE()					, @Note					, 
			'Per Total'						)

	SET @QuotationID = SCOPE_IDENTITY()

	INSERT INTO SalesQuotationVersions
		(	CompanyID	, SalesQuotationID	, Version	, Description	, CreatedDate	, CreatedUser	)
	VALUES				 
		(	@CompanyID	, @QuotationID		, 1			, 'Version NO.1', GETDATE()		, @UserID		)
	
	SET @VersionID = SCOPE_IDENTITY()

	DECLARE SalesQuotationTrans CURSOR FOR
		SELECT	ProductTemplateID	, ProductID		, 
				DescriptionEn		, DescriptionAr , Qty
			FROM CRMOpportunityProducts
				WHERE OpportunityID=@ID
	OPEN SalesQuotationTrans

	FETCH NEXT FROM SalesQuotationTrans	INTO	@ProductTemplateID		, @ProductID			, 
												@ProductDescriptionEn	, @ProductDescriptionAr , @Qty

	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		IF @ProductID IS NOT NULL
		BEGIN
			SELECT	@ProductGroupID				= ProductGroupID			,
					@UOMID						= UOMID						,
					@ProductClassificationID	= ProductClassificationID	,
					@SalesPrice					= SalesPrice 
				FROM InvProducts
			WHERE ID = @ProductID

			SET @AvailableQty =	DBO.InvProduct_GetAvailableQty(@ProductID , @SiteID , @StoreID , NULL , NULL , NULL, NULL,GETDATE(),@CompanyID )

		END
		ELSE IF @ProductTemplateID IS NOT NULL AND @ProductID IS NULL
		BEGIN
			SELECT	@ProductGroupID				= ProductGroupID			,
					@UOMID						= UOMID						,
					@ProductClassificationID	= ProductClassificationID	,
					@SalesPrice					= SalesPrice 
				FROM InvProductTemplates
			WHERE ID = @ProductTemplateID

			SET @AvailableQty = 0

		END

		INSERT INTO SalesQuotationTrans
			(	SalesQuotationID		, CompanyID				, SalesQuotationVersionID		, 
				ProductTemplateID		, ProductID				, 
				DescriptionEn			, DescriptionAr			, ProductClassificationID		, ProductGroupID	, 
				Qty						, AvailableQty			, UOMID							, Amount			, 
				CurrencyID				, MainCurrencyID		, SiteID						, StoreID			)
		VALUES 
			(	@QuotationID			, @CompanyID			, @VersionID					, 
				@ProductTemplateID		, @ProductID			, 
				@ProductDescriptionEn	, @ProductDescriptionAr	, @ProductClassificationID		, @ProductGroupID	,
				@Qty					, @AvailableQty			, @UOMID						, @SalesPrice		, 
				@MainCurrencyID			, @MainCurrencyID		, @SiteID						, @StoreID			)
		
		FETCH NEXT FROM SalesQuotationTrans INTO	@ProductTemplateID		, @ProductID			, 
													@ProductDescriptionEn	, @ProductDescriptionAr , @Qty
	END

	CLOSE SalesQuotationTrans
	DEALLOCATE SalesQuotationTrans

	UPDATE SalesQuotations
		SET SalesQuotationVersionID = @VersionID
	WHERE ID = @QuotationID

	UPDATE CRMOpportunities
		SET SalesQuotationID = @QuotationID
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE CRMperformanceActivitiesRpt_Create

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,12-16-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[CRMperformanceActivitiesRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID				VARCHAR(50)				
	DECLARE @FromDate					DATE					DECLARE @ToDate						DATE

	DECLARE @Companies					VARCHAR(250)			
	DECLARE @CompaniesDescriptionEn		VARCHAR(250)			DECLARE @CompaniesDescriptionAr		VARCHAR(250)

	DECLARE @Employees					VARCHAR(250)			DECLARE @EmpCode					VARCHAR(50)
	DECLARE @EmployeesDescriptionEn		VARCHAR(250)			DECLARE @EmployeesDescriptionAr		VARCHAR(250)

	DECLARE @AccountID					INT						
	DECLARE @AccountDescriptionEn		VARCHAR(250)			DECLARE @AccountDescriptionAr		VARCHAR(250)

	DECLARE @Customers					VARCHAR(250)			
	DECLARE @CustomersDescriptionEn		VARCHAR(250)			DECLARE @CustomersDescriptionAr		VARCHAR(250)


	SELECT	@Companies			= Companies			,
			@PeriodRangeID		= PeriodRangeID		,
			@FromDate			= FromDate			, 
			@ToDate				= ToDate	   		,
			@Employees			= Employees			,
			@Customers			= Customers			,
			@AccountID			= AccountID			
		FROM CRMperformanceActivitiesRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(10) , ID)
	   OR ISNULL(@Companies , '0')	= '0'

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

	--### @Employees
	SELECT @ID AS RptID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
		FROM HrEmpTable
	WHERE @Employees LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Employees LIKE			CONVERT(VARCHAR(10) , ID)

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
		--### @Customers
	SELECT @ID AS RptID , ID AS CustID , DescriptionEn , DescriptionAr INTO #Customers
		FROM CustTable
	WHERE @Customers LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Customers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Customers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Customers LIKE			CONVERT(VARCHAR(10) , ID)

	IF ISNULL(@Customers , '') = ''
	BEGIN
		SET @Customers				= NULL
		SET @CustomersDescriptionEn = 'All'
		SET @CustomersDescriptionAr = 'الكل'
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
	

	IF @AccountID IS NOT NULL
	BEGIN
		SELECT	@AccountDescriptionEn	= DescriptionEn		,
				@AccountDescriptionAr	= DescriptionAr
			FROM CRMAccounts 
		WHERE ID = @AccountID	
	END

	UPDATE CRMperformanceActivitiesRpt 
		SET Companies				= @Companies				,
			CompaniesDescriptionEn	= @CompaniesDescriptionEn	,
			CompaniesDescriptionAr	= @CompaniesDescriptionAr	,
			FromDate				= @FromDate					,
			ToDate					= @ToDate					,
			EmpCode					= @EmpCode					,
			Employees				= @Employees				,
			EmpDescriptionEn		= @EmployeesDescriptionEn	,
			EmpDescriptionAr		= @EmployeesDescriptionAr	,
			Customers				= @Customers				,
			CustomersDescriptionEn	= @CustomersDescriptionEn	, 
			CustomersDescriptionAr	= @CustomersDescriptionAr	,
			AccountDescriptionEn	= @AccountDescriptionEn		,
			AccountDescriptionAr 	= @AccountDescriptionAr		
	WHERE ID = @ID
	
	---- Delete temp table
	DELETE FROM CRMperformanceActivitiesTemp
		WHERE RptID = @ID

	INSERT INTO CRMperformanceActivitiesTemp
		(	CompanyID								, RptID									, ActivityDate					, 
			CustID									, CustDescriptionEn						, CustDescriptionAr				, 
			ActivityTypeID							, ActivityTypeDescriptionEn				, ActivityTypeDescriptionAr		, 
			EmpID									, EmpCode								, EmpDescriptionEn				, EmpDescriptionAr		  ,
			ActivityStatusID						, ActivityStatusDescriptionEn			, ActivityStatusDescriptionAr	, Note					  ,
			AccountID								, AccountDescriptionEn					, AccountDescriptionAr			, ContactID				  ,
			ActionTypeID							, ActionTypeDescriptionEn				, ActionTypeDescriptionAr		,
			ResultTypeID							, ResultTypeDescriptionEn				, ResultTypeDescriptionAr		, 
			Delay
			
		)
	SELECT	@CompanyID								 , @ID									, CONVERT(DATE,ActivityDate)	,
			CT.ID									 , CT.DescriptionEn						, CT.DescriptionAr				,
			CRMA.ActivityTypeID						 , ATyp.DescriptionEn					, ATyp.DescriptionAr			, 
			ET.ID									 , ET.Code								, ET.FullNameEn					, ET.FullNameAr			, 
			ActivityStatusID						 , CRMAS.DescriptionEn					, CRMAS.DescriptionAr			, CRMA.Note	     		,
			CRMA.AccountID							 , CRMAC.DescriptionEn					, CRMAC.DescriptionAr			, CRMA.ContactID		,
			ActionTypeID							 , AATyp.DescriptionEn					, AATyp.DescriptionAr			, 
			ResultTypeID							 , ARTyp.DescriptionEn					, ARTyp.DescriptionAr			, 
			DATEDIFF(DAY,ActivityDate,LastUpdateDate)
		FROM CRMActivities CRMA
			INNER JOIN HrEmpTable				ET		ON ET.ID		        = CRMA.AssignedFrom
			INNER JOIN CRMActivityTypes			ATyp	ON ATyp.ID		        = CRMA.ActivityTypeID
			LEFT  JOIN CustTable				CT		ON CT.ID		        = CRMA.CustID	
			LEFT  JOIN CRMActivityActionTypes	AATyp	ON AATyp.ID		        = CRMA.ActionTypeID
			LEFT  JOIN CRMActivityResultTypes	ARTyp	ON ARTyp.ID		        = CRMA.ResultTypeID
			LEFT  JOIN CRMActivityStatus		CRMAS	ON CRMAS.ID		        = CRMA.ActivityStatusID
			LEFT  JOIN CRMAccounts				CRMAC	ON CRMAC.ID		        = CRMA.AccountID
			LEFT JOIN  CRMAccountContacts		CAC		ON CAC.AccountID		= CRMA.AccountID
			LEFT JOIN  CustContacts				CC		ON CC.CustID			= CRMA.CustID
	WHERE (@Companies					IS NULL 
				OR CRMA.CompanyID		IN (SELECT #Companies.CompanyID		FROM #Companies	WHERE RptID = @ID	))
	  AND (@Customers					IS NULL 
				OR CT.ID				IN (SELECT #Customers.CustID		FROM #Customers	WHERE RptID = @ID	))
	  AND (@Employees					IS NULL 
				OR ET.ID				IN (SELECT #Employees.EmpID			FROM #Employees	WHERE RptID = @ID	))
	  AND CONVERT(DATE, ActivityDate)	>= CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE, ActivityDate)	<= CONVERT(DATE , @ToDate)
	  AND ISNULL(CRMA.AccountID,0)		= ISNULL( @AccountID,ISNULL(CRMA.AccountID,0))
	ORDER BY ET.ID 



	UPDATE CRMperformanceActivitiesTemp
		SET Indicator = (SELECT IndicatorImage
							FROM dbo.SysIndicatorDetails
						WHERE (IndicatorID = 19) 
						  AND (FromValue <= 0)
						  AND (ToValue >= 0) )
	WHERE RptID = @ID 
	  AND ActivityStatusID <> 'Completed'

	UPDATE CRMperformanceActivitiesTemp
		SET Indicator = (SELECT IndicatorImage
							FROM dbo.SysIndicatorDetails
						WHERE (IndicatorID = 19) 
						  AND (FromValue <= 4)
						  AND (ToValue >= 5) )
	WHERE RptID = @ID 
	  AND ActivityStatusID = 'Completed'

END



-- SQL_STORED_PROCEDURE CRMSocialPosts_Post



-- =============================================
-- Author:		<emad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[CRMSocialPosts_Post] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
			
DECLARE @HR					INT					, @OBJECT			AS INT			, 
		@RET				VARCHAR(250)		, @URL				VARCHAR(250)	,
		@PARAMS				VARCHAR(250)		, @Message			VARCHAR(250)	,
		@IMAGE				VARCHAR(MAX)		, @FACEBOOK			BIT				,
		@TWITTER			BIT					, @LINKEDIN			BIT				,
		@WEBSITE			BIT					, @APPPAGEID		VARCHAR(250)	,
		@APPACCESSTOKEN		VARCHAR(250)		, @MESSAGETEMP		VARCHAR(250)	,
		@POSTREPLAYNOTE		VARCHAR(250)

	DECLARE	@RESPONSE AS TABLE(Json_Table NVARCHAR(MAX))
	
	SELECT @Message		= DescriptionEn		,
		   @IMAGE		= Image				,
		   @TWITTER		= Twitter			,
		   @FACEBOOK	= Facebook			,
		   @LINKEDIN	= LinkedIn			,
		   @WEBSITE		= Website	 
		FROM CRMSocialPosts 
	WHERE ID = @ID

	SET @POSTREPLAYNOTE = ''

	--get endpoint
	SELECT @URL = SocialPostURL 
		FROM sys_AppParameters 
	WHERE ID = 1
	
	--facebook posting
	IF(@FACEBOOK = 1)
	BEGIN
		
		--get facebook endpoint info
		SELECT	@APPPAGEID				= AppPageID					,
				@APPACCESSTOKEN			= AppAccessToken									
			FROM Sys_ExternalAccounts 
		WHERE AccountType = 'Facebook'

		
		SET @URL  = @URL + '?'																+
				'&AccountType=Facebook'														+
				'&AppAccesstoken='			+ ISNULL(@APPACCESSTOKEN,'')					+
				'&Message='					+ ISNULL(@Message,'') 							+
				'&PageId='					+ ISNULL(@APPPAGEID,'')							+
				'&Image='					+ ISNULL(@IMAGE,'')							

		EXEC Sys_HttpRequest @URL , @MESSAGETEMP OUTPUT

		SET @POSTREPLAYNOTE = @POSTREPLAYNOTE  + CHAR(13)+CHAR(10) + 'Facebook: '+ ISNULL(@MESSAGETEMP , '')
	
				
	END
	--end facebook
			
	--twitter posting
	IF(@TWITTER = 1)
	BEGIN
		--get twitter endpoint info
		SELECT	@APPPAGEID				= AppPageID					,
				@APPACCESSTOKEN			= AppAccessToken									
			FROM Sys_ExternalAccounts 
		WHERE AccountType = 'Twitter'
			
		SET @URL  = @URL + '?'																+
				'&AccountType=Twitter'														+
				'&AppAccesstoken='			+ ISNULL(@APPACCESSTOKEN,'')					+
				'&Message='					+ ISNULL(@Message,'') 							+
				'&PageId='					+ ISNULL(@APPPAGEID,'')							+
				'&Image='					+ ISNULL(@IMAGE,'')							

		EXEC Sys_HttpRequest @URL , @MESSAGETEMP OUTPUT

		SET @POSTREPLAYNOTE =  @POSTREPLAYNOTE + CHAR(13)+CHAR(10) + 'Twitter: '+ ISNULL(@MESSAGETEMP , '')

	END
	--end twitter

	--linkedin posting
	IF(@LINKEDIN = 1)
	BEGIN
		--get linkedin endpoint info
		SELECT	@APPPAGEID				= AppPageID					,
				@APPACCESSTOKEN			= AppAccessToken									
			FROM Sys_ExternalAccounts 
		WHERE AccountType = 'LinkedIn'
			
		SET @URL  = @URL + '?'																+
				'&AccountType=LinkedIn'														+
				'&AppAccesstoken='			+ ISNULL(@APPACCESSTOKEN,'')					+
				'&Message='					+ ISNULL(@Message,'') 							+
				'&PageId='					+ ISNULL(@APPPAGEID,'')							+
				'&Image='					+ ISNULL(@IMAGE,'')							

		EXEC Sys_HttpRequest @URL , @MESSAGETEMP OUTPUT

		SET @POSTREPLAYNOTE =  @POSTREPLAYNOTE  + CHAR(13)+CHAR(10) + 'LinkedIn: '+ ISNULL(@MESSAGETEMP , '')

	END
	--end linkedin


	UPDATE CRMSocialPosts 
	SET PostReplyNote =@POSTREPLAYNOTE
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE CRMTargetStatusRpt_Create

CREATE PROCEDURE[dbo].[CRMTargetStatusRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID				VARCHAR(50)			DECLARE @TargetID					INT					
	DECLARE @FromDate					DATETIME			DECLARE @ToDate						DATETIME

	DECLARE @PeriodTypeID				VARCHAR(50)
	DECLARE @ActivityTypeID				INT					DECLARE @AccountTypeID				VARCHAR(50)
	DECLARE @OpportunityTypeID			INT

	DECLARE @TargetValue				DECIMAL(18, 6)		DECLARE @TargetQty					DECIMAL(18, 6)
	
	DECLARE @TargetTransID				INT					DECLARE @TempID						INT
	DECLARE @DescriptionEn				VARCHAR(250)		DECLARE @DescriptionAr				VARCHAR(250)
	DECLARE @PositionID					VARCHAR(250)		DECLARE @PerUser					BIT
	DECLARE @PeriodTargetValue			DECIMAL(18, 6)		DECLARE @PerPosition				BIT
	DECLARE @PeriodActualQty			DECIMAL(18, 6)		DECLARE @PeriodCount				DECIMAL(18, 3)
	DECLARE @PeriodTargetQty			DECIMAL(18, 6)		DECLARE @PeriodDifferenceQty		DECIMAL(18, 6)
	DECLARE @PeriodActualValue			DECIMAL(18, 6)		DECLARE @PeriodDifferenceValue		DECIMAL(18, 6)
	
	
	DECLARE @PositionID_Position		INT					DECLARE @UserID_User				INT
	DECLARE @EmpID						INT					DECLARE @ParentID					INT	
	DECLARE @TempID_Position			INT

	DECLARE @QtyIndicator				VARBINARY(MAX)		DECLARE @ValueIndicator				VARBINARY(MAX)
	
	DECLARE @ErrorMessage				VARCHAR(250)

	--Delete temp table
	DELETE FROM CRMTargetStatusTemp
		WHERE RptID = @ID

	SELECT	@TargetID			= TargetID			,
			@FromDate			= FromDate			,
			@ToDate				= ToDate			,
			@PeriodRangeID		= PeriodRangeID
		FROM CRMTargetStatusRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	DECLARE CRMTargetTrans CURSOR FOR  
		SELECT	ID				, AccountTypeID		, ActivityTypeID	, OpportunityTypeID	,
				PeriodTypeID	, DescriptionEn		, DescriptionAr		, PerPosition,
				ISNULL(Qty,0)	, ISNULL(Value,0)	, PositionID		, PerUser
			FROM CRMTargetTrans
				WHERE TargetID = @TargetID

	OPEN CRMTargetTrans  

	FETCH NEXT FROM CRMTargetTrans INTO 
				@TargetTransID			, @AccountTypeID		, @ActivityTypeID		, @OpportunityTypeID	, 
				@PeriodTypeID			, @DescriptionEn		, @DescriptionAr		, @PerPosition,
				@TargetQty				, @Targetvalue			, @PositionID			, @PerUser
				
	WHILE @@FETCH_STATUS = 0   
	BEGIN
		
		SELECT @ID ID , UserIDs PositionID INTO #PositionTable
			FROM DBO.HrEmp_GetTeamUsersSplit(@PositionID , ',')

		SET @PeriodCount		= DBO.GenPeriodType_GetPeriodCounts (@FromDate, @ToDate, @PeriodTypeID)

		SET @PeriodActualQty	= 0
		SET @PeriodActualValue	= 0

		IF @PositionID IS NULL
		BEGIN

			IF @AccountTypeID IS NOT NULL
			BEGIN
			
				SELECT @PeriodActualQty = COUNT(ID)
					FROM CRMAccounts 
				WHERE AccountTypeID		= @AccountTypeID 
				  AND CreatedDate		<= @ToDate 
				  AND CreatedDate		>= @FromDate
			END

			ELSE IF @OpportunityTypeID IS NOT NULL
			BEGIN
			
				SELECT	@PeriodActualQty	= COUNT(ID)					, 
						@PeriodActualValue	= SUM(OpportunityValue)
					FROM CRMOpportunities
				WHERE OpportunityTypeID = @OpportunityTypeID 
				  AND CreatedDate		<= @ToDate 
				  AND CreatedDate		>= @FromDate

			END

			ELSE IF @ActivityTypeID IS NOT NULL
			BEGIN

				SELECT @PeriodActualQty = COUNT(ID) 
					FROM CRMActivities 
				WHERE ActivityTypeID	= @ActivityTypeID 
				  AND CreatedDate		<= @ToDate 
				  AND CreatedDate		>= @FromDate

			END

			SET @PeriodActualQty		= ISNULL(@PeriodActualQty , 0)
			SET @PeriodActualValue		= ISNULL(@PeriodActualValue , 0)
			SET @PeriodTargetQty		= 0
			SET @PeriodDifferenceQty	= 0
			SET @PeriodDifferenceValue	= 0
			SET @PeriodTargetValue		= 0

			SET @PeriodTargetQty		= @TargetQty			* @PeriodCount		
			SET @PeriodDifferenceQty	= @PeriodTargetQty		- @PeriodActualQty 

			SET @PeriodTargetValue		= @TargetValue			* @PeriodCount
			SET @PeriodDifferenceValue	= @PeriodTargetValue	- @PeriodActualValue
				
			SET @TempID = NULL

			INSERT INTO CRMTargetStatustemp
				(	CompanyID			, RptID					, TargetID					, ParentID			,
					PeriodTypeID		, DescriptionEn			, DescriptionAr				, 
					AccountTypeID		, OpportunityTypeID		, ActivityTypeID			, 
					PositionID			, EmpID					,
					TargetQty			, TargetValue			, PeriodCount				, 
					PeriodTargetQty		, PeriodActualQty		, PeriodDifferenceQty		, QtyIndicator		,
					PeriodTargetValue	, PeriodActualValue		, PeriodDifferenceValue		, ValueIndicator
				)
			VALUES
				(	@CompanyID			, @ID					, @TargetID					, NULL				,
					@PeriodTypeID		, @DescriptionEn		, @DescriptionAr			, 
					@AccountTypeID		, @OpportunityTypeID	, @ActivityTypeID			, 
					NULL				, NULL					, 
					@TargetQty			, @TargetValue			, @PeriodCount				, 
					@PeriodTargetQty	, @PeriodActualQty		, @PeriodDifferenceQty		, NULL				,
					@PeriodTargetValue	, @PeriodActualValue	, @PeriodDifferenceValue	, NULL
				)

			SET @TempID = SCOPE_IDENTITY()
		END

		ELSE IF @PositionID IS NOT NULL
		BEGIN

			IF @AccountTypeID IS NOT NULL
			BEGIN
			
				SELECT @PeriodActualQty = COUNT(ID)
					FROM CRMAccounts 
				WHERE AccountTypeID		= @AccountTypeID 
				  AND CreatedDate		<= @ToDate 
				  AND CreatedDate		>= @FromDate
				  AND CreatedUser		IN (SELECT UserID FROM HrEmpTable 
												WHERE EmpStatusID = 'On Duty' 
												  AND PositionID	IN (SELECT PositionID FROM #PositionTable WHERE ID = @ID))

			END

			ELSE IF @OpportunityTypeID IS NOT NULL
			BEGIN
			
				SELECT	@PeriodActualQty	= COUNT(ID)					, 
						@PeriodActualValue	= SUM(OpportunityValue)
					FROM CRMOpportunities
				WHERE OpportunityTypeID = @OpportunityTypeID 
				  AND CreatedDate		<= @ToDate 
				  AND CreatedDate		>= @FromDate
				  AND CreatedUser		IN (SELECT UserID FROM HrEmpTable 
												WHERE EmpStatusID = 'On Duty' 
												  AND PositionID	IN (SELECT PositionID FROM #PositionTable WHERE ID = @ID))
			END

			ELSE IF @ActivityTypeID IS NOT NULL
			BEGIN

				SELECT @PeriodActualQty = COUNT(ID) 
					FROM CRMActivities 
				WHERE ActivityTypeID	= @ActivityTypeID 
				  AND CreatedDate		<= @ToDate 
				  AND CreatedDate		>= @FromDate
				  AND CreatedUser		IN (SELECT UserID FROM HrEmpTable 
												WHERE EmpStatusID = 'On Duty' 
												  AND PositionID	IN (SELECT PositionID FROM #PositionTable WHERE ID = @ID))

			END

			SET @PeriodActualQty		= ISNULL(@PeriodActualQty , 0)
			SET @PeriodActualValue		= ISNULL(@PeriodActualValue , 0)
			SET @PeriodTargetQty		= 0
			SET @PeriodDifferenceQty	= 0
			SET @PeriodDifferenceValue	= 0
			SET @PeriodTargetValue		= 0

			SET @PeriodTargetQty		= @TargetQty			* @PeriodCount		
			SET @PeriodDifferenceQty	= @PeriodTargetQty		- @PeriodActualQty 

			SET @PeriodTargetValue		= @TargetValue			* @PeriodCount
			SET @PeriodDifferenceValue	= @PeriodTargetValue	- @PeriodActualValue
				
			SET @TempID = NULL

			INSERT INTO CRMTargetStatustemp
				(	CompanyID			, RptID					, TargetID					, ParentID			,
					PeriodTypeID		, DescriptionEn			, DescriptionAr				, 
					AccountTypeID		, OpportunityTypeID		, ActivityTypeID			, 
					PositionID			, EmpID					,
					TargetQty			, TargetValue			, PeriodCount				, 
					PeriodTargetQty		, PeriodActualQty		, PeriodDifferenceQty		, QtyIndicator		,
					PeriodTargetValue	, PeriodActualValue		, PeriodDifferenceValue		, ValueIndicator
				)
			VALUES
				(	@CompanyID			, @ID					, @TargetID					, NULL				,
					@PeriodTypeID		, @DescriptionEn		, @DescriptionAr			, 
					@AccountTypeID		, @OpportunityTypeID	, @ActivityTypeID			, 
					NULL				, NULL					, 
					@TargetQty			, @TargetValue			, @PeriodCount				, 
					@PeriodTargetQty	, @PeriodActualQty		, @PeriodDifferenceQty		, NULL				,
					@PeriodTargetValue	, @PeriodActualValue	, @PeriodDifferenceValue	, NULL
				)

			SET @TempID = SCOPE_IDENTITY()
		END
		
		IF ISNULL(@PerUser , 0) = 1 OR ISNULL(@PerPosition , 0) = 1
		BEGIN
			
			DECLARE PositionTable CURSOR FOR  
				SELECT PositionID
					FROM #PositionTable
						WHERE ID = @ID

			OPEN PositionTable  

			FETCH NEXT FROM PositionTable INTO @PositionID_Position
				
			WHILE @@FETCH_STATUS = 0   
			BEGIN

				--SET @PeriodActualQty	= 0
				--SET @PeriodActualValue	= 0

				--IF @AccountTypeID IS NOT NULL
				--BEGIN

				--	SELECT @PeriodActualQty = COUNT(ID)
				--		FROM CRMAccounts 
				--	WHERE AccountTypeID		= @AccountTypeID 
				--	  AND CreatedDate		<= @ToDate 
				--	  AND CreatedDate		>= @FromDate
				--	  AND CreatedUser		IN (SELECT UserID FROM HrEmpTable WHERE EmpStatusID = 'On Duty' 
				--																AND PositionID	= @PositionID_Position)
				--END

				--ELSE IF @OpportunityTypeID IS NOT NULL
				--BEGIN
			
				--	SELECT	@PeriodActualQty	= COUNT(ID)					, 
				--			@PeriodActualValue	= SUM(OpportunityValue)
				--		FROM CRMOpportunities
				--	WHERE OpportunityTypeID = @OpportunityTypeID 
				--	  AND CreatedDate		<= @ToDate 
				--	  AND CreatedDate		>= @FromDate
				--	  AND CreatedUser		IN (SELECT UserID FROM HrEmpTable WHERE EmpStatusID = 'On Duty' 
				--																AND PositionID	= @PositionID_Position)
				--END

				--ELSE IF @ActivityTypeID IS NOT NULL
				--BEGIN

				--	SELECT @PeriodActualQty = COUNT(ID) 
				--		FROM CRMActivities 
				--	WHERE ActivityTypeID	= @ActivityTypeID 
				--	  AND CreatedDate		<= @ToDate 
				--	  AND CreatedDate		>= @FromDate
				--	  AND CreatedUser		IN (SELECT UserID FROM HrEmpTable WHERE EmpStatusID = 'On Duty' AND PositionID = @PositionID_Position)

				--END

				--SET @PeriodActualQty		= ISNULL(@PeriodActualQty , 0)
				--SET @PeriodActualValue		= ISNULL(@PeriodActualValue , 0)
				--SET @PeriodTargetQty		= 0
				--SET @PeriodDifferenceQty	= 0
				--SET @PeriodDifferenceValue	= 0
				--SET @PeriodTargetValue		= 0

				--SET @PeriodTargetQty		= @TargetQty			* @PeriodCount		
				--SET @PeriodDifferenceQty	= @PeriodTargetQty		- @PeriodActualQty 

				--SET @PeriodTargetValue		= @TargetValue			* @PeriodCount
				--SET @PeriodDifferenceValue	= @PeriodTargetValue	- @PeriodActualValue
				
				SET @TempID_Position = NULL

				INSERT INTO CRMTargetStatustemp
					(	CompanyID			, RptID					, TargetID					, ParentID			,
						PeriodTypeID		, DescriptionEn			, DescriptionAr				, 
						AccountTypeID		, OpportunityTypeID		, ActivityTypeID			, 
						PositionID			, EmpID					,
						TargetQty			, TargetValue			, PeriodCount				, 
						PeriodTargetQty		, PeriodActualQty		, PeriodDifferenceQty		, QtyIndicator		,
						PeriodTargetValue	, PeriodActualValue		, PeriodDifferenceValue		, ValueIndicator
					)
				VALUES
					(	@CompanyID			, @ID					, @TargetID					, @TempID			,
						@PeriodTypeID		, @DescriptionEn		, @DescriptionAr			, 
						@AccountTypeID		, @OpportunityTypeID	, @ActivityTypeID			, 
						@PositionID_Position, NULL					,
						@TargetQty			, @TargetValue			, @PeriodCount				, 
						0					, 0						, 0							, NULL				,
						0					, 0						, 0							, NULL
					)
				
				SET @TempID_Position = SCOPE_IDENTITY()

				DECLARE HrEmpTable CURSOR FOR  
					SELECT ID , UserID
						FROM HrEmpTable
							WHERE ID IN (SELECT ID FROM HrEmpTable
											WHERE EmpStatusID = 'On Duty' 
											  AND PositionID = @PositionID_Position)

				OPEN HrEmpTable  

				FETCH NEXT FROM HrEmpTable INTO @EmpID , @UserID_User
				
				WHILE @@FETCH_STATUS = 0   
				BEGIN

					SET @PeriodActualQty	= 0
					SET @PeriodActualValue	= 0

					IF @AccountTypeID IS NOT NULL
					BEGIN

						SELECT @PeriodActualQty = COUNT(ID)
							FROM CRMAccounts 
						WHERE AccountTypeID		= @AccountTypeID 
							AND CreatedDate		<= @ToDate 
							AND CreatedDate		>= @FromDate
							AND CreatedUser		= @UserID_User
					END

					ELSE IF @OpportunityTypeID IS NOT NULL
					BEGIN
			
						SELECT	@PeriodActualQty	= COUNT(ID)					, 
								@PeriodActualValue	= SUM(OpportunityValue)
							FROM CRMOpportunities
						WHERE OpportunityTypeID = @OpportunityTypeID 
							AND CreatedDate		<= @ToDate 
							AND CreatedDate		>= @FromDate
							AND CreatedUser		= @UserID_User
					END

					ELSE IF @ActivityTypeID IS NOT NULL
					BEGIN

						SELECT @PeriodActualQty = COUNT(ID) 
							FROM CRMActivities 
						WHERE ActivityTypeID	= @ActivityTypeID 
							AND CreatedDate		<= @ToDate 
							AND CreatedDate		>= @FromDate
							AND CreatedUser		= @UserID_User

					END

					IF @PositionID IS NOT NULL AND ISNULL(@PerUser , 0) = 1 And ISNULL(@PerPosition , 0) = 0

					SET @PeriodActualQty		= ISNULL(@PeriodActualQty , 0)
					SET @PeriodActualValue		= ISNULL(@PeriodActualValue , 0)
					SET @PeriodTargetQty		= 0
					SET @PeriodDifferenceQty	= 0
					SET @PeriodDifferenceValue	= 0
					SET @PeriodTargetValue		= 0

					SET @PeriodTargetQty		= @TargetQty			* @PeriodCount		
					SET @PeriodDifferenceQty	= @PeriodTargetQty		- @PeriodActualQty 

					SET @PeriodTargetValue		= @TargetValue			* @PeriodCount
					SET @PeriodDifferenceValue	= @PeriodTargetValue	- @PeriodActualValue
				
					INSERT INTO CRMTargetStatustemp
						(	CompanyID			, RptID					, TargetID					, ParentID			,
							PeriodTypeID		, DescriptionEn			, DescriptionAr				, 
							AccountTypeID		, OpportunityTypeID		, ActivityTypeID			, 
							PositionID			, EmpID					,
							TargetQty			, TargetValue			, PeriodCount				, 
							PeriodTargetQty		, PeriodActualQty		, PeriodDifferenceQty		, QtyIndicator		,
							PeriodTargetValue	, PeriodActualValue		, PeriodDifferenceValue		, ValueIndicator
						)
					VALUES
						(	@CompanyID			, @ID					, @TargetID					, @TempID_Position	,
							@PeriodTypeID		, @DescriptionEn		, @DescriptionAr			, 
							@AccountTypeID		, @OpportunityTypeID	, @ActivityTypeID			, 
							@PositionID_Position, @EmpID				,
							@TargetQty			, @TargetValue			, @PeriodCount				, 
							@PeriodTargetQty	, @PeriodActualQty		, @PeriodDifferenceQty		, NULL				,
							@PeriodTargetValue	, @PeriodActualValue	, @PeriodDifferenceValue	, NULL
						)
					

					FETCH NEXT FROM HrEmpTable INTO @EmpID , @UserID_User
				END 
				CLOSE HrEmpTable
				DEALLOCATE HrEmpTable

				UPDATE CRMTargetStatustemp
					SET PeriodTargetQty		= (SELECT SUM(ISNULL(PeriodTargetQty,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID_Position) ,
						PeriodActualQty		= (SELECT SUM(ISNULL(PeriodActualQty,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID_Position) ,
						PeriodDifferenceQty	= (SELECT SUM(ISNULL(PeriodDifferenceQty,0)) FROM CRMTargetStatustemp WHERE ParentID = @TempID_Position) ,
						PeriodTargetValue	= (SELECT SUM(ISNULL(PeriodTargetValue,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID_Position) ,
						PeriodActualValue	= (SELECT SUM(ISNULL(PeriodActualValue,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID_Position) ,
						TargetQty			= (SELECT SUM(ISNULL(TargetQty,0))			FROM CRMTargetStatustemp WHERE ParentID = @TempID_Position) ,
						TargetValue			= (SELECT SUM(ISNULL(TargetValue,0))		FROM CRMTargetStatustemp WHERE ParentID = @TempID_Position) 
				WHERE ID = @TempID_Position

				FETCH NEXT FROM PositionTable INTO @PositionID_Position
			END   			
			CLOSE PositionTable 
			DEALLOCATE PositionTable

		END

		DROP TABLE #PositionTable

		IF @PositionID IS NOT NULL AND ISNULL(@PerUser , 0) = 1 And ISNULL(@PerPosition , 0) = 0
		BEGIN
			UPDATE CRMTargetStatustemp
				SET PeriodTargetQty		= (SELECT SUM(ISNULL(PeriodTargetQty,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID) ,
					PeriodActualQty		= (SELECT SUM(ISNULL(PeriodActualQty,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID) ,
					PeriodDifferenceQty	= (SELECT SUM(ISNULL(PeriodDifferenceQty,0)) FROM CRMTargetStatustemp WHERE ParentID = @TempID) ,
					PeriodTargetValue	= (SELECT SUM(ISNULL(PeriodTargetValue,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID) ,
					PeriodActualValue	= (SELECT SUM(ISNULL(PeriodActualValue,0))	FROM CRMTargetStatustemp WHERE ParentID = @TempID) ,
					TargetQty			= (SELECT SUM(ISNULL(TargetQty,0))			FROM CRMTargetStatustemp WHERE ParentID = @TempID) ,
					TargetValue			= (SELECT SUM(ISNULL(TargetValue,0))		FROM CRMTargetStatustemp WHERE ParentID = @TempID) 
			WHERE ID = @TempID
		END

		FETCH NEXT FROM CRMTargetTrans INTO 
				@TargetTransID	, @AccountTypeID	, @ActivityTypeID	, @OpportunityTypeID	,  
				@PeriodTypeID	, @DescriptionEn	, @DescriptionAr	, @PerPosition,
				@TargetQty		, @Targetvalue		, @PositionID		, @PerUser

	END   			
	CLOSE CRMTargetTrans 
	DEALLOCATE CRMTargetTrans

	UPDATE TST
		SET ValueIndicator = (	SELECT IndicatorImage 
									FROM SysIndicatorDetails 
										WHERE IndicatorID	= 22 
										  AND ((FromValue	<= TST.PeriodDifferenceValue ) 
										  AND (ToValue		>= TST.PeriodDifferenceValue)))
		FROM CRMTargetStatusTemp TST
	WHERE RptID				= @ID
	  AND OpportunityTypeID IS NOT NULL

	UPDATE TST
		SET QtyIndicator = (SELECT IndicatorImage 
								FROM SysIndicatorDetails 
										WHERE IndicatorID	= 22 
										  AND ((FromValue	<= TST.PeriodDifferenceQty ) 
										  AND (ToValue		>= TST.PeriodDifferenceQty)))	
		FROM CRMTargetStatusTemp TST
	WHERE RptID = @ID

END

