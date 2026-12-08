-- SQL_STORED_PROCEDURE ManCalendar_Update

-- =============================================
-- Author:		<Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManCalendar_Update] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	

Declare @DescriptionEn	varchar(250)			Declare @Saturday	bit	
Declare @Sunday	bit								Declare @Monday	bit	
Declare @Tuesday	bit							Declare @Wednesday	bit	
Declare @Thursday	bit							Declare @Friday	bit	
Declare @SaturdayFrom	time						Declare @SaturdayTo	time	
Declare @SundayFrom	time							Declare @SundayTo	time	
Declare @MondayFrom	time							Declare @MondayTo	time	
Declare @TuesdayFrom	time						Declare @TuesdayTo	time	
Declare @WednesdayFrom	time						Declare @WednesdayTo	time	
Declare @ThursdayFrom	time						Declare @ThursdayTo	time	
Declare @FridayFrom	time							Declare @FridayTo	time	
DECLARE @CalendarID INT		
DECLARE @ErrorMessage		VARCHAR(250)



   BEGIN
    Select @CalendarID = CalendarTemplate from ManResources 
    WHERE ID		= @ID
    AND CompanyID=@CompanyID

	IF  @CalendarID IS NULL 
		BEGIN
			--SET @ErrorMessage = 'Select Calendar Template First'
			SET @ErrorMessage = 'Select Calendar Template First{0} $Man-01$'
			RAISERROR(@ErrorMessage,18,1)
			RETURN
		END

   ELSE

	BEGIN

    SELECT	@Saturday= Saturday	,		@Sunday=Sunday ,			@Monday=Monday,	
		@Tuesday=Tuesday,			@Wednesday=Wednesday,		@Thursday	=Thursday,
		@Friday=	Friday	,		@SaturdayFrom=SaturdayFrom, @SaturdayTo=SaturdayTo,		
		@SundayFrom=SundayFrom,		@SundayTo	=SundayTo,		@MondayFrom=MondayFrom,
		@MondayTo	=MondayTo,	
		@TuesdayFrom=TuesdayFrom,	@TuesdayTo	=TuesdayTo,		@WednesdayFrom=WednesdayFrom	,
		@WednesdayTo=WednesdayTo,		
		@ThursdayFrom=ThursdayFrom	, @ThursdayTo=ThursdayTo,	@FridayFrom=FridayFrom,	 @FridayTo=FridayTo	
	FROM ManCalendarTemplate 
	WHERE ID		= @CalendarID
	AND CompanyID=@CompanyID


           UPDATE ManResources SET  Saturday=@Saturday,Sunday=@Sunday,Monday=@Monday	,Tuesday=@Tuesday	,
									Wednesday=@Wednesday,Thursday=@Thursday	,Friday=@Friday	,SaturdayFrom=@SaturdayFrom	,
									SaturdayTo=@SaturdayTo,SundayFrom=@SundayFrom	,SundayTo=@SundayTo	,MondayFrom=@MondayFrom	,
									MondayTo=@MondayTo	,TuesdayFrom=@TuesdayFrom	,TuesdayTo=@TuesdayTo	,WednesdayFrom=@WednesdayFrom	,
									WednesdayTo	=@WednesdayTo	,ThursdayFrom=@ThursdayFrom	,ThursdayTo=@ThursdayTo	,FridayFrom=@FridayFrom	,
									FridayTo=@FridayTo
			WHERE ID		= @ID
			AND COMPANYID=@COMPANYID
		END

	 END


END























-- SQL_STORED_PROCEDURE ManCost_ElementsAllocation

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManCost_ElementsAllocation] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @AllocatedPerc			 INT					DECLARE @AnnualAmount			 DECIMAL (16, 8)
	DECLARE @ElementID				 INT					DECLARE @TotalAllocatedPerc		 INT			
	DECLARE @MonthlyAmount			 DECIMAL (16, 8)		DECLARE @HourlyCost				 DECIMAL (16, 8)
	DECLARE @TransCount				 INT					
	DECLARE @TempCode				 VARCHAR(50)			DECLARE	@ErrorMessage				VARCHAR(250)
	DECLARE @MounthlyHours			 INT
	DECLARE @Allocatedcost		     DECIMAL (16, 8)

	DECLARE @AllocationID			INT 

	SELECT  @AnnualAmount  = ISNULL(AnnualAmount,0)	, @MonthlyAmount = ISNULL(MonthlyAmount ,0) ,
			@MounthlyHours = ISNULL(MonthlyHours,0)	
		FROM ManCostElements
	WHERE ID = @ID

	SET @HourlyCost = 0
	SET @HourlyCost =  @AnnualAmount / @MounthlyHours
		
	SET @Allocatedcost = @AllocatedPerc /100 * @HourlyCost
	 
	UPDATE ManCostElementAllocations
		 SET @HourlyCost =  @Allocatedcost
	 WHERE ID = @AllocationID 

	SELECT @TotalAllocatedPerc=ISNULL(SUM(AllocatedPercentage),0) 
		FROM ManCostElementAllocations
	WHERE CostElementID		= @ID
	  AND CompanyID			= @CompanyID
  
	IF @TotalAllocatedPerc <> 100
	BEGIN

		UPDATE ManCostElements 
			SET Active	= 0																	,
				Note	='The Resource Will Not Be Active Untill The Total Alloction=100' 
		WHERE ID		= @ID
		AND CompanyID	= @CompanyID
					
	END

	ELSE IF @TotalAllocatedPerc = 100
	BEGIN

		UPDATE ManCostElements 
			SET Active	= 1		,
				Note	= null 
		WHERE ID		= @ID
			AND CompanyID	= @CompanyID
	END

	DECLARE ManElementAllocation CURSOR FOR
		SELECT ID , AllocatedPercentage 
			FROM ManCostElementAllocations
				WHERE CostElementID	= @ID
				  AND CompanyID		= @CompanyID

	OPEN  ManElementAllocation
	FETCH NEXT FROM  ManElementAllocation INTO @ElementID	, @AllocatedPerc	 

	WHILE @@FETCH_STATUS = 0
	BEGIN

		--EXECUTE ManResourceCostPerHourLogsInsert @ElementID , @CompanyID  , @UserID, 'Manual' 

		FETCH NEXT FROM  ManElementAllocation INTO @ElementID	, @AllocatedPerc

		END
	

	CLOSE ManElementAllocation
	DEALLOCATE ManElementAllocation

END


-- SQL_STORED_PROCEDURE ManCost_ElementsAllocationDetails

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManCost_ElementsAllocationDetails] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @AllocatedPerc		DECIMAL(4,2)
	DECLARE @CostElementID	    INT
	
	DECLARE @TransCount					INT					
	DECLARE @TempCode					VARCHAR(50)			DECLARE	@ErrorMessage				VARCHAR(250)
	
	RAISERROR(@ErrorMessage , 18 , 1)				
	
	SELECT @CostElementID =CostElementID from ManCostElementAllocations
			WHERE ID	= @ID
	  AND CompanyID = @CompanyID

	  SELECT @AllocatedPerc=ISNULL(SUM(AllocatedPercentage),0) from ManCostElementAllocations
			WHERE CostElementID	= @CostElementID
	  AND CompanyID = @CompanyID
	

	  IF @AllocatedPerc<>100 
		BEGIN
		UPDATE ManCostElements SET Active=0 
			WHERE ID=@CostElementID
			AND   CompanyID=@CompanyID

			--SET @ErrorMessage = 'The Allocated Percantge Must Be 100 To Activate The Resource'
			SET @ErrorMessage = 'The Allocated Percantge Must Be 100 To Activate The Resource{0} $Man-02$'
			RAISERROR(@ErrorMessage , 18 , 1)
			--RETURN
		END

	ELSE IF 
	@AllocatedPerc=100
	BEGIN
	UPDATE ManCostElements SET Active=1 
			WHERE ID=@CostElementID
			AND   CompanyID=@CompanyID
	END

END


-- SQL_STORED_PROCEDURE ManCostAnalysisRpt_Create

CREATE PROCEDURE[dbo].[ManCostAnalysisRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE

	DECLARE @ManOrders							VARCHAR(250)					
	DECLARE @ManOrdersDescriptionEn				VARCHAR(250)		DECLARE @ManOrdersDescriptionAr				VARCHAR(250)

	DECLARE @Products							VARCHAR(250)
	DECLARE @ProductsDescriptionEn				VARCHAR(250)		DECLARE @ProductsDescriptionAr				VARCHAR(250)
	
	DECLARE @PerMonth							BIT

	SELECT	@PeriodRangeID		= PeriodRangeID			,
			@FromDate			= FromDate				, @ToDate		= ToDate		,
			@ManOrders			= ManOrders				, @Products		= Products		, 
			@PerMonth			= ISNULL(PerMonth,0)
		FROM ManCostAnalysisRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--### @Products
	SELECT @ID AS RptID , ID AS ProductID , DescriptionEn , DescriptionAr INTO #Products
		FROM InvProducts
	WHERE @Products LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Products LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Products LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Products LIKE			CONVERT(VARCHAR(10) , ID)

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
												FROM #Products
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ProductsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Products
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--### @ManOrders
	SELECT @ID AS RptID , ID AS ManOrderID , DescriptionEn , DescriptionAr INTO #ManOrders
		FROM ManProductionOrders
	WHERE @ManOrders LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @ManOrders LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @ManOrders LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @ManOrders LIKE			CONVERT(VARCHAR(10) , ID)

	IF ISNULL(@ManOrders , '') = ''
	BEGIN
		SET @ManOrders				= NULL
		SET @ManOrdersDescriptionEn	= 'All'
		SET @ManOrdersDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ManOrdersDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Products
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ManOrdersDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Products
											ORDER BY DescriptionAr
											FOR XML PATH(''))
	END

	UPDATE ManCostAnalysisRpt
		SET Products				= @Products					,
			ManOrders				= @ManOrders				,
			ProductDescriptionEn	= @ProductsDescriptionEn	,
			ProductDescriptionAr	= @ProductsDescriptionAr	,
			OrderDescriptionEn		= @ManOrdersDescriptionEn	,
			OrderDescriptionAr		= @ManOrdersDescriptionAr	,
			FromDate				= @FromDate					,
			ToDate					= @ToDate
	WHERE ID = @ID

	DELETE FROM ManCostAnalysisTemp
		WHERE RptID = @ID

	IF @PerMonth = 0 AND @FromDate IS NOT NULL AND @ToDate IS NOT NULL 
	BEGIN
		
		INSERT INTO ManCostAnalysisTemp
			(	CompanyID											, RptID					, MaterialIndicator						, OperationIndicator									,						
				QtyIndicator										, MonthName				, 
				ManOrderID											, ProductID				, OrderDescriptionEn					, OrderDescriptionAr								, 
				EstimatedMaterialCost								, ActualMaterialCost	, EstimatedOperationCost				, ActualOperationCost								, 
				EstimatedQty										, ActualQty				, LossQty								, OperationCostVariance								, 
				MaterialCostVariance
			)
		SELECT	@CompanyID											, @ID					, NULL									, NULL												,
				NULL												, NULL					,
				MO.ID												, MJT.ProductID			, MO.DescriptionEn						, MO.DescriptionAr									,
				MO.MaterialCost										, SUM( MJT.NetTotal)	, 0										, 0				,
				MOM.TotalQty										, SUM(MJT.TotalQty)		, 0										, 
				0	, SUM(MJT.NetTotal) - MO.MaterialCost
			FROM ManMaterialJournals 				MJ
				INNER JOIN ManMaterialJournalTrans	MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders		MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
				--INNER JOIN ManProductionOrderMaterials	MOT		ON MO.ID			= MOT.ManOrderID
		WHERE (@Products						IS NULL 
	  			OR MJT.ProductID				IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders						IS NULL 
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID	FROM #ManOrders	WHERE RptID = @ID))	
		  AND CONVERT(DATE , MJ.VoucherDate)	>= CONVERT(DATE , @FromDate)
		  AND CONVERT(DATE , MJ.VoucherDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MJT.ProductID		, MO.DescriptionEn	, 
				 MO.DescriptionAr	, MO.MaterialCost	,
				 MOM.TotalQty
		
		INSERT INTO ManCostAnalysisTemp
			(	CompanyID				, RptID					, MaterialIndicator					,OperationIndicator					,						
				QtyIndicator			, MonthName				, 
				ManOrderID				, ProductID				, OrderDescriptionEn				, OrderDescriptionAr				, 
				EstimatedMaterialCost	, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost				, 
				EstimatedQty			, ActualQty				, LossQty							, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT	@CompanyID				, @ID					, NULL								,NULL												,
				NULL					, NULL					,
				MO.ID					, NULL					, MO.DescriptionEn					, MO.DescriptionAr									,
				0						, 0						, MO.OperationCost					, SUM(MJT.HourCost)									,
				MOT.TotalQty			, SUM(MJT.Hours)		, 0									, MO.OperationCost - SUM(MJT.HourCost)		,
				0
			FROM ManOperationJournals MJ
				INNER JOIN ManOperationJournalTrans		MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders			MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderOperations	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
				INNER JOIN ManProductionOrderMaterials	MOT		ON MO.ID			= MOT.ManOrderID
		WHERE (@ManOrders						IS NULL 
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		  AND CONVERT(DATE , MJ.JournalDate)	>= CONVERT(DATE , @FromDate)
		  AND CONVERT(DATE , MJ.JournalDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MO.DescriptionEn	, 
				 MO.DescriptionAr	, MOT.TotalQty ,
				MO.OperationCost

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID								, RptID					, MaterialIndicator					, OperationIndicator					,						
				QtyIndicator							, MonthName				, 
				ManOrderID								, ProductID				, OrderDescriptionEn				, OrderDescriptionAr				, 
				EstimatedMaterialCost					, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost				, 
				EstimatedQty							, ActualQty				, LossQty							, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT	@CompanyID								, @ID					, NULL						, NULL									,
				NULL									, NULL					,
				MO.ID									, MFT.ProductID			, MO.DescriptionEn			, MO.DescriptionAr						,
				MOM.TotalCost							, 0						, 0							, 0										,
				MOM.TotalQty							, SUM(MFT.FinishedQty)	, SUM(MFT.LostQty)			, 0										,
				0
			FROM ManFinishedJournals					MJT
				INNER JOIN ManFinishedJournalTrans	MFT	ON MJT.ID			= MFT.JournalID
				INNER JOIN ManProductionOrders					MO	ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials				MOM	ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@Products							IS NULL 
	  			OR MFT.ProductID					IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders							IS NULL 
				OR MO.ID							IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		  AND CONVERT(DATE , MJT.TransactionDate)	>= CONVERT(DATE , @FromDate)
		  AND CONVERT(DATE , MJT.TransactionDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MFT.ProductID , MO.DescriptionEn	, 
				 MO.DescriptionAr	, 
				 MOM.TotalCost		, MOM.TotalQty

	END
	ELSE IF @PerMonth = 1 AND @FromDate IS NOT NULL AND @ToDate IS NOT NULL 
	BEGIN
		
		INSERT INTO ManCostAnalysisTemp
			(	CompanyID					, RptID					, MaterialIndicator						, OperationIndicator									,						
				QtyIndicator				, MonthName				, 
				ManOrderID					, ProductID				, OrderDescriptionEn					, OrderDescriptionAr								, 
				EstimatedMaterialCost		, ActualMaterialCost	, EstimatedOperationCost				, ActualOperationCost								, 
				EstimatedQty				, ActualQty				, LossQty								, OperationCostVariance								, 
				MaterialCostVariance
			)
		SELECT	@CompanyID					, @ID					, NULL									, NULL												,
				NULL						, DATENAME(MONTH, MJ.VoucherDate)								,
				MO.ID						, MJT.ProductID			, MO.DescriptionEn						, MO.DescriptionAr									,
				MOM.TotalCost				, SUM( MJT.NetTotal)	, 0										, 0				,
				MOM.TotalQty				, SUM(MJT.TotalQty)		, 0										, 
				0	, SUM(MJT.NetTotal) - MOM.TotalCost
			FROM ManMaterialJournals 				MJ
				INNER JOIN ManMaterialJournalTrans	MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders		MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@Products						IS NULL 
	  			OR MJT.ProductID				IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders						IS NULL 
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID	FROM #ManOrders	WHERE RptID = @ID))	
		  AND MONTH( MJ.VoucherDate)			>= MONTH( @FromDate)
		  AND MONTH( MJ.VoucherDate)			<= MONTH( @ToDate)
		GROUP BY MO.ID				, MJT.ProductID		, MO.DescriptionEn	, 
				 MO.DescriptionAr	, MOM.TotalCost		, DATENAME(MONTH, MJ.VoucherDate)		,
				 MOM.TotalQty
		
		INSERT INTO ManCostAnalysisTemp
			(	CompanyID					, RptID					, MaterialIndicator					,OperationIndicator					,						
				QtyIndicator				, MonthName				, 
				ManOrderID					, ProductID				, OrderDescriptionEn				, OrderDescriptionAr				, 
				EstimatedMaterialCost		, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost				, 
				EstimatedQty				, ActualQty				, LossQty							, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT	@CompanyID					, @ID					, NULL								,NULL												,
				NULL						, DATENAME(MONTH, MJ.JournalDate)							,
				MO.ID						, NULL					, MO.DescriptionEn					, MO.DescriptionAr									,
				0							, 0						, MOM.EstimatedTotalCost			, SUM(MJT.HourCost)									,
				MOT.TotalQty				, SUM(MJT.Hours)		, 0									, MOM.EstimatedTotalCost - SUM(MJT.HourCost)		,
				0
			FROM ManOperationJournals				MJ
				INNER JOIN ManOperationJournalTrans	MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders		MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderOperations	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
				INNER JOIN ManProductionOrderMaterials	MOT		ON MOT.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@ManOrders						IS NULL 
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		 AND MONTH( MJ.JournalDate)				>= MONTH( @FromDate)
		 AND MONTH( MJ.JournalDate)				<= MONTH( @ToDate)
		GROUP BY MO.ID				, MO.DescriptionEn	, 
				 MO.DescriptionAr	, MOT.TotalQty , DATENAME(MONTH, MJ.JournalDate)		,
				 MOM.EstimatedTotalCost  

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID								, RptID					, MaterialIndicator					, OperationIndicator					,						
				QtyIndicator							, MonthName				, 
				ManOrderID								, ProductID				, OrderDescriptionEn				, OrderDescriptionAr				, 
				EstimatedMaterialCost					, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost				, 
				EstimatedQty							, ActualQty				, LossQty							, OperationCostVariance				, 
				MaterialCostVariance					)
		SELECT	@CompanyID								, @ID					, NULL						, NULL									,
				NULL									, DATENAME(MONTH, MJT.TransactionDate)				,
				MO.ID									, MFT.ProductID			, MO.DescriptionEn			, MO.DescriptionAr						,
				MOM.TotalCost							, 0						, 0							, 0										,
				MOM.TotalQty							, SUM(MFT.FinishedQty)	, SUM(MFT.LostQty)			, 0										,
				0
			FROM ManFinishedJournals							MJT
				INNER JOIN ManFinishedJournalTrans				MFT	ON MJT.ID			= MFT.JournalID
				INNER JOIN ManProductionOrders					MO	ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials			MOM	ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@Products							IS NULL 
	  			OR MFT.ProductID					IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders							IS NULL 
				OR MO.ID							IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		   AND MONTH( MJT.TransactionDate)			>= MONTH( @FromDate)
		 AND MONTH( MJT.TransactionDate)			<= MONTH( @ToDate)
		GROUP BY MO.ID				, MFT.ProductID , MO.DescriptionEn	, 
				 MO.DescriptionAr	, DATENAME(MONTH, MJT.TransactionDate)	,
				 MOM.TotalCost		, MOM.TotalQty

	END
	ELSE IF @PerMonth = 1 AND @FromDate IS NOT NULL AND @ToDate IS NULL 
	BEGIN

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID								, RptID					, MaterialIndicator					,OperationIndicator					,						
				QtyIndicator							, MonthName				, 
				ManOrderID								, ProductID				, OrderDescriptionEn				, OrderDescriptionAr				, 
				EstimatedMaterialCost					, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost				, 
				EstimatedQty							, ActualQty				, LossQty							, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT	@CompanyID								, @ID					, NULL								, NULL								,
				NULL									, DATENAME(MONTH, MJ.VoucherDate)	,
				MO.ID									, MJT.ProductID			, MO.DescriptionEn					, MO.DescriptionAr					,
				MOM.TotalCost							, SUM( MJT.NetTotal)	, 0									, 0									,
				MOM.TotalQty							, SUM(MJT.TotalQty)		, 0									, 0									,
				SUM(MJT.NetTotal) - MOM.TotalCost
			FROM ManMaterialJournals 				MJ
				INNER JOIN ManMaterialJournalTrans	MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders		MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@Products						IS NULL 
	  			OR MJT.ProductID				IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders						IS NULL 
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID	FROM #ManOrders	WHERE RptID = @ID))	
		  AND MONTH(MJ.VoucherDate)				>= MONTH( @FromDate)
		 -- AND CONVERT(DATE , MJ.VoucherDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MJT.ProductID						, MO.DescriptionEn	, 
				 MO.DescriptionAr	, DATENAME(MONTH, MJ.VoucherDate)	,  MOM.TotalCost		,
				MOM.TotalQty

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID					, RptID					, MaterialIndicator					,OperationIndicator									,						
				QtyIndicator				, MonthName				, 																						
				ManOrderID					, ProductID				, OrderDescriptionEn				, OrderDescriptionAr								, 
				EstimatedMaterialCost		, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost								, 
				EstimatedQty				, ActualQty				, LossQty							, OperationCostVariance								, 
				MaterialCostVariance		)
		SELECT	@CompanyID					, @ID					, NULL								, NULL												,
				NULL						, DATENAME(MONTH, MJ.JournalDate)							,
				MO.ID						, NULL					, MO.DescriptionEn					, MO.DescriptionAr									,
				0							, 0						, SUM(MOM.EstimatedTotalCost)		, SUM(MJT.HourCost)									,
				MOT.TotalQty				, SUM(MJT.Hours)		, 0									, SUM(MOM.EstimatedTotalCost) - SUM(MJT.HourCost)	,
				0
			FROM ManOperationJournals MJ
				INNER JOIN ManOperationJournalTrans		MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders			MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderOperations	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
				INNER JOIN ManProductionOrderMaterials	MOT		ON MOT.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@ManOrders						IS NULL
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		  AND MONTH(MJ.JournalDate)				>= MONTH( @FromDate)
		 -- AND CONVERT(DATE , MJ.JournalDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MO.DescriptionEn	, 
				 MO.DescriptionAr	, DATENAME(MONTH, MJ.JournalDate)  , --MO.Qty ,
				 MOM.EstimatedTotalCost

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID				, RptID					, MaterialIndicator				, OperationIndicator				,						
				QtyIndicator			, MonthName				,
				ManOrderID				, ProductID				, OrderDescriptionEn			, OrderDescriptionAr				, 
				EstimatedMaterialCost	, ActualMaterialCost	, EstimatedOperationCost		, ActualOperationCost				, 
				EstimatedQty			, ActualQty				, LossQty						, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT	
				@CompanyID				, @ID					, NULL							, NULL								,
				NULL					, DATENAME(MONTH, MJT.TransactionDate)					,
				MO.ID					, MFT.ProductID			, MO.DescriptionEn				, MO.DescriptionAr					,
				MOM.TotalCost			, 0						, 0								, 0									,
				MOM.TotalQty			, SUM(MFT.FinishedQty)	, SUM(MFT.LostQty)				, 0									,
				0
			FROM ManFinishedJournals							MJT
				INNER JOIN ManFinishedJournalTrans				MFT	ON MJT.ID			= MFT.JournalID
				INNER JOIN ManProductionOrders					MO	ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials			MOM	ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@Products							IS NULL 
	  			OR MFT.ProductID					IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders							IS NULL 
				OR MO.ID							IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		  AND MONTH(MJT.TransactionDate)			>= MONTH(@FromDate)
		 -- AND CONVERT(DATE , MJT.TransactionDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MFT.ProductID , MO.DescriptionEn	, 
				 MO.DescriptionAr	, DATENAME(MONTH, MJT.TransactionDate) ,
				 MOM.TotalCost		, MOM.TotalQty


	END
	ELSE IF @PerMonth = 1 AND @FromDate IS NULL AND @ToDate IS NOT NULL 
	BEGIN

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID								, RptID					, MaterialIndicator					,OperationIndicator					,						
				QtyIndicator							, MonthName				, 
				ManOrderID								, ProductID				, OrderDescriptionEn				, OrderDescriptionAr				, 
				EstimatedMaterialCost					, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost				, 
				EstimatedQty							, ActualQty				, LossQty							, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT	
				@CompanyID								, @ID					, NULL								,NULL								,
				NULL									, DATENAME(MONTH,MJ.VoucherDate)							,
				MO.ID									, MJT.ProductID			, MO.DescriptionEn					, MO.DescriptionAr					,
				MOM.TotalCost							, SUM( MJT.NetTotal)	, 0									, 0									,
				MOM.TotalQty							, SUM(MJT.TotalQty)		, 0									, 0									,
				SUM(MJT.NetTotal) - MOM.TotalCost
			FROM ManMaterialJournals 				MJ
				INNER JOIN ManMaterialJournalTrans	MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders		MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@Products						IS NULL 
	  			OR MJT.ProductID				IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders						IS NULL 
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID	FROM #ManOrders	WHERE RptID = @ID))	
		 -- AND MONTH(MJ.VoucherDate)				>= MONTH( @FromDate)
		  AND CONVERT(DATE , MJ.VoucherDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MJT.ProductID						, MO.DescriptionEn	, 
				 MO.DescriptionAr	, DATENAME(MONTH, MJ.VoucherDate)	, MOM.TotalCost		,
				 MOM.TotalQty	

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID								, RptID					, MaterialIndicator					,OperationIndicator					,						
				QtyIndicator							, MonthName				, 
				ManOrderID								, ProductID				, OrderDescriptionEn				, OrderDescriptionAr				, 
				EstimatedMaterialCost					, ActualMaterialCost	, EstimatedOperationCost			, ActualOperationCost				, 
				EstimatedQty							, ActualQty				, LossQty							, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT		
				@CompanyID								, @ID					, NULL											,NULL					,
				NULL									, DATENAME(MONTH,MJ.JournalDate)										,
				MO.ID									, NULL					, MO.DescriptionEn								, MO.DescriptionAr		,
				0										, 0						, MOM.EstimatedTotalCost						, SUM(MJT.HourCost)		,
				MOT.TotalQty							, SUM(MJT.Hours), 0		, MOM.EstimatedTotalCost - SUM(MJT.HourCost)	,
				0
			FROM ManOperationJournals				MJ
				INNER JOIN ManOperationJournalTrans	MJT		ON MJT.JournalID	= MJ.ID
				INNER JOIN ManProductionOrders		MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderOperations	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
				INNER JOIN ManProductionOrderMaterials	MOT		ON MOT.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@ManOrders						IS NULL 
				OR MO.ID						IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		 -- AND MONTH(MJ.JournalDate)				>= MONTH( @FromDate)
		  AND CONVERT(DATE , MJ.JournalDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MO.DescriptionEn	, 
				 MO.DescriptionAr	, DATENAME(MONTH, MJ.JournalDate)  , --MO.Qty ,
				 MOM.EstimatedTotalCost

		INSERT INTO ManCostAnalysisTemp
			(	CompanyID					, RptID					, MaterialIndicator			, OperationIndicator				,						
				QtyIndicator				, MonthName				,
				ManOrderID					, ProductID				, OrderDescriptionEn		, OrderDescriptionAr				, 
				EstimatedMaterialCost		, ActualMaterialCost	, EstimatedOperationCost	, ActualOperationCost				, 
				EstimatedQty				, ActualQty				, LossQty					, OperationCostVariance				, 
				MaterialCostVariance
			)
		SELECT	
				@CompanyID					, @ID					, NULL						, NULL									,
				NULL						, DATENAME(MONTH,MJT.TransactionDate)				,
				MO.ID						, MFT.ProductID			, MO.DescriptionEn			, MO.DescriptionAr						,
				MOM.TotalCost				, 0						, 0							, 0										,
				MOM.TotalQty				, SUM(MFT.FinishedQty)	, SUM(MFT.LostQty)			, 0										,
				0
			FROM ManFinishedJournals						MJT
				INNER JOIN ManFinishedJournalTrans		MFT		ON MJT.ID			= MFT.JournalID
				INNER JOIN ManProductionOrders			MO		ON MJT.ManOrderID	= MO.ID
				INNER JOIN ManProductionOrderMaterials	MOM		ON MOM.ManOrderID	= MJT.ManOrderID AND MO.ID = MOM.ManOrderID
		WHERE (@Products							IS NULL 
	  			OR MFT.ProductID					IN (SELECT #Products.ProductID		FROM #Products	WHERE RptID = @ID))	
		  AND (@ManOrders							IS NULL 
				OR MO.ID							IN (SELECT #ManOrders.ManOrderID FROM #ManOrders	WHERE RptID = @ID))	
		 -- AND MONTH(MJT.TransactionDate)			>= MONTH(@FromDate)
		  AND CONVERT(DATE , MJT.TransactionDate)	<= CONVERT(DATE , @ToDate) 
		GROUP BY MO.ID				, MFT.ProductID , MO.DescriptionEn	, 
				 MO.DescriptionAr	, DATENAME(MONTH, MJT.TransactionDate) ,
				 MOM.TotalCost		, MOM.TotalQty


	END

	UPDATE ManCostAnalysisTemp
		SET QtyIndicator = (SELECT IndicatorImage 
								FROM  SysIndicatorDetails	
							WHERE id = 66 )
	WHERE RptID = @ID
		AND ActualQty > EstimatedQty

	UPDATE ManCostAnalysisTemp
		SET QtyIndicator = (SELECT IndicatorImage 
								FROM  SysIndicatorDetails	
							WHERE id = 65 )
	WHERE RptID = @ID
		AND ActualQty < EstimatedQty

	UPDATE ManCostAnalysisTemp
		SET MaterialIndicator = (SELECT IndicatorImage 
									FROM  SysIndicatorDetails	
								WHERE id = 65 )
	WHERE RptID = @ID
		AND ActualMaterialCost > EstimatedMaterialCost
	
END


-- SQL_STORED_PROCEDURE ManCostElements_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManCostElements_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @AllocatedPercentage		INT					DECLARE @AnnualAmount					DECIMAL (16, 8)
	DECLARE @ElementID					INT					DECLARE @TotalAllocatedPercentage		DECIMAL (16, 8)			
	DECLARE @MonthlyAmount				DECIMAL (16, 8)		DECLARE @HourlyCost						DECIMAL (16, 8)
	DECLARE @Active						BIT						
	DECLARE @DescriptionEn				VARCHAR(250)		DECLARE @AllocationID					INT	
	DECLARE @MounthlyHours				DECIMAL (16, 8)		DECLARE @CostElementID					INT
	DECLARE @Allocatedcost				DECIMAL (16, 8)		DECLARE @AllocationDate					DATETIME

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT  @AnnualAmount  = ISNULL(AnnualAmount,0)	, @MonthlyAmount = ISNULL(MonthlyAmount ,0) ,
			@MounthlyHours = ISNULL(MonthlyHours,0)	, @Active			= Active
		FROM ManCostElements	
	WHERE ID = @ID

	SET @HourlyCost = 0
	SET @HourlyCost =  @MonthlyAmount / @MounthlyHours
		
	SET @AllocationDate = GETDATE()
	
	UPDATE ManCostElements
		SET HourlyAmount = @HourlyCost
	WHERE ID = @ID

	SELECT @TotalAllocatedPercentage = ISNULL(SUM(AllocatedPercentage),0) 
		FROM ManCostElementAllocations
	WHERE CostElementID		= @ID
	  AND CompanyID			= @CompanyID
  
	IF ISNULL(@TotalAllocatedPercentage,0) <> 100 AND ISNULL(@Active,0) = 1
	BEGIN

		UPDATE ManCostElements 
			SET Active				= 0																		, 
				ValidationFlag		= 0																		,
				ValidationNote		='The Resource Will Not Be Active Untill The Total Alloction = 100' 
		WHERE ID		= @ID
		AND CompanyID	= @CompanyID
					
	END
	ELSE IF ISNULL(@TotalAllocatedPercentage,0) = 100
	BEGIN

		UPDATE ManCostElements 
			SET ValidationFlag		= 1		,
				ValidationNote		= NULL  
		WHERE ID		= @ID
		AND CompanyID	= @CompanyID

	END

	DECLARE ManElementAllocation CURSOR FOR
		SELECT ID , AllocatedPercentage , CostElementID , DescriptionEn 
			FROM ManCostElementAllocations
				WHERE CostElementID	= @ID
				  AND CompanyID		= @CompanyID

	OPEN  ManElementAllocation
	FETCH NEXT FROM  ManElementAllocation INTO @AllocationID , @AllocatedPercentage , @CostElementID , @DescriptionEn
	
			
	WHILE @@FETCH_STATUS = 0
	BEGIN
			
		SET @Allocatedcost = 0
		SET @Allocatedcost = ISNULL(@HourlyCost,0) * ISNULL(@AllocatedPercentage,0) / 100 
	 
		UPDATE ManCostElementAllocations
				SET CostPerHour =  @Allocatedcost
			WHERE ID = @AllocationID 

		EXECUTE ManResourceCostPerHourLog_CreateAutomatic	@AllocationID		, @Allocatedcost		,
															@DescriptionEn		, @DescriptionEn		, 
															@AllocationDate		, @CostElementID		,
															'Manually'			, NULL					,
															NULL				, NULL					,
															NULL				, NULL					,
															@CompanyID			, @UserID				,
															@LanguageID			, @ErrorMessage	OUTPUT
			 

		FETCH NEXT FROM  ManElementAllocation INTO	@AllocationID , @AllocatedPercentage , @CostElementID , @DescriptionEn
	
	END

	CLOSE ManElementAllocation
	DEALLOCATE ManElementAllocation

END


-- SQL_STORED_PROCEDURE ManCostJournal_Calculate_Backup


-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManCostJournal_Calculate_Backup] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	DECLARE @FPRODUCT	INT							DECLARE	@PRODID		INT								DECLARE @Qtyy				float	
	DECLARE @LEVEL		INT							DECLARE @DESC		nvarchar(250)					DECLARE @ProductTypeID		NVARCHAR(20)
	DECLARE @GhostFlag	BIT

	
	DECLARE @ProductID					INT
	DECLARE @ManOrderID					INT
	DECLARE @OPID						INT
	DECLARE @ResourceID					INT
	DECLARE	@OpCost						FLOAT
	DECLARE	@Amount						FLOAT
	DECLARE @FinalOrginalMatCost		FLOAT=0
	DECLARE @FinalOrginalOpCost			FLOAT=0
	DECLARE @FinalNewOpCost				FLOAT=0
	DECLARE @NewOpCost				FLOAT=0
	DECLARE @FinalNewMatCost			FLOAT=0
	DECLARE @AvgCost					FLOAT=0							DECLARE	@SiteID					INT
	DECLARE @Qty						INT								DECLARE	@StoreID				INT
	DECLARE @TotalAmount				FLOAT
	DECLARE	@ManOrderStatusID			VARCHAR(50)						DECLARE	@VoucherDate			DATE
	DECLARE	@ErrorMessage				VARCHAR(250)					DECLARE	@PostDate				DATE

	DECLARE @VarianceLedger				INT								DECLARE @TransFromDate			DATE
	DECLARE @TransToDate				DATE
		

	BEGIN

	SELECT @TransFromDate=TransactionFromDate,@TransToDate=TransactionToDate,@VarianceLedger=VarianceLedgerAccountID 
	FROM ManCostJournal
	WHERE ID=@ID


	DECLARE FinishedManOrders CURSOR FOR 
	select ID 
	FROM  ManOrders
	WHERE OrderStatusID = 'Finished'
	AND	  CONVERT(DATE,OrderDate) BETWEEN @TransFromDate AND @TransToDate


	OPEN FinishedManOrders
	FETCH NEXT FROM FinishedManOrders
		  INTO @ManOrderID

	WHILE @@FETCH_STATUS = 0
		BEGIN

	DECLARE MaterialManOrders CURSOR FOR 
	select ProductID,Amount 
	FROM  ManMaterialJournalTrans 
	WHERE ManOrderID = @ManOrderID


	OPEN MaterialManOrders
	FETCH NEXT FROM MaterialManOrders
		  INTO  @ProductID, @Amount



	WHILE @@FETCH_STATUS = 0
		BEGIN

	SELECT  @AvgCost=dbo.InvProduct_GetProductCost(@ProductID, NULL, NULL, 0, @TransToDate, @CompanyID)


				INSERT INTO ManCostJournalTransDetails(
									CompanyID,
									CostJournalID,
									ManOrderID,
									ProductID,
									OrigionalCost,
									NewCost,
									VarianceCost
									)
	
							VALUES(@CompanyID	,
								   @ID			,
								   @ManOrderID	,
								   @ProductID	,
								   @Amount		,
								   @AvgCost		,
								   @AvgCost-@Amount
								   )


		SET @FinalOrginalMatCost= @FinalOrginalMatCost + @Amount
		SET @FinalNewMatCost= @FinalNewMatCost + @AvgCost

	FETCH NEXT FROM MaterialManOrders
		  INTO  @ProductID, @Amount

		END

		CLOSE MaterialManOrders
		DEALLOCATE MaterialManOrders



	DECLARE OperationManOrders CURSOR FOR 
	select OperationID, ResourceID,Hours * HourCost
	FROM  ManOperationJournalTrans 
	WHERE ManOrderID=@ManOrderID


	OPEN OperationManOrders
	FETCH NEXT FROM OperationManOrders
		  INTO  @OPID,@ResourceID,@OpCost

	WHILE @@FETCH_STATUS = 0
		BEGIN

		set @NewOpCost= DBO.ManGetAccounteBalance (@TransFromDate,@TransToDate,@ResourceID)


								   INSERT INTO ManCostJournalTransDetails(
									CompanyID,
									CostJournalID,
									ManOrderID,
									OprationID,
									ResourceID,
									OrigionalCost,
									NewCost,
									VarianceCost
									)
	
							VALUES(@CompanyID	,
								   @ID			,
								   @ManOrderID	,
								   @OPID	,
								   @ResourceID		,
								   @OpCost		,
								   @NewOpCost,
								   @NewOpCost - @OpCost
								   )

    
		SET @FinalOrginalOpCost=@FinalOrginalOpCost + @OpCost
		SET @FinalNewOpCost=@FinalNewOpCost + @NewOpCost

	FETCH NEXT FROM OperationManOrders
		  INTO  @OPID,@ResourceID,@OpCost

		END

		CLOSE OperationManOrders
		DEALLOCATE OperationManOrders


			INSERT INTO ManCostJournalTrans(
									CompanyID,
									CostJournalID,
									ManOrderID,
									OrigionalCost,
									NewCost,
									VarianceCost
									)
	
							VALUES(@CompanyID	,
								   @ID			,
								   @ManOrderID	,
								   @FinalOrginalMatCost+@FinalOrginalOpCost		,
								   @FinalNewMatCost+@FinalNewOpCost		,
								   (@FinalNewMatCost+@FinalNewOpCost)-(@FinalOrginalMatCost+@FinalOrginalOpCost)
								   )

				
		  SET @FinalOrginalMatCost=0  
		  SET @FinalNewMatCost=0
		  SET @FinalOrginalOpCost=0
		  SET @FinalNewOpCost=0

	FETCH NEXT FROM FinishedManOrders
		  INTO @ManOrderID

		END

		CLOSE FinishedManOrders
		DEALLOCATE FinishedManOrders
			
	
	END

END






















-- SQL_STORED_PROCEDURE ManCostJournal_FinalApprove_Backup
-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManCostJournal_FinalApprove_Backup] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @ManOrderID								INT						DECLARE	@TotalVariance							FLOAT
	DECLARE @ResourceID								INT						DECLARE @NewCost								FLOAT
	DECLARE @ID_Journal								INT						DECLARE @ManFGLedgerAccountID					INT						
	DECLARE @LedgerAccountID_Variance				INT						DECLARE @JournalNameID							INT
	DECLARE @ID_Journal_Trans						INT						DECLARE @LedgerAccountID_OUT					INT
	DECLARE @OffsetLedgerAccountID_OUT				INT						DECLARE @CostELement							INT
	DECLARE @Identical								BIT						DECLARE @ElementID								INT
	DECLARE @OrigionalCost							FLOAT					DECLARE @TOTALHOURS								INT
	
	
	DECLARE @VoucherDate							DATE					DECLARE @LedgerAccountID						INT						
	DECLARE @JournalStatusID						NVARCHAR(50)			DECLARE @LJournalSeqID							INT
	DECLARE @LSeqID									INT						DECLARE @LVoucherID								NVARCHAR(50)
	DECLARE @LedgerAccountID_Material				INT						DECLARE @LedgerAccountID_Operation				INT
	DECLARE @TransCount								INT						DECLARE @ReferenceJournalID						INT

	DECLARE @MainCurrencyID							NVARCHAR(20)			
	DECLARE @DescriptionAr							NVARCHAR(250)			DECLARE @DescriptionEn							NVARCHAR(250)
	DECLARE @TotalDebit								FLOAT					DECLARE @TotalCredit							FLOAT  
	DECLARE @Note									NVARCHAR(250)			DECLARE @ReferenceDocument						NVARCHAR(50)			
	DECLARE @ReferenceDate							DATE					DECLARE @CreatedUser							NVARCHAR(20)			
	DECLARE @CreatedDate							DATE					DECLARE @ReferenceTableName						VARCHAR(100)			
	DECLARE @ReferenceTableRecordID					INT						DECLARE	@ErrorMessage							NVARCHAR(250)	

	BEGIN
		SELECT	TOP 1 @JournalNameID=LedgerJournalNameID,@LedgerAccountID_Variance=VarianceLedgerAccountID			
			           FROM ManParameter	
			SELECT	TOP 1
				 @ManFGLedgerAccountID = LedgerAccountID
			FROM INVPOSTINGPROFILEDETAILS
				WHERE InvPostingProfileID = 'Man-FG' AND PostingTypeID = 'All'

	DECLARE SumCostJournalTrans CURSOR FOR
	SELECT ManOrderID,VarianceCost 
		FROM ManCostJournalTrans 
	WHERE 	CostJournalID = @ID
	AND VarianceCost<>0

	OPEN SumCostJournalTrans
	FETCH NEXT FROM SumCostJournalTrans
		INTO @ManOrderID,@TotalVariance

		WHILE @@FETCH_STATUS = 0
			BEGIN
			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note				= '-'
			SET @JournalStatusID	= 'Created'
			SET @TotalDebit			= 0						SET @TotalCredit		= 0
			SET @ReferenceDocument	= NULL					SET @ReferenceDate		= NULL 
			SET @CreatedUser		= @UserID				SET @CreatedDate		= GETDATE()
		
			SET @DescriptionAr = 'قيد فروقات عملية التصنيع' + CONVERT( VARCHAR(30) , @CreatedDate) 
									+ ' - ' + ISNULL(@DescriptionEn , ' ')

			SET @DescriptionEn = 'Manufacturing Variance Journal ' + CONVERT( VARCHAR(30) , @CreatedDate) 
									+ ' - ' + ISNULL(@DescriptionEn , ' ')

			EXECUTE AccountJournal_CreateAutomatic  @JournalNameID			,	@VoucherDate, 
													@ID_Journal OUTPUT		,	@LVoucherID OUTPUT				, 
													@DescriptionEn			,	@DescriptionAr					, 
													@MainCurrencyID			,
													@ReferenceDocument		,	@ReferenceDate					,	
													@ReferenceTableName		,	@ReferenceTableRecordID			,	
													@CreatedUser			,		@CreatedDate				, 
													@CompanyID				,		 @UserID					, @LanguageID		,
													@Note					,		@ErrorMessage OUTPUT
	
			SET @ReferenceJournalID	= @ID_Journal
	

				IF @TotalVariance>0 
				BEGIN
						EXECUTE AccountJournalTrans_CreateAutomatic
								0								, @ID_Journal								, @LVoucherID					, 'Ledger'				,
								@ManFGLedgerAccountID			, 0											, @TotalVariance				,
								0								, 0											, @MainCurrencyID				, NULL					, 
								NULL							, NULL										, ''							,
								@DescriptionAr					, @DescriptionEn							, NULL							, NULL					,
								NULL							, @ReferenceTableName						, @ReferenceTableRecordID		, ''					,
								NULL							, @CompanyID								, @UserID						, @LanguageID			, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18,1)
							RETURN
						END			
						EXECUTE AccountJournalTrans_CreateAutomatic
								0								, @ID_Journal								, @LVoucherID					, 'Ledger'				,
								@LedgerAccountID_Variance		, @TotalVariance							, 0								,
								0								, 0											, @MainCurrencyID				, NULL					, 
								NULL							, NULL										, ''							,
								@DescriptionAr					, @DescriptionEn							, NULL							, NULL					,
								NULL							, @ReferenceTableName						, @ReferenceTableRecordID		, ''					,
								NULL							, @CompanyID								, @UserID						, @LanguageID			, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18,1)
							RETURN
						END	
						ELSE 
						IF @TotalVariance<0
						SET @TotalVariance=ABS(@TotalVariance)
						EXECUTE AccountJournalTrans_CreateAutomatic
								0								, @ID_Journal								, @LVoucherID					, 'Ledger'				,
								@ManFGLedgerAccountID			, @TotalVariance							, 0								,
								0								, 0											, @MainCurrencyID				, NULL					, 
								NULL							, NULL										, ''							,
								@DescriptionAr					, @DescriptionEn							, NULL							, NULL					,
								NULL							, @ReferenceTableName						, @ReferenceTableRecordID		, ''					,
								NULL							, @CompanyID								, @UserID						, @LanguageID			, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18,1)
							RETURN
						END				
						EXECUTE AccountJournalTrans_CreateAutomatic
								0								, @ID_Journal								, @LVoucherID					, 'Ledger'				,
								@LedgerAccountID_Variance		, 0											, @TotalVariance				,
								0								, 0											, @MainCurrencyID				, NULL					, 
								NULL							, NULL										, ''							,
								@DescriptionAr					, @DescriptionEn							, NULL							, NULL					,
								NULL							, @ReferenceTableName						, @ReferenceTableRecordID		, ''					,
								NULL							, @CompanyID								, @UserID						, @LanguageID			, 
								@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
								@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
						IF( ISNULL(@LedgerAccountID_OUT , 0 ) = 0 )
						BEGIN
							RAISERROR(@ErrorMessage ,18,1)
							RETURN
						END	
					END
		FETCH NEXT FROM SumCostJournalTrans
		INTO @ManOrderID,@TotalVariance
		END
		CLOSE		SumCostJournalTrans
		DEALLOCATE	SumCostJournalTrans

	DECLARE CostJournalTransDetails CURSOR FOR
	select DISTINCT ResourceID,NewCost from ManCostJournalTransDetails 
	where 	CostJournalID=@ID
	AND VarianceCost<>0
	AND ResourceID IS NOT NULL

	OPEN CostJournalTransDetails
	FETCH NEXT FROM CostJournalTransDetails
		INTO @ResourceID,@NewCost

			WHILE @@FETCH_STATUS = 0
			BEGIN
			    DECLARE CostElementsDetails CURSOR FOR
				SELECT  CostElementID,B.ID
				FROM Dimensions a inner join ManCostElementAllocations b on a.LinkedRecordID = b.ID
				WHERE a.LinkedTable='ManCostElementAllocations' and 
				ISNULL(a.SiteID,0) = (SELECT ISNULL(SiteID,0) FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) and
				ISNULL (a.OrgID,0) = (SELECT ISNULL( OrgID,0)  FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) and
				ISNULL(a.ProjectID,0) = (SELECT ISNULL(ProjectID,0) FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) and
				ISNULL(a.SalesDivisionID,0) = (SELECT ISNULL(SalesDivisionID,0) FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) and
				ISNULL (a.OrgCategoryID,0) = (SELECT ISNULL( OrgCategoryID,0)  FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) and
				ISNULL (a.EmpID,0) = (SELECT ISNULL( EmpID,0)  FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) and
				ISNULL (a.StoreID,0) = (SELECT ISNULL( StoreID,0)  FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) and
				ISNULL (a.FAID,0) = (SELECT ISNULL( FAID,0)  FROM Dimensions WHERE LinkedTable='ManResources' AND LinkedRecordID = @ResourceID AND AllocationPercentage = 100) 


				OPEN CostElementsDetails
				FETCH NEXT FROM CostElementsDetails
				INTO		@CostElement			,@ElementID
				WHILE @@FETCH_STATUS = 0				
				BEGIN
					SELECT @Identical=ISNULL(IdenticalWithActual,0) FROM ManCostElements
					 WHERE ID=@CostElement
					 IF @Identical=1
				BEGIN
				SELECT @TOTALHOURS=SUM(HOURS)  FROM ManOperationJournalTrans
				WHERE
				ResourceID=@ResourceID
				AND ManOrderID IN(SELECT DISTINCT ManOrderID FROM  ManCostJournalTrans)


				 --UPDATE ManCostElementAllocations 
					--SET OldStandardCostPerHour=StandardCostPerHour, StandardCostPerHour=ROUND((@NewCost/@TOTALHOURS),1)
				 --WHERE  ID = @ElementID
				 --AND CostElementID = @CostELement

				 Execute ManResourceCostPerHourLogsInsert	@ElementID ,	 @CompanyID  ,	@UserID,	'Automatic' 
				 END
					FETCH NEXT FROM CostElementsDetails
						INTO  @CostElement,@ElementID
					END
					CLOSE CostElementsDetails
					DEALLOCATE CostElementsDetails

		FETCH NEXT FROM CostJournalTransDetails
		INTO @ResourceID,@NewCost
			END
		CLOSE CostJournalTransDetails
		DEALLOCATE CostJournalTransDetails
	END
-------------------- Update the status 
	UPDATE ManCostJournal
			SET JournalStatusID = 'Posted'
				WHERE ID = @ID
END






















-- SQL_STORED_PROCEDURE ManCostJournals_Calculate
-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManCostJournals_Calculate]
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN

	DECLARE @JournalStatusID				VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate						DATE

	DECLARE @ManOrderID						INT

	DECLARE @CostJournalTrans				INT
	DECLARE @PlanOperationID				INT					DECLARE @ResourceID					INT
	DECLARE	@OperationCost					DECIMAL(18,6)		DECLARE @NewOperationCost			DECIMAL(18,6)
	DECLARE @TotalOperationCost				DECIMAL(18,6)		DECLARE @TotalNewOperationCost		DECIMAL(18,6)
	DECLARE @VarianceCost					DECIMAL(18,6)

	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@JournalStatusID	= JournalStatusID			,
			@FromDate			= TransactionFromDate		,
			@ToDate				= TransactionToDate
		FROM ManCostJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Created'
	BEGIN

		SELECT MCJT.ManOrderID
			INTO #ProductionOrders_Used
			FROM ManCostJournalTrans MCJT
					INNER JOIN ManCostJournals MCJ ON MCJ.ID = MCJT.CostJournalID
		WHERE CostJournalID								<> @ID
		  AND MCJ.JournalStatusID						<> 'Rejected'
		  AND CONVERT(DATE, MCJ.TransactionFromDate)	>= CONVERT(DATE, @FromDate)
		  AND CONVERT(DATE, MCJ.TransactionToDate)		<= CONVERT(DATE, @ToDate)

		SELECT *
			INTO #CostJournalTransDetails
			FROM ManCostJournalTransDetails
		WHERE 1 = 2

		DELETE FROM #CostJournalTransDetails

		--## ManProductionOrders ##-- START
		DECLARE ManProductionOrders CURSOR FOR
			SELECT DISTINCT MPO.ID
				FROM ManProductionOrders MPO
					WHERE MPO.OrderStatusID				= 'Finished'
					  AND CONVERT(DATE, MPO.OrderDate)	>= CONVERT(DATE, @FromDate)
					  AND CONVERT(DATE, MPO.OrderDate)	<= CONVERT(DATE, @ToDate)
					  AND NOT EXISTS(SELECT 1
										FROM #ProductionOrders_Used Temp
											WHERE Temp.ManOrderID = MPO.ID )

		OPEN ManProductionOrders

		FETCH NEXT FROM ManProductionOrders INTO @ManOrderID

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @CostJournalTrans = NULL

			INSERT INTO ManCostJournalTrans
                (	CompanyID			, CostJournalID		, ManOrderID		,
					OrigionalCost		, NewCost			, VarianceCost		,
					Note				)
			VALUES
				(	@CompanyID			, @ID				, @ManOrderID		,
					0					, 0					, 0					,
					NULL				)

			SET @CostJournalTrans = SCOPE_IDENTITY()

			--## ManOperationJournalTrans ##-- START
			DECLARE ManOperationJournalTrans CURSOR FOR
				SELECT PlanOperationID , ResourceID , SUM(ISNULL(TotalCost,0))
					FROM ManOperationJournalTrans OJT
							INNER JOIN ManOperationJournals OJ	ON OJT.JournalID = OJ.ID
						WHERE OJT.ManOrderID		= @ManOrderID
						  AND OJ.JournalStatusID	= 'Posted'
							GROUP BY PlanOperationID , ResourceID , ManOrderOperationID

			OPEN ManOperationJournalTrans

			FETCH NEXT FROM ManOperationJournalTrans INTO  @PlanOperationID , @ResourceID , @OperationCost

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @NewOperationCost	= 0
				SET @NewOperationCost	= DBO.ManGetAccountBalance(@FromDate , @ToDate , @ResourceID)
				SET @NewOperationCost	= ISNULL(@NewOperationCost, 0)

				INSERT INTO #CostJournalTransDetails
                    (	CompanyID			, CostJournalID			, CostJournalTransID	,
						ManOrderID			, PlanOperationID		, ResourceID			,
						OrigionalCost		, NewCost				,
						VarianceCost								)
				VALUES
					(	@CompanyID			, @ID					, @CostJournalTrans		,
						@ManOrderID			, @PlanOperationID		, @ResourceID			,
						@OperationCost		, @NewOperationCost		,
						@NewOperationCost - @OperationCost			)

				FETCH NEXT FROM ManOperationJournalTrans INTO  @PlanOperationID , @ResourceID , @OperationCost

			END

			CLOSE ManOperationJournalTrans
			DEALLOCATE ManOperationJournalTrans
			--## ManMaterialJournalTrans ##-- END

			FETCH NEXT FROM ManProductionOrders INTO @ManOrderID

		END

		CLOSE ManProductionOrders
		DEALLOCATE ManProductionOrders
		--## ManProductionOrders ##-- END

		INSERT INTO ManCostJournalTransDetails
            (	CompanyID			, CostJournalID			, CostJournalTransID	,
				ManOrderID			, PlanOperationID		, ResourceID			,
				OrigionalCost		, NewCost				,
				VarianceCost								)
		SELECT	CompanyID			, CostJournalID			, CostJournalTransID	,
				ManOrderID			, PlanOperationID		, ResourceID			,
				OrigionalCost		, NewCost				,
				VarianceCost
			FROM #CostJournalTransDetails
		WHERE CostJournalID = @ID

		SELECT	CostJournalID						CostJournalID		,
				CostJournalTransID					CostJournalTransID	,
				SUM(ISNULL(OrigionalCost, 0))		TotalOrigionalCost	,
				SUM(ISNULL(NewCost		, 0))		TotalNewCost
			INTO #CostJournalTransDetails_Total
			FROM ManCostJournalTransDetails
		WHERE CostJournalID = @ID
		GROUP BY CostJournalID, CostJournalTransID

		UPDATE ManCostJournalTrans
			SET OrigionalCost	= ISNULL(TotalOrigionalCost	, 0)									,
				NewCost			= ISNULL(TotalNewCost		, 0)									,
				VarianceCost	= ISNULL(TotalNewCost		, 0) - ISNULL(TotalOrigionalCost, 0)
			FROM ManCostJournalTrans CJT
					INNER JOIN #CostJournalTransDetails_Total CJTD	ON	CJT.ID				= CJTD.CostJournalTransID
																	AND	CJT.CostJournalID	= CJTD.CostJournalID
		WHERE CJT.CostJournalID = @ID

		DROP TABLE #CostJournalTransDetails_Total
		DROP TABLE #CostJournalTransDetails

		UPDATE ManCostJournals
			SET JournalStatusID = 'Calculated'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage	= 'Status should be Created' 

		IF @LanguageID = 2
			SET @ErrorMessage	= ' الحاله يجب ان تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManCostJournals_Calculate_OLD

-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManCostJournals_Calculate_OLD] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN

	DECLARE @VarianceLedger					INT				DECLARE @TransFromDate					DATE
	DECLARE @TransToDate					DATE			DECLARE @JournalStatusID				VARCHAR(50)

	DECLARE @ManOrderID						INT

	DECLARE @ProductID						INT
	DECLARE @AvgCost						DECIMAL(18,6)		DECLARE	@Amount						DECIMAL(18,6)
	DECLARE @FinalNewMaterialCost			DECIMAL(18,6)		DECLARE @FinalOrginalMaterialCost	DECIMAL(18,6)

	DECLARE @OperationID					INT
	DECLARE @ResourceID						INT					DECLARE	@OperationCost				DECIMAL(18,6)
	DECLARE @NewOperationCost				DECIMAL(18,6)
	DECLARE @FinalOrginalOperationCost		DECIMAL(18,6)		DECLARE @FinalNewOperationCost		DECIMAL(18,6)

	DECLARE @FinalOrginalCost				DECIMAL(18,6)		DECLARE @FinalNewCost				DECIMAL(18,6)
	DECLARE @VarianceCost					DECIMAL(18,6)

	DECLARE	@ErrorMessage					VARCHAR(255)

	SELECT	@TransFromDate		= TransactionFromDate		,
			@TransToDate		= TransactionToDate			,
			@JournalStatusID	= JournalStatusID			,
			@VarianceLedger		= VarianceLedgerAccountID
		FROM ManCostJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Created'
	BEGIN

		--## ManProductionOrders ##-- START
		DECLARE ManProductionOrders CURSOR FOR
			SELECT DISTINCT ID
				FROM ManProductionOrders
					WHERE OrderStatusID				= 'Finished'
					  AND CONVERT(DATE, OrderDate)	BETWEEN CONVERT(DATE, @TransFromDate) AND CONVERT(DATE, @TransToDate)

		OPEN ManProductionOrders

		FETCH NEXT FROM ManProductionOrders INTO @ManOrderID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @FinalOrginalMaterialCost		= 0
			SET @FinalNewMaterialCost			= 0
			SET @FinalOrginalOperationCost		= 0
			SET @FinalNewOperationCost			= 0

			SET @FinalOrginalCost				= 0
			SET @FinalNewCost					= 0
			SET @VarianceCost					= 0

			----### ManMaterialJournalTrans ##-- START
			--DECLARE ManMaterialJournalTrans CURSOR FOR
			--	SELECT ProductID , ISNULL(SUM(Amount),0)
			--		FROM ManMaterialJournalTrans			MJT
			--				INNER JOIN ManMaterialJournals	MJ	ON MJT.JournalID = MJ.ID
			--			WHERE MJT.ManOrderID		= @ManOrderID
			--			  AND MJ.JournalStatusID	= 'Posted'
			--			GROUP BY ProductID

			--OPEN ManMaterialJournalTrans

			--FETCH NEXT FROM ManMaterialJournalTrans INTO @ProductID , @Amount

			--WHILE @@FETCH_STATUS = 0
			--BEGIN

			--	SET @AvgCost = 0

			--	SET @AvgCost = dbo.InvProduct_GetProductCost(@ProductID, NULL, NULL, 0, @TransToDate, @CompanyID)

			--	INSERT INTO ManCostJournalTransDetails
   --                 (	CompanyID	, CostJournalID	, ManOrderID	, ProductID		,
			--			OprationID	, ResourceID	, OrigionalCost	,
			--			NewCost		, VarianceCost
			--		)
			--	VALUES
			--		(	@CompanyID	, @ID			, @ManOrderID	, @ProductID	,
			--			NULL		, NULL			, @Amount		,
			--			@AvgCost	, @AvgCost - @Amount
			--		)

			--	SET @FinalOrginalMaterialCost	= ISNULL(@FinalOrginalMaterialCost,0) + ISNULL(@Amount,0)
			--	SET @FinalNewMaterialCost		= ISNULL(@FinalNewMaterialCost,0) +ISNULL(@AvgCost,0)

			--	FETCH NEXT FROM ManMaterialJournalTrans INTO @ProductID , @Amount

			--END

			--CLOSE ManMaterialJournalTrans
			--DEALLOCATE ManMaterialJournalTrans
			----## ManMaterialJournalTrans ##-- END

			--## ManOperationJournalTrans ##-- START
			DECLARE ManOperationJournalTrans CURSOR FOR
				SELECT PlanOperationID , ResourceID , SUM(ISNULL(TotalCost,0))
					FROM ManOperationJournalTrans OJT
							INNER JOIN ManOperationJournals OJ	ON OJT.JournalID = OJ.ID
						WHERE OJT.ManOrderID		= @ManOrderID
						  AND OJ.JournalStatusID	= 'Posted'
						GROUP BY PlanOperationID , ResourceID , ManOrderOperationID

			OPEN ManOperationJournalTrans

			FETCH NEXT FROM ManOperationJournalTrans INTO  @OperationID , @ResourceID , @OperationCost

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @NewOperationCost = 0
				SET @NewOperationCost = DBO.ManGetAccountBalance(@TransFromDate , @TransToDate , @ResourceID)

				INSERT INTO ManCostJournalTransDetails
                    (	CompanyID			, CostJournalID			, ManOrderID		, ProductID	,
						OprationID			, ResourceID			, OrigionalCost		,
						NewCost				, VarianceCost								)
				VALUES
					(	@CompanyID			, @ID					, @ManOrderID		, NULL		,
						@OperationID		, @ResourceID			, @OperationCost	,
						@NewOperationCost	, @NewOperationCost - @OperationCost		)

				SET @FinalOrginalOperationCost	= ISNULL(@FinalOrginalOperationCost	, 0) + ISNULL(@OperationCost	, 0)
				SET @FinalNewOperationCost		= ISNULL(@FinalNewOperationCost		, 0) + ISNULL(@NewOperationCost	, 0)

				FETCH NEXT FROM ManOperationJournalTrans INTO  @OperationID , @ResourceID , @OperationCost

			END

			CLOSE ManOperationJournalTrans
			DEALLOCATE ManOperationJournalTrans
			--## ManMaterialJournalTrans ##-- END

			SET @FinalOrginalCost	= ISNULL(@FinalOrginalMaterialCost	, 0) + ISNULL(@FinalOrginalOperationCost, 0)
			SET @FinalNewCost		= ISNULL(@FinalNewMaterialCost		, 0) + ISNULL(@FinalNewOperationCost	, 0)
			SET @VarianceCost		= ISNULL(@FinalNewCost				, 0) - ISNULL(@FinalOrginalCost			, 0)

			INSERT INTO ManCostJournalTrans
                (	CompanyID			, CostJournalID	, ManOrderID		,
					OrigionalCost		, NewCost		, VarianceCost		,
					Note				)
			VALUES
				(	@CompanyID			, @ID			, @ManOrderID		,
					@FinalOrginalCost	, @FinalNewCost	, @VarianceCost		,
					''					)

			FETCH NEXT FROM ManProductionOrders INTO @ManOrderID

		END

		CLOSE ManProductionOrders
		DEALLOCATE ManProductionOrders
		--## ManProductionOrders ##-- END

		UPDATE ManCostJournals
			SET JournalStatusID = 'Calculated'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage	= 'Status should be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage	= ' الحاله يجب ان تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManCostJournals_Clear
-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManCostJournals_Clear] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @JournalStatusID		varchar(50)					
	
	DECLARE	@ErrorMessage			VARCHAR(255)

	SELECT @JournalStatusID = JournalStatusID
		FROM ManCostJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Calculated'
	BEGIN
		
		DELETE FROM ManCostJournalTrans
			WHERE CostJournalID = @ID

		DELETE FROM ManCostJournalTransDetails
			WHERE CostJournalID = @ID

		UPDATE ManCostJournals
			SET JournalStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage	= 'Status should be Calculated' 

		IF @LanguageID = 2
			SET @ErrorMessage	= ' الحاله يجب ان تكون محسوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManCostJournals_Create
-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManCostJournals_Create] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @JournaCode				VARCHAR(50)		DECLARE @CostJournalSeqID			INT	
	DECLARE @JournalStatusID		VARCHAR(50)		DECLARE @VoucherDate				DATE

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT	@JournaCode			= Code				, @VoucherDate		= TransactionToDate			,
			@JournalStatusID	= JournalStatusID
		FROM ManCostJournals
	WHERE ID = @ID

	SET @VoucherDate = GETDATE()

	IF @JournalStatusID = 'Created'
	BEGIN

		IF @JournaCode = '****'
		BEGIN

			SELECT @CostJournalSeqID = CostJournalSeqID
				FROM ManParameter
			WHERE ID = 1

			IF @CostJournalSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Material Journal ID Sequence Is Not Defined In The Project Parameter' 

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم دفتر الموارد غير معرف فى متغيرات المشاريع'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@CostJournalSeqID	,
													@CompanyID			, @VoucherDate			,
													@JournaCode OUTPUT	, @ErrorMessage OUTPUT	, 1

			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			UPDATE ManCostJournals
				SET Code = @JournaCode
			WHERE ID = @ID

		END

	END

END


-- SQL_STORED_PROCEDURE ManCostJournals_FinalApprove
-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManCostJournals_FinalApprove] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @JournaCode							VARCHAR(50)			DECLARE @CostJournalSeqID			INT
	DECLARE @VarianceLedger						INT					DECLARE @TransFromDate				DATE
	DECLARE @TransToDate						DATE				DECLARE @JournalStatusID			VARCHAR(50)

	DECLARE @VoucherDate						DATE				DECLARE @VoucherID					VARCHAR(50)

	DECLARE @ManOrderID							INT					DECLARE	@VarianceCost				DECIMAL(18,6)

	DECLARE @ResourceID							INT					DECLARE @NewCost					DECIMAL(18,6)

	DECLARE @CostELementID						INT					DECLARE @ElementID					INT
	DECLARE @Totalhours							DECIMAL(18,6)		DECLARE @Identical					BIT
	DECLARE @TotalAllocatedPercentage			DECIMAL(18,6)

	DECLARE	@MainCurrencyID						VARCHAR(4)

	DECLARE @ID_Journal							INT					DECLARE @ManFGLedgerAccountID		INT
	DECLARE @LedgerAccountID_Variance			INT					DECLARE @JournalNameID				INT
	DECLARE @ID_Journal_Trans					INT					DECLARE @LedgerAccountID_OUT		INT
	DECLARE @OffsetLedgerAccountID_OUT			INT

	DECLARE @LedgerAccountID					INT					DECLARE @ReferenceJournalID			INT	

	DECLARE @DescriptionAr						NVARCHAR(250)		DECLARE @DescriptionEn				NVARCHAR(250)
	DECLARE @Note								NVARCHAR(250)

	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate				DATE
	DECLARE @CreatedDate						DATE				DECLARE @CreatedUser				INT
	DECLARE @ReferenceTableName					VARCHAR(50)			DECLARE @ReferenceTableRecordID		INT

	DECLARE @TransID							INT
	DECLARE @TransCount							INT					DECLARE	@ErrorMessage				NVARCHAR(250)

	SELECT	@JournaCode					= Code						, @TransFromDate	= TransactionFromDate		,
			@TransToDate				= TransactionToDate			, @JournalStatusID	= JournalStatusID			,
			@LedgerAccountID_Variance	= VarianceLedgerAccountID 
		FROM ManCostJournals
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'ManCostJournals'
	SET	@ReferenceTableRecordID = @ID

	IF @JournalStatusID = 'Calculated'
	BEGIN

		DELETE FROM ManCostJournalTrans
			WHERE CostJournalID				= @ID
			  AND ISNULL(VarianceCost, 0)	= 0

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ManCostJournalTrans
		WHERE CostJournalID = @ID

		IF ISNULL(@TransCount, 0 ) = 0
		BEGIN

			SET @ErrorMessage = 'There Is No Transaction Records'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لاتوجد حركات لها كمية'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		IF @LedgerAccountID_Variance IS NULL
		BEGIN

			SELECT @LedgerAccountID_Variance = VarianceLedgerAccountID
				FROM ManParameter
			WHERE ID = 1

			IF @LedgerAccountID_Variance IS NULL
			BEGIN

				SET @ErrorMessage = 'Variance Ledger Account is not defined in Manufacturing Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'Variance Ledger Account is not defined in Manufacturing Parameter'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		SET @ManFGLedgerAccountID = DBO.InvProduct_GetLedgerAccountID(NULL , 'Man-FG')

		IF @ManFGLedgerAccountID IS NULL
		BEGIN

			SET @ErrorMessage = 'Manfacturing FG Posting Profile is not defined, Go to Inventory Posting Profile '

			IF @LanguageID = 2
				SET @ErrorMessage = 'Manfacturing FG Posting Profile is not defined, Go to Inventory Posting Profile '
							
			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		-- ### ### ### Check The lines data ### ### -- END

		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		SELECT	@JournalNameID = LedgerJournalNameID
			FROM ManParameter
		WHERE ID = 1

		IF @JournalNameID IS NULL 
		BEGIN

			SET @ErrorMessage = 'Journal Name ID IS NULL'

			IF @LanguageID = 2
				SET @ErrorMessage = 'اسم دفتر القيد غير موجود'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		SET @VoucherID			= @JournaCode
		SET @VoucherDate		= @TransToDate
		SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
		SET	@Note				= '-'
		SET @JournalStatusID	= 'Created'
		SET @ReferenceDocument	= NULL
		SET @ReferenceDate		= NULL 
		SET @CreatedUser		= @UserID
		SET @CreatedDate		= GETDATE()

		SET @DescriptionEn = 'Automatic Manufacturing Variance Journal ' + CONVERT( VARCHAR(30) , @VoucherDate)
								+ ' - ' + ISNULL(@DescriptionEn , ' ')

		SET @DescriptionAr = 'قيد فروقات عملية التصنيع ' + CONVERT( VARCHAR(30) , @VoucherDate)
								+ ' - ' + ISNULL(@DescriptionEn , ' ')

		EXECUTE AccountJournal_CreateAutomatic	@JournalNameID			, @VoucherDate				,
												@ID_Journal		OUTPUT	, @VoucherID OUTPUT			,
												@DescriptionAr			, @DescriptionEn			, @MainCurrencyID	,
												@ReferenceDocument		, @ReferenceDate			,
												@ReferenceTableName		, @ReferenceTableRecordID	,
												@CreatedUser			, @CreatedDate				,
												@CompanyID				, @UserID					, @LanguageID		,
												@Note					, @ErrorMessage OUTPUT

		SET @ReferenceJournalID	= @ID_Journal
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		DECLARE ManCostJournalTrans CURSOR FOR
			SELECT ID , ManOrderID , ISNULL(VarianceCost, 0)
				FROM ManCostJournalTrans
					WHERE CostJournalID	= @ID
					  AND VarianceCost	<> 0

		OPEN ManCostJournalTrans

		FETCH NEXT FROM ManCostJournalTrans INTO @TransID , @ManOrderID , @VarianceCost

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET	@ReferenceTableName		= 'ManCostJournalTrans'
			SET	@ReferenceTableRecordID = @TransID

			IF @VarianceCost > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @ManFGLedgerAccountID					,
																	0								, @VarianceCost							,
																	0								, 0										,
																	@MainCurrencyID					, 1										,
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
																	'Ledger'						, @LedgerAccountID_Variance				,
																	@VarianceCost					, 0										,
																	0								, 0										,
																	@MainCurrencyID					, 1										,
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

			ELSE IF @VarianceCost < 0
			BEGIN

				SET @VarianceCost = @VarianceCost * -1

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @ManFGLedgerAccountID					,
																	@VarianceCost					, 0										,
																	0								, 0										,
																	@MainCurrencyID					, 1										,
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
																	'Ledger'						, @LedgerAccountID_Variance				,
																	0								, @VarianceCost							,
																	0								, 0										,
																	@MainCurrencyID					, 1										,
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

			FETCH NEXT FROM ManCostJournalTrans INTO @TransID , @ManOrderID , @VarianceCost

		END

		CLOSE ManCostJournalTrans
		DEALLOCATE ManCostJournalTrans

		SELECT	ResourceID				ResourceID	,
				SUM(ISNULL(Hours, 0))	Hours_Sum
			INTO #OperationJournalTrans_Resource
			FROM ManOperationJournalTrans
		WHERE ManOrderID IN ( SELECT DISTINCT ManOrderID
									FROM ManCostJournalTrans )
		GROUP BY ResourceID

		SELECT	CostElementID						CostElementID				, 
				ISNULL(SUM(AllocatedPercentage),0)	TotalAllocatedPercentage
			INTO #CostElementAllocations_SumPercentage
			FROM ManCostElementAllocations
		GROUP BY CostElementID

		DECLARE CostJournalTransDetails CURSOR FOR
			SELECT DISTINCT ResourceID , ISNULL(NewCost, 0)
				FROM ManCostJournalTransDetails
					WHERE CostJournalID				= @ID
					  AND ISNULL(VarianceCost,	0)	<> 0
					  AND ResourceID				IS NOT NULL

		OPEN CostJournalTransDetails

		FETCH NEXT FROM CostJournalTransDetails INTO @ResourceID , @NewCost

		WHILE @@FETCH_STATUS = 0
		BEGIN

			DECLARE CostElementsDetails CURSOR FOR
				SELECT MCEA.CostElementID , MCEA.ID
					FROM Dimensions D
							INNER JOIN ManCostElementAllocations	MCEA	ON	D.LinkedRecordID			= MCEA.ID
							INNER JOIN ManCostElements				MC		ON	MC.ID						= MCEA.CostElementID
							INNER JOIN Dimensions					D_MR	ON	D_MR.LinkedTable			= 'ManResources'
																			AND D_MR.LinkedRecordID			= @ResourceID
																			AND D_MR.AllocationPercentage	= 100
						WHERE D.LinkedTable						= 'ManCostElementAllocations'
						  AND ISNULL(MC.IdenticalWithActual, 0)	= 1
						  AND ISNULL(MC.Active			, 0)	= 1
						  AND ISNULL(D.SiteID			, 0)	= ISNULL(D_MR.SiteID			, 0)
						  AND ISNULL(D.StoreID			, 0)	= ISNULL(D_MR.StoreID			, 0)
						  AND ISNULL(D.OrgID			, 0)	= ISNULL(D_MR.OrgID				, 0)
						  AND ISNULL(D.OrgCategoryID	, 0)	= ISNULL(D_MR.OrgCategoryID		, 0)
						  AND ISNULL(D.EmpID			, 0)	= ISNULL(D_MR.EmpID				, 0)
						  AND ISNULL(D.ProjectID		, 0)	= ISNULL(D_MR.ProjectID			, 0)
						  AND ISNULL(D.SalesDivisionID	, 0)	= ISNULL(D_MR.SalesDivisionID	, 0)
						  AND ISNULL(D.FAID				, 0)	= ISNULL(D_MR.FAID				, 0)

			OPEN CostElementsDetails

			FETCH NEXT FROM CostElementsDetails INTO @CostElementID , @ElementID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @Totalhours = 0

				SELECT @Totalhours = ISNULL(Hours_Sum, 0)
					FROM #OperationJournalTrans_Resource
				WHERE ResourceID = @ResourceID

				SET @Totalhours = ISNULL(@Totalhours, 0)

				UPDATE ManCostElements
					SET HourlyAmount	= @NewCost / @Totalhours	,
						MonthlyAmount	= @NewCost					,
						MonthlyHours	= @Totalhours				,
						AnnualAmount	= @NewCost	* 12
				WHERE ID = @CostELementID

				EXECUTE ManCostElements_Create NULL , @CostELementID , @CompanyID , @UserID , @LanguageID

				SET @TotalAllocatedPercentage = 0

				SELECT @TotalAllocatedPercentage = ISNULL(TotalAllocatedPercentage, 0)
					FROM #CostElementAllocations_SumPercentage
				WHERE CostElementID = @CostELementID

				SET @NewCost = (@NewCost / @Totalhours) / ISNULL(@TotalAllocatedPercentage,0)

				EXECUTE ManResourceCostPerHourLog_CreateAutomatic	@ElementID				, @NewCost					,
																	@DescriptionEn			, @DescriptionEn			,
																	@VoucherDate			, @CostElementID			,
																	'Automatic'				, NULL						,
																	NULL					, NULL						,
																	NULL					, NULL						,
																	@CompanyID				, @UserID					,
																	@LanguageID				, @ErrorMessage		 OUTPUT

				FETCH NEXT FROM CostElementsDetails INTO @CostElementID , @ElementID

			END
			CLOSE CostElementsDetails
			DEALLOCATE CostElementsDetails

			FETCH NEXT FROM CostJournalTransDetails INTO @ResourceID , @NewCost

		END

		CLOSE CostJournalTransDetails
		DEALLOCATE CostJournalTransDetails

		DROP TABLE #CostElementAllocations_SumPercentage
		DROP TABLE #OperationJournalTrans_Resource

		IF @ID_Journal IS NOT NULL
				EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
													@CompanyID	, @UserID		, @LanguageID

		UPDATE ManCostJournals
			SET	JournalStatusID		= 'Posted'		,
				LedgerVoucherID		= @VoucherID	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()			
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage	= 'Status should be Calculated' 
		
		IF @LanguageID = 2
			SET @ErrorMessage	= ' Status should be Calculated'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManCostJournals_Reject
CREATE PROCEDURE [dbo].[ManCostJournals_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @JournalStatusID		VARCHAR(50)

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT @JournalStatusID	= JournalStatusID
		FROM ManCostJournals
	WHERE ID = @ID

	IF @JournalStatusID IN('Calculated','Created')
	BEGIN

		DELETE FROM ManCostJournalTransDetails
			WHERE CostJournalID = @ID

		DELETE FROM ManCostJournalTrans
			WHERE CostJournalID = @ID

 		UPDATE ManCostJournals
			SET JournalStatusID = 'Rejected'	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be calculated or created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be calculated or created'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManDailyProductionRpt_Create

CREATE PROCEDURE[dbo].[ManDailyProductionRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE	
	DECLARE	@Companies							VARCHAR(MAX)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr				VARCHAR(MAX)
	DECLARE @ManOrderId							INT
	DECLARE @ManOrderStatus						VARCHAR(50)
	DECLARE @DESC								VARCHAR(250)

	-- Delete temp table
	DELETE FROM ManDailyProductionTemp
		WHERE RptID = @ID

	-- Set Values	
	SELECT	@FromDate				= FromDate				, @ToDate				= ToDate	,
		    @ManOrderStatus			= ManOrderStatus		,
			@DESC					= ReportDescription		,
			@Companies				= Companies
		FROM ManDailyProductionRpt
	WHERE ID = @ID

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #SalesContractsCompanies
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
												FROM #SalesContractsCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesContractsCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	INSERT INTO ManDailyProductionTemp
		(	CompanyID								, RptID								, 
			ManOrderID								,
			ProductID								, ProdDesc							,
			ManOrderStatusID						, OrderQty							,
			ActualQty								, MainUomID							,
			StartTime								, StopTime							,
			Hours									, DescriptionEn						)

	SELECT	@CompanyID								, @ID								, 
			MO.ID									,
			MOF.ProductID							, MO.DescriptionEn					,
			MO.OrderStatusID						, MOF.Qty							,
			MFT.FinishedQty							, NULL								,
			--MO.MainUOM							,
			MO.OrderDate							,
			MO.AvilableToPromise					, CONVERT(Varchar(8), DATEADD(SECOND, DATEDIFF(SECOND,MO.OrderDate, MO.AvilableToPromise),0), 108) ,
			@DESC
	FROM ManProductionOrders MO
		LEFT JOIN ManFinishedJournals					MF	ON MO.ID = MF.ManOrderID
		LEFT JOIN ManFinishedJournalTrans				MFT	ON MF.ID = MFT.JournalID
		LEFT JOIN ManProductionOrderFinishedProducts	MOF	ON MO.ID = MOF.ManOrderID
	WHERE MO.OrderDate	>=  @FromDate			
	  AND MO.OrderDate	<= @ToDate

END



-- SQL_STORED_PROCEDURE ManFinishedJournals_Calculate
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManFinishedJournals_Calculate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ManOrderID					INT
	DECLARE @JournalStatusID			VARCHAR(50)				DECLARE @VoucherDate				DATE
	DECLARE @OneTimeProduction			BIT

	DECLARE	@ManPlanID					INT

	DECLARE	@MainCurrencyID				VARCHAR(4)

	DECLARE @ManOrderMaterialCost		DECIMAL(18,6)			DECLARE @ManOrderOperationCost		DECIMAL(18,6)
	DECLARE @MaterialTotalCost			DECIMAL(18,6)			DECLARE @OperationTotalCost			DECIMAL(18,6)
	DECLARE @FinishedQty				DECIMAL(18,6)			DECLARE @LostQty					DECIMAL(18,6)

	DECLARE	@TransID					INT						DECLARE	@TransCount_FP				INT
	DECLARE	@TransCount					INT						DECLARE	@ErrorMessage				NVARCHAR(250)

	-- LOAD DATA
	SELECT	@ManOrderID			= ManOrderID			, 
			@VoucherDate		= TransactionDate		,
			@JournalStatusID	= JournalStatusID		,
			@OneTimeProduction	= ISNULL(OneTimeProduction,0)
		FROM ManFinishedJournals MFJ
		INNER JOIN ManProductionOrders MPO ON MPO.ID = MFJ.ManOrderID
	WHERE MFJ.ID = @ID

   	IF @JournalStatusID IN ('Fetched','Requested')
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF @OneTimeProduction = 0
		BEGIN

			SELECT @ManPlanID = ManufacturingPlanID
				 FROM ManProductionOrders
			WHERE ID = @ManOrderID

			SET @ManOrderMaterialCost	= 0
			SET @ManOrderOperationCost	= 0
			SET @TransCount_FP			= 0

			SELECT @TransCount_FP = COUNT(ID)
				FROM ManFinishedJournalTrans
			WHERE JournalID = @ID

			SELECT @ManOrderMaterialCost = SUM(ISNULL(FPUnitCost,0))
				FROM ManProductionOrderMaterials
			WHERE ManOrderID = @ManOrderID

			SELECT @ManOrderOperationCost = SUM(ISNULL(MC.CostPerHour, 0) * (ISNULL(MP.SetupTimeInHours, 0) + ISNULL(MP.RunningTimeInHours, 0)))
				FROM ManProductionOrderOperations MC
					INNER JOIN ManProductionPlanOperations MP ON MP.ResourceID = MC.ResourceID 
			WHERE ManOrderID			= @ManOrderID
			  AND ISNULL(MP.Active,0)	= 1
			  AND MP.PlanID				= @ManPlanID

			UPDATE ManFinishedJournalTrans
				SET AllocatedMaterialCost	= DBO.Currency_GetRoundedValue((ISNULL(@ManOrderMaterialCost, 0) * AllocationPercentage) / 100.00	, @MainCurrencyID, -1) ,
					AllocatedOperationCost	= DBO.Currency_GetRoundedValue((ISNULL(@ManOrderOperationCost, 0) * AllocationPercentage) / 100.00	, @MainCurrencyID, -1)
				FROM ManFinishedJournalTrans
			WHERE JournalID	= @ID

			UPDATE ManFinishedJournalTrans
				SET AllocatedMaterialCost	= AllocatedMaterialCost		* (ISNULL(FinishedQty, 0))	,
					AllocatedOperationCost	= AllocatedOperationCost	* (ISNULL(FinishedQty, 0))
				FROM ManFinishedJournalTrans
			WHERE JournalID = @ID

			UPDATE ManFinishedJournalTrans
				SET UnitCost			= (AllocatedOperationCost	+ AllocatedOperationCost) / IIF(ISNULL(FinishedQty,1) = 0 , 1 , 1 )	,
					AllocatedTotalCost	= AllocatedMaterialCost		+ AllocatedOperationCost
				FROM ManFinishedJournalTrans
			WHERE JournalID = @ID

		END

		ELSE IF @OneTimeProduction = 1
		BEGIN

			SET @MaterialTotalCost	= 0
			SET @OperationTotalCost	= 0
			SET @TransCount_FP		= 0
 
			SELECT @MaterialTotalCost = ISNULL(SUM(Total),0)
				FROM ManMaterialJournals
			WHERE ManOrderID		= @ManOrderID
			  AND JournalStatusID	= 'Posted'

			SELECT @OperationTotalCost = ISNULL(SUM(TotalCost),0)
				FROM ManOperationJournalTrans		JT
					INNER JOIN ManOperationJournals	J	ON J.ID = JT.JournalID
			WHERE J.ManOrderID		= @ManOrderID
			  AND JournalStatusID	= 'Posted'

			UPDATE ManFinishedJournals
				SET MaterialTotalCost	= DBO.Currency_GetRoundedValue(ISNULL(@MaterialTotalCost,0)								, @MainCurrencyID, -1)	,
					OperationTotalCost	= DBO.Currency_GetRoundedValue(ISNULL(@OperationTotalCost,0)							, @MainCurrencyID, -1)	,
					TotalCost			= DBO.Currency_GetRoundedValue(ISNULL((@MaterialTotalCost + @OperationTotalCost) ,0)	, @MainCurrencyID, -1)
			WHERE ID = @ID

			UPDATE ManFinishedJournalTrans
				SET AllocatedMaterialCost	= DBO.Currency_GetRoundedValue(AllocationPercentage * ISNULL(@MaterialTotalCost,0)							/ 100.00, @MainCurrencyID, -1)	,
					AllocatedOperationCost	= DBO.Currency_GetRoundedValue(AllocationPercentage * ISNULL(@OperationTotalCost,0)							/ 100.00, @MainCurrencyID, -1)	,
					AllocatedTotalCost		= DBO.Currency_GetRoundedValue(AllocationPercentage * ISNULL((@MaterialTotalCost + @OperationTotalCost) ,0)	/ 100.00, @MainCurrencyID, -1)
			WHERE JournalID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Fetched or Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Fetched or Requested'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManFinishedJournals_Calculate_BACKUP
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManFinishedJournals_Calculate_BACKUP]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ManOrderID					INT
	DECLARE @JournalStatusID			VARCHAR(50)				DECLARE @VoucherDate				DATE

	DECLARE	@ManPlanID					INT

	DECLARE	@MainCurrencyID				VARCHAR(4)

	DECLARE @ManOrderMaterialCost		DECIMAL(18,6)			DECLARE @ManOrderOperationCost		DECIMAL(18,6)
	DECLARE @FinishedQty				DECIMAL(18,6)			DECLARE @LostQty					DECIMAL(18,6)

	DECLARE	@TransID					INT						DECLARE	@TransCount_FP				INT
	DECLARE	@TransCount					INT						DECLARE	@ErrorMessage				NVARCHAR(250)

	-- LOAD DATA
	SELECT	@ManOrderID			= ManOrderID			, @VoucherDate	= TransactionDate		,
			@JournalStatusID	= JournalStatusID
		FROM ManFinishedJournals
	WHERE ID = @ID

   	IF @JournalStatusID IN('Fetched','Requested')
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		SELECT @ManPlanID = ManufacturingPlanID
			 FROM ManProductionOrders
		WHERE ID = @ManOrderID

		SET @ManOrderMaterialCost	= 0
		SET @ManOrderOperationCost	= 0
		SET @TransCount_FP			= 0

		SELECT @TransCount_FP = COUNT(ID)
			FROM ManFinishedJournalTrans
		WHERE JournalID = @ID

		SELECT @ManOrderMaterialCost = SUM(ISNULL(FPUnitCost,0))
			FROM ManProductionOrderMaterials
		WHERE ManOrderID = @ManOrderID

		SELECT @ManOrderOperationCost = SUM(ISNULL(MC.CostPerHour, 0) * (ISNULL(MP.SetupTimeInHours, 0) + ISNULL(MP.RunningTimeInHours, 0)))
			FROM ManProductionOrderOperations MC
				INNER JOIN ManProductionPlanOperations MP ON MP.ResourceID = MC.ResourceID 
		WHERE ManOrderID			= @ManOrderID
		  AND ISNULL(MP.Active,0)	= 1
		  AND MP.PlanID				= @ManPlanID

		--UPDATE JFP
		--	SET MaterialCost	= DBO.Currency_GetRoundedValue((ISNULL(@ManOrderMaterialCost, 0) * OFP.AllocationPercentage) / 100.00, @MainCurrencyID, -1) ,
		--		OperationCost	= DBO.Currency_GetRoundedValue((ISNULL(@ManOrderOperationCost, 0) * OFP.AllocationPercentage) / 100.00, @MainCurrencyID, -1)
		--	FROM ManFinishedJournalTrans JFP
		--		INNER JOIN ManProductionOrderFinishedProducts	OFP	ON JFP.ManOrderFinishedProductID = OFP.ID
		--WHERE JournalID			= @ID
		--  AND OFP.ManOrderID	= @ManOrderID

		--UPDATE JFP
		--	SET MaterialCost	= MaterialCost	* (ISNULL(@TransCount_FP, 0))	,
		--		OperationCost	= OperationCost	* (ISNULL(@TransCount_FP, 0))
		--	FROM ManFinishedJournalTrans JFP
		--WHERE JournalID = @ID

		--UPDATE JFP
		--	SET MaterialTotalCost	= MaterialCost	* (ISNULL(FinishedQty, 0))	,
		--		OperationTotalCost	= OperationCost	* (ISNULL(FinishedQty, 0))
		--	FROM ManFinishedJournalTrans JFP
		--WHERE JournalID = @ID

		--UPDATE JFP
		--	SET UnitCost	= (MaterialCost		+ OperationCost)	,
		--		TotalCost	= MaterialTotalCost + OperationTotalCost
		--	FROM ManFinishedJournalTrans JFP
		--WHERE JournalID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Fetched or Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Fetched or Requested'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManFinishedJournals_Clear

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManFinishedJournals_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @JournalStatusID		VARCHAR(50)

	DECLARE	@ErrorMessage			NVARCHAR(250)

	SELECT	@JournalStatusID	= JournalStatusID
		FROM ManFinishedJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Fetched'
	BEGIN

		DELETE FROM ManFinishedJournalTrans
			WHERE JournalID = @ID

		UPDATE ManFinishedJournals
			SET JournalStatusID	= 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage	= 'Status should be Trans Fetched' 

		IF @LanguageID = 2
			SET @ErrorMessage	= ' الحاله يجب ان تكون مجلوبة الحركات'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManFinishedJournals_Create

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManFinishedJournals_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code					VARCHAR(50)			DECLARE @JournalStatusID		VARCHAR(50)
	DECLARE @TransactionDate		DATE				DECLARE @FinishedJournalSeqID	INT
	DECLARE @OneTimeProduction		BIT

	DECLARE @ManOrderID				INT

	DECLARE	@FinishedQty			INT					DECLARE	@LostQty				INT

	DECLARE @TransID				INT					
	DECLARE @TransCount				INT					DECLARE	@ErrorMessage			NVARCHAR(250)

	SELECT	@Code				= Code							, @JournalStatusID	= JournalStatusID	,
			@TransactionDate	= TransactionDate				, @ManOrderID		= ManOrderID		,
			@OneTimeProduction	= ISNULL(OneTimeProduction,0)
		FROM ManFinishedJournals		FJ
		INNER JOIN ManProductionOrders	PJ	ON PJ.ID = FJ.ManOrderID
	WHERE FJ.ID = @ID

	IF @JournalStatusID = 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @FinishedJournalSeqID = FinishedJournalSeqID
				FROM ManParameter
			WHERE ID = 1

			IF @FinishedJournalSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Material Journal ID Sequence Is Not Defined In The Project Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم دفتر الموارد غير معرف فى متغيرات المشاريع'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@FinishedJournalSeqID	, 
													@CompanyID				, @TransactionDate		, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			UPDATE ManFinishedJournals
				SET Code = @Code
			WHERE ID = @ID
		
		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ManFinishedJournals
		WHERE ManOrderID			= @ManOrderID
		  AND ID					<> @ID
		  AND JournalStatusID		<> 'Rejected'
		  AND ISNULL(FinishOrder,0)	= 1

		IF	ISNULL(@TransCount,0)	> 0
		AND @OneTimeProduction		= 1
		BEGIN

			SET @ErrorMessage = 'There is onther finished journal for this manufacturing production order'

			IF @LanguageID = 2
				SET @ErrorMessage = 'توجد حركة أخرى منتهية لأمر إنتاج التصنيع هذا' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE ManFinishedJournals_Fetch NULL , @ID, @CompanyID , @UserID , @LanguageID 

	END

	BEGIN

		DECLARE ManFinishedJournalTrans CURSOR FOR
			SELECT ID
				FROM ManFinishedJournalTrans
					WHERE JournalID	= @ID

		OPEN ManFinishedJournalTrans

		FETCH NEXT FROM ManFinishedJournalTrans INTO @TransID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			EXECUTE ManFinishedJournalTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM ManFinishedJournalTrans INTO @TransID

		END

		CLOSE ManFinishedJournalTrans
		DEALLOCATE ManFinishedJournalTrans

		EXECUTE ManFinishedJournals_Calculate @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END

END



-- SQL_STORED_PROCEDURE ManFinishedJournals_Fetch

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManFinishedJournals_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ManOrderID					INT					DECLARE @JournalStatusID		VARCHAR(50)
	DECLARE @OrderStatusID				VARCHAR(50)
	DECLARE @MaterialCost				DECIMAL(18,6)		DECLARE @OperationCost			DECIMAL(18,6)
	DECLARE @OneTimeProduction			BIT					DECLARE @FinishOrder			BIT

	DECLARE @ManFinishedJournalTransID	INT

	DECLARE @SiteID						INT					DECLARE @StoreID				INT

	DECLARE	@ErrorMessage			NVARCHAR(250)

	-- LOAD DATA
	SELECT	@ManOrderID			= ManOrderID		, 
			@JournalStatusID	= JournalStatusID	,
			@SiteID				= SiteID			,
			@StoreID			= StoreID
		FROM ManFinishedJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Created'
	BEGIN
		
		IF @ManOrderID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Production order is not defined' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'أمر التصنيع غير معرف' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @OrderStatusID = OrderStatusID
			FROM ManProductionOrders
		WHERE ID = @ManOrderID

		IF @OrderStatusID <> 'Started'
		BEGIN

			SET @ErrorMessage = 'Production order status should be started' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة أمر التصنيع يجب ان تكون بداية التصنيع ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		INSERT INTO ManFinishedJournalTrans
			(	CompanyID					, JournalID				, ManOrderID				, 
				ManOrderFinishedProductID	, ProductID				, DescriptionEn				, DescriptionAr			, 
				UOMID						, FinishedQty			, LostQty					, UnitCost				,
				AllocationPercentage		, AllocatedMaterialCost	, AllocatedOperationCost	, AllocatedTotalCost	,
				SiteID						, StoreID				, LocationID				, RackID				, 
				ShelfID						, BinID					, Note			)
		
		SELECT	@CompanyID					, @ID					, ManOrderID				, 
				ID							, ProductID				, DescriptionEn				, DescriptionAr			, 
				UOMID						, 0						, 0							, 0						, 
				AllocationPercentage		, AllocatedMaterialCost	, AllocatedOperationCost	, AllocatedTotalCost	,
				@SiteID						, @StoreID				, NULL						, NULL					, 
				NULL						, NULL					, NULL
			FROM ManProductionOrderFinishedProducts
		WHERE ManOrderID = @ManOrderID

		DECLARE ManFinishedJournalTrans CURSOR FOR
			SELECT ID
				FROM ManFinishedJournalTrans
					WHERE JournalID = @ID

		OPEN ManFinishedJournalTrans
		FETCH NEXT FROM ManFinishedJournalTrans INTO @ManFinishedJournalTransID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			EXECUTE ManFinishedJournalTrans_Create NULL , @ManFinishedJournalTransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM ManFinishedJournalTrans INTO @ManFinishedJournalTransID

		END

		CLOSE ManFinishedJournalTrans
		DEALLOCATE ManFinishedJournalTrans

		SELECT	@MaterialCost		= ISNULL(MaterialCost,0)		,
				@OperationCost		= ISNULL(OperationCost,0)		,
				@OneTimeProduction	= ISNULL(OneTimeProduction,0)
			FROM ManProductionOrders
		WHERE ID = @ManOrderID

		SET @FinishOrder = 0

		IF @OneTimeProduction = 1
			SET @FinishOrder = 1

		UPDATE ManFinishedJournals
			SET JournalStatusID		= 'Fetched'							,
				FinishOrder			= @FinishOrder						,
				MaterialTotalCost	= @MaterialCost						,
				OperationTotalCost	= @OperationCost					,
				TotalCost			= @MaterialCost + @OperationCost
		WHERE ID = @ID

		EXECUTE ManFinishedJournals_Calculate NULL , @ID , @CompanyID , @UserID , @LanguageID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Created' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManFinishedJournals_FinalApprove
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManFinishedJournals_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code								VARCHAR(50)	
	DECLARE @JournalStatusID					VARCHAR(50)				DECLARE @VoucherDate						DATE
	DECLARE @FinishOrder						BIT						DECLARE @TotalCost							DECIMAL(18,6)

	DECLARE @ManOrderID							INT						DECLARE @OrderStatusID						VARCHAR(50)

	DECLARE @DescriptionEn						VARCHAR(250)			DECLARE @DescriptionAr						VARCHAR(250)

	DECLARE	@ProductID							INT						DECLARE	@ProductCode						VARCHAR(50)
	DECLARE @ProductNameEn						VARCHAR(50)				DECLARE @ProductNameAr						VARCHAR(50)
	DECLARE	@BatchControlAtPurchase				BIT						DECLARE	@SerialControlAtPurchase			BIT

	DECLARE	@FinishedQty						DECIMAL(18,6)			DECLARE @Qty								DECIMAL(18,6)	
	DECLARE	@In_TotalAmount						DECIMAL(18,6)			DECLARE @AllocationPercentage				DECIMAL(18,6)
	DECLARE @AllocatedTotalCost					DECIMAL(18,6)

	DECLARE	@MaterialTotalCost					DECIMAL(18,6)			DECLARE @OperationTotalCost					DECIMAL(18,6)
	DECLARE	@UnitCost_FP						DECIMAL(18,6)			DECLARE @TotalCost_FP						DECIMAL(18,6)
		
	DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@MainUOMQty							DECIMAL(18,6)			DECLARE	@MainUOMID							INT
	DECLARE	@MainUOMAmount						DECIMAL(18,6)

	DECLARE @SiteID								INT						DECLARE @StoreID							INT	
	DECLARE @LocationID							INT						DECLARE @RackID								INT	
	DECLARE @ShelfID							INT						DECLARE @BinID								INT	

	DECLARE @LedgerAccountID_Material			INT						DECLARE @LedgerAccountID_Operation			INT

	DECLARE @DescriptionEn_Trans				VARCHAR(250)			DECLARE @DescriptionAr_Trans				VARCHAR(250)
	
	DECLARE @JournalNameID						INT
	DECLARE @ID_Journal							INT						DECLARE @VoucherID							VARCHAR(50)
	DECLARE @ReferenceDocument					VARCHAR(50)				DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT						DECLARE @CreatedDate						DATE
	DECLARE @ID_Journal_Trans					INT

	DECLARE @StockTransactionTypeID				VARCHAR(50)				DECLARE @InvPostingProfileID				VARCHAR(50)

	DECLARE @LedgerAccountID_OUT				INT						DECLARE @OffsetLedgerAccountID_OUT			INT
	DECLARE @LedgerAccountID					INT

	DECLARE @Note								VARCHAR(500)
	DECLARE @ReferenceTableName					VARCHAR(50)				DECLARE @ReferenceTableRecordID				INT
	DECLARE	@ReferenceJournalID					INT						DECLARE	@ReferenceJournalTransID			INT

	DECLARE	@StockQtyID							INT						DECLARE	@StockQtyTransID					INT
	DECLARE	@In_Qty								DECIMAL(18,6)			DECLARE	@In_Amount							DECIMAL(18,6)
	

	DECLARE	@SerialTempID						INT						DECLARE	@SerialTempTransID					INT
	DECLARE	@SerialID							INT						DECLARE	@SN									VARCHAR(50)
	DECLARE @MacAddress							VARCHAR(250)

	DECLARE	@BatchTempID						INT						DECLARE	@BatchTempTransID					INT
	DECLARE	@BatchID							INT						DECLARE	@BarCode							VARCHAR(50)
	DECLARE	@BatchCode							VARCHAR(50)
	DECLARE	@ManufacturingDate					DATE					DECLARE	@ExpiryDate							DATE
	DECLARE	@BatchesQty							DECIMAL(18,6)			DECLARE	@BatchesMainUOMQty					INT

	DECLARE	@FinishedJournalTransID				INT						DECLARE @TransCount_Periodic				INT
	DECLARE	@TransCount							INT						DECLARE	@ErrorMessage						NVARCHAR(250)

	-- LOAD DATA
	SELECT	@Code				= Code					, @VoucherDate		= TransactionDate		,
			@JournalStatusID	= JournalStatusID		, @ManOrderID		= ManOrderID			,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr	= DescriptionAr			,
			@FinishOrder		= ISNULL(FinishOrder,0)	, @TotalCost		= TotalCost
		FROM ManFinishedJournals
	WHERE ID = @ID

   	IF @JournalStatusID = 'Fetched'
	BEGIN
		
		IF @ManOrderID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Production order is not defined' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'أمر التصنيع غير معرف' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @OrderStatusID = OrderStatusID
			FROM ManProductionOrders
		WHERE ID = @ManOrderID

		IF @OrderStatusID <> 'Started'
		BEGIN

			SET @ErrorMessage = 'Production order status should be started' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة أمر التصنيع يجب ان تكون بداية التصنيع ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ManFinishedJournalTrans
		WHERE JournalID							= @ID
		  AND ISNULL(AllocationPercentage,0)	> 0
		  AND ISNULL(FinishedQty,0)				= 0

		IF ISNULL(@TransCount,0) > 0
		BEGIN

			SET @ErrorMessage = 'Its not allowed to be allocation percentage more than zero and there is no finish qty or equal zero' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يجوز أن تزيد نسبة التخصيص عن الصفر ولا توجد كمية نهائية أو تساوي صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE ManFinishedJournals_Calculate @MenuID , @ID , @CompanyID , @UserID , @LanguageID

		SET @TransCount_Periodic = 0

		SELECT @TransCount_Periodic = COUNT(FP.ID)
			FROM ManProductionOrderFinishedProducts FP
					INNER JOIN InvProducts InvP ON InvP.ID = FP.ProductID
		WHERE FP.ManOrderID			= @ManOrderID
		  AND InvP.CountingTypeID	= 'Periodic'

		IF ISNULL(@TransCount_Periodic, 0) = 0
		BEGIN
			
			SELECT	@JournalNameID				= LedgerJournalNameID			,
					@LedgerAccountID_Material	= WIPLedgerAccountID_Material	,
					@LedgerAccountID_Operation	= WIPLedgerAccountID_Operation
				FROM ManParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN

				SET @ErrorMessage = 'Journal Name is not defined in Manufacturing Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'Journal Name is not defined in Manufacturing Parameter'

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			IF @LedgerAccountID_Material IS NULL
			BEGIN

				SET @ErrorMessage = 'WIP Ledger Account Material is not defined in Manufacturing Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'WIP Ledger Account Material is not defined in Manufacturing Parameter'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @LedgerAccountID_Operation IS NULL
			BEGIN

				SET @ErrorMessage = 'WIP Ledger Account Operation is not defined in Manufacturing Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'WIP Ledger Account Operation is not defined in Manufacturing Parameter'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note				= ''

			SET @ReferenceDocument	= NULL
			SET @ReferenceDate		= NULL
			
			SET @CreatedUser		= @UserID
			SET @CreatedDate		= GETDATE()

			SET @VoucherID			= @Code

			SET @DescriptionEn = 'Automatic Manufacturing F.G Journal In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
								+ ' - ' + ISNULL(@DescriptionEn , ' ')
			
			SET @DescriptionAr = 'قيد تصنيع الي بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
								+ ' - ' + ISNULL(@DescriptionAr , ' ')

			SET @ReferenceTableName		= 'ManFinishedJournals'	
			SET @ReferenceTableRecordID	= @ID

			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, @ID_Journal  OUTPUT	, @VoucherID OUTPUT						, 
													@DescriptionEn		, @DescriptionAr			, @MainCurrencyID		, @ReferenceDocument	, @ReferenceDate, 
													@ReferenceTableName	, @ReferenceTableRecordID	, @CreatedUser			, @CreatedDate			, @CompanyID	, 
													@UserID				, @LanguageID				, @Note					, @ErrorMessage OUTPUT 

			SET @ReferenceJournalID	= @ID_Journal

		END

		SET @AllocationPercentage = 0

		SELECT	@AllocationPercentage	= SUM(AllocationPercentage)	,
				@AllocatedTotalCost		= SUM(AllocatedTotalCost)
			FROM ManFinishedJournalTrans
		WHERE JournalID = @ID

		IF ISNULL(@AllocationPercentage,0) <> 100
		BEGIN

			SET @ErrorMessage = ' Total allocated percentage should be 100' 

			IF @LanguageID = 2
				SET @ErrorMessage = ' يجب أن تكون النسبة المئوية الإجمالية المخصصة 100٪' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--IF ISNULL(@AllocatedTotalCost,0) <> @TotalCost
		--BEGIN

		--	SET @ErrorMessage = 'Allocated total cost in transactions does not equal total cost in main' 

		--	IF @LanguageID = 2
		--		SET @ErrorMessage = ' التكلفة الإجمالية المخصصة في الحركات لا تساوي التكلفة الإجمالية في الرئيسية' 

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN

		--END

		DECLARE ManFinishedJournalTrans CURSOR FOR
			SELECT	JFP.ID									, JFP.ProductID							,
					P.Code									, P.DescriptionEn						, P.DescriptionAr	,
					P.UOMID									, ISNULL(FinishedQty, 0)				,
					ISNULL(JFP.AllocatedMaterialCost, 0)	, ISNULL(JFP.AllocatedOperationCost, 0)	,
					ISNULL(JFP.UnitCost, 0)					, ISNULL(JFP.AllocatedTotalCost, 0)		,
					JFP.SiteID								, JFP.StoreID							, JFP.LocationID	,
					JFP.RackID								, JFP.ShelfID							, JFP.BinID			,
					ISNULL(BatchControlAtPurchase, 0)		, ISNULL(SerialControlAtPurchase, 0)
				FROM ManFinishedJournalTrans JFP
						INNER JOIN InvProducts							P	ON JFP.ProductID					= P.ID
						INNER JOIN ManProductionOrderFinishedProducts	OFP	ON JFP.ManOrderFinishedProductID	= OFP.ID
					WHERE JournalID					= @ID
					  AND OFP.ManOrderID			= @ManOrderID
					  AND ISNULL(JFP.FinishedQty,0)	> 0

		OPEN ManFinishedJournalTrans
		FETCH NEXT FROM ManFinishedJournalTrans INTO	@FinishedJournalTransID	, @ProductID				,
														@ProductCode			, @ProductNameEn			, @ProductNameAr	,
														@MainUOMID				, @FinishedQty				,
														@MaterialTotalCost		, @OperationTotalCost		,
														@UnitCost_FP			, @TotalCost_FP				,
														@SiteID					, @StoreID					, @LocationID		,
														@RackID					, @ShelfID					, @BinID			,
														@BatchControlAtPurchase	, @SerialControlAtPurchase

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableName			= 'ManFinishedJournalTrans'	
			SET @ReferenceTableRecordID		= @FinishedJournalTransID
			SET @StockTransactionTypeID		= 'Received'
			SET @ReferenceJournalTransID	= NULL

			IF @TotalCost_FP > 0 AND ISNULL(@TransCount_Periodic, 0) = 0
			BEGIN
				
				SET @DescriptionAr_Trans = 'قيد مستودع للمنتحات النهائيه الي بتاريخ : ' + CONVERT( VARCHAR(12) , @VoucherDate) 
										+ ' للمنتج : ' + ISNULL(@ProductNameAr , '-') --+ ISNULL(@DescriptionAr  , '' )
				
				SET @DescriptionEn_Trans = 'Auto. FP Inv. In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
											+ ' For Product: ' + ISNULL(@ProductNameEn , '-') --+ ISNULL(@DescriptionEn  , '' )

				-- ### ### ### CREATE JOURNAL TRANS FIRST LINE ### ### ###

				SET @InvPostingProfileID	= 'FP-Receive'

				SET @LedgerAccountID		= DBO.InvProduct_GetLedgerAccountID(@ProductID , @InvPostingProfileID)

				IF @LedgerAccountID IS NULL
				BEGIN

					SET @ErrorMessage = 'Product Posting Profile at line : '	+ CONVERT(VARCHAR(30) , @ProductID	) 
											+ 'is not defined, Go to Inventory Posting Profile '

					IF @LanguageID = 2
						SET @ErrorMessage = 'غير مرتبط بحساب قيد للمنتج : '	+ CONVERT(VARCHAR(30) , @ProductID	) + ' - الصف :  '
							
					RAISERROR(@ErrorMessage , 18 , 1 )
					RETURN

				END

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	'Ledger'						, @LedgerAccountID						,
																	@TotalCost_FP					, 0										, 
																	0								, 0										,
																	@MainCurrencyID					, 1										,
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

				SET @ReferenceJournalTransID = @ID_Journal_Trans

				-- ### ### ### CREATE JOURNAL TRANS SECOND LINE ### ### ### 

				IF @MaterialTotalCost > 0
				BEGIN
					
					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Ledger'						, @LedgerAccountID_Material				,
																		0								, @MaterialTotalCost					, 
																		0								, 0										,
																		@MainCurrencyID					, 1										,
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

				END

				IF @OperationTotalCost > 0
				BEGIN	
					
					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Ledger'						, @LedgerAccountID_Operation			,
																		0								, @OperationTotalCost					, 
																		0								, 0										,
																		@MainCurrencyID					, 1										,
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
			
				END

			END

			EXECUTE	dbo.InvProductStockQty_Create	@ProductID							, @SiteID									,
													@StoreID							, @LocationID								,
													@RackID								, @ShelfID									,
													@BinID								,
													@VoucherDate						,
													@MainUOMID							, @FinishedQty								,
													@MainUOMID							, @FinishedQty								,
													@UnitCost_FP						, @TotalCost_FP								,
													0									, 0											,
													0									, 0											,
													@StockTransactionTypeID				, 'ManFinishedJournals'						,
													@ID									, @FinishedJournalTransID					,
													NULL								, NULL										,
													NULL								, NULL										,
													NULL								,
													NULL								, NULL										,
													NULL								, NULL										,
													NULL								, NULL										,
													NULL								, NULL										,
													NULL								, NULL										,
													@ReferenceJournalID			OUTPUT	, @ReferenceJournalTransID			OUTPUT	,
													@InvPostingProfileID				, NULL										,
													NULL								, NULL										,
													@StockQtyID					OUTPUT	, @StockQtyTransID					OUTPUT	,
													NULL								, NULL										,
													NULL								, NULL										,
													NULL								, NULL										,
													NULL								, NULL										,
													NULL								,
													@ReferenceTableName					, @ReferenceTableRecordID					,
													NULL								, NULL										,
													@Note								,
													@CompanyID							, @UserID									,
													@LanguageID							, @ErrorMessage						OUTPUT
			
			--### ### ### Serials ### ### ###  
			BEGIN
				
				SET @SerialTempID = NULL
			
				SELECT @SerialTempID = ID
					FROM InvProductSerialTemp
				WHERE LinkedRecordID	= @FinishedJournalTransID
				  AND LinkedTable		= 'ManFinishedJournalTrans'
					
				DELETE InvProductSerialTempTrans 
					WHERE SerialTempID	= @SerialTempID
					  AND ProductID		<> @ProductID

				DELETE InvProductSerialTemp
					WHERE LinkedRecordID	= @FinishedJournalTransID
						AND LinkedTable		= 'ManFinishedJournalTrans'
						AND NOT EXISTS (SELECT ID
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

					SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) 
													+ ' Serials Duplicates Not Allowed'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) 
												+ '  تكرار  التسلسل غير مسموح'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			
				IF @SerialControlAtPurchase = 1
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

					IF @SerialTempID IS NULL OR ISNULL(@TransCount, 0) = 0
					BEGIN
						
						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) 
														+ ' Should Have Serials.'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) 
													+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF ISNULL(@TransCount, 0) <> @FinishedQty
					BEGIN

						SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), @FinishedJournalTransID) 
													+ ' Should Same Serials Count.'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'كمية المنتج فى الصف : ' + CONVERT(VARCHAR(10), @FinishedJournalTransID) 
													+ ' لابد ان تساوي  كمية التسلسل خاصته'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN
						
					END
								
				END
				-- ### #### Serial VALIDATION ### ### --

				-- ### #### Serial INSERT ### ### --
				DECLARE InvProductSerialTempTrans CURSOR FOR 
					SELECT ID , SN , SerialID , MacAddress
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID

				OPEN InvProductSerialTempTrans 
		
				FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SN , @SerialID , @MacAddress
			
				WHILE @@FETCH_STATUS = 0 
				BEGIN
							
					IF @SerialID IS NULL
					BEGIN

						EXECUTE InvProductSerials_Create	@SerialID	OUTPUT	,
															@ProductID			, @SN			, @MacAddress		,
															NULL				, 
															NULL				, NULL			, NULL				,
															NULL				, NULL			, NULL				,
															@Note				,
															@CompanyID			, @UserID		, @LanguageID

						UPDATE InvProductSerialTempTrans
							SET SerialID = @SerialID
						WHERE ID = @SerialTempTransID
						
					END

					EXECUTE	InvProductStockQtyTransSerials_Create_NEW	@ProductID					, @SerialID						, 
																		@StockQtyID					, @StockQtyTransID				,
																		@SiteID						, @StoreID						, @LocationID	, 
																		@RackID						, @ShelfID						, @BinID		,
																		@VoucherDate				,
																		0							,
																		@StockTransactionTypeID		, 'Available'					,
																		'ManFinishedJournalTrans'	, @FinishedJournalTransID		, NULL			,
																		@ReferenceJournalID			, @ReferenceJournalTransID		, 
																		NULL						, NULL							,
																		NULL						, NULL							,
																		NULL						, NULL							,
																		NULL						, NULL							,
																		NULL						,
																		@ReferenceTableName			, @ReferenceTableRecordID		,
																		NULL						, NULL							,
																		@Note						,
																		@CompanyID					, @UserID						,
																		@LanguageID					, @ErrorMessage	OUTPUT

					FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SN , @SerialID , @MacAddress
		
				END
		 
				CLOSE InvProductSerialTempTrans 
				DEALLOCATE InvProductSerialTempTrans
				-- ### #### Serial INSERT ### ### --
			END
			-- ### ### ### Serials ### ### ###

			-- ### ### ### Batches ### ### ### 
			BEGIN
						
				SET @BatchTempID = NULL
				
				SELECT @BatchTempID = ID
					FROM InvProductBatchTemp
				WHERE LinkedRecordID	= @FinishedJournalTransID
				  AND LinkedTable		= 'ManFinishedJournalTrans'
				
				DELETE InvProductBatchTempTrans
					WHERE BatchTempID				= @BatchTempID
					  AND (ProductID				<> @ProductID 
						OR ISNULL(Qty , 0)			<= 0
						OR ISNULL(MainUOMQty , 0)	<= 0)

				DELETE InvProductBatchTemp
					WHERE LinkedRecordID	= @FinishedJournalTransID
					  AND LinkedTable		= 'ManFinishedJournalTrans'
					  AND NOT EXISTS (SELECT ID
											FROM InvProductBatchTempTrans 
												WHERE BatchTempID = InvProductBatchTemp.ID)

				-- ### #### Batches VALIDATION ### ### --
			
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM InvProductBatchTempTrans
				WHERE BatchTempID = @BatchTempID
				GROUP BY BatchCode
								 
				IF ISNULL(@TransCount, 0) > 1
				BEGIN
					
					SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) 
													+ ' Batches Duplicates Not Allowed'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) 
												+ '  تكرار  الباتش غير مسموح'

					RAISERROR(@ErrorMessage, 18 , 1)
					RETURN

				END

				IF @BatchControlAtPurchase = 1
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID

					IF @BatchTempID IS NULL OR ISNULL(@TransCount, 0) = 0
					BEGIN
						
						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) + ' Should Have Batch'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @FinishedJournalTransID) + ' لابد من وجود رقم الباتش خاصته'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
						
					SET @BatchesQty			= 0
					SET @BatchesMainUOMQty	= 0

					SELECT @BatchesQty = ISNULL(SUM(Qty) , 0 ) , @BatchesMainUOMQty = ISNULL(SUM(MainUOMQty) , 0)
						FROM InvProductBatchTempTrans
					WHERE BatchTempID = @BatchTempID
					
					IF @BatchesQty <> @FinishedQty OR @BatchesMainUOMQty <> @FinishedQty 
					BEGIN
						
						SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), @FinishedJournalTransID) 
														+ ', Should be same batches MainUOM Qty.'
						IF @LanguageID = 2
							SET @ErrorMessage = 'كمية المنتج بالوحدة الاساسية فى الصف : ' + CONVERT(VARCHAR(10), @FinishedJournalTransID) 
													+ ', لابد ان تساوي  كمية الباتش خاصته'

						RAISERROR(@ErrorMessage , 18 , 1)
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

						EXECUTE InvProductBatches_Create	@BatchID	OUTPUT	,
															@ProductID			, @BarCode		, @BatchCode		,
															@ManufacturingDate	, @ExpiryDate	,
															@Note				,
															@CompanyID			, @UserID		, @LanguageID
						
						UPDATE InvProductBatchTempTrans
							SET BatchID = @BatchID
						WHERE ID = @BatchTempTransID
			
					END

					SET @In_Qty			= @MainUOMQty
					SET @In_TotalAmount = @UnitCost_FP * @MainUOMQty

					EXECUTE InvProductStockQtyTransBatches_Create	@StockQtyID					, @StockQtyTransID			,
																	@ProductID					, @SiteID					, 
																	@StoreID					, @LocationID				, 
																	@RackID						, @ShelfID					, @BinID			, 
																	@BatchID					, 
																	@In_Qty						, @UnitCost_FP				, @In_TotalAmount	,
																	'Received'					, 'ManFinishedJournalTrans'	,
																	@FinishedJournalTransID		, 0							,
																	@ReferenceJournalID			, @ReferenceJournalTransID	, @VoucherDate		,
																	@CompanyID					, @UserID					, @LanguageID		,
																	@Note						, @ErrorMessage
								 
					FETCH NEXT FROM InvProductBatchTempTrans INTO	@BatchTempTransID	, @BatchID		, @BarCode	, @BatchCode	,
																	@ManufacturingDate	, @ExpiryDate	, @Qty		, @MainUOMQty
		
				END
		 
				CLOSE InvProductBatchTempTrans 
				DEALLOCATE InvProductBatchTempTrans
				-- ### #### Batch INSERT ### ### --

			END
			-- ### ### ### Batches ### ### ###

			DELETE InvProductBatchTemp
				WHERE LinkedTable = 'ManFinishedJournalTrans'
				  AND NOT EXISTS(SELECT ID
									FROM ManFinishedJournals 
										WHERE ID = InvProductBatchTemp.LinkedRecordID)

			FETCH NEXT FROM ManFinishedJournalTrans INTO	@FinishedJournalTransID	, @ProductID				,
															@ProductCode			, @ProductNameEn			, @ProductNameAr	,
															@MainUOMID				, @FinishedQty				,
															@MaterialTotalCost		, @OperationTotalCost		,
															@UnitCost_FP			, @TotalCost_FP				,
															@SiteID					, @StoreID					, @LocationID		,
															@RackID					, @ShelfID					, @BinID			,
															@BatchControlAtPurchase	, @SerialControlAtPurchase

		END

		CLOSE ManFinishedJournalTrans
		DEALLOCATE ManFinishedJournalTrans

		--### ### ### CREATE JOURNAL TRANS ### ### ### -- START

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
			WHERE Reference		= 'ManFinishedJournals'
			  AND ReferenceID	= @ID

		END

		ELSE IF ISNULL(@TransCount, 0) > 0
		BEGIN

			UPDATE InvProductStockQtyTrans
				SET ReferenceJournalID = @ID_Journal
			WHERE Reference		= 'ManFinishedJournals'
			  AND ReferenceID	= @ID

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

		END

		IF ISNULL(@FinishOrder,0) = 1
			EXECUTE ManProductionOrders_Finish NULL , @ManOrderID	, @CompanyID , @UserID	, @LanguageID	

		UPDATE ManFinishedJournals
			SET JournalStatusID		= 'Approved'	,
				LedgerVoucherID		= @VoucherID	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Fetched '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Fetched '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManFinishedJournals_Reject


CREATE PROCEDURE [dbo].[ManFinishedJournals_Reject]
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @JournalStatusID			VARCHAR(20)
	
	DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT @JournalStatusID	= JournalStatusID
		FROM ManFinishedJournals
	WHERE ID = @ID

	IF @JournalStatusID IN('Created','Fetched')
	BEGIN

		DELETE FROM ManFinishedJournalTrans
			WHERE JournalID = @ID

 		UPDATE ManFinishedJournals
			SET JournalStatusID = 'Rejected'	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched or created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Fetched or created'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManFinishedJournalTrans_Create

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManFinishedJournalTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ManOrderID				INT					DECLARE	@ProductID				INT
	DECLARE @JournalStatusID		VARCHAR(50)
	DECLARE @OneTimeProduction		BIT

	DECLARE @MaterialTotalCost		DECIMAL(18,6)		DECLARE @OperationTotalCost		DECIMAL(18,6)
	DECLARE @MainCurrencyID			VARCHAR(4)

	DECLARE @AllocatedTotalCost		DECIMAL(18,6)		DECLARE @AllocatedMaterialCost	DECIMAL(18,6)
	DECLARE @AllocatedOperationCost DECIMAL(18,6)		DECLARE @UnitCost				DECIMAL(18,6)

	DECLARE	@BatchTempID			INT					DECLARE	@SerialTempID			INT
	DECLARE	@FinishedQty			INT					DECLARE	@LostQty				INT
	DECLARE @AllocationPercentage	DECIMAL(18,6)

	DECLARE @Qty					DECIMAL(18,6)		DECLARE @UOMID					INT
	DECLARE	@Amount					DECIMAL(18,6)

	DECLARE	@MainUOMConversion		DECIMAL(18,6)		DECLARE @NetTotal				DECIMAL(18,6)
	DECLARE	@MainUOMQty				DECIMAL(18,6)		DECLARE	@MainUOMID				INT
	DECLARE	@MainUOMAmount			DECIMAL(18,6)

	DECLARE @TransID				INT					DECLARE	@ErrorMessage			NVARCHAR(250)

	-- LOAD DATA
	SELECT	@JournalStatusID		= J.JournalStatusID					,
			@ProductID				= ProductID							, 
			@UOMID					= UOMID								,
			@FinishedQty			= ISNULL(FinishedQty,0)				,
			@AllocationPercentage	= ISNULL(AllocationPercentage,0)	,
			@OneTimeProduction		= ISNULL(OneTimeProduction,0)		,
			@MaterialTotalCost		= ISNULL(MaterialTotalCost,0)		,
			@OperationTotalCost		= ISNULL(OperationTotalCost,0)
		FROM ManFinishedJournalTrans		JT
			INNER JOIN ManFinishedJournals	J	ON J.ID			= JT.JournalID
			INNER JOIN ManProductionOrders	PO	ON J.ManOrderID = PO.ID
	WHERE JT.ID = @ID
	
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT @MainUOMID = UOMID
		FROM InvProducts
	WHERE ID = @ProductID

	IF	@AllocationPercentage	> 0
	AND @FinishedQty			= 0
	AND @JournalStatusID		NOT IN ( 'Created' , 'Fetched' )
	BEGIN

		SET @ErrorMessage = 'Its not allowed to be allocation percentage more than zero and there is no finish qty or equal zero' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'لا يجوز أن تزيد نسبة التخصيص عن الصفر ولا توجد كمية نهائية أو تساوي صفر ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @MainUOMID = @UOMID
	BEGIN

		SET @MainUOMConversion	= 1
		SET @MainUOMQty			= @FinishedQty

	END
	
	ELSE IF @MainUOMID <> @UOMID
	BEGIN

		SELECT @MainUOMConversion = Factor 
			FROM InvUOMConversion
		WHERE UOMIDFrom = @UOMID 
			AND UOMIDTO	= @MainUOMID
		
		IF ISNULL(@MainUOMConversion , 0) = 0
		BEGIN
			
			SET @ErrorMessage = 'The UOM Conversion Factor IS NULL Or Zero For ' + CONVERT(VARCHAR(30) , @ProductID )
										+ ' - Line ' + CONVERT(VARCHAR(30) , @ID )
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'معامل التحويل لوحدة القياس فارغ أو يساوى صفر للمنتج : ' + CONVERT(VARCHAR(30) , @ProductID )
										+ ' الصف : ' + CONVERT(VARCHAR(30) , @ID )

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @MainUOMQty = @FinishedQty	* @MainUOMConversion

	END
	-- ### ### #### Serial #### ### ###
	BEGIN
		
		SELECT @SerialTempID = ID
			FROM InvProductSerialTemp
		WHERE LinkedRecordID	= @ID
		  AND LinkedTable		= 'ManFinishedJournalTrans'

		DELETE InvProductSerialTempTrans
			WHERE SerialTempID	= @SerialTempID
				AND ProductID		<> @ProductID
	
	END
	-- ### ### #### Serial #### ### ###

	-- ### ### #### Batch #### ### ###
	BEGIN

		SELECT @BatchTempID = ID
			FROM InvProductBatchTemp
		WHERE LinkedRecordID	= @ID
		  AND LinkedTable		= 'ManFinishedJournalTrans'

		UPDATE InvProductBatchTemp
			SET ProductID = @ProductID		
		WHERE ID = @BatchTempID

		DELETE InvProductBatchTempTrans
			WHERE BatchTempID	= @BatchTempID
			  AND ProductID		<> @ProductID
	
		UPDATE InvProductBatchTempTrans
			SET UOMID				= @UOMID	,
				MainUOMID			= NULL		,
				MainUOMConversion	= NULL		,
				MainUOMQty			= Qty		,
				MainUOMAmount		= Amount
		WHERE BatchTempID	= @BatchTempID

	END
	-- ### ### #### Batch #### ### ###

	--IF @OneTimeProduction = 1
	--BEGIN

		SET @AllocatedTotalCost		= @MaterialTotalCost + @OperationTotalCost
		SET @AllocatedMaterialCost	= DBO.Currency_GetRoundedValue(@AllocationPercentage * ISNULL(@MaterialTotalCost,0)		/ 100.00, @MainCurrencyID, -1)
		SET @AllocatedOperationCost = DBO.Currency_GetRoundedValue(@AllocationPercentage * ISNULL(@OperationTotalCost,0)	/ 100.00, @MainCurrencyID, -1)
		SET @AllocatedTotalCost		= DBO.Currency_GetRoundedValue(@AllocationPercentage * ISNULL(@AllocatedTotalCost ,0)	/ 100.00, @MainCurrencyID, -1)

		UPDATE ManFinishedJournalTrans
			SET AllocatedMaterialCost	= @AllocatedMaterialCost	,
				AllocatedOperationCost	= @AllocatedOperationCost	,
				AllocatedTotalCost		= @AllocatedTotalCost
		WHERE ID = @ID

	--END

	SELECT @AllocatedTotalCost = AllocatedTotalCost
		FROM ManFinishedJournalTrans
	WHERE ID = @ID

	SET @UnitCost = 0

	SET @UnitCost = @AllocatedTotalCost / IIF(@FinishedQty = 0 , 1 , @FinishedQty)

	UPDATE ManFinishedJournalTrans
		SET UnitCost = DBO.Currency_GetRoundedValue( @UnitCost , @MainCurrencyID, -1)
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE ManMaterialJournals_Clear


-- =============================================																	
																													
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManMaterialJournals_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(50)		DECLARE @MaterialJournalSeqID		INT			
	DECLARE @ManOrderID					INT				DECLARE @JournalNameID				INT
	DECLARE @LedgerAccountID			INT				DECLARE @JournalStatusID			VARCHAR(50)				
	DECLARE @LJournalSeqID				INT				
	
	DECLARE @VoucherDate				DATE			DECLARE @TotalAmount				DECIMAL(18,6)
	
	DECLARE @TransID					INT				DECLARE @ErrorMessage				VARCHAR(250)		
	
	SELECT @JournalStatusID	= JournalStatusID	
		FROM ManMaterialJournals 
	WHERE ID = @ID

	IF @JournalStatusID = 'Fetched' 
	BEGIN
		
		DELETE FROM ManMaterialJournalTrans
			WHERE JournalID = @ID

		UPDATE ManMaterialJournals
			SET JournalStatusID = 'Created'
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManMaterialJournals_Create


-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManMaterialJournals_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR(50)		DECLARE @MaterialJournalSeqID		INT
	DECLARE @ManOrderID					INT				DECLARE @JournalNameID				INT
	DECLARE @LedgerAccountID			INT				DECLARE @JournalStatusID			VARCHAR(50)
	DECLARE @LJournalSeqID				INT

	DECLARE	@SiteID						VARCHAR(20)		DECLARE @StoreID					VARCHAR(20)

	DECLARE @VoucherDate				DATE			DECLARE @TotalAmount				DECIMAL(18,6)

	DECLARE @TransID					INT				DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@Code				= Code				, @JournalStatusID	= JournalStatusID	,
			@ManOrderID			= ManOrderID		, @LedgerAccountID	= LedgerAccountID	,
			@VoucherDate		= VoucherDate		,
			@SiteID				= SiteID			,  @StoreID			= StoreID
		FROM ManMaterialJournals 
	WHERE ID = @ID

	IF @JournalStatusID = 'Created' 
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @MaterialJournalSeqID = MaterialJournalSeqID
				FROM ManParameter
			WHERE ID = 1

			IF @MaterialJournalSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Material Journal ID Sequence Is Not Defined In The Project Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم دفتر الموارد غير معرف فى متغيرات المشاريع'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
	
			EXECUTE SysSequences_GenerateSequence	@MaterialJournalSeqID	,
													@CompanyID				, @VoucherDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1

			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			UPDATE ManMaterialJournals
				SET Code = @Code
			WHERE ID = @ID
		
		END

		EXECUTE ManMaterialJournals_Fetch NULL , @ID , @CompanyID , @UserID , @LanguageID

	END

	DECLARE ManMaterialJournalTrans CURSOR FOR
		SELECT	ID
			FROM ManMaterialJournalTrans
				WHERE JournalID = @ID

	OPEN ManMaterialJournalTrans

	FETCH NEXT FROM ManMaterialJournalTrans INTO @TransID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		EXECUTE ManMaterialJournalsTrans_Create NULL , @TransID  , @CompanyID  , @UserID  , @LanguageID

		FETCH NEXT FROM ManMaterialJournalTrans INTO @TransID

	END

	CLOSE ManMaterialJournalTrans
	DEALLOCATE ManMaterialJournalTrans

	SET @TotalAmount = 0

	SELECT @TotalAmount = SUM(NetTotal)
		FROM ManMaterialJournalTrans
	WHERE JournalID = @ID

	SELECT @LedgerAccountID = WIPLedgerAccountID_Material
		FROM ManParameter
	WHERE ID = 1

	UPDATE ManMaterialJournals
		SET Total			= ISNULL(@TotalAmount, 0)	,
			LedgerAccountID	= @LedgerAccountID
	WHERE ID = @ID 

END



-- SQL_STORED_PROCEDURE ManMaterialJournals_Fetch

-- =============================================																	
																													
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManMaterialJournals_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ManOrderID					INT				DECLARE @JournalStatusID			VARCHAR(50)
	DECLARE @OrderStatusID				VARCHAR(50)

	DECLARE @SiteID						INT				DECLARE @StoreID					INT

	DECLARE @VoucherDate				DATE			DECLARE @TotalAmount				DECIMAL(18,6)

	DECLARE @TransID					INT				DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@JournalStatusID	= JournalStatusID	,
			@ManOrderID			= ManOrderID		,
			@SiteID				= SiteID			,
			@StoreID			= StoreID
		FROM ManMaterialJournals 
	WHERE ID = @ID

	IF @JournalStatusID = 'Created'
	BEGIN
		
		IF @ManOrderID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Production order is not defined' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'أمر التصنيع غير معرف' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @OrderStatusID = OrderStatusID
			FROM ManProductionOrders
		WHERE ID = @ManOrderID

		IF @ManOrderID IS NULL
		BEGIN

			SET @ErrorMessage = 'Production order status should be started' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة أمر التصنيع يجب ان تكون بداية التصنيع ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		INSERT INTO ManMaterialJournalTrans
			(	CompanyID					, JournalID									,
				ManOrderID					, ManOrderMaterialID						,
				FormulaID					, PlanProcessID								,
				ProductID					, DescriptionEn								, DescriptionAr		,
				TotalQty					, RemainingQty								, Qty				,
				UOMID						, AvailableQty								,
				Amount						, NetTotal									,
				MainCurrencyCostTotal		, MainCurrencyCostPerUnit					,
				MainCurrencyCostTotal_Temp	, MainCurrencyCostPerUnit_Temp				,
				SiteID						, StoreID									, LocationID		,
				RackID						, ShelfID									, BinID				,
				Note						)
		SELECT  @CompanyID					, @ID										,
				ManOrderID					, ID										,
				FormulaID					, PlanProcessID								,
				ProductID					, DescriptionEn								, DescriptionAr		,
				ISNULL(TotalQty, 0)			, ISNULL(TotalQty, 0) - ISNULL(ActualQty, 0), 0					,
				UOMID						, 0											,
				CostPerUnit					, 0											,
				0							, CostPerUnit								,
				0							, 0											,
				@SiteID						, @StoreID									, NULL				,
				NULL						, NULL										, NULL				,
				Note
			FROM ManProductionOrderMaterials
		WHERE ManOrderID			= @ManOrderID
		  AND ISNULL(GhostFlag,0)	= 0

		UPDATE ManMaterialJournals
			SET JournalStatusID = 'Fetched'
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManMaterialJournals_FinalApprove
-- =============================================
-- Author:		<Mohammed,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManMaterialJournals_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @VoucherDate				DATE					DECLARE @Code							VARCHAR(50)
	DECLARE @JournalStatusID			VARCHAR(50)

	DECLARE @ManOrderID					INT						DECLARE @OrderStatusID					VARCHAR(50)

	DECLARE @ProductID					INT						DECLARE	@UOMID							INT
	DECLARE	@ProductCode				VARCHAR(50)				DECLARE	@ProductTypeID					VARCHAR(50)
	DECLARE	@CountingTypeID				VARCHAR(50)
	DECLARE	@BatchControlAtSales		BIT						DECLARE	@SerialControlAtSales			BIT

	DECLARE	@MainCurrencyID				VARCHAR(4)				DECLARE @ID_Journal						INT
	DECLARE @DescriptionAr				NVARCHAR(250)			DECLARE @DescriptionEn					NVARCHAR(250)
	DECLARE @TotalDebit					DECIMAL(18,6)			DECLARE @TotalCredit					DECIMAL(18,6)
	DECLARE @Note						NVARCHAR(250)
	DECLARE @ReferenceDocument			NVARCHAR(50)			DECLARE @ReferenceDate					DATE
	DECLARE @CreatedUser				NVARCHAR(20)			DECLARE @CreatedDate					DATE

	DECLARE @Qty						DECIMAL(18,6)			DECLARE	@Amount							DECIMAL(18,6)
	DECLARE @SiteID						INT						DECLARE @StoreID						INT	
	DECLARE @LocationID					INT						DECLARE @RackID							INT	
	DECLARE @ShelfID					INT						DECLARE @BinID							INT	
	DECLARE @Seq						INT
	DECLARE @NetTotal					DECIMAL(18,6)
	
	DECLARE @ManOrderMaterialID			INT
	DECLARE	@ManJournalTransID			INT						DECLARE @VoucherID						VARCHAR(50)
	DECLARE @InvPostingProfileID		NVARCHAR(50)			DECLARE @EstimatedQty					INT
	DECLARE @ID_Journal_Trans			INT
							
	DECLARE	@LedgerAccountID_OUT		INT						DECLARE	@OffsetLedgerAccountID_OUT		INT						
	DECLARE	@OffsetLedgerAccountID		INT						DECLARE	@ManRowLedgerAccountID			INT

	DECLARE @JournalNameID				INT						DECLARE @LedgerAccountID				INT

	DECLARE	@StockQtyID					INT						DECLARE	@StockQtyTransID				INT
	DECLARE @StockTransactionTypeID		NVARCHAR(50)			DECLARE @AcceptOverDelivery				BIT
	DECLARE @ReferenceJournalID			INT						DECLARE	@ReferenceJournalTransID		INT

	DECLARE @ReferenceTableName			VARCHAR(100)			DECLARE @ReferenceTableRecordID			INT

	DECLARE @RemainingQty				DECIMAL(18,6)			DECLARE @TotalQty						DECIMAL(18,6)

	DECLARE	@SerialTempID				INT						DECLARE	@SerialTempTransID				INT
	DECLARE	@SerialID					INT						DECLARE	@SN								VARCHAR(50)
	DECLARE @MacAddress					VARCHAR(250)

	DECLARE	@BatchTempID				INT						DECLARE	@BatchTempTransID				INT
	DECLARE	@BatchID					INT						DECLARE	@BarCode						VARCHAR(50)
	DECLARE	@BatchCode					VARCHAR(50)
	DECLARE	@ManufacturingDate			DATE					DECLARE	@ExpiryDate						DATE
	DECLARE	@BatchesQty					DECIMAL(18,6)			DECLARE	@BatchesMainUOMQty				INT

	DECLARE @TransCount_Periodic		INT
	DECLARE @TransCount					INT						DECLARE @ErrorMessage					NVARCHAR(250)
	
	SELECT	@Code					= Code							,
			@JournalStatusID		= JournalStatusID				, @VoucherDate			= VoucherDate		,
			@ManOrderID				= ManOrderID					, @LedgerAccountID		= LedgerAccountID	,
			@DescriptionEn			= DescriptionEn					, @DescriptionAr		= DescriptionAr		,
			@AcceptOverDelivery		= ISNULL(AcceptOverDelivery,0)
		FROM ManMaterialJournals 
	WHERE ID = @ID

	IF @JournalStatusID = 'Fetched'
	BEGIN
		
		SET	@ReferenceTableName		= 'ManMaterialJournals'	
		SET	@ReferenceTableRecordID = @ID 

		-- ### ### ### Validation ### ### ### -- BEGIN
		BEGIN
			
			IF @ManOrderID IS NULL
			BEGIN
			
				SET @ErrorMessage = 'Production order is not defined' 

				IF @LanguageID = 2
					SET @ErrorMessage = 'أمر التصنيع غير معرف' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @OrderStatusID = OrderStatusID
				FROM ManProductionOrders
			WHERE ID = @ManOrderID

			IF @OrderStatusID <> 'Started'
			BEGIN

				SET @ErrorMessage = 'Production order status should be started' 

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة أمر التصنيع يجب ان تكون بداية التصنيع ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @LedgerAccountID IS NULL
			BEGIN
				
				SELECT @LedgerAccountID = WIPLedgerAccountID_Material
					FROM ManParameter
				WHERE ID = 1

				IF @LedgerAccountID IS NULL
				BEGIN

					SET @ErrorMessage = 'WIP Ledger Account Material is not defined in Manufacturing Parameter'

					IF @LanguageID = 2
						SET @ErrorMessage = 'WIP Ledger Account Material is not defined in Manufacturing Parameter'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			-- Check if there is no lines:

			DELETE FROM ManMaterialJournalTrans
				WHERE JournalID			= @ID
				  AND ISNULL(Qty, 0)	= 0

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM ManMaterialJournalTrans
			WHERE JournalID = @ID

			IF ISNULL(@TransCount, 0 ) = 0 
			BEGIN

				SET @ErrorMessage = 'There Is No Transaction Records  '

				IF @LanguageID = 2
					SET @ErrorMessage = 'لاتوجد حركات لها كمية'

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END
			-- ### ### ### Check The lines data ### ### --END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(JT.ID)
				FROM ManMaterialJournalTrans JT
						INNER JOIN ManProductionOrderMaterials OTM ON OTM.ID = JT.ManOrderMaterialID
			WHERE JT.JournalID			= @ID
			  AND ISNULL(GhostFlag,0)	= 1

			IF ISNULL(@TransCount, 0 ) > 0 
			BEGIN

				SET @ErrorMessage = 'There are product is ghost'

				IF @LanguageID = 2
					SET @ErrorMessage = 'There are product is ghost'

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			-- ### ### ### Check The lines data ### ### --END
		END

		-- ### ### ### Validation ### ### ### --END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN

		SET @ReferenceJournalID	= NULL

		SET @TransCount_Periodic = 0

		SELECT @TransCount_Periodic = COUNT(FP.ID)
			FROM ManProductionOrderFinishedProducts FP
					INNER JOIN InvProducts InvP ON InvP.ID = FP.ProductID
		WHERE FP.ManOrderID			= @ManOrderID
		  AND InvP.CountingTypeID	= 'Periodic'

		IF ISNULL(@TransCount_Periodic, 0) = 0
		BEGIN

			SELECT @JournalNameID = LedgerJournalNameID
				FROM ManParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN

				SET @ErrorMessage = 'Journal Name is not defined in Manufacturing Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'Journal Name is not defined in Manufacturing Parameter'

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			SET @VoucherID			= @Code
			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@Note				= '-'
			SET @JournalStatusID	= 'Created'
			SET @TotalDebit			= 0						SET @TotalCredit		= 0
			SET @ReferenceDocument	= NULL					SET @ReferenceDate		= NULL 
			SET @CreatedUser		= @UserID				SET @CreatedDate		= GETDATE()

			SET @DescriptionEn = 'Automatic Manufacturing Journal In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
									+ ' - ' + ISNULL(@DescriptionEn , ' ')
			
			SET @DescriptionAr = 'قيد تصنيع الي بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
									+ ' - ' + ISNULL(@DescriptionAr , ' ')

			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID			, @VoucherDate				,
													@ID_Journal		OUTPUT	, @VoucherID OUTPUT			,
													@DescriptionAr			, @DescriptionEn			, @MainCurrencyID	,
													@ReferenceDocument		, @ReferenceDate			,
													@ReferenceTableName		, @ReferenceTableRecordID	,
													@CreatedUser			, @CreatedDate				,
													@CompanyID				, @UserID					, @LanguageID		,
													@Note					, @ErrorMessage OUTPUT

			SET @ReferenceJournalID	= @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN

			UPDATE MJT
				SET MJT.RemainingQty = ISNULL(MOTM.TotalQty, 0) - ISNULL(MOTM.ActualQty, 0)
				FROM ManMaterialJournalTrans MJT
						INNER JOIN ManProductionOrderMaterials MOTM ON MOTM.ID = MJT.ManOrderMaterialID
			WHERE MJT.JournalID = @ID

			DECLARE ManMaterialJournalTrans CURSOR FOR
				SELECT  MJT.ID				, MJT.ManOrderMaterialID				,
						MJT.ProductID		, InvP.Code								, InvP.CountingTypeID					, InvP.ProductTypeID	,
						MJT.DescriptionAr	, MJT.DescriptionEn						,
						ISNULL(MJT.Qty, 0)	, ISNULL(MJT.TotalQty, 0)				, ISNULL(MJT.RemainingQty, 0)			, MJT.UOMID				,
						MJT.SiteID			, MJT.StoreID							, MJT.LocationID						,
						MJT.RackID			, MJT.ShelfID							, MJT.BinID								,
						MJT.Note			, ISNULL(InvP.BatchControlAtSales, 0)	, ISNULL(InvP.SerialControlAtSales, 0)
					FROM ManMaterialJournalTrans MJT
							INNER JOIN InvProducts InvP ON InvP.ID = MJT.ProductID
						WHERE JournalID = @ID
							ORDER BY ID

			OPEN ManMaterialJournalTrans

			FETCH NEXT FROM ManMaterialJournalTrans INTO	@ManJournalTransID	, @ManOrderMaterialID	,
															@ProductID			, @ProductCode			, @CountingTypeID		, @ProductTypeID	,
															@DescriptionAr		, @DescriptionEn		,
															@Qty				, @TotalQty				, @RemainingQty			, @UOMID			,
															@SiteID				, @StoreID				, @LocationID			,
															@RackID				, @ShelfID				, @BinID				,
															@Note				, @BatchControlAtSales	, @SerialControlAtSales
															
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableName		= 'ManMaterialJournalTrans'
				SET @ReferenceTableRecordID	= @ManJournalTransID
				SET @StockTransactionTypeID = 'Issued'

				IF @Qty > @RemainingQTY AND @AcceptOverDelivery = 0 
				BEGIN

					SET @ErrorMessage = 'There is one or more lines with qty exceed estimated qty and not accept over '

					IF @LanguageID = 2
						SET @ErrorMessage = 'يوجد صف أو أكثر به كمية اكبر من الكميه المقدره'	

					RAISERROR (@ErrorMessage,18, 2)
					RETURN

				END

				-- Validate "CheckStoreDimensions"
				SET @ErrorMessage = DBO.Inv_CheckStoreDimensions(@SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID )

				IF @ErrorMessage <> 'OK'
				BEGIN

					SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ProductID) + ' - Line ' +
												CONVERT(VARCHAR(50) , @ManJournalTransID )
				
					IF @LanguageID = 2
						SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID) + ' - الصف : ' +
												CONVERT(VARCHAR(50) , @ManJournalTransID )

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @ErrorMessage = DBO.InvProduct_CheckLevelValidation(@ProductID , @SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID )

				IF @ErrorMessage <> 'OK'
				BEGIN

					SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ProductID) + ' - Line ' +
											CONVERT(VARCHAR(50) , @ManJournalTransID )
				
					IF @LanguageID = 2
						SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID) + ' - الصف : ' +
												CONVERT(VARCHAR(50) , @ManJournalTransID )

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				-- Validate "CheckProductCountingType"
				SET @ErrorMessage = DBO.InvProduct_CheckCountingType(@ProductID)
		
				IF @ErrorMessage <> 'OK'
				BEGIN
				
					SET @ErrorMessage = @ErrorMessage + ' For ' + CONVERT(VARCHAR(50) , @ProductID) + ' - Line ' +
												CONVERT(VARCHAR(50) , @ManJournalTransID )
				
					IF @LanguageID = 2
						SET @ErrorMessage = @ErrorMessage + ' للمنتج : ' + CONVERT(VARCHAR(50) , @ProductID) + ' - الصف : ' +
												CONVERT(VARCHAR(50) , @ManJournalTransID )

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE InvProducts_GetCosting_NEW	@ProductID				, @Qty			, @SiteID		,
													@StoreID				, 0				, @VoucherDate	,
													@CompanyID				, @UserID		, @LanguageID	,
													@Amount			OUTPUT	,
													@NetTotal		OUTPUT	, @ErrorMessage OUTPUT

				IF ISNULL(@NetTotal , -1 ) < 0
				BEGIN
					
					SET @ErrorMessage = 'The cost less than zero or not found for '
												+ CONVERT(VARCHAR(30) , @ProductID ) + ' - line '

					IF @LanguageID = 2
						SET @ErrorMessage = 'الكمية غير موجودة أو تساوى صفر للمنتج :  '
												+ CONVERT(VARCHAR(30) , @ProductID ) + ' - الصف : '

					RAISERROR( @ErrorMessage , 18 , 1 )
					RETURN

				END

				-- ### ### ### CREATE JOURNAL TRANS 2 LINES ### ### ### -- START
				IF @CountingTypeID						= 'Perpetual'
					AND @ProductTypeID					<> 'Service'
					AND ISNULL(@NetTotal, 0)			> 0
					AND ISNULL(@TransCount_Periodic, 0) = 0
				BEGIN

					SET @DescriptionAr = 'قيد تصنيع الي بتاريخ : ' + CONVERT( VARCHAR(12) , @VoucherDate)
												+ ' للمنتج : ' + ISNULL(@ProductCode , '-') + ISNULL(@DescriptionAr , '' )

					SET @DescriptionEn = 'Auto. Man. In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
												+ ' For Product ' + ISNULL(@ProductCode , '-') + ISNULL(@DescriptionEn , '' )

					SET @InvPostingProfileID = 'Man-Raw'

					SET @ManRowLedgerAccountID = DBO.InvProduct_GetLedgerAccountID(@ProductID , @InvPostingProfileID)

					IF @ManRowLedgerAccountID IS NULL
					BEGIN

						SET @ErrorMessage = 'Product Posting Profile at line : '	+ CONVERT(VARCHAR(30) , @ProductID	) 
												+ 'is not defined, Go to Inventory Posting Profile '

						IF @LanguageID = 2
							SET @ErrorMessage = 'غير مرتبط بحساب قيد للمنتج : '	+ CONVERT(VARCHAR(30) , @ProductID	) + ' - الصف :  '
							
						RAISERROR(@ErrorMessage , 18 , 1 )
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Ledger'						, @LedgerAccountID						,
																		@NetTotal						, 0										, 
																		0								, 0										,
																		@MainCurrencyID					, 1										,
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
																		'Ledger'						, @ManRowLedgerAccountID				,
																		0								, @NetTotal								, 
																		0								, 0										,
																		@MainCurrencyID					, 1										,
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
				-- ### ### ### CREATE JOURNAL TRANS 2 LINES ### ### ### -- END

				UPDATE ManMaterialJournalTrans
					SET	Amount							= @Amount		,
						NetTotal						= @NetTotal		,
						MainCurrencyCostPerUnit			= @Amount		,
						MainCurrencyCostTotal			= @NetTotal		,
						MainCurrencyCostPerUnit_Temp	= @Amount		,
						MainCurrencyCostTotal_Temp		= @NetTotal
				WHERE ID = @ManJournalTransID

				SET @ErrorMessage = ''

				EXECUTE	dbo.InvProductStockQty_Create	@ProductID							, @SiteID									,
														@StoreID							, @LocationID								,
														@RackID								, @ShelfID									,
														@BinID								,
														@VoucherDate						,
														@UOMID								, @Qty										,
														@UOMID								, @Qty										,
														@Amount								, @NetTotal									,
														0									, 0											,
														0									, 0											,
														'Issued'							, 'ManMaterialJournals'						,
														@ID									, @ManJournalTransID						,
														NULL								, NULL										,
														NULL								, NULL										,
														NULL								,
														NULL								, NULL										,
														NULL								, NULL										,
														NULL								, NULL										,
														NULL								, NULL										,
														NULL								, NULL										,
														@ReferenceJournalID			OUTPUT	, @ReferenceJournalTransID			OUTPUT	,
														@InvPostingProfileID				, NULL										,
														NULL								, NULL										,
														@StockQtyID					OUTPUT	, @StockQtyTransID					OUTPUT	,
														NULL								, NULL										,
														NULL								, NULL										,
														NULL								, NULL										,
														NULL								, NULL										,
														NULL								,
														@ReferenceTableName					, @ReferenceTableRecordID					,
														NULL								, NULL										,
														@Note								,
														@CompanyID							, @UserID									,
														@LanguageID							, @ErrorMessage						OUTPUT

				-- ### ### ### Serials ### ### ### 
				BEGIN
				
					SET @SerialTempID = NULL

					SELECT @SerialTempID = ID
						FROM InvProductSerialTemp
					WHERE LinkedRecordID	= @ManJournalTransID
					  AND LinkedTable		= 'ManMaterialJournalTrans'
				
					DELETE InvProductSerialTempTrans 
						WHERE SerialTempID	= @SerialTempID
						  AND ProductID		<> @ProductID

					DELETE InvProductSerialTemp
						WHERE LinkedRecordID	= @ManJournalTransID
						  AND LinkedTable		= 'ManMaterialJournalTrans'
						  AND NOT EXISTS (SELECT ID FROM InvProductSerialTempTrans 
											WHERE SerialTempID = InvProductSerialTemp.ID)

					-- ### #### Serial VALIDATION ### ### --
			
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM InvProductSerialTempTrans
					WHERE SerialTempID = @SerialTempID
					GROUP BY SN

					IF ISNULL(@TransCount, 0) > 1
					BEGIN

						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
													+ ' Serials Duplicates Not Allowed'
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
													+ '  تكرار  التسلسل غير مسموح'

						RAISERROR(@ErrorMessage , 18 , 1)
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

							SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
														+ ' Should Have Serials.'
						
							IF @LanguageID = 2
								SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
														+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF ISNULL(@TransCount, 0) <> @Qty
						BEGIN

							SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), @ManJournalTransID) 
														+ ' Should Same Serials Count.'
						
							IF @LanguageID = 2
								SET @ErrorMessage = 'كمية المنتج فى الصف : ' + CONVERT(VARCHAR(10), @ManJournalTransID) 
														+ ' لابد ان تساوي  كمية التسلسل خاصته'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN
						
						END

					END
					-- ### #### Serial VALIDATION ### ### --

					UPDATE PSTT
						SET PSTT.SerialID = PS.ID
						FROM InvProductSerialTempTrans PSTT
								INNER JOIN InvProductSerials PS ON	PS.SN			= PSTT.SN
																AND PS.ProductID	= PSTT.ProductID
					WHERE PSTT.SerialTempID = @SerialTempID

					SET @TransCount = 0

					SELECT @TransCount = COUNT(PSTT.ID)
						FROM InvProductSerialTempTrans PSTT
								INNER JOIN InvProductSerials PS ON	PS.ID = PSTT.SerialID
					WHERE PSTT.SerialTempID					= @SerialTempID
					  AND ISNULL(PS.StockTypeID, 'Stock')	<> 'Stock'

					IF ISNULL(@TransCount, 0) > 0
					BEGIN

						SET @ErrorMessage = 'There is a serial known that it is non stock - Line ' 
												+ CONVERT(VARCHAR(10), @ManJournalTransID)

						IF @LanguageID = 2
							SET @ErrorMessage = 'يوجد سيريال معرف انه ليس مخزون فى الصف : '
												+ CONVERT(VARCHAR(10), @ManJournalTransID) 

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					-- ### #### Serial INSERT ### ### --
					DECLARE InvProductSerialTempTrans CURSOR FOR
						SELECT PSTT.ID , PSTT.SN , PSTT.SerialID , PSTT.MacAddress
							FROM InvProductSerialTempTrans PSTT
								WHERE SerialTempID = @SerialTempID

					OPEN InvProductSerialTempTrans
		
					FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SN , @SerialID , @MacAddress
			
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

								SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ManJournalTransID)
															+ ' SerialID IS NULL'
							
								IF @LanguageID = 2
									SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ManJournalTransID)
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

						EXECUTE InvProductStockQtyTransSerials_Create	@StockQtyID					, @StockQtyTransID			,
																		@ProductID					, @SiteID					,
																		@StoreID					, @LocationID				,
																		@RackID						, @ShelfID					,
																		@BinID						,
																		@SerialID					, @Amount					,
																		'Issued'					,
																		'ManMaterialJournals'		, @ID						,
																		@ManJournalTransID			,
																		@ReferenceJournalID			, @ReferenceJournalTransID	,
																		@VoucherDate				, @CompanyID				,
																		@UserID						, @LanguageID				,
																		@Note

						FETCH NEXT FROM InvProductSerialTempTrans INTO @SerialTempTransID , @SN , @SerialID , @MacAddress
		
					END
		   
					CLOSE InvProductSerialTempTrans
					DEALLOCATE InvProductSerialTempTrans
					-- ### #### Serial INSERT ### ### --
				END
				-- ### ### ### Serials ### ### ###

				-- ### ### ### Batches ### ### ### 
				BEGIN
				
					SET @BatchTempID = NULL
				
					SELECT @BatchTempID = ID
						FROM InvProductBatchTemp
					WHERE LinkedRecordID	= @ManJournalTransID
					  AND LinkedTable		= 'ManMaterialJournalTrans'
				
					DELETE InvProductBatchTempTrans
						WHERE BatchTempID = @BatchTempID
						  AND (ProductID					<> @ProductID 
								OR ISNULL(Qty , 0)			<= 0
								OR ISNULL(MainUOMQty , 0)	<= 0)

					DELETE InvProductBatchTemp
						WHERE LinkedRecordID	= @ManJournalTransID
						  AND LinkedTable		= 'ManMaterialJournalTrans'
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

						SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
													+ ' Batches Duplicates Not Allowed'
					
						IF @LanguageID = 2
							SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
													+ '  تكرار  الباتش غير مسموح'

						RAISERROR(@ErrorMessage, 18 , 1)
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

							SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ManJournalTransID) + ' Should Have Batch'
						
							IF @LanguageID = 2
								SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ManJournalTransID) + ' لابد من وجود رقم الباتش خاصته'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						
						SET @BatchesQty			= 0
						SET @BatchesMainUOMQty	= 0

						SELECT  @BatchesQty = ISNULL(SUM(Qty) , 0) , @BatchesMainUOMQty = ISNULL(SUM(MainUOMQty) , 0)
							FROM InvProductBatchTempTrans
						WHERE BatchTempID = @BatchTempID
					
						IF @BatchesQty <> @Qty OR @BatchesMainUOMQty <> @Qty
						BEGIN
						
							SET @ErrorMessage = 'Product Qty in Line ' + CONVERT(VARCHAR(10), @ManJournalTransID) 
														+ ', Should be same batches MainUOM Qty.'
							IF @LanguageID = 2
								SET @ErrorMessage = 'كمية المنتج بالوحدة الاساسية فى الصف : ' + CONVERT(VARCHAR(10), @ManJournalTransID) 
														+ ', لابد ان تساوي  كمية الباتش خاصته'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END
					-- ### #### Batches VALIDATION ### ### --
			
					-- ### #### Batch INSERT ### ### --
					DECLARE InvProductBatchTempTrans CURSOR FOR  
						SELECT ID , BatchID , BarCode , BatchCode , ManufacturingDate , ExpiryDate , Qty
							FROM InvProductBatchTempTrans
						WHERE BatchTempID = @BatchTempID

					OPEN InvProductBatchTempTrans   

					FETCH NEXT FROM InvProductBatchTempTrans INTO	@BatchTempTransID	, @BatchID		, @BarCode	, @BatchCode	,
																	@ManufacturingDate	, @ExpiryDate	, @Qty
			
					WHILE @@FETCH_STATUS = 0
					BEGIN

						IF @BatchID IS NULL
						BEGIN

							SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
														+ ' BatchID IS NULL'

							IF @LanguageID = 2
								SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @ManJournalTransID) 
														+ ' رقم الباتش غير موجود'

							RAISERROR (@ErrorMessage, 18 , 2)
							RETURN

						END

						SET @ErrorMessage = ''
					
						EXECUTE InvProductStockQtyTransBatches_Create	@StockQtyID					, @StockQtyTransID			,
																		@ProductID					, @SiteID					, 
																		@StoreID					, @LocationID				, 
																		@RackID						, @ShelfID					, 
																		@BinID						, @BatchID					, 
																		@Qty						, @Amount					, 
																		@NetTotal					,
																		'Issued'					, 'ManMaterialJournals'		, 
																		@ID							, @ManJournalTransID		,
																		@ReferenceJournalID			, @ReferenceJournalTransID	, 
																		@VoucherDate				, @CompanyID				,
																		@UserID						, @LanguageID				,
																		@Note						, @ErrorMessage
								  
						FETCH NEXT FROM InvProductBatchTempTrans INTO	@BatchTempTransID	, @BatchID		, @BarCode	, @BatchCode	,
																		@ManufacturingDate	, @ExpiryDate	, @Qty
		
					END
		   
					CLOSE InvProductBatchTempTrans   
					DEALLOCATE InvProductBatchTempTrans

					-- ### #### Batch INSERT ### ### --
				END
				-- ### ### ### Batches ### ### ###

				UPDATE ManProductionOrderMaterials
					SET ActualQty = ISNULL(ActualQty, 0) + ISNULL(@Qty, 0)
				WHERE ID = @ManOrderMaterialID

				FETCH NEXT FROM ManMaterialJournalTrans INTO	@ManJournalTransID	, @ManOrderMaterialID	,
																@ProductID			, @ProductCode			, @CountingTypeID		, @ProductTypeID	,
																@DescriptionAr		, @DescriptionEn		,
																@Qty				, @TotalQty				, @RemainingQty			, @UOMID			,
																@SiteID				, @StoreID				, @LocationID			,
																@RackID				, @ShelfID				, @BinID				,
																@Note				, @BatchControlAtSales	, @SerialControlAtSales
			
			END

			CLOSE ManMaterialJournalTrans
			DEALLOCATE  ManMaterialJournalTrans

		END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END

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
			WHERE Reference		= 'ManMaterialJournals'
			  AND ReferenceID	= @ID

		END

		ELSE IF ISNULL(@TransCount, 0) > 0
		BEGIN

			UPDATE InvProductStockQtyTrans
				SET ReferenceJournalID = @ID_Journal
			WHERE Reference		= 'ManMaterialJournals'
			  AND ReferenceID	= @ID

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

		END

		UPDATE ManMaterialJournals
			SET JournalStatusID		= 'Posted'			,
				LedgerVoucherID		= @VoucherID		,
				LedgerAccountID		= @LedgerAccountID	,
				PostedDate			= GETDATE()			, 
				PostedUser			= @UserID
		WHERE ID = @ID 

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManMaterialJournals_Reject
CREATE PROCEDURE [dbo].[ManMaterialJournals_Reject]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @JournalStatusID			VARCHAR(50)

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT @JournalStatusID	= JournalStatusID
		FROM ManMaterialJournals
	WHERE ID = @ID

	IF @JournalStatusID IN('Created', 'Fetched')
	BEGIN

		DELETE FROM ManMaterialJournalTrans
			WHERE JournalID = @ID 

 		UPDATE ManMaterialJournals
			SET JournalStatusID = 'Rejected'	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched or created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Fetched or created'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManMaterialJournalsTrans_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManMaterialJournalsTrans_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ManOrderID					INT						DECLARE @JournalID					INT
	DECLARE @PlanProcessID				INT						DECLARE @VoucherDate				DATE
	DECLARE @ManOrderMaterialID			INT

	DECLARE	@ProductID					INT						DECLARE @DescriptionEn				VARCHAR(255)
	DECLARE	@DescriptionAr				VARCHAR(255)			DECLARE @Qty						DECIMAL(18,6)
	DECLARE	@UOMID						VARCHAR(20)				DECLARE @Amount						DECIMAL(18,6)
	DECLARE @NetTotal					DECIMAL(18,6)

	DECLARE	@SiteID						VARCHAR(20)				DECLARE @StoreID					VARCHAR(20)
	DECLARE	@LocationID					VARCHAR(20)				DECLARE	@ShelfID					VARCHAR(20)
	DECLARE @RackID						VARCHAR(20)				DECLARE @BinID						VARCHAR(20)
	
	DECLARE	@AvailableQty				DECIMAL(18,6)			DECLARE @RemainingQty				DECIMAL(18,6)

	DECLARE @Note						VARCHAR(250)			DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT	@ManOrderID			= ManOrderID		,
			@ProductID			= ProductID			, @UOMID			= UOMID				, 
			@Qty				= ISNULL(Qty, 0)	, @SiteID			= SiteID			,
			@Amount				= ISNULL(Amount, 0)	,
			@StoreID			= StoreID			, @JournalID		= JournalID			,
			@ManOrderMaterialID	= ManOrderMaterialID
		FROM ManMaterialJournalTrans
	WHERE ID = @ID

	SELECT	@VoucherDate = VoucherDate
		FROM ManMaterialJournals
	WHERE ID = @JournalID

	SELECT @AvailableQty = DBO.InvProduct_GetAvailableQtyByUOM(	@ProductID		, @SiteID		, @StoreID	, @LocationID	,
																@RackID			, @ShelfID		, @BinID	, @UOMID		,
																@VoucherDate	, @CompanyID	)

	SET @RemainingQty = 0

	SELECT	@RemainingQty	= ISNULL(TotalQty, 0) - ISNULL(ActualQty, 0)	,
			@Amount			= ISNULL(CostPerUnit, 0)
		FROM ManProductionOrderMaterials
	WHERE ID = @ManOrderMaterialID

	SET @NetTotal	= @Amount * @Qty
	SET @NetTotal	= ISNULL(@NetTotal, 0)

	UPDATE ManMaterialJournalTrans
		SET	Amount							= @Amount			, 
			NetTotal						= @NetTotal			,
			AvailableQty					= @AvailableQty		,
			RemainingQty					= @RemainingQty		,
			MainCurrencyCostPerUnit			= @Amount			,
			MainCurrencyCostTotal			= @NetTotal			,
			MainCurrencyCostPerUnit_Temp	= @Amount			,
			MainCurrencyCostTotal_Temp		= @NetTotal
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE ManOperationJournals_Clear

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManOperationJournals_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @JournalStatusID		VARCHAR(20)

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT @JournalStatusID = JournalStatusID
		FROM ManOperationJournals
	WHERE ID = @ID

	IF @JournalStatusID = 'Fetched'
	BEGIN

		DELETE FROM ManOperationJournalTrans
			WHERE JournalID = @ID

		DELETE FROM ManOperationJournalTransDetails
			WHERE JournalID = @ID

		UPDATE ManOperationJournals
			SET JournalStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManOperationJournals_Create
-- =============================================
-- Author:		<Mohammed,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManOperationJournals_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code					VARCHAR(50)			DECLARE @JournalStatusID			VARCHAR(50)
	DECLARE @VoucherDate			DATE				DECLARE @OperationJournalSeqID		INT

	DECLARE @ManOrderID				INT

	DECLARE @TransID				INT					DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@Code					= Code				, @JournalStatusID		= JournalStatusID	,
			@ManOrderID				= ManOrderID		, @VoucherDate			= JournalDate
		FROM ManOperationJournals 
	WHERE ID = @ID

	IF @JournalStatusID = 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @OperationJournalSeqID = OperationJournalSeqID
				FROM ManParameter
			WHERE ID = 1

			IF @OperationJournalSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Material Journal ID Sequence Is Not Defined In The Project Parameter' 

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم دفتر الموارد غير معرف فى متغيرات المشاريع'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@OperationJournalSeqID	, 
													@CompanyID				, @VoucherDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			UPDATE ManOperationJournals
				SET Code = @Code
			WHERE ID = @ID

		END

		EXECUTE ManOperationJournals_Fetch NULL , @ID  , @CompanyID  , @UserID  , @LanguageID

	END

	BEGIN

		UPDATE OJTD
			SET OJTD.TotalCost = ISNULL(OJTD.CostPerHour, 0) * ISNULL(OJT.Hours,0)
			FROM ManOperationJournalTransDetails OJTD
					INNER JOIN ManOperationJournalTrans OJT ON	OJT.ResourceID	= OJTD.ResourceID
															AND	OJT.JournalID	= OJTD.JournalID
		WHERE OJT.JournalID = @ID

		UPDATE OJT
			SET OJT.HourCost	= ISNULL(OJTD.CostPerHour, 0)						,
				OJT.TotalCost	= ISNULL(OJTD.CostPerHour, 0) * ISNULL(OJT.Hours,0)
			FROM ManOperationJournalTransDetails OJTD
					INNER JOIN ManOperationJournalTrans OJT ON	OJT.ResourceID	= OJTD.ResourceID
															AND	OJT.JournalID	= OJTD.JournalID
		WHERE OJT.JournalID = @ID

	END

END



-- SQL_STORED_PROCEDURE ManOperationJournals_Fetch


-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManOperationJournals_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @JournalStatusID		VARCHAR(20)			DECLARE @ManOrderID				INT						
	DECLARE @OrderStatusID			VARCHAR(50)

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT	@ManOrderID			=	ManOrderID			,
			@JournalStatusID	=	JournalStatusID
		FROM ManOperationJournals
	WHERE ID = @ID
	
	IF @JournalStatusID = 'Created'
	BEGIN
		
		IF @ManOrderID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Production order is not defined' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'أمر التصنيع غير معرف' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @OrderStatusID = OrderStatusID
			FROM ManProductionOrders
		WHERE ID = @ManOrderID

		IF @ManOrderID IS NULL
		BEGIN

			SET @ErrorMessage = 'Production order status should be started' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة أمر التصنيع يجب ان تكون بداية التصنيع ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DELETE FROM ManOperationJournalTrans
			WHERE JournalID = @ID

		DELETE FROM ManOperationJournalTransDetails
			WHERE JournalID = @ID

		INSERT INTO ManOperationJournalTrans
			(	CompanyID		, JournalID				,
				ManOrderID		, ManOrderOperationID	,
				PlanOperationID	, OperationSeq			, PlanProcessID			,
				ResourceID		, DescriptionEn			, DescriptionAr			,
				EstimatedHours	, Hours					, HourCost				,
				StartDate		, EndDate				, Note					)
		SELECT	@CompanyID		, @ID					,
				ManOrderID		, ID					,
				PlanOperationID	, OperationSeq			, PlanProcessID			,
				ResourceID		, DescriptionEn			, DescriptionAr			,
				EstimatedHours	, ISNULL(ActualHours,0)	, ISNULL(CostPerHour,0)	,
				StartDate		, EndDate				, Note
			FROM ManProductionOrderOperations
		WHERE ManOrderID = @ManOrderID
		ORDER BY OperationSeq

		INSERT INTO ManOperationJournalTransDetails
			(	CompanyID				, JournalID				,
				ManOrderID				, ManOrderCostingID		,
				CostElementID			, ResourceID			, LedgerAccountID	,
				CostPerHour				, TotalCost				, Note				)
		SELECT  @CompanyID				, @ID					,
				ManOrderID				, ID					,
				CostElementID			, ResourceID			, LedgerAccountID	,
				ISNULL(CostPerHour,0)	, ISNULL(TotalCost,0)	, Note
			FROM ManProductionOrderCosting
		WHERE ManOrderID = @ManOrderID

		UPDATE ManOperationJournals
			SET JournalStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Created' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManOperationJournals_FinalApprove
-- =============================================
-- Author:		<Mohammed,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManOperationJournals_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(50)				DECLARE @VoucherDate				DATE
	
	DECLARE @ManOrderID					INT						DECLARE @OrderStatusID				VARCHAR(50)
	
	DECLARE @DescriptionAr				NVARCHAR(250)			DECLARE @DescriptionEn				NVARCHAR(250)

	DECLARE @MainCurrencyID				NVARCHAR(20)

	DECLARE	@ManJournalTransID			INT
	DECLARE @Hours						DECIMAL(18,6)			DECLARE	@CostPerHour				DECIMAL(18,6)
	DECLARE @ManOrderOperationID		INT						DECLARE @NetTotal					DECIMAL(18,6)

	DECLARE @ID_Journal					INT						DECLARE @VoucherID					VARCHAR(50)
	DECLARE @JournalNameID				INT						DECLARE @JournalStatusID			VARCHAR(50)
	DECLARE @ID_Journal_Trans			INT

	DECLARE @LedgerAccountID			INT						DECLARE	@OffsetLedgerAccountID		INT

	DECLARE @Note						NVARCHAR(250)			DECLARE @ReferenceJournalID			INT
	DECLARE @ReferenceDocument			NVARCHAR(50)			DECLARE @ReferenceDate				DATE
	DECLARE @CreatedUser				NVARCHAR(20)			DECLARE @CreatedDate				DATE	

	DECLARE	@LedgerAccountID_OUT		INT						DECLARE	@OffsetLedgerAccountID_OUT	INT

	DECLARE @ReferenceTableName			VARCHAR(100)			DECLARE @ReferenceTableRecordID		INT	

	DECLARE @TransCount_Periodic		INT
	DECLARE @TransCount					INT						DECLARE @ErrorMessage				NVARCHAR(250)

	SELECT	@JournalStatusID		= JournalStatusID	, @ManOrderID		= ManOrderID		,
			@Code					= Code				, @VoucherDate		= JournalDate		,
			@DescriptionEn			= DescriptionEn		, @DescriptionAr	= DescriptionAr
		FROM ManOperationJournals
	WHERE ID = @ID
	
	IF @JournalStatusID = 'Fetched' 
	BEGIN

		SET	@ReferenceTableName		= 'ManOperationJournals'
		SET	@ReferenceTableRecordID = @ID 
		SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)

		-- ### ### ### Validation ### ### ### -- BEGIN
		BEGIN
			
			IF @ManOrderID IS NULL
			BEGIN
			
				SET @ErrorMessage = 'Production order is not defined' 

				IF @LanguageID = 2
					SET @ErrorMessage = 'أمر التصنيع غير معرف' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @OrderStatusID = OrderStatusID
				FROM ManProductionOrders
			WHERE ID = @ManOrderID

			IF @OrderStatusID <> 'Started'
			BEGIN

				SET @ErrorMessage = 'Production order status should be started' 

				IF @LanguageID = 2
					SET @ErrorMessage = 'حالة أمر التصنيع يجب ان تكون بداية التصنيع ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			DELETE FROM ManOperationJournalTrans
				WHERE JournalID			= @ID
				  AND ISNULL(Hours, 0)	= 0

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM ManOperationJournalTrans
			WHERE JournalID = @ID

			IF ISNULL(@TransCount, 0) = 0
			BEGIN

				SET @ErrorMessage = 'There Is No Transaction Records  '

				IF @LanguageID = 2
					SET @ErrorMessage = 'لاتوجد حركات لها كمية'

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

		END
		-- ### ### ### Validation ### ### ### --END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN

		UPDATE OJTD
			SET OJTD.TotalCost = ISNULL(OJTD.CostPerHour, 0) * ISNULL(OJT.Hours,0)
			FROM ManOperationJournalTransDetails OJTD
					INNER JOIN ManOperationJournalTrans OJT ON	OJT.ResourceID	= OJTD.ResourceID
															AND	OJT.JournalID	= OJTD.JournalID
		WHERE OJT.JournalID = @ID

		UPDATE OJT
			SET OJT.HourCost	= ISNULL(OJTD.CostPerHour, 0)						,
				OJT.TotalCost	= ISNULL(OJTD.CostPerHour, 0) * ISNULL(OJT.Hours,0)
			FROM ManOperationJournalTransDetails OJTD
					INNER JOIN ManOperationJournalTrans OJT ON	OJT.ResourceID	= OJTD.ResourceID
															AND	OJT.JournalID	= OJTD.JournalID
		WHERE OJT.JournalID = @ID

		SET @TransCount_Periodic = 0

		SELECT @TransCount_Periodic = COUNT(FP.ID)
			FROM ManProductionOrderFinishedProducts FP
					INNER JOIN InvProducts InvP ON InvP.ID = FP.ProductID
		WHERE FP.ManOrderID			= @ManOrderID
		  AND InvP.CountingTypeID	= 'Periodic'

		SET @TransCount = 0

		SELECT @TransCount =  COUNT(ID)
			FROM ManOperationJournalTrans
		WHERE JournalID				= @ID
		  AND ISNULL(TotalCost, 0)	> 0

		IF ISNULL(@TransCount, 0 ) > 0 AND ISNULL(@TransCount_Periodic, 0) = 0
		BEGIN

			SELECT	@JournalNameID			= LedgerJournalNameID			,
					@OffsetLedgerAccountID	= WIPLedgerAccountID_Operation
				FROM ManParameter
			WHERE ID = 1

			IF @OffsetLedgerAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'WIP Ledger Account Operation is not defined in Manufacturing Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'WIP Ledger Account Operation is not defined in Manufacturing Parameter'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @JournalNameID IS NULL 
			BEGIN

				SET @ErrorMessage = 'Journal Name is not defined in Man Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم دفتر القيد غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN

			END

			SET @VoucherID			= @Code
			SET	@Note				= '-'
			SET @ReferenceDocument	= NULL
			SET @ReferenceDate		= NULL 
			SET @CreatedUser		= @UserID
			SET @CreatedDate		= GETDATE()

			SET @DescriptionEn = 'Automatic Manufacturing Opreations Journal In ' + CONVERT( VARCHAR(30) , @VoucherDate)
									+ ' - ' + ISNULL(@DescriptionEn , ' ')

			SET @DescriptionAr = 'قيد تصنيع الي بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate)
									+ ' - ' + ISNULL(@DescriptionAr , ISNULL(@DescriptionEn , ' '))

			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID			, @VoucherDate				,
													@ID_Journal		OUTPUT	, @VoucherID OUTPUT			,
													@DescriptionAr			, @DescriptionEn			, @MainCurrencyID	,
													@ReferenceDocument		, @ReferenceDate			,
													@ReferenceTableName		, @ReferenceTableRecordID	,
													@CreatedUser			, @CreatedDate				,
													@CompanyID				, @UserID					, @LanguageID		,
													@Note					, @ErrorMessage OUTPUT

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN

			DECLARE ManOperationJournalTrans CURSOR FOR
				SELECT  OJT.ID						, OJT.ManOrderOperationID	,
						OJT.DescriptionEn			, OJT.DescriptionAr			,
						OJTD.LedgerAccountID		, ISNULL(OJT.HourCost, 0)	,
						ISNULL(OJT.Hours, 0)		, ISNULL(OJT.TotalCost, 0)
					FROM ManOperationJournalTrans OJT
							INNER JOIN ManOperationJournalTransDetails OJTD	ON	OJTD.ManOrderID	= OJT.ManOrderID
																			AND OJTD.ResourceID	= OJT.ResourceID
																			AND OJTD.JournalID	= OJT.JournalID 
						WHERE OJT.JournalID				= @ID
						  AND ISNULL(OJT.TotalCost, 0)	> 0
	
			OPEN ManOperationJournalTrans

			FETCH NEXT FROM ManOperationJournalTrans INTO	@ManJournalTransID		, @ManOrderOperationID	,
															@DescriptionEn			, @DescriptionAr		,
															@LedgerAccountID		, @CostPerHour			,
															@Hours					, @NetTotal

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET	@ReferenceTableName		= 'ManOperationJournalTrans'
				SET	@ReferenceTableRecordID = @ManJournalTransID

				-- ### ### ### CREATE JOURNAL TRANS 2 LINES ### ### ### -- START
				IF @NetTotal > 0 AND ISNULL(@TransCount_Periodic, 0) = 0
				BEGIN
					
					IF @LedgerAccountID IS NULL
					BEGIN

						SET @ErrorMessage = 'Ledger Account is not defined in manufacturing order costing - in journal transactions : '
													+ CONVERT(VARCHAR(50) , @ManJournalTransID )

						IF @LanguageID = 2
							SET @ErrorMessage = 'Ledger Account is not defined in manufacturing order costing - in journal transactions : '
													+ CONVERT(VARCHAR(50) , @ManJournalTransID )

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Ledger'						, @OffsetLedgerAccountID				,
																		@NetTotal						, 0										, 
																		0								, 0										,
																		@MainCurrencyID					, 1										,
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
																		'Ledger'						, @LedgerAccountID						,
																		0								, @NetTotal								, 
																		0								, 0										,
																		@MainCurrencyID					, 1										,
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
				-- ### ### ### CREATE JOURNAL TRANS 2 LINES ### ### ### -- END
				
				UPDATE ManProductionOrderOperations
					SET ActualHours		= ISNULL(ActualHours	, 0) + ISNULL(@Hours	, 0)	,
						ActualTotalCost = ISNULL(ActualTotalCost, 0) + ISNULL(@NetTotal	, 0)
				WHERE ID = @ManOrderOperationID

				FETCH NEXT FROM ManOperationJournalTrans INTO	@ManJournalTransID		, @ManOrderOperationID	,
																@DescriptionEn			, @DescriptionAr		,
																@LedgerAccountID		, @CostPerHour			,
																@Hours					, @NetTotal
					
			END
			CLOSE ManOperationJournalTrans
			DEALLOCATE ManOperationJournalTrans
	
		END
	
		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
												@CompanyID	, @UserID		, @LanguageID

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		UPDATE ManOperationJournals
			SET JournalStatusID		= 'Posted'		,
				LedgerVoucherID		= @VoucherID	,
				PostedDate			= GETDATE()		,
				PostedUser			= @UserID
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE ManOperationJournals_Reject

CREATE PROCEDURE [dbo].[ManOperationJournals_Reject]
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @JournalStatusID			VARCHAR(50)

	DECLARE @ErrorMessage				VARCHAR(250)
	
	SELECT @JournalStatusID	= JournalStatusID
		FROM ManOperationJournals
	WHERE ID = @ID

	IF @JournalStatusID IN('Created','Fetched')
	BEGIN

		DELETE FROM ManOperationJournalTrans
			WHERE JournalID = @ID

		DELETE FROM ManOperationJournalTransDetails
			WHERE JournalID = @ID 

 		UPDATE ManOperationJournals
			SET JournalStatusID = 'Rejected'	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID 

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Fetched or created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Fetched or created'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManProductionOrderFinishedProducts_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManProductionOrderFinishedProducts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ManOrderID					INT
	DECLARE @ProductID					INT					DECLARE @LedgerCode						VARCHAR(50)
	
	DECLARE @UnitTotalCost				DECIMAL(18,6)		DECLARE @OperationCost					DECIMAL(18,6)
	DECLARE @MaterialCost				DECIMAL(18,6)		DECLARE @TotalCost						DECIMAL(18,6)

	DECLARE @Qty						DECIMAL(18,6)		DECLARE @UOMID							INT
	DECLARE @AllocationPercentage		DECIMAL(18,6)		DECLARE @AllocationAmount				DECIMAL(18,6)
	DECLARE @AllocatedMaterialCost		DECIMAL(18,6)		DECLARE @AllocatedOperationCost			DECIMAL(18,6)
	DECLARE @AllocatedTotalCost			DECIMAL(18,6)		DECLARE @AllocatedUnitTotalCost			DECIMAL(18,6)

	DECLARE	@ErrorMessage				VARCHAR(250)				

	SELECT  @ProductID				= ProductID						, @ManOrderID	= ManOrderID		,
			@Qty					= Qty							, @UOMID		= UOMID				, 
			@AllocationPercentage	= ISNULL(AllocationPercentage,0)		
		FROM ManProductionOrderFinishedProducts
	WHERE ID = @ID

	SELECT	@OperationCost	= ISNULL(OperationCost	,0)	,
			@MaterialCost	= ISNULL(MaterialCost	,0)	,
			@TotalCost		= ISNULL(TotalCost		,0)
		FROM ManProductionOrders
	WHERE ID = @ManOrderID

	--SET @AllocatedUnitTotalCost	= 0
	SET @AllocatedOperationCost	= 0
	SET @AllocatedMaterialCost	= 0
	SET @AllocatedTotalCost		= 0

	IF @AllocationPercentage < 0
		SET @AllocationPercentage = 0

	SET @AllocatedOperationCost	= (@OperationCost	* @AllocationPercentage) / 100.00
	SET @AllocatedMaterialCost	= (@MaterialCost	* @AllocationPercentage) / 100.00
	SET @AllocatedTotalCost		= (@TotalCost		* @AllocationPercentage) / 100.00
	
	UPDATE ManProductionOrderFinishedProducts
		SET  AllocatedUnitTotalCost	=  @AllocatedTotalCost / @Qty 	,
			 AllocatedOperationCost	=  @AllocatedOperationCost		,
			 AllocatedMaterialCost	=  @AllocatedMaterialCost		,
			 AllocatedTotalCost		=  @AllocatedTotalCost	
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE ManProductionOrderMaterials_Create

-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManProductionOrderMaterials_Create]
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN

	DECLARE	@ManOrderID					INT
	DECLARE	@OrderStatusID				VARCHAR(50)						DECLARE	@VoucherDate				DATE

	DECLARE @ProductID					INT								DECLARE @ProductTypeID				NVARCHAR(20)
	DECLARE @GhostFlag					BIT								DECLARE @ToBeProduced				BIT
	
	DECLARE	@SiteID						INT								DECLARE	@StoreID					INT

	DECLARE	@Amount						DECIMAL(18,6)					DECLARE @TotalAmount				DECIMAL(18,6)
	DECLARE	@FPUnitCost					DECIMAL(18,6)					DECLARE @FPTotalCost				DECIMAL(18,6)

	DECLARE @FinishedProductQty			INT
	DECLARE @QtyPerUnit					DECIMAL(18,6)					DECLARE @EstimatedQty				DECIMAL(18,6)

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@ManOrderID		= ManOrderID					,
			@QtyPerUnit		= QtyPerUnit					,
			@ProductID		= ProductID						,
			@GhostFlag		= ISNULL(GhostFlag		, 0)	,
			@ToBeProduced	= ISNULL(ToBeProduced	, 0)
		FROM ManProductionOrderMaterials
	WHERE ID = @ID

	SELECT	@OrderStatusID	= OrderStatusID		,
			@SiteID			= SiteID			,
			@StoreID		= StoreID			,
			@VoucherDate	= CreatedDate
		FROM ManProductionOrders
	WHERE ID = @ManOrderID

	SET @FinishedProductQty = 0

	SELECT @FinishedProductQty = ISNULL(SUM(Qty) , 0)
		FROM ManProductionOrderFinishedProducts
	WHERE ManOrderID = @ManOrderID

	IF @OrderStatusID IN ('Created' ,'Fetched' ,'Estimated')
	BEGIN

		------ Get UnitCost
		EXECUTE InvProducts_GetCosting_NEW  @ProductID		, @QtyPerUnit			,
											@SiteID			, @StoreID				,
											0				, @VoucherDate			,
											@CompanyID	    , @UserID				, @LanguageID			,
											@Amount OUTPUT	, @TotalAmount	OUTPUT	, @ErrorMessage OUTPUT

	    IF @GhostFlag = 1 AND @ToBeProduced = 1
		BEGIN

			SET @ErrorMessage = 'You Should Check Ghost Or ToBeProduced Not Both'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @EstimatedQty	= 0

		SET @EstimatedQty	= @QtyPerUnit	* @FinishedProductQty
		SET @FPUnitCost		= @Amount		* @QtyPerUnit
		SET @FPTotalCost	= @TotalAmount	* @FinishedProductQty

		UPDATE ManProductionOrderMaterials
			SET EstimatedQty	= @EstimatedQty ,
				TotalQty		= @EstimatedQty	,
				CostPerUnit		= @Amount		,
				TotalCost		= @TotalAmount	,
				FPUnitCost		= @FPUnitCost	,
				FPTotalCost		= @FPTotalCost
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'The status should be Created Or Fetched'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ManProductionOrderMaterials_CreateProductionOrders
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManProductionOrderMaterials_CreateProductionOrders] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN

	DECLARE @ProductID					INT					DECLARE @Qty						DECIMAL(18,6)
	DECLARE @UOMID						INT					DECLARE @DescriptionEn				VARCHAR(250)
	DECLARE @SiteID						INT					DECLARE @StoreID					INT
	DECLARE @ParentOrderID				INT					DECLARE @DescriptionAr				VARCHAR(250)

	DECLARE @ManOrderID					INT

	DECLARE	@ErrorMessage				VARCHAR(250)		DECLARE @ProductTypeID				VARCHAR(250)
	
	-- هنا يوجد تعارض بعملها - ما هي المواد و هل يوجد لها بلان 
	-- وكيف يتم سحب المواد والمصادر عليها
	RAISERROR('Under development' , 18 , 1)
	RETURN

	SELECT  @ProductID			= ProductID			, @UOMID				= UOMID				,
			@Qty				= TotalQty			, @SiteID				= SiteID			,
			@StoreID			= StoreID			, @DescriptionEn		= DescriptionEn		,
			@DescriptionAr		= DescriptionAr		, @ParentOrderID		= ManOrderID
		FROM ManProductionOrderMaterials
	WHERE ID = @ID

	-- to check product type if it can manfactured ? ---
	SELECT @ProductTypeID = ProductTypeID
		FROM InvProducts
	WHERE ID = @ProductID

	IF ISNULL(@ProductTypeID, '--') <> 'FG'
	BEGIN

		SET @ErrorMessage = 'Sorry , cannot create manfacturing order for non finished good type '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	EXECUTE ManProductionOrders_CreateAutomatic	@ManOrderID		OUTPUT	, @ProductID			,
												@DescriptionEn			, @DescriptionAr		,
												@SiteID					, @StoreID				,
												@ParentOrderID			,
												@Qty					, @UOMID				,
												NULL					, NULL					,
												NULL					, NULL					,
												NULL					, NULL					,
												@UserID					, @CompanyID			,
												@LanguageID				, @ErrorMessage	OUTPUT

	UPDATE ManProductionOrderMaterials
		SET LinkedManOrderID = @ManOrderID
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE ManProductionOrders_AutoCreate
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManProductionOrders_AutoCreate]
	@ID					INT				, @CompanyID		INT				,
	@UserID				INT				, @LanguageID		INT				,
	@DescriptionEn		NVARCHAR(250)	, @DescriptionAr	NVARCHAR(250)	,
	@ParentManOrderID	INT				, @ManOrderStatusID	NVARCHAR(20)	,
	@EstimatedQty		DECIMAL(18, 6)	, @UOMID			INT				,
	@SiteID				INT				, @StoreID			INT				,
	@RefManOrderID		INT	OUTPUT

AS
BEGIN

	INSERT INTO ManProductionOrders
		(	CompanyID	, DescriptionEn		, DescriptionAr		,
			SiteID		, StoreID			, OrderStatusID		, CreatedUser	, CreatedDate	)
	VALUES
		(	@CompanyID	,  @DescriptionEn	, @DescriptionAr	,
			@SiteID		, @StoreID			, @ManOrderStatusID	, @UserID		, GETDATE()		)

	SET @RefManOrderID	=	SCOPE_IDENTITY()

	INSERT INTO ManProductionOrderFinishedProducts
		(	CompanyID	, ProductID , DescriptionEn		, DescriptionAr		, Qty			, UOMID		)
	VALUES
		(	@CompanyID	, @ID		, @DescriptionEn	, @DescriptionAr	, @EstimatedQty	, @UOMID	)

END



-- SQL_STORED_PROCEDURE ManProductionOrders_Clear

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManProductionOrders_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE	@ManProductionOrderstatusID		VARCHAR(50)
	DECLARE	@ErrorMessage			VARCHAR(250)
	
	SELECT	@ManProductionOrderstatusID	= OrderStatusID	
		FROM ManProductionOrders 
	WHERE ID = @ID

	IF @ManProductionOrderstatusID IN ('Fetched' , 'Estimated')
	BEGIN

		DELETE ManProductionOrderCosting
			WHERE ManOrderID = @ID

		DELETE ManProductionOrderOperations 
			WHERE ManOrderID = @ID

		DELETE ManProductionOrderMaterials 
			WHERE ManOrderID = @ID

		DELETE FROM ManProductionOrderFinishedProducts
			WHERE ManOrderID = @ID

		UPDATE ManProductionOrders
			SET AvilableToPromise	= NULL			,
				OrderStatusID		= 'Created'		,
				DelivaryAddress		= NULL			,
				MaterialCost		= 0				,
				OperationCost		= 0				,
				TotalCost			= 0				
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = ' Status Must Be Fetched Or Estimated' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = '  Status Must Be Fetched Or Estimated ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END

END



-- SQL_STORED_PROCEDURE ManProductionOrders_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManProductionOrders_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ParentOrderID				INT					DECLARE @LedgerCode					VARCHAR(50)
	DECLARE	@ManProductionOrderstatusID			VARCHAR(50)			DECLARE @OrderDate					DATETIME

	DECLARE	@SiteID						INT					DECLARE	@StoreID					INT

	DECLARE @MaterialCost				DECIMAL(18,6)		DECLARE @OperationCost				DECIMAL(18,6)
	DECLARE @TotalCost					DECIMAL(18,6)

	DECLARE @AllocationPercentage		DECIMAL(18,6)

	DECLARE @TransID					INT
	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT	@ParentOrderID	= ParentOrderID		, @ManProductionOrderstatusID	= OrderStatusID		, 
			@SiteID			= SiteID			, @StoreID						= StoreID			,
			@OrderDate		= OrderDate
		FROM ManProductionOrders
	WHERE ID = @ID

	IF @ManProductionOrderstatusID = 'Created'
	BEGIN

		EXECUTE dbo.ManProductionOrders_Fetch @MenuID ,@ID ,@CompanyID ,@UserID ,@LanguageID

	END

	DECLARE ManProductionOrderMaterials CURSOR FOR 
		SELECT ID
			FROM ManProductionOrderMaterials
				WHERE ManOrderID		= @ID
					AND @ManProductionOrderstatusID IN ('Created' ,'Fetched')

	OPEN ManProductionOrderMaterials

	FETCH NEXT FROM ManProductionOrderMaterials INTO	@TransID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		EXECUTE ManProductionOrderMaterials_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

		FETCH NEXT FROM ManProductionOrderMaterials INTO	@TransID

	END

	CLOSE ManProductionOrderMaterials
	DEALLOCATE ManProductionOrderMaterials

	SET @MaterialCost	= 0
	SET	@OperationCost	= 0

	SELECT @MaterialCost = ISNULL(SUM(FPTotalCost),0)
		FROM ManProductionOrderMaterials
	WHERE ManOrderID = @ID

	SELECT @OperationCost = ISNULL(SUM(TotalCost),0)
		FROM ManProductionOrderCosting
	WHERE ManOrderID = @ID

	UPDATE ManProductionOrders
		SET MaterialCost		= @MaterialCost						,
			OperationCost		= @OperationCost					,
			TotalCost			= @MaterialCost + @OperationCost
	WHERE ID = @ID

	IF @ManProductionOrderstatusID = 'Estimated'
	BEGIN

		SET @AllocationPercentage = 0

		SELECT @AllocationPercentage = ISNULL(SUM(AllocationPercentage),0)
			FROM ManProductionOrderFinishedProducts
		WHERE ManOrderID = @ID

		IF @AllocationPercentage <> 100
		BEGIN

			SET @ErrorMessage = ' Total Allocated Percentage must Be 100' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' يجب أن تكون النسبة المئوية الإجمالية المخصصة 100٪' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransID = NULL

		DECLARE ManProductionOrderFinishedProducts CURSOR FOR
			SELECT ID
				FROM ManProductionOrderFinishedProducts
					WHERE ManOrderID = @ID

		OPEN ManProductionOrderFinishedProducts

		FETCH NEXT FROM  ManProductionOrderFinishedProducts INTO	@TransID	

		WHILE @@FETCH_STATUS = 0
		BEGIN

			EXECUTE ManProductionOrderFinishedProducts_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM  ManProductionOrderFinishedProducts INTO	@TransID

		END

		CLOSE ManProductionOrderFinishedProducts
		DEALLOCATE ManProductionOrderFinishedProducts

	END

END



-- SQL_STORED_PROCEDURE ManProductionOrders_CreateAutomatic
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManProductionOrders_CreateAutomatic]
	@ManOrderID		INT		OUTPUT		, @ProductID		INT				, 
	@DescriptionEn	VARCHAR(250)		, @DescriptionAr	VARCHAR(250)	,
	@SiteID			INT					, @StoreID			INT				,
	@ParentOrderID	INT					, 
	@Qty			DECIMAL(18,6)		, @UOMID			INT				,
	@Temp1			INT					, @Temp2			INT				,
	@Temp3			INT					, @Temp4			INT				,
	@Temp5			INT					, @Temp6			INT				,
	@UserID			INT					, @CompanyID		INT				,
	@LanguageID		INT					, @ErrorMessage		VARCHAR(250) OUTPUT		

AS
BEGIN

	SET @ManOrderID = NULL

	INSERT INTO ManProductionOrders
        (	CompanyID		, ParentOrderID		, OrderStatusID		, OrderDate		,
			DescriptionEn	, DescriptionAr		,
			SiteID			, StoreID			, AvilableToPromise	,
			DelivaryAddress	, MaterialCost		, OperationCost		,
			TotalCost		, CreatedUser		, CreatedDate		, PostedUser	,
			PostedDate		, Note
		)
	VALUES
		(	@CompanyID		, @ParentOrderID	, 'Created'			, GETDATE()		,
		    @DescriptionEn	, @DescriptionAr	,
		    @SiteID			, @StoreID			, NULL				,
			NULL			, 0					, 0					,
			0				, @UserID			, GETDATE()			, NULL			,
			NULL			, ''
		)

	SET @ManOrderID = SCOPE_IDENTITY()

	EXECUTE ManProductionOrders_Fetch NULL ,@ManOrderID ,@CompanyID ,@UserID ,@LanguageID

END



-- SQL_STORED_PROCEDURE ManProductionOrders_Estimate
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManProductionOrders_Estimate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @MatTotalCost							DECIMAL(18,6)				DECLARE @EstimatedTotalCost				DECIMAL(18,6)
	DECLARE @ActualTotalCost						DECIMAL(18,6)				DECLARE @TotalCost						DECIMAL(18,6)
	DECLARE @EstimatedCost						    DECIMAL(18,6)

	DECLARE	@OrderStatusID							VARCHAR(50)					DECLARE	@Qty							DECIMAL(18,6)
	DECLARE @TransID								INT							DECLARE @ResourceID						INT
	DECLARE @SeqID									INT							DECLARE @EstimatedHours					DECIMAL(18,6)
	DECLARE @CostElementID							INT							DECLARE @SCostPerH						DECIMAL(18,6)
	DECLARE @SCostPerQ								INT							DECLARE @PerQ							INT
	DECLARE @LedgerAccountID						INT							DECLARE @StartDate_Res					DATETIME
	DECLARE @EndDate_Res							DATETIME					DECLARE @OrderDate						DATETIME
	DECLARE @StartDate								DATETIME					DECLARE @EndDate						DATETIME
	DECLARE @LastOperationEndDate					DATETIME					DECLARE @ATP							DATETIME
	DECLARE @Active_Res								INT							DECLARE @TotalCostPerHour				DECIMAL(18,6)

	DECLARE @ResourceCalendarStartDate				DATE						DECLARE @ResourceCalendarEndDate		DATE
	DECLARE @ResourceCalendarTotalHours				DECIMAL(18,4)				DECLARE @StatusID						VARCHAR(20)

	DECLARE	@ErrorMessage							VARCHAR(250)

	SELECT	@OrderStatusID	= OrderStatusID		,
			@OrderDate		= OrderDate	
		FROM ManProductionOrders 
	WHERE ID = @ID

	IF @OrderStatusID IN('Fetched','Estimated')
	BEGIN

		SET @Qty = 0

		SELECT @Qty = ISNULL(SUM(Qty) ,0)
			FROM ManProductionOrderFinishedProducts
		WHERE ManOrderID = @ID

		DELETE ManProductionOrderCosting
			WHERE ManOrderID = @ID

		DECLARE ManProductionOrderOperations CURSOR FOR
			SELECT	MOTO.ID			,
					MOTO.ResourceID , ISNULL(MOTO.EstimatedHours, 0)	, MOTO.OperationSeq		,
					MOTO.StartDate	, MOTO.EndDate						,
					MR.StartDate	, MR.EndDate						, ISNULL(MR.Active, 0)
				FROM ManProductionOrderOperations MOTO
						INNER JOIN ManResources MR ON MR.ID = MOTO.ResourceID
					WHERE MOTO.ManOrderID  = @ID
						ORDER BY OperationSeq

		OPEN ManProductionOrderOperations

		FETCH NEXT FROM ManProductionOrderOperations INTO	@TransID		,
															@ResourceID		, @EstimatedHours	, @SeqID		,
															@StartDate		, @EndDate			,
															@StartDate_Res	, @EndDate_Res		, @Active_Res

		WHILE @@FETCH_STATUS = 0
		BEGIN

			UPDATE ManProductionOrderOperations  
				SET CostPerHour = 0
			WHERE ManOrderID	= @ID
			  AND ID			= @TransID

			IF ((@StartDate_Res IS NULL AND @EndDate_Res IS NULL)
				OR (@OrderDate BETWEEN @StartDate_Res AND @EndDate_Res ))
			AND @Active_Res = 1
			BEGIN

				SELECT @EndDate = MAX(EndDate)
					FROM ManProductionOrderOperations
				WHERE ManOrderID	= @ID
				  AND OperationSeq	= @SeqID - 1

				IF @EndDate IS NULL
				BEGIN

					UPDATE ManProductionOrderOperations
						SET	StartDate	= @OrderDate								,
							EndDate		= DATEADD(HOUR, EstimatedHours, @OrderDate)
					WHERE ManOrderID	= @ID
					  AND ID			= @TransID

				END
				ELSE
				BEGIN

					UPDATE ManProductionOrderOperations
						SET	StartDate	= @EndDate									,
							EndDate		= DATEADD(HOUR, EstimatedHours, @EndDate)
					WHERE ManOrderID	= @ID
					  AND ID			= @TransID

				END

			END

			ELSE 
			BEGIN

				UPDATE ManProductionOrderOperations
					SET Note ='This Resource Is Not Avilable'
				WHERE ManOrderID	= @ID
				  AND ID			= @TransID

			END

			SET @EstimatedCost = 0

			DECLARE ManCostElementAllocations CURSOR FOR
				SELECT MCEA.CostElementID , ISNULL(MCEA.CostPerHour, 0) , MC.LedgerAccountID
					FROM Dimensions D
							INNER JOIN ManCostElementAllocations	MCEA	ON	D.LinkedRecordID			= MCEA.ID
							INNER JOIN ManCostElements				MC		ON	MC.ID						= MCEA.CostElementID
							INNER JOIN Dimensions					D_MR	ON	D_MR.LinkedTable			= 'ManResources'
																			AND D_MR.LinkedRecordID			= @ResourceID
																			AND D_MR.AllocationPercentage	= 100
						WHERE D.LinkedTable						= 'ManCostElementAllocations'
						  AND ISNULL(MC.Active			, 0)	= 1
						  AND ISNULL(D.SiteID			, 0)	= ISNULL(D_MR.SiteID			, 0)
						  AND ISNULL(D.StoreID			, 0)	= ISNULL(D_MR.StoreID			, 0)
						  AND ISNULL(D.OrgID			, 0)	= ISNULL(D_MR.OrgID				, 0)
						  AND ISNULL(D.OrgCategoryID	, 0)	= ISNULL(D_MR.OrgCategoryID		, 0)
						  AND ISNULL(D.EmpID			, 0)	= ISNULL(D_MR.EmpID				, 0)
						  AND ISNULL(D.ProjectID		, 0)	= ISNULL(D_MR.ProjectID			, 0)
						  AND ISNULL(D.SalesDivisionID	, 0)	= ISNULL(D_MR.SalesDivisionID	, 0)
						  AND ISNULL(D.FAID				, 0)	= ISNULL(D_MR.FAID				, 0)

			OPEN ManCostElementAllocations

			FETCH NEXT FROM ManCostElementAllocations INTO @CostElementID , @SCostPerH , @LedgerAccountID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				IF @CostElementID IS NOT NULL
				BEGIN
					
					SET @TotalCost = 0

					IF @SCostPerH > 0
						SET @TotalCost = @SCostPerH * @EstimatedHours

					SET @EstimatedCost = @EstimatedCost + @TotalCost

					UPDATE ManProductionOrderOperations
						SET EstimatedTotalCost	= @EstimatedCost								,
							CostPerHour			= ISNULL(CostPerHour,0) + ISNULL(@SCostPerH,0)
					WHERE ManOrderID	= @ID
					  AND ID			= @TransID

					INSERT INTO ManProductionOrderCosting
						(	CompanyID			, ManOrderID		, CostElementID		, ResourceID	, 
							LedgerAccountID		, Hours				, CostPerHour		, TotalCost		, 
							Note				)
					VALUES
						(	@CompanyID			, @ID				, @CostElementID	, @ResourceID	, 
							@LedgerAccountID	, @EstimatedHours	, @SCostPerH		, @TotalCost	, 
							''					)	

				END

				ELSE IF @CostElementID IS NULL
				BEGIN

					UPDATE ManProductionOrderOperations
						SET EstimatedTotalCost = 0
					WHERE ManOrderID	= @ID
					  AND ID			= @TransID

				END

				FETCH NEXT FROM ManCostElementAllocations INTO @CostElementID , @SCostPerH , @LedgerAccountID

			END
			CLOSE ManCostElementAllocations
			DEALLOCATE ManCostElementAllocations

			FETCH NEXT FROM ManProductionOrderOperations INTO	@TransID		,
																@ResourceID		, @EstimatedHours	, @SeqID		,
																@StartDate		, @EndDate			,
																@StartDate_Res	, @EndDate_Res		, @Active_Res
		
		END

		CLOSE ManProductionOrderOperations
		DEALLOCATE ManProductionOrderOperations

		--Promise End Date 
		SELECT @ATP = MAX(EndDate)
			FROM ManProductionOrderOperations
		WHERE ManOrderID = @ID

		-- Material's Cost Estimate
		SET @MatTotalCost = 0

		SELECT @MatTotalCost = ISNULL(SUM(TotalCost),0) --'MatTotalCost' 
			FROM ManProductionOrderMaterials
		WHERE ManOrderID = @ID

		-- Operation's Cost Estimate
		SET @EstimatedTotalCost = 0

		SELECT @EstimatedTotalCost	 = ISNULL(SUM(TotalCost),0) --'OHTotalCost' 
			FROM ManProductionOrderCosting
		WHERE ManOrderID = @ID

		-- Update ManOrder and calculate Total & Unit Cost
		UPDATE ManProductionOrders
			SET OrderStatusID		= 'Estimated'										,
				MaterialCost		= @MatTotalCost										,
				OperationCost		= @EstimatedTotalCost								,
				TotalCost			= @MatTotalCost + @EstimatedTotalCost				,
				AvilableToPromise	= @ATP
		WHERE ID = @ID

		EXECUTE ManProductionOrders_Create @MenuID , @ID , @CompanyID , @UserID , @LanguageID 

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'The status should be Fetched'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManProductionOrders_Fetch
-- =============================================
-- Author:		<Adel,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManProductionOrders_Fetch] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @ProductTypeID				NVARCHAR(20)					DECLARE @ProductID					INT
	DECLARE @GhostFlag					BIT								DECLARE @ToBeProduced				BIT
	DECLARE @ManufacturingPlanID		INT								DECLARE	@SiteID						INT
	DECLARE @Qty						INT								DECLARE	@StoreID					INT
	DECLARE	@Amount						DECIMAL(18,6)					DECLARE @TotalAmount				DECIMAL(18,6)
	DECLARE	@ManProductionOrderstatusID			VARCHAR(50)						DECLARE	@VoucherDate				DATE
	DECLARE @ByProduct					BIT

	DECLARE @FormulaID					INT								DECLARE @SeqID						INT
	DECLARE @ParentProductID			INT								DECLARE @UOMID						INT
	DECLARE @OperationID				INT								DECLARE @LedgerAccountID			INT
	DECLARE @ResourceID					INT								DECLARE @DescriptionEn				NVARCHAR(255)
	DECLARE @DescriptionAr				NVARCHAR(255)

	DECLARE @EstimatedTotalCost			DECIMAL(18,6)					DECLARE @EstimatedQty				DECIMAL(18,6)
	DECLARE @QtyPerUnit					DECIMAL(18,6)
	DECLARE @CostPerHour				DECIMAL(18,6)					DECLARE @TotalHours					DECIMAL(18,6)
	DECLARE @ProdProcID					INT								DECLARE @PerCostCategoryHourRatio	DECIMAL(18,6)
	DECLARE @FormulaQty					DECIMAL(18,6)

	DECLARE @Note						NVARCHAR(1500)
	DECLARE @TransCount					INT								DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@ManProductionOrderstatusID		= OrderStatusID			,
			@SiteID							= SiteID				,
			@StoreID						= StoreID				,
			@VoucherDate					= CreatedDate			,
			@ManufacturingPlanID			= ManufacturingPlanID
		FROM ManProductionOrders
	WHERE ID = @ID

	IF @ManProductionOrderstatusID = 'Created' 
	BEGIN

		DELETE FROM ManProductionOrderMaterials
			WHERE ManOrderID = @ID

		DELETE FROM ManProductionOrderOperations
			WHERE ManOrderID = @ID

		DELETE FROM ManProductionOrderOperations
			WHERE ManOrderID = @ID

		DELETE FROM ManProductionOrderFinishedProducts
			WHERE ManOrderID = @ID

		INSERT INTO ManProductionOrderFinishedProducts
			(	CompanyID				, ManOrderID				, DescriptionEn		, DescriptionAr			,
				ProductID				, Qty						, UOMID				, AllocationPercentage	,
				AllocatedMaterialCost	, AllocatedOperationCost	,
				AllocatedTotalCost		, AllocatedUnitTotalCost	)
		SELECT  @CompanyID				, @ID						, PPO.DescriptionEn	, PPO.DescriptionAr		,
				ProductID				, Qty						, UOMID				, 0						,
				0						, 0							,
				0						, 0
			FROM ManProductionPlanFinishedProducts PPO
					INNER JOIN ManProductionPlans	PP	ON PPO.PlanID = PP.ID
		WHERE PP.ID					= @ManufacturingPlanID
		  AND (ISNULL(PP.Active,0)	= 1
		  OR (PP.DefaultFlag		= 1
			AND PP.Active			= 1 ))

		INSERT INTO ManProductionOrderMaterials
			(	CompanyID				, ManOrderID				, FormulaID				, PlanProcessID			,
				ParentProductID			, ProductID					, ProductTypeID			,
				DescriptionEn			, DescriptionAr				, UOMID					,
				QtyPerUnit				, EstimatedQty				, TotalQty				, ActualQty				,
				CostPerUnit				, TotalCost					, FPUnitCost			, FPTotalCost			,
				GhostFlag				, ToBeProduced				,
				SiteID					, StoreID					, LocationID			,
				RackID					, ShelfID					, BinID					,
				LinkedManOrderID		, Note						)
		SELECT	@CompanyID				, @ID						, PPF.ID				, PPF.PlanProcessID		,
				InvP.ParentProductID	, ProductID					, InvP.ProductTypeID	,
				PPF.DescriptionEn		, PPF.DescriptionAr			, PPF.UOMID				,
				PPF.Qty					, 0							, 0						, 0						,
				0						, 0							, 0						, 0						,
				ISNULL(GhostFlag, 0)	, ISNULL(ToBeProduced, 0)	,
				@SiteID					, @StoreID					, NULL					,
				NULL					, NULL						, NULL					,
				NULL					, NULL
			FROM ManProductionPlanMaterials PPF
					INNER JOIN ManProductionPlans	PP		ON PPF.PlanID		= PP.ID
					INNER JOIN InvProducts				InvP	ON PPF.ProductID	= InvP.ID
		WHERE PP.ID					= @ManufacturingPlanID
		  AND (ISNULL(PP.Active,0)	= 1
			OR (PP.DefaultFlag		= 1
			AND PP.Active			= 1 ))

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ManProductionOrderMaterials
		WHERE ManOrderID					= @ID
		  AND ISNULL(GhostFlag		, 0)	= 1
		  AND ISNULL(ToBeProduced	, 0)	= 1

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'You should check ghost or to be produced not both'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		SET @Qty = 0

		SELECT @Qty = SUM(Qty)
			FROM ManProductionOrderFinishedProducts
		WHERE ManOrderID = @ID

		SET @Qty = ISNULL(@Qty, 0)

		INSERT INTO ManProductionOrderOperations
			(	CompanyID			, ManOrderID		, PlanProcessID										,
				PlanOperationID		, ParentProductID	, OperationSeq										,
				ResourceID			, DescriptionEn		, DescriptionAr										,
				CostPerHour			,
				EstimatedHours		,
				EstimatedTotalCost	, ActualHours		, ActualTotalCost									,
				StartDate			, EndDate			, ProposedStartDate									,
				ConflictFlag		, Note				)
		SELECT	@CompanyID			, @ID				, PlanProcessID										,
				PPO.ID				, NULL				, OperationSeq										,
				ResourceID			, PPO.DescriptionEn	, PPO.DescriptionAr									,
				0					,
				(((ISNULL(SetupTimeInHours, 0) + ISNULL(RunningTimeInHours, 0)) / ISNULL(PerQty, 0))* @Qty)	,
				0					, 0					, 0													,
				NULL				, NULL				, NULL												,
				0					, NULL
			FROM ManProductionPlanOperations	PPO
				INNER JOIN ManProductionPlans	PP	ON PPO.PlanID = PP.ID
		WHERE PP.ID					= @ManufacturingPlanID
		  AND (ISNULL(PP.Active,0)	= 1
			OR (PP.DefaultFlag		= 1
			AND PP.Active			= 1 ))

		UPDATE ManProductionOrders
			SET OrderStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Created'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManProductionOrders_Finish
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManProductionOrders_Finish] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@OrderStatusID				VARCHAR(50)
	DECLARE @OneTimeProduction			BIT

	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@OrderStatusID		= OrderStatusID					,
			@OneTimeProduction	= ISNULL(OneTimeProduction,0)
		FROM ManProductionOrders
	WHERE ID = @ID

	IF @OrderStatusID = 'Started'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ManMaterialJournals
		WHERE ManOrderID		= @ID
		  AND JournalStatusID	NOT IN ('Posted','Rejected')

		IF ISNULL(@TransCount, 0)	> 0
		AND @OneTimeProduction		= 0
		BEGIN

			SET @ErrorMessage = 'Production order under process in material journal' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'Production order under process in material journal' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ManOperationJournals
		WHERE ManOrderID		= @ID
		  AND JournalStatusID	NOT IN ('Posted','Rejected')

		IF ISNULL(@TransCount, 0)	> 0
		AND @OneTimeProduction		= 0
		BEGIN

			SET @ErrorMessage = 'Production order under process in operation journal' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'Production order under process in operation journal' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ManFinishedJournals
		WHERE ManOrderID		= @ID
		  AND JournalStatusID	NOT IN ('Posted','Approved','Rejected')

		IF ISNULL(@TransCount, 0)	> 0
		AND @OneTimeProduction		= 0
		BEGIN

			SET @ErrorMessage = 'Production order under process in finished journal' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'Production order under process in finished journal' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE RC
			SET StatusID = 'Finished'
			FROM ManResourceCalendars RC
		WHERE ManOrderID = @ID

		UPDATE ManProductionOrders
			SET OrderStatusID = 'Finished'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = ' Status should be Started'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' Status should be Started'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END

END



-- SQL_STORED_PROCEDURE ManProductionOrders_Schedule
-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManProductionOrders_Schedule] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN

	DECLARE @MatTotalCost			DECIMAL(18,6)		DECLARE @EstimatedTotalCost			DECIMAL(18,6)
	DECLARE @ActualTotalCost		DECIMAL(18,6)		DECLARE @TotalCost				    DECIMAL(18,6)

	DECLARE	@OrderStatusID			VARCHAR(50)
	DECLARE @ResourceID				VARCHAR(20)
	DECLARE @SeqID					INT					DECLARE @EstimatedHours				DECIMAL(18,2)

	DECLARE @AllocationPercentage	DECIMAL(18,6)

	DECLARE @TransID				INT					DECLARE @StartDate_Res				DATETIME
	DECLARE @EndDate_Res			DATETIME			DECLARE @OrderDate					DATETIME
	DECLARE @StartDate				DATETIME			DECLARE @EndDate					DATETIME
	DECLARE @Active_Res				INT					DECLARE @ATP						DATETIME

	DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@OrderStatusID	= OrderStatusID	,
			@OrderDate		= OrderDate
		FROM ManProductionOrders 
	WHERE ID = @ID

	IF @OrderStatusID IN( 'Estimated' ,'Scheduled')
	BEGIN
		
		SET @AllocationPercentage = 0

		SELECT @AllocationPercentage = ISNULL(SUM(AllocationPercentage),0)
			FROM ManProductionOrderFinishedProducts
		WHERE ManOrderID = @ID

		IF @AllocationPercentage <> 100 
		BEGIN

			SET @ErrorMessage = ' Total Allocated Percentage must Be 100' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' يجب أن تكون النسبة المئوية الإجمالية المخصصة 100٪' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DECLARE ManProductionOrderOperations CURSOR FOR
			SELECT	MOTO.ID			,
					MOTO.ResourceID , MOTO.EstimatedHours	, MOTO.OperationSeq		,
					MOTO.StartDate	, MOTO.EndDate			,
					MR.StartDate	, MR.EndDate			, ISNULL(MR.Active, 0)
				FROM ManProductionOrderOperations MOTO
						INNER JOIN ManResources MR ON MR.ID = MOTO.ResourceID
					WHERE MOTO.ManOrderID  = @ID
						ORDER BY OperationSeq

		OPEN ManProductionOrderOperations	

		FETCH NEXT FROM ManProductionOrderOperations INTO	@TransID		,
															@ResourceID		, @EstimatedHours	, @SeqID		,
															@StartDate		, @EndDate			,
															@StartDate_Res	, @EndDate_Res		, @Active_Res

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF (@StartDate_Res IS NULL AND @EndDate_Res IS NULL) AND @Active_Res = 1
			BEGIN

				SELECT @EndDate = MAX(EndDate)
					FROM ManProductionOrderOperations
				WHERE ManOrderID	= @ID
				  AND OperationSeq	= @SeqID - 1

				IF @EndDate IS NULL
				BEGIN
				
					UPDATE ManProductionOrderOperations
						SET	StartDate = @OrderDate
					WHERE ManOrderID	= @ID 
					  AND ResourceID	= @ResourceID 
					  AND OperationSeq	= @SeqID

					UPDATE ManProductionOrderOperations  
						SET	EndDate = DATEADD(HOUR, EstimatedHours, @OrderDate)
					WHERE ManOrderID	= @ID 
					  AND ResourceID	= @ResourceID 
					  AND OperationSeq	= @SeqID

					END
				ELSE
				BEGIN

					UPDATE ManProductionOrderOperations
						SET	StartDate = @EndDate
					WHERE ManOrderID	= @ID 
					  AND ResourceID	= @ResourceID 
					  AND OperationSeq	= @SeqID

					UPDATE ManProductionOrderOperations
						SET	EndDate = DATEADD(HOUR, EstimatedHours, @EndDate)
					WHERE ManOrderID	= @ID 
					  AND ResourceID	= @ResourceID 
					  AND OperationSeq	= @SeqID

				END

			END

			ELSE IF (@StartDate_Res IS NOT NULL AND @StartDate_Res> @OrderDate) 
					OR (@EndDate_Res IS NOT NULL AND @EndDate_Res< @OrderDate) OR @Active_Res = 0
			BEGIN

				UPDATE ManProductionOrderOperations 
					SET Note = 'This Resource Is Not Avilable'
				WHERE ManOrderID	= @ID 
				  AND ResourceID	= @ResourceID

			END

			FETCH NEXT FROM ManProductionOrderOperations INTO	@TransID		,
																@ResourceID		, @EstimatedHours	, @SeqID		,
																@StartDate		, @EndDate			,
																@StartDate_Res	, @EndDate_Res		, @Active_Res

		END

		CLOSE ManProductionOrderOperations
		DEALLOCATE ManProductionOrderOperations

		SELECT @ATP = MAX(EndDate)
			FROM ManProductionOrderOperations
		WHERE ManOrderID = @ID

		UPDATE ManProductionOrders
			SET OrderStatusID		= 'Scheduled'	,
				AvilableToPromise	= @ATP
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status should be Estimated Or Scheduled ' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'Status should be Estimated Or Scheduled '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END
	
END



-- SQL_STORED_PROCEDURE ManProductionOrders_Start

-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManProductionOrders_Start] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ProductID					INT								DECLARE	@SiteID					INT
	DECLARE	@StoreID					INT								DECLARE	@TransID				INT
	DECLARE	@OrderStatusID				VARCHAR(50)						DECLARE	@VoucherDate			DATE

	DECLARE @RefManOrderID				INT
	DECLARE	@NonGhostProductID			INT								DECLARE	@DescriptionEn			NVARCHAR(250)
	DECLARE @EstimatedQty				DECIMAL(18, 6)					DECLARE	@DescriptionAr			NVARCHAR(250)
	DECLARE	@UOMID						INT

	DECLARE @AllocationPercentage		DECIMAL(18,6)

	DECLARE @ResourceID					INT								DECLARE @StartDate				DATETIME
	DECLARE @EndDate					DATETIME						DECLARE @EstimatedHours			DECIMAL(18, 2)
	DECLARE @PlanOperationID			INT								

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@SiteID			= SiteID		,
			@StoreID		= StoreID		,
			@OrderStatusID	= OrderStatusID
		FROM ManProductionOrders
	WHERE ID = @ID

	IF @OrderStatusID = 'Scheduled'
	BEGIN
		
		SET @AllocationPercentage = 0

		SELECT @AllocationPercentage = ISNULL(SUM(AllocationPercentage),0)
			FROM ManProductionOrderFinishedProducts
		WHERE ManOrderID = @ID

		IF @AllocationPercentage <> 100 
		BEGIN

			SET @ErrorMessage = ' Total Allocated Percentage must Be 100' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' يجب أن تكون النسبة المئوية الإجمالية المخصصة 100٪' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DECLARE ManProductionOrderMaterials CURSOR FOR
			SELECT	ID			, ProductID		, DescriptionEn , DescriptionAr ,
					'Created'	, EstimatedQty	, UOMID
				FROM ManProductionOrderMaterials
					WHERE ManOrderID			= @ID
					  AND ISNULL(GhostFlag, 0)	= 0
					  AND ProductTypeID			= 'FG'
					  AND LinkedManOrderID		IS NULL

		OPEN ManProductionOrderMaterials

		FETCH NEXT FROM ManProductionOrderMaterials INTO	@TransID		, @NonGhostProductID	, @DescriptionEn , @DescriptionAr ,
															@OrderStatusID	, @EstimatedQty			, @UOMID

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			-- هنا يوجد تعارض بعملها - ما هي المواد و هل يوجد لها بلان 
			-- وكيف يتم سحب المواد والمصادر عليها
			RAISERROR('Under development' , 18 , 1)
			RETURN

			SET @RefManOrderID = NULL

			EXECUTE dbo.ManProductionOrders_AutoCreate	@NonGhostProductID		, @CompanyID		, @UserID	, @LanguageID		,
														@DescriptionEn			, @DescriptionAr	, @ID		, @OrderStatusID	,
														@EstimatedQty			, @UOMID			, @SiteID	, @StoreID			,
														@RefManOrderID OUTPUT

			IF @RefManOrderID IS NOT NULL
			BEGIN

				UPDATE ManProductionOrderMaterials
					SET LinkedManOrderID = @RefManOrderID
				WHERE ID = @TransID

			END
			ELSE
			BEGIN

				SET @ErrorMessage = 'Error while trying create subOrder for Non-Ghost product [' + @NonGhostProductID + ']'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'Error while trying create subOrder for Non-Ghost product [' + @NonGhostProductID + ']'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			FETCH NEXT FROM ManProductionOrderMaterials INTO	@TransID		, @NonGhostProductID	, @DescriptionEn , @DescriptionAr ,
																@OrderStatusID	, @EstimatedQty			, @UOMID

		END

		CLOSE ManProductionOrderMaterials
		DEALLOCATE ManProductionOrderMaterials

		----------Insert Record at Calendar Resources 
		DECLARE ManProductionOrderOperations CURSOR FOR
			SELECT	ResourceID		, EndDate			, StartDate ,
					EstimatedHours  , PlanOperationID
				FROM ManProductionOrderOperations
					WHERE ManOrderID = @ID

		OPEN ManProductionOrderOperations

		FETCH NEXT FROM ManProductionOrderOperations INTO	@ResourceID		, @EndDate		, @StartDate ,
															@EstimatedHours  , @PlanOperationID 

		WHILE @@FETCH_STATUS = 0
		BEGIN

			INSERT INTO ManResourceCalendars
				(	CompanyID						, ResourceID			, ManOrderID		, OperationID		,
					Description						, StartDate				, EndDate			, TotalHours		, StatusID		,
					ReferenceTypeID					, ReferenceDocumentID	, ReferenceRecordID	, CreatedUser		, CreatedDate	)
			VALUES
				(	@CompanyID						, @ResourceID			, @ID				, @PlanOperationID	,
					'Manufacturing Order Operation'	, @StartDate			, @EndDate			, @EstimatedHours	, 'Started'		,
					'Manufacturing Order'			, Null					, @ID				, @UserID			, GETDATE()		)

			FETCH NEXT FROM ManProductionOrderOperations INTO	@ResourceID			, @EndDate			, @StartDate ,
																@EstimatedHours		, @PlanOperationID

		END

		CLOSE ManProductionOrderOperations
		DEALLOCATE ManProductionOrderOperations

		-------- UPDATING THE STATUS
		UPDATE ManProductionOrders
			SET OrderStatusID = 'Started'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = ' Status should be scheduled'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' Status should be scheduled'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END

END



-- SQL_STORED_PROCEDURE ManProductionPlans_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManProductionPlans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PlanID						INT

	DECLARE @TransCount_Perpetual		INT					DECLARE @TransCount_Periodic		INT
	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT @PlanID = ID
		FROM ManProductionPlans
	WHERE ID = @ID

	SELECT	ID	, UOMID , ProductTypeID	, CountingTypeID
		INTO #Products
		FROM InvProducts

	SET @TransCount_Perpetual	= 0
	SET @TransCount_Periodic	= 0

	SELECT @TransCount_Perpetual = COUNT(FP.ID)
		FROM ManProductionPlanFinishedProducts FP
				INNER JOIN #Products InvP ON InvP.ID = FP.ProductID
	WHERE FP.PlanID				= @ID
	  AND InvP.CountingTypeID	= 'Perpetual'

	SELECT @TransCount_Periodic = COUNT(FP.ID)
		FROM ManProductionPlanFinishedProducts FP
				INNER JOIN #Products InvP ON InvP.ID = FP.ProductID
	WHERE FP.PlanID				= @ID
	  AND InvP.CountingTypeID	= 'Periodic'

	IF ISNULL(@TransCount_Perpetual, 0)		> 0
		AND ISNULL(@TransCount_Periodic, 0) > 0
	BEGIN

		SET @ErrorMessage = 'The Counting Type of the Finished Products should be similar. Go to the Finished Products menu, 
		                      check the Costing tab, Counting Type field of all the defined Finished Products'

		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع الجرد يجب ان يكون ذاته لجميع المنتجات النهائية'

		RAISERROR( @ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@TransCount_Perpetual, 0) > 0
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(PM.ID)
			FROM ManProductionPlanMaterials PM
					INNER JOIN #Products InvP ON InvP.ID = PM.ProductID
		WHERE PM.PlanID				= @ID
		  AND InvP.CountingTypeID	= 'Periodic'

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'One or more of the Raw Materials Counting Type is Periodic while the
			                     Finished Products Counting Type is Perpetual'

			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع جرد أحد المواد الأولية دوري في حين أن نوع جرد المنجات النهائية مستمر'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

	END

	IF ISNULL(@TransCount_Periodic, 0) > 0
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(PM.ID)
			FROM ManProductionPlanMaterials PM
					INNER JOIN #Products InvP ON InvP.ID = PM.ProductID
		WHERE PM.PlanID				= @ID
		  AND InvP.CountingTypeID	= 'Perpetual'

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'One or more of the Raw Materials Counting Type is Perpetual while the
			                     Finished Products Counting Type is Periodic'

			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع جرد أحد المواد الأولية مستمر في حين أن نوع جرد المنجات النهائية دوري'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM ManProductionPlans
	WHERE ISNULL(DefaultFlag, 0) = 1

	IF ISNULL(@TransCount, 0) > 1
	BEGIN

		SET @ErrorMessage = 'There is a predefined default plan'

		IF @LanguageID = 2
			SET @ErrorMessage = 'هناك خطة افتراضية محددة مسبقاً'

		RAISERROR( @ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM ManProductionPlanMaterials
	WHERE ID						= @ID
	  AND ISNULL(GhostFlag, 0)		= 1
	  AND ISNULL(ToBeProduced, 0)	= 1

	IF ISNULL(@TransCount, 0) > 1
	BEGIN

		SET @ErrorMessage = 'You should check ghost or to be produced not both'

		IF @LanguageID = 2
			SET @ErrorMessage = 'You should check ghost or to be produced not both'

		RAISERROR( @ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE ManProductionPlanOperations
		SET Active					= ISNULL(Active					, 0)	,
			PerQty					= ISNULL(PerQty					, 0)	,
			SetupTimeInHours		= ISNULL(SetupTimeInHours		, 0)	,
			RunningTimeInHours		= ISNULL(RunningTimeInHours		, 0)	,
			SetupTimeInMinutes		= ISNULL(SetupTimeInMinutes		, 0)	,
			RunningTimeInMinutes	= ISNULL(RunningTimeInMinutes	, 0)
	WHERE PlanID = @ID

	UPDATE PM
		SET PM.Active			= ISNULL(PM.Active			, 0)	,
			PM.Qty				= ISNULL(PM.Qty				, 0)	,
			PM.UOMID			= InvP.UOMID						,
			PM.GhostFlag		= ISNULL(PM.GhostFlag		, 0)	,
			PM.ToBeProduced		= ISNULL(PM.ToBeProduced	, 0)
		FROM ManProductionPlanMaterials PM
				INNER JOIN #Products InvP ON InvP.ID = PM.ProductID
	WHERE PM.PlanID = @ID

	UPDATE FP
		SET FP.Qty			= ISNULL(FP.Qty, 0)	,
			FP.UOMID		= InvP.UOMID
		FROM ManProductionPlanFinishedProducts FP
				INNER JOIN #Products InvP ON InvP.ID = FP.ProductID
	WHERE FP.PlanID = @ID

	UPDATE ManProductionPlans
		SET Active		= ISNULL(Active			, 0)	,
			DefaultFlag	= ISNULL(DefaultFlag	, 0)
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE ManProductionSummaryRpt_Create

CREATE PROCEDURE[dbo].[ManProductionSummaryRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PeriodRangeID						VARCHAR(50)	
	DECLARE @FromDate							DATETIME		DECLARE @ToDate							DATETIME

	DECLARE	@Companies							VARCHAR(MAX)
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)	DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)

	DECLARE	@Orders								VARCHAR(250)
	DECLARE @OrdersDescriptionEn				VARCHAR(250)	DECLARE @OrdersDescriptionAr			VARCHAR(250)

	DECLARE	@FinishedProducts					VARCHAR(250)
	DECLARE @FinishedProductsDescriptionEn		VARCHAR(250)	DECLARE @FinishedProductsDescriptionAr	VARCHAR(250)

	DECLARE	@RawMaterials						VARCHAR(250)
	DECLARE @RawMaterialsDescriptionEn			VARCHAR(250)	DECLARE @RawMaterialsDescriptionAr		VARCHAR(250)

	DECLARE	@Operations							VARCHAR(250)
	DECLARE @OperationsDescriptionEn			VARCHAR(250)	DECLARE @OperationsDescriptionAr		VARCHAR(250)

	SELECT	@Companies						= Companies						, @PeriodRangeID				 = @PeriodRangeID				,
			@ToDate							= ToDate						, @FromDate						 = FromDate						,
			@Orders							= Orders						, @FinishedProducts				 = FinishedProducts				,
			@RawMaterials					= RawMaterials					, @Operations					 = Operations					,
			@CompaniesDescriptionEn			= CompaniesDescriptionEn		, @CompaniesDescriptionAr		 = CompaniesDescriptionAr		,
			@OrdersDescriptionEn			= OrderDescriptionEn			, @OrdersDescriptionAr			 = OrderDescriptionAr			,
			@FinishedProductsDescriptionEn	= FinishedProductsDescriptionEn , @FinishedProductsDescriptionAr = FinishedProductsDescriptionAr,
			@RawMaterialsDescriptionEn		= RawMaterialsDescriptionEn		, @RawMaterialsDescriptionAr	 = RawMaterialsDescriptionAr	,
			@OperationsDescriptionEn		= OperationsDescriptionEn		, @OperationsDescriptionAr		 = OperationsDescriptionAr
		FROM ManProductionReportRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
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

		SET @CompaniesDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #Companies
												ORDER BY DescriptionEn
													FOR XML PATH(''))
		IF @LanguageID = 2
			SET @CompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Companies
													ORDER BY DescriptionEn
														FOR XML PATH(''))
	END

	--### @Orders
	SELECT @ID AS RptID , ID AS OrderID , DescriptionEn , DescriptionAr INTO #Orders
		FROM ManProductionOrders
	WHERE ISNULL(@Orders , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Orders , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Orders , '') = ''
	BEGIN
		SET @Orders				= NULL
		SET @OrdersDescriptionEn = 'All'
		SET @OrdersDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		SET @OrdersDescriptionEn = (SELECT DescriptionEn + ' , '
										FROM #Orders
											ORDER BY DescriptionEn
												FOR XML PATH(''))

		IF @LanguageID = 2
			SET @OrdersDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #Orders
												ORDER BY DescriptionEn
													FOR XML PATH(''))
	END

	--### @FinishedProducts
	SELECT @ID AS RptID , ID AS FinishedProductID , DescriptionEn , DescriptionAr INTO #FinishedProducts
		FROM ManProductionOrderFinishedProducts
	WHERE ISNULL(@FinishedProducts , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FinishedProducts , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FinishedProducts , '') = ''
	BEGIN
		SET @FinishedProducts				= NULL
		SET @FinishedProductsDescriptionEn = 'All'
		SET @FinishedProductsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		SET @FinishedProductsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FinishedProducts
														ORDER BY DescriptionEn
															FOR XML PATH(''))

		IF @LanguageID = 2
			SET @FinishedProductsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FinishedProducts
															ORDER BY DescriptionEn
																FOR XML PATH(''))
	END

	--### @RowMaterials
	SELECT @ID AS RptID , ID AS RowMaterialID , DescriptionEn , DescriptionAr INTO #RawMaterials
		FROM ManProductionOrderMaterials
	WHERE ISNULL(@RawMaterials , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@RawMaterials , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@RawMaterials , '') = ''
	BEGIN
		SET @RawMaterials				= NULL
		SET @RawMaterialsDescriptionEn = 'All'
		SET @RawMaterialsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		SET @RawMaterialsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #RawMaterials
													ORDER BY DescriptionEn
														FOR XML PATH(''))

		IF @LanguageID = 2
			SET @RawMaterialsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #RawMaterials
														ORDER BY DescriptionEn
															FOR XML PATH(''))
	END

		--### @Operations
	SELECT @ID AS RptID , ID AS OperationID , DescriptionEn , DescriptionAr INTO #Operations
		FROM ManProductionOrderOperations
	WHERE ISNULL(@Operations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Operations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Operations , '') = ''
	BEGIN
		SET @Operations				= NULL
		SET @OperationsDescriptionEn = 'All'
		SET @OperationsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		SET @OperationsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #Operations
												ORDER BY DescriptionEn
													FOR XML PATH(''))

		IF @LanguageID = 2
			SET @OperationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Operations
													ORDER BY DescriptionEn
														FOR XML PATH(''))
	END

	UPDATE ManProductionReportRpt
		SET Companies					  =	@Companies						,
			CompaniesDescriptionEn		  = @CompaniesDescriptionEn			,
			CompaniesDescriptionAr		  = @CompaniesDescriptionAr			,
			OrderDescriptionAr			  = @OrdersDescriptionAr			,
			OrderDescriptionEn			  = @OrdersDescriptionEn			,
			FinishedProductsDescriptionEn = @FinishedProductsDescriptionEn	,
			FinishedProductsDescriptionAr = @FinishedProductsDescriptionAr	,
			RawMaterialsDescriptionEn	  = @RawMaterialsDescriptionEn		,
			RawMaterialsDescriptionAr     = @RawMaterialsDescriptionAr		,
			OperationsDescriptionEn       = @OperationsDescriptionEn		,
			OperationsDescriptionAr       = @OperationsDescriptionAr
	WHERE ID = @ID

	DELETE FROM ManProductionReportTemp
		WHERE RptID = @ID

	INSERT INTO ManProductionReportTemp
		(	CompanyID						, RptID							,
			ManOrderID						,
			OrderDescriptionEn				, OrderDescriptionAr			,
			FinishedProductsID				,
			FinishedProductsDescriptionEn	, FinishedProductsDescriptionAr	,
			RawMaterialsID					,
			RawMaterialsDescriptionEn		, RawMaterialsDescriptionAr		,
			OperationsID					,
			OperationsDescriptionEn			, OperationsDescriptionAr		,
			OrderdQty						, ProducedQty					,
			FromDate						, ToDate						)
	SELECT	@CompanyID						, @ID							,
			MO.ID							,
			MO.DescriptionEn				, MO.DescriptionAr				,
			MOF.ID							,
			MOF.DescriptionEn				, MOF.DescriptionAr				,
			MM.ID							,
			MM.DescriptionEn				, MM.DescriptionAr				,
			MOO.ID							,
			MOO.DescriptionEn				, MO.DescriptionAr				,
			MOF.Qty							, MFT.FinishedQty				,
			MOO.StartDate					, MOO.EndDate
		FROM ManProductionOrders MO
				LEFT JOIN ManProductionOrderFinishedProducts	MOF	ON MO.ID = MOF.ManOrderID
				LEFT JOIN ManProductionOrderMaterials			MM	ON MO.ID = MM.ManOrderID
				LEFT JOIN ManProductionOrderOperations			MOO	ON MO.ID = MOO.ManOrderID
				LEFT JOIN ManFinishedJournalTrans				MFT	ON MOF.ID = MFT.ManOrderFinishedProductID
	WHERE (@Companies						IS NULL
			OR MO.CompanyID					IN (SELECT #Companies.CompanyID					FROM #Companies				WHERE RptID = @ID))
	  AND ( @Orders							IS NULL
	  		OR MO.ID						IN (SELECT #Orders.OrderID						FROM #Orders				WHERE RptID = @ID))
	  AND ( @FinishedProducts				IS NULL
	  		OR MOF.ID						IN (SELECT #FinishedProducts.FinishedProductID	FROM #FinishedProducts		WHERE RptID = @ID))
	  AND ( @RawMaterials					IS NULL
	  		OR MM.ID						IN (SELECT #RawMaterials.RowMaterialID			FROM #RawMaterials			WHERE RptID = @ID))
	  AND ( @Operations						IS NULL
	  		OR MOO.ID						IN (SELECT #Operations.OperationID				FROM #Operations			WHERE RptID = @ID))
	  AND CONVERT(DATE , MO.OrderDate)	>=  CONVERT(DATE , @FromDate)
	  AND CONVERT(DATE , MO.OrderDate)	<=	CONVERT(DATE , @ToDate	)

END


-- SQL_STORED_PROCEDURE ManProductionVsSalesRpt_Create


CREATE PROCEDURE[dbo].[ManProductionVsSalesRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PeriodRangeID						VARCHAR(50)
	DECLARE @FromDate							DATE						DECLARE @ToDate								DATE

	DECLARE @ProductID							INT

	DECLARE @TotalDemandQty						INT							DECLARE @TotalSalesQty						INT 
	DECLARE @TotalProductionQty					INT					
	
	-- Set Values	
	SELECT	@FromDate		= FromDate	, 
			@ToDate			= ToDate	,
			@ProductID		= ProductID
		FROM ManProductionVsSalesRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID)

	END

	UPDATE ManProductionVsSalesRpt
		SET ToDate		= @ToDate	,
			FromDate	= @FromDate
	    WHERE ID = @ID

	DELETE FROM ManProductionVsSalesTemp
		WHERE RptID = @ID


	INSERT INTO ManProductionVsSalesTemp
		(	CompanyID								, RptID						, 
			productID								, DescriptionEn				,
			DescriptionAr							, TotalDemandQty			,
			TotalSalesQty							, TotalProductionQty						
		)
	SELECT	@CompanyID								, @ID						, 
			@ProductID								, DescriptionEn				,
			DescriptionAr							, 0							,
			0										, 0			
		FROM InvProducts 
	WHERE ID = @productID
	 
	SET @TotalDemandQty = 0

	SELECT @TotalDemandQty =  SUM (QTY)
		FROM SalesQuotationTrans		SQT
			INNER JOIN SalesQuotations	SQ	ON SQT.SalesQuotationID = SQ.ID
	WHERE ProductID					= @ProductID
	 AND SQ.SalesQuotationStatusID	= 'Approved'

	SET @TotalSalesQty = 0
		
	SELECT @TotalSalesQty =  SUM (QTY)
		FROM SalesOrderTrans		SOT
			INNER JOIN SalesOrders	SO ON Sot.SalesOrderID = SO.ID
	WHERE ProductID				= @ProductID
	--  AND SO.SalesOrderStatusID	= 'Confirmed'

	SET @TotalProductionQty = 0

	SELECT @TotalProductionQty = SUM (FinishedQty)
		FROM ManFinishedJournalTrans MFT
				INNER JOIN ManFinishedJournals MF	ON MFT.JournalID = MF.ID
	WHERE ProductID				= @ProductID
	  AND MF.JournalStatusID	= 'Approved'
	
	UPDATE ManProductionVsSalesTemp 
		SET TotalDemandQty			= ISNULL(@TotalDemandQty,0)			,
			TotalSalesQty			= ISNULL(@TotalSalesQty,0)			, 
			TotalProductionQty		= ISNULL(@TotalProductionQty,0)
	WHERE RptID = @ID 

END


-- SQL_STORED_PROCEDURE ManProductManufacturingPlan_MakeDefault_Check
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManProductManufacturingPlan_MakeDefault] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ProductID			INT					
	DECLARE @Active				VARCHAR(50)		DECLARE	@DefaultFlag		VARCHAR(50)		
	
	DECLARE @CountID			INT				DECLARE @ErrorMessage		NVARCHAR(250)
	
	SELECT	@ProductID		= ProductID				, 
			@Active			= ISNULL(Active,0)		, 
			@DefaultFlag	= ISNULL(DefaultFlag,0)	
		FROM ManProductManufacturingPlan
	WHERE ID = @ID

	SET @CountID = 0

	SELECT @CountID	= COUNT(ID)
	 	FROM ManProductManufacturingPlan
	WHERE ID		<> @ID
	  AND ProductID	= @ProductID

	IF @CountID > 0 
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Theres Already defult plan for this product'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Theres Already defult plan for this product'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END 
	ELSE 
	BEGIN 

		UPDATE ManProductManufacturingPlan
			SET Active		= ISNULL(Active,0)	,
				DefaultFlag	= 1
		WHERE ID = @ID 

	END 

END





























-- SQL_STORED_PROCEDURE ManResourceCostPerHourLog_CreateAutomatic

CREATE PROCEDURE [dbo].[ManResourceCostPerHourLog_CreateAutomatic]
	@AllocationID		INT				, @Allocatedcost		DECIMAL (16, 8)			,
	@DescriptionEn		VARCHAR(250)	, @DescriptionAr		VARCHAR(250)			, 
	@AllocationDate		DATETIME		, @CostElementID		INT						,
	@LogType			VARCHAR(50)		, @Temp2				INT						,
	@Temp3				INT				, @Temp4				INT						,
	@Temp5				INT				, @Temp6				INT						,
	@CompanyID			INT				, @UserID				INT						,
	@LanguageID			INT				, @ErrorMessage			VARCHAR(250) OUTPUT
			
AS
BEGIN
	
	DECLARE @LogID			INT
	DECLARE @Username       VARCHAR(50)

	SELECT @Username = UserName
		FROM TrioUsers
	WHERE ID = @UserID

	INSERT INTO ManResourceCostPerHourLog
        (	CompanyID		, CostElementID		, AllocationID	, DescriptionEn		,
			CostPerHour		, UserID			, UserName		, ModificationDate	,
			LogType			, Note				)
	VALUES       
		(	@CompanyID		, @CostElementID	, @AllocationID	, @DescriptionEn	,
			@Allocatedcost	, @UserID			, @UserName		, @AllocationDate	,
			@logType		,''					)

	SET @LogID = SCOPE_IDENTITY()

	IF @LogID IS NULL
	BEGIN

		SET @ErrorMessage = ' Rent Contract Log is not genereate '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لم يتم انشاء سجل عقد  التأجير  '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ManResourceDailyProcRpt_Create

CREATE PROCEDURE[dbo].[ManResourceDailyProcRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE	
	DECLARE	@Companies							VARCHAR(MAX)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr				VARCHAR(MAX)
	DECLARE @ResourceId							INT
	DECLARE @ManOrderStatus						VARCHAR(50)
	DECLARE @DESC								VARCHAR(250)

	UPDATE ManResourceDailyProcessRpt
		SET CompanyID	=	@CompanyID				
	WHERE ID = @ID

	-- Delete temp table
	DELETE FROM ManResourceDailyProcessTemp
		WHERE RptID = @ID

	-- Set Values	
	SELECT	--@DESC					=DescriptionEn,
			@FromDate				= ResourceDate    
		FROM ManResourceDailyProcessRpt
	WHERE ID = @ID

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #SalesContractsCompanies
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
												FROM #SalesContractsCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesContractsCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--ElapsedTime=

	INSERT INTO ManResourceDailyProcessTemp
		(	CompanyID								, RptID								,
			ManOrderID								, ProductProcessID					,
			OperationID								,
			OperationSeq							, ResourceID	     				,
			ResourceDescEn							, MoStratDate						,
			MoEndDate								, MoHours							,
			/*OpStratDate								,
			OpEndDate								,OpHours							,*/
			DescriptionEn
		)
	SELECT	distinct @CompanyID								, @ID								, 
			MO.ManOrderID							, MO.PlanProcessID				,
			MO.PlanOperationID							, 
			MO.OperationSeq							, MO.ResourceID						,		
			MR.DescriptionEn						, MO.StartDate		,
			MO.EndDate								, MO.EstimatedHours					,
			/*MF.StartDate							,
			MF.EndDate								,MF.Hours						,*/
			@DESC
	FROM ManProductionOrderOperations MO INNER JOIN 
		 --ManOperationJournalTrans MF	ON MO.ManOrderID = MF.ManOrderID	 inner join		
		 ManResources  MR	 ON MO.ResourceID= MR.id 	 
	WHERE CONVERT(DATE, MO.StartDate)	=  @FromDate			

END


-- SQL_STORED_PROCEDURE ManResourceStatus_Create_Backip





CREATE PROCEDURE[dbo].[ManResourceStatus_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE	
	DECLARE	@Companies							VARCHAR(MAX)		
	DECLARE @CompaniesDescriptionEn				VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr				VARCHAR(MAX)
	DECLARE @ManOrderId							INT
	DECLARE @ManOrderStatus						VARCHAR(50)
	DECLARE @DESC								VARCHAR(250)
	DECLARE @RESOURCID							INT

	/*UPDATE ManDailyProdRpt
		SET CompanyID	=	@CompanyID				
	WHERE ID = @ID*/

	-- Delete temp table
	DELETE FROM ManResourceStatusTemp    
		WHERE RptID = @ID

	-- Set Values	
	SELECT	@FromDate				= FromDate				, @ToDate				= ToDate	, @RESOURCID=ResourceID,
			@DESC					=DescriptionEn		       
		FROM ManResourceStatusRpt
	WHERE ID = @ID

	--### @Companies
	SELECT @ID AS RptID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #SalesContractsCompanies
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
												FROM #SalesContractsCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #SalesContractsCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--ElapsedTime=

	INSERT INTO ManResourceStatusTemp
		(	CompanyID								, RptID								, 
		    DescriptionEn							,
			ResourceID								,
			ResourceDesc							,EstimatedStartDate							,
			EstimatedEndDate						,EstimatedHours	,
			AvailbleHours							,
			WorkingHours							,
			OverlapIndicator						,
			AvailabilityIndicator					
		)
	SELECT	@CompanyID								, @ID								, 
			@DESC									, ResourceID			,
			ResourceDesc,
			EstimatedStartDate,
			EstimatedEndDate,
			EstimatedHours,
			AvailbleHours,
			 WorkingHours,
			OverlapIndicator,
			AvailabilityIndicator
	FROM   (SELECT ResourceID, ResourceDesc, MIN(EstimatedStartDate) AS EstimatedStartDate, MAX(EstimatedEndDate) AS EstimatedEndDate, SUM(EstimatedHours) AS EstimatedHours,SUM(WorkingHours) AS WorkingHours,
						SUM(AvailbleHours) AS AvailbleHours,
		MIN(OverlapIndicator) AS OverlapIndicator,MIN(AvailabilityIndicator) AS AvailabilityIndicator FROM  DBO.ManResourceStatus_View
		GROUP BY ResourceID, ResourceDesc) AS RESULT
                                                       


	
END









-- SQL_STORED_PROCEDURE ManResourceStatusRpt_Create

CREATE PROCEDURE[dbo].[ManResourceStatusRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ResourceID				INT
	DECLARE @PeriodRangeID			VARCHAR(50)
	DECLARE @FromDate				DATE				DECLARE @ToDate				DATE
	
	-- Set Values	
	SELECT	@ResourceID			= ResourceID			,
			@PeriodRangeID		= PeriodRangeID			,	
			@FromDate			= FromDate				, 
			@ToDate				= ToDate				
		FROM ManResourceStatusRpt
	WHERE ID = @ID

	DELETE FROM ManResourceStatusTemp    
		WHERE RptID = @ID
	
	INSERT INTO ManResourceStatusTemp
		(	CompanyID				, RptID					, ResourceID			, 
			ResourceDescriptionEn	, ResourceDescriptionAr	, EstimatedStartDate	, EstimatedEndDate	, 
			EstimatedHours			, AvailbleHours			, WorkingHours			, OverlapIndicator	, 
			AvailabilityIndicator
		)
	SELECT	@CompanyID				, @ID					, ResourceID			, 
			ResourceDescriptionEn	, ResourceDescriptionEn	, EstimatedStartDate	, EstimatedEndDate	, 
			EstimatedHours			, AvailbleHours			, WorkingHours			, OverlapIndicator	, 
			AvailabilityIndicator 
		FROM (	SELECT	ResourceID									, ResourceDescriptionEn								,
						MIN(EstimatedStartDate) EstimatedStartDate	, 
						MAX(EstimatedEndDate) EstimatedEndDate		, SUM(EstimatedHours) EstimatedHours		, SUM(WorkingHours) WorkingHours	,
						SUM(AvailbleHours) AvailbleHours			, MAX(OverlapIndicator) OverlapIndicator	,
						MIN(AvailabilityIndicator) AvailabilityIndicator 
					FROM  DBO.ManResourceStatus_View
				WHERE ResourceID						= ISNULL(@ResourceID,ResourceID) 
				AND CONVERT(DATE,EstimatedStartDate)	>= CONVERT(DATE,@FromDate)
				AND CONVERT(DATE,EstimatedStartDate)	<= CONVERT(DATE,@ToDate)
				GROUP BY ResourceID, ResourceDescriptionEn 
			 ) AS Result

END

