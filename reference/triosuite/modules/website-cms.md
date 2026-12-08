# Triosuite module: Website CMS

Tables: 16 · procedures: 0

## CmsComponentCategories  (rows in demo: 13, SetupTableFlag)
Screens: Cms Component Categories / 
Columns: ID varchar(250) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## CmsComponents  (rows in demo: 11, SetupTableFlag)
Screens: Cms Components / 
Columns: ID int NOT NULL, CompanyID int, LanguageID int, ComponentCategoryID nvarchar(500), LayoutName nvarchar(500), ComponentBody nvarchar(-1), Active bit

## CmsContactUs  (rows in demo: 0)
Screens: Cms Contact Us / 
Columns: ID int NOT NULL, CompanyID int, MessageStatus varchar(20), ContactName varchar(50), CompanyName varchar(50), Email varchar(50), Phone varchar(50), ContactMessage varchar(255), ActionNote varchar(255), CreatedDate datetime, ClosedDate datetime

## CmsLayouts  (rows in demo: 1, SetupTableFlag)
Screens: Cms Layouts / 
Columns: ID int NOT NULL, CompanyID int, LayoutName varchar(250), CmsSiteID int, Note varchar(1000), HeadLinks varchar(-1), ScriptLinks varchar(-1)
Links: CmsSiteID -> CmsSites.ID

## CmsMenuCategories  (rows in demo: 0, MasterTableFlag)
Screens: Cms Menu Categories / 
Columns: ID varchar(255) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## CmsMenuTypes  (rows in demo: 0, MasterTableFlag)
Screens: Cms Menu Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Description varchar(255)

## CmsMenus  (rows in demo: 0, MasterTableFlag)
Screens: Cms Menus / 
Columns: ID int NOT NULL, CompanyID int, MenuTypeID varchar(50), MenuCategoryID int, ParentMenuID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), CalledMenuID int, OpenNewTab bit, Note nvarchar(1000), CreatedUser int, CreatedDate datetime, MenuIconSrc nvarchar(1000)

## CmsNews  (rows in demo: 0)
Screens: Cms News / 
Columns: ID int NOT NULL, CompanyID int, LanguageID int, Published bit, NewsCategoryID int, NewsName nvarchar(510), ShortDescription nvarchar(1000), Permalink nvarchar(510), NewsBody nvarchar(-1), AllowComments bit, StartDate datetime, EndDate datetime, PasswordToAccess nvarchar(1000), Tags nvarchar(1000), FeaturedImage varbinary, NewsImage nvarchar(500), SeoMetaTitle nvarchar(1000), SeoMetaKeywords nvarchar(1000), SeoMetaDescription nvarchar(1000), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## CmsNewsCategories  (rows in demo: 0, MasterTableFlag)
Screens: Cms News Categories / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(1000), FeaturedImage varbinary, Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## CmsPages  (rows in demo: 0, MasterTableFlag)
Screens: Cms Pages / 
Columns: ID int NOT NULL, CompanyID int, LanguageID int, Published bit, PageName nvarchar(510), ShortDescription nvarchar(1000), PageBody nvarchar(-1), IncludeInSiteMap bit, PasswordToAccess nvarchar(1000), Tags nvarchar(1000), FeaturedImage varbinary, SeoMetaTitle nvarchar(1000), SeoMetaKeywords nvarchar(1000), SeoMetaDescription nvarchar(1000), LayoutName nvarchar(200), HeadLinks nvarchar(-1), ScriptLinks nvarchar(-1), PageBodyCss nvarchar(2000), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## CmsParameter  (rows in demo: 1, SetupTableFlag)
Screens: Cms Parameter / 
Columns: ID int NOT NULL, CompanyID int, Languages varchar(50)

## CmsPostCategories  (rows in demo: 0, MasterTableFlag)
Screens: Cms Post Categories / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(1000), FeaturedImage varbinary, Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## CmsPostTags  (rows in demo: 0)
Screens: CmsPostTags / 
Columns: ID int NOT NULL, CompanyID int, PostID int, TagName varchar(255)

## CmsPosts  (rows in demo: 0)
Screens: Cms Posts / 
Columns: ID int NOT NULL, CompanyID int, LanguageID int, Published bit, PostCategoryID int, PostName nvarchar(510), Permalink nvarchar(510), ShortDescription nvarchar(1000), PostBody nvarchar(-1), IncludeInSiteMap bit, AllowComments bit, StartDate datetime, EndDate datetime, PasswordToAccess nvarchar(1000), Tags nvarchar(1000), FeaturedImage varbinary, PostImage nvarchar(500), SeoMetaTitle nvarchar(1000), SeoMetaKeywords nvarchar(1000), SeoMetaDescription nvarchar(1000), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## CmsSites  (rows in demo: 1, SetupTableFlag)
Screens: Cms Sites / 
Columns: ID int NOT NULL, CompanyID int, SiteName varchar(255) NOT NULL, Note varchar(-1), SiteUrl varchar(1000), CreatedUser int, CreatedDate datetime

## CmsSubscribers  (rows in demo: 0)
Screens: CmsSubscribers / 
Columns: ID int NOT NULL, CompanyID int, FullName varchar(255), EmailAddress varchar(255), Mobile varchar(255), CompanyName varchar(255), CreatedDate datetime, SourceNote varchar(255)

## Procedures

