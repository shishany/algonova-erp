-- SQL_STORED_PROCEDURE FABalanceRpt_Create

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FABalanceRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE
	
	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)

	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)

	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)
	
	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(250)
	
	DECLARE	@FAStatus						VARCHAR(250)		
	DECLARE @FAStatusDescriptionEn			VARCHAR(MAX)		DECLARE @FAStatusDescriptionAr			VARCHAR(MAX)

	DECLARE @Organizations					VARCHAR(250)
	DECLARE @OrganizationsDescriptionEn		VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
		
	DECLARE @Sites							VARCHAR(250)
	DECLARE @SitesDescriptionEn				VARCHAR(MAX)		DECLARE @SitesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Stores							VARCHAR(250)
	DECLARE @StoresDescriptionEn			VARCHAR(MAX)		DECLARE @StoresDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Locations						VARCHAR(250)
	DECLARE @LocationsDescriptionEn			VARCHAR(MAX)		DECLARE @LocationsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Projects						VARCHAR(250)
	DECLARE @ProjectsDescriptionEn			VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Employees						VARCHAR(250)
	DECLARE @EmployeesDescriptionEn			VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr			VARCHAR(MAX)
	
	DECLARE	@GroupByTypeID					VARCHAR(250)		DECLARE	@SummaryFlag					BIT

	UPDATE FABalanceRpt
		SET CompanyID	= @CompanyID
	WHERE ID = @ID
	
	SELECT	@Companies			= Companies						, @PeriodRangeID		= PeriodRangeID				,
			@FromDate			= CONVERT( DATE , FromDate	)	, @ToDate				= CONVERT( DATE , ToDate )	,
			@FAClassifications	= FAClassifications				, @FAGroups				= FAGroups					,
			@FACategories		= FACategories					, @FAs					= FAs						, 
			@FAStatus			= FAStatus						,
			@Sites				= Sites							, @Stores				= Stores					,
			@Locations			= Locations						, 
			@Organizations		= Organizations					, @Projects				= Projects					, 
			@Employees			= Employees						, 
			@GroupByTypeID		= GroupByTypeID					--, @SummaryFlag			= ISNULL(SummaryFlag , 0)
		FROM FABalanceRpt  
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID)

	END
		
	-- Delete Temp Table
	DELETE FROM FABalanceTemp
		WHERE RptID = @ID  
	
	--### @Companies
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

	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAClassifications , '') = ''
	BEGIN

		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
	
	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN
	
		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'
	
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))	
	
	END

	--### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FACategories , '') = ''
	BEGIN
		
		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
	
	END
	
	--### FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAs , '') = ''
	BEGIN
		
		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))

	END
	
	--### @FAStatus
	SELECT @ID AS ID , ID AS FAStatusID , DescriptionEn , DescriptionAr INTO #FAstatus
		FROM FAStatus
	WHERE ISNULL(@FAStatus , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAStatus , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAStatus , '') = ''
	BEGIN
		
		SET @FAStatus				= NULL
		SET @FAStatusDescriptionEn = 'All'
		SET @FAStatusDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAstatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAstatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	
	END
	
	--### @Organizations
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

	--### @Sites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE ISNULL(@Sites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1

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
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE ISNULL(@Stores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1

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
	
	--### @Locations
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
		FROM FALocations
	WHERE ISNULL(@Locations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Locations , '') = ''
	BEGIN

		SET @Locations				= NULL
		SET @LocationsDescriptionEn = 'All'
		SET @LocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @LocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @LocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Projects , '') = ''
	BEGIN

		SET @Projects				= NULL
		SET @ProjectsDescriptionEn	= 'All'
		SET @ProjectsDescriptionAr	= 'الكل'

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

	--### @Employees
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

	UPDATE FABalanceRpt
		SET CompanyID						= @CompanyID						,
			FromDate						= @FromDate							,
			ToDate							= @ToDate							,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			FAStatusDescriptionEn			= @FAStatusDescriptionEn			,
			FAStatusDescriptionAr			= @FAStatusDescriptionAr			,
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		, 
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			SitesDescriptionEn				= @SitesDescriptionEn				, 
			SitesDescriptionAr				= @SitesDescriptionAr				, 
			StoresDescriptionEn				= @StoresDescriptionEn				,
			StoresDescriptionAr				= @StoresDescriptionAr				,
			LocationsDescriptionEn			= @LocationsDescriptionEn			, 
			LocationsDescriptionAr			= @LocationsDescriptionAr			, 
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			, 
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			, 
			EmployeesDescriptionEn			= @EmployeesDescriptionEn			,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr
	WHERE ID = @ID
	
	--##### INSERT FA Balance DATA  #####
	SELECT * INTO #FATable
		FROM FATable FAT
	WHERE (@FAs					IS NULL
			OR EXISTS(SELECT FAs.FAID				FROM #FAs FAs 
														WHERE FAs.FAID					= FAT.ID							))
	  AND (@FAClassifications	IS NULL 
		OR EXISTS(SELECT FACLs.FAClassificationID	FROM #FAClassifications FACLs 
														WHERE FACLs.FAClassificationID	= FAT.FAClassificationID			))
	  AND (@FAGroups			IS NULL 
		OR EXISTS(SELECT FAGs.FAGroupID				FROM #FAGroups FAGs 
														WHERE FAGs.FAGroupID			= FAT.FAGroupID						))
	  AND (@FACategories		IS NULL 
		OR EXISTS(SELECT FACTs.FACategoryID			FROM #FACategories FACTs 
														WHERE FACTs.FACategoryID		= FAT.FACategoryID					))
	  AND (@Companies			IS NULL 
		OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID					FROM #Companies			WHERE ID = @ID	))
	  AND (@FAStatus			IS NULL 
		OR FAT.FAStatusID			IN (SELECT #FAstatus.FAStatusID					FROM #FAstatus			WHERE ID = @ID	))
	  AND (@Sites				IS NULL
		OR FAT.SiteID				IN (SELECT #Sites.SiteID						FROM #Sites				WHERE ID = @ID	))
	  AND ( @Stores				IS NULL
		OR FAT.StoreID				IN (SELECT #Stores.StoreID						FROM #Stores			WHERE ID = @ID	))
	  AND ( @Organizations		IS NULL
		OR FAT.OrgID				IN (SELECT #Organizations.OrgID					FROM #Organizations		WHERE ID = @ID	))
	  AND ( @Locations			IS NULL
		OR FAT.FALocationID			IN (SELECT #Locations.LocationID				FROM #Locations			WHERE ID = @ID	))
	  AND ( @Projects			IS NULL
		OR FAT.ProjectID			IN (SELECT #Projects.ProjectID					FROM #Projects			WHERE ID = @ID	))
	  AND ( @Employees			IS NULL
		OR FAT.EmpID				IN (SELECT #Employees.EmpID						FROM #Employees			WHERE ID = @ID	))
	
	SELECT AJT.* INTO #TempAccountJournals_FA
		FROM AccountJournals_Trans AJT INNER JOIN #FATable FAT
			ON	AJT.AccountTypeID	= 'FA'
			AND AJT.AccountID		= FAT.ID
	WHERE CONVERT(DATE , VoucherDate)	<= @ToDate
	  AND JournalStatusID				= 'Posted'
		
	-- ### ### Aqu ### ### START
		
	-- ### AcquisitionOpening
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT TransCompanyID				, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			Debit						, 0								, 0								, 0								,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	< @FromDate
	  AND FAPostingProfileID			= 1
	  AND FADisposal					= 0
	
	-- ### AcquisitionPeriod
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT TransCompanyID				, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			0							, Debit							, 0								, 0								,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	>= @FromDate 
	  AND CONVERT(DATE , VoucherDate)	<= @ToDate
	  AND FAPostingProfileID			= 1
	  AND FADisposal					= 0

	-- ### AdditionsOpening
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT	1							, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			0							, 0								, SUM(Debit)					, 0								,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	< @FromDate
	  AND FAPostingProfileID			= 2
	  AND FADisposal					= 0
	GROUP BY AccountID
	
	-- ### AdditionsPeriod
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT	1							, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			0							, 0								, 0								, SUM(Debit)					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	>= @FromDate 
	  AND CONVERT(DATE , VoucherDate)	<= @ToDate
	  AND FAPostingProfileID			= 2
	  AND FADisposal					= 0
	GROUP BY AccountID

	-- #### ##### Disposal #### #### --

	-- ### Disposal AcquisitionOpening
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT	1							, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			0							, 0								, 0								, 0								,
			Credit						, 0								, 0								, 0								, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	< @FromDate
	  AND FAPostingProfileID			= 1
	  AND FADisposal					= 1
	
	-- ### Disposal AcquisitionPeriod
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT	1							, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			0							, 0								, 0								, 0								,
			0							,Credit							, 0								, 0								, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	>= @FromDate 
	  AND CONVERT(DATE , VoucherDate)	<= @ToDate
	  AND FAPostingProfileID			= 1
	  AND FADisposal					= 1

	-- ### Disposal AdditionsOpening
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT	1							, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			0							, 0								, 0								, 0								,
			0							, 0								, SUM(Credit)					, 0								, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	< @FromDate
	  AND FAPostingProfileID			= 2
	  AND FADisposal					= 1
	GROUP BY AccountID
	
	-- ### Disposal AdditionsPeriod
	INSERT INTO FABalanceTemp
		(	CompanyID					, RptID							, 
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
			FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
			FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
			AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
			AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
			DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
			DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
			DisposalOpening				, DisposalPeriod				, NetBook						,
			FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
			EmpID						, FALocationID					, Temp							)
	SELECT	1							, @ID							, 
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			NULL						, NULL							, NULL							,
			AccountID					, NULL							, NULL							, NULL							, 
			NULL						, NULL							,
			NULL						, NULL							, NULL							, NULL							,
			0							, 0								, 0								, 0								,
			0							, 0								, 0								, SUM(Credit)					, 0					,
			0							, 0								, 0								, 0								, 0					,
			0							, 0								, 0								,
			NULL						, NULL							, NULL							, NULL							, NULL				, 
			NULL						, NULL							, 1
		FROM #TempAccountJournals_FA
	WHERE CONVERT(DATE , VoucherDate)	>= @FromDate 
	  AND CONVERT(DATE , VoucherDate)	<= @ToDate
	  AND FAPostingProfileID			= 2
	  AND FADisposal					= 1
	GROUP BY AccountID

	-- ### ### Aqu ### ### END

	-- ### ### Dep ### ### START
	BEGIN
		-- ### DepreciationOpening
		INSERT INTO FABalanceTemp
			(	CompanyID					, RptID							, 
				FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
				FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
				FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
				FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
				FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
				AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
				AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
				DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
				DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
				DisposalOpening				, DisposalPeriod				, NetBook						,
				FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
				EmpID						, FALocationID					, Temp							)
		SELECT	1							, @ID							, 
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				AccountID					, NULL							, NULL							, NULL							, 
				NULL						, NULL							,
				NULL						, NULL							, NULL							, NULL							,
				0							, 0								, 0								, 0								,
				0							, 0								, 0								, 0								, 0					,
				Credit - Debit				, 0								, 0								, 0								, 0					,
				0							, 0								, 0								,
				NULL						, NULL							, NULL							, NULL							, NULL				, 
				NULL						, NULL							, 1
			FROM #TempAccountJournals_FA
		WHERE CONVERT(DATE , VoucherDate)	< @FromDate
		  AND FAPostingProfileID			= 3
		  AND FADisposal					= 0
		
		-- ### DepreciationPeriod
		INSERT INTO FABalanceTemp
			(	CompanyID					, RptID							, 
				FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
				FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
				FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
				FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
				FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
				AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
				AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
				DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
				DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
				DisposalOpening				, DisposalPeriod				, NetBook						,
				FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
				EmpID						, FALocationID					, Temp							)
		SELECT	1							, @ID							, 
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				AccountID					, NULL							, NULL							, NULL							, 
				NULL						, NULL							,
				NULL						, NULL							, NULL							, NULL							,
				0							, 0								, 0								, 0								,
				0							, 0								, 0								, 0								, 0					,
				0							, Credit - Debit				, 0								, 0								, 0					,
				0							, 0								, 0								,
				NULL						, NULL							, NULL							, NULL							, NULL				, 
				NULL						, NULL							, 1
			FROM #TempAccountJournals_FA
		WHERE CONVERT(DATE , VoucherDate)	>= @FromDate 
		  AND CONVERT(DATE , VoucherDate)	<= @ToDate
		  AND FAPostingProfileID			= 3
		  AND FADisposal					= 0

		-- #### ##### Disposal #### #### --

		-- ### DisposalAdditionsOpening
		INSERT INTO FABalanceTemp
			(	CompanyID					, RptID							, 
				FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
				FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
				FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
				FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
				FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
				AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
				AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
				DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
				DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
				DisposalOpening				, DisposalPeriod				, NetBook						,
				FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
				EmpID						, FALocationID					, Temp							)
		SELECT	1							, @ID							, 
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				AccountID					, NULL							, NULL							, NULL							, 
				NULL						, NULL							,
				NULL						, NULL							, NULL							, NULL							,
				0							, 0								, 0								, 0								,
				0							, 0								, 0								, 0								, 0					,
				0							, 0								, Debit							, 0								, 0					,
				0							, 0								, 0								,
				NULL						, NULL							, NULL							, NULL							, NULL				, 
				NULL						, NULL							, 1
			FROM #TempAccountJournals_FA
		WHERE CONVERT(DATE , VoucherDate)	< @FromDate
		  AND FAPostingProfileID			= 3
		  AND FADisposal					= 1
		
		-- ### DisposalDepreciationPeriod
		INSERT INTO FABalanceTemp
			(	CompanyID					, RptID							, 
				FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
				FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
				FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
				FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
				FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
				AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
				AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
				DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
				DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
				DisposalOpening				, DisposalPeriod				, NetBook						,
				FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
				EmpID						, FALocationID					, Temp							)
		SELECT	1							, @ID							, 
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				AccountID					, NULL							, NULL							, NULL							, 
				NULL						, NULL							,
				NULL						, NULL							, NULL							, NULL							,
				0							, 0								, 0								, 0								,
				0							, 0								, 0								, 0								, 0					,
				0							, 0								, 0								, Debit							, 0					,
				0							, 0								, 0								,
				NULL						, NULL							, NULL							, NULL							, NULL				, 
				NULL						, NULL							, 1
			FROM #TempAccountJournals_FA
		WHERE CONVERT(DATE , VoucherDate)	>= @FromDate 
		  AND CONVERT(DATE , VoucherDate)	<= @ToDate
		  AND FAPostingProfileID			= 3
		  AND FADisposal					= 1
	
	END
	-- ### ### Dep ### ### END

	-- ### ### Disposal ### ### START
	BEGIN
		
		-- ### DisposalOpening
		INSERT INTO FABalanceTemp
			(	CompanyID					, RptID							, 
				FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
				FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
				FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
				FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
				FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
				AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
				AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
				DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
				DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
				DisposalOpening				, DisposalPeriod				, NetBook						,
				FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
				EmpID						, FALocationID					, Temp							)
		SELECT	1							, @ID							, 
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				AccountID					, NULL							, NULL							, NULL							, 
				NULL						, NULL							,
				NULL						, NULL							, NULL							, NULL							,
				0							, 0								, 0								, 0								,
				0							, 0								, 0								, 0								, 0					,
				0							, 0								, 0								, 0								, 0					,
				Debit						, 0								, 0								,
				NULL						, NULL							, NULL							, NULL							, NULL				, 
				NULL						, NULL							, 1
			FROM #TempAccountJournals_FA
		WHERE CONVERT(DATE , VoucherDate)	< @FromDate
		  AND (FAPostingProfileID			= 5
			OR FAPostingProfileID			= 6 )
		  AND FADisposal					= 0
		
		-- ### DisposalPeriod
		INSERT INTO FABalanceTemp
			(	CompanyID					, RptID							, 
				FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
				FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
				FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr		, 
				FAID						, FACode						, FADescriptionEn				, FADescriptionAr				,
				FAInformationDescriptionEn	, FAInformationDescriptionAr	, 
				AcquisitionDate				, AtServiceDate					, YearlyPercentage				, DepreciationYears				, 
				AcquisitionOpening			, AcquisitionPeriod				, AdditionsOpening				, AdditionsPeriod				,
				DisposalAcquisitionOpening	, DisposalAcquisitionPeriod		, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal	,
				DepreciationOpening			, DepreciationPeriod			, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal	, 
				DisposalOpening				, DisposalPeriod				, NetBook						,
				FACompanyID					, OrgID							, SiteID						, StoreID						, ProjectID			, 
				EmpID						, FALocationID					, Temp							)
		SELECT	1							, @ID							, 
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				NULL						, NULL							, NULL							,
				AccountID					, NULL							, NULL							, NULL							, 
				NULL						, NULL							,
				NULL						, NULL							, NULL							, NULL							,
				0							, 0								, 0								, 0								,
				0							, 0								, 0								, 0								, 0					,
				0							, 0								, 0								, 0								, 0					,
				0							, Debit							, 0								,
				NULL						, NULL							, NULL							, NULL							, NULL				, 
				NULL						, NULL							, 1
			FROM #TempAccountJournals_FA
		WHERE CONVERT(DATE , VoucherDate)	>= @FromDate 
		  AND CONVERT(DATE , VoucherDate)	<= @ToDate
		  AND (FAPostingProfileID			= 5
			OR FAPostingProfileID			= 6 )
	
					
	END
	-- ### ### Disposal ### ### END
	
	IF @GroupByTypeID = 'Item'
	BEGIN

		UPDATE FABalanceTemp
				SET AcquisitionOpening			= ISNULL(AcquisitionOpening			, 0 )	,
					AcquisitionPeriod			= ISNULL(AcquisitionPeriod			, 0 )	, 
					AdditionsOpening			= ISNULL(AdditionsOpening			, 0 )	, 
					AdditionsPeriod				= ISNULL(AdditionsPeriod			, 0 )	, 
					DisposalAcquisitionOpening	= ISNULL(DisposalAcquisitionOpening	, 0 )	, 
					DisposalAcquisitionPeriod	= ISNULL(DisposalAcquisitionPeriod	, 0 )	, 
					DisposalAdditionsOpening	= ISNULL(DisposalAdditionsOpening	, 0 )	, 
					DisposalAdditionsPeriod		= ISNULL(DisposalAdditionsPeriod	, 0 )	, 
					AcquisitionTotal			= ISNULL(AcquisitionTotal			, 0 )	, 
					DepreciationOpening			= ISNULL(DepreciationOpening		, 0 )	, 
					DepreciationPeriod			= ISNULL(DepreciationPeriod			, 0 )	, 
					DisposalDepreciationOpening	= ISNULL(DisposalDepreciationOpening, 0 )	, 
					DisposalDepreciationPeriod	= ISNULL(DisposalDepreciationPeriod	, 0 )	, 
					DepreciationTotal			= ISNULL(DepreciationTotal			, 0 )	, 
					DisposalOpening				= ISNULL(DisposalOpening			, 0 )	, 
					DisposalPeriod				= ISNULL(DisposalPeriod				, 0 )	, 
					NetBook						= ISNULL(NetBook					, 0 )
			WHERE RptID = @ID	

		INSERT INTO FABalanceTemp
				(	CompanyID						, RptID								, 
					FAClassificationID				, FAClassificationDescriptionEn		, FAClassificationDescriptionAr		, 
					FAGroupID						, FAGroupDescriptionEn				, FAGroupDescriptionAr				, 
					FACategoryID					, FACategoryDescriptionEn			, FACategoryDescriptionAr			, 
					FAID							, FACode							, FADescriptionEn					, FADescriptionAr					,
					FAInformationDescriptionEn		, FAInformationDescriptionAr		, 
					AcquisitionDate					, AtServiceDate						, YearlyPercentage					, DepreciationYears					, 
					AcquisitionOpening				, AcquisitionPeriod					, AdditionsOpening					, AdditionsPeriod					,
					DisposalAcquisitionOpening		, DisposalAcquisitionPeriod			, DisposalAdditionsOpening			, DisposalAdditionsPeriod			, AcquisitionTotal	,
					DepreciationOpening				, DepreciationPeriod				, DisposalDepreciationOpening		, DisposalDepreciationPeriod		, DepreciationTotal	, 
					DisposalOpening					, DisposalPeriod					, NetBook							,
					FACompanyID						, OrgID								, SiteID							, StoreID							, ProjectID			, 
					EmpID							, FALocationID						, Temp								)
		SELECT		CompanyID						, @ID								, 
					NULL							, NULL								, NULL								,
					NULL							, NULL								, NULL								,
					NULL							, NULL								, NULL								,
					FAID							, NULL								, NULL								, NULL								, 
					NULL							, NULL								,
					NULL							, NULL								, NULL								, NULL								,
					SUM(AcquisitionOpening)			, SUM(AcquisitionPeriod)			, SUM(AdditionsOpening)				, SUM(AdditionsPeriod)				, 
					SUM(DisposalAcquisitionOpening)	, SUM(DisposalAcquisitionPeriod)	, SUM(DisposalAdditionsOpening)		, SUM(DisposalAdditionsPeriod)		, 0					, 
					SUM(DepreciationOpening)		, SUM(DepreciationPeriod)			, SUM(DisposalDepreciationOpening)	, SUM(DisposalDepreciationPeriod)	, 0					, 
					SUM(DisposalOpening)			, SUM(DisposalPeriod)				, 0									, 
					NULL							, NULL								, NULL								, NULL								, NULL				, 
					NULL							, NULL								, 0
			FROM FABalanceTemp
		WHERE RptID	= @ID
		  AND Temp	= 1
		GROUP BY CompanyID , FAID
					
		DELETE FABalanceTemp
			WHERE RptID	= @ID
			  AND Temp	= 1
		
		UPDATE FABT
			SET FABT.FACode							= FATab.Code						,
				FABT.FADescriptionAr				= FATab.DescriptionAr				,
				FABT.FADescriptionEn				= FATab.DescriptionEn				,
				FABT.FAGroupID						= FATab.FAGroupID					,
				FABT.FAGroupDescriptionEn			= FAGrp.DescriptionEn				,
				FABT.FAGroupDescriptionAr			= FAGrp.DescriptionAr				,
				FABT.FACategoryID					= FATab.FACategoryID				,
				FABT.FACategoryDescriptionEn		= FACat.DescriptionEn				,
				FABT.FACategoryDescriptionAr		= FACat.DescriptionAr				,
				FABT.FAClassificationID				= FATab.FAClassificationID			,
				FABT.FAClassificationDescriptionEn	= FACls.DescriptionEn				, 
				FABT.FAClassificationDescriptionAr	= FACls.DescriptionAr				, 
				FABT.AcquisitionDate				= FATab.AcquisitionDate				,
				FABT.AtServiceDate					= FATab.AtServiceDate				,
				FABT.YearlyPercentage				= FATab.YearlyPercentage			,
				FABT.DepreciationYears				= FATab.DepreciationYears			,
				FABT.FACompanyID					= FATab.FACompanyID					,
				FABT.OrgID							= FATab.OrgID						,
				FABT.SiteID							= FATab.SiteID						,
				FABT.StoreID						= FATab.StoreID						,
				FABT.ProjectID						= FATab.ProjectID					, 
				FABT.EmpID							= FATab.EmpID						,
				FABT.FALocationID					= FATab.FALocationID
			FROM FABalanceTemp FABT
					INNER JOIN FATable				FATab	ON FATab.ID = FABT.FAID
					INNER JOIN FAClassifications	FACls	ON FACls.ID = FATab.FAClassificationID
					INNER JOIN FAGroups				FAGrp	ON FAGrp.ID = FATab.FAGroupID
					LEFT  JOIN FACategories			FACat	ON FACat.ID = FATab.FACategoryID
		WHERE RptID	= @ID
	
		UPDATE FABalanceTemp
			SET FAInformationDescriptionEn	= (SELECT DescriptionEn + ' : ' + VALUE + ' ; '
													FROM FAInformations
												WHERE FAID = FABalanceTemp.FAID
												ORDER BY DescriptionEn
												FOR XML PATH(''))	,
				FAInformationDescriptionAr	= (SELECT DescriptionAr + ' : ' + VALUE + ' ; '
													FROM FAInformations
												WHERE FAID = FABalanceTemp.FAID
												ORDER BY DescriptionAr
												FOR XML PATH(''))
		WHERE RptID	= @ID
	
	END
	ELSE IF @GroupByTypeID = 'Classification'
		BEGIN

			UPDATE FABT
					SET FABT.FAClassificationID				= FATab.FAClassificationID							,
						FABT.FAClassificationDescriptionEn	= FACls.DescriptionEn								,
						FABT.FAClassificationDescriptionAr	= FACls.DescriptionAr								,
						FABT.FAGroupID						= NULL												,
						FABT.FAGroupDescriptionEn			= NULL												,
						FABT.FAGroupDescriptionAr			= NULL												,
						FABT.FACategoryID					= NULL												,
						FABT.FACategoryDescriptionEn		= NULL												,
						FABT.FACategoryDescriptionAr		= NULL												,
						FABT.AcquisitionOpening				= ISNULL(FABT.AcquisitionOpening			, 0 )	,
						FABT.AcquisitionPeriod				= ISNULL(FABT.AcquisitionPeriod				, 0 )	, 
						FABT.AdditionsOpening				= ISNULL(FABT.AdditionsOpening				, 0 )	, 
						FABT.AdditionsPeriod				= ISNULL(FABT.AdditionsPeriod				, 0 )	, 
						FABT.DisposalAcquisitionOpening		= ISNULL(FABT.DisposalAcquisitionOpening	, 0 )	, 
						FABT.DisposalAcquisitionPeriod		= ISNULL(FABT.DisposalAcquisitionPeriod		, 0 )	, 
						FABT.DisposalAdditionsOpening		= ISNULL(FABT.DisposalAdditionsOpening		, 0 )	, 
						FABT.DisposalAdditionsPeriod		= ISNULL(FABT.DisposalAdditionsPeriod		, 0 )	, 
						FABT.AcquisitionTotal				= ISNULL(FABT.AcquisitionTotal				, 0 )	, 
						FABT.DepreciationOpening			= ISNULL(FABT.DepreciationOpening			, 0 )	, 
						FABT.DepreciationPeriod				= ISNULL(FABT.DepreciationPeriod			, 0 )	, 
						FABT.DisposalDepreciationOpening	= ISNULL(FABT.DisposalDepreciationOpening	, 0 )	, 
						FABT.DisposalDepreciationPeriod		= ISNULL(FABT.DisposalDepreciationPeriod	, 0 )	, 
						FABT.DepreciationTotal				= ISNULL(FABT.DepreciationTotal				, 0 )	, 
						FABT.DisposalOpening				= ISNULL(FABT.DisposalOpening				, 0 )	, 
						FABT.DisposalPeriod					= ISNULL(FABT.DisposalPeriod				, 0 )	, 
						FABT.NetBook						= ISNULL(FABT.NetBook						, 0 )
				FROM FABalanceTemp FABT
						INNER JOIN FATable				FATab	ON FATab.ID = FABT.FAID
						INNER JOIN FAClassifications	FACls	ON FACls.ID = FATab.FAClassificationID
			WHERE RptID	= @ID
		
			INSERT INTO FABalanceTemp
					(	CompanyID						, RptID								, 
						FAClassificationID				, FAClassificationDescriptionEn		, FAClassificationDescriptionAr		, 
						FAGroupID						, FAGroupDescriptionEn				, FAGroupDescriptionAr				, 
						FACategoryID					, FACategoryDescriptionEn			, FACategoryDescriptionAr			, 
						FAID							, FACode							, FADescriptionEn					, FADescriptionAr					,
						FAInformationDescriptionEn		, FAInformationDescriptionAr		, 
						AcquisitionDate					, AtServiceDate						, YearlyPercentage					, DepreciationYears					, 
						AcquisitionOpening				, AcquisitionPeriod					, AdditionsOpening					, AdditionsPeriod					,
						DisposalAcquisitionOpening		, DisposalAcquisitionPeriod			, DisposalAdditionsOpening			, DisposalAdditionsPeriod			, AcquisitionTotal	,
						DepreciationOpening				, DepreciationPeriod				, DisposalDepreciationOpening		, DisposalDepreciationPeriod		, DepreciationTotal	, 
						DisposalOpening					, DisposalPeriod					, NetBook							,
						FACompanyID						, OrgID								, SiteID							, StoreID							, ProjectID			, 
						EmpID							, FALocationID						, Temp								)
			SELECT		CompanyID						, @ID								, 
						FAClassificationID				, FAClassificationDescriptionEn		, FAClassificationDescriptionAr		, 
						NULL							, NULL								, NULL								,
						NULL							, NULL								, NULL								,
						NULL							, NULL								, NULL								, NULL								, 
						NULL							, NULL								,
						NULL							, NULL								, NULL								, NULL								,
						SUM(AcquisitionOpening)			, SUM(AcquisitionPeriod)			, SUM(AdditionsOpening)				, SUM(AdditionsPeriod)				, 
						SUM(DisposalAcquisitionOpening)	, SUM(DisposalAcquisitionPeriod)	, SUM(DisposalAdditionsOpening)		, SUM(DisposalAdditionsPeriod)		, 0					, 
						SUM(DepreciationOpening)		, SUM(DepreciationPeriod)			, SUM(DisposalDepreciationOpening)	, SUM(DisposalDepreciationPeriod)	, 0					, 
						SUM(DisposalOpening)			, SUM(DisposalPeriod)				, 0									, 
						NULL							, NULL								, NULL								, NULL								, NULL				, 
						NULL							, NULL								, 0
				FROM FABalanceTemp
			WHERE RptID	= @ID
			  AND Temp	= 1
			GROUP BY CompanyID , FAClassificationID , FAClassificationDescriptionEn , FAClassificationDescriptionAr	

			DELETE FABalanceTemp
				WHERE RptID	= @ID
				  AND Temp	= 1
		END
		
		ELSE IF @GroupByTypeID = 'Group'
		BEGIN

			UPDATE FABT
					SET FABT.FAClassificationID				= FATab.FAClassificationID							,
						FABT.FAClassificationDescriptionEn	= FACls.DescriptionEn								,
						FABT.FAClassificationDescriptionAr	= FACls.DescriptionAr								,
						FABT.FAGroupID						= FATab.FAGroupID									,
						FABT.FAGroupDescriptionEn			= FAGrp.DescriptionEn								,
						FABT.FAGroupDescriptionAr			= FAGrp.DescriptionAr								,
						FABT.FACategoryID					= NULL												,
						FABT.FACategoryDescriptionEn		= NULL												,
						FABT.FACategoryDescriptionAr		= NULL												,
						FABT.AcquisitionOpening				= ISNULL(FABT.AcquisitionOpening			, 0 )	,
						FABT.AcquisitionPeriod				= ISNULL(FABT.AcquisitionPeriod				, 0 )	, 
						FABT.AdditionsOpening				= ISNULL(FABT.AdditionsOpening				, 0 )	, 
						FABT.AdditionsPeriod				= ISNULL(FABT.AdditionsPeriod				, 0 )	, 
						FABT.DisposalAcquisitionOpening		= ISNULL(FABT.DisposalAcquisitionOpening	, 0 )	, 
						FABT.DisposalAcquisitionPeriod		= ISNULL(FABT.DisposalAcquisitionPeriod		, 0 )	, 
						FABT.DisposalAdditionsOpening		= ISNULL(FABT.DisposalAdditionsOpening		, 0 )	, 
						FABT.DisposalAdditionsPeriod		= ISNULL(FABT.DisposalAdditionsPeriod		, 0 )	, 
						FABT.AcquisitionTotal				= ISNULL(FABT.AcquisitionTotal				, 0 )	, 
						FABT.DepreciationOpening			= ISNULL(FABT.DepreciationOpening			, 0 )	, 
						FABT.DepreciationPeriod				= ISNULL(FABT.DepreciationPeriod			, 0 )	, 
						FABT.DisposalDepreciationOpening	= ISNULL(FABT.DisposalDepreciationOpening	, 0 )	, 
						FABT.DisposalDepreciationPeriod		= ISNULL(FABT.DisposalDepreciationPeriod	, 0 )	, 
						FABT.DepreciationTotal				= ISNULL(FABT.DepreciationTotal				, 0 )	, 
						FABT.DisposalOpening				= ISNULL(FABT.DisposalOpening				, 0 )	, 
						FABT.DisposalPeriod					= ISNULL(FABT.DisposalPeriod				, 0 )	, 
						FABT.NetBook						= ISNULL(FABT.NetBook						, 0 )
				FROM FABalanceTemp FABT
						INNER JOIN FATable				FATab	ON FATab.ID = FABT.FAID
						INNER JOIN FAGroups				FAGrp	ON FAGrp.ID = FATab.FAGroupID
						INNER JOIN FAClassifications	FACls	ON FACls.ID = FATab.FAClassificationID
			WHERE RptID	= @ID
		
			INSERT INTO FABalanceTemp
					(	CompanyID						, RptID								, 
						FAClassificationID				, FAClassificationDescriptionEn		, FAClassificationDescriptionAr		, 
						FAGroupID						, FAGroupDescriptionEn				, FAGroupDescriptionAr				, 
						FACategoryID					, FACategoryDescriptionEn			, FACategoryDescriptionAr			, 
						FAID							, FACode							, FADescriptionEn					, FADescriptionAr					,
						FAInformationDescriptionEn		, FAInformationDescriptionAr		, 
						AcquisitionDate					, AtServiceDate						, YearlyPercentage					, DepreciationYears					, 
						AcquisitionOpening				, AcquisitionPeriod					, AdditionsOpening					, AdditionsPeriod					,
						DisposalAcquisitionOpening		, DisposalAcquisitionPeriod			, DisposalAdditionsOpening			, DisposalAdditionsPeriod			, AcquisitionTotal	,
						DepreciationOpening				, DepreciationPeriod				, DisposalDepreciationOpening		, DisposalDepreciationPeriod		, DepreciationTotal	, 
						DisposalOpening					, DisposalPeriod					, NetBook							,
						FACompanyID						, OrgID								, SiteID							, StoreID							, ProjectID			, 
						EmpID							, FALocationID						, Temp								)
			SELECT		CompanyID						, @ID								, 
						FAClassificationID				, FAClassificationDescriptionEn		, FAClassificationDescriptionAr		, 
						FAGroupID						, FAGroupDescriptionEn				, FAGroupDescriptionAr				, 
						NULL							, NULL								, NULL								,
						NULL							, NULL								, NULL								, NULL								, 
						NULL							, NULL								,
						NULL							, NULL								, NULL								, NULL								,
						SUM(AcquisitionOpening)			, SUM(AcquisitionPeriod)			, SUM(AdditionsOpening)				, SUM(AdditionsPeriod)				, 
						SUM(DisposalAcquisitionOpening)	, SUM(DisposalAcquisitionPeriod)	, SUM(DisposalAdditionsOpening)		, SUM(DisposalAdditionsPeriod)		, 0					, 
						SUM(DepreciationOpening)		, SUM(DepreciationPeriod)			, SUM(DisposalDepreciationOpening)	, SUM(DisposalDepreciationPeriod)	, 0					, 
						SUM(DisposalOpening)			, SUM(DisposalPeriod)				, 0									, 
						NULL							, NULL								, NULL								, NULL								, NULL				, 
						NULL							, NULL								, 0
				FROM FABalanceTemp
			WHERE RptID	= @ID
			  AND Temp	= 1
			GROUP BY	CompanyID		, FAClassificationID		, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
						FAGroupID		, FAGroupDescriptionEn		, FAGroupDescriptionAr

			DELETE FABalanceTemp
				WHERE RptID	= @ID
				  AND Temp	= 1
		END
		
		ELSE IF @GroupByTypeID = 'Category'
		BEGIN

		UPDATE FABT
				SET FABT.FAClassificationID				= FATab.FAClassificationID							,
					FABT.FAClassificationDescriptionEn	= FACls.DescriptionEn								,
					FABT.FAClassificationDescriptionAr	= FACls.DescriptionAr								,
					FABT.FAGroupID						= FATab.FAGroupID									,
					FABT.FAGroupDescriptionEn			= FAGrp.DescriptionEn								,
					FABT.FAGroupDescriptionAr			= FAGrp.DescriptionAr								,
					FABT.FACategoryID					= FATab.FACategoryID								,
					FABT.FACategoryDescriptionEn		= FACat.DescriptionEn								,
					FABT.FACategoryDescriptionAr		= FACat.DescriptionAr								,
					FABT.AcquisitionOpening				= ISNULL(FABT.AcquisitionOpening			, 0 )	,
					FABT.AcquisitionPeriod				= ISNULL(FABT.AcquisitionPeriod				, 0 )	, 
					FABT.AdditionsOpening				= ISNULL(FABT.AdditionsOpening				, 0 )	, 
					FABT.AdditionsPeriod				= ISNULL(FABT.AdditionsPeriod				, 0 )	, 
					FABT.DisposalAcquisitionOpening		= ISNULL(FABT.DisposalAcquisitionOpening	, 0 )	, 
					FABT.DisposalAcquisitionPeriod		= ISNULL(FABT.DisposalAcquisitionPeriod		, 0 )	, 
					FABT.DisposalAdditionsOpening		= ISNULL(FABT.DisposalAdditionsOpening		, 0 )	, 
					FABT.DisposalAdditionsPeriod		= ISNULL(FABT.DisposalAdditionsPeriod		, 0 )	, 
					FABT.AcquisitionTotal				= ISNULL(FABT.AcquisitionTotal				, 0 )	, 
					FABT.DepreciationOpening			= ISNULL(FABT.DepreciationOpening			, 0 )	, 
					FABT.DepreciationPeriod				= ISNULL(FABT.DepreciationPeriod			, 0 )	, 
					FABT.DisposalDepreciationOpening	= ISNULL(FABT.DisposalDepreciationOpening	, 0 )	, 
					FABT.DisposalDepreciationPeriod		= ISNULL(FABT.DisposalDepreciationPeriod	, 0 )	, 
					FABT.DepreciationTotal				= ISNULL(FABT.DepreciationTotal				, 0 )	, 
					FABT.DisposalOpening				= ISNULL(FABT.DisposalOpening				, 0 )	, 
					FABT.DisposalPeriod					= ISNULL(FABT.DisposalPeriod				, 0 )	, 
					FABT.NetBook						= ISNULL(FABT.NetBook						, 0 )
			FROM FABalanceTemp FABT
					INNER JOIN FATable				FATab	ON FATab.ID = FABT.FAID
					INNER JOIN FAGroups				FAGrp	ON FAGrp.ID = FATab.FAGroupID
					INNER JOIN FAClassifications	FACls	ON FACls.ID = FATab.FAClassificationID
					INNER JOIN FACategories			FACat	ON FACat.ID = FATab.FACategoryID
		WHERE RptID	= @ID
		
		INSERT INTO FABalanceTemp
				(	CompanyID						, RptID								, 
					FAClassificationID				, FAClassificationDescriptionEn		, FAClassificationDescriptionAr		, 
					FAGroupID						, FAGroupDescriptionEn				, FAGroupDescriptionAr				, 
					FACategoryID					, FACategoryDescriptionEn			, FACategoryDescriptionAr			, 
					FAID							, FACode							, FADescriptionEn					, FADescriptionAr					,
					FAInformationDescriptionEn		, FAInformationDescriptionAr		, 
					AcquisitionDate					, AtServiceDate						, YearlyPercentage					, DepreciationYears					, 
					AcquisitionOpening				, AcquisitionPeriod					, AdditionsOpening					, AdditionsPeriod					,
					DisposalAcquisitionOpening		, DisposalAcquisitionPeriod			, DisposalAdditionsOpening			, DisposalAdditionsPeriod			, AcquisitionTotal	,
					DepreciationOpening				, DepreciationPeriod				, DisposalDepreciationOpening		, DisposalDepreciationPeriod		, DepreciationTotal	, 
					DisposalOpening					, DisposalPeriod					, NetBook							,
					FACompanyID						, OrgID								, SiteID							, StoreID							, ProjectID			, 
					EmpID							, FALocationID						, Temp								)
		SELECT		CompanyID						, @ID								, 
					FAClassificationID				, FAClassificationDescriptionEn		, FAClassificationDescriptionAr		, 
					FAGroupID						, FAGroupDescriptionEn				, FAGroupDescriptionAr				, 
					FACategoryID					, FACategoryDescriptionEn			, FACategoryDescriptionAr			, 
					NULL							, NULL								, NULL								, NULL								, 
					NULL							, NULL								,
					NULL							, NULL								, NULL								, NULL								,
					SUM(AcquisitionOpening)			, SUM(AcquisitionPeriod)			, SUM(AdditionsOpening)				, SUM(AdditionsPeriod)				, 
					SUM(DisposalAcquisitionOpening)	, SUM(DisposalAcquisitionPeriod)	, SUM(DisposalAdditionsOpening)		, SUM(DisposalAdditionsPeriod)		, 0					, 
					SUM(DepreciationOpening)		, SUM(DepreciationPeriod)			, SUM(DisposalDepreciationOpening)	, SUM(DisposalDepreciationPeriod)	, 0					, 
					SUM(DisposalOpening)			, SUM(DisposalPeriod)				, 0									, 
					NULL							, NULL								, NULL								, NULL								, NULL				, 
					NULL							, NULL								, 0
			FROM FABalanceTemp
		WHERE RptID	= @ID
		  AND Temp	= 1
		GROUP BY	CompanyID		, FAClassificationID		, FAClassificationDescriptionEn	, FAClassificationDescriptionAr	, 
					FAGroupID		, FAGroupDescriptionEn		, FAGroupDescriptionAr			, 
					FACategoryID	, FACategoryDescriptionEn	, FACategoryDescriptionAr

		DELETE FABalanceTemp
			WHERE RptID	= @ID
			  AND Temp	= 1
	END

	UPDATE FABalanceTemp
		SET AcquisitionTotal	= ISNULL(AcquisitionOpening			, 0 )	+ ISNULL(AcquisitionPeriod			, 0 )
								+ ISNULL(AdditionsOpening			, 0 )	+ ISNULL(AdditionsPeriod			, 0 )
								- ISNULL(DisposalAcquisitionOpening	, 0 )	- ISNULL(DisposalAcquisitionPeriod	, 0 ) 
								- ISNULL(DisposalAdditionsOpening	, 0 )	- ISNULL(DisposalAdditionsPeriod	, 0 ) ,
			DepreciationTotal	= ISNULL(DepreciationOpening		, 0 )	+ ISNULL(DepreciationPeriod			, 0 )
								- ISNULL(DisposalDepreciationOpening, 0 )	- ISNULL(DisposalDepreciationPeriod	, 0 ) ,
			NetBook				= 0 
	WHERE RptID	= @ID

	UPDATE FABalanceTemp
		SET NetBook	= AcquisitionTotal - DepreciationTotal -- - DisposalOpening - DisposalPeriod
	WHERE RptID	= @ID
	
	/*
		FAInformationDescriptionEn	, FAInformationDescriptionAr, 
		AcquisitionDate				, AtServiceDate				, YearlyPercentage				, DepreciationYears				, 
		AcquisitionOpening			, AcquisitionPeriod			, AdditionsOpening				, AdditionsPeriod				,
		DisposalAcquisitionOpening	, DisposalAcquisitionPeriod	, DisposalAdditionsOpening		, DisposalAdditionsPeriod		, AcquisitionTotal			,
		DepreciationOpening			, DepreciationPeriod		, DisposalDepreciationOpening	, DisposalDepreciationPeriod	, DepreciationTotal			, 
		DisposalOpening				, DisposalPeriod			, NetBook						,
		FACompanyID					, OrgID						, SiteID						, StoreID						, ProjectID					, 
		EmpID						, FALocationID				, Temp
	*/

	--IF (@ExcludeZeroBalance = 1 AND ((@AcquisitionLastYear - @AcquisitionDisposalLastYear) <> 0 OR
	--									(@AcquisitionCurrentYear <> 0) )) OR @ExcludeZeroBalance = 0) 
	--BEGIN
	--IF	@ExcludeZeroBalance = 1 
	--BEGIN
	--	DELETE FABalanceTemp
	--		WHERE ID	= @ID
	--		  AND Temp	= 1
	--		  AND ((AcquisitionLastYear - AcquisitionDisposalLastYear) = 0 
	--				AND	(AcquisitionCurrentYear = 0))
	--END

END



-- SQL_STORED_PROCEDURE FACounting_Clear
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FACounting_Clear] 
	@MenuID INT , @ID INT	, @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@CountingID					INT
	DECLARE	@CountingToDate				DATE				DECLARE	@CountingStatusID			VARCHAR(50)
	
	DECLARE @ErrorMessage				VARCHAR(200)			
	
	SELECT	@CountingID			= ID				,
			@CountingToDate		= CountingToDate	,
			@CountingStatusID	= CountingStatusID
		FROM FACounting
	WHERE ID = @ID
	
	IF @CountingStatusID = 'Fetched'
	BEGIN
		
		DELETE FACountingTrans 
			WHERE CountingID = @CountingID

		UPDATE FACounting	
			SET	CountingStatusID	= 'Created'	
		WHERE ID = @ID

	END
	ELSE 
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Counting Journal Status should be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة قيد الجرد لابد أن تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1) 
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FACounting_Complete
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,25-2-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FACounting_Complete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@CountingID						INT						DECLARE	@ClosingDate					DATE					
	DECLARE	@CountingStatusID				VARCHAR(50)				
	
	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@CountingID			= ID				,	
			@CountingStatusID	= CountingStatusID	
		FROM FACounting
	WHERE ID = @ID
	
	IF @CountingStatusID = 'Started' 
	BEGIN

		UPDATE FACounting
			SET CountingStatusID = 'Counted'
		WHERE ID = @ID
	END

	ELSE
	BEGIN
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجرد يجب ان يكون الجرد بدأ '
		ELSE
			SET @ErrorMessage = 'Counting Status should be Started'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END




-- SQL_STORED_PROCEDURE FACounting_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FACounting_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@CountingID				INT						DECLARE	@CountingCode			VARCHAR(50)
	DECLARE	@CountingDate			DATE					DECLARE	@CountingStatusID		VARCHAR(50)
	DECLARE @CountingSeqID			INT						DECLARE	@CountingToDate			DATE

	DECLARE @TransID				INT
	DECLARE	@NetTotal				DECIMAL(18,6)

	DECLARE	@TransCount				INT						DECLARE	@ErrorMessage			VARCHAR(250)
	
	SELECT	@CountingID			= ID				,	@CountingCode		= Code				,
			@CountingToDate		= CountingToDate	,	@CountingStatusID	= CountingStatusID	,
			@CountingDate		= CountingToDate
		FROM FACounting
	WHERE ID = @ID
	
	IF @CountingStatusID = 'Created'
	BEGIN

		IF @CountingCode = '****'
		BEGIN

			SELECT @CountingSeqID = FACountingSeqID 
				FROM FAParameter
			WHERE ID = 1
			
			IF @CountingSeqID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Counting Sequence is not Defined In Inventory Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم الجرد غير معرف فى متغيرات المخزن'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@CountingSeqID			, 
													@CompanyID				, @CountingDate			, 
													@CountingCode OUTPUT	, @ErrorMessage OUTPUT	, 1 
			
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			UPDATE FACounting	
				SET Code = @CountingCode
			WHERE ID = @ID

		END

		EXECUTE FACounting_Fetch @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END
	
	ELSE IF @CountingStatusID = 'Fetched'
	BEGIN
		
		--UPDATE FACountingTrans
		--	SET TransCompanyID	= ISNULL(OrginalTransCompanyID	, TransCompanyID)	,
		--		ProductID		= ISNULL(OrginalProductID		, ProductID		)	,
		--		SiteID			= ISNULL(OrginalSiteID			, SiteID		)	,
		--		StoreID			= ISNULL(OrginalStoreID			, StoreID		)
		--WHERE CountingID = @ID
		
		--DELETE FACountingTrans
		--	WHERE CountingID			= @CountingID
		--	  AND OrginalTransCompanyID	IS NULL
		--	  AND OrginalProductID		IS NULL
		--	  AND OrginalSiteID			IS NULL
		--	  AND OrginalStoreID		IS NULL
		--	  AND TransCompanyID		IS NULL
		--	  AND ProductID				IS NULL
		--	  AND SiteID				IS NULL
		--	  AND StoreID				IS NULL

		SET @TransCount = 0

		--SELECT @TransCount = COUNT(ID)
		--	FROM FACountingTrans
		--WHERE CountingID = @CountingID
		--  AND (TransCompanyID	IS NULL
		--		OR ProductID	IS NULL
		--		OR SiteID		IS NULL
		--		OR StoreID		IS NULL)

		--IF @TransCount > 0
		--BEGIN
			
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'The Trans company, Product, site and store must be filled in'
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = 'يجب تعبئة كل من شركة الحركة، الماده، الموقع والمخزن '

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN

		--END

		--UPDATE FACountingTrans
		--	SET QtyOnHandUpToDate	= DBO.InvProduct_GetQtyUpToDate	(ProductID , SiteID , StoreID , LocationID , RackID , ShelfID , BinID , @CountingToDate , @CompanyID)	,
		--		QtyOnHand			= DBO.InvProduct_GetAvailableQty(ProductID , SiteID , StoreID , LocationID , RackID , ShelfID , BinID , @CountingToDate , @CompanyID)
		--WHERE CountingID = @ID

		--UPDATE Trans
		--	SET Trans.BarCode		= P.BarCode		,
		--		Trans.ModelNumber	= P.ModelNumber
		--FROM InvCountingTrans Trans
		--	INNER JOIN InvProducts P ON Trans.ProductID = P.ID
		--WHERE Trans.CountingID = @ID

		DECLARE FACountingTrans CURSOR FOR  
			SELECT ID
				FROM FACountingTrans 
					WHERE CountingID = @CountingID
		
		OPEN FACountingTrans
		
		FETCH NEXT FROM FACountingTrans INTO @TransID
		
		WHILE @@FETCH_STATUS = 0   
		BEGIN

			EXECUTE FACountingTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM FACountingTrans INTO @TransID

		END
		   
		CLOSE FACountingTrans
		DEALLOCATE FACountingTrans

		SET @TransCount = 0

		--SELECT @TransCount = COUNT(ID)
		--	FROM InvCountingTrans
		--WHERE CountingID			= @CountingID
		--  AND ((OrginalProductID	IS NOT NULL AND OrginalProductID	<> ProductID)
		--	OR (OrginalSiteID		IS NOT NULL AND OrginalSiteID		<> SiteID)
		--	OR (OrginalStoreID		IS NOT NULL AND OrginalStoreID		<> StoreID))
		
		--IF ISNULL(@TransCount, 0) > 0
		--BEGIN

		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'The product, site and store can not be modified for automatic transaction'
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = 'لا يمكن تعديل الماده، الموقع والمخزن للحركات الاليه'
			
		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN

		--END

		--SET @NetTotal = 0

		--SELECT @NetTotal = ISNULL(SUM(ISNULL(NetTotal, 0)) , 0)
		--	FROM InvCountingTrans
		--WHERE CountingID = @CountingID

		UPDATE FACountingTrans
			SET IndicatorID = (SELECT IndicatorImage 
									FROM SysIndicatorDetails 
								WHERE (QtyDifference >= FromValue 
								  AND QtyDifference <= ToValue) 
								  AND IndicatorID = 28
								)
		WHERE CountingID = @ID

	END

END


-- SQL_STORED_PROCEDURE FACounting_Delete
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FACounting_Delete] 
	@MenuID INT , @ID INT	, @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CountingStatusID			VARCHAR(50)	
	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@CountingStatusID	= CountingStatusID
		FROM FACounting
	WHERE ID = @ID
	
	IF @CountingStatusID = 'Created'
	BEGIN
	
		DELETE FACountingTrans 
			WHERE CountingID = @ID
				
		DELETE FACounting
			WHERE ID = @ID
	END
	ELSE 
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Counting Journal Status should be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة قيد الجرد لابد أن تكون منشأة'

		RAISERROR (@ErrorMessage,18, 1) 
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FACounting_Fetch
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FACounting_Fetch] 
	@MenuID INT , @ID INT	, @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@CountingID					INT					DECLARE	@CountingToDate				DATE
	DECLARE	@CountingStatusID			VARCHAR(50)			DECLARE	@ClosingDate				DATE

	DECLARE @FAClassifications			VARCHAR(250)		DECLARE @FAGroups					VARCHAR(250)
	DECLARE @FACategories				VARCHAR(250)		DECLARE @FAs						VARCHAR(250)
	DECLARE @Sites						VARCHAR(250)		DECLARE @Stores						VARCHAR(250)

	DECLARE @SiteID						INT					DECLARE @StoreID					INT	
	DECLARE @LocationID					INT					DECLARE @RackID						INT	
	DECLARE @ShelfID					INT					DECLARE @BinID						INT	
	
	DECLARE @FetchOnHand				BIT					DECLARE @ProductGroupID				INT
	DECLARE	@TransID					INT

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@CountingID				= ID								,
			@CountingToDate			= CONVERT(DATE , CountingToDate)	,
			@CountingStatusID		= CountingStatusID					,
			@FAClassifications		= FAClassifications					,
			@FAGroups				= FAGroups							, 
			@FACategories			= FACategories						,
			@FAs					= FAs								, 
			@Sites					= Sites								,
			@Stores					= Stores							
		FROM FACounting
	WHERE ID = @ID
	
	IF @CountingStatusID = 'Created'
	BEGIN
	
		DELETE InvCountingTrans 
			WHERE CountingID = @CountingID
		
		--### @ProductClassifications
		SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
			FROM FAClassifications
		WHERE ISNULL(@FAClassifications , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@FAClassifications , '') = ''
			SET @FAClassifications = NULL

		--### @ProductGroups
		SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
			FROM FAGroups
		WHERE ISNULL(@FAGroups , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@FAGroups , '') = ''
			SET @FAGroups = NULL

		--### @ProductCategories
		SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
			FROM FACategories
		WHERE ISNULL(@FACategories , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@FACategories , '') = ''
			SET @FACategories = NULL

		--### @Products
		SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
			FROM FATable
		WHERE ISNULL(@FAs , '')												<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@FAs , '') = ''
			SET @FAs = NULL

		--### @Sites
		SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
			FROM InvSites
		WHERE ISNULL(@Sites , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@Sites , '') = ''
			SET @Sites = NULL

		--### @Stores
		SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
			FROM InvStores
		WHERE ISNULL(@Stores , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1

		IF ISNULL(@Stores , '') = ''
			SET @Stores = NULL

		SELECT	ID									FAID				, 
				Code								FACode				, 
				Barcode								Barcode				,
				TagCode								TagCode				,	
				ModelNumber							ModelNumber			,
				DescriptionEn						DescriptionEn		, 
				DescriptionAr						DescriptionAr		, 		
				SiteID								SiteID				, 
				StoreID								StoreID				,
				CONVERT(DECIMAL(18,6),ItemsCount)	ItemsCount
				INTO #FATable
			FROM FATable
		WHERE (@FAClassifications			IS NULL
				OR FAClassificationID		IN ((SELECT #FAClassifications.FAClassificationID		FROM #FAClassifications		WHERE ID = @ID)))
		  AND (@FAGroups					IS NULL
				OR FAGroupID				IN ((SELECT #FAGroups.FAGroupID							FROM #FAGroups				WHERE ID = @ID)))
		  AND (@FACategories				IS NULL
				OR FACategoryID				IN ((SELECT #FACategories.FACategoryID					FROM #FACategories			WHERE ID = @ID)))
		  AND (@FAs							IS NULL
				OR ID						IN ((SELECT #FAs.FAID									FROM #FAs					WHERE ID = @ID)))
		  AND (@Sites						IS NULL
				OR SiteID					IN ((SELECT #Sites.SiteID								FROM #Sites					WHERE ID = @ID)))
		  AND (@Stores						IS NULL
				OR StoreID					IN ((SELECT #Stores.StoreID								FROM #Stores				WHERE ID = @ID)))
		  AND FAStatusID					IN('Depreciated','Acquired')
		GROUP BY	ID				, Code			, ModelNumber		, BarCode			,
					ModelNumber		, DescriptionEn	, DescriptionAr		, 
					SiteID			, StoreID		, TagCode			, ItemsCount	

		INSERT INTO FACountingTrans
            (	CompanyID		, CountingID		, FAID							, FACode			, 
				ModelNumber		, BarCode			, TagCode						, 
				DescriptionEn	, DescriptionAr		, QtyOnHand						, CountedQty		, 
				QtyDifference	, SiteID			, StoreID						, IndicatorID		, 
				CountedBy		, FilledBy			, ValidateCheck					, ValidateNote		,
				Note
			)
		SELECT	@CompanyID		, @ID				, FAID							, FACode			, 
				ModelNumber		, BarCode			, TagCode						, 
				DescriptionEn	, DescriptionAr		, ISNULL(ItemsCount,0)			, 1					, 
				0				, SiteID			, StoreID						, NULL				, 
				NULL			, NULL				, 0								, NULL				,
				NULL	
			FROM #FATable
		ORDER BY FAID , SiteID , StoreID 

		DROP TABLE #FATable
		
		--UPDATE InvCountingTrans
		--	SET QtyOnHandUpToDate	= DBO.InvProduct_GetQtyUpToDate	(ProductID , SiteID , StoreID , LocationID , RackID , ShelfID , BinID , @CountingToDate , TransCompanyID)	,
		--		QtyOnHand			= DBO.InvProduct_GetAvailableQty(ProductID , SiteID , StoreID , LocationID , RackID , ShelfID , BinID , @CountingToDate , TransCompanyID)
		--WHERE CountingID = @ID

		--DELETE InvCountingTrans
		--	WHERE CountingID		= @CountingID
		--	  AND QtyOnHandUpToDate	= 0

		--UPDATE InvCountingTrans
		--	SET CountedQty = QtyOnHandUpToDate
		--WHERE CountingID = @CountingID

		DECLARE FACountingTrans CURSOR FOR  
			SELECT ID
				FROM FACountingTrans 
					WHERE CountingID = @CountingID
				
		OPEN FACountingTrans   
		
		FETCH NEXT FROM FACountingTrans INTO @TransID
		
		WHILE @@FETCH_STATUS = 0   
		BEGIN
				
			EXECUTE FACountingTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID

			FETCH NEXT FROM FACountingTrans INTO @TransID

		END
		   
		CLOSE FACountingTrans
		DEALLOCATE FACountingTrans

		UPDATE FACounting	
			SET	CountingStatusID = 'Fetched'
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Counting Journal Status should be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة قيد الجرد لابد أن تكون منشأة'

		RAISERROR(@ErrorMessage,18, 1) 
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FACounting_FirstApprove
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FACounting_FirstApprove] 
	@MenuID INT , @ID INT	, @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CountingStatusID			VARCHAR(50)	
	
	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT @CountingStatusID = CountingStatusID
		FROM FACounting
	WHERE ID = @ID
	
	IF @CountingStatusID = 'Counted'
	BEGIN

		UPDATE FACounting	
			SET	CountingStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE 
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Counting Journal Status should be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة قيد الجرد لابد أن تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1) 
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FACounting_Start
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,25-2-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FACounting_Start] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE	@CountingID						INT						DECLARE	@ClosingDate					DATE					
	DECLARE	@CountingStatusID				VARCHAR(50)				
	
	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@CountingID			= ID				,	
			@CountingStatusID	= CountingStatusID	
		FROM FACounting
	WHERE ID = @ID
	
	IF @CountingStatusID = 'Fetched' 
	BEGIN

		UPDATE FACounting
			SET CountingStatusID = 'Started'
		WHERE ID = @ID
	END

	ELSE
	BEGIN
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة الجرد يجب ان تكون مسحوبة'
		ELSE
			SET @ErrorMessage = 'Counting Status should be Fetched'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END




-- SQL_STORED_PROCEDURE FACountingTrans_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FACountingTrans_Create] 
	@MenuID INT , @ID INT	, @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@CountingID						INT				DECLARE	@CountingToDate					DATE
	DECLARE @DescriptionEn					VARCHAR(250)	DECLARE @DescriptionAr					VARCHAR(250)

	DECLARE @FAID							INT				
	
	DECLARE	@ProductQty						DECIMAL(18,6)
	
	DECLARE @QtyOnHand						DECIMAL(18,6)	DECLARE @QtyOnHandUpToDate				DECIMAL(18,6)
	DECLARE @CountedQty						DECIMAL(18,6)	DECLARE @QtyDifference					DECIMAL(18,6)
		
	DECLARE @MainUOMID						INT				DECLARE @MainCurrencyID					VARCHAR(4)
		
	DECLARE @SiteID							INT				DECLARE	@OrginalSiteID					INT
	DECLARE @StoreID						INT				DECLARE	@OrginalStoreID					INT
	
	DECLARE	@ValidateCheck					BIT				DECLARE	@ValidateNote					VARCHAR(MAX)

	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@CountingID				= CountingID			,
			@FAID					= FAID					, 
			@QtyDifference			= QtyDifference			,
			@QtyOnHand				= QtyOnHand				, 
			@CountedQty				= CountedQty			, 
			@SiteID					= SiteID				, 
			@StoreID				= StoreID				
		FROM FACountingTrans
	WHERE ID = @ID

	SELECT @CountingToDate = CountingToDate
		FROM FACounting
	WHERE ID = @CountingID
	
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	SET @ValidateCheck	= 1
	SET @ValidateNote	= ''

	--IF @OrginalProductID IS NOT NULL
	--	SET @ProductID = @OrginalProductID

	--IF @OrginalSiteID IS NOT NULL
	--	SET @SiteID = @OrginalSiteID

	--IF @OrginalStoreID IS NOT NULL
	--	SET @StoreID = @OrginalStoreID

	IF ISNULL(@CountedQty , 0) < 0
		SET @CountedQty = 0
	
	SET @QtyDifference = ISNULL(@CountedQty , 0) - ISNULL(@QtyOnHand , 0)
	
	IF @QtyDifference >= 0
		SET @ProductQty = 1
	--ELSE IF @QtyDifference > 0
	--	SET @ProductQty = @QtyDifference
	ELSE IF @QtyDifference < 0
		SET @ProductQty = @QtyDifference * -1

	SET	@QtyDifference	= DBO.Currency_GetRoundedValue(@QtyDifference	, @MainCurrencyID , 4)

	UPDATE FACountingTrans
		SET FAID				= @FAID				,
			SiteID				= @SiteID			,
			StoreID				= @StoreID			,
			CountedQty			= @CountedQty		,
			QtyDifference		= @QtyDifference	,
			ValidateCheck		= @ValidateCheck	,
			ValidateNote		= @ValidateNote
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE FADepreciationRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADepreciationRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE
	
	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)

	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)

	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)
	
	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(MAX)
	
	DECLARE	@FAStatus						VARCHAR(250)		
	DECLARE @FAStatusDescriptionEn			VARCHAR(MAX)		DECLARE @FAStatusDescriptionAr			VARCHAR(MAX)

	DECLARE @Organizations					VARCHAR(250)
	DECLARE @OrganizationsDescriptionEn		VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
		
	DECLARE @Sites							VARCHAR(250)
	DECLARE @SitesDescriptionEn				VARCHAR(MAX)		DECLARE @SitesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Stores							VARCHAR(250)
	DECLARE @StoresDescriptionEn			VARCHAR(MAX)		DECLARE @StoresDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Locations						VARCHAR(250)
	DECLARE @LocationsDescriptionEn			VARCHAR(MAX)		DECLARE @LocationsDescriptionAr			VARCHAR(250)
	
	DECLARE @Projects						VARCHAR(250)
	DECLARE @ProjectsDescriptionEn			VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(250)
	
	DECLARE @Employees						VARCHAR(250)
	DECLARE @EmployeesDescriptionEn			VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr			VARCHAR(MAX)
	
	SELECT	@Companies				= Companies						, @PeriodRangeID		= PeriodRangeID				,
			@FromDate				= CONVERT( DATE , FromDate	)	, @ToDate				= CONVERT( DATE , ToDate )	,
			@FAClassifications		= FAClassifications				, @FAGroups				= FAGroups					,
			@FACategories			= FACategories					, @FAs					= FAs						, 
			@FAStatus				= FAStatus						,
			@Sites					= Sites							, @Stores				= Stores					,
			@Locations				= Locations						, 
			@Organizations			= Organizations					, @Projects				= Projects					, 
			@Employees				= Employees
		FROM FADepreciationRpt  
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 

	END

	-- Delete Temp Table
	DELETE FROM FADepreciationTemp
		WHERE RptID = @ID  
	
	--### @Companies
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

	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAClassifications , '') = ''
	BEGIN

		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN

		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
											
	END

	--### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FACategories , '') = ''
	BEGIN

		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--### FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAs , '') = ''
	BEGIN

		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
	
	END
	
	--### @FAStatus
	SELECT @ID AS ID , ID AS FAStatusID , DescriptionEn , DescriptionAr INTO #FAstatus
		FROM FAStatus
	WHERE ISNULL(@FAStatus , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAStatus , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAStatus , '') = ''
	BEGIN

		SET @FAStatus				= NULL
		SET @FAStatusDescriptionEn = 'All'
		SET @FAStatusDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAstatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAstatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	
	END
	
	--### @Organizations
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

	--### @Sites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE ISNULL(@Sites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1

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
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE ISNULL(@Stores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1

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
	
	--### @Locations
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
		FROM FALocations
	WHERE ISNULL(@Locations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Locations , '') = ''
	BEGIN

		SET @Locations				= NULL
		SET @LocationsDescriptionEn = 'All'
		SET @LocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @LocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @LocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Projects , '') = ''
	BEGIN

		SET @Projects				= NULL
		SET @ProjectsDescriptionEn	= 'All'
		SET @ProjectsDescriptionAr	= 'الكل'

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

	--### @Employees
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

	UPDATE FADepreciationRpt
		SET CompanyID						= @CompanyID						,
			FromDate						= @FromDate							,
			ToDate							= @ToDate							,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			FAStatusDescriptionEn			= @FAStatusDescriptionEn			,
			FAStatusDescriptionAr			= @FAStatusDescriptionAr			,
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		, 
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			SitesDescriptionEn				= @SitesDescriptionEn				, 
			SitesDescriptionAr				= @SitesDescriptionAr				, 
			StoresDescriptionEn				= @StoresDescriptionEn				,
			StoresDescriptionAr				= @StoresDescriptionAr				,
			LocationsDescriptionEn			= @LocationsDescriptionEn			, 
			LocationsDescriptionAr			= @LocationsDescriptionAr			, 
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			, 
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			, 
			EmployeesDescriptionEn			= @EmployeesDescriptionEn			,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr
	WHERE ID = @ID

	--##### INSERT DEPRECIATION DATA  #####
	SELECT * INTO #FATable
		FROM FATable FAT
	WHERE (@FAs					IS NULL
			OR EXISTS(SELECT FAs.FAID				FROM #FAs FAs 
															WHERE FAs.FAID					= FAT.ID						))
	  AND (@FAClassifications	IS NULL 
		OR EXISTS(SELECT FACLs.FAClassificationID	FROM #FAClassifications FACLs 
															WHERE FACLs.FAClassificationID	= FAT.FAClassificationID		))
	  AND (@FAGroups			IS NULL 
		OR EXISTS(SELECT FAGs.FAGroupID				FROM #FAGroups FAGs 
															WHERE FAGs.FAGroupID			= FAT.FAGroupID					))
	  AND (@FACategories		IS NULL 
		OR EXISTS(SELECT FACTs.FACategoryID				FROM #FACategories FACTs 
															WHERE FACTs.FACategoryID		= FAT.FACategoryID				))
	  AND (@Companies			IS NULL 
		OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID					FROM #Companies			WHERE ID = @ID	))
	  AND (@FAStatus			IS NULL 
		OR FAT.FAStatusID			IN (SELECT #FAstatus.FAStatusID					FROM #FAstatus			WHERE ID = @ID	))
	  AND (@Sites				IS NULL
		OR FAT.SiteID				IN (SELECT #Sites.SiteID						FROM #Sites				WHERE ID = @ID	))
	  AND ( @Stores				IS NULL
		OR FAT.StoreID				IN (SELECT #Stores.StoreID						FROM #Stores			WHERE ID = @ID	))
	  AND ( @Organizations		IS NULL
		OR FAT.OrgID				IN (SELECT #Organizations.OrgID					FROM #Organizations		WHERE ID = @ID	))
	  AND ( @Locations			IS NULL
		OR FAT.FALocationID			IN (SELECT #Locations.LocationID				FROM #Locations			WHERE ID = @ID	))
	  AND ( @Projects			IS NULL
		OR FAT.ProjectID			IN (SELECT #Projects.ProjectID					FROM #Projects			WHERE ID = @ID	))
	  AND ( @Employees			IS NULL
		OR FAT.EmpID				IN (SELECT #Employees.EmpID						FROM #Employees			WHERE ID = @ID	))
	
	INSERT INTO dbo.FADepreciationTemp
		(	CompanyID								, RptID									, 
			FAGroupID								, FAGroupDescriptionEn					, FAGroupDescriptionAr			, 
			FAID									, FACode								, 
			FADescriptionEn							, FADescriptionAr						, 
			FAStatusID								, FAStatusDescriptionEn					, FAStatusDescriptionAr			, 
			YearlyPercentage						, DepreciationYears						,
			DepreciationLastDate					, AccumulatedDepreciationDays			, 
			AcquisitionAmount						, AccumulatedAdditions					, AccumulatedDepreciation		, 
			AccumulatedDepreciationForAcquisition	, AccumulatedDepreciationForAdditions	, DepreciationDate				, 
			DepreciationDays						, AcquisitionDepreciationAmount			, AdditionsDepreciationAmount	, 
			DepreciationAmount						, LedgerAccountID						, OffsetLedgerAccountID			, 
			NetBookBeforePosted						, FAStatusIDBeforePosted				, NetBookAfterPosted			, 
			FAStatusIDAfterPosted					)
	SELECT	FAT.CompanyID							, @ID									, 
			FAT.FAGroupID							, FAG.DescriptionEn						, FAG.DescriptionAr				, 
			FAT.ID									, FAT.Code								, 
			FAT.DescriptionEn						, FAT.DescriptionAr						, 
			FAS.ID									, FAS.DescriptionEn						, FAS.DescriptionAr				, 
			NULL									, NULL									,
			NULL									, NULL									, 
			NULL									, NULL									, NULL							, 
			NULL									, NULL									, NULL							, 
			NULL									, NULL									, NULL							, 
			SUM(MainCurrencyCredit)					, NULL									, NULL							,
			NULL									, NULL									, NULL							,
			NULL
		FROM AccountJournals_Trans ACC
			INNER JOIN #FATable	FAT		ON	ACC.AccountID		= FAT.ID
										AND ACC.AccountTypeID	= 'FA'
			INNER JOIN FAGroups	FAG		ON FAG.ID	= FAT.FAGroupID
			INNER JOIN FAStatus	FAS		ON FAS.ID	= FAT.FAStatusID
	WHERE CONVERT(DATE , VoucherDate)	< @FromDate
		AND FAPostingProfileID			= 3
		AND FADisposal					= 0
	GROUP BY	FAT.CompanyID	, FAT.FAGroupID		, FAG.DescriptionEn	, FAG.DescriptionAr	, 
				FAT.ID			, FAT.Code			, FAT.DescriptionEn	, FAT.DescriptionAr	, 
				FAS.ID			, FAS.DescriptionEn	, FAS.DescriptionAr	

	INSERT INTO dbo.FADepreciationTemp
		(	CompanyID									, RptID										,
			FADepreciationID							, FADepreciationTransID						,
			FAGroupID									, FAGroupDescriptionEn						, FAGroupDescriptionAr				, 
			FAID										, FACode									, 
			FADescriptionEn								, FADescriptionAr							, 
			FAStatusID									, FAStatusDescriptionEn						, FAStatusDescriptionAr				, 
			YearlyPercentage							, DepreciationYears							,
			DepreciationLastDate						, AccumulatedDepreciationDays				, 
			AcquisitionAmount							, AccumulatedAdditions						, AccumulatedDepreciation			, 
			AccumulatedDepreciationForAcquisition		, AccumulatedDepreciationForAdditions		, DepreciationDate					, 
			DepreciationDays							, AcquisitionDepreciationAmount				, AdditionsDepreciationAmount		, 
			DepreciationAmount							, LedgerAccountID							, OffsetLedgerAccountID				, 
			NetBookBeforePosted							, FAStatusIDBeforePosted					,
			NetBookAfterPosted							, FAStatusIDAfterPosted						)
	SELECT
			FADT.CompanyID								, @ID										,
			FAD.ID										, FADT.ID									,
			FADT.FAGroupID								, FAG.DescriptionEn							, FAG.DescriptionAr					, 
			FADT.FAID									, FAT.Code									, 
			FAT.DescriptionEn							, FAT.DescriptionAr							, 
			FAStatusID									, FAS.DescriptionEn							, FAS.DescriptionAr					, 
			FADT.YearlyPercentage						, FADT.DepreciationYears					,
			FADT.DepreciationLastDate					, FADT.AccumulatedDepreciationDays			, 
			FADT.AcquisitionAmount						, FADT.AccumulatedAdditions					, FADT.AccumulatedDepreciation		, 
			FADT.AccumulatedDepreciationForAcquisition	, FADT.AccumulatedDepreciationForAdditions	, FADT.DepreciationDate				, 
			FADT.DepreciationDays						, FADT.AcquisitionDepreciationAmount		, FADT.AdditionsDepreciationAmount	, 
			FADT.DepreciationAmount						, FADT.LedgerAccountID						, FADT.OffsetLedgerAccountID		, 
			FADT.NetBookBeforePosted					, FADT.FAStatusIDBeforePosted				,
			FADT.NetBookAfterPosted						, FADT.FAStatusIDAfterPosted
		FROM FADepreciations FAD 
			INNER JOIN FADepreciationTrans	FADT	ON FAD.ID	= FADT.FADepreciationID
			INNER JOIN #FATable				FAT		ON FAT.ID	= FADT.FAID
			INNER JOIN FAGroups				FAG		ON FAG.ID	= FAT.FAGroupID
			INNER JOIN FAStatus				FAS		ON FAS.ID	= FAT.FAStatusID
	WHERE FAD.DepreciationStatusID					= 'Approved'
	  AND CONVERT(DATE , FAD.DepreciationDate	)	>= @FromDate
	  AND CONVERT(DATE , FAD.DepreciationDate	)	<= @ToDate
END



-- SQL_STORED_PROCEDURE FADepreciations_Calculate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_Calculate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FADepreciationID						INT					DECLARE	@FADepreciationTransID					INT				
	DECLARE	@TotalDepreciations						DECIMAL(18,6)

	DECLARE @DescriptionEn							VARCHAR(250)		DECLARE @DescriptionAr							VARCHAR(250)
	
	DECLARE @FAClassifications						VARCHAR(250)		DECLARE @FAGroups								VARCHAR(250)
	DECLARE @FACategories							VARCHAR(250)		DECLARE @FAs									VARCHAR(250)
	DECLARE	@Companies								VARCHAR(250)
	DECLARE @Organizations							VARCHAR(250)		DECLARE @Locations								VARCHAR(250)
	DECLARE @Projects								VARCHAR(250)		DECLARE @Employees								VARCHAR(250)
	DECLARE @Sites									VARCHAR(250)		DECLARE @Stores									VARCHAR(250)
	
	DECLARE	@MainCurrencyID							VARCHAR(4)
	
	DECLARE	@DepreciationStatusID					VARCHAR(50)			DECLARE @DepreciationDate_H						DATE
	
	DECLARE @DepreciationDate_T						DATE
	DECLARE @DepreciationAmount_T					DECIMAL(18,6)		DECLARE	@DepreciationDays_T						INT
	DECLARE	@AcquisitionDepreciationAmount			DECIMAL(18,6)		DECLARE	@AdditionsDepreciationAmount			DECIMAL(18,6)

	DECLARE @DepreciationDate_D						DATE
	DECLARE @DepreciationAmount_D					DECIMAL(18,6)		DECLARE	@DepreciationDays_D						INT

	DECLARE @DepreciationAmount						DECIMAL(18,6)		DECLARE	@TransDepreciationAmount				DECIMAL(18,6)
	DECLARE @LedgerAccountID						INT					DECLARE @OffsetLedgerAccountID					INT
	
	DECLARE @FAGroupID								INT					DECLARE @FAID									INT
	DECLARE	@FACode									VARCHAR(50)			
	DECLARE	@FACompanyID							INT
	DECLARE @OrgID									INT					DECLARE	@OrgCategoryID							VARCHAR(50)
	DECLARE	@EmpID									INT					DECLARE	@ProjectID								INT
	DECLARE	@SiteID									INT					DECLARE	@StoreID								INT
	DECLARE	@YearlyPercentage						DECIMAL(4,2)		DECLARE	@DepreciationYears						DECIMAL(4,2)
	DECLARE	@AccumulatedDepreciationDays			INT					DECLARE	@AcquisitionAmount						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation				DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition	DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions	DECIMAL(18,6)

	DECLARE @FADescriptionEn						VARCHAR(255)		DECLARE @FADescriptionAr						VARCHAR(255)
	DECLARE	@AccountJournalTransID					INT
	DECLARE @NetBookBeforePosted					DECIMAL(18,6)		DECLARE @FAStatusIDBeforePosted					VARCHAR(20)
	
	DECLARE @DepreciationAtEndLive					BIT					DECLARE	@MinimumValue							DECIMAL(18,6)
	DECLARE @FAID_Previous							INT

	DECLARE	@Days									INT
	DECLARE	@AtServiceDate							DATE
	DECLARE	@DepreciationLastDate					DATE

	DECLARE	@TransAmount							DECIMAL(18,6)		DECLARE	@TransDate								DATE
	DECLARE	@ManualDepreciation						BIT

	DECLARE	@TransDepreciationLastDate				DATE				DECLARE	@TranAccumulatedDepreciation			DECIMAL(18,6)
	DECLARE	@Remaining								DECIMAL(18,6)

	DECLARE	@FAPostingProfileID						INT					DECLARE	@TransCompanyID							INT

	DECLARE	@FADepreciationScheduleID				INT
	DECLARE	@FromDat								DATE				DECLARE	@ToDate									DATE
	DECLARE	@Amount									DECIMAL(18,6)

	DECLARE	@DepreciationDate						DATE
	DECLARE	@EndServiceDate							DATE				DECLARE	@EndServiceDate_Trans					DATE
	DECLARE	@ServiceDay								INT

	DECLARE @DepreciationInDay						DECIMAL(18,6)		DECLARE @DepreciationDays						INT
	
	DECLARE	@DimensionID							INT

	DECLARE @ReferenceTableName						VARCHAR(50)			DECLARE @ReferenceTableRecordID					INT
	
	DECLARE @ReferenceTableName_D					VARCHAR(50)			DECLARE @ReferenceTableRecordID_D				INT
	DECLARE @ReferenceTransTableName_D				VARCHAR(50)			DECLARE @ReferenceTransTableRecordID_D			INT
	DECLARE @ReferenceTableName_T					VARCHAR(50)			DECLARE @ReferenceTableRecordID_T				INT

	DECLARE @ValidateCheck_T						BIT					DECLARE @ValidateNote_T							VARCHAR(MAX)
	DECLARE @ValidateCheck							BIT					DECLARE @ValidateNote							VARCHAR(MAX)

	DECLARE	@TransCount								INT					DECLARE @ErrorMessage							VARCHAR(250)	
	
	SELECT	@FADepreciationID		= ID					,	
			@DepreciationStatusID	= DepreciationStatusID	, @DepreciationDate_H		= CONVERT(DATE , DepreciationDate)	,
			@DescriptionEn			= DescriptionEn			, @DescriptionAr			= DescriptionAr						, 
			@Companies				= Companies				,
			@FAClassifications		= FAClassifications		, @FAGroups					= FAGroups							,
			@FACategories			= FACategories			, @FAs						= FAs								,
			@Organizations			= Organizations			, @Locations				= Locations							, 
			@Projects				= Projects				, @Employees				= Employees							,
			@Sites					= Sites					, @Stores					= Stores							,
			@ReferenceTableName		= ReferenceTableName	, @ReferenceTableRecordID	= ReferenceTableRecordID		
		FROM FADepreciations
	WHERE ID = @ID
	
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
	IF @DepreciationStatusID = 'Created'
	BEGIN
		
		SELECT	@DepreciationAtEndLive	= ISNULL(DepreciationAtEndLive	, 1)	,
				@MinimumValue			= ISNULL(MinimumValue			, 0)
			FROM FAParameter
		WHERE ID = 1

		IF @ReferenceTableName IS NULL
		BEGIN
		
			DELETE Dimensions
				WHERE EXISTS(SELECT 1 FROM FADepreciationTransDimensionsAllocation 
								WHERE FADepreciationID			= @FADepreciationID
								  AND ID						= Dimensions.LinkedRecordID
								  AND Dimensions.LinkedTable	= 'FADepreciationTransDimensionsAllocation')

			DELETE FADepreciationTransDimensionsAllocation 
				WHERE FADepreciationID = @FADepreciationID

			DELETE FADepreciationTransDetails 
				WHERE FADepreciationID = @FADepreciationID

			DELETE FADepreciationTrans 
				WHERE FADepreciationID = @FADepreciationID

			SET @FAID_Previous = 0
		
			--1### @Companies
			SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
				FROM Sys_CompanyInfo
			WHERE ISNULL(@Companies , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@Companies , CONVERT(VARCHAR(10) , ID))	= 1
	
			IF ISNULL(@Companies , '') = ''
				SET @Companies = NULL
		
			--2### @FAClassifications
			SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
				FROM FAClassifications
			WHERE ISNULL(@FAClassifications , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1
		
			IF ISNULL(@FAClassifications , '') = ''
				SET @FAClassifications = NULL
		
			--3### @FAGroups
			SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
				FROM FAGroups
			WHERE ISNULL(@FAGroups , '')												<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
		
			IF ISNULL(@FAGroups , '') = ''
				SET @FAGroups = NULL
		
			--4### @FACategories
			SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
				FROM FACategories
			WHERE ISNULL(@FACategories , '')												<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1
		
			IF ISNULL(@FACategories , '') = ''
				SET @FACategories = NULL
		
			--5### @FAs
			SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
				FROM FATable
			WHERE ISNULL(@FAs , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1
		
			IF ISNULL(@FAs , '') = ''
				SET @FAs = NULL
		
			--7### @Organizations
			SELECT @ID AS ID , ID AS OrgID , DescriptionEn , DescriptionAr INTO #Organizations
				FROM HrOrganizations
			WHERE ISNULL(@Organizations , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@Organizations , CONVERT(VARCHAR(10) , ID))	= 1
	
			IF ISNULL(@Organizations , '') = ''
				SET @Organizations = NULL

			--8### @Location
			SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
				FROM FALocations
			WHERE ISNULL(@Locations , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1
	
			IF ISNULL(@Locations , '') = ''
				SET @Locations = NULL
		
			--9### @Projects
			SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
				FROM ProjectTable
			WHERE ISNULL(@Projects , '')												<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1
	
			IF ISNULL(@Projects , '') = ''
				SET @Projects = NULL

			--10### @Employees
			SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
				FROM HrEmpTable
			WHERE ISNULL(@Employees , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	= 1
	
			IF ISNULL(@Employees , '') = ''
				SET @Employees = NULL

			--11### @Sites
			SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
				FROM InvSites
			WHERE ISNULL(@Sites , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1
	
			IF ISNULL(@Sites , '') = ''
				SET @Sites = NULL
		
			--12### @Stores
			SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
				FROM InvStores
			WHERE ISNULL(@Stores , '')													<>''
			  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1
	
			IF ISNULL(@Stores , '') = ''
				SET @Stores = NULL
		
			DECLARE FixedAssets CURSOR FOR
				SELECT	FA.ID													, FA.FAGroupID											,
						FA.Code													, ACJT.ID												,
						FA.DescriptionEn										, FA.DescriptionAr										,
						FA.FAStatusID											,
						FA.FACompanyID											, FA.OrgID												,
						FA.EmpID												, FA.ProjectID											,
						FA.SiteID												, FA.StoreID											,
						ISNULL(FA.YearlyPercentage						, 0 )	, ISNULL(FA.DepreciationYears					, 0 )	,
						FA.DepreciationDays										, ISNULL(FA.ManualDepreciation					, 0	)	,
						ISNULL(FA.AcquisitionAmount						, 0 )	, 
						ISNULL(FA.AccumulatedAdditions					, 0 )	, ISNULL(FA.AccumulatedDepreciation				, 0	)	,
						ISNULL(FA.AccumulatedDepreciationForAcquisition	, 0 )	, ISNULL(FA.AccumulatedDepreciationForAdditions	, 0	)	,
						FA.NetBookAmount										, 
						CONVERT(DATE , FA.AtServiceDate	)						, CONVERT(DATE , ACJT.FADate	)						,
						CONVERT(DATE , (ISNULL(FA.DepreciationLastDate	, DATEADD(DAY , -1 , FA.AtServiceDate	))))					,
						ISNULL(ACJT.MainCurrencyDebit					, 0	)	, ISNULL(ACJT.FAAccumulatedDepreciation	, 0 )			,
						ACJT.FAPostingProfileID									, ACJT.TransCompanyID									,
						NULL													, NULL													,
						NULL													, NULL
					FROM FATable FA
						INNER JOIN AccountJournals_Trans ACJT	ON	FA.ID					= ACJT.AccountID
																AND	ACJT.AccountTypeID		= 'FA'
																AND	ACJT.JournalStatusID	= 'Posted'
																AND	ACJT.FAPostingProfileID	IN (1 , 2)
																AND	ACJT.FAReversed			= 0
																AND	ACJT.FADisposal			= 0
				WHERE (@FAClassifications					IS NULL
						OR FA.FAClassificationID			IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications WHERE ID = @ID))
				  AND (@FAGroups							IS NULL 
						OR FA.FAGroupID						IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
				  AND (@FACategories						IS NULL
						OR FA.FACategoryID					IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
				  AND (@FAs									IS NULL 
						OR FA.ID							IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
				  AND (@Sites								IS NULL
						OR FA.SiteID						IN (SELECT #Sites.SiteID							FROM #Sites				WHERE ID = @ID))
				  AND ( @Stores								IS NULL
						OR FA.StoreID						IN (SELECT #Stores.StoreID							FROM #Stores			WHERE ID = @ID))
				  AND ( @Organizations						IS NULL
						OR FA.OrgID							IN (SELECT #Organizations.OrgID						FROM #Organizations		WHERE ID = @ID))
				  AND ( @Locations							IS NULL
						OR FA.FALocationID					IN (SELECT #Locations.LocationID					FROM #Locations			WHERE ID = @ID))
				  AND ( @Projects							IS NULL
						OR FA.ProjectID						IN (SELECT #Projects.ProjectID						FROM #Projects			WHERE ID = @ID))
				  AND ( @Employees								IS NULL
						OR FA.EmpID							IN (SELECT #Employees.EmpID							FROM #Employees			WHERE ID = @ID))
				  AND ISNULL(FA.StopDepreciationFlag, 0)	= 0
				  AND CONVERT(DATE , (ISNULL(FA.DepreciationLastDate , DATEADD(DAY , -1 , FA.AtServiceDate)))) < @DepreciationDate_H
				  AND CONVERT(DATE , (DATEADD(DAY , -1 , ACJT.FADate))) < @DepreciationDate_H
				  AND (FA.FAStatusID = 'Acquired' OR FA.FAStatusID = 'Depreciated')
				  AND (FA.YearlyPercentage		> 0 OR FA.DepreciationYears > 0)
				  AND FA.NetBookAmount			> @MinimumValue
				  --AND FA.FACompanyID			= @CompanyID
				ORDER BY FA.FAGroupID , FA.ID , ACJT.FAPostingProfileID , ACJT.FADate

		END
		ELSE IF @ReferenceTableName IS NOT NULL
		BEGIN
			
			SELECT * INTO #FADepreciationTrans
				FROM FADepreciationTrans
			WHERE FADepreciationID = @FADepreciationID
			
			DECLARE FixedAssets CURSOR FOR
				SELECT	FA.ID													, FA.FAGroupID											,
						FA.Code													, ACJT.ID												,
						FA.DescriptionEn										, FA.DescriptionAr										,
						FA.FAStatusID											,
						FA.FACompanyID											, FA.OrgID												,
						FA.EmpID												, FA.ProjectID											,
						FA.SiteID												, FA.StoreID											,
						ISNULL(FA.YearlyPercentage						, 0 )	, ISNULL(FA.DepreciationYears					, 0 )	,
						FA.DepreciationDays										, ISNULL(FA.ManualDepreciation					, 0	)	,
						ISNULL(FA.AcquisitionAmount						, 0 )	, 
						ISNULL(FA.AccumulatedAdditions					, 0 )	, ISNULL(FA.AccumulatedDepreciation				, 0	)	,
						ISNULL(FA.AccumulatedDepreciationForAcquisition	, 0 )	, ISNULL(FA.AccumulatedDepreciationForAdditions	, 0	)	,
						FA.NetBookAmount										, 
						CONVERT(DATE , FA.AtServiceDate	)						, CONVERT(DATE , ACJT.FADate	)						,
						CONVERT(DATE , (ISNULL(FA.DepreciationLastDate	, DATEADD(DAY , -1 , FA.AtServiceDate	))))					,
						ISNULL(ACJT.MainCurrencyDebit					, 0	)	, ISNULL(ACJT.FAAccumulatedDepreciation	, 0 )			,
						ACJT.FAPostingProfileID									, ACJT.TransCompanyID									,
						FADT.ReferenceTableName									, FADT.ReferenceTableRecordID							,
						FADT.ReferenceTransTableName							, FADT.ReferenceTransTableRecordID
					FROM FATable FA 
						INNER JOIN #FADepreciationTrans		FADT	ON	FA.ID						= FADT.FAID
																	AND	FADT.FADepreciationID		= @FADepreciationID
						INNER JOIN AccountJournals_Trans	ACJT	ON	FA.ID						= ACJT.AccountID
																	AND ACJT.AccountTypeID			= 'FA'
																	AND ACJT.JournalStatusID		= 'Posted'
																	AND ACJT.FAPostingProfileID		IN (1 , 2)
																	AND ACJT.FAReversed				= 0
																	AND ACJT.FADisposal				= 0
				WHERE ISNULL(FA.StopDepreciationFlag, 0)	= 0
				  AND CONVERT(DATE , (ISNULL(FA.DepreciationLastDate , DATEADD(DAY , -1 , FA.AtServiceDate)))) < @DepreciationDate_H
				  AND CONVERT(DATE , (DATEADD(DAY , -1 , ACJT.FADate))) < @DepreciationDate_H
				  AND (FA.FAStatusID = 'Acquired' OR FA.FAStatusID = 'Depreciated')
				  AND (FA.YearlyPercentage		> 0 OR FA.DepreciationYears > 0)
				  AND FA.NetBookAmount			> @MinimumValue
				  --AND FA.FACompanyID			= @CompanyID
				ORDER BY FA.FAGroupID , FA.ID , ACJT.FAPostingProfileID , ACJT.FADate

			DELETE Dimensions
				WHERE EXISTS(SELECT 1 FROM FADepreciationTransDimensionsAllocation 
								WHERE FADepreciationID			= @FADepreciationID
								  AND ID						= Dimensions.LinkedRecordID
								  AND Dimensions.LinkedTable	= 'FADepreciationTransDimensionsAllocation')

			DELETE FADepreciationTransDimensionsAllocation 
				WHERE FADepreciationID = @FADepreciationID

			DELETE FADepreciationTransDetails 
				WHERE FADepreciationID = @FADepreciationID

			DELETE FADepreciationTrans 
				WHERE FADepreciationID = @FADepreciationID

			SET @FAID_Previous = 0

		END

		OPEN FixedAssets
		
		FETCH NEXT FROM FixedAssets INTO	@FAID									, @FAGroupID							,
											@FACode									, @AccountJournalTransID				,
											@FADescriptionEn						, @FADescriptionAr						,
											@FAStatusIDBeforePosted					,
											@FACompanyID							, @OrgID								,
											@EmpID									, @ProjectID							,
											@SiteID									, @StoreID								,
											@YearlyPercentage						, @DepreciationYears					,
											@AccumulatedDepreciationDays			, @ManualDepreciation					,
											@AcquisitionAmount						, 
											@AccumulatedAdditions					, @AccumulatedDepreciation				,
											@AccumulatedDepreciationForAcquisition	, @AccumulatedDepreciationForAdditions	,
											@NetBookBeforePosted					, 
											@AtServiceDate							, @TransDate							,
											@DepreciationLastDate					,
											@TransAmount							, @TranAccumulatedDepreciation			,
											@FAPostingProfileID						, @TransCompanyID						,
											@ReferenceTableName_D					, @ReferenceTableRecordID_D				,
											@ReferenceTransTableName_D				, @ReferenceTransTableRecordID_D	

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @DepreciationDays			= 0
			SET @ServiceDay					= 0
			
			SET @DepreciationAmount			= 0
			SET @TransDepreciationAmount	= 0
			
			SET @DepreciationDate_D			= NULL
			SET @DepreciationAmount_D		= 0
			SET @DepreciationDays_D			= 0

			SET @DepreciationDate			= @DepreciationDate_H
			
			IF @FAID <> @FAID_Previous
			BEGIN
				
				SET @ValidateCheck_T				= 1
				SET @ValidateNote_T					= ''

				SET @DepreciationDate_T				= NULL
				SET @DepreciationAmount_T			= 0
				SET @DepreciationDays_T				= 0
				SET @AcquisitionDepreciationAmount	= 0
				SET @AdditionsDepreciationAmount	= 0

				EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, 3						,
											NULL					, NULL							,
											NULL					,
											@CompanyID				, @UserID						, @LanguageID			,
											@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
			
				IF @LedgerAccountID = 0 OR @OffsetLedgerAccountID = 0
				BEGIN
					
					IF @LedgerAccountID = 0
						SET @LedgerAccountID = NULL
					
					IF @OffsetLedgerAccountID = 0
						SET @OffsetLedgerAccountID = NULL
					
					IF @LedgerAccountID IS NULL OR @OffsetLedgerAccountID IS NULL
					BEGIN
		
						IF @LanguageID = 1
							SET @ErrorMessage = 'Ledger Account or Offset Ledger Account is empty, FA Code :'	+ @FACode
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'حساب الاهلاك او حساب الاهلاك المقابل فارغ ، للاصل : '			+ @FACode
		
						SET @ValidateCheck	= 0
						SET @ValidateNote	= @ValidateNote + @ErrorMessage + CHAR(13) + CHAR(10)

					END

					SET @ValidateCheck_T	= 0
					SET @ValidateNote_T		= @ValidateNote_T + @ErrorMessage	+ CHAR(13)+ CHAR(10)

				END
				
				IF @ManualDepreciation = 0
				BEGIN

					IF @DepreciationYears > 0
					BEGIN

						SET @Days = @DepreciationYears * 365

					END
					ELSE IF @YearlyPercentage > 0
					BEGIN

						SET @DepreciationYears	= 100.00 / @YearlyPercentage
					
						SET @Days = @DepreciationYears * 365
						
					END
					ELSE
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Depreciation Percentage Is not defined for FA Code : '	+ @FACode
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'نسبة الاستهلاك غير معرفه للاصل : '						+ @FACode
				
						SET @ValidateCheck_T	= 0
						SET @ValidateNote_T		= @ValidateNote_T + @ErrorMessage	+ CHAR(13)+ CHAR(10)

					END
						
					SET @EndServiceDate = DATEADD(DAY , @Days , @AtServiceDate)
				
				END

				INSERT INTO FADepreciationTrans
					(	FADepreciationID						, FAGroupID									, FAID							,
						FACode									, DescriptionEn								, DescriptionAr					,
						DepreciationLastDate					, DepreciationDate							, DepreciationAmount			,
						DepreciationDays						, LedgerAccountID							, OffsetLedgerAccountID			,
						AcquisitionDepreciationAmount			, AdditionsDepreciationAmount				,
						YearlyPercentage						, DepreciationYears							,
						AccumulatedDepreciationDays				, AcquisitionAmount							,
						AccumulatedAdditions					, AccumulatedDepreciation					,
						AccumulatedDepreciationForAcquisition	, AccumulatedDepreciationForAdditions		,
						NetBookBeforePosted						, FAStatusIDBeforePosted					, 
						NetBookAfterPosted						, FAStatusIDAfterPosted						,
						ReferenceTableName						, ReferenceTableRecordID					,
						ReferenceTransTableName					, ReferenceTransTableRecordID				,
						ValidateCheck							, ValidateNote								, CompanyID						)
				VALUES
					(	@FADepreciationID						, @FAGroupID								, @FAID							,
						@FACode									, @FADescriptionEn							, @FADescriptionAr				,
						@DepreciationLastDate					, NULL										, 0								,
						0										, @LedgerAccountID							, @OffsetLedgerAccountID		,
						0										, 0											,
						@YearlyPercentage						, @DepreciationYears						,
						@AccumulatedDepreciationDays			, @AcquisitionAmount						,
						@AccumulatedAdditions					, @AccumulatedDepreciation					,
						@AccumulatedDepreciationForAcquisition	, @AccumulatedDepreciationForAdditions		,
						@NetBookBeforePosted					, @FAStatusIDBeforePosted					,
						NULL									, NULL										,
						@ReferenceTableName_D					, @ReferenceTableRecordID_D					,
						@ReferenceTransTableName_D				, @ReferenceTransTableRecordID_D			,
						@ValidateCheck							, @ValidateNote								, @FACompanyID					)
				
				SET @FADepreciationTransID	= SCOPE_IDENTITY()

				SET @ReferenceTableName_T		= 'FADepreciationTrans'
				SET @ReferenceTableRecordID_T	= @FADepreciationTransID
				
				IF @NetBookBeforePosted < = 0
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = ' NetBook should be Greater Than 0, FA Code:'			+ @FACode
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'القيمه الدفتريه لابد ان تكون أكبر من صفر، للاصل : '	+ @FACode
		
					SET @ValidateCheck	= 0
					SET @ValidateNote	= @ValidateNote + @ErrorMessage + CHAR(13) + CHAR(10)

				END

				-- ## ## ##	## ## ## --
				
				SET @DimensionID = NULL

				EXECUTE Dimensions_ValidateRecordByReference	@DimensionID			OUTPUT	,
																@OrgID							, @OrgCategoryID			,
																@EmpID							, @ProjectID				, 
																@FAID							, NULL						,
																@SiteID							, @StoreID					, 
																NULL							,
																NULL							, NULL						,
																NULL							, NULL						,
																NULL							, NULL						,
																NULL							, NULL						,
																100								, 0							,
																0								,
																0								, NULL						,
																0								, 0							,
																0								, 0							,
																NULL							, NULL						,
																1								,
																NULL							, 
																@ReferenceTableName_T			, @ReferenceTableRecordID_T	,
																1								, 1							,
																'FADepreciations'				, @FADepreciationID			,
																@ReferenceTableName_T			, @ReferenceTableRecordID_T	,
																@UserID							, NULL						,
																0								,
																@FACompanyID					, @UserID					,
																@LanguageID						, @ErrorMessage	OUTPUT

				-- ## ## ##	## ## ## --

			END
						
			SET @ValidateCheck	= 1
			SET @ValidateNote	= ''

			IF @FAPostingProfileID = 1
			BEGIN
			
				IF ISNULL(@TransAmount , -2) <> ISNULL(@AcquisitionAmount , -1)
				BEGIN
						
					IF @LanguageID = 1
						SET @ErrorMessage = 'Acquisition amount is not equal Transaction amount for FA Code : ' + @FACode +
												'- Acquisition amount : ' + CONVERT(VARCHAR(100) , ISNULL(@AcquisitionAmount , -2)) + ' : ' + 
												'- Transaction amount : ' + CONVERT(VARCHAR(100) , ISNULL(@TransAmount , -1))
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'قيمة الامتلاك غير مساويه لقيمة الحركه للاصل : ' + @FACode +
												'قيمة الامتلاك : ' + CONVERT(VARCHAR(100) , ISNULL(@AcquisitionAmount , -2)) + ' : ' + 
												'قيمة الحركه : ' + CONVERT(VARCHAR(100) , ISNULL(@TransAmount , -1))
				
					SET @ValidateCheck		= 0
					SET @ValidateNote		= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

					SET @ValidateCheck_T	= 0
					SET @ValidateNote_T		= @ValidateNote_T + @ErrorMessage	+ CHAR(13)+ CHAR(10)

				END

				IF ISNULL(@AccumulatedDepreciationForAcquisition , -2) <> ISNULL(@TranAccumulatedDepreciation , -1)
				BEGIN
						
					IF @LanguageID = 1
						SET @ErrorMessage = 'Accumulated Depreciation For Acquisition is not equal Transaction Accumulated Depreciation for FA Code : ' + @FACode + 
												'- Accumulated Depreciation For Acquisition : ' + CONVERT(VARCHAR(100) , ISNULL(@AccumulatedDepreciationForAcquisition , -2)) + ' : ' + 
												'- Transaction Accumulated Depreciation : ' + CONVERT(VARCHAR(100) , ISNULL(@TranAccumulatedDepreciation , -1))
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'مجمع اهلاك الامتلاك غير مساوي لمجمع اهلاك الحركه للاصل : '	 + @FACode +
												'مجمع اهلاك الامتلاك  : ' + CONVERT(VARCHAR(100) , ISNULL(@AccumulatedDepreciationForAcquisition , -2)) + ' : ' + 
												'مجمع اهلاك الحركه : ' + CONVERT(VARCHAR(100) , ISNULL(@TranAccumulatedDepreciation , -1))
				
					SET @ValidateCheck	= 0
					SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)
					
					SET @ValidateCheck_T	= 0
					SET @ValidateNote_T		= @ValidateNote_T + @ErrorMessage	+ CHAR(13)+ CHAR(10)

				END
				
				IF @EndServiceDate < @DepreciationDate_H AND @DepreciationAtEndLive = 1
					SET @DepreciationDate = @EndServiceDate
				
				SET @Remaining = @TransAmount - @TranAccumulatedDepreciation - @MinimumValue
				
				SET @TransAmount				= 0
				SET @TransDate					= NULL
				SET @TransDepreciationAmount	= 0

				IF @Remaining > 0
				BEGIN
					
					IF @ManualDepreciation = 0
					BEGIN
						
						SET @ServiceDay			= @Days
						SET @DepreciationInDay	= @AcquisitionAmount / @ServiceDay
						
						SET @DepreciationDays	= DATEDIFF(DAY , @DepreciationLastDate , @DepreciationDate)

						IF (@DepreciationDate < @EndServiceDate AND @DepreciationAtEndLive = 1)
							OR @DepreciationAtEndLive = 0						 
						BEGIN
							
							SET @DepreciationAmount = @DepreciationInDay * @DepreciationDays

							SET @DepreciationAmount	= DBO.Currency_GetRoundedValue(@DepreciationAmount , @MainCurrencyID , -1)
							
							IF @DepreciationAmount > @Remaining
							BEGIN
									
								SET @DepreciationAmount = @Remaining
								SET @DepreciationDays	= @Remaining / @DepreciationInDay

								SET @DepreciationDate	= DATEADD(DAY , @DepreciationDays , @DepreciationLastDate)

								IF @DepreciationDate > @DepreciationDate_H
									SET @DepreciationDate = @DepreciationDate_H
							END
						
						END
						
						ELSE IF @DepreciationDate = @EndServiceDate AND @DepreciationAtEndLive = 1
						BEGIN
							
							IF @DepreciationDays < 0
								SET @DepreciationDays = 0

							SET @DepreciationAmount = @Remaining
							SET @DepreciationDays	= @Remaining / @DepreciationInDay
							
							SET @DepreciationDate	= DATEADD(DAY , @DepreciationDays , @DepreciationLastDate)

							IF @DepreciationDate > @DepreciationDate_H
								SET @DepreciationDate = @DepreciationDate_H

						END
						
						ELSE
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'There is an error in the Depreciation or End Service Date for FA Code: '	+ @FACode
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'يوجد خطا في تاريخ الاهلاك او تاريخ نهاية الخدمه للاصل : '				+ @FACode
				
							SET @ValidateCheck	= 0
							SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)
							
							SET @ValidateCheck_T	= 0
							SET @ValidateNote_T		= @ValidateNote_T + @ErrorMessage	+ CHAR(13)+ CHAR(10)

						END

						SET @DepreciationDate_D		= @DepreciationDate
						SET @DepreciationAmount_D	= @DepreciationAmount
						SET @DepreciationDays_D		= @DepreciationDays

					END

					ELSE IF @ManualDepreciation = 1
					BEGIN
						
						DECLARE FADepreciationSchedule CURSOR FOR
							SELECT ID , FromDate , ToDate , Amount, DepreciationInDay , AccumulatedDepreciation
								FROM FADepreciationSchedule
									WHERE FAID					= @FAID
									  AND FromDate				<= @DepreciationDate_H
									  AND ToDate				> @DepreciationLastDate
									  AND AccountJournalTransID	= @AccountJournalTransID
							ORDER BY FromDate

						OPEN FADepreciationSchedule
		
						FETCH NEXT FROM FADepreciationSchedule INTO	@FADepreciationScheduleID	, @FromDat				, @ToDate					, 
																	@Amount						, @DepreciationInDay	, @AccumulatedDepreciation

						WHILE @@FETCH_STATUS = 0 AND @Remaining > 0
						BEGIN
					
							SET @DepreciationDate = @DepreciationDate_H

							IF @DepreciationDate_H > @ToDate
								SET @DepreciationDate = @ToDate

							IF @ToDate <= @DepreciationDate
							BEGIN
								
								SET @DepreciationDays	= DATEDIFF(DAY , @DepreciationLastDate , @DepreciationDate)

								SET @DepreciationAmount	= @Amount - @AccumulatedDepreciation
								
							END
							ELSE IF @FromDat <= @DepreciationLastDate
							BEGIN
								
								SET @DepreciationDays	= DATEDIFF(DAY , @DepreciationLastDate , @DepreciationDate)

								SET @DepreciationAmount = @DepreciationInDay * @DepreciationDays
								
							END
							ELSE IF @FromDat > @DepreciationLastDate
							BEGIN
								
								SET @DepreciationDays	= DATEDIFF(DAY , @FromDat , @DepreciationDate) + 1

								SET @DepreciationAmount = @DepreciationInDay * @DepreciationDays
								
							END
							
							SET @DepreciationAmount	= DBO.Currency_GetRoundedValue(@DepreciationAmount , @MainCurrencyID , -1)

							IF @AccumulatedDepreciation + @DepreciationAmount > @Amount
								SET @DepreciationAmount = @Amount - @AccumulatedDepreciation
							
							IF @DepreciationAmount > @Remaining
							BEGIN
									
								SET @DepreciationAmount = @Remaining
								SET @DepreciationDays	= @Remaining / @DepreciationInDay
								
								SET @DepreciationDate	= DATEADD(DAY , @DepreciationDays , @DepreciationLastDate)

							END

							SET @Remaining = @Remaining - @DepreciationAmount

							IF @Remaining < 0
								SET @Remaining = 0

							INSERT INTO FADepreciationTransDetails
								(	CompanyID						, FADepreciationID			, FADepreciationTransID	, 
									AccountJournalTransID			, FAGroupID					, FAID					,
									FACode							, DescriptionEn				, DescriptionAr			,
									AcquisitionAmount				, AtServiceDate				, 
									AdditionAmount					, AdditionDate				, 
									DepreciationLastDate			, DepreciationDate			, DepreciationDays		,
									NetBookBeforePosted				, FAStatusIDBeforePosted	,
									LedgerAccountID					, OffsetLedgerAccountID		,
									AcquisitionDepreciationAmount	, AdditionDepreciationAmount,
									ValidateCheck					, ValidateNote				)		
							VALUES
								(	@TransCompanyID					, @ID						, @FADepreciationTransID,  
									@AccountJournalTransID			, @FAGroupID				, @FAID					,
									@FACode							, @FADescriptionEn			, @FADescriptionAr		,
									@AcquisitionAmount				, @AtServiceDate			,
									@TransAmount					, @TransDate				, 
									@DepreciationLastDate			, @DepreciationDate			, @DepreciationDays		,
									@NetBookBeforePosted			, @FAStatusIDBeforePosted	,
									@LedgerAccountID				, @OffsetLedgerAccountID	,
									@DepreciationAmount				, @TransDepreciationAmount	,
									@ValidateCheck					, @ValidateNote				)
							
							SET @DepreciationDate_D		= @DepreciationDate
							SET @DepreciationAmount_D	= @DepreciationAmount_D + @DepreciationAmount
							SET @DepreciationDays_D		= @DepreciationDays_D	+ @DepreciationDays

							FETCH NEXT FROM FADepreciationSchedule INTO	@FADepreciationScheduleID	, @FromDat				, @ToDate					,
																		@Amount						, @DepreciationInDay	, @AccumulatedDepreciation

						END
		
						CLOSE FADepreciationSchedule
						DEALLOCATE FADepreciationSchedule

					END

					SET @DepreciationDate_T	= ISNULL(@DepreciationDate_T , @DepreciationDate_D)
					
					IF @DepreciationDate_T < @DepreciationDate_D
						SET @DepreciationDate_T = @DepreciationDate_D

					SET @DepreciationDays_T	= ISNULL(@DepreciationDays_T , @DepreciationDays_D)

					IF @DepreciationDays_T < @DepreciationDays_D
						SET @DepreciationDays_T = @DepreciationDays_D

					SET @DepreciationAmount_T			= @DepreciationAmount_T	+ @DepreciationAmount_D
					SET @AcquisitionDepreciationAmount	= @DepreciationAmount_D
					SET @AdditionsDepreciationAmount	= @AdditionsDepreciationAmount

				END
			
			END

			ELSE IF @FAPostingProfileID = 2
			BEGIN
				
				SET @TransDepreciationLastDate = @DepreciationLastDate

				IF DATEADD(DAY , -1 , @TransDate) > @DepreciationLastDate
					SET @TransDepreciationLastDate = DATEADD(DAY , -1 , @TransDate)

				IF @DepreciationAtEndLive = 0 OR @TransDate >= @EndServiceDate
				BEGIN
					
					SET @EndServiceDate_Trans	= DATEADD(DAY , @Days , @TransDate)

					SET @ServiceDay				= @Days
					SET @DepreciationInDay		= @TransAmount / @ServiceDay

				END
				ELSE IF @DepreciationAtEndLive = 1
				BEGIN
					
					SET @EndServiceDate_Trans	= @EndServiceDate

					SET @ServiceDay				= DATEDIFF(DAY , @TransDate	, @EndServiceDate )
					SET @DepreciationInDay		= @TransAmount / @ServiceDay

				END

				IF @EndServiceDate_Trans < @DepreciationDate_H AND @DepreciationAtEndLive = 1
					SET @DepreciationDate = @EndServiceDate_Trans
				
				SET @Remaining = @TransAmount - @TranAccumulatedDepreciation

				IF @Remaining > 0
				BEGIN
					
					IF @ManualDepreciation = 0
					BEGIN
						
						SET @DepreciationDays	= DATEDIFF(DAY , @TransDepreciationLastDate	, @DepreciationDate)

						IF (@DepreciationDate < @EndServiceDate_Trans AND @DepreciationAtEndLive = 1)
							OR @DepreciationAtEndLive = 0
						BEGIN

							SET @TransDepreciationAmount	= @DepreciationInDay * @DepreciationDays
							
							SET @TransDepreciationAmount	= DBO.Currency_GetRoundedValue(@TransDepreciationAmount , @MainCurrencyID , -1)

							IF @TransDepreciationAmount > @Remaining
							BEGIN
									
								SET @TransDepreciationAmount	= @Remaining
								SET @DepreciationDays			= @Remaining / @DepreciationInDay
								
								SET @DepreciationDate			= DATEADD(DAY , @DepreciationDays , @TransDepreciationLastDate)

								IF @DepreciationDate > @DepreciationDate_H
									SET @DepreciationDate = @DepreciationDate_H

							END

						END
						ELSE IF @DepreciationDate = @EndServiceDate_Trans AND @DepreciationAtEndLive = 1
						BEGIN
							
							SET @TransDepreciationAmount	= @Remaining
							SET @DepreciationDays			= @Remaining / @DepreciationInDay

							SET @DepreciationDate			= DATEADD(DAY , @DepreciationDays , @TransDepreciationLastDate)
							
							IF @DepreciationDate > @DepreciationDate_H
								SET @DepreciationDate = @DepreciationDate_H

						END
						
						ELSE
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'There is an error in the Depreciation or End Service Date for FA Code : '	+ @FACode
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'يوجد خطا في تاريخ الاهلاك او تاريخ نهاية الخدمه للاصل : '				+ @FACode
				
							SET @ValidateCheck	= 0
							SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)
							
							SET @ValidateCheck_T	= 0
							SET @ValidateNote_T		= @ValidateNote_T + @ErrorMessage	+ CHAR(13)+ CHAR(10)

						END
						
						SET @DepreciationDate_D		= @DepreciationDate
						SET @DepreciationAmount_D	= @TransDepreciationAmount
						SET @DepreciationDays_D		= @DepreciationDays

					END
				
					ELSE IF @ManualDepreciation = 1
					BEGIN
						
						DECLARE FADepreciationSchedule CURSOR FOR
							SELECT ID , FromDate , ToDate , Amount, DepreciationInDay , AccumulatedDepreciation
								FROM FADepreciationSchedule
									WHERE FAID					= @FAID
									  AND FromDate				<= @DepreciationDate_H
									  AND ToDate				> @DepreciationLastDate
									  AND AccountJournalTransID	= @AccountJournalTransID
							ORDER BY FromDate

						OPEN FADepreciationSchedule
		
						FETCH NEXT FROM FADepreciationSchedule INTO	@FADepreciationScheduleID	, @FromDat				, @ToDate					, 
																	@Amount						, @DepreciationInDay	, @AccumulatedDepreciation

						WHILE @@FETCH_STATUS = 0
						BEGIN
					
							SET @DepreciationDate = @DepreciationDate_H

							IF @DepreciationDate_H > @ToDate
								SET @DepreciationDate = @ToDate

							IF @ToDate <= @DepreciationDate
							BEGIN
								
								SET @DepreciationDays			= DATEDIFF(DAY , @DepreciationLastDate , @DepreciationDate)

								SET @TransDepreciationAmount	= @Amount - @AccumulatedDepreciation
								
							END
							ELSE IF @FromDat <= @DepreciationLastDate
							BEGIN
								
								SET @DepreciationDays			= DATEDIFF(DAY , @DepreciationLastDate , @DepreciationDate)

								SET @TransDepreciationAmount	= @DepreciationInDay * @DepreciationDays
								
							END
							ELSE IF @FromDat > @DepreciationLastDate
							BEGIN
								
								SET @DepreciationDays			= DATEDIFF(DAY , @FromDat , @DepreciationDate) + 1

								SET @TransDepreciationAmount	= @DepreciationInDay * @DepreciationDays
								
							END
							
							SET @TransDepreciationAmount = DBO.Currency_GetRoundedValue(@TransDepreciationAmount , @MainCurrencyID , -1)

							IF @AccumulatedDepreciation + @TransDepreciationAmount > @Amount
								SET @TransDepreciationAmount = @Amount - @AccumulatedDepreciation
							
							IF @TransDepreciationAmount > @Remaining
							BEGIN
									
								SET @TransDepreciationAmount	= @Remaining
								SET @DepreciationDays			= @Remaining / @DepreciationInDay
								
								SET @DepreciationDate			= DATEADD(DAY , @DepreciationDays , @TransDepreciationLastDate)

							END

							SET @Remaining = @Remaining - @TransDepreciationAmount

							IF @Remaining < 0
								SET @Remaining = 0

							INSERT INTO FADepreciationTransDetails
								(	CompanyID						, FADepreciationID			, FADepreciationTransID	, 
									AccountJournalTransID			, FAGroupID					, FAID					,
									FACode							, DescriptionEn				, DescriptionAr			,
									AcquisitionAmount				, AtServiceDate				, 
									AdditionAmount					, AdditionDate				, 
									DepreciationLastDate			, DepreciationDate			, DepreciationDays		,
									NetBookBeforePosted				, FAStatusIDBeforePosted	,
									LedgerAccountID					, OffsetLedgerAccountID		,
									AcquisitionDepreciationAmount	, AdditionDepreciationAmount,
									ValidateCheck					, ValidateNote				)		
							VALUES
								(	@TransCompanyID					, @ID						, @FADepreciationTransID,  
									@AccountJournalTransID			, @FAGroupID				, @FAID					,
									@FACode							, @FADescriptionEn			, @FADescriptionAr		,
									@AcquisitionAmount				, @AtServiceDate			,
									@TransAmount					, @TransDate				, 
									@DepreciationLastDate			, @DepreciationDate			, @DepreciationDays		,
									@NetBookBeforePosted			, @FAStatusIDBeforePosted	,
									@LedgerAccountID				, @OffsetLedgerAccountID	,
									@DepreciationAmount				, @TransDepreciationAmount	,
									@ValidateCheck					, @ValidateNote				)							
							
							SET @DepreciationDate_D		= @DepreciationDate
							SET @DepreciationAmount_D	= @DepreciationAmount_D + @TransDepreciationAmount
							SET @DepreciationDays_D		= @DepreciationDays_D	+ @DepreciationDays

							FETCH NEXT FROM FADepreciationSchedule INTO	@FADepreciationScheduleID	, @FromDat				, @ToDate					,
																		@Amount						, @DepreciationInDay	, @AccumulatedDepreciation

						END
		
						CLOSE FADepreciationSchedule
						DEALLOCATE FADepreciationSchedule

					END
					
					SET @DepreciationDate_T	= ISNULL(@DepreciationDate_T , @DepreciationDate_D)

					IF @DepreciationDate_T < @DepreciationDate_D
						SET @DepreciationDate_T = @DepreciationDate_D

					SET @DepreciationDays_T	= ISNULL(@DepreciationDays_T , @DepreciationDays_D)

					IF @DepreciationDays_T < @DepreciationDays_D
						SET @DepreciationDays_T = @DepreciationDays_D
					
					SET @DepreciationAmount_T			= @DepreciationAmount_T	+ @DepreciationAmount_D
					SET @AcquisitionDepreciationAmount	= @AcquisitionDepreciationAmount
					SET @AdditionsDepreciationAmount	= @AdditionsDepreciationAmount + @DepreciationAmount_D

				END

			END
			
			ELSE
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'There is an error in FA Posting Profile for FA Code : '	+ @FACode
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد خطا في ملف ترحيل الاصول للاصل : '					+ @FACode
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF (@DepreciationAmount > 0 OR @TransDepreciationAmount > 0) AND @ManualDepreciation = 0
			BEGIN
				
				INSERT INTO FADepreciationTransDetails
					(	CompanyID						, FADepreciationID			, FADepreciationTransID	, 
						AccountJournalTransID			, FAGroupID					, FAID					,
						FACode							, DescriptionEn				, DescriptionAr			,
						AcquisitionAmount				, AtServiceDate				, 
						AdditionAmount					, AdditionDate				, 
						DepreciationLastDate			, DepreciationDate			, DepreciationDays		,
						NetBookBeforePosted				, FAStatusIDBeforePosted	,
						LedgerAccountID					, OffsetLedgerAccountID		,
						AcquisitionDepreciationAmount	, AdditionDepreciationAmount,
						ValidateCheck					, ValidateNote				)		
				VALUES
					(	@TransCompanyID					, @ID						, @FADepreciationTransID,  
						@AccountJournalTransID			, @FAGroupID				, @FAID					,
						@FACode							, @FADescriptionEn			, @FADescriptionAr		,
						@AcquisitionAmount				, @AtServiceDate			,
						@TransAmount					, @TransDate				, 
						@DepreciationLastDate			, @DepreciationDate			, @DepreciationDays		,
						@NetBookBeforePosted			, @FAStatusIDBeforePosted	,
						@LedgerAccountID				, @OffsetLedgerAccountID	,
						@DepreciationAmount				, @TransDepreciationAmount	,
						@ValidateCheck					, @ValidateNote				)
			END
			
			IF @DepreciationAmount_T > @NetBookBeforePosted
			BEGIN
		
				IF @LanguageID = 1
					SET @ErrorMessage = 'Depreciation Amount Must Be Less Or Equal to Netbook, FA Code :'		+ @FACode
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة الاهلاك لابد ان تكون اقل من او تساوى القيمه الدفتريه، للاصل : '	+ @FACode
		
				SET @ValidateCheck_T	= 0
				SET @ValidateNote_T		= @ValidateNote_T + @ErrorMessage + CHAR(13) + CHAR(10)

			END
			
			UPDATE FADepreciationTrans
				SET DepreciationDate				= @DepreciationDate_T				,
					DepreciationDays				= @DepreciationDays_T				,
					DepreciationAmount				= @DepreciationAmount_T				,
					AcquisitionDepreciationAmount	= @AcquisitionDepreciationAmount	,
					AdditionsDepreciationAmount		= @AdditionsDepreciationAmount		,
					ValidateCheck					= @ValidateCheck_T					,
					ValidateNote					= @ValidateNote_T
			WHERE ID = @FADepreciationTransID
			
			SET @FAID_Previous = @FAID

			FETCH NEXT FROM FixedAssets INTO	@FAID									, @FAGroupID							,
												@FACode									, @AccountJournalTransID				,
												@FADescriptionEn						, @FADescriptionAr						,
												@FAStatusIDBeforePosted					,
												@FACompanyID							, @OrgID								,
												@EmpID									, @ProjectID							,
												@SiteID									, @StoreID								,
												@YearlyPercentage						, @DepreciationYears					,
												@AccumulatedDepreciationDays			, @ManualDepreciation					,
												@AcquisitionAmount						,
												@AccumulatedAdditions					, @AccumulatedDepreciation				,
												@AccumulatedDepreciationForAcquisition	, @AccumulatedDepreciationForAdditions	,
												@NetBookBeforePosted					,
												@AtServiceDate							, @TransDate							,
												@DepreciationLastDate					,
												@TransAmount							, @TranAccumulatedDepreciation			,
												@FAPostingProfileID						, @TransCompanyID						,
												@ReferenceTableName_D					, @ReferenceTableRecordID_D				,
												@ReferenceTransTableName_D				, @ReferenceTransTableRecordID_D

		END
		
		CLOSE FixedAssets
		DEALLOCATE FixedAssets
		
		DELETE FADepreciationTrans
			WHERE FADepreciationID = @FADepreciationID
			  AND (AcquisitionDepreciationAmount + AdditionsDepreciationAmount = 0
			   OR DepreciationAmount = 0)

		----INSERT INTO FADepreciationTrans
		----	(	FADepreciationID					, FAGroupID							, FAID							,
		----		FACode								, DescriptionEn						, DescriptionAr					,
		----		DepreciationLastDate				, DepreciationDate					, DepreciationAmount			, 
		----		DepreciationDays					, LedgerAccountID					, OffsetLedgerAccountID			,
		----		AcquisitionDepreciationAmount		, AdditionsDepreciationAmount		,
		----		NetBookBeforePosted					, FAStatusIDBeforePosted			, 
		----		NetBookAfterPosted					, FAStatusIDAfterPosted				,
		----		ValidateCheck						, ValidateNote						, CompanyID)
		----SELECT	@FADepreciationID					, FAGroupID							, FAID							,
		----		FACode								, DescriptionEn						, DescriptionAr					,
		----		MAX(DepreciationLastDate)			, MAX(DepreciationDate)				, 0								, 
		----		0									, MAX(LedgerAccountID)				, MAX(OffsetLedgerAccountID)	,
		----		SUM(AcquisitionDepreciationAmount)	, SUM(AdditionDepreciationAmount)	,
		----		MAX(NetBookBeforePosted)			, MAX(FAStatusIDBeforePosted)		,
		----		NULL								, NULL								,
		----		1									, ''								, CompanyID
		----	FROM FADepreciationTransDetails
		----WHERE FADepreciationID = @FADepreciationID
		----GROUP BY CompanyID , FAGroupID , FAID , FACode , DescriptionEn , DescriptionAr

		----SELECT FAID , AccountJournalTransID , SUM(DepreciationDays) DepreciationDays INTO #FADeprTransDet
		----	FROM FADepreciationTransDetails
		----WHERE FADepreciationID = @FADepreciationID
		----GROUP BY FAID , AccountJournalTransID

		----SELECT FAID , MAX(DepreciationDays) DepreciationDays INTO #FADeprTransDet2
		----	FROM #FADeprTransDet
		----GROUP BY FAID

		----UPDATE FADeprTrans
		----	SET FADeprTrans.DepreciationDays = FADeprTransDet.DepreciationDays
		----	FROM FADepreciationTrans FADeprTrans
		----		INNER JOIN #FADeprTransDet2 FADeprTransDet ON FADeprTransDet.FAID = FADeprTrans.FAID
		----WHERE FADeprTrans.FADepreciationID = @FADepreciationID

		/*
		INSERT INTO FADepreciationTrans
					(FADepreciationID			, FAID							, 
					FAGroupID					, DepreciationLastDate			, DepreciationDate					, 
					DepreciationAmount			, DepreciationDays				, LedgerAccountID					, OffsetLedgerAccountID , 
					DepreciationAmountCalculated, NetBookBeforePosted			, FAStatusIDBeforePosted			, 
					NetBookAfterPosted			, FAStatusIDAfterPosted			, CompanyID)
			VALUES (@FADepreciationID			, @FAID_CURSOR		 			,
					@FAGroupID_CURSOR			, @DepreciationLastDate			, @DepreciationDate					, 
					@DepreciationAmount			, @DepreciationDays				, @LedgerAccountID					, @OffsetLedgerAccountID,
					@DepreciationAmount			, @NetBookBeforePosted			, @FAStatusIDBeforePosted			, 
					NULL						, NULL							, @CompanyID)


			SELECT @FADepreciationTransID = ID
				FROM FADepreciationTrans 
			WHERE FADepreciationID	= @FADepreciationID
			  AND Seq		= @Seq
			
			SET @TransCount							= 0
			SET @DepreciationAmount_Dimensions		= 0
			SET @DepreciationAmount_DimensionsSum	= @DepreciationAmount

			SET @Percentage = 0
			SELECT @TransCount = COUNT(ID) , @Percentage = SUM(Percentage)
				FROM FATableDimensionsAllocation
			WHERE FAID = @FAID_CURSOR
			
			IF @TransCount = 0 
			BEGIN
				INSERT INTO FADepreciationTransDimensionsAllocation
					   (FADepreciationID			, FADepreciationTransID			, Seq						, 
						DescriptionEn				, DescriptionAr					, 
						FAID						, Percentage					, DepreciationAmount				,
						CompanyID)
				VALUES (@FADepreciationID			, @FADepreciationTransID		, 1									, 
						NULL						, NULL							,
						@FAID_CURSOR				, 100							, @DepreciationAmount				,
						@CompanyID)
				
				SELECT @TransDimensionsAllocationID = ID
					FROM FADepreciationTransDimensionsAllocation
				WHERE FADepreciationID		= @FADepreciationID
				  AND FADepreciationTransID	= @FADepreciationTransID
				  AND Seq			= 1
				
				SET @Source_LinkedMenuID	= NULL
				SET @Source_LinkedTable		= 'FATable'
				SET @Source_LinkedRecordID	= @FAID

				SET	@Target_LinkedMenuID	= NULL
				SET	@Target_LinkedTable		= 'FADepreciationTransDimensionsAllocation'
				SET	@Target_LinkedRecordID	= @TransDimensionsAllocationID

				EXECUTE Dimensions_CopyRecordByAll
							@DimensionID			OUTPUT	,
							@Source_LinkedMenuID	, @Source_LinkedTable	, @Source_LinkedRecordID	,
							@Target_LinkedMenuID	, @Target_LinkedTable	, @Target_LinkedRecordID	, 1	,
							@CompanyID				, @UserID				, @LanguageID
			
			END

			ELSE IF @TransCount > 0
			BEGIN
				
				IF ISNULL(@Percentage , 101) <> 100
				BEGIN
					
					IF @LanguageID = 1
					BEGIN
						SET @ErrorMessage = 'In FA Code : ' + @FACode + ' total percentage is not equal 100 in Dimensions Allocation'
					END
					ELSE IF @LanguageID = 2
					BEGIN
						SET @ErrorMessage = ' للأصل رقم : ' + @FACode + ' مجموع النسبة لا يساوي 100 في توزيع الابعاد' 
					END
					
					RAISERROR(@ErrorMessage,18, 1 )
					RETURN
				END

				SET @TransCount	= 0

				SELECT @TransCount = MAX(Seq) 
					FROM FATableDimensionsAllocation
				WHERE FAID = @FAID_CURSOR

				DECLARE FATableDimensionsAllocation CURSOR FOR
					SELECT ID , Seq , Percentage , DescriptionEn , DescriptionAr
						FROM FATableDimensionsAllocation
					WHERE FAID = @FAID_CURSOR
					ORDER BY Seq
		
				OPEN FATableDimensionsAllocation
		
				FETCH NEXT FROM FATableDimensionsAllocation INTO 
									@FATableDimensionsAllocationID , @Seq_Dimensions , @Percentage , @DescriptionEn , @DescriptionAr

				WHILE @@FETCH_STATUS = 0
				BEGIN
					
					SET @Source_LinkedMenuID	= NULL
					SET @Source_LinkedTable		= 'FATableDimensionsAllocation'
					SET @Source_LinkedRecordID	= @FATableDimensionsAllocationID

					-- ### ### Validate LedgerAccount
					-- ### ### DimensionsValidate OffsetLedgerAccount
					IF @Seq_Dimensions = @TransCount)
					BEGIN
						SET @DepreciationAmount_Dimensions = @DepreciationAmount_DimensionsSum
					END
					ELSE
					BEGIN
					
						SET @DepreciationAmount_Dimensions		= ( @Percentage * @DepreciationAmount ) / 100

						IF ABS(@DepreciationAmount_Dimensions)	< 0.001 SET @DepreciationAmount_Dimensions = 0
						SET @DepreciationAmount_Dimensions		= CAST (@DepreciationAmount_Dimensions AS NUMERIC(18,2))

						SET @DepreciationAmount_DimensionsSum	= @DepreciationAmount_DimensionsSum - @DepreciationAmount_Dimensions
					END
				
					IF ABS(@DepreciationAmount_Dimensions)		< 0.001 SET @DepreciationAmount_Dimensions = 0
					SET @DepreciationAmount_Dimensions			= CAST (@DepreciationAmount_Dimensions AS NUMERIC(18,2))
					
					SET @DepreciationAmount_Dimensions = DBO.Currency_GetRoundedValue(@DepreciationAmount_Dimensions , @MainCurrencyID , -1)

					INSERT INTO FADepreciationTransDimensionsAllocation
						   (FADepreciationID			, FADepreciationTransID			, Seq						, 
							DescriptionEn				, DescriptionAr					,
							FAID						, Percentage					, DepreciationAmount				,
							CompanyID)
					VALUES (@FADepreciationID			, @FADepreciationTransID		, @Seq_Dimensions			, 
							@DescriptionEn				, @DescriptionAr				,
							@FAID_CURSOR				, @Percentage					, @DepreciationAmount_Dimensions	,
							@CompanyID)
					 
					SELECT @TransDimensionsAllocationID = ID
						FROM FADepreciationTransDimensionsAllocation
					WHERE FADepreciationID		= @FADepreciationID
					  AND FADepreciationTransID	= @FADepreciationTransID
					  AND Seq			= @Seq_Dimensions

					SET	@Target_LinkedMenuID	= NULL
					SET	@Target_LinkedTable		= 'FADepreciationTransDimensionsAllocation'
					SET	@Target_LinkedRecordID	= @TransDimensionsAllocationID

					EXECUTE Dimensions_CopyRecordByAll
							@DimensionID	OUTPUT	,
							@Source_LinkedMenuID	, @Source_LinkedTable	, @Source_LinkedRecordID	,
							@Target_LinkedMenuID	, @Target_LinkedTable	, @Target_LinkedRecordID	, 1	,
							@CompanyID				, @UserID				, @LanguageID

					FETCH NEXT FROM FATableDimensionsAllocation INTO
										@FATableDimensionsAllocationID , @Seq_Dimensions , @Percentage , @DescriptionEn	, @DescriptionAr	
				END
				
				CLOSE FATableDimensionsAllocation
				DEALLOCATE FATableDimensionsAllocation

			END

		*/

		--UPDATE FADepreciationTrans
		--	SET DepreciationAmount = AcquisitionDepreciationAmount + AdditionsDepreciationAmount
		--WHERE FADepreciationID = @FADepreciationID

		--UPDATE FADT
		--	SET FADT.YearlyPercentage						= FAT.YearlyPercentage						,
		--		FADT.DepreciationYears						= FAT.DepreciationYears						,
		--		FADT.AccumulatedDepreciationDays			= FAT.DepreciationDays						,
		--		FADT.AcquisitionAmount						= FAT.AcquisitionAmount						,
		--		FADT.AccumulatedAdditions					= FAT.AccumulatedAdditions					,
		--		FADT.AccumulatedDepreciation				= FAT.AccumulatedDepreciation				,
		--		FADT.AccumulatedDepreciationForAcquisition	= FAT.AccumulatedDepreciationForAcquisition	,
		--		FADT.AccumulatedDepreciationForAdditions	= FAT.AccumulatedDepreciationForAdditions	
		--	FROM FADepreciationTrans FADT
		--		INNER JOIN FATable FAT ON FADT.FAID = FAT.ID
		--WHERE FADepreciationID = @FADepreciationID

		--UPDATE FADTD
		--	SET FADepreciationTransID = FADT.ID
		--	FROM FADepreciationTransDetails FADTD INNER JOIN FADepreciationTrans FADT
		--		ON FADTD.FAID				= FADT.FAID
		--		AND FADTD.FADepreciationID	= FADT.FADepreciationID
		--		AND FADTD.FADepreciationID	= @FADepreciationID
		--		AND FADT.FADepreciationID	= @FADepreciationID
		--WHERE FADTD.FADepreciationID = @FADepreciationID
		
		--UPDATE FADT
		--	SET FADT.ValidateCheck	= 0	,
		--		FADT.ValidateNote	= 'Error in details'	
		--	FROM FADepreciationTrans FADT 
		--		INNER JOIN FADepreciationTransDetails FADTD
		--			ON FADT.ID							= FADTD.FADepreciationTransID
		--			AND FADT.FADepreciationID			= @FADepreciationID
		--			AND ISNULL(FADTD.ValidateCheck , 0)	= 0

		SELECT @TotalDepreciations = SUM(DepreciationAmount)
			FROM FADepreciationTrans
		WHERE FADepreciationID = @FADepreciationID 

		SET @TotalDepreciations = ISNULL(@TotalDepreciations , 0)

		UPDATE FADepreciations
			SET DepreciationStatusID	= 'Calculated'			,
				TotalDepreciations		= @TotalDepreciations
		WHERE ID = @ID

		IF @ReferenceTableName IS NULL
		BEGIN
		
			DROP TABLE #Companies
			DROP TABLE #FAClassifications
			DROP TABLE #FAGroups
			DROP TABLE #FACategories
			DROP TABLE #FAs
			DROP TABLE #Organizations
			DROP TABLE #Locations
			DROP TABLE #Projects
			DROP TABLE #Employees
			DROP TABLE #Sites
			DROP TABLE #Stores

		END
		ELSE IF @ReferenceTableName IS NOT NULL
		BEGIN
			
			DROP TABLE #FADepreciationTrans

		END
		
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Created '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة منشأة '

		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_Clear
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @FADepreciationID		INT					DECLARE @DepreciationStatusID	VARCHAR(50)
	DECLARE	@ErrorMessage			VARCHAR(250)
		
	SELECT	@FADepreciationID		= ID					,	
			@DepreciationStatusID	= DepreciationStatusID
		FROM FADepreciations 
	WHERE ID = @ID
	
	IF @DepreciationStatusID = 'Calculated'
	BEGIN
		
		DELETE Dimensions
			WHERE LinkedTable = 'FADepreciationTransDimensionsAllocation'
			  AND EXISTS (SELECT ID FROM FADepreciationTransDimensionsAllocation
							WHERE FADepreciationID = @FADepreciationID
							  AND ID				= Dimensions.LinkedRecordID)
		
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FADepreciations'
			  AND MainReferenceTableRecordID	= @ID
		
		DELETE FADepreciationTransDimensionsAllocation 
			WHERE FADepreciationID = @FADepreciationID
		
		DELETE FADepreciationTransDetails
			WHERE FADepreciationID = @FADepreciationID

		DELETE FADepreciationTrans 
			WHERE FADepreciationID = @FADepreciationID

		UPDATE FADepreciations
			SET DepreciationStatusID	= 'Created' ,
				TotalDepreciations		= 0
		WHERE ID = @ID
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Calculated '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة -- محتسبة ' 
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_Create
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADepreciationID			INT					DECLARE	@Code						VARCHAR(50)
	DECLARE	@DepreciationDate			DATE				DECLARE	@DepreciationStatusID		VARCHAR(50)
	DECLARE	@ReferenceTableName			VARCHAR(250)

	DECLARE @FADepreciationsSeqID		INT
	
	--DECLARE	@TotalDepreciations			DECIMAL(18,6)

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@FADepreciationID		= ID					,
			@Code					= Code					,
			@DepreciationDate		= DepreciationDate		,
			@DepreciationStatusID	= DepreciationStatusID	,
			@ReferenceTableName		= ReferenceTableName
		FROM FADepreciations
	WHERE ID = @ID

	IF @DepreciationStatusID = 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN
	
			SELECT @FADepreciationsSeqID = FADepreciationsSeqID
				FROM FAParameter
			WHERE ID = 1

			IF @FADepreciationsSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Fixed Asset Depreciation Sequence is not Defined In Ledger Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم استهلاك الاصل الثابت غير معرف فى متغيرات المالية'
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@FADepreciationsSeqID	,
													@CompanyID				, @DepreciationDate		,
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1
			IF @ErrorMessage <> 'OK'
			BEGIN
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			-- Update FADepreciations
			UPDATE FADepreciations
				SET Code = @Code
			WHERE ID = @ID

		END
		
		IF @ReferenceTableName IS NULL
			EXECUTE FADepreciations_Calculate NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID

	END
	ELSE IF @DepreciationStatusID = 'Calculated'
	BEGIN
		
		SET @ID = @ID
		/*
		SELECT * 
			FROM FADepreciationTrans

			فحص ال ترانس مع ملف الاصول انه لا يوجد اختلاف
			فحص القيم الداخليه تساوي الخارجيه
			فحص ان قيمة الاهلاك ليس اكبر من قيمة المتبقي لكل من التفاصيل والاصل ككل


		*/

		--	-- ##### ####### Add By  Abubaker - Customized ##### ####### START
		--SELECT	FADepreciationID											FADepreciationID				, 
		--		FADepreciationTransID										FADepreciationTransID			, 
		--		CONVERT(DECIMAL(18,6),SUM(AcquisitionDepreciationAmount))	AcquisitionDepreciationAmount	, 
		--		CONVERT(DECIMAL(18,6),SUM(AdditionDepreciationAmount))		AdditionDepreciationAmount
		--	INTO #FADepreciationTransDetails 
		--	FROM FADepreciationTransDetails
		--WHERE FADepreciationID = @ID
		--GROUP BY FADepreciationID , FADepreciationTransID

		--UPDATE #FADepreciationTransDetails
		--	SET AcquisitionDepreciationAmount	= ISNULL(AcquisitionDepreciationAmount	, 0)	,
		--		AdditionDepreciationAmount		= ISNULL(AdditionDepreciationAmount		, 0)
		--WHERE FADepreciationID = @ID

		--UPDATE T
		--	SET T.DepreciationAmount				= D.AcquisitionDepreciationAmount + D.AdditionDepreciationAmount	,
		--		T.AcquisitionDepreciationAmount		= D.AcquisitionDepreciationAmount									,
		--		T.AdditionsDepreciationAmount		= D.AdditionDepreciationAmount
		--	FROM FADepreciationTrans T
		--			INNER JOIN #FADepreciationTransDetails D ON T.ID				= D.FADepreciationTransID 
		--													AND T.FADepreciationID	= D.FADepreciationID 
		--WHERE T.FADepreciationID = @ID

		--SET @TransCount = 0

		--SELECT @TransCount = COUNT(ID) 
		--	FROM FADepreciationTrans
		--WHERE FADepreciationID = @ID
		--  AND DepreciationAmount > NetBookBeforePosted

		--IF ISNULL(@TransCount, 0) > 0
		--BEGIN
		
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'Depreciation Amount Must Be Less Or Equal to Netbook'
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = 'قيمة الاهلاك لابد ان تكون اقل من او تساوى القيمه الدفتريه'
		
		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN

		--END

		--SET @TotalDepreciations = 0

		--SELECT @TotalDepreciations = SUM(DepreciationAmount)
		--	FROM FADepreciationTrans
		--WHERE FADepreciationID = @FADepreciationID 

		--SET @TotalDepreciations = ISNULL(@TotalDepreciations , 0)

		--UPDATE FADepreciations
		--	SET TotalDepreciations = @TotalDepreciations
		--WHERE ID = @ID

		--DROP TABLE #FADepreciationTransDetails
		---- ##### ####### Add By  Abubaker - Customized ##### ####### END

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_CreateAutomatic
-- =============================================
-- Author:		<TrioERP,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_CreateAutomatic]
			@FADepreciationID			INT		OUTPUT	,
			@FAID						INT				, @DepreciationDate				DATE					,
			@DescriptionEn				NVARCHAR(255)	, @DescriptionAr				NVARCHAR(255)			,
			@Empty1						INT				, @Empty2						INT						,
			@Empty3						INT				, @Empty4						INT						,
			@Empty5						INT				, @Empty6						INT						,
			@Empty7						INT				, @Empty8						INT						,
			@Empty9						INT				, @Empty10						INT						,
			@ReferenceTableName			VARCHAR(250)	, @ReferenceTableRecordID		INT						,
			@ReferenceTransTableName	VARCHAR(250)	, @ReferenceTransTableRecordID	INT						,
			@CompanyID					INT				, @UserID						INT						,
			@LanguageID					INT				, @ErrorMessage					VARCHAR(250)	OUTPUT	

AS
BEGIN
	
	SET @ErrorMessage = 'OK'

	IF @FAID IS NULL
	BEGIN

		SET @ErrorMessage = 'Fixed Asset is not defind'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الاصل الثابت غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @DepreciationDate IS NULL
	BEGIN
		
		SET @ErrorMessage = 'Depreciation Date is not defind'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'تاريخ الاهلاك غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @FADepreciationID IS NULL
	BEGIN
		
		SET @DescriptionEn		= 'Automatic Fixed Assets Depreciation - '	+ ISNULL(@DescriptionAr , '')
		SET @DescriptionAr		= 'اهلاك الاصول الثابته تلقائيا - '	+ ISNULL(@DescriptionAr , '')

		INSERT INTO FADepreciations
			(	CompanyID			, Code					, DepreciationDate			, DepreciationStatusID	, 
				DescriptionEn		, DescriptionAr			, 
				FAClassifications	, FAGroups				, FACategories				, FAs					, 
				Companies			, Organizations			, Employees					, Projects				, 
				Sites				, Stores				, Locations					, TotalDepreciations	,
				LedgerVoucherID		, ReferenceTableName	, ReferenceTableRecordID	, 
				CreatedUser			, CreatedDate			, PostedUser				, PostedDate			, 
				Note				)
		VALUES
			(	@CompanyID			, '****'				, @DepreciationDate			, 'Created'				,
				@DescriptionEn		, @DescriptionAr		,
				NULL				, NULL					, NULL						, NULL					,
				NULL				, NULL					, NULL						, NULL					,
				NULL				, NULL					, NULL						, 0						,
				NULL				, @ReferenceTableName	, @ReferenceTableRecordID	,
				@UserID				, GETDATE()				, NULL						, NULL					,
				NULL				)
		
		SET @FADepreciationID = SCOPE_IDENTITY()

		IF @FADepreciationID IS NULL
		BEGIN

			SET @ErrorMessage = 'Fixed Assets Depreciation is not genereate'
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لم يتم انشاء اهلاك اصول ثابتة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE FADepreciations_Create NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID

	END

	INSERT INTO FADepreciationTrans
		(	CompanyID			, FADepreciationID			, FAID						, 
			ReferenceTableName	, ReferenceTableRecordID	, ReferenceTransTableName	, ReferenceTransTableRecordID	)
	VALUES
		(	@CompanyID			, @FADepreciationID			, @FAID						,
			@ReferenceTableName	, @ReferenceTableRecordID	, @ReferenceTransTableName	, @ReferenceTransTableRecordID	)

	--INSERT INTO FADepreciationTrans
	--	(	CompanyID								, FADepreciationID						, FAGroupID					,
	--		FAID									, FACode								, DescriptionEn				, DescriptionAr					,
	--		YearlyPercentage						, DepreciationYears						, DepreciationLastDate		, AccumulatedDepreciationDays	,
	--		AcquisitionAmount						, AccumulatedAdditions					, AccumulatedDepreciation	,
	--		AccumulatedDepreciationForAcquisition	, AccumulatedDepreciationForAdditions	,
	--		DepreciationDate						, DepreciationDays						,
	--		AcquisitionDepreciationAmount			, AdditionsDepreciationAmount			, DepreciationAmount		,
	--		LedgerAccountID							, OffsetLedgerAccountID					,
	--		NetBookBeforePosted						, FAStatusIDBeforePosted				, NetBookAfterPosted		, FAStatusIDAfterPosted			,
	--		ReferenceTableName						, ReferenceTableRecordID				, ReferenceTransTableName	, ReferenceTransTableRecordID	,
	--		ValidateCheck							, ValidateNote							, Note						)
	--SELECT	@CompanyID							, @FADepreciationID						, FAGroupID					,
	--		ID										, Code									, DescriptionEn				, DescriptionAr					,
	--		YearlyPercentage						, DepreciationYears						, DepreciationLastDate		, DepreciationDays				,
	--		AcquisitionAmount						, AccumulatedAdditions					, AccumulatedDepreciation	,
	--		AccumulatedDepreciationForAcquisition	, AccumulatedDepreciationForAdditions	,
	--		NULL									, DepreciationDays						,
	--		0										, 0										, 0							,
	--		NULL									, NULL									, 
	--		NetBookAmount							, FAStatusID							, 0							, NULL							,
	--		@ReferenceTableName						, @ReferenceTableRecordID				, @ReferenceTransTableName	, @ReferenceTransTableRecordID	,
	--		1										, NULL									, Note
	--	FROM FATable
	--WHERE ID = @FAID

END



-- SQL_STORED_PROCEDURE FADepreciations_CreateVoucher
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_CreateVoucher] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADepreciationID					INT					DECLARE @FADepreciationCode					VARCHAR(50)
	DECLARE @DepreciationDate					DATE				DECLARE @DepreciationStatusID				VARCHAR(50)
	
	DECLARE	@FAGroupID							INT		
		
	DECLARE @AccumulatedDepreciationAmount_T	DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationAmount_TD	DECIMAL(18,6)

	DECLARE @JournalNameID						INT					DECLARE	@ID_Journal							INT
	DECLARE @VoucherID							VARCHAR(50)			DECLARE @VoucherDate						DATE
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE @DescriptionAr						VARCHAR(250)		
	DECLARE @Note								VARCHAR(500)
	DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT					DECLARE @CreatedDate						DATE
	DECLARE	@PostingProfileID					INT					DECLARE @ID_Journal_Trans					INT
	DECLARE @JournalStatusID					VARCHAR(50)

	DECLARE	@FADepreciationTransID				INT

	DECLARE @FAID								INT					DECLARE	@FACode								VARCHAR(50)
	DECLARE @FADescriptionEn					VARCHAR(250)		DECLARE @FADescriptionAr					VARCHAR(250)
	DECLARE @DepreciationDays					INT					DECLARE @DepreciationAmount					DECIMAL(18,6)
	DECLARE	@AcquisitionDepreciationAmount		DECIMAL(18,6)		DECLARE	@AdditionsDepreciationAmount		DECIMAL(18,6)
		
	DECLARE @LedgerAccountID_Cursor				INT					DECLARE @OffsetLedgerAccountID_Cursor		INT
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@FAStatusID							VARCHAR(50)
	DECLARE	@FACompanyID						INT
	DECLARE @OrgID								INT					DECLARE	@OrgCategoryID						VARCHAR(50)
	DECLARE	@EmpID								INT					DECLARE	@ProjectID							INT
	DECLARE	@SiteID								INT					DECLARE	@StoreID							INT

	DECLARE @ReferenceTableName					VARCHAR(50)			DECLARE @ReferenceTableRecordID				INT

	DECLARE	@DimensionID						INT

	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@FADepreciationID	= ID				, @FADepreciationCode	= Code					,
			@DepreciationDate	= DepreciationDate	, @DepreciationStatusID	= DepreciationStatusID	,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr		= DescriptionAr			,
			@VoucherID			= LedgerVoucherID
		FROM FADepreciations 
	WHERE ID = @ID
	
	IF @DepreciationStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM FADepreciationTrans
		WHERE FADepreciationID	= @FADepreciationID
		  AND ValidateCheck		= 0
		
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are unverified records'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'هناك سجلات لم يتم التحقق منها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM FADepreciationTransDetails
		WHERE FADepreciationID	= @FADepreciationID
		  AND ValidateCheck		= 0
		
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are unverified records'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'هناك سجلات لم يتم التحقق منها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0
		
		SELECT @TransCount = COUNT(FADepreciationID) 
			FROM FADepreciationTrans
		WHERE FADepreciationID = @FADepreciationID
		
		IF ISNULL(@TransCount , 0) <= 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is no lines'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لاتوجد حركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM FADepreciationTrans
		WHERE FADepreciationID		= @FADepreciationID
		  AND DepreciationAmount	<= 0
		
		IF ISNULL(@TransCount , 0) > 0
		BEGIN

			SET @ErrorMessage = 'Depreciation Amount Must Be Greater Than Zero'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة الاستهلاك لابد أن تكون أكبر من الصفر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET	@VoucherDate		= @DepreciationDate
			
		SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
		SET	@Note				= '-'
		
		SET @ReferenceDocument	= NULL
		SET @ReferenceDate		= NULL 

		SET @CreatedUser		= @UserID
		SET @CreatedDate		= GETDATE()
			
		SET @DescriptionEn = 'Depreciation Until The Date ' + CONVERT( VARCHAR(30) , @DepreciationDate) + ' : ' + ISNULL(@DescriptionEn , ' ')

		SET @DescriptionAr = 'اهلاك حتى تاريخ ' + CONVERT( VARCHAR(30) , @DepreciationDate) + ' : ' + ISNULL(@DescriptionAr , ' ')

		SET @ReferenceTableName		= 'FADepreciations'
		SET @ReferenceTableRecordID	= @FADepreciationID

		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT @JournalNameID = FADepreciationsJN
				FROM FAParameter
			WHERE ID = 1
		
			IF @JournalNameID IS NULL
			BEGIN
			
				SET @ErrorMessage = 'FA Depreciations Journal In Ledger Parameter Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'دفتر استهلاك الاصول الثابتة فارغ فى متغيرات المالية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @VoucherID = @FADepreciationCode

			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate		, @ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
													@DescriptionAr		, @DescriptionEn	, @MainCurrencyID		, 
													@ReferenceDocument	, @ReferenceDate	, @ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser		, @CreatedDate		, @CompanyID			, @UserID					,
													@LanguageID			, @Note				, @ErrorMessage OUTPUT

		END
		ELSE
		BEGIN
			
			EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
														@ReferenceTableName		, @ReferenceTableRecordID	,
														@CompanyID				, @UserID					,
														@LanguageID				, @ErrorMessage	OUTPUT

			UPDATE AccountJournals
				SET VoucherDate		= @DepreciationDate		,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END
		
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN
		
			DECLARE FADepreciationTrans CURSOR FOR
				SELECT  FADT.ID						, FADT.FAID							, 
						FADT.FACode					, FADT.DescriptionEn				, FADT.DescriptionAr				,
						FADT.DepreciationDays		, 
						FADT.DepreciationAmount		, FADT.AcquisitionDepreciationAmount, FADT.AdditionsDepreciationAmount	,
						FADT.LedgerAccountID		, FADT.OffsetLedgerAccountID		, FAT.FAStatusID					,
						FAT.FACompanyID				, FAT.OrgID							, Org.OrgCategoryID					,
						FAT.EmpID					, FAT.ProjectID						,
						FAT.SiteID					, FAT.StoreID
					FROM FADepreciationTrans	FADT
						INNER JOIN FATable FAT ON FADT.FAID = FAT.ID
						LEFT JOIN HrOrganizations Org ON FAT.OrgID = Org.ID
						WHERE FADepreciationID		= @FADepreciationID	
						  AND DepreciationAmount	> 0	
		
			OPEN FADepreciationTrans
		
			FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								, 
														@FACode					, @FADescriptionEn					, @FADescriptionAr				,
														@DepreciationDays		, 
														@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount	,
														@LedgerAccountID_Cursor , @OffsetLedgerAccountID_Cursor		, @FAStatusID					,
														@FACompanyID			, @OrgID							, @OrgCategoryID				,
														@EmpID					, @ProjectID						,
														@SiteID					, @StoreID

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				
				IF @FAStatusID NOT IN ('Acquired' , 'Depreciated')
				BEGIN

					SET @ErrorMessage = 'FA status must be Acquired or Depreciated'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الاصل يجب ان تكون مكتسبه او مهلكه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @ReferenceTableName		= 'FADepreciationTrans'
				SET @ReferenceTableRecordID	= @FADepreciationTransID
				
				-- ### ### ### CREATE JOURNAL TRANS 2 LINES ### ### ### -- START
				
				SET @DescriptionEn = 'Depreciation : ' + @FACode + ' For : ' +
										+ CONVERT(VARCHAR(10) , @DepreciationDays) + ' Days Until The Date : ' 
										+ CONVERT(VARCHAR(30) , @DepreciationDate)
											
				SET @DescriptionAr = 'اهلاك : ' + @FACode + ' لعدد : ' +
										+ CONVERT(VARCHAR(10) , @DepreciationDays) + ' ايام حتى تاريخ : ' 
										+ CONVERT(VARCHAR(30) , @DepreciationDate)
				
				SET @PostingProfileID = 3

				IF @AcquisitionDepreciationAmount > 0
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal					, @VoucherID		, 
																'Ledger'				, @LedgerAccountID_Cursor		, 
																0						, @AcquisitionDepreciationAmount,
																0						, 0								, @MainCurrencyID	, NULL			,
																@PostingProfileID		, NULL							, NULL				,
																@DescriptionAr			, @DescriptionEn				, 
																NULL					, NULL							, NULL				, 
																@ReferenceTableName		, @ReferenceTableRecordID		, ''				,
																NULL					, @FACompanyID					, @UserID			, @LanguageID	, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal					, @VoucherID				, 
																'Ledger'							, @OffsetLedgerAccountID_Cursor	, 
																@AcquisitionDepreciationAmount		, 0								,
																0									, 0								, @MainCurrencyID			, NULL			,
																NULL								, NULL							, NULL						, 
																@DescriptionAr						, @DescriptionEn				, NULL						, NULL			,
																NULL								, @ReferenceTableName			, @ReferenceTableRecordID	, ''			,
																NULL								, @FACompanyID					, @UserID					, @LanguageID	, 
																@ID_Journal_Trans			OUTPUT	, @ErrorMessage					OUTPUT	,
																@LedgerAccountID_OUT		OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
				END
						
				IF @AdditionsDepreciationAmount > 0
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal							, @VoucherID					, 
																'Ledger'							, @LedgerAccountID_Cursor				, 
																0									, @AdditionsDepreciationAmount			,
																0									, 0										, @MainCurrencyID				, NULL				,
																@PostingProfileID					, NULL									, NULL							,
																@DescriptionAr						, @DescriptionEn						, 
																NULL								, NULL									, NULL							, 
																@ReferenceTableName					, @ReferenceTableRecordID				, ''							,
																NULL								, @FACompanyID							, @UserID						, @LanguageID		, 
																@ID_Journal_Trans			OUTPUT	, @ErrorMessage					OUTPUT	, 
																@LedgerAccountID_OUT		OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					EXECUTE AccountJournalTrans_CreateAutomatic	0							, @ID_Journal					, @VoucherID		, 
																'Ledger'					, @OffsetLedgerAccountID_Cursor	,
																@AdditionsDepreciationAmount, 0								,
																0							, 0								, @MainCurrencyID	, NULL			,
																NULL						, NULL							, NULL				, 
																@DescriptionAr				, @DescriptionEn				,
																NULL						, NULL							, NULL				,
																@ReferenceTableName			, @ReferenceTableRecordID		, ''				,
																NULL						, @FACompanyID					, @UserID			, @LanguageID	, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	,
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
						
				END
				
				FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								, 
															@FACode					, @FADescriptionEn					, @FADescriptionAr				,
															@DepreciationDays		, 
															@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount	,
															@LedgerAccountID_Cursor , @OffsetLedgerAccountID_Cursor		, @FAStatusID					,
															@FACompanyID			, @OrgID							, @OrgCategoryID				,
															@EmpID					, @ProjectID						,
															@SiteID					, @StoreID

			END

			CLOSE FADepreciationTrans
			DEALLOCATE FADepreciationTrans
			 
		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END

		EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		UPDATE FADepreciations
			SET LedgerVoucherID	= @VoucherID
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_Delete
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADepreciations_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID

END


-- SQL_STORED_PROCEDURE FADepreciations_FinalApprove
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADepreciationID					INT					DECLARE @FADepreciationCode					VARCHAR(50)
	DECLARE @DepreciationDate					DATE				DECLARE @DepreciationStatusID				VARCHAR(50)
	
	DECLARE	@FAGroupID							INT		
		
	DECLARE @AccumulatedDepreciationAmount_T	DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationAmount_TD	DECIMAL(18,6)

	DECLARE @JournalNameID						INT					DECLARE	@ID_Journal							INT
	DECLARE @VoucherID							VARCHAR(50)			DECLARE @VoucherDate						DATE
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE @DescriptionAr						VARCHAR(250)		
	DECLARE @Note								VARCHAR(500)
	DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT					DECLARE @CreatedDate						DATE
	DECLARE	@PostingProfileID					INT					DECLARE @ID_Journal_Trans					INT
		
	DECLARE	@FADepreciationTransID				INT

	DECLARE @FAID								INT					DECLARE	@FACode								VARCHAR(50)
	DECLARE @FADescriptionEn					VARCHAR(250)		DECLARE @FADescriptionAr					VARCHAR(250)
	DECLARE @DepreciationDays					INT					DECLARE @DepreciationAmount					DECIMAL(18,6)
	DECLARE	@AcquisitionDepreciationAmount		DECIMAL(18,6)		DECLARE	@AdditionsDepreciationAmount		DECIMAL(18,6)
		
	DECLARE @LedgerAccountID_Cursor				INT					DECLARE @OffsetLedgerAccountID_Cursor		INT
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@FAStatusID							VARCHAR(50)
	DECLARE	@FACompanyID						INT
	DECLARE @OrgID								INT					DECLARE	@OrgCategoryID						VARCHAR(50)
	DECLARE	@EmpID								INT					DECLARE	@ProjectID							INT
	DECLARE	@SiteID								INT					DECLARE	@StoreID							INT

	DECLARE @ReferenceTableName					VARCHAR(50)			DECLARE @ReferenceTableRecordID				INT

	DECLARE	@DimensionID						INT

	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@FADepreciationID	= ID				, @FADepreciationCode	= Code					,
			@DepreciationDate	= DepreciationDate	, @DepreciationStatusID	= DepreciationStatusID	,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr		= DescriptionAr			,
			@VoucherID			= LedgerVoucherID
		FROM FADepreciations 
	WHERE ID = @ID
	
	IF @DepreciationStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM FADepreciationTrans
		WHERE FADepreciationID	= @FADepreciationID
		  AND ValidateCheck		= 0
		
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are unverified records'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'هناك سجلات لم يتم التحقق منها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM FADepreciationTransDetails
		WHERE FADepreciationID	= @FADepreciationID
		  AND ValidateCheck		= 0
		
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are unverified records'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'هناك سجلات لم يتم التحقق منها'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0
		
		SELECT @TransCount = COUNT(FADepreciationID) 
			FROM FADepreciationTrans
		WHERE FADepreciationID = @FADepreciationID
		
		IF ISNULL(@TransCount , 0) <= 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is no lines'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'لاتوجد حركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM FADepreciationTrans
		WHERE FADepreciationID		= @FADepreciationID
		  AND DepreciationAmount	<= 0
		
		IF ISNULL(@TransCount , 0) > 0
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Depreciation Amount Must Be Greater Than Zero'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة الاستهلاك لابد أن تكون أكبر من الصفر'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--SELECT	@AccumulatedDepreciationAmount_T  = ISNULL(SUM(DepreciationAmount	),	0)
		--	FROM FADepreciationTrans
		--WHERE FADepreciationID	= @FADepreciationID 
		
		--SELECT	@AccumulatedDepreciationAmount_TD  = ISNULL(SUM(DepreciationAmount	),	0)
		--	FROM FADepreciationTransDimensionsAllocation
		--WHERE FADepreciationID	= @FADepreciationID 

		--IF ABS(@AccumulatedDepreciationAmount_T)		< 0.001 SET @AccumulatedDepreciationAmount_T = 0
		--SET @AccumulatedDepreciationAmount_T			= CAST (@AccumulatedDepreciationAmount_T AS NUMERIC(18,4))
		
		--IF ABS(@AccumulatedDepreciationAmount_TD)		< 0.001 SET @AccumulatedDepreciationAmount_TD = 0
		--SET @AccumulatedDepreciationAmount_TD			= CAST (@AccumulatedDepreciationAmount_TD AS NUMERIC(18,4))
			
		--IFCAST (@AccumulatedDepreciationAmount_T AS NUMERIC(18,4))  <> CAST (@AccumulatedDepreciationAmount_TD AS NUMERIC(18,4)))
		--BEGIN
		--	IF @LanguageID = 1
		--		SET @ErrorMessage = 'Total Depreciation Amount In Depreciation Trans Must Be Equal To Total Depreciation Amount In Depreciation Dimensions' 
		--	ELSE IF @LanguageID = 2
		--		SET @ErrorMessage = ' مجموع قيمة الاستهلاك فى حركات الاستهلاك لابد ان تساوى إجمالى قيمة الاستهلاك فى أبعاد الاستهلاك' 

		--	RAISERROR(@ErrorMessage , 18 , 1)
		--	RETURN
		--END

		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET	@VoucherDate		= @DepreciationDate
			
		SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
		SET	@Note				= '-'
		
		SET @ReferenceDocument	= NULL
		SET @ReferenceDate		= NULL 

		SET @CreatedUser		= @UserID
		SET @CreatedDate		= GETDATE()

		SET @DescriptionEn = 'Depreciation Until The Date ' + CONVERT( VARCHAR(30) , @DepreciationDate) + ' : ' + ISNULL(@DescriptionEn , ' ')

		SET @DescriptionAr = 'اهلاك حتى تاريخ ' + CONVERT( VARCHAR(30) , @DepreciationDate) + ' : ' + ISNULL(@DescriptionAr , ' ')

		SET @ReferenceTableName		= 'FADepreciations'
		SET @ReferenceTableRecordID	= @FADepreciationID

		IF @ID_Journal IS NULL
		BEGIN

			SELECT @JournalNameID = FADepreciationsJN
				FROM FAParameter
			WHERE ID = 1
		
			IF @JournalNameID IS NULL
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = 'FA Depreciations Journal In Ledger Parameter Is Empty'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'دفتر استهلاك الاصول الثابتة فارغ فى متغيرات المالية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @VoucherID			= @FADepreciationCode

			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate		, @ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
													@DescriptionAr		, @DescriptionEn	, @MainCurrencyID		, 
													@ReferenceDocument	, @ReferenceDate	, @ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser		, @CreatedDate		, @CompanyID			, @UserID					,
													@LanguageID			, @Note				, @ErrorMessage OUTPUT

		END
		ELSE
		BEGIN

			EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
														@ReferenceTableName		, @ReferenceTableRecordID	,
														@CompanyID				, @UserID					,
														@LanguageID				, @ErrorMessage	OUTPUT

			UPDATE AccountJournals
				SET VoucherDate		= @DepreciationDate		,
					DescriptionEn	= @DescriptionEn		,
					DescriptionAr	= @DescriptionAr		,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END

		-- ### ### ### CREATE JOURNAL ### ### ### --END
		
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN
		
			DECLARE FADepreciationTrans CURSOR FOR
				SELECT  FADT.ID						, FADT.FAID							, 
						FADT.FACode					, FADT.DescriptionEn				, FADT.DescriptionAr				,
						FADT.DepreciationDays		, 
						FADT.DepreciationAmount		, FADT.AcquisitionDepreciationAmount, FADT.AdditionsDepreciationAmount	,
						FADT.LedgerAccountID		, FADT.OffsetLedgerAccountID		, FAT.FAStatusID					,
						FAT.FACompanyID				, FAT.OrgID							, Org.OrgCategoryID					,
						FAT.EmpID					, FAT.ProjectID						,
						FAT.SiteID					, FAT.StoreID
					FROM FADepreciationTrans	FADT
						INNER JOIN FATable FAT ON FADT.FAID = FAT.ID
						LEFT JOIN HrOrganizations Org ON FAT.OrgID = Org.ID
						WHERE FADepreciationID		= @FADepreciationID	
						  AND DepreciationAmount	> 0	
		
			OPEN FADepreciationTrans
		
			FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								, 
														@FACode					, @FADescriptionEn					, @FADescriptionAr				,
														@DepreciationDays		, 
														@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount	,
														@LedgerAccountID_Cursor , @OffsetLedgerAccountID_Cursor		, @FAStatusID					,
														@FACompanyID			, @OrgID							, @OrgCategoryID				,
														@EmpID					, @ProjectID						,
														@SiteID					, @StoreID

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				
				IF @FAStatusID NOT IN ('Acquired' , 'Depreciated')
				BEGIN
					
					SET @ErrorMessage = 'FA status must be Acquired or Depreciated'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الاصل يجب ان تكون مكتسبه او مهلكه'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @ReferenceTableName		= 'FADepreciationTrans'
				SET @ReferenceTableRecordID	= @FADepreciationTransID
				
				-- ### ### ### CREATE JOURNAL TRANS 2 LINES ### ### ### -- START
				
				IF ISNULL(@FADescriptionAr, '') = ''
					SET @FADescriptionAr = @FADescriptionEn

				SET @DescriptionEn = 'Depreciation : ' + @FACode + @FADescriptionEn + ' For : ' +
										+ CONVERT(VARCHAR(10) , @DepreciationDays) + ' Days Until The Date : ' 
										+ CONVERT(VARCHAR(30) , @DepreciationDate)
											
				SET @DescriptionAr = 'اهلاك : ' + @FACode + @FADescriptionAr + ' لعدد : ' +
										+ CONVERT(VARCHAR(10) , @DepreciationDays) + ' ايام حتى تاريخ : ' 
										+ CONVERT(VARCHAR(30) , @DepreciationDate)
				
				--DECLARE FADepreciationTransDimensionsAllocation CURSOR FOR
				--	SELECT  ID , FAID , DepreciationAmount 
				--		FROM  FADepreciationTransDimensionsAllocation 
				--			WHERE FADepreciationID	= @FADepreciationID	
				--			  AND FAID				= @FAID
				--		ORDER BY Seq	
		
				--OPEN FADepreciationTransDimensionsAllocation
		
				--FETCH NEXT FROM FADepreciationTransDimensionsAllocation INTO 
				--									@FADepTransDimAllocationID , @FAID , @DepreciationAmount_Dim

				--WHILE @@FETCH_STATUS = 0
				--BEGIN
						
				--	SET @DimensionTransID_IN = NULL

				--	SELECT @DimensionTransID_IN = ID
				--		FROM Dimensions
				--	WHERE LinkedTable		= 'FADepreciationTransDimensionsAllocation'
				--	  AND LinkedRecordID	= @FADepTransDimAllocationID

				--'Depreciation'
				SET @PostingProfileID = 3

				IF @AcquisitionDepreciationAmount > 0
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal							, @VoucherID					, 'FA'				,
																@FAID							, 0										, @AcquisitionDepreciationAmount,
																0								, 0										, @MainCurrencyID				, NULL				,
																@PostingProfileID				, NULL									, NULL							,
																@DescriptionAr					, @DescriptionEn						, 
																NULL							, NULL									, NULL							, 
																@ReferenceTableName				, @ReferenceTableRecordID				, ''							,
																NULL							, @FACompanyID							, @UserID						, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					IF ISNULL(@LedgerAccountID_OUT , ' - ') <> ISNULL(@LedgerAccountID_Cursor , ' + ')
						OR ISNULL(@OffsetLedgerAccountID_OUT , ' - ') <> ISNULL (@OffsetLedgerAccountID_Cursor , ' + ')
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Changes Got In Fixed Assets Posting Profile For FA Code : '		+ @FACode + 
												', Recalculate The Depreciation' 
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = ' التغيرات التى حدثت فى ملف ترحيل الاصول الثابتة فى الكود : '	+ @FACode + 
												', إعادة احتساب الاهتلاك'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal							, @VoucherID				, 'Ledger'			,
																@OffsetLedgerAccountID_OUT			, @AcquisitionDepreciationAmount		, 0							,
																0									, 0										, @MainCurrencyID			, NULL				,
																NULL								, NULL									, NULL						, 
																@DescriptionAr						, @DescriptionEn						, NULL						, NULL				,
																NULL								, @ReferenceTableName					, @ReferenceTableRecordID	, ''				,
																NULL								, @FACompanyID							, @UserID					, @LanguageID		, 
																@ID_Journal_Trans			OUTPUT	, @ErrorMessage					OUTPUT	,
																@LedgerAccountID_OUT		OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
				END
						
				IF @AdditionsDepreciationAmount > 0
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic	0									, @ID_Journal							, @VoucherID					, 'FA'				,
																@FAID								, 0										, @AdditionsDepreciationAmount	,
																0									, 0										, @MainCurrencyID				, NULL				,
																@PostingProfileID					, NULL									, NULL							,
																@DescriptionAr						, @DescriptionEn						, 
																NULL								, NULL									, NULL							, 
																@ReferenceTableName					, @ReferenceTableRecordID				, ''							,
																NULL								, @FACompanyID							, @UserID						, @LanguageID		, 
																@ID_Journal_Trans			OUTPUT	, @ErrorMessage					OUTPUT	, 
																@LedgerAccountID_OUT		OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					IF ISNULL(@LedgerAccountID_OUT , ' - ') <> ISNULL(@LedgerAccountID_Cursor , ' + ')
						OR ISNULL(@OffsetLedgerAccountID_OUT , ' - ') <> ISNULL (@OffsetLedgerAccountID_Cursor , ' + ')
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Changes Got In Fixed Assets Posting Profile For FA Code : ' + @FACode + 
												' Recalculate The Depreciation' 
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = ' حدثت تغيرات فى ملف ترحيل الاصول الثابتة فى الكود : ' + @FACode + 
												'  إعادة احتساب الاهتلاك ' 
						
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					--ممكن لحظة الحفظ التعديل على الحسابات

					EXECUTE AccountJournalTrans_CreateAutomatic	0							, @ID_Journal					, @VoucherID		, 'Ledger'		,
																@OffsetLedgerAccountID_OUT	, @AdditionsDepreciationAmount	, 0					,
																0							, 0								, @MainCurrencyID	, NULL			,
																NULL						, NULL							, NULL				, 
																@DescriptionAr				, @DescriptionEn				,
																NULL						, NULL							, NULL				,
																@ReferenceTableName			, @ReferenceTableRecordID		, ''				,
																NULL						, @FACompanyID					, @UserID			, @LanguageID	, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	,
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
						
				END
				
				--	EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal						, @VoucherID				, 'Ledger'			,
				--												@OffsetLedgerAccountID_OUT		, @DepreciationAmount_Dim			, 0							,
				--												0								, 0									, @MainCurrencyID			, NULL				,
				--												NULL							, NULL								, NULL						, 
				--												@DescriptionAr					, @DescriptionEn					, NULL						, NULL				,
				--												NULL							, @ReferenceTableName				, @ReferenceTableRecordID	, ''				,
				--												@DimensionTransID_IN			, @FACompanyID						, @UserID					, @LanguageID		, 
				--												@ID_Journal_Trans			OUTPUT	, @ErrorMessage					OUTPUT		,
				--												@LedgerAccountID_OUT		OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				--	FETCH NEXT FROM FADepreciationTransDimensionsAllocation INTO 
				--										@FADepTransDimAllocationID , @FAID , @DepreciationAmount_Dim
					
				--END
				
				--CLOSE FADepreciationTransDimensionsAllocation
				--DEALLOCATE FADepreciationTransDimensionsAllocation

				UPDATE FATable
					SET FAStatusID								= 'Depreciated'																			,
						DepreciationLastDate					= @DepreciationDate																		,
						DepreciationDays						= ISNULL(DepreciationDays						, 0) + @DepreciationDays				,
						AccumulatedDepreciationForAcquisition	= ISNULL(AccumulatedDepreciationForAcquisition	, 0) + @AcquisitionDepreciationAmount	,
						AccumulatedDepreciationForAdditions		= ISNULL(AccumulatedDepreciationForAdditions	, 0) + @AdditionsDepreciationAmount		,
						AccumulatedDepreciation					= ISNULL(AccumulatedDepreciation				, 0) + @DepreciationAmount				,
						NetBookAmount							= NetBookAmount										 - @DepreciationAmount				
				WHERE ID			= @FAID
				  AND FAStatusID	IN ( 'Acquired' , 'Depreciated')

				UPDATE FADepreciationTrans
					SET FAStatusIDAfterPosted	= 'Depreciated'								, 
						NetBookAfterPosted		= NetBookBeforePosted - @DepreciationAmount
				WHERE ID = @FADepreciationTransID

				FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								, 
															@FACode					, @FADescriptionEn					, @FADescriptionAr				,
															@DepreciationDays		, 
															@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount	,
															@LedgerAccountID_Cursor , @OffsetLedgerAccountID_Cursor		, @FAStatusID					,
															@FACompanyID			, @OrgID							, @OrgCategoryID				,
															@EmpID					, @ProjectID						,
															@SiteID					, @StoreID

			END

			CLOSE FADepreciationTrans
			DEALLOCATE FADepreciationTrans
			 
		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		SELECT FAID , AccountJournalTransID , 
				SUM(AcquisitionDepreciationAmount + AdditionDepreciationAmount) FAAccumulatedDepreciation INTO #FADepTransDetails
			FROM FADepreciationTransDetails
		WHERE FADepreciationID = @FADepreciationID
		GROUP BY FAID , AccountJournalTransID

		UPDATE ACT
			SET ACT.FAAccumulatedDepreciation = ACT.FAAccumulatedDepreciation + FAD.FAAccumulatedDepreciation
		FROM AccountJournalTrans ACT
				INNER JOIN #FADepTransDetails  FAD
				 	ON ACT.ID = FAD.AccountJournalTransID
		
		UPDATE FADepSch
			SET FADepSch.AccumulatedDepreciation = FADepSch.AccumulatedDepreciation 
													+ FADepTransDetails.AcquisitionDepreciationAmount 
													+ FADepTransDetails.AdditionDepreciationAmount
		FROM FADepreciationSchedule FADepSch
				INNER JOIN FADepreciationTransDetails FADepTransDetails
				 	ON	FADepreciationID	= @FADepreciationID
					AND FADepSch.ID			= FADepTransDetails.FADepreciationScheduleID 

		-- ### ### ### POST ### ### ###
		
		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

		UPDATE FADepreciations
			SET DepreciationStatusID	= 'Approved'	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()		,
				LedgerVoucherID			= @VoucherID
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADepreciations_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADepreciationID		INT					DECLARE @DepreciationStatusID	VARCHAR(50)

	DECLARE @ReferenceTableName		VARCHAR(250)

	DECLARE	@ErrorMessage			VARCHAR(250)
		
	SELECT	@FADepreciationID		= ID					,	
			@DepreciationStatusID	= DepreciationStatusID	,
			@ReferenceTableName		= ReferenceTableName
		FROM FADepreciations 
	WHERE ID = @ID
	
	IF @DepreciationStatusID = 'Calculated'
	BEGIN
		
		UPDATE FADepreciations
			SET DepreciationStatusID = 'Requested' 
		WHERE ID = @ID

		IF @ReferenceTableName IS NULL
			EXECUTE FADepreciations_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Calculated '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة -- محتسبة ' 
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADepreciations_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @FADepreciationID		INT					DECLARE @DepreciationStatusID	VARCHAR(50)

	DECLARE @ID_Journal				INT					DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@ErrorMessage			VARCHAR(250)
		
	SELECT	@FADepreciationID		= ID					,	
			@DepreciationStatusID	= DepreciationStatusID	,
			@VoucherID				= LedgerVoucherID
		FROM FADepreciations 
	WHERE ID = @ID
	
	IF @DepreciationStatusID IN('Created' , 'Calculated')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FADepreciations'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT

		DELETE Dimensions
			WHERE LinkedTable = 'FADepreciationTransDimensionsAllocation'
			  AND EXISTS (SELECT ID FROM FADepreciationTransDimensionsAllocation
							WHERE FADepreciationID = @FADepreciationID
							  AND ID				= Dimensions.LinkedRecordID)
		
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FADepreciations'
			  AND MainReferenceTableRecordID	= @ID
		
		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		DELETE FADepreciationTransDimensionsAllocation
			WHERE FADepreciationID = @FADepreciationID
		
		DELETE FADepreciationTransDetails
			WHERE FADepreciationID = @FADepreciationID

		DELETE FADepreciationTrans
			WHERE FADepreciationID = @FADepreciationID

		UPDATE FADepreciations
			SET DepreciationStatusID	= 'Rejected'	,
				TotalDepreciations		= 0				,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Calculated or Created '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة منشأة او محتسبة ' 
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADepreciations_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FADepreciationID		INT				DECLARE	@DepreciationStatusID	VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@ErrorMessage		VARCHAR(250)

	SELECT	@DepreciationStatusID	= DepreciationStatusID	,
			@VoucherID				= LedgerVoucherID
		FROM FADepreciations
	WHERE ID = @ID
	
	IF @DepreciationStatusID = 'Requested'
	BEGIN

		UPDATE FADepreciations
			SET DepreciationStatusID = 'Calculated'
		WHERE ID = @ID

		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FADepreciations'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_Reverse
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_Reverse]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @FADepreciationID						INT					DECLARE	@FAGroupID								INT
	DECLARE @DepreciationStatusID					VARCHAR(50)							
		
	DECLARE @JournalNameID							INT
	DECLARE @VoucherID								VARCHAR(50)			DECLARE @VoucherDate							DATE
	DECLARE @DescriptionAr							VARCHAR(250)		DECLARE @DescriptionEn							VARCHAR(250)
	DECLARE @ID_Journal								INT
		
	DECLARE	@FADepreciationTransID					INT
	DECLARE @FAID									INT					DECLARE	@FACode									VARCHAR(50)
	DECLARE @DepreciationLastDate					DATE				DECLARE @DepreciationDays						INT
	DECLARE @DepreciationDate						DATE				DECLARE @DepreciationAmount						DECIMAL(18,6)
	DECLARE @AcquisitionDepreciationAmount			DECIMAL(18,6)		DECLARE @AdditionsDepreciationAmount			DECIMAL(18,6)	
	DECLARE @DepreciationCode						VARCHAR(50)				
	DECLARE @LedgerAccountID_Cursor					INT					DECLARE @OffsetLedgerAccountID_Cursor			INT
	DECLARE @LedgerAccountID_OUT					INT					DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE	@AccumulatedDepreciation				DECIMAL(18,6)		DECLARE @AccountJournalReverseID				INT
	DECLARE @DepreciationDate_Trans					DATE				DECLARE @DepreciationLastDate_FA				DATE
	DECLARE @FAStatusID_FA							VARCHAR(50)

	DECLARE @TransCount								INT					DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@FADepreciationID		= ID					,	@DepreciationCode	= Code			,
			@DescriptionAr			= DescriptionAr			,	@DescriptionEn		= DescriptionEn	,			
			@DepreciationStatusID	= DepreciationStatusID,
			@VoucherID				= LedgerVoucherID		
		FROM FADepreciations 
	WHERE ID = @ID

	IF @DepreciationStatusID = 'Approved'
	BEGIN
				
		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		BEGIN
			
			SET @TransCount		= 0
			SET @VoucherDate	= GETDATE()

			SET @DescriptionEn = 'Automatic Depreciation Reverse For ' + ISNULL(CONVERT(VARCHAR(50) , @FAGroupID), 'All Groups') 
									+ ' In ' + CONVERT( VARCHAR(30) , @VoucherDate) 
									+ ' -- ' + ISNULL(@DescriptionEn , ' ')

			SET @DescriptionAr = 'قيد عكسي لاهلاك لكل من ' + ISNULL(CONVERT(VARCHAR(50) , @FAGroupID) , 'كافة المجموعات') 
									+' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate) 
									+ ' - ' + ISNULL(@DescriptionAr , ' ')

			SELECT	@ID_Journal		= ID			,
					@JournalNameID	= JournalNameID	,
					@VoucherDate	= VoucherDate
				FROM AccountJournals
			WHERE VoucherID	= @VoucherID

			INSERT INTO AccountJournalReverse
				(	CompanyID		, Code			, AccountJournalID	, VoucherID			,
					JournalNameID	, DescriptionEn	, DescriptionAr		, VoucherDate		, ReverseDate	, 
					JournalStatusID	, TotalDebit	, TotalCredit		, ReferenceDocument	, ReferenceDate	,
					AutomaticReverse, ValidateCheck	, ValidateNote		, 
					CreatedUser		, CreatedDate	, PostedUser		, PostedDate		, Note			)
			VALUES
				(	@CompanyID		, '****'		, @ID_Journal		, @VoucherID			,
					@JournalNameID	, @DescriptionEn, @DescriptionAr	, @VoucherDate		, @VoucherDate	, 
					'Created'		, 0				, 0					, @DepreciationCode	, @VoucherDate	,
					1				, 0				, NULL				, 
					@UserID			, GETDATE()		, NULL				, NULL				, NULL			)
			
			SET @AccountJournalReverseID = SCOPE_IDENTITY()

		END
				
		-- ### ### ### CREATE JOURNAL	### ### ### --END

		EXECUTE AccountJournalReverse_Create		@MenuID , @AccountJournalReverseID , @CompanyID , @UserID , @LanguageID
		
		EXECUTE AccountJournalReverse_FinalApprove	@MenuID , @AccountJournalReverseID , @CompanyID , @UserID , @LanguageID
			
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN
		
			DECLARE FADepreciationTrans CURSOR FOR
				SELECT  ID						, FAID							,
						DepreciationLastDate	, DepreciationDate				, DepreciationDays				, 
						DepreciationAmount		, AcquisitionDepreciationAmount , AdditionsDepreciationAmount
					FROM FADepreciationTrans
						WHERE FADepreciationID		= @FADepreciationID	
						  AND DepreciationAmount	> 0
		
			OPEN FADepreciationTrans
		
			FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								, 
														@DepreciationLastDate	, @DepreciationDate_Trans			, @DepreciationDays				, 
														@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SELECT	@FACode						= Code					,
						@FAStatusID_FA				= FAStatusID			,
						@DepreciationLastDate_FA	= DepreciationLastDate
					FROM FATable
				WHERE ID = @FAID
				
				IF @FAStatusID_FA NOT IN('Acquired','Depreciated')
				BEGIN

					SET @ErrorMessage = 'fix asset status should be Acquired or Depreciated - for fix asset number: ' + @FACode

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF CONVERT(DATE,@DepreciationLastDate_FA) <> CONVERT(DATE , @DepreciationDate_Trans)
				BEGIN

					SET @ErrorMessage = 'This is not the last depreciation for fix asset number: ' + @FACode

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				UPDATE FATable
					SET DepreciationLastDate					= @DepreciationLastDate																		,
						DepreciationDays						= ISNULL(DepreciationDays						, 0)	- @DepreciationDays					,
						AccumulatedDepreciationForAcquisition	= ISNULL(AccumulatedDepreciationForAcquisition	, 0)	- @AcquisitionDepreciationAmount	,
						AccumulatedDepreciationForAdditions		= ISNULL(AccumulatedDepreciationForAdditions	, 0)	- @AdditionsDepreciationAmount		,
						AccumulatedDepreciation					= ISNULL(AccumulatedDepreciation				, 0)	- @DepreciationAmount				,
						NetBookAmount							= NetBookAmount											+ @DepreciationAmount						
				WHERE ID = @FAID
					
				SELECT @AccumulatedDepreciation	= ISNULL(AccumulatedDepreciation	, 0)						
					FROM FATable
				WHERE ID = @FAID
				
				IF ISNULL(@AccumulatedDepreciation , 0) > 0
				BEGIN

					UPDATE FATable
						SET FAStatusID	= 'Depreciated'
					WHERE ID = @FAID

				END
				ELSE
				BEGIN
									
					UPDATE FATable
						SET FAStatusID = 'Acquired'
					WHERE ID = @FAID

				END

				FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								, 
															@DepreciationLastDate	, @DepreciationDate_Trans			, @DepreciationDays				, 
															@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount

			END

			CLOSE FADepreciationTrans
			DEALLOCATE FADepreciationTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		SELECT FAID , AccountJournalTransID ,
				SUM(AcquisitionDepreciationAmount + AdditionDepreciationAmount) FAAccumulatedDepreciation INTO #FADepTransDetails
			FROM FADepreciationTransDetails
		WHERE FADepreciationID = @FADepreciationID
		GROUP BY FAID , AccountJournalTransID

		UPDATE ACT
			SET ACT.FAAccumulatedDepreciation = ACT.FAAccumulatedDepreciation - FAD.FAAccumulatedDepreciation
		FROM AccountJournalTrans ACT
				INNER JOIN #FADepTransDetails  FAD
				 	ON ACT.ID = FAD.AccountJournalTransID

		UPDATE FADepreciations
			SET DepreciationStatusID	= 'Reversed'						
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN

		SET @ErrorMessage = ' Status Should Be Approved '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد ان تكون معتمدة' 
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_Revoke
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciations_Revoke]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @FADepreciationID						INT					DECLARE	@FAGroupID								INT
	DECLARE @DepreciationStatusID					VARCHAR(50)

	DECLARE @JournalNameID							INT
	DECLARE @VoucherID								VARCHAR(50)			DECLARE @VoucherDate							DATE
	DECLARE @DescriptionAr							VARCHAR(250)		DECLARE @DescriptionEn							VARCHAR(250)
	DECLARE @ID_Journal								INT

	DECLARE	@FADepreciationTransID					INT
	DECLARE @FAID									INT					DECLARE	@FACode									VARCHAR(50)
	DECLARE @DepreciationLastDate					DATE				DECLARE @DepreciationDays						INT
	DECLARE @DepreciationDate						DATE				DECLARE @DepreciationAmount						DECIMAL(18,6)
	DECLARE @AcquisitionDepreciationAmount			DECIMAL(18,6)		DECLARE @AdditionsDepreciationAmount			DECIMAL(18,6)
	DECLARE @DepreciationCode						VARCHAR(50)
	DECLARE @LedgerAccountID_Cursor					INT					DECLARE @OffsetLedgerAccountID_Cursor			INT
	DECLARE @LedgerAccountID_OUT					INT					DECLARE @OffsetLedgerAccountID_OUT				INT
	DECLARE	@AccumulatedDepreciation				DECIMAL(18,6)		DECLARE @AccountJournalReverseID				INT
	DECLARE @DepreciationDate_Trans					DATE				DECLARE @DepreciationLastDate_FA				DATE
	DECLARE @FAStatusID_FA							VARCHAR(50)

	DECLARE @TransCount								INT					DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@FADepreciationID		= ID					, @DepreciationCode	= Code				,
			@DepreciationStatusID	= DepreciationStatusID	, @DepreciationDate	= DepreciationDate	,
			@DescriptionAr			= DescriptionAr			, @DescriptionEn	= DescriptionEn		,
			@VoucherID				= LedgerVoucherID
		FROM FADepreciations
	WHERE ID = @ID

	IF @DepreciationStatusID = 'Approved'
	BEGIN

		SELECT	@ID_Journal		= ID			,
				@JournalNameID	= JournalNameID	,
				@VoucherDate	= VoucherDate
			FROM AccountJournals
		WHERE VoucherID	= @VoucherID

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
		WHERE AccountJournalID = @ID_Journal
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

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN

			DECLARE FADepreciationTrans CURSOR FOR
				SELECT  T.ID					, T.FAID							,
						T.DepreciationLastDate	, T.DepreciationDate				, T.DepreciationDays				, 
						T.DepreciationAmount	, T.AcquisitionDepreciationAmount	, T.AdditionsDepreciationAmount		,
						FA.Code					, FA.FAStatusID						, FA.DepreciationLastDate
					FROM FADepreciationTrans T
							INNER JOIN FATable FA on FA.ID = T.FAID
						WHERE FADepreciationID		= @FADepreciationID	
						  AND DepreciationAmount	> 0

			OPEN FADepreciationTrans

			FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								,
														@DepreciationLastDate	, @DepreciationDate_Trans			, @DepreciationDays				,
														@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount	,
														@FACode					, @FAStatusID_FA					, @DepreciationLastDate_FA

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				IF @FAStatusID_FA NOT IN('Acquired','Depreciated')
				BEGIN

					SET @ErrorMessage = 'fix asset status should be Acquired or Depreciated - for fix asset number: ' + @FACode

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF CONVERT(DATE, @DepreciationLastDate_FA) <> CONVERT(DATE , @DepreciationDate)
				BEGIN

					SET @ErrorMessage = 'This is not the last depreciation for fix asset number: ' + @FACode

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				UPDATE FATable
					SET DepreciationLastDate					= @DepreciationLastDate																		,
						DepreciationDays						= ISNULL(DepreciationDays						, 0)	- @DepreciationDays					,
						AccumulatedDepreciationForAcquisition	= ISNULL(AccumulatedDepreciationForAcquisition	, 0)	- @AcquisitionDepreciationAmount	,
						AccumulatedDepreciationForAdditions		= ISNULL(AccumulatedDepreciationForAdditions	, 0)	- @AdditionsDepreciationAmount		,
						AccumulatedDepreciation					= ISNULL(AccumulatedDepreciation				, 0)	- @DepreciationAmount				,
						NetBookAmount							= NetBookAmount											+ @DepreciationAmount
				WHERE ID = @FAID
					
				SELECT @AccumulatedDepreciation	= ISNULL(AccumulatedDepreciation	, 0)
					FROM FATable
				WHERE ID = @FAID
				
				IF ISNULL(@AccumulatedDepreciation , 0) > 0
				BEGIN

					UPDATE FATable
						SET FAStatusID	= 'Depreciated'
					WHERE ID = @FAID

				END
				ELSE
				BEGIN
									
					UPDATE FATable
						SET FAStatusID = 'Acquired'
					WHERE ID = @FAID

				END

				UPDATE FADepreciationTrans
					SET FAStatusIDAfterPosted	= NULL	, 
						NetBookAfterPosted		= 0
				WHERE ID = @FADepreciationTransID

				FETCH NEXT FROM FADepreciationTrans INTO	@FADepreciationTransID	, @FAID								,
															@DepreciationLastDate	, @DepreciationDate_Trans			, @DepreciationDays				,
															@DepreciationAmount		, @AcquisitionDepreciationAmount	, @AdditionsDepreciationAmount	,
															@FACode					, @FAStatusID_FA					, @DepreciationLastDate_FA

			END

			CLOSE FADepreciationTrans
			DEALLOCATE FADepreciationTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		UPDATE FADepreciations
			SET DepreciationStatusID	= 'Calculated'	,
				LedgerVoucherID			= NULL			,
				PostedUser				= NULL			,
				PostedDate				= NULL			
		WHERE ID = @ID

		SELECT FAID , AccountJournalTransID ,
				SUM(AcquisitionDepreciationAmount + AdditionDepreciationAmount) FAAccumulatedDepreciation INTO #FADepTransDetails
			FROM FADepreciationTransDetails
		WHERE FADepreciationID = @FADepreciationID
		GROUP BY FAID , AccountJournalTransID

		UPDATE ACT
			SET ACT.FAAccumulatedDepreciation = ACT.FAAccumulatedDepreciation - FAD.FAAccumulatedDepreciation
		FROM AccountJournalTrans ACT
				INNER JOIN #FADepTransDetails  FAD
				 	ON ACT.ID = FAD.AccountJournalTransID

		DELETE FROM Dimensions
			WHERE VoucherID	= @VoucherID

		DELETE FROM AccountJournalTransDetails
			WHERE VoucherID	= @VoucherID

		DELETE FROM AccountJournalTrans
			WHERE VoucherID	= @VoucherID

		DELETE FROM AccountJournals
			WHERE VoucherID	= @VoucherID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = ' Status Should Be Approved '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد ان تكون معتمدة' 
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADepreciations_Validate
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADepreciations_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID

END



-- SQL_STORED_PROCEDURE FADepreciationSchedule_CreateAutomatic
-- =============================================
-- Author:		<TrioERP,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADepreciationSchedule_CreateAutomatic]
					@FAID					INT				, @FromDate					DATE			,
					@AcquisitionAmount		DECIMAL(18,6)	, @AdditionAmount			DECIMAL(18,6)	,
					@YearlyPercentage		DECIMAL(4,2)	, @DepreciationYears		DECIMAL(4,2)	,
					@Empty1					INT				, @Empty2					INT				,
					@Empty3					INT				, @Empty4					INT				,
					@Empty5					INT				, @Empty6					INT				,
					@Empty7					INT				, @Empty8					INT				,
					@AccountJournalTransID	INT				,
					@CompanyID				INT				, @UserID					INT				,
					@LanguageID				INT				, @ErrorMessage				VARCHAR(250) OUTPUT

AS
BEGIN
	
	DECLARE	@ToDate						DATE
	
	DECLARE	@Days						INT				
	DECLARE	@TotalAmount				DECIMAL(18,6)	DECLARE	@Amount						DECIMAL(18,6)
	DECLARE	@DepreciationInYear			DECIMAL(18,6)	DECLARE	@DepreciationInDay			DECIMAL(18,6)

	DECLARE	@Years						INT

	SET @ErrorMessage = 'OK'
	
	SET @AcquisitionAmount	= ISNULL(@AcquisitionAmount	, 0)
	SET @AdditionAmount		= ISNULL(@AdditionAmount	, 0)

	IF @FromDate IS NULL
	BEGIN
		
		IF @LanguageID	= 1
			SET @ErrorMessage = 'From Date is empty'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'بداية التاريخ فارغ'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @DepreciationYears > 0
	BEGIN
		
		SET @DepreciationYears = CAST (@DepreciationYears AS NUMERIC(18,0))

	END
	ELSE IF @YearlyPercentage > 0
	BEGIN
		
		SET @DepreciationYears	= 100.00 / @YearlyPercentage

		SET @DepreciationYears	= CAST (@DepreciationYears AS NUMERIC(18,0))

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Depreciation Percentage Is not defined'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'قيمة الاستهلاك تساوى صفر'
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	DELETE FADepreciationSchedule
		WHERE FAID = @FAID

	SET @TotalAmount	= @AcquisitionAmount + @AdditionAmount

	SET @DepreciationInYear			= @TotalAmount / @DepreciationYears

	IF ABS(@DepreciationInYear)		< 0.001 SET @DepreciationInYear = 0
	SET @DepreciationInYear			= CAST (@DepreciationInYear AS NUMERIC(18,2))

	SET @ToDate						= DATEADD(DAY , -1 , DATEADD(YEAR , DATEDIFF(YEAR , 0 , @FromDate) + 1 , 0))

	IF MONTH(@FromDate) < 7
	BEGIN
		
		SET @Days		= DATEDIFF(DAY , @FromDate , @ToDate)
		SET @Amount					= @DepreciationInYear

		SET @DepreciationInDay		= @Amount / @Days
		
		IF ABS(@DepreciationInDay)	< 0.0000001 SET @DepreciationInDay = 0
		SET @DepreciationInDay		= CAST (@DepreciationInDay AS NUMERIC(18,6))

		INSERT INTO FADepreciationSchedule
			(	CompanyID	, FAID		, FromDate			, ToDate	,
				Days		, Amount	, DepreciationInDay				,
				AccumulatedDepreciation	, AccountJournalTransID			)
		VALUES
			(	@CompanyID	, @FAID		, @FromDate			, @ToDate	,
				@Days		, @Amount	, @DepreciationInDay			,
				0						, @AccountJournalTransID		)
		
		-- ### ### ###

		SET @TotalAmount = @TotalAmount - @Amount

		SET @Years	= @DepreciationYears -1
		
		IF @Years > 0
		BEGIN

			SET @FromDate				= DATEADD(DAY	, 1			, @ToDate)
			SET @ToDate					= DATEADD(YEAR	, @Years	, @ToDate)
		
			SET @Days		= DATEDIFF(DAY , @FromDate , @ToDate)
			SET @Amount		= @TotalAmount

			SET @DepreciationInDay		= @Amount / @Days
		
			IF ABS(@DepreciationInDay)	< 0.0000001 SET @DepreciationInDay = 0
			SET @DepreciationInDay		= CAST (@DepreciationInDay AS NUMERIC(18,6))

			INSERT INTO FADepreciationSchedule
				(	CompanyID	, FAID		, FromDate			, ToDate	,
					Days		, Amount	, DepreciationInDay				,
					AccumulatedDepreciation	, AccountJournalTransID			)
			VALUES
				(	@CompanyID	, @FAID		, @FromDate			, @ToDate	,
					@Days		, @Amount	, @DepreciationInDay			,
					0						, @AccountJournalTransID		)

		END

	END
	ELSE IF MONTH(@FromDate) >= 7
	BEGIN
		
		SET @DepreciationYears = @DepreciationYears + 1

		SET @Days		= DATEDIFF(DAY , @FromDate , @ToDate)
		SET @Amount		= @DepreciationInYear / 2
		
		IF ABS(@Amount)	< 0.0000001 SET @Amount = 0
		SET @Amount		= CAST (@Amount AS NUMERIC(18,2))

		SET @DepreciationInDay		= @Amount / @Days
		
		IF ABS(@DepreciationInDay)	< 0.0000001 SET @DepreciationInDay = 0
		SET @DepreciationInDay		= CAST (@DepreciationInDay AS NUMERIC(18,6))

		INSERT INTO FADepreciationSchedule
			(	CompanyID	, FAID		, FromDate			, ToDate	,
				Days		, Amount	, DepreciationInDay				,
				AccumulatedDepreciation	, AccountJournalTransID			)
		VALUES
			(	@CompanyID	, @FAID		, @FromDate			, @ToDate	,
				@Days		, @Amount	, @DepreciationInDay			,
				0						, @AccountJournalTransID		)

		-- ### ### ###

		SET @Years	= @DepreciationYears - 2

		IF @Years > 0 AND @TotalAmount > 0
		BEGIN
			
			SET @TotalAmount = @TotalAmount - @Amount

			SET @FromDate				= DATEADD(DAY	, 1			, @ToDate)
			SET @ToDate					= DATEADD(YEAR	, @Years	, @ToDate)
		
			SET @Days		= DATEDIFF(DAY , @FromDate , @ToDate)
			
			SET @Amount		= @DepreciationInYear * @Years
			
			SET @DepreciationInDay = @Amount / @Days
		
			IF ABS(@DepreciationInDay)	< 0.0000001 SET @DepreciationInDay = 0
			SET @DepreciationInDay		= CAST (@DepreciationInDay AS NUMERIC(18,6))
			
			INSERT INTO FADepreciationSchedule
				(	CompanyID	, FAID		, FromDate			, ToDate	,
					Days		, Amount	, DepreciationInDay				,
					AccumulatedDepreciation	, AccountJournalTransID			)
			VALUES
				(	@CompanyID	, @FAID		, @FromDate			, @ToDate	,
					@Days		, @Amount	, @DepreciationInDay			,
					0						, @AccountJournalTransID		)
			
		END

		-- ### ### ###

		SET @Years	= @DepreciationYears - @Years - 1

		IF @Years > 0
		BEGIN
		
			SET @TotalAmount = @TotalAmount - @Amount

			SET @FromDate				= DATEADD(DAY	, 1			, @ToDate)
			SET @ToDate					= DATEADD(YEAR	, @Years	, @ToDate)
			
			SET @Days		= DATEDIFF(DAY , @FromDate , @ToDate)
			SET @Amount		= @TotalAmount		
			SET @DepreciationInDay		= @Amount / @Days
		
			IF ABS(@DepreciationInDay)	< 0.0000001 SET @DepreciationInDay = 0
			SET @DepreciationInDay		= CAST (@DepreciationInDay AS NUMERIC(18,6))

			INSERT INTO FADepreciationSchedule
				(	CompanyID	, FAID		, FromDate			, ToDate	,
					Days		, Amount	, DepreciationInDay				,
					AccumulatedDepreciation	, AccountJournalTransID			)
			VALUES
				(	@CompanyID	, @FAID		, @FromDate			, @ToDate	,
					@Days		, @Amount	, @DepreciationInDay			,
					0						, @AccountJournalTransID		)

		END

	END

END



-- SQL_STORED_PROCEDURE FADepreciationTrans_Create
CREATE PROCEDURE [dbo].[FADepreciationTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@FAID								INT						DECLARE	@FACode								VARCHAR(50)
	DECLARE @FADepreciationID					INT						DECLARE @FADepreciationTransID				INT
	DECLARE @FAStatusIDBeforePosted				VARCHAR(50)
	DECLARE	@DepreciationAmount					DECIMAL(18,6)			DECLARE @DepreciationAmountCalculated		DECIMAL(18,6)
	DECLARE	@NetBookBeforePosted				DECIMAL(18,6)
	
	DECLARE	@DepreciationAmount_TD				DECIMAL(18,6)

	DECLARE	@Percentage							INT
	DECLARE	@DepreciationAmount_Dim				DECIMAL(18,6)			DECLARE @DepreciationAmount_DimSum			DECIMAL(18,6)

	DECLARE	@FATableDimensionsAllocationID		INT						DECLARE	@FATableDimensionsAllocationID_MAX	INT

	DECLARE	@ValidateCheck						BIT						DECLARE	@ValidateNote						VARCHAR(500)
	
	DECLARE	@LedgerAccountID					INT						DECLARE	@OffsetLedgerAccountID				INT
	
	DECLARE	@FACompanyID						INT
	DECLARE @OrgID								INT						DECLARE	@OrgCategoryID						VARCHAR(50)
	DECLARE	@EmpID								INT						DECLARE	@ProjectID							INT
	DECLARE	@SiteID								INT						DECLARE	@StoreID							INT
	
	DECLARE	@DimensionID						INT

	DECLARE @ReferenceTableName					VARCHAR(50)				DECLARE @ReferenceTableRecordID				INT

	DECLARE	@TransCount							INT						DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@FADepreciationTransID	= FADT.ID								,
			@FADepreciationID		= FADT.FADepreciationID					,
			@FAID					= FADT.FAID								,
			@FACode					= FADT.FACode							,
			@DepreciationAmount		= ISNULL(FADT.DepreciationAmount	, 0),
			@NetBookBeforePosted	= ISNULL(FADT.NetBookBeforePosted	, 0),
			@FAStatusIDBeforePosted	= FADT.FAStatusIDBeforePosted			,
			@LedgerAccountID		= FADT.LedgerAccountID					,
			@OffsetLedgerAccountID	= FADT.OffsetLedgerAccountID			,
			@FACompanyID			= FAT.FACompanyID						,
			@OrgID					= FAT.OrgID								,
			@EmpID					= FAT.EmpID								,
			@ProjectID				= FAT.ProjectID							,
			@SiteID					= FAT.SiteID							,
			@StoreID				= FAT.StoreID							,
			@ValidateCheck			= ValidateCheck							,
			@ValidateNote			= ValidateNote
		FROM FADepreciationTrans FADT
				INNER JOIN FATable FAT ON FADT.FAID = FAT.ID
	WHERE FADT.ID = @ID

	SET @ReferenceTableName		= 'FADepreciationTrans'
	SET @ReferenceTableRecordID	= @FADepreciationTransID

	-- ### ### FADepreciationTransDimensionsAllocation ### ### START

	SELECT @DepreciationAmount_TD = SUM(DepreciationAmount) 
		FROM FADepreciationTransDimensionsAllocation
	WHERE FADepreciationTransID = @FADepreciationTransID
	
	IF ABS(@DepreciationAmount_TD)		< 0.0000001 SET @DepreciationAmount_TD = 0
	SET @DepreciationAmount_TD			= CAST (@DepreciationAmount_TD AS NUMERIC(18,6))
	
	IF @DepreciationAmount <> @DepreciationAmountCalculated OR @DepreciationAmount_TD <> @DepreciationAmount
	BEGIN

		SET @FATableDimensionsAllocationID_MAX	= 0
		SET @DepreciationAmount_Dim				= 0
		SET @DepreciationAmount_DimSum			= @DepreciationAmount

		SELECT @FATableDimensionsAllocationID_MAX = MAX(ID) 
			FROM FATableDimensionsAllocation
		WHERE FAID = @FAID
		
		DELETE FADepreciationTransDimensionsAllocation
			WHERE FADepreciationTransID = @FADepreciationTransID

		IF ISNULL(@FATableDimensionsAllocationID_MAX , 0) = 0 
		BEGIN
			
			INSERT INTO FADepreciationTransDimensionsAllocation
					(CompanyID			, 
					FADepreciationID	, FADepreciationTransID		,
					FAID				, Percentage				, DepreciationAmount	)
			VALUES (@CompanyID			, 
					@FADepreciationID	, @FADepreciationTransID	,
					@FAID				, 100						, @DepreciationAmount	)

		END

		ELSE
		BEGIN
			
			DECLARE FATableDimensionsAllocation CURSOR FOR
				SELECT ID , Percentage
					FROM FATableDimensionsAllocation
				WHERE FAID = @FAID
		
			OPEN FATableDimensionsAllocation
		
			FETCH NEXT FROM FATableDimensionsAllocation INTO @FATableDimensionsAllocationID , @Percentage

			WHILE @@FETCH_STATUS = 0
			
			BEGIN
			
				IF @FATableDimensionsAllocationID = @FATableDimensionsAllocationID_MAX
				BEGIN

					SET @DepreciationAmount_Dim = @DepreciationAmount_DimSum

				END
				ELSE
				BEGIN
					
					SET @DepreciationAmount_Dim		= ( @Percentage * @DepreciationAmount ) / 100

					IF ABS(@DepreciationAmount_Dim)	< 0.0000001 SET @DepreciationAmount_Dim = 0
					SET @DepreciationAmount_Dim		= CAST (@DepreciationAmount_Dim AS NUMERIC(18,6))

					SET @DepreciationAmount_DimSum	= @DepreciationAmount_DimSum - @DepreciationAmount_Dim

				END
				
				IF ABS(@DepreciationAmount_Dim)		< 0.0000001 SET @DepreciationAmount_Dim = 0
				SET @DepreciationAmount_Dim			= CAST (@DepreciationAmount_Dim AS NUMERIC(18,6))

				INSERT INTO FADepreciationTransDimensionsAllocation
						(CompanyID			, 
						FADepreciationID	, FADepreciationTransID		,
						FAID				, Percentage				, DepreciationAmount		)
				VALUES (@CompanyID			, 
						@FADepreciationID	, @FADepreciationTransID	,
						@FAID				, @Percentage				, @DepreciationAmount_Dim	)

				FETCH NEXT FROM FATableDimensionsAllocation INTO @FATableDimensionsAllocationID , @Percentage

			END
				
			CLOSE FATableDimensionsAllocation
			DEALLOCATE FATableDimensionsAllocation

		END

	END
	-- ### ### FADepreciationTransDimensionsAllocation ### ### END
	
	-- ## ## ##	## ## ## --
	
	EXECUTE Dimensions_ValidateRecordByReference	@DimensionID			OUTPUT	,
													@OrgID							, @OrgCategoryID			,
													@EmpID							, @ProjectID				, 
													@FAID							, NULL						,
													@SiteID							, @StoreID					, 
													NULL							,
													NULL							, NULL						,
													NULL							, NULL						,
													NULL							, NULL						,
													NULL							, NULL						,
													100								, 0							,
													0								,
													0								, NULL						,
													0								, 0							,
													0								, 0							,
													NULL							, NULL						,
													1								,
													NULL							, 
													@ReferenceTableName				, @ReferenceTableRecordID	,
													0								, 0							,
													'FADepreciations'				, @FADepreciationID			,
													@ReferenceTableName				, @ReferenceTableRecordID	,
													@UserID							, NULL						,
													0								,
													@FACompanyID					, @UserID					,
													@LanguageID						, @ErrorMessage	OUTPUT

	-- ## ## ##	## ## ## --

	UPDATE FADepreciationTrans
		SET ValidateCheck	= @ValidateCheck	,
			ValidateNote	= @ValidateNote
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FADisposalsSales_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADisposalsSales_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADisposalsSaleSeqID					INT						DECLARE	@Code									VARCHAR(50)	
	DECLARE @DisposalDate							DATE					DECLARE	@DisposalStatusID						VARCHAR(50)

	DECLARE	@MinimumValue							DECIMAL(18,6)			DECLARE @AutomaticDepreciation					BIT

	DECLARE @FAID									INT						DECLARE	@FACode									VARCHAR(50)
	
	DECLARE	@FAStatusID								VARCHAR(50)
	DECLARE	@FACompanyID							INT
	DECLARE @OrgID									INT						DECLARE	@OrgCategoryID							INT
	DECLARE	@EmpID									INT						DECLARE	@ProjectID								INT
	DECLARE	@SiteID									INT						DECLARE	@StoreID								INT

	DECLARE @DisposalsSaleTransID					INT

	DECLARE	@AcquisitionAmount						DECIMAL(18,6)			DECLARE	@AccumulatedAdditions					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciation				DECIMAL(18,6)			DECLARE	@AccumulatedDepreciationForAcquisition	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions	DECIMAL(18,6)			DECLARE	@NetBookAmount							DECIMAL(18,6)

	DECLARE	@StopDepreciationFlag					BIT						DECLARE @DepreciationLastDate					DATE
	DECLARE @AtServiceDate							DATE

	DECLARE	@SaleAmount								DECIMAL(18,6)			DECLARE	@TotalSales								DECIMAL(18,6)
	DECLARE	@ProfitLossAmount						DECIMAL(18,6)
	DECLARE @SaleAmountAfterTax						DECIMAL(18,6)			
	DECLARE	@TaxAmount								DECIMAL(18,6)
	
	DECLARE @TaxGroupID								INT
	DECLARE @InclusiveTax							BIT						DECLARE @ManualTaxCalculation					BIT

	DECLARE	@MainCurrencyID							VARCHAR(4)

	DECLARE @ValidateCheck							BIT						DECLARE @ValidateNote							VARCHAR(250)
	
	DECLARE	@DimensionID							INT

	DECLARE	@TransCount								INT						DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@Code				= Code				,
			@DisposalStatusID	= DisposalStatusID	,
			@DisposalDate		= DisposalDate				
		FROM FADisposalsSales
	WHERE ID = @ID

	SELECT	@MinimumValue			= MinimumValue						,
			@AutomaticDepreciation	= ISNULL(AutomaticDepreciation, 0)
		FROM FAParameter
	WHERE ID = 1

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	SET @TotalSales = 0

	IF @DisposalStatusID = 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN
			
			SELECT @FADisposalsSaleSeqID = FADisposalsSaleSeqID 
				FROM FAParameter
			WHERE ID = 1
				
			IF @FADisposalsSaleSeqID IS NULL 
			BEGIN

				SET @ErrorMessage = 'Fixed Asset Disposal Sale ID Sequence Is Not Defined In Ledger Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم بيع الاصول الثابتة غير معرف فى متغيرات المالية'
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			EXECUTE SysSequences_GenerateSequence	@FADisposalsSaleSeqID	, 
													@CompanyID				, @DisposalDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			--UPDATE FADisposalsSales
			UPDATE FADisposalsSales
				SET Code = @Code
			WHERE ID = @ID

		END
		
		--####### Update Data in FADisposalsSaleTrans #######
		UPDATE FADST
			SET FADST.FAStatusID							= FA.FAStatusID									,
				FADST.DepreciationLastDate					= FA.DepreciationLastDate						,
				FADST.FAGroupID 							= FA.FAGroupID 									,
				FADST.AcquisitionAmount 					= FA.AcquisitionAmount 							,
				FADST.AccumulatedAdditions 					= FA.AccumulatedAdditions						,
				FADST.AccumulatedDepreciation  				= FA.AccumulatedDepreciation 					,
				FADST.AccumulatedDepreciationForAcquisition	= FA.AccumulatedDepreciationForAcquisition 		,
				FADST.AccumulatedDepreciationForAdditions  	= FA.AccumulatedDepreciationForAdditions 		,
				FADST.NetBookAmount  						= FA.NetBookAmount 
			FROM FADisposalsSaleTrans FADST 
					INNER JOIN FATable FA ON FADST.FAID = FA.ID
		WHERE FADST.FADisposalSaleID = @ID

		-- #### ### ### Calculat Profit Loss ### ### ### --
		DECLARE FADisposalsSaleTrans CURSOR FOR
			SELECT  FDST.ID										, FDST.FAID									,
					FAT.Code									, FAT.FAStatusID							,
					FAT.FACompanyID								,
					FAT.OrgID									, Org.OrgCategoryID							,
					FAT.EmpID									, FAT.ProjectID								,
					FAT.SiteID									, FAT.StoreID								,
					FAT.AcquisitionAmount						, FAT.AccumulatedAdditions					,
					FAT.AccumulatedDepreciation					, FAT.AccumulatedDepreciationForAcquisition	,
					FAT.AccumulatedDepreciationForAdditions		, FAT.NetBookAmount							, 
					ISNULL(FAT.StopDepreciationFlag , 0)		, FAT.DepreciationLastDate					,
					FAT.AtServiceDate							,
					FDST.SaleAmount								, FDST.SaleAmount - FAT.NetBookAmount		,
					FDST.TaxGroupID								, ISNULL(InclusiveTax , 0)					,
					ISNULL(ManualTaxCalculation , 0)			, TaxAmount
				FROM FADisposalsSaleTrans FDST
						INNER JOIN FATable FAT ON FDST.FAID = FAT.ID
						LEFT JOIN HrOrganizations Org ON FAT.OrgID = Org.ID
					WHERE FDST.FADisposalSaleID = @ID

		OPEN FADisposalsSaleTrans

		FETCH NEXT FROM FADisposalsSaleTrans INTO	@DisposalsSaleTransID					, @FAID										,
													@FACode									, @FAStatusID								,
													@FACompanyID							, 
													@OrgID									, @OrgCategoryID							,
													@EmpID									, @ProjectID								, 
													@SiteID									, @StoreID									, 
													@AcquisitionAmount						, @AccumulatedAdditions						,
													@AccumulatedDepreciation				, @AccumulatedDepreciationForAcquisition	,
													@AccumulatedDepreciationForAdditions	, @NetBookAmount							, 
													@StopDepreciationFlag					, @DepreciationLastDate						,
													@AtServiceDate							,
													@SaleAmount								, @ProfitLossAmount							,
													@TaxGroupID								, @InclusiveTax								,
													@ManualTaxCalculation					, @TaxAmount

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ValidateCheck	= 1
			SET @ValidateNote	= ''

			IF @FAStatusID NOT IN ('Acquired' , 'Depreciated')
			BEGIN
			
				SET @ErrorMessage	= ' FA Status must be Acquired or Depreciated, Status is : ' + @FAStatusID
				
				IF @LanguageID = 2
					SET @ErrorMessage	= 'حالة الاصل الثابت يجب ان تكون مكتسبة او مهلكة'

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)
						
			END

			IF CONVERT(DATE , @DisposalDate)	<> ISNULL(DATEADD(DAY , 1 , CONVERT(DATE , @DepreciationLastDate)) , CONVERT(DATE , @AtServiceDate))
				AND @MinimumValue				< @NetBookAmount
				AND @AutomaticDepreciation		= 0
				AND @StopDepreciationFlag		= 0
			BEGIN
			
				SET @ErrorMessage	= ' Last depreciation date must be less than the addition date by one day '
				
				IF @LanguageID = 2
					SET @ErrorMessage	= 'تاريخ اخر اهلاك يجب ان يكون اقل من تاريخ الاضافه بيوم واحد'

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

			END

			-- ## ## ##	## ## ## --
	
			EXECUTE Dimensions_ValidateRecordByReference	@DimensionID			OUTPUT	,
															@OrgID							, @OrgCategoryID			,
															@EmpID							, @ProjectID				, 
															@FAID							, NULL						,
															@SiteID							, @StoreID					, 
															NULL							,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															100								, 0							,
															0								,
															0								, NULL						,
															0								, 0							,
															0								, 0							,
															NULL							, NULL						,
															NULL							,
															NULL							, 
															'FADisposalsSaleTrans'			, @DisposalsSaleTransID	,
															0								, 0							,
															'FADisposalsSales'				, @ID						,
															'FADisposalsSaleTrans'			, @DisposalsSaleTransID		,
															@UserID							, @DisposalDate				,
															0								,
															@FACompanyID					, @UserID					,
															@LanguageID						, @ErrorMessage	OUTPUT

			-- ## ## ##	## ## ## --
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

			END

			IF @TaxGroupID IS NULL
			BEGIN

				SET @InclusiveTax			= 0
				SET @ManualTaxCalculation	= 0
				SET @TaxAmount				= 0

			END
	
			IF @InclusiveTax = 0
			BEGIN
		
				IF(ISNULL(@SaleAmount , -1 ) <= 0)
					SET @SaleAmount = 0
					
				SET @SaleAmount			= DBO.Currency_GetRoundedValue(@SaleAmount , @MainCurrencyID , 6)
		
				SET @SaleAmountAfterTax	= @SaleAmount

			END
			ELSE IF @InclusiveTax = 1
			BEGIN

				SET @SaleAmountAfterTax	= @SaleAmount
				
			END

			UPDATE FADisposalsSaleTrans
				SET	AcquisitionAmount						= @AcquisitionAmount						, 
					AccumulatedAdditions					= @AccumulatedAdditions						,
					AccumulatedDepreciation					= @AccumulatedDepreciation					, 
					AccumulatedDepreciationForAcquisition	= @AccumulatedDepreciationForAcquisition	,
					AccumulatedDepreciationForAdditions		= @AccumulatedDepreciationForAdditions		, 
					NetBookAmount							= @NetBookAmount							, 
					DepreciationLastDate					= @DepreciationLastDate						, 
					ProfitLossAmount						= @ProfitLossAmount							,
					TaxGroupID								= @TaxGroupID								,
					InclusiveTax							= @InclusiveTax								,
					ManualTaxCalculation					= @ManualTaxCalculation						,
					TaxAmount								= @TaxAmount								,
					SaleAmountAfterTax						= @SaleAmountAfterTax						,
					ValidateCheck							= @ValidateCheck							,
					ValidateNote							= @ValidateNote						
			WHERE ID = @DisposalsSaleTransID
			
			SET @TotalSales = @TotalSales + @SaleAmount
			
			FETCH NEXT FROM FADisposalsSaleTrans INTO	@DisposalsSaleTransID					, @FAID										,
														@FACode									, @FAStatusID								,
														@FACompanyID							, 
														@OrgID									, @OrgCategoryID							,
														@EmpID									, @ProjectID								, 
														@SiteID									, @StoreID									, 
														@AcquisitionAmount						, @AccumulatedAdditions						,
														@AccumulatedDepreciation				, @AccumulatedDepreciationForAcquisition	,
														@AccumulatedDepreciationForAdditions	, @NetBookAmount							, 
														@StopDepreciationFlag					, @DepreciationLastDate						,
														@AtServiceDate							,
														@SaleAmount								, @ProfitLossAmount							,
														@TaxGroupID								, @InclusiveTax								,
														@ManualTaxCalculation					, @TaxAmount

		END
		
		CLOSE FADisposalsSaleTrans
		DEALLOCATE FADisposalsSaleTrans
		
		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FADisposalsSales'	, @ID		, NULL			,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID
		
		SELECT  @TotalSales				= ISNULL(SUM(SaleAmount)			, 0)	,
				@TaxAmount				= ISNULL(SUM(TaxAmount)				, 0)	,
				@SaleAmountAfterTax		= ISNULL(SUM(SaleAmountAfterTax)	, 0)
			FROM FADisposalsSaleTrans
		WHERE FADisposalSaleID = @ID

		IF ABS(@TotalSales)		< 0.0000001 SET @TotalSales = 0
		SET @TotalSales			= CAST (@TotalSales AS NUMERIC(18,6))

		SET @TaxAmount			= DBO.Currency_GetRoundedValue(@TaxAmount			, @MainCurrencyID	, -1)
		SET @SaleAmountAfterTax	= DBO.Currency_GetRoundedValue(@SaleAmountAfterTax	, @MainCurrencyID	, -1)

		UPDATE FADisposalsSaleTrans
			SET AmountToWordEn	= DBO.NumberToText_En(SaleAmountAfterTax , @MainCurrencyID)			,
				AmountToWordAr	= DBO.NumberToText_Ar(SaleAmountAfterTax , @MainCurrencyID)	
		WHERE FADisposalSaleID = @ID

		UPDATE FADisposalsSales
			SET NetTotal			= @TotalSales			,
				TotalTax			= @TaxAmount			,
				NetTotalAfterTax	= @SaleAmountAfterTax
		WHERE ID = @ID
		
	END

END


-- SQL_STORED_PROCEDURE FADisposalsSales_CreateAutomatic
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsSales_CreateAutomatic]
	@DisposalsSalesID			INT			OUTPUT	, @DisposalDate				DATE					,
	@AccountTypeID				VARCHAR(50)			, @AccountCode				VARCHAR(50)				,
	@AccountID					INT					, @DeductionTypeID			INT						,
	@DescriptionEn				NVARCHAR(255)		, @DescriptionAr			NVARCHAR(255)			,
	@Temp1						INT					, @Temp2					INT						,
	@Temp3						INT					, @Temp4					INT						,
	@Temp5						INT					, @Temp6					INT						,
	@Temp7						INT					, @Temp8					INT						,
	@Temp9						INT					,
	@ReferenceTableName			NVARCHAR(255)		, @ReferenceTableRecordID	INT						,
	@CompanyID					INT					, @UserID					INT						,
	@LanguageID					INT					, @ErrorMessage				VARCHAR(250)	OUTPUT	
AS	
BEGIN

	DECLARE @CustPostingProfileID			INT			DECLARE @VendPostingProfileID		INT
	DECLARE @PaymentTermID					INT			DECLARE @TaxGroupID					INT
	
	IF @AccountTypeID = 'Customer'
	BEGIN

		SELECT	@CustPostingProfileID	= CustPostingProfileID	,
				@PaymentTermID			= PaymentTermID			,
				@TaxGroupID				= TaxGroupID
			FROM CustTable 
		WHERE ID = @AccountID

	END

	ELSE IF @AccountTypeID = 'Vendor'
	BEGIN

		SELECT	@VendPostingProfileID	= VendPostingProfileID	,
				@PaymentTermID			= PaymentTermID			,
				@TaxGroupID				= TaxGroupID
			FROM VendTable 
		WHERE ID = @AccountID

	END
	ELSE IF @AccountTypeID = 'Employee'
	BEGIN

		SELECT	@TaxGroupID	= TaxGroupID
			FROM HrEmpTable 
		WHERE ID = @AccountID

	END

	SET @DescriptionEn		= 'Automatic Fixed Assets Sale To : '	+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')
	SET @DescriptionAr		= 'بيع الاصول الثابته تلقائيا لـ : '	+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')

	INSERT INTO FADisposalsSales
		(	CompanyID				, Code					, DisposalDate			, DisposalStatusID			, 
			DescriptionEn			, DescriptionAr			, NetTotal				, TotalTax					, NetTotalAfterTax	,
			AccountTypeID			, AccountCode			, AccountID				, 
			CustPostingProfileID	, VendPostingProfileID	, PaymentTermID			, TaxGroupID				,
			DeductionTypeID			, LedgerVoucherID		, ReferenceTableName	, ReferenceTableRecordID	, 
			CreatedUser				, CreatedDate			, PostedUser			, PostedDate				, Note				)
	VALUES
		(	@CompanyID				, '****'				, @DisposalDate			, 'Created'					, 
			@DescriptionEn			, @DescriptionAr		, 0						, 0							, 0					,
			@AccountTypeID			, @AccountCode			, @AccountID			, 
			@CustPostingProfileID	, @VendPostingProfileID	, @PaymentTermID		, @TaxGroupID				,
			@DeductionTypeID		, NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, 
			@UserID					, GETDATE()				, NULL					, NULL						, NULL				)

	SET @DisposalsSalesID = SCOPE_IDENTITY()

	IF @DisposalsSalesID IS NULL
	BEGIN

		SET @ErrorMessage = ' Fixed Assets Disposal Sales is not genereate '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لم يتم انشاء بيع اصول ثابتة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	EXECUTE FADisposalsSales_Create NULL , @DisposalsSalesID , @CompanyID , @UserID , @LanguageID

END


-- SQL_STORED_PROCEDURE FADisposalsSales_CreateVoucher
CREATE PROCEDURE [dbo].[FADisposalsSales_CreateVoucher] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FADisposalSaleID							INT					DECLARE @DisposalSaleCode							VARCHAR(50)
	DECLARE @DescriptionEn								VARCHAR(250)		DECLARE @DescriptionAr								VARCHAR(250)
	DECLARE	@AccountID									INT					DECLARE	@AccountCode								VARCHAR(50)
	DECLARE	@AccountTypeID								VARCHAR(50)			
	
	DECLARE	@CustPostingProfileID						INT					DECLARE	@VendPostingProfileID						INT
	DECLARE	@PaymentTermID								INT
		
	DECLARE	@DeductionTypeID							INT					DECLARE	@PostingProfileID							INT			
	DECLARE	@DisposalDate								DATE				DECLARE @DisposalStatusID							VARCHAR(50)	

	DECLARE @EmpID										INT					DECLARE @OrgID										INT
	DECLARE @PositionID									INT

	DECLARE	@TransCompanyID								INT					DECLARE	@EmpTransID									INT

	DECLARE @JournalNameID								INT
	DECLARE @VoucherDate								DATE				DECLARE @VoucherID									VARCHAR(50)
	DECLARE	@MainCurrencyID								VARCHAR(4)			DECLARE @CurrencyID									VARCHAR(4)
	
	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID						INT
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate								DATE
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate								DATE
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans							INT
		
	DECLARE	@FADisposalSaleTransID						INT
	DECLARE @FAID										INT					DECLARE	@FACode										VARCHAR(50)
	DECLARE @FAGroupID									INT					DECLARE	@FACompanyID								INT
	DECLARE @FAStatusID									VARCHAR(50)			DECLARE @FAStatusID_C								VARCHAR(50)

	DECLARE	@AcquisitionAmount							DECIMAL(18,6)		DECLARE	@AcquisitionAmount_C						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions						DECIMAL(18,6)		DECLARE	@AccumulatedAdditions_C						DECIMAL(18,6)
	DECLARE @DepreciationLastDate						DATE				DECLARE @DepreciationLastDate_C						DATE
	DECLARE	@AccumulatedDepreciation					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation_C					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAcquisition_C	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions_C		DECIMAL(18,6)
	DECLARE	@NetBookAmount								DECIMAL(18,6)		DECLARE	@NetBook_C									DECIMAL(18,6)
	DECLARE	@ProfitLossAmount							DECIMAL(18,6)

	DECLARE	@SaleAmount									DECIMAL(18,6)		DECLARE @NetTotalAfterTax							DECIMAL(18,6)
		
	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT					INT
		
	DECLARE @LedgerAccountID							INT					DECLARE @OffsetLedgerAccountID						INT

	DECLARE @Note										VARCHAR(250)	
	
	DECLARE @FADepreciationID							INT					DECLARE	@MinimumValue								DECIMAL(18,6)
	DECLARE @AutomaticDepreciation						BIT					DECLARE @DepreciationDate							DATE

	DECLARE	@TransCount									INT					DECLARE @ErrorMessage								VARCHAR(250)
	
	SELECT	@FADisposalSaleID		= ID					, @DisposalSaleCode		= Code					,
			@DescriptionAr			= DescriptionAr			, @DescriptionEn		= DescriptionEn			,
			@DisposalDate			= DisposalDate			, @AccountID			= AccountID				,
			@AccountTypeID			= AccountTypeID			, @NetTotalAfterTax		= NetTotalAfterTax		,
			@DisposalStatusID		= DisposalStatusID		, @CustPostingProfileID	= CustPostingProfileID	,
			@CustPostingProfileID	= CustPostingProfileID	, @VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID			= PaymentTermID			, @DeductionTypeID		= DeductionTypeID		,
			@VoucherID				= LedgerVoucherID
		FROM FADisposalsSales
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FADisposalsSales'
	
	SET	@ReferenceTableRecordID = @ID 
	SET @TransCompanyID			= @CompanyID

	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		-- ###### Validate Transaction #######
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FADisposalsSaleTrans
		WHERE FADisposalSaleID	= @FADisposalSaleID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'Some records were not Validate Please check  the Validate Note in Transaction  '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم التحقق من صحة بعض السجلات يرجى التحقق من (ملاحظة التحقق) في الحركات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END
		-- ###### Validate Transaction #######

		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			SET	@VoucherDate		= @DisposalDate

			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID			= @MainCurrencyID

			SET	@Note				= ''

			SET @ReferenceDocument	= NULL
			SET @ReferenceDate		= NULL 

			SET @CreatedUser		= @UserID
			SET @CreatedDate		= GETDATE()

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT	@JournalNameID = FADisposalsSaleJN
					FROM FAParameter
				WHERE ID = 1

				SELECT @AccountCode = Code 
					FROM Accounts_All
				WHERE AccountTypeID = @AccountTypeID
					AND ID			= @AccountID

				SET @DescriptionAr		= 'بيع الاصول الثابته لـ : '	+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')
			
				SET @DescriptionEn		= 'Fixed Assets Sale To : '		+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')
				
				SET @VoucherID			= @DisposalSaleCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			,						 
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, 
														@CreatedDate		, @CompanyID				, @UserID				,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT
		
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
			
		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN
			
			SET @PostingProfileID	= NULL
			
			IF @AccountTypeID = 'Customer' 
			BEGIN
				
				IF @CustPostingProfileID IS NULL
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage = 'Customer Posting Profile Is Empty'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل العميل فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
	
				SET @PostingProfileID = @CustPostingProfileID

				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Vendor'
			BEGIN
				
				IF @VendPostingProfileID IS NULL
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage = 'Vendor Posting Profile Is Empty'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل المورد فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @PostingProfileID = @VendPostingProfileID

				SET @CustPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				IF @DeductionTypeID IS NULL
				BEGIN
				
					IF @LanguageID = 1
						SET @ErrorMessage = 'Emplyee Deduction Type Is Empty'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'نوع الاقتطاع للموظف فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END	
					
				SET @AccountTypeID = 'Ledger'
							
				SELECT  @EmpID			= ID			,
						@TransCompanyID	= EmpCompanyID	,
						@OrgID			= OrgID			,
						@PositionID		= PositionID
					FROM HrEmpTable
				WHERE ID = @AccountID
				
				IF @NetTotalAfterTax > 0
				BEGIN

					EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						, 
																		@EmpID						, @DisposalDate					,
																		@DescriptionEn				, @DescriptionAr				, 
																		NULL						, @DeductionTypeID				, 
																		'Manual'					, @NetTotalAfterTax				, 
																		@DisposalDate				, 1								,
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
																		@TransCompanyID				, @UserID						, 
																		@LanguageID					, @ErrorMessage			OUTPUT 
				
				END

				EXECUTE HrGenPostingProfiles_GetLedgerAccountID	'Deduction'			, @DeductionTypeID				, 
																NULL				, NULL							,
																NULL				, NULL							,
																@OrgID				, @EmpID						, 
																@PositionID			, @AccountID	OUTPUT			, 
																NULL				, NULL							,
																NULL				, NULL							,
																NULL				, NULL							,
																NULL				, NULL							,
																@TransCompanyID		, @UserID						, 
																@LanguageID			, @ErrorMessage OUTPUT
				
				IF @AccountID IS NULL
				BEGIN

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL

			END
			ELSE
			BEGIN

				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END
			
			IF @AccountTypeID <> 'Employee' AND @NetTotalAfterTax > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, @AccountTypeID		,
															@AccountID				, @NetTotalAfterTax		, 0							, 
															0						, 0						, @CurrencyID				, NULL					,
															@PostingProfileID		, NULL					, 'Debit Transaction'		,
															@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL					,
															NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''					,
															NULL					, @TransCompanyID		, @UserID					, @LanguageID			, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				IF @AccountTypeID = 'Customer' 
				BEGIN

					EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																		@NetTotalAfterTax			, 0							,
																		@NetTotalAfterTax			, 0							,
																		NULL						, 0							,
																		@ID_Journal_Trans			,							
																		@ReferenceTableName			, @ReferenceTableRecordID	,
																		'Journal Trans'				, @ID_Journal_Trans			, 
																		NULL						,
																		0							, ''						,
																		0							, NULL						,
																		@DisposalDate				,
																		0							, @TransCompanyID			,
																		@UserID						, @LanguageID
			
				END
			
			END

			SET @ReferenceTableName	= 'FADisposalsSaleTrans'

			DECLARE FADisposalsSaleTrans CURSOR FOR
				SELECT  FADST.ID						, FADST.DescriptionEn			, FADST.DescriptionAr	, 
						FADST.FAGroupID					, FADST.FAID					, FADST.FAStatusID		, 
						FADST.AcquisitionAmount			, FADST.AccumulatedAdditions	,
						FADST.DepreciationLastDate		, FADST.AccumulatedDepreciation	, 
						FADST.AccumulatedDepreciationForAcquisition						, 
						FADST.AccumulatedDepreciationForAdditions						,
						FADST.NetBookAmount				, FADST.SaleAmount				, FADST.ProfitLossAmount,
						FAT.Code						, FAT.FACompanyID				,
						FAT.FAStatusID					, FAT.DepreciationLastDate		,
						ISNULL(FAT.AcquisitionAmount		, 0)						,
						ISNULL(FAT.AccumulatedAdditions		, 0)						,
						ISNULL(FAT.AccumulatedDepreciation	, 0)						,
						FAT.AccumulatedDepreciationForAcquisition						,
						FAT.AccumulatedDepreciationForAdditions							,
						FAT.NetBookAmount
					FROM FADisposalsSaleTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
				WHERE FADisposalSaleID = @FADisposalSaleID	
		
			OPEN FADisposalsSaleTrans
				
			FETCH NEXT FROM FADisposalsSaleTrans INTO	@FADisposalSaleTransID	, @DescriptionEn				, @DescriptionAr	, 
														@FAGroupID				, @FAID							, @FAStatusID_C		, 
														@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
														@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
														@AccumulatedDepreciationForAcquisition_C				, 
														@AccumulatedDepreciationForAdditions_C					,
														@NetBook_C				, @SaleAmount					, @ProfitLossAmount	,
														@FACode					, @FACompanyID					,
														@FAStatusID				, @DepreciationLastDate			,
														@AcquisitionAmount										,
														@AccumulatedAdditions									,
														@AccumulatedDepreciation								,
														@AccumulatedDepreciationForAcquisition					,
														@AccumulatedDepreciationForAdditions					,
														@NetBookAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableRecordID = @FADisposalSaleTransID
				
				IF @FAStatusID_C								<> @FAStatusID
					OR @DepreciationLastDate_C					<> @DepreciationLastDate
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedAdditions_C					<> @AccumulatedAdditions
					OR @AccumulatedDepreciation_C				<> @AccumulatedDepreciation
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedDepreciationForAcquisition_C	<> @AccumulatedDepreciationForAcquisition
					OR @AccumulatedDepreciationForAdditions_C	<> @AccumulatedDepreciationForAdditions
					OR @NetBook_C								<> @NetBookAmount
				BEGIN
					
					SET @ErrorMessage = 'There Is A Difference Between Saved Records And Current Records For : ' + @FACode
					
					IF @LanguageID = 2
						SET @ErrorMessage =' يوجد اختلاف بين السجلات المحفوظة والسجلات الحالية للكود : '			+ @FACode
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @FAStatusID <> 'Acquired' AND @FAStatusID <> 'Depreciated'
				BEGIN

					SET @ErrorMessage ='Status For :' + @FACode + ' Is : ' + @FAStatusID + ' , Status Must Be Acquired or Depreciated'
					
					IF @LanguageID = 2
						SET @ErrorMessage =' الحالة للكود :' + @FACode + ' هى  : ' + @FAStatusID + ' , والحالة لابد ان تكون اكتسب او مستهلكة'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @NetBookAmount	= @AcquisitionAmount + @AccumulatedAdditions - @AccumulatedDepreciation  + @ProfitLossAmount - @SaleAmount

				SET @NetBookAmount	= DBO.Currency_GetRoundedValue(@NetBookAmount, @CurrencyID, -1)

				IF @NetBookAmount <> 0
				BEGIN

					SET @ErrorMessage = 'NetBook Amount Equal : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , For : '	
												+ @FACode + ' , The NetBook Amount Must Be Equal Zero'
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' صافى النقدى يساوى : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , للكود : '
												+ @FACode + ' وصافى النقدى لابد ان يساوى صفر'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- START
				BEGIN
					
					-- ### ### ### Acquisition ### ### ### -- START
					IF @AcquisitionAmount > 0
					BEGIN
						
						--'Acquisition'
						SET @PostingProfileID = 1

						SET @DescriptionAr = 'عكس قيمة الامتلاك لـ : '			+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition value for : ' + @FACode

						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Acquisition Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب الامتلاك غير معرف ، للاصل : ' + @FACode
							
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				,
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @AcquisitionAmount	,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Additions ### ### ### -- START
					IF @AccumulatedAdditions > 0
					BEGIN
						
						--'Additions'
						SET @PostingProfileID = 2

						SET @DescriptionAr = 'عكس قيمة الاضافات لـ : '		+ @FACode
						SET @DescriptionEn = 'Reverse Addition value for '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Additions Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب الاضافة على الاصول غير معرف ، للاصل : ' + @FACode
							
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @AccumulatedAdditions	,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Depreciation For Acquisition ### ### ### -- START
					IF @AccumulatedDepreciationForAcquisition > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الامتلاك ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition Depreciation value for '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
							
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	@AccumulatedDepreciationForAcquisition			, 0							,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END

					IF @AccumulatedDepreciationForAdditions > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الاضافات ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Addition Depreciation value for : '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
							
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	@AccumulatedDepreciationForAdditions			, 0				,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					SET @ProfitLossAmount	= DBO.Currency_GetRoundedValue(@ProfitLossAmount, @CurrencyID, -1)

					-- ### ### ### Sales ### ### ### -- START
					
					--'Sale'
					SET @PostingProfileID = 5
					
					EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
												NULL					, NULL							,
												NULL					,
												@CompanyID				, @UserID						, @LanguageID			,
												@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT

					IF @ProfitLossAmount < 0
					BEGIN
						
						IF @OffsetLedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Sales Offset Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'الحساب المقابل لبيع الاصول غير معرف ، للاصل : ' + @FACode
							
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						SET @DescriptionAr = 'الخساره من البيع : '	+ @FACode
						SET @DescriptionEn = 'Loss value for '		+ @FACode
						
						SET @ProfitLossAmount = @ProfitLossAmount * -1

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @OffsetLedgerAccountID, 
																	@ProfitLossAmount		, 0						,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
						
						SET @ProfitLossAmount = @ProfitLossAmount * -1

					END

					ELSE IF @ProfitLossAmount > 0
					BEGIN
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Sales Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب بيع الاصول غير معرف ، للاصل : ' + @FACode
							
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						SET @DescriptionAr = 'الربح من البيع : '	+ @FACode
						SET @DescriptionEn = 'Profit value for '	+ @FACode
						
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @ProfitLossAmount		, 
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					END
				
				END
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- END
					  	
				FETCH NEXT FROM FADisposalsSaleTrans INTO	@FADisposalSaleTransID	, @DescriptionEn				, @DescriptionAr	, 
															@FAGroupID				, @FAID							, @FAStatusID_C		, 
															@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
															@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
															@AccumulatedDepreciationForAcquisition_C				, 
															@AccumulatedDepreciationForAdditions_C					,
															@NetBook_C				, @SaleAmount					, @ProfitLossAmount	,
															@FACode					, @FACompanyID					,
															@FAStatusID				, @DepreciationLastDate			,
															@AcquisitionAmount										,
															@AccumulatedAdditions									,
															@AccumulatedDepreciation								,
															@AccumulatedDepreciationForAcquisition					,
															@AccumulatedDepreciationForAdditions					,
															@NetBookAmount

			END

			CLOSE FADisposalsSaleTrans
			DEALLOCATE FADisposalsSaleTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		-- ### ### ### POST ### ### ###
		BEGIN
			
			UPDATE AccountJournalTrans
				SET FADisposal	= 1				,
					FADate		= @DisposalDate
			WHERE AccountJournalID	= @ID_Journal
			  AND VoucherID			= @VoucherID
			  AND AccountTypeID		= 'FA'

			EXECUTE LedgerTaxTransactions_PostAutomatic	'FADisposalsSales'	, @ID		,  @ID_Journal	, 
														@VoucherID			, 'Created'	, 
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

			UPDATE FADisposalsSales
				SET LedgerVoucherID	 = @VoucherID			
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsSales_CreateVoucher_backup
CREATE PROCEDURE [dbo].[FADisposalsSales_CreateVoucher_backup] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FADisposalSaleID							INT					DECLARE @DisposalSaleCode							VARCHAR(50)
	DECLARE @DescriptionEn								VARCHAR(250)		DECLARE @DescriptionAr								VARCHAR(250)
	DECLARE	@AccountID									INT					DECLARE	@AccountCode								VARCHAR(50)
	DECLARE	@AccountTypeID								VARCHAR(50)			
	
	DECLARE	@CustPostingProfileID						INT					DECLARE	@VendPostingProfileID						INT
	DECLARE	@PaymentTermID								INT
		
	DECLARE	@DeductionTypeID							INT					DECLARE	@PostingProfileID							INT			
	DECLARE	@DisposalDate								DATE				DECLARE @DisposalStatusID							VARCHAR(50)	

	DECLARE @EmpID										INT					DECLARE @OrgID										INT
	DECLARE @PositionID									INT

	DECLARE	@TransCompanyID								INT					DECLARE	@EmpTransID									INT

	DECLARE @JournalNameID								INT
	DECLARE @VoucherDate								DATE				DECLARE @VoucherID									VARCHAR(50)
	DECLARE	@MainCurrencyID								VARCHAR(4)			DECLARE @CurrencyID									VARCHAR(4)
	
	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID						INT
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate								DATE
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate								DATE
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans							INT
		
	DECLARE	@FADisposalSaleTransID						INT
	DECLARE @FAID										INT					DECLARE	@FACode										VARCHAR(50)
	DECLARE @FAGroupID									INT					DECLARE	@FACompanyID								INT
	DECLARE @FAStatusID									VARCHAR(50)			DECLARE @FAStatusID_C								VARCHAR(50)

	DECLARE	@AcquisitionAmount							DECIMAL(18,6)		DECLARE	@AcquisitionAmount_C						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions						DECIMAL(18,6)		DECLARE	@AccumulatedAdditions_C						DECIMAL(18,6)
	DECLARE @DepreciationLastDate						DATE				DECLARE @DepreciationLastDate_C						DATE
	DECLARE	@AccumulatedDepreciation					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation_C					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAcquisition_C	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions_C		DECIMAL(18,6)
	DECLARE	@NetBookAmount								DECIMAL(18,6)		DECLARE	@NetBook_C									DECIMAL(18,6)
	DECLARE	@ProfitLossAmount							DECIMAL(18,6)

	DECLARE	@SaleAmount									DECIMAL(18,6)		DECLARE @NetTotalAfterTax							DECIMAL(18,6)
		
	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT					INT
		
	DECLARE @LedgerAccountID							INT					DECLARE @OffsetLedgerAccountID						INT

	DECLARE @Note										VARCHAR(250)	
	
	DECLARE @FADepreciationID							INT					DECLARE	@MinimumValue								DECIMAL(18,6)
	DECLARE @AutomaticDepreciation						BIT					DECLARE @DepreciationDate							DATE

	DECLARE	@TransCount									INT					DECLARE @ErrorMessage								VARCHAR(250)
	
	SELECT	@FADisposalSaleID		= ID					, @DisposalSaleCode		= Code					,
			@DescriptionAr			= DescriptionAr			, @DescriptionEn		= DescriptionEn			,
			@DisposalDate			= DisposalDate			, @AccountID			= AccountID				,
			@AccountTypeID			= AccountTypeID			, @NetTotalAfterTax		= NetTotalAfterTax		,
			@DisposalStatusID		= DisposalStatusID		, @CustPostingProfileID	= CustPostingProfileID	,
			@CustPostingProfileID	= CustPostingProfileID	, @VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID			= PaymentTermID			, @DeductionTypeID		= DeductionTypeID		,
			@VoucherID				= LedgerVoucherID
		FROM FADisposalsSales
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FADisposalsSales'
	
	SET	@ReferenceTableRecordID = @ID 
	SET @TransCompanyID			= @CompanyID

	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		-- ###### Validate Transaction #######
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FADisposalsSaleTrans
		WHERE FADisposalSaleID	= @FADisposalSaleID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'Some records were not Validate Please check  the Validate Note in Transaction  '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم التحقق من صحة بعض السجلات يرجى التحقق من (ملاحظة التحقق) في الحركات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END
		-- ###### Validate Transaction #######

		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			SET	@VoucherDate		= @DisposalDate

			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID			= @MainCurrencyID

			SET	@Note				= ''

			SET @ReferenceDocument	= NULL
			SET @ReferenceDate		= NULL 

			SET @CreatedUser		= @UserID
			SET @CreatedDate		= GETDATE()

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT	@JournalNameID = FADisposalsSaleJN
					FROM FAParameter
				WHERE ID = 1

				SELECT @AccountCode = Code 
					FROM Accounts_All
				WHERE AccountTypeID = @AccountTypeID
					AND ID			= @AccountID

				SET @DescriptionAr		= 'بيع الاصول الثابته لـ : '	+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')
			
				SET @DescriptionEn		= 'Fixed Assets Sale To : '		+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')
				
				SET @VoucherID			= @DisposalSaleCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			,						 
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, 
														@CreatedDate		, @CompanyID				, @UserID				,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT
		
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
			
		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN
			
			SET @PostingProfileID	= NULL
			
			IF @AccountTypeID = 'Customer' 
			BEGIN
				
				IF @CustPostingProfileID IS NULL
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage = 'Customer Posting Profile Is Empty'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل العميل فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
	
				SET @PostingProfileID = @CustPostingProfileID

				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Vendor'
			BEGIN
				
				IF @VendPostingProfileID IS NULL
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage = 'Vendor Posting Profile Is Empty'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل المورد فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @PostingProfileID = @VendPostingProfileID

				SET @CustPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				IF @DeductionTypeID IS NULL
				BEGIN
				
					IF @LanguageID = 1
						SET @ErrorMessage = 'Emplyee Deduction Type Is Empty'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'نوع الاقتطاع للموظف فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END	
					
				SET @AccountTypeID = 'Ledger'
							
				SELECT  @EmpID			= ID			,
						@TransCompanyID	= EmpCompanyID	,
						@OrgID			= OrgID			,
						@PositionID		= PositionID
					FROM HrEmpTable
				WHERE ID = @AccountID
				
				IF @NetTotalAfterTax > 0
				BEGIN

					EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						, 
																		@EmpID						, @DisposalDate					,
																		@DescriptionEn				, @DescriptionAr				, 
																		NULL						, @DeductionTypeID				, 
																		'Manual'					, @NetTotalAfterTax				, 
																		@DisposalDate				, 1								,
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
																		@TransCompanyID				, @UserID						, 
																		@LanguageID					, @ErrorMessage			OUTPUT 
				
				END

				EXECUTE HrGenPostingProfiles_GetLedgerAccountID	'Deduction'			, @DeductionTypeID				, 
																NULL				, NULL							,
																NULL				, NULL							,
																@OrgID				, @EmpID						, 
																@PositionID			, @AccountID	OUTPUT			, 
																NULL				, NULL							,
																NULL				, NULL							,
																NULL				, NULL							,
																NULL				, NULL							,
																@TransCompanyID		, @UserID						, 
																@LanguageID			, @ErrorMessage OUTPUT
				
				IF @AccountID IS NULL
				BEGIN

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL

			END
			ELSE
			BEGIN

				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END
			
			IF @AccountTypeID <> 'Employee' AND @NetTotalAfterTax > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, @AccountTypeID		,
															@AccountID				, @NetTotalAfterTax		, 0							, 
															0						, 0						, @CurrencyID				, NULL					,
															@PostingProfileID		, NULL					, 'Debit Transaction'		,
															@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL					,
															NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''					,
															NULL					, @TransCompanyID		, @UserID					, @LanguageID			, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				IF @AccountTypeID = 'Customer' 
				BEGIN

					EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																		@NetTotalAfterTax			, 0							,
																		@NetTotalAfterTax			, 0							,
																		NULL						, 0							,
																		@ID_Journal_Trans			,							
																		@ReferenceTableName			, @ReferenceTableRecordID	,
																		'Journal Trans'				, @ID_Journal_Trans			, 
																		NULL						,
																		0							, ''						,
																		0							, NULL						,
																		@DisposalDate				,
																		0							, @TransCompanyID			,
																		@UserID						, @LanguageID
			
				END
			
			END

			SET @ReferenceTableName	= 'FADisposalsSaleTrans'

			DECLARE FADisposalsSaleTrans CURSOR FOR
				SELECT  FADST.ID						, FADST.DescriptionEn			, FADST.DescriptionAr	, 
						FADST.FAGroupID					, FADST.FAID					, FADST.FAStatusID		, 
						FADST.AcquisitionAmount			, FADST.AccumulatedAdditions	,
						FADST.DepreciationLastDate		, FADST.AccumulatedDepreciation	, 
						FADST.AccumulatedDepreciationForAcquisition						, 
						FADST.AccumulatedDepreciationForAdditions						,
						FADST.NetBookAmount				, FADST.SaleAmount				, FADST.ProfitLossAmount,
						FAT.Code						, FAT.FACompanyID				,
						FAT.FAStatusID					, FAT.DepreciationLastDate		,
						ISNULL(FAT.AcquisitionAmount		, 0)						,
						ISNULL(FAT.AccumulatedAdditions		, 0)						,
						ISNULL(FAT.AccumulatedDepreciation	, 0)						,
						FAT.AccumulatedDepreciationForAcquisition						,
						FAT.AccumulatedDepreciationForAdditions							,
						FAT.NetBookAmount
					FROM FADisposalsSaleTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
				WHERE FADisposalSaleID = @FADisposalSaleID	
		
			OPEN FADisposalsSaleTrans
				
			FETCH NEXT FROM FADisposalsSaleTrans INTO	@FADisposalSaleTransID	, @DescriptionEn				, @DescriptionAr	, 
														@FAGroupID				, @FAID							, @FAStatusID_C		, 
														@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
														@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
														@AccumulatedDepreciationForAcquisition_C				, 
														@AccumulatedDepreciationForAdditions_C					,
														@NetBook_C				, @SaleAmount					, @ProfitLossAmount	,
														@FACode					, @FACompanyID					,
														@FAStatusID				, @DepreciationLastDate			,
														@AcquisitionAmount										,
														@AccumulatedAdditions									,
														@AccumulatedDepreciation								,
														@AccumulatedDepreciationForAcquisition					,
														@AccumulatedDepreciationForAdditions					,
														@NetBookAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableRecordID = @FADisposalSaleTransID
				
				IF @FAStatusID_C								<> @FAStatusID
					OR @DepreciationLastDate_C					<> @DepreciationLastDate
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedAdditions_C					<> @AccumulatedAdditions
					OR @AccumulatedDepreciation_C				<> @AccumulatedDepreciation
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedDepreciationForAcquisition_C	<> @AccumulatedDepreciationForAcquisition
					OR @AccumulatedDepreciationForAdditions_C	<> @AccumulatedDepreciationForAdditions
					OR @NetBook_C								<> @NetBookAmount
				BEGIN
					
					SET @ErrorMessage = 'There Is A Difference Between Saved Records And Current Records For : ' + @FACode
					
					IF @LanguageID = 2
						SET @ErrorMessage =' يوجد اختلاف بين السجلات المحفوظة والسجلات الحالية للكود : '			+ @FACode
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @FAStatusID <> 'Acquired' AND @FAStatusID <> 'Depreciated'
				BEGIN

					SET @ErrorMessage ='Status For :' + @FACode + ' Is : ' + @FAStatusID + ' , Status Must Be Acquired or Depreciated'
					
					IF @LanguageID = 2
						SET @ErrorMessage =' الحالة للكود :' + @FACode + ' هى  : ' + @FAStatusID + ' , والحالة لابد ان تكون اكتسب او مستهلكة'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @NetBookAmount	= @AcquisitionAmount + @AccumulatedAdditions - @AccumulatedDepreciation  + @ProfitLossAmount - @SaleAmount

				SET @NetBookAmount	= DBO.Currency_GetRoundedValue(@NetBookAmount, @CurrencyID, -1)

				IF @NetBookAmount <> 0
				BEGIN

					SET @ErrorMessage = 'NetBook Amount Equal : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , For : '	
												+ @FACode + ' , The NetBook Amount Must Be Equal Zero'
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' صافى النقدى يساوى : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , للكود : '
												+ @FACode + ' وصافى النقدى لابد ان يساوى صفر'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- START
				BEGIN
					
					-- ### ### ### Acquisition ### ### ### -- START
					IF @AcquisitionAmount > 0
					BEGIN
						
						--'Acquisition'
						SET @PostingProfileID = 1

						SET @DescriptionAr = 'عكس قيمة الامتلاك لـ : '			+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition value for : ' + @FACode

						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Acquisition Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب الامتلاك غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				,
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @AcquisitionAmount	,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Additions ### ### ### -- START
					IF @AccumulatedAdditions > 0
					BEGIN
						
						--'Additions'
						SET @PostingProfileID = 2

						SET @DescriptionAr = 'عكس قيمة الاضافات لـ : '		+ @FACode
						SET @DescriptionEn = 'Reverse Addition value for '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Additions Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب الاضافة على الاصول غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @AccumulatedAdditions	,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Depreciation For Acquisition ### ### ### -- START
					IF @AccumulatedDepreciationForAcquisition > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الامتلاك ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition Depreciation value for '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	@AccumulatedDepreciationForAcquisition			, 0							,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END

					IF @AccumulatedDepreciationForAdditions > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الاضافات ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Addition Depreciation value for : '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	@AccumulatedDepreciationForAdditions			, 0				,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					SET @ProfitLossAmount	= DBO.Currency_GetRoundedValue(@ProfitLossAmount, @CurrencyID, -1)

					-- ### ### ### Sales ### ### ### -- START
					
					--'Sale'
					SET @PostingProfileID = 5
					
					IF @ProfitLossAmount < 0
					BEGIN
						
						SET @DescriptionAr = 'الخساره من البيع : '	+ @FACode
						SET @DescriptionEn = 'Loss value for '			+ @FACode
						
						SET @ProfitLossAmount = @ProfitLossAmount * -1

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @OffsetLedgerAccountID, 
																	@ProfitLossAmount		, 0						,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
						
						SET @ProfitLossAmount = @ProfitLossAmount * -1

					END

					ELSE IF @ProfitLossAmount > 0
					BEGIN

						SET @DescriptionAr = 'الربح من البيع : '	+ @FACode
						SET @DescriptionEn = 'Profit value for '	+ @FACode
						
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @ProfitLossAmount		, 
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					END
				
				END
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- END
					  	
				FETCH NEXT FROM FADisposalsSaleTrans INTO	@FADisposalSaleTransID	, @DescriptionEn				, @DescriptionAr	, 
															@FAGroupID				, @FAID							, @FAStatusID_C		, 
															@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
															@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
															@AccumulatedDepreciationForAcquisition_C				, 
															@AccumulatedDepreciationForAdditions_C					,
															@NetBook_C				, @SaleAmount					, @ProfitLossAmount	,
															@FACode					, @FACompanyID					,
															@FAStatusID				, @DepreciationLastDate			,
															@AcquisitionAmount										,
															@AccumulatedAdditions									,
															@AccumulatedDepreciation								,
															@AccumulatedDepreciationForAcquisition					,
															@AccumulatedDepreciationForAdditions					,
															@NetBookAmount

			END

			CLOSE FADisposalsSaleTrans
			DEALLOCATE FADisposalsSaleTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		-- ### ### ### POST ### ### ###
		BEGIN
			
			UPDATE AccountJournalTrans
				SET FADisposal	= 1				,
					FADate		= @DisposalDate
			WHERE AccountJournalID	= @ID_Journal
			  AND VoucherID			= @VoucherID
			  AND AccountTypeID		= 'FA'

			EXECUTE LedgerTaxTransactions_PostAutomatic	'FADisposalsSales'	, @ID		,  @ID_Journal	, 
														@VoucherID			, 'Created'	, 
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID 

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

			UPDATE FADisposalsSales
				SET LedgerVoucherID	 = @VoucherID			
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsSales_Delete
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsSales_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END



-- SQL_STORED_PROCEDURE FADisposalsSales_FinalApprove
CREATE PROCEDURE [dbo].[FADisposalsSales_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FADisposalSaleID							INT					DECLARE @DisposalSaleCode							VARCHAR(50)
	DECLARE @SalesInvoiceNoSeqID						INT					DECLARE @InvoiceNo									VARCHAR(50)

	DECLARE @DescriptionEn								VARCHAR(250)		DECLARE @DescriptionAr								VARCHAR(250)
	DECLARE	@AccountID									INT					DECLARE	@AccountCode								VARCHAR(50)
	DECLARE	@AccountTypeID								VARCHAR(50)			
	
	DECLARE	@CustPostingProfileID						INT					DECLARE	@VendPostingProfileID						INT
	DECLARE	@PaymentTermID								INT
		
	DECLARE	@DeductionTypeID							INT					DECLARE	@PostingProfileID							INT			
	DECLARE	@DisposalDate								DATE				DECLARE @DisposalStatusID							VARCHAR(50)	

	DECLARE @EmpID										INT					DECLARE @OrgID										INT
	DECLARE @PositionID									INT

	DECLARE	@TransCompanyID								INT					DECLARE	@EmpTransID									INT

	DECLARE @JournalNameID								INT
	DECLARE @VoucherDate								DATE				DECLARE @VoucherID									VARCHAR(50)
	DECLARE	@MainCurrencyID								VARCHAR(4)			DECLARE @CurrencyID									VARCHAR(4)
	
	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID						INT
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate								DATE
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate								DATE
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans							INT
		
	DECLARE	@FADisposalSaleTransID						INT
	DECLARE @FAID										INT					DECLARE	@FACode										VARCHAR(50)
	DECLARE @FAGroupID									INT					DECLARE	@FACompanyID								INT
	DECLARE @FAStatusID									VARCHAR(50)			DECLARE @FAStatusID_C								VARCHAR(50)

	DECLARE	@AcquisitionAmount							DECIMAL(18,6)		DECLARE	@AcquisitionAmount_C						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions						DECIMAL(18,6)		DECLARE	@AccumulatedAdditions_C						DECIMAL(18,6)
	DECLARE @DepreciationLastDate						DATE				DECLARE @DepreciationLastDate_C						DATE
	DECLARE	@AccumulatedDepreciation					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation_C					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAcquisition_C	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions_C		DECIMAL(18,6)
	DECLARE	@NetBookAmount								DECIMAL(18,6)		DECLARE	@NetBook_C									DECIMAL(18,6)
	DECLARE	@ProfitLossAmount							DECIMAL(18,6)

	DECLARE	@SaleAmount									DECIMAL(18,6)		DECLARE @NetTotalAfterTax							DECIMAL(18,6)
		
	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT					INT
		
	DECLARE @Note										VARCHAR(250)	
	
	DECLARE @FADepreciationID							INT					DECLARE	@MinimumValue								DECIMAL(18,6)
	DECLARE @AutomaticDepreciation						BIT					DECLARE @DepreciationDate							DATE

	DECLARE	@TransCount									INT					DECLARE @ErrorMessage								VARCHAR(250)
	
	SELECT	@FADisposalSaleID		= ID					, @DisposalSaleCode		= Code					,
			@DescriptionAr			= DescriptionAr			, @DescriptionEn		= DescriptionEn			,
			@DisposalDate			= DisposalDate			, @AccountID			= AccountID				,
			@AccountTypeID			= AccountTypeID			, @NetTotalAfterTax		= NetTotalAfterTax		,
			@DisposalStatusID		= DisposalStatusID		, @CustPostingProfileID	= CustPostingProfileID	,
			@CustPostingProfileID	= CustPostingProfileID	, @VendPostingProfileID	= VendPostingProfileID	,
			@PaymentTermID			= PaymentTermID			, @DeductionTypeID		= DeductionTypeID		,
			@VoucherID				= LedgerVoucherID		, @InvoiceNo			= InvoiceNo
		FROM FADisposalsSales
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FADisposalsSales'
	SET	@ReferenceTableRecordID = @ID 
	SET @TransCompanyID			= @CompanyID

	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		-- ###### Validate Transaction #######
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FADisposalsSaleTrans
		WHERE FADisposalSaleID	= @FADisposalSaleID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'Some records were not Validate Please check  the Validate Note in Transaction  '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم التحقق من صحة بعض السجلات يرجى التحقق من (ملاحظة التحقق) في الحركات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END
		-- ###### Validate Transaction #######

		SELECT	@JournalNameID			= FADisposalsSaleJN					,
				@MinimumValue			= MinimumValue						,
				@AutomaticDepreciation	= ISNULL(AutomaticDepreciation, 0)	,
				@SalesInvoiceNoSeqID	= SalesInvoiceNoSeqID
			FROM FAParameter
		WHERE ID = 1

		IF @AutomaticDepreciation = 1
		BEGIN

			SET @FADepreciationID = NULL
			SET @DepreciationDate = DATEADD(DAY , -1 , CONVERT(DATE , @DisposalDate))

			DECLARE FADisposalsSaleTrans CURSOR FOR
				SELECT  FADST.ID , FADST.FAID , FADST.DescriptionEn , FADST.DescriptionAr
					FROM FADisposalsSaleTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
						WHERE FADisposalSaleID				= @FADisposalSaleID
						  AND CONVERT(DATE,@DisposalDate)	> ISNULL((DATEADD(DAY , 1 , CONVERT(DATE, FAT.DepreciationLastDate))), CONVERT(DATE, FAT.AtServiceDate))
						  AND @MinimumValue					< FAT.NetBookAmount
						  AND FAT.StopDepreciationFlag		= 0

			OPEN FADisposalsSaleTrans

			FETCH NEXT FROM FADisposalsSaleTrans INTO @FADisposalSaleTransID , @FAID , @DescriptionEn , @DescriptionAr

			WHILE @@FETCH_STATUS = 0
			BEGIN

				EXECUTE FADepreciations_CreateAutomatic	@FADepreciationID	OUTPUT	,
														@FAID						, @DepreciationDate			,
														@DescriptionEn				, @DescriptionAr			,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														'FADisposalsSales'			, @ID						,
														'FADisposalsSaleTrans'		, @FADisposalSaleTransID	,
														@CompanyID					, @UserID					,
														@LanguageID					, @ErrorMessage		OUTPUT

				FETCH NEXT FROM FADisposalsSaleTrans INTO @FADisposalSaleTransID , @FAID , @DescriptionEn , @DescriptionAr

			END

			CLOSE FADisposalsSaleTrans
			DEALLOCATE FADisposalsSaleTrans

			IF @FADepreciationID IS NOT NULL
			BEGIN
			
				EXECUTE FADepreciations_Calculate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FirstApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_Validate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FinalApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				
				UPDATE FADST
					SET FADST.FAStatusID							= FA.FAStatusID									,
						FADST.DepreciationLastDate					= FA.DepreciationLastDate						,
						FADST.FAGroupID 							= FA.FAGroupID 									,
						FADST.AcquisitionAmount 					= FA.AcquisitionAmount 							,
						FADST.AccumulatedAdditions 					= FA.AccumulatedAdditions						,
						FADST.AccumulatedDepreciation  				= FA.AccumulatedDepreciation 					,
						FADST.AccumulatedDepreciationForAcquisition	= FA.AccumulatedDepreciationForAcquisition 		,
						FADST.AccumulatedDepreciationForAdditions  	= FA.AccumulatedDepreciationForAdditions 		,
						FADST.NetBookAmount  						= FA.NetBookAmount								,
						FADST.ProfitLossAmount						= FADST.SaleAmount - FA.NetBookAmount
					FROM FADisposalsSaleTrans FADST 
							INNER JOIN FATable FA ON FADST.FAID = FA.ID
				WHERE FADST.FADisposalSaleID = @ID

				EXECUTE FADisposalsSales_Validate NULL , @ID , @CompanyID , @UserID , @LanguageID
			
			END

		END

		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			SET	@VoucherDate		= @DisposalDate

			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID			= @MainCurrencyID

			SET	@Note				= ''

			SET @ReferenceDocument	= NULL
			SET @ReferenceDate		= NULL

			SET @CreatedUser		= @UserID
			SET @CreatedDate		= GETDATE()

			IF @SalesInvoiceNoSeqID IS NOT NULL
				AND LTRIM(RTRIM(ISNULL(@InvoiceNo , ''))) = ''
			BEGIN
			
				EXECUTE SysSequences_GenerateSequence_NEW	@SalesInvoiceNoSeqID		, @VoucherDate				,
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

				SELECT @AccountCode = Code 
					FROM Accounts_All
				WHERE AccountTypeID = @AccountTypeID
					AND ID			= @AccountID

				SET @DescriptionAr		= 'بيع الاصول الثابته لـ : '	+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')

				SET @DescriptionEn		= 'Fixed Assets Sale To : '		+ @AccountCode + ' ' + ISNULL(@DescriptionAr , ' ')

				SET @VoucherID			= @DisposalSaleCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			,
														@DescriptionAr		, @DescriptionEn			,
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, 
														@CreatedDate		, @CompanyID				, @UserID				,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT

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

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN

			SET @PostingProfileID	= NULL

			IF @AccountTypeID = 'Customer' 
			BEGIN

				IF @CustPostingProfileID IS NULL
				BEGIN

					SET @ErrorMessage = 'Customer Posting Profile Is Empty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل العميل فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
	
				SET @PostingProfileID = @CustPostingProfileID

				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Vendor'
			BEGIN
				
				IF @VendPostingProfileID IS NULL
				BEGIN
					
					SET @ErrorMessage = 'Vendor Posting Profile Is Empty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل المورد فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @PostingProfileID = @VendPostingProfileID

				SET @CustPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				IF @DeductionTypeID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Emplyee Deduction Type Is Empty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع الاقتطاع للموظف فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END	
					
				SET @AccountTypeID = 'Ledger'
							
				SELECT  @EmpID			= ID			,
						@TransCompanyID	= EmpCompanyID	,
						@OrgID			= OrgID			,
						@PositionID		= PositionID
					FROM HrEmpTable
				WHERE ID = @AccountID
				
				IF @NetTotalAfterTax > 0
				BEGIN

					EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'						, 
																@EmpID						, @DisposalDate					,
																@DescriptionEn				, @DescriptionAr				, 
																NULL						, @DeductionTypeID				, 
																'Manual'					, @NetTotalAfterTax				, 
																@DisposalDate				, 1								,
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
																@TransCompanyID				, @UserID						, 
																@LanguageID					, @ErrorMessage			OUTPUT 
				
				END

				EXECUTE HrGenPostingProfiles_GetLedgerAccountID	'Deduction'			, @DeductionTypeID				, 
																NULL				, NULL							,
																NULL				, NULL							,
																@OrgID				, @EmpID						, 
																@PositionID			, @AccountID	OUTPUT			, 
																NULL				, NULL							,
																NULL				, NULL							,
																NULL				, NULL							,
																NULL				, NULL							,
																@TransCompanyID		, @UserID						, 
																@LanguageID			, @ErrorMessage OUTPUT

				IF @AccountID IS NULL
				BEGIN

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL

			END
			ELSE
			BEGIN

				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END
			
			IF @AccountTypeID <> 'Employee' AND @NetTotalAfterTax > 0
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, @AccountTypeID		,
															@AccountID				, @NetTotalAfterTax		, 0							, 
															0						, 0						, @CurrencyID				, NULL					,
															@PostingProfileID		, NULL					, 'Debit Transaction'		,
															@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL					,
															NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''					,
															NULL					, @TransCompanyID		, @UserID					, @LanguageID			, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				IF @AccountTypeID = 'Customer' 
				BEGIN

					EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																		@NetTotalAfterTax			, 0							,
																		@NetTotalAfterTax			, 0							,
																		NULL						, 0							,
																		@ID_Journal_Trans			,							
																		@ReferenceTableName			, @ReferenceTableRecordID	,
																		'Journal Trans'				, @ID_Journal_Trans			, 
																		NULL						,
																		0							, ''						,
																		0							, NULL						,
																		@DisposalDate				,
																		0							, @TransCompanyID			,
																		@UserID						, @LanguageID
			
				END
			
			END

			DELETE Dimensions
				WHERE MainReferenceTableName		= 'FADisposalsSales'
				  AND MainReferenceTableRecordID	= @ID
				  AND ReferenceTableName			= 'FADisposalsSaleTrans'
				  AND ReferenceTableRecordID		NOT IN (SELECT T.ID FROM FADisposalsSaleTrans T WHERE T.FADisposalSaleID = @ID)

			SET @ReferenceTableName	= 'FADisposalsSaleTrans'

			DECLARE FADisposalsSaleTrans CURSOR FOR
				SELECT  FADST.ID						, FADST.DescriptionEn			, FADST.DescriptionAr	, 
						FADST.FAGroupID					, FADST.FAID					, FADST.FAStatusID		, 
						FADST.AcquisitionAmount			, FADST.AccumulatedAdditions	,
						FADST.DepreciationLastDate		, FADST.AccumulatedDepreciation	, 
						FADST.AccumulatedDepreciationForAcquisition						, 
						FADST.AccumulatedDepreciationForAdditions						,
						FADST.NetBookAmount				, FADST.SaleAmount				, FADST.ProfitLossAmount,
						FAT.Code						, FAT.FACompanyID				,
						FAT.FAStatusID					, FAT.DepreciationLastDate		,
						ISNULL(FAT.AcquisitionAmount		, 0)						,
						ISNULL(FAT.AccumulatedAdditions		, 0)						,
						ISNULL(FAT.AccumulatedDepreciation	, 0)						,
						FAT.AccumulatedDepreciationForAcquisition						,
						FAT.AccumulatedDepreciationForAdditions							,
						FAT.NetBookAmount
					FROM FADisposalsSaleTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
				WHERE FADisposalSaleID = @FADisposalSaleID	
		
			OPEN FADisposalsSaleTrans
				
			FETCH NEXT FROM FADisposalsSaleTrans INTO	@FADisposalSaleTransID	, @DescriptionEn				, @DescriptionAr	, 
														@FAGroupID				, @FAID							, @FAStatusID_C		, 
														@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
														@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
														@AccumulatedDepreciationForAcquisition_C				, 
														@AccumulatedDepreciationForAdditions_C					,
														@NetBook_C				, @SaleAmount					, @ProfitLossAmount	,
														@FACode					, @FACompanyID					,
														@FAStatusID				, @DepreciationLastDate			,
														@AcquisitionAmount										,
														@AccumulatedAdditions									,
														@AccumulatedDepreciation								,
														@AccumulatedDepreciationForAcquisition					,
														@AccumulatedDepreciationForAdditions					,
														@NetBookAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN
	
				SET @ReferenceTableRecordID = @FADisposalSaleTransID
				
				IF @FAStatusID_C								<> @FAStatusID
					OR @DepreciationLastDate_C					<> @DepreciationLastDate
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedAdditions_C					<> @AccumulatedAdditions
					OR @AccumulatedDepreciation_C				<> @AccumulatedDepreciation
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedDepreciationForAcquisition_C	<> @AccumulatedDepreciationForAcquisition
					OR @AccumulatedDepreciationForAdditions_C	<> @AccumulatedDepreciationForAdditions
					OR @NetBook_C								<> @NetBookAmount
				BEGIN
					
					SET @ErrorMessage = 'There Is A Difference Between Saved Records And Current Records For : ' + @FACode
					
					IF @LanguageID = 2
						SET @ErrorMessage =' يوجد اختلاف بين السجلات المحفوظة والسجلات الحالية للكود : ' + @FACode
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @FAStatusID <> 'Acquired' AND @FAStatusID <> 'Depreciated'
				BEGIN

					SET @ErrorMessage ='Status For :' + @FACode + ' Is : ' + @FAStatusID + ' , Status Must Be Acquired or Depreciated'
					
					IF @LanguageID = 2
						SET @ErrorMessage =' الحالة للكود :' + @FACode + ' هى  : ' + @FAStatusID + ' , والحالة لابد ان تكون اكتسب او مستهلكة'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @NetBookAmount = @AcquisitionAmount + @AccumulatedAdditions - @AccumulatedDepreciation  + @ProfitLossAmount - @SaleAmount

				SET @NetBookAmount = DBO.Currency_GetRoundedValue(@NetBookAmount, @CurrencyID, -1)

				IF @NetBookAmount <> 0
				BEGIN

					SET @ErrorMessage = 'NetBook Amount Equal : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , For : '	
											+ @FACode + ' , The NetBook Amount Must Be Equal Zero'
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' صافى النقدى يساوى : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , للكود : '
											+ @FACode + ' وصافى النقدى لابد ان يساوى صفر'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- START
				BEGIN
					
					-- ### ### ### Acquisition ### ### ### -- START
					IF @AcquisitionAmount > 0
					BEGIN
						
						--'Acquisition'
						SET @PostingProfileID = 1

						SET @DescriptionAr = 'عكس قيمة الامتلاك لـ : '			+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition value for : ' + @FACode

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, 0						, @AcquisitionAmount		,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Additions ### ### ### -- START
					IF @AccumulatedAdditions > 0
					BEGIN
						
						--'Additions'
						SET @PostingProfileID = 2

						SET @DescriptionAr = 'عكس قيمة الاضافات لـ : '		+ @FACode
						SET @DescriptionEn = 'Reverse Addition value for '	+ @FACode
						
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, 0						, @AccumulatedAdditions		,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Depreciation For Acquisition ### ### ### -- START
					IF @AccumulatedDepreciationForAcquisition > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الامتلاك ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition Depreciation value for '	+ @FACode
					
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, @AccumulatedDepreciationForAcquisition			, 0				,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END

					IF @AccumulatedDepreciationForAdditions > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الاضافات ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Addition Depreciation value for : '	+ @FACode
						
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, @AccumulatedDepreciationForAdditions				, 0				,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					SET @ProfitLossAmount	= DBO.Currency_GetRoundedValue(@ProfitLossAmount, @CurrencyID, -1)

					-- ### ### ### Sales ### ### ### -- START
					
					--'Sale'
					SET @PostingProfileID = 5
					
					IF @ProfitLossAmount < 0
					BEGIN
						
						SET @DescriptionAr = 'الخساره من البيع : '	+ @FACode
						SET @DescriptionEn = 'Loss value for '		+ @FACode
						
						SET @ProfitLossAmount = @ProfitLossAmount * -1

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, @ProfitLossAmount		, 0							,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
						
						SET @ProfitLossAmount = @ProfitLossAmount * -1

					END

					ELSE IF @ProfitLossAmount > 0
					BEGIN

						SET @DescriptionAr = 'الربح من البيع : '	+ @FACode
						SET @DescriptionEn = 'Profit value for '	+ @FACode
						
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, 0						, @ProfitLossAmount			, 
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, @EmpID					, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					END
					ELSE
					BEGIN
						
						UPDATE FATable
							SET FAStatusID = 'Sold'
						WHERE ID = @FAID

					END

				END
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- END

				UPDATE FATable
					SET DisposalDate		= @DisposalDate		,
						SaleAmount			= @SaleAmount		,
						ProfitLossAmount	= @ProfitLossAmount
				WHERE ID = @FAID
						  	
				FETCH NEXT FROM FADisposalsSaleTrans INTO	@FADisposalSaleTransID	, @DescriptionEn				, @DescriptionAr	, 
															@FAGroupID				, @FAID							, @FAStatusID_C		, 
															@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
															@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
															@AccumulatedDepreciationForAcquisition_C				, 
															@AccumulatedDepreciationForAdditions_C					,
															@NetBook_C				, @SaleAmount					, @ProfitLossAmount	,
															@FACode					, @FACompanyID					,
															@FAStatusID				, @DepreciationLastDate			,
															@AcquisitionAmount										,
															@AccumulatedAdditions									,
															@AccumulatedDepreciation								,
															@AccumulatedDepreciationForAcquisition					,
															@AccumulatedDepreciationForAdditions					,
															@NetBookAmount

			END

			CLOSE FADisposalsSaleTrans
			DEALLOCATE FADisposalsSaleTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		-- ### ### ### POST ### ### ###
		BEGIN

			UPDATE AccountJournalTrans
				SET FADisposal	= 1				,
					FADate		= @DisposalDate
			WHERE AccountJournalID	= @ID_Journal
			  AND VoucherID			= @VoucherID
			  AND AccountTypeID		= 'FA'

			EXECUTE LedgerTaxTransactions_PostAutomatic	'FADisposalsSales'	, @ID		,  @ID_Journal	,
														@VoucherID			, 'Posted'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID
			
			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

			UPDATE FADisposalsSales
				SET DisposalStatusID		= 'Approved'			,
					InvoiceNo				= @InvoiceNo			,
					PostedUser				= @UserID				,
					PostedDate				= GETDATE()				,
					LedgerVoucherID			= @VoucherID			,
					VendPostingProfileID	= @VendPostingProfileID	,
					CustPostingProfileID	= @CustPostingProfileID	,
					DeductionTypeID			= @DeductionTypeID
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsSales_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsSales_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @DisposalStatusID				VARCHAR(50)

	DECLARE	@TransCount						INT				DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@DisposalStatusID = DisposalStatusID
		FROM FADisposalsSales
	WHERE ID = @ID
	
	IF @DisposalStatusID IN ('Created' , 'Requested')
	BEGIN
	
		UPDATE FADisposalsSales
			SET DisposalStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE FADisposalsSales_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Created or Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة او مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsSales_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsSales_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @DisposalStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT					DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@TransCount				INT					DECLARE @ErrorMessage			VARCHAR(250)

	SELECT	@DisposalStatusID	= DisposalStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FADisposalsSales
	WHERE ID = @ID
	
	IF @DisposalStatusID IN ('Created' , 'Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FADisposalsSales'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		DELETE Dimensions
			WHERE LinkedTable = 'FADisposalsSaleTrans'
			  AND EXISTS (SELECT ID FROM FADisposalsSaleTrans
							WHERE FADisposalSaleID	= @ID
							  AND ID				= Dimensions.LinkedRecordID)

		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FADisposalsSales'
			  AND MainReferenceTableRecordID	= @ID
		
		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		DELETE LedgerTaxTransactions
			WHERE ReferenceType		= 'FADisposalsSales'
			  AND ReferenceRecordID	= @ID

		DELETE FROM FADisposalsSaleTrans
			WHERE FADisposalSaleID = @ID 

		UPDATE FADisposalsSales
			SET DisposalStatusID	= 'Rejected'	,
				NetTotal			= 0				,
				TotalTax			= 0				,
				NetTotalAfterTax	= 0				,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة او مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsSales_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsSales_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @DisposalStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT					DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@TransCount				INT					DECLARE @ErrorMessage			VARCHAR(250)

	SELECT	@DisposalStatusID	= DisposalStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FADisposalsSales
	WHERE ID = @ID
	
	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		UPDATE FADisposalsSales
			SET DisposalStatusID	= 'Created'
		WHERE ID = @ID

		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FADisposalsSales'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be  Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsSales_Validate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADisposalsSales_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADisposalSaleID				INT
	DECLARE @DisposalDate					DATE			DECLARE	@DisposalStatusID				VARCHAR(50)	
			
	DECLARE	@AccountTypeID					VARCHAR(50)		DECLARE	@AccountID						INT
	DECLARE	@AccountStatusID				VARCHAR(50)

	DECLARE	@CustPostingProfileID			INT				DECLARE	@VendPostingProfileID			INT
	DECLARE	@PaymentTermID					INT				DECLARE	@DeductionTypeID				INT

	DECLARE	@TransCount						INT				DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@FADisposalSaleID			= ID						,
			@AccountTypeID				= AccountTypeID				, @AccountID				= AccountID				,
			@DisposalStatusID			= DisposalStatusID			, @DisposalDate				= DisposalDate			,
			@CustPostingProfileID		= CustPostingProfileID		, @VendPostingProfileID		= VendPostingProfileID	,
			@PaymentTermID				= PaymentTermID				, @DeductionTypeID			= DeductionTypeID			
		FROM FADisposalsSales
	WHERE ID = @ID
	
	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		--####
		IF @AccountTypeID IS NULL OR @AccountID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Account Type Or Account Is Empty'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب او الحساب فارغ'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		-- ### 
		IF @AccountTypeID NOT IN ('Employee' , 'Customer' , 'Vendor')
		BEGIN
			
			SET @ErrorMessage = 'Account Type must be Employee, Customer or Vendor'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب يجب ان يكون موظف، عميل، او مورد'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--### 
		SELECT @AccountStatusID = AccountStatusID
			FROM Accounts_All
		WHERE AccountTypeID	= @AccountTypeID
		  AND ID			= @AccountID
		
		IF @AccountStatusID NOT IN ('On Duty' , 'Active')
		BEGIN
			
			SET @ErrorMessage = 'Account Status Is InActive'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة الحساب غير فعال'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		-- ####
		IF @AccountTypeID = 'Customer'
		BEGIN
				
			IF @CustPostingProfileID IS NULL
			BEGIN

				SET @ErrorMessage = 'Customer Posting Profile Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل العميل فارغ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @PaymentTermID IS NULL
			BEGIN

				SET @ErrorMessage = 'Payment Term Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'شرط الدفع فارغ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
		END
		ELSE IF @AccountTypeID = 'Vendor'
		BEGIN
			
			IF @VendPostingProfileID IS NULL
			BEGIN
					
				SET @ErrorMessage = 'Vendor Posting Profile Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل المورد فارغ'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @PaymentTermID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Payment Term Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'شرط الدفع فارغ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @AccountTypeID = 'Employee'
		BEGIN
				
			IF @DeductionTypeID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Deduction Type Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الاقتطاع فارغ'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END	
				
		END

		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FADisposalsSaleTrans
		WHERE FADisposalSaleID	= @FADisposalSaleID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN

			SET @ErrorMessage = 'There are Error in Transaction '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsSalesRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsSalesRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE

	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(250)		DECLARE @CompaniesDescriptionAr			VARCHAR(250)
	
	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE @AccountID						INT	
	
	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)

	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)
	
	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(MAX)

	DECLARE @Sites							VARCHAR(250)
	DECLARE @SitesDescriptionEn				VARCHAR(MAX)		DECLARE @SitesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Stores							VARCHAR(250)
	DECLARE @StoresDescriptionEn			VARCHAR(MAX)		DECLARE @StoresDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Locations						VARCHAR(250)
	DECLARE @LocationsDescriptionEn			VARCHAR(MAX)		DECLARE @LocationsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Organizations					VARCHAR(250)
	DECLARE @OrganizationsDescriptionEn		VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @Projects						VARCHAR(250)
	DECLARE @ProjectsDescriptionEn			VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Employees						VARCHAR(250)
	DECLARE @EmployeesDescriptionEn			VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr			VARCHAR(MAX)
	 
	SELECT	
			@PeriodRangeID			= PeriodRangeID					,
			@FromDate				= CONVERT( DATE , FromDate	)	, @ToDate				= CONVERT( DATE , ToDate )	,
			@AccountTypeID			= AccountTypeID					, @AccountID			= AccountID					,
			@Companies				= Companies						,
			@FAClassifications		= FAClassifications				, @FAGroups				= FAGroups					,
			@FACategories			= FACategories					, @FAs					= FAs						, 
			@Sites					= Sites							, @Stores				= Stores					,
			@Locations				= Locations						, 
			@Organizations			= Organizations					, @Projects				= Projects					, 
			@Employees				= Employees
		FROM FADisposalsSalesRpt  
	WHERE ID = @ID
	
	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 

	END

	-- Delete Temp Table
	DELETE FROM FADisposalsSalesTemp
		WHERE RptID = @ID  
	
	--### @Companies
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

	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAClassifications , '') = ''
	BEGIN

		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN

		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
												
	END

	--### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FACategories , '') = ''
	BEGIN

		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))

		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END
	
	
	--### FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAs , '') = ''
	BEGIN

		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
	END
	
	--### @Organizations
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

	--### @Sites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE ISNULL(@Sites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1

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
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE ISNULL(@Stores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1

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
	
	--### @Locations
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
		FROM FALocations
	WHERE ISNULL(@Locations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Locations , '') = ''
	BEGIN

		SET @Locations				= NULL
		SET @LocationsDescriptionEn = 'All'
		SET @LocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @LocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @LocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Projects , '') = ''
	BEGIN

		SET @Projects				= NULL
		SET @ProjectsDescriptionEn	= 'All'
		SET @ProjectsDescriptionAr	= 'الكل'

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

	--### @Employees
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

	UPDATE FADisposalsSalesRpt
		SET CompanyID						= @CompanyID						,
			FromDate						= @FromDate							,
			ToDate							= @ToDate							,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			SitesDescriptionEn				= @SitesDescriptionEn				, 
			SitesDescriptionAr				= @SitesDescriptionAr				, 
			StoresDescriptionEn				= @StoresDescriptionEn				,
			StoresDescriptionAr				= @StoresDescriptionAr				,
			LocationsDescriptionEn			= @LocationsDescriptionEn			, 
			LocationsDescriptionAr			= @LocationsDescriptionAr			, 
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		, 
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			, 
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			, 
			EmployeesDescriptionEn			= @EmployeesDescriptionEn			,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr
	WHERE ID = @ID

	--##### INSERT DisposalsSales DATA  #####
	
	INSERT INTO FADisposalsSalesTemp
        (	CompanyID									, RptID							,
			FADisposalSaleID							, FADisposalSaleTransID			,
			FAGroupID									, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FAID										, FACode						,
			FADescriptionEn								, FADescriptionAr				, 
			FACompanyID									, OrgID							, 
			SiteID										, StoreID						, FALocationID					, 
			ProjectID									, EmpID							, 
			AcquisitionDate								, AtServiceDate					, 
			AcquisitionAmount							, AccumulatedAdditions			, DepreciationLastDate			, 
			AccumulatedDepreciation						, AccumulatedDepreciationForAcquisition							, 
			AccumulatedDepreciationForAdditions			, 
			NetBookAmount								, SaleDate						, 
			SaleAmount									, ProfitLossAmount				)
	SELECT 
			FADST.CompanyID								, @ID							,
			FADS.ID										, FADST.ID						,
			FADST.FAGroupID								, FAG.DescriptionEn				, FAG.DescriptionAr				, 							
			FADST.FAID									, FAT.Code						,
			FADST.DescriptionEn							, FADST.DescriptionAr			, 
			FAT.FACompanyID								, FAT.OrgID						, 
			FAT.SiteID									, FAT.StoreID					, FAT.FALocationID				, 
			FAT.ProjectID								, FAT.EmpID						, 
			FAT.AcquisitionDate							, FAT.AtServiceDate				, 
			FADST.AcquisitionAmount						, FADST.AccumulatedAdditions	, FADST.DepreciationLastDate	, 
			FADST.AccumulatedDepreciation				, FADST.AccumulatedDepreciationForAcquisition					, 
			FADST.AccumulatedDepreciationForAdditions	, 
			FADST.NetBookAmount							, FADS.DisposalDate				, 
			FADST.SaleAmount							, FADST.ProfitLossAmount
		FROM FADisposalsSales FADS 
				INNER JOIN FADisposalsSaleTrans FADST	ON FADS.ID			= FADST.FADisposalSaleID
				INNER JOIN FATable FAT					ON FADST.FAID		= FAT.ID 
				INNER JOIN FAGroups FAG					ON FAT.FAGroupID	= FAG.ID
	WHERE FADS.DisposalStatusID				= 'Approved'
	  AND FADS.AccountTypeID				= ISNULL(@AccountTypeID					, FADS.AccountTypeID)
	  AND FADS.AccountID					= ISNULL(@AccountID						, FADS.AccountID	)
	  AND CONVERT(DATE , FADS.DisposalDate	)>= @FromDate
	  AND CONVERT(DATE , FADS.DisposalDate	)<= @ToDate
	  AND (@Companies IS NULL 
		OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID						FROM #Companies			WHERE ID = @ID))
	  AND (@FAClassifications IS NULL 
		OR FAT.FAClassificationID	IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications	WHERE ID = @ID))
	  AND (@FAGroups IS NULL 
		OR FADST.FAGroupID			IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
	  AND (@FACategories IS NULL 
		OR FAT.FACategoryID			IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
	  AND (@FAs IS NULL 
		OR FADST.FAID				IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
	  AND (@Sites IS NULL
		OR FAT.SiteID				IN (SELECT #Sites.SiteID							FROM #Sites				WHERE ID = @ID))
	  AND ( @Stores IS NULL
		OR FAT.StoreID				IN (SELECT #Stores.StoreID							FROM #Stores			WHERE ID = @ID))
	  AND ( @Organizations IS NULL
		OR FAT.OrgID				IN (SELECT #Organizations.OrgID						FROM #Organizations		WHERE ID = @ID))
	  AND ( @Locations IS NULL
		OR FAT.FALocationID			IN (SELECT #Locations.LocationID					FROM #Locations			WHERE ID = @ID))
	  AND ( @Projects IS NULL
		OR FAT.ProjectID			IN (SELECT #Projects.ProjectID						FROM #Projects			WHERE ID = @ID))
	  AND ( @Employees IS NULL
		OR FAT.EmpID				IN (SELECT #Employees.EmpID							FROM #Employees			WHERE ID = @ID))
	
END



-- SQL_STORED_PROCEDURE FADisposalsSalesTrans_CreateAutomatic

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsSalesTrans_CreateAutomatic]
	@DisposalsSalesID			INT					, @DisposalsSalesTransID	INT				OUTPUT	,
	@FAID						INT					, @SaleAmount				DECIMAL(18,6)			,
	@DescriptionEn				NVARCHAR(255)		, @DescriptionAr			NVARCHAR(255)			,
	@Temp1						INT					, @Temp2					INT						,
	@Temp3						INT					, @Temp4					INT						,
	@Temp5						INT					, @Temp6					INT						,
	@Temp7						INT					, @Temp8					INT						,
	@Temp9						INT					,
	@ReferenceTableName			NVARCHAR(255)		, @ReferenceTableRecordID	INT						,
	@CompanyID					INT					, @UserID					INT						,
	@LanguageID					INT					, @ErrorMessage				VARCHAR(250)	OUTPUT
AS	
BEGIN
	
	DECLARE @AccountTypeID		VARCHAR(50)
	DECLARE @AccountID			INT

	SELECT	@AccountTypeID	= AccountTypeID	,
			@AccountID		= AccountID
		FROM FADisposalsSales
	WHERE ID = @DisposalsSalesID

	INSERT INTO FADisposalsSaleTrans
		(	CompanyID			, FADisposalSaleID		, FAGroupID					, FAID						, FACode				, 
			DescriptionEn		, DescriptionAr			, FAStatusID				, DepreciationLastDate		, 
			AcquisitionAmount	, AccumulatedAdditions	, AccumulatedDepreciation	, 
			AccumulatedDepreciationForAcquisition		, AccumulatedDepreciationForAdditions					, 
			NetBookAmount		, SaleAmount			, ProfitLossAmount			, 
			TaxGroupID			, InclusiveTax			, ManualTaxCalculation		, TaxAmount					, SaleAmountAfterTax	, 
			ValidateCheck		, ValidateNote			, ReferenceTableName		, ReferenceTableRecordID	, Note					)
	SELECT @CompanyID			, @DisposalsSalesID		, FAGroupID					, ID						, Code					, 
			DescriptionEn		, DescriptionAr			, FAStatusID				, DepreciationLastDate		, 
			AcquisitionAmount	, AccumulatedAdditions	, AccumulatedDepreciation	, 
			AccumulatedDepreciationForAcquisition		, AccumulatedDepreciationForAdditions					,
			NetBookAmount		, @SaleAmount			, 0							, 
			TaxGroupID			, 0						, 0							, 0							, @SaleAmount			, 
			1					, NULL					, @ReferenceTableName		, @ReferenceTableRecordID	, NULL
		FROM FATable
	WHERE ID = @FAID

	SET @DisposalsSalesTransID = SCOPE_IDENTITY()

	IF @DisposalsSalesTransID IS NULL
	BEGIN

		SET @ErrorMessage = ' Fixed Assets Disposal Sales Trans is not genereate '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لم يتم انشاء حركة بيع اصول ثابتة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FADisposalsScraps_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADisposalsScraps_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADisposalsScrapSeqID					INT						DECLARE	@Code									VARCHAR(50)	
	DECLARE @DisposalDate							DATE					DECLARE	@DisposalStatusID						VARCHAR(50)	
	
	DECLARE	@MinimumValue							DECIMAL(18,6)			DECLARE @AutomaticDepreciation					BIT

	DECLARE @FAID									INT						DECLARE	@FACode									VARCHAR(50)
	
	DECLARE	@FAStatusID								VARCHAR(50)
	DECLARE	@FACompanyID							INT
	DECLARE @OrgID									INT						DECLARE	@OrgCategoryID							INT
	DECLARE	@EmpID									INT						DECLARE	@ProjectID								INT
	DECLARE	@SiteID									INT						DECLARE	@StoreID								INT

	DECLARE @DisposalsScrapTransID					INT
	
	DECLARE	@AcquisitionAmount						DECIMAL(18,6)			DECLARE	@AccumulatedAdditions					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciation				DECIMAL(18,6)			DECLARE	@AccumulatedDepreciationForAcquisition	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions	DECIMAL(18,6)			DECLARE	@NetBookAmount							DECIMAL(18,6)

	DECLARE	@StopDepreciationFlag					BIT						DECLARE @DepreciationLastDate					DATE
	DECLARE @AtServiceDate							DATE

	DECLARE	@MainCurrencyID							VARCHAR(4)

	DECLARE	@LossAmount								DECIMAL(18,6)
	
	DECLARE @ValidateCheck							BIT						DECLARE @ValidateNote							VARCHAR(250)
	
	DECLARE	@DimensionID							INT

	DECLARE	@TransCount								INT						DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@Code				= Code				,
			@DisposalStatusID	= DisposalStatusID	, 
			@DisposalDate		= DisposalDate				
		FROM FADisposalsScraps
	WHERE ID = @ID
	
	SELECT	@MinimumValue			= MinimumValue						,
			@AutomaticDepreciation	= ISNULL(AutomaticDepreciation, 0)
		FROM FAParameter
	WHERE ID = 1

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @DisposalStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @FADisposalsScrapSeqID = FADisposalsScrapSeqID 
				FROM FAParameter
			WHERE ID = 1
				
			IF @FADisposalsScrapSeqID IS NULL 
			BEGIN
				
				SET @ErrorMessage = 'Fixed Asset Disposal Scrap ID Sequence Is Not Defined In Ledger Parameter'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم اتلاف الاصول الثابتة غير معرف فى متغيرات المالية' 
				
				RAISERROR(@ErrorMessage, 18 , 1)
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@FADisposalsScrapSeqID	, 
													@CompanyID				, @DisposalDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			
			IF @ErrorMessage <> 'OK'
			BEGIN
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			-- Update FADisposalsScraps
			UPDATE FADisposalsScraps
				SET Code = @Code
			WHERE ID = @ID
				
		END
		
		--####### Update Data in FADisposalsSaleTrans #######
		UPDATE FADST
			SET FADST.FAStatusID							= FA.FAStatusID									,
				FADST.DepreciationLastDate					= FA.DepreciationLastDate						,
				FADST.FAGroupID 							= FA.FAGroupID 									,
				FADST.AcquisitionAmount 					= FA.AcquisitionAmount 							,
				FADST.AccumulatedAdditions 					= FA.AccumulatedAdditions						,
				FADST.AccumulatedDepreciation  				= FA.AccumulatedDepreciation 					,
				FADST.AccumulatedDepreciationForAcquisition	= FA.AccumulatedDepreciationForAcquisition 		,
				FADST.AccumulatedDepreciationForAdditions  	= FA.AccumulatedDepreciationForAdditions 		,
				FADST.NetBookAmount  						= FA.NetBookAmount 
			FROM FADisposalsScrapTrans FADST 
					INNER JOIN FATable FA ON FADST.FAID = FA.ID
		WHERE FADST.FADisposalScrapID = @ID

		-- #### ### ### Calculat Loss ### ### ### --
		DECLARE FADisposalsScrapTrans CURSOR FOR
			SELECT  FDST.ID										, FDST.FAID									,
					FAT.Code									, FAT.FAStatusID							,
					FAT.FACompanyID								,
					FAT.OrgID									, Org.OrgCategoryID							,
					FAT.EmpID									, FAT.ProjectID								,
					FAT.SiteID									, FAT.StoreID								,
					FAT.AcquisitionAmount						, FAT.AccumulatedAdditions					,
					FAT.AccumulatedDepreciation					, FAT.AccumulatedDepreciationForAcquisition	,
					FAT.AccumulatedDepreciationForAdditions		, FAT.NetBookAmount							, 
					ISNULL(FAT.StopDepreciationFlag	, 0)		, FAT.DepreciationLastDate					, 
					FAT.AtServiceDate							, 0 - FAT.NetBookAmount
				FROM FADisposalsScrapTrans FDST
						INNER JOIN FATable FAT ON FDST.FAID = FAT.ID
						LEFT JOIN HrOrganizations Org ON FAT.OrgID = Org.ID
					WHERE FDST.FADisposalScrapID = @ID

		OPEN FADisposalsScrapTrans
			
		FETCH NEXT FROM FADisposalsScrapTrans INTO	@DisposalsScrapTransID					, @FAID										,
													@FACode									, @FAStatusID								,
													@FACompanyID							, 
													@OrgID									, @OrgCategoryID							,
													@EmpID									, @ProjectID								, 
													@SiteID									, @StoreID									, 
													@AcquisitionAmount						, @AccumulatedAdditions						,
													@AccumulatedDepreciation				, @AccumulatedDepreciationForAcquisition	,
													@AccumulatedDepreciationForAdditions	, @NetBookAmount							, 
													@StopDepreciationFlag					, @DepreciationLastDate						, 
													@AtServiceDate							, @LossAmount
	
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ValidateCheck	= 1
			SET @ValidateNote	= ''

			IF @FAStatusID NOT IN ('Acquired' , 'Depreciated')
			BEGIN
			
				SET @ErrorMessage	= ' FA Status must be Acquired or Depreciated, Status is : ' + @FAStatusID
				
				IF @LanguageID = 2
					SET @ErrorMessage	= 'حالة الاصل الثابت يجب ان تكون مكتسبة او مهلكة'

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)
						
			END

			IF CONVERT(DATE , @DisposalDate)	<> ISNULL(DATEADD(DAY , 1 , CONVERT(DATE , @DepreciationLastDate)) , CONVERT(DATE , @AtServiceDate))
				AND @MinimumValue				< @NetBookAmount
				AND @AutomaticDepreciation		= 0
				AND @StopDepreciationFlag		= 0
			BEGIN
			
				SET @ErrorMessage	= ' Last depreciation date must be less than the addition date by one day '
				
				IF @LanguageID = 2
					SET @ErrorMessage	= 'تاريخ اخر اهلاك يجب ان يكون اقل من تاريخ الاضافه بيوم واحد'

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

			END

			-- ## ## ##	## ## ## --
	
			EXECUTE Dimensions_ValidateRecordByReference	@DimensionID			OUTPUT	,
															@OrgID							, @OrgCategoryID			,
															@EmpID							, @ProjectID				, 
															@FAID							, NULL						,
															@SiteID							, @StoreID					, 
															NULL							,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															100								, 0							,
															0								,
															0								, NULL						,
															0								, 0							,
															0								, 0							,
															NULL							, NULL						,
															NULL							,
															NULL							, 
															'FADisposalsScrapTrans'			, @DisposalsScrapTransID	,
															0								, 0							,
															'FADisposalsScraps'				, @ID						,
															'FADisposalsScrapTrans'			, @DisposalsScrapTransID	,
															@UserID							, @DisposalDate				,
															0								,
															@FACompanyID					, @UserID					,
															@LanguageID						, @ErrorMessage	OUTPUT

			-- ## ## ##	## ## ## --
			
			UPDATE FADisposalsScrapTrans
				SET	AcquisitionAmount						= @AcquisitionAmount						, 
					AccumulatedAdditions					= @AccumulatedAdditions						,
					AccumulatedDepreciation					= @AccumulatedDepreciation					, 
					AccumulatedDepreciationForAcquisition	= @AccumulatedDepreciationForAcquisition	,
					AccumulatedDepreciationForAdditions		= @AccumulatedDepreciationForAdditions		, 
					NetBookAmount							= @NetBookAmount							, 
					DepreciationLastDate					= @DepreciationLastDate						, 
					LossAmount								= @LossAmount								, 
					ValidateCheck							= @ValidateCheck							,
					ValidateNote							= @ValidateNote						
			WHERE ID = @DisposalsScrapTransID
			
			FETCH NEXT FROM FADisposalsScrapTrans INTO	@DisposalsScrapTransID					, @FAID										,
														@FACode									, @FAStatusID								,
														@FACompanyID							, 
														@OrgID									, @OrgCategoryID							,
														@EmpID									, @ProjectID								, 
														@SiteID									, @StoreID									, 
														@AcquisitionAmount						, @AccumulatedAdditions						,
														@AccumulatedDepreciation				, @AccumulatedDepreciationForAcquisition	,
														@AccumulatedDepreciationForAdditions	, @NetBookAmount							, 
														@StopDepreciationFlag					, @DepreciationLastDate						, 
														@AtServiceDate							, @LossAmount

		END
		
		CLOSE FADisposalsScrapTrans
		DEALLOCATE FADisposalsScrapTrans

		UPDATE FADisposalsScrapTrans
			SET AmountToWordEn	= DBO.NumberToText_En(NetBookAmount , @MainCurrencyID)			,
				AmountToWordAr	= DBO.NumberToText_Ar(NetBookAmount , @MainCurrencyID)	
		WHERE FADisposalScrapID = @ID

	END

END



-- SQL_STORED_PROCEDURE FADisposalsScraps_CreateAutomatic

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsScraps_CreateAutomatic]
	@DisposalsScrapID			INT			OUTPUT	, @DisposalDate				DATE					,
	@DescriptionEn				NVARCHAR(255)		, @DescriptionAr			NVARCHAR(255)			,
	@Temp1						INT					, @Temp2					INT						,
	@Temp3						INT					, @Temp4					INT						,
	@Temp5						INT					, @Temp6					INT						,
	@Temp7						INT					, @Temp8					INT						,
	@Temp9						INT					,
	@ReferenceTableName			NVARCHAR(255)		, @ReferenceTableRecordID	INT						,
	@CompanyID					INT					, @UserID					INT						,
	@LanguageID					INT					, @ErrorMessage				VARCHAR(250)	OUTPUT	
AS	
BEGIN

	SET @DescriptionEn		= 'Automatic Fixed Assets Scrap  '	+' ' + ISNULL(@DescriptionAr , ' ')
	SET @DescriptionAr		= 'Automatic Fixed Assets Scrap  '	+ ' ' + ISNULL(@DescriptionAr , ' ')

	INSERT INTO FADisposalsScraps
        (	CompanyID				, Code				, DisposalDate		, DisposalStatusID		, 
			DescriptionEn			, DescriptionAr		, LedgerVoucherID	, ReferenceTableName	, 
			ReferenceTableRecordID	, CreatedUser		, CreatedDate		, 
			PostedUser				, PostedDate		, Note
		)
	VALUES       
		(	@CompanyID				,'****'				, @DisposalDate		, 'Created'				,
			@DescriptionEn			, @DescriptionAr	, NULL				, @ReferenceTableName	,
			@ReferenceTableRecordID	, @UserID			, GETDATE()			,		
			NULL					, NULL				,''
		)

	SET @DisposalsScrapID = SCOPE_IDENTITY()

	IF @DisposalsScrapID IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Fixed Assets Disposal Sales is not genereate '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' لم يتم انشاء بيع اصول ثابتة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	EXECUTE FADisposalsScraps_Create NULL , @DisposalsScrapID , @CompanyID , @UserID , @LanguageID

END


-- SQL_STORED_PROCEDURE FADisposalsScraps_CreateVoucher
CREATE PROCEDURE [dbo].[FADisposalsScraps_CreateVoucher] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FADisposalScrapID							INT					DECLARE @DisposalScrapCode							VARCHAR(50)
	DECLARE	@DisposalDate								DATE				DECLARE @DisposalStatusID							VARCHAR(50)
	DECLARE @DescriptionEn								VARCHAR(250)		DECLARE @DescriptionAr								VARCHAR(250)
		
	DECLARE	@PostingProfileID							INT					DECLARE	@TransCompanyID								INT

	DECLARE @JournalNameID								INT
	DECLARE @VoucherDate								DATE				DECLARE @VoucherID									VARCHAR(50)
	DECLARE	@MainCurrencyID								VARCHAR(4)			DECLARE @CurrencyID									VARCHAR(4)
	
	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID						INT
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate								DATE
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate								DATE
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans							INT
		
	DECLARE	@FADisposalScrapTransID						INT
	DECLARE @FAID										INT					DECLARE	@FACode										VARCHAR(50)
	DECLARE @FAGroupID									INT					DECLARE	@FACompanyID								INT
	DECLARE @FAStatusID									VARCHAR(50)			DECLARE @FAStatusID_C								VARCHAR(50)

	DECLARE	@AcquisitionAmount							DECIMAL(18,6)		DECLARE	@AcquisitionAmount_C						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions						DECIMAL(18,6)		DECLARE	@AccumulatedAdditions_C						DECIMAL(18,6)
	DECLARE @DepreciationLastDate						DATE				DECLARE @DepreciationLastDate_C						DATE
	DECLARE	@AccumulatedDepreciation					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation_C					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAcquisition_C	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions_C		DECIMAL(18,6)
	DECLARE	@NetBookAmount								DECIMAL(18,6)		DECLARE	@NetBook_C									DECIMAL(18,6)
	DECLARE	@ScrapAmount								DECIMAL(18,6)		DECLARE	@LossAmount									DECIMAL(18,6)
	
	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT					INT
	
	DECLARE @LedgerAccountID							INT					DECLARE @OffsetLedgerAccountID						INT

	DECLARE @Note										VARCHAR(250)	
	
	DECLARE @FADepreciationID							INT					DECLARE	@MinimumValue								DECIMAL(18,6)
	DECLARE @AutomaticDepreciation						BIT					DECLARE @DepreciationDate							DATE

	DECLARE	@TransCount									INT					DECLARE @ErrorMessage								VARCHAR(250)
	
	SELECT	@FADisposalScrapID	= ID				, @DisposalScrapCode	= Code				,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr		= DescriptionAr		,	
			@DisposalDate		= DisposalDate		, @DisposalStatusID		= DisposalStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM  FADisposalsScraps
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FADisposalsScraps'
	SET	@ReferenceTableRecordID = @ID 
	
	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		-- ###### Validate Transaction #######
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FADisposalsScrapTrans
		WHERE FADisposalScrapID	= @FADisposalScrapID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'There are Error in Transaction '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END


		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			SET	@VoucherDate		= @DisposalDate
			
			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID			= @MainCurrencyID
			
			SET	@Note				= ''
			SET @ReferenceDocument	= NULL					
			SET @ReferenceDate		= NULL 
			
			SET @CreatedUser		= @UserID				
			SET @CreatedDate		= GETDATE()
			
			
			SET @DescriptionAr = 'اتلاف اصول ثابته : ' + ISNULL(@DescriptionAr , ' ')
		
			SET @DescriptionEn = 'Fixed Assets Scrap : ' + ISNULL(@DescriptionEn , ' ')
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT @JournalNameID = FADisposalsScrapJN
					FROM FAParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal Name ID IS defined'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم دفتر القيد غير معرف' 
			
					RAISERROR( @ErrorMessage, 18 , 1)
					RETURN
		
				END

				SET @VoucherID	 = @DisposalScrapCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			,						 
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, 
														@CreatedDate		, @CompanyID				, @UserID				,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT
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
		
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FADisposalsScraps'
			  AND MainReferenceTableRecordID	= @ID
			  AND ReferenceTableName			= 'FADisposalsScrapTrans'
			  AND ReferenceTableRecordID		NOT IN (SELECT T.ID FROM FADisposalsScrapTrans T WHERE T.FADisposalScrapID = @ID)

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN
			
			SET @ReferenceTableName	= 'FADisposalsScrapTrans'

			DECLARE FADisposalsScrapTrans CURSOR FOR
				SELECT  FADST.ID					, FADST.DescriptionEn			, FADST.DescriptionAr	, 
						FADST.FAGroupID				, FADST.FAID					, FADST.FAStatusID		, 
						FADST.AcquisitionAmount		, FADST.AccumulatedAdditions	,
						FADST.DepreciationLastDate	, FADST.AccumulatedDepreciation	, 
						FADST.AccumulatedDepreciationForAcquisition					, 
						FADST.AccumulatedDepreciationForAdditions					,
						FADST.NetBookAmount			, FADST.LossAmount				,
						FAT.Code					, FAT.FACompanyID				,
						FAT.FAStatusID				, FAT.DepreciationLastDate		,
						ISNULL(FAT.AcquisitionAmount		, 0)					,
						ISNULL(FAT.AccumulatedAdditions		, 0)					,
						ISNULL(FAT.AccumulatedDepreciation	, 0)					,
						FAT.AccumulatedDepreciationForAcquisition					,
						FAT.AccumulatedDepreciationForAdditions						,
						FAT.NetBookAmount
					FROM FADisposalsScrapTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
				WHERE FADisposalScrapID = @FADisposalScrapID	
		
			OPEN FADisposalsScrapTrans
				
			FETCH NEXT FROM FADisposalsScrapTrans INTO	@FADisposalScrapTransID	, @DescriptionEn				, @DescriptionAr	, 
														@FAGroupID				, @FAID							, @FAStatusID_C		, 
														@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
														@DepreciationLastDate	, @AccumulatedDepreciation_C	,
														@AccumulatedDepreciationForAcquisition_C				,
														@AccumulatedDepreciationForAdditions_C					,
														@NetBook_C				, @LossAmount					,
														@FACode					, @FACompanyID					,
														@FAStatusID				, @DepreciationLastDate			,
														@AcquisitionAmount										,
														@AccumulatedAdditions									,
														@AccumulatedDepreciation								,
														@AccumulatedDepreciationForAcquisition					,
														@AccumulatedDepreciationForAdditions					,
														@NetBookAmount
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableRecordID = @FADisposalScrapTransID
				
				IF @FAStatusID_C								<> @FAStatusID
					OR @DepreciationLastDate_C					<> @DepreciationLastDate
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedAdditions_C					<> @AccumulatedAdditions
					OR @AccumulatedDepreciation_C				<> @AccumulatedDepreciation
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedDepreciationForAcquisition_C	<> @AccumulatedDepreciationForAcquisition
					OR @AccumulatedDepreciationForAdditions_C	<> @AccumulatedDepreciationForAdditions
					OR @NetBook_C								<> @NetBookAmount
				BEGIN
					
					SET @ErrorMessage ='There Is A Difference Between Saved Records And Current Records For : ' + @FACode
					
					IF @LanguageID = 2
						SET @ErrorMessage =' يوجد اختلاف بين السجلات المحفوظة والسجلات الحالية للكود : '			+ @FACode
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				IF @FAStatusID <> 'Acquired' AND @FAStatusID <> 'Depreciated'
				BEGIN

					SET @ErrorMessage ='Status For :' + @FACode + ' Is : ' + @FAStatusID + ' , Status Must Be Acquired or Depreciated'
					
					IF @LanguageID = 2
						SET @ErrorMessage =' الحالة للكود :' + @FACode + ' هى  : ' + @FAStatusID + ' , والحالة لابد ان تكون اكتسب او مستهلكة'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @NetBookAmount	= @AcquisitionAmount + @AccumulatedAdditions - @AccumulatedDepreciation  + @LossAmount 
				
				SET @NetBookAmount	= DBO.Currency_GetRoundedValue(@NetBookAmount, @CurrencyID, -1)

				IF @NetBookAmount <> 0
				BEGIN

					SET @ErrorMessage = 'NetBook Amount Equal : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , For : '	
												+ @FACode + ' , The NetBook Amount Must Be Equal Zero'
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' صافى النقدى يساوى : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , للكود : '	
												+ @FACode + ' وصافى النقدى لابد ان يساوى صفر'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- START
				BEGIN

					-- ### ### ### Acquisition ### ### ### -- START
					IF @AcquisitionAmount > 0
					BEGIN
						
						--'Acquisition'
						SET @PostingProfileID = 1

						SET @DescriptionAr = 'عكس قيمة الامتلاك لـ : '			+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition value for : ' + @FACode

						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Acquisition Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب الامتلاك غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @AcquisitionAmount	,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Additions ### ### ### -- START
					IF @AccumulatedAdditions > 0
					BEGIN
						
						--'Additions'
						SET @PostingProfileID = 2

						SET @DescriptionAr = 'عكس قيمة الاضافات لـ : '		+ @FACode
						SET @DescriptionEn = 'Reverse Addition value for '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Additions Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب الاضافة على الاصول غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	0						, @AccumulatedAdditions	,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
						
					END
					
					-- ### ### ### Accumulated Depreciation For Acquisition ### ### ### -- START
					IF @AccumulatedDepreciationForAcquisition > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الامتلاك ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition Depreciation value for '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID	, 
																	'Ledger'				, @LedgerAccountID		, 
																	@AccumulatedDepreciationForAcquisition			, 0				,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					IF @AccumulatedDepreciationForAdditions > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3
						
						SET @DescriptionAr = 'عكس قيمة اهلاك الاضافات ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Addition Depreciation value for : '	+ @FACode
						
						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																	'Ledger'				, @LedgerAccountID		, 
																	@AccumulatedDepreciationForAdditions			, 0							,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					END
					
					-- ### ### ### Scrap ### ### ### -- START
					--'Scrap'
					BEGIN
						
						SET @PostingProfileID = 6
					
						SET @DescriptionAr = 'قيمة خسارة الاصول : '	+ @FACode
						SET @DescriptionEn = 'Loss Amount value for : '	+ @FACode

						EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
						IF @LedgerAccountID IS NULL
						BEGIN
		
							SET @ErrorMessage = 'Ledger Account is not defind, FA Code :'	+ @FACode
							
							IF @LanguageID = 2
								SET @ErrorMessage = 'حساب الاصول غير معرف ، للاصل : ' + @FACode
		
							RETURN

						END

						SET @ScrapAmount = @LossAmount * -1

						IF @ScrapAmount > 0
						BEGIN
							
							EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
																		'Ledger'				, @LedgerAccountID		, 
																		@ScrapAmount			, 0						,
																		0						, 0						, @CurrencyID				, NULL			,
																		@PostingProfileID		, NULL					, ''						,
																		@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																		NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																		NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																		@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

						END

					END
									
				END

				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- END
					
				FETCH NEXT FROM FADisposalsScrapTrans INTO	@FADisposalScrapTransID	, @DescriptionEn				, @DescriptionAr	, 
															@FAGroupID				, @FAID							, @FAStatusID_C		, 
															@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
															@DepreciationLastDate	, @AccumulatedDepreciation_C	,
															@AccumulatedDepreciationForAcquisition_C				,
															@AccumulatedDepreciationForAdditions_C					,
															@NetBook_C				, @LossAmount					,
															@FACode					, @FACompanyID					,
															@FAStatusID				, @DepreciationLastDate			,
															@AcquisitionAmount										,
															@AccumulatedAdditions									,
															@AccumulatedDepreciation								,
															@AccumulatedDepreciationForAcquisition					,
															@AccumulatedDepreciationForAdditions					,
															@NetBookAmount
			
			END

			CLOSE FADisposalsScrapTrans
			DEALLOCATE FADisposalsScrapTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		-- ### ### ### POST ### ### ###
		BEGIN

			--UPDATE AccountJournalTrans
			--	SET FADisposal = 1				,
			--		FADate		= @DisposalDate
			--WHERE AccountJournalID	= @ID_Journal
			--  AND VoucherID			= @VoucherID
			--  AND AccountTypeID		= 'FA'

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

			UPDATE FADisposalsScraps
				SET LedgerVoucherID	= @VoucherID
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsScraps_Delete
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsScraps_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE FADisposalsScraps_FinalApprove
CREATE PROCEDURE [dbo].[FADisposalsScraps_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FADisposalScrapID							INT					DECLARE @DisposalScrapCode							VARCHAR(50)
	DECLARE	@DisposalDate								DATE				DECLARE @DisposalStatusID							VARCHAR(50)
	DECLARE @DescriptionEn								VARCHAR(250)		DECLARE @DescriptionAr								VARCHAR(250)
		
	DECLARE	@PostingProfileID							INT					DECLARE	@TransCompanyID								INT

	DECLARE @JournalNameID								INT
	DECLARE @VoucherDate								DATE				DECLARE @VoucherID									VARCHAR(50)
	DECLARE	@MainCurrencyID								VARCHAR(4)			DECLARE @CurrencyID									VARCHAR(4)
	
	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID						INT
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate								DATE
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate								DATE
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans							INT
		
	DECLARE	@FADisposalScrapTransID						INT
	DECLARE @FAID										INT					DECLARE	@FACode										VARCHAR(50)
	DECLARE @FAGroupID									INT					DECLARE	@FACompanyID								INT
	DECLARE @FAStatusID									VARCHAR(50)			DECLARE @FAStatusID_C								VARCHAR(50)

	DECLARE	@AcquisitionAmount							DECIMAL(18,6)		DECLARE	@AcquisitionAmount_C						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions						DECIMAL(18,6)		DECLARE	@AccumulatedAdditions_C						DECIMAL(18,6)
	DECLARE @DepreciationLastDate						DATE				DECLARE @DepreciationLastDate_C						DATE
	DECLARE	@AccumulatedDepreciation					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation_C					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAcquisition_C	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions_C		DECIMAL(18,6)
	DECLARE	@NetBookAmount								DECIMAL(18,6)		DECLARE	@NetBook_C									DECIMAL(18,6)
	DECLARE	@ScrapAmount								DECIMAL(18,6)		DECLARE	@LossAmount									DECIMAL(18,6)
	
	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT					INT
		
	DECLARE @Note										VARCHAR(250)	
	
	DECLARE @FADepreciationID							INT					DECLARE	@MinimumValue								DECIMAL(18,6)
	DECLARE @AutomaticDepreciation						BIT					DECLARE @DepreciationDate							DATE

	DECLARE	@TransCount									INT					DECLARE @ErrorMessage								VARCHAR(250)
	
	SELECT	@FADisposalScrapID	= ID				, @DisposalScrapCode	= Code				,
			@DescriptionEn		= DescriptionEn		, @DescriptionAr		= DescriptionAr		,	
			@DisposalDate		= DisposalDate		, @DisposalStatusID		= DisposalStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM  FADisposalsScraps
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FADisposalsScraps'
	SET	@ReferenceTableRecordID = @ID 
	
	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		-- ###### Validate Transaction #######
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FADisposalsScrapTrans
		WHERE FADisposalScrapID	= @FADisposalScrapID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'There are Error in Transaction '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		-- ###### Validate Transaction #######

		SELECT	@JournalNameID			= FADisposalsScrapJN				,
				@MinimumValue			= MinimumValue						,
				@AutomaticDepreciation	= ISNULL(AutomaticDepreciation, 0)
			FROM FAParameter
		WHERE ID = 1

		IF @AutomaticDepreciation = 1
		BEGIN

			SET @FADepreciationID = NULL
			SET @DepreciationDate = DATEADD(DAY , -1 , CONVERT(DATE , @DisposalDate))

			DECLARE FADisposalsScrapTrans CURSOR FOR
				SELECT  FADST.ID , FADST.FAID , FADST.DescriptionEn , FADST.DescriptionAr
					FROM FADisposalsScrapTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
						WHERE FADisposalScrapID				= @FADisposalScrapID
						  AND CONVERT(DATE, @DisposalDate)	> ISNULL((DATEADD(DAY , 1 , CONVERT(DATE, FAT.DepreciationLastDate))), CONVERT(DATE ,FAT.AtServiceDate))
						  AND @MinimumValue					< FAT.NetBookAmount
						  AND FAT.StopDepreciationFlag		= 0
		
			OPEN FADisposalsScrapTrans
				
			FETCH NEXT FROM FADisposalsScrapTrans INTO @FADisposalScrapTransID , @FAID , @DescriptionEn , @DescriptionAr

			WHILE @@FETCH_STATUS = 0
			BEGIN
			
				EXECUTE FADepreciations_CreateAutomatic	@FADepreciationID	OUTPUT	,
														@FAID						, @DepreciationDate			,
														@DescriptionEn				, @DescriptionAr			,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														'FADisposalsScraps'			, @ID						,
														'FADisposalsScrapTrans'		, @FADisposalScrapTransID	,
														@CompanyID					, @UserID					,
														@LanguageID					, @ErrorMessage		OUTPUT

				FETCH NEXT FROM FADisposalsScrapTrans INTO @FADisposalScrapTransID , @FAID , @DescriptionEn , @DescriptionAr

			END

			CLOSE FADisposalsScrapTrans
			DEALLOCATE FADisposalsScrapTrans

			IF @FADepreciationID IS NOT NULL
			BEGIN

				EXECUTE FADepreciations_Calculate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FirstApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_Validate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FinalApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID

				UPDATE FADST
					SET FADST.FAStatusID							= FA.FAStatusID									,
						FADST.DepreciationLastDate					= FA.DepreciationLastDate						,
						FADST.FAGroupID 							= FA.FAGroupID 									,
						FADST.AcquisitionAmount 					= FA.AcquisitionAmount 							,
						FADST.AccumulatedAdditions 					= FA.AccumulatedAdditions						,
						FADST.AccumulatedDepreciation  				= FA.AccumulatedDepreciation 					,
						FADST.AccumulatedDepreciationForAcquisition	= FA.AccumulatedDepreciationForAcquisition 		,
						FADST.AccumulatedDepreciationForAdditions  	= FA.AccumulatedDepreciationForAdditions 		,
						FADST.NetBookAmount  						= FA.NetBookAmount								,
						FADST.LossAmount							= 0 - FA.NetBookAmount
					FROM FADisposalsScrapTrans FADST 
							INNER JOIN FATable FA ON FADST.FAID = FA.ID
				WHERE FADST.FADisposalScrapID = @ID

				EXECUTE FADisposalsScraps_Validate NULL , @ID , @CompanyID , @UserID , @LanguageID
			
			END

		END

		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			SET	@VoucherDate		= @DisposalDate
			
			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID			= @MainCurrencyID
			
			SET	@Note				= ''
			SET @ReferenceDocument	= NULL					
			SET @ReferenceDate		= NULL 
			
			SET @CreatedUser		= @UserID				
			SET @CreatedDate		= GETDATE()
			
			
			SET @DescriptionAr = 'اتلاف اصول ثابته : ' + ISNULL(@DescriptionAr , ' ')
		
			SET @DescriptionEn = 'Fixed Assets Scrap : ' + ISNULL(@DescriptionEn , ' ')
			
			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT @JournalNameID = FADisposalsScrapJN
					FROM FAParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal Name ID IS defined'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم دفتر القيد غير معرف' 
			
					RAISERROR( @ErrorMessage, 18 , 1)
					RETURN
		
				END

				SET @VoucherID	 = @DisposalScrapCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			,						 
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, 
														@CreatedDate		, @CompanyID				, @UserID				,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT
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
		
		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FADisposalsScraps'
			  AND MainReferenceTableRecordID	= @ID
			  AND ReferenceTableName			= 'FADisposalsScrapTrans'
			  AND ReferenceTableRecordID		NOT IN (SELECT T.ID FROM FADisposalsScrapTrans T WHERE T.FADisposalScrapID = @ID)

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN
			
			SET @ReferenceTableName	= 'FADisposalsScrapTrans'

			DECLARE FADisposalsScrapTrans CURSOR FOR
				SELECT  FADST.ID					, FADST.DescriptionEn			, FADST.DescriptionAr	, 
						FADST.FAGroupID				, FADST.FAID					, FADST.FAStatusID		, 
						FADST.AcquisitionAmount		, FADST.AccumulatedAdditions	,
						FADST.DepreciationLastDate	, FADST.AccumulatedDepreciation	, 
						FADST.AccumulatedDepreciationForAcquisition					, 
						FADST.AccumulatedDepreciationForAdditions					,
						FADST.NetBookAmount			, FADST.LossAmount				,
						FAT.Code					, FAT.FACompanyID				,
						FAT.FAStatusID				, FAT.DepreciationLastDate		,
						ISNULL(FAT.AcquisitionAmount		, 0)					,
						ISNULL(FAT.AccumulatedAdditions		, 0)					,
						ISNULL(FAT.AccumulatedDepreciation	, 0)					,
						FAT.AccumulatedDepreciationForAcquisition					,
						FAT.AccumulatedDepreciationForAdditions						,
						FAT.NetBookAmount
					FROM FADisposalsScrapTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
				WHERE FADisposalScrapID = @FADisposalScrapID	
		
			OPEN FADisposalsScrapTrans
				
			FETCH NEXT FROM FADisposalsScrapTrans INTO	@FADisposalScrapTransID	, @DescriptionEn				, @DescriptionAr	, 
														@FAGroupID				, @FAID							, @FAStatusID_C		, 
														@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
														@DepreciationLastDate	, @AccumulatedDepreciation_C	,
														@AccumulatedDepreciationForAcquisition_C				,
														@AccumulatedDepreciationForAdditions_C					,
														@NetBook_C				, @LossAmount					,
														@FACode					, @FACompanyID					,
														@FAStatusID				, @DepreciationLastDate			,
														@AcquisitionAmount										,
														@AccumulatedAdditions									,
														@AccumulatedDepreciation								,
														@AccumulatedDepreciationForAcquisition					,
														@AccumulatedDepreciationForAdditions					,
														@NetBookAmount
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableRecordID = @FADisposalScrapTransID
				
				IF @FAStatusID_C								<> @FAStatusID
					OR @DepreciationLastDate_C					<> @DepreciationLastDate
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedAdditions_C					<> @AccumulatedAdditions
					OR @AccumulatedDepreciation_C				<> @AccumulatedDepreciation
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedDepreciationForAcquisition_C	<> @AccumulatedDepreciationForAcquisition
					OR @AccumulatedDepreciationForAdditions_C	<> @AccumulatedDepreciationForAdditions
					OR @NetBook_C								<> @NetBookAmount
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage ='There Is A Difference Between Saved Records And Current Records For : ' + @FACode
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =' يوجد اختلاف بين السجلات المحفوظة والسجلات الحالية للكود : '			+ @FACode
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				IF @FAStatusID <> 'Acquired' AND @FAStatusID <> 'Depreciated'
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage ='Status For :' + @FACode + ' Is : ' + @FAStatusID + ' , Status Must Be Acquired or Depreciated'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =' الحالة للكود :' + @FACode + ' هى  : ' + @FAStatusID + ' , والحالة لابد ان تكون اكتسب او مستهلكة'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @NetBookAmount	= @AcquisitionAmount + @AccumulatedAdditions - @AccumulatedDepreciation  + @LossAmount 
				
				SET @NetBookAmount	= DBO.Currency_GetRoundedValue(@NetBookAmount, @CurrencyID, -1)

				IF @NetBookAmount <> 0
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage = 'NetBook Amount Equal : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , For : '	+ @FACode + ' , The NetBook Amount Must Be Equal Zero'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = ' صافى النقدى يساوى : ' + CONVERT(VARCHAR(40) , @NetBookAmount )	+ ' , للكود : '	+ @FACode + ' وصافى النقدى لابد ان يساوى صفر'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- START
				BEGIN

					-- ### ### ### Acquisition ### ### ### -- START
					IF @AcquisitionAmount > 0
					BEGIN
						
						--'Acquisition'
						SET @PostingProfileID = 1

						SET @DescriptionAr = 'عكس قيمة الامتلاك لـ : '			+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition value for : ' + @FACode

						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, 0						, @AcquisitionAmount		,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					-- ### ### ### Accumulated Additions ### ### ### -- START
					IF @AccumulatedAdditions > 0
					BEGIN
						
						--'Additions'
						SET @PostingProfileID = 2

						SET @DescriptionAr = 'عكس قيمة الاضافات لـ : '		+ @FACode
						SET @DescriptionEn = 'Reverse Addition value for '	+ @FACode
						
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, 0						, @AccumulatedAdditions		,
																	0						, 0						, @CurrencyID				,NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
						
					END
					
					-- ### ### ### Accumulated Depreciation For Acquisition ### ### ### -- START
					IF @AccumulatedDepreciationForAcquisition > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3

						SET @DescriptionAr = 'عكس قيمة اهلاك الامتلاك ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Acquisition Depreciation value for '	+ @FACode
					
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, @AccumulatedDepreciationForAcquisition			, 0				,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
					END
					
					IF @AccumulatedDepreciationForAdditions > 0
					BEGIN
						
						--'Depreciation'
						SET @PostingProfileID = 3
						
						SET @DescriptionAr = 'عكس قيمة اهلاك الاضافات ل : '					+ @FACode
						SET @DescriptionEn = 'Reverse Addition Depreciation value for : '	+ @FACode
						
						EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																	@FAID					, @AccumulatedDepreciationForAdditions				, 0				,
																	0						, 0						, @CurrencyID				, NULL			,
																	@PostingProfileID		, NULL					, ''						,
																	@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																	NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																	NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																	@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					END
					
					-- ### ### ### Scrap ### ### ### -- START
					--'Scrap'
					BEGIN
						
						SET @PostingProfileID = 6
					
						SET @DescriptionAr = 'قيمة خسارة الاصول : '	+ @FACode
						SET @DescriptionEn = 'Loss Amount value for : '	+ @FACode

						SET @ScrapAmount = @LossAmount * -1

						IF @ScrapAmount > 0
						BEGIN
							
							EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 'FA'			,
																		@FAID					, @ScrapAmount			, 0							,
																		0						, 0						, @CurrencyID				, NULL			,
																		@PostingProfileID		, NULL					, ''						,
																		@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
																		NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
																		NULL					, @FACompanyID			, @UserID					, @LanguageID	, 
																		@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

						END
						ELSE
						BEGIN
						
							UPDATE FATable
								SET FAStatusID = 'Scrapped'
							WHERE ID = @FAID

						END

					END
									
				END
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- END
			
				UPDATE FATable
					SET DisposalDate		= @DisposalDate ,
						ScrapAmount			= @ScrapAmount	,
						ProfitLossAmount	= @LossAmount
				WHERE ID = @FAID
					
				FETCH NEXT FROM FADisposalsScrapTrans INTO	@FADisposalScrapTransID	, @DescriptionEn				, @DescriptionAr	, 
															@FAGroupID				, @FAID							, @FAStatusID_C		, 
															@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
															@DepreciationLastDate	, @AccumulatedDepreciation_C	,
															@AccumulatedDepreciationForAcquisition_C				,
															@AccumulatedDepreciationForAdditions_C					,
															@NetBook_C				, @LossAmount					,
															@FACode					, @FACompanyID					,
															@FAStatusID				, @DepreciationLastDate			,
															@AcquisitionAmount										,
															@AccumulatedAdditions									,
															@AccumulatedDepreciation								,
															@AccumulatedDepreciationForAcquisition					,
															@AccumulatedDepreciationForAdditions					,
															@NetBookAmount
			
			END

			CLOSE FADisposalsScrapTrans
			DEALLOCATE FADisposalsScrapTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		-- ### ### ### POST ### ### ###
		BEGIN

			UPDATE AccountJournalTrans
				SET FADisposal = 1				,
					FADate		= @DisposalDate
			WHERE AccountJournalID	= @ID_Journal
			  AND VoucherID			= @VoucherID
			  AND AccountTypeID		= 'FA'

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
												@CompanyID	, @UserID		, @LanguageID
			UPDATE FADisposalsScraps
				SET DisposalStatusID		= 'Approved'	,
					PostedUser				= @UserID		,
					PostedDate				= GETDATE()		,
					LedgerVoucherID			= @VoucherID
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Requested '
		ELSE IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsScraps_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsScraps_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @DisposalStatusID				VARCHAR(50)

	DECLARE	@TransCount						INT				DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@DisposalStatusID = DisposalStatusID
		FROM FADisposalsScraps
	WHERE ID = @ID
	
	IF @DisposalStatusID IN ('Created' , 'Requested')
	BEGIN
	
		UPDATE FADisposalsScraps
			SET DisposalStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE FADisposalsScraps_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة منشأة او مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsScraps_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsScraps_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @DisposalStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID			VARCHAR(50)

	DECLARE	@TransCount				INT				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@DisposalStatusID	= DisposalStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FADisposalsScraps
	WHERE ID = @ID
	
	IF @DisposalStatusID IN ('Created' , 'Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FADisposalsScraps'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		DELETE Dimensions
			WHERE LinkedTable = 'FADisposalsScrapTrans'
			  AND EXISTS (SELECT ID FROM FADisposalsScrapTrans
							WHERE FADisposalScrapID	= @ID
							  AND ID				= Dimensions.LinkedRecordID)

		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FADisposalsScraps'
			  AND MainReferenceTableRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		DELETE FROM FADisposalsScrapTrans
			WHERE FADisposalScrapID = @ID 
		
		UPDATE FADisposalsScraps
			SET DisposalStatusID	= 'Rejected'	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة او مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FADisposalsScraps_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsScraps_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @DisposalStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT					DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@TransCount				INT					DECLARE @ErrorMessage			VARCHAR(250)

	SELECT	@DisposalStatusID	= DisposalStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FADisposalsScraps
	WHERE ID = @ID
	
	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		UPDATE FADisposalsScraps
			SET DisposalStatusID = 'Created'
		WHERE ID = @ID

		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FADisposalsScraps'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be  Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsScraps_Validate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FADisposalsScraps_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FADisposalScrapID				INT
	DECLARE @DisposalDate					DATE			DECLARE	@DisposalStatusID				VARCHAR(50)	
	DECLARE	@TransCount						INT				DECLARE @ErrorMessage					VARCHAR(250)	

	SELECT	@FADisposalScrapID	= ID				,
			@DisposalStatusID	= DisposalStatusID	, 
			@DisposalDate		= DisposalDate				
		FROM  FADisposalsScraps
	WHERE ID = @ID
	
	IF @DisposalStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FADisposalsScrapTrans
		WHERE FADisposalScrapID	= @FADisposalScrapID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'There are Error in Transaction '  
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Status Must Be Requested '
		ELSE IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FADisposalsScrapsRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsScrapsRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE
	
	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)

	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)

	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)
	
	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Sites							VARCHAR(250)
	DECLARE @SitesDescriptionEn				VARCHAR(MAX)		DECLARE @SitesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Stores							VARCHAR(250)
	DECLARE @StoresDescriptionEn			VARCHAR(MAX)		DECLARE @StoresDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Locations						VARCHAR(250)
	DECLARE @LocationsDescriptionEn			VARCHAR(MAX)		DECLARE @LocationsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Organizations					VARCHAR(250)
	DECLARE @OrganizationsDescriptionEn		VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @Projects						VARCHAR(250)
	DECLARE @ProjectsDescriptionEn			VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Employees						VARCHAR(250)
	DECLARE @EmployeesDescriptionEn			VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr			VARCHAR(MAX)
	 
	SELECT	@PeriodRangeID		= PeriodRangeID						,
			@FromDate				= CONVERT( DATE , FromDate	)	, @ToDate				= CONVERT( DATE , ToDate )	,
			@Companies				= Companies						,
			@FAClassifications		= FAClassifications				, @FAGroups				= FAGroups					,
			@FACategories			= FACategories					, @FAs					= FAs						, 
			@Sites					= Sites							, @Stores				= Stores					,
			@Locations				= Locations						, 
			@Organizations			= Organizations					, @Projects				= Projects					, 
			@Employees				= Employees
		FROM FADisposalsScrapsRpt  
	WHERE ID = @ID
	
	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	
	END

	-- Delete Temp Table
	DELETE FROM FADisposalsScrapsTemp
		WHERE RptID = @ID  
	
	--### @Companies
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

	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAClassifications , '') = ''
	BEGIN
		
		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN
		
		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FACategories , '') = ''
	BEGIN
		
		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
		
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
	
	END
	
	
	--### FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAs , '') = ''
	BEGIN
		
		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))

	END
	
	--### @Organizations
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

	--### @Sites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE ISNULL(@Sites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1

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
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE ISNULL(@Stores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1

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
	
	--### @Locations
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
		FROM FALocations
	WHERE ISNULL(@Locations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Locations , '') = ''
	BEGIN

		SET @Locations				= NULL
		SET @LocationsDescriptionEn = 'All'
		SET @LocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @LocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @LocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Projects , '') = ''
	BEGIN

		SET @Projects				= NULL
		SET @ProjectsDescriptionEn	= 'All'
		SET @ProjectsDescriptionAr	= 'الكل'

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

	--### @Employees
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

	UPDATE FADisposalsScrapsRpt
		SET CompanyID						= @CompanyID						,
			FromDate						= @FromDate							,
			ToDate							= @ToDate							,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			SitesDescriptionEn				= @SitesDescriptionEn				, 
			SitesDescriptionAr				= @SitesDescriptionAr				, 
			StoresDescriptionEn				= @StoresDescriptionEn				,
			StoresDescriptionAr				= @StoresDescriptionAr				,
			LocationsDescriptionEn			= @LocationsDescriptionEn			, 
			LocationsDescriptionAr			= @LocationsDescriptionAr			, 
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		, 
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			, 
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			, 
			EmployeesDescriptionEn			= @EmployeesDescriptionEn			,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr
	WHERE ID = @ID

	--##### INSERT DisposalsSales DATA  #####
			
	INSERT INTO FADisposalsScrapsTemp
        (	CompanyID									, RptID							,
			FADisposalScrapID							, FADisposalScrapTransID		,
			FAGroupID									, FAGroupDescriptionEn			, FAGroupDescriptionAr			, 
			FAID										, FADescriptionEn				, FADescriptionAr				, 
			FACompanyID									, OrgID							, 
			SiteID										, StoreID						, FALocationID					, 
			ProjectID									, EmpID							, 
			AcquisitionDate								, AtServiceDate					, 
			AcquisitionAmount							, AccumulatedAdditions			, DepreciationLastDate			, 
			AccumulatedDepreciation						, AccumulatedDepreciationForAcquisition							, 
			AccumulatedDepreciationForAdditions			, 
			NetBookAmount								, ScrapDate						, LossAmount					)
	SELECT 
			FADST.CompanyID								, @ID							,
			FADS.ID										, FADST.ID						,
			FADST.FAGroupID								, FAG.DescriptionEn				, FAG.DescriptionAr				, 							
			FADST.FAID									, FADST.DescriptionEn			, FADST.DescriptionAr			, 
			FAT.FACompanyID								, FAT.OrgID						, 
			FAT.SiteID									, FAT.StoreID					, FAT.FALocationID				, 
			FAT.ProjectID								, FAT.EmpID						, 
			FAT.AcquisitionDate							, FAT.AtServiceDate				, 
			FADST.AcquisitionAmount						, FADST.AccumulatedAdditions	, FADST.DepreciationLastDate	, 
			FADST.AccumulatedDepreciation				, FADST.AccumulatedDepreciationForAcquisition					, 
			FADST.AccumulatedDepreciationForAdditions	, 
			FADST.NetBookAmount							, FADS.DisposalDate				, FADST.LossAmount
		FROM FADisposalsScraps FADS 
				INNER JOIN FADisposalsScrapTrans FADST	ON FADS.ID			= FADST.FADisposalScrapID
				INNER JOIN FATable FAT					ON FADST.FAID		= FAT.ID 
				INNER JOIN FAGroups FAG					ON FAT.FAGroupID	= FAG.ID
	WHERE FADS.DisposalStatusID					= 'Approved'
	  AND CONVERT(DATE , FADS.DisposalDate	)	>= @FromDate
	  AND CONVERT(DATE , FADS.DisposalDate	)	<= @ToDate
	  AND (@Companies IS NULL 
		OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID						FROM #Companies			WHERE ID = @ID))
	  AND (@FAClassifications IS NULL 
		OR FAT.FAClassificationID	IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications	WHERE ID = @ID))
	  AND (@FAGroups IS NULL 
		OR FADST.FAGroupID			IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
	  AND (@FACategories IS NULL 
		OR FAT.FACategoryID			IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
	  AND (@FAs IS NULL 
		OR FADST.FAID				IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
	  AND (@Companies IS NULL 
		OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID						FROM #Companies			WHERE ID = @ID))
	  AND (@Sites IS NULL
		OR FAT.SiteID				IN (SELECT #Sites.SiteID							FROM #Sites				WHERE ID = @ID))
	  AND ( @Stores IS NULL
		OR FAT.StoreID				IN (SELECT #Stores.StoreID							FROM #Stores			WHERE ID = @ID))
	  AND ( @Organizations IS NULL
		OR FAT.OrgID				IN (SELECT #Organizations.OrgID						FROM #Organizations		WHERE ID = @ID))
	  AND ( @Locations IS NULL
		OR FAT.FALocationID			IN (SELECT #Locations.LocationID					FROM #Locations			WHERE ID = @ID))
	  AND ( @Projects IS NULL
		OR FAT.ProjectID			IN (SELECT #Projects.ProjectID						FROM #Projects			WHERE ID = @ID))
	  AND ( @Employees IS NULL
		OR FAT.EmpID				IN (SELECT #Employees.EmpID							FROM #Employees			WHERE ID = @ID))
	
END



-- SQL_STORED_PROCEDURE FADisposalsScrapTrans_CreateAutomatic

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FADisposalsScrapTrans_CreateAutomatic]
	@FADisposalScrapID			INT					, @DisposalsScrapTransID	INT				OUTPUT	,
	@FAID						INT					, 
	@DescriptionEn				NVARCHAR(255)		, @DescriptionAr			NVARCHAR(255)			,
	@Temp1						INT					, @Temp2					INT						,
	@Temp3						INT					, @Temp4					INT						,
	@Temp5						INT					, @Temp6					INT						,
	@Temp7						INT					, @Temp8					INT						,
	@Temp9						INT					,
	@ReferenceTableName			NVARCHAR(255)		, @ReferenceTableRecordID	INT						,
	@CompanyID					INT					, @UserID					INT						, 
	@LanguageID					INT					, @ErrorMessage				VARCHAR(250)	OUTPUT	
AS	
BEGIN
	
	INSERT INTO FADisposalsScrapTrans
        (	CompanyID								, FADisposalScrapID						, FAGroupID				, FAID			, 
			FACode									, DescriptionEn							, DescriptionAr			, FAStatusID	, 
			AcquisitionAmount						, AccumulatedAdditions					, DepreciationLastDate	, 
			AccumulatedDepreciation					, AccumulatedDepreciationForAcquisition	, 
			AccumulatedDepreciationForAdditions		, NetBookAmount							, LossAmount			, 
			ValidateCheck							, ValidateNote							, ReferenceTableName	,
			ReferenceTableRecordID					, Note
		)
	SELECT	@CompanyID								, @FADisposalScrapID					, FAGroupID				, ID			, 
			Code									, DescriptionEn							, DescriptionAr			, FAStatusID	, 
			AcquisitionAmount						, AccumulatedAdditions					, DepreciationLastDate	, 
			AccumulatedDepreciation					, AccumulatedDepreciationForAcquisition	, 
			AccumulatedDepreciationForAdditions		, NetBookAmount							, 0						, 
			1										, NULL									, @ReferenceTableName	,
			@ReferenceTableRecordID					, NULL		
		FROM FATable
	WHERE ID = @FAID
	
	SET @DisposalsScrapTransID = SCOPE_IDENTITY()

	IF @DisposalsScrapTransID IS NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = ' Fixed Assets Disposal Scrap Trans is not genereate '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = ' لم يتم انشاء حركة بيع اصول ثابتة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FAGroupsRpt_Create
-- =============================================
-- Author:		<Farah,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAGroupsRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr		VARCHAR(MAX)

	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupDescriptionAr				VARCHAR(MAX)							
	
	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoryDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoryDescriptionAr			VARCHAR(MAX)
	
	DECLARE @LedgerAccountID				INT					DECLARE @AccountCode						VARCHAR(50)
	DECLARE @AccountDescriptionEn			VARCHAR(250)		DECLARE @AccountDescriptionAr				VARCHAR(250)
	
	DECLARE @DepreciationExpenseAccountID	INT					DECLARE @DepreciationExpenseAccountCode		VARCHAR(50)
	DECLARE @ExpenseAccountDescriptionEn	VARCHAR(250)		DECLARE @ExpenseAccountDescriptionAr		VARCHAR(250)
	
	DECLARE @DepreciationTypes				VARCHAR(250)
	DECLARE @DepreciationDescriptionEn		VARCHAR(250)		DECLARE @DepreciationDescriptionAr			VARCHAR(250)			
	
	SELECT	@Companies				= Companies				, 
			@FAClassifications		= FAClassifications		,
			@FAGroups				= FAGroups				, 
			@FACategories			= FACategories					
		FROM FAGroupsRpt
	WHERE ID = @ID

	-- Delete Temp Table
	DELETE FROM FAGroupsTemp
		WHERE RptID = @ID  
	
	--### @Companies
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


	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAClassifications , '') = ''
	BEGIN

		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
															FROM #FAClassifications
														ORDER BY DescriptionEn
														FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
															FROM #FAClassifications
														ORDER BY DescriptionEn
														FOR XML PATH(''))

	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN

		SET @FAGroups				= NULL
		SET @FAGroupDescriptionEn	= 'All'
		SET @FAGroupDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))	
	END

	--### FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FACategories , '') = ''
	BEGIN

		SET @FACategories				= NULL
		SET @FACategoryDescriptionEn	= 'All'
		SET @FACategoryDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FACategoryDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FACategories
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoryDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FACategories
											ORDER BY DescriptionEn
											FOR XML PATH(''))	
	END

	UPDATE FAGroupsRpt
		SET FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupDescriptionEn			= @FAGroupDescriptionEn				,
			FAGroupDescriptionAr			= @FAGroupDescriptionAr				,
			FACategoryDescriptionEn			= @FACategoryDescriptionEn			,
			FACategoryDescriptionAr			= @FACategoryDescriptionAr
	WHERE ID = @ID

	--##### INSERT TRANSFER DATA  #####

	INSERT INTO FAGroupsTemp
        (	RptID						, CompanyID						,
			FAClassificationID			, FAClassificationDescriptionEn	, FAClassificationDescriptionAr			,
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr					,
			FACategoryID				, FACategoryDescriptionEn		, FACategoryDescriptionAr				,
			AcquisitionLedgerID			, AcquisitionLedgerCode			, AcquisitionLedgerDescriptionEn		, AcquisitionLedgerDescriptionAr		,
			AdditionLedgerID			, AdditionLedgerCode			, AdditionLedgerDescriptionEn			, AdditionLedgerDescriptionAr			,
			DepreciationLedgerID		, DepreciationLedgerCode		, DepreciationLedgerDescriptionEn		, DepreciationLedgerDescriptionAr		,
			ExpenseDepreciationLedgerID	, ExpenseDepreciationLedgerCode	, ExpenseDepreciationLedgerDescriptionEn, ExpenseDepreciationLedgerDescriptionAr,
			SaleLedgerID				, SaleLedgerCode				, SaleLedgerDescriptionEn				, SaleLedgerDescriptionAr				,
			ScrapLedgerID				, ScrapLedgerCode				, ScrapLedgerDescriptionEn				, ScrapLedgerDescriptionAr				)
	SELECT 
			@ID							, @CompanyID					,
			FACL.ID						, FACL.DescriptionEn			, FACL.DescriptionAr					,
			FAG.ID						, FAG.DescriptionEn				, FAG.DescriptionAr						,
			FACA.ID						, FACA.DescriptionEn			, FACA.DescriptionAr					,
			NULL						, NULL							, NULL 									, NULL									,
			NULL						, NULL							, NULL 									, NULL									,
			NULL						, NULL							, NULL 									, NULL									,
			NULL						, NULL							, NULL 									, NULL									,
			NULL						, NULL							, NULL 									, NULL									,
			NULL						, NULL							, NULL 									, NULL
		FROM FAGroups FAG 
				LEFT JOIN FAClassifications FACL	ON FAG.FAClassificationID	= FACL.ID
				LEFT OUTER JOIN FACategories FACA	ON FAG.ID					= FACA.FAGroupID
	WHERE (@FAClassifications	IS NULL
			OR FACL.ID		IN (SELECT #FAClassifications.FAClassificationID FROM #FAClassifications WHERE ID = @ID	))
	  AND (@FAGroups			IS NULL 
			OR FAG.ID		IN (SELECT #FAGroups.FAGroupID	FROM #FAGroups WHERE ID = @ID))
	  AND (@FACategories		IS NULL
			OR FACA.ID		IN (SELECT #FACategories.FACategoryID FROM #FACategories WHERE ID = @ID	))
	  -- AND (@Companies					IS NULL 
			--OR FAG.CompanyID			IN (SELECT #Companies.CompanyID		FROM #Companies		WHERE ID = @ID))

	--### Acquisition  1  ### Start
	UPDATE FAGT 
		SET AcquisitionLedgerID	= FAPPD.LedgerAccountID
		FROM FAGroupsTemp FAGT
			INNER JOIN FAPostingProfileDetails FAPPD	ON	FAPPD.FAPostingProfileID	= 1
														AND	FAPPD.PostingTypeID			= 'Group' 
														AND FAPPD.FAGroupID				= FAGT.FAGroupID
	WHERE FAGT.RptID = @ID
	
	SET @LedgerAccountID = NULL

	SELECT @LedgerAccountID = LedgerAccountID
		FROM FAPostingProfileDetails
	WHERE FAPostingProfileID	= 1
	  AND PostingTypeID			= 'ALL'

	UPDATE FAGroupsTemp 
		SET AcquisitionLedgerID	= @LedgerAccountID
	WHERE RptID					= @ID
	  AND AcquisitionLedgerID	IS NULL

	 UPDATE FAGT 
		SET FAGT.AcquisitionLedgerCode			= LT.Code				,
			FAGT.AcquisitionLedgerDescriptionEn	= LT.DescriptionEn		,
			FAGT.AcquisitionLedgerDescriptionAr	= LT.DescriptionAr
		FROM FAGroupsTemp FAGT
			INNER JOIN LedgerTable	LT	ON LT.ID	= FAGT.AcquisitionLedgerID
	WHERE FAGT.RptID = @ID
	--### Acquisition  1  ### End
	
	--### Addition 2  ### Start
	UPDATE FAGT 
		SET AdditionLedgerID	= FAPPD.LedgerAccountID
		FROM FAGroupsTemp FAGT
			INNER JOIN FAPostingProfileDetails FAPPD	ON	FAPPD.FAPostingProfileID	= 2
														AND	FAPPD.PostingTypeID			= 'Group' 
														AND FAPPD.FAGroupID				= FAGT.FAGroupID
	WHERE FAGT.RptID = @ID
	
	SET @LedgerAccountID = NULL

	SELECT @LedgerAccountID = LedgerAccountID
		FROM FAPostingProfileDetails
	WHERE FAPostingProfileID	= 2
	  AND PostingTypeID			= 'ALL'

	UPDATE FAGroupsTemp 
		SET AdditionLedgerID	= @LedgerAccountID
	WHERE RptID					= @ID
	  AND AdditionLedgerID	IS NULL

	 UPDATE FAGT 
		SET FAGT.AdditionLedgerCode				= LT.Code				,
			FAGT.AdditionLedgerDescriptionEn	= LT.DescriptionEn		,
			FAGT.AdditionLedgerDescriptionAr	= LT.DescriptionAr
		FROM FAGroupsTemp FAGT
			INNER JOIN LedgerTable	LT	ON LT.ID	= FAGT.AdditionLedgerID
	WHERE FAGT.RptID = @ID
	--### Addition 2  ### End

	--### Depreciation 3 Ledger  ### Start
	UPDATE FAGT 
		SET DepreciationLedgerID	= FAPPD.LedgerAccountID
		FROM FAGroupsTemp FAGT
			INNER JOIN FAPostingProfileDetails FAPPD	ON	FAPPD.FAPostingProfileID	= 3
														AND	FAPPD.PostingTypeID			= 'Group' 
														AND FAPPD.FAGroupID				= FAGT.FAGroupID
	WHERE FAGT.RptID = @ID
	
	SET @LedgerAccountID = NULL

	SELECT @LedgerAccountID = LedgerAccountID
		FROM FAPostingProfileDetails
	WHERE FAPostingProfileID	= 3
	  AND PostingTypeID			= 'ALL'

	UPDATE FAGroupsTemp 
		SET DepreciationLedgerID	= @LedgerAccountID
	WHERE RptID					= @ID
	  AND DepreciationLedgerID	IS NULL

	 UPDATE FAGT 
		SET FAGT.DepreciationLedgerCode				= LT.Code				,
			FAGT.DepreciationLedgerDescriptionEn	= LT.DescriptionEn		,
			FAGT.DepreciationLedgerDescriptionAr	= LT.DescriptionAr
		FROM FAGroupsTemp FAGT
			INNER JOIN LedgerTable	LT	ON LT.ID	= FAGT.DepreciationLedgerID
	WHERE FAGT.RptID = @ID
	--### Depreciation 3 Ledger  ### End

	--### Depreciation 3 Offset  ### Start
	UPDATE FAGT 
		SET ExpenseDepreciationLedgerID	= FAPPD.OffsetLedgerAccountID
		FROM FAGroupsTemp FAGT
			INNER JOIN FAPostingProfileDetails FAPPD	ON	FAPPD.FAPostingProfileID	= 3
														AND	FAPPD.PostingTypeID			= 'Group' 
														AND FAPPD.FAGroupID				= FAGT.FAGroupID
	WHERE FAGT.RptID = @ID
	
	SET @LedgerAccountID = NULL

	SELECT @LedgerAccountID = OffsetLedgerAccountID
		FROM FAPostingProfileDetails
	WHERE FAPostingProfileID	= 3
	  AND PostingTypeID			= 'ALL'

	UPDATE FAGroupsTemp 
		SET ExpenseDepreciationLedgerID	= @LedgerAccountID
	WHERE RptID							= @ID
	  AND ExpenseDepreciationLedgerID	IS NULL

	 UPDATE FAGT 
		SET FAGT.ExpenseDepreciationLedgerCode			= LT.Code				,
			FAGT.ExpenseDepreciationLedgerDescriptionEn	= LT.DescriptionEn		,
			FAGT.ExpenseDepreciationLedgerDescriptionAr	= LT.DescriptionAr
		FROM FAGroupsTemp FAGT
			INNER JOIN LedgerTable	LT	ON LT.ID	= FAGT.ExpenseDepreciationLedgerID
	WHERE FAGT.RptID = @ID
	--### Depreciation 3 Offset ### Start

	--### Sale 5 ### Start
	UPDATE FAGT 
		SET SaleLedgerID	= FAPPD.LedgerAccountID
		FROM FAGroupsTemp FAGT
			INNER JOIN FAPostingProfileDetails FAPPD	ON	FAPPD.FAPostingProfileID	= 5
														AND	FAPPD.PostingTypeID			= 'Group' 
														AND FAPPD.FAGroupID				= FAGT.FAGroupID
	WHERE FAGT.RptID = @ID
	
	SET @LedgerAccountID = NULL

	SELECT @LedgerAccountID = LedgerAccountID
		FROM FAPostingProfileDetails
	WHERE FAPostingProfileID	= 5
	  AND PostingTypeID			= 'ALL'

	UPDATE FAGroupsTemp 
		SET SaleLedgerID	= @LedgerAccountID
	WHERE RptID					= @ID
	  AND SaleLedgerID	IS NULL

	 UPDATE FAGT 
		SET FAGT.SaleLedgerCode				= LT.Code				,
			FAGT.SaleLedgerDescriptionEn	= LT.DescriptionEn		,
			FAGT.SaleLedgerDescriptionAr	= LT.DescriptionAr
		FROM FAGroupsTemp FAGT
			INNER JOIN LedgerTable	LT	ON LT.ID	= FAGT.SaleLedgerID
	WHERE FAGT.RptID = @ID
	--### Sale 5 ### End

	--### Scrap 6 ### Start
	UPDATE FAGT 
		SET ScrapLedgerID	= FAPPD.LedgerAccountID
		FROM FAGroupsTemp FAGT
			INNER JOIN FAPostingProfileDetails FAPPD	ON	FAPPD.FAPostingProfileID	= 6
														AND	FAPPD.PostingTypeID			= 'Group' 
														AND FAPPD.FAGroupID				= FAGT.FAGroupID
	WHERE FAGT.RptID = @ID
	
	SET @LedgerAccountID = NULL

	SELECT @LedgerAccountID = LedgerAccountID
		FROM FAPostingProfileDetails
	WHERE FAPostingProfileID	= 6
	  AND PostingTypeID			= 'ALL'

	UPDATE FAGroupsTemp 
		SET ScrapLedgerID	= @LedgerAccountID
	WHERE RptID					= @ID
	  AND ScrapLedgerID	IS NULL

	 UPDATE FAGT 
		SET FAGT.ScrapLedgerCode			= LT.Code				,
			FAGT.ScrapLedgerDescriptionEn	= LT.DescriptionEn		,
			FAGT.ScrapLedgerDescriptionAr	= LT.DescriptionAr
		FROM FAGroupsTemp FAGT
			INNER JOIN LedgerTable	LT	ON LT.ID	= FAGT.ScrapLedgerID
	WHERE FAGT.RptID = @ID
	--### Scrap 6 ### End

END



-- SQL_STORED_PROCEDURE FAListAdditionsRpt_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAListAdditionsRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE
	
	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(250)		DECLARE @CompaniesDescriptionAr			VARCHAR(250)
	
	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)				
	
	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)

	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(MAX)					
	
	DECLARE @FAStatus						VARCHAR(250)
	DECLARE @FAStatusDescriptionEn			VARCHAR(MAX)		DECLARE @FAStatusDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @Sites							VARCHAR(250)
	DECLARE @SitesDescriptionEn				VARCHAR(MAX)		DECLARE @SitesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Stores							VARCHAR(250)
	DECLARE @StoresDescriptionEn			VARCHAR(MAX)		DECLARE @StoresDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @Locations						VARCHAR(250)
	DECLARE @LocationsDescriptionEn			VARCHAR(MAX)		DECLARE @LocationsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Organizations					VARCHAR(250)
	DECLARE @OrganizationsDescriptionEn		VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @Projects						VARCHAR(250)
	DECLARE @ProjectsDescriptionEn			VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Employees						VARCHAR(250)
	DECLARE @EmployeesDescriptionEn			VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr			VARCHAR(MAX)
	 
	SELECT	@Companies				= Companies						, @PeriodRangeID		= PeriodRangeID				,
			@FromDate				= CONVERT( DATE , FromDate	)	, @ToDate				= CONVERT( DATE , ToDate )	,
			@FAClassifications		= FAClassifications				,
			@FAGroups				= FAGroups						, @FACategories			= FACategories				,
			@FAs					= FAs							, @FAStatus				= FAStatus					,
			@Sites					= Sites							, @Stores				= Stores					,
			@Locations				= Locations						, 
			@Organizations			= Organizations					, @Projects				= Projects					, 
			@Employees				= Employees
		FROM FAListAdditionsRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID)

	END
	-- Delete Temp Table
	DELETE FROM FAListAdditionsTemp
		WHERE RptID = @ID  
	
	--### @Companies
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

	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAClassifications , '') = ''
	BEGIN

		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN

		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
												
	END

	--### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FACategories , '') = ''
	BEGIN

		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END
	
	--### FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAs , '') = ''
	BEGIN

		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAs
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAs
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END
	
	--### FAStatus
	SELECT @ID AS ID , ID AS FAStatusID , DescriptionEn , DescriptionAr INTO #FAStatus
		FROM FAStatus
	WHERE ISNULL(@FAStatus , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAStatus , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAStatus , '') = ''
	BEGIN

		SET @FAStatus				= NULL
		SET @FAStatusDescriptionEn	= 'All'
		SET @FAStatusDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END
	
	--### @Sites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE ISNULL(@Sites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1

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
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE ISNULL(@Stores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1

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
	
	--### @Organizations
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

	--### @Location
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
		FROM FALocations
	WHERE ISNULL(@Locations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Locations , '') = ''
	BEGIN

		SET @Locations				= NULL
		SET @LocationsDescriptionEn = 'All'
		SET @LocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @LocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @LocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Projects , '') = ''
	BEGIN

		SET @Projects				= NULL
		SET @ProjectsDescriptionEn	= 'All'
		SET @ProjectsDescriptionAr	= 'الكل'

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

	--### @Employees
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

	UPDATE FAListAdditionsRpt
		SET CompanyID						= @CompanyID						,
			FromDate						= @FromDate							,
			ToDate							= @ToDate							,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			FAStatusDescriptionEn			= @FAStatusDescriptionEn			,
			FAStatusDescriptionAr			= @FAStatusDescriptionAr			,
			SitesDescriptionEn				= @SitesDescriptionEn				, 
			SitesDescriptionAr				= @SitesDescriptionAr				, 
			StoresDescriptionEn				= @StoresDescriptionEn				,
			StoresDescriptionAr				= @StoresDescriptionAr				,
			LocationsDescriptionEn			= @LocationsDescriptionEn			, 
			LocationsDescriptionAr			= @LocationsDescriptionAr			, 
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		, 
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			, 
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			, 
			EmployeesDescriptionEn			= @EmployeesDescriptionEn			,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr
	WHERE ID = @ID

	--##### INSERT TRANSFER DATA  #####

	INSERT INTO FAListAdditionsTemp
        (	RptID						, CompanyID						, 
			FAGroupID					, FAGroupDescriptionEn			, FAGroupDescriptionAr	,
			FAID						, FACode						, FAStatusID			, FADescriptionEn		, FADescriptionAr		, 
			AcquisitionDate				, AtServiceDate					, AcquisitionAmount		,
			AdditioDescriptionEn		, AdditioDescriptionAr			, AdditionAmount		, AdditionDate			,
			ReceivedBy					, FACompanyID					, SiteID				, StoreID				, 
			FALocationID				, ProjectID						, OrgID					, EmpID					)
	SELECT 
			@ID							, @CompanyID					, 
			FAGroupID					, FAG.DescriptionEn				, FAG.DescriptionAr		, 
			FAT.ID						, FAT.Code						, FAStatusID			, FAT.DescriptionEn		, FAT.DescriptionAr		, 
			FAT.AcquisitionDate			, FAT.AtServiceDate				, FAT.AcquisitionAmount	,
			ACCT.ReferenceDescriptionEn	, ACCT.ReferenceDescriptionAr	, ACCT.MainCurrencyDebit, ACCT.FADate			,
			NULL						, FAT.FACompanyID				, FAT.SiteID			, FAT.StoreID			,
			FAT.FALocationID			, FAT.ProjectID					, FAT.OrgID				, FAT.EmpID
	FROM AccountJournals_Trans ACCT INNER JOIN FATable FAT 
		ON ACCT.AccountID							= FAT.ID 
			AND ACCT.AccountTypeID					= 'FA'
			AND ACCT.JournalStatusID				= 'Posted'
			AND ACCT.FAPostingProfileID				= 2
			--AND ACCT.FAReversed						= 0
			AND ACCT.FADisposal						= 0
			AND CONVERT(DATE , ACCT.VoucherDate	)	>= @FromDate
			AND CONVERT(DATE , ACCT.VoucherDate	)	<= @ToDate
		INNER JOIN FAGroups FAG ON FAT.FAGroupID = FAG.ID
	WHERE (@FAGroups IS NULL 
			OR FAGroupID				IN (SELECT #FAGroups.FAGroupID		FROM #FAGroups		WHERE ID = @ID))
	  AND (@FAs							IS NULL 
			OR FAT.ID					IN (SELECT #FAs.FAID				FROM #FAs			WHERE ID = @ID))
	  AND (@FAStatus					IS NULL 
			OR FAT.FAStatusID			IN (SELECT #FAStatus.FAStatusID		FROM #FAStatus		WHERE ID = @ID))
	  AND (@Companies					IS NULL 
			OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID		FROM #Companies		WHERE ID = @ID))
	  AND (@Sites						IS NULL
			OR FAT.SiteID				IN (SELECT #Sites.SiteID			FROM #Sites			WHERE ID = @ID))
	  AND ( @Stores						IS NULL
			OR FAT.StoreID				IN (SELECT #Stores.StoreID			FROM #Stores		WHERE ID = @ID))
	  AND ( @Organizations				IS NULL
			OR FAT.OrgID				IN (SELECT #Organizations.OrgID		FROM #Organizations	WHERE ID = @ID))
	  AND ( @Locations					IS NULL
			OR FAT.FALocationID			IN (SELECT #Locations.LocationID	FROM #Locations		WHERE ID = @ID))
	  AND ( @Projects					IS NULL
			OR FAT.ProjectID			IN (SELECT #Projects.ProjectID		FROM #Projects		WHERE ID = @ID))
	  AND ( @Employees					IS NULL
			OR FAT.EmpID				IN (SELECT #Employees.EmpID			FROM #Employees		WHERE ID = @ID))

	UPDATE FAT
		SET FAT.FAStatusDescriptionEn	= FAS.DescriptionEn	,
			FAT.FAStatusDescriptionAr	= FAS.DescriptionAr
	FROM FAListAdditionsTemp FAT INNER JOIN FAStatus FAS
		ON FAT.FAStatusID = FAS.ID
	WHERE RptID = @ID

END



-- SQL_STORED_PROCEDURE FAListRpt_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAListRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE
	
	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)
	
	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(250)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)

	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(MAX)
	
	DECLARE @FAStatus						VARCHAR(250)
	DECLARE @FAStatusDescriptionEn			VARCHAR(MAX)		DECLARE @FAStatusDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Sites							VARCHAR(250)
	DECLARE @SitesDescriptionEn				VARCHAR(MAX)		DECLARE @SitesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Stores							VARCHAR(250)
	DECLARE @StoresDescriptionEn			VARCHAR(MAX)		DECLARE @StoresDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Locations						VARCHAR(250)
	DECLARE @LocationsDescriptionEn			VARCHAR(MAX)		DECLARE @LocationsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Organizations					VARCHAR(250)
	DECLARE @OrganizationsDescriptionEn		VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @Projects						VARCHAR(250)
	DECLARE @ProjectsDescriptionEn			VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Employees						VARCHAR(250)
	DECLARE @EmployeesDescriptionEn			VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr			VARCHAR(MAX)
	 
	SELECT	@Companies				= Companies						, @PeriodRangeID		= PeriodRangeID				,
			@FromDate				= CONVERT( DATE , FromDate	)	, @ToDate				= CONVERT( DATE , ToDate )	,
			@FAClassifications		= FAClassifications				,
			@FAGroups				= FAGroups						, @FACategories			= FACategories				,
			@FAs					= FAs							, @FAStatus				= FAStatus					,
			@Sites					= Sites							, @Stores				= Stores					,
			@Locations				= Locations						, 
			@Organizations			= Organizations					, @Projects				= Projects					, 
			@Employees				= Employees
		FROM FAListRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	
	END
	
	-- Delete Temp Table
	DELETE FROM FAListTemp
		WHERE RptID = @ID  
	
	--1### @Companies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE ISNULL(@Companies , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Companies , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@Companies , '') = ''
		SET @Companies = NULL
	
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
	
	--2### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAClassifications , '') = ''
		SET @FAClassifications = NULL
	
	IF ISNULL(@FAClassifications , '') = ''
	BEGIN
		
		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
	
	END
	
	--3### @FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
		SET @FAGroups = NULL
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN
		
		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'
	
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))	
	
	END
	
	--4### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FACategories , '') = ''
		SET @FACategories = NULL
	
	IF ISNULL(@FACategories , '') = ''
	BEGIN
		
		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
	
	END
	
	--5### @FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAs , '') = ''
		SET @FAs = NULL
	
	IF ISNULL(@FAs , '') = ''
	BEGIN
		
		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
	
	END
	
	--6### @FAStatus
	SELECT @ID AS ID , ID AS FAStatusID , DescriptionEn , DescriptionAr INTO #FAStatus
		FROM FAStatus
	WHERE ISNULL(@FAStatus , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAStatus , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAStatus , '') = ''
		SET @FAStatus = NULL
	
	IF ISNULL(@FAStatus , '') = ''
	BEGIN
		
		SET @FAStatus				= NULL
		SET @FAStatusDescriptionEn	= 'All'
		SET @FAStatusDescriptionAr	= 'الكل'
	
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	
	END
	
	--7### @Organizations
	SELECT @ID AS ID , ID AS OrgID , DescriptionEn , DescriptionAr INTO #Organizations
		FROM HrOrganizations
	WHERE ISNULL(@Organizations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Organizations , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@Organizations , '') = ''
		SET @Organizations = NULL
	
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
	
	--8### @Location
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
		FROM FALocations
	WHERE ISNULL(@Locations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@Locations , '') = ''
		SET @Locations = NULL

	IF ISNULL(@Locations , '') = ''
	BEGIN
		
		SET @Locations				= NULL
		SET @LocationsDescriptionEn = 'All'
		SET @LocationsDescriptionAr = 'الكل'
	
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @LocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @LocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	
	END
	
	--9### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@Projects , '') = ''
		SET @Projects = NULL
	
	IF ISNULL(@Projects , '') = ''
	BEGIN
		
		SET @Projects				= NULL
		SET @ProjectsDescriptionEn	= 'All'
		SET @ProjectsDescriptionAr	= 'الكل'
	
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
	
	--10### @Employees
	SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
		FROM HrEmpTable
	WHERE ISNULL(@Employees , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@Employees , '') = ''
		SET @Employees = NULL
	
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
	
	--11### @Sites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE ISNULL(@Sites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@Sites , '') = ''
		SET @Sites = NULL
	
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
	
	--12### @Stores
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE ISNULL(@Stores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@Stores , '') = ''
		SET @Stores = NULL
	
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
	
	UPDATE FAListRpt
		SET CompanyID						= @CompanyID						,
			FromDate						= @FromDate							,
			ToDate							= @ToDate							,
			CompaniesDescriptionEn			= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			FAStatusDescriptionEn			= @FAStatusDescriptionEn			,
			FAStatusDescriptionAr			= @FAStatusDescriptionAr			,
			SitesDescriptionEn				= @SitesDescriptionEn				, 
			SitesDescriptionAr				= @SitesDescriptionAr				, 
			StoresDescriptionEn				= @StoresDescriptionEn				,
			StoresDescriptionAr				= @StoresDescriptionAr				,
			LocationsDescriptionEn			= @LocationsDescriptionEn			, 
			LocationsDescriptionAr			= @LocationsDescriptionAr			, 
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		, 
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			, 
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			, 
			EmployeesDescriptionEn			= @EmployeesDescriptionEn			,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr
	WHERE ID = @ID

	--##### INSERT TRANSFER DATA  #####

	INSERT INTO FAListTemp
        (	RptID					, CompanyID					,
			FAGroupID				, FAGroupDescriptionEn		, FAGroupDescriptionAr				,
			FAID					, FACode					, FAStatusID						, FADescriptionEn					, FADescriptionAr	, 
			AcquisitionDate			, AtServiceDate				, YearlyPercentage					, DepreciationYears					,
			AcquisitionAmount		, AccumulatedAdditions		, AccumulatedDepreciation			,
			AccumulatedDepreciationForAcquisition				, AccumulatedDepreciationForAdditions									,
			ScrapAmount				, SaleAmount				, ProfitLossAmount					, NetBookAmount						, ReceivedBy		, 
			FACompanyID				, SiteID					, StoreID							, 
			FALocationID			, ProjectID					, OrgID								, EmpID								)
	SELECT	@ID						, @CompanyID				,
			FAT.FAGroupID			, FAG.DescriptionEn			, FAG.DescriptionAr					,
			FAT.ID					, FAT.Code					, FAT.FAStatusID					, FAT.DescriptionEn					, FAT.DescriptionAr	, 
			FAT.AcquisitionDate		, AtServiceDate				, ISNULL(FAT.YearlyPercentage, 0)	, ISNULL(FAT.DepreciationYears, 0)	,
			FAT.AcquisitionAmount	, FAT.AccumulatedAdditions	, FAT.AccumulatedDepreciation		,
			FAT.AccumulatedDepreciationForAcquisition			, FAT.AccumulatedDepreciationForAdditions								,
			FAT.ScrapAmount			, FAT.SaleAmount			, FAT.ProfitLossAmount				, FAT.NetBookAmount					, NULL				, 
			FAT.FACompanyID			, FAT.SiteID				, FAT.StoreID						,
			FAT.FALocationID		, ProjectID					, OrgID								, EmpID
	FROM FATable FAT 
		INNER JOIN FAGroups FAG ON FAT.FAGroupID = FAG.ID
	WHERE (@Companies IS NULL 
			OR FAT.FACompanyID						IN (SELECT #Companies.CompanyID						FROM #Companies			WHERE ID = @ID))
	  AND CONVERT(DATE , FAT.AcquisitionDate	)	>= @FromDate
	  AND CONVERT(DATE , FAT.AcquisitionDate	)	<= @ToDate
	  AND (@FAClassifications						IS NULL
			OR FAT.FAClassificationID				IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications WHERE ID = @ID))
	  AND (@FAGroups								IS NULL 
			OR FAT.FAGroupID						IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
	  AND (@FACategories							IS NULL
			OR FAT.FACategoryID						IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
	  AND (@FAs										IS NULL 
			OR FAT.ID								IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
	  AND (@FAStatus								IS NULL 
			OR FAT.FAStatusID						IN (SELECT #FAStatus.FAStatusID						FROM #FAStatus			WHERE ID = @ID))
	  AND (@Sites									IS NULL
			OR FAT.SiteID							IN (SELECT #Sites.SiteID							FROM #Sites				WHERE ID = @ID))
	  AND ( @Stores									IS NULL
			OR FAT.StoreID							IN (SELECT #Stores.StoreID							FROM #Stores			WHERE ID = @ID))
	  AND ( @Organizations							IS NULL
			OR FAT.OrgID							IN (SELECT #Organizations.OrgID						FROM #Organizations		WHERE ID = @ID))
	  AND ( @Locations								IS NULL
			OR FAT.FALocationID						IN (SELECT #Locations.LocationID					FROM #Locations			WHERE ID = @ID))
	  AND ( @Projects								IS NULL
			OR FAT.ProjectID						IN (SELECT #Projects.ProjectID						FROM #Projects			WHERE ID = @ID))
	  AND ( @Employees								IS NULL
			OR FAT.EmpID							IN (SELECT #Employees.EmpID							FROM #Employees			WHERE ID = @ID))

	UPDATE FAT
		SET FAT.FAStatusDescriptionEn	= FAS.DescriptionEn	,
			FAT.FAStatusDescriptionAr	= FAS.DescriptionAr
	FROM FAListTemp FAT INNER JOIN FAStatus FAS
		ON FAT.FAStatusID = FAS.ID
	WHERE RptID = @ID

END



-- SQL_STORED_PROCEDURE FAMaterialToFA_Clear
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAMaterialToFA_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code							VARCHAR(50)				DECLARE @TransferDate					DATE
	DECLARE @TransferStatusID				VARCHAR(50)				DECLARE @ProductID						INT
	DECLARE @FAGroupID						INT						DECLARE @FAClassificationID				INT
	DECLARE @FACategoryID					INT						DECLARE @SiteID							INT
	DECLARE @StoreID						INT						DECLARE @Qty							DECIMAL(18,6)
	DECLARE @DescriptionEn					NVARCHAR(250)			DECLARE @DescriptionAr					NVARCHAR(250)
	DECLARE @FAMaterialToFixedAssetSeqID	INT						DECLARE @Amount							DECIMAL(18,6)
	DECLARE @NetTotal						DECIMAL(18,6)			DECLARE @UOMID							INT
	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT  @Code				= Code					, @TransferDate		= TransferDate	, @TransferStatusID	= TransferStatusID		, 
			@ProductID			= ProductID				, @DescriptionEn	= DescriptionEn	, @DescriptionAr	= DescriptionAr			, 
			@FAClassificationID	= FAClassificationID	, @FAGroupID		= FAGroupID		, @FACategoryID		= FACategoryID			,
			@Qty				= Qty					, @SiteID			= SiteID		, @StoreID			= StoreID				,
			@UOMID				= UOMID
		FROM  FAMaterialToFA
	WHERE ID = @ID
	IF @TransferStatusID = 'Fetched'
	BEGIN

		DELETE FROM FAMaterialToFASerials
			WHERE FAMaterialID = @ID

		UPDATE FAMaterialToFA
			SET TransferStatusID	= 'Created'	,
				SerialList			= NULL
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Statuse Must Be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE FAMaterialToFA_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAMaterialToFA_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code							VARCHAR(50)				DECLARE @TransferDate					DATE
	DECLARE @TransferStatusID				VARCHAR(50)				DECLARE @ProductID						INT
	DECLARE @FAGroupID						INT						DECLARE @FAClassificationID				INT
	DECLARE @FACategoryID					INT						DECLARE @SiteID							INT
	DECLARE @StoreID						INT						DECLARE @Qty							DECIMAL(18,6)
	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @DescriptionAr					VARCHAR(250)
	DECLARE @FAMaterialToFixedAssetSeqID	INT						DECLARE @Amount							DECIMAL(18,6)
	DECLARE @NetTotal						DECIMAL(18,6)			DECLARE @UOMID							INT
	DECLARE @SerialList						VARCHAR(MAX)

	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT  @Code				= Code					, @TransferDate		= TransferDate	, @TransferStatusID	= TransferStatusID		, 
			@ProductID			= ProductID				, @DescriptionEn	= DescriptionEn	, @DescriptionAr	= DescriptionAr			, 
			@FAClassificationID	= FAClassificationID	, @FAGroupID		= FAGroupID		, @FACategoryID		= FACategoryID			,
			@Qty				= Qty					, @SiteID			= SiteID		, @StoreID			= StoreID				,
			@UOMID				= UOMID					, @SerialList		= SerialList
		FROM  FAMaterialToFA
	WHERE ID = @ID

	IF @TransferStatusID = 'Created'
	BEGIN
		IF @Code = '****'
		BEGIN
			
			SELECT @FAMaterialToFixedAssetSeqID = FAMaterialToFixedAssetSeqID
				FROM FAParameter
			WHERE ID = 1
				
			IF @FAMaterialToFixedAssetSeqID IS NULL 
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fixed Asset Transfer ID Sequence Is Not Defined In Fixed Asset Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم تحويل الاصول الثابتة غير معرف فى متغيرات الاصول الثابته'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
					
			EXECUTE SysSequences_GenerateSequence	@FAMaterialToFixedAssetSeqID	, 
													@CompanyID			, @TransferDate			, 
													@Code OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE FAMaterialToFA
				SET Code = @Code
			WHERE ID = @ID
		
		END

	END

	EXECUTE InvProducts_GetCosting_NEW 	@ProductID			, @Qty			, @SiteID		,
										@StoreID			, 0				, @TransferDate	,
										@CompanyID			, @UserID		, @LanguageID	,
										@Amount		OUTPUT	,
										@NetTotal	OUTPUT	, @ErrorMessage OUTPUT
		
	UPDATE FAMaterialToFA
		SET Amount							= @Amount			, 
			NetTotal						= @NetTotal			,
			MainUOMID						= @UOMID			, 
			MainUOMConversion				= 1					, 
			MainUOMQty						= @Qty				, 
			MainUOMAmount					= @Amount			, 
			MainCurrencyCostPerUnit			= @Amount			, 
			MainCurrencyCostTotal			= @NetTotal			, 
			MainCurrencyCostPerUnit_Temp	= @Amount			, 
            MainCurrencyCostTotal_Temp		= @NetTotal			, 
			MainCurrencyExtraCostPerUnit	= @Amount			, 
			MainCurrencyExtraCostTotal		= @NetTotal
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FAMaterialToFA_Delete
-- =============================================
-- Author:		<Anas,,Name>
-- Create date: <Create Date,01-07-2015,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAMaterialToFA_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TransferStatusID			VARCHAR(50)
	DECLARE @ErrorMessage 				VARCHAR(250)
	
	SELECT @TransferStatusID = TransferStatusID				
		FROM FAMaterialToFA 
	WHERE ID = @ID

	IF @TransferStatusID <> 'Created'
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Journal Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة دفتر القيد لابد ان تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN						
	END
	
	DELETE FAMaterialToFA 			
		WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FAMaterialToFA_Fetch

CREATE PROCEDURE[dbo].[FAMaterialToFA_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)				DECLARE @TransferDate					DATE
	DECLARE @TransferStatusID				VARCHAR(50)				DECLARE @ProductID						INT
	DECLARE @FAGroupID						INT						DECLARE @FAClassificationID				INT
	DECLARE @FACategoryID					INT						DECLARE @SiteID							INT
	DECLARE @StoreID						INT						DECLARE @Qty							DECIMAL(18,6)
	DECLARE @DescriptionEn					NVARCHAR(250)			DECLARE @DescriptionAr					NVARCHAR(250)
	DECLARE @FAMaterialToFixedAssetSeqID	INT						DECLARE @Amount							DECIMAL(18,6)
	DECLARE @NetTotal						DECIMAL(18,6)			DECLARE @UOMID							INT
	DECLARE @SerialList						VARCHAR(MAX)			
	DECLARE @Seq							INT						DECLARE @Barcode						VARCHAR(255)
	
	DECLARE	@SerialID						INT						DECLARE @ProductSN						NVARCHAR(255)

	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT  @Code				= Code					, @TransferDate		= TransferDate		, @TransferStatusID		= TransferStatusID		, 
			@ProductID			= ProductID				, @DescriptionEn	= DescriptionEn		, @DescriptionAr		= DescriptionAr			, 
			@FAClassificationID	= FAClassificationID	, @FAGroupID		= FAGroupID			, @FACategoryID			= FACategoryID			,
			@Qty				= Qty					, @SiteID			= SiteID			, @StoreID				= StoreID				,
			@UOMID				= UOMID					, @SerialList		= REPLACE(REPLACE(SerialList, char(10), ',') , char(13), ',')
		FROM FAMaterialToFA
	WHERE ID = @ID

	IF @TransferStatusID = 'Created'
	BEGIN
	
		SET @Seq = 1
		
		--### @Serials
		SELECT @ID AS ID , ID AS SerialID , SN , AvailabilityStatusID , ProductID , StockTypeID INTO #Serials
			FROM InvProductSerials
		WHERE SN IN (SELECT UserIDs SN FROM dbo.HrEmp_GetTeamUsersSplit(@SerialList,','))

		DECLARE FAMaterialToFA_Split CURSOR FOR
			SELECT SerialID , SN
				FROM #Serials
					WHERE ID							= @ID
					  AND ProductID						= @ProductID
					  AND AvailabilityStatusID			= 'Available'
					  AND ISNULL(StockTypeID, 'Stock')	= 'Stock'

		OPEN FAMaterialToFA_Split
		FETCH NEXT FROM FAMaterialToFA_Split INTO @SerialID , @ProductSN
		WHILE @@FETCH_STATUS = 0
		BEGIN

			INSERT INTO FAMaterialToFASerials
				(	CompanyID		, Seq			, ProductID			, 
					SerialID		, SN			, FAMaterialID		,
					FAID
				)
			SELECT	@CompanyID		, @Seq			, @ProductID		,
					@SerialID		, @ProductSN	, @ID				,
					NULL

			SET @Seq = @Seq + 1

			FETCH NEXT FROM FAMaterialToFA_Split INTO @SerialID , @ProductSN
		END
		CLOSE FAMaterialToFA_Split 
		DEALLOCATE FAMaterialToFA_Split

		UPDATE FAMaterialToFA
			SET TransferStatusID	= 'Fetched'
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



-- SQL_STORED_PROCEDURE FAMaterialToFA_FinalApprove
-- =============================================
-- Author:		<Anas,,Name>
-- Create date: <Create Date,01-07-2015,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAMaterialToFA_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @TransferDate						DATE
	DECLARE @FAID								INT
	DECLARE @DescriptionEn						NVARCHAR(250)			DECLARE @DescriptionAr							NVARCHAR(250)
	
	DECLARE	@MainUOMID							INT
	DECLARE	@ProductCost						DECIMAL(18,6)			DECLARE @Qty									INT	
	DECLARE @AtServiceDate						DATE					DECLARE @FAGroupID								INT
	DECLARE @SiteID								INT						DECLARE @StoreID								INT
	DECLARE @LocationID							INT						DECLARE @RackID									INT
	DECLARE @ShelfID							INT						DECLARE @BinID									INT	
	DECLARE @BatchID							INT
	DECLARE @Barcode							VARCHAR(50)				DECLARE @Address								VARCHAR(250)
	DECLARE @Main_In_Amount						DECIMAL(18,6)			DECLARE @Main_In_NetTotal						DECIMAL(18,6)
	DECLARE @Qty_In								INT
	DECLARE	@StockQtyID							INT						DECLARE	@StockQtyTransID						INT
	
	DECLARE	@ReferenceJournalID					INT						DECLARE @ReferenceJournalTransID				INT
	DECLARE	@StockTransactionTypeID				VARCHAR(50)
	DECLARE	@SerialControlAtPurchase			BIT						DECLARE	@SerialControlAtSales					BIT
	DECLARE @JournalNameID						INT
	DECLARE @VoucherID							VARCHAR(50)				DECLARE @VoucherDate							DATE 
	DECLARE @MainCurrencyID						VARCHAR(4)
	
	DECLARE @ReferenceDocument					VARCHAR(50)				DECLARE @ReferenceDate							DATE
	DECLARE @CreatedUser						INT						DECLARE @CreatedDate							DATE			
	DECLARE @ID_Journal							INT						DECLARE @ID_Journal_Trans						INT
	DECLARE @DescriptionEn_Trans				NVARCHAR(250)			DECLARE @DescriptionAr_Trans					NVARCHAR(250)

	DECLARE @InvPostingProfileID				VARCHAR(50)				DECLARE @OffsetInvPostingProfileID				INT
	DECLARE @LedgerAccountID					INT						DECLARE @OffsetLedgerAccountID					INT
	DECLARE @LedgerAccountID_OUT				INT						DECLARE @OffsetLedgerAccountID_OUT				INT

	DECLARE @FAPostingProfileID					VARCHAR(50)				DECLARE @OffsetFAPostingProfileID				INT	
	DECLARE @FACode								VARCHAR(50)				DECLARE	@StopDepreciationFlag					INT	
	DECLARE @YearlyPercentage					INT						DECLARE	@DepreciationYears						INT						
	DECLARE	@DepreciationTypeID					VARCHAR(50)				DECLARE @TaxGroupID								INT
	DECLARE @FACounter							INT
	
	DECLARE @ToNonStockSiteID					INT						DECLARE @ToNonStockStoreID						INT
	DECLARE @BulkToNonStock						BIT						DECLARE @NonStock								BIT

	DECLARE @Note								VARCHAR(250)
	DECLARE @ReferenceTableName					VARCHAR(250)			DECLARE @ReferenceTableRecordID					INT
	DECLARE @Code								VARCHAR(50)				
	DECLARE @TransferStatusID					VARCHAR(50)				DECLARE @ProductID								INT
	DECLARE @FACategoryID						INT
	DECLARE @Amount								DECIMAL(18,6)			DECLARE @FAClassificationID						INT
	DECLARE @NetTotal							DECIMAL(18,6)			DECLARE @UOMID									INT
	DECLARE @FAAmount							DECIMAL(18,6)			DECLARE @FAAmount_SUM							DECIMAL(18,6)
	DECLARE @ProductIDTrans						INT						DECLARE @SN										NVARCHAR(255)
	DECLARE	@SerialID							INT
	
	DECLARE @TransCount_Serial					INT						DECLARE @TransCountVal							INT
	DECLARE @TransID							INT						DECLARE @TransSeq								INT
	
	DECLARE @TransCount							INT						DECLARE @ErrorMessage 						VARCHAR(250)

	SELECT  @Code						= Code							, @TransferDate					= TransferDate					, 
			@TransferStatusID			= TransferStatusID				, @ProductID					= ProductID						, 
			@DescriptionEn				= DescriptionEn					, @DescriptionAr				= DescriptionAr					, 
			@FAClassificationID			= FAClassificationID			, @FAGroupID					= FAGroupID						, 
			@FACategoryID				= FACategoryID					, @Barcode						= Barcode						,
			@Qty						= Qty							, @UOMID						= UOMID							, 
			@SiteID						= SiteID						, @StoreID						= StoreID						,
			@LocationID					= LocationID					, @RackID						= RackID						, 
			@ShelfID					= ShelfID						, @BinID						= BinID							, 
			@Amount						= Amount						, @NetTotal						= NetTotal						, 
			@Address					= Address						, 
			@ToNonStockSiteID			= ToNonStockSiteID				, @ToNonStockStoreID			= ToNonStockStoreID				,
			@BulkToNonStock				= ISNULL(BulkToNonStock, 0)
		FROM FAMaterialToFA
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FAMaterialToFA'
	SET	@ReferenceTableRecordID = @ID

	SELECT	@SerialControlAtSales		= SerialControlAtSales		,
			@SerialControlAtPurchase	= SerialControlAtPurchase 
		FROM InvProducts
	WHERE ID = @ProductID

	IF @TransferStatusID NOT IN ('Created','Fetched')
	BEGIN

		SET @ErrorMessage = 'Material To FA Status Must Be Created Or Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة المواد الى اصزل ثابتة لابد ان تكون منشأة او مجلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@ProductID , 0) = 0
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Product ID Is NULL'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'رقم المنتج فارغ'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN	

	END

	IF @FAClassificationID IS NULL
	BEGIN
		
		SET @ErrorMessage = 'FA Classification ID Is NULL'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم تصنيف الاصول الثابتة فارغ'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @FAGroupID IS NULL
	BEGIN
		
		SET @ErrorMessage = 'FA Group ID Is NULL'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'رقم مجموعة الاصول الثابتة فارغ'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
	IF ISNULL(@SiteID , 0) = 0
	BEGIN
		
		SET @ErrorMessage = 'Select Site ID'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب اختيار المكان'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@StoreID , 0) = 0
	BEGIN
		
		SET @ErrorMessage = 'Select Store ID'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب اختيار المخزن'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @ErrorMessage  = DBO.Inv_CheckStoreDimensions(	@SiteID , @StoreID , @LocationID , @RackID , @ShelfID , @BinID )	
	
	IF @ErrorMessage <> 'OK'
	BEGIN

		SET @ErrorMessage = @ErrorMessage + ' FOR ' + CONVERT(VARCHAR(30) , ISNULL(@ProductID , 0)) + ' Side '
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount_Serial = 0

	SELECT @TransCount_Serial = COUNT(ID)
		FROM FAMaterialToFASerials
	WHERE FAMaterialID = @ID

	SET	@StockTransactionTypeID		= 'Issued'

	IF @SerialControlAtSales = 1 AND @StockTransactionTypeID = 'Issued'
	BEGIN

		IF @TransCount_Serial = 0
		BEGIN

			SET @ErrorMessage = 'Product  ' + CONVERT(VARCHAR(10) , @ProductID) 
										+ ' Should Have Serials.'
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' المنتج  : ' + CONVERT(VARCHAR(10) , @ProductID) 
										+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

			RAISERROR (@ErrorMessage, 18, 2)
			RETURN

		END

		IF @TransCount_Serial <> @Qty
		BEGIN

			SET @ErrorMessage = 'Product Qty Should Same Serials Count.'
			
			IF @LanguageID = 2
				SET @ErrorMessage =  ' كمية المنتج لابد ان تساوي  كمية التسلسل خاصته'

			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
			
		END
	END

	SET @MainUOMID = NULL

	SELECT @MainUOMID = UOMID
		FROM InvProducts
	WHERE ID = @ProductID

	EXECUTE InvProducts_GetCosting_NEW 	@ProductID			, @Qty			, @SiteID		,
										@StoreID			, 0				, @TransferDate	,
										@CompanyID			, @UserID		, @LanguageID	,
										@Amount		OUTPUT	,
										@NetTotal	OUTPUT	, @ErrorMessage OUTPUT
		
	-- ### ### CREATE JOURNAL ### ### START
	IF @NetTotal > 0
	BEGIN

		SELECT @JournalNameID = FAOpeningJN
			FROM FAParameter
		WHERE ID = 1

		IF @JournalNameID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Journal Name ID IS NULL'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'اسم دفتر القيد فارغ'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @VoucherID			= @Code
		SET @VoucherDate		= @TransferDate

		SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
		SET	@Note				= '-'

		SET @ReferenceDocument	= NULL
		SET @ReferenceDate		= NULL 
		SET @CreatedUser		= @UserID
		SET @CreatedDate		= GETDATE()

		SET	@DescriptionAr_Trans	= 'قيد تحويل المواد الى اصول ثابتة ' + CONVERT( VARCHAR(30) , @ID) + 
										' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate)
		SET @DescriptionEn_Trans	= 'Material to Fixed Assets '  + CONVERT( VARCHAR(30) , @ID) + 
										' In Date ' + CONVERT( VARCHAR(30) , @VoucherDate) 

		EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
												@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
												@DescriptionAr_Trans, @DescriptionEn_Trans		,						 
												@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
												@ReferenceTableName	, @ReferenceTableRecordID	,
												@CreatedUser		, 
												@CreatedDate		, @CompanyID				, @UserID				,
												@LanguageID			, @Note						, @ErrorMessage OUTPUT

		SET @ReferenceJournalID = @ID_Journal
	
		SET @InvPostingProfileID	= 'Inv-Issue'
		SET @LedgerAccountID		= DBO.InvProduct_GetLedgerAccountID(@ProductID , @InvPostingProfileID)
			
		IF @LedgerAccountID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Not Related Ledger Account ID With' + CONVERT(VARCHAR(30) , @ProductID )
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'حساب المالية غير مرتبط بالمنتج ' + CONVERT(VARCHAR(30) , @ProductID )

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

	END
	-- ### ### CREATE JOURNAL ### ### START

	-- ### ### CREATE Fixed Asset ### ### START
	BEGIN

		IF @ToNonStockSiteID IS NOT NULL AND @ToNonStockStoreID IS NOT NULL
			SET @NonStock = 1
		ELSE
			SET @NonStock = 0

		IF @BulkToNonStock = 1
		BEGIN

			SET @FACounter		= @Qty
			SET @FAAmount		= @NetTotal

		END
		ELSE
		BEGIN

			SET @FACounter		= 1
			SET @FAAmount		= @NetTotal / @Qty

		END

		SET @FAAmount		= DBO.Currency_GetRoundedValue(@FAAmount, @MainCurrencyID, -1)

		SET @FAAmount_SUM	= 0

		SET @FAPostingProfileID	= 1

		SELECT	@YearlyPercentage		= YearlyPercentage		,
				@DepreciationYears		= DepreciationYears		,
				@DepreciationTypeID		= DepreciationTypeID	,
				@StopDepreciationFlag	= StopDepreciationFlag	,
				@TaxGroupID				= TaxGroupID
			FROM FAGroups
		WHERE ID = @FAGroupID

		WHILE @FACounter <= @Qty
		BEGIN
			
			IF @FACounter = @Qty AND @BulkToNonStock = 0
				SET @FAAmount = @NetTotal - @FAAmount_SUM

			SET @FAID	= NULL

			SET @FACode	= '****'

			INSERT INTO FATable
				(	CompanyID				, Code						, DescriptionEn				, DescriptionAr			, 
					FAClassificationID		, FAGroupID					, FACategoryID				,
					Barcode					, Address					, TaxGroupID				,
					FACompanyID				, SiteID					, StoreID					,
					OrgID					, EmpID						, ProjectID					,
					FAStatusID				, YearlyPercentage			, DepreciationYears			, DepreciationTypeID	, 
					AcquisitionDate			, AtServiceDate				, DepreciationLastDate		,
					DepreciationDays		, StopDepreciationFlag		, Logo						, DisposalDate			, 
					ReferenceTableName		, ReferenceTableRecordID	,
					AcquisitionAmount		, AccumulatedAdditions		, AccumulatedDepreciation	,
					AccumulatedDepreciationForAcquisition				, AccumulatedDepreciationForAdditions				, 
					ScrapAmount				, SaleAmount				, ProfitLossAmount			, NetBookAmount			, Note	,
					ItemsCount				, NonStock					, CreatedUser				, CreatedDate			)
			VALUES
				(	@CompanyID				, @FACode					, @DescriptionEn			, @DescriptionAr		, 
					@FAClassificationID		, @FAGroupID				, @FACategoryID				,
					NULL					, @Address					, @TaxGroupID				,
					@CompanyID				, @SiteID					, @StoreID					,
					NULL					, NULL						, NULL						,
					'Created'				, @YearlyPercentage			, @DepreciationYears		, @DepreciationTypeID	, 
					NULL					, NULL						, NULL						,
					0						, @StopDepreciationFlag		, NULL						, NULL					, 
					@ReferenceTableName		, @ReferenceTableRecordID	,
					@FAAmount				, 0							, 0							,
					0													, 0													, 
					0						, 0							, 0							, @FAAmount				, @Note		,
					0						, @NonStock					, @UserID					, GETDATE()				)

			SET @FAID = SCOPE_IDENTITY()

			IF @FAID IS NULL
			BEGIN

				SET @ErrorMessage = 'No record of fixed asset was created'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لم يتم انشاء سجل للاصل الثابت' 

				RAISERROR (@ErrorMessage, 18, 1)
				RETURN

			END

			EXECUTE FATable_Create @MenuID , @FAID , @CompanyID , @UserID , @LanguageID

			SELECT @FACode = Code 
				FROM FATable
			WHERE ID = @FAID 

			IF @FACode = '****'
			BEGIN

				SET @ErrorMessage = 'No fixed asset code has been created'

				IF @LanguageID = 2
					SET @ErrorMessage = 'لم يتم إنشاء كود للأصل الثابت' 

				RAISERROR (@ErrorMessage, 18, 1)
				RETURN

			END

			-- ### ### Create Journal Trans Debit ### ### START
			IF @ID_Journal IS NOT NULL
			BEGIN

				SET @FAPostingProfileID		= 1
				SET @DescriptionAr_Trans	= 'حساب امتلاك الاصل رقم  ' + @FACode + ' بتاريخ ' + CONVERT( VARCHAR(30) , @VoucherDate)			
				SET @DescriptionEn_Trans	= 'FA Acquisition for ' + @FACode + ' In ' + CONVERT( VARCHAR(30) , @VoucherDate)

				EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
															'FA'					, @FAID					, 
															@FAAmount				, 0						,
															@FAAmount				, 0						, 
															@MainCurrencyID			, 1						,
															@FAPostingProfileID		, NULL					, ''						,
															@DescriptionAr_Trans	, @DescriptionEn_Trans	, NULL						, NULL					,
															NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''					,
															NULL					, @CompanyID			, @UserID					, @LanguageID			, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			END
			ELSE
			BEGIN
				
				UPDATE FATable
					SET FAStatusID								= 'Acquired'		,
						AcquisitionDate							= @VoucherDate		, 
						AtServiceDate							= @VoucherDate		,
						FACompanyID								= @CompanyID		,
						AcquisitionAmount						= 0					, 
						AccumulatedAdditions					= 0					,
						DepreciationLastDate					= NULL				, 
						DepreciationDays						= 0					,
						AccumulatedDepreciation					= 0					, 
						AccumulatedDepreciationForAcquisition	= 0					, 
						AccumulatedDepreciationForAdditions		= 0					, 
						ScrapAmount								= 0					, 
						SaleAmount								= 0					,
						ProfitLossAmount						= 0					, 
						NetBookAmount							= 0
				WHERE ID = @FAID

			END
			-- ### ### Create Journal Trans Debit ### ### END

			/*
			العمل هنا
			اولا يجب اضافة على السيريال ال  Non stock
			ثانيا اذا يوجد سيريال وكان @NonStock = 1 AND @BulkToNonStock = 0 AND @TransCount_Serial > 0
			يتم التعديل على السيريال انا ياخذ رقم الاصل الثابت 
			ومن ثم بالاسفل عند السيريال يتم اضافة الاصل على Refer Non Stock
			يجب ان يكون لكل واحدة منها Stock Trans
			*/
			IF @BulkToNonStock = 0 AND @TransCount_Serial > 0
			BEGIN
				
				UPDATE TOP (1) FAMaterialToFASerials
					SET FAID = @FAID
				WHERE FAMaterialID	= @ID
				  AND FAID			IS NULL

			END
			ELSE IF @BulkToNonStock = 1 AND @TransCount_Serial > 0
			BEGIN
				
				UPDATE FAMaterialToFASerials
					SET FAID = @FAID
				WHERE FAMaterialID = @ID

			END


			SET @FACounter		= @FACounter	+ 1

			SET @FAAmount_SUM	= @FAAmount_SUM + @FAAmount

		END

	END
	-- ### ### CREATE Fixed Asset ### ### END

	-- ### ### Create Journal Trans Credit ### ### START
	IF @ID_Journal IS NOT NULL
	BEGIN

		EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID				, 
													'Ledger'				, @LedgerAccountID		, 
													0						, @NetTotal				, 
													0						, @NetTotal				, 
													@MainCurrencyID			, 1						,
													NULL					, NULL					, ''						,
													@DescriptionAr			, @DescriptionEn		, NULL						, NULL			,
													NULL					, @ReferenceTableName	, @ReferenceTableRecordID	, ''			,
													NULL					, @CompanyID			, @UserID					, @LanguageID	, 
													@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT		, 
													@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
	END
	-- ### ### Create Journal Trans Credit ### ### END

	SET @Main_In_Amount		= @Amount
	SET @Main_In_NetTotal	= @NetTotal

	EXECUTE	dbo.InvProductStockQty_Create	@ProductID									, @SiteID									,
											@StoreID									, @LocationID								,
											@RackID										, @ShelfID									,
											@BinID										,	
											@TransferDate								,
											@MainUOMID									, @Qty										,
											@MainUOMID									, @Qty										,
											@Main_In_Amount						OUTPUT	, @Main_In_NetTotal					OUTPUT	,
											0											, 0											,
											0											, 0											,
											@StockTransactionTypeID						, 'MaterialToFA'							,
											@ID											, 0											,
											NULL										, NULL										,
											NULL										, NULL										,
											NULL										,
											NULL										, NULL										,
											NULL										, NULL										,
											NULL										, NULL										,
											NULL										, NULL										,
											NULL										, NULL										,
											@ReferenceJournalID					OUTPUT	, @ReferenceJournalTransID			OUTPUT	,
											@InvPostingProfileID				OUTPUT	, @FAPostingProfileID				OUTPUT	,
											@LedgerAccountID					OUTPUT	, @OffsetLedgerAccountID			OUTPUT	,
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
				  
	IF @TransCount_Serial > 0
	BEGIN

		DECLARE FAMaterialToFASerials CURSOR FOR
			SELECT  ID , Seq , ProductID , SerialID , SN
				FROM  FAMaterialToFASerials
					WHERE FAMaterialID = @ID

		OPEN FAMaterialToFASerials

		FETCH NEXT FROM FAMaterialToFASerials INTO @TransID , @TransSeq , @ProductIDTrans , @SerialID , @SN	
										
		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @TransCountVal = 0

			SELECT @TransCountVal = COUNT(ID)
				FROM FAMaterialToFASerials
			WHERE SerialID		= @SerialID
			  AND FAMaterialID	= @ID
			GROUP BY SerialID

			IF ISNULL(@TransCountVal, 0) > 1
			BEGIN

				SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @TransSeq)
											+ ' Serials Duplicates Not Allowed'

				IF @LanguageID = 2
					SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @TransSeq) 
											+ '  تكرار  التسلسل غير مسموح'

				RAISERROR (@ErrorMessage, 18, 2)
				RETURN

			END

			EXECUTE	InvProductStockQtyTransSerials_Create_NEW	@ProductID					, @SerialID					, 
																@StockQtyID					, @StockQtyTransID			,
																@SiteID						, @StoreID					, @LocationID	,
																@RackID						, @ShelfID					, @BinID		,
																@TransferDate				,
																0							, 
																@StockTransactionTypeID		, 'NotAvailable'			,
																'MaterialToFA'				, @ID						, 0				,
																@ReferenceJournalID			, @ReferenceJournalTransID	,
																'New'						, NULL						,
																NULL						, NULL						,
																NULL						, NULL						,
																NULL						, NULL						,
																NULL						,
																@ReferenceTableName			, @ReferenceTableRecordID	,
																NULL						, NULL						,
																@Note						,
																@CompanyID					, @UserID					,
																@LanguageID					, @ErrorMessage		OUTPUT

			FETCH NEXT FROM  FAMaterialToFASerials  INTO @TransID , @TransSeq , @ProductIDTrans , @SerialID , @SN

		END

		CLOSE FAMaterialToFASerials
		DEALLOCATE FAMaterialToFASerials

	END

	IF @ToNonStockSiteID IS NOT NULL AND @ToNonStockStoreID IS NOT NULL
	BEGIN

		SET	@StockTransactionTypeID = 'Received'
		
		IF @SerialControlAtPurchase = 1 AND @StockTransactionTypeID	= 'Received'
		BEGIN

			IF @TransCount_Serial = 0
			BEGIN

				SET @ErrorMessage = 'Product  ' + CONVERT(VARCHAR(10) , @ProductID) 
											+ ' Should Have Serials.'
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' المنتج  : ' + CONVERT(VARCHAR(10) , @ProductID) 
											+ ' لابد من وجود رقم تسلسل أو السيريال خاصته'

				RAISERROR (@ErrorMessage, 18, 2)
				RETURN

			END

			IF @TransCount_Serial <> @Qty
			BEGIN

				SET @ErrorMessage = 'Product Qty Should Same Serials Count.'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  ' كمية المنتج لابد ان تساوي  كمية التسلسل خاصته'

				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			
			END

		END

		SET @Main_In_Amount		= @Amount
		SET @Main_In_NetTotal	= @NetTotal

		IF @TransCount_Serial = 0
		BEGIN

			EXECUTE	dbo.InvProductStockQty_Create	@ProductID									, @ToNonStockSiteID							,
													@ToNonStockStoreID							, @LocationID								,
													@RackID										, @ShelfID									,
													@BinID										,	
													@TransferDate								,
													@MainUOMID									, @Qty										,
													@MainUOMID									, @Qty										,
													@Main_In_Amount						OUTPUT	, @Main_In_NetTotal					OUTPUT	,
													0											, 0											,
													0											, 0											,
													@StockTransactionTypeID						, 'MaterialToFA'							,
													@ID											, 0											,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													@ReferenceJournalID					OUTPUT	, @ReferenceJournalTransID			OUTPUT	,
													@InvPostingProfileID				OUTPUT	, @FAPostingProfileID				OUTPUT	,
													@LedgerAccountID					OUTPUT	, @OffsetLedgerAccountID			OUTPUT	,
													@StockQtyID							OUTPUT	, @StockQtyTransID					OUTPUT	,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										, NULL										,
													NULL										,
													@ReferenceTableName							, @ReferenceTableRecordID					,
													'FA'										, @FAID										, 
													@Note										,
													@CompanyID									, @UserID									,
													@LanguageID									, @ErrorMessage						OUTPUT

		END
		ELSE IF @TransCount_Serial > 0
		BEGIN

			SET @Main_In_Amount		= @Amount
			SET @Main_In_NetTotal	= @Amount
			SET @Qty_In				= 1

			DECLARE FAMaterialToFASerials CURSOR FOR
				SELECT ID , Seq , ProductID , SerialID , SN , FAID
					FROM FAMaterialToFASerials
						WHERE FAMaterialID = @ID

			OPEN FAMaterialToFASerials
			FETCH NEXT FROM FAMaterialToFASerials INTO  @TransID , @TransSeq , @ProductIDTrans , @SerialID , @SN , @FAID
										
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @StockQtyID			= NULL
				SET @StockQtyTransID	= NULL

				EXECUTE	dbo.InvProductStockQty_Create	@ProductID									, @ToNonStockSiteID							,
														@ToNonStockStoreID							, @LocationID								,
														@RackID										, @ShelfID									,
														@BinID										,	
														@TransferDate								,
														@MainUOMID									, @Qty_In									,
														@MainUOMID									, @Qty_In									,
														@Main_In_Amount						OUTPUT	, @Main_In_NetTotal					OUTPUT	,
														0											, 0											,
														0											, 0											,
														@StockTransactionTypeID						, 'MaterialToFA'							,
														@ID											, @TransID									,
														NULL										, NULL										,
														NULL										, NULL										,
														NULL										,
														NULL										, NULL										,
														NULL										, NULL										,
														NULL										, NULL										,
														NULL										, NULL										,
														NULL										, NULL										,
														@ReferenceJournalID					OUTPUT	, @ReferenceJournalTransID			OUTPUT	,
														@InvPostingProfileID				OUTPUT	, @FAPostingProfileID				OUTPUT	,
														@LedgerAccountID					OUTPUT	, @OffsetLedgerAccountID			OUTPUT	,
														@StockQtyID							OUTPUT	, @StockQtyTransID					OUTPUT	,
														NULL										, NULL										,
														NULL										, NULL										,
														NULL										, NULL										,
														NULL										, NULL										,
														NULL										,
														@ReferenceTableName							, @ReferenceTableRecordID					,
														'FA'										, @FAID										, 
														@Note										,
														@CompanyID									, @UserID									,
														@LanguageID									, @ErrorMessage						OUTPUT

				SET @TransCountVal = 0

				SELECT @TransCountVal = COUNT(ID)
					FROM FAMaterialToFASerials
				WHERE SerialID		= @SerialID
				  AND FAMaterialID	= @ID
				GROUP BY SerialID

				IF ISNULL(@TransCountVal, 0) > 1
				BEGIN
					
					SET @ErrorMessage = 'Product in Line ' + CONVERT(VARCHAR(10) , @TransSeq)
												+ ' Serials Duplicates Not Allowed'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'المنتج فى الصف : ' + CONVERT(VARCHAR(10) , @TransSeq) 
												+ '  تكرار  التسلسل غير مسموح'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

				EXECUTE	InvProductStockQtyTransSerials_Create_NEW	@ProductID					, @SerialID						,
																	@StockQtyID					, @StockQtyTransID				,
																	@ToNonStockSiteID			, @ToNonStockStoreID			, @LocationID		,
																	@RackID						, @ShelfID						, @BinID			,
																	@TransferDate				,
																	0							, 
																	@StockTransactionTypeID		, 'Available'					,
																	'MaterialToFA'				, @ID							, 0					,
																	@ReferenceJournalID			, @ReferenceJournalTransID		, 
																	'New'						, NULL							,
																	NULL						, NULL							,
																	NULL						, NULL							,
																	NULL						, NULL							,
																	NULL						,
																	@ReferenceTableName			, @ReferenceTableRecordID		,
																	'FA'						, @FAID							,
																	@Note						,
																	@CompanyID					, @UserID						,
																	@LanguageID					, @ErrorMessage			OUTPUT
			
				FETCH NEXT FROM FAMaterialToFASerials INTO @TransID , @TransSeq , @ProductIDTrans , @SerialID , @SN , @FAID

			END

			CLOSE FAMaterialToFASerials
			DEALLOCATE FAMaterialToFASerials

		END

		--IF @BulkToNonStock = 1
		--BEGIN

		--	UPDATE FATable
		--		SET SiteID		= @ToNonStockSiteID		,
		--			StoreID		= @ToNonStockStoreID
		--	WHERE ID = @FAID

		--END
		--ELSE 
		IF @BulkToNonStock = 0
		BEGIN

			UPDATE FATable
				SET SiteID		= @ToNonStockSiteID		,
					StoreID		= @ToNonStockStoreID
			WHERE ReferenceTableName		= 'FAMaterialToFA'
			  AND ReferenceTableRecordID	= @ID

		END

	END

	IF @ID_Journal IS NOT NULL
		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

	IF @BulkToNonStock = 0 AND @Qty <> 1
		SET @FAID = NULL

	UPDATE FAMaterialToFA
		SET TransferStatusID				= 'Approved'		,
			PostedUser						= @UserID			,
			PostedDate						= GetDate()			,
			LedgerVoucherID					= @VoucherID		,
			FAID							= @FAID				,
			Amount							= @Amount			,
			NetTotal						= @NetTotal			,
			MainUOMConversion				= 1					,
			MainUOMQty						= @Qty				,
			MainUOMAmount					= @Amount			,
			MainCurrencyCostPerUnit			= @Amount			,
			MainCurrencyCostTotal			= @NetTotal			,
			MainCurrencyCostPerUnit_Temp	= @Amount			,
            MainCurrencyCostTotal_Temp		= @NetTotal			,
			MainCurrencyExtraCostPerUnit	= @Amount			,
			MainCurrencyExtraCostTotal		= @NetTotal
	WHERE ID = @ID


END



-- SQL_STORED_PROCEDURE FAMaterialToFA_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAMaterialToFA_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @Code							VARCHAR(50)				DECLARE @TransferDate					DATE
	DECLARE @TransferStatusID				VARCHAR(50)				DECLARE @ProductID						INT
	DECLARE @FAGroupID						INT						DECLARE @FAClassificationID				INT
	DECLARE @FACategoryID					INT						DECLARE @SiteID							INT
	DECLARE @StoreID						INT						DECLARE @Qty							DECIMAL(18,6)
	DECLARE @DescriptionEn					NVARCHAR(250)			DECLARE @DescriptionAr					NVARCHAR(250)
	DECLARE @FAMaterialToFixedAssetSeqID	INT						DECLARE @Amount							DECIMAL(18,6)
	DECLARE @NetTotal						DECIMAL(18,6)			DECLARE @UOMID							INT
	DECLARE @SerialList						VARCHAR(MAX)			DECLARE @ErrorMessage					VARCHAR(250)
	DECLARE @Seq							INT						DECLARE @Barcode						VARCHAR(255)
	DECLARE @Count							INT	
	
	SELECT  @Code				= Code					, @TransferDate		= TransferDate		, @TransferStatusID		= TransferStatusID		, 
			@ProductID			= ProductID				, @DescriptionEn	= DescriptionEn		, @DescriptionAr		= DescriptionAr			, 
			@FAClassificationID	= FAClassificationID	, @FAGroupID		= FAGroupID			, @FACategoryID			= FACategoryID			,
			@Qty				= Qty					, @SiteID			= SiteID			, @StoreID				= StoreID				,
			@UOMID				= UOMID					, @SerialList		= SerialList				
		FROM FAMaterialToFA
	WHERE ID = @ID

	IF @SerialList IS NOT NULL OR @SerialList <> ''
	BEGIN
			
		SET @Count = 0

		SELECT @Count = COUNT(ID)
			FROM FAMaterialToFASerials
		WHERE FAMaterialID = @ID

		IF ISNULL(@Count , 0) = 0
		BEGIN
				
			SET @ErrorMessage = 'There is no Transaction'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
				
		END

	END
END



-- SQL_STORED_PROCEDURE FAMaterialToFA_Reject
-- =============================================
-- Author:		<Anas,,Name>
-- Create date: <Create Date,01-07-2015,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAMaterialToFA_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TransferStatusID			VARCHAR(50)
	DECLARE @ErrorMessage 				VARCHAR(250)
	
	SELECT	@TransferStatusID		= TransferStatusID				
		FROM FAMaterialToFA 
	WHERE ID = @ID

	IF @TransferStatusID <> 'Created'
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Journal Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة دفتر االقيد لابد أن تكون منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
	UPDATE FAMaterialToFA 
		SET TransferStatusID	=	'Rejected'	,
			PostedUser			=	@UserID		,
			PostedDate			=	GetDate()	
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FAMaterialToFA_Revoke
-- =============================================
-- Author:		<Anas,,Name>
-- Create date: <Create Date,01-07-2015,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAMaterialToFA_Revoke] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@TransferStatusID			VARCHAR(50)

	DECLARE	@AccountJournalID			INT					DECLARE	@JournalStatusID		VARCHAR(50)
	DECLARE @VoucherID					VARCHAR(50)			DECLARE	@VoucherDate			DATE

	DECLARE @ToNonStockSiteID			INT					DECLARE @ToNonStockStoreID		INT

	DECLARE @TransCount_Serial			INT
	DECLARE @TransCount					INT					DECLARE @ErrorMessage 			VARCHAR(250)
	
	SELECT	@TransferStatusID		= TransferStatusID	, @VoucherID 				= LedgerVoucherID		,
			@ToNonStockSiteID		= ToNonStockSiteID	, @ToNonStockStoreID		= ToNonStockStoreID
		FROM FAMaterialToFA 
	WHERE ID = @ID

	IF @TransferStatusID = 'Approved'
	BEGIN
		
		-- #### #### Validate Voucher #### #### START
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
		-- #### #### Validate Voucher #### #### END

		-- #### #### Validate FA #### #### START
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM FATable FA
		WHERE ReferenceTableName		= 'FAMaterialToFA'
		  AND ReferenceTableRecordID	= @ID
		  AND FAStatusID				<> 'Acquired'

		IF ISNULL(@TransCount, 0 ) > 0
		BEGIN

			SET @ErrorMessage = 'Fixed Asset status should be Acquired'

			IF @LanguageID = 2
				SET @ErrorMessage = 'Fixed Asset status should be Acquired'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		-- #### #### Validate FA #### #### END

		-- #### #### Validate Serials #### #### START
		SET @TransCount_Serial = 0

		SELECT @TransCount_Serial = COUNT(ID)
			FROM FAMaterialToFASerials
		WHERE FAMaterialID = @ID

		IF @TransCount_Serial > 0
		BEGIN
			
			SELECT FAMaterialID, ProductID, SerialID, SN
				INTO #FAMaterialToFASerials
				FROM FAMaterialToFASerials
			WHERE FAMaterialID = @ID

			IF @ToNonStockStoreID IS NULL
			BEGIN
				
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM InvProductSerials PS
				WHERE EXISTS (SELECT 1 
								FROM #FAMaterialToFASerials FAS 
									WHERE PS.ID						= FAS.SerialID
									  AND PS.ProductID				= FAS.ProductID
									  AND PS.AvailabilityStatusID	<> 'NotAvailable')

				IF ISNULL(@TransCount, 0) > 1
				BEGIN

					SET @ErrorMessage = 'There are serials is Available or sold'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'There are serials is Available or sold'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

			END
			ELSE IF @ToNonStockStoreID IS NOT NULL
			BEGIN
				
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM InvProductSerials PS
				WHERE EXISTS (SELECT 1 
								FROM #FAMaterialToFASerials FAS 
									WHERE PS.ID						= FAS.SerialID
									  AND PS.ProductID				= FAS.ProductID
									  AND PS.AvailabilityStatusID	<> 'Available')

				IF ISNULL(@TransCount, 0) > 1
				BEGIN

					SET @ErrorMessage = 'There are serials is not Available'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'There are serials is not Available'

					RAISERROR (@ErrorMessage, 18, 2)
					RETURN

				END

			END

			UPDATE InvProductSerials
				SET SerialStatusID			= 'New'			,
					AvailabilityStatusID	= 'Available'	,
					Available				= 1				,
					StockTypeID				= 'Stock'		,
					StockID					= NULL
			WHERE ID IN (SELECT SerialID FROM #FAMaterialToFASerials FAS WHERE FAMaterialID = @ID)

		END
		-- #### #### Validate Serials #### #### END

		DELETE FROM InvProductStockQtyTransSerials
			WHERE ReferenceTableName		= 'FAMaterialToFA'
			  AND ReferenceTableRecordID	= @ID

		DELETE FROM InvProductStockQtyTrans
			WHERE ReferenceTableName		= 'FAMaterialToFA'
			  AND ReferenceTableRecordID	= @ID

		DELETE FROM Dimensions 
			WHERE VoucherID = @VoucherID

		DELETE FROM AccountJournalTransDetails
			WHERE VoucherID = @VoucherID

		DELETE FROM AccountJournalTrans
			WHERE VoucherID = @VoucherID

		DELETE FROM FATable
			WHERE ReferenceTableName		= 'FAMaterialToFA'
			  AND ReferenceTableRecordID	= @ID

		UPDATE FAMaterialToFA 
			SET TransferStatusID	= 'Fetched'	,
				LedgerVoucherID		= NULL		,
				PostedUser			= NULL		,
				PostedDate			= NULL
		WHERE ID = @ID

		DELETE FROM AccountJournals
			WHERE VoucherID = @VoucherID

		UPDATE S
			SET S.TotalCost = V.TransTotalAmount	,
				S.TotalQty	= V.TransTotalQty
			FROM InvProductStockQty S 
				INNER JOIN InvProductStockQty_Validate V ON S.ID= V.ID
		WHERE QuantityDifference	<> 0 
		   OR AmountDifference		<> 0

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should Be Approved'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون معتمدة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAMaterialToFA_Validate
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAMaterialToFA_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID

END



-- SQL_STORED_PROCEDURE FAOpening_Clear
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAOpening_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OpeningID					INT

	DECLARE @OpeningStatusID			VARCHAR(50)
	
	SELECT	@OpeningID			= ID				,
			@OpeningStatusID	= OpeningStatusID
		FROM FAOpening
	WHERE ID = @ID

	IF @OpeningStatusID = 'Created'
	BEGIN
		
		DELETE FROM FAOpeningTrans
			WHERE OpeningID = @ID

		UPDATE FAOpening
			SET	TotalAcquisitions				= 0	,
				TotalDepreciations				= 0	,
				TotalAdditions					= 0	,
				TotalAcquisitionDepreciations	= 0	,
				TotalAdditionDepreciations		= 0
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE FAOpening_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAOpening_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OpeningID								INT					DECLARE @OpeningStatusID						VARCHAR(50)
	DECLARE	@OpeningDate							DATE				DECLARE	@FACompanyID							INT
	DECLARE @TotalAcquisitions						DECIMAL(18,6)		DECLARE @TotalDepreciations						DECIMAL(18,6)
	DECLARE @TotalAdditions							DECIMAL(18,6)		DECLARE @TotalAcquisitionDepreciations			DECIMAL(18,6)
	DECLARE @TotalAdditionDepreciations				DECIMAL(18,6)		

	DECLARE	@MainCurrencyID							VARCHAR(4)

	DECLARE	@FAStatusID								VARCHAR(50)			DECLARE	@MinimumValue							DECIMAL(18,6)
	DECLARE @ValidateCheck							BIT					DECLARE @ValidateNote							VARCHAR(250)
	
	DECLARE	@AcquisitionDate						DATE				DECLARE	@DepreciationLastDate					DATE
	DECLARE @AtServiceDate							DATE				DECLARE @DepreciationDays						INT
	DECLARE @QtySplit								BIT					DECLARE @Qty									INT

	DECLARE @AccumulatedDepreciation				DECIMAL(18,6)
	DECLARE @NetBook								DECIMAL(18,6)		DECLARE	@AcquisitionAmount						DECIMAL(18,6)
	DECLARE	@DepreciationAmount						DECIMAL(18,6)		DECLARE	@FAOpeningTransID						INT
	DECLARE @AccumulatedAdditions					DECIMAL(18,6)		DECLARE @AccumulatedDepreciationForAcquisition	DECIMAL(18,6)
	DECLARE @AccumulatedAdditionsDate				DATE				DECLARE @AccumulatedDepreciationForAdditions	DECIMAL(18,6)
	
	DECLARE	@DepreciationYears						DECIMAL(18,6)		DECLARE	@YearlyPercentage						DECIMAL(18,6)

	DECLARE	@ServiceDay								INT
	DECLARE @DepreciationInDay						DECIMAL(18,6)

	SELECT	@OpeningID			= ID				,
			@OpeningStatusID	= OpeningStatusID	,
			@OpeningDate		= OpeningDate
		FROM FAOpening
	WHERE ID = @ID
	
	SELECT @MinimumValue = MinimumValue 
		FROM FAParameter
	WHERE ID = 1
	
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @OpeningStatusID = 'Created'
	BEGIN
	
		UPDATE FAOT
			SET FAOT.FACode				= FA.Code				,
				FAOT.FAClassificationID	= FA.FAClassificationID	,
				FAOT.FAGroupID			= FA.FAGroupID			,
				FAOT.FACategoryID		= FA.FACategoryID		,
				FAOT.DescriptionEn		= FA.DescriptionEn		,
				FAOT.DescriptionAr		= FA.DescriptionAr		,
				FAOT.Barcode			= FA.Barcode			,
				FAOT.Address			= FA.Address			,
				FAOT.FACompanyID		= FA.FACompanyID		,
				FAOT.OrgID				= FA.OrgID				,
				FAOT.SiteID				= FA.SiteID				,
				FAOT.StoreID			= FA.StoreID			,
				FAOT.ProjectID			= FA.ProjectID			,
				FAOT.EmpID				= FA.EmpID				,
				FAOT.FALocationID		= FA.FALocationID
			FROM FAOpeningTrans FAOT INNER JOIN FATable FA ON FAOT.FAID = FA.ID
		WHERE FAOT.OpeningID	= @OpeningID
		  AND FAOT.FAID			IS NOT NULL

		---- مؤشر بالزامية اخذ البيانات الافتراضيه من المجموعه
		---- POST EACH FAID CONTROL ACCOUNT OR EACHE GROUP OR ALL
		--IF
		BEGIN

			UPDATE FAOT
				SET FAOT.StopDepreciationFlag	= FAG.StopDepreciationFlag				,
					FAOT.DepreciationTypeID		= FAG.DepreciationTypeID				,
					FAOT.YearlyPercentage		= FAG.YearlyPercentage					,
					FAOT.DepreciationYears		= FAG.DepreciationYears					,
					FAOT.FAClassificationID		= FAG.FAClassificationID				,
					FAOT.DepreciationLastDate	= CONVERT(DATE , DepreciationLastDate)	,
					FAOT.TaxGroupID				= FAG.TaxGroupID
				FROM FAOpeningTrans FAOT
						INNER JOIN FAGroups FAG ON FAOT.FAGroupID = FAG.ID
			WHERE FAOT.OpeningID = @OpeningID

		END

		DECLARE FAOpeningTrans CURSOR FOR  
			SELECT	ID						, FACompanyID							, 
					QtySplit				, Qty									, 
					AcquisitionAmount		, AcquisitionDate						, AtServiceDate							, 
					AccumulatedAdditions	, AccumulatedAdditionsDate				, 
					AccumulatedDepreciation	, AccumulatedDepreciationForAcquisition	, AccumulatedDepreciationForAdditions	,
					DepreciationLastDate	, DepreciationYears						, YearlyPercentage						,
					NetBook
				FROM FAOpeningTrans
					WHERE OpeningID = @OpeningID
				
		OPEN FAOpeningTrans
		
		FETCH NEXT FROM FAOpeningTrans INTO @FAOpeningTransID			, @FACompanyID							, 
											@QtySplit					, @Qty									, 
											@AcquisitionAmount			, @AcquisitionDate						, @AtServiceDate						, 
											@AccumulatedAdditions		, @AccumulatedAdditionsDate				, 
											@AccumulatedDepreciation	, @AccumulatedDepreciationForAcquisition, @AccumulatedDepreciationForAdditions	,
											@DepreciationLastDate		, @DepreciationYears					, @YearlyPercentage						,
											@NetBook
		
		WHILE @@FETCH_STATUS = 0   
		BEGIN

			IF ISNULL(@FACompanyID , 0) = 0
			BEGIN
				
				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'FA Company is null ' + CHAR(13) + CHAR(10)

			END

			SET @FAStatusID									= 'Created'
			SET @AtServiceDate								= ISNULL(@AtServiceDate , @AcquisitionDate			)
			
			SET @AcquisitionAmount							= ISNULL(@AcquisitionAmount						, 0 )
			IF @AcquisitionAmount < 0						SET @AcquisitionAmount = 0

			SET @AccumulatedAdditions						= ISNULL(@AccumulatedAdditions					, 0 )
			IF @AccumulatedAdditions < 0					SET @AccumulatedAdditions = 0

			SET @AccumulatedDepreciation					= ISNULL(@AccumulatedDepreciation				, 0 )
			IF @AccumulatedDepreciation < 0					SET @AccumulatedDepreciation = 0

			SET @AccumulatedDepreciationForAcquisition		= ISNULL(@AccumulatedDepreciationForAcquisition	, 0 )
			IF @AccumulatedDepreciationForAcquisition < 0	SET @AccumulatedDepreciationForAcquisition = 0

			SET @AccumulatedDepreciationForAdditions		= ISNULL(@AccumulatedDepreciationForAdditions	, 0 )
			IF @AccumulatedDepreciationForAdditions < 0		SET @AccumulatedDepreciationForAdditions = 0

			IF @AccumulatedDepreciationForAcquisition + @AccumulatedDepreciationForAdditions > 0 AND @AccumulatedDepreciation = 0
				SET @AccumulatedDepreciation = @AccumulatedDepreciationForAcquisition + @AccumulatedDepreciationForAdditions
			
			SET @NetBook								= 0
			SET @ValidateCheck							= 1
			SET @ValidateNote							= ''
			
			IF @AccumulatedDepreciationForAcquisition + @AccumulatedDepreciationForAdditions > 0
				AND @AccumulatedDepreciationForAcquisition + @AccumulatedDepreciationForAdditions <> @AccumulatedDepreciation
			BEGIN
				
				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'Acc Depr For Acq + @Acc Depr For Add <>  Acc Depreciation ' + CHAR(13) + CHAR(10)

			END

			--IF @AccumulatedDepreciation	= 0
			--	SET @DepreciationLastDate	= NULL

			IF (@DepreciationLastDate IS NOT NULL AND @AccumulatedDepreciation = 0)
				OR (@DepreciationLastDate IS NULL AND @AccumulatedDepreciation > 0)
			BEGIN
				
				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'Depreciation Last Date is empty or Accumulated Depreciation equal zero ,' + CHAR(13) + CHAR(10)

			END

			--IF @DepreciationLastDate IS NULL 
			--	SET @DepreciationDays = 0
			--ELSE
			
			IF @DepreciationLastDate IS NOT NULL
				SET @DepreciationDays = DATEDIFF(DAY , @AtServiceDate , @DepreciationLastDate) 

			SET @AcquisitionAmount						= DBO.Currency_GetRoundedValue(@AcquisitionAmount						, @MainCurrencyID, -1)
			SET @AccumulatedAdditions					= DBO.Currency_GetRoundedValue(@AccumulatedAdditions					, @MainCurrencyID, -1)
			SET @AccumulatedDepreciationForAcquisition	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciationForAcquisition	, @MainCurrencyID, -1)
			SET @AccumulatedDepreciationForAdditions	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciationForAdditions		, @MainCurrencyID, -1)
			SET @AccumulatedDepreciation				= DBO.Currency_GetRoundedValue(@AccumulatedDepreciation					, @MainCurrencyID, -1)
			SET @NetBook								= DBO.Currency_GetRoundedValue(@NetBook									, @MainCurrencyID, -1)

			IF @AccumulatedDepreciation > 0 AND @AccumulatedDepreciationForAcquisition + @AccumulatedDepreciationForAdditions = 0
			BEGIN
				
				SET @ServiceDay			= 0
				SET @DepreciationInDay	= 0

				IF @DepreciationYears > 0
					SET @ServiceDay = @DepreciationYears * 365
				ELSE IF @YearlyPercentage > 0
					SET @ServiceDay = (100.00 / @YearlyPercentage) * 365

				SET @DepreciationInDay = @AcquisitionAmount / @ServiceDay

				SET @AccumulatedDepreciationForAcquisition = @DepreciationInDay * @DepreciationDays
				SET @AccumulatedDepreciationForAcquisition = DBO.Currency_GetRoundedValue(@AccumulatedDepreciationForAcquisition	, @MainCurrencyID, -1)
				
				IF @AccumulatedDepreciationForAcquisition >= @AcquisitionAmount
					SET @AccumulatedDepreciationForAcquisition = @AcquisitionAmount - @MinimumValue

				IF @AccumulatedDepreciationForAcquisition < @AccumulatedDepreciation AND @AccumulatedAdditions = 0
					SET @AccumulatedDepreciationForAcquisition = @AccumulatedDepreciation

				IF @AccumulatedDepreciationForAcquisition > @AccumulatedDepreciation
					SET @AccumulatedDepreciationForAcquisition = @AccumulatedDepreciation

				IF @AccumulatedDepreciationForAcquisition < @AccumulatedDepreciation AND @AccumulatedAdditions > 0
					SET @AccumulatedDepreciationForAdditions = @AccumulatedDepreciation - @AccumulatedDepreciationForAcquisition

			END

			IF @Qty <= 0
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'Qty <= 0 ' + CHAR(13) + CHAR(10)

			END

			IF @AcquisitionAmount <= 0
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'AcquisitionAmount <= 0 ' + CHAR(13) + CHAR(10)

			END

			IF @AccumulatedDepreciationForAcquisition > @AcquisitionAmount
			BEGIN
				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'AccumulatedDepreciationForAcquisition > AcquisitionAmount' + CHAR(13) + CHAR(10)
			END

			IF @AccumulatedDepreciationForAdditions > @AccumulatedAdditions
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'AccumulatedDepreciationForAdditions > AccumulatedAdditions' + CHAR(13) + CHAR(10)

			END
			
			IF @AccumulatedDepreciation > @AcquisitionAmount + @AccumulatedAdditions
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'AccumulatedDepreciation > AcquisitionAmount' + CHAR(13) + CHAR(10)

			END 
			
			IF @AccumulatedDepreciationForAcquisition < 0
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'AccumulatedDepreciationForAcquisition < 0' + CHAR(13) + CHAR(10)

			END
			
			IF @AccumulatedDepreciationForAdditions < 0
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'AccumulatedDepreciationForAdditions < 0' + CHAR(13) + CHAR(10)

			END
			
			IF @AcquisitionAmount	> 0 
			BEGIN
				
				SET @FAStatusID	= 'Acquired'
				 
				IF @AcquisitionDate IS NULL OR @AtServiceDate IS NULL
				BEGIN
					
					SET @ValidateCheck	= 0
					SET @ValidateNote	= @ValidateNote + 'AcquisitionDate IS NULL OR AtServiceDate IS NULL' + CHAR(13) + CHAR(10)

				END
				
				IF @AcquisitionDate > @AtServiceDate 
				BEGIN
					
					SET @ValidateCheck	= 0
					SET @ValidateNote	= @ValidateNote + 'AcquisitionDate > AtServiceDate ' + CHAR(13) + CHAR(10)

				END

				IF @AcquisitionDate > @AccumulatedAdditionsDate 
				BEGIN
					
					SET @ValidateCheck	= 0
					SET @ValidateNote	= @ValidateNote + 'AcquisitionDate > AccumulatedAdditionsDate ' + CHAR(13) + CHAR(10)

				END
				
				IF @AccumulatedDepreciation > 0
				BEGIN
				
					SET @FAStatusID = 'Depreciated'
										
					IF @DepreciationLastDate IS NULL 
					BEGIN
						
						SET @ValidateCheck	= 0
						SET @ValidateNote	= @ValidateNote + 'DepreciationLastDate IS NULL ' + CHAR(13) + CHAR(10)

					END
					
					IF @AtServiceDate > @DepreciationLastDate
					BEGIN
						
						SET @ValidateCheck	= 0
						SET @ValidateNote	= @ValidateNote + 'AtServiceDate > DepreciationLastDate' + CHAR(13) + CHAR(10)

					END
				
				END

				SET @NetBook = @AcquisitionAmount + @AccumulatedAdditions - @AccumulatedDepreciation

				--IF @FAStatusID = 'Depreciated'
				--	AND ((@QtySplit = 0 AND @AcquisitionAmount - @AccumulatedDepreciationForAcquisition < @MinimumValue )
				--		OR (@QtySplit = 1 AND @AcquisitionAmount - @AccumulatedDepreciationForAcquisition < (@MinimumValue * @Qty)))
				--BEGIN
					
				--	SET @ValidateCheck	= 0
				--	SET @ValidateNote	= @ValidateNote + ' Acquisition Amount : '
				--										+ CONVERT(VARCHAR(50) , @AcquisitionAmount)
				--										+ '  Accumulated Depreciation For Acquisition : '
				--										+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition)
				--										+ ' AcquisitionAmount - AccumulatedDepreciationForAcquisition : '
				--										+ CONVERT(VARCHAR(50) , @AcquisitionAmount - @AccumulatedDepreciationForAcquisition) + CHAR(13) + CHAR(10)

				--END

				IF @DepreciationLastDate > @OpeningDate
				BEGIN
					
					SET @ValidateCheck	= 0
					SET @ValidateNote	= @ValidateNote + ' DepreciationLastDate < OpeningDate ' + CHAR(13) + CHAR(10)

				END
			END

			IF @DepreciationLastDate IS NOT NULL AND @FAStatusID <> 'Depreciated'
			BEGIN
				
				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + '(DepreciationLastDate IS NOT NULL ) AND FAStatusID <> Depreciated ' + CHAR(13) + CHAR(10)

			END

			IF @DepreciationLastDate IS NULL AND @FAStatusID = 'Depreciated'
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + '(DepreciationLastDate IS NULL ) AND FAStatusID = Depreciated ' + CHAR(13) + CHAR(10)

			END

			IF @OpeningDate < @AcquisitionDate
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'OpeningDate < AcquisitionDate' + CHAR(13) + CHAR(10)

			END
			
			IF @OpeningDate < @DepreciationLastDate
			BEGIN

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + 'OpeningDate < DepreciationLastDate' + CHAR(13) + CHAR(10)

			END
			
			UPDATE FAOpeningTrans
				SET	FAStatusID								= @FAStatusID								,
					DepreciationLastDate					= @DepreciationLastDate						,
					DepreciationDays						= @DepreciationDays							,
					AcquisitionAmount						= @AcquisitionAmount						,
					AccumulatedAdditions					= @AccumulatedAdditions						,
					AccumulatedDepreciationForAcquisition	= @AccumulatedDepreciationForAcquisition	,
					AccumulatedDepreciationForAdditions		= @AccumulatedDepreciationForAdditions		,
					AccumulatedDepreciation					= @AccumulatedDepreciation					,
					NetBook									= @NetBook									,
					ValidateCheck							= @ValidateCheck							,
					ValidateNote							= @ValidateNote		
			WHERE ID = @FAOpeningTransID

			FETCH NEXT FROM FAOpeningTrans INTO @FAOpeningTransID			, @FACompanyID							, 
												@QtySplit					, @Qty									, 
												@AcquisitionAmount			, @AcquisitionDate						, @AtServiceDate						, 
												@AccumulatedAdditions		, @AccumulatedAdditionsDate				, 
												@AccumulatedDepreciation	, @AccumulatedDepreciationForAcquisition, @AccumulatedDepreciationForAdditions	,
												@DepreciationLastDate		, @DepreciationYears					, @YearlyPercentage						,
												@NetBook
		
		END   
		
		CLOSE FAOpeningTrans   
		DEALLOCATE FAOpeningTrans
	
	END
	
	SELECT	@TotalAcquisitions				= SUM(AcquisitionAmount)						,
			@TotalDepreciations				= SUM(AccumulatedDepreciation)					,
			@TotalAdditions					= SUM(AccumulatedAdditions)						,
			@TotalAcquisitionDepreciations	= SUM(AccumulatedDepreciationForAcquisition)	,
			@TotalAdditionDepreciations		= SUM(AccumulatedDepreciationForAdditions)
		FROM FAOpeningTrans
	WHERE OpeningID = @OpeningID

	SET @TotalAcquisitions					= DBO.Currency_GetRoundedValue(@TotalAcquisitions				, @MainCurrencyID, -1)
	SET @TotalDepreciations					= DBO.Currency_GetRoundedValue(@TotalDepreciations				, @MainCurrencyID, -1)
	SET @TotalAdditions						= DBO.Currency_GetRoundedValue(@TotalAdditions					, @MainCurrencyID, -1)
	SET @TotalAcquisitionDepreciations		= DBO.Currency_GetRoundedValue(@TotalAcquisitionDepreciations	, @MainCurrencyID, -1)
	SET @TotalAdditionDepreciations			= DBO.Currency_GetRoundedValue(@TotalAdditionDepreciations		, @MainCurrencyID, -1)

	UPDATE FAOpening
		SET	TotalAcquisitions				= @TotalAcquisitions				,
			TotalDepreciations				= @TotalDepreciations				,
			TotalAdditions					= @TotalAdditions					,
			TotalAcquisitionDepreciations	= @TotalAcquisitionDepreciations	,
			TotalAdditionDepreciations		= @TotalAdditionDepreciations
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FAOpening_CreateVoucher
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAOpening_CreateVoucher] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @OpeningID											INT					DECLARE @OpeningCode										VARCHAR(50)
	DECLARE	@OpeningDate										DATE				DECLARE @OpeningStatusID									VARCHAR(50)
	DECLARE	@IntermediateLedgerAccountID						INT			
	
	DECLARE @AccumulatedDepreciation							DECIMAL(18,6)
	DECLARE	@FAOpeningTransID									INT					DECLARE	@PostingProfileID									INT
	
	DECLARE @FAGroupID											INT					DECLARE @FASeqID											INT
	DECLARE @FAID												INT					DECLARE	@FACompanyID										INT
	DECLARE @FAStatusID											VARCHAR(50)			DECLARE @FACode												VARCHAR(50)
	DECLARE @ValidateCheck										BIT					DECLARE	@ValidateNote										VARCHAR(500)

	DECLARE @QtySplit											BIT					DECLARE @Qty												INT
	DECLARE @Qty_Trans											INT
	DECLARE	@AcquisitionAmount									DECIMAL(18,6)		DECLARE	@DepreciationAmount									DECIMAL(18,6)
	DECLARE	@AdditionsAmount									DECIMAL(18,6)
	DECLARE @FACategoryID										INT					DECLARE	@FAClassificationID									INT
	DECLARE	@DescriptionEn_Trans								VARCHAR(250)		DECLARE	@DescriptionAr_Trans								VARCHAR(250)
	DECLARE	@OrgID												INT					DECLARE	@SiteID												INT
	DECLARE	@StoreID											INT					DECLARE	@ProjectID											INT
	DECLARE	@EmpID												INT					DECLARE	@FALocationID										INT
	DECLARE	@AcquisitionDate									DATE				DECLARE	@AtServiceDate										DATE
	DECLARE	@AccumulatedAdditions								DECIMAL(18,6)		DECLARE	@AccumulatedAdditionsDate							DATE
	DECLARE	@AccumulatedDepreciationForAcquisition				DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions				DECIMAL(18,6)
	DECLARE	@DepreciationLastDate								DATE				DECLARE	@NetBook											DECIMAL(18,6)		
	DECLARE	@Barcode											VARCHAR(250)		DECLARE	@Address											VARCHAR(250)	 
	DECLARE	@YearlyPercentage									DECIMAL(4,2)		DECLARE	@DepreciationYears									DECIMAL(4,2)	 
	DECLARE	@DepreciationTypeID									VARCHAR(50)			DECLARE	@DepreciationDays									INT			 
	DECLARE	@StopDepreciationFlag								BIT					DECLARE	@Note_Trans											VARCHAR(MAX)

	DECLARE @FACode_Trans										VARCHAR(50)
	DECLARE @AcquisitionAmount_Trans							DECIMAL(18,6)		DECLARE @AcquisitionAmount_TransSum							DECIMAL(18,6)
	DECLARE @AccumulatedAdditions_Trans							DECIMAL(18,6)		DECLARE @AccumulatedAdditions_TransSum						DECIMAL(18,6)
	DECLARE @AccumulatedDepreciationForAcquisition_Trans		DECIMAL(18,6)		DECLARE @AccumulatedDepreciationForAcquisition_TransSum		DECIMAL(18,6)
	DECLARE @AccumulatedDepreciationForAdditions_Trans			DECIMAL(18,6)		DECLARE @AccumulatedDepreciationForAdditions_TransSum		DECIMAL(18,6)
	DECLARE @AccumulatedDepreciation_Trans						DECIMAL(18,6)		DECLARE @AccumulatedDepreciation_TransSum					DECIMAL(18,6)
	DECLARE @NetBook_Trans										DECIMAL(18,6)		DECLARE @NetBook_TransSum									DECIMAL(18,6)
	DECLARE @NonStock_Trans										BIT
	
	DECLARE @NumberOfDecimals									INT					DECLARE	@Factor												DECIMAL(18,6)
	
	DECLARE	@JournalNameID										INT
	DECLARE	@VoucherID											VARCHAR(50)			DECLARE @VoucherDate										DATE   
	DECLARE	@DescriptionEn										VARCHAR(250)		DECLARE @DescriptionAr										VARCHAR(250)
	DECLARE @MainCurrencyID										VARCHAR(4)	
	DECLARE	@ReferenceDocument									VARCHAR(50)			DECLARE @ReferenceDate										DATE
	DECLARE	@CreatedUser										INT					DECLARE @CreatedDate										DATE
	DECLARE	@Note												VARCHAR(500)
	
	DECLARE @ID_Journal											INT					DECLARE @ID_Journal_Trans									INT

	DECLARE @ReferenceTableName									VARCHAR(50)			DECLARE @ReferenceTableRecordID								INT

	DECLARE @LedgerAccountID_OUT								INT					DECLARE @OffsetLedgerAccountID_OUT							INT	

	DECLARE @LedgerAccountID									INT					DECLARE @OffsetLedgerAccountID								INT

	DECLARE	@ErrorMessage										VARCHAR(500)

	SELECT	@OpeningID						= ID							,
			@OpeningCode					= Code							,
			@OpeningDate					= OpeningDate					,
			@OpeningStatusID				= OpeningStatusID				,
			@IntermediateLedgerAccountID	= IntermediateLedgerAccountID	,
			@VoucherID						= LedgerVoucherID
		FROM FAOpening
	WHERE ID = @ID
	
	IF @OpeningStatusID = 'Requested'
	BEGIN
			
		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

		
			SET	@VoucherDate			= @OpeningDate
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)

			SET	@Note					= '-'
			SET @ReferenceDocument		= NULL
			SET @ReferenceDate			= NULL

			SET @CreatedUser			= @UserID
			SET @CreatedDate			= GETDATE()
			
			SET @DescriptionEn			= 'FA Opening Automatic In ' + CONVERT( VARCHAR(30) , @OpeningDate) 
											+ ' : ' + ISNULL(@DescriptionEn , ' ')

			SET @DescriptionAr			= ' قيد افتتاحي الي للاصول الثابته بتاريخ' + CONVERT( VARCHAR(30) , @OpeningDate) 
										+ ' : ' + ISNULL(@DescriptionAr , ' ')
			
			SET @ReferenceTableName		= 'FAOpening'
			SET @ReferenceTableRecordID	= @OpeningID

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN
				
				SELECT @JournalNameID = FAOpeningJN
					FROM FAParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal Name ID IS defined'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم دفتر القيد غير معرف' 
			
					RAISERROR( @ErrorMessage, 18 , 1)
					RETURN
		
				END

				SET @VoucherID	= @OpeningCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionEn		, @DescriptionAr			,   						
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				, 
														@CompanyID			, @UserID					,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT
			END
			ELSE
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @OpeningDate			,
						DescriptionEn	= @DescriptionEn		,
						DescriptionAr	= @DescriptionAr		,
						CreatedDate		= @CreatedDate			,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END
			
		END	

		-- ### ### ### CREATE JOURNAL ### ### ### --END
		
		DECLARE FAOpeningTrans CURSOR FOR  
			SELECT	FACompanyID									, SUM(AcquisitionAmount)						,
					SUM(AccumulatedAdditions)					, SUM(AccumulatedDepreciationForAcquisition)	,
					SUM(AccumulatedDepreciationForAdditions)
				FROM FAOpeningTrans
					WHERE OpeningID = @ID
				GROUP BY FACompanyID 										

		OPEN FAOpeningTrans
			
		FETCH NEXT FROM FAOpeningTrans INTO @FACompanyID							, @AcquisitionAmount						,
											@AccumulatedAdditions					, @AccumulatedDepreciationForAcquisition	, 
											@AccumulatedDepreciationForAdditions
		WHILE @@FETCH_STATUS = 0   
		BEGIN   
			
			IF @AcquisitionAmount > 0
			BEGIN

				-- ### ### ### CREATE JOURNAL TRANS Second LINE - Acquisition Offset ### ### ### 
				SET @DescriptionEn = 'FA Opening Acquisitions Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)

				SET @DescriptionAr = 'الحساب المقابل لامتلاكات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)
					
				EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal					, @VoucherID				, 
															'Ledger'						, @IntermediateLedgerAccountID	, 
															0								, @AcquisitionAmount			, 
															0								, 0								, @MainCurrencyID			, NULL				,
															NULL							, NULL							, NULL						, 
															@DescriptionAr					, @DescriptionEn				, NULL						, NULL				,
															NULL							, @ReferenceTableName			, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID					, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			END

			IF @AccumulatedDepreciationForAcquisition > 0
			BEGIN

				SET @DescriptionEn = 'FA Opening Depreciations For Acquisition Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)
				
				SET @DescriptionAr = 'الحساب المقابل لإهتلاك امتلاكات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)

				EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal			, @VoucherID				, 'Ledger'			,
															@IntermediateLedgerAccountID	, @AccumulatedDepreciationForAcquisition			, 0					,
															0								, 0						, @MainCurrencyID			, NULL				,
															NULL							, NULL					, NULL						, 
															@DescriptionAr					, @DescriptionEn		, NULL						, NULL				,
															NULL							, @ReferenceTableName	, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID			, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT				, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			END

			IF @AccumulatedAdditions > 0
			BEGIN

				SET @DescriptionEn = 'FA Opening Additions Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)

				SET @DescriptionAr = 'الحساب المقابل لإضافات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)
				

				EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal			, @VoucherID				, 'Ledger'			,
															@IntermediateLedgerAccountID	, 0						, @AccumulatedAdditions		, 
															0								, 0						, @MainCurrencyID			, NULL				,
															NULL							, NULL					, NULL						, 
															@DescriptionAr					, @DescriptionEn		, NULL						, NULL				,
															NULL							, @ReferenceTableName	, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID			, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			END

			IF @AccumulatedDepreciationForAdditions > 0
			BEGIN

				SET @DescriptionEn = 'FA Opening Depreciations For Additions Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)

				SET @DescriptionAr = 'الحساب المقابل لإهتلاك اضافات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)
				
				EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal			, @VoucherID				, 'Ledger'			,
															@IntermediateLedgerAccountID	, @AccumulatedDepreciationForAdditions				, 0					,
															0								, 0						, @MainCurrencyID			, NULL				,
															NULL							, NULL					, NULL						, 
															@DescriptionAr					, @DescriptionEn		, NULL						, NULL				,
															NULL							, @ReferenceTableName	, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID			, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT				, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			END

			FETCH NEXT FROM FAOpeningTrans INTO @FACompanyID							, @AcquisitionAmount						,
												@AccumulatedAdditions					, @AccumulatedDepreciationForAcquisition	, 
												@AccumulatedDepreciationForAdditions
		END
		CLOSE FAOpeningTrans   
		DEALLOCATE FAOpeningTrans

		SELECT NumberOfDecimals
			FROM Currencies
		WHERE ID = @MainCurrencyID

		SET @Factor = 0.01

		IF @NumberOfDecimals = 1
			SET @Factor = 0.1
		ELSE IF @NumberOfDecimals = 2
			SET @Factor = 0.01
		ELSE IF @NumberOfDecimals = 3
			SET @Factor = 0.001
		ELSE IF @NumberOfDecimals = 4
			SET @Factor = 0.0001
		ELSE IF @NumberOfDecimals = 5
			SET @Factor = 0.00001

		DECLARE FAOpeningTrans CURSOR FOR  
			SELECT  ID					,
					FAClassificationID	, FAGroupID					, FACategoryID				,
					FAID				, FACode					, DescriptionEn				, DescriptionAr		,
					FAStatusID			, FACompanyID				,
					OrgID				, SiteID					, StoreID					, 
					ProjectID			, EmpID						, FALocationID				, 
					QtySplit			, Qty						,
					AcquisitionAmount	, AcquisitionDate			, AtServiceDate				, 
					AccumulatedAdditions, AccumulatedAdditionsDate	, AccumulatedDepreciation	, 
					AccumulatedDepreciationForAcquisition			, AccumulatedDepreciationForAdditions			,
					DepreciationLastDate, NetBook					, Barcode					, 
					Address				, YearlyPercentage			, DepreciationYears			, DepreciationTypeID, 
					DepreciationDays	, StopDepreciationFlag		, ISNULL(NonStock , 0)		,
					ValidateCheck		, ValidateNote				, Note
				FROM FAOpeningTrans
					WHERE OpeningID = @OpeningID

		OPEN FAOpeningTrans
			
		FETCH NEXT FROM FAOpeningTrans INTO @FAOpeningTransID		,
											@FAClassificationID		, @FAGroupID				, @FACategoryID				, 
											@FAID					, @FACode					, @DescriptionEn_Trans		, @DescriptionAr_Trans	,
											@FAStatusID				, @FACompanyID				, 
											@OrgID					, @SiteID					, @StoreID					, 
											@ProjectID				, @EmpID					, @FALocationID				, 
											@QtySplit				, @Qty						, 
											@AcquisitionAmount		, @AcquisitionDate			, @AtServiceDate			, 
											@AccumulatedAdditions	, @AccumulatedAdditionsDate	, @AccumulatedDepreciation	, 
											@AccumulatedDepreciationForAcquisition				, @AccumulatedDepreciationForAdditions				,
											@DepreciationLastDate	, @NetBook					, @Barcode					, 
											@Address				, @YearlyPercentage			, @DepreciationYears		, @DepreciationTypeID	, 
											@DepreciationDays		, @StopDepreciationFlag		, @NonStock_Trans			,
											@ValidateCheck			, @ValidateNote				, @Note_Trans
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableName		= 'FAOpeningTrans'
			SET @ReferenceTableRecordID	= @FAOpeningTransID

			IF @FAID IS NOT NULL
			BEGIN

				SET @ErrorMessage = 'IS not support when FA ID is defind '
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'IS not support when FA ID is defind '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ValidateCheck = 0 
			BEGIN
			
				SET @ErrorMessage = 'In ID ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) + CHAR(13) + CHAR(10) + @ValidateNote
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' فى العرف ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) + CHAR(13) + CHAR(10) + @ValidateNote

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			IF ISNULL(@QtySplit , 0) = 1 AND ISNULL(@Qty , 0) > 1 AND @FAID IS NOT NULL 
			BEGIN
			
				SET @ErrorMessage = 'Can not split exist Fixed Asset In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' لا يمكن تقسيم اصل ثابت موجود فى المعرف : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			IF ISNULL(@Qty , 0) < 1
			BEGIN

				SET @ErrorMessage = 'Qty Equal Zero Or Null In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العدد يساوي صفر او فارغ في المعرف : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			IF @FACode = ''
				SET @FACode = NULL

			SET @FACode_Trans									= ISNULL(@FACode, '****')
			SET @Qty_Trans										= @Qty
			SET @AcquisitionAmount_Trans						= @AcquisitionAmount
			SET @AcquisitionAmount_TransSum						= 0
			SET @AccumulatedAdditions_Trans						= @AccumulatedAdditions
			SET @AccumulatedAdditions_TransSum					= 0
			SET @AccumulatedDepreciationForAcquisition_Trans	= @AccumulatedDepreciationForAcquisition
			SET @AccumulatedDepreciationForAcquisition_TransSum	= 0
			SET @AccumulatedDepreciationForAdditions_Trans		= @AccumulatedDepreciationForAdditions
			SET @AccumulatedDepreciationForAdditions_TransSum	= 0
			SET @AccumulatedDepreciation_Trans					= @AccumulatedDepreciation
			SET @AccumulatedDepreciation_TransSum				= 0
			SET @NetBook_Trans									= @NetBook
			SET @NetBook_TransSum								= 0

			IF ISNULL(@QtySplit , 0) = 1 AND @Qty > 1
			BEGIN
				
				SET @Qty_Trans										= 1
				SET @AcquisitionAmount_Trans						= @AcquisitionAmount / @Qty
				SET @AcquisitionAmount_TransSum						= 0
				SET @AccumulatedAdditions_Trans						= @AccumulatedAdditions / @Qty
				SET @AccumulatedAdditions_TransSum					= 0
				SET @AccumulatedDepreciationForAcquisition_Trans	= @AccumulatedDepreciationForAcquisition / @Qty
				SET @AccumulatedDepreciationForAcquisition_TransSum	= 0
				SET @AccumulatedDepreciationForAdditions_Trans		= @AccumulatedDepreciationForAdditions / @Qty
				SET @AccumulatedDepreciationForAdditions_TransSum	= 0
				SET @AccumulatedDepreciation_Trans					= 0
				SET @AccumulatedDepreciation_TransSum				= 0
				SET @NetBook_Trans									= 0
				SET @NetBook_TransSum								= 0
				
				-- 	@AcquisitionAmount_Trans & @AccumulatedAdditions_Trans
				SET @AcquisitionAmount_Trans = DBO.Currency_GetRoundedValue(@AcquisitionAmount_Trans , @MainCurrencyID , -1)
				
				IF @AcquisitionAmount > 0
					AND (@AcquisitionAmount_Trans > (@AcquisitionAmount / @Qty)
						OR @AcquisitionAmount_Trans * (@Qty - 1) >= @AcquisitionAmount)
				BEGIN
					
					SET @AcquisitionAmount_Trans = @AcquisitionAmount_Trans - @Factor

				END
				
				SET @AccumulatedAdditions_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedAdditions_Trans	, @MainCurrencyID , -1)
				
				IF @AccumulatedAdditions > 0
					AND (@AccumulatedAdditions_Trans > (@AccumulatedAdditions / @Qty)
						OR @AccumulatedAdditions_Trans * (@Qty - 1) >= @AccumulatedAdditions)
				BEGIN
					
					SET @AccumulatedAdditions_Trans = @AccumulatedAdditions_Trans - @Factor

				END
				
				-- @AccumulatedDepreciation_Trans & @AccumulatedDepreciationForAcquisition_Trans & @AccumulatedDepreciationForAdditions_TransSum
				SET @AccumulatedDepreciationForAcquisition_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciationForAcquisition_Trans	, @MainCurrencyID , -1)
				
				IF @AccumulatedDepreciationForAcquisition > 0
					AND (@AccumulatedDepreciationForAcquisition_Trans > (@AccumulatedDepreciationForAcquisition / @Qty)
						OR @AccumulatedDepreciationForAcquisition_Trans * (@Qty - 1) >= @AccumulatedDepreciationForAcquisition)
				BEGIN
					
					SET @AccumulatedDepreciationForAcquisition_Trans = @AccumulatedDepreciationForAcquisition_Trans - @Factor

				END

				SET @AccumulatedDepreciationForAdditions_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciationForAdditions_Trans	, @MainCurrencyID , -1)
				
				IF @AccumulatedDepreciationForAdditions > 0
					AND (@AccumulatedDepreciationForAdditions_Trans > (@AccumulatedDepreciationForAdditions / @Qty)
						OR @AccumulatedDepreciationForAdditions_Trans * (@Qty - 1) >= @AccumulatedDepreciationForAdditions) 
				BEGIN
					
					SET @AccumulatedDepreciationForAdditions_Trans = @AccumulatedDepreciationForAdditions_Trans - @Factor

				END

				SET @AccumulatedDepreciation_Trans	= @AccumulatedDepreciationForAcquisition_Trans + @AccumulatedDepreciationForAdditions_Trans

				SET @AccumulatedDepreciation_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciation_Trans	, @MainCurrencyID , -1)
				
				SET @NetBook_Trans					= @AcquisitionAmount_Trans + @AccumulatedAdditions_Trans - @AccumulatedDepreciation_Trans

				-- @NetBook_Trans
				SET @NetBook_Trans	= DBO.Currency_GetRoundedValue(@NetBook_Trans	, @MainCurrencyID , -1)
				
				WHILE @NetBook_Trans * (@Qty - 1) > @NetBook
				BEGIN
					
					IF @AccumulatedDepreciationForAcquisition_Trans < @AcquisitionAmount_Trans
						AND (@AccumulatedDepreciationForAcquisition_Trans + @Factor) * (@Qty - 1) <= @AccumulatedDepreciationForAcquisition
					BEGIN
						
						SET @AccumulatedDepreciationForAcquisition_Trans	= @AccumulatedDepreciationForAcquisition_Trans	+ @Factor
						SET @AccumulatedDepreciation_Trans					= @AccumulatedDepreciation_Trans				+ @Factor
						SET @NetBook_Trans									= @NetBook_Trans								- @Factor
					
					END

					IF @NetBook_Trans * (@Qty - 1) > @NetBook
						AND @AccumulatedDepreciationForAdditions_Trans < @AccumulatedAdditions_Trans
						AND (@AccumulatedDepreciationForAdditions_Trans + @Factor) * (@Qty - 1) <= @AccumulatedDepreciationForAdditions
					BEGIN
						
						SET @AccumulatedDepreciationForAdditions_Trans		= @AccumulatedDepreciationForAdditions_Trans	+ @Factor
						SET @AccumulatedDepreciation_Trans					= @AccumulatedDepreciation_Trans				+ @Factor
						SET @NetBook_Trans									= @NetBook_Trans								- @Factor
					
					END
					
				END

				-- Validation
				IF @AcquisitionAmount > 0 AND @AcquisitionAmount_Trans = 0
				BEGIN
				
					SET @ErrorMessage = 'Acquisition Amount after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' مبلغ الامتلاك اصبح صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AccumulatedAdditions > 0 AND @AccumulatedAdditions_Trans = 0
				BEGIN
			
					SET @ErrorMessage = 'Accumulated Additions after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' مجمع الاضافات اصبح صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
	
			END
			ELSE IF @Qty = 1
			BEGIN
				
				SET @QtySplit = 0

			END

			WHILE @Qty_Trans <= @Qty
			BEGIN
				
				SET @FAID = NULL
				
				IF ISNULL(@QtySplit , 0) = 1
				BEGIN
					
					IF @FACode = ''
						SET @FACode = NULL

					SET @FACode_Trans =  ISNULL(@FACode, '****')
					
					IF @FACode <> '****' AND @FACode IS NOT NULL
						SET @FACode_Trans = @FACode + ':' + CONVERT(VARCHAR(10) , @Qty_Trans)

					IF @Qty_Trans < @Qty
					BEGIN
						
						SET @AcquisitionAmount_TransSum						= @AcquisitionAmount_TransSum						+ @AcquisitionAmount_Trans
						SET @AccumulatedAdditions_TransSum					= @AccumulatedAdditions_TransSum					+ @AccumulatedAdditions_Trans
						SET @AccumulatedDepreciationForAcquisition_TransSum	= @AccumulatedDepreciationForAcquisition_TransSum	+ @AccumulatedDepreciationForAcquisition_Trans
						SET @AccumulatedDepreciationForAdditions_TransSum	= @AccumulatedDepreciationForAdditions_TransSum		+ @AccumulatedDepreciationForAdditions_Trans
						SET @AccumulatedDepreciation_TransSum				= @AccumulatedDepreciation_TransSum					+ @AccumulatedDepreciation_Trans
						SET @NetBook_TransSum								= @NetBook_TransSum									+ @NetBook_Trans

					END
					ELSE IF @Qty_Trans = @Qty
					BEGIN
						
						IF @AcquisitionAmount_TransSum >= @AcquisitionAmount AND @AcquisitionAmount > 0
						BEGIN
							
						
							SET @ErrorMessage = 'Last Acquisition Amount after split equal zero In ID : '	+ CONVERT(VARCHAR(10) , @FAOpeningTransID)
														+ ', @AcquisitionAmount_TransSum : '					+ CONVERT(VARCHAR(50) , @AcquisitionAmount_TransSum)
														+ ', @AcquisitionAmount : '								+ CONVERT(VARCHAR(50) , @AcquisitionAmount)

							IF @LanguageID = 2
								SET @ErrorMessage = ' اخر مبلغ للامتلاك اصبحت صفر بعد التقسيم في معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							
							SET @AcquisitionAmount_Trans = @AcquisitionAmount - @AcquisitionAmount_TransSum

						END

						IF @AccumulatedAdditions_TransSum >= @AccumulatedAdditions AND @AccumulatedAdditions > 0
						BEGIN
							
							SET @ErrorMessage = 'Last Accumulated Additions after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							
							IF @LanguageID = 2
								SET @ErrorMessage = ' اخر مجمع اضافات اصبحت صفر بعد التقسيم معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							SET @AccumulatedAdditions_Trans	= @AccumulatedAdditions - @AccumulatedAdditions_TransSum
						END

						--
						IF @AccumulatedDepreciationForAcquisition_TransSum > @AccumulatedDepreciationForAcquisition AND @AccumulatedDepreciationForAcquisition > 0
						BEGIN
							
							SET @ErrorMessage = 'Total Accumulated Depreciation For Acquisition grter than orginal Accumulated Depreciation For Acquisition In ID : ' 
													+ CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع مجمع اهلاك الامتلاك اكبر من مجمع اهلاك الامتلاك الفعلي معرف الحركه : ' 
													+ CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							
							SET @AccumulatedDepreciationForAcquisition_Trans = @AccumulatedDepreciationForAcquisition - @AccumulatedDepreciationForAcquisition_TransSum

						END

						--
						IF @AccumulatedDepreciationForAdditions_TransSum > @AccumulatedDepreciationForAdditions AND @AccumulatedDepreciationForAdditions > 0
						BEGIN
							
							SET @ErrorMessage = 'Totl Accumulated Depreciation For Additions grter than orginal Accumulated Depreciation For Additions In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							
							IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع مجمع اهلاك الاضافه اكبر من مجمع اهلاك الاضافه الفعلي معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							
							SET @AccumulatedDepreciationForAdditions_Trans = @AccumulatedDepreciationForAdditions - @AccumulatedDepreciationForAdditions_TransSum

						END

						-- 
						IF (@AccumulatedDepreciationForAcquisition_TransSum + @AccumulatedDepreciationForAdditions_TransSum) <> @AccumulatedDepreciation_TransSum
						BEGIN
							
							SET @ErrorMessage = 'Sum of Accumulated Depreciation is not equal sum of '	
														+ 'Depreciation For Acquisition and Depreciation For Additions In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع الاهلاك ليس مساويا لاهلاك الامتلاك واهلاك الاضافات معرف الحركه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID)

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF @AccumulatedDepreciation_TransSum > @AccumulatedDepreciation AND @AccumulatedDepreciation > 0
						BEGIN
							
							SET @ErrorMessage = 'Totl Accumulated Depreciation grter than orginal Accumulated Depreciation In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							
							IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع مجمع الاهلاك اكبر من مجمع الاهلاك الفعلي معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END 
						ELSE
							SET @AccumulatedDepreciation_Trans	= @AccumulatedDepreciationForAcquisition_Trans + @AccumulatedDepreciationForAdditions_Trans
						
						IF (@AcquisitionAmount_TransSum + @AccumulatedAdditions_TransSum - @AccumulatedDepreciation_TransSum) <> @NetBook_TransSum
						BEGIN
							
							SET @ErrorMessage = 'Sum of NetBook is not equal sum of Acquisition Amount'	
														+ ', Accumulated Additions and Accumulated Depreciation For Additions In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع الرصيد الدفتري ليس مساويا لمجموع الامتلاك ومجموع الاضافات ومجمع الاهلاك معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID)

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF @NetBook_TransSum > @NetBook AND @NetBook > 0
						BEGIN
							
							SET @ErrorMessage = 'Totl Net Book grter than orginal Net Book In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							
							IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع الرصيد دفتري اكبر من الرصيد دفتري الفعلي معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
							SET @NetBook_Trans	= @AcquisitionAmount_Trans + @AccumulatedAdditions_Trans - @AccumulatedDepreciation_Trans
						
						SET @AcquisitionAmount_TransSum						= @AcquisitionAmount_TransSum						+ @AcquisitionAmount_Trans
						SET @AccumulatedAdditions_TransSum					= @AccumulatedAdditions_TransSum					+ @AccumulatedAdditions_Trans
						SET @AccumulatedDepreciationForAcquisition_TransSum	= @AccumulatedDepreciationForAcquisition_TransSum	+ @AccumulatedDepreciationForAcquisition_Trans
						SET @AccumulatedDepreciationForAdditions_TransSum	= @AccumulatedDepreciationForAdditions_TransSum		+ @AccumulatedDepreciationForAdditions_Trans
						SET @AccumulatedDepreciation_TransSum				= @AccumulatedDepreciation_TransSum					+ @AccumulatedDepreciation_Trans
						SET @NetBook_TransSum								= @NetBook_TransSum									+ @NetBook_Trans

						IF (@AcquisitionAmount_TransSum							<> @AcquisitionAmount						)
							OR (@AccumulatedAdditions_TransSum					<> @AccumulatedAdditions					)
							OR (@AccumulatedDepreciationForAcquisition_TransSum <> @AccumulatedDepreciationForAcquisition	)
							OR (@AccumulatedDepreciationForAdditions_TransSum	<> @AccumulatedDepreciationForAdditions		)
							OR (@AccumulatedDepreciation_TransSum				<> @AccumulatedDepreciation					)
							OR (@NetBook_TransSum								<> @NetBook)
						BEGIN
							
							SET @ErrorMessage = '01- The amounts are uneven In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID ) 
														+ ', @AcquisitionAmount_TransSum : '					+ CONVERT(VARCHAR(50) , @AcquisitionAmount_TransSum						)
														+ ', @AcquisitionAmount : '								+ CONVERT(VARCHAR(50) , @AcquisitionAmount								)
														+ ', @AccumulatedAdditions_TransSum : '					+ CONVERT(VARCHAR(50) , @AccumulatedAdditions_TransSum					)
														+ ', @AccumulatedAdditions : '							+ CONVERT(VARCHAR(50) , @AccumulatedAdditions							)
														+ ', @AccumulatedDepreciationForAcquisition_TransSum : '+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition_TransSum	)
														+ ', @AccumulatedDepreciationForAcquisition : '			+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition			)
														+ ', @AccumulatedDepreciationForAdditions_TransSum : '	+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions_TransSum	)
														+ ', @AccumulatedDepreciationForAdditions : '			+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions			)
														+ ', @AccumulatedDepreciation_TransSum : '				+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation_TransSum				)
														+ ', @AccumulatedDepreciation : '						+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation						)
														+ ', @NetBook_TransSum : '								+ CONVERT(VARCHAR(50) , @NetBook_TransSum								)
														+ ', @NetBook : '										+ CONVERT(VARCHAR(50) , @NetBook										)
							IF @LanguageID = 2
								SET @ErrorMessage = ' المبالغ غير متساويه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID ) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

				END
				
				IF (@AcquisitionAmount_Trans + @AccumulatedAdditions_Trans - @AccumulatedDepreciation_Trans <> @NetBook_Trans)
					OR (@AccumulatedDepreciationForAcquisition_Trans + @AccumulatedDepreciationForAdditions_Trans <> @AccumulatedDepreciation_Trans)
				BEGIN
							
					SET @ErrorMessage = '02- The amounts are uneven In ID : '						+ CONVERT(VARCHAR(10) , @FAOpeningTransID) 
												+ ', @AcquisitionAmount_Trans : '						+ CONVERT(VARCHAR(50) , @AcquisitionAmount_Trans)
												+ ', @AccumulatedAdditions_Trans : '					+ CONVERT(VARCHAR(50) , @AccumulatedAdditions_Trans)
												+ ', @AccumulatedDepreciation_Trans : '					+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation_Trans)
												+ ', @AccumulatedDepreciationForAcquisition_Trans : '	+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition_Trans)
												+ ', @AccumulatedDepreciationForAdditions_Trans : '		+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions_Trans)
												+ ', @AccumulatedDepreciation_Trans : '					+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation_Trans)
												+ ', @NetBook_Trans : '									+ CONVERT(VARCHAR(50) , @NetBook_Trans)
							
					IF @LanguageID = 2
						SET @ErrorMessage = ' المبالغ غير متساويه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF (@AccumulatedDepreciationForAcquisition_Trans > @AcquisitionAmount_Trans)
					OR (@AccumulatedDepreciationForAdditions_Trans > @AccumulatedAdditions_Trans)
				BEGIN
							
					SET @ErrorMessage = '03- The amounts are uneven In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
												+ ', @AcquisitionAmount_Trans : ' + CONVERT(VARCHAR(50) , @AcquisitionAmount_Trans)
												+ ', @AccumulatedDepreciationForAcquisition_Trans : ' + CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition_Trans)
												+ ', @AccumulatedAdditions_Trans : ' + CONVERT(VARCHAR(50) , @AccumulatedAdditions_Trans)
												+ ', @AccumulatedDepreciationForAdditions_Trans : ' + CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions_Trans)
					IF @LanguageID = 2
						SET @ErrorMessage = ' المبالغ غير متساويه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AcquisitionAmount_Trans > 0
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS FIRST LINE - Acquisition ### ### ### 
					SET @DescriptionEn = 'FA Opening Acquisition For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionAr = 'حساب امتلاك الاصل رقم  : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)
			
					-- Acquisition
					SET @PostingProfileID	= 1
					SET @ID_Journal_Trans	= NULL

					EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
					IF @LedgerAccountID IS NULL
					BEGIN
		
						SET @ErrorMessage = 'Acquisition Ledger Account is not defind, FA Code :'	+ @FACode
							
						IF @LanguageID = 2
							SET @ErrorMessage = 'حساب الامتلاك غير معرف ، للاصل : ' + @FACode
		
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic 0						, @ID_Journal				, @VoucherID				, 
																'Ledger'				, @LedgerAccountID			, 
																@AcquisitionAmount_Trans, 0							,
																0						, 0							, @MainCurrencyID			, NULL				,
																@PostingProfileID		, NULL						, NULL						,
																@DescriptionAr			, @DescriptionEn			, NULL						, NULL				,
																NULL					, @ReferenceTableName		, @ReferenceTableRecordID	, ''				,
																NULL					, @FACompanyID				, @UserID					, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
				
					UPDATE AccountJournalTrans
						SET FADate						= @AtServiceDate								,
							FAAccumulatedDepreciation	= @AccumulatedDepreciationForAcquisition_Trans
					WHERE ID = @ID_Journal_Trans
				
				END

				IF @AccumulatedDepreciationForAcquisition_Trans > 0 
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS Third LINE - Depreciation For Acquisition ### ### ### 
					SET @DescriptionEn = 'FA Opening Depreciation For Acquisition For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionAr = 'حساب اهلاك امتلاكات الاصل رقم : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)
					
					-- Depreciation
					SET @PostingProfileID = 3

					EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
					IF @LedgerAccountID IS NULL
					BEGIN
		
						SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
						IF @LanguageID = 2
							SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
		
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID					, 
																'Ledger'				, @LedgerAccountID		, 
																0						, @AccumulatedDepreciationForAcquisition_Trans		,
																0						, 0						, @MainCurrencyID				,NULL				,
																@PostingProfileID		, NULL					, NULL							,
																@DescriptionAr			, @DescriptionEn		, NULL							, NULL				,
																NULL					, @ReferenceTableName	, @ReferenceTableRecordID		, ''				,
																NULL					, @FACompanyID			, @UserID						, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				END
				
				IF @AccumulatedAdditions_Trans > 0
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS FIRST LINE - Additions ### ### ### 
					SET @DescriptionAr = 'حساب إضافات الاصل رقم  : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionEn = 'FA Opening Additions For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					-- Additions
					SET @PostingProfileID	= 2
					SET @ID_Journal_Trans	= NULL

					EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
					IF @LedgerAccountID IS NULL
					BEGIN
		
						SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
						IF @LanguageID = 2
							SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
		
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic 0							, @ID_Journal					, @VoucherID				, 
																'Ledger'					, @LedgerAccountID				, 
																@AccumulatedAdditions_Trans	, 0								,
																0							, 0								, @MainCurrencyID			, NULL				,
																@PostingProfileID			, NULL							, NULL						,
																@DescriptionAr				, @DescriptionEn				, NULL						, NULL				,
																NULL						, @ReferenceTableName			, @ReferenceTableRecordID	, ''				,
																NULL						, @FACompanyID					, @UserID					, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT				, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					UPDATE AccountJournalTrans
						SET FADate						= @AccumulatedAdditionsDate						,
							FAAccumulatedDepreciation	= @AccumulatedDepreciationForAdditions_Trans
					WHERE ID = @ID_Journal_Trans

				END

				IF @AccumulatedDepreciationForAdditions_Trans > 0 
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS Third LINE - Depreciation For Additions ### ### ### 
					SET @DescriptionEn = 'FA Opening Depreciation For Additions For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionAr = 'حساب اهلاك إضافات الاصل رقم : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)
					
					-- Depreciation
					SET @PostingProfileID = 3

					EXECUTE Account_GetLedgerID	@FAID					, 'FA'							, @PostingProfileID		,
													NULL					, NULL							,
													NULL					,
													@CompanyID				, @UserID						, @LanguageID			,
													@LedgerAccountID OUTPUT	, @OffsetLedgerAccountID OUTPUT	, @ErrorMessage OUTPUT
						
					IF @LedgerAccountID IS NULL
					BEGIN
		
						SET @ErrorMessage = 'Depreciation Ledger Account is not defind, FA Code :'	+ @FACode
							
						IF @LanguageID = 2
							SET @ErrorMessage = 'حساب اهلاك الاصول غير معرف ، للاصل : ' + @FACode
		
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID					, 
																'Ledger'				, @LedgerAccountID		, 
																0						, @AccumulatedDepreciationForAdditions_Trans			,
																0						, 0						, @MainCurrencyID				,NULL				,
																@PostingProfileID		, NULL					, NULL							,
																@DescriptionAr			, @DescriptionEn		, NULL							, NULL				,
																NULL					, @ReferenceTableName	, @ReferenceTableRecordID		, ''				,
																NULL					, @FACompanyID			, @UserID						, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				END
					
				SET @Qty_Trans = @Qty_Trans + 1

			END

			FETCH NEXT FROM FAOpeningTrans INTO @FAOpeningTransID		,
												@FAClassificationID		, @FAGroupID				, @FACategoryID				, 
												@FAID					, @FACode					, @DescriptionEn_Trans		, @DescriptionAr_Trans	,
												@FAStatusID				, @FACompanyID				, 
												@OrgID					, @SiteID					, @StoreID					, 
												@ProjectID				, @EmpID					, @FALocationID				, 
												@QtySplit				, @Qty						, 
												@AcquisitionAmount		, @AcquisitionDate			, @AtServiceDate			, 
												@AccumulatedAdditions	, @AccumulatedAdditionsDate	, @AccumulatedDepreciation	, 
												@AccumulatedDepreciationForAcquisition				, @AccumulatedDepreciationForAdditions				,
												@DepreciationLastDate	, @NetBook					, @Barcode					, 
												@Address				, @YearlyPercentage			, @DepreciationYears		, @DepreciationTypeID	, 
												@DepreciationDays		, @StopDepreciationFlag		, @NonStock_Trans			,
												@ValidateCheck			, @ValidateNote				, @Note_Trans
		END

		CLOSE FAOpeningTrans
		DEALLOCATE FAOpeningTrans

		EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		
		UPDATE FAOpening
			SET	LedgerVoucherID	= @VoucherID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAOpening_Delete
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAOpening_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID

END



-- SQL_STORED_PROCEDURE FAOpening_FinalApprove
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAOpening_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @OpeningID											INT					DECLARE @OpeningCode										VARCHAR(50)
	DECLARE	@OpeningDate										DATE				DECLARE @OpeningStatusID									VARCHAR(50)
	DECLARE	@IntermediateLedgerAccountID						INT			
	
	DECLARE @AccumulatedDepreciation							DECIMAL(18,6)
	DECLARE	@FAOpeningTransID									INT					DECLARE	@PostingProfileID									INT
	
	DECLARE @FAGroupID											INT					DECLARE @FASeqID											INT
	DECLARE @FAID												INT					DECLARE	@FACompanyID										INT
	DECLARE @FAStatusID											VARCHAR(50)			DECLARE @FACode												VARCHAR(50)
	DECLARE @ValidateCheck										BIT					DECLARE	@ValidateNote										VARCHAR(500)

	DECLARE @QtySplit											BIT					DECLARE @Qty												INT
	DECLARE @Qty_Trans											INT
	DECLARE	@AcquisitionAmount									DECIMAL(18,6)		DECLARE	@DepreciationAmount									DECIMAL(18,6)
	DECLARE	@AdditionsAmount									DECIMAL(18,6)
	DECLARE @FACategoryID										INT					DECLARE	@FAClassificationID									INT
	DECLARE	@DescriptionEn_Trans								VARCHAR(250)		DECLARE	@DescriptionAr_Trans								VARCHAR(250)
	DECLARE	@OrgID												INT					DECLARE	@SiteID												INT
	DECLARE	@StoreID											INT					DECLARE	@ProjectID											INT
	DECLARE	@EmpID												INT					DECLARE	@FALocationID										INT
	DECLARE	@AcquisitionDate									DATE				DECLARE	@AtServiceDate										DATE
	DECLARE	@AccumulatedAdditions								DECIMAL(18,6)		DECLARE	@AccumulatedAdditionsDate							DATE
	DECLARE	@AccumulatedDepreciationForAcquisition				DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions				DECIMAL(18,6)
	DECLARE	@DepreciationLastDate								DATE				DECLARE	@NetBook											DECIMAL(18,6)		
	DECLARE	@Barcode											VARCHAR(250)		DECLARE	@Address											VARCHAR(250)	 
	DECLARE	@YearlyPercentage									DECIMAL(4,2)		DECLARE	@DepreciationYears									DECIMAL(4,2)	 
	DECLARE	@DepreciationTypeID									VARCHAR(50)			DECLARE	@DepreciationDays									INT			 
	DECLARE	@StopDepreciationFlag								BIT					DECLARE	@Note_Trans											VARCHAR(MAX)
	DECLARE @TaxGroupID											INT

	DECLARE @FACode_Trans										VARCHAR(50)
	DECLARE @AcquisitionAmount_Trans							DECIMAL(18,6)		DECLARE @AcquisitionAmount_TransSum							DECIMAL(18,6)
	DECLARE @AccumulatedAdditions_Trans							DECIMAL(18,6)		DECLARE @AccumulatedAdditions_TransSum						DECIMAL(18,6)
	DECLARE @AccumulatedDepreciationForAcquisition_Trans		DECIMAL(18,6)		DECLARE @AccumulatedDepreciationForAcquisition_TransSum		DECIMAL(18,6)
	DECLARE @AccumulatedDepreciationForAdditions_Trans			DECIMAL(18,6)		DECLARE @AccumulatedDepreciationForAdditions_TransSum		DECIMAL(18,6)
	DECLARE @AccumulatedDepreciation_Trans						DECIMAL(18,6)		DECLARE @AccumulatedDepreciation_TransSum					DECIMAL(18,6)
	DECLARE @NetBook_Trans										DECIMAL(18,6)		DECLARE @NetBook_TransSum									DECIMAL(18,6)
	DECLARE @NonStock_Trans										BIT
	
	DECLARE @NumberOfDecimals									INT					DECLARE	@Factor												DECIMAL(18,6)
	
	DECLARE	@JournalNameID										INT
	DECLARE	@VoucherID											VARCHAR(50)			DECLARE @VoucherDate										DATE   
	DECLARE	@DescriptionEn										VARCHAR(250)		DECLARE @DescriptionAr										VARCHAR(250)
	DECLARE @MainCurrencyID										VARCHAR(4)	
	DECLARE	@ReferenceDocument									VARCHAR(50)			DECLARE @ReferenceDate										DATE
	DECLARE	@CreatedUser										INT					DECLARE @CreatedDate										DATE
	DECLARE	@Note												VARCHAR(500)
	
	DECLARE @ID_Journal											INT					DECLARE @ID_Journal_Trans									INT

	DECLARE @ReferenceTableName									VARCHAR(50)			DECLARE @ReferenceTableRecordID								INT

	DECLARE @LedgerAccountID_OUT								INT					DECLARE @OffsetLedgerAccountID_OUT							INT	
	
	DECLARE	@ErrorMessage										VARCHAR(500)

	SELECT	@OpeningID						= ID							,
			@OpeningCode					= Code							,
			@OpeningDate					= OpeningDate					,
			@OpeningStatusID				= OpeningStatusID				,
			@IntermediateLedgerAccountID	= IntermediateLedgerAccountID
		FROM FAOpening
	WHERE ID = @ID
	
	IF @OpeningStatusID = 'Requested'
	BEGIN
		
		SELECT @JournalNameID = FAOpeningJN
			FROM FAParameter
		WHERE ID = 1

		IF @JournalNameID IS NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'اسم دفتر القيد فارغ' 
			
			RAISERROR( @ErrorMessage, 18 , 1)
			RETURN
		
		END
		
	-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			
			SET	@VoucherDate			= @OpeningDate
			SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)

			SET	@Note					= '-'
			SET @ReferenceDocument		= NULL
			SET @ReferenceDate			= NULL

			SET @CreatedUser			= @UserID
			SET @CreatedDate			= GETDATE()
			
			SET @DescriptionEn			= 'FA Opening Automatic In ' + CONVERT( VARCHAR(30) , @OpeningDate) 
											+ ' : ' + ISNULL(@DescriptionEn , ' ')

			SET @DescriptionAr			= ' قيد افتتاحي الي للاصول الثابته بتاريخ' + CONVERT( VARCHAR(30) , @OpeningDate) 
										+ ' : ' + ISNULL(@DescriptionAr , ' ')
			
			SET @ReferenceTableName		= 'FAOpening'
			SET @ReferenceTableRecordID	= @OpeningID

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN
				
				SELECT @JournalNameID = FAOpeningJN
					FROM FAParameter
				WHERE ID = 1

				IF @JournalNameID IS NULL
				BEGIN

					SET @ErrorMessage = 'Journal Name ID IS defined'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم دفتر القيد غير معرف' 
			
					RAISERROR( @ErrorMessage, 18 , 1)
					RETURN
		
				END

				SET @VoucherID	= @OpeningCode

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionEn		, @DescriptionAr			,   						
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				, 
														@CompanyID			, @UserID					,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT
			END
			ELSE
			BEGIN
			
				EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal				, @VoucherID				,
															@ReferenceTableName		, @ReferenceTableRecordID	,
															@CompanyID				, @UserID					,
															@LanguageID				, @ErrorMessage	OUTPUT

				UPDATE AccountJournals
					SET VoucherDate		= @OpeningDate			,
						DescriptionEn	= @DescriptionEn		,
						DescriptionAr	= @DescriptionAr		,
						CreatedDate		= @CreatedDate			,
						CreatedUser		= @CreatedUser
				WHERE ID = @ID_Journal

			END
			
		END	

		-- ### ### ### CREATE JOURNAL ### ### ### --END
		
		DECLARE FAOpeningTrans CURSOR FOR  
			SELECT	FACompanyID									, SUM(AcquisitionAmount)						,
					SUM(AccumulatedAdditions)					, SUM(AccumulatedDepreciationForAcquisition)	,
					SUM(AccumulatedDepreciationForAdditions)
				FROM FAOpeningTrans
					WHERE OpeningID = @ID
				GROUP BY FACompanyID

		OPEN FAOpeningTrans
			
		FETCH NEXT FROM FAOpeningTrans INTO @FACompanyID							, @AcquisitionAmount						,
											@AccumulatedAdditions					, @AccumulatedDepreciationForAcquisition	, 
											@AccumulatedDepreciationForAdditions
		WHILE @@FETCH_STATUS = 0   
		BEGIN   
			
			IF @AcquisitionAmount > 0
			BEGIN

				-- ### ### ### CREATE JOURNAL TRANS Second LINE - Acquisition Offset ### ### ### 
				SET @DescriptionEn = 'FA Opening Acquisitions Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)

				SET @DescriptionAr = 'الحساب المقابل لامتلاكات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)
					
				EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal					, @VoucherID				, 
															'Ledger'						, @IntermediateLedgerAccountID	, 
															0								, @AcquisitionAmount			, 
															0								, 0								, @MainCurrencyID			, NULL				,
															NULL							, NULL							, NULL						, 
															@DescriptionAr					, @DescriptionEn				, NULL						, NULL				,
															NULL							, @ReferenceTableName			, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID					, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			END

			IF @AccumulatedDepreciationForAcquisition > 0
			BEGIN

				SET @DescriptionEn = 'FA Opening Depreciations For Acquisition Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)
				
				SET @DescriptionAr = 'الحساب المقابل لإهتلاك امتلاكات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)

				EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal			, @VoucherID				, 'Ledger'			,
															@IntermediateLedgerAccountID	, @AccumulatedDepreciationForAcquisition			, 0					,
															0								, 0						, @MainCurrencyID			, NULL				,
															NULL							, NULL					, NULL						, 
															@DescriptionAr					, @DescriptionEn		, NULL						, NULL				,
															NULL							, @ReferenceTableName	, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID			, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT				, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			END

			IF @AccumulatedAdditions > 0
			BEGIN

				SET @DescriptionEn = 'FA Opening Additions Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)

				SET @DescriptionAr = 'الحساب المقابل لإضافات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)
				

				EXECUTE AccountJournalTrans_CreateAutomatic 0								, @ID_Journal			, @VoucherID				, 'Ledger'			,
															@IntermediateLedgerAccountID	, 0						, @AccumulatedAdditions		, 
															0								, 0						, @MainCurrencyID			, NULL				,
															NULL							, NULL					, NULL						, 
															@DescriptionAr					, @DescriptionEn		, NULL						, NULL				,
															NULL							, @ReferenceTableName	, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID			, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT	, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			END

			IF @AccumulatedDepreciationForAdditions > 0
			BEGIN

				SET @DescriptionEn = 'FA Opening Depreciations For Additions Offset In ' + CONVERT( VARCHAR(30) , @OpeningDate)

				SET @DescriptionAr = 'الحساب المقابل لإهتلاك اضافات الاصول بتاريخ ' + CONVERT( VARCHAR(30) , @OpeningDate)
				
				EXECUTE AccountJournalTrans_CreateAutomatic	0								, @ID_Journal			, @VoucherID				, 'Ledger'			,
															@IntermediateLedgerAccountID	, @AccumulatedDepreciationForAdditions				, 0					,
															0								, 0						, @MainCurrencyID			, NULL				,
															NULL							, NULL					, NULL						, 
															@DescriptionAr					, @DescriptionEn		, NULL						, NULL				,
															NULL							, @ReferenceTableName	, @ReferenceTableRecordID	, ''				,
															NULL							, @FACompanyID			, @UserID					, @LanguageID		, 
															@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT				, 
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
					
			END

			FETCH NEXT FROM FAOpeningTrans INTO @FACompanyID							, @AcquisitionAmount						,
												@AccumulatedAdditions					, @AccumulatedDepreciationForAcquisition	, 
												@AccumulatedDepreciationForAdditions
		END
		CLOSE FAOpeningTrans   
		DEALLOCATE FAOpeningTrans

		SELECT NumberOfDecimals
			FROM Currencies
		WHERE ID = @MainCurrencyID

		SET @Factor = 0.01

		IF @NumberOfDecimals = 1
			SET @Factor = 0.1
		ELSE IF @NumberOfDecimals = 2
			SET @Factor = 0.01
		ELSE IF @NumberOfDecimals = 3
			SET @Factor = 0.001
		ELSE IF @NumberOfDecimals = 4
			SET @Factor = 0.0001
		ELSE IF @NumberOfDecimals = 5
			SET @Factor = 0.00001

		DECLARE FAOpeningTrans CURSOR FOR  
			SELECT  ID					,
					FAClassificationID	, FAGroupID					, FACategoryID				,
					FAID				, FACode					, DescriptionEn				, DescriptionAr		,
					FAStatusID			, FACompanyID				, TaxGroupID				,
					OrgID				, SiteID					, StoreID					, 
					ProjectID			, EmpID						, FALocationID				, 
					QtySplit			, Qty						,
					AcquisitionAmount	, AcquisitionDate			, AtServiceDate				, 
					AccumulatedAdditions, AccumulatedAdditionsDate	, AccumulatedDepreciation	, 
					AccumulatedDepreciationForAcquisition			, AccumulatedDepreciationForAdditions			,
					DepreciationLastDate, NetBook					, Barcode					, 
					Address				, YearlyPercentage			, DepreciationYears			, DepreciationTypeID, 
					DepreciationDays	, StopDepreciationFlag		, ISNULL(NonStock , 0)		,
					ValidateCheck		, ValidateNote				, Note
				FROM FAOpeningTrans
					WHERE OpeningID = @OpeningID

		OPEN FAOpeningTrans
			
		FETCH NEXT FROM FAOpeningTrans INTO @FAOpeningTransID		,
											@FAClassificationID		, @FAGroupID				, @FACategoryID				, 
											@FAID					, @FACode					, @DescriptionEn_Trans		, @DescriptionAr_Trans	,
											@FAStatusID				, @FACompanyID				, @TaxGroupID				,
											@OrgID					, @SiteID					, @StoreID					, 
											@ProjectID				, @EmpID					, @FALocationID				, 
											@QtySplit				, @Qty						, 
											@AcquisitionAmount		, @AcquisitionDate			, @AtServiceDate			, 
											@AccumulatedAdditions	, @AccumulatedAdditionsDate	, @AccumulatedDepreciation	, 
											@AccumulatedDepreciationForAcquisition				, @AccumulatedDepreciationForAdditions				,
											@DepreciationLastDate	, @NetBook					, @Barcode					, 
											@Address				, @YearlyPercentage			, @DepreciationYears		, @DepreciationTypeID	, 
											@DepreciationDays		, @StopDepreciationFlag		, @NonStock_Trans			,
											@ValidateCheck			, @ValidateNote				, @Note_Trans
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableName		= 'FAOpeningTrans'
			SET @ReferenceTableRecordID	= @FAOpeningTransID

			IF @FAID IS NOT NULL
			BEGIN

				SET @ErrorMessage = 'IS not support when FA ID is defind '
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'IS not support when FA ID is defind '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ValidateCheck = 0 
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = 'In ID ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) + CHAR(13) + CHAR(10) + @ValidateNote
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' فى العرف ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) + CHAR(13) + CHAR(10) + @ValidateNote

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			IF ISNULL(@QtySplit , 0) = 1 AND ISNULL(@Qty , 0) > 1 AND @FAID IS NOT NULL 
			BEGIN
			
				IF @LanguageID = 1
					SET @ErrorMessage = 'Can not split exist Fixed Asset In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' لا يمكن تقسيم اصل ثابت موجود فى المعرف : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			IF ISNULL(@Qty , 0) < 1
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Qty Equal Zero Or Null In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' العدد يساوي صفر او فارغ في المعرف : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			IF @FACode = ''
				SET @FACode = NULL

			SET @FACode_Trans									= ISNULL(@FACode, '****')
			SET @Qty_Trans										= @Qty
			SET @AcquisitionAmount_Trans						= @AcquisitionAmount
			SET @AcquisitionAmount_TransSum						= 0
			SET @AccumulatedAdditions_Trans						= @AccumulatedAdditions
			SET @AccumulatedAdditions_TransSum					= 0
			SET @AccumulatedDepreciationForAcquisition_Trans	= @AccumulatedDepreciationForAcquisition
			SET @AccumulatedDepreciationForAcquisition_TransSum	= 0
			SET @AccumulatedDepreciationForAdditions_Trans		= @AccumulatedDepreciationForAdditions
			SET @AccumulatedDepreciationForAdditions_TransSum	= 0
			SET @AccumulatedDepreciation_Trans					= @AccumulatedDepreciation
			SET @AccumulatedDepreciation_TransSum				= 0
			SET @NetBook_Trans									= @NetBook
			SET @NetBook_TransSum								= 0

			IF ISNULL(@QtySplit , 0) = 1 AND @Qty > 1
			BEGIN
				
				SET @Qty_Trans										= 1
				SET @AcquisitionAmount_Trans						= @AcquisitionAmount / @Qty
				SET @AcquisitionAmount_TransSum						= 0
				SET @AccumulatedAdditions_Trans						= @AccumulatedAdditions / @Qty
				SET @AccumulatedAdditions_TransSum					= 0
				SET @AccumulatedDepreciationForAcquisition_Trans	= @AccumulatedDepreciationForAcquisition / @Qty
				SET @AccumulatedDepreciationForAcquisition_TransSum	= 0
				SET @AccumulatedDepreciationForAdditions_Trans		= @AccumulatedDepreciationForAdditions / @Qty
				SET @AccumulatedDepreciationForAdditions_TransSum	= 0
				SET @AccumulatedDepreciation_Trans					= 0
				SET @AccumulatedDepreciation_TransSum				= 0
				SET @NetBook_Trans									= 0
				SET @NetBook_TransSum								= 0
				
				-- 	@AcquisitionAmount_Trans & @AccumulatedAdditions_Trans
				SET @AcquisitionAmount_Trans = DBO.Currency_GetRoundedValue(@AcquisitionAmount_Trans , @MainCurrencyID , -1)
				
				IF @AcquisitionAmount > 0
					AND (@AcquisitionAmount_Trans > (@AcquisitionAmount / @Qty)
						OR @AcquisitionAmount_Trans * (@Qty - 1) >= @AcquisitionAmount)
				BEGIN
					
					SET @AcquisitionAmount_Trans = @AcquisitionAmount_Trans - @Factor

				END
				
				SET @AccumulatedAdditions_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedAdditions_Trans	, @MainCurrencyID , -1)
				
				IF @AccumulatedAdditions > 0
					AND (@AccumulatedAdditions_Trans > (@AccumulatedAdditions / @Qty)
						OR @AccumulatedAdditions_Trans * (@Qty - 1) >= @AccumulatedAdditions)
				BEGIN
					
					SET @AccumulatedAdditions_Trans = @AccumulatedAdditions_Trans - @Factor

				END
				
				-- @AccumulatedDepreciation_Trans & @AccumulatedDepreciationForAcquisition_Trans & @AccumulatedDepreciationForAdditions_TransSum
				SET @AccumulatedDepreciationForAcquisition_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciationForAcquisition_Trans	, @MainCurrencyID , -1)
				
				IF @AccumulatedDepreciationForAcquisition > 0
					AND (@AccumulatedDepreciationForAcquisition_Trans > (@AccumulatedDepreciationForAcquisition / @Qty)
						OR @AccumulatedDepreciationForAcquisition_Trans * (@Qty - 1) >= @AccumulatedDepreciationForAcquisition)
				BEGIN
					
					SET @AccumulatedDepreciationForAcquisition_Trans = @AccumulatedDepreciationForAcquisition_Trans - @Factor

				END

				SET @AccumulatedDepreciationForAdditions_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciationForAdditions_Trans	, @MainCurrencyID , -1)
				
				IF @AccumulatedDepreciationForAdditions > 0
					AND (@AccumulatedDepreciationForAdditions_Trans > (@AccumulatedDepreciationForAdditions / @Qty)
						OR @AccumulatedDepreciationForAdditions_Trans * (@Qty - 1) >= @AccumulatedDepreciationForAdditions) 
				BEGIN
					
					SET @AccumulatedDepreciationForAdditions_Trans = @AccumulatedDepreciationForAdditions_Trans - @Factor

				END

				SET @AccumulatedDepreciation_Trans	= @AccumulatedDepreciationForAcquisition_Trans + @AccumulatedDepreciationForAdditions_Trans

				SET @AccumulatedDepreciation_Trans	= DBO.Currency_GetRoundedValue(@AccumulatedDepreciation_Trans	, @MainCurrencyID , -1)
				
				SET @NetBook_Trans					= @AcquisitionAmount_Trans + @AccumulatedAdditions_Trans - @AccumulatedDepreciation_Trans

				-- @NetBook_Trans
				SET @NetBook_Trans	= DBO.Currency_GetRoundedValue(@NetBook_Trans	, @MainCurrencyID , -1)
				
				WHILE @NetBook_Trans * (@Qty - 1) > @NetBook
				BEGIN
					
					IF @AccumulatedDepreciationForAcquisition_Trans < @AcquisitionAmount_Trans
						AND (@AccumulatedDepreciationForAcquisition_Trans + @Factor) * (@Qty - 1) <= @AccumulatedDepreciationForAcquisition
					BEGIN
						
						SET @AccumulatedDepreciationForAcquisition_Trans	= @AccumulatedDepreciationForAcquisition_Trans	+ @Factor
						SET @AccumulatedDepreciation_Trans					= @AccumulatedDepreciation_Trans				+ @Factor
						SET @NetBook_Trans									= @NetBook_Trans								- @Factor
					
					END

					IF @NetBook_Trans * (@Qty - 1) > @NetBook
						AND @AccumulatedDepreciationForAdditions_Trans < @AccumulatedAdditions_Trans
						AND (@AccumulatedDepreciationForAdditions_Trans + @Factor) * (@Qty - 1) <= @AccumulatedDepreciationForAdditions
					BEGIN
						
						SET @AccumulatedDepreciationForAdditions_Trans		= @AccumulatedDepreciationForAdditions_Trans	+ @Factor
						SET @AccumulatedDepreciation_Trans					= @AccumulatedDepreciation_Trans				+ @Factor
						SET @NetBook_Trans									= @NetBook_Trans								- @Factor
					
					END
					
				END

				-- Validation
				IF @AcquisitionAmount > 0 AND @AcquisitionAmount_Trans = 0
				BEGIN
				
					SET @ErrorMessage = 'Acquisition Amount after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' مبلغ الامتلاك اصبح صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AccumulatedAdditions > 0 AND @AccumulatedAdditions_Trans = 0
				BEGIN
			
					SET @ErrorMessage = 'Accumulated Additions after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
					
					IF @LanguageID = 2
						SET @ErrorMessage = ' مجمع الاضافات اصبح صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				--IF @AccumulatedDepreciationForAcquisition > 0 AND @AccumulatedDepreciationForAcquisition_Trans = 0
				--BEGIN
			
				--	IF @LanguageID = 1
				--		SET @ErrorMessage = 'Accumulated Depreciation For Acquisition after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				--	ELSE IF @LanguageID = 2
				--		SET @ErrorMessage = ' مجمع اهلاك الامتلاك اصبح صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				--	RAISERROR(@ErrorMessage , 18 , 1)
				--	RETURN

				--END

				--IF @AccumulatedDepreciationForAdditions > 0 AND @AccumulatedDepreciationForAdditions_Trans = 0
				--BEGIN
			
				--	IF @LanguageID = 1
				--		SET @ErrorMessage = 'Accumulated Depreciation For Additions after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				--	ELSE IF @LanguageID = 2
				--		SET @ErrorMessage = ' مجمع اهلاك الاضافات اصبح صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				--	RAISERROR(@ErrorMessage , 18 , 1)
				--	RETURN

				--END

				--IF @AccumulatedDepreciation > 0 AND @AccumulatedDepreciation_Trans = 0
				--BEGIN
			
				--	IF @LanguageID = 1
				--		SET @ErrorMessage = 'Accumulated Depreciation after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				--	ELSE IF @LanguageID = 2
				--		SET @ErrorMessage = ' مجمع الاهلاك اصبح صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				--	RAISERROR(@ErrorMessage , 18 , 1)
				--	RETURN

				--END

				--IF @NetBook > 0 AND @NetBook_Trans = 0
				--BEGIN
			
				--	IF @LanguageID = 1
				--		SET @ErrorMessage = 'Net Book after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
				--	ELSE IF @LanguageID = 2
				--		SET @ErrorMessage = ' القيمه الدفتريه اصبحت صفر بعد التقسيم : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

				--	RAISERROR(@ErrorMessage , 18 , 1)
				--	RETURN

				--END
			END
			ELSE IF @Qty = 1
			BEGIN
				
				SET @QtySplit = 0

			END

			WHILE @Qty_Trans <= @Qty
			BEGIN
				
				SET @FAID = NULL
				
				IF ISNULL(@QtySplit , 0) = 1
				BEGIN
					
					IF @FACode = ''
						SET @FACode = NULL

					SET @FACode_Trans =  ISNULL(@FACode, '****')
					
					IF @FACode <> '****' AND @FACode IS NOT NULL
						SET @FACode_Trans = @FACode + ':' + CONVERT(VARCHAR(10) , @Qty_Trans)

					IF @Qty_Trans < @Qty
					BEGIN
						
						SET @AcquisitionAmount_TransSum						= @AcquisitionAmount_TransSum						+ @AcquisitionAmount_Trans
						SET @AccumulatedAdditions_TransSum					= @AccumulatedAdditions_TransSum					+ @AccumulatedAdditions_Trans
						SET @AccumulatedDepreciationForAcquisition_TransSum	= @AccumulatedDepreciationForAcquisition_TransSum	+ @AccumulatedDepreciationForAcquisition_Trans
						SET @AccumulatedDepreciationForAdditions_TransSum	= @AccumulatedDepreciationForAdditions_TransSum		+ @AccumulatedDepreciationForAdditions_Trans
						SET @AccumulatedDepreciation_TransSum				= @AccumulatedDepreciation_TransSum					+ @AccumulatedDepreciation_Trans
						SET @NetBook_TransSum								= @NetBook_TransSum									+ @NetBook_Trans

					END
					ELSE IF @Qty_Trans = @Qty
					BEGIN
						
						IF @AcquisitionAmount_TransSum >= @AcquisitionAmount AND @AcquisitionAmount > 0
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Last Acquisition Amount after split equal zero In ID : '	+ CONVERT(VARCHAR(10) , @FAOpeningTransID)
														+ ', @AcquisitionAmount_TransSum : '					+ CONVERT(VARCHAR(50) , @AcquisitionAmount_TransSum)
														+ ', @AcquisitionAmount : '								+ CONVERT(VARCHAR(50) , @AcquisitionAmount)

							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' اخر مبلغ للامتلاك اصبحت صفر بعد التقسيم في معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							
							SET @AcquisitionAmount_Trans = @AcquisitionAmount - @AcquisitionAmount_TransSum

						END

						IF @AccumulatedAdditions_TransSum >= @AccumulatedAdditions AND @AccumulatedAdditions > 0
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Last Accumulated Additions after split equal zero In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' اخر مجمع اضافات اصبحت صفر بعد التقسيم معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							SET @AccumulatedAdditions_Trans	= @AccumulatedAdditions - @AccumulatedAdditions_TransSum
						END

						--
						IF @AccumulatedDepreciationForAcquisition_TransSum > @AccumulatedDepreciationForAcquisition AND @AccumulatedDepreciationForAcquisition > 0
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Total Accumulated Depreciation For Acquisition grter than orginal Accumulated Depreciation For Acquisition In ID : ' 
													+ CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع مجمع اهلاك الامتلاك اكبر من مجمع اهلاك الامتلاك الفعلي معرف الحركه : ' 
													+ CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							
							SET @AccumulatedDepreciationForAcquisition_Trans = @AccumulatedDepreciationForAcquisition - @AccumulatedDepreciationForAcquisition_TransSum

						END

						--
						IF @AccumulatedDepreciationForAdditions_TransSum > @AccumulatedDepreciationForAdditions AND @AccumulatedDepreciationForAdditions > 0
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Totl Accumulated Depreciation For Additions grter than orginal Accumulated Depreciation For Additions In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع مجمع اهلاك الاضافه اكبر من مجمع اهلاك الاضافه الفعلي معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
						BEGIN
							
							SET @AccumulatedDepreciationForAdditions_Trans = @AccumulatedDepreciationForAdditions - @AccumulatedDepreciationForAdditions_TransSum

						END

						-- 
						IF (@AccumulatedDepreciationForAcquisition_TransSum + @AccumulatedDepreciationForAdditions_TransSum) <> @AccumulatedDepreciation_TransSum
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Sum of Accumulated Depreciation is not equal sum of '	
														+ 'Depreciation For Acquisition and Depreciation For Additions In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع الاهلاك ليس مساويا لاهلاك الامتلاك واهلاك الاضافات معرف الحركه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID)

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF @AccumulatedDepreciation_TransSum > @AccumulatedDepreciation AND @AccumulatedDepreciation > 0
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Totl Accumulated Depreciation grter than orginal Accumulated Depreciation In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع مجمع الاهلاك اكبر من مجمع الاهلاك الفعلي معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END 
						ELSE
							SET @AccumulatedDepreciation_Trans	= @AccumulatedDepreciationForAcquisition_Trans + @AccumulatedDepreciationForAdditions_Trans
						
						IF (@AcquisitionAmount_TransSum + @AccumulatedAdditions_TransSum - @AccumulatedDepreciation_TransSum) <> @NetBook_TransSum
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Sum of NetBook is not equal sum of Acquisition Amount'	
														+ ', Accumulated Additions and Accumulated Depreciation For Additions In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع الرصيد الدفتري ليس مساويا لمجموع الامتلاك ومجموع الاضافات ومجمع الاهلاك معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID)

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF @NetBook_TransSum > @NetBook AND @NetBook > 0
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = 'Totl Net Book grter than orginal Net Book In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' مجموع الرصيد دفتري اكبر من الرصيد دفتري الفعلي معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
						ELSE
							SET @NetBook_Trans	= @AcquisitionAmount_Trans + @AccumulatedAdditions_Trans - @AccumulatedDepreciation_Trans
						
						SET @AcquisitionAmount_TransSum						= @AcquisitionAmount_TransSum						+ @AcquisitionAmount_Trans
						SET @AccumulatedAdditions_TransSum					= @AccumulatedAdditions_TransSum					+ @AccumulatedAdditions_Trans
						SET @AccumulatedDepreciationForAcquisition_TransSum	= @AccumulatedDepreciationForAcquisition_TransSum	+ @AccumulatedDepreciationForAcquisition_Trans
						SET @AccumulatedDepreciationForAdditions_TransSum	= @AccumulatedDepreciationForAdditions_TransSum		+ @AccumulatedDepreciationForAdditions_Trans
						SET @AccumulatedDepreciation_TransSum				= @AccumulatedDepreciation_TransSum					+ @AccumulatedDepreciation_Trans
						SET @NetBook_TransSum								= @NetBook_TransSum									+ @NetBook_Trans

						IF (@AcquisitionAmount_TransSum							<> @AcquisitionAmount						)
							OR (@AccumulatedAdditions_TransSum					<> @AccumulatedAdditions					)
							OR (@AccumulatedDepreciationForAcquisition_TransSum <> @AccumulatedDepreciationForAcquisition	)
							OR (@AccumulatedDepreciationForAdditions_TransSum	<> @AccumulatedDepreciationForAdditions		)
							OR (@AccumulatedDepreciation_TransSum				<> @AccumulatedDepreciation					)
							OR (@NetBook_TransSum								<> @NetBook)
						BEGIN
							
							IF @LanguageID = 1
								SET @ErrorMessage = '01- The amounts are uneven In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID ) 
														+ ', @AcquisitionAmount_TransSum : '					+ CONVERT(VARCHAR(50) , @AcquisitionAmount_TransSum						)
														+ ', @AcquisitionAmount : '								+ CONVERT(VARCHAR(50) , @AcquisitionAmount								)
														+ ', @AccumulatedAdditions_TransSum : '					+ CONVERT(VARCHAR(50) , @AccumulatedAdditions_TransSum					)
														+ ', @AccumulatedAdditions : '							+ CONVERT(VARCHAR(50) , @AccumulatedAdditions							)
														+ ', @AccumulatedDepreciationForAcquisition_TransSum : '+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition_TransSum	)
														+ ', @AccumulatedDepreciationForAcquisition : '			+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition			)
														+ ', @AccumulatedDepreciationForAdditions_TransSum : '	+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions_TransSum	)
														+ ', @AccumulatedDepreciationForAdditions : '			+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions			)
														+ ', @AccumulatedDepreciation_TransSum : '				+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation_TransSum				)
														+ ', @AccumulatedDepreciation : '						+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation						)
														+ ', @NetBook_TransSum : '								+ CONVERT(VARCHAR(50) , @NetBook_TransSum								)
														+ ', @NetBook : '										+ CONVERT(VARCHAR(50) , @NetBook										)
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = ' المبالغ غير متساويه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID ) 

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

				END
				
				IF (@AcquisitionAmount_Trans + @AccumulatedAdditions_Trans - @AccumulatedDepreciation_Trans <> @NetBook_Trans)
					OR (@AccumulatedDepreciationForAcquisition_Trans + @AccumulatedDepreciationForAdditions_Trans <> @AccumulatedDepreciation_Trans)
				BEGIN
							
					IF @LanguageID = 1
						SET @ErrorMessage = '02- The amounts are uneven In ID : '						+ CONVERT(VARCHAR(10) , @FAOpeningTransID) 
												+ ', @AcquisitionAmount_Trans : '						+ CONVERT(VARCHAR(50) , @AcquisitionAmount_Trans)
												+ ', @AccumulatedAdditions_Trans : '					+ CONVERT(VARCHAR(50) , @AccumulatedAdditions_Trans)
												+ ', @AccumulatedDepreciation_Trans : '					+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation_Trans)
												+ ', @AccumulatedDepreciationForAcquisition_Trans : '	+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition_Trans)
												+ ', @AccumulatedDepreciationForAdditions_Trans : '		+ CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions_Trans)
												+ ', @AccumulatedDepreciation_Trans : '					+ CONVERT(VARCHAR(50) , @AccumulatedDepreciation_Trans)
												+ ', @NetBook_Trans : '									+ CONVERT(VARCHAR(50) , @NetBook_Trans)
							
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = ' المبالغ غير متساويه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF (@AccumulatedDepreciationForAcquisition_Trans > @AcquisitionAmount_Trans)
					OR (@AccumulatedDepreciationForAdditions_Trans > @AccumulatedAdditions_Trans)
				BEGIN
							
					IF @LanguageID = 1
						SET @ErrorMessage = '03- The amounts are uneven In ID : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 
												+ ', @AcquisitionAmount_Trans : ' + CONVERT(VARCHAR(50) , @AcquisitionAmount_Trans)
												+ ', @AccumulatedDepreciationForAcquisition_Trans : ' + CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAcquisition_Trans)
												+ ', @AccumulatedAdditions_Trans : ' + CONVERT(VARCHAR(50) , @AccumulatedAdditions_Trans)
												+ ', @AccumulatedDepreciationForAdditions_Trans : ' + CONVERT(VARCHAR(50) , @AccumulatedDepreciationForAdditions_Trans)
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = ' المبالغ غير متساويه معرف الحركه : ' + CONVERT(VARCHAR(10) , @FAOpeningTransID) 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @FAID IS NULL
				BEGIN

					INSERT INTO FATable
						(	CompanyID				, Code							, FAStatusID					, 
							FAClassificationID		, FAGroupID						, FACategoryID					,
							DescriptionEn			, DescriptionAr					,
							Barcode					, Address						, TaxGroupID					,
							FACompanyID				, OrgID							,
							SiteID					, StoreID						, 
							ProjectID				, EmpID							, FALocationID					,
							YearlyPercentage		, DepreciationYears				, DepreciationTypeID			, 
							AcquisitionDate			, AtServiceDate					, 
							DepreciationLastDate	, DepreciationDays				,
							StopDepreciationFlag	, DisposalDate					, 
							AcquisitionAmount		, AccumulatedAdditions			, AccumulatedDepreciation		, 
							AccumulatedDepreciationForAcquisition					, 
							AccumulatedDepreciationForAdditions						, 
							ScrapAmount				, SaleAmount					, 
							ProfitLossAmount		, NetBookAmount					, 
							ItemsCount				, NonStock						,
							Logo					, CostPerHour					,
							ServiceEveryDays		, ServiceEveryCounter			,
							LastServiceDate			, CreatedUser					, CreatedDate					,
							ReferenceTableName		, ReferenceTableRecordID		, Note							)
					VALUES
						(	@FACompanyID			, @FACode_Trans					, 'Created'						, 
							@FAClassificationID		, @FAGroupID					, @FACategoryID					,
							@DescriptionEn_Trans	, @DescriptionAr_Trans			,
							@Barcode				, @Address						, @TaxGroupID					,
							@FACompanyID			, @OrgID						,
							@SiteID					, @StoreID						, 
							@ProjectID				, @EmpID						, @FALocationID					,
							@YearlyPercentage		, @DepreciationYears			, @DepreciationTypeID			, 
							@AcquisitionDate		, @AtServiceDate				,
							@DepreciationLastDate	, @DepreciationDays				,
							@StopDepreciationFlag	, NULL							,
							@AcquisitionAmount_Trans, @AccumulatedAdditions_Trans	, @AccumulatedDepreciation_Trans, 
							@AccumulatedDepreciationForAcquisition_Trans			,
							@AccumulatedDepreciationForAdditions_Trans				, 
							0						, 0								,
							0						, @NetBook_Trans				,
							@Qty_Trans				, @NonStock_Trans				,
							NULL					, 0								,
							0						, 0								,
							NULL					, @UserID						, GETDATE()					,
							@ReferenceTableName		, @ReferenceTableRecordID		, @Note_Trans				)
					
					SET @FAID = SCOPE_IDENTITY()
						
					EXECUTE FATable_Create NULL , @FAID , @CompanyID , @UserID , @LanguageID

					UPDATE FATable
						SET FAStatusID	= @FAStatusID
					WHERE ID = @FAID

					SELECT @FACode_Trans = Code
						FROM FATable
					WHERE ID = @FAID

					UPDATE FAOpeningTrans
						SET FAID		= @FAID				,
							FACode		= @FACode_Trans		,
							QtySplit	= @QtySplit
					WHERE ID			= @FAOpeningTransID
					  AND OpeningID		= @ID
					
				END

				IF @AcquisitionAmount_Trans > 0
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS FIRST LINE - Acquisition ### ### ### 
					SET @DescriptionEn = 'FA Opening Acquisition For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionAr = 'حساب امتلاك الاصل رقم  : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)
			
					-- Acquisition
					SET @PostingProfileID	= 1
					SET @ID_Journal_Trans	= NULL

					EXECUTE AccountJournalTrans_CreateAutomatic 0						, @ID_Journal				, @VoucherID				, 'FA'				,
																@FAID					, @AcquisitionAmount_Trans	, 0							,
																0						, 0							, @MainCurrencyID			, NULL				,
																@PostingProfileID		, NULL						, NULL						,
																@DescriptionAr			, @DescriptionEn			, NULL						, NULL				,
																NULL					, @ReferenceTableName		, @ReferenceTableRecordID	, ''				,
																NULL					, @FACompanyID				, @UserID					, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
				
					UPDATE AccountJournalTrans
						SET FADate						= @AtServiceDate								,
							FAAccumulatedDepreciation	= @AccumulatedDepreciationForAcquisition_Trans
					WHERE ID = @ID_Journal_Trans
				
				END

				IF @AccumulatedDepreciationForAcquisition_Trans > 0 
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS Third LINE - Depreciation For Acquisition ### ### ### 
					SET @DescriptionEn = 'FA Opening Depreciation For Acquisition For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionAr = 'حساب اهلاك امتلاكات الاصل رقم : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)
					
					-- Depreciation
					SET @PostingProfileID = 3

					EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID					, 'FA'				,
																@FAID					, 0						, @AccumulatedDepreciationForAcquisition_Trans		,
																0						, 0						, @MainCurrencyID				,NULL				,
																@PostingProfileID		, NULL					, NULL							,
																@DescriptionAr			, @DescriptionEn		, NULL							, NULL				,
																NULL					, @ReferenceTableName	, @ReferenceTableRecordID		, ''				,
																NULL					, @FACompanyID			, @UserID						, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				END
				
				IF @AccumulatedAdditions_Trans > 0
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS FIRST LINE - Additions ### ### ### 
					SET @DescriptionAr = 'حساب إضافات الاصل رقم  : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionEn = 'FA Opening Additions For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					-- Additions
					SET @PostingProfileID	= 2
					SET @ID_Journal_Trans	= NULL

					EXECUTE AccountJournalTrans_CreateAutomatic 0						, @ID_Journal					, @VoucherID				, 'FA'				,
																@FAID					, @AccumulatedAdditions_Trans	, 0							,
																0						, 0								, @MainCurrencyID			, NULL				,
																@PostingProfileID		, NULL							, NULL						,
																@DescriptionAr			, @DescriptionEn				, NULL						, NULL				,
																NULL					, @ReferenceTableName			, @ReferenceTableRecordID	, ''				,
																NULL					, @FACompanyID					, @UserID					, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT				, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

					UPDATE AccountJournalTrans
						SET FADate						= @AccumulatedAdditionsDate						,
							FAAccumulatedDepreciation	= @AccumulatedDepreciationForAdditions_Trans
					WHERE ID = @ID_Journal_Trans

				END

				IF @AccumulatedDepreciationForAdditions_Trans > 0 
				BEGIN

					-- ### ### ### CREATE JOURNAL TRANS Third LINE - Depreciation For Additions ### ### ### 
					SET @DescriptionEn = 'FA Opening Depreciation For Additions For : ' + @FACode_Trans + ' In : ' + CONVERT( VARCHAR(30) , @OpeningDate)

					SET @DescriptionAr = 'حساب اهلاك إضافات الاصل رقم : ' + @FACode_Trans + ' بتاريخ : ' + CONVERT( VARCHAR(30) , @OpeningDate)
					
					-- Depreciation
					SET @PostingProfileID = 3

					EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal			, @VoucherID					, 'FA'				,
																@FAID					, 0						, @AccumulatedDepreciationForAdditions_Trans		,
																0						, 0						, @MainCurrencyID				,NULL				,
																@PostingProfileID		, NULL					, NULL							,
																@DescriptionAr			, @DescriptionEn		, NULL							, NULL				,
																NULL					, @ReferenceTableName	, @ReferenceTableRecordID		, ''				,
																NULL					, @FACompanyID			, @UserID						, @LanguageID		, 
																@ID_Journal_Trans		OUTPUT	, @ErrorMessage					OUTPUT			, 
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

				END

				SET @Qty_Trans = @Qty_Trans + 1

			END

			FETCH NEXT FROM FAOpeningTrans INTO @FAOpeningTransID		,
												@FAClassificationID		, @FAGroupID				, @FACategoryID				, 
												@FAID					, @FACode					, @DescriptionEn_Trans		, @DescriptionAr_Trans	,
												@FAStatusID				, @FACompanyID				, @TaxGroupID				,
												@OrgID					, @SiteID					, @StoreID					, 
												@ProjectID				, @EmpID					, @FALocationID				, 
												@QtySplit				, @Qty						, 
												@AcquisitionAmount		, @AcquisitionDate			, @AtServiceDate			, 
												@AccumulatedAdditions	, @AccumulatedAdditionsDate	, @AccumulatedDepreciation	, 
												@AccumulatedDepreciationForAcquisition				, @AccumulatedDepreciationForAdditions				,
												@DepreciationLastDate	, @NetBook					, @Barcode					, 
												@Address				, @YearlyPercentage			, @DepreciationYears		, @DepreciationTypeID	, 
												@DepreciationDays		, @StopDepreciationFlag		, @NonStock_Trans			,
												@ValidateCheck			, @ValidateNote				, @Note_Trans
		END

		CLOSE FAOpeningTrans
		DEALLOCATE FAOpeningTrans

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID
		
		UPDATE FAOpening
			SET	OpeningStatusID		= 'Approved'	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()		,
				LedgerVoucherID		= @VoucherID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END


END



-- SQL_STORED_PROCEDURE FAOpening_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAOpening_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @OpeningStatusID	VARCHAR(50)

	DECLARE @ID_Journal			INT				DECLARE @VoucherID		VARCHAR(50)

	DECLARE	@TransCount			INT				DECLARE @ErrorMessage	VARCHAR(250)

	SELECT	@OpeningStatusID	= OpeningStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FAOpening
	WHERE ID = @ID

	IF @OpeningStatusID  = 'Created' 
	BEGIN
		
		UPDATE FAOpening
			SET OpeningStatusID	= 'Requested'	
		WHERE ID = @ID


	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should Be Created '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAOpening_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAOpening_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OpeningStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID			VARCHAR(50)

	DECLARE	@TransCount				INT				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@OpeningStatusID	= OpeningStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FAOpening
	WHERE ID = @ID

	IF @OpeningStatusID = 'Requested'
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FAOpening'			, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		DELETE Dimensions
			WHERE LinkedTable = 'FAOpeningTrans'
			  AND EXISTS (SELECT ID FROM FAOpeningTrans
							WHERE OpeningID	= @ID
							  AND ID		= Dimensions.LinkedRecordID)

		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FAOpening'
			  AND MainReferenceTableRecordID	= @ID
		
		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		DELETE FROM FAOpeningTrans
			WHERE OpeningID = @ID 
		
		UPDATE FAOpening
			SET OpeningStatusID	= 'Rejected'	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should Be Created or Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAOpening_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAOpening_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OpeningStatusID		VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID			VARCHAR(50)

	DECLARE	@TransCount				INT				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@OpeningStatusID	= OpeningStatusID	,
			@VoucherID			= LedgerVoucherID
		FROM FAOpening
	WHERE ID = @ID

	IF @OpeningStatusID = 'Requested'
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FAOpening'			, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
			
		UPDATE FAOpening
			SET OpeningStatusID	= 'Created'	
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAOpening_Validate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAOpening_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @OpeningID					INT					DECLARE @OpeningStatusID			VARCHAR(50)
	
	DECLARE @TransCount					INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@OpeningID			= ID				,
			@OpeningStatusID	= OpeningStatusID
		FROM FAOpening
	WHERE ID = @ID 
	
	IF @OpeningStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FAOpeningTrans
		WHERE OpeningID		= @OpeningID
		  AND ValidateCheck	= 0

		IF @TransCount > 0
		BEGIN

			SET @ErrorMessage = 'There are Error in Transaction'  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_Clear
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAReEvaluations_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FAReEvaluationID		INT					DECLARE @ReEvaluationStatusID	VARCHAR(50)

	DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@FAReEvaluationID		= ID					,
			@ReEvaluationStatusID	= ReEvaluationStatusID
		FROM FAReEvaluations
	WHERE ID = @ID

	IF @ReEvaluationStatusID = 'Fetched'
	BEGIN

		DELETE FAReEvaluationTrans
			WHERE FAReEvaluationID = @FAReEvaluationID

		UPDATE FAReEvaluations
			SET ReEvaluationStatusID	= 'Created' ,
				NetTotal				= 0			,
				TotalTax				= 0			,
				NetTotalAfterTax		= 0
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = ' Status should be Calculated '

		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة -- محتسبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_Create
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAReEvaluations_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FAReEvaluationID						INT						DECLARE	@Code									VARCHAR(50)
	DECLARE	@ReEvaluationDate						DATE					DECLARE	@ReEvaluationStatusID					VARCHAR(50)
	DECLARE @FAReEvaluationSeqID					INT						DECLARE @ReEvaluationTypeID_H					VARCHAR(50)

	DECLARE @FAID									INT						DECLARE	@FACode									VARCHAR(50)
	
	DECLARE	@FAStatusID								VARCHAR(50)				DECLARE	@FACompanyID							INT
	DECLARE @OrgID									INT						DECLARE	@OrgCategoryID							INT
	DECLARE	@EmpID									INT						DECLARE	@ProjectID								INT
	DECLARE	@SiteID									INT						DECLARE	@StoreID								INT

	DECLARE	@AcquisitionAmount						DECIMAL(18,6)			DECLARE	@AccumulatedAdditions					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciation				DECIMAL(18,6)			DECLARE	@AccumulatedDepreciationForAcquisition	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions	DECIMAL(18,6)			DECLARE	@NetBookAmount							DECIMAL(18,6)

	DECLARE	@StopDepreciationFlag					BIT						DECLARE @DepreciationLastDate					DATE
	DECLARE @AtServiceDate							DATE

	DECLARE	@MinimumValue							DECIMAL(18,6)			DECLARE @AutomaticDepreciation					BIT

	DECLARE @ReEvaluationTransID					INT						DECLARE @ReEvaluationTypeID						VARCHAR(50)
	DECLARE @ReEvaluationAmount						DECIMAL(18,6)			DECLARE @NetBookAfterReEvaluation				DECIMAL(18,6)
	DECLARE	@TaxAmount								DECIMAL(18,6)			DECLARE @ReEvaluationAmountAfterTax				DECIMAL(18,6)

	DECLARE @NetTotal								DECIMAL(18,6)
	DECLARE	@TotalTax								DECIMAL(18,6)			DECLARE @NetTotalAfterTax						DECIMAL(18,6)

	DECLARE @TaxGroupID								INT
	DECLARE @InclusiveTax							BIT						DECLARE @ManualTaxCalculation					BIT

	DECLARE	@MainCurrencyID							VARCHAR(4)

	DECLARE @ValidateCheck							BIT						DECLARE @ValidateNote							VARCHAR(250)

	DECLARE	@DimensionID							INT

	DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@FAReEvaluationID		= ID					,
			@Code					= Code					,
			@ReEvaluationDate		= ReEvaluationDate		,
			@ReEvaluationStatusID	= ReEvaluationStatusID	,
			@ReEvaluationTypeID_H	= ReEvaluationTypeID
		FROM FAReEvaluations
	WHERE ID = @ID

	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	IF @ReEvaluationStatusID = 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @FAReEvaluationSeqID = FAReEvaluationSeqID
				FROM FAParameter
			WHERE ID = 1

			IF @FAReEvaluationSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Fixed Asset ReEvaluation Sequence is not Defined In Ledger Parameter'

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم إعادة التقييم الاصل الثابت غير معرف فى متغيرات المالية'
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@FAReEvaluationSeqID	,
													@CompanyID				, @ReEvaluationDate		,
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1
			IF @ErrorMessage <> 'OK'
			BEGIN
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			
			END

			-- Update FAReEvaluations
			UPDATE FAReEvaluations
				SET Code = @Code
			WHERE ID = @ID

		END

		EXECUTE FAReEvaluations_Fetch @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END

	ELSE IF @ReEvaluationStatusID = 'Fetched'
	BEGIN

		IF @ReEvaluationTypeID_H IS NOT NULL
		BEGIN

			UPDATE FAReEvaluationTrans
				SET ReEvaluationTypeID = @ReEvaluationTypeID_H
			WHERE FAReEvaluationID = @ID

		END

		SELECT	@MinimumValue			= MinimumValue						,
				@AutomaticDepreciation	= ISNULL(AutomaticDepreciation, 0)
			FROM FAParameter
		WHERE ID = 1

		UPDATE FART
			SET FART.FAStatusID								= FA.FAStatusID												,
				FART.DepreciationLastDate					= FA.DepreciationLastDate									,
				FART.FAGroupID 								= FA.FAGroupID 												,
				FART.AcquisitionAmount 						= ISNULL(FA.AcquisitionAmount 						, 0)	,
				FART.AccumulatedAdditions 					= ISNULL(FA.AccumulatedAdditions					, 0)	,
				FART.AccumulatedDepreciation  				= ISNULL(FA.AccumulatedDepreciation 				, 0)	,
				FART.AccumulatedDepreciationForAcquisition	= ISNULL(FA.AccumulatedDepreciationForAcquisition 	, 0)	,
				FART.AccumulatedDepreciationForAdditions  	= ISNULL(FA.AccumulatedDepreciationForAdditions 	, 0)	,
				FART.NetBookAmount  						= ISNULL(FA.NetBookAmount 							, 0)
			FROM FAReEvaluationTrans FART
					INNER JOIN FATable FA ON FART.FAID = FA.ID
		WHERE FART.FAReEvaluationID = @ID

		DECLARE FAReEvaluationTrans CURSOR FOR
			SELECT  FART.ID										, FART.ReEvaluationTypeID					,
					FART.FAID									, FAT.Code									,
					FAT.FAStatusID								, FAT.FACompanyID							,
					FAT.OrgID									, Org.OrgCategoryID							,
					FAT.EmpID									, FAT.ProjectID								,
					FAT.SiteID									, FAT.StoreID								,
					FAT.AcquisitionAmount						, FAT.AccumulatedAdditions					,
					FAT.AccumulatedDepreciation					, FAT.AccumulatedDepreciationForAcquisition	,
					FAT.AccumulatedDepreciationForAdditions		, FAT.NetBookAmount							,
					ISNULL(FAT.StopDepreciationFlag	, 0)		, FAT.DepreciationLastDate					,
					FAT.AtServiceDate							, ISNULL(FART.ReEvaluationAmount, 0)		,
					TaxGroupID									, ISNULL(InclusiveTax , 0)					,
					ISNULL(ManualTaxCalculation , 0)			, TaxAmount
				FROM FAReEvaluationTrans FART
						INNER JOIN FATable			FAT ON FART.FAID = FAT.ID
						LEFT JOIN HrOrganizations	Org ON FAT.OrgID = Org.ID
					WHERE FART.FAReEvaluationID = @ID

		OPEN FAReEvaluationTrans

		FETCH NEXT FROM FAReEvaluationTrans INTO	@ReEvaluationTransID					, @ReEvaluationTypeID						,
													@FAID									, @FACode									,
													@FAStatusID								, @FACompanyID								,
													@OrgID									, @OrgCategoryID							,
													@EmpID									, @ProjectID								,
													@SiteID									, @StoreID									,
													@AcquisitionAmount						, @AccumulatedAdditions						,
													@AccumulatedDepreciation				, @AccumulatedDepreciationForAcquisition	,
													@AccumulatedDepreciationForAdditions	, @NetBookAmount							,
													@StopDepreciationFlag					, @DepreciationLastDate						,
													@AtServiceDate							, @ReEvaluationAmount						,
													@TaxGroupID								, @InclusiveTax								,
													@ManualTaxCalculation					, @TaxAmount

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ValidateCheck				= 1
			SET @ValidateNote				= ''

			IF @FAStatusID NOT IN ('Acquired' , 'Depreciated')
			BEGIN

				SET @ErrorMessage	= ' FA Status must be Acquired or Depreciated, Status is : ' + @FAStatusID

				IF @LanguageID = 2
					SET @ErrorMessage	= 'حالة الاصل الثابت يجب ان تكون مكتسبة او مهلكة'

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

			END

			IF CONVERT(DATE , @ReEvaluationDate) <> ISNULL(DATEADD(DAY , 1 , CONVERT(DATE , @DepreciationLastDate)) , CONVERT(DATE , @AtServiceDate))
				AND @MinimumValue				< @NetBookAmount
				AND @AutomaticDepreciation		= 0
				AND @StopDepreciationFlag		= 0
			BEGIN

				SET @ErrorMessage	= ' Last depreciation date must be less than the ReEvaluation date by one day '

				IF @LanguageID = 2
					SET @ErrorMessage	= 'تاريخ اخر اهلاك يجب ان يكون اقل من تاريخ اعادة التقييم  بيوم واحد'

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

			END

			IF @ReEvaluationAmount > 0
			BEGIN

				IF @ReEvaluationTypeID = 'Increase'
					SET @NetBookAfterReEvaluation = @NetBookAmount + @ReEvaluationAmount
				ELSE IF @ReEvaluationTypeID = 'Decrease'
					SET @NetBookAfterReEvaluation = @NetBookAmount - @ReEvaluationAmount

			END
			ELSE
			BEGIN

				SET @ReEvaluationAmount				= 0
				SET @NetBookAfterReEvaluation		= @NetBookAmount
				SET @TaxAmount						= 0
				SET @ReEvaluationAmountAfterTax		= 0

			END

			IF ISNULL(@NetBookAfterReEvaluation, 0) < 0
			BEGIN

				SET @ErrorMessage = 'NetBook after re-evaluation must be qreater than or equal zero '  
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'القيمة الدفترية بعد اعادة التقييم يجب ان تكون اكبر من او تساوي صفر' 

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

			END

			-- ## ## ##	## ## ## --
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

			END

			IF @TaxGroupID IS NULL
			BEGIN

				SET @InclusiveTax			= 0
				SET @ManualTaxCalculation	= 0
				SET @TaxAmount				= 0

			END
	
			IF @InclusiveTax = 0
			BEGIN

				SET @ReEvaluationAmount			= DBO.Currency_GetRoundedValue(@ReEvaluationAmount , @MainCurrencyID , 6)
		
				SET @ReEvaluationAmountAfterTax	= @ReEvaluationAmount

			END
			ELSE IF @InclusiveTax = 1
			BEGIN

				SET @ReEvaluationAmountAfterTax	= @ReEvaluationAmount
				
			END

			-- ## ## ##	## ## ## --

			EXECUTE Dimensions_ValidateRecordByReference	@DimensionID			OUTPUT	,
															@OrgID							, @OrgCategoryID			,
															@EmpID							, @ProjectID				,
															@FAID							, NULL						,
															@SiteID							, @StoreID					,
															NULL							,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															NULL							, NULL						,
															100								, 0							,
															0								,
															0								, NULL						,
															0								, 0							,
															0								, 0							,
															NULL							, NULL						,
															NULL							,
															NULL							,
															'FAReEvaluationTrans'			, @ReEvaluationTransID		,
															0								, 0							,
															'FAReEvaluations'				, @ID						,
															'FAReEvaluationTrans'			, @ReEvaluationTransID		,
															@UserID							, @ReEvaluationDate			,
															0								,
															@FACompanyID					, @UserID					,
															@LanguageID						, @ErrorMessage	OUTPUT

			-- ## ## ##	## ## ## --

			UPDATE FAReEvaluationTrans
				SET	AcquisitionAmount						= @AcquisitionAmount						,
					AccumulatedAdditions					= @AccumulatedAdditions						,
					AccumulatedDepreciation					= @AccumulatedDepreciation					,
					AccumulatedDepreciationForAcquisition	= @AccumulatedDepreciationForAcquisition	,
					AccumulatedDepreciationForAdditions		= @AccumulatedDepreciationForAdditions		,
					NetBookAmount							= @NetBookAmount							,
					ReEvaluationAmount						= @ReEvaluationAmount						,
					NetBookAfterReEvaluation				= @NetBookAfterReEvaluation					,
					DepreciationLastDate					= @DepreciationLastDate						,
					TaxGroupID								= @TaxGroupID								,
					InclusiveTax							= @InclusiveTax								,
					ManualTaxCalculation					= @ManualTaxCalculation						,
					TaxAmount								= @TaxAmount								,
					ReEvaluationAmountAfterTax				= @ReEvaluationAmountAfterTax				,
					ValidateCheck							= @ValidateCheck							,
					ValidateNote							= @ValidateNote						
			WHERE ID = @ReEvaluationTransID

			FETCH NEXT FROM FAReEvaluationTrans INTO	@ReEvaluationTransID					, @ReEvaluationTypeID						,
														@FAID									, @FACode									,
														@FAStatusID								, @FACompanyID								,
														@OrgID									, @OrgCategoryID							,
														@EmpID									, @ProjectID								,
														@SiteID									, @StoreID									,
														@AcquisitionAmount						, @AccumulatedAdditions						,
														@AccumulatedDepreciation				, @AccumulatedDepreciationForAcquisition	,
														@AccumulatedDepreciationForAdditions	, @NetBookAmount							,
														@StopDepreciationFlag					, @DepreciationLastDate						,
														@AtServiceDate							, @ReEvaluationAmount						,
														@TaxGroupID								, @InclusiveTax								,
														@ManualTaxCalculation					, @TaxAmount

		END

		CLOSE FAReEvaluationTrans
		DEALLOCATE FAReEvaluationTrans

		EXECUTE LedgerTaxTransactions_CreateAutomatic	'FAReEvaluations'	, @ID		, NULL			,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID
		
		SELECT  @NetTotal			= ISNULL(SUM(ReEvaluationAmount)			, 0)	,
				@TaxAmount			= ISNULL(SUM(TaxAmount)						, 0)	,
				@NetTotalAfterTax	= ISNULL(SUM(ReEvaluationAmountAfterTax)	, 0)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID = @ID

		SET @NetTotal			= DBO.Currency_GetRoundedValue(@NetTotal			, @MainCurrencyID	, -1)
		SET @TaxAmount			= DBO.Currency_GetRoundedValue(@TaxAmount			, @MainCurrencyID	, -1)
		SET @NetTotalAfterTax	= DBO.Currency_GetRoundedValue(@NetTotalAfterTax	, @MainCurrencyID	, -1)

		UPDATE FAReEvaluations
			SET NetTotal			= @NetTotal				,
				TotalTax			= @TaxAmount			,
				NetTotalAfterTax	= @NetTotalAfterTax
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_CreateVoucher

CREATE PROCEDURE [dbo].[FAReEvaluations_CreateVoucher] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FAReEvaluationID							INT					DECLARE @Code										VARCHAR(50)
	DECLARE	@ReEvaluationDate							DATE				DECLARE @ReEvaluationStatusID						VARCHAR(50)	
	DECLARE @ReEvaluationTypeID_H						VARCHAR(50)

	DECLARE @DescriptionEn								VARCHAR(250)		DECLARE @DescriptionAr								VARCHAR(250)
	DECLARE	@AccountID									INT					DECLARE	@AccountCode								VARCHAR(50)
	DECLARE	@AccountTypeID								VARCHAR(50)			
	
	DECLARE	@CustPostingProfileID						INT					DECLARE	@VendPostingProfileID						INT
	DECLARE	@PaymentTermID								INT
		
	DECLARE	@DeductionTypeID							INT					DECLARE	@PostingProfileID							INT			
	DECLARE @AllowanceTypeID							INT

	DECLARE @EmpID										INT					DECLARE @OrgID										INT
	DECLARE @PositionID									INT

	DECLARE	@TransCompanyID								INT					DECLARE	@EmpTransID									INT

	DECLARE @JournalNameID								INT
	DECLARE @VoucherDate								DATE				DECLARE @VoucherID									VARCHAR(50)
	DECLARE	@MainCurrencyID								VARCHAR(4)			DECLARE @CurrencyID									VARCHAR(4)
	
	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID						INT
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate								DATE
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate								DATE
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans							INT
		
	DECLARE	@FAReEvaluationTransID						INT					DECLARE @ReEvaluationTypeID							VARCHAR(50)
	DECLARE @FAID										INT					DECLARE	@FACode										VARCHAR(50)
	DECLARE @FAGroupID									INT					DECLARE	@FACompanyID								INT
	DECLARE @FAStatusID									VARCHAR(50)			DECLARE @FAStatusID_C								VARCHAR(50)

	DECLARE	@AcquisitionAmount							DECIMAL(18,6)		DECLARE	@AcquisitionAmount_C						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions						DECIMAL(18,6)		DECLARE	@AccumulatedAdditions_C						DECIMAL(18,6)
	DECLARE @DepreciationLastDate						DATE				DECLARE @DepreciationLastDate_C						DATE
	DECLARE	@AccumulatedDepreciation					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation_C					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAcquisition_C	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions_C		DECIMAL(18,6)
	DECLARE	@NetBookAmount								DECIMAL(18,6)		DECLARE	@NetBook_C									DECIMAL(18,6)

	DECLARE	@ReEvaluationAmount							DECIMAL(18,6)		DECLARE @NetTotalAfterTax							DECIMAL(18,6)

	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT					INT
		
	DECLARE @Note										VARCHAR(250)	
	
	DECLARE @FADepreciationID							INT					DECLARE	@MinimumValue								DECIMAL(18,6)
	DECLARE @AutomaticDepreciation						BIT					DECLARE @DepreciationDate							DATE

	DECLARE	@TransCount									INT					DECLARE @ErrorMessage								VARCHAR(250)
	
	SELECT	@FAReEvaluationID			= ID						, @Code						= Code						,
			@ReEvaluationTypeID_H		= ReEvaluationTypeID		,
			@DescriptionAr				= DescriptionAr				, @DescriptionEn			= DescriptionEn				,
			@ReEvaluationDate			= ReEvaluationDate			, @AccountID				= AccountID					,
			@AccountTypeID				= AccountTypeID				, @NetTotalAfterTax			= NetTotalAfterTax			,
			@ReEvaluationStatusID		= ReEvaluationStatusID		, @CustPostingProfileID		= CustPostingProfileID		,
			@CustPostingProfileID		= CustPostingProfileID		, @VendPostingProfileID		= VendPostingProfileID		,
			@PaymentTermID				= PaymentTermID				, @DeductionTypeID			= DeductionTypeID			,
			@AllowanceTypeID			= AllowanceTypeID			, @VoucherID				= LedgerVoucherID
		FROM FAReEvaluations
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FAReEvaluations'
	
	SET	@ReferenceTableRecordID = @ID 
	SET @TransCompanyID			= @CompanyID

	IF @ReEvaluationStatusID = 'Requested'
	BEGIN
		
		DELETE FAReEvaluationTrans
			WHERE FAReEvaluationID				= @ID
			  AND ISNULL(ReEvaluationAmount, 0)	= 0

		-- ###### Validate Transaction #######

		SET @TransCount = 0

		SELECT	@TransCount = COUNT(ID)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID		= @FAReEvaluationID
		  AND ReEvaluationTypeID	IS NULL

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are ReEvaluation Type is not defined in Transaction '  

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد في الحركات نوع اعادة التقييم غير معرفة  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID	= @FAReEvaluationID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'Some records were not Validate Please check  the Validate Note in Transaction  '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم التحقق من صحة بعض السجلات يرجى التحقق من (ملاحظة التحقق) في الحركات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END
		-- ###### Validate Transaction #######

		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			SET	@VoucherDate		= @ReEvaluationDate

			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID			= @MainCurrencyID

			SET	@Note				= ''

			SET @ReferenceDocument	= NULL
			SET @ReferenceDate		= NULL

			SET @CreatedUser		= @UserID
			SET @CreatedDate		= GETDATE()

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT	@JournalNameID = FAReEvaluationJN
					FROM FAParameter
				WHERE ID = 1

				SELECT @AccountCode = Code
					FROM Accounts_All
				WHERE AccountTypeID = @AccountTypeID
					AND ID			= @AccountID

				SET @VoucherID = @Code

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			,
														@DescriptionAr		, @DescriptionEn			,
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, 
														@CreatedDate		, @CompanyID				, @UserID				,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT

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

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN

			SET @PostingProfileID	= NULL

			IF @AccountTypeID = 'Customer' 
			BEGIN

				IF @CustPostingProfileID IS NULL
				BEGIN

					SET @ErrorMessage = 'Customer Posting Profile Is Empty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل العميل فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				IF @PaymentTermID IS NULL
				BEGIN

					SET @ErrorMessage = 'Payment Term Is Empty'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'شرط الدفع فارغ'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @PostingProfileID		= @CustPostingProfileID

				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Vendor'
			BEGIN
				
				IF @VendPostingProfileID IS NULL
				BEGIN
					
					SET @ErrorMessage = 'Vendor Posting Profile Is Empty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل المورد فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @PaymentTermID IS NULL
				BEGIN

					SET @ErrorMessage = 'Payment Term Is Empty'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'شرط الدفع فارغ'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @PostingProfileID		= @VendPostingProfileID

				SET @CustPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				SELECT  @EmpID			= ID			,
						@TransCompanyID	= EmpCompanyID	,
						@OrgID			= OrgID			,
						@PositionID		= PositionID
					FROM HrEmpTable
				WHERE ID = @AccountID

				IF @ReEvaluationTypeID_H IS NOT NULL
				BEGIN

					IF @DeductionTypeID IS NULL AND @ReEvaluationTypeID_H = 'Decrease'
					BEGIN
				
						SET @ErrorMessage = 'Deduction type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع غير معرف'
					
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @AllowanceTypeID IS NULL AND @ReEvaluationTypeID_H = 'Increase'
					BEGIN

						SET @ErrorMessage = 'Allowance type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع البدل غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

				ELSE IF @ReEvaluationTypeID_H IS NOT NULL
				BEGIN
				
					SET @TransCount = 0

					SELECT	@TransCount = COUNT(ID)
						FROM FAReEvaluationTrans
					WHERE FAReEvaluationID		= @FAReEvaluationID
					  AND ReEvaluationTypeID	= 'Decrease'

					IF @DeductionTypeID IS NULL AND ISNULL(@TransCount, 0) > 0
					BEGIN
				
						SET @ErrorMessage = 'Deduction type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع غير معرف'
					
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT	@TransCount = COUNT(ID)
						FROM FAReEvaluationTrans
					WHERE FAReEvaluationID		= @FAReEvaluationID
					  AND ReEvaluationTypeID	= 'Increase'

					IF @AllowanceTypeID IS NULL AND ISNULL(@TransCount, 0) > 0
					BEGIN

						SET @ErrorMessage = 'Allowance type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع البدل غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

				SET @PostingProfileID		= NULL
				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL

			END
			ELSE
			BEGIN
				
				SET @PostingProfileID		= NULL
				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL
				SET @AllowanceTypeID		= NULL

			END
			
			IF @ReEvaluationTypeID_H IS NOT NULL AND @NetTotalAfterTax > 0
			BEGIN
				
				IF @ReEvaluationTypeID_H = 'Increase'
				BEGIN
					
					IF @AccountTypeID = 'Employee'
					BEGIN
					
						EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						,
																			@EmpID						, @ReEvaluationDate				,
																			@DescriptionEn				, @DescriptionAr				,
																			@AllowanceTypeID			, NULL							,
																			'Manual'					, @NetTotalAfterTax				,
																			@ReEvaluationDate			, 1								,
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
																			@TransCompanyID				, @UserID						,
																			@LanguageID					, @ErrorMessage			OUTPUT 

					END

					ELSE IF @AccountTypeID <> 'Employee'
					BEGIN
				

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			@AccountTypeID						, @AccountID									,
																			0									, @NetTotalAfterTax								,
																			0									, @NetTotalAfterTax								,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, @PaymentTermID								,
																			'Credit Transaction'				, 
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
																			@TransCompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT

						IF @AccountTypeID = 'Vendor' 
						BEGIN

							EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																				0							, @NetTotalAfterTax			,
																				0							, @NetTotalAfterTax			,
																				@CurrencyID					, 1							,
																				@ID_Journal_Trans			,							
																				@ReferenceTableName			, @ReferenceTableRecordID	,
																				'Journal Trans'				, @ID_Journal_Trans			, 
																				NULL						,
																				0							, ''						,
																				0							, NULL						,
																				@ReEvaluationDate				,
																				0							, @TransCompanyID			,
																				@UserID						, @LanguageID

						END

					END

				END

				ELSE IF @ReEvaluationTypeID_H = 'Decrease'
				BEGIN
					
					IF @AccountTypeID = 'Employee'
					BEGIN
					
						EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						,
																			@EmpID						, @ReEvaluationDate				,
																			@DescriptionEn				, @DescriptionAr				,
																			NULL						, @DeductionTypeID				,
																			'Manual'					, @NetTotalAfterTax				,
																			@ReEvaluationDate			, 1								,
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
																			@TransCompanyID				, @UserID						,
																			@LanguageID					, @ErrorMessage			OUTPUT 
						
					END

					ELSE IF @AccountTypeID <> 'Employee'
					BEGIN
				

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			@AccountTypeID						, @AccountID									,
																			@NetTotalAfterTax					, 0												,
																			@NetTotalAfterTax					, 0												,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, @PaymentTermID								,
																			'Debit Transaction'					, 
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
																			@TransCompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT

						IF @AccountTypeID = 'Customer' 
						BEGIN

							EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																				@NetTotalAfterTax			, 0							,
																				@NetTotalAfterTax			, 0							,
																				NULL						, 0							,
																				@ID_Journal_Trans			,							
																				@ReferenceTableName			, @ReferenceTableRecordID	,
																				'Journal Trans'				, @ID_Journal_Trans			, 
																				NULL						,
																				0							, ''						,
																				0							, NULL						,
																				@ReEvaluationDate				,
																				0							, @TransCompanyID			,
																				@UserID						, @LanguageID

						END

					END

				END

			END

			ELSE IF @ReEvaluationTypeID_H IS NULL AND @NetTotalAfterTax > 0
			BEGIN

				SELECT	@ID															FAReEvaluationID		,
						ReEvaluationTypeID											ReEvaluationTypeID		,
						CONVERT(DECIMAL(18,6) , SUM(ReEvaluationAmountAfterTax))	NetTotalAfterTax
					INTO #FAReEvaluations_Group
					FROM FAReEvaluationTrans
				WHERE FAReEvaluationID = @FAReEvaluationID	
				GROUP BY ReEvaluationTypeID

				DECLARE FAReEvaluations_Group CURSOR FOR
					SELECT ReEvaluationTypeID , NetTotalAfterTax
						FROM #FAReEvaluations_Group
							WHERE FAReEvaluationID = @ID

				OPEN FAReEvaluations_Group

				FETCH NEXT FROM FAReEvaluations_Group INTO @ReEvaluationTypeID , @NetTotalAfterTax

				WHILE @@FETCH_STATUS = 0
				BEGIN
					
					IF @ReEvaluationTypeID = 'Increase'
					BEGIN
					
						IF @AccountTypeID = 'Employee'
						BEGIN
					
							EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						,
																				@EmpID						, @ReEvaluationDate				,
																				@DescriptionEn				, @DescriptionAr				,
																				@AllowanceTypeID			, NULL							,
																				'Manual'					, @NetTotalAfterTax				,
																				@ReEvaluationDate			, 1								,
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
																				@TransCompanyID				, @UserID						,
																				@LanguageID					, @ErrorMessage			OUTPUT 

						END

						ELSE IF @AccountTypeID <> 'Employee'
						BEGIN
				
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																				@ID_Journal_Trans		OUTPUT		, 0												,
																				@AccountTypeID						, @AccountID									,
																				0									, @NetTotalAfterTax								,
																				0									, @NetTotalAfterTax								,
																				@CurrencyID							, 1												,
																				@PostingProfileID					, @PaymentTermID								,
																				'Credit Transaction'				, 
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
																				@TransCompanyID						, @UserID										,
																				@LanguageID							, @ErrorMessage					OUTPUT

							IF @AccountTypeID = 'Vendor' 
							BEGIN

								EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																					0							, @NetTotalAfterTax			,
																					0							, @NetTotalAfterTax			,
																					@CurrencyID					, 1							,
																					@ID_Journal_Trans			,							
																					@ReferenceTableName			, @ReferenceTableRecordID	,
																					'Journal Trans'				, @ID_Journal_Trans			, 
																					NULL						,
																					0							, ''						,
																					0							, NULL						,
																					@ReEvaluationDate				,
																					0							, @TransCompanyID			,
																					@UserID						, @LanguageID

							END

						END

					END

					ELSE IF @ReEvaluationTypeID = 'Decrease'
					BEGIN
					
						IF @AccountTypeID = 'Employee'
						BEGIN
					
							EXECUTE HrEmpTransactions_CreateVoucherAutomatic	@EmpTransID			OUTPUT	, '****'						,
																				@EmpID						, @ReEvaluationDate				,
																				@DescriptionEn				, @DescriptionAr				,
																				NULL						, @DeductionTypeID				,
																				'Manual'					, @NetTotalAfterTax				,
																				@ReEvaluationDate			, 1								,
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
																				@TransCompanyID				, @UserID						,
																				@LanguageID					, @ErrorMessage			OUTPUT 
						
						END

						ELSE IF @AccountTypeID <> 'Employee'
						BEGIN
				

							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																				@ID_Journal_Trans		OUTPUT		, 0												,
																				@AccountTypeID						, @AccountID									,
																				@NetTotalAfterTax					, 0												,
																				@NetTotalAfterTax					, 0												,
																				@CurrencyID							, 1												,
																				@PostingProfileID					, @PaymentTermID								,
																				'Debit Transaction'					, 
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
																				@TransCompanyID						, @UserID										,
																				@LanguageID							, @ErrorMessage					OUTPUT

							IF @AccountTypeID = 'Customer' 
							BEGIN

								EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																					@NetTotalAfterTax			, 0							,
																					@NetTotalAfterTax			, 0							,
																					NULL						, 0							,
																					@ID_Journal_Trans			,							
																					@ReferenceTableName			, @ReferenceTableRecordID	,
																					'Journal Trans'				, @ID_Journal_Trans			, 
																					NULL						,
																					0							, ''						,
																					0							, NULL						,
																					@ReEvaluationDate				,
																					0							, @TransCompanyID			,
																					@UserID						, @LanguageID

							END

						END

					END

					FETCH NEXT FROM FAReEvaluations_Group INTO @ReEvaluationTypeID , @NetTotalAfterTax

				END

				CLOSE FAReEvaluations_Group
				DEALLOCATE FAReEvaluations_Group

				DROP TABLE #FAReEvaluations_Group

			END

			DELETE Dimensions
				WHERE MainReferenceTableName		= 'FAReEvaluations'
				  AND MainReferenceTableRecordID	= @ID
				  AND ReferenceTableName			= 'FAReEvaluationTrans'
				  AND ReferenceTableRecordID		NOT IN (SELECT T.ID FROM FAReEvaluationTrans T WHERE T.FAReEvaluationID = @ID)

			SET @ReferenceTableName	= 'FAReEvaluationTrans'

			DECLARE FAReEvaluationTrans CURSOR FOR
				SELECT  FADST.ID						, FADST.ReEvaluationTypeID		,
						FADST.FAGroupID					, FADST.FAID					, FADST.FAStatusID		, 
						FADST.AcquisitionAmount			, FADST.AccumulatedAdditions	,
						FADST.DepreciationLastDate		, FADST.AccumulatedDepreciation	, 
						FADST.AccumulatedDepreciationForAcquisition						, 
						FADST.AccumulatedDepreciationForAdditions						,
						FADST.NetBookAmount				, FADST.ReEvaluationAmount		, 
						FAT.Code						, FAT.FACompanyID				,
						FAT.FAStatusID					, FAT.DepreciationLastDate		,
						ISNULL(FAT.AcquisitionAmount		, 0)						,
						ISNULL(FAT.AccumulatedAdditions		, 0)						,
						ISNULL(FAT.AccumulatedDepreciation	, 0)						,
						FAT.AccumulatedDepreciationForAcquisition						,
						FAT.AccumulatedDepreciationForAdditions							,
						FAT.NetBookAmount
					FROM FAReEvaluationTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
				WHERE FAReEvaluationID = @FAReEvaluationID
		
			OPEN FAReEvaluationTrans
				
			FETCH NEXT FROM FAReEvaluationTrans INTO	@FAReEvaluationTransID	, @ReEvaluationTypeID			,
														@FAGroupID				, @FAID							, @FAStatusID_C		, 
														@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
														@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
														@AccumulatedDepreciationForAcquisition_C				, 
														@AccumulatedDepreciationForAdditions_C					,
														@NetBook_C				, @ReEvaluationAmount			,
														@FACode					, @FACompanyID					,
														@FAStatusID				, @DepreciationLastDate			,
														@AcquisitionAmount										,
														@AccumulatedAdditions									,
														@AccumulatedDepreciation								,
														@AccumulatedDepreciationForAcquisition					,
														@AccumulatedDepreciationForAdditions					,
														@NetBookAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableRecordID = @FAReEvaluationTransID
				
				IF @FAStatusID_C								<> @FAStatusID
					OR @DepreciationLastDate_C					<> @DepreciationLastDate
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedAdditions_C					<> @AccumulatedAdditions
					OR @AccumulatedDepreciation_C				<> @AccumulatedDepreciation
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedDepreciationForAcquisition_C	<> @AccumulatedDepreciationForAcquisition
					OR @AccumulatedDepreciationForAdditions_C	<> @AccumulatedDepreciationForAdditions
					OR @NetBook_C								<> @NetBookAmount
				BEGIN
					
					SET @ErrorMessage = 'There Is A Difference Between Saved Records And Current Records For : ' + @FACode
					
					IF @LanguageID = 2
						SET @ErrorMessage =' يوجد اختلاف بين السجلات المحفوظة والسجلات الحالية للكود : ' + @FACode
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @FAStatusID <> 'Acquired' AND @FAStatusID <> 'Depreciated'
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage ='Status For :' + @FACode + ' Is : ' + @FAStatusID + ' , Status Must Be Acquired or Depreciated'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =' الحالة للكود :' + @FACode + ' هى  : ' + @FAStatusID + ' , والحالة لابد ان تكون اكتسب او مستهلكة'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- START
				BEGIN
					
					IF @ReEvaluationAmount > 0 AND @ReEvaluationTypeID = 'Increase'
					BEGIN
						
						SET @PostingProfileID = 9

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			'FA'								, @FAID											,
																			@ReEvaluationAmount					, 0												,
																			@ReEvaluationAmount					, 0												,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, NULL											,
																			''									, 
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
																			@FACompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT
					
					END

					ELSE IF @ReEvaluationAmount > 0 AND @ReEvaluationTypeID = 'Decrease'
					BEGIN
						
						SET @PostingProfileID = 10

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			'FA'								, @FAID											,
																			0									, @ReEvaluationAmount							,
																			0									, @ReEvaluationAmount							,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, NULL											,
																			''									, 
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
																			@FACompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT
					
					END
									
				END
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- END

				FETCH NEXT FROM FAReEvaluationTrans INTO	@FAReEvaluationTransID	, @ReEvaluationTypeID			,
															@FAGroupID				, @FAID							, @FAStatusID_C		, 
															@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
															@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
															@AccumulatedDepreciationForAcquisition_C				, 
															@AccumulatedDepreciationForAdditions_C					,
															@NetBook_C				, @ReEvaluationAmount			,
															@FACode					, @FACompanyID					,
															@FAStatusID				, @DepreciationLastDate			,
															@AcquisitionAmount										,
															@AccumulatedAdditions									,
															@AccumulatedDepreciation								,
															@AccumulatedDepreciationForAcquisition					,
															@AccumulatedDepreciationForAdditions					,
															@NetBookAmount

			END

			CLOSE FAReEvaluationTrans
			DEALLOCATE FAReEvaluationTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END
		
		-- ### ### ### POST ### ### ###
		BEGIN
			
			EXECUTE LedgerTaxTransactions_PostAutomatic	'FAReEvaluations'	, @ID		,  @ID_Journal	,
														@VoucherID			, 'Created'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID

			EXECUTE AccountJournal_Validate NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID
			
			UPDATE FAReEvaluations
				SET LedgerVoucherID = @VoucherID
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_Fetch
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAReEvaluations_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FAReEvaluationID						INT					DECLARE @ReEvaluationTypeID						VARCHAR(50)
	DECLARE	@ReEvaluationstatusID					VARCHAR(50)			DECLARE @ReEvaluationDate_H						DATE

	DECLARE @DescriptionEn							VARCHAR(250)		DECLARE @DescriptionAr							VARCHAR(250)

	DECLARE @FAClassifications						VARCHAR(250)		DECLARE @FAGroups								VARCHAR(250)
	DECLARE @FACategories							VARCHAR(250)		DECLARE @FAs									VARCHAR(250)
	DECLARE	@Companies								VARCHAR(250)
	DECLARE @Organizations							VARCHAR(250)		DECLARE @Locations								VARCHAR(250)
	DECLARE @Projects								VARCHAR(250)		DECLARE @Employees								VARCHAR(250)
	DECLARE @Sites									VARCHAR(250)		DECLARE @Stores									VARCHAR(250)

	DECLARE	@MainCurrencyID							VARCHAR(4)

	DECLARE	@FAPostingProfileID						INT					DECLARE	@TransCompanyID							INT

	DECLARE @ValidateCheck_T						BIT					DECLARE @ValidateNote_T							VARCHAR(MAX)
	DECLARE @ValidateCheck							BIT					DECLARE @ValidateNote							VARCHAR(MAX)

	DECLARE	@TransCount								INT					DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@FAReEvaluationID		= ID					, @ReEvaluationTypeID		= ReEvaluationTypeID				,
			@ReEvaluationstatusID	= ReEvaluationstatusID	, @ReEvaluationDate_H		= CONVERT(DATE , ReEvaluationDate)	,
			@DescriptionEn			= DescriptionEn			, @DescriptionAr			= DescriptionAr						, 
			@Companies				= Companies				,
			@FAClassifications		= FAClassifications		, @FAGroups					= FAGroups							,
			@FACategories			= FACategories			, @FAs						= FAs								,
			@Organizations			= Organizations			, @Locations				= Locations							, 
			@Projects				= Projects				, @Employees				= Employees							,
			@Sites					= Sites					, @Stores					= Stores
		FROM FAReEvaluations
	WHERE ID = @ID
	
	SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
	IF @ReEvaluationstatusID = 'Created'
	BEGIN
		
		DELETE FAReEvaluationTrans 
			WHERE FAReEvaluationID = @FAReEvaluationID
		
		--1### @Companies
		SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
			FROM Sys_CompanyInfo
		WHERE ISNULL(@Companies , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@Companies , CONVERT(VARCHAR(10) , ID))	= 1
	
		IF ISNULL(@Companies , '') = ''
			SET @Companies = NULL
		
		--2### @FAClassifications
		SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
			FROM FAClassifications
		WHERE ISNULL(@FAClassifications , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1
		
		IF ISNULL(@FAClassifications , '') = ''
			SET @FAClassifications = NULL
		
		--3### @FAGroups
		SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
			FROM FAGroups
		WHERE ISNULL(@FAGroups , '')												<>''
			AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
		
		IF ISNULL(@FAGroups , '') = ''
			SET @FAGroups = NULL
		
		--4### @FACategories
		SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
			FROM FACategories
		WHERE ISNULL(@FACategories , '')												<>''
			AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1
		
		IF ISNULL(@FACategories , '') = ''
			SET @FACategories = NULL
		
		--5### @FAs
		SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
			FROM FATable
		WHERE ISNULL(@FAs , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1
		
		IF ISNULL(@FAs , '') = ''
			SET @FAs = NULL
		
		--7### @Organizations
		SELECT @ID AS ID , ID AS OrgID , DescriptionEn , DescriptionAr INTO #Organizations
			FROM HrOrganizations
		WHERE ISNULL(@Organizations , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@Organizations , CONVERT(VARCHAR(10) , ID))	= 1
	
		IF ISNULL(@Organizations , '') = ''
			SET @Organizations = NULL

		--8### @Location
		SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
			FROM FALocations
		WHERE ISNULL(@Locations , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1
	
		IF ISNULL(@Locations , '') = ''
			SET @Locations = NULL
		
		--9### @Projects
		SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
			FROM ProjectTable
		WHERE ISNULL(@Projects , '')												<>''
			AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1
	
		IF ISNULL(@Projects , '') = ''
			SET @Projects = NULL

		--10### @Employees
		SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #Employees
			FROM HrEmpTable
		WHERE ISNULL(@Employees , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@Employees , CONVERT(VARCHAR(10) , ID))	= 1
	
		IF ISNULL(@Employees , '') = ''
			SET @Employees = NULL

		--11### @Sites
		SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
			FROM InvSites
		WHERE ISNULL(@Sites , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1
	
		IF ISNULL(@Sites , '') = ''
			SET @Sites = NULL
		
		--12### @Stores
		SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
			FROM InvStores
		WHERE ISNULL(@Stores , '')													<>''
			AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1
	
		IF ISNULL(@Stores , '') = ''
			SET @Stores = NULL
		
		INSERT INTO FAReEvaluationTrans
			(	CompanyID				, FAReEvaluationID		, ReEvaluationTypeID					,
				FAClassificationID		, FAGroupID				, FACategoryID							,
				FAID					, FACode				, DescriptionEn							, DescriptionAr				, FAStatusID					,
				DepreciationLastDate	, AcquisitionAmount		, AccumulatedAdditions					, AccumulatedDepreciation	,
				AccumulatedDepreciationForAcquisition			, AccumulatedDepreciationForAdditions	,
				NetBookAmount			, ReEvaluationAmount	, NetBookAfterReEvaluation				,
				TaxGroupID				, InclusiveTax			, ManualTaxCalculation					, TaxAmount					, ReEvaluationAmountAfterTax	, 
				ValidateCheck			, ValidateNote			, Note
			)
		SELECT	FA.FACompanyID			, @FAReEvaluationID		, @ReEvaluationTypeID					,
				FA.FAClassificationID	, FA.FAGroupID			, FA.FACategoryID						,
				FA.ID					, FA.Code				, DescriptionEn							, DescriptionAr				, FAStatusID					,
				DepreciationLastDate	, AcquisitionAmount		, AccumulatedAdditions					, AccumulatedDepreciation	,
				AccumulatedDepreciationForAcquisition			, AccumulatedDepreciationForAdditions	,
				NetBookAmount			, 0						, 0										,
				NULL					, 0						, 0										, 0							, 0								,
				1						, ''					, Note
			FROM FATable FA
				WHERE (@FAClassifications					IS NULL
						OR FA.FAClassificationID			IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications WHERE ID = @ID))
				  AND (@FAGroups							IS NULL 
						OR FA.FAGroupID						IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
				  AND (@FACategories						IS NULL
						OR FA.FACategoryID					IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
				  AND (@FAs									IS NULL 
						OR FA.ID							IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
				  AND (@Sites								IS NULL
						OR FA.SiteID						IN (SELECT #Sites.SiteID							FROM #Sites				WHERE ID = @ID))
				  AND ( @Stores								IS NULL
						OR FA.StoreID						IN (SELECT #Stores.StoreID							FROM #Stores			WHERE ID = @ID))
				  AND ( @Organizations						IS NULL
						OR FA.OrgID							IN (SELECT #Organizations.OrgID						FROM #Organizations		WHERE ID = @ID))
				  AND ( @Locations							IS NULL
						OR FA.FALocationID					IN (SELECT #Locations.LocationID					FROM #Locations			WHERE ID = @ID))
				  AND ( @Projects							IS NULL
						OR FA.ProjectID						IN (SELECT #Projects.ProjectID						FROM #Projects			WHERE ID = @ID))
				  AND ( @Employees								IS NULL
						OR FA.EmpID							IN (SELECT #Employees.EmpID							FROM #Employees			WHERE ID = @ID))
				  AND FA.FAStatusID							IN('Acquired' ,'Depreciated')
				  AND FA.FACompanyID						= @CompanyID
				ORDER BY FA.FAGroupID , FA.ID

		DROP TABLE #Companies
		DROP TABLE #FAClassifications
		DROP TABLE #FAGroups
		DROP TABLE #FACategories
		DROP TABLE #FAs
		DROP TABLE #Organizations
		DROP TABLE #Locations
		DROP TABLE #Projects
		DROP TABLE #Employees
		DROP TABLE #Sites
		DROP TABLE #Stores

		UPDATE FAReEvaluations
			SET ReEvaluationStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be created '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة منشأة '

		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_FinalApprove

CREATE PROCEDURE [dbo].[FAReEvaluations_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FAReEvaluationID							INT					DECLARE @Code										VARCHAR(50)
	DECLARE	@ReEvaluationDate							DATE				DECLARE @ReEvaluationStatusID						VARCHAR(50)	
	DECLARE @ReEvaluationTypeID_H						VARCHAR(50)

	DECLARE @DescriptionEn								VARCHAR(250)		DECLARE @DescriptionAr								VARCHAR(250)
	DECLARE	@AccountID									INT					DECLARE	@AccountCode								VARCHAR(50)
	DECLARE	@AccountTypeID								VARCHAR(50)			
	
	DECLARE	@CustPostingProfileID						INT					DECLARE	@VendPostingProfileID						INT
	DECLARE	@PaymentTermID								INT
		
	DECLARE	@DeductionTypeID							INT					DECLARE	@PostingProfileID							INT			
	DECLARE @AllowanceTypeID							INT

	DECLARE @EmpID										INT					DECLARE @OrgID										INT
	DECLARE @PositionID									INT

	DECLARE	@TransCompanyID								INT					DECLARE	@EmpTransID									INT

	DECLARE @JournalNameID								INT
	DECLARE @VoucherDate								DATE				DECLARE @VoucherID									VARCHAR(50)
	DECLARE	@MainCurrencyID								VARCHAR(4)			DECLARE @CurrencyID									VARCHAR(4)
	
	DECLARE @ReferenceTableName							VARCHAR(250)		DECLARE @ReferenceTableRecordID						INT
	DECLARE @ReferenceDocument							VARCHAR(50)			DECLARE @ReferenceDate								DATE
	DECLARE @CreatedUser								INT					DECLARE @CreatedDate								DATE
	DECLARE @ID_Journal									INT					DECLARE @ID_Journal_Trans							INT
		
	DECLARE	@FAReEvaluationTransID						INT					DECLARE @ReEvaluationTypeID							VARCHAR(50)
	DECLARE @FAID										INT					DECLARE	@FACode										VARCHAR(50)
	DECLARE @FAGroupID									INT					DECLARE	@FACompanyID								INT
	DECLARE @FAStatusID									VARCHAR(50)			DECLARE @FAStatusID_C								VARCHAR(50)

	DECLARE	@AcquisitionAmount							DECIMAL(18,6)		DECLARE	@AcquisitionAmount_C						DECIMAL(18,6)
	DECLARE	@AccumulatedAdditions						DECIMAL(18,6)		DECLARE	@AccumulatedAdditions_C						DECIMAL(18,6)
	DECLARE @DepreciationLastDate						DATE				DECLARE @DepreciationLastDate_C						DATE
	DECLARE	@AccumulatedDepreciation					DECIMAL(18,6)		DECLARE	@AccumulatedDepreciation_C					DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAcquisition		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAcquisition_C	DECIMAL(18,6)
	DECLARE	@AccumulatedDepreciationForAdditions		DECIMAL(18,6)		DECLARE	@AccumulatedDepreciationForAdditions_C		DECIMAL(18,6)
	DECLARE	@NetBookAmount								DECIMAL(18,6)		DECLARE	@NetBook_C									DECIMAL(18,6)

	DECLARE	@ReEvaluationAmount							DECIMAL(18,6)		DECLARE @NetTotalAfterTax							DECIMAL(18,6)
	DECLARE @NetBookAfterReEvaluation					DECIMAL(18,6)

	DECLARE @LedgerAccountID_OUT						INT					DECLARE @OffsetLedgerAccountID_OUT					INT
		
	DECLARE @Note										VARCHAR(250)	
	
	DECLARE @FADepreciationID							INT					DECLARE	@MinimumValue								DECIMAL(18,6)
	DECLARE @AutomaticDepreciation						BIT					DECLARE @DepreciationDate							DATE

	DECLARE	@TransCount									INT					DECLARE @ErrorMessage								VARCHAR(250)
	
	SELECT	@FAReEvaluationID			= ID						, @Code						= Code						,
			@ReEvaluationTypeID_H		= ReEvaluationTypeID		,
			@DescriptionAr				= DescriptionAr				, @DescriptionEn			= DescriptionEn				,
			@ReEvaluationDate			= ReEvaluationDate			, @AccountID				= AccountID					,
			@AccountTypeID				= AccountTypeID				, @NetTotalAfterTax			= NetTotalAfterTax			,
			@ReEvaluationStatusID		= ReEvaluationStatusID		, @CustPostingProfileID		= CustPostingProfileID		,
			@CustPostingProfileID		= CustPostingProfileID		, @VendPostingProfileID		= VendPostingProfileID		,
			@PaymentTermID				= PaymentTermID				, @DeductionTypeID			= DeductionTypeID			,
			@AllowanceTypeID			= AllowanceTypeID			, @VoucherID				= LedgerVoucherID
		FROM FAReEvaluations
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FAReEvaluations'
	
	SET	@ReferenceTableRecordID = @ID 
	SET @TransCompanyID			= @CompanyID

	IF @ReEvaluationStatusID = 'Requested'
	BEGIN
		
		DELETE FAReEvaluationTrans
			WHERE FAReEvaluationID				= @ID
			  AND ISNULL(ReEvaluationAmount, 0)	= 0

		-- ###### Validate Transaction #######

		SET @TransCount = 0

		SELECT	@TransCount = COUNT(ID)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID		= @FAReEvaluationID
		  AND ReEvaluationTypeID	IS NULL

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are ReEvaluation Type is not defined in Transaction '  

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد في الحركات نوع اعادة التقييم غير معرفة  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID	= @FAReEvaluationID
		  AND ValidateCheck		= 0
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'Some records were not Validate Please check  the Validate Note in Transaction  '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم التحقق من صحة بعض السجلات يرجى التحقق من (ملاحظة التحقق) في الحركات' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		
		END
		-- ###### Validate Transaction #######

		SELECT	@JournalNameID			= FADisposalsSaleJN					,
				@MinimumValue			= MinimumValue						,
				@AutomaticDepreciation	= ISNULL(AutomaticDepreciation, 0)
			FROM FAParameter
		WHERE ID = 1

		IF @AutomaticDepreciation = 1
		BEGIN

			SET @FADepreciationID = NULL
			SET @DepreciationDate = DATEADD(DAY , -1 , CONVERT(DATE , @ReEvaluationDate))

			DECLARE FAReEvaluationTrans CURSOR FOR
				SELECT  FADST.ID , FADST.FAID , FADST.DescriptionEn , FADST.DescriptionAr
					FROM FAReEvaluationTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
						WHERE FAReEvaluationID				= @FAReEvaluationID
						  AND CONVERT(DATE,@ReEvaluationDate)	> ISNULL((DATEADD(DAY , 1 , CONVERT(DATE, FAT.DepreciationLastDate))), CONVERT(DATE, FAT.AtServiceDate))
						  AND @MinimumValue					< FAT.NetBookAmount
						  AND FAT.StopDepreciationFlag		= 0

			OPEN FAReEvaluationTrans

			FETCH NEXT FROM FAReEvaluationTrans INTO @FAReEvaluationTransID , @FAID , @DescriptionEn , @DescriptionAr

			WHILE @@FETCH_STATUS = 0
			BEGIN

				EXECUTE FADepreciations_CreateAutomatic	@FADepreciationID	OUTPUT	,
														@FAID						, @DepreciationDate			,
														@DescriptionEn				, @DescriptionAr			,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														'FAReEvaluations'			, @ID						,
														'FAReEvaluationTrans'		, @FAReEvaluationTransID	,
														@CompanyID					, @UserID					,
														@LanguageID					, @ErrorMessage		OUTPUT

				FETCH NEXT FROM FAReEvaluationTrans INTO @FAReEvaluationTransID , @FAID , @DescriptionEn , @DescriptionAr

			END

			CLOSE FAReEvaluationTrans
			DEALLOCATE FAReEvaluationTrans

			IF @FADepreciationID IS NOT NULL
			BEGIN

				EXECUTE FADepreciations_Calculate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FirstApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_Validate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FinalApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID

				UPDATE FADST
					SET FADST.FAStatusID							= FA.FAStatusID									,
						FADST.DepreciationLastDate					= FA.DepreciationLastDate						,
						FADST.FAGroupID 							= FA.FAGroupID 									,
						FADST.AcquisitionAmount 					= FA.AcquisitionAmount 							,
						FADST.AccumulatedAdditions 					= FA.AccumulatedAdditions						,
						FADST.AccumulatedDepreciation  				= FA.AccumulatedDepreciation 					,
						FADST.AccumulatedDepreciationForAcquisition	= FA.AccumulatedDepreciationForAcquisition 		,
						FADST.AccumulatedDepreciationForAdditions  	= FA.AccumulatedDepreciationForAdditions 		,
						FADST.NetBookAmount  						= FA.NetBookAmount
					FROM FAReEvaluationTrans FADST 
							INNER JOIN FATable FA ON FADST.FAID = FA.ID
				WHERE FADST.FAReEvaluationID = @ID

				UPDATE FADST
					SET NetBookAfterReEvaluation = ISNULL(NetBookAmount, 0) + ISNULL(ReEvaluationAmount, 0)
					FROM FAReEvaluationTrans FADST 
				WHERE FAReEvaluationID		= @ID
				  AND ReEvaluationTypeID	= 'Increase'

				UPDATE FADST
					SET NetBookAfterReEvaluation = ISNULL(NetBookAmount, 0) - ISNULL(ReEvaluationAmount, 0)
					FROM FAReEvaluationTrans FADST 
				WHERE FAReEvaluationID		= @ID
				  AND ReEvaluationTypeID	= 'Decrease'

				EXECUTE FAReEvaluations_Validate NULL , @ID , @CompanyID , @UserID , @LanguageID
			
			END

		END

		-- ### ### ### CREATE JOURNAL ### ### ### -- BEGIN
		BEGIN

			SET	@VoucherDate		= @ReEvaluationDate

			SET @MainCurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
			SET @CurrencyID			= @MainCurrencyID

			SET	@Note				= ''

			SET @ReferenceDocument	= NULL
			SET @ReferenceDate		= NULL

			SET @CreatedUser		= @UserID
			SET @CreatedDate		= GETDATE()

			SELECT @ID_Journal = ID
				FROM AccountJournals
			WHERE VoucherID = @VoucherID

			IF @ID_Journal IS NULL
			BEGIN

				SELECT	@JournalNameID = FAReEvaluationJN
					FROM FAParameter
				WHERE ID = 1

				SELECT @AccountCode = Code
					FROM Accounts_All
				WHERE AccountTypeID = @AccountTypeID
					AND ID			= @AccountID

				SET @VoucherID = @Code

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				,
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			,
														@DescriptionAr		, @DescriptionEn			,
														@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate		,
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, 
														@CreatedDate		, @CompanyID				, @UserID				,
														@LanguageID			, @Note						, @ErrorMessage OUTPUT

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

		END
		-- ### ### ### CREATE JOURNAL ### ### ### --END

		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --START
		BEGIN

			SET @PostingProfileID	= NULL

			IF @AccountTypeID = 'Customer' 
			BEGIN

				IF @CustPostingProfileID IS NULL
				BEGIN

					SET @ErrorMessage = 'Customer Posting Profile Is Empty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل العميل فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				IF @PaymentTermID IS NULL
				BEGIN

					SET @ErrorMessage = 'Payment Term Is Empty'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'شرط الدفع فارغ'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @PostingProfileID		= @CustPostingProfileID

				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Vendor'
			BEGIN
				
				IF @VendPostingProfileID IS NULL
				BEGIN
					
					SET @ErrorMessage = 'Vendor Posting Profile Is Empty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'ملف ترحيل المورد فارغ'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @PaymentTermID IS NULL
				BEGIN

					SET @ErrorMessage = 'Payment Term Is Empty'
				
					IF @LanguageID = 2
						SET @ErrorMessage = 'شرط الدفع فارغ'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @PostingProfileID		= @VendPostingProfileID

				SET @CustPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				SELECT  @EmpID			= ID			,
						@TransCompanyID	= EmpCompanyID	,
						@OrgID			= OrgID			,
						@PositionID		= PositionID
					FROM HrEmpTable
				WHERE ID = @AccountID

				IF @ReEvaluationTypeID_H IS NOT NULL
				BEGIN

					IF @DeductionTypeID IS NULL AND @ReEvaluationTypeID_H = 'Decrease'
					BEGIN
				
						SET @ErrorMessage = 'Deduction type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع غير معرف'
					
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @AllowanceTypeID IS NULL AND @ReEvaluationTypeID_H = 'Increase'
					BEGIN

						SET @ErrorMessage = 'Allowance type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع البدل غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

				ELSE IF @ReEvaluationTypeID_H IS NOT NULL
				BEGIN
				
					SET @TransCount = 0

					SELECT	@TransCount = COUNT(ID)
						FROM FAReEvaluationTrans
					WHERE FAReEvaluationID		= @FAReEvaluationID
					  AND ReEvaluationTypeID	= 'Decrease'

					IF @DeductionTypeID IS NULL AND ISNULL(@TransCount, 0) > 0
					BEGIN
				
						SET @ErrorMessage = 'Deduction type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الاقتطاع غير معرف'
					
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @TransCount = 0

					SELECT	@TransCount = COUNT(ID)
						FROM FAReEvaluationTrans
					WHERE FAReEvaluationID		= @FAReEvaluationID
					  AND ReEvaluationTypeID	= 'Increase'

					IF @AllowanceTypeID IS NULL AND ISNULL(@TransCount, 0) > 0
					BEGIN

						SET @ErrorMessage = 'Allowance type is not defined'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع البدل غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

				SET @PostingProfileID		= NULL
				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL

			END
			ELSE
			BEGIN
				
				SET @PostingProfileID		= NULL
				SET @CustPostingProfileID	= NULL
				SET @VendPostingProfileID	= NULL
				SET @DeductionTypeID		= NULL
				SET @AllowanceTypeID		= NULL

			END
			
			IF @ReEvaluationTypeID_H IS NOT NULL AND @NetTotalAfterTax > 0
			BEGIN
				
				IF @ReEvaluationTypeID_H = 'Increase'
				BEGIN
					
					IF @AccountTypeID = 'Employee'
					BEGIN
					
						EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'						,
																	@EmpID						, @ReEvaluationDate				,
																	@DescriptionEn				, @DescriptionAr				,
																	@AllowanceTypeID			, NULL							,
																	'Manual'					, @NetTotalAfterTax				,
																	@ReEvaluationDate			, 1								,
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
																	@TransCompanyID				, @UserID						,
																	@LanguageID					, @ErrorMessage			OUTPUT 

					END

					ELSE IF @AccountTypeID <> 'Employee'
					BEGIN
				

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			@AccountTypeID						, @AccountID									,
																			0									, @NetTotalAfterTax								,
																			0									, @NetTotalAfterTax								,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, @PaymentTermID								,
																			'Credit Transaction'				, 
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
																			@TransCompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT

						IF @AccountTypeID = 'Vendor' 
						BEGIN

							EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																				0							, @NetTotalAfterTax			,
																				0							, @NetTotalAfterTax			,
																				@CurrencyID					, 1							,
																				@ID_Journal_Trans			,							
																				@ReferenceTableName			, @ReferenceTableRecordID	,
																				'Journal Trans'				, @ID_Journal_Trans			, 
																				NULL						,
																				0							, ''						,
																				0							, NULL						,
																				@ReEvaluationDate				,
																				0							, @TransCompanyID			,
																				@UserID						, @LanguageID

						END

					END

				END

				ELSE IF @ReEvaluationTypeID_H = 'Decrease'
				BEGIN
					
					IF @AccountTypeID = 'Employee'
					BEGIN
					
						EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'						,
																	@EmpID						, @ReEvaluationDate				,
																	@DescriptionEn				, @DescriptionAr				,
																	NULL						, @DeductionTypeID				,
																	'Manual'					, @NetTotalAfterTax				,
																	@ReEvaluationDate			, 1								,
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
																	@TransCompanyID				, @UserID						,
																	@LanguageID					, @ErrorMessage			OUTPUT 
						
					END

					ELSE IF @AccountTypeID <> 'Employee'
					BEGIN
				

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			@AccountTypeID						, @AccountID									,
																			@NetTotalAfterTax					, 0												,
																			@NetTotalAfterTax					, 0												,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, @PaymentTermID								,
																			'Debit Transaction'					, 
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
																			@TransCompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT

						IF @AccountTypeID = 'Customer' 
						BEGIN

							EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																				@NetTotalAfterTax			, 0							,
																				@NetTotalAfterTax			, 0							,
																				NULL						, 0							,
																				@ID_Journal_Trans			,							
																				@ReferenceTableName			, @ReferenceTableRecordID	,
																				'Journal Trans'				, @ID_Journal_Trans			, 
																				NULL						,
																				0							, ''						,
																				0							, NULL						,
																				@ReEvaluationDate				,
																				0							, @TransCompanyID			,
																				@UserID						, @LanguageID

						END

					END

				END

			END

			ELSE IF @ReEvaluationTypeID_H IS NULL AND @NetTotalAfterTax > 0
			BEGIN

				SELECT	@ID															FAReEvaluationID		,
						ReEvaluationTypeID											ReEvaluationTypeID		,
						CONVERT(DECIMAL(18,6) , SUM(ReEvaluationAmountAfterTax))	NetTotalAfterTax
					INTO #FAReEvaluations_Group
					FROM FAReEvaluationTrans
				WHERE FAReEvaluationID = @FAReEvaluationID	
				GROUP BY ReEvaluationTypeID

				DECLARE FAReEvaluations_Group CURSOR FOR
					SELECT ReEvaluationTypeID , NetTotalAfterTax
						FROM #FAReEvaluations_Group
							WHERE FAReEvaluationID = @ID

				OPEN FAReEvaluations_Group

				FETCH NEXT FROM FAReEvaluations_Group INTO @ReEvaluationTypeID , @NetTotalAfterTax

				WHILE @@FETCH_STATUS = 0
				BEGIN
					
					IF @ReEvaluationTypeID = 'Increase'
					BEGIN
					
						IF @AccountTypeID = 'Employee'
						BEGIN
					
							EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'						,
																		@EmpID						, @ReEvaluationDate				,
																		@DescriptionEn				, @DescriptionAr				,
																		@AllowanceTypeID			, NULL							,
																		'Manual'					, @NetTotalAfterTax				,
																		@ReEvaluationDate			, 1								,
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
																		@TransCompanyID				, @UserID						,
																		@LanguageID					, @ErrorMessage			OUTPUT 

						END

						ELSE IF @AccountTypeID <> 'Employee'
						BEGIN
				
							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																				@ID_Journal_Trans		OUTPUT		, 0												,
																				@AccountTypeID						, @AccountID									,
																				0									, @NetTotalAfterTax								,
																				0									, @NetTotalAfterTax								,
																				@CurrencyID							, 1												,
																				@PostingProfileID					, @PaymentTermID								,
																				'Credit Transaction'				, 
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
																				@TransCompanyID						, @UserID										,
																				@LanguageID							, @ErrorMessage					OUTPUT

							IF @AccountTypeID = 'Vendor' 
							BEGIN

								EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																					0							, @NetTotalAfterTax			,
																					0							, @NetTotalAfterTax			,
																					@CurrencyID					, 1							,
																					@ID_Journal_Trans			,							
																					@ReferenceTableName			, @ReferenceTableRecordID	,
																					'Journal Trans'				, @ID_Journal_Trans			, 
																					NULL						,
																					0							, ''						,
																					0							, NULL						,
																					@ReEvaluationDate				,
																					0							, @TransCompanyID			,
																					@UserID						, @LanguageID

							END

						END

					END

					ELSE IF @ReEvaluationTypeID = 'Decrease'
					BEGIN
					
						IF @AccountTypeID = 'Employee'
						BEGIN
					
							EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID			OUTPUT	, '****'						,
																		@EmpID						, @ReEvaluationDate				,
																		@DescriptionEn				, @DescriptionAr				,
																		NULL						, @DeductionTypeID				,
																		'Manual'					, @NetTotalAfterTax				,
																		@ReEvaluationDate			, 1								,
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
																		@TransCompanyID				, @UserID						,
																		@LanguageID					, @ErrorMessage			OUTPUT 
						
						END

						ELSE IF @AccountTypeID <> 'Employee'
						BEGIN
				

							EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																				@ID_Journal_Trans		OUTPUT		, 0												,
																				@AccountTypeID						, @AccountID									,
																				@NetTotalAfterTax					, 0												,
																				@NetTotalAfterTax					, 0												,
																				@CurrencyID							, 1												,
																				@PostingProfileID					, @PaymentTermID								,
																				'Debit Transaction'					, 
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
																				@TransCompanyID						, @UserID										,
																				@LanguageID							, @ErrorMessage					OUTPUT

							IF @AccountTypeID = 'Customer' 
							BEGIN

								EXECUTE AccountJournalTransDetails_CreateAutomatic	0							, @ID_Journal				,	
																					@NetTotalAfterTax			, 0							,
																					@NetTotalAfterTax			, 0							,
																					NULL						, 0							,
																					@ID_Journal_Trans			,							
																					@ReferenceTableName			, @ReferenceTableRecordID	,
																					'Journal Trans'				, @ID_Journal_Trans			, 
																					NULL						,
																					0							, ''						,
																					0							, NULL						,
																					@ReEvaluationDate				,
																					0							, @TransCompanyID			,
																					@UserID						, @LanguageID

							END

						END

					END

					FETCH NEXT FROM FAReEvaluations_Group INTO @ReEvaluationTypeID , @NetTotalAfterTax

				END

				CLOSE FAReEvaluations_Group
				DEALLOCATE FAReEvaluations_Group

				DROP TABLE #FAReEvaluations_Group

			END

			DELETE Dimensions
				WHERE MainReferenceTableName		= 'FAReEvaluations'
				  AND MainReferenceTableRecordID	= @ID
				  AND ReferenceTableName			= 'FAReEvaluationTrans'
				  AND ReferenceTableRecordID		NOT IN (SELECT T.ID FROM FAReEvaluationTrans T WHERE T.FAReEvaluationID = @ID)

			SET @ReferenceTableName	= 'FAReEvaluationTrans'

			DECLARE FAReEvaluationTrans CURSOR FOR
				SELECT  FADST.ID						, FADST.ReEvaluationTypeID			,
						FADST.FAGroupID					, FADST.FAID						, FADST.FAStatusID		, 
						FADST.AcquisitionAmount			, FADST.AccumulatedAdditions		,
						FADST.DepreciationLastDate		, FADST.AccumulatedDepreciation		, 
						FADST.AccumulatedDepreciationForAcquisition							, 
						FADST.AccumulatedDepreciationForAdditions							,
						FADST.NetBookAmount				, FADST.ReEvaluationAmount			, 
						FAT.Code						, FAT.FACompanyID					,
						FAT.FAStatusID					, FAT.DepreciationLastDate			,
						ISNULL(FAT.AcquisitionAmount		, 0)							,
						ISNULL(FAT.AccumulatedAdditions		, 0)							,
						ISNULL(FAT.AccumulatedDepreciation	, 0)							,
						FAT.AccumulatedDepreciationForAcquisition							,
						FAT.AccumulatedDepreciationForAdditions								,
						FAT.NetBookAmount				, FADST.NetBookAfterReEvaluation
					FROM FAReEvaluationTrans FADST
							INNER JOIN  FATable FAT ON FAT.ID = FADST.FAID
				WHERE FAReEvaluationID = @FAReEvaluationID
		
			OPEN FAReEvaluationTrans
				
			FETCH NEXT FROM FAReEvaluationTrans INTO	@FAReEvaluationTransID	, @ReEvaluationTypeID			,
														@FAGroupID				, @FAID							, @FAStatusID_C		, 
														@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
														@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
														@AccumulatedDepreciationForAcquisition_C				, 
														@AccumulatedDepreciationForAdditions_C					,
														@NetBook_C				, @ReEvaluationAmount			,
														@FACode					, @FACompanyID					,
														@FAStatusID				, @DepreciationLastDate			,
														@AcquisitionAmount										,
														@AccumulatedAdditions									,
														@AccumulatedDepreciation								,
														@AccumulatedDepreciationForAcquisition					,
														@AccumulatedDepreciationForAdditions					,
														@NetBookAmount			, @NetBookAfterReEvaluation

			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @ReferenceTableRecordID = @FAReEvaluationTransID
				
				IF @FAStatusID_C								<> @FAStatusID
					OR @DepreciationLastDate_C					<> @DepreciationLastDate
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedAdditions_C					<> @AccumulatedAdditions
					OR @AccumulatedDepreciation_C				<> @AccumulatedDepreciation
					OR @AcquisitionAmount_C						<> @AcquisitionAmount
					OR @AccumulatedDepreciationForAcquisition_C	<> @AccumulatedDepreciationForAcquisition
					OR @AccumulatedDepreciationForAdditions_C	<> @AccumulatedDepreciationForAdditions
					OR @NetBook_C								<> @NetBookAmount
				BEGIN
					
					SET @ErrorMessage = 'There Is A Difference Between Saved Records And Current Records For : ' + @FACode
					
					IF @LanguageID = 2
						SET @ErrorMessage =' يوجد اختلاف بين السجلات المحفوظة والسجلات الحالية للكود : ' + @FACode
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @FAStatusID <> 'Acquired' AND @FAStatusID <> 'Depreciated'
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage ='Status For :' + @FACode + ' Is : ' + @FAStatusID + ' , Status Must Be Acquired or Depreciated'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =' الحالة للكود :' + @FACode + ' هى  : ' + @FAStatusID + ' , والحالة لابد ان تكون اكتسب او مستهلكة'
				
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @NetBookAfterReEvaluation < 0
				BEGIN

					SET @ErrorMessage = 'NetBook after re-evaluation must be qreater than or equal zero '  
			
					IF @LanguageID = 2
						SET @ErrorMessage = 'القيمة الدفترية بعد اعادة التقييم يجب ان تكون اكبر من او تساوي صفر' 

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- START
				BEGIN
					
					IF @ReEvaluationAmount > 0 AND @ReEvaluationTypeID = 'Increase'
					BEGIN
						
						SET @PostingProfileID = 9

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			'FA'								, @FAID											,
																			@ReEvaluationAmount					, 0												,
																			@ReEvaluationAmount					, 0												,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, NULL											,
																			''									, 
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
																			@FACompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT
						
						UPDATE FATable
							SET NetBookAmount		= @NetBookAfterReEvaluation								,
								ReEvaluationAmount	= ISNULL(ReEvaluationAmount , 0) + @ReEvaluationAmount
						WHERE ID = @FAID

					END

					ELSE IF @ReEvaluationAmount > 0 AND @ReEvaluationTypeID = 'Decrease'
					BEGIN
						
						SET @PostingProfileID = 10

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal							, @VoucherID									,
																			@ID_Journal_Trans		OUTPUT		, 0												,
																			'FA'								, @FAID											,
																			0									, @ReEvaluationAmount							,
																			0									, @ReEvaluationAmount							,
																			@CurrencyID							, 1												,
																			@PostingProfileID					, NULL											,
																			''									, 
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
																			@FACompanyID						, @UserID										,
																			@LanguageID							, @ErrorMessage					OUTPUT
						
						UPDATE FATable
							SET NetBookAmount		= @NetBookAfterReEvaluation								,
								ReEvaluationAmount	= ISNULL(ReEvaluationAmount , 0) - @ReEvaluationAmount
						WHERE ID = @FAID

					END
									
				END
				-- ### ### ### CREATE JOURNAL TRANS LINES ### ### ### -- END

				FETCH NEXT FROM FAReEvaluationTrans INTO	@FAReEvaluationTransID	, @ReEvaluationTypeID			,
															@FAGroupID				, @FAID							, @FAStatusID_C		, 
															@AcquisitionAmount_C	, @AccumulatedAdditions_C		,
															@DepreciationLastDate	, @AccumulatedDepreciation_C	, 
															@AccumulatedDepreciationForAcquisition_C				, 
															@AccumulatedDepreciationForAdditions_C					,
															@NetBook_C				, @ReEvaluationAmount			,
															@FACode					, @FACompanyID					,
															@FAStatusID				, @DepreciationLastDate			,
															@AcquisitionAmount										,
															@AccumulatedAdditions									,
															@AccumulatedDepreciation								,
															@AccumulatedDepreciationForAcquisition					,
															@AccumulatedDepreciationForAdditions					,
															@NetBookAmount			, @NetBookAfterReEvaluation

			END

			CLOSE FAReEvaluationTrans
			DEALLOCATE FAReEvaluationTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS ### ### ### --END

		-- ### ### ### POST ### ### ###
		BEGIN

			EXECUTE LedgerTaxTransactions_PostAutomatic	'FAReEvaluations'	, @ID		,  @ID_Journal	,
														@VoucherID			, 'Posted'	,
														NULL				, NULL		, NULL			,
														NULL				, NULL		, NULL			,
														@CompanyID			, @UserID	, @LanguageID

			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID
			
			UPDATE FAReEvaluations
				SET ReEvaluationStatusID	= 'Posted'				,
					PostedUser				= @UserID				,
					PostedDate				= GETDATE()				,
					LedgerVoucherID			= @VoucherID			,
					VendPostingProfileID	= @VendPostingProfileID	,
					CustPostingProfileID	= @CustPostingProfileID	,
					DeductionTypeID			= @DeductionTypeID		,
					AllowanceTypeID			= @AllowanceTypeID
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAReEvaluations_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ReEvaluationStatusID	VARCHAR(50)

	DECLARE @ID_Journal				INT			DECLARE @VoucherID			VARCHAR(50)

	DECLARE	@TransCount				INT			DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@ReEvaluationStatusID	= ReEvaluationStatusID	,
			@VoucherID				= LedgerVoucherID
		FROM FAReEvaluations
	WHERE ID = @ID
		
	IF @ReEvaluationStatusID = 'Fetched'
	BEGIN
		
		DELETE FAReEvaluationTrans
			WHERE FAReEvaluationID				= @ID
			  AND ISNULL(ReEvaluationAmount, 0)	= 0

		UPDATE FAReEvaluations
			SET ReEvaluationStatusID = 'Requested'
		WHERE ID = @ID

		EXECUTE FAReEvaluations_CreateVoucher @MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Fetched '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة -- مسحوبة ' 
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAReEvaluations_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @ReEvaluationStatusID	VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID			VARCHAR(50)

	DECLARE	@TransCount				INT				DECLARE @ErrorMessage		VARCHAR(250)

	SELECT	@ReEvaluationStatusID	= ReEvaluationStatusID	,
			@VoucherID				= LedgerVoucherID
		FROM FAReEvaluations
	WHERE ID = @ID
	
	IF @ReEvaluationStatusID IN ('Created' , 'Fetched', 'Requested')
	BEGIN
		
		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal	OUTPUT	, @VoucherID			,
													'FAReEvaluations'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT
		
		DELETE Dimensions
			WHERE LinkedTable = 'FAReEvaluationTrans'
			  AND EXISTS (SELECT ID FROM FAReEvaluationTrans
							WHERE FAReEvaluationID	= @ID
							  AND ID				= Dimensions.LinkedRecordID)

		DELETE Dimensions
			WHERE MainReferenceTableName		= 'FAReEvaluations'
			  AND MainReferenceTableRecordID	= @ID

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_Reject NULL , @ID_Journal , @CompanyID , @UserID , @LanguageID

		DELETE FROM FAReEvaluationTrans
			WHERE FAReEvaluationID = @ID 
		
		UPDATE FAReEvaluations
			SET ReEvaluationStatusID	= 'Rejected'	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be created , fetched or requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة او مسحوبة او مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE FAReEvaluations_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAReEvaluations_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @FAReEvaluationID		INT				DECLARE	@ReEvaluationStatusID	VARCHAR(50)

	DECLARE @ID_Journal				INT				DECLARE @VoucherID				VARCHAR(50)

	DECLARE	@ErrorMessage		VARCHAR(250)

	SELECT	@ReEvaluationStatusID	= ReEvaluationStatusID	,
			@VoucherID				= LedgerVoucherID
		FROM FAReEvaluations
	WHERE ID = @ID

	IF @ReEvaluationStatusID = 'Requested'
	BEGIN

		UPDATE FAReEvaluations
			SET ReEvaluationStatusID = 'Fetched'
		WHERE ID = @ID

		EXECUTE AccountJournal_DeleteTransAutomatic	@ID_Journal			, @VoucherID			,
													'FAReEvaluations'	, @ID					,
													@CompanyID			, @UserID				,
													@LanguageID			, @ErrorMessage	OUTPUT

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة لابد أن تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAReEvaluations_Validate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FAReEvaluations_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FAReEvaluationID				INT				DECLARE @ReEvaluationTypeID_H				VARCHAR(50)
	DECLARE @ReEvaluationDate				DATE			DECLARE	@ReEvaluationStatusID				VARCHAR(50)	
			
	DECLARE	@AccountTypeID					VARCHAR(50)		DECLARE	@AccountID						INT
	DECLARE	@AccountStatusID				VARCHAR(50)

	DECLARE	@CustPostingProfileID			INT				DECLARE	@VendPostingProfileID			INT
	DECLARE	@PaymentTermID					INT				DECLARE	@DeductionTypeID				INT
	DECLARE @AllowanceTypeID				INT

	DECLARE	@TransCount						INT				DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@FAReEvaluationID			= ID						, @ReEvaluationTypeID_H		= ReEvaluationTypeID	,
			@AccountTypeID				= AccountTypeID				, @AccountID				= AccountID				,
			@ReEvaluationStatusID		= ReEvaluationStatusID		, @ReEvaluationDate			= ReEvaluationDate		,
			@CustPostingProfileID		= CustPostingProfileID		, @VendPostingProfileID		= VendPostingProfileID	,
			@PaymentTermID				= PaymentTermID				, @DeductionTypeID			= DeductionTypeID		,
			@AllowanceTypeID			= AllowanceTypeID
		FROM FAReEvaluations
	WHERE ID = @ID
	
	IF @ReEvaluationStatusID = 'Requested'
	BEGIN
		
		--####
		IF @AccountTypeID IS NULL OR @AccountID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Account Type Or Account Is Empty'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب او الحساب فارغ'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		-- ### 
		IF @AccountTypeID NOT IN ('Employee' , 'Customer' , 'Vendor', 'Ledger')
		BEGIN
			
			SET @ErrorMessage = 'Account Type must be Employee, Customer or Vendor'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب يجب ان يكون موظف، عميل، او مورد'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--### 
		SELECT @AccountStatusID = AccountStatusID
			FROM Accounts_All
		WHERE AccountTypeID	= @AccountTypeID
		  AND ID			= @AccountID
		
		IF @AccountStatusID NOT IN ('On Duty' , 'Active')
		BEGIN
			
			SET @ErrorMessage = 'Account Status Is InActive'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'حالة الحساب غير فعال'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		-- ####
		IF @AccountTypeID = 'Customer'
		BEGIN
				
			IF @CustPostingProfileID IS NULL
			BEGIN

				SET @ErrorMessage = 'Customer Posting Profile Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل العميل فارغ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @PaymentTermID IS NULL
			BEGIN

				SET @ErrorMessage = 'Payment Term Is Empty'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'شرط الدفع فارغ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
		END
		ELSE IF @AccountTypeID = 'Vendor'
		BEGIN
			
			IF @VendPostingProfileID IS NULL
			BEGIN

				SET @ErrorMessage = 'Vendor Posting Profile Is Empty'

				IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل المورد فارغ'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @PaymentTermID IS NULL
			BEGIN

				SET @ErrorMessage = 'Payment Term Is Empty'

				IF @LanguageID = 2
					SET @ErrorMessage = 'شرط الدفع فارغ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @AccountTypeID = 'Employee'
		BEGIN
			
			IF @ReEvaluationTypeID_H IS NOT NULL
			BEGIN

				IF @DeductionTypeID IS NULL AND @ReEvaluationTypeID_H = 'Decrease'
				BEGIN
				
					SET @ErrorMessage = 'Deduction type is not defined'

					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع الاقتطاع غير معرف'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AllowanceTypeID IS NULL AND @ReEvaluationTypeID_H = 'Increase'
				BEGIN

					SET @ErrorMessage = 'Allowance type is not defined'

					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع البدل غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @ReEvaluationTypeID_H IS NOT NULL
			BEGIN
				
				SET @TransCount = 0

				SELECT	@TransCount = COUNT(ID)
					FROM FAReEvaluationTrans
				WHERE FAReEvaluationID		= @FAReEvaluationID
				  AND ReEvaluationTypeID	= 'Decrease'

				IF @DeductionTypeID IS NULL AND ISNULL(@TransCount, 0) > 0
				BEGIN
				
					SET @ErrorMessage = 'Deduction type is not defined'

					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع الاقتطاع غير معرف'
					
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @TransCount = 0

				SELECT	@TransCount = COUNT(ID)
					FROM FAReEvaluationTrans
				WHERE FAReEvaluationID		= @FAReEvaluationID
				  AND ReEvaluationTypeID	= 'Increase'

				IF @AllowanceTypeID IS NULL AND ISNULL(@TransCount, 0) > 0
				BEGIN

					SET @ErrorMessage = 'Allowance type is not defined'

					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع البدل غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
				
		END

		SET @TransCount = 0

		SELECT	@TransCount = COUNT(ID)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID		= @FAReEvaluationID
		  AND ReEvaluationTypeID	IS NULL

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are ReEvaluation Type is not defined in Transaction '  

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد في الحركات نوع اعادة التقييم غير معرفة  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount = COUNT(ID)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID	= @FAReEvaluationID
		  AND ValidateCheck		= 0
			
		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There are Error in Transaction '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount = COUNT(ID)
			FROM FAReEvaluationTrans
		WHERE FAReEvaluationID						= @FAReEvaluationID
		  AND ValidateCheck							= 1
		  AND ISNULL(NetBookAfterReEvaluation, 0)	< 0
			
		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'NetBook after re-evaluation must be qreater than or equal zero '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'القيمة الدفترية بعد اعادة التقييم يجب ان تكون اكبر من او تساوي صفر' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FAStatementRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FAStatementRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE
	
	DECLARE	@Companies						VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn			VARCHAR(MAX)		DECLARE @CompaniesDescriptionAr			VARCHAR(MAX)
	
	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)				
	
	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)

	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(MAX)					
	
	DECLARE @FAStatus						VARCHAR(250)
	DECLARE @FAStatusDescriptionEn			VARCHAR(MAX)		DECLARE @FAStatusDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @Sites							VARCHAR(250)
	DECLARE @SitesDescriptionEn				VARCHAR(MAX)		DECLARE @SitesDescriptionAr				VARCHAR(MAX)
	
	DECLARE @Stores							VARCHAR(250)
	DECLARE @StoresDescriptionEn			VARCHAR(MAX)		DECLARE @StoresDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @Locations						VARCHAR(250)
	DECLARE @LocationsDescriptionEn			VARCHAR(MAX)		DECLARE @LocationsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Organizations					VARCHAR(250)
	DECLARE @OrganizationsDescriptionEn		VARCHAR(MAX)		DECLARE @OrganizationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @Projects						VARCHAR(250)
	DECLARE @ProjectsDescriptionEn			VARCHAR(MAX)		DECLARE @ProjectsDescriptionAr			VARCHAR(MAX)
	
	DECLARE @Employees						VARCHAR(250)
	DECLARE @EmployeesDescriptionEn			VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr			VARCHAR(MAX)
	
	UPDATE FAStatementRpt
		SET CompanyID = @CompanyID
	WHERE ID = @ID

	SELECT	@PeriodRangeID		= PeriodRangeID																	,
			@FromDate			= CONVERT( DATE , FromDate)	, @ToDate				= CONVERT( DATE , ToDate)	,
			@Companies			= Companies					, @FAClassifications	= FAClassifications			,
			@FAGroups			= FAGroups					, @FACategories			= FACategories				,
			@FAs				= FAs						, @FAStatus				= FAStatus					,
			@Sites				= Sites						, @Stores				= Stores					,
			@Locations			= Locations					, 
			@Organizations		= Organizations				, @Projects				= Projects					, 
			@Employees			= Employees
		FROM FAStatementRpt  
	WHERE ID = @ID
	
	IF @PeriodRangeID IS NOT NULL
	BEGIN
		
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	
	END

	-- Delete Temp Table
	DELETE FROM FAStatementTemp
		WHERE RptID = @ID  
	
	--### @Companies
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

	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(50) , ID))	= 1
	
	IF ISNULL(@FAClassifications , '') = ''
	BEGIN
		
		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
															FROM #FAClassifications
														ORDER BY DescriptionEn
														FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
															FROM #FAClassifications
														ORDER BY DescriptionEn
														FOR XML PATH(''))

	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN

		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
												
	END

	--### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FACategories , '') = ''
	BEGIN

		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END
	
	--### FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAs , '') = ''
	BEGIN

		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))

	END
	
	--### FAStatus
	SELECT @ID AS ID , ID AS FAStatusID , DescriptionEn , DescriptionAr INTO #FAStatus
		FROM FAStatus
	WHERE ISNULL(@FAStatus , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAStatus , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAStatus , '') = ''
	BEGIN

		SET @FAStatus				= NULL
		SET @FAStatusDescriptionEn	= 'All'
		SET @FAStatusDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END
	
	--### @Sites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #Sites
		FROM InvSites
	WHERE ISNULL(@Sites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Sites , CONVERT(VARCHAR(10) , ID))	= 1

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
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #Stores
		FROM InvStores
	WHERE ISNULL(@Stores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Stores , CONVERT(VARCHAR(10) , ID))	= 1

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
	
	--### @Organizations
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

	--### @Location
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #Locations
		FROM FALocations
	WHERE ISNULL(@Locations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Locations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Locations , '') = ''
	BEGIN

		SET @Locations				= NULL
		SET @LocationsDescriptionEn = 'All'
		SET @LocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @LocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @LocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Locations
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @Projects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Projects
		FROM ProjectTable
	WHERE ISNULL(@Projects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Projects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Projects , '') = ''
	BEGIN

		SET @Projects				= NULL
		SET @ProjectsDescriptionEn	= 'All'
		SET @ProjectsDescriptionAr	= 'الكل'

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

	--### @Employees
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

	UPDATE FAStatementRpt
		SET CompaniesDescriptionEn			= @CompaniesDescriptionEn			,
			CompaniesDescriptionAr			= @CompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			FAStatusDescriptionEn			= @FAStatusDescriptionEn			,
			FAStatusDescriptionAr			= @FAStatusDescriptionAr			,
			SitesDescriptionEn				= @SitesDescriptionEn				, 
			SitesDescriptionAr				= @SitesDescriptionAr				, 
			StoresDescriptionEn				= @StoresDescriptionEn				,
			StoresDescriptionAr				= @StoresDescriptionAr				,
			LocationsDescriptionEn			= @LocationsDescriptionEn			, 
			LocationsDescriptionAr			= @LocationsDescriptionAr			, 
			OrganizationsDescriptionEn		= @OrganizationsDescriptionEn		, 
			OrganizationsDescriptionAr		= @OrganizationsDescriptionAr		,
			ProjectsDescriptionEn			= @ProjectsDescriptionEn			, 
			ProjectsDescriptionAr			= @ProjectsDescriptionAr			, 
			EmployeesDescriptionEn			= @EmployeesDescriptionEn			,
			EmployeesDescriptionAr			= @EmployeesDescriptionAr			,
			FromDate						= @FromDate							,
			ToDate							= @ToDate
	WHERE ID = @ID

	--##### INSERT FIRST RECORD FOR "OPENING BALANCE"  #####
	--INSERT INTO FAStatementTemp
	--	(    CompanyID            , RptID				, VoucherID            , Seq            , FAGroupID            , FAGroupDescriptionEn 
 --          , FAGroupDescriptionAr , FAID				, DescriptionEn        , DescriptionAr         , FAPostingProfileID   , LedgerID 
 --          , TransDate            , JournalStatusID		, Debit		           , Credit			       , CurrencyID           , ExchangeRate 
 --          , MainCurrencyID       , MainCurrencyDebit   , MainCurrencyCredit   , AcquisitionDate       , AtServiceDate        , FACompanyID 
 --          , OrgID		          , SiteID				, StoreID			   , ProjectID			   , EmpID				  , FALocationID 
 --          , YearlyPercentage     , DepreciationYears
	--	 )	
	--SELECT	@CompanyID			  , @ID					, VoucherID			   , 1						, FATable.FAGroupID		, FAGroups.DescriptionEn	,
	--		FAGroups.DescriptionAr	, AccountJournals_Trans.AccountID		   , 'Opening Balance'	, 'الرصيد الافتاحي'	, FAPostingProfileID		,
	--		NULL					, NULL , NULL , SUM(Debit) , SUM(Credit) , CurrencyID_T , 0 , NULL , 0 , 0 , AcquisitionDate , AtServiceDate , FACompanyID ,
	--		OrgID , SiteID , StoreID , ProjectID , FATable.EmpID , FATable.FALocationID , FATable.YearlyPercentage , FATable.DepreciationYears
	--	FROM AccountJournals_Trans 	INNER JOIN  
	--		 FATable ON(AccountJournals_Trans.AccountID = FATable.ID AND AccountJournals_Trans.AccountTypeID = 'FA') INNER JOIN
	--		 FAGroups ON(FATable.FAGroupID = FAGroups.ID)
	
	INSERT INTO FAStatementTemp
		(	RptID					, CompanyID						, VoucherDate					, VoucherID				,
			FAGroupID				, FAGroupDescriptionEn			, FAGroupDescriptionAr			,
			FAID					, FACode						, FAStatusID					, FADescriptionEn		, FADescriptionAr	, 
			DescriptionEn			, DescriptionAr					, LedgerAccountID				, FAPostingProfileID	, 
			Debit					, Credit						, CurrencyID					, ExchangeRate			, 
			MainCurrencyID			, MainCurrencyDebit				, MainCurrencyCredit			,
			AcquisitionDate			, AtServiceDate					, YearlyPercentage				, DepreciationYears		,
			FACompanyID				, SiteID						, StoreID						, FALocationID			, 
			ProjectID				, OrgID							, EmpID							)
	SELECT	@ID						, NULL							, NULL							, '--'					, 
			FAT.FAGroupID			, FAG.DescriptionEn				, FAG.DescriptionAr				, 
			FAT.ID					, FAT.Code						, FAT.FAStatusID				, FAT.DescriptionEn		, FAT.DescriptionAr	,
			'Opening Balance'		, 'الرصيد الافتاحي'				, NULL							, NULL					,
			SUM(ACCT.Debit)			, SUM(ACCT.Credit)				, 
			NULL					, NULL							,
			NULL					, SUM(ACCT.MainCurrencyDebit)	, SUM(ACCT.MainCurrencyCredit)	,
			FAT.AcquisitionDate		, FAT.AtServiceDate				, FAT.YearlyPercentage			, FAT.DepreciationYears	,
			FAT.FACompanyID			, FAT.SiteID					, FAT.StoreID					, FAT.FALocationID		, 
			FAT.ProjectID			, FAT.OrgID						, FAT.EmpID
	FROM AccountJournals_Trans ACCT INNER JOIN FATable FAT 
		ON ACCT.AccountID = FAT.ID 
			AND ACCT.AccountTypeID		= 'FA'
			AND ACCT.JournalStatusID	= 'Posted'
			AND ACCT.VoucherDate		< @FromDate
		INNER JOIN FAGroups FAG ON FAT.FAGroupID = FAG.ID 
	WHERE (@Companies IS NULL 
			OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID						FROM #Companies			WHERE ID = @ID))
	  AND (@FAClassifications	IS NULL
			OR FAT.FAClassificationID	IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications WHERE ID = @ID))
	  AND (@FAGroups IS NULL 
			OR FAT.FAGroupID			IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
	  AND (@FACategories	IS NULL
			OR FAT.FACategoryID			IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
	  AND (@FAs IS NULL 
			OR FAT.ID					IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
	  AND (@FAStatus IS NULL 
			OR FAT.FAStatusID			IN (SELECT #FAStatus.FAStatusID						FROM #FAStatus			WHERE ID = @ID))
	  AND (@Sites IS NULL
			OR FAT.SiteID				IN (SELECT #Sites.SiteID							FROM #Sites				WHERE ID = @ID))
	  AND ( @Stores IS NULL
			OR FAT.StoreID				IN (SELECT #Stores.StoreID							FROM #Stores			WHERE ID = @ID))
	  AND ( @Organizations IS NULL
			OR FAT.OrgID				IN (SELECT #Organizations.OrgID						FROM #Organizations		WHERE ID = @ID))
	  AND ( @Locations IS NULL
			OR FAT.FALocationID			IN (SELECT #Locations.LocationID					FROM #Locations			WHERE ID = @ID))
	  AND ( @Projects IS NULL
			OR FAT.ProjectID			IN (SELECT #Projects.ProjectID						FROM #Projects			WHERE ID = @ID))
	  AND ( @Employees IS NULL
			OR FAT.EmpID				IN (SELECT #Employees.EmpID							FROM #Employees			WHERE ID = @ID))
	GROUP BY ACCT.AccountID			,
			FAT.FAGroupID			, FAG.DescriptionEn			, FAG.DescriptionAr			, 
			FAT.ID					, FAT.Code					, FAT.FAStatusID			,
			FAT.DescriptionEn		, FAT.DescriptionAr			,
			FAT.AcquisitionDate		, FAT.AtServiceDate			, FAT.YearlyPercentage		, FAT.DepreciationYears		,
			FAT.FACompanyID			, FAT.SiteID				, FAT.StoreID				, FAT.FALocationID			, 
			FAT.ProjectID			, FAT.OrgID					, FAT.EmpID
					
	--##### INSERT ALL RECORDS DEPEND THE CRITERIA  #####
	INSERT INTO FAStatementTemp
		(	RptID					, CompanyID					, VoucherDate				, VoucherID					,
			FAGroupID				, FAGroupDescriptionEn		, FAGroupDescriptionAr		,
			FAID					, FACode					, FAStatusID				, FADescriptionEn			, FADescriptionAr	, 
			DescriptionEn			, DescriptionAr				, LedgerAccountID			, FAPostingProfileID		, 
			Debit					, Credit					, CurrencyID				, ExchangeRate				, 
			MainCurrencyID			, MainCurrencyDebit			, MainCurrencyCredit		,
			AcquisitionDate			, AtServiceDate				, YearlyPercentage			, DepreciationYears			,
			FACompanyID				, SiteID					, StoreID					, FALocationID				, 
			ProjectID				, OrgID						, EmpID						)
	SELECT	@ID						, TransCompanyID			, VoucherDate				, VoucherID					,
			FAT.FAGroupID			, FAG.DescriptionEn			, FAG.DescriptionAr			, 
			FAT.ID					, FAT.Code					, FAT.FAStatusID			, FAT.DescriptionEn			, FAT.DescriptionAr	,
			ACCT.DescriptionEn_T	, ACCT.DescriptionAr_T		, 
			ACCT.LedgerAccountID	, ACCT.FAPostingProfileID	,
			ACCT.Debit				, ACCT.Credit				, ACCT.CurrencyID			, ACCT.ExchangeRate			,
			ACCT.MainCurrencyID		, ACCT.MainCurrencyDebit	, ACCT.MainCurrencyCredit	,
			FAT.AcquisitionDate		, FAT.AtServiceDate			, FAT.YearlyPercentage		, FAT.DepreciationYears		,
			FAT.FACompanyID			, FAT.SiteID				, FAT.StoreID				, FAT.FALocationID			, 
			FAT.ProjectID			, FAT.OrgID					, FAT.EmpID
	FROM AccountJournals_Trans ACCT INNER JOIN FATable FAT 
		ON ACCT.AccountID = FAT.ID 
			AND ACCT.AccountTypeID		= 'FA'
			AND ACCT.JournalStatusID	= 'Posted'
			AND ACCT.VoucherDate		>= @FromDate
			AND ACCT.VoucherDate		<= @ToDate
		INNER JOIN FAGroups FAG ON FAT.FAGroupID = FAG.ID 
	WHERE (@Companies IS NULL 
			OR FAT.FACompanyID			IN (SELECT #Companies.CompanyID						FROM #Companies			WHERE ID = @ID))
	  AND (@FAClassifications	IS NULL
			OR FAT.FAClassificationID	IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications WHERE ID = @ID))
	  AND (@FAGroups IS NULL 
			OR FAT.FAGroupID			IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
	  AND (@FACategories	IS NULL
			OR FAT.FACategoryID			IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
	  AND (@FAs IS NULL 
			OR FAT.ID					IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
	  AND (@FAStatus IS NULL 
			OR FAT.FAStatusID			IN (SELECT #FAStatus.FAStatusID						FROM #FAStatus			WHERE ID = @ID))
	  AND (@Sites IS NULL
			OR FAT.SiteID				IN (SELECT #Sites.SiteID							FROM #Sites				WHERE ID = @ID))
	  AND ( @Stores IS NULL
			OR FAT.StoreID				IN (SELECT #Stores.StoreID							FROM #Stores			WHERE ID = @ID))
	  AND ( @Organizations IS NULL
			OR FAT.OrgID				IN (SELECT #Organizations.OrgID						FROM #Organizations		WHERE ID = @ID))
	  AND ( @Locations IS NULL
			OR FAT.FALocationID			IN (SELECT #Locations.LocationID					FROM #Locations			WHERE ID = @ID))
	  AND ( @Projects IS NULL
			OR FAT.ProjectID			IN (SELECT #Projects.ProjectID						FROM #Projects			WHERE ID = @ID))
	  AND ( @Employees IS NULL
			OR FAT.EmpID				IN (SELECT #Employees.EmpID							FROM #Employees			WHERE ID = @ID))

	ORDER BY ACCT.AccountID , ACCT.VoucherDate ,  ACCT.ID

	UPDATE FAT
		SET FAT.FAStatusDescriptionEn	= FAS.DescriptionEn	,
			FAT.FAStatusDescriptionAr	= FAS.DescriptionAr
	FROM FAStatementTemp FAT INNER JOIN FAStatus FAS
		ON FAT.FAStatusID = FAS.ID
	WHERE RptID = @ID

END



-- SQL_STORED_PROCEDURE FASummaryRpt_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE[dbo].[FASummaryRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PeriodRangeID				VARCHAR(50)
	DECLARE	@YearID						INT					DECLARE	@FAGroup					INT
	DECLARE	@FromDate					DATE				DECLARE	@ToDate						DATE
	DECLARE @Companies					VARCHAR(50)			DECLARE @ErrorMessage				VARCHAR(250)

	DECLARE @TempTable TABLE 
	(
			RptID int NULL,
			CompanyID int NULL,
			FACode varchar(50) NULL,
			DescriptionEn varchar(250) NULL,
			FAGroupID varchar(50) NULL,
			OrganizationID varchar(50) NULL,
			AcquisitionDate DATE NULL,

			ActuallAcquisitionAmount decimal(18, 2) DEFAULT(0),
			AccumulatedDepreciationAmount decimal(18, 2) DEFAULT(0),
			

			January decimal(18, 2) DEFAULT(0),
			February decimal(18, 2) DEFAULT(0),
			March decimal(18, 2) DEFAULT(0),
			April decimal(18, 2) DEFAULT(0),
			May decimal(18, 2) DEFAULT(0),
			June decimal(18, 2) DEFAULT(0),
			July decimal(18, 2) DEFAULT(0),
			August decimal(18, 2) DEFAULT(0),
			September decimal(18, 2) DEFAULT(0),
			October decimal(18, 2) DEFAULT(0),
			November decimal(18, 2) DEFAULT(0),
			December decimal(18, 2) DEFAULT(0),
			SoldOrScrapped decimal(18, 2) DEFAULT(0),

			OverPeriodDepreciation decimal(18, 2) DEFAULT(0),

			AccumulatedDepreciationInYear decimal(18, 2) DEFAULT(0),
			AccumulatedlDepreciation decimal(18, 2) DEFAULT(0),
			NetBookAmount decimal(18, 2) DEFAULT(0)	)
	
	SELECT  @YearID				=	YearID			,
			@FAGroup			=	FAGroupID		,
			@FromDate			=	FromDate		,
			@ToDate				=	ToDate			,
			@Companies			=	Companies		,
			@PeriodRangeID		= PeriodRangeID			
		FROM FASummaryRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	--SELECT @FromDate	=	'2016-01-01'	,
	--		@ToDate		=	'2016-12-31'

	DELETE FROM FASummaryTemp 
	WHERE RptID = @ID

	INSERT INTO @TempTable (RptID , CompanyID , FACode , DescriptionEn , FAGroupID , OrganizationID , AcquisitionDate , ActuallAcquisitionAmount , AccumulatedDepreciationAmount , 
							January , February , March , April , May , June , July , August , September , October , November , December , SoldOrScrapped)

	(
		SELECT 
			@ID												,
			FATable.CompanyID								,
			FATable.Code									,
			FATable.DescriptionEn							,
			FAGroups.DescriptionEn [FAGroup]				,
			HrOrganizations.DescriptionEn [OrganizationID]	,
			FATable.AcquisitionDate							,
			FATable.AcquisitionAmount						, 
			FATable.AccumulatedDepreciation						, 

			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 1), 0)	[January]	,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 2) ,0)	[February]	,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 3) ,0)	[March]		,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 4) ,0)	[April]		,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 5) ,0)	[May]		,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 6) ,0)	[June]		,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 7) ,0)	[July]		,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 8) ,0)	[August]	,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 9) ,0)	[September]	,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 10),0)	[October]	,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 11),0)	[November]	,
			ISNULL((SELECT SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) HAVING  DATEPART(MONTH,CONVERT(DATE,AccountJournals.VoucherDate)) = 12),0)	[December]	,
			(SELECT SUM(MainCurrencyCredit) FROM AccountJournalTrans a inner join AccountJournals b on b.ID = a.AccountJournalID 
				WHERE a.AccountTypeID = 'FA' AND A.AccountCode = FATable.Code AND A.ReferenceTableName = 'FADisposalsScraps' 
					AND B.JournalStatusID = 'Posted' 
					AND (	@Companies LIKE			CONVERT(VARCHAR(10) , TransCompanyID) + ',%' 
						OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , TransCompanyID) + ',%' 
						OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , TransCompanyID)
						OR	@Companies LIKE			CONVERT(VARCHAR(10) , TransCompanyID)
					)
					--AND TransCompanyID IN  (SELECT UserIDs FROM DBO.HrEmp_GetTeamUsersSplit( @Companies, ','))
					AND CONVERT(DATE,b.VoucherDate)  BETWEEN @FromDate AND @ToDate
			)
			
			FROM FATable
			JOIN  FAGroups ON FATable.FAGroupID = FAGroups.ID
			JOIN HrOrganizations ON FATable.OrgID = HrOrganizations.ID

			LEFT JOIN AccountJournalTrans ON FATable.ID = AccountJournalTrans.AccountID
			AND AccountJournalTrans.MainCurrencyCredit > 0
			AND AccountJournalTrans.ReferenceTableName  IN ('FADepreciationTrans')
			LEFT JOIN AccountJournals ON AccountJournalTrans.AccountJournalID = AccountJournals.ID
				AND CONVERT(DATE,AccountJournals.VoucherDate)  BETWEEN @FromDate AND @ToDate
				AND (		@Companies LIKE			CONVERT(VARCHAR(10) , TransCompanyID) + ',%' 
						OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , TransCompanyID) + ',%' 
						OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , TransCompanyID)
						OR	@Companies LIKE			CONVERT(VARCHAR(10) , TransCompanyID)
					)
				--AND TransCompanyID IN  (SELECT UserIDs FROM DBO.HrEmp_GetTeamUsersSplit( @Companies, ','))
					
			WHERE FATable.FAGroupID = ISNULL(@FAGroup , FATable.FAGroupID)				  
					AND (		@Companies LIKE			CONVERT(VARCHAR(10) , FATable.CompanyID) + ',%' 
							OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , FATable.CompanyID) + ',%' 
							OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , FATable.CompanyID)
							OR	@Companies LIKE			CONVERT(VARCHAR(10) , FATable.CompanyID)
						)
					--AND TransCompanyID IN  (SELECT UserIDs FROM DBO.HrEmp_GetTeamUsersSplit( @Companies, ','))					
					AND CONVERT(DATE,FATable.AcquisitionDate) <= @ToDate
							
			GROUP BY 
			FATable.CompanyID	, FATable.Code , FATable.DescriptionEn ,FAGroups.DescriptionEn , HrOrganizations.DescriptionEn ,
			FATable.AcquisitionDate , FATable.AcquisitionAmount , FATable.AccumulatedDepreciation , AccountJournals.VoucherDate
		)

		--## GET THE DEPRECIATION THAT IS OVER THE SELECTED PERIOD
		--## SINCE THE ACTUALdEP IN THE FA TABLE IS ACCUMULATED

		--SET @ToDate  = @ToDate + 1

		UPDATE @TempTable SET OverPeriodDepreciation = OverDep.Amount
		FROM 
		(
			SELECT FATable.Code [Code] ,  SUM(ISNULL(AccountJournalTrans.MainCurrencyCredit , 0)) [Amount]
			FROM (SELECT DISTINCT FACode FROM  @TempTable) A JOIN FATable 
			ON A.FACode = FATable.Code
		
			LEFT JOIN AccountJournalTrans ON FATable.ID = AccountJournalTrans.AccountID
			AND AccountJournalTrans.MainCurrencyCredit > 0
			AND AccountJournalTrans.ReferenceTableName  IN ('FADepreciationTrans')
			LEFT JOIN AccountJournals ON AccountJournalTrans.AccountJournalID = AccountJournals.ID
			
			

					AND (		@Companies LIKE			CONVERT(VARCHAR(10) , TransCompanyID) + ',%' 
							OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , TransCompanyID) + ',%' 
							OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , TransCompanyID)
							OR	@Companies LIKE			CONVERT(VARCHAR(10) , TransCompanyID)
						)
			WHERE 	FATable.FAGroupID = ISNULL(@FAGroup , FATable.FAGroupID)
			AND (		@Companies LIKE			CONVERT(VARCHAR(10) , FATable.CompanyID) + ',%' 
								OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , FATable.CompanyID) + ',%' 
								OR	@Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , FATable.CompanyID)
								OR	@Companies LIKE			CONVERT(VARCHAR(10) , FATable.CompanyID)
				)
			AND CONVERT(DATE,AccountJournals.VoucherDate)  BETWEEN @ToDate  AND FATable.DepreciationLastDate
			AND CONVERT(DATE,FATable.AcquisitionDate) <= @ToDate
	
		GROUP BY FATable.Code
		) OverDep join @TempTable Temp on OverDep.Code = Temp.FACode

		UPDATE @TempTable SET AccumulatedDepreciationAmount = AccumulatedDepreciationAmount - OverPeriodDepreciation

		INSERT INTO FASummaryTemp (RptID , CompanyID , FACode , DescriptionEn , FAGroupID , OrganizationID , AcquisitionDate , ActuallAcquisitionAmount , TotalDepreciationInYear , 
							January , February , March , April , May , June , July , August , September , October , November , December , SoldOrScrapped)
			(
				SELECT 
					RptID ,
					CompanyID ,
					FACode ,
					DescriptionEn ,
					FAGroupID,
					OrganizationID ,
					AcquisitionDate ,

					ActuallAcquisitionAmount ,
					AccumulatedDepreciationAmount	, 

					SUM(ISNULL(January , 0))	,
					SUM(ISNULL(February, 0))	,
					SUM(ISNULL(March, 0))		,
					SUM(ISNULL(April , 0))		,
					SUM(ISNULL(May , 0))		,
					SUM(ISNULL(June, 0))		,
					SUM(ISNULL(July , 0))		,
					SUM(ISNULL(August, 0))		,
					SUM(ISNULL(September, 0))	,
					SUM(ISNULL(October , 0))	,
					SUM(ISNULL(November , 0))	,
					SUM(ISNULL(December , 0))	,
					SUM(ISNULL(SoldOrScrapped , 0) )
						FROM @TempTable
				WHERE RptID = @ID
				GROUP BY 	RptID				,
							CompanyID			,
							FACode				,
							DescriptionEn		,
							FAGroupID			,
							OrganizationID		,
							AcquisitionDate		,

							ActuallAcquisitionAmount ,
							AccumulatedDepreciationAmount 
					
			)

			--UPDATE FASummaryTemp 
			--	SET AccumulatedDepreciationInYear = (January + February + March + April + May + June + July + August + September + October + November + December)
			--WHERE ID = @ID

			--UPDATE FASummaryTemp 
			--	SET AccumulatedlDepreciation = ISNULL(AccumulatedDepreciationAmount , 0) - ISNULL(AccumulatedDepreciationInYear , 0) 
			--WHERE ID = @ID

			--UPDATE FASummaryTemp 
			--	SET NetBookAmount = ISNULL(ActuallAcquisitionAmount,0) -  ISNULL(AccumulatedlDepreciation , 0) - ISNULL(AccumulatedDepreciationInYear , 0) - ISNULL(SoldOrScrapped , 0)
			--WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FATable_CopyFA
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATable_CopyFA] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FAID					INT				
	DECLARE @NewFAID				INT				DECLARE	@NewFACode				VARCHAR(50)
	DECLARE	@ItemsCount				INT				DECLARE	@Count					INT
	
	DECLARE @ErrorMessage			VARCHAR(250)		
		
	SELECT	@FAID		= ID		,
			@ItemsCount = ItemsCount
		FROM FATable 
	WHERE ID = @ID
	
	UPDATE FATable
		SET ItemsCount = 0 
	WHERE ID = @ID

	SET @Count = 1

	SELECT * INTO #FATable_Temp
		FROM FATable
	WHERE ID = @FAID
		
	ALTER TABLE #FATable_Temp 
		DROP COLUMN ID
		
	UPDATE #FATable_Temp
		SET Code		= '****'		,
			FAStatusID	= 'Created'		,
			Note		= 'Copy from FAID - ' + CONVERT(VARCHAR(50) , @FAID)

	WHILE @Count < @ItemsCount
	BEGIN 
		
		SET @NewFAID = NULL
		
		INSERT INTO FATable
		SELECT *
			From #FATable_Temp
		
		SET @NewFAID = SCOPE_IDENTITY()
						
		EXECUTE FATable_Create @MenuID , @NewFAID , @CompanyID , @UserID , @LanguageID

		SET @Count = @Count + 1

	END
	
	DROP TABLE #FATable_Temp

END



-- SQL_STORED_PROCEDURE FATable_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATable_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FAID						INT					DECLARE @FACode						VARCHAR(50)		
	DECLARE @FAStatusID					VARCHAR(50)	
	DECLARE @FASeqID					INT					DECLARE	@AutonumberFixedasset		BIT
	
	DECLARE @DescriptionEn				VARCHAR(250)		DECLARE @DescriptionAr				VARCHAR(250)

	DECLARE	@AcquisitionDate			DATE				DECLARE	@AtServiceDate				DATE
	DECLARE @DepreciationLastDate		DATE

	DECLARE @FAClassificationID			INT					DECLARE @FAGroupID					INT					
	DECLARE @FACategoryID				INT					DECLARE @CategoryValidation			BIT
	DECLARE	@AcquisitionAmount			DECIMAL(18,6)
	DECLARE	@YearlyPercentage			DECIMAL(4,2)		DECLARE	@DepreciationYears			DECIMAL(4,2)
	DECLARE	@ManualDepreciation			BIT					DECLARE @Barcode					VARCHAR(250)

	DECLARE	@GetDate					DATE				DECLARE	@ItemsCount					INT				
	
	DECLARE	@AccountJournalTransID		INT

	DECLARE @EquipmentID				INT					DECLARE @EquipmentGroupID			INT
	DECLARE @ConsiderFACode				BIT					DECLARE @EquipmentCode				VARCHAR(50)

	DECLARE	@ReferenceTableName			VARCHAR(250)		DECLARE	@ReferenceTableRecordID		INT

	DECLARE	@TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)		
	
	SELECT	@FAID					= ID										, @FACode				= Code								,
			@FAStatusID				= FAStatusID								, @FAGroupID			= FAGroupID							, 
			@AcquisitionDate		= CONVERT(DATE , AcquisitionDate		)	, @FAClassificationID	= FAClassificationID				, 
			@AtServiceDate			= CONVERT(DATE , AtServiceDate			)	, @FACategoryID			= FACategoryID						,
			@DepreciationLastDate	= CONVERT(DATE , DepreciationLastDate	)	, @ManualDepreciation	= ISNULL(ManualDepreciation , 0)	,
			@Barcode				= Barcode									,
			@DescriptionEn			= DescriptionEn								, @DescriptionAr			= DescriptionAr					,
			@AcquisitionAmount		= AcquisitionAmount							,
			@YearlyPercentage		= YearlyPercentage							, @DepreciationYears		= DepreciationYears				,
			@ItemsCount				= ItemsCount								, --@EquipmentID				= EquipmentID					,
			@ReferenceTableName		= ReferenceTableName						, @ReferenceTableRecordID	= ReferenceTableRecordID
		FROM FATable 
	WHERE ID = @ID
	
	SELECT @AutonumberFixedasset  = AutonumberFixedasset 
		FROM FAParameter
	WHERE ID = 1
	
	IF @FAStatusID = 'Created' AND @AutonumberFixedasset = 1
	BEGIN

		IF @FACode = '****'
		BEGIN
			
			IF @FAClassificationID IS NULL OR @FAGroupID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Classification and Group Must Be Fill '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'التصنيف والمجموعه يجب تعبئتها'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @FACategoryID IS NOT NULL AND @FAGroupID <> (SELECT FAGroupID FROM FACategories WHERE ID = @FACategoryID)
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'FA Group does not equal FA Group in FA Categories '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'مجموعة الأصول الثابتة لا تساوي مجموعة الأصول الثابتة في الفئات'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @FAClassificationID <> (SELECT FAClassificationID FROM FAGroups WHERE ID = @FAGroupID)
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'FA Classification does not equal FA Classification in FA Groups '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تصنيف الأصول الثابتة لا تساوي تصنيفات الأصول الثابتة في المجموعات'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @CategoryValidation	= ISNULL(CategoryValidation	, 0)
				FROM FAGroups
			WHERE ID = @FAGroupID

			IF @FACategoryID IS NULL AND @CategoryValidation  = 1 
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'FA Category Must Be Fill '
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'فئة الأصول الثابتة يجب تعبئتها'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @FASeqID = FASeqID 
				FROM FACategories
			WHERE ID = @FACategoryID
		 
			IF @FASeqID IS NULL
			BEGIN

				SELECT @FASeqID = FASeqID 
					FROM FAGroups
				WHERE ID = @FAGroupID

				IF @FASeqID IS NULL
				BEGIN
					
					SELECT @FASeqID = FASeqID 
						FROM FAClassifications
					WHERE ID = @FAClassificationID

					IF @FASeqID IS NULL
					BEGIN
						
						IF @LanguageID = 1
						SET @ErrorMessage = 'Fixed Asset ID Sequence Is Not Defined In Fixed Asset Classifications, Groups or Categories '
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'تسلسل رقم الاصل الثابت غير معرف فى تصنيفات، مجموعات او فئات الاصول الثابتة' 
				
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

				END

			END
			
			SET @GetDate = GETDATE()
			
			EXECUTE SysSequences_GenerateSequence	@FASeqID		, 
													@CompanyID		, @GetDate				, 
													@FACode OUTPUT	, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF ISNULL(@ReferenceTableName , '-') <> 'FAOpeningTrans'
			BEGIN
				
				SET @AcquisitionDate			= NULL		
				SET @AtServiceDate				= NULL
				SET @DepreciationLastDate		= NULL

			END

			-- Update FATable
			UPDATE FATable
				SET Code					= @FACode							,
					AcquisitionDate			= @AcquisitionDate					,
					AtServiceDate			= @AtServiceDate					,
					DisposalDate			= NULL								,
					DepreciationLastDate	= @DepreciationLastDate				,
					ManualDepreciation		= @ManualDepreciation				,
					StopDepreciationFlag	= ISNULL(StopDepreciationFlag, 0)
			WHERE ID = @ID
			
		END

	END

	SET @TransCount = 0
	
	SELECT @TransCount = COUNT(ID)
		FROM FATableDimensionsAllocation
	WHERE FAID = @FAID

	IF @TransCount > 0
	BEGIN
		
		SET @TransCount = 0
		
		SELECT @TransCount = COUNT(ID)
			FROM FATableDimensionsAllocation
		WHERE FAID = @FAID
		  AND (ISNULL( Percentage , 0) <= 0 OR ISNULL( Percentage , 0) > 100)
		
		IF @TransCount > 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Percentage for Dimensions Allocation Must be Between 1 and 100'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage ='يجب أن تكون النسبة المئوية لتوزيع الأبعاد بين 1 و 100'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		SET @TransCount = 0
		
		SELECT @TransCount = SUM(Percentage)
			FROM FATableDimensionsAllocation
		WHERE FAID = @FAID

		IF @TransCount <> 100
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Total Percentage For Dimensions Allocation Must Be Equal 100'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يجب أن يكون مجموع النسبة المئوية لتوزيع الأبعاد يساوى 100'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
	END
	-- #### ### ## # Code Validation # ## ### #### --

	SET @ErrorMessage = DBO.AccountCode_CheckDuplicat('FATable' , @ID , @FACode , @CompanyID , @UserID , @LanguageID)

	IF @ErrorMessage <> 'OK'
	BEGIN	
		
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN

	END

	UPDATE AccountJournalTrans
		SET AccountCode	= @FACode			
	WHERE AccountTypeID = 'FA'
	  AND AccountID		= @ID

	IF @ManualDepreciation = 1 AND @FAStatusID = 'Acquired' AND @AtServiceDate <> @AcquisitionDate
	BEGIN
		
		SELECT @AccountJournalTransID = ID
			FROM AccountJournalTrans
		WHERE AccountTypeID			= 'FA'
		  AND AccountID				= @ID
		  AND FAPostingProfileID	= 1

		EXECUTE FADepreciationSchedule_CreateAutomatic	@FAID					, @AtServiceDate			,
														@AcquisitionAmount		, 0							,
														@YearlyPercentage		, @DepreciationYears		,	
														NULL					, NULL						,
														NULL					, NULL						,
														NULL					, NULL						,
														NULL					, NULL						,
														@AccountJournalTransID	,
														@CompanyID				, @UserID					,
														@LanguageID				, @ErrorMessage		OUTPUT

	END

	--IF @EquipmentID IS NULL
	--BEGIN

	--	SET @ConsiderFACode = 0

	--	SELECT	@EquipmentGroupID	= EquipmentGroupID				,
	--			@ConsiderFACode		= ISNULL(ConsiderFACode , 0)
	--		FROM FACategories
	--	WHERE ID = @FACategoryID
		 
	--	IF @EquipmentGroupID IS NULL
	--	BEGIN
			
	--		SELECT	@EquipmentGroupID	= EquipmentGroupID				,
	--				@ConsiderFACode		= ISNULL(ConsiderFACode , 0)
	--			FROM FAGroups
	--		WHERE ID = @FAGroupID

	--		IF @EquipmentGroupID IS NULL
	--		BEGIN
				
	--			SELECT	@EquipmentGroupID	= EquipmentGroupID				,
	--					@ConsiderFACode		= ISNULL(ConsiderFACode , 0)
	--				FROM FAClassifications
	--			WHERE ID = @FAClassificationID

	--		END

	--	END

	--	IF @EquipmentGroupID IS NOT NULL
	--	BEGIN
			
	--		IF @ConsiderFACode = 0
	--			SET @EquipmentCode = '****'
	--		ELSE
	--			SET @EquipmentCode = @FACode

	--		EXECUTE ServiceEquipments_CreateAutomatic	@EquipmentID	OUTPUT		, @EquipmentCode			, 
	--													@EquipmentGroupID			, @FAID						,
	--													@Barcode					, @ConsiderFACode			,
	--													@DescriptionEn				, @DescriptionAr			,
	--													NULL						, NULL						,
	--													NULL						, NULL						,
	--													NULL						, NULL						,
	--													NULL						, NULL						,
	--													NULL						, NULL						,
	--													'FATable'					, @ID						,
	--													''							,
	--													@CompanyID					, @UserID					, 
	--													@LanguageID					, @ErrorMessage	OUTPUT
			
	--		UPDATE FATable
	--			SET EquipmentID = @EquipmentID
	--		WHERE ID = @ID

	--	END

	--END

END



-- SQL_STORED_PROCEDURE FATable_CreateEquipment
-- =============================================
-- Author:		<Mahmoud Nazzal,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATable_CreateEquipment] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FAID						INT					DECLARE @FACode						VARCHAR(50)		
	DECLARE @FAStatusID					VARCHAR(50)	
	DECLARE @FASeqID					INT					DECLARE	@AutonumberFixedasset		BIT
	
	DECLARE	@AcquisitionDate			DATE				DECLARE	@AtServiceDate				DATE
	DECLARE @DescriptionEn				NVARCHAR(255)		DECLARE @DescriptionAr				NVARCHAR(255)
	DECLARE @FAClassificationID			INT					DECLARE @FAGroupID					INT					
	DECLARE @FACategoryID				INT					DECLARE @CategoryValidation			BIT
	DECLARE	@AcquisitionAmount			DECIMAL(18,6)
	DECLARE	@YearlyPercentage			DECIMAL(4,2)		DECLARE	@DepreciationYears			DECIMAL(4,2)
	DECLARE	@ManualDepreciation			BIT					DECLARE @EquipmentID				INT
	DECLARE @Barcode					VARCHAR(255)
	DECLARE	@GetDate					DATE				DECLARE	@ItemsCount					INT				
	DECLARE @ServiceEveryDays			INT					DECLARE @LastServiceDate			DATE
	DECLARE	@AccountJournalTransID		INT
	
	DECLARE	@TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)		
	
	SELECT	@FAID					= ID								, @FACode				= Code								,
			@FAStatusID				= FAStatusID						, @EquipmentID			= EquipmentID						,
			@AcquisitionDate		= CONVERT(DATE , AcquisitionDate)	, @AtServiceDate		= CONVERT(DATE , AtServiceDate	)	,
			@FAClassificationID		= FAClassificationID				, @FAGroupID			= FAGroupID							, 
			@FACategoryID			= FACategoryID						, @Barcode				= Barcode							,
			@AcquisitionAmount		= AcquisitionAmount					, --@AdditionAmount		= AdditionAmount					,
			@YearlyPercentage		= YearlyPercentage					, @DepreciationYears	= DepreciationYears					,
			@ManualDepreciation		= ISNULL(ManualDepreciation , 0)	, @ItemsCount			= ItemsCount						,
			@ServiceEveryDays		= ServiceEveryDays					, @LastServiceDate		= LastServiceDate							
		FROM FATable 
	WHERE ID = @ID

	IF ISNULL(@EquipmentID,0) > 0
	BEGIN 
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Equipment Already Defined For This Fixed Assets'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'المعدات بالفعل معرفه لهذه الأصول الثابتة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END 

	SET @DescriptionEn = 'Equipment For Fixed Assets ID : '+ CONVERT(VARCHAR(10) , @ID)

	SET @DescriptionAr = Convert(VARCHAR,@ID) +'عدة للاصل الثابت رقم '

	INSERT INTO ServiceEquipments
		(	CompanyID				, StatusID				, EquipmentTypeID			, EquipmentGroupID		, CustID				, 
			DealerCustID			, DealerInvoiceNo		, DealerInvoiceDate			, FAID					, ProductID				, 
			Barcode					, SN					, DescriptionEn				, DescriptionAr			, WarrantyMonthPeriod	, 
            Address					, ServiceEveryDays		, LastServiceDate			, ServiceContractID		, CreatedUser			, 
			CreatedDate				, Note					)
	VALUES
		(	@CompanyID				, 'Active'				, 'Asset'					, 1						, NULL					,
			NULL					, NULL					, NULL						, @ID					, NULL					,
			@Barcode				, NULL					, @DescriptionEn			, @DescriptionAr		, NULL					,
			NULL					, @ServiceEveryDays		, @LastServiceDate			, NULL					, @UserID				,
			GETDATE()				, NULL					)

	SET @EquipmentID = SCOPE_IDENTITY()

	UPDATE FATable
		SET EquipmentID = @EquipmentID
	WHERE ID = @ID
	
END



-- SQL_STORED_PROCEDURE FATable_Delete
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATable_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransCount				INT			DECLARE	@ErrorMessage				VARCHAR(250)	
	
	SET @TransCount = 0
	
	SELECT @TransCount = COUNT(ID)
		FROM AccountJournalTrans
	WHERE AccountID		= @ID
	  AND AccountTypeID	= 'FA'

	IF ISNULL(@TransCount , 0) > 0 
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'This FA Account Is Used In The Journal Account'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'هذا الحساب مستخدم فى حساب القيود اليومية'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	DELETE FATable
		WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE FATransferRpt_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATransferRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID					VARCHAR(50)
	DECLARE @FromDate						DATE				DECLARE @ToDate							DATE

	DECLARE	@FromCompanies					VARCHAR(250)		
	DECLARE @FromCompaniesDescriptionEn		VARCHAR(MAX)		DECLARE @FromCompaniesDescriptionAr		VARCHAR(MAX)

	DECLARE	@ToCompanies					VARCHAR(250)		
	DECLARE @ToCompaniesDescriptionEn		VARCHAR(MAX)		DECLARE @ToCompaniesDescriptionAr		VARCHAR(MAX)
	
	DECLARE @FAClassifications				VARCHAR(250)
	DECLARE @FAClassificationsDescriptionEn	VARCHAR(MAX)		DECLARE @FAClassificationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FAGroups						VARCHAR(250)
	DECLARE @FAGroupsDescriptionEn			VARCHAR(MAX)		DECLARE @FAGroupsDescriptionAr			VARCHAR(MAX)				
	
	DECLARE @FACategories					VARCHAR(250)
	DECLARE @FACategoriesDescriptionEn		VARCHAR(MAX)		DECLARE @FACategoriesDescriptionAr		VARCHAR(MAX)

	DECLARE @FAs							VARCHAR(250)
	DECLARE @FAsDescriptionEn				VARCHAR(MAX)		DECLARE @FAsDescriptionAr				VARCHAR(MAX)					
	
	DECLARE @FAStatus						VARCHAR(250)
	DECLARE @FAStatusDescriptionEn			VARCHAR(MAX)		DECLARE @FAStatusDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @FromSites						VARCHAR(250)
	DECLARE @FromSitesDescriptionEn			VARCHAR(MAX)		DECLARE @FromSitesDescriptionAr			VARCHAR(MAX)

	DECLARE @ToSites						VARCHAR(250)
	DECLARE @ToSitesDescriptionEn			VARCHAR(MAX)		DECLARE @ToSitesDescriptionAr			VARCHAR(MAX)
	
	DECLARE @FromStores						VARCHAR(250)
	DECLARE @FromStoresDescriptionEn		VARCHAR(MAX)		DECLARE @FromStoresDescriptionAr		VARCHAR(MAX)
	
	DECLARE @ToStores						VARCHAR(250)
	DECLARE @ToStoresDescriptionEn			VARCHAR(MAX)		DECLARE @ToStoresDescriptionAr			VARCHAR(MAX)					
	
	DECLARE @FromLocations					VARCHAR(250)
	DECLARE @FromLocationsDescriptionEn		VARCHAR(MAX)		DECLARE @FromLocationsDescriptionAr		VARCHAR(MAX)

	DECLARE @ToLocations					VARCHAR(250)
	DECLARE @ToLocationsDescriptionEn		VARCHAR(MAX)		DECLARE @ToLocationsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @FromOrganizations				VARCHAR(250)
	DECLARE @FromOrganizationsDescriptionEn	VARCHAR(MAX)		DECLARE @FromOrganizationsDescriptionAr	VARCHAR(MAX)

	DECLARE @ToOrganizations				VARCHAR(250)
	DECLARE @ToOrganizationsDescriptionEn	VARCHAR(MAX)		DECLARE @ToOrganizationsDescriptionAr	VARCHAR(MAX)
	
	DECLARE @FromProjects					VARCHAR(250)
	DECLARE @FromProjectsDescriptionEn		VARCHAR(MAX)		DECLARE @FromProjectsDescriptionAr		VARCHAR(MAX)

	DECLARE @ToProjects						VARCHAR(250)
	DECLARE @ToProjectsDescriptionEn		VARCHAR(MAX)		DECLARE @ToProjectsDescriptionAr		VARCHAR(MAX)
	
	DECLARE @FromEmployees					VARCHAR(250)
	DECLARE @FromEmployeesDescriptionEn		VARCHAR(MAX)		DECLARE @FromEmployeesDescriptionAr		VARCHAR(MAX)

	DECLARE @ToEmployees					VARCHAR(250)
	DECLARE @ToEmployeesDescriptionEn		VARCHAR(MAX)		DECLARE @ToEmployeesDescriptionAr		VARCHAR(MAX)
		

	UPDATE FATransferRpt
		SET CompanyID = @CompanyID
	WHERE ID = @ID

	SELECT	@PeriodRangeID			= PeriodRangeID				,
			@FromDate				= FromDate					, @ToDate				= ToDate				,	
			@FromCompanies			= FromCompanies				, @ToCompanies			= ToCompanies			,
			@FAClassifications		= FAClassifications			, @FAGroups				= FAGroups				, 
			@FACategories			= FACategories				, @FAs					= FAs					, 
			@FAStatus				= FAStatus					,
			@FromSites				= FromSites					, @ToSites				= ToSites				, 
			@FromStores				= FromStores				, @ToStores				= ToStores				,
			@FromLocations			= FromLocations				, @ToLocations			= ToLocations			,
			@FromOrganizations		= FromOrganizations			, @ToOrganizations		= ToOrganizations		,
			@FromProjects			= FromProjects				, @ToProjects			= ToProjects			,
			@FromEmployees			= FromEmployees				, @ToEmployees			= ToEmployees			
		FROM  FATransferRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN

		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID)

	END

	-- Delete Temp Table
	DELETE FROM FATransferTemp
		WHERE RptID = @ID  


		--### @FromCompanies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #FromCompanies
		FROM Sys_CompanyInfo
	WHERE ISNULL(@FromCompanies , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FromCompanies , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FromCompanies , '') = ''
	BEGIN

		SET @FromCompanies				= NULL
		SET @FromCompaniesDescriptionEn = 'All'
		SET @FromCompaniesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FromCompaniesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FromCompanies
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FromCompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FromCompanies
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--### @ToCompanies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #ToCompanies
		FROM Sys_CompanyInfo
	WHERE ISNULL(@ToCompanies , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ToCompanies , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ToCompanies , '') = ''
	BEGIN

		SET @ToCompanies				= NULL
		SET @ToCompaniesDescriptionEn = 'All'
		SET @ToCompaniesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ToCompaniesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #ToCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ToCompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #ToCompanies
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @FAClassifications
	SELECT @ID AS ID , ID AS FAClassificationID , DescriptionEn , DescriptionAr INTO #FAClassifications
		FROM FAClassifications
	WHERE ISNULL(@FAClassifications , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAClassifications , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAClassifications , '') = ''
	BEGIN

		SET @FAClassifications				= NULL
		SET @FAClassificationsDescriptionEn = 'All'
		SET @FAClassificationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAClassificationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAClassificationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FAClassifications
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### FAGroups
	SELECT @ID AS ID , ID AS FAGroupID , DescriptionEn , DescriptionAr INTO #FAGroups
		FROM FAGroups
	WHERE ISNULL(@FAGroups , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAGroups , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAGroups , '') = ''
	BEGIN

		SET @FAGroups				= NULL
		SET @FAGroupsDescriptionEn	= 'All'
		SET @FAGroupsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAGroupsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAGroupsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAGroups
											ORDER BY DescriptionEn
											FOR XML PATH(''))	
	END


	--### @FACategories
	SELECT @ID AS ID , ID AS FACategoryID , DescriptionEn , DescriptionAr INTO #FACategories
		FROM FACategories
	WHERE ISNULL(@FACategories , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FACategories , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FACategories , '') = ''
	BEGIN

		SET @FACategories				= NULL
		SET @FACategoriesDescriptionEn = 'All'
		SET @FACategoriesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FACategoriesDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FACategoriesDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FACategories
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END
	
	--### FAs
	SELECT @ID AS ID , ID AS FAID , DescriptionEn , DescriptionAr INTO #FAs
		FROM FATable
	WHERE ISNULL(@FAs , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAs , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FAs , '') = ''
	BEGIN

		SET @FAs				= NULL
		SET @FAsDescriptionEn	= 'All'
		SET @FAsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @FAsDescriptionEn = (SELECT DescriptionEn + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAsDescriptionAr = (SELECT DescriptionAr + ' , '
											FROM #FAs
										ORDER BY DescriptionEn
										FOR XML PATH(''))
		
	END
	
	--### FAStatus
	SELECT @ID AS ID , ID AS FAStatusID , DescriptionEn , DescriptionAr INTO #FAStatus
		FROM FAStatus
	WHERE ISNULL(@FAStatus , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FAStatus , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@FAStatus , '') = ''
	BEGIN

		SET @FAStatus				= NULL
		SET @FAStatusDescriptionEn	= 'All'
		SET @FAStatusDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FAStatusDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FAStatusDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FAStatus
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END
	
	--### @FromSites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #FromSites
		FROM InvSites
	WHERE ISNULL(@FromSites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FromSites , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FromSites , '') = ''
	BEGIN

		SET @FromSites				= NULL
		SET @FromSitesDescriptionEn = 'All'
		SET @FromSitesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FromSitesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FromSites
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FromSitesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FromSites
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @ToSites
	SELECT @ID AS ID , ID AS SiteID , DescriptionEn , DescriptionAr INTO #ToSites
		FROM InvSites
	WHERE ISNULL(@ToSites , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ToSites , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ToSites , '') = ''
	BEGIN

		SET @ToSites				= NULL
		SET @ToSitesDescriptionEn = 'All'
		SET @ToSitesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ToSitesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #ToSites
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ToSitesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #ToSites
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @FromStores
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #FromStores
		FROM InvStores
	WHERE ISNULL(@FromStores , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FromStores , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FromStores , '') = ''
	BEGIN

		SET @FromStores					= NULL
		SET @FromStoresDescriptionEn	= 'All'
		SET @FromStoresDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FromStoresDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FromStores
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FromStoresDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FromStores
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

		--### @ToStores
	SELECT @ID AS ID , ID AS StoreID , DescriptionEn , DescriptionAr INTO #ToStores
		FROM InvStores
	WHERE ISNULL(@ToStores , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ToStores , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ToStores , '') = ''
	BEGIN

		SET @ToStores				= NULL
		SET @ToStoresDescriptionEn	= 'All'
		SET @ToStoresDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ToStoresDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #ToStores
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ToStoresDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #ToStores
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END
	
	--### @FromOrganizations
	SELECT @ID AS ID , ID AS OrgID , DescriptionEn , DescriptionAr INTO #FromOrganizations
		FROM HrOrganizations
	WHERE ISNULL(@FromOrganizations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FromOrganizations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FromOrganizations , '') = ''
	BEGIN

		SET @FromOrganizations				= NULL
		SET @FromOrganizationsDescriptionEn = 'All'
		SET @FromOrganizationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FromOrganizationsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #FromOrganizations
													ORDER BY DescriptionEn
													FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FromOrganizationsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #FromOrganizations
													ORDER BY DescriptionEn
													FOR XML PATH(''))

	END

	--### @ToOrganizations
	SELECT @ID AS ID , ID AS OrgID , DescriptionEn , DescriptionAr INTO #ToOrganizations
		FROM HrOrganizations
	WHERE ISNULL(@ToOrganizations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ToOrganizations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ToOrganizations , '') = ''
	BEGIN

		SET @ToOrganizations			= NULL
		SET @ToOrganizationsDescriptionEn = 'All'
		SET @ToOrganizationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ToOrganizationsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #ToOrganizations
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ToOrganizationsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #ToOrganizations
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--### @FromLocations
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #FromLocations
		FROM FALocations
	WHERE ISNULL(@FromLocations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FromLocations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FromLocations , '') = ''
	BEGIN

		SET @FromLocations				= NULL
		SET @FromLocationsDescriptionEn = 'All'
		SET @FromLocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FromLocationsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FromLocations
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FromLocationsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FromLocations
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--### @ToLocations
	SELECT @ID AS ID , ID AS LocationID , DescriptionEn , DescriptionAr INTO #ToLocations
		FROM FALocations
	WHERE ISNULL(@ToLocations , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ToLocations , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ToLocations , '') = ''
	BEGIN

		SET @ToLocations				= NULL
		SET @ToLocationsDescriptionEn = 'All'
		SET @ToLocationsDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ToLocationsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #ToLocations
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ToLocationsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #ToLocations
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @FromProjects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #FromProjects
		FROM ProjectTable
	WHERE ISNULL(@FromProjects , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@FromProjects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@FromProjects , '') = ''
	BEGIN

		SET @FromProjects				= NULL
		SET @FromProjectsDescriptionEn	= 'All'
		SET @FromProjectsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FromProjectsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #FromProjects
												ORDER BY DescriptionEn
												FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FromProjectsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #FromProjects
												ORDER BY DescriptionEn
												FOR XML PATH(''))

	END

	--### @ToProjects
	SELECT @ID AS ID , ID AS ProjectID , DescriptionEn , DescriptionAr INTO #ToProjects
		FROM ProjectTable
	WHERE ISNULL(@ToProjects , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ToProjects , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ToProjects , '') = ''
	BEGIN

		SET @ToProjects					= NULL
		SET @ToProjectsDescriptionEn	= 'All'
		SET @ToProjectsDescriptionAr	= 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ToProjectsDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #ToProjects
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ToProjectsDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #ToProjects
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	--### @FromEmployees
	SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #FromEmployees
		FROM HrEmpTable
	WHERE @FromEmployees LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @FromEmployees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @FromEmployees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @FromEmployees LIKE			CONVERT(VARCHAR(10) , ID)

	IF ISNULL(@FromEmployees , '') = ''
	BEGIN
		SET @FromEmployees				= NULL
		SET @FromEmployeesDescriptionEn = 'All'
		SET @FromEmployeesDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @FromEmployeesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #FromEmployees
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @FromEmployeesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #FromEmployees
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

		--### @ToEmployees
	SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #ToEmployees
		FROM HrEmpTable
	WHERE ISNULL(@ToEmployees , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ToEmployees , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@ToEmployees , '') = ''
	BEGIN

		SET @ToEmployees				= NULL
		SET @ToEmployeesDescriptionEn = 'All'
		SET @ToEmployeesDescriptionAr = 'الكل'

	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @ToEmployeesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #ToEmployees
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @ToEmployeesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #ToEmployees
											ORDER BY DescriptionEn
											FOR XML PATH(''))

	END

	-- Update Rpt Table
	--UPDATE FATransferRpt
	--	SET FAGroupsDescriptionEn		= FAG.DescriptionEn		, FAGroupsDescriptionAr		= FAG.DescriptionAr		,
	--		FADescriptionEn				= FAT.DescriptionEn		, FADescriptionAr			= FAT.DescriptionAr		,
	--		FromCompanyDescriptionEn	= SysC_F.DescriptionEn	, FromCompanyDescriptionAr	= SysC_F.DescriptionAr	,
	--		ToCompanyDescriptionEn		= SysC_T.DescriptionEn	, ToCompanyDescriptionAr	= SysC_T.DescriptionAr	,
	--		FromSiteDescriptionEn		= SI_F.DescriptionEn	, FromSiteDescriptionAr		= SI_F.DescriptionAr	,
	--		FromSiteCode				= SI_F.Code				, 
	--		ToSiteDescriptionEn			= SI_T.DescriptionEn	, ToSiteDescriptionAr		= SI_T.DescriptionAr	,
	--		ToSiteCode					= SI_T.Code				,
	--		FromStoreDescriptionEn		= ST_F.DescriptionEn	, FromStoreDescriptionAr	= ST_F.DescriptionAr	,
	--		FromStoreCode				= ST_F.Code				,
	--		ToStoreDescriptionEn		= ST_T.DescriptionEn	, ToStoreDescriptionAr		= ST_T.DescriptionAr	,
	--		ToStoreCode					= ST_T.Code				,
	--		FromProjectDescriptionEn	= PT_F.DescriptionEn	, FromProjectDescriptionAr	= PT_F.DescriptionAr	, 
	--		FromProjectCode				= PT_F.Code				,
	--		ToProjectDescriptionEn		= PT_T.DescriptionEn	, ToProjectDescriptionAr	= PT_T.DescriptionAr	, 
	--		ToProjectCode				= PT_T.Code				,
	--		FromEmpDescriptionEn		= HRET_F.FullNameEn		, FromEmpDescriptionAr		= HRET_F.FullNameAr		,
	--		FromEmpCode					= HRET_F.Code			,
	--		ToEmpDescriptionEn			= HRET_T.FullNameEn		, ToEmpDescriptionAr		= HRET_T.FullNameAr		,
	--		ToEmpCode					= HRET_T.Code				
	--	FROM FATransferRpt			AS FATR												LEFT OUTER JOIN
	--				FATable			AS FAT		ON FATR.FAID			= FAT.ID		LEFT OUTER JOIN
	--				FAGroups		AS FAG		ON FATR.FAGroupID		= FAG.ID		LEFT OUTER JOIN
	--				Sys_CompanyInfo AS SysC_F	ON FATR.FromCompanyID	= SysC_F.ID		LEFT OUTER JOIN
	--				InvSites		AS SI_F		ON FATR.FromSiteID		= SI_F.ID		LEFT OUTER JOIN
	--				InvStores		AS ST_F		ON FATR.FromStoreID		= ST_F.ID		LEFT OUTER JOIN
	--				ProjectTable	AS PT_F		ON FATR.FromProjectID	= PT_F.ID		LEFT OUTER JOIN
	--				HrEmpTable		AS HRET_F	ON FATR.FromEmpID		= HRET_F.ID		LEFT OUTER JOIN
	--				Sys_CompanyInfo AS SysC_T	ON FATR.ToCompanyID		= SysC_T.ID		LEFT OUTER JOIN
	--				InvSites		AS SI_T		ON FATR.ToSiteID		= SI_T.ID		LEFT OUTER JOIN
	--				InvStores		AS ST_T		ON FATR.ToStoreID		= ST_T.ID		LEFT OUTER JOIN
	--				ProjectTable	AS PT_T		ON FATR.ToProjectID		= PT_T.ID		LEFT OUTER JOIN
	--				HrEmpTable		AS HRET_T	ON FATR.ToEmpID			= HRET_T.ID
	--WHERE FATR.ID = @ID


	UPDATE FATransferRpt
		SET FromCompaniesDescriptionEn		= @FromCompaniesDescriptionEn		,
			FromCompaniesDescriptionAr		= @FromCompaniesDescriptionAr		,
			ToCompaniesDescriptionEn		= @ToCompaniesDescriptionEn			,
			ToCompaniesDescriptionAr		= @ToCompaniesDescriptionAr			,
			FAClassificationsDescriptionEn	= @FAClassificationsDescriptionEn	,
			FAClassificationsDescriptionAr	= @FAClassificationsDescriptionAr	,
			FAGroupsDescriptionEn			= @FAGroupsDescriptionEn			,
			FAGroupsDescriptionAr			= @FAGroupsDescriptionAr			,
			FACategoriesDescriptionEn		= @FACategoriesDescriptionEn		,
			FACategoriesDescriptionAr		= @FACategoriesDescriptionAr		,
			FAsDescriptionEn				= @FAsDescriptionEn					,
			FAsDescriptionAr				= @FAsDescriptionAr					,
			FAStatusDescriptionEn			= @FAStatusDescriptionEn			,
			FAStatusDescriptionAr			= @FAStatusDescriptionAr			,
			FromSitesDescriptionEn			= @FromSitesDescriptionEn			, 
			FromSitesDescriptionAr			= @FromSitesDescriptionAr			, 
			ToSitesDescriptionEn			= @ToSitesDescriptionEn				, 
			ToSitesDescriptionAr			= @ToSitesDescriptionAr				, 
			FromStoresDescriptionEn			= @FromStoresDescriptionEn			,
			FromStoresDescriptionAr			= @FromStoresDescriptionAr			,
			ToStoresDescriptionEn			= @ToStoresDescriptionEn			,
			ToStoresDescriptionAr			= @ToStoresDescriptionAr			,
			FromLocationsDescriptionEn		= @FromLocationsDescriptionEn		, 
			FromLocationsDescriptionAr		= @FromLocationsDescriptionAr		, 
			ToLocationsDescriptionEn		= @ToLocationsDescriptionEn			, 
			ToLocationsDescriptionAr		= @ToLocationsDescriptionAr			, 
			FromOrganizationsDescriptionEn	= @FromOrganizationsDescriptionEn	, 
			FromOrganizationsDescriptionAr	= @FromOrganizationsDescriptionAr	,
			ToOrganizationsDescriptionEn	= @ToOrganizationsDescriptionEn		, 
			ToOrganizationsDescriptionAr	= @ToOrganizationsDescriptionAr		,
			FromProjectsDescriptionEn		= @FromProjectsDescriptionEn		, 
			FromProjectsDescriptionAr		= @FromProjectsDescriptionAr		, 
			ToProjectsDescriptionEn			= @ToProjectsDescriptionEn			, 
			ToProjectsDescriptionAr			= @ToProjectsDescriptionAr			, 
			FromEmployeesDescriptionEn		= @FromEmployeesDescriptionEn		,
			FromEmployeesDescriptionAr		= @FromEmployeesDescriptionAr		,
			ToEmployeesDescriptionEn		= @ToEmployeesDescriptionEn			,
			ToEmployeesDescriptionAr		= @ToEmployeesDescriptionAr			,
			FromDate						= @FromDate							,
			ToDate							= @ToDate	
	WHERE ID = @ID

	--##### INSERT TRANSFER DATA  #####
	

	INSERT INTO FATransferTemp
		(
			RptID						, CompanyID					, 
			FATransferID				, FATransferTransID			, TransferDate				, 
			FAGroupID					, FAGroupDescriptionEn		, FAGroupDescriptionAr		, 
			FAID						, FADescriptionEn			, FADescriptionAr			,
			FromCompanyID				, FromCompanyDescriptionEn	, FromCompanyDescriptionAr	, 
			FromSiteID					, FromSiteDescriptionEn		, FromSiteDescriptionAr		, 
			FromStoreID					, FromStoreDescriptionEn	, FromStoreDescriptionAr	, 
			FromProjectID				, FromProjectCode			, FromProjectDescriptionEn	, FromProjectDescriptionAr	, 
			FromEmpID					, FromEmpCode				, FromEmpDescriptionEn		, FromEmpDescriptionAr		, 
			ToCompanyID					, ToCompanyDescriptionEn	, ToCompanyDescriptionAr	, 
			ToSiteID					, ToSiteDescriptionEn		, ToSiteDescriptionAr		, 
			ToStoreID					, ToStoreDescriptionEn		, ToStoreDescriptionAr		, 
			ToProjectID					, ToProjectCode				, ToProjectDescriptionEn	, ToProjectDescriptionAr	, 
			ToEmpID						, ToEmpCode					, ToEmpDescriptionEn		, ToEmpDescriptionAr		, 
			DepreciationLastDate		, TotalAcquisition			, TotalDepreciation			, NetBook					)
	SELECT 
			@ID							, @CompanyID				, 
			FATransferID				, FATST.ID					, FATST.TransferDate		, 
			FATST.FAGroupID				, FAG.DescriptionEn			, FAG.DescriptionAr			, 
			FATST.FAID					, FAT.DescriptionEn			, FAT.DescriptionAr			,
			FATST.FromCompanyID			, SysCI_F.DescriptionEn		, SysCI_F.DescriptionAr		, 
			FATST.FromSiteID			, SI_F.DescriptionEn		, SI_F.DescriptionAr		, 
			FATST.FromStoreID			, ST_F.DescriptionEn		, ST_F.DescriptionAr		, 
			FATST.FromProjectID			, PT_F.Code					, PT_F.DescriptionEn		, PT_F.DescriptionAr		, 
			FATST.FromEmpID				, HRET_F.Code				, HRET_F.FullNameEn			, HRET_F.FullNameAr			, 
			FATST.ToCompanyID			, SysCI_T.DescriptionEn		, SysCI_T.DescriptionAr		, 
			FATST.ToSiteID				, SI_T.DescriptionEn		, SI_T.DescriptionAr		, 
			FATST.ToStoreID				, ST_T.DescriptionEn		, ST_T.DescriptionAr		, 
			FATST.ToProjectID			, PT_T.Code					, PT_T.DescriptionEn		, PT_T.DescriptionAr		, 
			FATST.ToEmpID				, HRET_T.Code				, HRET_T.FullNameEn			, HRET_T.FullNameAr			,
			FATST.DepreciationLastDate	, TotalAcquisition			, TotalDepreciation			, NetBook
		FROM FATransferTrans	AS FATST										INNER JOIN
				FATransfers		AS FATS		ON FATS.ID = FATST.FATransferID		LEFT OUTER JOIN
				Sys_CompanyInfo AS SysCI_F	ON FATST.FromCompanyID = SysCI_F.ID	LEFT OUTER JOIN
				Sys_CompanyInfo AS SysCI_T	ON FATST.ToCompanyID = SysCI_T.ID	LEFT OUTER JOIN
				InvSites		AS SI_F		ON FATST.FromSiteID = SI_F.ID		LEFT OUTER JOIN
				InvStores		AS ST_F		ON FATST.FromStoreID = ST_F.ID		LEFT OUTER JOIN
				ProjectTable	AS PT_F		ON FATST.FromProjectID = PT_F.ID	LEFT OUTER JOIN
				HrEmpTable		AS HRET_F	ON FATST.FromEmpID = HRET_F.ID		LEFT OUTER JOIN
				InvSites		AS SI_T		ON FATST.ToSiteID = SI_T.ID			LEFT OUTER JOIN
				InvStores		AS ST_T		ON FATST.ToStoreID = ST_T.ID		LEFT OUTER JOIN
				ProjectTable	AS PT_T		ON FATST.ToProjectID = PT_T.ID		LEFT OUTER JOIN
				HrEmpTable		AS HRET_T	ON FATST.ToEmpID = HRET_T.ID		LEFT OUTER JOIN
				FATable			AS FAT		ON FATST.FAID = FAT.ID				LEFT OUTER JOIN
				FAGroups		AS FAG		ON FATST.FAGroupID = FAG.ID
	WHERE CONVERT( DATE , FATST.TransferDate )	>=	CONVERT( DATE				, @FromDate	)
	  AND CONVERT( DATE , FATST.TransferDate )	<=	CONVERT( DATE				, @ToDate	)
	  AND (@FromCompanies				IS NULL 
			OR FATST.FromCompanyID		IN (SELECT #FromCompanies.CompanyID					FROM #FromCompanies		WHERE ID = @ID))
	  AND (@ToCompanies					IS NULL 
			OR FATST.ToCompanyID		IN (SELECT #ToCompanies.CompanyID					FROM #ToCompanies		WHERE ID = @ID))
	  AND (@FAClassifications			IS NULL
			OR FAT.FAClassificationID	IN (SELECT #FAClassifications.FAClassificationID	FROM #FAClassifications WHERE ID = @ID))
	  AND (@FAGroups					IS NULL 
			OR FATST.FAGroupID			IN (SELECT #FAGroups.FAGroupID						FROM #FAGroups			WHERE ID = @ID))
	  AND (@FACategories				IS NULL
			OR FAT.FACategoryID			IN (SELECT #FACategories.FACategoryID				FROM #FACategories		WHERE ID = @ID))
	  AND (@FAs							IS NULL
			OR FATST.FAID				IN (SELECT #FAs.FAID								FROM #FAs				WHERE ID = @ID))
	  AND (@FAStatus					IS NULL
			OR FATST.FAStatusID			IN (SELECT #FAStatus.FAStatusID						FROM #FAStatus			WHERE ID = @ID))
	  AND (@FromSites					IS NULL
			OR FATST.FromSiteID			IN (SELECT #FromSites.SiteID						FROM #FromSites			WHERE ID = @ID))
	  AND (@ToSites						IS NULL
			OR FATST.ToSiteID			IN (SELECT #ToSites.SiteID							FROM #ToSites			WHERE ID = @ID))
	  AND ( @FromStores					IS NULL
			OR FATST.FromStoreID		IN (SELECT #FromStores.StoreID						FROM #FromStores		WHERE ID = @ID))
	  AND ( @ToStores					IS NULL
			OR FATST.ToStoreID			IN (SELECT #ToStores.StoreID						FROM #ToStores			WHERE ID = @ID))
	  AND ( @FromOrganizations			IS NULL
			OR FAT.OrgID				IN (SELECT #FromOrganizations.OrgID					FROM #FromOrganizations	WHERE ID = @ID))
	  AND ( @ToOrganizations			IS NULL
			OR FAT.OrgID				IN (SELECT #ToOrganizations.OrgID					FROM #ToOrganizations	WHERE ID = @ID))
	  AND ( @FromLocations				IS NULL
			OR FAT.FALocationID			IN (SELECT #FromLocations.LocationID				FROM #FromLocations		WHERE ID = @ID))
	  AND ( @ToLocations				IS NULL
			OR FAT.FALocationID			IN (SELECT #ToLocations.LocationID					FROM #ToLocations		WHERE ID = @ID))
	  AND ( @FromProjects				IS NULL
			OR FATST.FromProjectID		IN (SELECT #FromProjects.ProjectID					FROM #FromProjects		WHERE ID = @ID))
	  AND ( @ToProjects					IS NULL
			OR FATST.ToProjectID		IN (SELECT #ToProjects.ProjectID					FROM #ToProjects		WHERE ID = @ID))
	  AND ( @FromEmployees				IS NULL
			OR FATST.FromEmpID			IN (SELECT #FromEmployees.EmpID						FROM #FromEmployees		WHERE ID = @ID))
	  AND ( @ToEmployees				IS NULL
			OR FATST.ToEmpID			IN (SELECT #ToEmployees.EmpID						FROM #ToEmployees		WHERE ID = @ID))

END



-- SQL_STORED_PROCEDURE FATransfers_Clear
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATransfers_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FATransferID					INT						DECLARE	@Code							VARCHAR(50)				
	DECLARE @TransferDate					DATE					DECLARE	@TransferStatusID				VARCHAR(50)				

	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @DescriptionAr					VARCHAR(250)
	DECLARE @FAID							INT						DECLARE @FAGroupID						INT	
	DECLARE @FromCompanyID					INT						DECLARE @ToCompanyID					INT	
	DECLARE @FromSiteID						INT						DECLARE @ToSiteID						INT	
	DECLARE @FromStoreID					INT						DECLARE @ToStoreID						INT	
	DECLARE @FromProjectID					INT						DECLARE @ToProjectID					INT	
	DECLARE @FromEmpID						INT						DECLARE @ToEmpID						INT	
	DECLARE @LedgerVoucherID				INT						
		
	DECLARE @FAStatusID						VARCHAR(50)				
	DECLARE	@TotalAcquisition				DECIMAL(18,6)			DECLARE	@AccumulatedDepreciation		DECIMAL(18,6)
	DECLARE	@NetBook						DECIMAL(18,6)			DECLARE	@ProfitLoss						DECIMAL(18,6)					
	DECLARE	@AcquisitionAmount				DECIMAL(18,6)			DECLARE	@AccumulatedAdditions			DECIMAL(18,6)
	DECLARE @DepreciationLastDate			DATE
	
	DECLARE @ErrorMessage					VARCHAR(250)
	


	SELECT	@FATransferID		= ID					, @Code					= Code					, 
			@TransferStatusID	= TransferStatusID		, @TransferDate			= TransferDate			,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr		= DescriptionAr			,
			@FAID				= FAID					, @FAGroupID			= FAGroupID				,
			@FromCompanyID		= FromCompanyID			, @ToCompanyID			= ToCompanyID			,
			@FromSiteID			= FromSiteID			, @ToSiteID				= ToSiteID				,
			@FromStoreID		= FromStoreID			, @ToStoreID			= ToStoreID				,
			@FromProjectID		= FromProjectID			, @ToProjectID			= ToProjectID			,
			@FromEmpID			= FromEmpID				, @ToEmpID				= ToEmpID				,
			@LedgerVoucherID	= LedgerVoucherID
		FROM  FATransfers
	WHERE ID = @ID

	IF @TransferStatusID = 'Fetched'
	BEGIN

		DELETE FROM FATransferTrans
			WHERE FATransferID = @ID

		UPDATE FATransfers
			SET TransferStatusID = 'Created'
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Statuse Must Be Fetched'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة يجب أن تكون مجلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE FATransfers_Create
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATransfers_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FATransferID							INT	
	DECLARE @FATransfersSeqID						INT						DECLARE	@TransferStatusID						VARCHAR(50)
	DECLARE	@Code									VARCHAR(50)				DECLARE @TransferDate							DATE
	
	DECLARE @FAID									INT						DECLARE	@FAStatusID								VARCHAR(50)				
	DECLARE	@FATransferTransID						INT

	DECLARE	@StopDepreciationFlag					BIT						DECLARE @DepreciationLastDate					DATE
	DECLARE @AtServiceDate							DATE

	DECLARE	@NetBookAmount							DECIMAL(18,6)			DECLARE	@MinimumValue							DECIMAL(18,6)
	DECLARE @AutomaticDepreciation					BIT

	DECLARE @ValidateCheck							BIT						DECLARE @ValidateNote							VARCHAR(250)
	
	DECLARE	@TransCount								INT						DECLARE @ErrorMessage							VARCHAR(250)	

	SELECT	@FATransferID			= ID				, @Code					= Code				,
			@TransferStatusID		= TransferStatusID	, @TransferDate			= TransferDate				
		FROM  FATransfers
	WHERE ID = @ID
	
	SELECT	@MinimumValue			= ISNULL(MinimumValue			, 0)	,
			@AutomaticDepreciation	= ISNULL(AutomaticDepreciation	, 0)
		FROM FAParameter
	WHERE ID = 1

	IF @TransferStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @FATransfersSeqID = FATransfersSeqID 
				FROM FAParameter
			WHERE ID = 1
				
			IF @FATransfersSeqID IS NULL 
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Fixed Asset Transfer ID Sequence Is Not Defined In Fixed Asset Parameter'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم تحويل الاصول الثابتة غير معرف فى متغيرات الاصول الثابته'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
					
			EXECUTE SysSequences_GenerateSequence	@FATransfersSeqID	, 
													@CompanyID			, @TransferDate			, 
													@Code OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE FATransfers
				SET Code = @Code
			WHERE ID = @ID
		
		END
	END

	ELSE IF @TransferStatusID = 'Fetched'
	BEGIN
		
		--####### Update Data in FATransferTrans #######
		UPDATE FATT
			SET FATT.FAStatusID				= FA.FAStatusID					,
				FATT.DepreciationLastDate	= FA.DepreciationLastDate		,
				FATT.TotalAcquisition		= FA.AcquisitionAmount			,
				FATT.TotalDepreciation		= FA.AccumulatedDepreciation	,
				FATT.NetBook				= FA.NetBookAmount
			FROM FATransferTrans FATT INNER JOIN FATable FA ON FATT.FAID = FA.ID
		WHERE FATT.FATransferID	= @FATransferID

		--####### Validate Data in FATransferTrans #######
		DECLARE FATransferTrans CURSOR FOR  
			SELECT	FATT.ID					, FATT.FAID					,
					FATT.FAStatusID			, FATT.DepreciationLastDate	, FA.AtServiceDate	,
					FA.StopDepreciationFlag	, FATT.NetBook
				FROM FATransferTrans FATT
						INNER JOIN FATable FA ON FA.ID = FATT.FAID
					WHERE FATransferID = @FATransferID

		OPEN FATransferTrans
		
		FETCH NEXT FROM FATransferTrans INTO	@FATransferTransID		, @FAID					, 
												@FAStatusID				, @DepreciationLastDate	, @AtServiceDate	,
												@StopDepreciationFlag	, @NetBookAmount

		WHILE @@FETCH_STATUS = 0   
		BEGIN

			SET @ValidateCheck	= 1
			SET @ValidateNote	= ''

			IF @FAStatusID NOT IN ('Acquired' , 'Depreciated')
			BEGIN
			
				SET @ErrorMessage	= ' FA Status must be Acquired or Depreciated, Status is : '	+ @FAStatusID
				
				IF @LanguageID = 2
					SET @ErrorMessage	= 'حالة الاصل الثابت يجب ان تكون مكتسبة او مهلكة : '		+ @FAStatusID

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)
						
			END

			IF CONVERT(DATE , @TransferDate)	<> ISNULL(DATEADD(DAY , 1 , CONVERT(DATE , @DepreciationLastDate)) , CONVERT(DATE , @AtServiceDate))
				AND @MinimumValue				< @NetBookAmount
				AND @AutomaticDepreciation		= 0
				AND @StopDepreciationFlag		= 0
			BEGIN

				SET @ErrorMessage	= 'Last depreciation date must be less than the transfer date by one day '

				IF @LanguageID = 2
					SET @ErrorMessage	= 'تاريخ اخر اهلاك يجب ان يكون اقل من تاريخ النقل بيوم واحد'

				SET @ValidateCheck	= 0
				SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

			END

			--IF @DepreciationLastDate IS NULL 
			--	OR (CONVERT(DATE , @TransferDate) <> DATEADD(DAY , 1 , CONVERT(DATE , @DepreciationLastDate))
			--		AND @MinimumValue < @NetBookAmount)
			--BEGIN
			
			--	IF @LanguageID = 1
			--		SET @ErrorMessage	= ' Last depreciation date must be less than the addition date by one day '
			--	ELSE IF @LanguageID = 2
			--		SET @ErrorMessage	= 'تاريخ اخر اهلاك يجب ان يكون اقل من تاريخ الاضافه بيوم واحد'

			--	SET @ValidateCheck	= 0
			--	SET @ValidateNote	= @ValidateNote + @ErrorMessage	+ CHAR(13)+ CHAR(10)

			--END

			UPDATE FATransferTrans
				SET	ValidateCheck	= @ValidateCheck	,
					ValidateNote	= @ValidateNote		
			WHERE ID = @FATransferTransID

			FETCH NEXT FROM FATransferTrans INTO	@FATransferTransID		, @FAID					, 
													@FAStatusID				, @DepreciationLastDate	, @AtServiceDate	,
													@StopDepreciationFlag	, @NetBookAmount

		END   
		CLOSE FATransferTrans   
		DEALLOCATE FATransferTrans

	END

END


-- SQL_STORED_PROCEDURE FATransfers_Delete
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FATransfers_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID

END



-- SQL_STORED_PROCEDURE FATransfers_Fetch
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATransfers_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FATransferID					INT						DECLARE	@Code							VARCHAR(50)				
	DECLARE @TransferDate					DATE					DECLARE	@TransferStatusID				VARCHAR(50)				

	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE @DescriptionAr					VARCHAR(250)
	DECLARE @FAID							INT						DECLARE @FAGroupID						INT	
	DECLARE @FromCompanyID					INT						DECLARE @ToCompanyID					INT	
	DECLARE @FromSiteID						INT						DECLARE @ToSiteID						INT	
	DECLARE @FromStoreID					INT						DECLARE @ToStoreID						INT	
	DECLARE @FromProjectID					INT						DECLARE @ToProjectID					INT	
	DECLARE @FromEmpID						INT						DECLARE @ToEmpID						INT	
	DECLARE @LedgerVoucherID				INT						
		
	DECLARE @FAStatusID						VARCHAR(50)				
	DECLARE	@TotalAcquisition				DECIMAL(18,6)			DECLARE	@AccumulatedDepreciation		DECIMAL(18,6)
	DECLARE	@NetBook						DECIMAL(18,6)			DECLARE	@ProfitLoss						DECIMAL(18,6)					
	DECLARE	@AcquisitionAmount				DECIMAL(18,6)			DECLARE	@AccumulatedAdditions			DECIMAL(18,6)
	DECLARE @DepreciationLastDate			DATE
	
	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT	@FATransferID		= ID					, @Code					= Code					, 
			@TransferStatusID	= TransferStatusID		, @TransferDate			= TransferDate			,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr		= DescriptionAr			,
			@FAID				= FAID					, @FAGroupID			= FAGroupID				,
			@FromCompanyID		= FromCompanyID			, @ToCompanyID			= ToCompanyID			,
			@FromSiteID			= FromSiteID			, @ToSiteID				= ToSiteID				,
			@FromStoreID		= FromStoreID			, @ToStoreID			= ToStoreID				,
			@FromProjectID		= FromProjectID			, @ToProjectID			= ToProjectID			,
			@FromEmpID			= FromEmpID				, @ToEmpID				= ToEmpID				,
			@LedgerVoucherID	= LedgerVoucherID
		FROM  FATransfers
	WHERE ID = @ID

	IF @TransferStatusID = 'Created'
	BEGIN

		INSERT INTO FATransferTrans
			(	CompanyID		, FATransferID			, TransferDate		, FAGroupID					, 
				FAID			, FACode				, DescriptionEn		, DescriptionAr				,
				FromCompanyID	, FromSiteID			, FromStoreID		, FromProjectID				, FromEmpID			, 
				ToCompanyID		, ToSiteID				, ToStoreID			, ToProjectID				, ToEmpID			, 
				FAStatusID		, DepreciationLastDate	, TotalAcquisition	, TotalDepreciation			, NetBook			, 
				ValidateCheck	, Checked				)
		SELECT
				CompanyID		, @FATransferID			, @TransferDate		, FAGroupID					,
				ID				, Code					, DescriptionEn		, DescriptionAr				,
				FACompanyID		, SiteID				, StoreID			, ProjectID					, EmpID				, 
				@ToCompanyID	, @ToSiteID				, @ToStoreID		, @ToProjectID				, @ToEmpID 			, 
				FAStatusID		, DepreciationLastDate	, AcquisitionAmount	, AccumulatedDepreciation	, NetBookAmount		,
				0				, 0
			FROM FATable
		WHERE ID			= ISNULL(@FAID , ID)
		  AND ISNULL(FAGroupID	,0)	= ISNULL(@FAGroupID		, ISNULL(FAGroupID	,0)	)
		  AND ISNULL(FACompanyID,0)	= ISNULL(@FromCompanyID , ISNULL(FACompanyID,0)	)
		  AND ISNULL(SiteID		,0)	= ISNULL(@FromSiteID	, ISNULL(SiteID		,0)	)
		  AND ISNULL(StoreID	,0)	= ISNULL(@FromStoreID	, ISNULL(StoreID	,0)	)
		  AND ISNULL(ProjectID	,0)	= ISNULL(@FromProjectID , ISNULL(ProjectID	,0)	)
		  AND ISNULL(EmpID		,0)	= ISNULL(@FromEmpID		, ISNULL(EmpID		,0)	)
		  AND FAStatusID IN ('Acquired' , 'Depreciated' , 'Full Depreciation')


		UPDATE FATransfers
			SET TransferStatusID = 'Fetched'
		WHERE ID = @ID
	
	END

END



-- SQL_STORED_PROCEDURE FATransfers_FinalApprove
CREATE PROCEDURE [dbo].[FATransfers_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FATransferID				INT					DECLARE	@TransferDate				DATE
	DECLARE @Code						VARCHAR(50)			DECLARE @TransferStatusID			VARCHAR(50)	
	DECLARE @DescriptionAr				VARCHAR(250)		DECLARE @DescriptionEn				VARCHAR(250)
	
	DECLARE	@TransID					INT
	DECLARE @FAID						INT					DECLARE	@FACode						VARCHAR(50)

	DECLARE @FADepreciationID			INT					DECLARE	@MinimumValue				DECIMAL(18,6)
	DECLARE @AutomaticDepreciation		BIT					DECLARE @DepreciationDate			DATE

	DECLARE @ReferenceTableName			VARCHAR(250)		DECLARE @ReferenceTableRecordID		INT

	DECLARE @TransCount					INT					DECLARE @ErrorMessage				VARCHAR(250)		
	
	SELECT	@TransferStatusID	= TransferStatusID	, @TransferDate		= TransferDate		,
			@DescriptionAr		= DescriptionAr		, @DescriptionEn	= DescriptionEn
		FROM FATransfers
	WHERE ID = @ID

	SET	@ReferenceTableName		= 'FATransfers'
	SET	@ReferenceTableRecordID = @ID 
	
	IF  @TransferStatusID = 'Requested'
	BEGIN
			
		SET @TransCount = 0

		SELECT @TransCount = Count(FATT.ID)
			FROM FATransferTrans FATT INNER JOIN FATable FA ON FATT.FAID = FA.ID
		WHERE FATT.FATransferID	= @FATransferID
		  AND FATT.Checked		= 1
		  AND (	 ISNULL(FATT.FAGroupID	,0)			<> ISNULL(FA.FAGroupID		, 0	)
			  OR ISNULL(FATT.FromCompanyID	, 0)	<> ISNULL(FA.FACompanyID	, 0	)
			  OR ISNULL(FATT.FromSiteID		, 0)	<> ISNULL(FA.SiteID			, 0	)
			  OR ISNULL(FATT.FromStoreID	, 0)	<> ISNULL(FA.StoreID		, 0	)
			  OR ISNULL(FATT.FromProjectID	, 0)	<> ISNULL(FA.ProjectID		, 0	)
			  OR ISNULL(FATT.FromEmpID		, 0)	<> ISNULL(FA.EmpID			, 0	)
			  OR ISNULL(FATT.FAStatusID		, '')	<> ISNULL(FA.FAStatusID		, ''))

		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'There is a difference between fixed assets and fixed asset transfer transaction  '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اختلاف بين الاصول الثابتة و حركات نقل الاصول الثابتة  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ###### Selected Transaction Validate #######
		SET @TransCount = 0

		SELECT @TransCount = Count(ID)
			FROM FATransferTrans
		WHERE FATransferID			= @ID
			AND ISNULL(checked , 0)	= 1

		IF @TransCount = 0
		BEGIN
			
			SET @ErrorMessage = ' Not Selected Any Transaction From Transfer Transaction '
			
			IF @LanguageID =2
				SET @ErrorMessage = 'لم يتم أختيار اي حركة من حركات نقل الاصول الثابتة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		-- ###### Selected Transaction Validate #######

		-- ###### Validate Transaction #######
		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FATransferTrans
		WHERE FATransferID	= @FATransferID
		  AND ValidateCheck	= 0
		  AND Checked		= 1
			
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'There are Error in Transaction '  
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		-- ###### Validate Transaction #######

		-- ###### Different companies Validate #######

		SET @TransCount = 0

		SELECT @TransCount = Count(ID)
			FROM FATransferTrans
		WHERE FATransferID	=  @ID
		  AND FromCompanyID	<> ToCompanyID
		  AND Checked		= 1

		IF @TransCount > 0
		BEGIN

			SET @ErrorMessage = ' Under Development '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ###### Different companies Validate #######

		SELECT	@MinimumValue			= MinimumValue						,
				@AutomaticDepreciation	= ISNULL(AutomaticDepreciation, 0)
			FROM FAParameter
		WHERE ID = 1

		IF @AutomaticDepreciation = 1
		BEGIN

			SET @FADepreciationID = NULL
			SET @DepreciationDate = DATEADD(DAY , -1 , CONVERT(DATE , @TransferDate))

			DECLARE FATransferTrans CURSOR FOR
				SELECT  FADST.ID , FADST.FAID , FADST.DescriptionEn , FADST.DescriptionAr
					FROM FATransferTrans FADST
							INNER JOIN FATable FAT ON FAT.ID = FADST.FAID
						WHERE FATransferID					= @ID
						  AND CONVERT(DATE, @TransferDate)	> ISNULL((DATEADD(DAY , 1 , CONVERT(DATE, FAT.DepreciationLastDate))), CONVERT(DATE, FAT.AtServiceDate))
						  AND @MinimumValue					< FAT.NetBookAmount
						  AND FAT.StopDepreciationFlag		= 0

			OPEN FATransferTrans

			FETCH NEXT FROM FATransferTrans INTO @TransID , @FAID , @DescriptionEn , @DescriptionAr

			WHILE @@FETCH_STATUS = 0
			BEGIN

				EXECUTE FADepreciations_CreateAutomatic	@FADepreciationID	OUTPUT	,
														@FAID						, @DepreciationDate			,
														@DescriptionEn				, @DescriptionAr			,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														NULL						, NULL						,
														'FATransfers'				, @ID						,
														'FATransferTrans'			, @TransID	,
														@CompanyID					, @UserID					,
														@LanguageID					, @ErrorMessage		OUTPUT

				FETCH NEXT FROM FATransferTrans INTO @TransID , @FAID , @DescriptionEn , @DescriptionAr

			END

			CLOSE FATransferTrans
			DEALLOCATE FATransferTrans

			IF @FADepreciationID IS NOT NULL
			BEGIN

				EXECUTE FADepreciations_Calculate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FirstApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_Validate		NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID
				EXECUTE FADepreciations_FinalApprove	NULL , @FADepreciationID , @CompanyID , @UserID , @LanguageID

				UPDATE FADST
					SET FADST.FAStatusID							= FA.FAStatusID									,
						FADST.DepreciationLastDate					= FA.DepreciationLastDate						,
						FADST.FAGroupID 							= FA.FAGroupID 									,
						FADST.TotalAcquisition 						= FA.AcquisitionAmount 							,
						FADST.TotalDepreciation 					= FA.AccumulatedDepreciation					,
						FADST.NetBook  								= FA.NetBookAmount
					FROM FATransferTrans FADST 
							INNER JOIN FATable FA ON FADST.FAID = FA.ID
				WHERE FADST.FATransferID = @ID

				EXECUTE FATransfers_Validate NULL , @ID , @CompanyID , @UserID , @LanguageID
			
			END

		END

		DELETE FROM FATransferTrans
			WHERE FATransferID			= @ID
				AND ISNULL(checked , 0)	= 0

		UPDATE FATable
			SET FACompanyID	= ISNULL(FATT.ToCompanyID	, FACompanyID)	, 
				SiteID		= ISNULL(FATT.ToSiteID		, SiteID)		, 
				StoreID		= ISNULL(FATT.ToStoreID		, StoreID)		, 
				ProjectID	= ISNULL(FATT.ToProjectID	, ProjectID)	, 
				EmpID		= ISNULL(FATT.ToEmpID		, EmpID)
		FROM FATable RIGHT OUTER JOIN
				FATransferTrans AS FATT ON FATable.ID = FATT.FAID
		WHERE FATT.FATransferID			= @ID
		  AND ISNULL(FATT.checked , 0)	= 1 
		
		UPDATE FATransfers
			SET TransferStatusID	= 'Transfered'	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FATransfers_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FATransfers_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransferStatusID		VARCHAR(50)

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT @TransferStatusID = TransferStatusID	
		FROM FATransfers
	WHERE ID = @ID

	IF @TransferStatusID = 'Fetched'
	BEGIN
		
		UPDATE FATransfers
			SET TransferStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Must Be Fetched '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مجلوبة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END



-- SQL_STORED_PROCEDURE FATransfers_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FATransfers_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransferStatusID		VARCHAR(50)

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT @TransferStatusID = TransferStatusID	
		FROM FATransfers
	WHERE ID = @ID

	IF @TransferStatusID IN('Fetched','Requested')
	BEGIN
		
		UPDATE FATransfers
			SET TransferStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Fetched or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مجلوبة او مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FATransfers_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[FATransfers_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@TransferStatusID		VARCHAR(50)

	DECLARE @ErrorMessage			VARCHAR(250)

	SELECT @TransferStatusID = TransferStatusID	
		FROM FATransfers
	WHERE ID = @ID

	IF @TransferStatusID IN('Fetched','Requested')
	BEGIN
		
		UPDATE FATransfers
			SET TransferStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Fetched or Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مجلوبة او مطلوبه'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE FATransfers_SelectAll
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATransfers_SelectAll] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FATransferID					INT						DECLARE	@Code							VARCHAR(50)				
	DECLARE @TransferDate					DATE					DECLARE	@TransferStatusID				VARCHAR(50)				
	
	DECLARE @ErrorMessage					VARCHAR(250)


	SELECT	@FATransferID		= ID					,
			@TransferStatusID	= TransferStatusID
		FROM  FATransfers
	WHERE ID = @ID

	IF @TransferStatusID = 'Fetched'
	BEGIN

		UPDATE FATransferTrans
			SET	Checked = 1
		WHERE FATransferID = @FATransferID
	
	END

END



-- SQL_STORED_PROCEDURE FATransfers_Validate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[FATransfers_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @FATransferID					INT
	DECLARE @TransferDate					DATE			DECLARE	@TransferStatusID		VARCHAR(50)	
	DECLARE	@TransCount						INT				DECLARE @ErrorMessage			VARCHAR(250)	

	SELECT	@FATransferID		= ID				,
			@TransferStatusID	= TransferStatusID	, @TransferDate		= TransferDate
		FROM  FATransfers
	WHERE ID = @ID
	
	IF @TransferStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = Count(FATT.ID)
			FROM FATransferTrans FATT INNER JOIN FATable FA ON FATT.FAID = FA.ID
		WHERE FATT.FATransferID	= @FATransferID
		  AND FATT.Checked		= 1
		  AND (	 ISNULL(FATT.FAGroupID	,0)			<> ISNULL(FA.FAGroupID		, 0	)
			  OR ISNULL(FATT.FromCompanyID	, 0)	<> ISNULL(FA.FACompanyID	, 0	)
			  OR ISNULL(FATT.FromSiteID		, 0)	<> ISNULL(FA.SiteID			, 0	)
			  OR ISNULL(FATT.FromStoreID	, 0)	<> ISNULL(FA.StoreID		, 0	)
			  OR ISNULL(FATT.FromProjectID	, 0)	<> ISNULL(FA.ProjectID		, 0	)
			  OR ISNULL(FATT.FromEmpID		, 0)	<> ISNULL(FA.EmpID			, 0	)
			  OR ISNULL(FATT.FAStatusID		, '')	<> ISNULL(FA.FAStatusID		, ''))

		IF @TransCount > 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is a difference between fixed assets and fixed asset transfer transaction  '  
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اختلاف بين الاصول الثابتة و حركات نقل الاصول الثابتة  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ###### Selected Transaction Validate #######
		SET @TransCount = 0

		SELECT @TransCount = Count(ID)
			FROM FATransferTrans
		WHERE FATransferID			= @ID
		  AND ISNULL(checked , 0)	= 1

		IF @TransCount = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Not Selected Any Transaction From Transfer Transaction '
			ELSE IF @LanguageID =2
				SET @ErrorMessage = 'لم يتم أختيار اي حركة من حركات نقل الاصول الثابتة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		-- ###### Selected Transaction Validate #######

		SET @TransCount = 0

		SELECT	@TransCount = Count(ID)
			FROM FATransferTrans
		WHERE FATransferID	= @FATransferID
		  AND ValidateCheck	= 0
		  AND Checked		= 1
			
		IF @TransCount > 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are Error in Transaction '  
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ###### Different companies Validate #######
		SET @TransCount = 0

		SELECT @TransCount = Count(ID)
			FROM FATransferTrans
		WHERE FATransferID	=  @ID
		  AND FromCompanyID <> ToCompanyID

		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = ' Under Development '
			
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ###### Different companies Validate #######
	END
	ELSE
	BEGIN

		SET @ErrorMessage = ' Status Must Be Requested '
		
		IF @LanguageID =2
			SET @ErrorMessage = ' لابد ان تكون الحالة مطلوبة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


