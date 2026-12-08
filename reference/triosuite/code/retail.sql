-- SQL_STORED_PROCEDURE RetailBranchesKpiRpt_Create

CREATE PROCEDURE [dbo].[RetailBranchesKpiRpt_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID				VARCHAR(50)
	DECLARE @FromDate					DATE					DECLARE @ToDate							DATE
	DECLARE @CustID						INT						DECLARE @SiteID							INT
	DECLARE @SalesManID					INT						DECLARE @StoreID						INT
	DECLARE @SalesInvoiceStatusID		VARCHAR(50)				DECLARE @SalesInvoiceID					INT
	DECLARE @InvoiceDueDate				DATE					
	DECLARE @Companies					VARCHAR(250)

	UPDATE RetailBranchesKpiRpt		
		SET CompanyID	= @CompanyID
	WHERE ID = @ID

	SELECT	@PeriodRangeID				= PeriodRangeID					,
			@FromDate					= CONVERT( DATE , FromDate )	, @ToDate				=	CONVERT ( DATE , ToDate )	,
			@SalesInvoiceStatusID		= SalesInvoiceStatusID			, @CustID				=	CustID						,
			@SalesManID					= SalesManID					, @InvoiceDueDate		=	DueDate						,
			@SiteID						= SiteID						, @SalesInvoiceID		=	InvoiceID					,
			@StoreID					= StoreID						, @Companies			=	Companies							
		FROM RetailBranchesKpiRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	DELETE FROM RetailBranchesKpiTemp
		WHERE ID = @ID
	
	IF @SalesManID = 0 
		SET @SalesManID = NULL

			INSERT INTO RetailBranchesKpiTemp
				 ([ID]							,[CompanyID]					,[Code]					,[SalesInvoiceDate]		,[SalesInvoiceStatusID] ,
				 [CustID]						,[Telephone]					,[DescriptionEn]		,[DescriptionAr]		,
				 [CurrencyID]					,[NetTotalBeforeDiscount]		,[DiscountTransTotal]	,
				 [DiscountTotal]				,[NetTotalAfterDiscount]		,[TotalTax]				, [NetTotalAfterTax]	,
				 [MainCurrencyNetTotalAfterTax] ,[SalesInvoiceDueDate]			,[SiteID]				,[SiteNameEn]			,
				 [SiteNameAr]					,[StoreID]						,[StoreNameEn]			,[StoreNameAr]			,[SalesManID]			,
				 [SalesManEn]					,[SalesManAr]					,[PaymentAmount]		,[CreatedUser]			,
				 [CreatedDate]					,[PostedUser]					,[PostedDate]			,[ReturnAmount])
		 SELECT * FROM (
		 SELECT @ID	AS ID						,Company						,[InvoiceNo]			,[SalesInvoiceDate]			,[SalesInvoiceStatusID]	,
				[CustID]						, [Tel]							,[DescriptionEn]		,[DescriptionAr]			,[CurrencyID]			,
				[NetTotalBeforeDiscount]		,[DiscountTransTotal]			,[DiscountTotal]		,[NetTotalAfterDiscount]	,[TotalTax]				,
				[NetTotalAfterTax]				,[MainCurrencyNetTotalAfterTax]	,[SalesInvoiceDueDate]	,[SiteID]					,[SiteNameEn]			,
				[SiteNameAr]					,[StoreID]						,[StoreNameEn]			,[StoreNameAr]				,[SalesManID]			,
				[SalesManEn]					,[SalesManAr]					,[ReceiptAmount]		,[CreatedUser]				,[CreatedDate]			,
				[PostedUser]					,[PostedDate]					,[ReturnAmount]
				FROM SalesInvoiceAnalysis

		UNION ALL

		SELECT @ID	AS ID , Company	,[Code]						,[ServiceInvoiceDate] ,[ServiceInvoiceStatusID] ,[CustID]		, [Tel] ,			[DescriptionEn] ,[DescriptionAr]
 ,[CurrencyID]	,[NetTotalBeforeDiscount]			,[DiscountTransTotal] ,[DiscountTotal]			 ,[NetTotalAfterDiscount]	,[TotalTax]		 ,[NetTotalAfterTax]
 ,[MainCurrencyNetTotalAfterTax]				 ,[ServiceInvoiceDueDate] ,[SiteID]					 ,[SiteNameEn]				,[SiteNameAr]	 ,[StoreID]
 ,[StoreNameEn]								 ,[StoreNameAr]		 ,[SalesManID]				 ,[SalesManEn]		 ,[SalesManAr]	 ,[ReceiptAmount]
 ,[CreatedUser] ,[CreatedDate]		 ,[PostedUser]		 ,[PostedDate]				 	,[ReturnAmount]
		FROM ServiceInvoicesAnalysis
		) AS ResultQuery
	WHERE	
		ISNULL(ResultQuery.ID,0)								= ISNULL( ISNULL(@SalesInvoiceID,ResultQuery.ID)	,0)
		AND ISNULL(ResultQuery.CustID,0)						= ISNULL( ISNULL(@CustID , ResultQuery.CustID),0)
		AND ISNULL(ResultQuery.SalesManID , 0)					= ISNULL( ISNULL(@SalesManID , ResultQuery.SalesManID ) , 0)
		AND ISNULL(ResultQuery.SiteID , 0)						= ISNULL( ISNULL(@SiteID , ResultQuery.SiteID) , 0)
		AND ISNULL(ResultQuery.StoreID	,0)						= ISNULL( ISNULL(@StoreID , ResultQuery.StoreID) , 0)
		AND CONVERT(DATE,ResultQuery.SalesInvoiceDate)			>= IIF(CONVERT(DATE,@FromDate) IS NULL,CONVERT(DATE,ResultQuery.SalesInvoiceDate), CONVERT(DATE,@FromDate))
		AND CONVERT(DATE,ResultQuery.SalesInvoiceDate)			<= IIF(CONVERT(DATE,@ToDate) IS NULL,CONVERT(DATE,ResultQuery.SalesInvoiceDate), CONVERT(DATE,@ToDate))
		AND ',' + CONVERT(VARCHAR,ResultQuery.Company) + ',' LIKE '%,' + ISNULL(@Companies , CONVERT(VARCHAR,ResultQuery.Company)) + ',%'

END


-- SQL_STORED_PROCEDURE RetailInvoice_ApplyPromotions


-- =============================================
-- Author:		<Sultan,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailInvoice_ApplyPromotions] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Decleration
		DECLARE	@SalesInvoiceDate					DATETIME				DECLARE	@NetTotalAfterDiscount				DECIMAL(18,8)
		DECLARE	@MainCurrencyNetTotalAfterDiscount	DECIMAL(18,8)			DECLARE	@ExchangeRate						DECIMAL(18,8)
		DECLARE	@SalesInvoiceStatusID				VARCHAR(50)				DECLARE	@SalesDivisionID					INT				
			
		DECLARE	@HeaderPromotion					DECIMAL(18,8)			DECLARE	@LinePromotionDiscount				DECIMAL(18,8)
		DECLARE	@PromotionDiscount					DECIMAL(18,8)			DECLARE	@PromotionDiscountPercentage		DECIMAL(18,8)
		DECLARE	@TotalPromotion						DECIMAL(18,8)			DECLARE	@LinePromotionDiscountPercentage	DECIMAL(18,8)
		DECLARE	@TransTotalPromotion				DECIMAL(18,8)			DECLARE	@HeaderPromotionPercentage			DECIMAL(18,8)
		
		DECLARE	@TotalLoyalityPoints				INT						DECLARE	@LoyalityCardID						INT
		DECLARE	@TotalPoints						DECIMAL(18,8)			DECLARE	@RemainingPoints					DECIMAL(18,8)
		
		DECLARE	@RatioPerAmount						DECIMAL(18,8)			DECLARE	@FixedLoyaltyPoints					DECIMAL(18,8)
		DECLARE	@RatioLoyaltyPointsQty				DECIMAL(18,8)
		
		DECLARE	@TransPromotionID					INT						DECLARE	@TransProductID						INT
		DECLARE	@TransProductGroupID				INT						DECLARE	@TransBenefitTypeID					VARCHAR(50)
		DECLARE	@TransQty							DECIMAL(18,8)			DECLARE	@TransAmount						DECIMAL(18,8)
		DECLARE	@TransMinimumQty					DECIMAL(18,8)			DECLARE	@TransBenefitQty					DECIMAL(18,8)
		DECLARE	@TransPromotionTypeID				VARCHAR(50)				DECLARE	@TransDiscountAmount				DECIMAL(18,8)
		DECLARE	@TransDiscountPercentage			DECIMAL(18,8)			DECLARE	@TransID							INT
		DECLARE	@RuleID								INT						DECLARE	@BenefitQtyAfterCalculation			DECIMAL(18,8)
		
		DECLARE	@SalesPromotionBenefitID			INT						DECLARE @BenefitProductGroupID				INT
		DECLARE @BenefitProductID					INT						DECLARE	@BenefitTypeID						VARCHAR(50)
		DECLARE	@BenefitQty							DECIMAL(18,8)			DECLARE @BenefitDiscountPercentage			DECIMAL(18,8)
		DECLARE	@BenefitDiscountAmount				DECIMAL(18,8)			DECLARE	@BenefitFromQty						DECIMAL(18,8)
		
		DECLARE	@DifferenceInProductsQty			DECIMAL(18,8)			DECLARE	@PromotionTransDiscount				DECIMAL(18,8)
		
		DECLARE	@RuleProductID						INT						DECLARE	@RuleProductGroupID					INT
		DECLARE	@ForEachFlag						BIT						DECLARE	@RuleMinimumQty						DECIMAL(18,0)
		
		DECLARE	@SalesInvoiceTransID				INT						DECLARE	@SumOfProductQty					DECIMAL(18,6)
		DECLARE	@SumOfAmount						DECIMAL(18,6)
		
		DECLARE	@DiscountPerProduct					DECIMAL(18,6)			DECLARE	@DiscountPercentagePerProduct		DECIMAL(18,6)
		
		DECLARE	@ProductDescriptionEn				NVARCHAR(255)			DECLARE @ProductDescriptionAr				NVARCHAR(255)
		DECLARE @CustID								INT						DECLARE	@AvailableQty						DECIMAL(18,6)
		DECLARE	@UOMID								INT						DECLARE @CurrencyID							VARCHAR(6)	
		DECLARE	@MainCurrencyID						VARCHAR(6)				DECLARE	@UOMConversion						DECIMAL(18,6)
		DECLARE	@SiteID								INT						DECLARE @StoreID							INT
		DECLARE	@SalesPrice							DECIMAL(18,6)
		
		DECLARE	@TransPromoDiscount					DECIMAL(18,6)			DECLARE	@TransPromoDiscountPercentage		DECIMAL(18,6)
		
		DECLARE	@DayName							VARCHAR(50)
		
		DECLARE @ErrorMessage						VARCHAR(250)			DECLARE	@Count								INT
		DECLARE @DiscountTransTotal					DECIMAL(18,8)			DECLARE @NetTotalBeforeDiscount				DECIMAL(18,8)
		DECLARE @DiscountTotal						DECIMAL(18,8)			DECLARE	@PromoDiscountPercent				DECIMAL(18,8)
		DECLARE @NetTotalAfterTax					DECIMAL(18,8)			DECLARE @PromoDiscount						DECIMAL(18,8)
		DECLARE @TotalTax							DECIMAL(18,8)			DECLARE @CreatedDate						DATETIME
		DECLARE @DescriptionEn						VARCHAR(255)			DECLARE @DescriptionAr						VARCHAR(255)
		DECLARE @Note								NVARCHAR(500)			DECLARE @SalesInvoiceID						INT
		DECLARE @PromotionID						INT


	SELECT		@SalesInvoiceDate			= SalesInvoiceDate				,	@CustID								= CustID							,
				@ExchangeRate				= ExchangeRate					,	@SalesInvoiceStatusID				= SalesInvoiceStatusID			,
				@SiteID						= SiteID						,	@StoreID							= StoreID						,
				@CurrencyID					= CurrencyID					,	@MainCurrencyID						= MainCurrencyID				,
				@SalesDivisionID			= SalesDivisionID				,	@NetTotalBeforeDiscount				= NetTotalBeforeDiscount		,
				@DiscountTransTotal			= DiscountTransTotal			,	@DiscountTotal						= DiscountTotal					,
				@PromoDiscountPercent		= PromoDiscountPercent			,	@PromoDiscount						= PromoDiscount					,
				@NetTotalAfterTax			= NetTotalAfterTax				,	@NetTotalAfterDiscount				= NetTotalAfterDiscount			,
				@TotalTax					= TotalTax						,	@SalesInvoiceID						= ID							
		FROM RetailSalesInvoices		
	WHERE ID = @ID

	------ CREATE LOG TABLE 
	--SELECT * INTO RetailSalesInvoices_LOG
	--	FROM RetailSalesInvoices;

	--Select Statement

		SET @CreatedDate	= GETDATE()
		SET @DescriptionEn	= 'Created from apply promotion'
		SET @DescriptionAr	= 'Created from apply promotion'  
		
		
		SET @Count = 0

		SELECT	@Count	= COUNT(ID)
			FROM RetailSalesInvoicePromotions
		WHERE RetailSalesInvoiceID	= @ID
		  AND SelectFlag		= 1

		IF @Count = 0
		BEGIN
			SET @ErrorMessage = 'Pick at least one promotion from the promotion tab to apply'
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

		SET @PromotionDiscount				= 0
		SET @PromotionDiscountPercentage	= 0
		SET @TotalPromotion					= 0
		SET @TotalLoyalityPoints			= 0
		SET @HeaderPromotion				= 0



		IF @SalesInvoiceStatusID	= 'Fetched'
			--Get All Promotions In Sales Invoice Promotions
		BEGIN
			
			SET @PromotionID = NULL

			SELECT @PromotionID	= ID
				FROM RetailSalesInvoicePromotions
			WHERE RetailSalesInvoiceID	= @SalesInvoiceID
			  AND SelectFlag			= 1

			EXECUTE RetailSalesInvoicesPromotionLogs_CreateAutomatic 
					@SalesInvoiceID				, @SalesInvoiceStatusID		,
					@SalesInvoiceDate			, @DiscountTotal			,
					@DescriptionEn				, @DescriptionAr			, 
					@SiteID						, @StoreID					, 
					@PromoDiscount				, @TotalTax					,
					@NetTotalBeforeDiscount		, @PromoDiscountPercent		,
					@DiscountTransTotal			, @NetTotalAfterDiscount	,
					@NetTotalAfterTax			, 
					NULL						, NULL						,
					NULL						, NULL						,
					@PromotionID				, NULL						,
					@Note						, 
					@CompanyID					, @LanguageID				,
					@UserID						, @CreatedDate					


			DECLARE RetailSalesInvoicePromotions CURSOR FOR
				SELECT	ID						, PromotionID				, ProductID			,
						ProductGroupID			, BenefitTypeID				, Qty				,
						Amount					, MinimumQty				, BenefitQty		,
						DiscountAmount			, DiscountPercentage		, PromotionTypeID	,
						RuleID
					FROM RetailSalesInvoicePromotions
				WHERE RetailSalesInvoiceID	= @ID
				  AND SelectFlag = 1
	
			OPEN RetailSalesInvoicePromotions
			FETCH NEXT FROM RetailSalesInvoicePromotions INTO
						@TransID				, @TransPromotionID			, @TransProductID		, 
						@TransProductGroupID	, @TransBenefitTypeID		, @TransQty				,
						@TransAmount			, @TransMinimumQty			, @TransBenefitQty		,
						@TransDiscountAmount	, @TransDiscountPercentage	, @TransPromotionTypeID	,
						@RuleID			
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
				--Header Promotion Type
				IF @TransPromotionTypeID = 'Header'
				BEGIN
					
					SET @Count = 0
			
					SELECT	@Count = COUNT(ID)
						FROM RetailSalesInvoiceTrans
					WHERE RetailSalesInvoiceID = @ID
			
					IF @TransDiscountAmount > 0
					BEGIN
						SET @PromotionDiscount	= @PromotionDiscount			+ @TransDiscountAmount
					END
			
					IF @TransDiscountPercentage > 0
					BEGIN
			
						SET @PromotionDiscountPercentage	= @PromotionDiscountPercentage	+ @TransDiscountPercentage
			
					END
			
					SELECT	@RatioPerAmount			= RatioPerAmount		,
							@FixedLoyaltyPoints		= FixedLoyaltyPoints	,
							@RatioLoyaltyPointsQty	= RatioLoyaltyPointsQty
						FROM SalesPromotions
					WHERE ID = @TransPromotionID
			
					IF @FixedLoyaltyPoints > 0
					BEGIN
						SET @TotalLoyalityPoints = @TotalLoyalityPoints + @FixedLoyaltyPoints
					END
					ELSE IF @RatioPerAmount > 0 AND @RatioLoyaltyPointsQty > 0
					BEGIN
			
						SET @TotalLoyalityPoints = @TotalLoyalityPoints + ((@NetTotalAfterDiscount * @RatioLoyaltyPointsQty)/ @RatioPerAmount)
					END
				END
				--End Of Header Promotion Type
				--Line Promotion Type
				ELSE IF @TransPromotionTypeID = 'Line'
				BEGIN
					
					DECLARE	SalesPromotionBenefits CURSOR FOR
						SELECT	ID							, ProductGroupID			, ProductID				,
								BenefitTypeID				, BenefitQty				, DiscountPercentage	,
								DiscountValue				, FromQty	
							FROM SalesPromotionBenefits
						WHERE PromotionID	= @TransPromotionID
				
				
					OPEN SalesPromotionBenefits
				
					FETCH NEXT FROM SalesPromotionBenefits INTO
								@SalesPromotionBenefitID	, @BenefitProductGroupID	, @BenefitProductID				,
								@BenefitTypeID				, @BenefitQty				, @BenefitDiscountPercentage	,
								@BenefitDiscountAmount		, @BenefitFromQty
				
					WHILE @@FETCH_STATUS = 0
					BEGIN
						
						IF @BenefitTypeID = 'New'
						BEGIN
							IF @BenefitProductID IS NULL
							BEGIN	
								SET @ErrorMessage = 'Benefit - ' + CONVERT(VARCHAR(50), @SalesPromotionBenefitID) + ' For Promotion - ' + CONVERT(VARCHAR(50), @TransID) + ' Does Not Have Product Defined In It And Its Type Is New'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							IF @BenefitQty <= 0
							BEGIN
								SET @ErrorMessage = 'Benefit - ' + CONVERT(VARCHAR(50), @SalesPromotionBenefitID) + ' For Promotion - ' + CONVERT(VARCHAR(50), @TransID) + ' Does Not Have Qty Defined In It And Its Type Is New'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							SELECT @Count = COUNT(ID)
								FROM RetailSalesInvoiceTrans
							WHERE RetailSalesInvoiceID	= @ID
							  AND ProductID			= @BenefitProductID
				
							IF @Count = 0
							BEGIN
								SET @ErrorMessage = 'Product chosen In Benefit Line - ' + CONVERT(VARCHAR(50), @SalesPromotionBenefitID) + ' For Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Is Not In Products Trans'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							SET @Count = 0
				
							SELECT	@SumOfProductQty	= SUM(Qty)		,
									@SumOfAmount		= SUM(Amount)	,
									@Count				= COUNT(ID)
								FROM RetailSalesInvoiceTrans
							WHERE RetailSalesInvoiceID	= @ID
							  AND ProductID				= @BenefitProductID
				
							SET @DifferenceInProductsQty	= @SumOfProductQty - @RuleMinimumQty
				
							IF @DifferenceInProductsQty < 0
							BEGIN
								SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' You Are Missing - ' + (CONVERT(VARCHAR(50), ABS(@DifferenceInProductsQty))) + ' Of Product - ' +CONVERT(VARCHAR(50), @BenefitProductID)
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							SELECT	@ForEachFlag	= ForeachFlag
								FROM SalesPromotionRules
							WHERE ID = @RuleID
				
							IF ISNULL(@ForEachFlag, 0) = 0
							BEGIN
								SET @PromotionTransDiscount	= (@SumOfAmount * @BenefitQty) / @Count
				
								UPDATE RetailSalesInvoiceTrans	
									SET PromotionDiscount		= ISNULL(PromotionDiscount, 0)	+ @PromotionTransDiscount	,
										TotalPromotion			= ISNULL(TotalPromotion, 0)	+ @PromotionTransDiscount	,
										PromotionReferenceID	= @TransID
								WHERE RetailSalesInvoiceID	= @ID
								  AND ProductID				= @BenefitProductID
								  AND PromotionReferenceID	IS NULL
				
							END
							ELSE 
							BEGIN
								WHILE @SumOfAmount >= @BenefitFromQty
								BEGIN
									
									SET @PromotionTransDiscount	= (@SumOfAmount * @BenefitQty) / @Count
				
									UPDATE RetailSalesInvoiceTrans	
										SET PromotionDiscount		= ISNULL(PromotionDiscount, 0)	+ @PromotionTransDiscount	,
											TotalPromotion			= ISNULL(TotalPromotion, 0)		+ @PromotionTransDiscount	,
											PromotionReferenceID	= @TransID
									WHERE RetailSalesInvoiceID	= @ID
									  AND ProductID				= @BenefitProductID
									  AND PromotionReferenceID	IS NULL
				
									SET @SumOfAmount = @SumOfAmount - @BenefitFromQty
								END
							END
				
						END
						ELSE IF @BenefitTypeID	= 'New Group'
						BEGIN
							IF @RuleID IS NULL
							BEGIN
								SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Should Have Rule Filled'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							SET @LinePromotionDiscount				= 0
							SET @LinePromotionDiscountPercentage	= 0
				
							SELECT	@RuleProductGroupID	= ProductGroupID
								FROM SalesPromotionRules
							WHERE ID = @RuleID
				
							IF @RuleProductGroupID IS NULL
							BEGIN
								SET @ErrorMessage = 'Rule Chosen for Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Doesnt Have Product Group'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							IF ISNULL(@TransDiscountAmount, 0) <= 0 AND ISNULL(@TransDiscountPercentage, 0) <= 0
							BEGIN
								SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Both Discount Percentage And Value Are 0 Or Less'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN 
							END
				
							BEGIN
				
								UPDATE RetailSalesInvoiceTrans
									SET PromotionDiscount			= ISNULL(PromotionDiscount, 0)				+ ISNULL(@TransDiscountAmount, 0)		+ ISNULL((Amount * @TransDiscountPercentage)/100, 0)	,
										PromotionDiscountPercentage	= ISNULL(PromotionDiscountPercentage, 0)	+ ISNULL(@TransDiscountPercentage, 0)												,
										PromotionReferenceID		= @TransID
								WHERE RetailSalesInvoiceID	= @ID	
								  AND PromotionReferenceID	IS NOT NULL
								  AND ProductID				IN (SELECT	RetailSalesInvoiceTrans.ProductID
																	FROM RetailSalesInvoiceTrans
																	INNER JOIN InvProducts
																	ON RetailSalesInvoiceTrans.ProductID = InvProducts.ID
																WHERE RetailSalesInvoiceID = @ID
																  AND ProductGroupID = @RuleProductGroupID
															)
				
							END
				
						END
						ELSE IF @BenefitTypeID	= 'Same'
						BEGIN
							IF @RuleID IS NULL
							BEGIN
								SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Should Have Rule Filled'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							SET @LinePromotionDiscount				= 0
							SET @LinePromotionDiscountPercentage	= 0
				
							SELECT	@RuleProductGroupID	= ProductGroupID
								FROM SalesPromotionRules
							WHERE ID = @RuleID
				
							IF @RuleProductGroupID IS NULL
							BEGIN
								SET @ErrorMessage = 'Rule Chosen for Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Doesnt Have Product Group'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
							END
				
							IF ISNULL(@TransDiscountAmount, 0) <= 0 AND ISNULL(@TransDiscountPercentage, 0) <= 0
							BEGIN
								SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Both Discount PErcentage And Value Are 0 Or Less'
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN 
							END
				
							UPDATE RetailSalesInvoiceTrans
								SET PromotionDiscount			= PromotionDiscount				+ ISNULL(@TransDiscountAmount, 0)		+ ISNULL((Amount * @TransDiscountPercentage)/100, 0)	,
									PromotionDiscountPercentage	= PromotionDiscountPercentage	+ ISNULL(@TransDiscountPercentage, 0)												,
									PromotionReferenceID		= @TransID
							WHERE RetailSalesInvoiceID		= @ID
							  AND ProductID				= @TransProductID
							  AND PromotionReferenceID	IS NOT NULL
						END
				
						FETCH NEXT FROM SalesPromotionBenefits INTO
								@SalesPromotionBenefitID	, @BenefitProductGroupID	, @BenefitProductID				,
								@BenefitTypeID				, @BenefitQty				, @BenefitDiscountPercentage	,
								@BenefitDiscountAmount		, @BenefitFromQty
					END
				
					CLOSE SalesPromotionBenefits
					DEALLOCATE SalesPromotionBenefits
								
				END
				--Line Promotion Type
				--QtyBase PromotionType
				ELSE IF @TransPromotionTypeID = 'QtyBase'
				BEGIN
				
					IF @TransProductID > 0
					BEGIN
						
						SET @Count	= 0
				
						SELECT	@SumOfProductQty	= SUM(Qty)		,
								@SumOfAmount		= SUM(Amount)	,
								@Count				= COUNT(ID)
							FROM RetailSalesInvoiceTrans
						WHERE RetailSalesInvoiceID	= @ID
						  AND ProductID			= @TransProductID
				
						IF @Count = 0
						BEGIN
							SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Product Does Not Exist In Sales Invoice Trans'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END
				
						IF @TransDiscountAmount > 0
						BEGIN
				
							UPDATE RetailSalesInvoiceTrans	
								SET PromotionDiscount		= ISNULL(PromotionDiscount, 0)	+ @TransDiscountAmount	,
									PromotionReferenceID	= @TransID
							WHERE RetailSalesInvoiceID		= @ID
							  AND ProductID				= @TransProductID
							  AND PromotionReferenceID	IS NULL
				
							--SET @PromotionDiscount		= @PromotionDiscount	+ @TransDiscountAmount
				
						END
						ELSE IF @TransDiscountPercentage > 0
						BEGIN
							
							UPDATE RetailSalesInvoiceTrans	
								SET PromotionDiscountPercentage	= ISNULL(PromotionDiscountPercentage, 0)	+ @TransDiscountPercentage						,
									PromotionReferenceID		= @TransID
							WHERE RetailSalesInvoiceID		= @ID
							  AND ProductID				= @TransProductID
							  AND PromotionReferenceID	IS NULL
				
							--SET @PromotionDiscountPercentage	= @PromotionDiscountPercentage	+ @TransDiscountPercentage
				
						END
						ELSE IF @TransBenefitQty > 0
						BEGIN
							IF @Count < @TransBenefitQty
							BEGIN
							
								SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' You Are Missing - ' + (CONVERT(VARCHAR(50), ABS(@Count - @TransBenefitQty))) + ' Of Product - ' +CONVERT(VARCHAR(50), @BenefitProductID)
								RAISERROR(@ErrorMessage, 18, 1)
								RETURN
				
							END
				
							SET @PromotionTransDiscount	= (@SumOfAmount * @BenefitQty) / @Count
				
							UPDATE RetailSalesInvoiceTrans	
								SET PromotionDiscount		= ISNULL(PromotionDiscount, 0)	+ @PromotionTransDiscount	,
									TotalPromotion			= ISNULL(TotalPromotion, 0)		+ @PromotionTransDiscount	,
									PromotionReferenceID	= @TransID
							WHERE RetailSalesInvoiceID		= @ID
							  AND ProductID				= @BenefitProductID
							  AND PromotionReferenceID	IS NULL
				
						END
						ELSE
						BEGIN
							SET @ErrorMessage = 'Promotion Line - ' + CONVERT(VARCHAR(50), @TransID) + ' Should Have Discount Percentage Or Discount Amount Or Benefit Qty Filled Not All Empty'
							RAISERROR(@ErrorMessage, 18, 1)
							RETURN
						END
					END
				END
				--QtyBase PromotionType
				FETCH NEXT FROM RetailSalesInvoicePromotions INTO
						@TransID				, @TransPromotionID			, @TransProductID		, 
						@TransProductGroupID	, @TransBenefitTypeID		, @TransQty				,
						@TransAmount			, @TransMinimumQty			, @TransBenefitQty		,
						@TransDiscountAmount	, @TransDiscountPercentage	, @TransPromotionTypeID	,
						@RuleID

			END

			CLOSE RetailSalesInvoicePromotions
			DEALLOCATE RetailSalesInvoicePromotions


			IF @PromotionDiscount > @NetTotalAfterDiscount
			BEGIN
				SET @ErrorMessage = 'Total Promotion Amount Is Higher Than The Net Total After Tax'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END

			IF @PromotionDiscountPercentage > 100
			BEGIN
				SET @ErrorMessage = 'Total Promotion Discount Is Higher Than 100%'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END
			SET @Count = 0
			
			SELECT	@Count = COUNT(ID)
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID		= @ID
			 -- AND PromotionReferenceID	IS NULL
			
			IF @PromotionDiscount > 0
			BEGIN
				
				SET @PromotionDiscount				= @PromotionDiscount			/ @Count
				SET @PromotionDiscountPercentage	= @PromotionDiscountPercentage	/ @Count
			
				UPDATE RetailSalesInvoiceTrans
					SET PromotionDiscount			= PromotionDiscount				+ @PromotionDiscount			,
						PromotionDiscountPercentage	= PromotionDiscountPercentage	+ @PromotionDiscountPercentage				
				WHERE RetailSalesInvoiceID	= @ID
			END
			
			IF @TotalPromotion > @NetTotalAfterDiscount
			BEGIN
				SET @ErrorMessage = 'Total Promotion Amount Is Higher Than The Net Total After Tax'
				RAISERROR(@ErrorMessage, 18, 1)
				RETURN
			END
			
			SELECT	SUM(PromotionDiscount)				,
					SUM(PromotionDiscountPercentage)	
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID	= @ID

			UPDATE RetailSalesInvoices
				SET PromotionApplied		= 1							,
					NetTotalAfterDiscount	= @NetTotalAfterDiscount	
							
			WHERE ID = @ID
	END
END


-- SQL_STORED_PROCEDURE RetailInvoice_ClearPromotions


-- =============================================
-- Author:		<Sultan,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailInvoice_ClearPromotions]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @SalesInvoiceStatusID			VARCHAR(50)	

	DECLARE @ErrorMessage					NVARCHAR(250)

	SELECT	@SalesInvoiceStatusID		= SalesInvoiceStatusID		
		FROM RetailSalesInvoices 
	WHERE @ID	=ID

	IF @SalesInvoiceStatusID = 'Fetched'
	BEGIN
		
		DELETE FROM RetailSalesInvoicePromotions
			WHERE RetailSalesInvoiceID = @ID

		UPDATE RetailSalesInvoices 
			SET SalesInvoiceStatusID = 'Created'
		WHERE ID = @ID 

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مجلوبة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE RetailInvoice_InsertPromotions


-- =============================================
-- Author:		<Sultan,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailInvoice_InsertPromotions] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	--Decleration
	DECLARE @SalesInvoiceDate				DATETIME		DECLARE @SalesInvoiceStatusID			VARCHAR(50)

	DECLARE @NetTotalAfterDiscount			DECIMAL(18,6)	DECLARE	@DayName						VARCHAR(50)
	DECLARE @PromotionsCount				INT
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)	DECLARE @NetTotalBeforeDiscount			DECIMAL(18,6)

	DECLARE @PromotionID					DECIMAL(18,6)
	DECLARE @MinimumInvoiceTotal			DECIMAL(18,6)	DECLARE @RatioLoyaltyPointsQty			DECIMAL(18,6)
	DECLARE @FixedLoyaltyPoints				DECIMAL(18,6)	DECLARE @RatioPerAmount					DECIMAL(18,6)	
	
	DECLARE @GeneralRule					BIT				DECLARE @SpecialRule					BIT	
	DECLARE @CountAppliedSpecialRule		INT				DECLARE @CustID							INT	
	DECLARE @RuleID							INT					

	DECLARE @ProductID						INT				DECLARE @ProductGroupID					INT
	DECLARE @Qty							DECIMAL(18,6)	DECLARE @TransNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @TransID						INT				DECLARE @OnceUsed						BIT			
	DECLARE @PromotionTypeID				VARCHAR(50)		DECLARE @OnceUsedCount					INT		
	DECLARE @AllowUsePromotion				BIT	
	DECLARE @ProductGroupQtyCount			INT				DECLARE @ProductGroupAmountCount		INT	
	DECLARE @PromotionRuleCount				INT			
	DECLARE @PromotionDescriptionEn			VARCHAR(50)		DECLARE @PromotionDescriptionAr			VARCHAR(50) 
	DECLARE @ErrorMessage					VARCHAR(250)
	

	SELECT	@SalesInvoiceDate			= SalesInvoiceDate			, 
			@SalesInvoiceStatusID		= SalesInvoiceStatusID		,
			@NetTotalAfterDiscount		= NetTotalAfterDiscount		, 
			@NetTotalAfterTax			= NetTotalAfterTax			, 
			@NetTotalBeforeDiscount		= NetTotalBeforeDiscount	,		
			@CustID						= CustID 		
		FROM RetailSalesInvoices 
	WHERE ID = @ID

	SET @DayName			= DATENAME(dw, @SalesInvoiceDate) 
	
	SELECT	@PromotionsCount	= COUNT(ID)
		FROM RetailSalesInvoicePromotions
	WHERE RetailSalesInvoiceID	= @ID

	IF ISNULL(@PromotionsCount ,0) > 0 
	BEGIN
		DELETE FROM RetailSalesInvoicePromotions
			WHERE RetailSalesInvoiceID	= @ID
	END

	------ STEP (1) : CHECK IF THE STATUS IS CREATED AND THERE IS NO PROMOTIONS
	IF @SalesInvoiceStatusID = 'Created' 
	BEGIN
		------ STEP (1.1) : FETCH THE ACTIVE PROMOTIONS 
		DECLARE SalesPromotions CURSOR FOR 
			SELECT  ID									, ISNULL(MinimumInvoiceTotal	,0) ,
					ISNULL(FixedLoyaltyPoints	 ,0)	, ISNULL(RatioLoyaltyPointsQty	,0)	, 
					ISNULL(RatioPerAmount		 ,0)	, PromotionTypeID					,
					DescriptionEn						, DescriptionAr						,
					ISNULL(OnceUsed,0)							
				FROM SalesPromotions  
			WHERE ISNULL(Active ,0)	= 1
			  AND CONVERT(DATE, @SalesInvoiceDate ) BETWEEN StartDate AND EndDate   

		OPEN SalesPromotions 

		FETCH NEXT FROM SalesPromotions INTO @PromotionID				, @MinimumInvoiceTotal		,
											 @FixedLoyaltyPoints		, @RatioLoyaltyPointsQty	, 
											 @RatioPerAmount			, @PromotionTypeID			,
											 @PromotionDescriptionEn	, @PromotionDescriptionAr	,
											 @OnceUsed

		WHILE @@FETCH_STATUS = 0 
		BEGIN 
			IF @OnceUsed = 1
			BEGIN
				SELECT @OnceUsedCount = COUNT(RSI.ID) 
					FROM RetailSalesInvoices R
					LEFT JOIN RetailSalesInvoicePromotions RSI ON RSI.RetailSalesInvoiceID = R.ID
				WHERE R.CustID = @CustID
				AND R.SalesInvoiceStatusID NOT IN ('Created' , 'Rejected')

				IF ISNULL(@OnceUsedCount ,0) = 0 
				BEGIN
					SET @AllowUsePromotion = 1 
				END
			END
			ELSE 
			BEGIN
				SET @AllowUsePromotion = 1 
			END

			IF @PromotionTypeID = 'Header' AND  ISNULL(@AllowUsePromotion ,0) = 1
			BEGIN 
				------ STEP (1.1.1.1) : CHECK THE RULE IF IS IT COMPLAY WITH THE INVOICE
				IF @NetTotalBeforeDiscount >= @MinimumInvoiceTotal
				BEGIN
					SET @GeneralRule		= 1
					SET @SpecialRule		= 0
					
					IF  ISNULL(@FixedLoyaltyPoints		,0) > 0
					BEGIN
						INSERT INTO RetailSalesInvoicePromotions
						( CompanyID		, RetailSalesInvoiceID	, RetailSalesInvoiceTransID	, PromotionID				, PromotionTypeID			,
						 SelectFlag		, ProductID				, Qty						, Amount					, DiscountPercentage		, 
						 DiscountAmount	, BenefitTypeID			, ProductGroupID			, DescriptionEn				, DescriptionAr				, 
						 MinimumQty		, BenefitQty			, PromotionNote				, TotalLoyaltyPoints		, RuleID					)
						VALUES
						( @CompanyID	, @ID					, NULL						, @PromotionID				, @PromotionTypeID			,
						 1				, NULL					, NULL						, @TransNetTotalAfterTax	, NULL						, 
						 0				, NULL					, NULL						, @PromotionDescriptionEn	, @PromotionDescriptionAr	, 
						 NULL			, NULL					, NULL						, @FixedLoyaltyPoints		, NULL						)
					END 
				END
			END 
			ELSE IF @PromotionTypeID <> 'Header' AND  ISNULL(@AllowUsePromotion ,0) = 1
			BEGIN
				------ STEP (1.1.1) : FETCH THE INVOICE PRODUCT 
				DECLARE RetailSalesInvoiceTrans CURSOR FOR 
				SELECT  ID	, ProductID , Qty , NetTotalAfterTax 
					FROM RetailSalesInvoiceTrans  
				WHERE RetailSalesInvoiceID = @ID 

				OPEN RetailSalesInvoiceTrans 

				FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID	, @ProductID , @Qty	, @TransNetTotalAfterTax	

				WHILE @@FETCH_STATUS = 0 
				BEGIN
					SELECT @ProductGroupID = ProductGroupID
						FROM InvProductS
					WHERE ID = @ProductID

					SELECT @ProductGroupQtyCount = ISNULL( SUM (Qty) ,0)  
						FROM RetailSalesInvoiceTrans
					WHERE RetailSalesInvoiceID = @ID
					AND ProductID IN (SELECT ID FROM InvProductS WHERE ProductGroupID = @ProductGroupID)

					SELECT @ProductGroupAmountCount = ISNULL( SUM(NetTotalAfterTax ) , 0) 
						FROM RetailSalesInvoiceTrans
					WHERE RetailSalesInvoiceID = @ID
					AND ProductID IN (SELECT ID FROM InvProductS WHERE ProductGroupID = @ProductGroupID)
					

						DECLARE SalesPromotionRules CURSOR FOR 
						SELECT ID 
								FROM SalesPromotionRules 
							WHERE PromotionID					= @PromotionID
							AND  (ProductID						= @ProductID			 
									OR ProductID				IS NULL																			)										
							AND  (ProductGroupID				= @ProductGroupID						
									OR ProductGroupID			IS NULL																			) 
							AND  (MinimumQty					< IIF(ProductID IS NULL  , @ProductGroupQtyCount	, @Qty						)		 
									OR ISNULL(MinimumQty,0 )	= 0																				) 
							AND  (MinimumAmount					< IIF(ProductID IS NULL  , @ProductGroupAmountCount , @TransNetTotalAfterTax	) 
									OR ISNULL(MinimumAmount,0 )	= 0																				) 

						OPEN SalesPromotionRules 

						FETCH NEXT FROM SalesPromotionRules INTO @RuleID	

						WHILE @@FETCH_STATUS = 0 
						BEGIN
							SELECT @PromotionRuleCount = ISNULL(COUNT(ID) ,0)
								FROM RetailSalesInvoicePromotions 
							WHERE RetailSalesInvoiceID	= @ID
							AND RuleID					= @RuleID


							IF  @PromotionRuleCount = 0 AND ISNULL(@FixedLoyaltyPoints	,0) > 0
							BEGIN
								INSERT INTO RetailSalesInvoicePromotions
								( CompanyID		, RetailSalesInvoiceID	, RetailSalesInvoiceTransID	, PromotionID				, PromotionTypeID			,
								 SelectFlag		, ProductID				, Qty						, Amount					, DiscountPercentage		, 
								 DiscountAmount	, BenefitTypeID			, ProductGroupID			, DescriptionEn				, DescriptionAr				, 
								 MinimumQty		, BenefitQty			, PromotionNote				, TotalLoyaltyPoints		, RuleID					)
								VALUES
								( @CompanyID	, @ID					, @TransID					, @PromotionID				, @PromotionTypeID			,
								 1				, @ProductID			, @Qty						, @TransNetTotalAfterTax	, NULL						, 
								 0				, NULL					, NULL						, @PromotionDescriptionEn	, @PromotionDescriptionAr	, 
								 NULL			, NULL					, NULL						, @FixedLoyaltyPoints		, @RuleID					)
							END

							FETCH NEXT FROM SalesPromotionRules INTO @RuleID
						END
						CLOSE SalesPromotionRules 
						DEALLOCATE SalesPromotionRules
						 	
				FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID	, @ProductID , @Qty	, @TransNetTotalAfterTax

			END
			CLOSE RetailSalesInvoiceTrans 
			DEALLOCATE RetailSalesInvoiceTrans
			
			END
			
			FETCH NEXT FROM SalesPromotions INTO @PromotionID				, @MinimumInvoiceTotal		,
												 @FixedLoyaltyPoints		, @RatioLoyaltyPointsQty	, 
												 @RatioPerAmount			, @PromotionTypeID			,
												 @PromotionDescriptionEn	, @PromotionDescriptionAr	,
												 @OnceUsed
		END
		CLOSE SalesPromotions 
		DEALLOCATE SalesPromotions
	END
			
END


-- SQL_STORED_PROCEDURE RetailPostInvoices_Clear
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,15-8-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailPostInvoices_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PostInvoiceID				INT				DECLARE @TransDate				DATE
	DECLARE	@StatusID					VARCHAR(50)
	
	DECLARE @PostInvoiceTransID			INT				DECLARE	@SalesInvoiceDate		DATE		
	DECLARE @CustID						INT				DECLARE @BranchID				INT
		
	DECLARE	@ErrorMessage				VARCHAR(500)


	SELECT	@PostInvoiceID		= ID			, 
			@TransDate			= TransDate		, 
			@StatusID			= StatusID		
		FROM RetailPostInvoices
	WHERE ID = @ID
	
	IF @StatusID = 'Fetched'
	BEGIN
		
		UPDATE RetailPayments
			SET	PostInvoiceID		= NULL	,
				PostInvoiceTransID	= NULL
		WHERE PostInvoiceID	= @PostInvoiceID

		UPDATE RetailSalesInvoiceTrans
			SET PostInvoiceID		= NULL	,
				PostInvoiceTransID	= NULL			
		WHERE PostInvoiceID	= @PostInvoiceID

		UPDATE RetailSalesInvoices
			SET PostInvoiceID = NULL
		WHERE PostInvoiceID = @PostInvoiceID

		UPDATE RetailReturnInvoiceTrans
			SET PostInvoiceID		= NULL	,
				PostInvoiceTransID	= NULL	
		WHERE PostInvoiceID	= @PostInvoiceID

		UPDATE RetailReturnInvoice
			SET PostInvoiceID = NULL
		WHERE PostInvoiceID = @PostInvoiceID

		DELETE FROM RetailPostInvoiceTrans
			WHERE PostInvoiceID = @PostInvoiceID
		 
		UPDATE RetailPostInvoices
			SET	StatusID = 'Created' 
		WHERE ID = @PostInvoiceID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE RetailPostInvoices_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailPostInvoices_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PostInvoiceID				INT						DECLARE @TransDate							DATE
	DECLARE	@StatusID					VARCHAR(50)

	DECLARE	@RetailSalesInvoiceID		INT						DECLARE	@SalesInvoiceDate					DATE
	DECLARE @PostInvoiceTransID			INT								
	DECLARE @CustID						INT						DECLARE @BranchID							INT

	DECLARE	@ErrorMessage				VARCHAR(500)			DECLARE	@ErrorNote							VARCHAR(500)
	DECLARE @TransID					INT						DECLARE @InvoiceTypeID						VARCHAR(50)				
	DECLARE @ReceiptAmount				DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax			DECIMAL(18,6)

	SELECT	@PostInvoiceID		= ID			, 
			@TransDate			= TransDate		, 
			@StatusID			= StatusID		
		FROM RetailPostInvoices
	WHERE ID = @ID
	
	IF @StatusID = 'Created'
	BEGIN

		EXECUTE RetailPostInvoices_Fetch NULL  , @ID  , @CompanyID  , @UserID  , @LanguageID

	END

	--#### Check The Error Invoices And Filled the Error At Error Note: 
	IF @StatusID = 'Fetched'
	BEGIN

		DECLARE	RetailPostInvoiceTrans CURSOR FOR
			SELECT	ID , InvoiceTypeID , RetailSalesInvoiceID
				FROM RetailPostInvoiceTrans
					WHERE PostInvoiceID = @ID

		OPEN RetailPostInvoiceTrans
		FETCH NEXT FROM RetailPostInvoiceTrans INTO @TransID , @InvoiceTypeID , @RetailSalesInvoiceID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			--##### Invoice Type : Invoiced	
			IF @InvoiceTypeID = 'Invoiced'
			BEGIN
				----### VALIDATION(1): Check If the Receipt Method At the Invoice is Not Defined at prameter


				----### VALIDATION(2): Receipt amount should be less than Or Equal Net Total After Tax
				SET @ReceiptAmount = 0

				SELECT @ReceiptAmount = SUM(Amount)	
					FROM RetailPayments
				WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID

				SELECT @NetTotalAfterTax = NetTotalAfterTax 		
					FROM RetailSalesInvoices
				WHERE ID = @RetailSalesInvoiceID
				
				IF @ReceiptAmount > @NetTotalAfterTax
				BEGIN
					
					SET @ErrorNote = 'Receipt amount should be less than Or Equal  Net Total After Tax'
					
					IF @LanguageID = 2
						SET @ErrorNote = ' المبلغ المستلم  لابد أن يكون أقل من أو يساوى إجمالي الفاتوره بعد الضريبه  '

				END

				UPDATE RetailPostInvoiceTrans
					SET ErrorNote = @ErrorNote
				WHERE ID = @TransID
			
			END

			--##### Invoice Type : Returned
			IF @InvoiceTypeID = 'Returned'
				SELECT 1
			----### VALIDATION(1): Tax Amount in Retail Return Invoice Not equal Tax Amount in Sales Return 
			
			FETCH NEXT FROM RetailPostInvoiceTrans INTO @TransID ,@InvoiceTypeID , @RetailSalesInvoiceID

		END

		CLOSE RetailPostInvoiceTrans 
		DEALLOCATE RetailPostInvoiceTrans
	
	END

END


-- SQL_STORED_PROCEDURE RetailPostInvoices_Fetch
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailPostInvoices_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PostInvoiceID				INT						DECLARE @TransDate				DATE
	DECLARE	@StatusID					VARCHAR(50)

	DECLARE	@RetailSalesInvoiceID		INT						DECLARE	@SalesInvoiceDate		DATE
	DECLARE @PostInvoiceTransID			INT						DECLARE @RetailReturnInvoiceID	INT	
	DECLARE @CustID						INT						DECLARE @BranchID				INT
	DECLARE @InvoiceTypeID				VARCHAR(50)	

	DECLARE	@ErrorMessage				VARCHAR(500)

	SELECT	@PostInvoiceID	= ID			, 
			@TransDate		= TransDate		, 
			@StatusID		= StatusID		
		FROM RetailPostInvoices
	WHERE ID = @ID

	IF @StatusID = 'Created' 
	BEGIN

		UPDATE RetailSalesInvoices
			SET PostInvoiceID = @ID
		WHERE SalesInvoiceID						IS NULL
		  AND CONVERT( DATE , SalesInvoiceDate)		<= CONVERT( DATE , @TransDate)
		  AND SalesInvoiceStatusID					IN ('Printed','Delivered')

		INSERT INTO RetailPostInvoiceTrans
			(	CompanyID					, PostInvoiceID		, TransDate					, CustID				, StoreID			, SiteID	,
				NetTotalBeforeDiscount		, DiscountTotal		, NetTotalAfterDiscount		, 
				CashAmount					, CardAmount		, GiftAmount				, 
				LoyaltyAmount				, ReturnedAmount	, DebitAmount				, RetailSalesInvoiceID	, SalesInvoiceID	, 
				SalesDivisionID				, SalesReturnID		, InvoiceTypeID				, Note					) 

		SELECT	@CompanyID					, @PostInvoiceID	, SalesInvoiceDate			, CustID				, StoreID			, SiteID	,
				SUM(NetTotalBeforeDiscount)	, SUM(DiscountTotal), SUM(NetTotalAfterDiscount), 
				0							, 0					, 0							, 
				0							, 0					, 0							, ID					, NULL				, 
				SalesDivisionID				, NULL				, 'Invoice'					, ''
			FROM RetailSalesInvoices
		WHERE PostInvoiceID = @ID
		GROUP BY SalesInvoiceDate , CustID , StoreID ,SiteID , ID , SalesDivisionID

		UPDATE RetailReturnInvoice
			SET PostInvoiceID = @ID
		WHERE SalesReturnID					IS NULL
		  AND CONVERT( DATE , ReturnDate)	<= CONVERT( DATE , @TransDate)
		  AND ReturnInvoiceStatusID			= 'Returned'

		 INSERT INTO RetailPostInvoiceTrans
			(	CompanyID					, PostInvoiceID			, TransDate					, CustID				, StoreID			, SiteID				,
				NetTotalBeforeDiscount		, DiscountTotal			, NetTotalAfterDiscount		, 
				CashAmount					, CardAmount			, GiftAmount				, 
				LoyaltyAmount				, ReturnedAmount		, DebitAmount				, RetailSalesInvoiceID	, SalesInvoiceID	, RetailReturnInvoiceID ,
				SalesDivisionID				, SalesReturnID			, InvoiceTypeID				, Note					)

		SELECT 	@CompanyID					, @PostInvoiceID		, ReturnDate				, CustID				, StoreID			, SiteID				,
				0							, 0						, 0							,
				0							, 0						, 0							, 
				0							, 0						, 0							, RetailSalesInvoiceID	, NULL				, ID					,
				SalesDivisionID				, NULL					, 'Return'					, ''
			FROM RetailReturnInvoice
		WHERE PostInvoiceID = @ID
		GROUP BY ReturnDate , CustID , StoreID ,SiteID , RetailSalesInvoiceID , SalesDivisionID , ID

		DECLARE RetailPostInvoiceTrans CURSOR FOR 
			SELECT ID , RetailSalesInvoiceID
				FROM RetailPostInvoiceTrans 
					WHERE PostInvoiceID = @PostInvoiceID
					  AND InvoiceTypeID	= 'Invoice'

		OPEN RetailPostInvoiceTrans
		FETCH NEXT FROM RetailPostInvoiceTrans INTO @PostInvoiceTransID , @RetailSalesInvoiceID

		WHILE @@FETCH_STATUS = 0 
		BEGIN

			UPDATE RetailSalesInvoiceTrans
				SET PostInvoiceID			= @PostInvoiceID		,
					PostInvoiceTransID		= @PostInvoiceTransID	
			WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
			  AND PostInvoiceID				IS NULL
			  AND PostInvoiceTransID		IS NULL

			UPDATE RetailPayments
				SET	PostInvoiceID			= @PostInvoiceID		,
					PostInvoiceTransID		= @PostInvoiceTransID
			WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
			  AND PostInvoiceID				IS NULL
			  AND PostInvoiceTransID		IS NULL

			FETCH NEXT FROM RetailPostInvoiceTrans INTO @PostInvoiceTransID , @RetailSalesInvoiceID

		END 

		CLOSE RetailPostInvoiceTrans 
		DEALLOCATE RetailPostInvoiceTrans

		DECLARE RetailPostInvoiceTrans CURSOR FOR 
			SELECT ID , RetailReturnInvoiceID
				FROM RetailPostInvoiceTrans 
					WHERE PostInvoiceID = @PostInvoiceID
					  AND InvoiceTypeID	= 'Return'

		OPEN RetailPostInvoiceTrans
		FETCH NEXT FROM RetailPostInvoiceTrans INTO @PostInvoiceTransID , @RetailReturnInvoiceID

		WHILE @@FETCH_STATUS = 0 
		BEGIN

			UPDATE RetailReturnInvoiceTrans
				SET PostInvoiceID			= @PostInvoiceID		,
					PostInvoiceTransID		= @PostInvoiceTransID	
			WHERE RetailReturnInvoiceID		= @RetailReturnInvoiceID
			  AND PostInvoiceID				IS NULL
			  AND PostInvoiceTransID		IS NULL

			FETCH NEXT FROM RetailPostInvoiceTrans INTO @PostInvoiceTransID , @RetailReturnInvoiceID

		END 

		CLOSE RetailPostInvoiceTrans 
		DEALLOCATE RetailPostInvoiceTrans

		UPDATE RetailPostInvoiceTrans
			SET CashAmount		= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID 
																			AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
																			AND ReceiptMethodTypeID = 'Cash'), 0)	,
				CardAmount		= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID
																			AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
																			AND ReceiptMethodTypeID = 'Card'), 0)	,
				LoyaltyAmount	= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID 
																			AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
																			AND ReceiptMethodTypeID = 'Loyalty Card'), 0)	,
				GiftAmount		= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID 
																			AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
																			AND ReceiptMethodTypeID = 'Coupon'), 0)
				--AmericanAmount	= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID
				--															AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
				--															AND ReceiptMethodTypeID = 'American'), 0)	,
				--GiftAmount		= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID 
				--															AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
				--															AND ReceiptMethodTypeID = 'Gift'), 0)	,
				--VisaAmount		= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID 
				--															AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
				--															AND ReceiptMethodTypeID = 'Card'), 0)	,
				--ReturnedAmount	= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID 
				--															AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
				--															AND ReceiptMethodTypeID = 'Returned'), 0)	,
				--DebitAmount		= ISNULL((SELECT SUM(Amount) FROM RetailPayments WHERE PostInvoiceID = @PostInvoiceID 
				--															AND PostInvoiceTransID = RetailPostInvoiceTrans.ID
				--															AND ReceiptMethodTypeID = 'Debit'), 0)		
		WHERE PostInvoiceID	= @PostInvoiceID
		  AND InvoiceTypeID = 'Invoice'

		UPDATE RetailPostInvoices
			SET	StatusID	= 'Fetched' 
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = ' Status should be created' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE RetailPostInvoices_FinalApprove
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailPostInvoices_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PostInvoiceID				INT					DECLARE @TransDate						DATE
	DECLARE	@StatusID					VARCHAR(50)
	
	DECLARE @RetailSalesInvoiceID		INT					DECLARE @RetailSalesInvoiceTransID		INT
	DECLARE @RetailReturnInvoiceID		INT					DECLARE @RetailReturnInvoiceTransID		INT

	DECLARE @DescriptionEn				VARCHAR(250)		DECLARE @DescriptionAr					VARCHAR(250)
	DECLARE @PostInvoiceTransID			INT					
	DECLARE @CustID						INT					DECLARE @PaymentTermID					INT
	DECLARE	@CustNameAr					VARCHAR(250)		DECLARE	@CustNameEn						VARCHAR(250)

	DECLARE @SalesInvoiceID				INT					DECLARE @SalesInvoiceCode				VARCHAR(50)				
	DECLARE	@SalesInvoiceStatusID		VARCHAR(50)			DECLARE	@SalesInvoiceDate				DATE
	DECLARE	@SalesInvoiceTransID		INT	
	DECLARE	@Seq_Trans					INT					DECLARE @SalesReturnID					INT
	DECLARE @SalesReturnTransID			INT	

	DECLARE	@CustPostingProfileID		INT					DECLARE	@ReceiptMethodID				INT
	DECLARE @ReceiptMethodTypeID		VARCHAR(50)			DECLARE @ReceiptAccountTypeID			VARCHAR(50) 
	DECLARE @ReceiptAccountCode			VARCHAR(50)
	DECLARE	@SiteID						INT					DECLARE	@StoreID						INT
	DECLARE	@CurrencyID					VARCHAR(4)
	DECLARE	@TaxExEmptionNumber			VARCHAR(50)

	DECLARE	@NetTotalBeforeDiscount		DECIMAL(18, 6)		DECLARE	@DiscountTotal					DECIMAL(18, 6)	
	DECLARE	@NetTotalAfterDiscount		DECIMAL(18, 6)		DECLARE	@CashAmount						DECIMAL(18, 6)
	DECLARE	@VisaAmount					DECIMAL(18, 6)		DECLARE	@MasterAmount					DECIMAL(18, 6)
	DECLARE	@AmericanAmount				DECIMAL(18, 6)		DECLARE	@GiftAmount						DECIMAL(18, 6)
	DECLARE	@LoyaltyAmount				DECIMAL(18, 6)		DECLARE	@ReturnedAmount					DECIMAL(18, 6)
	DECLARE	@DebitAmount				DECIMAL(18, 6)
	DECLARE	@Note						VARCHAR(250)
	
	DECLARE	@ReturnInvoiceDate			DATE				DECLARE @InvoiceTypeID					INT

	DECLARE	@ReceiptAccountID			INT
	DECLARE	@CheckNumber				INT					DECLARE	@CheckDate						DATE
	DECLARE	@PaymentAmount				DECIMAL(18, 6)
	DECLARE @VoucherID					VARCHAR(50)			DECLARE @VoucherID_Return				VARCHAR(50)	
	
	DECLARE	@TaxAmount_SalesInvoice		DECIMAL(18, 6)		DECLARE	@TaxAmount_RetailSalesInvoice	DECIMAL(18, 6)
	DECLARE	@TaxAmount_ReturnInvoice	DECIMAL(18, 6)		DECLARE	@TaxAmount_RetailReturnInvoice	DECIMAL(18, 6)

	DECLARE	@ErrorMessage				VARCHAR(500)

	SELECT	@PostInvoiceID	= ID			, 
			@TransDate		= TransDate		, 
			@StatusID		= StatusID		
		FROM RetailPostInvoices
	WHERE ID = @ID

	IF @StatusID = 'Requested'
	BEGIN

		-- ### ### Invoice ### ### START
		DECLARE RetailPostInvoiceTrans CURSOR FOR 
			SELECT	RetailSalesInvoiceID
				FROM RetailPostInvoiceTrans 
					WHERE PostInvoiceID		= @PostInvoiceID
					  AND SalesInvoiceID	IS NULL
					  AND InvoiceTypeID		= 'Invoice'

		OPEN RetailPostInvoiceTrans
		FETCH NEXT FROM RetailPostInvoiceTrans INTO	@RetailSalesInvoiceID

		WHILE @@FETCH_STATUS = 0 
		BEGIN

			SET @SalesInvoiceID = NULL

			EXECUTE RetailSalesInvoices_PostAutomatic	@MenuID						, @RetailSalesInvoiceID	, 
														@SalesInvoiceID	 OUTPUT		, @VoucherID	OUTPUT	,
														@CompanyID					, @UserID				, 
														@LanguageID

			UPDATE RetailPostInvoiceTrans
				SET SalesInvoiceID		= @SalesInvoiceID			,
					LedgerVoucherID		= @VoucherID
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID

			UPDATE RetailSalesInvoices
				SET SalesInvoiceStatusID	= 'Posted'			,
					SalesInvoiceID			= @SalesInvoiceID	,
					LedgerVoucherID			= @VoucherID
			WHERE ID = @RetailSalesInvoiceID

			DECLARE SalesInvoiceTrans_Retail CURSOR FOR 
				SELECT ID , RetailSalesInvoiceTransID
					FROM SalesInvoiceTrans
						WHERE SalesInvoiceID = @SalesInvoiceID

			OPEN SalesInvoiceTrans_Retail 
			FETCH NEXT FROM SalesInvoiceTrans_Retail INTO @SalesInvoiceTransID , @RetailSalesInvoiceTransID

			WHILE @@FETCH_STATUS = 0 
			BEGIN

				UPDATE RetailSalesInvoiceTrans
					SET SalesInvoiceID			= @SalesInvoiceID		,
						SalesInvoiceTransID		= @SalesInvoiceTransID
				WHERE ID = @RetailSalesInvoiceTransID

				UPDATE RetailReturnInvoiceTrans
					SET SalesInvoiceID			= @SalesInvoiceID		,
						SalesInvoiceTransID		= @SalesInvoiceTransID
				WHERE RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID

				SELECT @TaxAmount_SalesInvoice  = ISNULL(TaxAmount,0)
					FROM LedgerTaxTransactions
				WHERE ReferenceRecordID			= @SalesInvoiceID
				  AND ReferenceRecordTransID	= @SalesInvoiceTransID
				  AND ReferenceType				= 'SI'

				SELECT @TaxAmount_RetailSalesInvoice  = ISNULL(TaxAmount,0)
					FROM LedgerTaxTransactions
				WHERE ReferenceRecordID			= @RetailSalesInvoiceID	
				  AND ReferenceRecordTransID	IN (SELECT ID FROM RetailSalesInvoiceTrans WHERE SalesInvoiceID			= @SalesInvoiceID	
																							 AND SalesInvoiceTransID	= @SalesInvoiceTransID	)		
				  AND ReferenceType				= 'RSI'

				IF @TaxAmount_SalesInvoice <> @TaxAmount_RetailSalesInvoice
				BEGIN

					SET @ErrorMessage = 'Tax Amount in Retail Sales Invoice Not equal Tax Amount in Sales Invoice ' 

					IF @LanguageID	  = 2
						SET @ErrorMessage = 'قيمة الضريبة في فاتورة مبيعات التجزئة لا تساوي قية الضريبة في فاتورة المبيعات' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				UPDATE LedgerTaxTransactions
					SET TaxStatusID			= 'Ignored'				,
						TaxTransactionID	= (SELECT ID FROM LedgerTaxTransactions WHERE ReferenceRecordID			= @SalesInvoiceID	
																					  AND ReferenceRecordTransID	= @SalesInvoiceTransID		
																					  AND ReferenceType				= 'SI'					)
				WHERE ReferenceRecordID			= @RetailSalesInvoiceID	
				  AND ReferenceRecordTransID	IN (SELECT ID FROM RetailSalesInvoiceTrans WHERE SalesInvoiceID			= @SalesInvoiceID	
																							 AND SalesInvoiceTransID	= @SalesInvoiceTransID	)
				  AND ReferenceType				= 'RSI'

				FETCH NEXT FROM SalesInvoiceTrans_Retail INTO @SalesInvoiceTransID , @RetailSalesInvoiceTransID

			END

			CLOSE SalesInvoiceTrans_Retail 
			DEALLOCATE SalesInvoiceTrans_Retail

			FETCH NEXT FROM RetailPostInvoiceTrans INTO	@RetailSalesInvoiceID

		END

		CLOSE RetailPostInvoiceTrans 
		DEALLOCATE RetailPostInvoiceTrans
		-- ### ### Invoice ### ### END

		-- ### ### Return ### ### START
		DECLARE RetailPostInvoiceTrans CURSOR FOR
			SELECT RetailReturnInvoiceID , RetailSalesInvoiceID
				FROM RetailPostInvoiceTrans
				WHERE PostInvoiceID		= @PostInvoiceID
				  AND SalesReturnID		IS NULL
				  AND InvoiceTypeID		= 'Return'

		OPEN RetailPostInvoiceTrans
		FETCH NEXT FROM RetailPostInvoiceTrans INTO	@RetailReturnInvoiceID , @RetailSalesInvoiceID

		WHILE @@FETCH_STATUS = 0 
		BEGIN

			UPDATE RetailReturnInvoice
				SET SalesInvoiceID = (SELECT SalesInvoiceID FROM RetailSalesInvoices WHERE ID = @RetailSalesInvoiceID)	
			WHERE ID = @RetailReturnInvoiceID

			SET @SalesReturnID = NULL

			EXECUTE RetailReturnInvoice_PostAutomatic	@MenuID						, @RetailReturnInvoiceID	, 
														@SalesReturnID OUTPUT		, @VoucherID_Return	OUTPUT	,
														@CompanyID					, @UserID					, 
														@LanguageID

			UPDATE RetailPostInvoiceTrans
				SET SalesReturnID		= @SalesReturnID		,
					LedgerVoucherID		= @VoucherID_Return
			WHERE RetailReturnInvoiceID	= @RetailReturnInvoiceID

			UPDATE RetailReturnInvoice
				SET ReturnInvoiceStatusID	= 'Posted'			,
					SalesReturnID			= @SalesReturnID
			WHERE ID = @RetailReturnInvoiceID

			DECLARE SalesReturnTrans CURSOR FOR 
				SELECT ID , RetailReturnInvoiceTransID
					FROM SalesReturnTrans
						WHERE SalesReturnID = @SalesReturnID

			OPEN SalesReturnTrans
			FETCH NEXT FROM SalesReturnTrans INTO @SalesReturnTransID , @RetailReturnInvoiceTransID

			WHILE @@FETCH_STATUS = 0 
			BEGIN

				UPDATE RetailReturnInvoiceTrans
					SET SalesReturnID		= @SalesReturnID		,
						SalesReturnTransID	= @SalesReturnTransID
				WHERE ID = @RetailReturnInvoiceTransID

				SELECT @TaxAmount_ReturnInvoice  = ISNULL(TaxAmount,0)
					FROM LedgerTaxTransactions
				WHERE ReferenceRecordID			= @SalesReturnID
				  AND ReferenceRecordTransID	= @SalesReturnTransID
				  AND ReferenceType				= 'SR'

				SELECT @TaxAmount_RetailReturnInvoice  = ISNULL(TaxAmount,0)
					FROM LedgerTaxTransactions
				WHERE ReferenceRecordID			= @ID
				  AND ReferenceRecordTransID	= @RetailReturnInvoiceTransID
				  AND ReferenceType				= 'RRI'

				IF @TaxAmount_ReturnInvoice <> @TaxAmount_RetailReturnInvoice
				BEGIN

					SET @ErrorMessage = 'Tax Amount in Retail Return Invoice Not equal Tax Amount in Sales Return '

					IF @LanguageID	  = 2
						SET @ErrorMessage = 'قيمة الضريبة في مرتجع مبيعات التجزئة لا تساوي قية الضريبة في مرتجع المبيعات' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				UPDATE LedgerTaxTransactions
					SET TaxStatusID			= 'Ignored'				,
						TaxTransactionID	= (SELECT ID FROM LedgerTaxTransactions WHERE ReferenceRecordID			= @SalesReturnID	
																					  AND ReferenceRecordTransID	= @SalesReturnTransID		
																					  AND ReferenceType				= 'SR'					)
				WHERE ReferenceRecordID			= @ID	
				  AND ReferenceRecordTransID	= @RetailReturnInvoiceTransID
				  AND ReferenceType				= 'RRI'

				FETCH NEXT FROM SalesReturnTrans INTO  @SalesReturnTransID , @RetailReturnInvoiceTransID

			END 

			CLOSE SalesReturnTrans 
			DEALLOCATE SalesReturnTrans

			FETCH NEXT FROM RetailPostInvoiceTrans INTO	@RetailReturnInvoiceID , @RetailSalesInvoiceID

		END

		CLOSE RetailPostInvoiceTrans 
		DEALLOCATE RetailPostInvoiceTrans
		-- ### ### Return ### ### END

		UPDATE RetailPostInvoices
			SET	StatusID		= 'Posted'	,
				PostedUser		= @UserID	,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = ' Status should be requested' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوية' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE RetailPostInvoices_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,15-8-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailPostInvoices_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PostInvoiceID				INT				DECLARE @TransDate				DATE
	DECLARE	@StatusID					VARCHAR(50)
	
	DECLARE @PostInvoiceTransID			INT				DECLARE	@SalesInvoiceDate		DATE		
	DECLARE @CustID						INT				DECLARE @BranchID				INT
		
	DECLARE	@ErrorMessage				VARCHAR(500)


	SELECT	@PostInvoiceID	= ID			, 
			@TransDate		= TransDate		, 
			@StatusID		= StatusID		
		FROM RetailPostInvoices
	WHERE ID = @ID
	
	IF @StatusID = 'Fetched'
	BEGIN
		 
		UPDATE RetailPostInvoices
			SET	StatusID = 'Requested'
		WHERE ID = @PostInvoiceID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مجلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE RetailPostInvoices_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,15-8-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailPostInvoices_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PostInvoiceID				INT				DECLARE @TransDate				DATE
	DECLARE	@StatusID					VARCHAR(50)
	
	DECLARE @PostInvoiceTransID			INT				DECLARE	@SalesInvoiceDate		DATE		
	DECLARE @CustID						INT				DECLARE @BranchID				INT
		
	DECLARE	@ErrorMessage				VARCHAR(500)


	SELECT	@PostInvoiceID		= ID			, 
			@TransDate			= TransDate		, 
			@StatusID			= StatusID		
		FROM RetailPostInvoices
	WHERE ID = @ID
	
	IF @StatusID IN ('Created','Requested','Fetched')
	BEGIN
		
		UPDATE RetailPayments
			SET	PostInvoiceID		= NULL	,
				PostInvoiceTransID	= NULL
		WHERE PostInvoiceID	= @PostInvoiceID

		UPDATE RetailSalesInvoiceTrans
			SET PostInvoiceID		= NULL	,
				PostInvoiceTransID	= NULL			
		WHERE PostInvoiceID	= @PostInvoiceID

		UPDATE RetailSalesInvoices
			SET PostInvoiceID = NULL
		WHERE PostInvoiceID = @PostInvoiceID

		UPDATE RetailReturnInvoiceTrans
			SET PostInvoiceID		= NULL	,
				PostInvoiceTransID	= NULL	
		WHERE PostInvoiceID	= @PostInvoiceID

		UPDATE RetailReturnInvoice
			SET PostInvoiceID = NULL
		WHERE PostInvoiceID = @PostInvoiceID

		DELETE FROM RetailPostInvoiceTrans
			WHERE PostInvoiceID = @PostInvoiceID
		 
		UPDATE RetailPostInvoices
			SET	StatusID	= 'Rejected'	,
				PostedUser	= @UserID		,
				PostedDate	= GETDATE()
		WHERE ID = @PostInvoiceID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Created, Fetched or Requested' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة، جلب او مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE RetailReturnInvoice_Clear
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailReturnInvoice_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@ReturnInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)								
	DECLARE @Qty							DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@Amount							DECIMAL(18,6)		DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		DECLARE	@ReturnedAmount						DECIMAL(18,6)							
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@Code						= Code						,
			@ReturnInvoiceStatusID		= ReturnInvoiceStatusID		,	@SalesInvoiceID				= SalesInvoiceID			, 
			@DescriptionEn				= DescriptionEn				,	@DescriptionAr				= DescriptionAr				,
			@CustID						= CustID					,	@SalesReturnDate			= ReturnDate				,
			@ReturnSite					= SiteID					,	@ReturnStore				= StoreID					
		FROM RetailReturnInvoice 
	WHERE ID = @ID

	IF @ReturnInvoiceStatusID	 = 'Fetched' 
	BEGIN
		
		DELETE FROM RetailReturnInvoiceTrans
			WHERE RetailReturnInvoiceID = @ID

		UPDATE RetailReturnInvoice
			SET	ReturnInvoiceStatusID	= 'Created'			
		WHERE ID = @ID
			
	END

END


-- SQL_STORED_PROCEDURE RetailReturnInvoice_Create

-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailReturnInvoice_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@ReturnInvoiceStatusID			VARCHAR(50)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					DECLARE	@TaxGroupID							INT		
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)
	
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT

	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE	@MainCurrencyID					VARCHAR(4)

	DECLARE	@ReturnedAmount					DECIMAL(18,6)		DECLARE @InvoiceAmount						DECIMAL(18,6)
	DECLARE	@MainCurrencyReturnedAmount		DECIMAL(18, 6)

	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)				
	DECLARE	@TotalTax						DECIMAL(18,6)		DECLARE	@NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax	DECIMAL(18,6)

	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@Code						= Code						,
			@ReturnInvoiceStatusID		= ReturnInvoiceStatusID		, @SalesInvoiceID			= SalesInvoiceID			, 
			@DescriptionEn				= DescriptionEn				, @DescriptionAr			= DescriptionAr				,
			@CustID						= CustID					, @SalesReturnDate			= ReturnDate				,
			@ReturnSite					= SiteID					, @ReturnStore				= StoreID					,
			@RetailSalesInvoiceID		= RetailSalesInvoiceID		, @ReturnedAmount			= ISNULL(ReturnedAmount, 0)
		FROM RetailReturnInvoice 
	WHERE ID = @ID

	SELECT	@CurrencyID			= CurrencyID				,
			@ExchangeRate		= ISNULL(ExchangeRate , 1)	,
			@MainCurrencyID		= MainCurrencyID
		FROM RetailSalesInvoices
	WHERE ID = @RetailSalesInvoiceID

	SELECT @TaxGroupID	= TaxGroupID
		FROM CustTable
	WHERE ID = @CustID

	IF @ReturnInvoiceStatusID	 = 'Created' 
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @SalesReturnSeqID = SalesReturnSeqID 
				FROM SalesParameter
			WHERE ID = 1

			IF 	@SalesReturnSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Sorry! Sales Return Order ID Sequence Is Not Defined In Sales Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'عذراً! تسلسل رقم إرتجاع طلب المبيعات غير معرف فى متغيرات المبيعات' 
		
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END
			EXECUTE SysSequences_GenerateSequence	@SalesReturnSeqID			, 
													@CompanyID					, @SalesReturnDate		, 
													@Code				 OUTPUT	, @ErrorMessage OUTPUT	, 1
			IF @ErrorMessage <> 'OK' 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END

			UPDATE RetailReturnInvoice
				SET	Code	= @Code			
			WHERE ID = @ID
			
		END

		EXECUTE RetailReturnInvoice_Fetch NULL  , @ID  , @CompanyID  , @UserID  , @LanguageID 
				 
	END

	UPDATE RetailReturnInvoice
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate		
	WHERE ID = @ID

	UPDATE RetailReturnInvoiceTrans
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate
	WHERE RetailReturnInvoiceID = @ID

	DECLARE RetailReturnInvoiceTrans CURSOR FOR 
		SELECT ID
			FROM RetailReturnInvoiceTrans
				WHERE RetailReturnInvoiceID = @ID
				
	OPEN RetailReturnInvoiceTrans 
	FETCH NEXT FROM RetailReturnInvoiceTrans INTO @TransID
			
	WHILE @@FETCH_STATUS = 0 
	BEGIN

		EXECUTE RetailReturnInvoiceTrans_Create	NULL	, @TransID	, @CompanyID	, @UserID	, @LanguageID

		FETCH NEXT FROM RetailReturnInvoiceTrans INTO @TransID

	END

	CLOSE RetailReturnInvoiceTrans
	DEALLOCATE RetailReturnInvoiceTrans

	EXECUTE LedgerTaxTransactions_CreateAutomatic	'RRI'		, @ID					, @TaxGroupID		,
													NULL		, NULL					, NULL				,
													NULL		, NULL					, NULL				,
													@CompanyID	, @UserID				, @LanguageID

	SELECT	@NetTotalBeforeDiscount			= ISNULL(SUM(NetTotalBeforeDiscount	) , 0)	,
			@NetTotalAfterDiscount			= ISNULL(SUM(NetTotalAfterDiscount	) , 0)	,
			@DiscountTotal					= ISNULL(SUM(DiscountTotal			) , 0)	,
			@TotalTax						= ISNULL(SUM(TaxAmount				) , 0)	,
			@NetTotalAfterTax				= ISNULL(SUM(NetTotalAfterTax		) , 0)
		FROM RetailReturnInvoiceTrans
	WHERE RetailReturnInvoiceID = @ID
	  AND ISNULL(Returned,0)	= 1

	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount, @CurrencyID, -1)
	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)
	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal, @CurrencyID, -1)
	SET @TotalTax							= DBO.Currency_GetRoundedValue(@TotalTax, @CurrencyID, -1)
	SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue(@NetTotalAfterTax, @CurrencyID, -1)
	
	SET @ReturnedAmount						= @NetTotalAfterTax
	SET @ReturnedAmount						= DBO.Currency_GetRoundedValue(@ReturnedAmount, @CurrencyID, -1)
	
	SET @MainCurrencyReturnedAmount			= @ReturnedAmount * @ExchangeRate
	SET @MainCurrencyReturnedAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyReturnedAmount, @MainCurrencyID, -1)

	SET @InvoiceAmount = 0

	SELECT @InvoiceAmount	= ISNULL(NetTotalAfterTax, 0)
		FROM RetailSalesInvoices 
	WHERE ID = @RetailSalesInvoiceID
	
	UPDATE RetailReturnInvoice
		SET ReturnedAmount					= @ReturnedAmount				,
			InvoiceAmount					= @InvoiceAmount				,
			NetTotalBeforeDiscount			= @NetTotalBeforeDiscount		,
			NetTotalAfterDiscount			= @NetTotalAfterDiscount		,
			DiscountTotal					= @DiscountTotal				,
			TotalTax						= @TotalTax						,
			NetTotalAfterTax				= @NetTotalAfterTax				,
			MainCurrencyReturnedAmount		= @MainCurrencyReturnedAmount
	WHERE ID = @ID
	
END


-- SQL_STORED_PROCEDURE RetailReturnInvoice_Fetch
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailReturnInvoice_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RetailSalesInvoiceID					INT								DECLARE	@Code								VARCHAR(50)
	DECLARE	@ReturnInvoiceStatusID					VARCHAR(50)						DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesInvoiceID							INT								DECLARE	@SalesInvoiceStatusID				VARCHAR(50)
	DECLARE @SalesInvoiceTransID					INT								DECLARE	@SalesReturnDate					DATE
	DECLARE @CustID									INT								DECLARE @RetailSalesInvoiceTransID			INT
	DECLARE @DescriptionAr							VARCHAR(250)					DECLARE @DescriptionEn						VARCHAR(250)	
	DECLARE @ProductID								INT								DECLARE	@Amount								DECIMAL(18,6)	
	DECLARE @Qty									DECIMAL(18,6)					DECLARE @UOMID								INT			
	DECLARE	@NetTotalBeforeDiscount					DECIMAL(18,6)					DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@DiscountTotal							DECIMAL(18,6)					DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)		
	DECLARE	@NetTotalAfterTax						DECIMAL(18,6)					DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)		
	DECLARE	@MainCurrencyID							VARCHAR(4)						DECLARE	@ExchangeRate						DECIMAL(18,6)	
	DECLARE @DiscountPercentage						DECIMAL(18,6)					DECLARE @DiscountPerUnitOriginal			DECIMAL(18,6)					
	DECLARE	@TaxAmount								DECIMAL(18,6)					DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	
	DECLARE @MainCurrencyAmount						DECIMAL(18,6)					DECLARE	@AmountOriginal						DECIMAL(18,6)
	DECLARE @QtyOriginal							DECIMAL(18,6)					DECLARE @QtyRemaining						DECIMAL(18,6)
	DECLARE	@QtyReturned							DECIMAL(18,6)					DECLARE @BatchID							INT	
	DECLARE @ReturnQty								DECIMAL(18,6)					
	DECLARE @ReturnSite								INT								DECLARE @ReturnStore						INT

	DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@Code						= Code						,	@RetailSalesInvoiceID	= RetailSalesInvoiceID		,
			@ReturnInvoiceStatusID		= ReturnInvoiceStatusID		,	@SalesInvoiceID			= SalesInvoiceID			, 
			@DescriptionEn				= DescriptionEn				,	@DescriptionAr			= DescriptionAr				,
			@CustID						= CustID					,	@SalesReturnDate		= ReturnDate				,
			@ReturnSite					= SiteID					,	@ReturnStore			= StoreID					
		FROM RetailReturnInvoice 
	WHERE ID = @ID

	IF @ReturnInvoiceStatusID = 'Created' 
	BEGIN

		DELETE RetailReturnInvoiceTrans 
			WHERE RetailReturnInvoiceID = @ID

		DECLARE RetailSalesInvoiceTrans CURSOR FOR
			SELECT	RetailSalesInvoiceID		, RSIT.ID						, ProductID						, RSIT.DescriptionEn	, RSIT.DescriptionAr		, 
					Qty							, Amount						, DiscountPerUnit				, ReturnQty				, UOMID						,
					RSIT.DiscountTotal			, RSIT.NetTotalBeforeDiscount	, RSIT.NetTotalAfterDiscount	, TaxAmount				, RSIT.NetTotalAfterTax		,
					DiscountPercentage			, RSI.CurrencyID				, RSIT.ExchangeRate				, RSIT.MainCurrencyID	, MainCurrencyAmount		,
					MainCurrencyNetTotalAfterDiscount							, MainCurrencyNetTotalAfterTax	, BatchID				, RSIT.SalesInvoiceID		,
					RSIT.SalesInvoiceTransID
				FROM RetailSalesInvoiceTrans RSIT 
						INNER JOIN RetailSalesInvoices RSI ON RSIT.RetailSalesInvoiceID = RSI.ID	 
					WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
					  AND RSI.SalesInvoiceStatusID IN ('Printed','Delivered', 'Posted','Applied')
					 -- AND RSI.SalesInvoiceStatusID ='Posted'
			ORDER BY ID

		OPEN RetailSalesInvoiceTrans 
			 
		FETCH NEXT FROM RetailSalesInvoiceTrans INTO	
			@RetailSalesInvoiceID			, @RetailSalesInvoiceTransID	, @ProductID					, @DescriptionEn	, @DescriptionAr		, 
			@Qty							, @Amount						, @DiscountPerUnit				, @ReturnQty		, @UOMID				,
			@DiscountTotal					, @NetTotalBeforeDiscount		, @NetTotalAfterDiscount		, @TaxAmount		, @NetTotalAfterTax		,
			@DiscountPercentage				, @CurrencyID					, @ExchangeRate					, @MainCurrencyID	, @MainCurrencyAmount	,
			@MainCurrencyNetTotalAfterDiscount								, @MainCurrencyNetTotalAfterTax	, @BatchID			, @SalesInvoiceID		,
			@SalesInvoiceTransID
		
		WHILE @@FETCH_STATUS = 0 
		BEGIN

			SET @QtyOriginal					= ISNULL(@Qty				, 0 )		
			SET @AmountOriginal					= ISNULL(@Amount			, 0 )	
			SET @QtyReturned					= ISNULL(@ReturnQty			, 0 )					
			SET @DiscountPerUnitOriginal		= ISNULL(@DiscountPerUnit	, 0 )							
			
			SET @AmountOriginal					= DBO.Currency_GetRoundedValue(@AmountOriginal, @CurrencyID, -1)	
			SET @DiscountPerUnitOriginal		= DBO.Currency_GetRoundedValue(@DiscountPerUnitOriginal, @CurrencyID, -1)	
			SET @QtyRemaining					= @QtyOriginal - @QtyReturned		
			SET @QtyRemaining					= DBO.Currency_GetRoundedValue(@QtyRemaining, @CurrencyID, -1)

			INSERT INTO RetailReturnInvoiceTrans
				(	CompanyID				, RetailReturnInvoiceID				, Returned					, ProductID						, Qty				, 
					AmountOriginal			, QtyOriginal						, QtyReturned				, QtyRemaining					, UOMID				, 
					NetTotalBeforeDiscount	, DiscountPercentage				, DiscountPerUnit			, DiscountTotal					, TaxAmount			, 
					NetTotalAfterTax		, NetTotalAfterDiscount				, CurrencyID				, ExchangeRate					, MainCurrencyID	, 
					MainCurrencyAmount		, MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount		, MainCurrencyNetTotalAfterTax	, BatchID			,
					RetailSalesInvoiceID	, RetailSalesInvoiceTransID			, DescriptionEn				, DescriptionAr					, SalesInvoiceID	,
					SalesInvoiceTransID		, DiscountPerUnitOriginal			, PenaltyAmount				, MainCurrencyCostTotal			, MainCurrencyCostPerUnit
				)
			VALUES
				(	@CompanyID				, @ID								, 0							, @ProductID					, Null				, 
					@AmountOriginal			, @Qty								, @QtyReturned				, @QtyRemaining					, @UOMID			, 
					0						, 0									, @DiscountPerUnitOriginal	, 0								, 0					,
					0						, 0									, @CurrencyID				, @ExchangeRate					, @MainCurrencyID	, 
					0						, 0									, NULL						, 0								, @BatchID			,
					@RetailSalesInvoiceID	, @RetailSalesInvoiceTransID		, @DescriptionEn			, @DescriptionAr				, @SalesInvoiceID	,
					@SalesInvoiceTransID	, 0									, 0							, 0								, 0
				)

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO	
				@RetailSalesInvoiceID			, @RetailSalesInvoiceTransID	, @ProductID					, @DescriptionEn	, @DescriptionAr		, 
				@Qty							, @Amount						, @DiscountPerUnit				, @ReturnQty		, @UOMID				,
				@DiscountTotal					, @NetTotalBeforeDiscount		, @NetTotalAfterDiscount		, @TaxAmount		, @NetTotalAfterTax		,
				@DiscountPercentage				, @CurrencyID					, @ExchangeRate					, @MainCurrencyID	, @MainCurrencyAmount	,
				@MainCurrencyNetTotalAfterDiscount								, @MainCurrencyNetTotalAfterTax	, @BatchID			, @SalesInvoiceID		,
				@SalesInvoiceTransID			
		
		END

		CLOSE RetailSalesInvoiceTrans 
		DEALLOCATE RetailSalesInvoiceTrans	

		UPDATE RetailReturnInvoice
			SET ReturnInvoiceStatusID = 'Fetched'
		WHERE ID = @ID
		
	END
END


-- SQL_STORED_PROCEDURE RetailReturnInvoice_FinalApprove
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailReturnInvoice_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@ReturnInvoiceCode				VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT	
	DECLARE	@ReturnInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					DECLARE @ReturnID							INT	
	DECLARE	@CustNameEn						VARCHAR(250)		DECLARE	@CustNameAr							VARCHAR(250)

	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)								
	DECLARE @Qty							DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@Amount							DECIMAL(18,6)		DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		DECLARE	@ReturnedAmount						DECIMAL(18,6)							
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE	@RetailInvoiceTransID			INT					DECLARE @SalesReturnID						INT	
	DECLARE @CouponID						INT
	DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @LoyalityPoint					INT					DECLARE @LoyaltyPointsPerCurrency			INT		
	DECLARE @ID_Journal						INT					DECLARE @CouponJournalsID					INT
	DECLARE @ReferenceDocument				VARCHAR(50)			DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser					VARCHAR(50)			DECLARE @CreatedDate						DATE			
	DECLARE @ID_Journal_Trans				INT

	DECLARE @LedgerAccountID_OUT			INT					DECLARE @OffsetLedgerAccountID_OUT		INT
	DECLARE @COGSAccountID					INT

	DECLARE @JournalNameID					INT					
	DECLARE @VoucherID						VARCHAR(50)			DECLARE @VoucherDate						DATE 
	DECLARE	@CustPostingProfileID			INT					DECLARE	@PaymentTermID						INT
	DECLARE	@NumberOfDays					INT					DECLARE	@CustCustInvoiceDueDate				DATE

	DECLARE @ExchangeRate					INT					DECLARE @MainCurrencyReturnedAmount			DECIMAL(18,6)
	
	DECLARE	@PaymentMethodID				INT					DECLARE @PaymentMethodTypeID				VARCHAR(50)
	DECLARE @PaymentAccountTypeID			VARCHAR(50)			DECLARE	@PaymentAccountCode					VARCHAR(50)
	DECLARE @PaymentAccountID				INT

	DECLARE @PriceAmount					DECIMAL(18,6)		DECLARE @CouponChargeAmount					DECIMAL(18,6)
	DECLARE @RemainingAmount				DECIMAL(18,6)		DECLARE @UsedAmount							DECIMAL(18,6)
	DECLARE @CouponStatusID					VARCHAR(50)			DECLARE @CouponUserID						INT
	DECLARE @ExpireDate						DATE				DECLARE @Barcoud							VARCHAR(50)
	DECLARE @CouponCurrencyID				VARCHAR(4)
	DECLARE @@ExpiryDate					DATE
	DECLARE @DescriptionAr_V				VARCHAR(250)		DECLARE @DescriptionEn_V					VARCHAR(250)
	DECLARE @DescriptionEn_L				NVARCHAR(250)		DECLARE @DescriptionAr_L					NVARCHAR(250)

	DECLARE @ReferenceTableName				VARCHAR(100)		DECLARE @ReferenceTableRecordID				INT
	DECLARE @IntermediateLedgerAccountID	INT
	DECLARE @SalesReturnTransID				INT					DECLARE @RetailReturnInvoiceTransID			INT
	DECLARE	@TaxAmount_ReturnInvoice		DECIMAL(18, 6)		DECLARE	@TaxAmount_RetailReturnInvoice		DECIMAL(18, 6)

	DECLARE @Note							VARCHAR(500)		DECLARE @TransCount							INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@ReturnInvoiceCode			= Code						,
			@ReturnID					= ID							, @RetailSalesInvoiceID		= RetailSalesInvoiceID		,
			@ReturnInvoiceStatusID		= ReturnInvoiceStatusID			, @SalesInvoiceID			= SalesInvoiceID			, 
			@DescriptionEn				= DescriptionEn					, @DescriptionAr			= DescriptionAr				,
			@CustID						= CustID						, @VoucherDate				= ReturnDate				,
			@ReturnSite					= SiteID						, @ReturnStore				= StoreID					,
			@PaymentMethodTypeID		= PaymentMethodTypeID			, @PaymentAccountTypeID		= PaymentAccountTypeID		,
			@PaymentAccountCode			= PaymentAccountCode			, @PaymentAccountID			= PaymentAccountID			,
			@PaymentMethodID			= PaymentMethodID				, @CouponID					= CouponID					,
			@MainCurrencyID				= MainCurrencyID				, @ReturnedAmount			= ISNULL(ReturnedAmount,0)	,
			@MainCurrencyReturnedAmount = MainCurrencyReturnedAmount	, @ExchangeRate				= ExchangeRate				,
			@CurrencyID					= CurrencyID
		FROM RetailReturnInvoice 
	WHERE ID = @ID

	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT	@CustNameAr				= DescriptionAr			, 
			@CustNameEn				= DescriptionEn			,
			@CustPostingProfileID	= CustPostingProfileID	,
			@PaymentTermID			= PaymentTermID		
		FROM CustTable
	WHERE ID = @CustID

	SELECT	@CouponStatusID		= CouponStatusID	,
			@Barcoud			= Barcode			,
			@ExpireDate			= ExpiryDate		,
			@UsedAmount			= UsedAmount		,
			@RemainingAmount	= RemainingAmount	,
			@SiteID				= SiteID			,
			@PriceAmount		= CouponPriceAmount	,
			@CouponCurrencyID	= CurrencyID		,
			@CouponChargeAmount	= ChargeAmount		,
			@StoreID			= StoreID			,
			@CouponUserID		= UserID
		FROM SalesCoupons
	WHERE ID = @CouponID

	SELECT  @CouponID	= CouponID ,
			@ExpireDate	= ExpiryDate
		FROM RetailReturnInvoice
	WHERE ID = @ID
	
	SELECT @LoyaltyPointsPerCurrency = LoyaltyPointsPerCurrency
		FROM RetailParameter
	WHERE ID = 1

	IF @ReturnInvoiceStatusID = 'Requested' 
	BEGIN
		
		--SET @TransCount = 0

		--SELECT @TransCount = COUNT(ID)
		--	FROM RetailReturnInvoiceTrans
		--WHERE RetailReturnInvoiceID = @ID
		--  AND ISNULL(Returned,0)	= 0

		--IF ISNULL(@TransCount , 0 ) = 0
		--BEGIN
			
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'There is no records in Retail Return Invoice Trans'
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = 'There is no records in Retail Return Invoice Trans'

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN

		--END

		DELETE FROM RetailReturnInvoiceTrans
			WHERE RetailReturnInvoiceID	= @ID
			  AND (ISNULL(Returned,0)	= 0 
				OR ISNULL(Qty,0)		<= 0 )
		
		IF @PaymentMethodID IS NULL
		BEGIN

			SET @ErrorMessage =  'Payment Method is empty'
			
			IF @LanguageID = 2
				SET @ErrorMessage =  'طريقة الدفع فارغه '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @PaymentMethodTypeID IS NOT NULL 
		BEGIN
			
			IF @PaymentAccountTypeID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Payment Account Type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب الدفع غير معرف'
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @PaymentAccountCode IS NULL
			BEGIN

				SET @ErrorMessage = 'Payment Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدفع غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @PaymentAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Payment Account is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم حساب الدفع غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @PaymentMethodTypeID = 'Cash'
			BEGIN
				
				IF @PaymentAccountTypeID <> 'Cashier'
				BEGIN

					SET @ErrorMessage =  ' When Method Type is Cash the Payment Account Type must be Cashier'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'عندما يكون نوع الدفع نقدي يجب ان يكون نوع حساب الدفع هو الصندوق'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SELECT @CashierStatusID	= StatusID
					FROM Cashiers
				WHERE ID = @PaymentAccountID

				IF ISNULL(@CashierStatusID , '-') <> 'Active'
				BEGIN

					SET @ErrorMessage = 'Cashier must be Active'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			
			ELSE IF @PaymentMethodTypeID = 'Bank Transfeer'
			BEGIN
					
				IF @PaymentAccountTypeID <> 'Bank'
				BEGIN
					
					SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer the Payment Account Type must be Bank'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'عندما يكون نوع الدفع تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الدفع هو بنك'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @PaymentMethodTypeID = 'Coupon'
			BEGIN
				
				IF @PaymentAccountTypeID <> 'Ledger'
				BEGIN
					
					SET @ErrorMessage =  ' When Method Type is Coupon the Payment Account Type must be Ledger'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'عندما يكون نوع الدفع كوبون يجب ان يكون نوع حساب الدفع هو حسابات'
					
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

				IF @CouponStatusID <> 'Available'
				BEGIN
					
					SET @ErrorMessage =  'Coupon Is Not Available'
					
					IF @LanguageID = 2
						SET @ErrorMessage =  'Coupon Is Not Available '
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			
		ELSE
		BEGIN
					
			SET @ErrorMessage = 'Payment method is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
				
		END

	END
			
		IF @PaymentAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier'  ) 
		BEGIN
			
			SET @ErrorMessage = 'Payment Account Type must be Ledger, Bank, Cashier or Custody'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الدفع يجب ان يكون حسابات، بنك، كاشير او عهده'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@ReturnedAmount,0) = 0
		BEGIN
				
			SET @ErrorMessage = 'Returned Amount Is Zero'
				
			IF @LanguageID = 2
				SET @ErrorMessage = 'Returned Amount Is Zero'
			
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		BEGIN
			
			SELECT @JournalNameID = SalesInvoiceJN					
				FROM SalesParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID				= @ReturnInvoiceCode
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note					= ''
			
			SET @ReferenceDocument		= NULL			SET @ReferenceDate			= NULL

			SET @CreatedUser			= @UserID		SET @CreatedDate			= GETDATE()

			SET @DescriptionAr_V		= ' قيد مردودات مبيعات للعميل ' + @CustNameAr +
											+  ' بتاريخ ' + CONVERT( VARCHAR(50) , @VoucherDate) 
											+ ' - ' + ISNULL(@DescriptionAr , ' ')

			SET @DescriptionEn_V		= 'Returned Sales Invoices Journal For Customer ' + @CustNameEn +
											+ ' In ' + CONVERT( VARCHAR(50) , @VoucherDate) 
											+ ' - ' + ISNULL(@DescriptionEn , ' ')
		
			SET @ReferenceTableName		= 'RetailReturnInvoiceTrans'
			SET @ReferenceTableRecordID	= @ID
			
			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
													@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
													@DescriptionAr_V	, @DescriptionEn_V			, @CurrencyID	,
													@ReferenceDocument	, @ReferenceDate			, 
													@ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser		, @CreatedDate				,
													@CompanyID			, @UserID					, @LanguageID	,
													@Note				, @ErrorMessage OUTPUT

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		IF @CustPostingProfileID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Customer Posting Profile IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'ملف ترحيل العميل غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --START
		BEGIN

			SET @DescriptionAr =  'قيد مدفوعات عملاء للعميل ' + @CustNameAr +
									' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
				
			SET @DescriptionEn =  'Automatic Customer Payment For Customer ' + @CustNameEn +
									' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
				
		-- Customer
			BEGIN
					
				EXECUTE AccountJournalTrans_CreateAutomatic  
								0						, @ID_Journal			, @VoucherID				, 'Customer'	,
								@CustID					, @ReturnedAmount		, 0							,
								@ReturnedAmount			, 0						, @CurrencyID				, @ExchangeRate	,
								@CustPostingProfileID	, @PaymentTermID		, NULL						,
								@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
								NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
								NULL					, @CompanyID			, @UserID					, @LanguageID	, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				SET @NumberOfDays = 0

				SELECT @NumberOfDays = ISNULL(NumberOfDays , 0 ) 
					FROM CashPaymentTerms
				WHERE ID = @PaymentTermID
			
				SET @CustCustInvoiceDueDate = DATEADD(DAY,ISNULL(@NumberOfDays , 0 ), @VoucherDate )

				EXECUTE AccountJournalTransDetails_CreateAutomatic	1								, @ID_Journal				,				
																	@ReturnedAmount					, 0							,
																	@ReturnedAmount					, 0							,
																	@CurrencyID						, 1							,
																	@ID_Journal_Trans				, 							
																	@ReferenceTableName				, @ReferenceTableRecordID	,
																	'Journal Trans'					, @ID_Journal_Trans			,
																	NULL							,
																	0								, ''						,
																	0								, NULL						,
																	@CustCustInvoiceDueDate			,
																	0								, @CompanyID				,
																	@UserID							, @LanguageID
																				
				EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal			, @VoucherID				, @PaymentAccountTypeID		,
															@PaymentAccountID				, 0						, @ReturnedAmount			,
															0								, @ReturnedAmount		, @CurrencyID				, @ExchangeRate				,
															NULL							, NULL					, NULL						,
															@DescriptionAr					, @DescriptionEn		, NULL						, NULL						,
															NULL							, @ReferenceTableName	, @ReferenceTableRecordID	, ''						,
															NULL							, @CompanyID			, @UserID					, @LanguageID				,	 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				SET @DescriptionEn_L	= ' Retermed Invoice , Price: ' +  CONVERT( VARCHAR(50) , @ReturnedAmount) 
																+' - In ' + CONVERT( VARCHAR(50) , @VoucherDate)
				SET @DescriptionAr_L	= ' بسعر , مردودات كوبون : ' + CONVERT( VARCHAR(50) , @ReturnedAmount) 
												+ ' بتاريخ - ' + CONVERT( VARCHAR(50) , @VoucherDate)

				EXECUTE SalesCouponLogs_CreateAutomatic	@CouponID			, @CouponStatusID			, 
														@VoucherDate		, @ExpireDate				,
														@DescriptionEn_L	, @DescriptionAr_L			, 
														@PriceAmount		, @UsedAmount				,
														@ReturnedAmount		, @CouponCurrencyID			,
														@SiteID				, @StoreID					,
														@CouponChargeAmount	,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														NULL				, @CouponUserID				,
														NULL				, NULL						,
														@CompanyID			, @UserID					,
														@LanguageID			, @ErrorMessage	OUTPUT

			END

		END
		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --END
		
		DECLARE RetailReturnInvoiceTrans CURSOR FOR 
			SELECT RetailSalesInvoiceTransID , Qty , ProductID
				FROM RetailReturnInvoiceTrans  
					WHERE RetailReturnInvoiceID	= @ID
					  AND ISNULL(Returned,0)	= 1

		OPEN RetailReturnInvoiceTrans 

		FETCH NEXT FROM RetailReturnInvoiceTrans INTO @RetailInvoiceTransID , @Qty , @ProductID

		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			UPDATE RetailSalesInvoiceTrans
				SET ReturnQty	= ISNULL(ReturnQty	, 0) + @Qty	,
					ReturnedQty	= ISNULL(ReturnedQty, 0) + @Qty
			WHERE ID = @RetailInvoiceTransID

			FETCH NEXT FROM RetailReturnInvoiceTrans INTO @RetailInvoiceTransID , @Qty , @ProductID

		END

		CLOSE RetailReturnInvoiceTrans 
		DEALLOCATE RetailReturnInvoiceTrans

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
												@CompanyID	, @UserID		, @LanguageID

		UPDATE SalesCoupons
			SET RemainingAmount	= @ReturnedAmount	,
				CouponStatusID	= 'Sold'			,
				ExpiryDate		= @ExpireDate
		WHERE ID = @CouponID

		--#### Loyalty points should Decrease according to the Returned amount and loyalty point per currency###
		SET @LoyalityPoint = @ReturnedAmount * ISNULL(@LoyaltyPointsPerCurrency , 0)
		UPDATE SalesLoyaltyCards
			SET TotalPoints		= TotalPoints	  - @LoyalityPoint ,
				RemainingPoints	= RemainingPoints - @LoyalityPoint
		WHERE CustID = @CustID
			AND CardStatusID = 'Active'

		UPDATE RetailReturnInvoice
			SET LedgerVoucherID			= @VoucherID		,
				ReturnInvoiceStatusID	= 'Returned'		,
				PostedDate				= GETDATE()			,
				PostedUser				= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE RetailReturnInvoice_FirstApprove
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailReturnInvoice_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@ReturnInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)								
	DECLARE @Qty							DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@Amount							DECIMAL(18,6)		DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		DECLARE	@ReturnedAmount						DECIMAL(18,6)							
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@Code						= Code						,
			@ReturnInvoiceStatusID		= ReturnInvoiceStatusID		,	@SalesInvoiceID				= SalesInvoiceID			, 
			@DescriptionEn				= DescriptionEn				,	@DescriptionAr				= DescriptionAr				,
			@CustID						= CustID					,	@SalesReturnDate			= ReturnDate				,
			@ReturnSite					= SiteID					,	@ReturnStore				= StoreID					
		FROM RetailReturnInvoice 
	WHERE ID = @ID

	IF @ReturnInvoiceStatusID	 = 'Fetched' 
	BEGIN

		UPDATE RetailReturnInvoice
			SET	ReturnInvoiceStatusID	= 'Requested'			
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = ' Status Must Be Fetched' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مجلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END


-- SQL_STORED_PROCEDURE RetailReturnInvoice_PostAutomatic
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailReturnInvoice_PostAutomatic]
	@MenuID			INT			, @ID			INT					, 
	@SalesReturnID	INT OUTPUT	, @VoucherID	VARCHAR(50) OUTPUT	,
	@CompanyID		INT			, @UserID		INT					, 
	@LanguageID		INT			
	
AS
BEGIN

	DECLARE @RetailSalesInvoiceID		INT						DECLARE @CustID						INT
	DECLARE @DescriptionEn				VARCHAR(250)			DECLARE @DescriptionAr				VARCHAR(250)
	DECLARE @PaymentTermID				INT						DECLARE	@SalesReturnDate			DATE

	DECLARE @CustCode					VARCHAR(50)
	DECLARE	@CustNameAr					VARCHAR(250)			DECLARE	@CustNameEn					VARCHAR(250)		
	DECLARE	@CustPostingProfileID		INT						DECLARE @ReturnSalesInvoiceID		INT			
	DECLARE	@PaymentMethodID			INT						DECLARE @ReturnDate					DATE
	DECLARE @ReturnSalesInvoiceCode		VARCHAR(50)

	DECLARE	@SiteID						INT						DECLARE	@StoreID					INT
	DECLARE	@CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID				VARCHAR(4)			
	DECLARE @ExchangeRate				DECIMAL(18,6)			DECLARE	@TaxExEmptionNumber			VARCHAR(50)
	DECLARE	@CashierID					INT						DECLARE @ProductID					INT		
	DECLARE @SalesReturnCode			VARCHAR(50)
	DECLARE	@ReturnInvoiceStatusID		VARCHAR(50)				DECLARE @SalesInvoiceID				INT		
	DECLARE @SalesReturnSeqID			INT						DECLARE @NetTotalAfterPenalty		DECIMAL(18,6)								
	DECLARE	@Amount						DECIMAL(18,6)			DECLARE @Qty						DECIMAL(18,6)			
	DECLARE @ReturnSite					INT						DECLARE @ReturnStore				INT
	DECLARE	@CashierCode				VARCHAR(50)	

	DECLARE	@ReturnedAmount				DECIMAL(18,6)
	
	DECLARE @PaymentMethodTypeID		VARCHAR(50)				DECLARE @DescriptionAr_Payment		VARCHAR(250)
	DECLARE @PaymentAccountTypeID		VARCHAR(50)				DECLARE @PaymentAccountCode			VARCHAR(50)
	DECLARE @DescriptionEn_Payment		VARCHAR(250)			

	DECLARE	@PaymentAccountID			INT
	DECLARE	@CheckNumber				INT						DECLARE	@CheckDate					DATE
	DECLARE	@Note						VARCHAR(250)			
	
	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@ReturnSalesInvoiceID		= ID						, @CompanyID			= CompanyID					,
			@ReturnSalesInvoiceCode		= Code						,
			@StoreID					= StoreID					, @SiteID				= SiteID					,
			@RetailSalesInvoiceID		= RetailSalesInvoiceID		, @ReturnDate			= ReturnDate				,
			@ReturnInvoiceStatusID		= ReturnInvoiceStatusID		, @SalesInvoiceID		= SalesInvoiceID			, 
			@DescriptionEn				= DescriptionEn				, @DescriptionAr		= DescriptionAr				,
			@CustID						= CustID					, @SalesReturnDate		= ReturnDate				,
			@ReturnSite					= SiteID					, @ReturnStore			= StoreID					,
			@ReturnedAmount				= ISNULL(ReturnedAmount, 0)	,
			@CurrencyID					= CurrencyID				, @MainCurrencyID		= MainCurrencyID			,
			@ExchangeRate				= ExchangeRate				, @CashierID			= CashierID					,
			@PaymentMethodID			= PaymentMethodID			
		FROM RetailReturnInvoice
	WHERE ID = @ID

	SELECT @CashierCode = Code
		FROM Cashiers
	WHERE ID = @CashierID

	IF @SalesInvoiceID IS NULL
	BEGIN

		SET @ErrorMessage = 'Sales Invoice is null'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'فاتورة المبيعات غير معرفة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	BEGIN 

		SELECT @SalesReturnSeqID = SalesReturnSeqID 
			FROM SalesParameter
		WHERE ID = 1

		IF 	@SalesReturnSeqID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Sales Return Order ID Sequence Is Not Defined In Sales Parameter'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تسلسل رقم إرتجاع طلب المبيعات غير معرف فى متغيرات المبيعات' 
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END

		EXECUTE SysSequences_GenerateSequence 	@SalesReturnSeqID			, 
												@CompanyID					, @ReturnDate			, 
												@SalesReturnCode OUTPUT		, @ErrorMessage OUTPUT	, 1
		
		IF @ErrorMessage <> 'OK' 
		BEGIN

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END
		
		SET @CustPostingProfileID	= NULL
		SET @TaxExEmptionNumber		= NULL
		SET @CurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @PaymentMethodID		= NULL

		SELECT	@CustCode				= Code					,
				@CustNameAr				= DescriptionAr			,
				@CustNameEn				= DescriptionEn			,
				@PaymentTermID			= PaymentTermID			,
				@CustPostingProfileID	= CustPostingProfileID
			FROM CustTable
		WHERE ID = @CustID

		SET @DescriptionEn = 'Automatic Direct Returned Invoices For Customer ' + @CustNameEn 

		SET @DescriptionAr = ' فاتورة مردودات آلي للعميل :' + @CustNameAr 
		
		SET @SalesReturnID	= NULL 

		INSERT INTO SalesReturns
            (	CompanyID					, Code								, SalesReturnDate				, SalesReturnStatusID			,
				AccountTypeID				, AccountCode						, AccountID						, 
				DescriptionEn				, DescriptionAr						, CustPostingProfileID			,
				PaymentTermID				, SalesDeliveryID					, SalesInvoiceID				, SiteID						, 
				StoreID						, SalesDivisionID					, NetTotalBeforeDiscount		, DiscountTotal					,
				NetTotalAfterDiscount		, TotalTax							, NetTotalAfterTax				, PenaltyAmount					,
				AdjustedPenality			, NetTotalAfterPenality				, CurrencyID					, ExchangeRate					, 
				MainCurrencyID				, MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax	, PaymentAmount					,
				MainCurrencyPaymentAmount	, PaymentMethodID					, PaymentMethodTypeID			, PaymentAccountTypeID			,
				PaymentAccountCode			, PaymentAccountID					, BeneficiaryName				, BankChequeLedgerAccountID		, 
				BankChequeID				, BankChequeDate					, SalesManID					, CashierID						,
				CashBookID					, ReturnReasonID					, ReturnReasonNotes				, AutomaticInvoice				,	 
				RetailSalesReturn			, LedgerVoucherID					, CreatedUser					, CreatedDate					, 
				PostedUser					, PostedDate						, RetailReturnInvoiceID			, Note							)

		VALUES  
			(	@CompanyID					, @SalesReturnCode					, @ReturnDate					, 'Fetched'						,
				'Customer'					, @CustCode							, @CustID						, 
				@DescriptionEn				, @DescriptionAr					, @CustPostingProfileID			,
				@PaymentTermID				, NULL								, @SalesInvoiceID				, @SiteID						, 
				@StoreID					, NULL								, 0								, 0								, 
				0							, 0									, 0								, NULL							,
				NULL						, 0									, @CurrencyID					, @ExchangeRate					,
				@MainCurrencyID				, NULL								, NULL							, 0								,
				NULL						, NULL								, NULL							, NULL							,
				NULL						, NULL								, NULL							, NULL							, 
				NULL						, NULL								, NULL							, @CashierID					,
				NULL						, 2									, NULL							, 0								,
				1							, NULL								, @UserID						, GETDATE()						,
				NULL						, NULL								, @ID							, ' '							)

		SET @SalesReturnID = SCOPE_IDENTITY()

		INSERT INTO SalesReturnTrans
            (	CompanyID					, DescriptionEn						, DescriptionAr					, SalesReturnID					, SalesOrderID							,
				SalesOrderTransID			, SalesDeliveryID					, SalesDeliveryTransID			, SalesInvoiceID				, SalesInvoiceTransID					, 
				ProductID					, InvDimensionID					, QtyOriginal					, AmountOriginal				, DiscountPerUnitOriginal				, 
				QtyReturned					, QtyRemaining						, Qty							, UOMID							, NetTotalBeforeDiscount				,
				PenaltyAmount				, DiscountTotal						, NetTotalAfterDiscount			, TaxAmount						, NetTotalAfterTax						, 
				CurrencyID					, ExchangeRate						, MainCurrencyID				, MainCurrencyAmount			, MainCurrencyNetTotalAfterDiscount		,
				MainCurrencyTaxAmount		, MainCurrencyNetTotalAfterTax		, MainCurrencyCostTotal			, MainCurrencyCostPerUnit		, MainUOMID								,
				MainUOMConversion			, MainUOMQty						, MainUOMAmount					, DelivaryAddress				, SiteID								,
				StoreID						, LocationID						, RackID						, ShelfID						, BinID									, 
				CountingTypeID				, CreatedJournal					, RetailReturnInvoiceID			, RetailReturnInvoiceTransID	, Note									)
		SELECT  @CompanyID					, RRIT.DescriptionEn				, RRIT.DescriptionAr			, @SalesReturnID				, NULL									,
				NULL						, NULL								, NULL							, RRIT.SalesInvoiceID			, RRIT.SalesInvoiceTransID				, 
				RRIT.ProductID				, NULL								, RRIT.QtyOriginal				, RRIT.AmountOriginal			, 0										,
				QtyReturned					, QtyRemaining						, RRIT.Qty						, RRIT.UOMID					, RRIT.NetTotalBeforeDiscount			,
				0							, RRIT.DiscountTotal				, RRIT.NetTotalAfterDiscount	, RRIT.TaxAmount				, RRIT.NetTotalAfterTax					,
				RRIT.CurrencyID				, RRIT.ExchangeRate					, RRIT.MainCurrencyID			, RRIT.MainCurrencyAmount		, RRIT.MainCurrencyNetTotalAfterDiscount,
				RRIT.MainCurrencyTaxAmount	, RRIT.MainCurrencyNetTotalAfterTax	, SIT.MainCurrencyCostTotal		, SIT.MainCurrencyCostPerUnit	, SIT.MainUOMID							,
				SIT.MainUOMConversion		, SIT.MainUOMQty					, SIT.MainUOMAmount				, NULL							, @SiteID								,
				@StoreID					, NULL								, NULL							, NULL							, NULL									,
				NULL						, NULL								, RRIT.RetailReturnInvoiceID	, RRIT.ID						, ''
			FROM RetailReturnInvoiceTrans RRIT
					LEFT JOIN SalesInvoiceTrans SIT ON RRIT.SalesInvoiceTransID = SIT.ID
		WHERE RetailReturnInvoiceID	= @ReturnSalesInvoiceID
		  AND ISNULL(Returned , 0)	= 1
		  AND ISNULL(RRIT.Qty , 0)	> 0
		
		EXECUTE SalesReturns_Create				NULL , @SalesReturnID , @CompanyID , @UserID , @LanguageID 

		EXECUTE SalesReturns_FirstApprove		NULL , @SalesReturnID , @CompanyID , @UserID , @LanguageID 

		EXECUTE SalesReturns_Validate			NULL , @SalesReturnID , @CompanyID , @UserID , @LanguageID 

		EXECUTE SalesReturns_FinalApprove		NULL , @SalesReturnID , @CompanyID , @UserID , @LanguageID 

	END

END



-- SQL_STORED_PROCEDURE RetailReturnInvoice_Reject
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailReturnInvoice_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@ReturnInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)								
	DECLARE @Qty							DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@Amount							DECIMAL(18,6)		DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		DECLARE	@ReturnedAmount						DECIMAL(18,6)							
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@Code						= Code						,
			@ReturnInvoiceStatusID		= ReturnInvoiceStatusID		,	@SalesInvoiceID				= SalesInvoiceID			, 
			@DescriptionEn				= DescriptionEn				,	@DescriptionAr				= DescriptionAr				,
			@CustID						= CustID					,	@SalesReturnDate			= ReturnDate				,
			@ReturnSite					= SiteID					,	@ReturnStore				= StoreID					
		FROM RetailReturnInvoice 
	WHERE ID = @ID

	IF @ReturnInvoiceStatusID IN ('Created','Requested', 'Fetched')
	BEGIN

		DELETE FROM RetailReturnInvoiceTrans
			WHERE RetailReturnInvoiceID = @ID

		UPDATE RetailReturnInvoice
			SET	ReturnInvoiceStatusID	= 'Rejected'	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()
		WHERE ID = @ID
			
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should  be created, requested or fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة، مطلوبة ا و جلب'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE RetailReturnInvoiceTrans_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailReturnInvoiceTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SalesReturnID					INT						DECLARE	@SalesOrderID					INT
	DECLARE @ProductID						INT
	DECLARE @CustGroupID					INT						DECLARE @CustID							INT
	DECLARE @QtyOriginal					DECIMAL(18,6)			DECLARE @AmountOriginal					DECIMAL(18,6)			
	DECLARE @DiscountPerUnitOriginal		DECIMAL(18,6)			DECLARE @QtyReturned					DECIMAL(18,6)
	DECLARE @QtyRemaining					DECIMAL(18,6)			DECLARE @Qty							DECIMAL(18,6)				
	DECLARE @UOMID							INT				
	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE	@DiscountTotal					DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE	@NetTotalAfterTax				DECIMAL(18,6)
	
	DECLARE	@MainUOMQty						DECIMAL(18,6)			DECLARE	@MainUOMID						INT
	DECLARE	@MainUOMAmount					DECIMAL(18,6)			DECLARE	@MainUOMConversion				DECIMAL(18,6)
	
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@ExchangeRate					DECIMAL(18,6)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @DelivaryAddress				VARCHAR(250)
	
	DECLARE @MainCurrencyCostPerUnit		DECIMAL(18,6)			DECLARE @MainCurrencyCostTotal			DECIMAL(18,6)
	
	DECLARE @SiteID							INT						DECLARE @StoreID						INT
	DECLARE @LocationID						INT						DECLARE @RackID							INT
	DECLARE @ShelfID						INT						DECLARE @BinID							INT

	DECLARE @ReturnDays						INT						DECLARE @PenaltyPercentage				INT
	DECLARE @PenaltyReturnDays				INT						DECLARE @Percentage						INT
	DECLARE @PenaltyAmount					DECIMAL(18,6)			DECLARE @SalesInvoiceID					INT
	DECLARE @SalesInvoiceDate				DATE
	DECLARE @SalesReturnDate				DATE					
	DECLARE @LprSalesReturn					BIT						DECLARE @RetailSalesReturn				BIT
	
	DECLARE	@SerialTempID					INT						DECLARE	@BatchTempID					INT

	DECLARE @SalesDivisionID				INT						DECLARE @OrgID							INT
	DECLARE	@DimensionID					INT	
	
	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@SalesReturnID		= RetailReturnInvoiceID		, 
			@QtyOriginal		= QtyOriginal				,
			@AmountOriginal		= AmountOriginal			, @DiscountPerUnitOriginal		= DiscountPerUnitOriginal	,
			@QtyReturned		= QtyReturned				, @QtyRemaining					= QtyRemaining				,
			@Qty				= Qty						,
			@MainUOMConversion	= MainUOMConversion			, @MainCurrencyCostPerUnit		= MainCurrencyCostPerUnit	,
			@CurrencyID			= CurrencyID				, @ExchangeRate					= ExchangeRate				,
			@MainCurrencyID		= MainCurrencyID
		FROM RetailReturnInvoiceTrans
	WHERE ID = @ID

	SELECT @SiteID		= SiteID	, 
			@StoreID	= StoreID
		FROM RetailReturnInvoice 
	WHERE ID = @SalesReturnID

	--SELECT	@RetailSalesReturn	= RetailSalesReturn	,
	--		@SalesDivisionID	= SalesDivisionID			
	--	FROM SalesReturns
	--WHERE ID = @SalesReturnID

	--SET @ErrorMessage = DBO.Inv_CheckStoreDimensions(@SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID )
	
	--IF @ErrorMessage <> 'OK'
	--BEGIN
	--	IF @LanguageID = 1
	--		SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(10) , @ProductID )
	--										+ ' - Line ' + CONVERT(VARCHAR(30) , @ID )
	--	ELSE IF @LanguageID = 2
	--		SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(10) , @ProductID )
	--										+ ' - الصف : ' + CONVERT(VARCHAR(30) , @ID )

	--	RAISERROR(@ErrorMessage , 18 , 1 )
	--	RETURN
	--END
	
	IF ISNULL(@QtyRemaining , -1 ) < 0
	BEGIN
		
		SET @ErrorMessage = ' Qty Remaining Is Less Than Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الكمية المنبقية أقل من صفر'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
	
	IF ISNULL(@Qty , 0 ) <= 0
	BEGIN

		SET	@Qty					= 0
		SET	@NetTotalBeforeDiscount	= 0
		SET	@DiscountTotal			= 0
		SET	@NetTotalAfterDiscount	= 0
		SET	@MainUOMQty				= 0
		SET	@MainCurrencyCostTotal	= 0

	END
	
	ELSE IF @Qty > 0
	BEGIN

		IF @Qty > @QtyRemaining
		BEGIN
			
			SET @ErrorMessage = ' Qty Must Be Less Than Or Equal To Qty Remaining '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الكمية يجب أن تكون أقل من الكمية المتبقة'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		SET	@NetTotalBeforeDiscount	= ( @Qty * @AmountOriginal )
		SET	@DiscountTotal			= ISNULL(@DiscountPerUnitOriginal , 0 ) * @Qty 
		SET	@NetTotalAfterDiscount	= @NetTotalBeforeDiscount - @DiscountTotal
		SET	@MainUOMQty				= @Qty * @MainUOMConversion
		SET	@MainCurrencyCostTotal	= @MainUOMQty * @MainCurrencyCostPerUnit

	END
	
	SET @NetTotalAfterTax				= @NetTotalAfterDiscount
	
	SET @DiscountTotal					= DBO.Currency_GetRoundedValue(@DiscountTotal, @CurrencyID, -1)
	
	SET @NetTotalBeforeDiscount			= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount, @CurrencyID, -1)
	
	SET @NetTotalAfterDiscount			= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

	SET @NetTotalAfterTax				= DBO.Currency_GetRoundedValue(@NetTotalAfterTax, @CurrencyID, -1)
	
	SET @MainUOMQty						= DBO.Currency_GetRoundedValue(@MainUOMQty, @MainCurrencyID, -1)
	SET @MainCurrencyCostTotal			= DBO.Currency_GetRoundedValue(@MainCurrencyCostTotal, @MainCurrencyID, -1)
	
	----End of Penalty Validation
	--IF ISNULL(@PenaltyPercentage , 0) > 0
	--BEGIN
	--	SET @PenaltyAmount	= (@NetTotalAfterDiscount/100) * @PenaltyPercentage
	--END
	--ELSE
	--BEGIN
	--	SET @PenaltyAmount = 0
	--END

	UPDATE RetailReturnInvoiceTrans
		SET Qty						= @Qty						,
			NetTotalBeforeDiscount	= @NetTotalBeforeDiscount	,
			DiscountTotal			= @DiscountTotal			,
			NetTotalAfterDiscount	= @NetTotalAfterDiscount	,
			NetTotalAfterTax		= @NetTotalAfterTax		--	,
			--MainUOMQty				= @MainUOMQty				,
			--MainCurrencyCostTotal	= @MainCurrencyCostTotal	,
			--PenaltyAmount			= @PenaltyAmount
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE RetailSalesDelivery_FinalApprove
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesDelivery_FinalApprove]
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@StatusID							VARCHAR(50)			DECLARE @RetailSalesInvoiceID						INT
	DECLARE @SalesInvoiceID						INT					DECLARE @CustID										INT
	DECLARE	@SalesInvoiceDate					DATE				DECLARE @PostedUser									INT					
	DECLARE @PostedDate							DATETIME	
	DECLARE @CashierID							INT					DECLARE @CashOnDelivery						BIT


	SELECT	@RetailSalesInvoiceID	= RetailSalesInvoiceID	, 
			@StatusID				= SalesDeliveryStatusID	,
			@CashierID				= CashierID				,
			@CashOnDelivery			= CashOnDelivery	
		FROM RetailSalesDelivery
	WHERE ID = @ID

	IF @StatusID = 'Created'
	BEGIN
			---------------------------------------------- Update The Delivery Status AND Posted User ----------------------------------------
		UPDATE RetailSalesDelivery
			SET	 SalesDeliveryStatusID	= 'Delivered'	,
				 PostedUser				= @UserID		,
				 PostedDate				= GETDATE()
		WHERE ID = @ID

			--------------------------------------------- Update The Retail Sales Invoice Status ---------------------------------------------
		UPDATE RetailSalesInvoices
			SET SalesInvoiceStatusID = 'Delivered'	
		WHERE ID = @RetailSalesInvoiceID

			-------------------------------------- Update Cashier if the invoice is cash on Delivery ------------------------------------------
		IF @CashOnDelivery = 1
		UPDATE RetailSalesInvoices
			SET	CashierID			 = @CashierID
		WHERE ID = @RetailSalesInvoiceID
	END
END



-- SQL_STORED_PROCEDURE RetailSalesInvoice_CreateEndDate

-- =============================================
-- Author:		<Sultan,Ayah,Name>
-- Create date: <Create Date,08-09-2020,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoice_CreateEndDate] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	-------------------------------------------INSERT Cash Book--------------------------------------------

				
	DECLARE @CashierID				INT							DECLARE @SiteID					INT
	DECLARE @StoreID				INT							DECLARE @PosID					INT
	DECLARE @Code					VARCHAR(50)					DECLARE @ErrorMessage 			VARCHAR(250)		
	DECLARE @CashBookID				INT		
	DECLARE @Date					DateTime
	DECLARE @OpeningAmount			DECIMAL(18,6)			DECLARE @ClosingAmount						DECIMAL(18,6)
	DECLARE @CashBookClosedDate		DATETIME
	DECLARE @TransactionAmount    DECIMAL(18,6)
    DECLARE @count INT
		;


	SET @Date		= GETDATE()
	SET @count		= 0 
	 
	SELECT  @count=count(ID) 
		FROM CashBooks 
	WHERE ID = @CashBookID 
	AND CloseDateTime = @Date 


	IF( @count = 0)
	BEGIN
		SELECT	@CashierID	=	CashierID	,	@SiteID		=	SiteID		,
				@StoreID	=	StoreID		,	@Code		=	Code		,
				@PosID		=	POSID
			FROM RetailSalesInvoices
		WHERE ID = @ID

		SET @CashBookID	= 0

		INSERT INTO CashBooks
			(	CompanyID		, Code				, CashBookStatusID			, CashierID			, 
				LedgerAccountID	, UserID			, SiteID					, StoreID			,
				POSID			, OpenDateTime		, OpeningNote				, OpenedBy			,
				CloseDateTime	, ClosingNote		, ClosedBy					, OpeningAmount		,
				TotalCash		, TotalPayment		, ClosingAmount				, LedgerVoucherID	, 
				AcceptValidation, AcceptanceNote	, NonPostedRetailTransaction
			)

		VALUES     
			 (
				@CompanyID		,@Code				,'Created'					,@CashierID			,
				NULL			,@UserID			,@SiteID					,@StoreID			,
				@PosID			,NULL				,NULL						,NULL				,
				@Date			,NULL				,NULL						,0					,
				0				,0					,0							,NULL				,
				NULL			,NULL				,1
			)

		SET @CashBookID	= SCOPE_IDENTITY();
		
		UPDATE RetailSalesInvoices
			SET CashBookID = @CashBookID
		WHERE CreatedUser = @UserID 
		AND CONVERT(DATE,SalesInvoiceDate) = CONVERT(DATE, @Date )

	-------------------------------------------INSERT Cash Book Trans--------------------------------------------
        SELECT @TransactionAmount= NetTotalAfterTax
         FROM RetailSalesInvoices 
       WHERE CashierID IN (SELECT CashierID FROM SalesDivisionPOS WHERE ID IN (SELECT PosID FROM RetailUserPOS WHERE UserID = @UserID))
      and CONVERT(DATE,SalesInvoiceDate) = CONVERT(DATE,GETDATE()) 
       AND SalesInvoiceStatusID IN ('Printed','Delivered','UnderDelivery')


         INSERT INTO CashBookTrans
					(	CompanyID					, CashierID				, CashBookID		, TransactionType		, 
						DescriptionEn				, PaymentType			, SystemAmount		, 
						ActualAmount				, DifferenceAmount		
					)
				VALUES
					(	@CompanyID					, @CashierID			, @CashBookID		, 'Retail Invoice '	,
						'Retail Invoice '			, 0						, @TransactionAmount, 
						@TransactionAmount			, 0																	)


		SELECT	@CashBookClosedDate	= CloseDateTime	
	     	FROM CashBooks
	    WHERE ID = @ID

--- Closing Balance
		SELECT @ClosingAmount =  SUM(Debit - Credit)
			FROM AccountJournalTrans A
			INNER JOIN AccountJournals B ON B.ID = A.AccountJournalID
		 WHERE CashBookID = @CashBookID
				--AND CONVERT(DATE,B.VoucherDate) >= convert(DATE,@CashBookOpenedDate)
 
		SET @ClosingAmount = ISNULL(@ClosingAmount , 0) + ISNULL( @OpeningAmount , 0)

 --- Opening Balance
	       SELECT @OpeningAmount = ISNULL( ClosingAmount , -1 )
		FROM CashBooks
	     WHERE CashierID						= @CashierID
	  AND CashBookStatusID				NOT IN ('Rejected')
	  AND CONVERT(DATE, CloseDateTime)	= CONVERT(DATE,@CashBookClosedDate)
	  AND ID							!= @ID



	   UPDATE CashBooks
		SET CashBookStatusID	= 'Verified'	,
			ClosingAmount		= @ClosingAmount,
			OpeningAmount		= @OpeningAmount			
			--CloseDateTime		= GetDate()		,
			--ClosedBy			= @UserID
		WHERE ID = @CashBookID

	END
END



-- SQL_STORED_PROCEDURE RetailSalesInvoice_CreateEndDay

-- =============================================
-- Author:		<Sultan,,Name>
-- Create date: <Create Date,02-09-2020,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoice_CreateEndDay] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	-------------------------------------------INSERT Cash Book--------------------------------------------

				
	DECLARE @CashierID				INT							DECLARE @SiteID					INT
	DECLARE @StoreID				INT							DECLARE @PosID					INT
	DECLARE @Code					VARCHAR(50)					DECLARE @ErrorMessage 			VARCHAR(250)		
	DECLARE @CashBookID				INT		
	DECLARE @Date					DateTime
	DECLARE @OpeningAmount			DECIMAL(18,6)				DECLARE @ClosingAmount						DECIMAL(18,6)
	DECLARE @CashBookClosedDate		DATETIME
	DECLARE @TransactionAmount		DECIMAL(18,6)
    DECLARE @count INT

	SELECT	@CashierID	=	CashierID	,	@SiteID		=	SiteID		,
			@StoreID	=	StoreID		,	@Code		=	Code		,
			@PosID		=	POSID
		FROM RetailSalesInvoices
	WHERE ID = @ID

	SET @Date		= GETDATE()

	--- check if already cash book is created for this cashier 
	SELECT @count= count(ID) 
		FROM CashBooks 
	WHERE  CashierID				= @CashierID  
	AND CONVERT(DATE,CloseDateTime)	= CONVERT(DATE,@Date ) 

	IF( @count = 0)
	BEGIN
		SET @CashBookID	= NULL
		INSERT INTO CashBooks
		(	CompanyID		, Code				, CashBookStatusID			, CashierID			, 
			LedgerAccountID	, UserID			, SiteID					, StoreID			,
			POSID			, OpenDateTime		, OpeningNote				, OpenedBy			,
			CloseDateTime	, ClosingNote		, ClosedBy					, OpeningAmount		,
			TotalCash		, TotalPayment		, ClosingAmount				, LedgerVoucherID	, 
			AcceptValidation, AcceptanceNote	, NonPostedRetailTransaction
		)

		VALUES     
		 (
			@CompanyID		,@Code				,'Created'					,@CashierID			,
			NULL			,@UserID			,@SiteID					,@StoreID			,
			@PosID			,NULL				,NULL						,NULL				,
			@Date			,NULL				,NULL						,0					,
			0				,0					,0							,NULL				,
			NULL			,NULL				,1
		)

		SET @CashBookID	= SCOPE_IDENTITY();
	

	-------------------------------------------INSERT Cash Book Trans--------------------------------------------


        SELECT @TransactionAmount= NetTotalAfterTax
         FROM RetailSalesInvoices 
       WHERE CashierID IN (SELECT CashierID FROM SalesDivisionPOS WHERE ID IN (SELECT PosID FROM RetailUserPOS WHERE UserID = @UserID))
      and CONVERT(DATE,SalesInvoiceDate) = CONVERT(DATE,GETDATE()) 
       --AND SalesInvoiceStatusID IN ('Printed','Delivered','UnderDelivery')







         INSERT INTO CashBookTrans
					(	CompanyID					, CashierID				, CashBookID		, TransactionType		, 
						DescriptionEn				, PaymentType			, SystemAmount		, 
						ActualAmount				, DifferenceAmount		
					)
				VALUES
					(	@CompanyID					, @CashierID			, @CashBookID		, 'Retail Invoice '	,
						'Retail Invoice '			, 0						, @TransactionAmount, 
						@TransactionAmount			, 0							
					)




			SELECT	@CashBookClosedDate	= CloseDateTime	
	       		FROM CashBooks
			WHERE ID = @ID




		---Closing Balance
		   SELECT @ClosingAmount =  SUM(Debit - Credit)
				FROM AccountJournalTrans A
					INNER JOIN AccountJournals B ON B.ID = A.AccountJournalID
		   WHERE CashBookID = @CashBookID
				--AND CONVERT(DATE,B.VoucherDate) >= convert(DATE,@CashBookOpenedDate)
 
		   SET @ClosingAmount = ISNULL(@ClosingAmount , 0) + ISNULL( @OpeningAmount , 0)



		-- Opening Balance
		SELECT @OpeningAmount = ISNULL( ClosingAmount , -1 )
			FROM CashBooks
		WHERE CashierID						= @CashierID
		AND CashBookStatusID				NOT IN ('Rejected')
		AND CONVERT(DATE, CloseDateTime)	= CONVERT(DATE,@CashBookClosedDate)
		AND ID							!= @ID



	   UPDATE CashBooks
		SET CashBookStatusID	= 'Verified'	,
			ClosingAmount		= @ClosingAmount,
			OpeningAmount		= @OpeningAmount			
			--CloseDateTime		= GetDate()		,
			--ClosedBy			= @UserID
		WHERE ID = @CashBookID
	
	END

END



-- SQL_STORED_PROCEDURE RetailSalesInvoice_CreateInsurance

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoice_CreateInsurance] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TransCount							INT

	SET @TransCount = 0
	
	SELECT @TransCount = COUNT(1)
			FROM RetailSalesInvoiceInsurance
			WHERE RetailSalesInvoiceID = @ID			

		IF ISNULL(@TransCount , 0 ) > 0
		Begin
			Return
		End

	INSERT INTO RetailSalesInvoiceInsurance
	( CompanyID					, RetailSalesInvoiceID				, InsuranceCustID				, InsuranceContractID			, InsuranceMemberNo				, 
	  InsuranceConfirmationNo	, CustomerPercentage				, CompanyPercentage				, MainCurrencyTotalCompanyAmount, MainCurrencyTotalCustomerAmount, 
	  TotalCompanyAmount		, TotalCustomerAmount )
	VALUES 
	( @CompanyID				, @ID								, NULL							, NULL							, NULL								, 
	  NULL						, NULL								, NULL							, NULL							, NULL								, 
	  NULL						, NULL )
	  

END



-- SQL_STORED_PROCEDURE RetailSalesInvoices_Clear
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoices_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@SalesInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)								
	DECLARE @Qty							DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@Amount							DECIMAL(18,6)		DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		DECLARE	@ReturnedAmount						DECIMAL(18,6)							
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@SalesInvoiceStatusID	= SalesInvoiceStatusID					
		FROM RetailSalesInvoices 
	WHERE ID = @ID

	IF @SalesInvoiceStatusID	 = 'Fetched' 
	BEGIN
		
		DELETE FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID = @ID

		UPDATE RetailSalesInvoices
			SET	SalesInvoiceStatusID	= 'Created'			
		WHERE ID = @ID
			
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مجلوبة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END




-- SQL_STORED_PROCEDURE RetailSalesInvoices_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesInvoices_Create]
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	 
AS
BEGIN

	DECLARE	@StatusID							VARCHAR(50)			DECLARE @RetailSalesInvoiceID						INT				
	DECLARE @CustID								INT					DECLARE	@SalesInvoiceDate							DATE				
	DECLARE @Code								VARCHAR(50)			DECLARE @RetailSalesInvoicSeq						INT

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@TaxGroupID									INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								DECIMAL(18,6)
	DECLARE	@Amount_Trans						DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount_Trans				DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount_Trans			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount_Trans	DECIMAL(18,6)		
	DECLARE	@TransID							INT					
	DECLARE @DeliveryDate						DATETIME			DECLARE @CashOnDelivery								BIT
	DECLARE	@Amount_Details						DECIMAL(18,6)		DECLARE @Qty_Details								DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT					DECLARE	@TotalAmount_Details						DECIMAL(18,6)

	DECLARE	@PromotionDiscount_Trans			DECIMAL(18,6)		DECLARE	@PromotionDiscountPercentage_Trans			DECIMAL(18,6)
	DECLARE	@TotalPromotion_Trans				DECIMAL(18,6)		DECLARE	@DiscountTotal_Trans						DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal								DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)		DECLARE	@DifferanceAmount							DECIMAL(18,6)			
	DECLARE	@TotalTax							DECIMAL(18,6)		DECLARE	@NetTotalAfterTax							DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)		DECLARE @VoucherID									VARCHAR(50)	
	DECLARE	@CashReceiptAmount					DECIMAL(18,6)		DECLARE	@CashReturnedAmount							DECIMAL(18,6)
	DECLARE	@TotalPayment						DECIMAL(18,6)		DECLARE	@ActualAmount								DECIMAL(18,6)
	DECLARE @ServiceCharge						BIT					DECLARE @ServiceChargesPercentage					DECIMAL(18,6)
	DECLARE @ServiceChargesAmount				DECIMAL(18,6)		DECLARE @ServiceChargesProductID					INT
	
	DECLARE	@TransProductID						INT					DECLARE	@TransProductTypeID							VARCHAR(50)	
	DECLARE @CreatedSource						VARCHAR(50)			DECLARE @RetailSalesInvoiceTransID					INT
	DECLARE @CounntSN							INT					DECLARE @CounntSNLines								INT
	DECLARE @SiteID								INT					DECLARE @StoreID									INT 
	DECLARE @ProductKitID						INT					DECLARE @MainUOMID_Kit								INT
	DECLARE @SubProductID						INT					DECLARE @QtyFactor_Kit								DECIMAL(18,6)
	DECLARE @UOMID_Kit							INT					DECLARE @Note										VARCHAR(500)
	DECLARE @MainUOMConversion_Kit				INT	
	DECLARE @KitDescriptionEn					VARCHAR(50)			DECLARE @KitDescriptionAr							VARCHAR(50)
	DECLARE @ProductQty							DECIMAL(18,6)		DECLARE @KitProductQty								DECIMAL(18,6)

	DECLARE	@ErrorMessage						VARCHAR(500)		DECLARE	@TransCount									INT

	SELECT	@RetailSalesInvoiceID	= ID							, 
			@StatusID				= SalesInvoiceStatusID			,
			@SalesInvoiceDate		= SalesInvoiceDate				, 	
			@CustID					= CustID						,
			@Code					= Code							,
			@ServiceCharge			= ISNULL(ServiceCharge,0)		,
			@CreatedSource			= ISNULL(CreatedSource , '' )	, 
			@SiteID					= SiteID						,
			@StoreID				= StoreID						
		FROM RetailSalesInvoices 
	WHERE ID = @ID

	SELECT @TaxGroupID = TaxGroupID
		FROM CustTable
	WHERE ID = @CustID

	IF @StatusID = 'Created'
	BEGIN
		--------------------------- CREATE SEQUENCE  ------------------------
		IF @Code = '****'
		BEGIN

			SELECT @RetailSalesInvoicSeq = SalesInvoiceSeqID
				FROM RetailParameter
			WHERE ID = 1

			IF ISNULL(@RetailSalesInvoicSeq, 0) = 0
			BEGIN
			
				SET @ErrorMessage = 'Sorry! Retail Sales Invoic Sequence is not defined in retail parameters'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'لطفاً! تسلسل رقم حركة فاتورة البيع غير معرف فى شاشة متغيرات نقاط البيع' 
			
				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence			@RetailSalesInvoicSeq	, 
															@CompanyID				, @SalesInvoiceDate		, 
															@Code	 OUTPUT			, @ErrorMessage OUTPUT	, 1 

			IF(@ErrorMessage <> 'OK') 
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			
			END

			UPDATE RetailSalesInvoices
				SET Code = @Code
			WHERE ID = @ID

		END

	END

		---------------- CREATE LOYALTY CARD IF NOT EXISIT  ------------------
	EXECUTE CustTable_LoyaltyCards NULL, @CustID, @CompanyID ,@UserID ,@LanguageID

	IF @StatusID = 'Created' OR (@StatusID = 'Printed' AND  @SalesInvoiceDate = CONVERT(DATE ,GETDATE()))
	BEGIN

		UPDATE RetailSalesInvoices
			SET TaxGroupID = @TaxGroupID
		WHERE ID = @RetailSalesInvoiceID

		------------------------- CHECK CURRENCY  ----------------------------
		BEGIN

			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID		= @MainCurrencyID

			IF @CurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' The currency is not defined '

				IF @LanguageID = 2
					SET @ErrorMessage = 'العملة غير معرفة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' The main currency is not defined ' 

				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير معرفة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @SalesInvoiceDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN

				SET @ErrorMessage = 'The exchange rate is not defined or equal zero '

				IF @LanguageID = 2
					SET @ErrorMessage = ' سعر صرف العملة فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		UPDATE RetailSalesInvoices
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate		
		WHERE ID = @RetailSalesInvoiceID

		UPDATE RetailSalesInvoiceTrans
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate		,
				CompanyID		= @CompanyID
		WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID

		----------------- Retail Sales Invoice Transactions  ------------------- 	
		BEGIN

			DECLARE	RetailSalesInvoiceTrans CURSOR FOR
				SELECT	RSIT.ID , ProductID , ProductKitID , Qty
					FROM RetailSalesInvoiceTrans	RSIT
						INNER JOIN InvProducts		InvP	ON InvP.ID = RSIT.ProductID
						WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
						  AND ProductTypeID			= 'Kit'

			OPEN RetailSalesInvoiceTrans
			FETCH NEXT FROM RetailSalesInvoiceTrans INTO @RetailSalesInvoiceTransID , @TransProductID , @ProductKitID , @ProductQty
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
				------------- CHECK IF THE PRODUCT TYPE IS  KIT -----------------
				IF @ProductKitID IS NULL
				BEGIN

					SELECT TOP 1 @ProductKitID = ID
						FROM InvProductKits
					WHERE ProductID		= @TransProductID
					  AND Active		= 1
					  AND DefaultKit	= 1

					IF @ProductKitID IS NULL
					BEGIN

						SET @ErrorMessage = 'Product Kit is empty for Product : ' + CONVERT(VARCHAR(10) , @TransProductID )
													+ ' - Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )

						IF @LanguageID = 2
							SET @ErrorMessage = ' مكون المنتج فارغ للمنتج : ' + CONVERT(VARCHAR(10) , @TransProductID )
													+ ' الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )

						RAISERROR( @ErrorMessage , 18 , 1 )
						RETURN

					END

				END

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM RetailSalesInvoiceTransKit
				WHERE RetailSalesInvoiceID		= @ID
				  AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID

				IF ISNULL(@TransCount , 0) = 0
				BEGIN

					DECLARE InvProductKits CURSOR FOR 
						SELECT	SubProductID	, Qty			, UOMID	, 
								DescriptionEn	, DescriptionAr , Note
							FROM InvProductKitDetails
								WHERE ProductID		= @TransProductID
								  AND ProductKitID	= @ProductKitID

					OPEN InvProductKits
					FETCH NEXT FROM InvProductKits INTO	@SubProductID		, @QtyFactor_Kit	, @UOMID_Kit	,
														@KitDescriptionEn	, @KitDescriptionAr	,  @Note

					WHILE @@FETCH_STATUS = 0 
					BEGIN

						SET @MainUOMID_Kit = DBO.InvProduct_GetMainUOM(@SubProductID)

						IF(@MainUOMID_Kit = @UOMID_Kit)
						BEGIN

							SET @MainUOMConversion_Kit	= 1
							
						END
							
						ELSE IF(@MainUOMID_Kit <> @UOMID_Kit)
						BEGIN
									
							SET @MainUOMConversion_Kit = 0

							SELECT @MainUOMConversion_Kit = Factor 
								FROM InvUOMConversion
							WHERE UOMIDFrom = @UOMID_Kit 
							  AND UOMIDTO	= @MainUOMID_Kit
		
							IF ISNULL(@MainUOMConversion_Kit , 0 ) = 0
							BEGIN
										
								SET @ErrorMessage = 'The Factor IS NULL Or Zero For Product : ' + CONVERT(VARCHAR(10) , @SubProductID )
															+ ' - Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )
								IF @LanguageID = 2
									SET @ErrorMessage = ' قيمة المُعامل غير موجودة أو تساوى الصفر للمنتج : ' + CONVERT(VARCHAR(10) , @SubProductID )
															+ ' الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )

								RAISERROR( @ErrorMessage , 18 , 1 )
								RETURN

							END

						END

						SET @KitProductQty = 0
						SET @KitProductQty = ISNULL(@ProductQty ,0) * ISNULL(@QtyFactor_Kit ,0)

						INSERT INTO RetailSalesInvoiceTransKit
							(	CompanyID					, DescriptionEn					, DescriptionAr					, 
								RetailSalesInvoiceID		, RetailSalesInvoiceTransID		, ProductKitID					,
								ProductID					, SubProductID					, QtyFactor						, 
								QtyEstimated				, Qty							, UOMID							,
								MainCurrencyCostPerUnit		, MainCurrencyCostTotal			, MainCurrencyCostTotal_Temp	, MainCurrencyCostPerUnit_Temp	,
								SiteID						, StoreID						, LocationID					, 
								RackID						, ShelfID						, BinID							,
								MainUOMID					, MainUOMConversion				, MainUOMQty					, 
								MainUOMAmount				, MainUOMReturnQty				, Note							)

						VALUES
							(	@CompanyID					, @KitDescriptionEn				, @KitDescriptionAr				, 
								@ID							, @RetailSalesInvoiceTransID	, @ProductKitID					,
								@TransProductID				, @SubProductID					, @QtyFactor_Kit				, 
								@KitProductQty				, @KitProductQty				, @UOMID_Kit					,
								0							, 0								, 0								, 0								,
								@SiteID						, @StoreID						, NULL							, 
								NULL						, NULL							, NULL							, 
								@MainUOMID_Kit				, @MainUOMConversion_Kit		, NULL							, 
								NULL						, 0								, @Note							)
							
						FETCH NEXT FROM InvProductKits INTO @SubProductID , @QtyFactor_Kit , @UOMID_Kit ,@KitDescriptionEn , @KitDescriptionAr,  @Note
			
					END 
			
					CLOSE InvProductKits 
					DEALLOCATE InvProductKits

					UPDATE RetailSalesInvoiceTrans
						SET ProductKitID = @ProductKitID
					WHERE ID = @RetailSalesInvoiceTransID

				END

				EXECUTE RetailSalesInvoiceTrans_Create NULL , @RetailSalesInvoiceTransID , @CompanyID , @UserID , @LanguageID

				FETCH NEXT FROM RetailSalesInvoiceTrans INTO @RetailSalesInvoiceTransID , @TransProductID , @ProductKitID , @ProductQty

			END

			CLOSE RetailSalesInvoiceTrans 
			DEALLOCATE RetailSalesInvoiceTrans

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID				= @ID
		  AND ISNULL(ServiceChargeProduct,0)	= 0

		IF	ISNULL(@ServiceCharge,0)	= 1
		AND ISNULL(@TransCount,0)		> 0
		BEGIN

			SET @TransCount				= 0
			SET @NetTotalAfterDiscount	= 0

			SELECT	@ServiceChargesPercentage	= ISNULL(ServiceChargesPercentage,0)	,
					@ServiceChargesProductID	= ServiceChargesProductID
				FROM RetailParameter
			WHERE ID = 1

			SELECT @NetTotalAfterDiscount = ISNULL(SUM(NetTotalAfterDiscount) , 0)	
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID				= @ID
			  AND ISNULL(ServiceChargeProduct, 0)	= 0

			SELECT @TransCount = COUNT(ID)
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID		= @ID
			  AND ISNULL(@ServiceCharge,0)	= 1
			  AND ProductID					= @ServiceChargesProductID

			SET @ServiceChargesAmount = @NetTotalAfterDiscount * @ServiceChargesPercentage / 100

			IF ISNULL(@TransCount,0) = 0
			BEGIN

				INSERT INTO RetailSalesInvoiceTrans
                    (	CompanyID						, RetailSalesInvoiceID			, PromotionID				, ServiceChargeProduct					, 
						ProductID						, DescriptionEn					, DescriptionAr				, Qty									, 
						UOMID							, Amount						, AdditionsTotalAmount		, NetTotalBeforeDiscount				, 
						DiscountPercentage				, DiscountPerUnit				, PromotionDiscount			, PromotionDiscountPercentage			, 
						TotalPromotion					, DiscountTotal					, NetTotalAfterDiscount		, TaxPercentage							, 
						TaxAmount						, NetTotalAfterTax				, MainCurrencyAmount		, MainCurrencyNetTotalAfterDiscount		, 
						MainCurrencyNetTotalAfterTax	, CurrencyID					, ExchangeRate				, MainCurrencyID						, 
						BatchID							, ReturnedQty					, ReturnQty					, PromotionReferenceID					, 
						PromotionNote					, Note							, SalesInvoiceID			, SalesInvoiceTransID					, 
						PostInvoiceID					, PostInvoiceTransID			)

				SELECT  @CompanyID						, @ID							, NULL						, 1										, 
						ID								, DescriptionEn					, DescriptionAr				, 1										, 
						UOMID							, @ServiceChargesAmount			, 0							, 0										, 
						0								, 0								, 0							, 0										, 
						0								, 0								, 0							, 0										, 
						0								, 0								, 0							, 0										, 
						0								, NULL							, 1							, NULL									, 
						NULL							, 0								, 0							, NULL									, 
						NULL							, NULL							, NULL						, NULL									, 
						NULL							, NULL
					FROM InvProducts
				WHERE ID = @ServiceChargesProductID

			END

			ELSE
			BEGIN

				UPDATE RetailSalesInvoiceTrans
					SET Amount = @ServiceChargesAmount
				WHERE RetailSalesInvoiceID	= @ID 
				  AND ProductID				= @ServiceChargesProductID

			END
			
		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID = @ID

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			DECLARE	RetailSalesInvoiceTrans CURSOR FOR
				SELECT	ID
					FROM RetailSalesInvoiceTrans
						WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID

			OPEN RetailSalesInvoiceTrans
			FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				EXECUTE RetailSalesInvoiceTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

				FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID

			END

			CLOSE RetailSalesInvoiceTrans 
			DEALLOCATE RetailSalesInvoiceTrans

		END

		--SET @PromotionDiscount_Trans	= 0
		--SET @DiscountTotal_Trans		= 0

		--SELECT	@PromotionDiscount_Trans	= ISNULL(SUM(TotalPromotion) , 0)	,
		--		@DiscountTotal_Trans		= ISNULL(SUM(DiscountTotal)	 , 0)
		--	FROM RetailSalesInvoiceTrans
		--WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID

		--IF @PromotionDiscount_Trans > 0
		--BEGIN

		--	UPDATE RetailSalesInvoices
		--		SET PromoDiscount	= @PromotionDiscount_Trans	,
		--			DiscountTotal	= DiscountTotal	+ ISNULL(@PromotionDiscount_Trans, 0)
		--	WHERE ID = @RetailSalesInvoiceID

		--END

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'RSI'		, @RetailSalesInvoiceID	, @TaxGroupID		,
														NULL		, NULL					, NULL				,
														NULL		, NULL					, NULL				,
														@CompanyID	, @UserID				, @LanguageID

		SELECT	@NetTotalBeforeDiscount		= ISNULL(SUM(NetTotalBeforeDiscount	) , 0)	,
				@NetTotalAfterDiscount		= ISNULL(SUM(NetTotalAfterDiscount	) , 0)	,
				@DiscountTotal				= ISNULL(SUM(DiscountTotal			) , 0)	,
				@TotalTax					= ISNULL(SUM(TaxAmount				) , 0)	,
				@NetTotalAfterTax			= ISNULL(SUM(NetTotalAfterTax		) , 0)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID = @ID

		SET @NetTotalBeforeDiscount			= DBO.Currency_GetRoundedValue( @NetTotalBeforeDiscount , @CurrencyID	, -1 )
		SET @NetTotalAfterDiscount			= DBO.Currency_GetRoundedValue( @NetTotalAfterDiscount  , @CurrencyID	, -1 )
		SET @DiscountTotal					= DBO.Currency_GetRoundedValue( @DiscountTotal			, @CurrencyID	, -1 )
		SET @TotalTax						= DBO.Currency_GetRoundedValue( @TotalTax				, @CurrencyID	, -1 )
		SET @NetTotalAfterTax				= DBO.Currency_GetRoundedValue( @NetTotalAfterTax		, @CurrencyID	, -1 )

		--########### Promotion Part #############
		--SET @TransCount = 0

		--SELECT	@TransCount	= COUNT(ID)
		--	FROM RetailSalesInvoicePromotions
		--WHERE SelectFlag = 1
		--  AND RetailSalesInvoiceID = @ID
		  --Disable  By Ali 
		--IF @TransCount = 0
		--BEGIN
		--	DELETE FROM RetailSalesInvoicePromotions
		--		WHERE RetailSalesInvoiceID = @ID
			
		--	EXECUTE SalesInvoicePromotions_Create			@RetailSalesInvoiceID	, @StatusID						, @SalesInvoiceDate				,
		--													'Retail'				, NULL							, @MainCurrencyNetTotalAfterTax	,
		--													@MenuID					, @CompanyID					, @UserID						, @LanguageID

		--	EXECUTE SalesInvoicePromotion_ApplyPromotions	@RetailSalesInvoiceID	, 'Retail'						, @StatusID						, @SalesInvoiceDate	,
		--													@CustID					,
		--													@SiteID					, @StoreID						, NULL							, NULL				,
		--													NULL					, NULL							,
		--													@MenuID					, @CompanyID					, @UserID						, @LanguageID	
		--END

		---########################################
		UPDATE RetailSalesInvoices
			SET NetTotalBeforeDiscount			= @NetTotalBeforeDiscount		,
				NetTotalAfterDiscount			= @NetTotalAfterDiscount		,
				DiscountTotal					= @DiscountTotal				,
				TotalTax						= @TotalTax						,
				NetTotalAfterTax				= @NetTotalAfterTax
		WHERE ID = @ID

		-- ### ### Insurance Calculate ### ### START

		SET  @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM RetailSalesInvoiceInsurance
		WHERE RetailSalesInvoiceID = @ID

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			EXECUTE SalesInvoicesDirect_InsuranceCalculate NULL , @ID , @CompanyID , @UserID , @LanguageID

		END

		-- ### ### Insurance Calculate ### ### END

		-- ######## Calculation of Returned and receipt amount ########
		SET @TransCount = 0
		
		SELECT  @TransCount =  Count(ID) 
			FROM RetailPayments 
		WHERE RetailSalesInvoiceID	= @ID
		  AND ReceiptMethodTypeID	= 'Cash'

		------ VALIDATION(1): If There is cash payment
		IF ISNULL(@TransCount,0) = 1
		BEGIN

			SET @TotalPayment		= ( SELECT SUM(Amount)
											FROM RetailPayments
										WHERE RetailSalesInvoiceID = @ID	)
										  --AND ReceiptMethodTypeID = 'Cash'	)

			SET @DifferanceAmount	= @TotalPayment - @NetTotalAfterTax

			IF  @DifferanceAmount   > 0
			BEGIN

				SET @CashReturnedAmount = @DifferanceAmount
				SET @CashReceiptAmount	= (SELECT Amount FROM RetailPayments WHERE RetailSalesInvoiceID = @ID AND ReceiptMethodTypeID = 'Cash')
				SET @ActualAmount		= @CashReceiptAmount - @CashReturnedAmount

				------ VALIDATION(1.1): If There is cash payment But returned amount is more than the Cash Amount that the customer paid to cashier
				IF @ActualAmount > 0
				BEGIN

					UPDATE RetailPayments
						SET Amount				= @ActualAmount			,
							CashReceiptAmount	= @CashReceiptAmount	,
							CashReturnedAmount	= @CashReturnedAmount
					WHERE RetailSalesInvoiceID = @ID 
					  AND ReceiptMethodTypeID = 'Cash'

				END

			END

		END

	END

	IF @CreatedSource <> 'TrioPlaza'
	BEGIN

		DECLARE	RetailSalesInvoiceTrans CURSOR FOR
			SELECT	ID , ProductID
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
			 
		OPEN RetailSalesInvoiceTrans
		FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID , @TransProductID
		
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			UPDATE RetailSalesInvoiceTransSerials
				SET RetailSalesInvoiceTransID = @TransID 
			WHERE RetailSalesInvoiceID = @ID
			--AND ProductID = @TransProductID
			AND RetailSalesInvoiceTransID	= @TransID
			
			UPDATE RetailSalesInvoiceTransBatches
				SET RetailSalesInvoiceTransID = @TransID 
			WHERE RetailSalesInvoiceID		= @ID
			--AND ProductID					= @TransProductID
			AND RetailSalesInvoiceTransID	= @TransID

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID , @TransProductID
		
		END
		
		CLOSE RetailSalesInvoiceTrans 
		DEALLOCATE RetailSalesInvoiceTrans
	
	END

	-- سوف يستخدم الكود لتعديل في المرتجع ان الكوبون مستخدم
	-- يجب اخذ بعين الاعتبار اذا استخدم ثم تم الغاء استخدامه يجب فك الاستخدام في المرتجع
	--SET @TransCount = 0

	--SELECT @TransCount = COUNT(ID) 
	--	FROM RetailPayments 
	--WHERE RetailSalesInvoiceID	= @ID
	--  AND ReceiptMethodTypeID			= 'Returned'
	--  AND ISNULL(Amount,0)		> 0

END


-- SQL_STORED_PROCEDURE RetailSalesInvoices_Create_OLD
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesInvoices_Create_OLD]
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@StatusID							VARCHAR(50)			DECLARE @RetailSalesInvoiceID						INT				
	DECLARE @CustID								INT					DECLARE	@SalesInvoiceDate							DATE				
	DECLARE @Code								VARCHAR(50)			DECLARE @RetailSalesInvoicSeq						INT

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@TaxGroupID									INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								DECIMAL(18,6)
	DECLARE	@Amount_Trans						DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount_Trans				DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount_Trans			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount_Trans	DECIMAL(18,6)		
	DECLARE	@TransID							INT					
	DECLARE @DeliveryDate						DATETIME			DECLARE @CashOnDelivery								BIT
	DECLARE	@Amount_Details						DECIMAL(18,6)		DECLARE @Qty_Details								DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT					DECLARE	@TotalAmount_Details						DECIMAL(18,6)

	DECLARE	@PromotionDiscount_Trans			DECIMAL(18,6)		DECLARE	@PromotionDiscountPercentage_Trans			DECIMAL(18,6)
	DECLARE	@TotalPromotion_Trans				DECIMAL(18,6)		DECLARE	@DiscountTotal_Trans						DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal								DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)		DECLARE	@DifferanceAmount							DECIMAL(18,6)			
	DECLARE	@TotalTax							DECIMAL(18,6)		DECLARE	@NetTotalAfterTax							DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)		DECLARE @VoucherID									VARCHAR(50)	
	DECLARE	@CashReceiptAmount					DECIMAL(18,6)		DECLARE	@CashReturnedAmount							DECIMAL(18,6)
	DECLARE	@TotalPayment						DECIMAL(18,6)		DECLARE	@ActualAmount								DECIMAL(18,6)
	DECLARE @ServiceCharge						BIT					DECLARE @ServiceChargesPercentage					DECIMAL(18,6)
	DECLARE @ServiceChargesAmount				DECIMAL(18,6)		DECLARE @ServiceChargesProductID					INT
	DECLARE	@ErrorMessage						VARCHAR(500)		DECLARE	@TransCount									INT
	DECLARE	@TransCountPaymentID				INT					DECLARE	@TransProductID								INT
	DECLARE @CountInsuranceTrans				INT					DECLARE	@TransProductTypeID							VARCHAR(50)	
	DECLARE @CreatedSource						VARCHAR(50)			DECLARE @RetailSalesInvoiceTransID					INT
	DECLARE @CounntSN							INT					DECLARE @CounntSNLines								INT
	DECLARE @SiteID								INT					DECLARE @StoreID									INT 
	DECLARE @ProductKitID						INT					DECLARE @MainUOMID_Kit								INT
	DECLARE @SubProductID						INT					DECLARE @QtyFactor_Kit								DECIMAL(18,6)
	DECLARE @UOMID_Kit							INT					DECLARE @Note										VARCHAR(500)
	DECLARE @MainUOMConversion_Kit				INT					DECLARE @ProductKitCount							INT	
	DECLARE @KitDescriptionEn					VARCHAR(50)			DECLARE @KitDescriptionAr							VARCHAR(50)
	DECLARE @KitProductCount					INT					DECLARE @ProductQty									DECIMAL(18,6)	
	DECLARE @KitProductQty						DECIMAL(18,6)		

	SELECT	@RetailSalesInvoiceID	= ID							, 
			@StatusID				= SalesInvoiceStatusID			,
			@SalesInvoiceDate		= SalesInvoiceDate				, 	
			@CustID					= CustID						,
			@Code					= Code							,
			@ServiceCharge			= ISNULL(ServiceCharge,0)		,
			@CreatedSource			= ISNULL(CreatedSource , '' )	, 
			@SiteID					= SiteID						,
			@StoreID				= StoreID						
		FROM RetailSalesInvoices 
	WHERE ID = @ID

	SELECT @TaxGroupID = TaxGroupID
		FROM CustTable
	WHERE ID = @CustID
						
	IF @StatusID = 'Created'
	BEGIN
		--------------------------- CREATE SEQUENCE  ------------------------
		IF @Code = '****'
		BEGIN
			SELECT @RetailSalesInvoicSeq = SalesInvoiceSeqID
				FROM RetailParameter
			WHERE ID = 1

			IF ISNULL(@RetailSalesInvoicSeq, 0) = 0
			BEGIN
			
					SET @ErrorMessage = 'Sorry! Retail Sales Invoic Sequence is not defined in retail parameters'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'لطفاً! تسلسل رقم حركة فاتورة البيع غير معرف فى شاشة متغيرات نقاط البيع' 
			
				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence			@RetailSalesInvoicSeq	, 
															@CompanyID				, @SalesInvoiceDate		, 
															@Code	 OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF(@ErrorMessage <> 'OK') 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END

			UPDATE RetailSalesInvoices
				SET Code = @Code
			WHERE ID = @ID
		END
	END

		---------------- CREATE LOYALTY CARD IF NOT EXISIT  ------------------
	EXEC CustTable_LoyaltyCards @MenuID, @CustID, @CompanyID ,@UserID ,@LanguageID

	IF @StatusID = 'Created' OR (@StatusID = 'Printed' AND  @SalesInvoiceDate = CONVERT(DATE ,GETDATE()))
	BEGIN
		
		UPDATE RetailSalesInvoices
			SET TaxGroupID = @TaxGroupID
		WHERE ID = @RetailSalesInvoiceID
		
		------------------------- CHECK CURRENCY  ----------------------------
		BEGIN
			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID		= @MainCurrencyID

			IF @CurrencyID IS NULL
			BEGIN

				IF @LanguageID = 1
				 SET @ErrorMessage = ' The currency is not defined ' 
				ELSE IF @LanguageID = 2
				 SET @ErrorMessage = 'العملة غير معرفة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyID IS NULL
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = ' The main currency is not defined ' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير معرفة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @SalesInvoiceDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = 'The exchange rate is not defined or equal zero '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' سعر صرف العملة فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		UPDATE RetailSalesInvoices
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate		
		WHERE ID = @RetailSalesInvoiceID

		UPDATE RetailSalesInvoiceTrans
			SET CurrencyID		= @CurrencyID		,
				MainCurrencyID	= @MainCurrencyID	,
				ExchangeRate	= @ExchangeRate		,
				CompanyID		= @CompanyID
		WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
		
		----------------- Retail Sales Invoice Transactions  ------------------- 	
		BEGIN
			DECLARE	RetailSalesInvoiceTrans CURSOR FOR
				SELECT	ID , ProductID , ProductKitID , Qty
					FROM RetailSalesInvoiceTrans
				WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
				 
			OPEN RetailSalesInvoiceTrans

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO @RetailSalesInvoiceTransID , @TransProductID , @ProductKitID , @ProductQty
			WHILE @@FETCH_STATUS = 0
			BEGIN
				------------- CHECK IF THE PRODUCT TYPE IS  KIT -----------------
				SELECT @TransProductTypeID = ProductTypeID 
					FROM InvProducts 
				WHERE ID = @TransProductID
				
				IF @TransProductTypeID = 'Kit'
					BEGIN
						
						IF @ProductKitID IS NULL
						BEGIN
							
							SELECT TOP 1 @ProductKitID = ID
								FROM InvProductKits
							WHERE ProductID		= @TransProductID
							  AND Active		= 1
							  AND DefaultKit	= 1
							
							IF @ProductKitID IS NULL
							BEGIN
								
								SET @ErrorMessage = 'Product Kit is empty for Product : ' + CONVERT(VARCHAR(10) , @TransProductID )
															+ ' - Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )
								IF @LanguageID = 2
									SET @ErrorMessage = ' مكون المنتج فارغ للمنتج : ' + CONVERT(VARCHAR(10) , @TransProductID )
															+ ' الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )

								RAISERROR( @ErrorMessage , 18 , 1 )
								RETURN

							END

						END
						SET @KitProductCount = 0

						SELECT  @KitProductCount = COUNT(ID)
							FROM  RetailSalesInvoiceTransKit
						WHERE RetailSalesInvoiceID = @ID
						AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID
						
						IF ISNULL(@KitProductCount , 0) = 0
						BEGIN
							DECLARE InvProductKits CURSOR FOR 
								SELECT SubProductID	, Qty	, UOMID	, DescriptionEn ,  DescriptionAr , Note
									FROM InvProductKitDetails
								WHERE ProductID		= @TransProductID
								  AND ProductKitID	= @ProductKitID
						
							OPEN InvProductKits

							FETCH NEXT FROM InvProductKits INTO @SubProductID , @QtyFactor_Kit , @UOMID_Kit ,@KitDescriptionEn , @KitDescriptionAr,  @Note

							WHILE @@FETCH_STATUS = 0 
							BEGIN

								SET @MainUOMID_Kit = DBO.InvProduct_GetMainUOM(@SubProductID)

								IF(@MainUOMID_Kit = @UOMID_Kit)
								BEGIN
									SET @MainUOMConversion_Kit	= 1
								END
								ELSE IF(@MainUOMID_Kit <> @UOMID_Kit)
								BEGIN
									
									SET @MainUOMConversion_Kit = 0

									SELECT @MainUOMConversion_Kit = Factor 
										FROM InvUOMConversion
									WHERE UOMIDFrom = @UOMID_Kit 
									  AND UOMIDTO	= @MainUOMID_Kit
		
									IF ISNULL(@MainUOMConversion_Kit , 0 ) = 0
									BEGIN
										
										SET @ErrorMessage = 'The Factor IS NULL Or Zero For Product : ' + CONVERT(VARCHAR(10) , @SubProductID )
																	+ ' - Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )
										IF @LanguageID = 2
											SET @ErrorMessage = ' قيمة المُعامل غير موجودة أو تساوى الصفر للمنتج : ' + CONVERT(VARCHAR(10) , @SubProductID )
																	+ ' الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID )

										RAISERROR( @ErrorMessage , 18 , 1 )
										RETURN

									END
								END

								SET @KitProductQty = 0
								SET @KitProductQty = ISNULL(@ProductQty ,0) * ISNULL(@QtyFactor_Kit ,0)

								INSERT INTO RetailSalesInvoiceTransKit
									(	CompanyID					, DescriptionEn					, DescriptionAr					, 
										RetailSalesInvoiceID		, RetailSalesInvoiceTransID		, ProductKitID					,
										ProductID					, SubProductID					, QtyFactor						, 
										QtyEstimated				, Qty							, UOMID							,
										MainCurrencyCostPerUnit		, MainCurrencyCostTotal			, MainCurrencyCostTotal_Temp	, MainCurrencyCostPerUnit_Temp	,
										SiteID						, StoreID						, LocationID					, 
										RackID						, ShelfID						, BinID							,
										MainUOMID					, MainUOMConversion				, MainUOMQty					, 
										MainUOMAmount				, MainUOMReturnQty				, Note							)
								VALUES
									(	@CompanyID					, @KitDescriptionEn				, @KitDescriptionAr				, 
										@ID							, @RetailSalesInvoiceTransID	, @ProductKitID					,
										@TransProductID				, @SubProductID					, @QtyFactor_Kit				, 
										@KitProductQty				, @KitProductQty				, @UOMID_Kit					,
										0							, 0								, 0								, 0								,
										@SiteID						, @StoreID						, NULL							, 
										NULL						, NULL							, NULL							, 
										@MainUOMID_Kit				, @MainUOMConversion_Kit		, NULL							, 
										NULL						, 0								, @Note							)
							
								FETCH NEXT FROM InvProductKits INTO @SubProductID , @QtyFactor_Kit , @UOMID_Kit ,@KitDescriptionEn , @KitDescriptionAr,  @Note
			
							END 
			
							CLOSE InvProductKits 
							DEALLOCATE InvProductKits

							UPDATE RetailSalesInvoiceTrans
								SET ProductKitID = @ProductKitID
							WHERE ID = @RetailSalesInvoiceTransID
						END
					END
			
				EXECUTE RetailSalesInvoiceTrans_Create @MenuID , @RetailSalesInvoiceTransID , @CompanyID , @UserID , @LanguageID

				FETCH NEXT FROM RetailSalesInvoiceTrans INTO @RetailSalesInvoiceTransID , @TransProductID , @ProductKitID , @ProductQty
			END
			CLOSE RetailSalesInvoiceTrans 
			DEALLOCATE RetailSalesInvoiceTrans
		END
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID				= @ID
			AND ISNULL(ServiceChargeProduct,0)	= 0

		IF ISNULL(@ServiceCharge,0) = 1 AND ISNULL(@TransCount,0) > 0 
		BEGIN

			SET @TransCount				= 0
			SET @NetTotalAfterDiscount	= 0

			SELECT @TransCount = COUNT(ID)
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID				= @ID
			  AND ISNULL(ServiceChargeProduct,0)	= 1

			SELECT	@ServiceChargesPercentage	= ISNULL(ServiceChargesPercentage,0)	,
					@ServiceChargesProductID	= ServiceChargesProductID
				FROM RetailParameter
			WHERE ID = 1

			SELECT @NetTotalAfterDiscount = ISNULL(SUM(NetTotalAfterDiscount) , 0)	
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID				= @ID
			  AND ISNULL(ServiceChargeProduct, 0)	= 0

			SET @ServiceChargesAmount = @NetTotalAfterDiscount * @ServiceChargesPercentage /100

			IF ISNULL(@TransCount,0) = 0
			BEGIN
				
				INSERT INTO RetailSalesInvoiceTrans
                    (	CompanyID						, RetailSalesInvoiceID			, PromotionID				, ServiceChargeProduct					, 
						ProductID						, DescriptionEn					, DescriptionAr				, Qty									, 
						UOMID							, Amount						, AdditionsTotalAmount		, NetTotalBeforeDiscount				, 
						DiscountPercentage				, DiscountPerUnit				, PromotionDiscount			, PromotionDiscountPercentage			, 
						TotalPromotion					, DiscountTotal					, NetTotalAfterDiscount		, TaxPercentage							, 
						TaxAmount						, NetTotalAfterTax				, MainCurrencyAmount		, MainCurrencyNetTotalAfterDiscount		, 
						MainCurrencyNetTotalAfterTax	, CurrencyID					, ExchangeRate				, MainCurrencyID						, 
						BatchID							, ReturnedQty					, ReturnQty					, PromotionReferenceID					, 
						PromotionNote					, Note							, SalesInvoiceID			, SalesInvoiceTransID					, 
						PostInvoiceID					, PostInvoiceTransID
					)
				SELECT  @CompanyID						, @ID							, NULL						, 1										, 
						ID								, DescriptionEn					, DescriptionAr				, 1										, 
						UOMID							, @ServiceChargesAmount			, 0							, 0										, 
						0								, 0								, 0							, 0										, 
						0								, 0								, 0							, 0										, 
						0								, 0								, 0							, 0										, 
						0								, NULL							, 1							, NULL									, 
						NULL							, 0								, 0							, NULL									, 
						NULL							, NULL							, NULL						, NULL									, 
						NULL							, NULL
					FROM InvProducts
				WHERE ID = @ServiceChargesProductID

				DECLARE	RetailSalesInvoiceTrans CURSOR FOR
					SELECT	ID
						FROM RetailSalesInvoiceTrans
					WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
				 
				OPEN RetailSalesInvoiceTrans

				FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID
				WHILE @@FETCH_STATUS = 0
				BEGIN
				
					EXECUTE RetailSalesInvoiceTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID

					FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID
				END
				CLOSE RetailSalesInvoiceTrans 
				DEALLOCATE RetailSalesInvoiceTrans

			END
			ELSE 
			BEGIN 
			
				UPDATE RetailSalesInvoiceTrans
					SET Amount = @ServiceChargesAmount
				WHERE RetailSalesInvoiceID	= @ID 
				  AND ProductID				= @ServiceChargesProductID

			END

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID			= @ID
		AND ISNULL(ServiceChargeProduct,0)	= 1

		IF ISNULL(@TransCount,0) > 0
		BEGIN
				
			DECLARE	RetailSalesInvoiceTrans CURSOR FOR
				SELECT	ID
					FROM RetailSalesInvoiceTrans
				WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
				 
			OPEN RetailSalesInvoiceTrans

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				EXECUTE RetailSalesInvoiceTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID

				FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID
			END
			CLOSE RetailSalesInvoiceTrans 
			DEALLOCATE RetailSalesInvoiceTrans

		END
		
		SET @PromotionDiscount_Trans = 0
		SET @DiscountTotal_Trans = 0

		SELECT	@PromotionDiscount_Trans	= ISNULL(SUM(TotalPromotion) , 0)	,
				@DiscountTotal_Trans		= ISNULL(SUM(DiscountTotal)	 , 0)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID

		IF @PromotionDiscount_Trans > 0
		BEGIN
			UPDATE RetailSalesInvoices
				SET PromoDiscount	= @PromotionDiscount_Trans	,
					DiscountTotal	= DiscountTotal	+ ISNULL(@PromotionDiscount_Trans, 0)
			WHERE ID = @RetailSalesInvoiceID
		END
		
		EXECUTE LedgerTaxTransactions_CreateAutomatic	'RSI'		, @RetailSalesInvoiceID	, @TaxGroupID		,
														NULL		, NULL					, NULL				,
														NULL		, NULL					, NULL				,
														@CompanyID	, @UserID				, @LanguageID		
		
		SELECT	@NetTotalBeforeDiscount			= ISNULL(SUM(NetTotalBeforeDiscount				) , 0)	,
				@NetTotalAfterDiscount			= ISNULL(SUM(NetTotalAfterDiscount				) , 0)	,
				@DiscountTotal					= ISNULL(SUM(DiscountTotal						) , 0)	,
				@TotalTax						= ISNULL(SUM(TaxAmount							) , 0)	,
				@NetTotalAfterTax				= ISNULL(SUM(NetTotalAfterTax					) , 0)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID = @ID
		
		SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue( @NetTotalBeforeDiscount , @CurrencyID	, -1 )
		SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue( @NetTotalAfterDiscount  , @CurrencyID	, -1 )
		SET @DiscountTotal						= DBO.Currency_GetRoundedValue( @DiscountTotal			, @CurrencyID	, -1 )
		SET @TotalTax							= DBO.Currency_GetRoundedValue( @TotalTax				, @CurrencyID	, -1 )
		SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue( @NetTotalAfterTax		, @CurrencyID	, -1 )
	
	
--########### Promotion Part #############
		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)
			FROM RetailSalesInvoicePromotions
		WHERE SelectFlag = 1
		  AND RetailSalesInvoiceID = @ID
		  --Disable  By Ali 
		--IF @TransCount = 0
		--BEGIN
		--	DELETE FROM RetailSalesInvoicePromotions
		--		WHERE RetailSalesInvoiceID = @ID
			
		--	EXECUTE SalesInvoicePromotions_Create			@RetailSalesInvoiceID	, @StatusID						, @SalesInvoiceDate				,
		--													'Retail'				, NULL							, @MainCurrencyNetTotalAfterTax	,
		--													@MenuID					, @CompanyID					, @UserID						, @LanguageID

		--	EXECUTE SalesInvoicePromotion_ApplyPromotions	@RetailSalesInvoiceID	, 'Retail'						, @StatusID						, @SalesInvoiceDate	,
		--													@CustID					,
		--													@SiteID					, @StoreID						, NULL							, NULL				,
		--													NULL					, NULL							,
		--													@MenuID					, @CompanyID					, @UserID						, @LanguageID	
		--END

		---########################################
		UPDATE RetailSalesInvoices
			SET NetTotalBeforeDiscount			= @NetTotalBeforeDiscount		,
				NetTotalAfterDiscount			= @NetTotalAfterDiscount		,
				DiscountTotal					= @DiscountTotal				,
				TotalTax						= @TotalTax						,
				NetTotalAfterTax				= @NetTotalAfterTax
		WHERE ID = @ID
	

	
		-- ### ### Insurance Calculate ### ### START
		SET  @CountInsuranceTrans = 0
		SELECT @CountInsuranceTrans = COUNT(ID)
			FROM RetailSalesInvoiceInsurance
		WHERE RetailSalesInvoiceID = @ID

		IF @CountInsuranceTrans > 0
		BEGIN
			EXECUTE SalesInvoicesDirect_InsuranceCalculate @MenuID , @ID , @CompanyID , @UserID , @LanguageID
		END
		-- ### ### Insurance Calculate ### ### END

	-- ######## Calculation of Returned and receipt amount ########
		SELECT  @TransCountPaymentID =  Count(ID) 
			FROM RetailPayments 
		WHERE RetailSalesInvoiceID = @ID
		--AND PaymentType = 'Cash'

		------ VALIDATION(1): If There is cash payment
		IF @TransCountPaymentID = 1
		BEGIN
			SET @TotalPayment		= ( SELECT SUM(Amount) 
											FROM RetailPayments 
										WHERE RetailSalesInvoiceID = @ID)

			SET @DifferanceAmount	= @TotalPayment - @NetTotalAfterTax
			IF  @DifferanceAmount   > 0
			BEGIN 
				SET @CashReturnedAmount = @DifferanceAmount
				SET @CashReceiptAmount = (SELECT Amount FROM RetailPayments WHERE RetailSalesInvoiceID = @ID)-- AND PaymentType = 'Cash')
				SET @ActualAmount = @CashReceiptAmount - @CashReturnedAmount

				------ VALIDATION(1.1): If There is cash payment But returned amount is more than the Cash Amount that the customer paid to cashier
				IF @ActualAmount > 0
				BEGIN
					UPDATE RetailPayments
						SET Amount				= @ActualAmount			,
							CashReceiptAmount	= @CashReceiptAmount	,
							CashReturnedAmount	= @CashReturnedAmount
					WHERE RetailSalesInvoiceID = @ID 
					--AND PaymentType = 'Cash'
				END 
			END
		END
	END

	IF @CreatedSource <> 'TrioPlaza'
	BEGIN
		DECLARE	RetailSalesInvoiceTrans CURSOR FOR
			SELECT	ID , ProductID
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
			 
		OPEN RetailSalesInvoiceTrans

		FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID , @TransProductID
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			UPDATE RetailSalesInvoiceTransSerials
				SET RetailSalesInvoiceTransID = @TransID 
			WHERE RetailSalesInvoiceID = @ID
			--AND ProductID = @TransProductID
			AND RetailSalesInvoiceTransID	= @TransID

			
			UPDATE RetailSalesInvoiceTransBatches
				SET RetailSalesInvoiceTransID = @TransID 
			WHERE RetailSalesInvoiceID		= @ID
			--AND ProductID					= @TransProductID
			AND RetailSalesInvoiceTransID	= @TransID

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID , @TransProductID
		END
		CLOSE RetailSalesInvoiceTrans 
		DEALLOCATE RetailSalesInvoiceTrans
	END
	-- سوف يستخدم الكود لتعديل في المرتجع ان الكوبون مستخدم
	-- يجب اخذ بعين الاعتبار اذا استخدم ثم تم الغاء استخدامه يجب فك الاستخدام في المرتجع
	--SET @TransCount = 0

	--SELECT @TransCount = COUNT(ID) 
	--	FROM RetailPayments 
	--WHERE RetailSalesInvoiceID	= @ID
	--  AND PaymentType			= 'Returned'
	--  AND ISNULL(Amount,0)		> 0

END


-- SQL_STORED_PROCEDURE RetailSalesInvoices_FirstApprove
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoices_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@SalesInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)								
	DECLARE @Qty							DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@Amount							DECIMAL(18,6)		DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		DECLARE	@ReturnedAmount						DECIMAL(18,6)							
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@SalesInvoiceStatusID	= SalesInvoiceStatusID					
		FROM RetailSalesInvoices 
	WHERE ID = @ID

	IF @SalesInvoiceStatusID IN ('Created','Applied')
	BEGIN
		
		
		UPDATE RetailSalesInvoices
			SET	SalesInvoiceStatusID	= 'Requested'			
		WHERE ID = @ID
			
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مجلوبة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END




-- SQL_STORED_PROCEDURE RetailSalesInvoices_GetProduct
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoices_GetProduct]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT , @FieldValue VARCHAR(MAX)
AS
BEGIN
	
	DECLARE @SalesInvoiceDate					DATE
	DECLARE @ProductID							INT	
	DECLARE @ProductCode						VARCHAR(50)				DECLARE @ProductBarCode						VARCHAR(50)
	DECLARE	@DescriptionEn						VARCHAR(250)			DECLARE	@DescriptionAr						VARCHAR(250)
	DECLARE @Qty								DECIMAL(18,6)			DECLARE @UOMID								INT		
	DECLARE	@AvailableQty						DECIMAL(18,6)			DECLARE @SalesPrice							DECIMAL(18,6)

	DECLARE	@CurrencyID							VARCHAR(4)				DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@ExchangeRate						DECIMAL(18,6)
	
	DECLARE @SiteID								INT						DECLARE @StoreID							INT
	
	DECLARE @TransCount							INT						DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@SalesInvoiceDate		= CONVERT(DATE , SalesInvoiceDate )		, @CurrencyID			= CurrencyID		, 
			@MainCurrencyID			= MainCurrencyID						, @ExchangeRate			= ExchangeRate		,
			@SiteID					= SiteID								, @StoreID				= StoreID
		FROM RetailSalesInvoices 
	WHERE ID = @ID
	
	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM InvProducts 
	WHERE Code = @FieldValue

	IF ISNULL(@TransCount , 0) = 1
	BEGIN
		
		SELECT	@ProductID		= ID				, 
				@ProductCode	= Code				, 
				@ProductBarCode	= BarCode			,
				@UOMID			= UOMID				,
				@DescriptionEn	= DescriptionEn		,
				@DescriptionAr	= DescriptionAr		
			FROM InvProducts 
		WHERE Code = @FieldValue

	END
	ELSE IF ISNULL(@TransCount , 0) = 0
	BEGIN
		
		SET @TransCount = 0

		SELECT	@TransCount = COUNT(ID)
			FROM InvProducts 
		WHERE BarCode = @FieldValue

		IF ISNULL(@TransCount , 0) = 1
		BEGIN

			SELECT	@ProductID		= ID				, 
					@ProductCode	= Code				, 
					@ProductBarCode	= BarCode			,
					@UOMID			= UOMID				,
					@DescriptionEn	= DescriptionEn		,
					@DescriptionAr	= DescriptionAr		
				FROM InvProducts 
			WHERE BarCode = @FieldValue
			
		END
		ELSE IF ISNULL(@TransCount , 0) = 0
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'This product Does Not Exist'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'المنتج ليس موجود'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END
		ELSE IF ISNULL(@TransCount , 0) > 1
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is more than one product for this barcode'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد أكثر من منتج لهذا الباركود'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END
	END
	ELSE IF ISNULL(@TransCount , 0) > 1
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'There is more than one product for this barcode'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد أكثر من منتج لهذا الباركود'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
	END

		--### ### AvailableQty
	SET @AvailableQty = 0

	SELECT @AvailableQty = DBO.InvProduct_GetAvailableQty(	@ProductID	, @SiteID	, @StoreID	, NULL				, 
															NULL		, NULL		, NULL		, @SalesInvoiceDate	, 
															@CompanyID	)
	
	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM RetailSalesInvoiceTrans
	WHERE ProductID				= @ProductID
	  AND RetailSalesInvoiceID	= @ID

	IF ISNULL(@TransCount , 0) = 0
	BEGIN

		SELECT @SalesPrice = ISNULL(SalesPrice, 0) / DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , GETDATE())
			FROM InvProducts 
		WHERE ID = @ProductID

		SET @SalesPrice	= DBO.Currency_GetRoundedValue(ISNULL(@SalesPrice, 0) , @CurrencyID , -1)

		INSERT INTO RetailSalesInvoiceTrans
			(	CompanyID							, DescriptionEn			, DescriptionAr					,TransactionTypeID		,
				RetailSalesInvoiceID				, ProductID				, Qty							, ReturnQty				, 
				UOMID								, Amount				, 
				NetTotalBeforeDiscount				, DiscountPerUnit		, 
				DiscountPercentage					, DiscountTotal			, NetTotalAfterDiscount			,
				TaxAmount							, NetTotalAfterTax		, 
				CurrencyID							, ExchangeRate			, MainCurrencyID				, MainCurrencyAmount	, 
				MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax	 
			
			)
		VALUES
			(	@CompanyID							, @DescriptionEn		, @DescriptionAr				, 'Product'				,
				@ID									, @ProductID			, 1								, 0						, 
				@UOMID								, @SalesPrice			, 
				1 * @SalesPrice						, 0						, 
				0									, 0						, 0								, 
				0									, 0						,
				@CurrencyID							, @ExchangeRate			, @MainCurrencyID				, 0						, 
				0									, 0								
				
			)
	END
	ELSE IF ISNULL(@TransCount , 0) > 0
	BEGIN
		
		UPDATE TOP (1) RetailSalesInvoiceTrans
			SET Qty						= ISNULL(Qty , 0) + 1							,
				NetTotalBeforeDiscount	= ISNULL(Amount , 0) * (ISNULL(Qty , 0) + 1)
		WHERE ProductID				= @ProductID
		  AND RetailSalesInvoiceID	= @ID
	END

END



-- SQL_STORED_PROCEDURE RetailSalesInvoices_InsuranceCalculate

-- =============================================
-- Author:		<MARWA,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoices_InsuranceCalculate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @RetailSalesInvoiceID			INT						DECLARE @SalesInvoiceCode				VARCHAR(50)
	DECLARE	@RetailSalesInvoicestatusID		VARCHAR(50)				DECLARE	@CustID							INT
	DECLARE @SalesInvoiceDate				DATE

	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @ProductID						INT						DECLARE @NetTotalAfterTax				DECIMAL(18, 6)

	DECLARE @InsuranceCustID				INT						DECLARE @InsuranceContractID			INT
	DECLARE @InsuranceProductGroupID		INT
	DECLARE @InsuranceCustomerPercentage	DECIMAL(18, 3)			DECLARE @InsuranceCompanyPercentage		DECIMAL(18, 3)
	DECLARE @DiscountCustomerPercentage		DECIMAL(18, 3)			DECLARE @DiscountCompanyPercentage		DECIMAL(18, 3)
	DECLARE @StartDate						DATE					DECLARE @EndDate						DATE

	DECLARE @InsuranceCustomerAmount		DECIMAL(18, 6)			DECLARE @InsuranceCompanyAmount			DECIMAL(18, 6)
	DECLARE @CustomerDiscountAmount			DECIMAL(18, 6)			DECLARE @CompanyDiscountAmount			DECIMAL(18, 6)
	DECLARE @TotalCustomerAmount_Trans		DECIMAL(18, 6)			DECLARE @TotalCompanyAmount_Trans		DECIMAL(18, 6)
	DECLARE @TotalCustomerDiscountAmount	DECIMAL(18, 6)			DECLARE @TotalCompanyDiscountAmount		DECIMAL(18, 6)
	DECLARE @TotalCustomerAmount			DECIMAL(18, 6)			DECLARE @TotalCompanyAmount				DECIMAL(18, 6)
	DECLARE @MainTotalCustomerAmount		DECIMAL(18, 6)			DECLARE @MainTotalCompanyAmount			DECIMAL(18, 6)

	DECLARE @ReferenceTableName				VARCHAR(50)				DECLARE @ReferenceTableRecordID			INT

	DECLARE @TransID						INT
	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@RetailSalesInvoiceID			= RI.ID								, 
			@SalesInvoiceCode				= Code								,
			@SalesInvoiceDate				= CONVERT(DATE , RI.SalesInvoiceDate)	,
			@CustID							= RI.CustID							, 
			@InsuranceCustID				= RII.InsuranceCustID					, 
			@InsuranceContractID			= RII.InsuranceContractID				,
			@InsuranceCustomerPercentage	= ISNULL(RII.CustomerPercentage	, 0)	, 
			@InsuranceCompanyPercentage		= ISNULL(RII.CompanyPercentage	, 0)	,
			@CurrencyID						= CurrencyID						, 
			@ExchangeRate					= ExchangeRate
		FROM RetailSalesInvoices RI
		LEFT JOIN RetailSalesInvoiceInsurance RII ON RII.RetailSalesInvoiceID = RI.ID
	WHERE RI.ID = @ID
	
	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	IF @InsuranceCustID IS NOT NULL AND @InsuranceContractID IS NOT NULL
	BEGIN

		SET @InsuranceCustomerPercentage	= 0
		SET	@InsuranceCompanyPercentage		= 0

		SELECT	@InsuranceCustomerPercentage	= ISNULL(CustomerPercentage	, 0)	, 
				@InsuranceCompanyPercentage		= ISNULL(CompanyPercentage	, 0)	,
				@StartDate						= CONVERT(DATE ,StartDate)			,
				@EndDate						= CONVERT(DATE ,EndDate)
			FROM InsuranceContracts 
		WHERE ID = @InsuranceContractID

		IF @SalesInvoiceDate NOT BETWEEN @StartDate AND @EndDate
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Sales Invoice Date not between Insurance Contract Start Date AND End Date' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ فاتورة المبيعات ليس بين تاريخ بدء عقد التأمين وتاريخ انتهائه'
				
			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN
		END

		UPDATE RetailSalesInvoiceInsurance
			SET CustomerPercentage	= @InsuranceCustomerPercentage	,
				CompanyPercentage	= @InsuranceCompanyPercentage
		WHERE ID = @ID

		DECLARE RetailSalesInvoiceTrans CURSOR FOR 
			SELECT RSIT.ID , RSIT.ProductID , InvP.InsuranceProductGroupID , ISNULL(RSIT.NetTotalAfterTax , 0)
				FROM RetailSalesInvoiceTrans RSIT
						INNER JOIN InvProducts InvP ON InvP.ID = RSIT.ProductID
					WHERE RSIT.RetailSalesInvoiceID = @ID
				
		OPEN RetailSalesInvoiceTrans 
		FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID , @ProductID , @InsuranceProductGroupID , @NetTotalAfterTax
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
		
			SET @DiscountCustomerPercentage	= 0
			SET	@DiscountCompanyPercentage	= 0
			SET	@InsuranceCustomerAmount	= 0	
			SET	@InsuranceCompanyAmount		= 0

			IF @InsuranceProductGroupID IS NOT NULL
			BEGIN

				EXECUTE InsuranceProductAgreemnts_GetDiscount
						@InsuranceCustID					, @InsuranceContractID					,
						@ProductID							,
						@DiscountCustomerPercentage	OUTPUT	, @DiscountCompanyPercentage	OUTPUT	,
						NULL								, NULL									, 
						NULL								, NULL									, 
						NULL								,
						'RetailSalesInvoiceTrans'			, @ID									,
						@CompanyID							, @UserID								, 
						@LanguageID							, @ErrorMessage					OUTPUT

				IF @ErrorMessage <> 'OK'
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ProductID )+ ' - Line ' + CONVERT(VARCHAR(50) , @ID )
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = @ErrorMessage + ' للمنتج ' + CONVERT(VARCHAR(50) , @ProductID )+ ' - الصف ' + CONVERT(VARCHAR(50) , @ID )

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				SET @InsuranceCustomerAmount	= (@NetTotalAfterTax * @InsuranceCustomerPercentage) / 100
				SET @InsuranceCompanyAmount		= (@NetTotalAfterTax * @InsuranceCompanyPercentage) / 100
				SET @CustomerDiscountAmount		= (@InsuranceCustomerAmount * @DiscountCustomerPercentage) / 100
				SET @CompanyDiscountAmount		= (@InsuranceCompanyAmount * @DiscountCompanyPercentage) / 100
			
			END

			ELSE
			BEGIN
				SET @InsuranceCustomerAmount	= @NetTotalAfterTax
				SET @InsuranceCompanyAmount		= 0
				SET @CustomerDiscountAmount		= 0
				SET @CompanyDiscountAmount		= 0
			END

			SET @InsuranceCustomerAmount	= DBO.Currency_GetRoundedValue(@InsuranceCustomerAmount, @CurrencyID, -1)

			SET @InsuranceCompanyAmount		= DBO.Currency_GetRoundedValue(@InsuranceCompanyAmount, @CurrencyID, -1)

			SET @CustomerDiscountAmount		= DBO.Currency_GetRoundedValue(@CustomerDiscountAmount, @CurrencyID, -1)

			SET @CompanyDiscountAmount		= DBO.Currency_GetRoundedValue(@CompanyDiscountAmount, @CurrencyID, -1)

			UPDATE RetailSalesInvoiceTrans
				SET InsuranceProductGroupID		= @InsuranceProductGroupID		,
					DiscountCustomerPercentage	= @DiscountCustomerPercentage	,
					DiscountCompanyPercentage	= @DiscountCompanyPercentage	,
					CustomerAmount				= @InsuranceCustomerAmount		,
					CompanyAmount				= @InsuranceCompanyAmount		,
					CustomerDiscountAmount		= @CustomerDiscountAmount		,
					CompanyDiscountAmount		= @CompanyDiscountAmount
			WHERE ID = @TransID

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO  @TransID , @ProductID , @InsuranceProductGroupID , @NetTotalAfterTax
			
		END
		CLOSE RetailSalesInvoiceTrans 
		DEALLOCATE RetailSalesInvoiceTrans

		SELECT	@TotalCustomerAmount_Trans		= ISNULL(SUM(CustomerAmount			) , 0)	,
				@TotalCompanyAmount_Trans		= ISNULL(SUM(CompanyAmount			) , 0)	,
				@TotalCustomerDiscountAmount	= ISNULL(SUM(CustomerDiscountAmount	) , 0)	,
				@TotalCompanyDiscountAmount		= ISNULL(SUM(CompanyDiscountAmount	) , 0)
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID = @ID

		SET @TotalCustomerAmount_Trans		= DBO.Currency_GetRoundedValue(@TotalCustomerAmount_Trans, @CurrencyID, -1)
		SET @TotalCompanyAmount_Trans		= DBO.Currency_GetRoundedValue(@TotalCompanyAmount_Trans, @CurrencyID, -1)
		SET @TotalCustomerDiscountAmount	= DBO.Currency_GetRoundedValue(@TotalCustomerDiscountAmount, @CurrencyID, -1)
		SET @TotalCompanyDiscountAmount		= DBO.Currency_GetRoundedValue(@TotalCompanyDiscountAmount, @CurrencyID, -1)

		SET @TotalCustomerAmount			= @TotalCustomerAmount_Trans - @TotalCustomerDiscountAmount
		SET @TotalCompanyAmount				= @TotalCompanyAmount_Trans - @TotalCompanyDiscountAmount

		SET @TotalCustomerAmount			= DBO.Currency_GetRoundedValue(@TotalCustomerAmount, @CurrencyID, -1)
		SET @TotalCompanyAmount				= DBO.Currency_GetRoundedValue(@TotalCompanyAmount, @CurrencyID, -1)

		SET @MainTotalCustomerAmount		= @ExchangeRate * @TotalCustomerAmount
		SET @MainTotalCompanyAmount			= @ExchangeRate * @TotalCompanyAmount

		SET @MainTotalCustomerAmount		= DBO.Currency_GetRoundedValue(@MainTotalCustomerAmount, @MainCurrencyID, -1)
		SET @MainTotalCompanyAmount			= DBO.Currency_GetRoundedValue(@MainTotalCompanyAmount, @MainCurrencyID, -1)

	END
	ELSE
	BEGIN
		SET @TotalCustomerAmount		= 0
		SET @TotalCompanyAmount			= 0
		SET @MainTotalCustomerAmount	= 0
		SET @MainTotalCompanyAmount		= 0
	END

	UPDATE RetailSalesInvoiceInsurance
		SET TotalCustomerAmount				= @TotalCustomerAmount		,
			TotalCompanyAmount				= @TotalCompanyAmount		,
			MainCurrencyTotalCustomerAmount	= @MainTotalCustomerAmount	,
			MainCurrencyTotalCompanyAmount	= @MainTotalCompanyAmount
	WHERE RetailSalesInvoiceID = @ID

END


-- SQL_STORED_PROCEDURE RetailSalesInvoices_PostAutomatic
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesInvoices_PostAutomatic]
	@MenuID			INT			, @ID			INT					, 
	@SalesInvoiceID	INT OUTPUT	, @VoucherID	VARCHAR(50) OUTPUT	,
	@CompanyID		INT			, @UserID		INT					, 
	@LanguageID		INT			
	
AS
BEGIN

	DECLARE @RetailSalesInvoiceID		INT						DECLARE	@RetailSalesInvoiceStatusID	VARCHAR(50)
	DECLARE @DescriptionAr				VARCHAR(250)			DECLARE @DescriptionEn				VARCHAR(250)

	DECLARE @CustID						INT
	DECLARE @CustCode					VARCHAR(50)				DECLARE @PaymentTermID				INT
	DECLARE	@CustNameAr					VARCHAR(250)			DECLARE	@CustNameEn					VARCHAR(250)		
	DECLARE	@CustPostingProfileID		INT						DECLARE	@TaxGroupID					INT			

	DECLARE @SalesInvoiceCode			VARCHAR(50)				DECLARE @SalesTypeID				INT	
	DECLARE	@SalesInvoiceStatusID		VARCHAR(50)				DECLARE	@SalesInvoiceDate			DATE
	DECLARE @SalesInvoiceDirectSeqID	INT				
	DECLARE	@ReceiptMethodID			INT						DECLARE @ReceiptMethodTypeID		VARCHAR(50)				
	DECLARE @ReceiptAccountTypeID		VARCHAR(50)				DECLARE @ReceiptAccountCode			VARCHAR(50)
	DECLARE @DescriptionEn_Receipt		VARCHAR(250)			DECLARE @DescriptionAr_Receipt		VARCHAR(250)
	DECLARE	@SiteID						INT						DECLARE	@StoreID					INT
	DECLARE	@CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID				VARCHAR(4)			
	DECLARE @ExchangeRate				DECIMAL(18,6)			DECLARE	@TaxExEmptionNumber			VARCHAR(50)
	DECLARE	@CashierID					INT						DECLARE	@CashBookID					INT		
	DECLARE	@CashierCode				VARCHAR(50)	

	DECLARE	@NetTotalBeforeDiscount		DECIMAL(18, 6)			DECLARE	@DiscountTotal				DECIMAL(18, 6)	
	DECLARE	@NetTotalAfterDiscount		DECIMAL(18, 6)			DECLARE @NetTotalAfterTax			DECIMAL(18, 6)
	DECLARE @TotalTax					DECIMAL(18, 6)			DECLARE	@ReceiptAmount				DECIMAL(18, 6)
	DECLARE	@CardAmount					DECIMAL(18, 6)			DECLARE	@MasterAmount				DECIMAL(18, 6)
	DECLARE	@AmericanAmount				DECIMAL(18, 6)			DECLARE	@GiftAmount					DECIMAL(18, 6)
	DECLARE	@LoyaltyAmount				DECIMAL(18, 6)			DECLARE	@ReturnedAmount				DECIMAL(18, 6)
	DECLARE	@DebitAmount				DECIMAL(18, 6)			DECLARE @CouponAmount				DECIMAL(18,6)
	DECLARE	@Note						VARCHAR(250)			DECLARE @CouponID					INT
	DECLARE @ExpireDateCheck			DATE					DECLARE @ExpiryDate					DATE
	DECLARE @CouponStatusID				VARCHAR(50)				DECLARE @RemainingAmount			DECIMAL(18,6)

	DECLARE	@ReceiptAccountID			INT
	DECLARE	@CheckNumber				INT						DECLARE	@CheckDate					DATE

	--DECLARE @VoucherID					VARCHAR(50)				
	DECLARE	@ErrorMessage				VARCHAR(500)

	SELECT  @RetailSalesInvoiceID		= ID						, @CompanyID		= CompanyID			, 
			@RetailSalesInvoiceStatusID	= SalesInvoiceStatusID		,
			@SalesInvoiceDate			= SalesInvoiceDate			, @CustID			= CustID			,
			@SiteID						= SiteID					, @StoreID			= StoreID			,
			@NetTotalBeforeDiscount		= NetTotalBeforeDiscount	, @DiscountTotal	= DiscountTotal		, 
			@NetTotalAfterDiscount		= NetTotalAfterDiscount		, @CashierID		= CashierID			,
			@NetTotalAfterTax			= ISNULL(NetTotalAfterTax,0), @TotalTax			= TotalTax			,
			@CashBookID					= CashBookID				, @TaxGroupID		= TaxGroupID		,
			@CurrencyID					= CurrencyID				, @MainCurrencyID	= MainCurrencyID	,
			@ExchangeRate				= ExchangeRate
		FROM RetailSalesInvoices
	WHERE ID = @ID

	SELECT @CashierCode = Code
		FROM Cashiers
	WHERE ID = @CashierID

		-- create loyalty cards - if not exist
	EXECUTE CustTable_LoyaltyCards @MenuID, @CustID, @CompanyID ,@UserID ,@LanguageID

	BEGIN 

		-- INSERT SalesInvoices
		SELECT @SalesInvoiceDirectSeqID = SalesInvoiceDirectSeqID 
			FROM SalesParameter
		WHERE ID = 1

		IF 	@SalesInvoiceDirectSeqID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Sales direct invoice ID sequence is not defined in sales parameter'
				
			IF @LanguageID = 2
				SET @ErrorMessage = 'تسلسل رقم فاتورة المبيعات المباشرة غير معرف فى متغيرات المبيعات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE SysSequences_GenerateSequence	@SalesInvoiceDirectSeqID	, 
												@CompanyID					, @SalesInvoiceDate		,
												@SalesInvoiceCode OUTPUT	, @ErrorMessage OUTPUT	, 1 

		IF @ErrorMessage <> 'OK'
		BEGIN

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END

		SET @CustPostingProfileID	= NULL
		SET @TaxExEmptionNumber		= NULL
		SET @CurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @ReceiptMethodID		= NULL

		SELECT TOP 1 @SalesTypeID = ID
			FROM SalesTypes
		WHERE Sales = 1

		SELECT	@CustCode				= Code					,
				@CustNameAr				= DescriptionAr			,
				@CustNameEn				= DescriptionEn			,
				@PaymentTermID			= PaymentTermID			,
				@CustPostingProfileID	= CustPostingProfileID
			FROM CustTable
		WHERE ID = @CustID

		SET @DescriptionEn = 'Automatic Direct Sales Invoices For Customer ' + @CustNameEn 

		SET @DescriptionAr = ' فاتورة مبيعات آلي للعميل :' + @CustNameAr 

		INSERT INTO SalesInvoices
			(	CompanyID				, Code						, DescriptionEn				, DescriptionAr						, 
				SalesInvoiceDate		, SalesInvoiceStatusID		, SalesTypeID				,
				AccountTypeID			, AccountCode				, AccountID					, CustPO							, 
				CustLCID				, CustContactID				, CustTelephone				, CustDepartmentID					, 
				CustPostingProfileID	, PaymentTermID				, CustInstallmentTypeID		, TaxGroupID						, 
				TaxExemptionNumber		, SalesInvoiceDueDate		, SalesOrderID				, NetTotalBeforeDiscount			, 
				MaxAdditionalDiscount	, DiscountTransTotal		, PromoDiscountPercent		, PromoDiscount						, 
				DiscountTotal			, NetTotalAfterDiscount		, TotalTax					, NetTotalAfterTax					, 
				CurrencyID				, ExchangeRate				, MainCurrencyID			, MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax	, 
				SiteID					, StoreID					, 
				MarginPercentage		, SalesDivisionID			, SalesManID				, AdjustedSalesInvoiceDueDate		,
				ReceiptMethodID			, ReceiptMethodTypeID		, ReceiptAccountTypeID		, ReceiptAccountCode				, 
				ReceiptAccountID		, ReceiptAmount				, ReceiptBankNameID			, ReceiptChequeID					, 
				ReceiptChequeNumber		, ReceiptChequeDate			, CardLastFourDigits		, CashierID							, CashBookID					, 
				SalesQuotationID		, DirectSalesInvoice		, RetailSalesInvoice		, AutomaticSalesInvoice				, CPN							, 
				SubmissionDate			, ApprovalNumber			, SalesCommisionProposalID	, TrackingNumber					, 
				VendID					, PurchInvoiceID			, LedgerVoucherID			, RetailSalesInvoiceID				,
				ReferenceTableName		, ReferenceTableTransName	,
				CreatedUser				, CreatedDate				, PostedUser				, PostedDate						, Note							)
		VALUES
			(	@CompanyID				, @SalesInvoiceCode			, @DescriptionEn			, @DescriptionAr					, 
				@SalesInvoiceDate		, 'Created'					, @SalesTypeID				,
				'Customer'				, @CustCode					, @CustID					, NULL								, 
				NULL					, NULL						, NULL						, NULL								, 
				@CustPostingProfileID	, @PaymentTermID			, NULL						, @TaxGroupID						, 
				@TaxExemptionNumber		, @SalesInvoiceDate			, NULL						, @NetTotalBeforeDiscount			, 
				NULL					, NULL						, NULL						, NULL								, 
				@DiscountTotal			, @NetTotalAfterDiscount	, @TotalTax					, @NetTotalAfterTax					, 
				@CurrencyID				, @ExchangeRate				, @MainCurrencyID			, NULL								, NULL							, 
				@SiteID					, @StoreID					, 
				NULL					, NULL						, NULL						, NULL								,
				NULL					, NULL						, NULL						, NULL								, 
				NULL					, 0							, NULL						, NULL								, 
				NULL					, NULL						, NULL						, @CashierID						, @CashBookID					, 
				NULL					, 0							, 1							, NULL								, NULL							, 
				NULL					, NULL						, NULL						, NULL								, 
				NULL					, NULL						, NULL						, @RetailSalesInvoiceID				,
				'SalesInvoices'			, 'SalesInvoiceTrans'		,
				@UserID					, GETDATE()					, NULL						, NULL								, ''							)
		
		SELECT @SalesInvoiceID = ID
			FROM SalesInvoices
		WHERE Code = @SalesInvoiceCode
		
		-- START PAYMENT PROCESS
		BEGIN
			------ PAYMENTS

			SELECT @ReceiptAmount = SUM(Amount)
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Cash'

			  SELECT @CardAmount = SUM(Amount)
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Card'
			
			SELECT @LoyaltyAmount = SUM(Amount)
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Loyalty Card'

			SELECT @CouponAmount = SUM(Amount)
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Coupon'
			
			--SET @ReturnedAmount	= (SELECT SUM(Amount) FROM RetailPayments WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
			--																AND PaymentType = 'Returned')

			--SET @DebitAmount	= (SELECT SUM(Amount) FROM RetailPayments WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
			--																AND PaymentType = 'Debit')
			
			--SET @MasterAmount	= (SELECT SUM(Amount) FROM RetailPayments WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
			--																AND PaymentType = 'Card')	

			--SET @AmericanAmount	= (SELECT SUM(Amount) FROM RetailPayments WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
			--																AND PaymentType = 'Card')

			--SET @GiftAmount		= (SELECT SUM(Amount) FROM RetailPayments WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
			--																AND ReceiptMethodTypeID = 'Gift')

		END

		-- INSERT SalesInvoiceReceipts WITH SalesInvoiceID
			
		IF ISNULL(@ReceiptAmount, 0) > 0
		BEGIN
		
			INSERT INTO SalesInvoiceReceipts
				(	CompanyID			, SalesInvoiceID			, DescriptionEn			, DescriptionAr				, 
					CustID				, CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, ReceiptAmount			, Remaining					, ReceiptBankNameID		, 
					ReceiptChequeID		, ReceiptChequeNumber		, ReceiptChequeDate		, 
					CurrencyID			, ExchangeRate				, MainCurrencyID		, MainCurrencyReceiptAmount	, LastCardFourDigits	, 
					ApprovalNumber		, AccountJournalTransType	, AccountJournalTransID	, Note						)

			SELECT	@CompanyID			, @SalesInvoiceID			, DescriptionEn			, DescriptionAr				,
					@CustID				, @CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, Amount				, 0							, NULL					,
					NULL				, NULL						, NULL					,
					@CurrencyID			, 1							, @CurrencyID			, Amount					, NULL					,
					NULL				, NULL						, NULL					, @Note
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Cash'

		END
			
		IF ISNULL(@CardAmount, 0) > 0
		BEGIN

			INSERT INTO SalesInvoiceReceipts
				(	CompanyID			, SalesInvoiceID			, DescriptionEn			, DescriptionAr				, 
					CustID				, CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, ReceiptAmount			, Remaining					, ReceiptBankNameID		, 
					ReceiptChequeID		, ReceiptChequeNumber		, ReceiptChequeDate		, 
					CurrencyID			, ExchangeRate				, MainCurrencyID		, MainCurrencyReceiptAmount	, LastCardFourDigits	, 
					ApprovalNumber		, AccountJournalTransType	, AccountJournalTransID	, Note						)
			
			SELECT	@CompanyID			, @SalesInvoiceID			, DescriptionEn			, DescriptionAr				,
					@CustID				, @CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, Amount				, 0							, NULL					,
					NULL				, NULL						, NULL					,
					@CurrencyID			, 1							, @CurrencyID			, Amount					, NULL					,
					NULL				, NULL						, NULL					, @Note
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Card'

		END

		IF ISNULL(@LoyaltyAmount, 0) > 0
		BEGIN
			
			INSERT INTO SalesInvoiceReceipts
				(	CompanyID			, SalesInvoiceID			, DescriptionEn			, DescriptionAr				, 
					CustID				, CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, ReceiptAmount			, Remaining					, ReceiptBankNameID		, 
					ReceiptChequeID		, ReceiptChequeNumber		, ReceiptChequeDate		, 
					CurrencyID			, ExchangeRate				, MainCurrencyID		, MainCurrencyReceiptAmount	, LastCardFourDigits	, 
					ApprovalNumber		, AccountJournalTransType	, AccountJournalTransID	, Note						)
			
			SELECT	@CompanyID			, @SalesInvoiceID			, DescriptionEn			, DescriptionAr				,
					@CustID				, @CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, Amount				, 0							, NULL					,
					NULL				, NULL						, NULL					,
					@CurrencyID			, 1							, @CurrencyID			, Amount					, NULL					,
					NULL				, NULL						, NULL					, @Note
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Loyalty Card'

		END

		IF ISNULL(@CouponAmount, 0) > 0
		BEGIN
			
			SELECT	@ReceiptAccountID		= ReceiptAccountID		, @ReceiptAccountTypeID		= ReceiptAccountTypeID	,
					@ReceiptMethodTypeID	= ReceiptMethodTypeID	, @ReceiptAccountCode		= ReceiptAccountCode	,
					@ReceiptAmount			= @ReceiptAmount		, @CouponID					= CouponID				,
					@DescriptionEn_Receipt	= @DescriptionEn		, @DescriptionAr_Receipt	= DescriptionAr  
				FROM RetailPayments 
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Coupon'

			SET @ExpireDateCheck = GETDATE()

			IF @CouponID IS NULL 
			BEGIN 
				
				SET @ErrorMessage =  'Please Select Coupon'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'الرجاء اختيار كوبون '
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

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

			INSERT INTO SalesInvoiceReceipts
				(	CompanyID			, SalesInvoiceID			, DescriptionEn			, DescriptionAr				, 
					CustID				, CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, ReceiptAmount			, Remaining					, ReceiptBankNameID		, 
					ReceiptChequeID		, ReceiptChequeNumber		, ReceiptChequeDate		, CouponID					,
					CurrencyID			, ExchangeRate				, MainCurrencyID		, MainCurrencyReceiptAmount	, LastCardFourDigits	, 
					ApprovalNumber		, AccountJournalTransType	, AccountJournalTransID	, Note						)
			
			SELECT	@CompanyID			, @SalesInvoiceID			, DescriptionEn			, DescriptionAr				,
					@CustID				, @CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountCode	, ReceiptAccountID			, Amount				, 0							, NULL					,
					NULL				, NULL						, NULL					, @CouponID					,
					@CurrencyID			, 1							, @CurrencyID			, Amount					, NULL					,
					NULL				, NULL						, NULL					, @Note
				FROM RetailPayments
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
			  AND ReceiptMethodTypeID	= 'Coupon'

		END
		
		--IF ISNULL(@ReturnedAmount, 0) > 0
		--BEGIN
			
		--	SELECT @ReceiptMethodID = CashReceiptMethodID
		--		FROM RetailParameter
		--	WHERE ID = 1
				
		--	SELECT	@ReceiptAccountID		= AccountID			, @ReceiptAccountTypeID		= AccountTypeID	,
		--			@ReceiptMethodTypeID	= MethodTypeID		, @ReceiptAccountCode		= AccountCode	,
		--			@CheckNumber			= NULL				, @CheckDate				= NULL			,
		--			@ReceiptAmount			= @ReturnedAmount	, @DescriptionEn_Receipt	= DescriptionEn	,
		--			@DescriptionAr_Receipt	= DescriptionAr
		--		FROM CashReceiptMethods
		--	WHERE ID = @ReceiptMethodID

		--	IF @ReceiptAccountTypeID = 'Cashier'
		--	BEGIN
		--		SET @ReceiptAccountID	= @CashierID
		--		SET @ReceiptAccountCode = @CashierCode
		--	END

		--	INSERT INTO SalesInvoiceReceipts
		--		(	CompanyID			, SalesInvoiceID			, DescriptionEn			, DescriptionAr				, 
		--			CustID				, CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
		--			ReceiptAccountCode	, ReceiptAccountID			, ReceiptAmount			, Remaining					, ReceiptBankNameID		, 
		--			ReceiptChequeID		, ReceiptChequeNumber		, ReceiptChequeDate		, 
		--			CurrencyID			, ExchangeRate				, MainCurrencyID		, MainCurrencyReceiptAmount	, LastCardFourDigits	, 
		--			ApprovalNumber		, AccountJournalTransType	, AccountJournalTransID	, Note						)
		--	VALUES
		--		(	@CompanyID			, @SalesInvoiceID			, @DescriptionEn_Receipt, @DescriptionAr_Receipt	, 
		--			@CustID				, @CustPostingProfileID		, @ReceiptMethodID		, @ReceiptMethodTypeID		, @ReceiptAccountTypeID	, 
		--			@ReceiptAccountCode	, @ReceiptAccountID			, @ReceiptAmount		, 0							, NULL					,
		--			NULL				, NULL						, NULL					,
		--			@CurrencyID			, 1							, @CurrencyID			, @ReceiptAmount			, NULL					,
		--			NULL				, NULL						, NULL					, @Note						)

		--END

		--IF ISNULL(@DebitAmount, 0) > 0
		--BEGIN
			
		--	SELECT @ReceiptMethodID = CashReceiptMethodID
		--		FROM RetailParameter
		--	WHERE ID = 1
				
		--	SELECT	@ReceiptAccountID		= AccountID			, @ReceiptAccountTypeID		= AccountTypeID	,
		--			@ReceiptMethodTypeID	= MethodTypeID		, @ReceiptAccountCode		= AccountCode	,
		--			@CheckNumber			= NULL				, @CheckDate				= NULL			,
		--			@ReceiptAmount			= @DebitAmount	, @DescriptionEn_Receipt	= DescriptionEn	,
		--			@DescriptionAr_Receipt	= DescriptionAr	
		--		FROM CashReceiptMethods
		--	WHERE ID = @ReceiptMethodID

		--	IF @ReceiptAccountTypeID = 'Cashier'
		--	BEGIN
		--		SET @ReceiptAccountID	= @CashierID
		--		SET @ReceiptAccountCode = @CashierCode
		--	END

		--	INSERT INTO SalesInvoiceReceipts
		--		(	CompanyID			, SalesInvoiceID			, DescriptionEn			, DescriptionAr				, 
		--			CustID				, CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
		--			ReceiptAccountCode	, ReceiptAccountID			, ReceiptAmount			, Remaining					, ReceiptBankNameID		, 
		--			ReceiptChequeID		, ReceiptChequeNumber		, ReceiptChequeDate		, 
		--			CurrencyID			, ExchangeRate				, MainCurrencyID		, MainCurrencyReceiptAmount	, LastCardFourDigits	, 
		--			ApprovalNumber		, AccountJournalTransType	, AccountJournalTransID	, Note						)
		--	VALUES
		--		(	@CompanyID			, @SalesInvoiceID			, @DescriptionEn_Receipt	, @DescriptionAr_Receipt, 
		--			@CustID				, @CustPostingProfileID		, @ReceiptMethodID		, @ReceiptMethodTypeID		, @ReceiptAccountTypeID	, 
		--			@ReceiptAccountCode	, @ReceiptAccountID			, @ReceiptAmount		, 0							, NULL					,
		--			NULL				, NULL						, NULL					,
		--			@CurrencyID			, 1							, @CurrencyID			, @ReceiptAmount			, NULL					,
		--			NULL				, NULL						, NULL					, @Note						)

		--END
		
		--IF ISNULL(@GiftAmount, 0)  > 0
		--BEGIN
			
		--	--SELECT @ReceiptMethodID = CashReceiptMethodID
		--	--	FROM RetailParameter
		--	--WHERE ID = 1
				
		--	SELECT	@ReceiptAccountID		= AccountID		, @ReceiptAccountTypeID		= AccountTypeID	,
		--			@ReceiptMethodTypeID	= MethodTypeID	, @ReceiptAccountCode		= AccountCode	,
		--			@CheckNumber			= NULL			, @CheckDate				= NULL			,
		--			@ReceiptAmount			= @GiftAmount	, @DescriptionEn_Receipt	= DescriptionEn	,
		--			@DescriptionAr_Receipt	= DescriptionAr	
		--		FROM CashReceiptMethods
		--	WHERE ID = @ReceiptMethodID

		--	IF @ReceiptAccountTypeID = 'Cashier'
		--	BEGIN
		--		SET @ReceiptAccountID	= @CashierID
		--		SET @ReceiptAccountCode = @CashierCode
		--	END

		--	INSERT INTO SalesInvoiceReceipts
		--		(	CompanyID			, SalesInvoiceID			, DescriptionEn			, DescriptionAr				, 
		--			CustID				, CustPostingProfileID		, ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
		--			ReceiptAccountCode	, ReceiptAccountID			, ReceiptAmount			, Remaining					, ReceiptBankNameID		, 
		--			ReceiptChequeID		, ReceiptChequeNumber		, ReceiptChequeDate		, 
		--			CurrencyID			, ExchangeRate				, MainCurrencyID		, MainCurrencyReceiptAmount	, LastCardFourDigits	, 
		--			ApprovalNumber		, AccountJournalTransType	, AccountJournalTransID	, Note						)
		--	VALUES
		--		(	@CompanyID			, @SalesInvoiceID			, @DescriptionEn_Receipt, @DescriptionAr_Receipt, 
		--			@CustID				, @CustPostingProfileID		, @ReceiptMethodID		, @ReceiptMethodTypeID		, @ReceiptAccountTypeID	, 
		--			@ReceiptAccountCode	, @ReceiptAccountID			, @ReceiptAmount		, 0							, NULL					,
		--			NULL				, NULL						, NULL					,
		--			@CurrencyID			, 1							, @CurrencyID			, @ReceiptAmount			, NULL					,
		--			NULL				, NULL						, NULL					, @Note						)
		--END

		SELECT @SiteID	= SiteID
			FROM InvStores
		WHERE ID = @StoreID

		INSERT INTO SalesInvoiceTrans
			(	CompanyID				, DescriptionEn				, DescriptionAr			, SalesInvoiceID			, SalesOrderID				, 
				SalesOrderTransID		, SalesDeliveryID			, SalesDeliveryTransID	, SalesContractID			, SalesContractTransID		, SalesInquiryID			, 
				SalesInquiryTransID		, CustID					, InvoiceCustID			, ProductID					, Qty						, AvailableQty				, 
				ReturnQty				, UOMID						, SalesAmount			, Amount					, NetTotalBeforeDiscount	, DiscountTypeID			, 
				DiscountPercentage		, DiscountPerUnit			, AdditionalDiscount	, DiscountTotal				, NetTotalAfterDiscount		, 
				TaxAmount				, NetTotalAfterTax			, PurchaseAmount		, TotalPurchaseAmount		, InstallmentCount			, InstallmentFeePercentage	, 
				InstallmentFeeAmount	, CurrencyID				, ExchangeRate			, MainCurrencyID			, MainCurrencyAmount		, MainCurrencySalesAmount,
				MainCurrencyNetTotalAfterDiscount					, MainCurrencyNetTotalAfterTax						, 
				MainUOMID				, MainUOMConversion			, MainUOMQty			, MainUOMAvailableQty		, MainUOMAmount				, MainUOMReturnQty			, 
				AvgSales				, UnitCost					, MainCurrencyCostTotal	, MainCurrencyCostPerUnit	, 
				MainCurrencyCostTotal_Temp							, MainCurrencyCostPerUnit_Temp						, 
				MarginPercentage		, DelivaryAddress			, SalesDivisionID		, SalesManID				, SiteID					, StoreID					, 
				LocationID				, RackID					, ShelfID				, BinID						, CountingTypeID			, CreatedJournal			, 
				ReferenceTableName		, ReferenceTableTransName	, RetailSalesInvoiceID	, RetailSalesInvoiceTransID	, Note						)

		SELECT	@CompanyID				, DescriptionEn				, DescriptionAr			, @SalesInvoiceID			, NULL						,
				NULL					, NULL						, NULL					, NULL						, NULL						, NULL						, 
				NULL					, @CustID					, NULL					, ProductID					, SUM(Qty)					, 0							,
				0						, UOMID						, Amount				, Amount					, SUM(NetTotalBeforeDiscount), NULL						, 
				0						, 0							, NULL					, SUM(DiscountTotal)		, SUM(NetTotalAfterDiscount), 
				SUM(TaxAmount)			, SUM(NetTotalAfterTax)		, 0						, 0							, NULL						, 0							, 
				NULL					, @CurrencyID				, 1						, @CurrencyID				, 0							, 0							,
				NULL												, NULL												, 
				NULL					, NULL						, NULL					, NULL						, NULL						, NULL						, 
				NULL					, NULL						, NULL					, NULL						, 
				NULL												, NULL												, 
				NULL					, NULL						, NULL					, NULL						, @SiteID					, @StoreID					, 
				NULL					, NULL						, NULL					, NULL						, 'Perpetual'				, NULL						, 
				'SalesInvoices'			, 'SalesInvoiceTrans'		, RetailSalesInvoiceID	, ID						, ''
			FROM RetailSalesInvoiceTrans
		WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
		GROUP BY ProductID , UOMID , Amount , DescriptionEn , DescriptionAr , RetailSalesInvoiceID , ID
		
		EXECUTE SalesInvoicesDirect_Create				NULL , @SalesInvoiceID , @CompanyID , @UserID , @LanguageID 
		
		EXECUTE SalesInvoicesDirect_FinalApprove		NULL , @SalesInvoiceID , @CompanyID , @UserID , @LanguageID 
		
		SELECT @VoucherID = LedgerVoucherID
			FROM SalesInvoices
		WHERE ID = @SalesInvoiceID
	
	END

END


-- SQL_STORED_PROCEDURE RetailSalesInvoices_Print
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesInvoices_Print]
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@StatusID							VARCHAR(50)			DECLARE @RetailSalesInvoiceID						INT
	DECLARE @SalesInvoiceID						INT					DECLARE @CustID										INT
	DECLARE	@SalesInvoiceDate					DATE

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@TaxGroupID								INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								DECIMAL(18,6)
	DECLARE	@Amount_Trans						DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount_Trans				DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount_Trans			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount_Trans	DECIMAL(18,6)		
	DECLARE	@TransID							INT
	DECLARE @DeliveryDate						DATETIME			DECLARE @DeliveryTime								DATETIME
	DECLARE	@Amount_Details						DECIMAL(18,6)		DECLARE @Qty_Details								DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT					DECLARE	@TotalAmount_Details						DECIMAL(18,6)
	DECLARE @TotalReceiptAmount					DECIMAL(18,6)		DECLARE @CashOnDelivery								BIT	
	DECLARE	@PromotionDiscount_Trans			DECIMAL(18,6)		DECLARE	@PromotionDiscountPercentage_Trans			DECIMAL(18,6)
	DECLARE	@TotalPromotion_Trans				DECIMAL(18,6)		DECLARE	@DiscountTotal_Trans						DECIMAL(18,6)
	DECLARE @LoyalityPoint						INT					DECLARE @LoyaltyPointsPerCurrency					INT						
	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal								DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)				
	DECLARE	@TotalTax							DECIMAL(18,6)		DECLARE	@NetTotalAfterTax							DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)	
	DECLARE @CustomerPaymentMethod				INT
	DECLARE @PaymentType						VARCHAR(50)			
	DECLARE	@CreatedSource						VARCHAR(500)	
	DECLARE	@ErrorMessage						VARCHAR(500)		DECLARE	@Count										INT
	DECLARE @CustLocationID						INT
	DECLARE	@TransCountPaymentID				INT					DECLARE	@TotalPayment								DECIMAL(18,6)
	DECLARE	@DifferanceAmount					DECIMAL(18,6)		DECLARE	@CashReturnedAmount							DECIMAL(18,6)
	DECLARE	@CashReceiptAmount					DECIMAL(18,6)		DECLARE	@ActualAmount								DECIMAL(18,6)

	SELECT	@RetailSalesInvoiceID	= RSI.ID						, 
			@StatusID				= RSI.SalesInvoiceStatusID		,
			@SalesInvoiceDate		= RSI.SalesInvoiceDate			, 	
			@CustID					= RSI.CustID					,
			@CashOnDelivery			= ISNULL(RSI.CashOnDelivery,0)	,
			@DeliveryDate			= RSI.DeliveryDate				,
			@DeliveryTime			= RSI.DeliveryTime				,
			@CurrencyID				= RSI.CurrencyID				,
			@NetTotalAfterTax		= RSI.NetTotalAfterTax			, 
			@CustomerPaymentMethod	= ISNULL(C.PaymentTermID,0)		,
			@CreatedSource			= RSI.CreatedSource
		FROM RetailSalesInvoices	RSI
		INNER JOIN CustTable		C	ON C.ID = RSI.CustID
	WHERE RSI.ID = @ID

	SET @CustLocationID = (SELECT TOP 1 ID  FROM CustLocations WHERE DefaultLocation = 1 and CustID = @CustID)

	SELECT @LoyaltyPointsPerCurrency = ISNULL(LoyaltyPointsPerCurrency,0)
		FROM RetailParameter
	WHERE ID = 1

	IF @StatusID = 'Created'
	BEGIN

		--###### VALIDATION(1) :  Check if select cash on delivery, then customer should not be cash customer ###
		SET @TotalReceiptAmount = 0

		SELECT @TotalReceiptAmount = SUM(Amount)
			FROM RetailPayments 
		WHERE RetailSalesInvoiceID = @ID

		IF	ISNULL(@TotalReceiptAmount,0)		< @NetTotalAfterTax 
		AND ISNULL(@CustomerPaymentMethod,0)	= 1 
		AND ISNULL(@CashOnDelivery,0)			= 0
		BEGIN
			
			SET @ErrorMessage = 'Sorry! This Customer is Cash Customer, Can not pay partially of the invoice amount' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'عذراً! العميل المختار من نوع الدفع نقداً، لا يمكن دفع جزء من مبلغ الفاتورة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		----####### VALIDATION(2) :  Check if there is remaining amount once the selected customer is cash customer  ###
		--IF	ISNULL(@CashOnDelivery,0)			= 1 
		--AND ISNULL(@CustomerPaymentMethod,0)	= 1
		--BEGIN

		--	SET @ErrorMessage = 'Sorry ! This Customer is Cash Customer, Can not Pay on Delivery.' 

		--	IF @LanguageID = 2
		--		SET @ErrorMessage = 'عذراً! العميل المختار من نوع الدفع نقداً ' 

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN

		--END

		--####### VALIDATION(3) :  Check if select cash on delivery and does not select delivery date ###
		IF	ISNULL(@CashOnDelivery,0)	= 1 
		AND @DeliveryDate				IS NULL 
		AND @CreatedSource				IS NULL
		BEGIN

			SET @ErrorMessage = 'Sorry ! You Should chose delivery date' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'عذراً! يجب اختيار تاريخ التسليم ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE 
		IF	ISNULL(@CashOnDelivery,0)	= 1 
		AND @CreatedSource				IS NULL
		BEGIN

			INSERT INTO RetailSalesDelivery
				(	CompanyID			, SalesDeliveryDate		, SalesDeliveryStatusID		, RetailSalesInvoiceID		, CustID				, CustLocationID	,
					VehicleID			, DriverID				, Amount					, CurrencyID				, CashOnDelivery		, CreatedUser		, 
					CreatedDate			, PostedUser			, PostedDate				, Note						, SalesDeliveryTime		)

			VALUES 
				(	@CompanyID			, @DeliveryDate			,'Created'					, @ID						, @CustID				, @CustLocationID	, 
					NULL				, NULL					, @NetTotalAfterTax			, @CurrencyID				, 1						, @USERID			, 
					GETDATE()			, NULL					, NULL						, NULL						, @DeliveryTime			)

		END 

		ELSE IF @DeliveryDate IS NOT NULL
		BEGIN

			INSERT INTO RetailSalesDelivery
				(	CompanyID			, SalesDeliveryDate		, SalesDeliveryStatusID		, RetailSalesInvoiceID		, CustID				, CustLocationID	,
					VehicleID			, DriverID				, Amount					, CurrencyID				, CashOnDelivery		, CreatedUser		, 
					CreatedDate			, PostedUser			, PostedDate				, Note						)

			VALUES 
				(	@CompanyID			, @DeliveryDate			,'Created'					, @ID						, @CustID				, @CustLocationID	, 
					NULL				, NULL					, 0							, @CurrencyID				, 0						, @USERID			, 
					GETDATE()			, NULL					, NULL						, NULL						)

		END 
		---- ######## Calculation of Returned and receipt amount ########
		SELECT  @TransCountPaymentID =  Count(ID) 
			FROM RetailPayments 
		WHERE RetailSalesInvoiceID	= @ID
		  AND ReceiptMethodTypeID	= 'Cash'

		------ VALIDATION(1): If There is cash payment
		IF @TransCountPaymentID = 1
		BEGIN

			SET @TotalPayment		= ( SELECT SUM(Amount) 
											FROM RetailPayments 
										WHERE RetailSalesInvoiceID = @ID)

			SET @DifferanceAmount	= @TotalPayment - @NetTotalAfterTax

			IF  @DifferanceAmount   > 0
			BEGIN

				SET @CashReturnedAmount = @DifferanceAmount
				SET @CashReceiptAmount	= (SELECT Amount FROM RetailPayments WHERE RetailSalesInvoiceID = @ID AND ReceiptMethodTypeID = 'Cash')
				SET @ActualAmount		= @CashReceiptAmount - @CashReturnedAmount

				------ VALIDATION(1.1): If There is cash payment But returned amount is more than the 
				--Cash Amount that the customer paid to cashier
				IF @ActualAmount > 0
				BEGIN

					UPDATE RetailPayments
						SET Amount				= @ActualAmount			,
							CashReceiptAmount	= @CashReceiptAmount	,
							CashReturnedAmount	= @CashReturnedAmount
					WHERE RetailSalesInvoiceID	= @ID 
					  AND ReceiptMethodTypeID	= 'Cash'

				END

			END

		END

		--####### Loyalty point should increased according to the amount and loyalty point per currency
		SET @LoyalityPoint = @TotalReceiptAmount * ISNULL(@LoyaltyPointsPerCurrency,0)

		UPDATE SalesLoyaltyCards
			SET TotalPoints		= TotalPoints	  + @LoyalityPoint ,
				RemainingPoints	= RemainingPoints + @LoyalityPoint
		WHERE CustID		= @CustID
		  AND CardStatusID	= 'Active'

		--##### Execute Validation Procedure : which check if the receipt amount from customer is greater than invoice amount at Non-Cash Receipt Method
		EXECUTE RetailSalesInvoices_Validation @ID , @LanguageID

		--####### Update Status
		UPDATE RetailSalesInvoices
			SET SalesInvoiceStatusID = 'UnderDelivery'
		WHERE ID = @ID
		  AND ISNULL(@CashOnDelivery,0) = 1

		UPDATE RetailSalesInvoices
			SET SalesInvoiceStatusID = 'Printed'
		WHERE ID = @ID
		  AND ISNULL(@CashOnDelivery , 0) = 0
		  --AND DeliveryDate				IS NOT NULL

	END

END


-- SQL_STORED_PROCEDURE RetailSalesInvoices_Print_POS

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
Create PROCEDURE [dbo].[RetailSalesInvoices_Print_POS]
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@StatusID							VARCHAR(50)			DECLARE @RetailSalesInvoiceID						INT
	DECLARE @SalesInvoiceID						INT					DECLARE @CustID										INT
	DECLARE	@SalesInvoiceDate					DATE

	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@TaxGroupID								INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								DECIMAL(18,6)
	DECLARE	@Amount_Trans						DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount_Trans				DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount_Trans			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount_Trans	DECIMAL(18,6)		
	DECLARE	@TransID							INT
	DECLARE @DeliveryDate						DATETIME			DECLARE @DeliveryTime								DATETIME
	DECLARE	@Amount_Details						DECIMAL(18,6)		DECLARE @Qty_Details								DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT					DECLARE	@TotalAmount_Details						DECIMAL(18,6)
	DECLARE @TotalReceiptAmount					DECIMAL(18,6)		DECLARE @CashOnDelivery								BIT	
	DECLARE	@PromotionDiscount_Trans			DECIMAL(18,6)		DECLARE	@PromotionDiscountPercentage_Trans			DECIMAL(18,6)
	DECLARE	@TotalPromotion_Trans				DECIMAL(18,6)		DECLARE	@DiscountTotal_Trans						DECIMAL(18,6)
	DECLARE @LoyalityPoint						INT					DECLARE @LoyaltyPointsPerCurrency					INT						
	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal								DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)				
	DECLARE	@TotalTax							DECIMAL(18,6)		DECLARE	@NetTotalAfterTax							DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)	
	DECLARE @CustomerPaymentMethod				INT
	DECLARE @PaymentType						VARCHAR(50)			
	DECLARE	@CreatedSource						VARCHAR(500)	
	DECLARE	@ErrorMessage						VARCHAR(500)		DECLARE	@Count										INT
	DECLARE @CustLocationID						INT
	DECLARE	@TransCountPaymentID				INT					DECLARE	@TotalPayment								DECIMAL(18,6)
	DECLARE	@DifferanceAmount					DECIMAL(18,6)		DECLARE	@CashReturnedAmount							DECIMAL(18,6)
	DECLARE	@CashReceiptAmount					DECIMAL(18,6)		DECLARE	@ActualAmount								DECIMAL(18,6)

	SELECT	@RetailSalesInvoiceID	= RSI.ID					, 
			@StatusID				= RSI.SalesInvoiceStatusID	,
			@SalesInvoiceDate		= RSI.SalesInvoiceDate		, 	
			@CustID					= RSI.CustID				,
			@CashOnDelivery			= RSI.CashOnDelivery		,
			@DeliveryDate			= RSI.DeliveryDate			,
			@DeliveryTime			= RSI.DeliveryTime			,
			@PaymentType			= RP.PaymentType			,
			@CurrencyID				= RSI.CurrencyID			,
			@NetTotalAfterTax		= RSI.NetTotalAfterTax		, 
			@CustomerPaymentMethod	= C.PaymentTermID			,
			@CreatedSource			= RSI.CreatedSource
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP	ON RP.RetailSalesInvoiceID = RSI.ID
		INNER JOIN CustTable C		ON C.ID = RSI.CustID
	WHERE RSI.ID = @ID

	SET @CustLocationID = (SELECT TOP 1 ID  FROM CustLocations WHERE DefaultLocation = 1 and CustID = @CustID)

	SELECT @LoyaltyPointsPerCurrency = LoyaltyPointsPerCurrency
		FROM RetailParameter
	WHERE ID = 1

	IF @StatusID = 'Created'
	BEGIN
		--###### VALIDATION(1) :  Check if select cash on delivery, then customer should not be cash customer ###
		SET @TotalReceiptAmount = 0

		SELECT @TotalReceiptAmount = SUM(Amount)
			FROM RetailPayments 
		WHERE RetailSalesInvoiceID = @ID

		IF isnull(@TotalReceiptAmount,0) < @NetTotalAfterTax AND @CustomerPaymentMethod = 1 AND ISNULL(@CashOnDelivery,0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! This Customer is Cash Customer, Can not pay partially of the invoice amount' 
			ELSE
				IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً! العميل المختار من نوع الدفع نقداً، لا يمكن دفع جزء من مبلغ الفاتورة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		----####### VALIDATION(2) :  Check if there is remaining amount once the selected customer is cash customer  ###
		--IF ISNULL(@CashOnDelivery,0) = 1 and  ISNULL(@CustomerPaymentMethod,0) = 1
		--BEGIN
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'Sorry ! This Customer is Cash Customer, Can not Pay on Delivery.' 
		--	ELSE 
		--		IF @LanguageID = 2
		--	SET @ErrorMessage = 'عذراً! العميل المختار من نوع الدفع نقداً ' 

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN
		--END

		--####### VALIDATION(3) :  Check if select cash on delivery and does not select delivery date ###
		IF ISNULL(@CashOnDelivery,0) = 1 AND @DeliveryDate IS NULL AND @CreatedSource IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry ! You Should Chose Delivery Date' 
			ELSE 
				IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً! يجب اختيار تاريخ التسليم ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
		

		ELSE IF ISNULL(@CashOnDelivery,0) = 1 AND  @CreatedSource IS NULL
		BEGIN
			INSERT INTO RetailSalesDelivery
				(	CompanyID			, SalesDeliveryDate		, SalesDeliveryStatusID		, RetailSalesInvoiceID		, CustID				, CustLocationID	,
					VehicleID			, DriverID				, Amount					, CurrencyID				, CashOnDelivery		, CreatedUser		, 
					CreatedDate			, PostedUser			, PostedDate				, Note						, SalesDeliveryTime		)
			VALUES 
				(	@CompanyID			, @DeliveryDate			,'Created'					, @ID						, @CustID				, @CustLocationID	, 
					NULL				, NULL					, @NetTotalAfterTax			, @CurrencyID				, 1						, @USERID			, 
					GETDATE()			, NULL					, NULL						, NULL						, @DeliveryTime			)
		END 

		ELSE IF @DeliveryDate IS NOT NULL
		BEGIN
			INSERT INTO RetailSalesDelivery
				(	CompanyID			, SalesDeliveryDate		, SalesDeliveryStatusID		, RetailSalesInvoiceID		, CustID				, CustLocationID	,
					VehicleID			, DriverID				, Amount					, CurrencyID				, CashOnDelivery		, CreatedUser		, 
					CreatedDate			, PostedUser			, PostedDate				, Note						)
			VALUES 
				(	@CompanyID			, @DeliveryDate			,'Created'					, @ID						, @CustID				, @CustLocationID	, 
					NULL				, NULL					, 0							, @CurrencyID				, 0						, @USERID			, 
					GETDATE()			, NULL					, NULL						, NULL						)
		END 
		---- ######## Calculation of Returned and receipt amount ########
		SELECT  @TransCountPaymentID =  Count(ID) 
			FROM RetailPayments 
		WHERE RetailSalesInvoiceID = @ID
		AND PaymentType = 'Cash'

		------ VALIDATION(1): If There is cash payment
		IF @TransCountPaymentID = 1
		BEGIN
			SET @TotalPayment		= ( SELECT SUM(Amount) 
											FROM RetailPayments 
										WHERE RetailSalesInvoiceID = @ID)

			SET @DifferanceAmount	= @TotalPayment - @NetTotalAfterTax

			IF  @DifferanceAmount   > 0
			BEGIN 
				SET @CashReturnedAmount = @DifferanceAmount
				SET @CashReceiptAmount	= (SELECT Amount FROM RetailPayments WHERE RetailSalesInvoiceID = @ID AND PaymentType = 'Cash')
				SET @ActualAmount		= @CashReceiptAmount - @CashReturnedAmount

				------ VALIDATION(1.1): If There is cash payment But returned amount is more than the 
				--Cash Amount that the customer paid to cashier
				IF @ActualAmount > 0
				BEGIN
					UPDATE RetailPayments
						SET Amount				= @ActualAmount			,
							CashReceiptAmount	= @CashReceiptAmount	,
							CashReturnedAmount	= @CashReturnedAmount
					WHERE RetailSalesInvoiceID = @ID 
					AND PaymentType = 'Cash'
				END 
			END
		END
		
		--####### Loyalty point should increased according to the amount and loyalty point per currency
		SET @LoyalityPoint = @TotalReceiptAmount * ISNULL(@LoyaltyPointsPerCurrency,0)

		UPDATE SalesLoyaltyCards
			SET TotalPoints		= TotalPoints	  + @LoyalityPoint ,
				RemainingPoints	= RemainingPoints + @LoyalityPoint
		WHERE CustID		= @CustID
		  AND CardStatusID	= 'Active'

		--##### Execute Validation Procedure : which check if the receipt amount from customer is greater than invoice amount at Non-Cash Receipt Method
		EXECUTE RetailSalesInvoices_Validation_POS @ID , @LanguageID

		--####### Update Status 
		UPDATE RetailSalesInvoices
			SET SalesInvoiceStatusID = 'UnderDelivery'
		WHERE ID = @ID
		  AND ISNULL(@CashOnDelivery,0) = 1

		UPDATE RetailSalesInvoices
			SET SalesInvoiceStatusID = 'Printed'
		WHERE ID = @ID
		  AND ISNULL(@CashOnDelivery , 0) = 0
		  --AND DeliveryDate				IS NOT NULL
	END
END



-- SQL_STORED_PROCEDURE RetailSalesInvoices_Reject
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoices_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@SalesInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE @SalesReturnSeqID				INT					DECLARE	@SalesReturnDate					DATE
	DECLARE @SalesInvoiceID					INT					DECLARE @ProductID							INT		
	DECLARE @CustID							INT					
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)								
	DECLARE @Qty							DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@Amount							DECIMAL(18,6)		DECLARE	@DiscountPerUnit					DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax				DECIMAL(18,6)		DECLARE	@ReturnedAmount						DECIMAL(18,6)							
	DECLARE @SiteID							INT					DECLARE @StoreID							INT
	DECLARE @ReturnSite						INT					DECLARE @ReturnStore						INT
	DECLARE @CashierID						INT
	DECLARE	@TransID						INT					DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT	@SalesInvoiceStatusID	= SalesInvoiceStatusID					
		FROM RetailSalesInvoices 
	WHERE ID = @ID

	IF @SalesInvoiceStatusID	IN ('Created','Requested')
	BEGIN
		

		UPDATE RetailSalesInvoices
			SET	SalesInvoiceStatusID	= 'Rejected'			
		WHERE ID = @ID
			
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END




-- SQL_STORED_PROCEDURE RetailSalesInvoices_Validation

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesInvoices_Validation]
	 @RetailsalesInvoice INT , @LanguageID INT
AS
BEGIN

	DECLARE	@StatusID							VARCHAR(50)			DECLARE @RetailSalesInvoiceID						INT
	DECLARE @SalesInvoiceID						INT					DECLARE @CustID										INT
	DECLARE	@SalesInvoiceDate					DATE				DECLARE @Code										VARCHAR(50)	
	DECLARE @RetailSalesInvoicSeq				INT					DECLARE @RetailSalesInvoiceTransID					INT
	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@TaxGroupID									INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								DECIMAL(18,6)
	DECLARE	@Amount_Trans						DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount_Trans				DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount_Trans			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount_Trans	DECIMAL(18,6)		
	DECLARE	@TransID							INT
	DECLARE @DeliveryDate						DATETIME			DECLARE @CashOnDelivery								BIT
	DECLARE	@Amount_Details						DECIMAL(18,6)		DECLARE @Qty_Details								DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT					DECLARE	@TotalAmount_Details						DECIMAL(18,6)

	DECLARE	@PromotionDiscount_Trans			DECIMAL(18,6)		DECLARE	@PromotionDiscountPercentage_Trans			DECIMAL(18,6)
	DECLARE	@TotalPromotion_Trans				DECIMAL(18,6)		DECLARE	@DiscountTotal_Trans						DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal								DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)				
	DECLARE	@TotalTax							DECIMAL(18,6)		DECLARE	@NetTotalAfterTax							DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)	

	DECLARE	@CashReceiptAmount					DECIMAL(18,6)		DECLARE	@CashReturnedAmount							DECIMAL(18,6)
	DECLARE	@TotalPayment						DECIMAL(18,6)		DECLARE	@ActualAmount								DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)

	DECLARE	@Qty								DECIMAL(18,6)		DECLARE	@Amount										DECIMAL(18,6)
	DECLARE @UOMID								INT					DECLARE	@DiscountPerUnit							DECIMAL(18,6)

	DECLARE @ProductID							INT					DECLARE @ProductCode								VARCHAR(50)	
	DECLARE	@CountingTypeID						VARCHAR(50)			DECLARE	@ProductTypeID								VARCHAR(50)

	DECLARE	@SN									VARCHAR(50)			DECLARE @SerialTempID								INT					
	DECLARE	@SerialsCount						INT					

	DECLARE @SerialControlAtSales				BIT					DECLARE @BatchControlAtSales						BIT

	DECLARE @BatchCode							VARCHAR(50)			DECLARE	@BatchTempID								INT		
	DECLARE	@BatchesQty							DECIMAL(18,6)

	DECLARE @VoucherID							VARCHAR(50)				
	DECLARE	@CountPaymentID						INT
	DECLARE	@CountCashPayment					INT

	DECLARE @TransCount							INT					DECLARE	@ErrorMessage								VARCHAR(500)		
	DECLARE @CreatedSource						VARCHAR(50)	

	SELECT	@RetailSalesInvoiceID	= ID					, 
			@StatusID				= SalesInvoiceStatusID	,
			@SalesInvoiceDate		= SalesInvoiceDate		, 
			@DeliveryDate			= DeliveryDate			,	
			@CustID					= CustID				,
			@Code					= Code					,
			@NetTotalAfterTax		= NetTotalAfterTax		,
			@CreatedSource			= CreatedSource
		FROM RetailSalesInvoices
	WHERE ID = @RetailsalesInvoice

	------ VALIDATION (1) : If total payment > Invoice amount and the payment cash is not cash(whatever Card, Coupon, Loyalty .. ) 

	SET @CountPaymentID = 0

	SELECT @CountPaymentID = COUNT(ID) 
		FROM RetailPayments 
	WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID

	SET @CountCashPayment = 0

	SELECT @CountCashPayment = COUNT(ID) 
		FROM RetailPayments 
	WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
	  AND ReceiptMethodTypeID	= 'Cash'

	SET @TotalPayment = ISNULL((SELECT SUM(Amount) 
									FROM RetailPayments 
								WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID ) , 0 )

	IF	ISNULL(@CountPaymentID,0)	= 0  
	AND @DeliveryDate				IS NULL
	BEGIN

		SET @ErrorMessage = 'Sorry! There is no Payment Method , please fill it.'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لطفاً! لم يتم تحديد طريقة دفع ، يرجى ملؤها' 

		RAISERROR(@ErrorMessage, 18 , 1 )
		RETURN

	END

	IF ISNULL(@CountPaymentID,0) > 0 
	BEGIN 

		IF	ISNULL(@CountCashPayment,0)	= 0 
		AND @TotalPayment				> @NetTotalAfterTax
		BEGIN

			SET @ErrorMessage = 'Sorry! The Non-Cash Receipt amount from the customer is greater than the amount of the invoice'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لطفاً! المبلغ المستلم(غير النقدي)  من العميل أكبر من مبلغ الفاتورة'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		IF ISNULL(@CountCashPayment,0) > 1
		BEGIN

			SET @ErrorMessage = 'Sorry! You Entered More than one cash Payment'

			IF @LanguageID = 2
				SET @ErrorMessage = ' عذراَ! لقد ادخلت الدفع نقداً اكثر من مرة واحدة'

			RAISERROR(@ErrorMessage,18,1)
			RETURN

		END	

	END

	---- ### #### Serial VALIDATION ### ### --
	IF ISNULL(@CreatedSource,'') <> 'TrioPlaza'
	BEGIN

		DECLARE RetailSalesInvoiceTrans CURSOR FOR
			SELECT	ID					,
					ProductID			, Qty			, UOMID						,
					Amount				, CurrencyID	, NetTotalBeforeDiscount	,
					DiscountPerUnit		, DiscountTotal	, NetTotalAfterDiscount		,
					NetTotalAfterTax	, TaxAmount		, ExchangeRate				, MainCurrencyID
				FROM RetailSalesInvoiceTrans
					WHERE RetailSalesInvoiceID = @RetailsalesInvoice
						ORDER BY ID

		OPEN RetailSalesInvoiceTrans
		FETCH NEXT FROM RetailSalesInvoiceTrans INTO 
					@RetailSalesInvoiceTransID	,
					@ProductID					, @Qty					, @UOMID					, 
					@Amount						, @CurrencyID			, @NetTotalBeforeDiscount	, 
					@DiscountPerUnit			, @DiscountTotal		, @NetTotalAfterDiscount	, 
					@NetTotalAfterTax			, @TaxAmount			, @ExchangeRate				, @MainCurrencyID

		WHILE @@FETCH_STATUS = 0 
		BEGIN

			SET @BatchControlAtSales	= 0
			SET @SerialControlAtSales	= 0

			SELECT	@ProductCode			= Code									,
					@ProductTypeID			= ProductTypeID							,
					@BatchControlAtSales	= ISNULL(BatchControlAtSales	, 0)	,
					@SerialControlAtSales	= ISNULL(SerialControlAtSales	, 0)
				FROM InvProducts
			WHERE ID = @ProductID

			IF @SerialControlAtSales = 1
			BEGIN

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM RetailSalesInvoiceTransSerials
				WHERE RetailSalesInvoiceID		= @RetailsalesInvoice
				  AND RetailSalesInvoiceTransID	= @RetailSalesInvoiceTransID
				  AND ProductID					= @ProductID

				IF ISNULL(@TransCount,0) = 0
				BEGIN

					SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
												+ ' Should Have Serials.'

					IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
												+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

				SELECT @SerialsCount = COUNT(ID)
					FROM RetailSalesInvoiceTransSerials
				WHERE RetailSalesInvoiceID		= @RetailsalesInvoice
				  AND RetailSalesInvoiceTransID	= @RetailSalesInvoiceTransID
				  AND ProductID					= @ProductID

				IF @SerialsCount <> @Qty
				BEGIN

					SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
												+ ' Should be Same Serials Count.'

					IF @LanguageID = 2
						SET @ErrorMessage = 'كمية المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
												+ ' لابد ان تساوي كمية التسلسل خاصته'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

			END

			IF @BatchControlAtSales = 1
			BEGIN

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM RetailSalesInvoiceTransBatches
				WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
				  AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID
				  AND ProductID					= @ProductID

				IF ISNULL(@TransCount ,0) = 0
				BEGIN

					SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) + ' Should Have Batch'

					IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) + ' لابد من وجود رقم الباتش خاصته'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

				SET @BatchesQty = 0

				SELECT @BatchesQty = ISNULL(SUM(Qty) , 0 ) 
					FROM RetailSalesInvoiceTransBatches
				WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
				  AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID
				  AND ProductID					= @ProductID

				IF @BatchesQty <> @Qty 
				BEGIN

					SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), @RetailSalesInvoiceTransID) 
												+ ' Should be same batches MainUOM Qty.'

					IF @LanguageID = 2
						SET @ErrorMessage = 'كمية المنتج بالوحدة الاساسية فى الصف : ' + CONVERT(VARCHAR(10), @RetailSalesInvoiceTransID) 
												+ ' لابد ان تساوي كمية الباتش خاصته'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

			END

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO 
					@RetailSalesInvoiceTransID	,
					@ProductID					, @Qty					, @UOMID					, 
					@Amount						, @CurrencyID			, @NetTotalBeforeDiscount	, @DiscountPerUnit	, @DiscountTotal	, 
					@NetTotalAfterDiscount		, @NetTotalAfterTax		, @TaxAmount				, 
					@ExchangeRate				, @MainCurrencyID		

		END

		CLOSE RetailSalesInvoiceTrans
		DEALLOCATE RetailSalesInvoiceTrans

	END

END


-- SQL_STORED_PROCEDURE RetailSalesInvoices_Validation_POS

-- =============================================
-- Author:		<Ali,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesInvoices_Validation_POS]
	 @RetailsalesInvoice INT , @LanguageID INT
AS
BEGIN

	DECLARE	@StatusID							VARCHAR(50)			DECLARE @RetailSalesInvoiceID						INT
	DECLARE @SalesInvoiceID						INT					DECLARE @CustID										INT
	DECLARE	@SalesInvoiceDate					DATE				DECLARE @Code										VARCHAR(50)	
	DECLARE @RetailSalesInvoicSeq				INT					DECLARE @RetailSalesInvoiceTransID					INT
	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@TaxGroupID									INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								DECIMAL(18,6)
	DECLARE	@Amount_Trans						DECIMAL(18,6)		DECLARE @NetTotalAfterDiscount_Trans				DECIMAL(18,6)
	DECLARE	@MainCurrencyAmount_Trans			DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterDiscount_Trans	DECIMAL(18,6)		
	DECLARE	@TransID							INT
	DECLARE @DeliveryDate						DATETIME			DECLARE @CashOnDelivery								BIT
	DECLARE	@Amount_Details						DECIMAL(18,6)		DECLARE @Qty_Details								DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT					DECLARE	@TotalAmount_Details						DECIMAL(18,6)

	DECLARE	@PromotionDiscount_Trans			DECIMAL(18,6)		DECLARE	@PromotionDiscountPercentage_Trans			DECIMAL(18,6)
	DECLARE	@TotalPromotion_Trans				DECIMAL(18,6)		DECLARE	@DiscountTotal_Trans						DECIMAL(18,6)

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal								DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)				
	DECLARE	@TotalTax							DECIMAL(18,6)		DECLARE	@NetTotalAfterTax							DECIMAL(18,6)
	DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)	

	DECLARE	@CashReceiptAmount					DECIMAL(18,6)		DECLARE	@CashReturnedAmount							DECIMAL(18,6)
	DECLARE	@TotalPayment						DECIMAL(18,6)		DECLARE	@ActualAmount								DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)

	DECLARE	@Qty								DECIMAL(18,6)		DECLARE	@Amount										DECIMAL(18,6)
	DECLARE @UOMID								INT					DECLARE	@DiscountPerUnit							DECIMAL(18,6)

	DECLARE @ProductID							INT					DECLARE @ProductCode								VARCHAR(50)	
	DECLARE	@CountingTypeID						VARCHAR(50)			DECLARE	@ProductTypeID								VARCHAR(50)

	DECLARE	@SN									VARCHAR(50)			DECLARE @SerialTempID								INT					
	DECLARE	@SerialsCount						INT					

	DECLARE @SerialControlAtSales				BIT					DECLARE @BatchControlAtSales						BIT

	DECLARE @BatchCode							VARCHAR(50)			DECLARE	@BatchTempID								INT		
	DECLARE	@BatchesQty							DECIMAL(18,6)

	DECLARE @VoucherID							VARCHAR(50)				
	DECLARE	@CountPaymentID						INT
	DECLARE	@CountCashPayment					INT

	DECLARE @TransCount							INT					DECLARE	@ErrorMessage								VARCHAR(500)		
	DECLARE @CreatedSource						VARCHAR(50)	

	SELECT	@RetailSalesInvoiceID	= ID					, 
			@StatusID				= SalesInvoiceStatusID	,
			@SalesInvoiceDate		= SalesInvoiceDate		, 
			@DeliveryDate			= DeliveryDate			,	
			@CustID					= CustID				,
			@Code					= Code					,
			@NetTotalAfterTax		= NetTotalAfterTax		,
			@CreatedSource			= CreatedSource
		FROM RetailSalesInvoices
	WHERE ID = @RetailsalesInvoice

	------ VALIDATION (1) : If total payment > Invoice amount and the payment cash is not cash(whatever Card, Coupon, Loyalty .. ) 

	SET @CountPaymentID = 0

	SELECT @CountPaymentID = Count(ID) 
		FROM RetailPayments 
	WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
	
	SET @CountCashPayment = 0

	SELECT @CountCashPayment =  Count(ID) 
		FROM RetailPayments 
	WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID
	  AND PaymentType			= 'Cash'

	SET @TotalPayment = isnull(( SELECT SUM(Amount) FROM RetailPayments WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID), 0)

	IF ISNULL(@CountPaymentID,0) = 0  and ISNULL(@DeliveryDate,0) = 1
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry! There is no Payment Method , please fill it.'
	
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لطفاً! لم يتم تحديد طريقة دفع ، يرجى ملؤها' 
	
		RAISERROR(@ErrorMessage, 18 , 1 )
		RETURN
	END
		
	IF @CountPaymentID > 0 
	BEGIN 

		--IF @CountCashPayment = 0 AND @TotalPayment > @NetTotalAfterTax
		--BEGIN
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'Sorry! The Non-Cash Receipt amount from the customer is greater than the amount of the invoice'
		
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = 'لطفاً! المبلغ المستلم(غير النقدي)  من العميل أكبر من مبلغ الفاتورة' 
		
		--	RAISERROR(@ErrorMessage, 18 , 1 )
		--	RETURN
		--END
			

		IF @CountCashPayment > 1
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! You Entered More than one cash Payment'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' عذراَ! لقد ادخلت الدفع نقداً اكثر من مرة واحدة'

			RAISERROR(@ErrorMessage,18,1)
			RETURN
		END	
	END

	---- ### #### Serial VALIDATION ### ### --
	IF ISNULL(@CreatedSource,'') <> 'TrioPlaza'
	BEGIN
		DECLARE RetailSalesInvoiceTrans CURSOR FOR
		SELECT ID						,
				ProductID				, Qty				, UOMID				, 
				Amount					, CurrencyID		, NetTotalBeforeDiscount, DiscountPerUnit	, DiscountTotal		, 
				NetTotalAfterDiscount	, NetTotalAfterTax	, TaxAmount				,
				ExchangeRate			, MainCurrencyID					
			FROM RetailSalesInvoiceTrans
				WHERE RetailSalesInvoiceID = @RetailsalesInvoice
			ORDER BY ID

			OPEN RetailSalesInvoiceTrans

			FETCH NEXT FROM RetailSalesInvoiceTrans INTO 
						@RetailSalesInvoiceTransID	,
						@ProductID					, @Qty					, @UOMID					, 
						@Amount						, @CurrencyID			, @NetTotalBeforeDiscount	, @DiscountPerUnit	, @DiscountTotal	, 
						@NetTotalAfterDiscount		, @NetTotalAfterTax		, @TaxAmount				, 
						@ExchangeRate				, @MainCurrencyID		
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN
				
				SET @BatchControlAtSales		= 0
				SET @SerialControlAtSales		= 0
				
				SELECT	@ProductCode				= Code										,
						@ProductTypeID				= ProductTypeID								,
						@BatchControlAtSales		= ISNULL(BatchControlAtSales		, 0)	,
						@SerialControlAtSales		= ISNULL(SerialControlAtSales		, 0)
					FROM InvProducts
				WHERE ID = @ProductID

				IF @SerialControlAtSales = 1
				BEGIN
					
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM RetailSalesInvoiceTransSerials
					WHERE RetailSalesInvoiceID			= @RetailsalesInvoice
					  AND RetailSalesInvoiceTransID		= @RetailSalesInvoiceTransID

					IF ISNULL(@TransCount,0) = 0
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
													+ ' Should Have Serials.'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
													+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN
					END

					SELECT @SerialsCount = COUNT(ID)
						FROM RetailSalesInvoiceTransSerials
					WHERE RetailSalesInvoiceID			= @RetailsalesInvoice
					  AND RetailSalesInvoiceTransID		= @RetailSalesInvoiceTransID
						
					IF @SerialsCount <> @Qty
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
													+ ' Should be Same Serials Count.'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'كمية المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) 
													+ ' لابد ان تساوي كمية التسلسل خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN
					END

				END

				IF @BatchControlAtSales = 1
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM RetailSalesInvoiceTransBatches
					WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
					  AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID

					IF ISNULL(@TransCount ,0) = 0
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) + ' Should Have Batch'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @RetailSalesInvoiceTransID) + ' لابد من وجود رقم الباتش خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN
					END
						
					SET @BatchesQty			= 0
					
					SELECT @BatchesQty = ISNULL(SUM(Qty) , 0 ) 
						FROM RetailSalesInvoiceTransBatches
					WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
					  AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID
						
					IF @BatchesQty <> @Qty 
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), @RetailSalesInvoiceTransID) 
													+ ' Should be same batches MainUOM Qty.'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'كمية المنتج بالوحدة الاساسية فى الصف : ' + CONVERT(VARCHAR(10), @RetailSalesInvoiceTransID) 
													+ ' لابد ان تساوي كمية الباتش خاصته'

						RAISERROR (@ErrorMessage, 18, 2)
						RETURN
					END

				END
						

				FETCH NEXT FROM RetailSalesInvoiceTrans INTO 
						@RetailSalesInvoiceTransID	,
						@ProductID					, @Qty					, @UOMID					, 
						@Amount						, @CurrencyID			, @NetTotalBeforeDiscount	, @DiscountPerUnit	, @DiscountTotal	, 
						@NetTotalAfterDiscount		, @NetTotalAfterTax		, @TaxAmount				, 
						@ExchangeRate				, @MainCurrencyID		
			END

			CLOSE RetailSalesInvoiceTrans
			DEALLOCATE RetailSalesInvoiceTrans
	END
END


-- SQL_STORED_PROCEDURE RetailSalesInvoices_Void
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoices_Void] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@SalesInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE	@UserRoleID						INT					DECLARE	@ErrorMessage						VARCHAR(250)
	DECLARE	@AllowVoid						BIT	
		
	

	SELECT @UserRoleID = UserRoleID
		FROM RetailUserPOS 
	WHERE UserID = @UserID

	SELECT @AllowVoid = ISNULL(AllowVoid,0)
		FROM RetailUserRoles
	WHERE ID = @UserRoleID

	IF @AllowVoid = 0
	BEGIN 
		IF @LanguageID = 2
			SET @ErrorMessage = ' لا يمكنك الغاء فاتورة '
		ELSE 
			SET @ErrorMessage = 'You do not have permission to avoid invoice'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	ELSE 
	BEGIN
		UPDATE RetailSalesInvoices
			SET SalesInvoiceStatusID = 'Voided'
		WHERE ID = @ID
	END 
END




-- SQL_STORED_PROCEDURE RetailSalesInvoicesPrint_PostAutomatic_old

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- Don't pass MenuID to This Procedure
-- =============================================
CREATE PROCEDURE [dbo].[RetailSalesInvoicesPrint_PostAutomatic] 
 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @RetailSalesInvoiceID		INT						DECLARE @CustID							INT
	DECLARE	@StatusID					VARCHAR(50)
			
	DECLARE @SalesInvoiceID				INT						DECLARE	@SalesInvoiceDate				DATE
	DECLARE	@SalesInvoiceTransID		INT						DECLARE	@Seq_Trans				INT	
	
	DECLARE	@TaxAmount_SalesInvoice		DECIMAL(18, 6)			DECLARE	@TaxAmount_RetailSalesInvoice	DECIMAL(18, 6)
	DECLARE @VoucherID					VARCHAR(50)				DECLARE @ErrorMessage					VARCHAR(500)
	
	DECLARE	@RetailSAlesInvoiceTrans	INT

	-----LOAD RETAIL SALESINVOICE DATA
	SELECT  @RetailSalesInvoiceID		= ID					,	
			@CompanyID					= CompanyID				, 
			@SalesInvoiceDate			= SalesInvoiceDate		,
			@StatusID					= SalesInvoiceStatusID	, 	
			@CustID						= CustID						
		FROM RetailSalesInvoices
	WHERE ID = @ID

	IF @StatusID = 'Printed'
	BEGIN
 
		EXECUTE RetailSalesInvoices_PostAutomatic	@MenuID						, @RetailSalesInvoiceID	, 
													@SalesInvoiceID	 OUTPUT		, @VoucherID	OUTPUT	,
													@CompanyID					, @UserID				, 
													@LanguageID					
															
		UPDATE RetailSalesInvoices
			SET SalesInvoiceID		= @SalesInvoiceID	,
				LedgerVoucherID		= @VoucherID
		WHERE ID = @RetailSalesInvoiceID
		
		DECLARE SalesInvoiceTrans CURSOR FOR 
			SELECT ID
				FROM RetailSalesInvoiceTrans
			WHERE SalesInvoiceID = @SalesInvoiceID
				
		OPEN SalesInvoiceTrans 
		FETCH NEXT FROM SalesInvoiceTrans INTO @SalesInvoiceTransID
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			UPDATE RetailSalesInvoiceTrans
			SET SalesInvoiceID			= @SalesInvoiceID		,
				SalesInvoiceTransID		= @SalesInvoiceTransID
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoiceID			

			SELECT @TaxAmount_SalesInvoice  = ISNULL(TaxAmount,0)
				FROM LedgerTaxTransactions
			WHERE ReferenceRecordID			= @SalesInvoiceID	
			  AND ReferenceRecordTransID	= @SalesInvoiceTransID		
			  AND ReferenceType				= 'SI'

			SELECT @TaxAmount_RetailSalesInvoice  = ISNULL(TaxAmount,0)
				FROM LedgerTaxTransactions
			WHERE ReferenceRecordID			= @RetailSalesInvoiceID	
			  AND ReferenceRecordTransID	IN (SELECT ID FROM RetailSalesInvoiceTrans WHERE SalesInvoiceID			= @SalesInvoiceID	
																						 AND SalesInvoiceTransID	= @SalesInvoiceTransID	)		
			  AND ReferenceType				= 'RSI'


			IF @TaxAmount_SalesInvoice <> @TaxAmount_RetailSalesInvoice
			BEGIN
		
				IF @LanguageID = 1
					SET @ErrorMessage = 'Tax Amount in Retail Sales Invoice Not equal Tax Amount in Sales Invoice ' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة الضريبة في فاتورة مبيعات التجزئة لا تساوي قية الضريبة في فاتورة المبيعات' 

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			UPDATE LedgerTaxTransactions
				SET StatusID			= 'Ignored'				,
					TaxTransactionID	= (SELECT ID FROM LedgerTaxTransactions WHERE ReferenceRecordID			= @SalesInvoiceID	
																				  AND ReferenceRecordTransID	= @SalesInvoiceTransID		
																				  AND ReferenceType				= 'SI'					)
			WHERE ReferenceRecordID			= @RetailSalesInvoiceID	
			  AND ReferenceRecordTransID	IN (SELECT ID FROM RetailSalesInvoiceTrans WHERE SalesInvoiceID			= @SalesInvoiceID	
																						 AND SalesInvoiceTransID	= @SalesInvoiceTransID	)		
			  AND ReferenceType				= 'RSI'
			
			FETCH NEXT FROM SalesInvoiceTrans INTO @SalesInvoiceTransID
			
		END 
		CLOSE SalesInvoiceTrans 
		DEALLOCATE SalesInvoiceTrans

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Printed' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطبوعة' 

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
		
END



-- SQL_STORED_PROCEDURE RetailSalesInvoicesPromotionLogs_CreateAutomatic

CREATE PROCEDURE[dbo].[RetailSalesInvoicesPromotionLogs_CreateAutomatic] 
	@SalesInvoiceID				INT					, @SalesInvoiceStatusID			VARCHAR(250)		,
	@SalesInvoiceDate			DATETIME			, @DiscountTotal				INT					,
	@DescriptionEn				VARCHAR(250)		, @DescriptionAr				VARCHAR(250)		, 
	@SiteID						INT					, @StoreID						INT					, 
	@PromoDiscount				DECIMAL(18,8)		, @TotalTax						DECIMAL(18,8)		,
	@NetTotalBeforeDiscount		DECIMAL(18,8)		, @PromoDiscountPercent			DECIMAL(18,8)		,
	@DiscountTransTotal			DECIMAL(18,8)		, @NetTotalAfterDiscount		DECIMAL(18,8)		,
	@NetTotalAfterTax			DECIMAL(18,8)		, 
	@Temp1						INT					, @Temp2						INT					,
	@Temp3						INT					, @Temp4						INT					,
	@PromotionID				INT					, @Temp6						INT					,
	@Note						NVARCHAR(500)		, 
	@CompanyID					INT					, @LanguageID					INT					,
	@UserID						INT					, @CreatedDate					DATETIME					
					

AS
BEGIN

	DECLARE @SalesInvoiceLogID		INT
	DECLARE @ErrorMessage			VARCHAR(250)
	
	INSERT INTO RetailSalesInvoicesPromotionLogs
        (	CompanyID				, SalesInvoiceDate		, SalesInvoiceStatusID		, DescriptionEn				, 
			DescriptionAr			, SiteID				, StoreID					, NetTotalBeforeDiscount	, 
			DiscountTransTotal		, PromoDiscountPercent	, PromoDiscount				, DiscountTotal				, 
			NetTotalAfterDiscount	, TotalTax				, NetTotalAfterTax			, SalesInvoiceID			, 
			CreatedUser				, CreatedDate			, Note						, RatilPromotionID
		)
	VALUES        
		(	@CompanyID				, @SalesInvoiceDate		, @SalesInvoiceStatusID		, @DescriptionEn				, 
			@DescriptionAr			, @SiteID				, @StoreID					, @NetTotalBeforeDiscount		, 
			@DiscountTransTotal		, @PromoDiscountPercent	, @PromoDiscount			, @DiscountTotal				, 
			@NetTotalAfterDiscount	, @TotalTax				, @NetTotalAfterTax			, @SalesInvoiceID				, 
			@UserID					, GETDATE()				, @Note						, @PromotionID
		)
	

	SET @SalesInvoiceLogID = SCOPE_IDENTITY()

	IF @SalesInvoiceLogID IS NULL
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = ' Sales Invoice Log is not genereate '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' Sales Invoice Log is not genereate  '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE RetailSalesInvoicesRpt_Create

CREATE PROCEDURE[dbo].[RetailSalesInvoicesRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE
	
	DECLARE	@Companies							VARCHAR(MAX)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr				VARCHAR(MAX)				
	
	DECLARE @CustGroups							VARCHAR(MAX)
	DECLARE @CustGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @CustGroupsDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @Customers							VARCHAR(MAX)
	DECLARE @CustomersDescriptionEn				VARCHAR(MAX)		DECLARE @CustomersDescriptionAr				VARCHAR(MAX)					
	
	DECLARE	@SalesMans							VARCHAR(MAX)
	DECLARE @SalesMansDescriptionEn				VARCHAR(MAX)		DECLARE @SalesMansDescriptionAr				VARCHAR(MAX)

	DECLARE @SalesInvoiceStatus					VARCHAR(MAX)
	DECLARE @SalesInvoiceStatusDescriptionEn	VARCHAR(MAX)		DECLARE @SalesInvoiceStatusDescriptionAr	VARCHAR(MAX)					
	
	DECLARE @ProductGroups						VARCHAR(MAX)
	DECLARE @ProductGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @ProductGroupsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Products							VARCHAR(MAX)
	DECLARE @ProductsDescriptionEn				VARCHAR(MAX)		DECLARE @ProductsDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Sites								VARCHAR(MAX)
	DECLARE @SitesDescriptionEn					VARCHAR(MAX)		DECLARE @SitesDescriptionAr					VARCHAR(MAX)
	
	DECLARE @Stores								VARCHAR(MAX)
	DECLARE @StoresDescriptionEn				VARCHAR(MAX)		DECLARE @StoresDescriptionAr				VARCHAR(MAX)

	DECLARE	@SalesOrderID						INT					DECLARE	@SalesDeliveryID					INT
	DECLARE	@SalesInvoiceID						INT

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @OrgID								INT					DECLARE @POS								INT

	UPDATE RetailSalesInvoicesRpt
		SET CompanyID	=	@CompanyID				
	WHERE ID = @ID

	-- Delete temp table
	DELETE FROM RetailSalesInvoicesTemp
		WHERE RptID = @ID
		
	-- Set Values	
	SELECT	@PeriodRangeID		= PeriodRangeID			,
			@FromDate			= FromDate				, @ToDate			= ToDate				,
			@Companies			= Companies				,
			@CustGroups			= CustGroups			, @Customers		= Customers				,
			@SalesMans			= SalesMans				,
			@SalesInvoiceStatus	= SalesInvoiceStatus	,	
			@ProductGroups		= ProductGroups			, @Products			= Products				,
			
			@SalesOrderID		= SalesOrderID			, @SalesDeliveryID	= SalesDeliveryID		,
			@SalesInvoiceID		= SalesInvoiceID		,
			@Sites				= Sites					, @Stores			= Stores				,
			@OrgID				= OrgID					, 
			@POS				= POS		
			
		FROM RetailSalesInvoicesRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #SalesinvoicesCompanies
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
												FROM #SalesinvoicesCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesinvoicesCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--### CustGroups
	SELECT @ID AS RptID , ID AS CustGroupID , DescriptionEn , DescriptionAr INTO #SalesinvoicesCustGroups
		FROM CustGroups
	WHERE @CustGroups LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @CustGroups LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @CustGroups LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @CustGroups LIKE			CONVERT(VARCHAR(50) , ID)
	
	IF ISNULL(@CustGroups , '') = ''
	BEGIN
		SET @CustGroups					= NULL
		SET @CustGroupsDescriptionEn	= 'All'
		SET @CustGroupsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @CustGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SalesinvoicesCustGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CustGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesinvoicesCustGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))	
	END
	
	--### Customers
	SELECT @ID AS RptID , ID AS CustID , DescriptionEn , DescriptionAr INTO #SalesinvoicesCustomers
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
												FROM #SalesinvoicesCustomers
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CustomersDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesinvoicesCustomers
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	


	--### SalesInvoiceStatus
	SELECT @ID AS RptID , ID AS SalesInvoiceStatusID , DescriptionEn , DescriptionAr INTO #SalesinvoicesSalesInvoiceStatus
		FROM SalesInvoiceStatus
	WHERE @SalesInvoiceStatus LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @SalesInvoiceStatus LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @SalesInvoiceStatus LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @SalesInvoiceStatus LIKE			CONVERT(VARCHAR(50) , ID)
	
	IF ISNULL(@SalesInvoiceStatus , '') = ''
	BEGIN
		SET @SalesInvoiceStatus					= NULL
		SET @SalesInvoiceStatusDescriptionEn	= 'All'
		SET @SalesInvoiceStatusDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @SalesInvoiceStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SalesinvoicesSalesInvoiceStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SalesInvoiceStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesinvoicesSalesInvoiceStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	--### @Sites
	SELECT @ID AS RptID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #SalesinvoicesSites
		FROM InvSites
	WHERE @Sites LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Sites LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Sites LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Sites LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@Sites , '') = ''
	BEGIN
		SET @Sites				= NULL
		SET @SitesDescriptionEn = 'All'
		SET @SitesDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @SitesDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #SalesinvoicesSites
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SitesDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #SalesinvoicesSites
										ORDER BY DescriptionEn
										FOR XML PATH(''))
	END

	--### @Stores
	SELECT @ID AS RptID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #SalesinvoicesStores
		FROM InvStores
	WHERE @Stores LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Stores LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Stores LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Stores LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@Stores , '') = ''
	BEGIN
		SET @Stores					= NULL
		SET @StoresDescriptionEn	= 'All'
		SET @StoresDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @StoresDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #SalesinvoicesStores
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @StoresDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #SalesinvoicesStores
										ORDER BY DescriptionEn
										FOR XML PATH(''))
	END
	
	

	--### @ProductGroups
	SELECT @ID AS RptID , ID AS ProductGroupID , DescriptionEn , DescriptionAr INTO #SalesinvoicesProductGroups
		FROM InvProductGroups
	WHERE @ProductGroups LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @ProductGroups LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @ProductGroups LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @ProductGroups LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@ProductGroups , '') = ''
	BEGIN
		SET	@ProductGroups				= NULL
		SET @ProductGroupsDescriptionEn = 'All'
		SET @ProductGroupsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ProductGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #SalesinvoicesProductGroups
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ProductGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #SalesinvoicesProductGroups
												ORDER BY DescriptionEn
												FOR XML PATH(''))
	END

	--### @Products
	SELECT @ID AS RptID , ID AS ProductID , DescriptionEn , DescriptionAr INTO #SalesinvoicesProducts
		FROM InvProducts
	WHERE @Products LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Products LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Products LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Products LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@Products , '') = ''
	BEGIN
		SET @Products				= NULL
		SET @ProductsDescriptionEn	= 'All'
		SET @ProductsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ProductsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SalesinvoicesProducts
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ProductsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesinvoicesProducts
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	UPDATE RetailSalesInvoicesRpt
		SET CustGroupsDescriptionEn				= @CustGroupsDescriptionEn				,
			CustGroupsDescriptionAr				= @CustGroupsDescriptionAr				,
			CustomersDescriptionEn				= @CustomersDescriptionEn				,
			CustomersDescriptionAr				= @CustomersDescriptionAr				,
			SalesMansDescriptionEn				= @SalesMansDescriptionEn				,
			SalesMansDescriptionAr				= @SalesMansDescriptionAr				,
			SalesInvoiceStatusDescriptionEn		= @SalesInvoiceStatusDescriptionEn		,
			SalesInvoiceStatusDescriptionAr		= @SalesInvoiceStatusDescriptionAr		,
			CompaniesDescriptionEn				= @CompaniesDescriptionEn				,
			CompaniesDescriptionAr				= @CompaniesDescriptionAr				,
			SitesDescriptionEn					= @SitesDescriptionEn					, 
			SitesDescriptionAr					= @SitesDescriptionAr					, 
			StoresDescriptionEn					= @StoresDescriptionEn					,
			StoresDescriptionAr					= @StoresDescriptionAr					,
			ProductGroupsDescriptionEn			= @ProductGroupsDescriptionEn			, 
			ProductGroupsDescriptionAr			= @ProductGroupsDescriptionAr			, 
			ProductsDescriptionEn				= @ProductsDescriptionEn				,
			ProductsDescriptionAr				= @ProductsDescriptionAr				,
			POS									= @POS									,
			FromDate							= @FromDate								,
			ToDate								= @ToDate
	WHERE ID = @ID

	INSERT INTO RetailSalesInvoicesTemp
		(	CompanyID								, RptID							,						
			CustGroupDescriptionEn					, CustCode						,					
			CustDescriptionEn						, CustDescriptionAr				,		
			SalesInvoiceCode						, ProductGroupID				,			
			ProductGroupDescriptionEn				, ProductGroupDescriptionAr		,
			ProductCode								,
			ProductDescriptionEn					, ProductDescriptionAr			, 					
			Qty										,						
			ReturnQty								, UOMID							,					
			Amount									, NetTotalBeforeDiscount		,	
			DiscountTotal							, NetTotalAfterDiscount			,	
			TaxAmount								, NetTotalAfterTax				,			
			POS										, 
			SiteID									, SiteDescriptionEn				, SiteDescriptionAR				, 
			StoreID									, StoreDescriptionEn			, StoreDescriptionAr			,
			SalesInvoiceDescriptionEn				, SalesInvoiceDescriptionAr		,
			CasheirID								, ProductID	
		)
	SELECT  RSIT.CompanyID, @ID, 
			CG.DescriptionEn, CT.Code, 
			CT.DescriptionEn AS Expr2, CT.DescriptionAr, 
			RSI.Code AS Expr3, IP.ProductGroupID, 
			IPG.DescriptionEn AS Expr4, IPG.DescriptionAr AS Expr5, 
			IP.Code AS Expr6, 
            IP.DescriptionEn AS Expr7, IP.DescriptionAr AS Expr8, 
			RSIT.Qty, 
			RSIT.ReturnedQty, RSIT.UOMID, 
			RSIT.Amount, RSIT.NetTotalBeforeDiscount, 
			RSIT.DiscountTotal, RSIT.NetTotalAfterDiscount, 
			RSIT.TaxAmount, RSIT.NetTotalAfterTax, 
			RSI.POSID , 
			RSI.SiteID  ,Si.DescriptionEn , Si.DescriptionAr ,
			RSI.StoreID ,St.DescriptionEn , St.DescriptionAr ,
			RSI.DescriptionEn , RSI.DescriptionAr, 
			RSI.CashierID, RSIT.ProductID

		FROM	RetailSalesInvoices AS RSI INNER JOIN
                RetailSalesInvoiceTrans AS RSIT ON RSI.ID = RSIT.SalesInvoiceID INNER JOIN
                RetailUserPOS AS RUPOS ON RSI.ID = RUPOS.ID INNER JOIN
                SalesDivisionPOS AS SDPOS ON RSI.ID = SDPOS.ID INNER JOIN
                CustTable AS CT ON RSI.ID = CT.ID INNER JOIN
                CustGroups AS CG ON CT.CustGroupID = CG.ID INNER JOIN
                InvProducts AS IP ON RSIT.ProductID = IP.ID INNER JOIN
                InvProductGroups AS IPG ON RSI.ID = IPG.ID INNER JOIN
				InvSites	AS	Si	ON RSI.SiteID		= Si.ID	INNER JOIN
				InvStores	AS	St	ON RSI.StoreID		= St.ID	
	WHERE (@Companies					IS NULL 
			OR RSI.CompanyID			IN (SELECT #SalesinvoicesCompanies.CompanyID							FROM #SalesinvoicesCompanies			WHERE RptID = @ID))	
	  AND (@CustGroups					IS NULL 
			OR CG.ID					IN (SELECT #SalesinvoicesCustGroups.CustGroupID							FROM #SalesinvoicesCustGroups			WHERE RptID = @ID))
	  AND (@Customers					IS NULL 
			OR CT.ID					IN (SELECT #SalesinvoicesCustomers.CustID								FROM #SalesinvoicesCustomers			WHERE RptID = @ID))
	  AND (@SalesInvoiceStatus			IS NULL 
			OR RSI.SalesInvoiceStatusID	IN (SELECT #SalesinvoicesSalesInvoiceStatus.SalesInvoiceStatusID	FROM #SalesinvoicesSalesInvoiceStatus	WHERE RptID = @ID))	
	  AND (@ProductGroups				IS NULL 
			OR IPG.ID					IN (SELECT #SalesinvoicesProductGroups.ProductGroupID					FROM #SalesinvoicesProductGroups		WHERE RptID = @ID))		
	  AND (@Products					IS NULL 
			OR IP.ID						IN (SELECT #SalesinvoicesProducts.ProductID								FROM #SalesinvoicesProducts				WHERE RptID = @ID))		
	  AND (@Sites						IS NULL
			OR Si.ID					IN (SELECT #SalesinvoicesSites.SiteID									FROM #SalesinvoicesSites				WHERE RptID = @ID))
	  AND ( @Stores						IS NULL
			OR St.ID					IN (SELECT #SalesinvoicesStores.StoreID									FROM #SalesinvoicesStores				WHERE RptID = @ID))
	  AND RSIT.SalesInvoiceID					= ISNULL( @SalesInvoiceID	, RSIT.SalesInvoiceID				)
	  AND CONVERT(DATE , RSI.SalesInvoiceDate)	>= CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE , RSI.SalesInvoiceDate)	<= CONVERT(DATE , @ToDate)
	  AND RSIT.Qty								> 0
	ORDER BY CT.Code, RSI.SalesInvoiceDate, RSI.Code
UPDATE SalesInvoicesTemp
		SET UOMDescriptionEn = (SELECT DescriptionEn FROM InvUOM WHERE ID = UOMID)
	WHERE RptID = @ID
	
END












-- SQL_STORED_PROCEDURE RetailSalesInvoiceStatusRpt_Create



CREATE PROCEDURE[dbo].[RetailSalesInvoiceStatusRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE
	
	DECLARE	@Companies							VARCHAR(255)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(255)		DECLARE @CompaniesDescriptionAr				VARCHAR(255)
	
	DECLARE	@SalesDivisions						VARCHAR(255)
	DECLARE @SalesDivisionsDescriptionEn		VARCHAR(255)		DECLARE @SalesDivisionsDescriptionAr		VARCHAR(255)

	DECLARE @Cashiers							VARCHAR(255)
	DECLARE @CashiersDescriptionEn				VARCHAR(255)		DECLARE @CashiersDescriptionAr				VARCHAR(255)

	DECLARE @Sites								VARCHAR(255)
	DECLARE @SitesDescriptionEn					VARCHAR(255)		DECLARE @SitesDescriptionAr					VARCHAR(255)
	
	DECLARE @Stores								VARCHAR(255)
	DECLARE @StoresDescriptionEn				VARCHAR(255)		DECLARE @StoresDescriptionAr				VARCHAR(255)
	
	DECLARE @TableID							INT					DECLARE @POS								INT					
	DECLARE @SalesInvoiceStatusID				VARCHAR(255)

	DECLARE	@ErrorMessage						VARCHAR(255)		
		DECLARE @Count							INT
	-- Delete temp table
	DELETE FROM RetailSalesInvoiceStatusTemp
		WHERE RptID = @ID

	-- Set Values	
	SELECT	@PeriodRangeID			= PeriodRangeID			,
			@FromDate				= FromDate				, @ToDate				= ToDate							,
			@Companies				= Companies				, @SalesDivisions		= SalesDivisions					, 
			@Sites					= Sites					, @Stores				= Stores							,
			@Cashiers				= Casheirs				, @POS					= POS								,
			@TableID				= TableID				, @SalesInvoiceStatusID = SalesInvoiceStatusID
		FROM RetailSalesInvoiceStatusRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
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

	--### SalesDivisions
	SELECT @ID AS RptID , ID AS SalesDivisionID , DescriptionEn, DescriptionAr INTO #SalesDivisions
		FROM SalesDivisions 
	WHERE @SalesDivisions LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @SalesDivisions LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @SalesDivisions LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @SalesDivisions LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@SalesDivisions , '') = ''
	BEGIN
		SET	@SalesDivisions				= NULL
		SET @SalesDivisionsDescriptionEn	= 'All'
		SET @SalesDivisionsDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @SalesDivisionsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #SalesDivisions
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SalesDivisionsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesDivisions
											ORDER BY DescriptionAr
											FOR XML PATH(''))
	END
	
	--### @Sites
	SELECT @ID AS RptID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE @Sites LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Sites LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Sites LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Sites LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@Sites , '') = ''
	BEGIN
		SET @Sites				= NULL
		SET @SitesDescriptionEn = 'All'
		SET @SitesDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @SitesDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #Sites
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @SitesDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #Sites
										ORDER BY DescriptionEn
										FOR XML PATH(''))
	END

	--### @Stores
	SELECT @ID AS RptID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE @Stores LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Stores LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @Stores LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @Stores LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@Stores , '') = ''
	BEGIN
		SET @Stores					= NULL
		SET @StoresDescriptionEn	= 'All'
		SET @StoresDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @StoresDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #Stores
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @StoresDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #Stores
										ORDER BY DescriptionEn
										FOR XML PATH(''))
	END

	--### Cashiers
	SELECT @ID AS RptID , ID AS CashierID , DescriptionEn , DescriptionAr INTO #Cashiers
		FROM Cashiers
	WHERE @Cashiers LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Cashiers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Cashiers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Cashiers LIKE			CONVERT(VARCHAR(10) , ID)

	IF ISNULL(@Cashiers , '') = ''
	BEGIN
		SET @Cashiers				= NULL
		SET @CashiersDescriptionEn	= 'All'
		SET @CashiersDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @CashiersDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Cashiers
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CashiersDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Cashiers
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END
	
	UPDATE RetailSalesInvoiceStatusRpt
		SET	CompanyID							= @CompanyID							,
			CompaniesDescriptionEn				= @CompaniesDescriptionEn				,
			CompaniesDescriptionAr				= @CompaniesDescriptionAr				,
			CasheirsDescriptionAr				= @CashiersDescriptionAr				,
			CasheirsDescriptionEn				= @CashiersDescriptionEn				,
			SalesDivisionsDescriptionEn			= @SalesDivisionsDescriptionEn			,
			SalesDivisionsDescriptionAr			= @SalesDivisionsDescriptionAr			,
			SitesDescriptionEn					= @SitesDescriptionEn					, 
			SitesDescriptionAr					= @SitesDescriptionAr					, 
			StoresDescriptionEn					= @StoresDescriptionEn					,
			StoresDescriptionAr					= @StoresDescriptionAr					,
			FromDate							= @FromDate								,
			ToDate								= @ToDate
	WHERE ID = @ID

	SELECT *  INTO #RetailTemp 
		FROM RetailSalesInvoices RSI
	WHERE (@Companies						IS NULL 
			OR RSI.CompanyID				IN (SELECT #Companies.CompanyID						FROM #Companies				WHERE RptID = @ID))
	  AND (@SalesDivisions					IS NULL 
			OR RSI.SalesDivisionID			IN (SELECT #SalesDivisions.SalesDivisionID			FROM #SalesDivisions		WHERE RptID = @ID))
	  AND (@Sites							IS NULL
			OR RSI.ID						IN (SELECT #Sites.SiteID							FROM #Sites					WHERE RptID = @ID))
	  AND ( @Stores							IS NULL
			OR RSI.ID						IN (SELECT #Stores.StoreID							FROM #Stores				WHERE RptID = @ID))
	  AND (@Cashiers						IS NULL 
			OR RSI.CashierID				IN (SELECT #Cashiers.CashierID						FROM #Cashiers				WHERE RptID = @ID))
	  AND CONVERT(DATE , RSI.SalesInvoiceDate)	>= CONVERT(DATE						, @FromDate						)
	  AND CONVERT(DATE , RSI.SalesInvoiceDate)	<= CONVERT(DATE						, @ToDate						)
	  AND RSI.SalesInvoiceStatusID				= ISNULL( @SalesInvoiceStatusID		, RSI.SalesInvoiceStatusID		)
	  AND ISNULL(RSI.POSID		, 0)			= ISNULL( @POS						, ISNULL(RSI.POSID		, 0)	)
	  AND ISNULL(RSI.TableID	, 0)			= ISNULL( @TableID					, ISNULL(RSI.TableID	, 0)	)

	SELECT	CONVERT(DATE,SalesInvoiceDate )	SalesInvoiceDate	,
			ISNULL(SUM(TotalTax),0) 		TotalTax			, ISNULL(SUM(NetTotalAfterDiscount),0)	NetTotalAfterDiscount	,
			ISNULL(SUM(NetTotalAfterTax),0) NetTotalAfterTax	, ISNULL(SUM(NetTotalBeforeDiscount),0) NetTotalBeforeDiscount	,
			ISNULL(SUM(DiscountTotal),0)	DiscountTotal
	INTO #RetailTemp_1
		FROM #RetailTemp
	GROUP BY CONVERT(DATE ,SalesInvoiceDate) 

	UPDATE #RetailTemp
		SET SalesInvoiceDate = CONVERT(DATE ,SalesInvoiceDate)

	UPDATE #RetailTemp
		SET TotalTax					= #RetailTemp_1.TotalTax					,
			NetTotalAfterDiscount		= #RetailTemp_1.NetTotalAfterDiscount		,
			NetTotalAfterTax			= #RetailTemp_1.NetTotalAfterTax			,
			NetTotalBeforeDiscount		= #RetailTemp_1.NetTotalBeforeDiscount		,
			DiscountTotal				= #RetailTemp_1.DiscountTotal	
	FROM #RetailTemp_1
		WHERE CONVERT(DATE,#RetailTemp_1.SalesInvoiceDate) = CONVERT(DATE,#RetailTemp.SalesInvoiceDate)
	
	SELECT	CONVERT(DATE,SalesInvoiceDate )	SalesInvoiceDate	,
			STUFF((	SELECT DISTINCT  ', ' + CONVERT(varchar(100), SiteID) FROM #RetailTemp 
									FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)') ,1,2,'') AS SiteID					,
			STUFF((	SELECT DISTINCT  ', ' + CONVERT(varchar(100), StoreID) FROM #RetailTemp 
									FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)') ,1,2,'') AS StoreID				,
			STUFF((	SELECT DISTINCT  ', ' + CONVERT(varchar(100), CashierID) FROM #RetailTemp 
									FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)') ,1,2,'') AS CasheirID				,
			STUFF((	SELECT DISTINCT  ', ' + CONVERT(varchar(100), SalesDivisionID) FROM #RetailTemp 
									FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)') ,1,2,'') AS SalesDivisionID		,
			STUFF((	SELECT DISTINCT  ', ' + CONVERT(varchar(100), POSID) FROM #RetailTemp 
									FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)') ,1,2,'') AS POSID					,
			STUFF((	SELECT DISTINCT  ', ' + CONVERT(varchar(100), TableID) FROM #RetailTemp 
									FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)') ,1,2,'') AS TableID				,
			STUFF((	SELECT DISTINCT  ', ' + CONVERT(varchar(100), SalesInvoiceStatusID) FROM #RetailTemp 
									FOR XML PATH(''),TYPE).value('(./text())[1]','VARCHAR(MAX)') ,1,2,'') AS SalesInvoiceStatusID
	INTO #RetailTemp_2
		FROM #RetailTemp
	GROUP BY CONVERT(DATE ,SalesInvoiceDate)
	
	INSERT INTO RetailSalesInvoiceStatusTemp 
		(	TaxAmount										, NetTotalAfterDiscount									,
			NetTotalAfterTax								, NetTotalBeforeDiscount								,
			SalesInvoiceStatusID							, POSID													, 
			SiteID											, StoreID												, 
			CasheirID										,
			SalesDivisionID									, TableID												,
			DiscountTotal									, SalesInvoiceDate										,
			RptID											, CompanyID										   		  
		)
	SELECT	ISNULL(TotalTax,0)								, ISNULL(NetTotalAfterDiscount,0)						,
			ISNULL(NetTotalAfterTax,0)						, ISNULL(NetTotalBeforeDiscount,0)						,
			NULL											, NULL													,
			NULL											, NULL													,
			NULL											, 
			NULL											, NULL													,
			DiscountTotal									, CONVERT(DATE , SalesInvoiceDate )						,
			@ID												, @CompanyID
		FROM #RetailTemp_1

	UPDATE RetailSalesInvoiceStatusTemp
		SET SiteID					= #RetailTemp_2.SiteID				,
			StoreID					= #RetailTemp_2.StoreID				,
			CasheirID				= #RetailTemp_2.CasheirID			,
			POSID					= #RetailTemp_2.POSID				,
			SalesDivisionID			= #RetailTemp_2.SalesDivisionID		,
			TableID					= #RetailTemp_2.TableID				,
			SalesInvoiceStatusID	= #RetailTemp_2.SalesInvoiceStatusID
	FROM RetailSalesInvoiceStatusTemp INNER JOIN 
			#RetailTemp_2 ON #RetailTemp_2.SalesInvoiceDate = RetailSalesInvoiceStatusTemp.SalesInvoiceDate
	WHERE RptID = @ID

END



-- SQL_STORED_PROCEDURE RetailSalesInvoiceTrans_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoiceTrans_Create] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RetailSalesInvoiceTransID			INT						DECLARE @RetailSalesInvoiceID				INT
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE	@Amount_Temp						DECIMAL(18,6)
	DECLARE @Qty								DECIMAL(18,6)

	DECLARE @DiscountTypeID						INT
	DECLARE	@ManualDiscount						BIT						DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE @DiscountPerUnit					DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			
	DECLARE @DiscountPercentage					DECIMAL(18,6)

	DECLARE @CurrencyID							VARCHAR(4)				DECLARE  @MainCurrencyID					VARCHAR(4)

	DECLARE @CashDiscount						DECIMAL(18,6)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	
	
	DECLARE	@Amount_Details						DECIMAL(18,6)			DECLARE @Qty_Details						DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT						DECLARE	@TotalAmount_Details				DECIMAL(18,6)
	DECLARE @CreatedSource						VARCHAR(30)
	
	DECLARE @ErrorMessage						VARCHAR(250)			DECLARE @TransCount							INT
	
	SELECT	@RetailSalesInvoiceTransID		= ID								,
			@RetailSalesInvoiceID			= RetailSalesInvoiceID				,
			@Amount							= ISNULL(Amount				, 0)	,
			@Qty							= ISNULL(Qty				, 0)	,
			@DiscountPerUnit				= ISNULL(DiscountPerUnit	, 0)	,
			@DiscountTotal					= ISNULL(DiscountTotal		, 0)	, 
			@DiscountPercentage				= ISNULL(DiscountPercentage	, 0)	,
			@ExchangeRate					= ISNULL(ExchangeRate		, 0)	,
			@CashDiscount					= ISNULL(CashDiscount		, 0)
		FROM RetailSalesInvoiceTrans 
	WHERE ID = @ID

	SELECT @CreatedSource = CreatedSource
		FROM RetailSalesInvoices
	WHERE ID = @RetailSalesInvoiceID
	
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	SET @CurrencyID		= @MainCurrencyID

	-- Update RetailSalesInvoiceTransDetails
	BEGIN

		DECLARE	RetailSalesInvoiceTransDetails CURSOR FOR
			SELECT	ID , Amount , Qty
				FROM RetailSalesInvoiceTransDetails
					WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
					  AND RetailSalesInvoiceTransID	= @ID

		OPEN RetailSalesInvoiceTransDetails
		FETCH NEXT FROM RetailSalesInvoiceTransDetails INTO @TransDetailsID , @Amount_Details , @Qty_Details

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @TotalAmount_Details = 0

			SET @TotalAmount_Details = ISNULL(@Amount_Details,0) * ISNULL(@Qty_Details,0)

			SET @TotalAmount_Details = DBO.Currency_GetRoundedValue( @TotalAmount_Details , @CurrencyID	, -1 )

			UPDATE RetailSalesInvoiceTransDetails
				SET TotalAmount = @TotalAmount_Details
			WHERE ID						= @TransDetailsID
			  AND RetailSalesInvoiceTransID	= @ID
			  AND RetailSalesInvoiceID		= @RetailSalesInvoiceID

			FETCH NEXT FROM RetailSalesInvoiceTransDetails INTO @TransDetailsID , @Amount_Details , @Qty_Details

		END

		CLOSE RetailSalesInvoiceTransDetails 
		DEALLOCATE RetailSalesInvoiceTransDetails

	END

	SET @TotalAmount_Details = 0

	SELECT @TotalAmount_Details = ISNULL( SUM(ISNULL(TotalAmount,0)),0) 
		FROM RetailSalesInvoiceTransDetails
	WHERE RetailSalesInvoiceTransID	= @ID
	  AND RetailSalesInvoiceID		= @RetailSalesInvoiceID
	  
	SET @TotalAmount_Details = DBO.Currency_GetRoundedValue( @TotalAmount_Details , @CurrencyID	, -1 )

	SET @Amount_Temp = 0

	SET @Amount_Temp = ISNULL(@Amount , 0)

	IF @Amount <= 0
	BEGIN
		
		SET @Amount				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET @CashDiscount		= 0

	END
	
	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET @CashDiscount		= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount * @Qty + @TotalAmount_Details
	
	IF	@CashDiscount				> 0 
	AND ISNULL(@DiscountTotal,0)	= 0 
		SET @DiscountTotal = @CashDiscount
	
	IF	@DiscountTotal		> 0 
	AND @DiscountPerUnit	= 0
	BEGIN

		SET @DiscountPerUnit	= 0
		SET	@DiscountPercentage	= 0
		SET @CashDiscount		= 0 
	
	END
	
	ELSE IF @DiscountPercentage > 0
		SET @DiscountPerUnit	= 0
	
	IF	@Amount > 0 
	AND @Qty	> 0
	BEGIN

		IF @DiscountPerUnit > 0
		BEGIN

			IF @DiscountPerUnit > @Amount 
			OR @DiscountPerUnit < 0
				SET @DiscountPerUnit = 0
			
			SET @DiscountPercentage = 0
			SET @DiscountTotal		= (@DiscountPerUnit * @Qty) + @CashDiscount

		END
		
		ELSE IF @DiscountPercentage > 0
		BEGIN

			IF @DiscountPercentage > 100 
			OR @DiscountPercentage < 0
				SET @DiscountPercentage = 0

			SET @DiscountPerUnit	= 0
			SET @DiscountTotal		= @NetTotalBeforeDiscount * @DiscountPercentage / 100

		END

		ELSE IF	 @DiscountTotal		> 0 
			 AND @DiscountPerUnit	= 0
		BEGIN

			IF @DiscountTotal > @NetTotalBeforeDiscount 
			OR @DiscountTotal < 0
				SET @DiscountTotal = 0

			SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
			SET @DiscountPerUnit	= @DiscountTotal / @Qty

		END
		
	END

	--SET @DiscountPerUnit	= 0
	--SET @CashDiscount		= 0
	--SET @DiscountTotal		= 0
	
	IF @CreatedSource = 'TrioPlaza'
	BEGIN
	
		SET @DiscountPerUnit	= 0
		SET @CashDiscount		= 0
		SET @DiscountTotal		= 0
	
		SET @CashDiscount = ISNULL((SELECT SUM(DiscountAmount)
										FROM RetailSalesInvoiceDiscountTrans
									WHERE RetailSalesInvoiceTransID = @ID
									  AND ISNULL(CashDiscount , 0)	= 1 ) , 0 )

		IF @Qty > 0
		BEGIN 

			SET @DiscountPerUnit = (SELECT ISNULL(ISNULL((SELECT SUM(DiscountAmount) 
										FROM RetailSalesInvoiceDiscountTrans  
									WHERE RetailSalesInvoiceTransID = @ID
									  AND ISNULL(CashDiscount , 0)	= 0 ) , 0 ) , 0) / @Qty )

		END
	
		SET @DiscountTotal = @CashDiscount + (@DiscountPerUnit * @Qty)

	END
	
	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount	- @DiscountTotal
	SET @MainCurrencyAmount					= @Amount					* @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount	* @ExchangeRate

	SET @Amount								= DBO.Currency_GetRoundedValue( @Amount								, @CurrencyID	, -1 )
	SET @Amount_Temp						= DBO.Currency_GetRoundedValue( @Amount_Temp						, @CurrencyID	, -1 )
	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue( @NetTotalBeforeDiscount				, @CurrencyID	, -1 )
	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue( @NetTotalAfterDiscount				, @CurrencyID	, -1 )
	SET @DiscountPerUnit					= DBO.Currency_GetRoundedValue( @DiscountPerUnit					, @CurrencyID	, -1 )
	SET @CashDiscount						= DBO.Currency_GetRoundedValue( @CashDiscount						, @CurrencyID	, -1 )
	SET @DiscountTotal						= DBO.Currency_GetRoundedValue( @DiscountTotal						, @CurrencyID	, -1 )
	SET @MainCurrencyAmount					= DBO.Currency_GetRoundedValue( @MainCurrencyAmount					, @CurrencyID	, -1 )
	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue( @MainCurrencyNetTotalAfterDiscount	, @CurrencyID	, -1 )

	IF ABS(@Qty) < 0.00001 
		SET @Qty = 0

	SET	@Qty = CAST (@Qty AS NUMERIC(18,4))

	UPDATE RetailSalesInvoiceTrans
		SET Amount								= ISNULL(@Amount_Temp						 , 0)	,
			Qty									= ISNULL(@Qty								 , 0)	,
			AdditionsTotalAmount				= ISNULL(@TotalAmount_Details				 , 0)	,
			NetTotalBeforeDiscount				= ISNULL(@NetTotalBeforeDiscount			 , 0)	,
			DiscountPerUnit						= ISNULL(@DiscountPerUnit					 , 0)	,
			DiscountTotal						= ISNULL(@DiscountTotal						 , 0)	,
			NetTotalAfterDiscount				= ISNULL(@NetTotalAfterDiscount				 , 0)	,
			NetTotalAfterTax					= ISNULL(@NetTotalAfterDiscount				 , 0)	,
			ExchangeRate						= ISNULL(@ExchangeRate						 , 0)	,
			MainCurrencyAmount					= ISNULL(@MainCurrencyAmount				 , 0)	,
			MainCurrencyNetTotalAfterDiscount	= ISNULL(@MainCurrencyNetTotalAfterDiscount	 , 0)	,
			MainCurrencyNetTotalAfterTax		= ISNULL(@MainCurrencyNetTotalAfterDiscount	 , 0)	,
			ServiceChargeProduct				= ISNULL(ServiceChargeProduct				 , 0)	,
			CashDiscount						= ISNULL(@CashDiscount						 , 0)
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE RetailSalesInvoiceTrans_Create_OLD

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[RetailSalesInvoiceTrans_Create_OLD] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@RetailSalesInvoiceTransID			INT						DECLARE @RetailSalesInvoiceID				INT
	DECLARE	@Amount								DECIMAL(18,6)			DECLARE	@Amount_Temp						DECIMAL(18,6)
	DECLARE @Qty								DECIMAL(18,6)

	DECLARE @DiscountTypeID						INT
	DECLARE	@ManualDiscount						BIT						DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE @DiscountPerUnit					DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			
	DECLARE @DiscountPercentage					DECIMAL(18,6)	
	DECLARE @CashDiscount						DECIMAL(18,6)	
	DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	
	
	DECLARE	@Amount_Details						DECIMAL(18,6)			DECLARE @Qty_Details						DECIMAL(18,6)
	DECLARE	@TransDetailsID						INT						DECLARE	@TotalAmount_Details				DECIMAL(18,6)
	DECLARE @CreatedSource						VARCHAR(30)
	DECLARE @ErrorMessage						VARCHAR(250)			DECLARE @TransCount							INT
	
	SELECT	@RetailSalesInvoiceTransID		= ID								,
			@RetailSalesInvoiceID			= RetailSalesInvoiceID				,
			@Amount							= Amount							,
			@Qty							= ISNULL(Qty				, 0)	,
			@DiscountPerUnit				= ISNULL(DiscountPerUnit	, 0)	,
			@DiscountTotal					= ISNULL(DiscountTotal		, 0)	, 
			@DiscountPercentage				= DiscountPercentage				,
			@ExchangeRate					= ExchangeRate						,
			@CashDiscount					= ISNULL(CashDiscount		, 0)
		FROM RetailSalesInvoiceTrans 
	WHERE ID = @ID

	SELECT @CreatedSource = CreatedSource
		FROM RetailSalesInvoices
	WHERE ID = @RetailSalesInvoiceID

	-- Update RetailSalesInvoiceTransDetails
	BEGIN

		DECLARE	RetailSalesInvoiceTransDetails CURSOR FOR
			SELECT	ID , Amount , Qty
				FROM RetailSalesInvoiceTransDetails
			WHERE RetailSalesInvoiceID		= @RetailSalesInvoiceID
			  AND RetailSalesInvoiceTransID	= @ID

		OPEN RetailSalesInvoiceTransDetails

		FETCH NEXT FROM RetailSalesInvoiceTransDetails INTO @TransDetailsID , @Amount_Details , @Qty_Details

		WHILE @@FETCH_STATUS = 0
		BEGIN
				
			SET @TotalAmount_Details = ISNULL(@Amount_Details,0) * ISNULL(@Qty_Details,0)

			IF ABS(@TotalAmount_Details)	< 0.001 SET @TotalAmount_Details = 0
			SET	@TotalAmount_Details		= CAST (@TotalAmount_Details AS NUMERIC(18,2))

			UPDATE RetailSalesInvoiceTransDetails
				SET TotalAmount = @TotalAmount_Details
			WHERE ID							= @TransDetailsID
			  AND RetailSalesInvoiceTransID	= @ID
			  AND RetailSalesInvoiceID		= @RetailSalesInvoiceID

			FETCH NEXT FROM RetailSalesInvoiceTransDetails INTO @TransDetailsID , @Amount_Details , @Qty_Details

		END
		CLOSE RetailSalesInvoiceTransDetails 
		DEALLOCATE RetailSalesInvoiceTransDetails
	END

	SELECT @TotalAmount_Details = ISNULL( SUM(ISNULL(TotalAmount,0)),0) 
		FROM RetailSalesInvoiceTransDetails
	WHERE RetailSalesInvoiceTransID		= @ID
	  AND RetailSalesInvoiceID		= @RetailSalesInvoiceID

	IF ABS(@TotalAmount_Details)	< 0.001 SET @TotalAmount_Details = 0
	SET	@TotalAmount_Details		= CAST (@TotalAmount_Details AS NUMERIC(18,2))


	SET @Amount_Temp = ISNULL(@Amount , 0)

	IF @Amount <= 0
	BEGIN
		
		SET @Amount				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET @CashDiscount		= 0
	END
	
	IF @Qty	<= 0
	BEGIN
		
		SET @Qty				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0
		SET @CashDiscount		= 0

	END

	SET @NetTotalBeforeDiscount	= @Amount * @Qty + @TotalAmount_Details
	
	IF @CashDiscount > 0 AND ISNULL(@DiscountTotal,0) = 0 
	BEGIN 
		SET @DiscountTotal = @CashDiscount
	END

	IF @DiscountTotal > 0 AND @DiscountPerUnit = 0
	BEGIN
		SET @DiscountPerUnit	= 0
		SET	@DiscountPercentage	= 0
		SET @CashDiscount		= 0 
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
			BEGIN
				SET @DiscountPerUnit = 0
			END

			SET @DiscountPercentage = 0
			SET @DiscountTotal		= (@DiscountPerUnit * @Qty) + @CashDiscount

		END
		
		ELSE IF @DiscountPercentage > 0
		BEGIN
			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
				SET @DiscountPercentage = 0

			SET @DiscountPerUnit	= 0
			SET @DiscountTotal		= @NetTotalBeforeDiscount	* @DiscountPercentage / 100
		END

		ELSE IF @DiscountTotal > 0 AND @DiscountPerUnit = 0
		BEGIN
			IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
				SET @DiscountTotal = 0

			SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
			SET @DiscountPerUnit	= @DiscountTotal / @Qty
		END
		
	END

	SET @DiscountPerUnit = 0 
	SET @CashDiscount = 0 
	SET @DiscountTotal = 0 
	
	IF @CreatedSource = 'TrioPlaza'
	BEGIN
		SET @CashDiscount = ISNULL((SELECT SUM(DiscountAmount) 
										FROM RetailSalesInvoiceDiscountTrans  
									WHERE RetailSalesInvoiceTransID = @ID
									AND ISNULL(CashDiscount , 0) = 1 ),0)
		IF @Qty > 0 
		BEGIN 
			SET @DiscountPerUnit = (SELECT IsNull(ISNULL((SELECT SUM(DiscountAmount) 
										FROM RetailSalesInvoiceDiscountTrans  
									WHERE RetailSalesInvoiceTransID = @ID
									AND ISNULL(CashDiscount , 0) = 0 ),0) , 0) / @Qty )
		END
	
		SET @DiscountTotal = @CashDiscount + (@DiscountPerUnit * @Qty)
	END	
	


	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate

	IF ABS(@Qty)							< 0.00001 SET @Qty = 0
	SET	@Qty								= CAST (@Qty AS NUMERIC(18,4))
	
	IF ABS(@Amount)							< 0.0000001 SET @Amount = 0
	SET	@Amount								= CAST (@Amount AS DECIMAL(18,6))

	IF ABS(@Amount_Temp)					< 0.0000001 SET @Amount_Temp = 0
	SET	@Amount_Temp						= CAST (@Amount_Temp AS DECIMAL(18,6))
	
	IF ABS(@NetTotalBeforeDiscount)	< 0.001 SET @NetTotalBeforeDiscount = 0
	SET	@NetTotalBeforeDiscount		= CAST (@NetTotalBeforeDiscount AS DECIMAL(18,2))
	
	IF ABS(@DiscountPerUnit)		< 0.0000001 SET @DiscountPerUnit = 0
	SET	@DiscountPerUnit			= CAST (@DiscountPerUnit AS DECIMAL(18,6))

	IF ABS(@CashDiscount)			< 0.001 SET @CashDiscount = 0
	SET	@CashDiscount				= CAST (@CashDiscount AS DECIMAL(18,2))

	IF ABS(@DiscountTotal)			< 0.001 SET @DiscountTotal = 0
	SET	@DiscountTotal				= CAST (@DiscountTotal AS DECIMAL(18,2))
	
	IF ABS(@NetTotalAfterDiscount)	< 0.001 SET @NetTotalAfterDiscount = 0
	SET	@NetTotalAfterDiscount		= CAST (@NetTotalAfterDiscount AS DECIMAL(18,2))
	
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
	
	IF ABS(@MainCurrencyAmount)					< 0.001 SET @MainCurrencyAmount = 0
	SET	@MainCurrencyAmount						= CAST (@MainCurrencyAmount AS DECIMAL(18,6))
	
	IF ABS(@MainCurrencyNetTotalAfterDiscount)	< 0.001 SET @MainCurrencyNetTotalAfterDiscount = 0
	SET	@MainCurrencyNetTotalAfterDiscount		= CAST (@MainCurrencyNetTotalAfterDiscount AS DECIMAL(18,2))

	UPDATE RetailSalesInvoiceTrans
		SET Amount								= @Amount_Temp							,
			Qty									= @Qty									,
			AdditionsTotalAmount				= @TotalAmount_Details					,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountPerUnit						= @DiscountPerUnit						,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			ExchangeRate						= @ExchangeRate							,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount	,
			ServiceChargeProduct				= ISNULL(ServiceChargeProduct , 0)		,
			CashDiscount						= @CashDiscount													
	WHERE ID = @ID

END


