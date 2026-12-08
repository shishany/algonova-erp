# Triosuite module: Gym

Tables: 110 · procedures: 122

## GymAcademies  (rows in demo: 0, MasterTableFlag)
Screens: Academies / الأكاديميات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), AcademyTypeID varchar(50), AcademyStatusID varchar(50), Note nvarchar(510), CreatedUser int, CreatedDate datetime

## GymAcademyStatus  (rows in demo: 4, SetupTableFlag)
Screens: Academy Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## GymAcademyTypes  (rows in demo: 2, SetupTableFlag)
Screens: Academy Types / أنواع الأكاديميات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymAccessGroups  (rows in demo: 2, SetupTableFlag)
Screens: Access Groups / مجموعات سماحية الوصول
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ReferenceCode int, AllowPoolGate bit, Saturday bit, Sunday bit, Monday bit, Tuesday bit, Wednesday bit, Thursday bit, Friday bit, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## GymBooking  (rows in demo: 0)
Screens: Booking / الحجوزات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Code varchar(50), BookingStatusID varchar(50), TransDate datetime, NumberOfSessions int, CustID int, PackageID int, StartDate datetime, EndDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,6), CurrencyID varchar(20), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), DiscountPercentage decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: CustID -> CustTable.ID; PackageID -> GymBookingPackages.ID; BookingStatusID -> GymBookingStatus.ID

## GymBookingLogActions  (rows in demo: 6, SetupTableFlag)
Screens: Booking Log Actions / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## GymBookingLogStatus  (rows in demo: 4, SetupTableFlag)
Screens: Booking Log Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GymBookingLogTrans  (rows in demo: 0)
Screens: Booking Log Trans / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingLogID int, EmpID int, ServiceID int, LocationID int, SessionDate datetime, FromTime datetime, ToTime datetime, ConflictTime bit, ConflictNote nvarchar(500)
Links: BookingID -> GymBooking.ID; BookingLogID -> GymBookingLogs.ID; ServiceID -> GymBookingServices.ID; LocationID -> GymLocations.ID; EmpID -> HrEmpTable.ID

## GymBookingLogs  (rows in demo: 0)
Screens: Booking Logs / سجلات الحجز
Columns: ID int NOT NULL, CompanyID int, BookingID int, LogStatusID varchar(50), LogActionID varchar(50), LogDate datetime, TransDate datetime, NumberOfSessions int, PackageID int, FromTime datetime, ToTime datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime
Links: BookingID -> GymBooking.ID; LogActionID -> GymBookingLogActions.ID; LogStatusID -> GymBookingLogStatus.ID; PackageID -> GymBookingPackages.ID

## GymBookingPackageServiceLocations  (rows in demo: 0)
Screens: Booking Package Locations / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LocationID int, Length decimal(18,3), Width decimal(18,3), PackageServiceID int
Links: PackageServiceID -> GymBookingPackageServices.ID; LocationID -> GymLocations.ID

## GymBookingPackageServices  (rows in demo: 0)
Screens: Booking Package Services / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ProductID int, NumberOfSessions int, UnitPrice decimal(18,6), TotalPrice decimal(18,6), TaxGroupID int, AllowanceTypeID int, CommissionPercentage decimal(18,6), BookingPackageID int
Links: BookingPackageID -> GymBookingPackages.ID; ProductID -> InvProducts.ID

## GymBookingPackageSessions  (rows in demo: 0)
Screens: Booking Package Sessions / 
Columns: ID int NOT NULL, CompanyID int, Seq int, PeriodTypeID varchar(50), PeriodValue int, BookingPackageID int
Links: BookingPackageID -> GymBookingPackages.ID

## GymBookingPackages  (rows in demo: 4, SetupTableFlag)
Screens: Booking Packages / باقات حجز الصالة الرياضية
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(255), DescriptionAr nvarchar(500), NumberOfSessions int, MaxCountOfSessionPerDay int, DurationSessionInMinutes int, DurationSessionInHours decimal(18,3), Amount decimal(18,6), ExpiryPeriodTypeID varchar(50), ExpiryPeriodValue int, GracePeriodToReSchedule int, GracePeriodToCancel int, DefaultDiscount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## GymBookingSchedule  (rows in demo: 0)
Screens: Booking Schedule / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, ServiceID int, LocationID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,3), ConflictTime bit, ConflictNote nvarchar(500), BookingID int
Links: BookingID -> GymBooking.ID; ServiceID -> GymBookingServices.ID; LocationID -> GymLocations.ID; EmpID -> HrEmpTable.ID

## GymBookingScheduleAttendance  (rows in demo: 0)
Screens: Booking Schedule Attendance / جدول حضور الحجوزات
Columns: ID int NOT NULL, CompanyID int, BookingSessionID int, BookingID int, SessionStatusID varchar(50), EmpID int, CustID int, ServiceID int, ProductID int, SessionDate datetime, FromTime datetime, ToTime datetime, AttendanceTypeID varchar(50), AllowanceInstallmentDate datetime, CustomerSignecher varbinary, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SiteID int, StoreID int, CurrencyID varchar(4), ReasonForChangeDateSession nvarchar(-1), CommissionPercentage decimal(18,6), RevenueAmount decimal(18,6), CommissionAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyRevenueAmount decimal(18,6), MainCurrencyCommissionAmount decimal(18,6), EmpTransID int, LedgerVoucherID varchar(50), PostedUser int, PostedDate datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: AttendanceTypeID -> GymBookingScheduleAttendanceType.ID; BookingID -> GymBooking.ID; BookingSessionID -> GymBookingSchedule.ID; SessionStatusID -> GymBookingScheduleAttendanceStatus.ID; AttendanceTypeID -> GymBookingScheduleAttendanceType.ID; EmpID -> HrEmpTable.ID; ProductID -> InvProducts.ID

## GymBookingScheduleAttendanceStatus  (rows in demo: 6, SetupTableFlag)
Screens: Booking Schedule Attendance Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymBookingScheduleAttendanceTrans  (rows in demo: 0)
Screens: Booking Schedule Attendance Trans / 
Columns: ID int NOT NULL, CompanyID int, ScheduleAttendanceID int, ProductID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), UOMID int, Qty int, AvailableQty int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), Note nvarchar(500)
Links: ScheduleAttendanceID -> GymBookingScheduleAttendance.ID; ProductID -> InvProducts.ID

## GymBookingScheduleAttendanceType  (rows in demo: 2, SetupTableFlag)
Screens: Booking Schedule Attendance Type / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymBookingScheduleEmpConflictTime  (rows in demo: 0)
Screens: Booking Employee Conflict Time / 
Columns: ID int NOT NULL, CompanyID int, LocationID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,3), BookingSessionID int, BookingID int
Links: BookingID -> GymBooking.ID; BookingSessionID -> GymBookingSchedule.ID; LocationID -> GymLocations.ID

## GymBookingServices  (rows in demo: 0)
Screens: Booking Services / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, PackageID int, PackageServiceID int, ProductID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), NumberOfSessions int, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalBeforeDiscount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), CommissionPercentage decimal(18,6), CommissionAmountPerSession decimal(18,6), RevenueAmountPerSession decimal(18,6), MainCurrencyCommissionAmountPerSession decimal(18,6), MainCurrencyRevenueAmountPerSession decimal(18,6)
Links: BookingID -> GymBooking.ID; PackageID -> GymBookingPackages.ID; PackageServiceID -> GymBookingPackageServices.ID

## GymBookingStatus  (rows in demo: 6, SetupTableFlag)
Screens: Booking Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## GymEventStatus  (rows in demo: 4, SetupTableFlag)
Screens: Event Status / 
Columns: ID varchar(20) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## GymEventTypes  (rows in demo: 2, SetupTableFlag)
Screens: Event Types / أنواع المناسبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymEvents  (rows in demo: 0)
Screens: Events / المناسبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), EventStatusID varchar(50), EventDate datetime, EventTypeID varchar(50), FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours int, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## GymFreezingPackages  (rows in demo: 0)
Screens: Freezing Packages / حزم التجميد
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PeriodTypeID varchar(50), PeriodValue int, TotalPrice decimal(18,6), InclusiveTax bit, TaxGroupID int, MaxCountOfFreezing int, MaxFreezingPeriod int, MinFreezingPeriod int, LedgerAccountID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## GymInvoiceReceiptTrans  (rows in demo: 0)
Screens: Invoice Receipt Trans / 
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptTypeID int, CouponID int, ReceiptAccountID int, ReceiptAmount decimal(18,6), ReceiptCurrencyID varchar(4), ReceiptExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyReceiptAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(500)
Links: ReceiptMethodTypeID -> CashMethodTypes.ID; ReceiptMethodID -> CashReceiptMethods.ID; ReceiptCurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID

## GymInvoiceStatus  (rows in demo: 8, SetupTableFlag)
Screens: Invoice Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GymInvoiceTrans  (rows in demo: 0)
Screens: Invoice Trans / 
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, Checked bit, CustID int, CustPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceRecordTypeID varchar(50), ReferenceRecordTypeIDAr varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordPackageID int, ReferenceRecordTaxGroupID int, ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), NetTotalBeforeTax decimal(18,6), InclusiveTax bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), NetTotalBeforeDiscount decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), ReferenceFeesAmount decimal(18,6), ReferenceFeesSettled decimal(18,6), ReferenceFeesRemaining decimal(18,6), FeesAmountBeforeTax decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), TotalRemaining decimal(18,6), ReceiptAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), MainCurrencyNetTotalBeforeTax decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencyReferenceRecordSettled decimal(18,6), MainCurrencyReferenceRecordRemaining decimal(18,6), MainCurrencyReferenceFeesAmount decimal(18,6), MainCurrencyReferenceFeesSettled decimal(18,6), MainCurrencyReferenceFeesRemaining decimal(18,6), MainCurrencyFeesAmountBeforeTax decimal(18,6), MainCurrencyFeesTaxAmount decimal(18,6), MainCurrencyFeesAmountAfterTax decimal(18,6), MainCurrencyTotalRemaining decimal(18,6)
Links: CurrencyID -> Currencies.ID; CustID -> CustTable.ID; InvoiceID -> GymInvoices.ID; ReferenceRecordTypeID -> GymInvoiceTransTypes.ID; ReferenceRecordTaxGroupID -> LedgerTaxGroups.ID

## GymInvoiceTransTypes  (rows in demo: 4, SetupTableFlag)
Screens: Invoice Trans Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymInvoices  (rows in demo: 0)
Screens: Gym Invoices / فواتير النادي الرياضي
Columns: ID int NOT NULL, CompanyID int, TransCode varchar(50), InvoiceNo varchar(50), TransDate datetime, TransStatusID varchar(50), CustID int, PaymentTermID int, CustTaxGroupID int, CustPostingProfileID int, GymTransactionsTypeID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), ReceiptCurrencyID varchar(4), ReceiptExchangeRate decimal(18,6), ReceiptAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptTypeID int, CouponID int, CurrencyID varchar(4), NetTotalBeforeTax decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), MainCurrencyNetTotalBeforeTax decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), SecretCode varchar(50), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ReceiptMethodTypeID -> CashMethodTypes.ID; PaymentTermID -> CashPaymentTerms.ID; ReceiptMethodID -> CashReceiptMethods.ID; ReceiptCurrencyID -> Currencies.ID; CurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID; CustID -> CustTable.ID; TransStatusID -> GymInvoiceStatus.ID; GymTransactionsTypeID -> GymTransactionTypes.ID; CustTaxGroupID -> LedgerTaxGroups.ID

## GymLocationDetails  (rows in demo: 0)
Screens: Location Details / تفاصيل الموقع
Columns: ID int NOT NULL, CompanyID int, GymLocationID int, GymSubLocationID int, Note nvarchar(510)

## GymLocationStatus  (rows in demo: 2, SetupTableFlag)
Screens: Location Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## GymLocations  (rows in demo: 5, SetupTableFlag)
Screens: Gym Locations / مواقع الصالة الرياضية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Active bit, Length decimal(18,3), Width decimal(18,3), CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: ID -> GymLocations.ID

## GymMedicalTestAllow  (rows in demo: 0, MasterTableFlag)
Screens: Medical Test Allow / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## GymParameter  (rows in demo: 1, SetupTableFlag)
Screens: Gym Parameter / متغيرات النادي الرياضي
Columns: ID int NOT NULL, CompanyID int, SubscriptionSeqID int, BookingSeqID int, TrainingSeqID int, SubscriptionJournalSeqID int, TrainingJournalSeqID int, BookingJournalNameID int, InvoiceSeqID int, SalesInvoiceNoSeqID int, RevenueSeqID int, SubscriptionJournalNameID int, SubscriptionFeesAccountID int, TrainingFeesAccountID int, PrepaidRevenueSubscriptionLedgerAccountID int, RevenueSubscriptionLedgerAccountID int, PrepaidRevenueTrainingLedgerAccountID int, RevenueTrainingLedgerAccountID int, PrepaidRevenueBookingLedgerAccountID int, RevenueBookingLedgerAccountID int, EnforceInvoiceSecretCode bit, TrainingScheduleAttendanceSeqID int, SubscriptionTermsAndConditionsEn nvarchar(-1), SubscriptionTermsAndConditionsAr nvarchar(-1), TrainingTermsAndConditionsEn nvarchar(-1), TrainingTermsAndConditionsAr nvarchar(-1), TrainingAttendanceJournalNameID int, BookingScheduleAttendanceSeqID int, BookingAttendanceJournalNameID int

## GymPaymentStatus  (rows in demo: 4, SetupTableFlag)
Screens: Payment Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GymPaymentTrans  (rows in demo: 0)
Screens: Payments Trans / 
Columns: ID int NOT NULL, CompanyID int, PaymentID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, PaymentAmount decimal(18,6), PaymentCurrencyID varchar(4), PaymentExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyPaymentAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(500)
Links: PaymentID -> GymPayments.ID

## GymPaymentTransDetails  (rows in demo: 0)
Screens: Payments Trans Details / 
Columns: ID int NOT NULL, CompanyID int, PaymentID int, Checked bit, CustID int, CustPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceRecordTypeID varchar(50), ReferenceRecordTypeIDAr varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordPackageID int, ReferenceRecordTaxGroupID int, ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), NetTotalBeforeTax decimal(18,6), InclusiveTax bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), NetTotalBeforeDiscount decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), ReferenceFeesAmount decimal(18,6), ReferenceFeesSettled decimal(18,6), ReferenceFeesRemaining decimal(18,6), FeesAmountBeforeTax decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), TotalRemaining decimal(18,6), ReturnAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReturnAmount decimal(18,6), MainCurrencyNetTotalBeforeTax decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencyReferenceRecordSettled decimal(18,6), MainCurrencyReferenceRecordRemaining decimal(18,6), MainCurrencyReferenceFeesAmount decimal(18,6), MainCurrencyReferenceFeesSettled decimal(18,6), MainCurrencyReferenceFeesRemaining decimal(18,6), MainCurrencyFeesAmountBeforeTax decimal(18,6), MainCurrencyFeesTaxAmount decimal(18,6), MainCurrencyFeesAmountAfterTax decimal(18,6), MainCurrencyTotalRemaining decimal(18,6)
Links: PaymentID -> GymPayments.ID

## GymPayments  (rows in demo: 0)
Screens: Gym Payments / دفع النادي
Columns: ID int NOT NULL, CompanyID int, PaymentCode varchar(50), PaymentDate datetime, PaymentStatusID varchar(50), CustID int, GymTransactionsTypeID varchar(50), CustPostingProfileID int, PaymentCurrencyID varchar(4), PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), PaymentAmount decimal(18,6), TotalAmount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## GymRevenueStatus  (rows in demo: 4, SetupTableFlag)
Screens: Revenue Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GymRevenueTrans  (rows in demo: 0)
Screens: Revenues Trans / 
Columns: ID int NOT NULL, CompanyID int, RevenueID int, CurrencyID varchar(4), RevenueAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyRevenueAmount decimal(18,6), NumberOfDays int, ReferenceRevenueAmountPerDay decimal(18,6), ReferenceRecordCode varchar(50), ReferenceRecordTypeID varchar(50), ReferenceRecordTableRecordID int, ReferenceRecordTableName varchar(250)
Links: RevenueID -> GymRevenues.ID

## GymRevenues  (rows in demo: 0)
Screens: Gym Revenues / أرباح النادي
Columns: ID int NOT NULL, CompanyID int, RevenueCode varchar(255), RevenueStatusID varchar(50), UntilDate datetime, GymTransactionsTypeID varchar(50), CurrencyID varchar(4), DescriptionEn varchar(255), DescriptionAr nvarchar(500), TotalRevenueAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyTotalRevenueAmount decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## GymSubscription  (rows in demo: 0)
Screens: Subscriptions / الاشتراكات
Columns: ID int NOT NULL, CompanyID int, SubscriptionCode varchar(255), SubscriptionDate datetime, SubscriptionStatusID varchar(50), SubscriptionTypeID int, CustID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), FollowUpTypeID varchar(50), NumberOfDaysToExpiration int, StartDate datetime, EndDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), SalesDivisionID int, SalesManID int, Amount decimal(18,6), Settled decimal(18,6), FeesAmount decimal(18,6), SettledFeesAmount decimal(18,6), RemainingFeesAmount decimal(18,6), Remaining decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, NetTotalBeforeTax decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), FeesAmountBeforeTax decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalBeforeTax decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyRevenueAmountPerDay decimal(18,6), MainCurrencyTotalRevenueAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyFeesAmount decimal(18,6), MainCurrencySettledFeesAmount decimal(18,6), MainCurrencyRemainingFeesAmount decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyFeesAmountBeforeTax decimal(18,6), MainCurrencyFeesTaxAmount decimal(18,6), MainCurrencyFeesAmountAfterTax decimal(18,6), SubscriptionCount int, SubscriptionCountBasedOnType int, SubscriptionCancelledCount int, Locations varchar(250), ExtendedEndDate datetime, LastRevenueRecognition datetime, RevenueAmountPerDay decimal(18,6), TotalRevenueAmount decimal(18,6), LastUpdatedDate datetime, LastFreezeFromDate datetime, LastFreezeToDate datetime, CountOfFreeze int, TotalFreezeDays int, ActualFreezingDays int, TransferredFromSubscriptionID int, PreviousSubscriptionID int, MedicalTest bit, CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: MainCurrencyID -> Currencies.ID; CurrencyID -> Currencies.ID; CustID -> CustTable.ID; ID -> GymSubscription.ID; PreviousSubscriptionID -> GymSubscription.ID; SubscriptionStatusID -> GymSubscriptionStatus.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID; TaxGroupID -> LedgerTaxGroups.ID

## GymSubscriptionFollowUpType  (rows in demo: 2, SetupTableFlag)
Screens: Follow Up Type Of Subscription / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Color int

## GymSubscriptionFreezingPackageStatus  (rows in demo: 0)
Screens: Subscription Freezing Package Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GymSubscriptionFreezingPackageTrans  (rows in demo: 0)
Screens: Subscription Freezing Package Trans / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionFreezingPackageID int, GymSubscriptionID int, FreezingPackageID int, LogTypeID varchar(50), LogDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), FreezeFromDate datetime, FreezeToDate datetime, TotalFreezingDays int, ActualFreezingDays int, RemainingFreezeDays int
Links: FreezingPackageID -> GymFreezingPackages.ID; GymSubscriptionID -> GymSubscription.ID; SubscriptionFreezingPackageID -> GymSubscriptionFreezingPackages.ID; LogTypeID -> GymSubscriptionLogSubActions.ID

## GymSubscriptionFreezingPackages  (rows in demo: 0)
Screens: Subscription Freezing Packages / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), TransStatusID varchar(50), CustID int, GymSubscriptionID int, TransDate datetime, FreezingPackageID int, SubscriptionTypeID int, StartDate datetime, EndDate datetime, LastFreezeFromDate datetime, LastFreezeToDate datetime, CountOfFreeze int, TotalFreezingDays int, ActualFreezingDays int, RemainingFreezeDays int, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), DiscountPercentage decimal(18,6), NetTotalBeforeDiscount decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReferenceTableName varchar(50), ReferenceTableRecordID int
Links: FreezingPackageID -> GymFreezingPackages.ID; GymSubscriptionID -> GymSubscription.ID; TransStatusID -> GymSubscriptionFreezingPackageStatus.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionJournalPaymentSchedule  (rows in demo: 0)
Screens: Subscription Journal Payment Schedule / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionJournalID int, SubscriptionTypeID int, Seq int, FromDate datetime, ToDate datetime, NumberOfDays int, Amount decimal(18,6), PaymentSchedualeStatusID varchar(50), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), GracePeriodToPay int, ReferenceTableName varchar(50), ReferenceTableRecordID int, SubscriptionPaymentScheduleStatusID varchar(50), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6)
Links: CurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID; SubscriptionJournalID -> GymSubscriptionJournals.ID; PaymentSchedualeStatusID -> GymSubscriptionPaymentScheduleStatus.ID; SubscriptionPaymentScheduleStatusID -> GymSubscriptionPaymentScheduleStatus.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionJournalStatus  (rows in demo: 13, SetupTableFlag)
Screens: Subscription Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## GymSubscriptionJournalTypes  (rows in demo: 9, SetupTableFlag)
Screens: Subscription Journal Type / Subscription Journal Type
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymSubscriptionJournals  (rows in demo: 0)
Screens: Subscription Journals / حركات الاشتراكات
Columns: ID int NOT NULL, CompanyID int, JournalCode varchar(50), JournalsStatusID varchar(50), JournalDate datetime, JournalTypeID varchar(50), CustID int, TaxGroupID int, ClaimedAmount decimal(18,6), DescriptionEn varchar(255), DescriptionAr nvarchar(500), CurrencyID varchar(4), GymSubscriptionID int, SubscriptionTypeID int, SubscriptionPrice decimal(18,6), NumberOfDays int, NewSubscriptionTypeID int, StartDate datetime, EndDate datetime, FreezingPackageID int, FreezeFromDate datetime, FreezeToDate datetime, DiscountPercentage decimal(18,6), ToCustID int, ReturnAmount decimal(18,6), SuggestedReturnAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), NetTotalBeforeTax decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), TransferredSubscriptionID int, ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyClaimedAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalBeforeTax decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencySuggestedReturnAmount decimal(18,6), MainCurrencyReturnAmount decimal(18,6), LedgerVoucherID varchar(50), PaymentOrderID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: CurrencyID -> Currencies.ID; CustID -> CustTable.ID; ToCustID -> CustTable.ID; GymSubscriptionID -> GymSubscription.ID; JournalsStatusID -> GymSubscriptionJournalStatus.ID; JournalTypeID -> GymSubscriptionJournalTypes.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID; NewSubscriptionTypeID -> GymSubscriptionTypes.ID; TaxGroupID -> LedgerTaxGroups.ID

## GymSubscriptionLogStatus  (rows in demo: 4, SetupTableFlag)
Screens: Subscription Log Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GymSubscriptionLogSubActions  (rows in demo: 16, SetupTableFlag)
Screens: Subscription Log Actions / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color nchar(20), DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## GymSubscriptionLogs  (rows in demo: 0)
Screens: Subscription Logs / سجلات الاشتراك
Columns: ID int NOT NULL, CompanyID int, LogStatusID varchar(50), SubscriptionActionID varchar(50), CustID int, GymSubscriptionID int, LogDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ToCustID int, FeesAmount decimal(18,6), SuggestedReturnAmount decimal(18,6), ReturnAmount decimal(18,6), SubscriptionTypeID int, NewSubscriptionTypeID int, SubscriptionPrice decimal(18,6), ClaimedAmount decimal(18,6), NewSubscriptionID int, OldSubscriptionID int, StartDate datetime, EndDate datetime, FreezeFromDate datetime, FreezeToDate datetime, TotalFreezingDays int, ActualFreezingDays int, Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), DiscountPercentage decimal(18,6), NetTotalBeforeDiscount decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReferenceTableName varchar(50), ReferenceTableRecordID int, ReferenceMenuID int, CreatedUser varchar(50), CreatedDate datetime, Note nvarchar(510)
Links: CurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID; ToCustID -> CustTable.ID; GymSubscriptionID -> GymSubscription.ID; NewSubscriptionID -> GymSubscription.ID; OldSubscriptionID -> GymSubscription.ID; CustID -> CustTable.ID; LogStatusID -> GymSubscriptionLogStatus.ID; SubscriptionActionID -> GymSubscriptionLogSubActions.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID; NewSubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionModificationStatus  (rows in demo: 0, MasterTableFlag)
Screens: Subscription Modification Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## GymSubscriptionModifications  (rows in demo: 0)
Screens: Subscription Modifications / تعديلات الاشتراكات
Columns: ID int NOT NULL, CompanyID int, ModificationStatusID varchar(50), CustID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SubscriptionID int, MedicalTestID varchar(50), OldStartDate datetime, OldEndDate datetime, NewStartDate datetime, NewEndDate datetime, SubscriptionTypeID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: CustID -> CustTable.ID; MedicalTestID -> GymMedicalTestAllow.ID; ModificationStatusID -> GymSubscriptionModificationStatus.ID; SubscriptionID -> GymSubscription.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionPaymentSchedule  (rows in demo: 0)
Screens: Subscription Payment Schedule / جدول الدفع الاشتراك
Columns: ID int NOT NULL, CompanyID int, GymSubscriptionID int, SubscriptionTypeID int, Seq int, FromDate datetime, ToDate datetime, NumberOfDays int, Amount decimal(18,6), PaymentSchedualeStatusID varchar(50), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), GracePeriodToPay int, ReferenceTableName varchar(50), ReferenceTableRecordID int, SubscriptionPaymentScheduleStatusID varchar(50), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6)
Links: CurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID; GymSubscriptionID -> GymSubscription.ID; PaymentSchedualeStatusID -> GymSubscriptionPaymentScheduleStatus.ID; SubscriptionPaymentScheduleStatusID -> GymSubscriptionPaymentScheduleStatus.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionPaymentScheduleStatus  (rows in demo: 6, SetupTableFlag)
Screens: Subscription Payment Scheduale Status / ; Subscription Payment Schedule Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GymSubscriptionPaymentScheduleType  (rows in demo: 0, SetupTableFlag)
Screens: Subscription Payment Schedule Type / 
Columns: ID int NOT NULL, CompanyID int, Seq int, SubscriptionTypeID int NOT NULL, PeriodTypeID varchar(50) NOT NULL, PeriodValue int, Price decimal(18,6), GracePeriodToPay int
Links: SubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionRpt  (rows in demo: 0, SetupTableFlag)
Screens: Gym Subscription / 
Columns: ID int NOT NULL, CompanyID int, GymSubscriptionID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SubscriptionTypeID int, SubscriptionStatusID varchar(50), CustID int, StartDate datetime, EndDate datetime, SubscriptionCode varchar(255), SubscriptionDate datetime, CurrencyID varchar(20), DiscountPercentage decimal(18,0), NetTotalBeforeDiscount decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), PaymentTerm int, TotalPrice decimal(18,0), CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## GymSubscriptionStatus  (rows in demo: 12, SetupTableFlag)
Screens: Subscription Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GymSubscriptionSummaryRpt  (rows in demo: 2, SetupTableFlag)
Screens: Subscription Summary / ملخص الاشتراكات
Columns: ID int NOT NULL, CompanyID int, UntilDate datetime, NumberOfDaysToExpiration int, Customers varchar(250), CustomersDescriptionEn varchar(250), CustomersDescriptionAr varchar(250), SubscriptionTypes varchar(250), SubscriptionTypesDescriptionEn varchar(250), SubscriptionTypesDescriptionAr varchar(250), SubscriptionStatusID varchar(250), SubscriptionStatusDescriptionEn varchar(250), SubscriptionStatusDescriptionAr varchar(250), GymSubscriptions varchar(250), SubscriptionsDescriptionEn varchar(250), SubscriptionsDescriptionAr varchar(250), Locations varchar(250), LocationsDescriptionEn varchar(250), LocationsDescriptionAr varchar(250), PreviousSubscriptionID int, PreviousSubscriptionDescriptionEn nvarchar(-1), PreviousSubscriptionDescriptionAr nvarchar(-1)

## GymSubscriptionSummaryTemp  (rows in demo: 0)
Screens: Subscription Summary / ملخص الاشتراكات
Columns: ID int NOT NULL, CompanyID int, RptID int, UntilDate datetime, NumberOfDaysToExpiration int, CustID int, CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), GymSubscriptionID int, GymSubscriptionsDescriptionEn nvarchar(500), GymSubscriptionsDescriptionAr nvarchar(500), SubscriptionTypeID int, SubscriptionTypesDescriptionEn nvarchar(500), SubscriptionTypesDescriptionAr nvarchar(500), SubscriptionStatusID varchar(50), SubscriptionStatusDescriptionEn nvarchar(500), SubscriptionStatusDescriptionAr nvarchar(500), Locations varchar(250), GymLocationsDescriptionEn nvarchar(500), GymLocationsDescriptionAr nvarchar(500), PreviousSubscriptionID int, PreviousSubscriptionDescriptionEn nvarchar(-1), PreviousSubscriptionDescriptionAr nvarchar(-1), CustMobile nvarchar(500), CustEmail nvarchar(500)
Links: RptID -> GymSubscriptionSummaryRpt.ID

## GymSubscriptionSummaryViewTemp  (rows in demo: 0)
Screens: Subscription Summary / ملخص الاشتراكات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), CustID int, StartDate datetime, UntilDate datetime, TypeOfSubscriptionStatusID varchar(50), NumberOfDaysToExpiration int, SubscriptionTypeID int, SubscriptionStatusID varchar(50), GymSubscriptionID int, Note varchar(-1)

## GymSubscriptionTypeDiscounts  (rows in demo: 0)
Screens: Subscription Type Discounts / 
Columns: ID int NOT NULL, CompanyID int, CustID int, CustGroupID int, ParentID int, DiscountPercentage decimal(18,6), SubscriptionTypeID int
Links: CustGroupID -> CustGroups.ID; CustID -> CustTable.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionTypeRenew  (rows in demo: 0)
Screens: Subscription Type Renew / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SubscriptionTypeID int, NewSubscriptionTypeID int
Links: NewSubscriptionTypeID -> GymSubscriptionTypes.ID; SubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionTypeUpgrade  (rows in demo: 0)
Screens: Subscription Type Upgrade / Subscription Type Upgrade
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SubscriptionTypeID int, NewSubscriptionTypeID int
Links: SubscriptionTypeID -> GymSubscriptionTypes.ID; NewSubscriptionTypeID -> GymSubscriptionTypes.ID

## GymSubscriptionTypes  (rows in demo: 0, SetupTableFlag)
Screens: Subscription Types / أنواع الأشتراكات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PeriodTypeID varchar(50), PeriodValue int, GateAccessGroupID int, TotalPrice decimal(18,6), InclusiveTax bit, TaxGroupID int, DefaultDiscount decimal(18,6), ExpiryPeriodTypeID varchar(50), ExpiryPeriodValue int, FreezingPackageID int, GracePeriodToFreeze int, MaxActiveSubscriptions int, MaxCountOfFreezing int, MaxFreezingPeriod int, MinFreezingPeriod int, TransferFeesAmount decimal(18,6), FeesInclusiveTax bit, MaxCountOfTransfer int, AllowTransfer bit, GracePeriodToCancel int, GracePeriodToUpgrade int, GracePeriodToRenew int, MinDiscountPrice decimal(18,6), RenewDiscountPercentage decimal(18,6), RenewAddDays int, Note nvarchar(510)
Links: GateAccessGroupID -> GymAccessGroups.ID; FreezingPackageID -> GymFreezingPackages.ID; TaxGroupID -> LedgerTaxGroups.ID; TaxGroupID -> LedgerTaxGroups.ID

## GymSummaryRpt  (rows in demo: 0)
Screens: Gym Summary / 
Columns: ID int NOT NULL, CompanyID int, FromDate datetime, ToDate datetime, NumberOfInvoices int, SalesAmount decimal(18,6), Packages varchar(250), PackagesDescriptionEn varchar(250), PackagesDescriptionAr varchar(250), PackageTypes varchar(250), PackageTypesDescriptionEn varchar(250), PackageTypesDescriptionAr varchar(250), SalesMens varchar(250), SalesMensDescriptionEn varchar(250), SalesMensDescriptionAr varchar(250), CustGroups varchar(250), CustGroupsDescriptionEn varchar(250), CustGroupsDescriptionAr varchar(250), JournalTypes varchar(250), JournalTypesDescriptionEn varchar(250), JournalTypesDescriptionAr varchar(250)

## GymSummaryTemp  (rows in demo: 0)
Screens: Gym Summary / 
Columns: ID int NOT NULL, CompanyID int, RptID int, FromDate datetime, ToDate datetime, NumberOfInvoices int, SalesAmount decimal(18,6), PackageID int, PackagesDescriptionEn varchar(250), PackagesDescriptionAr varchar(250), SalesAmountPerPackage decimal(18,6), PackageTypeID int, PackageTypesDescriptionEn varchar(250), PackageTypesDescriptionAr varchar(250), SalesAmountPerPackageType decimal(18,6), SalesManID int, SalesMensDescriptionEn varchar(250), SalesMensDescriptionAr varchar(250), SalesAmountPerSalesMan decimal(18,6), CustGroupID int, CustGroupsDescriptionEn varchar(250), CustGroupsDescriptionAr varchar(250), SalesAmountPerCustGroup decimal(18,6), JournalTypeID int, JournalTypesDescriptionEn varchar(250), JournalTypesDescriptionAr varchar(250), SalesAmountPerJournalType decimal(18,6)

## GymTMS  (rows in demo: 0)
Screens: Gym Tms / إدارة وقت الصالة الرياضية
Columns: ID int NOT NULL, CompanyID int, LogStatusID varchar(50), CustID int, CustName nvarchar(-1), DescriptionEn varchar(250), DescriptionAr nvarchar(500), NumberOfCheckIn int, LogDate datetime, CheckInDateTime datetime, CheckOutDateTime datetime, DurationInMinutes int, DurationInHours decimal(18,6), TaCode int, GymSubscriptionID int, DeviceID int, DeviceName nvarchar(-1), GymTmsDailyLogID int, Note nvarchar(-1)
Links: CustID -> CustTable.ID; GymSubscriptionID -> GymSubscription.ID; GymTmsDailyLogID -> GymTmsDailyLogs.ID; LogStatusID -> GymTMSStatus.ID

## GymTMSStatus  (rows in demo: 0)
Screens: Gym Tms Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## GymTimeSlices  (rows in demo: 3, SetupTableFlag)
Screens: Time Slices / الفترات الزمنية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), TimeValue datetime

## GymTmsDailyLogStatus  (rows in demo: 3, SetupTableFlag)
Screens: Gym Tms Daily Log Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GymTmsDailyLogs  (rows in demo: 0)
Screens: Gym Tms Daily Logs / سجلات وقت الصالة الرياضية
Columns: ID int NOT NULL, CompanyID int, LogStatusID varchar(50), CustID int, CustName nvarchar(-1), DescriptionEn varchar(250), DescriptionAr nvarchar(500), LogType varchar(50), LogDate datetime, LogTime datetime, GymSubscriptionID int, TaCode int, DeviceID int, DeviceName nvarchar(-1), Note nvarchar(-1)
Links: CustID -> CustTable.ID; GymSubscriptionID -> GymSubscription.ID; LogStatusID -> GymTmsDailyLogStatus.ID

## GymTrainingJournalCusts  (rows in demo: 0)
Screens: Training Journal Customers / 
Columns: ID int NOT NULL, CompanyID int, CustID int, GymSubscriptionID int, DaysToBeInactive int, TrainingJournalID int
Links: CustID -> CustTable.ID; GymSubscriptionID -> GymSubscription.ID; TrainingJournalID -> GymTrainingJournals.ID

## GymTrainingJournalReScheduleTrainerConflictTime  (rows in demo: 0)
Screens: Training Journal Trainer Conflict Time / 
Columns: ID int NOT NULL, CompanyID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,3), TrainingSessionID int, TrainingJournalID int
Links: TrainingSessionID -> GymTrainingJournalReschedule.ID; TrainingJournalID -> GymTrainingJournals.ID

## GymTrainingJournalReschedule  (rows in demo: 0)
Screens: Training Journal Reschedule / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, Customers nvarchar(-1), SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes decimal(18,0), DurationInHours decimal(18,6), EditRecord bit, ConflictTime bit, ConflictNote nvarchar(500), TrainingSessionID int, TrainingJournalID int, TrainingID int
Links: TrainingID -> GymTrainingRegistrations.ID; TrainingJournalID -> GymTrainingJournals.ID; TrainingSessionID -> GymTrainingRegistrationSchedule.ID; EmpID -> HrEmpTable.ID

## GymTrainingJournalStatus  (rows in demo: 7, SetupTableFlag)
Screens: Training Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymTrainingJournalTrainer  (rows in demo: 0)
Screens: Training Journal Trainer / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, NumberOfSessions int, CommissionPercentage decimal(18,6), CommissionAmountPerSession decimal(18,6), TotalCommissionAmount decimal(18,6), MainCurrencyCommissionAmountPerSession decimal(18,6), MainCurrencyTotalCommissionAmount decimal(18,6), TrainingJournalID int
Links: TrainingJournalID -> GymTrainingJournals.ID; EmpID -> HrEmpTable.ID

## GymTrainingJournalTypes  (rows in demo: 2, SetupTableFlag)
Screens: Training Journals Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymTrainingJournals  (rows in demo: 0)
Screens: Training Journals / حركات التدريب
Columns: ID int NOT NULL, CompanyID int, JournalCode varchar(50), CustID int, EmpID int, JournalTypeID varchar(50), TrainingID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), JournalStatusID varchar(50), JournalDate datetime, TrainingTypeID int, TrainingPrice decimal(18,6), ReturnAmount decimal(18,6), SuggestedReturnAmount decimal(18,6), StartDate datetime, EndDate datetime, UntilDate datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: EmpID -> HrEmpTable.ID

## GymTrainingLogActions  (rows in demo: 0, MasterTableFlag)
Screens: Training Log Actions / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## GymTrainingLogStatus  (rows in demo: 4, SetupTableFlag)
Screens: Training Log Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color nchar(20), DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## GymTrainingProgrammeLogScheduleTraining  (rows in demo: 0)
Screens: Training Programme Log Schedule Training / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes decimal(18,6), DurationInHours decimal(18,6), TrainingProgrammeLogID int, TrainingProgrammeID int
Links: TrainingProgrammeLogID -> GymTrainingProgrammeLogs.ID; TrainingProgrammeID -> GymTrainingProgrammes.ID; EmpID -> HrEmpTable.ID

## GymTrainingProgrammeLogTrainners  (rows in demo: 0)
Screens: Training Programme Log Trainners / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, NumberOfSessions int, CommissionPercentage decimal(18,6), TrainingProgrammeLogID int, TrainingProgrammeID int
Links: TrainingProgrammeLogID -> GymTrainingProgrammeLogs.ID; TrainingProgrammeID -> GymTrainingProgrammes.ID; EmpID -> HrEmpTable.ID

## GymTrainingProgrammeLogs  (rows in demo: 0)
Screens: Training Programme Logs / 
Columns: ID int NOT NULL, CompanyID int, LogStatusID varchar(50), TrainingActionID varchar(50), Employees nvarchar(-1), LogDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, ActualStartDate datetime, ActualEndDate datetime, NumberOfSessions int, FromTime datetime, ToTime datetime, ReferenceTableName varchar(50), ReferenceTableRecordID int, TrainingTypeID int, CreatedUser varchar(50), CreatedDate datetime, Note nvarchar(510), TrainingProgrammeID int
Links: TrainingProgrammeID -> GymTrainingProgrammes.ID

## GymTrainingProgrammePaymentSchedule  (rows in demo: 0)
Screens: Training Programme Payment Schedule / 
Columns: ID int NOT NULL, CompanyID int, Amount decimal(18,6), PeriodTypeID varchar(50), PeriodValue int, GracePeriodToPay int, TrainingProgrammeID int
Links: TrainingProgrammeID -> GymTrainingProgrammes.ID

## GymTrainingProgrammeSchedule  (rows in demo: 0)
Screens: Training Programme Schedule / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,3), LocationID int, ConflictTime bit, ConflictNote nvarchar(500), TrainingProgrammeID int
Links: LocationID -> GymLocations.ID; TrainingProgrammeID -> GymTrainingProgrammes.ID; EmpID -> HrEmpTable.ID

## GymTrainingProgrammeScheduleTrainerConflictTime  (rows in demo: 0)
Screens: Training Programme Schedule Trainer Conflict Time / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,3), TrainingProgrammeSessionID int, TrainingProgrammeID int
Links: TrainingProgrammeID -> GymTrainingProgrammes.ID; TrainingProgrammeSessionID -> GymTrainingProgrammeSchedule.ID; EmpID -> HrEmpTable.ID

## GymTrainingProgrammeStatus  (rows in demo: 7, SetupTableFlag)
Screens: Training Programme Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymTrainingProgrammeTrainers  (rows in demo: 0)
Screens: Training Programme Trainers / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, NumberOfSessions int, CommissionPercentage decimal(18,6), TrainingProgrammeID int
Links: TrainingProgrammeID -> GymTrainingProgrammes.ID; EmpID -> HrEmpTable.ID

## GymTrainingProgrammes  (rows in demo: 0)
Screens: Training Programmes / برامج التدريب
Columns: ID int NOT NULL, CompanyID int, ProgrammeStatusID varchar(50), TransDate datetime, TrainingTypeID int, Employees nvarchar(-1), DescriptionEn varchar(255), DescriptionAr nvarchar(500), EmployeesDescriptionEn varchar(250), EmployeesDescriptionAr varchar(250), NumberOfSessions int, StartDate datetime, EndDate datetime, FromTime datetime, ToTime datetime, DurationSessionInMinutes int, DurationSessionInHours decimal(18,3), LocationID int, TotalCommissionPercentage decimal(18,6), ActualStartDate datetime, ActualEndDate datetime, Amount decimal(18,6), TotalAmount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ValidationCheck bit, ValidationNote nvarchar(-1), TaxGroupID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LastRevenueRecognition datetime, MainCurrencyAmount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), MainCurrencyRevenueAmountPerSession decimal(18,6), MainCurrencyTotalRevenueAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyCommissionAmountPerSession decimal(18,6), MainCurrencyTotalCommissionAmount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: LocationID -> GymLocations.ID; ProgrammeStatusID -> GymTrainingProgrammeStatus.ID; TrainingTypeID -> GymTrainingTypes.ID

## GymTrainingRegistrationCusts  (rows in demo: 0)
Screens: Training Registration Customers / 
Columns: ID int NOT NULL, CompanyID int, TrainingID int, GymSubscriptionID int, CustID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EndDateOfSubscription datetime, DaysToBeInactive int, MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), EditRecord bit
Links: CurrencyID -> Currencies.ID; CustID -> CustTable.ID; GymSubscriptionID -> GymSubscription.ID; TrainingID -> GymTrainingRegistrations.ID

## GymTrainingRegistrationPaymentSchedule  (rows in demo: 0)
Screens: Training Registration Payment Schedule / 
Columns: ID int NOT NULL, CompanyID int, TrainingRegistrationID int, TrainingPaymentScheduleStatusID varchar(50), FromDate datetime, ToDate datetime, Amount decimal(18,6), PaymentSchedualeStatusID varchar(50), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), GracePeriodToPay int, PaymentScheduleSource varchar(50), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6)
Links: TrainingRegistrationID -> GymTrainingRegistrations.ID

## GymTrainingRegistrationSchedule  (rows in demo: 0)
Screens: Training Schedule / جدول التدريب
Columns: ID int NOT NULL, CompanyID int, Customers nvarchar(-1), EmpID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,3), ConflictTime bit, ConflictNote nvarchar(500), TrainingID int
Links: TrainingID -> GymTrainingRegistrations.ID; EmpID -> HrEmpTable.ID

## GymTrainingRegistrationScheduleTrainerConflictTime  (rows in demo: 0)
Screens: Training Registration Trainer Conflict Time / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes int, DurationInHours decimal(18,3), TrainingSessionID int, TrainingID int
Links: TrainingID -> GymTrainingRegistrations.ID; TrainingSessionID -> GymTrainingRegistrationSchedule.ID; EmpID -> HrEmpTable.ID

## GymTrainingRegistrationStatus  (rows in demo: 8, SetupTableFlag)
Screens: Training Rejestration Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymTrainingRegistrationTrainer  (rows in demo: 0)
Screens: Training Registration Trainers / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, NumberOfSessions int, CommissionPercentage decimal(18,6), CommissionAmountPerSession decimal(18,6), TotalCommissionAmount decimal(18,6), MainCurrencyCommissionAmountPerSession decimal(18,6), MainCurrencyTotalCommissionAmount decimal(18,6), TrainingID int
Links: TrainingID -> GymTrainingRegistrations.ID; EmpID -> HrEmpTable.ID

## GymTrainingRegistrations  (rows in demo: 0)
Screens: Training Registration / التسجيل في التدريب
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), TransDate datetime, TrainingRegistrationStatusID varchar(50), TrainingProgrammeID int, CustID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, FromTime datetime, ToTime datetime, NumberOfSessions int, DurationSessionInMinutes int, DurationSessionInHours decimal(18,3), Amount decimal(18,6), Settled decimal(18,6), FeesAmount decimal(18,6), SettledFeesAmount decimal(18,6), RemainingFeesAmount decimal(18,6), Remaining decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, NetTotalBeforeTax decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), GymSubscriptionID int, EndDateOfSubscription datetime, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LastUpdatedDate datetime, TotalCommissionPercentage decimal(18,6), LastRevenueRecognition datetime, RevenueAmountPerSession decimal(18,6), TotalRevenueAmount decimal(18,6), FeesAmountBeforeTax decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), CommissionAmountPerSession decimal(18,6), TotalCommissionAmount decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalBeforeTax decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyRevenueAmountPerSession decimal(18,6), MainCurrencyTotalRevenueAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyFeesAmount decimal(18,6), MainCurrencySettledFeesAmount decimal(18,6), MainCurrencyRemainingFeesAmount decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyFeesAmountBeforeTax decimal(18,6), MainCurrencyFeesTaxAmount decimal(18,6), MainCurrencyFeesAmountAfterTax decimal(18,6), MainCurrencyCommissionAmountPerSession decimal(18,6), MainCurrencyTotalCommissionAmount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: CurrencyID -> Currencies.ID; CustID -> CustTable.ID; GymSubscriptionID -> GymSubscription.ID; TrainingProgrammeID -> GymTrainingProgrammes.ID

## GymTrainingRejestrationLogTrans  (rows in demo: 0)
Screens: Training Rejestration Log Trans / 
Columns: ID int NOT NULL, CompanyID int, Customers nvarchar(-1), EmpID int, SessionDate datetime, FromTime datetime, ToTime datetime, DurationInMinutes decimal(18,6), DurationInHours decimal(18,6), TrainingLogID int, TrainingID int
Links: TrainingLogID -> GymTrainingRejestrationLogs.ID; TrainingID -> GymTrainingRegistrations.ID; EmpID -> HrEmpTable.ID

## GymTrainingRejestrationLogs  (rows in demo: 0)
Screens: Training Logs / سجلات التدريب
Columns: ID int NOT NULL, CompanyID int, LogStatusID varchar(50), TrainingActionID varchar(50), Customers nvarchar(-1), Employees nvarchar(-1), LogDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, ReferenceTableName varchar(50), ReferenceTableRecordID int, ReturnAmount decimal(18,0), SuggestedReturnAmount decimal(18,6), TrainingID int, FeesAmount decimal(18,6), TrainingTypeID int, TrainingPrice decimal(18,6), ClaimedAmount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), DiscountPercentage decimal(18,6), NetTotalBeforeDiscount decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), CreatedUser varchar(50), CreatedDate datetime, Note nvarchar(510)

## GymTrainingScheduleAttendance  (rows in demo: 0)
Screens: Training Schedule Attendance / جدول حضور التدريب
Columns: ID int NOT NULL, CompanyID int, SessionStatusID varchar(50), EmpID int, SessionDate datetime, FromTime datetime, ToTime datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), CurrencyID varchar(4), ReasonForChangeDateSession nvarchar(-1), RevenueAmountPerSession decimal(18,6), CommissionAmountPerSession decimal(18,6), AllowanceInstallmentDate datetime, ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyRevenueAmountPerSession decimal(18,6), MainCurrencyCommissionAmountPerSession decimal(18,6), ProgrammeSessionID int, TrainingProgrammeID int, EmpTransID int, LedgerVoucherID varchar(50), PostedUser int, PostedDate datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: TrainingProgrammeID -> GymTrainingProgrammes.ID; ProgrammeSessionID -> GymTrainingProgrammeSchedule.ID; EmpID -> HrEmpTable.ID

## GymTrainingScheduleAttendanceCusts  (rows in demo: 0)
Screens: Training Schedule Attendance Cust / 
Columns: ID int NOT NULL, CompanyID int, ScheduleAttendanceID int, TrainingProgrammeID int, ProgrammeSessionID int, SubscriptionID int, CustID int, AttendanceTypeID varchar(50), CustomerSignecher varbinary
Links: CustID -> CustTable.ID; SubscriptionID -> GymSubscription.ID; TrainingProgrammeID -> GymTrainingProgrammes.ID; ScheduleAttendanceID -> GymTrainingScheduleAttendance.ID; AttendanceTypeID -> GymTrainingScheduleAttendanceType.ID

## GymTrainingScheduleAttendanceStatus  (rows in demo: 0, MasterTableFlag)
Screens: Training Schedule Status / ; Training Schedule Attendance Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymTrainingScheduleAttendanceType  (rows in demo: 0, MasterTableFlag)
Screens: Training Schedule Attendance Type / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## GymTrainingTypePaymentSchedule  (rows in demo: 0)
Screens: Training Type Payment Schedule / 
Columns: ID int NOT NULL, CompanyID int, Seq int, Price decimal(18,6), PeriodTypeID varchar(50), PeriodValue int, GracePeriodToPay int, TrainingTypeID int
Links: TrainingTypeID -> GymTrainingTypes.ID

## GymTrainingTypeSessions  (rows in demo: 0)
Screens: Training Types Sessions / جلسات أنواع التدريب في الصالة الرياضية
Columns: ID int NOT NULL, CompanyID int, Seq int, PeriodTypeID varchar(50), PeriodValue int, TrainingTypeID int
Links: TrainingTypeID -> GymTrainingTypes.ID

## GymTrainingTypes  (rows in demo: 9, SetupTableFlag)
Screens: Training Types / أنواع التدريب
Columns: ID int NOT NULL, CompanyID int, Active bit, ForSubscribers bit, ValidateEndDate bit, DescriptionEn varchar(255), DescriptionAr nvarchar(500), NumberOfTrainer int, MaxNumberOfCust int, MinNumberOfCust int, NumberOfSessions int, MaxCountOfSessionPerDay int, DurationSessionInMinutes int, DurationSessionInHours decimal(18,3), PricePerOneHour decimal(18,6), InclusiveTax bit, ExpiryPeriodTypeID varchar(50), ExpiryPeriodValue int, AllowanceTypeID int, TotalCommissionPercentageTrainers decimal(18,6), GracePeriodToReSchedule int, MaxCountOfReschedule int, GracePeriodToCancel int, TaxGroupID int, DefaultDiscount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## GymTransactionTypes  (rows in demo: 5, SetupTableFlag)
Screens: Gym Transaction Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## Procedures
API_GymGetTMSDate
GymBookingPackageServices_Create
GymBookingPackagesScheduleBooking_Create
GymBookingPackages_Create
GymBookingScheduleAttendanceTrans_Create
GymBookingScheduleAttendance_Create
GymBookingScheduleAttendance_FinalApprove
GymBookingScheduleAttendance_FinalApprove_Backup
GymBookingScheduleAttendance_FirstApprove
GymBookingScheduleAttendance_Reject
GymBookingScheduleAttendance_Validate
GymBookingSchedule_Create
GymBookingServiceDetails_Create
GymBookingServices_Create
GymBooking_Clear
GymBooking_Create
GymBooking_CreateInvoice
GymBooking_FinalApprove
GymBooking_FinalApprove_Old
GymBooking_FirstApprove
GymBooking_LogAutomatic
GymBooking_Reschedule
GymBooking_Validate
GymEvents_Create
GymInternalNoteRpt_Create
GymInvoiceReceiptTrans_Create
GymInvoiceReceipts_Validate
GymInvoices_Clear
GymInvoices_Create
GymInvoices_Fetch
GymInvoices_Fetch_BackUp
GymInvoices_FinalApprove
GymInvoices_FinalApprove_BackUp
GymInvoices_FirstApprove
GymInvoices_Reject
GymInvoices_Revoke
GymInvoices_SendSecretCode
GymInvoices_Validate
GymModifications_Clear
GymModifications_Create
GymModifications_FinalApprove
GymModifications_FirstApprove
GymModifications_Validate
GymPackageServiceDetails_Create
GymPackageService_Create
GymPackages_Create
GymRevenue_Clear
GymRevenue_Create
GymRevenue_Fetch
GymRevenue_FinalApprove
GymRevenue_FirstApprove
GymRevenue_SQLGenerateAutomatic
GymRevenue_Validate
GymSubscriptionJournalPaymentSchedule_Create
GymSubscriptionJournal_Clear
GymSubscriptionJournal_Create
GymSubscriptionJournal_CreateInvoice
GymSubscriptionJournal_FinalApprove
GymSubscriptionJournal_FirstApprove
GymSubscriptionJournal_Validate
GymSubscriptionJournals_Reject
GymSubscriptionPaymentSchedule_Create
GymSubscriptionRevenueTrans_Create
GymSubscriptionSummaryRpt_Create
GymSubscriptionSummary_Open
GymSubscriptionTypePaymentSchedule_Create
GymSubscriptionType_Create
GymSubscription_Activate
GymSubscription_ActivateFPSold
GymSubscription_Clear
GymSubscription_Create
GymSubscription_CreateInvoice
GymSubscription_FinalApprove
GymSubscription_FirstApprove
GymSubscription_LogAutomatic
GymSubscription_Open
GymSubscription_Reject
GymSubscription_Revoke
GymSubscription_Validate
GymTrainingJournalReScheduleTrainer_GetConflictTime
GymTrainingJournalReSchedule_Create
GymTrainingJournalTrainers_Create
GymTrainingJournals_Clear
GymTrainingJournals_Create
GymTrainingJournals_FinalApprove
GymTrainingJournals_FirstApprove
GymTrainingJournals_Validate
GymTrainingProgrammeSchedule_Create
GymTrainingProgramme_LogAutomatic
GymTrainingProgrammes_Approve
GymTrainingProgrammes_Cancel
GymTrainingProgrammes_Clear
GymTrainingProgrammes_Create
GymTrainingProgrammes_Reschedule
GymTrainingProgrammes_Start
GymTrainingRegistrationCusts_Create
GymTrainingRegistrationTrainers_Create
GymTrainingRegistration_Activate
GymTrainingRegistration_Clear
GymTrainingRegistration_Create
GymTrainingRegistration_CreateInvoice
GymTrainingRegistration_Create_Backup
GymTrainingRegistration_Fetch
GymTrainingRegistration_FinalApprove
GymTrainingRegistration_FirstApprove
GymTrainingRegistration_Reject
GymTrainingRegistration_Validate
GymTrainingRegistration_Validate_Backup
GymTrainingScheduleAttendance_Create
GymTrainingScheduleAttendance_FinalApprove
GymTrainingScheduleAttendance_FirstApprove
GymTrainingScheduleAttendance_Reject
GymTrainingScheduleAttendance_Validate
GymTrainingScheduleTrainer_GetConflictTime
GymTrainingSchedule_Create
GymTrainingTypePaymentSchedule_Create
GymTrainingTypeSchedule_Create
GymTrainingTypes_Create
GymUpdateMedicalTest_Allow
GymUpdateMedicalTest_Ignore
Gym_BachDailyLogs
Gym_BatchUpdate
