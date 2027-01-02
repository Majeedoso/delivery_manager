// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Hanya Manager';

  @override
  String get login => 'Login';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get rememberMe => 'Remember Me';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInWithEmail => 'Sign in with Email';

  @override
  String get checkingAuthentication => 'Checking authentication...';

  @override
  String get logout => 'Logout';

  @override
  String get language => 'Language';

  @override
  String get or => 'OR';

  @override
  String get profile => 'Profile';

  @override
  String get userType => 'User Type';

  @override
  String get settings => 'Settings';

  @override
  String get appSettings => 'App Settings';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get appInformation => 'App Information';

  @override
  String get version => 'Version';

  @override
  String get checkForUpdates => 'Check for Updates';

  @override
  String get aboutApp => 'About App';

  @override
  String get aboutDescription => 'The Manager app gives you complete oversight of the entire delivery platform. Approve users, monitor performance, configure system settings, and manage coupons — all from a powerful admin dashboard.';

  @override
  String get features => 'Features';

  @override
  String get userAuthentication => 'User Management';

  @override
  String get userAuthenticationDescription => 'Approve drivers, restaurants, stores, and operators, and manage account suspensions';

  @override
  String get multiLanguageSupport => 'Analytics & Reports';

  @override
  String get multiLanguageSupportDescription => 'Monitor revenue, order trends, and platform performance through detailed dashboards';

  @override
  String get secureStorage => 'System Settings';

  @override
  String get secureStorageDescription => 'Configure delivery fees, commission rates, and platform-wide operational rules';

  @override
  String get googleSignIn => 'Coupons';

  @override
  String get googleSignInDescription => 'Create coupons, set their limits and the zones where they apply';

  @override
  String get contactUs => 'Contact Us';

  @override
  String copyright(String year) {
    return '© $year Hanya Manager. All rights reserved.';
  }

  @override
  String get website => 'Website';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get changeEmail => 'Change Email';

  @override
  String get updateProfile => 'Update Profile';

  @override
  String get main => 'Main';

  @override
  String get refresh => 'Refresh';

  @override
  String get total => 'Total';

  @override
  String get deliveryFee => 'Delivery Fee';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get statistics => 'Statistics';

  @override
  String get statisticsMoney => 'Money';

  @override
  String get statisticsOrders => 'Orders';

  @override
  String get ordersPlaced => 'Orders';

  @override
  String get ordersPendingVerification => 'Pending Verification';

  @override
  String get ordersAcceptedByOperator => 'Accepted by Operator';

  @override
  String get ordersAcceptedByRestaurant => 'Accepted by Restaurant or Store';

  @override
  String get ordersRejectedByOperator => 'Rejected by Operator';

  @override
  String get ordersRejectedByRestaurant => 'Rejected by Restaurant or Store';

  @override
  String get ordersAcceptedByDriver => 'Accepted by Driver';

  @override
  String get ordersCancelled => 'Canceled';

  @override
  String get noUserDataAvailable => 'No user data available';

  @override
  String get user => 'User';

  @override
  String get delivered => 'Delivered';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetYourPassword => 'Reset Your Password';

  @override
  String get enterEmailDescription => 'Enter your email address and we\'ll send you an OTP code to reset your password.';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get enterOtpCode => 'Enter OTP Code';

  @override
  String get enterOtpDescription => 'Enter the 6-digit OTP sent to your email\nIt will be verified automatically when complete';

  @override
  String get setNewPassword => 'Set New Password';

  @override
  String get enterNewPasswordDescription => 'Enter your new password below';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm Password';

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get verifyEmail => 'Verify Email';

  @override
  String get enterOtp => 'Enter OTP';

  @override
  String get otpSentTo => 'OTP sent to';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get confirmEmailChange => 'Confirm Email Change';

  @override
  String resendIn(int seconds) {
    return 'You can resend OTP in ${seconds}s';
  }

  @override
  String get emailNotVerified => 'Email Not Verified';

  @override
  String get emailVerificationRequired => 'Please verify your email address before accessing this resource. A verification code (OTP) has been sent to your email address. Please check your inbox and enter the 6-digit code to verify your email.';

  @override
  String get resendVerificationEmail => 'Resend Verification';

  @override
  String get checkStatus => 'Check Status';

  @override
  String get checkStatusDescription => 'Tap \"Check Status\" to see if your account has been approved';

  @override
  String get initializing => 'Initializing...';

  @override
  String get initializationFailed => 'Initialization failed';

  @override
  String get checkingInternet => 'Checking internet connection...';

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get noInternetDescription => 'Please check your internet connection and try again.';

  @override
  String get retry => 'Retry';

  @override
  String get updateRequired => 'Update Required';

  @override
  String get updateRequiredDescription => 'A new version of the app is available. Please update to continue using the app.';

  @override
  String get minimumRequiredVersion => 'Minimum Required Version';

  @override
  String get latestAvailableVersion => 'Latest Available Version';

  @override
  String get updateNow => 'Update Now';

  @override
  String get updateIsRequired => 'Update is required to continue';

  @override
  String get yourCurrentVersion => 'Your Current Version';

  @override
  String get updateAvailable => 'An update is available. Please update to continue using the app.';

  @override
  String get updateAvailableOptional => 'A new version is available. Update to get the latest features.';

  @override
  String get appUpToDate => 'Your app is up to date!';

  @override
  String get accountStatus => 'Account Status';

  @override
  String get areYouSureLogout => 'Are you sure you want to logout?';

  @override
  String get cancel => 'Cancel';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get newEmailAddress => 'New Email Address';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newEmailMustBeDifferent => 'New email must be different from current email';

  @override
  String get day => 'day';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get dateRange => 'Date Range';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get selectDate => 'Select date';

  @override
  String get errorLoadingStatistics => 'Error loading statistics';

  @override
  String get noStatisticsAvailable => 'No statistics available';

  @override
  String get overview => 'Overview';

  @override
  String get totalOrders => 'Total Orders';

  @override
  String get accepted => 'Accepted';

  @override
  String get pending => 'Pending';

  @override
  String get rejected => 'Rejected';

  @override
  String get performanceMetrics => 'Performance Metrics';

  @override
  String get acceptedOrdersSuccessRateGood => 'High success rate means you\'re accepting orders you can fulfill reliably.';

  @override
  String get acceptedOrdersSuccessRateBad => 'Low success rate indicates issues with order fulfillment - review your capacity.';

  @override
  String get acceptedOrdersFailureRateGood => 'Low failure rate shows reliable order handling.';

  @override
  String get acceptedOrdersFailureRateBad => 'High failure rate damages reputation - consider why orders are failing.';

  @override
  String get averageRespondingTimeGood => 'Fast response times lead to better customer satisfaction and higher order acceptance.';

  @override
  String get averageRespondingTimeBad => 'Slow response times may result in cancelled orders and unhappy customers.';

  @override
  String get whenGood => 'When good';

  @override
  String get whenBad => 'When bad';

  @override
  String get close => 'Close';

  @override
  String get all => 'All';

  @override
  String get second => 'second';

  @override
  String get seconds => 'seconds';

  @override
  String get minute => 'minute';

  @override
  String get hour => 'hour';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetworkTimeout => 'Request timed out. Please check your internet connection and try again.';

  @override
  String get errorConnectionError => 'Cannot connect to server. Please check your internet connection and ensure the server is running.';

  @override
  String get errorRequestCancelled => 'Request was cancelled. Please try again.';

  @override
  String get errorNetworkGeneric => 'Network error occurred. Please check your internet connection and try again.';

  @override
  String get errorInvalidRequest => 'Invalid request. Please check your input and try again.';

  @override
  String get errorSessionExpired => 'Your session has expired. Please login again.';

  @override
  String get errorNoPermission => 'You do not have permission to perform this action.';

  @override
  String get errorNotFound => 'The requested resource was not found.';

  @override
  String get errorConflict => 'This action conflicts with the current state. Please refresh and try again.';

  @override
  String get errorValidation => 'Validation error. Please check your input.';

  @override
  String get errorTooManyRequests => 'Too many requests. Please wait a moment and try again.';

  @override
  String get errorServerUnavailable => 'Service temporarily unavailable. Please try again later.';

  @override
  String get errorServerGeneric => 'Server error occurred. Please try again later.';

  @override
  String get errorDatabaseLocal => 'Unable to save data locally. Please try again.';

  @override
  String get errorCacheLoad => 'Unable to load cached data. Please refresh.';

  @override
  String get errorAuthFailed => 'Authentication failed. Please check your credentials and try again.';

  @override
  String get errorInvalidCredentials => 'Invalid email or password. Please check your credentials and try again.';

  @override
  String get errorAuthRequired => 'Authentication required. Please login again.';

  @override
  String get errorSignInCancelled => 'Sign-in was cancelled.';

  @override
  String get errorServerMaintenance => 'Service is temporarily unavailable for maintenance. Please try again later.';

  @override
  String get errorDatabaseServer => 'Database error occurred. Please try again later.';

  @override
  String get customer => 'Customer';

  @override
  String get restaurant => 'Restaurant';

  @override
  String get store => 'Store';

  @override
  String storeNamed(String name) {
    return 'Store · $name';
  }

  @override
  String get description => 'Description';

  @override
  String get isOpen => 'Is Open';

  @override
  String get notes => 'Notes';

  @override
  String get rejectionReason => 'Reason';

  @override
  String get confirm => 'Confirm';

  @override
  String get loadMore => 'Load More';

  @override
  String get drivers => 'Drivers';

  @override
  String get call => 'Call';

  @override
  String get currentPasswordRequired => 'Current password is required';

  @override
  String get newPasswordRequired => 'New password is required';

  @override
  String get passwordMinLength8 => 'Password must be at least 8 characters';

  @override
  String get passwordComplexity => 'Password must contain uppercase, lowercase, number, and symbol';

  @override
  String get pleaseConfirmNewPassword => 'Please confirm your new password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountConfirmation => 'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently deleted.\n\nYou will need to verify your identity with an OTP code sent to your email.';

  @override
  String get continueButton => 'Continue';

  @override
  String errorOpeningUrl(String error) {
    return 'Error opening URL: $error';
  }

  @override
  String get emailVerifiedSuccessfully => 'Email verified successfully';

  @override
  String get failedToVerifyEmailOtp => 'Failed to verify email OTP';

  @override
  String get requestTimeoutCheckConnection => 'Request timeout. Please check your internet connection and try again.';

  @override
  String get cannotConnectToServer => 'Cannot connect to server. Please check your internet connection.';

  @override
  String get verificationOtpSentSuccessfully => 'Verification OTP sent successfully. Please check your email.';

  @override
  String get failedToResendVerificationOtp => 'Failed to resend verification OTP';

  @override
  String get emailChangeOtpSentSuccessfully => 'Email change OTP sent successfully. Please check your new email.';

  @override
  String get pleaseEnterValid6DigitOtp => 'Please enter a valid 6-digit OTP';

  @override
  String get urlNotAvailable => 'URL not available. Please try again later.';

  @override
  String get closed => 'Closed';

  @override
  String get sunday => 'Sunday';

  @override
  String get open => 'Open';

  @override
  String get unsavedChanges => 'Unsaved Changes';

  @override
  String get unsavedChangesMessage => 'You have unsaved changes. Do you want to save them or discard them?';

  @override
  String get save => 'Save';

  @override
  String get discard => 'Discard';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get search => 'Search';

  @override
  String get active => 'Active';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get selected => 'Selected';

  @override
  String get remove => 'Remove';

  @override
  String get isActive => 'Is Active';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get bank => 'Bank';

  @override
  String get errorLoadingData => 'Error loading data';

  @override
  String get noDataAvailable => 'No data available';

  @override
  String get amount => 'Amount';

  @override
  String get driver => 'Driver';

  @override
  String get transactions => 'Transactions';

  @override
  String get bankArchive => 'Bank Archive';

  @override
  String get approvedBy => 'Approved by';

  @override
  String get transactionType => 'Type';

  @override
  String get selectDriver => 'Select Driver';

  @override
  String get date => 'Date';

  @override
  String get status => 'Status';

  @override
  String get receivables => 'Credits';

  @override
  String get payables => 'Debts';

  @override
  String get receivablesAndPayables => 'Credits and Debts';

  @override
  String get newTransaction => 'New Transaction';

  @override
  String get transactionsHistory => 'Transaction History';

  @override
  String get performance => 'Performance';

  @override
  String get allTime => 'All Time';

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This Week';

  @override
  String get thisMonth => 'This Month';

  @override
  String get thisYear => 'This Year';

  @override
  String get responseSpeed => 'Response Speed';

  @override
  String get responseSpeedDescription => 'Time to accept or reject orders';

  @override
  String get preparationSpeed => 'Preparation Speed';

  @override
  String get preparationSpeedDescription => 'Time to prepare accepted orders';

  @override
  String get decisionQuality => 'Decision Quality';

  @override
  String get decisionQualityDescription => 'Rate of completed vs accepted orders';

  @override
  String get poorDecisions => 'Poor Decisions';

  @override
  String get poorDecisionsDescription => 'Rate of cancelled orders after acceptance';

  @override
  String get totalDebt => 'Total Debt';

  @override
  String get systemDebt => 'System';

  @override
  String get systemDebtDescription => 'Amount owed to system manager for delivery fees';

  @override
  String get restaurantDebts => 'Restaurants & Stores';

  @override
  String get restaurantCredits => 'Restaurants & Stores';

  @override
  String get recordPayment => 'Record Payment';

  @override
  String get recordSystemPayment => 'Record System Payment';

  @override
  String get noDebts => 'No Outstanding Debts';

  @override
  String get confirmedAt => 'Confirmed At';

  @override
  String get invalidAmount => 'Invalid amount';

  @override
  String get noTransactionsFound => 'No Transactions Found';

  @override
  String get paymentType => 'Payment Type';

  @override
  String get selectRestaurant => 'Select Restaurant';

  @override
  String get selectStore => 'Select Store';

  @override
  String get paymentDate => 'Payment Date';

  @override
  String get totalCredits => 'Total Credits';

  @override
  String get overpay => 'Overpay';

  @override
  String get pickupSpeed => 'Pickup Speed';

  @override
  String get pickupSpeedDescription => 'Time from food ready to pickup';

  @override
  String get completionRate => 'Completion Rate';

  @override
  String get cancellationRate => 'Cancellation Rate';

  @override
  String get cancellationRateDescription => 'Percentage of accepted orders that were cancelled';

  @override
  String get ok => 'OK';

  @override
  String get understood => 'Understood';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get wrongApp => 'Wrong App';

  @override
  String get accountNotFound => 'Account Not Found';

  @override
  String get accountNotFoundMessage => 'No manager account uses this email. Manager accounts are created by the platform\'s team, not in the app.';

  @override
  String get loginFailed => 'Login Failed';

  @override
  String get invalidCredentialsMessage => 'The email or password you entered is incorrect. Please check your credentials and try again.';

  @override
  String get userManagement => 'User Management';

  @override
  String get errorLoadingUsers => 'Error Loading Users';

  @override
  String get noUsersFound => 'No Users Found';

  @override
  String get noUsersMatchFilters => 'No users match your filters';

  @override
  String get noUsersInSystem => 'No users in the system';

  @override
  String get userApprovedSuccessfully => 'User approved successfully';

  @override
  String get userRejectedSuccessfully => 'User rejected successfully';

  @override
  String get userSuspendedSuccessfully => 'User suspended successfully';

  @override
  String get userActivatedSuccessfully => 'User activated successfully';

  @override
  String get changeStatus => 'Change Status';

  @override
  String get pendingApproval => 'Pending Approval';

  @override
  String get suspended => 'Suspended';

  @override
  String get operator => 'Operator';

  @override
  String get manager => 'Manager';

  @override
  String get filters => 'Filters';

  @override
  String get clear => 'Clear';

  @override
  String get allRoles => 'All Roles';

  @override
  String get allStatuses => 'All Statuses';

  @override
  String get rejectUser => 'Reject User';

  @override
  String rejectingUser(String userName) {
    return 'Rejecting: $userName';
  }

  @override
  String get rejectionReasonLabel => 'Rejection Reason *';

  @override
  String get enterRejectionReason => 'Enter reason for rejection...';

  @override
  String get minimumCharacters => 'Minimum 10 characters';

  @override
  String get rejectionReasonRequired => 'Rejection reason is required';

  @override
  String get reasonMinimum10Characters => 'Reason must be at least 10 characters';

  @override
  String get suspendUser => 'Suspend User';

  @override
  String suspendingUser(String userName) {
    return 'Suspending: $userName';
  }

  @override
  String get suspensionReasonLabel => 'Suspension Reason *';

  @override
  String get enterSuspensionReason => 'Enter reason for suspension...';

  @override
  String get suspensionReasonRequired => 'Suspension reason is required';

  @override
  String get searchUsers => 'Name, email or phone';

  @override
  String get coupons => 'Coupons';

  @override
  String get restaurantCoupons => 'Restaurant & Store Coupons';

  @override
  String get deliveryCoupons => 'Delivery Coupons';

  @override
  String get draft => 'Draft';

  @override
  String get disabled => 'Disabled';

  @override
  String get newDeliveryCoupon => 'New Delivery Coupon';

  @override
  String get newCoupon => 'New Coupon';

  @override
  String get noDeliveryCouponsYet => 'No delivery coupons yet';

  @override
  String get noCouponsYet => 'No coupons yet';

  @override
  String get createFirstDeliveryCoupon => 'Create your first delivery coupon!';

  @override
  String get createFirstCoupon => 'Create your first coupon to attract more customers!';

  @override
  String get off => 'OFF';

  @override
  String get discount => 'Discount';

  @override
  String get valid => 'Valid';

  @override
  String get uses => 'Uses';

  @override
  String get minOrder => 'Min Order';

  @override
  String get dzd => 'DZD';

  @override
  String get expired => 'Expired';

  @override
  String get globalAllRestaurants => 'Global (all restaurants and stores)';

  @override
  String get issuer => 'Issuer: ';

  @override
  String get discardChanges => 'Discard Changes?';

  @override
  String get editCoupon => 'Edit Coupon';

  @override
  String get update => 'Update';

  @override
  String get create => 'Create';

  @override
  String get couponCode => 'Coupon Code';

  @override
  String get couponCodeHint => 'e.g. SUMMER20';

  @override
  String get pleaseEnterCouponCode => 'Please enter a coupon code';

  @override
  String get codeMinLength => 'Code must be at least 3 characters';

  @override
  String get type => 'Type';

  @override
  String get percentage => 'Percentage';

  @override
  String get fixedAmount => 'Fixed Amount';

  @override
  String get value => 'Value';

  @override
  String get required => 'Required';

  @override
  String get min1 => 'Min 1';

  @override
  String get max100Percent => 'Max 100%';

  @override
  String get discountAppliesTo => 'Discount Applies To';

  @override
  String get orderSubtotal => 'Order Subtotal';

  @override
  String get validityPeriod => 'Validity Period';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get restaurantOptional => 'Restaurant or Store (Optional)';

  @override
  String get couponZonesOptional => 'Coupon Zones (Optional)';

  @override
  String get manageZones => 'Manage Zones';

  @override
  String get usageLimitsOptional => 'Usage Limits (Optional)';

  @override
  String get totalUses => 'Total uses';

  @override
  String get perCustomer => 'Per customer';

  @override
  String get orderConstraintsOptional => 'Order Constraints (Optional)';

  @override
  String get minOrderDzd => 'Min order (DZD)';

  @override
  String get maxDiscountDzd => 'Max discount (DZD)';

  @override
  String get singleDishOnly => 'One dish only';

  @override
  String get singleDishOnlyHint => 'Only for an order of one dish, once';

  @override
  String get descriptionOptional => 'Description (Optional)';

  @override
  String get internalNoteHint => 'Internal note about this coupon...';

  @override
  String get noCouponZonesAvailable => 'No coupon zones available. Create zones to restrict coupon availability.';

  @override
  String get selectZonesInfo => 'Select zones (applies to all if none selected)';

  @override
  String get noRestaurantsAvailable => 'No restaurants or stores available. This coupon will be global.';

  @override
  String get selectedRestaurant => 'Selected Restaurant';

  @override
  String get allRestaurantsGlobal => 'All Restaurants & Stores (Global)';

  @override
  String get kmRadius => 'km radius';

  @override
  String get couponZones => 'Coupon Zones';

  @override
  String get addZone => 'Add Zone';

  @override
  String get success => 'Success!';

  @override
  String get errorOccurred => 'Error occurred';

  @override
  String get noCouponZonesYet => 'No coupon zones yet';

  @override
  String get createZonesToRestrict => 'Create zones to restrict coupons\\nto specific areas';

  @override
  String get createZone => 'Create Zone';

  @override
  String get editZone => 'Edit Zone';

  @override
  String get zoneNameRequired => 'Zone Name *';

  @override
  String get zoneNameHint => 'e.g., Downtown Area';

  @override
  String get optionalDescription => 'Optional description';

  @override
  String get latitudeHint => 'e.g., 36.7538';

  @override
  String get longitudeHint => 'e.g., 3.0588';

  @override
  String get radiusKm => 'Radius (km)';

  @override
  String get radiusHint => 'e.g., 5.0';

  @override
  String get km => 'km';

  @override
  String get zoneNameIsRequired => 'Zone name is required';

  @override
  String get deleteZone => 'Delete Zone';

  @override
  String deleteZoneConfirmation(Object zoneName) {
    return 'Are you sure you want to delete \"$zoneName\"?';
  }

  @override
  String get currency => 'DZD';

  @override
  String get revenueOverview => 'Overview';

  @override
  String get totalRevenue => 'Total Revenue';

  @override
  String get subtotalRevenue => 'Dishes & Products';

  @override
  String get deliveryFeesCollected => 'Delivery Fees';

  @override
  String get platformEarnings => 'Revenues';

  @override
  String get platformRevenue => 'Platform Revenue';

  @override
  String get platformShort => 'Platform';

  @override
  String get driverEarnings => 'Driver Earnings';

  @override
  String get driversShort => 'Drivers';

  @override
  String get restaurantEarnings => 'Restaurant Earnings';

  @override
  String get restaurantsShort => 'Restaurants & Stores';

  @override
  String get totalRevenueDesc => 'Total amount paid by customers for all delivered orders: the dishes, the products and the delivery fees.';

  @override
  String get subtotalRevenueDesc => 'The total of the dishes and products in all delivered orders, excluding delivery fees.';

  @override
  String get deliveryFeesDesc => 'Total delivery fees charged to customers across all delivered orders.';

  @override
  String get platformRevenueDesc => 'The platform\'s commission: a percentage taken from the orders of restaurants and stores and from driver delivery fees.';

  @override
  String get driversRevenueDesc => 'What drivers actually keep: delivery fees collected minus the platform\'s commission on deliveries.';

  @override
  String get restaurantsRevenueDesc => 'What restaurants and stores actually keep: the revenue of their orders minus the platform\'s commission.';

  @override
  String get restaurantEarningsSection => 'Earnings';

  @override
  String get restaurantNetEarnings => 'Net Earnings';

  @override
  String get driverEarningsSection => 'Earnings';

  @override
  String get driverNetEarnings => 'Net Earnings';

  @override
  String get averageOrderValueDesc => 'The average total amount (dishes or products + delivery) per delivered order in the selected period.';

  @override
  String get orderMetrics => 'Order Metrics';

  @override
  String get averageOrderValue => 'Average Order Value';

  @override
  String get statisticsRatings => 'Ratings';

  @override
  String get statisticsPerformance => 'Performance';

  @override
  String get deliveryPerformance => 'Delivery Performance';

  @override
  String get totalDeliveries => 'Total Deliveries';

  @override
  String get completedDeliveries => 'Completed Deliveries';

  @override
  String get cancelledDeliveries => 'Cancelled Deliveries';

  @override
  String get onTimeRate => 'On-Time Rate';

  @override
  String get avgDeliveryTime => 'Avg. Delivery Time';

  @override
  String get fastestDelivery => 'Fastest Delivery';

  @override
  String get slowestDelivery => 'Slowest Delivery';

  @override
  String get totalDeliveriesDesc => 'The total number of delivery orders in the selected period.';

  @override
  String get completedDeliveriesDesc => 'Orders that were successfully delivered to the customer.';

  @override
  String get cancelledDeliveriesDesc => 'Orders that were cancelled after being accepted.';

  @override
  String get completionRateDesc => 'Percentage of accepted orders that were successfully delivered.';

  @override
  String get avgDeliveryTimeDesc => 'Average time in minutes from order pickup to delivery.';

  @override
  String get onTimeRateDesc => 'Percentage of deliveries completed within the target time.';

  @override
  String get fastestDeliveryDesc => 'The shortest delivery time recorded in the selected period.';

  @override
  String get slowestDeliveryDesc => 'The longest delivery time recorded in the selected period.';

  @override
  String get minutesAbbr => 'min';

  @override
  String get averageRating => 'Average Rating';

  @override
  String get totalRatings => 'Total Ratings';

  @override
  String get ratingDistribution => 'Rating Distribution';

  @override
  String get foodQualityRating => 'Food Quality';

  @override
  String get restaurantServiceRating => 'Restaurant Service';

  @override
  String get deliverySpeedRating => 'Delivery Speed';

  @override
  String get reorderRate => 'Reorder Rate';

  @override
  String get recommendRate => 'Recommend Rate';

  @override
  String get outOf5 => 'out of 5';

  @override
  String get restaurantsTab => 'Restaurants & Stores';

  @override
  String get reviews => 'reviews';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String get driversTab => 'Drivers';

  @override
  String get dashboard => 'Platform settings';

  @override
  String get failedToLoadSettings => 'Failed to load settings';

  @override
  String get noSettingsFound => 'No settings found';

  @override
  String get settingUpdatedSuccessfully => 'Setting updated successfully';

  @override
  String get emptyInParentheses => '(empty)';

  @override
  String get newValue => 'New value';

  @override
  String get invalidRouteArguments => 'Invalid route arguments';

  @override
  String get invalidAppVersionArgument => 'Invalid app version argument';

  @override
  String get globalCoupons => 'Global Coupons';

  @override
  String get enterVerificationCode => 'Enter Verification Code';

  @override
  String weSentVerificationCodeTo(Object email) {
    return 'We sent a verification code to $email';
  }

  @override
  String get confirmAccountDeletionCodeMessage => 'Please enter the code to confirm account deletion. This action cannot be undone.';

  @override
  String get unableToCheckForUpdates => 'Unable to check for updates. Please try again later.';

  @override
  String get accountPendingApprovalMessage => 'Your account is pending manager approval. Please wait for a manager to review and approve your account before you can access the system. You will be notified once your account is approved.';

  @override
  String get accountSuspendedMessage => 'Your account has been suspended. Please contact support for assistance.';

  @override
  String get accountRejectedMessage => 'Your account has been rejected. Please contact support for more information.';

  @override
  String balanceForPeriod(String period) {
    return '($period Balance)';
  }

  @override
  String get updateLinkUnavailable => 'The update can\'t be opened on this device. Please contact us to get the new version.';

  @override
  String get pageNotFound => 'Page Not Found';

  @override
  String get accountApprovedRedirectingMessage => 'Your account has been approved! Redirecting...';

  @override
  String get accountPendingApproval => 'Account Pending Approval';

  @override
  String get accountPendingApprovalFallbackMessage => 'Your account is pending manager approval. Please wait for a manager to review and approve your account before you can access the system.';

  @override
  String get accountRejected => 'Account Rejected';

  @override
  String get accountSuspended => 'Account Suspended';

  @override
  String get appFailedToInitializeProperly => 'The app failed to initialize properly.';

  @override
  String get pleaseConfirmYourPassword => 'Please confirm your password';

  @override
  String get nameIsRequired => 'Name is required';

  @override
  String get nameTooShort => 'Name must be at least 2 characters';

  @override
  String get phoneTooShort => 'Phone number must be at least 10 digits';

  @override
  String usesUnlimited(int count) {
    return '$count (unlimited)';
  }

  @override
  String get finalTotalGlobal => 'Final Total (Global)';

  @override
  String zonesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones selected',
      one: '1 zone selected',
    );
    return '$_temp0';
  }

  @override
  String get settingSystemManagerOrderPercentageName => 'Commission on orders';

  @override
  String get settingSystemManagerOrderPercentageRole => 'The platform\'s part of the food subtotal';

  @override
  String get settingSystemManagerOrderPercentageHelp => 'The percentage of every order\'s food subtotal that the platform keeps as its commission. For example, 10 means the platform earns 10 DZD for every 100 DZD of food ordered. When an order is delivered, the bank records it as owed by the restaurant to the platform (the driver owes the restaurant the whole food subtotal). A restaurant with a rate of its own (Restaurant commissions, on this page) pays that one instead.';

  @override
  String get settingSystemManagerDeliveryFeePercentageName => 'Share of the delivery fee';

  @override
  String get settingSystemManagerDeliveryFeePercentageRole => 'The platform\'s part of each delivery fee';

  @override
  String get settingSystemManagerDeliveryFeePercentageHelp => 'The percentage of the delivery fee that goes to the platform; the driver keeps the rest. For example, with 30 the platform keeps 30% of each delivery fee and the driver 70%. The bank applies it every time an order is delivered. A driver with a rate of their own (Driver commissions, on this page) pays that one instead.';

  @override
  String get settingContactEmailName => 'Support email';

  @override
  String get settingContactEmailRole => 'Shown in every app';

  @override
  String get settingContactEmailHelp => 'Shown with the other contact details on the Contact and About pages of every app (customer, driver, restaurant, operator). Change it whenever your support address changes, so users always reach the right inbox.';

  @override
  String get settingContactPhoneName => 'Support phone';

  @override
  String get settingContactPhoneRole => 'Shown in every app';

  @override
  String get settingContactPhoneHelp => 'Shown on the Contact page of every app. The apps read it from the server, so a change here reaches every app at once, with no new app version.';

  @override
  String get settingContactWebsiteName => 'Website';

  @override
  String get settingContactWebsiteRole => 'Shown in every app';

  @override
  String get settingContactWebsiteHelp => 'The address of your platform\'s website, shown on the About and Contact pages of every app and opened in the phone\'s browser when tapped.';

  @override
  String get settingContactAddressName => 'Postal address';

  @override
  String get settingContactAddressRole => 'The company\'s address';

  @override
  String get settingContactAddressHelp => 'Your company\'s official address. It is printed in the contact part of the Privacy Policy and Terms of Service pages (in every language) and sent to the apps with the other contact details. Leave it empty to hide the address line.';

  @override
  String get settingMinimumDeliveryFeeName => 'Minimum delivery fee';

  @override
  String get settingMinimumDeliveryFeeRole => 'The least a delivery costs';

  @override
  String get settingMinimumDeliveryFeeHelp => 'The least a customer is ever charged for delivery, however close the restaurant is. For example, 50 means even a 300-metre order costs 50 DZD for delivery. Set 0 for no minimum: the formula\'s result is used as it is.';

  @override
  String get settingMaximumDeliveryFeeName => 'Maximum delivery fee';

  @override
  String get settingMaximumDeliveryFeeRole => 'The most a delivery costs';

  @override
  String get settingMaximumDeliveryFeeHelp => 'The most a customer can be charged for delivery, however far the restaurant is. For example, 500 means a 20 km order never costs more than 500 DZD for delivery. Set 0 for no maximum: the formula\'s result is used as it is.';

  @override
  String get settingMaxDriverConcurrentOrdersName => 'Orders a driver holds at once';

  @override
  String get settingMaxDriverConcurrentOrdersRole => 'The most active orders per driver';

  @override
  String get settingMaxDriverConcurrentOrdersHelp => 'The most active orders one driver can hold at the same time. Once a driver holds this many, no new order is offered to them until one is delivered or given back. Raise it for busy periods; lower it to keep deliveries short.';

  @override
  String get settingFixedDeliveryFeeName => 'Fixed delivery fee';

  @override
  String get settingFixedDeliveryFeeRole => 'The flat part of every delivery fee';

  @override
  String get settingFixedDeliveryFeeHelp => 'A flat amount in every delivery fee, whatever the distance: fee = fixed fee + (price per metre × distance in metres), then rounded and kept between the minimum and the maximum. Raising it raises what every customer pays for delivery.';

  @override
  String get settingPricePerMeterName => 'Price per metre';

  @override
  String get settingPricePerMeterRole => 'The distance part of the delivery fee';

  @override
  String get settingPricePerMeterHelp => 'What each metre of road between the restaurant and the delivery address adds to the fee. For example, 0.02 DZD per metre means a 5 km route adds 100 DZD to the fixed fee. The road distance comes from Mapbox or OpenRouteService. At the hours of a slot switched on (Delivery fee by hour), the slot\'s own price applies instead.';

  @override
  String get settingMaxDeliveryDistanceKmName => 'Maximum delivery distance';

  @override
  String get settingMaxDeliveryDistanceKmRole => 'How far a delivery can go';

  @override
  String get settingMaxDeliveryDistanceKmHelp => 'An order whose delivery address is farther than this many kilometres from the restaurant is refused when it is placed. It spares drivers very long trips and keeps delivery times predictable. Raise or lower it to widen or narrow your service area.';

  @override
  String get settingAverageCitySpeedKmhName => 'City speed';

  @override
  String get settingAverageCitySpeedKmhRole => 'For the delivery time when no route is known';

  @override
  String get settingAverageCitySpeedKmhHelp => 'When neither Mapbox nor OpenRouteService answers, the distance is measured in a straight line and this speed gives the time the delivery takes through city streets. A usual value is 25 to 40 km/h, for traffic and stops.';

  @override
  String get settingAverageHighwaySpeedKmhName => 'Highway speed';

  @override
  String get settingAverageHighwaySpeedKmhRole => 'For the long part of such a trip';

  @override
  String get settingAverageHighwaySpeedKmhHelp => 'Used with the city speed in that straight-line estimate: beyond the city-to-highway distance, the rest of the trip is counted at this faster speed. A usual value is 80 to 120 km/h.';

  @override
  String get settingCityHighwayTransitionKmName => 'City-to-highway distance';

  @override
  String get settingCityHighwayTransitionKmRole => 'Where the city speed stops';

  @override
  String get settingCityHighwayTransitionKmHelp => 'In that straight-line estimate, a trip shorter than this is counted entirely at city speed; the kilometres beyond it at highway speed. For example, 5 means the first 5 km at city speed and the rest at highway speed.';

  @override
  String get settingCurrencyName => 'Currency';

  @override
  String get settingCurrencyRole => 'The platform\'s currency code';

  @override
  String get settingCurrencyHelp => 'The ISO 4217 code of the currency of every amount on the platform: order totals, delivery fees, earnings, notifications. For example, \"DZD\" for the Algerian dinar. The server writes it after amounts and sends it to every app.';

  @override
  String get settingBirthdayGiftEnabledName => 'Offer the birthday order';

  @override
  String get settingBirthdayGiftEnabledRole => 'Once a year, up to the cap';

  @override
  String get settingBirthdayGiftEnabledHelp => 'When it is switched on, a customer who orders on their birthday gets that order paid for, up to the birthday gift cap, once a year. When it is switched off, there is no birthday gift. It turns the promotion on or off without touching the code.';

  @override
  String get settingBirthdayGiftCapName => 'Cap of the gift';

  @override
  String get settingBirthdayGiftCapRole => 'The most a birthday gift covers';

  @override
  String get settingBirthdayGiftCapHelp => 'The most a birthday gift covers, in the platform\'s currency. For example, with a cap of 500, a 700 DZD birthday order is reduced by 500 DZD. It keeps the gift reasonable on large orders.';

  @override
  String get settingCustomerRestaurantRadiusKmName => 'Restaurant and store search radius';

  @override
  String get settingCustomerRestaurantRadiusKmRole => 'Which restaurants and stores a customer sees';

  @override
  String get settingCustomerRestaurantRadiusKmHelp => 'A customer is shown the restaurants within this many kilometres of where they are. A larger radius shows more choice, but may include restaurants too far to deliver in good time.';

  @override
  String get settingCustomerRestaurantPrefilterRadiusKmName => 'Search pre-filter radius';

  @override
  String get settingCustomerRestaurantPrefilterRadiusKmRole => 'A first, quicker sorting of the restaurants and stores';

  @override
  String get settingCustomerRestaurantPrefilterRadiusKmHelp => 'Before the exact distance check, the database keeps only the restaurants within this larger radius, which is quicker. It must be at least the restaurant search radius: smaller, it would leave out nearby restaurants; much larger, it only makes the search slower.';

  @override
  String get settingPrivacyPolicyUrlName => 'Privacy Policy link';

  @override
  String get settingPrivacyPolicyUrlRole => 'Shown in every app';

  @override
  String get settingPrivacyPolicyUrlHelp => 'Opened in the phone\'s browser when someone taps \"Privacy Policy\" in any app. Change it here whenever you publish a new version of your policy: no app update is needed.';

  @override
  String get settingTermsOfServiceUrlName => 'Terms of Service link';

  @override
  String get settingTermsOfServiceUrlRole => 'Shown in every app';

  @override
  String get settingTermsOfServiceUrlHelp => 'Opened in the phone\'s browser when someone taps \"Terms of Service\" in any app. Change it here whenever you revise your terms: no app update is needed.';

  @override
  String get settingMinOrderSchedulingMinutesName => 'Scheduling notice';

  @override
  String get settingMinOrderSchedulingMinutesRole => 'How far ahead an order is scheduled';

  @override
  String get settingMinOrderSchedulingMinutesHelp => 'A customer scheduling an order must pick a time at least this many minutes ahead. For example, 30 means no order can be scheduled for the next 30 minutes. It gives restaurants and drivers enough time to get ready.';

  @override
  String get settingNumberOfOrdersToBeTrustedName => 'Orders to become trusted';

  @override
  String get settingNumberOfOrdersToBeTrustedRole => 'When an operator stops checking a customer\'s orders';

  @override
  String get settingNumberOfOrdersToBeTrustedHelp => 'A new customer\'s orders are checked by an operator before they reach the restaurant. Once a customer has this many delivered orders, they become \"trusted\" and their next orders go straight to the restaurant. Lower it to trust sooner; raise it for more checking.';

  @override
  String get settingOperatorSeesCustomerNamesName => 'Operators see customers\' names';

  @override
  String get settingOperatorSeesCustomerNamesRole => 'Whether operators read the customer\'s name on orders and alerts';

  @override
  String get settingOperatorSeesCustomerNamesHelp => 'Drivers and restaurants never see the customer\'s name. Operators see it while this is switched on, on the orders to check, the problem orders and their alerts. Switched off, operators see the phone number without a name.';

  @override
  String get settingRestaurantCustomerPhoneName => 'Customer\'s phone for restaurants & stores';

  @override
  String get settingRestaurantCustomerPhoneRole => 'When restaurants and stores read the customer\'s phone number on an order';

  @override
  String get settingRestaurantCustomerPhoneHelp => 'In progress only: a restaurant or a store reads the phone number of an order until it is delivered, refused or cancelled, then no longer. Always: afterwards too, in its archive. Never: not at all, for delivery, pickup and dine-in alike. Drivers and operators are not affected.';

  @override
  String get settingRestaurantCustomerPhoneInProgress => 'In progress only';

  @override
  String get settingRestaurantCustomerPhoneAlways => 'Always';

  @override
  String get settingRestaurantCustomerPhoneNever => 'Never';

  @override
  String get settingOtpValidityMinutesName => 'Code validity';

  @override
  String get settingOtpValidityMinutesRole => 'How long an emailed code works';

  @override
  String get settingOtpValidityMinutesHelp => 'Codes are emailed to reset a password, verify or change an email address and confirm an account deletion. A code works for this many minutes after it is sent, and the email says so. Shorter is safer; longer is kinder to slow mailboxes.';

  @override
  String get settingOtpResendWaitSecondsName => 'Wait before a new code';

  @override
  String get settingOtpResendWaitSecondsRole => 'Between two emailed codes';

  @override
  String get settingOtpResendWaitSecondsHelp => 'After a code is emailed, a new one can be asked for only after this many seconds; the apps show the countdown. It limits the emails sent to one address.';

  @override
  String get settingMaxSavedAddressesName => 'Saved addresses per customer';

  @override
  String get settingMaxSavedAddressesRole => 'How many addresses a customer keeps';

  @override
  String get settingMaxSavedAddressesHelp => 'The most delivery addresses one customer can keep in the app. One more is refused with a message.';

  @override
  String get settingMaxItemsPerOrderName => 'Dishes per order';

  @override
  String get settingMaxItemsPerOrderRole => 'Different dishes in one order';

  @override
  String get settingMaxItemsPerOrderHelp => 'An order with more different dishes than this is refused. It keeps one order to what a kitchen and a driver can handle at once. While the weight of an order is limited, this counts for pickup and dine-in only.';

  @override
  String get settingMaxItemsPerShopOrderName => 'Products per store order';

  @override
  String get settingMaxItemsPerShopOrderRole => 'Different products in one order from a store';

  @override
  String get settingMaxItemsPerShopOrderHelp => 'An order from a store with more different products than this is refused. Stores have their own limit because shopping has more lines than a meal. While the weight of an order is limited, this counts for pickup only.';

  @override
  String get settingMaxQuantityPerItemName => 'Portions per dish';

  @override
  String get settingMaxQuantityPerItemRole => 'Portions of one dish in one order';

  @override
  String get settingMaxQuantityPerItemHelp => 'The largest quantity of one dish a customer can order. A larger quantity is refused with a message. While the weight of an order is limited, this counts for pickup and dine-in only.';

  @override
  String get settingMaxQuantityPerShopItemName => 'Quantity per store product';

  @override
  String get settingMaxQuantityPerShopItemRole => 'Quantity of one product in one order from a store';

  @override
  String get settingMaxQuantityPerShopItemHelp => 'The largest quantity of one product a customer can order from a store. For a product sold by weight it counts portions: 50 × 500 g is 25 kg. A larger quantity is refused with a message. While the weight of an order is limited, this counts for pickup only.';

  @override
  String get settingAmountRoundingStepName => 'Rounding step';

  @override
  String get settingAmountRoundingStepRole => 'Rounding of delivery fees';

  @override
  String get settingAmountRoundingStepHelp => 'Delivery fees are rounded up to a multiple of this amount. With 5, a fee of 162 DZD becomes 165. Set 1 to stop rounding them. Coupon discounts are never rounded: only what the customer pays is rounded up to the next 5 DZD, whatever this setting says.';

  @override
  String get settingLoyaltyCouponValidityDaysName => 'Loyalty coupon validity';

  @override
  String get settingLoyaltyCouponValidityDaysRole => 'How long a loyalty coupon can be used';

  @override
  String get settingLoyaltyCouponValidityDaysHelp => 'A coupon obtained with loyalty points can be used for this many days. The customer app shows the number before the points are spent.';

  @override
  String get settingDefaultDeliveryTimeMinutesName => 'Default delivery time';

  @override
  String get settingDefaultDeliveryTimeMinutesRole => 'When the route is unknown';

  @override
  String get settingDefaultDeliveryTimeMinutesHelp => 'When the road route to a customer can\'t be computed (no position yet, or no routing service), this many minutes is shown and used as the delivery time.';

  @override
  String get settingRouteCacheMinutesName => 'Time a distance is kept';

  @override
  String get settingRouteCacheMinutesRole => 'How long a computed distance is reused';

  @override
  String get settingRouteCacheMinutesHelp => 'The road distance between a restaurant and a delivery spot is kept this many minutes instead of being asked again. The fee charged is then the fee shown, and fewer routing requests are made. Lower it only if roads change very often.';

  @override
  String get settingMaxRouteLookupsPerDayName => 'Most per day';

  @override
  String get settingMaxRouteLookupsPerDayRole => 'Most road distances Mapbox is asked in a day';

  @override
  String get settingMaxRouteLookupsPerDayHelp => 'Each restaurant shown at a new spot asks Mapbox for its road distance, which Mapbox bills past its free monthly allowance. Once this many are asked in a day, OpenRouteService (free) or a straight line answers until midnight, as when Mapbox is down; the fee shown is still the fee charged. 0 never asks Mapbox.';

  @override
  String get settingMaxRouteLookupsPerCustomerPerDayName => 'Most per customer per day';

  @override
  String get settingMaxRouteLookupsPerCustomerPerDayRole => 'Most road distances one customer can have Mapbox asked in a day';

  @override
  String get settingMaxRouteLookupsPerCustomerPerDayHelp => 'Counted per account, and per network address for visitors without an account (visitors sharing one address share it). Past it, that customer alone sees approximate distances until midnight; the others are not affected. 0 never asks Mapbox.';

  @override
  String get settingNoDriverAlertMinutesName => 'Time before each operator alert';

  @override
  String get settingNoDriverAlertMinutesRole => 'How long an order waits for a driver before the operators are alerted, then between reminders';

  @override
  String get settingNoDriverAlertMinutesHelp => 'An order, prepared or not, can wait with nobody to take it. Once it has waited this long, the operators get an urgent alert and find it among their problem orders, with the customer\'s and the restaurant\'s numbers, to offer it again or cancel it. When the customer has just added to the delivery fee, the drivers get their minutes first. When every driver has refused and the customer can add no more, the operators are alerted at once. While it still waits, they are reminded each time this many minutes pass. The server checks every 5 minutes, so an alert can come up to 5 minutes later. Offering it again counts the minutes from then.';

  @override
  String get settingMaxArrivalNoticesName => 'Arrival notices per order';

  @override
  String get settingMaxArrivalNoticesRole => 'How many times a driver at the door can notify the customer';

  @override
  String get settingMaxArrivalNoticesHelp => 'On an order on its way, the driver\'s \"I\'ve Arrived\" button counts its notices: 0/3, then 1/3, and so on. Each tap sends the customer a notification; the first one also marks the order arrived. Once this many are sent, the button is disabled and the driver can still call the customer. Raise it if customers often miss the first notices; lower it to spare them repeated alerts.';

  @override
  String get settingDriverBonusEnabledName => 'Driver bonuses';

  @override
  String get settingDriverBonusEnabledRole => 'Operators may add a bonus, paid by the platform, when they resend an order no driver takes';

  @override
  String get settingDriverBonusEnabledHelp => 'When every driver turns an order down, or none takes it in time, the operator who resends it may add a bonus for the driver, within the limits below. The customer pays the same and the restaurant\'s share does not change: the platform pays the bonus, out of the cash the driver would have held for it, or owes it to the driver. The driver sees it inside what they earn. A bonus is never lowered once given; a refused or cancelled order gives it back to the day\'s limits.';

  @override
  String get settingDriverBonusMaxPerOrderName => 'Most per order';

  @override
  String get settingDriverBonusMaxPerOrderRole => 'The highest bonus one order can get, all its resends together';

  @override
  String get settingDriverBonusMaxPerOrderHelp => 'The operator types the order\'s whole bonus, which can never go above this. 0 allows no bonus.';

  @override
  String get settingDriverBonusMaxPerOperatorPerDayName => 'Most per operator per day';

  @override
  String get settingDriverBonusMaxPerOperatorPerDayRole => 'What one operator can give in bonuses in a day';

  @override
  String get settingDriverBonusMaxPerOperatorPerDayHelp => 'Counted on the local day, from midnight. Only what the operator adds counts: raising a bonus from 40 to 70 counts 30. 0 allows no bonus.';

  @override
  String get settingDriverBonusMaxPerDayName => 'Most per day, all operators';

  @override
  String get settingDriverBonusMaxPerDayRole => 'What all operators together can give in bonuses in a day';

  @override
  String get settingDriverBonusMaxPerDayHelp => 'Counted on the local day, from midnight, for every operator together, so the platform\'s cost for a day stays known. 0 allows no bonus.';

  @override
  String get settingMapDefaultLatitudeName => 'Map centre: latitude';

  @override
  String get settingMapDefaultLatitudeRole => 'Where the apps\' map opens';

  @override
  String get settingMapDefaultLatitudeHelp => 'When someone opens the map to pick a place and no position is known yet, the map opens here. Set it, with the longitude, to the centre of your service area. A value between -90 and 90.';

  @override
  String get settingMapDefaultLongitudeName => 'Map centre: longitude';

  @override
  String get settingMapDefaultLongitudeRole => 'Where the apps\' map opens';

  @override
  String get settingMapDefaultLongitudeHelp => 'The longitude that goes with the map centre\'s latitude: the centre of your service area. A value between -180 and 180.';

  @override
  String get settingAppMapboxAccessTokenName => 'Map token (Mapbox)';

  @override
  String get settingAppMapboxAccessTokenRole => 'Draws the maps in the apps';

  @override
  String get settingAppMapboxAccessTokenHelp => 'The Mapbox public token (it starts with \"pk.\") the customer, driver, restaurant and manager apps draw their maps with. The apps read it from the server, so replacing it here needs no new app version. A secret token (\"sk.\") is refused: this one is handed to every app. The keys the server measures road distances with are not here: they are secrets, kept in the server\'s .env file.';

  @override
  String get settingLocalTimezoneName => 'Time zone';

  @override
  String get settingLocalTimezoneRole => 'Of the opening hours of restaurants and stores';

  @override
  String get settingLocalTimezoneHelp => 'Restaurants enter their opening hours as local times, for example 11:00 to 23:00. This is the time zone those hours are read in when the platform decides whether a restaurant is open. Use a standard name such as \"Africa/Algiers\"; anything else is refused.';

  @override
  String get settingBestSellerCountName => 'Best sellers per restaurant or store';

  @override
  String get settingBestSellerCountRole => 'How many dishes get the badge';

  @override
  String get settingBestSellerCountHelp => 'In the customer app, a restaurant\'s most ordered dishes carry a \"Best seller\" badge. This is how many of its dishes get it: those in the most delivered orders. Set 0 to show no badge.';

  @override
  String get settingBestSellerDaysName => 'Best seller period';

  @override
  String get settingBestSellerDaysRole => 'The days the badge looks back on';

  @override
  String get settingBestSellerDaysHelp => 'Only orders delivered within this many past days count for the badge, so it follows what customers order now. For example, 30 means the last month of delivered orders.';

  @override
  String get settingBestSellerMinOrdersName => 'Orders to be a best seller';

  @override
  String get settingBestSellerMinOrdersRole => 'The least a dish needs for the badge';

  @override
  String get settingBestSellerMinOrdersHelp => 'A dish gets the badge only if it was in at least this many delivered orders during that period. A new restaurant with few orders shows no badge until its dishes reach this number.';

  @override
  String get settingLoyaltyEnabledName => 'Customers earn points';

  @override
  String get settingLoyaltyEnabledRole => 'On each delivered order, to spend on coupons';

  @override
  String get settingLoyaltyEnabledHelp => 'When it is switched on, customers earn points on every delivered order and can spend them on discount coupons. When it is switched off, no point is earned and none can be spent; the balances already earned are kept. It pauses the loyalty programme without losing anything.';

  @override
  String get settingLoyaltyEarnRateName => 'Points earned per DZD';

  @override
  String get settingLoyaltyEarnRateRole => 'What an order earns';

  @override
  String get settingLoyaltyEarnRateHelp => 'The loyalty points a customer receives for each dinar paid for a delivered order (its total, delivery included, after discounts). For example, 0.1 means a 1000 DZD order earns 100 points. A higher rate makes the programme more rewarding; a lower one costs the platform less.';

  @override
  String get settingLoyaltyRedeemRateName => 'Value of a point';

  @override
  String get settingLoyaltyRedeemRateRole => 'When a customer spends it on a coupon';

  @override
  String get settingLoyaltyRedeemRateHelp => 'What one loyalty point is worth when a customer spends it on a coupon. For example, 0.5 means 200 points make a 100 DZD coupon. It sets the real cost of the programme: lower protects margins, higher attracts more customers to spend their points.';

  @override
  String get settingLoyaltyMinRedeemPointsName => 'Minimum points to spend';

  @override
  String get settingLoyaltyMinRedeemPointsRole => 'The least a customer spends at once';

  @override
  String get settingLoyaltyMinRedeemPointsHelp => 'A customer can\'t spend fewer points than this at once. A floor (for example 100 points) avoids tiny coupons and lets customers build up a real balance first.';

  @override
  String get settingLoyaltyTiersName => 'Redemption tiers';

  @override
  String get settingLoyaltyTiersRole => 'The point amounts a customer can spend';

  @override
  String get settingLoyaltyTiersHelp => 'The exact point amounts a customer can spend at once: whole numbers separated by commas, for example 100, 500, 1000, 2000. The customer app offers only these. Each should be at least the minimum points to spend.';

  @override
  String get settingMaxCouponsPerCategoryName => 'Coupons of one kind per order';

  @override
  String get settingMaxCouponsPerCategoryRole => 'Stacking coupons of the same kind';

  @override
  String get settingMaxCouponsPerCategoryHelp => 'The most coupons of the same kind (restaurant, delivery or global) one order can use. With 1, a customer can\'t put two restaurant coupons on one order. Loyalty coupons count as restaurant coupons. Raise it to let coupons of the same kind be combined.';

  @override
  String get settingMaxCouponCategoriesName => 'Kinds of coupon per order';

  @override
  String get settingMaxCouponCategoriesRole => 'Combining different kinds of coupon';

  @override
  String get settingMaxCouponCategoriesHelp => 'The most different kinds of coupon (restaurant, delivery, global) one order can use together. For example, 2 means an order can combine at most two kinds, such as a restaurant coupon and a delivery coupon. With 3, all three can be used together.';

  @override
  String confirmPaymentReceived(String amount, String payer) {
    return 'Did you receive $amount from $payer?';
  }

  @override
  String get paymentRecordedNotice => 'Payment recorded';

  @override
  String get refusedAt => 'Refused At';

  @override
  String get paymentWaitingForAnswer => 'A payment they sent from their app is waiting for your answer in the transaction history: it is not counted yet.';

  @override
  String get reasonLoyaltyCouponCredit => 'Loyalty Coupon Credit';

  @override
  String get reject => 'Reject';

  @override
  String paymentNote(String note) {
    return 'Note: $note';
  }

  @override
  String paymentAnswer(String note) {
    return 'Answer: $note';
  }

  @override
  String get paymentConfirmedNotice => 'Payment confirmed';

  @override
  String get paymentRefusedNotice => 'Payment refused';

  @override
  String get refusePaymentTitle => 'Refuse this payment?';

  @override
  String get refusePaymentReasonHint => 'Why? (e.g. not received)';

  @override
  String get confirmPaymentReceivedTitle => 'Payment received?';

  @override
  String get creditDetails => 'Credit Details';

  @override
  String get debtDetails => 'Debt Details';

  @override
  String get orderSettlements => 'Order Settlements';

  @override
  String get cashTransactions => 'Cash Transactions';

  @override
  String get noTransactionsInPeriod => 'No transactions in selected date range';

  @override
  String get receivedPayment => 'Received Payment';

  @override
  String get sentPayment => 'Sent Payment';

  @override
  String get totalOrderSettlements => 'Total Order Settlements';

  @override
  String get totalCashOutgoing => 'Total Cash Outgoing';

  @override
  String get totalCashIncoming => 'Total Cash Incoming';

  @override
  String get netBalance => 'Net Balance';

  @override
  String get paidTowardsOrders => 'Paid towards these orders';

  @override
  String get cashPaidInTheseDays => 'Cash paid in these days';

  @override
  String get cashReceivedInTheseDays => 'Cash received in these days';

  @override
  String get reasonOvercharge => 'Overcharge';

  @override
  String get reasonOrderSettlement => 'Order Settlement';

  @override
  String get reasonCouponCredit => 'Coupon Credit';

  @override
  String get reasonGlobalCouponCredit => 'Global Coupon Credit';

  @override
  String get reasonBirthdayCredit => 'Birthday Gift Credit';

  @override
  String get deliveryAreas => 'Delivery Zones';

  @override
  String get deliveryAreasHelp => 'Customers can order only at a door inside a zone that is on.';

  @override
  String get noDeliveryAreasYet => 'No delivery zone yet: no customer can order.';

  @override
  String get addDeliveryArea => 'Add a delivery zone';

  @override
  String get editDeliveryArea => 'Edit the delivery zone';

  @override
  String get deliveryAreaOn => 'On: customers can order there';

  @override
  String get deliveryAreaOff => 'Off: no customer can order there';

  @override
  String get deleteDeliveryArea => 'Delete the delivery zone';

  @override
  String deleteDeliveryAreaConfirmation(String name) {
    return 'Delete $name? Customers there will no longer be able to order.';
  }

  @override
  String get coordinatesInvalid => 'Latitude from -90 to 90, longitude from -180 to 180';

  @override
  String get radiusOutOfRange => 'The radius goes from 0.1 to 100 km';

  @override
  String get payFromPlatform => 'Pay from the platform';

  @override
  String platformPaymentTitle(String name) {
    return 'A payment from the platform to $name';
  }

  @override
  String get platformPaymentHelp => 'It counts at once, and they are told. Paying more than is owed makes the difference their debt to the platform.';

  @override
  String get platformPaymentRecorded => 'Payment from the platform recorded';

  @override
  String get paidByThePlatform => 'Paid by the platform';

  @override
  String get paidBeyondWhatWasOwed => 'Paid beyond what was owed';

  @override
  String get systemAccount => 'System';

  @override
  String ratingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get setOffLabel => 'Set-off';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get allKinds => 'All kinds';

  @override
  String get historyPaid => 'Paid';

  @override
  String get historyReceived => 'Received';

  @override
  String get setOffExplanation => 'What the platform owed them, deducted from what they owed it. No cash changed hands.';

  @override
  String paymentForDays(String from, String to) {
    return 'For $from – $to';
  }

  @override
  String get afterSetOff => 'After set-off';

  @override
  String get drawZonesOnMap => 'Draw on the map';

  @override
  String get newCircle => 'New circle';

  @override
  String get circleLarger => 'Larger circle';

  @override
  String get circleSmaller => 'Smaller circle';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get showAllZones => 'Show all zones';

  @override
  String get mapHintPick => 'Tap a zone\'s name to change it, or draw a new circle.';

  @override
  String get mapHintMove => 'Drag the circle to move it, or the dot on its edge to change its radius.';

  @override
  String get settingOn => 'On';

  @override
  String get settingOff => 'Off';

  @override
  String get ordersCompleted => 'Completed';

  @override
  String get restaurantCommissions => 'Restaurant and store commissions';

  @override
  String get restaurantCommissionsEntryHint => 'A rate agreed with a restaurant or a store, instead of the global one';

  @override
  String get restaurantCommissionsHelp => 'A restaurant or a store without a rate of its own pays the global one. 0 means no commission. A change applies to the orders placed after it.';

  @override
  String get searchRestaurantsByName => 'Restaurant or store name';

  @override
  String get noRestaurantsFound => 'No restaurants or stores found';

  @override
  String commissionGlobalRate(String rate) {
    return 'Global rate · $rate%';
  }

  @override
  String commissionOwnRate(String rate) {
    return 'Own rate · $rate%';
  }

  @override
  String useGlobalCommission(String rate) {
    return 'Use the global rate ($rate%)';
  }

  @override
  String get commissionPercentLabel => 'Commission (%)';

  @override
  String get commissionPercentInvalid => 'Enter a percentage from 0 to 100';

  @override
  String get driverCommissions => 'Driver commissions';

  @override
  String get driverCommissionsEntryHint => 'A rate agreed with a driver, instead of the global one';

  @override
  String get driverCommissionsHelp => 'A driver without a rate of their own pays the global one on each delivery fee. 0 means no commission. A change applies to the orders they take after it.';

  @override
  String get searchDriversByName => 'Search a driver by name';

  @override
  String get noDriversFound => 'No drivers found';

  @override
  String get orders => 'Orders';

  @override
  String get orderDetails => 'Order details';

  @override
  String orderNumber(String number) {
    return 'Order $number';
  }

  @override
  String get noOrdersForFilters => 'No orders for these filters';

  @override
  String get orderGroupAll => 'All statuses';

  @override
  String get orderGroupCurrent => 'Current';

  @override
  String get orderGroupFinished => 'Finished';

  @override
  String get orderGroupRejected => 'Rejected';

  @override
  String get orderGroupCancelled => 'Cancelled';

  @override
  String get orderStatusPendingVerification => 'Waiting for verification';

  @override
  String get orderStatusWaitingForRestaurant => 'Waiting for the restaurant';

  @override
  String get orderStatusWaitingForStore => 'Waiting for the store';

  @override
  String get orderStatusRefusedByOperator => 'Refused by the operator';

  @override
  String get orderStatusAcceptedByRestaurant => 'Accepted by the restaurant';

  @override
  String get orderStatusAcceptedByStore => 'Accepted by the store';

  @override
  String get orderStatusRefusedByRestaurant => 'Refused by the restaurant';

  @override
  String get orderStatusRefusedByStore => 'Refused by the store';

  @override
  String get orderStatusCancelledByRestaurant => 'Cancelled by the restaurant';

  @override
  String get orderStatusCancelledByStore => 'Cancelled by the store';

  @override
  String get orderStatusPreparing => 'Preparing';

  @override
  String get orderStatusReady => 'Ready for pickup';

  @override
  String get orderStatusDriverAssigned => 'Driver assigned';

  @override
  String get orderStatusPickedUp => 'Picked up by the driver';

  @override
  String get orderStatusOnItsWay => 'On its way to the customer';

  @override
  String get orderStatusDriverAtDoor => 'Driver at the door';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusHandedToCustomer => 'Handed to customer';

  @override
  String get orderStatusServed => 'Served';

  @override
  String get orderStatusCancelledByCustomer => 'Cancelled by the customer';

  @override
  String get orderStatusCancelledByOperator => 'Cancelled by the operator';

  @override
  String get orderStatusCancelledByManager => 'Cancelled by the manager';

  @override
  String get orderStatusRefunded => 'Refunded';

  @override
  String get orderTypeDelivery => 'Delivery';

  @override
  String get orderTypeTakeout => 'Takeout';

  @override
  String get storePickup => 'Pickup';

  @override
  String get orderTypeDineIn => 'Dine-in';

  @override
  String orderScheduledFor(String time) {
    return 'Scheduled: $time';
  }

  @override
  String orderPreviousDriver(String name) {
    return 'Previous driver: $name';
  }

  @override
  String get orderNoDriverYet => 'No driver yet';

  @override
  String orderConfirmedByOperator(String name) {
    return 'Confirmed by operator: $name';
  }

  @override
  String orderRefusedByOperator(String name) {
    return 'Refused by operator: $name';
  }

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentPaid => 'Paid';

  @override
  String get paymentNotPaidYet => 'Not paid yet';

  @override
  String get paymentFailed => 'Payment failed';

  @override
  String get orderTimeline => 'Timeline';

  @override
  String get orderDishes => 'Dishes';

  @override
  String get orderProducts => 'Products';

  @override
  String get itemNotAvailable => 'Not available';

  @override
  String get ifMissingRemoveIt => 'If a product is missing: remove it';

  @override
  String get ifMissingCancelOrder => 'If a product is missing: cancel the order';

  @override
  String get orderPrice => 'Price';

  @override
  String get orderPayment => 'Payment';

  @override
  String get orderAddress => 'Address';

  @override
  String get orderInstructions => 'Delivery instructions';

  @override
  String get orderBirthdayGift => 'Birthday gift';

  @override
  String get orderDishesTotal => 'Dishes total';

  @override
  String get orderProductsTotal => 'Products total';

  @override
  String get orderDishesDiscount => 'Discount on the dishes';

  @override
  String get orderProductsDiscount => 'Discount on the products';

  @override
  String get orderTotalAfterDishesDiscount => 'Total after the dishes discount';

  @override
  String get orderTotalAfterProductsDiscount => 'Total after the products discount';

  @override
  String get orderLoyaltyDiscount => 'Loyalty points discount';

  @override
  String get orderTotalAfterLoyaltyDiscount => 'Total after the loyalty points discount';

  @override
  String get orderDeliveryDiscount => 'Discount on the delivery';

  @override
  String get orderTotalAfterDeliveryDiscount => 'Total after the delivery discount';

  @override
  String get orderWholeOrderDiscount => 'Discount on the whole order';

  @override
  String get orderTotalAfterWholeOrderDiscount => 'Total after the whole-order discount';

  @override
  String get orderNetTotal => 'Net total';

  @override
  String get totalWhenOrdered => 'Total when ordered';

  @override
  String platformShareOfDishes(String percent) {
    return 'Platform\'s share of the dishes ($percent%)';
  }

  @override
  String platformShareOfDelivery(String percent) {
    return 'Platform\'s share of the delivery fee ($percent%)';
  }

  @override
  String get roundedUpTo5 => 'Rounded up to the next 5 DZD';

  @override
  String get orderSettlement => 'Settlement';

  @override
  String moneyRestaurantCommission(String percent) {
    return 'Restaurant commission ($percent%)';
  }

  @override
  String moneyStoreCommission(String percent) {
    return 'Store commission ($percent%)';
  }

  @override
  String moneyDriverCommission(String percent) {
    return 'Driver commission ($percent%)';
  }

  @override
  String get moneyCommissionCollected => 'Commission owed to the platform';

  @override
  String get moneyCommissionAbsorbed => 'Commission absorbed by the coupons';

  @override
  String get moneyPlatformCoupons => 'Platform\'s coupons';

  @override
  String get moneyDriverBonus => 'Driver\'s bonus';

  @override
  String get moneyCommissionAbsorbedByBonus => 'Commission absorbed by the driver\'s bonus';

  @override
  String get moneyCommissionAbsorbedByCouponsAndBonus => 'Commission absorbed by the coupons and the driver\'s bonus';

  @override
  String get moneyRoundingIncome => 'Customer payment rounding';

  @override
  String get moneyWaitsForDriver => 'The cash is shared out once a driver takes the order.';

  @override
  String get moneyOrderResult => 'Order result';

  @override
  String get moneyCollected => 'Cash collected from the customer';

  @override
  String get moneyDriverKeeps => 'Kept by the driver';

  @override
  String get moneyDriverToRestaurant => 'Paid by the driver to the restaurant';

  @override
  String get moneyDriverToStore => 'Paid by the driver to the store';

  @override
  String get moneyHeldForPlatform => 'Held for the platform';

  @override
  String get moneyRestaurantKeeps => 'Kept by the restaurant';

  @override
  String get moneyStoreKeeps => 'Kept by the store';

  @override
  String get moneyPayableToRestaurantBefore => 'Payable to the restaurant before the rounding';

  @override
  String get moneyPayableToStoreBefore => 'Payable to the store before the rounding';

  @override
  String get moneyPayableToRestaurant => 'Payable to the restaurant';

  @override
  String get moneyPayableToStore => 'Payable to the store';

  @override
  String get moneyPayableToDriverBefore => 'Payable to the driver before the rounding';

  @override
  String get moneyPayableToDriver => 'Payable to the driver';

  @override
  String get moneyRoundingApplied => 'Rounding taken off';

  @override
  String get moneyOwedByDriver => 'Owed by the driver';

  @override
  String get moneyRoundingHeld => 'Of which rounding held by the driver';

  @override
  String get moneyOwedByRestaurant => 'Owed by the restaurant';

  @override
  String get moneyOwedByStore => 'Owed by the store';

  @override
  String moneySettledAt(String time) {
    return 'Settled on $time';
  }

  @override
  String moneyReversedAt(String time) {
    return 'Settlement reversed on $time';
  }

  @override
  String get moneyNotSettled => 'Not settled yet';

  @override
  String get wholeDinarsOnly => 'Cash is paid in whole dinars.';

  @override
  String centimesKept(String amount) {
    return '$amount stay owed for a later payment: cash is paid in whole dinars.';
  }

  @override
  String get reasonOrderShare => 'Share the cash did not cover';

  @override
  String get financeReport => 'Finance report';

  @override
  String financeReportNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders settled under the rules in force since 16 December 2026, by the day they were delivered.',
      one: '1 order settled under the rules in force since 16 December 2026, by the day it was delivered.',
      zero: 'No order settled under the rules in force since 16 December 2026 on these days.',
    );
    return '$_temp0';
  }

  @override
  String get financeRoundingIncome => 'Rounding income';

  @override
  String get financeRoundingIncomeDesc => 'What customers paid above their order\'s amount, up to the next 5 DZD. Recorded once per order.';

  @override
  String get financeRoundingToDrivers => 'Rounding taken off what the platform owes drivers';

  @override
  String get financeRoundingToRestaurants => 'Rounding taken off what the platform owes restaurants and stores';

  @override
  String get financeRoundingHeld => 'Rounding held by drivers';

  @override
  String get financeRoundingHeldDesc => 'Rounding the drivers keep for the platform, until they pay what they owe it.';

  @override
  String get financeCommissionAccrued => 'Commission earned';

  @override
  String get financeCommissionAccruedDesc => 'The commission on the restaurants\' dishes, the stores\' products and the drivers\' delivery fees, at each order\'s own rates.';

  @override
  String get financeCommissionFromRestaurants => 'From restaurants and stores';

  @override
  String get financeCommissionFromDrivers => 'From drivers';

  @override
  String get financeCommissionCollectedDesc => 'The part of the commission drivers, restaurants and stores owe the platform, whether they have paid it yet or not.';

  @override
  String get financeCommissionAbsorbedDesc => 'The commission the coupons left no cash for. It is never owed to the platform.';

  @override
  String get financeDiscountsPlatform => 'Discounts paid by the platform';

  @override
  String get financeDiscountsRestaurants => 'Discounts paid by restaurants and stores';

  @override
  String get financeDiscountsDrivers => 'Discounts paid by drivers';

  @override
  String get financeDriverBonuses => 'Drivers\' bonuses';

  @override
  String get financeDriverBonusesDesc => 'What operators added to drivers\' shares when resending orders no driver took. The platform pays them.';

  @override
  String get financeCommissionAbsorbedWithBonuses => 'Commission absorbed by the coupons and drivers\' bonuses';

  @override
  String get financeCommissionAbsorbedWithBonusesDesc => 'The commission the coupons and the drivers\' bonuses left no cash for. It is never owed to the platform.';

  @override
  String get financePlatformResult => 'Platform\'s result';

  @override
  String get financePlatformResultDesc => 'The commission earned, less the platform\'s coupons and drivers\' bonuses, plus the rounding.';

  @override
  String dishOptionNo(String name) {
    return 'No $name';
  }

  @override
  String dishOptionExtra(String name) {
    return 'Extra $name';
  }

  @override
  String dishOptionWith(String name) {
    return 'With $name';
  }

  @override
  String dishOptionRegular(String name) {
    return 'Regular $name';
  }

  @override
  String get stepPlaced => 'Order placed';

  @override
  String get stepAutoConfirmed => 'Let through without verification (trusted customer)';

  @override
  String get stepOperatorConfirmed => 'Confirmed by the operator';

  @override
  String get stepReceivedByRestaurant => 'Received by the restaurant';

  @override
  String get stepReceivedByStore => 'Received by the store';

  @override
  String get stepPrepareAgain => 'Sent back to the restaurant to prepare again';

  @override
  String get stepStorePrepareAgain => 'Sent back to the store to prepare again';

  @override
  String get stepPreparing => 'Preparation started';

  @override
  String stepDriverAssigned(String name) {
    return 'Driver assigned: $name';
  }

  @override
  String get stepDriverDeclined => 'A driver declined it';

  @override
  String get stepDriverGaveBack => 'The driver gave it back';

  @override
  String get stepResentToPool => 'Offered to the drivers again';

  @override
  String get stepNoDriverAlert => 'No driver took it: the operators were alerted';

  @override
  String stepStatusChanged(String status) {
    return 'Status changed: $status';
  }

  @override
  String get maxOrderDzd => 'Max order (DZD)';

  @override
  String get maxOrderBelowMin => 'Must be at least the min order';

  @override
  String get maxDishesInOrder => 'Max dishes in the order';

  @override
  String get maxDishesHelp => '1: one dish only. The same dish twice counts as two.';

  @override
  String get whoCanUseIt => 'Who can use it';

  @override
  String get everyCustomer => 'Every customer';

  @override
  String get chooseCustomer => 'Choose a customer';

  @override
  String get changeCustomer => 'Change';

  @override
  String get firstOrderOnly => 'First order only';

  @override
  String get firstOrderOnlyHint => 'For a customer who has never ordered: a refused or cancelled order does not count';

  @override
  String get canBeCombined => 'Can be combined';

  @override
  String get canBeCombinedHint => 'Beside another coupon of its kind on one order, once Settings allow more than one per order';

  @override
  String get campaignOptional => 'Campaign (Optional)';

  @override
  String get noCampaign => 'No campaign';

  @override
  String get chooseCampaign => 'Choose a campaign';

  @override
  String get changeCampaign => 'Change';

  @override
  String get searchCustomers => 'Search by name or phone';

  @override
  String get noCustomersFound => 'No customers found';

  @override
  String upToDishes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count dishes',
      one: 'One dish only',
    );
    return '$_temp0';
  }

  @override
  String ordersUpTo(String amount) {
    return 'Orders up to $amount';
  }

  @override
  String forCustomer(String name) {
    return 'For $name';
  }

  @override
  String get results => 'Results';

  @override
  String get campaigns => 'Campaigns';

  @override
  String get newCampaign => 'New campaign';

  @override
  String get editCampaign => 'Edit campaign';

  @override
  String get campaignName => 'Campaign name';

  @override
  String get campaignNameRequired => 'Enter the campaign\'s name';

  @override
  String get searchCampaigns => 'Search a campaign by name';

  @override
  String get noCampaignsYet => 'No campaigns yet';

  @override
  String get noCampaignsYetHint => 'A campaign groups the codes you spread, to see what they brought';

  @override
  String get noCampaignsFound => 'No campaigns found';

  @override
  String campaignCodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes',
      one: '1 code',
      zero: 'No codes yet',
    );
    return '$_temp0';
  }

  @override
  String activeCodesCount(int count) {
    return 'Active: $count';
  }

  @override
  String get customersLabel => 'Customers';

  @override
  String get newCode => 'New code';

  @override
  String get whichKindOfCode => 'Which kind of code?';

  @override
  String get seeItsOrders => 'See its orders';

  @override
  String ordersWith(String label) {
    return 'Orders with $label';
  }

  @override
  String get campaignCodes => 'Codes';

  @override
  String get noCodesInCampaign => 'No codes yet: make one with \"New code\", many with \"Several codes\", or choose this campaign on a coupon';

  @override
  String get severalCodes => 'Several codes';

  @override
  String get oncePerCustomer => 'Once per customer';

  @override
  String get oncePerCustomerHint => 'Each customer can use one code of the campaign, one time';

  @override
  String get howManyCodes => 'How many codes';

  @override
  String fromOneTo(int max) {
    return 'From 1 to $max';
  }

  @override
  String get codesStart => 'Start of the codes (Optional)';

  @override
  String get codesStartHelp => '8 letters and digits follow, as in HANYA7K4RWX2F';

  @override
  String get typeCodesMyself => 'Type the codes myself';

  @override
  String get typeCodesMyselfHint => 'For example one per channel: FB10, INSTA10';

  @override
  String get oneCodePerLine => 'One code per line';

  @override
  String codesWrong(String codes) {
    return '3 to 50 letters or digits, nothing else: $codes';
  }

  @override
  String codesRepeated(String codes) {
    return 'Typed more than once: $codes';
  }

  @override
  String codesAtMost(int max) {
    return 'At most $max codes at a time';
  }

  @override
  String get usesOfEachCode => 'Uses of each code';

  @override
  String get emptyNoLimit => 'Empty: no limit';

  @override
  String usesOfEachCodeAre(String uses) {
    return 'Uses of each code: $uses';
  }

  @override
  String get noLimit => 'no limit';

  @override
  String createCodesQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count codes?',
      one: 'Create 1 code?',
    );
    return '$_temp0';
  }

  @override
  String codesMadeOn(String date) {
    return 'Made on $date';
  }

  @override
  String get copyAll => 'Copy all';

  @override
  String get fileForExcel => 'File for Excel';

  @override
  String get copyCode => 'Copy the code';

  @override
  String codeCopied(String code) {
    return '$code copied';
  }

  @override
  String codesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes copied',
      one: '1 code copied',
    );
    return '$_temp0';
  }

  @override
  String get fileNotShared => 'The file could not be shared';

  @override
  String resultsOf(String code) {
    return 'Results of $code';
  }

  @override
  String get notUsedYet => 'No order has used it yet';

  @override
  String get resultsPlaced => 'Placed';

  @override
  String get resultsFailed => 'Refused or cancelled';

  @override
  String get newCustomers => 'New customers';

  @override
  String get resultsSales => 'Sales of the completed orders';

  @override
  String get discountPaidByPlatform => 'Discount paid by the platform';

  @override
  String get discountPaidByRestaurants => 'Discount paid by restaurants and stores';

  @override
  String get platformShare => 'Platform\'s share';

  @override
  String get afterwards => 'Afterwards';

  @override
  String get cameBack => 'Came back';

  @override
  String get afterwardsInfo => 'Completed orders the same customers placed later, without these codes, up to today';

  @override
  String get sales => 'Sales';

  @override
  String get platformBalance => 'Platform\'s balance';

  @override
  String get platformBalanceInfo => 'Its share of these orders and of the later ones, less the discount it paid. A customer is new with no completed order before, on the same account.';

  @override
  String get costPerNewCustomer => 'Cost per new customer';

  @override
  String get byDay => 'By day';

  @override
  String get deliveryFeeSessions => 'Delivery fee by hour';

  @override
  String get deliveryFeeSessionsEntryHint => 'A different price per metre at the hours you choose';

  @override
  String get deliveryFeeSessionsHelp => 'At the hours of a slot switched on, each metre of road costs the slot\'s price; at other hours, the usual price per metre. A scheduled order pays the price of the hour it is delivered. Switch a slot off to keep it for later.';

  @override
  String get noFeeSlots => 'No slot: the usual price per metre';

  @override
  String get addFeeSlot => 'Add a slot';

  @override
  String newFeeSlotOn(String day) {
    return 'New slot · $day';
  }

  @override
  String feeSlotOn(String day) {
    return 'Slot · $day';
  }

  @override
  String get deleteFeeSlot => 'Delete the slot';

  @override
  String get feeSessionStartsAt => 'Starts at';

  @override
  String get feeSessionEndsAt => 'Ends at';

  @override
  String get feeSessionHoursHelp => 'An end before the start runs into the next day; the same hour for both covers the whole day.';

  @override
  String get feeSessionPrice => 'Price per metre';

  @override
  String feeSessionPriceText(String price, String currency) {
    return '$price $currency per metre';
  }

  @override
  String get feeSessionAllDay => 'All day';

  @override
  String feeSessionHoursNextDay(String start, String end) {
    return '$start – $end (next day)';
  }

  @override
  String get feeSessionChooseHours => 'Choose when it starts and when it ends';

  @override
  String get feeSessionPriceOutOfRange => 'The price per metre goes from 0 to 9999';

  @override
  String feeSlotOverlaps(String day, String hours) {
    return 'These hours overlap $day\'s slot $hours, which is switched on: change them, or switch that slot off first.';
  }

  @override
  String get deliveryFeeSessionsSaved => 'Delivery fee by hour saved';

  @override
  String get rainFee => 'Delivery fee in rain';

  @override
  String get rainFeeEntryHint => 'A fixed extra while rain is forecast';

  @override
  String get rainFeeOff => 'Rain prices are switched off: deliveries cost the usual fee. Switch them on in Platform settings, under Delivery Fee.';

  @override
  String get rainFeeNow => 'Now';

  @override
  String get rainFeeNowHelp => 'What a delivery in each zone pays for the rain at this hour';

  @override
  String get rainFeeNowHelpOff => 'What a delivery in each zone would pay for the rain at this hour, once rain prices are on';

  @override
  String get rainFeeNoZones => 'No delivery zone is switched on.';

  @override
  String rainZoneMm(String mm) {
    return '$mm mm of rain this hour';
  }

  @override
  String get rainZoneDry => 'No rain this hour';

  @override
  String get rainZoneUnknown => 'No forecast at the moment';

  @override
  String rainExtra(String amount, String currency) {
    return '+$amount $currency';
  }

  @override
  String get rainNoExtra => 'No extra';

  @override
  String get rainOverrideTitle => 'The forecast is overridden';

  @override
  String rainOverrideRain(String mm, String time) {
    return 'Rain from $mm mm in the hour, until $time';
  }

  @override
  String rainOverrideNoRain(String time) {
    return 'No rain, until $time';
  }

  @override
  String rainOverrideBy(String name) {
    return 'By $name';
  }

  @override
  String get rainOverrideStop => 'Stop';

  @override
  String get rainOverrideButton => 'Override the forecast';

  @override
  String get rainOverrideHelp => 'For when the forecast is wrong: what you choose applies in every zone until it ends, then the forecast decides again.';

  @override
  String get rainOverrideNone => 'No rain';

  @override
  String get rainOverrideFor => 'For';

  @override
  String rainHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get rainOverrideApply => 'Apply';

  @override
  String get rainLevels => 'Rain levels';

  @override
  String get rainLevelsHelp => 'The forecast\'s rain in the hour, at the centre of the customer\'s delivery zone, chooses the level: the highest one it reaches adds its amount to the delivery fee, rounded up like the rest of the fee. Below the first level nothing is added. A scheduled order pays the rain forecast for its hour.';

  @override
  String rainLevelTitle(String mm) {
    return 'From $mm mm of rain in the hour';
  }

  @override
  String get noRainLevels => 'No level: rain adds nothing';

  @override
  String get addRainLevel => 'Add a level';

  @override
  String get newRainLevel => 'New level';

  @override
  String get rainLevelEdit => 'Rain level';

  @override
  String get deleteRainLevel => 'Delete the level';

  @override
  String get rainLevelMm => 'From (mm in the hour)';

  @override
  String get rainLevelMmHelp => 'The forecast smooths showers out: more than 5 mm in an hour is rare in it.';

  @override
  String get rainLevelExtra => 'Extra on delivery fee';

  @override
  String get rainLevelMmOutOfRange => 'The rain goes from 0.1 to 100 mm';

  @override
  String get rainLevelExtraOutOfRange => 'The extra is a whole number from 0 to 9999';

  @override
  String get rainLevelTaken => 'Another level starts at this amount of rain';

  @override
  String get rainFeeSaved => 'Rain levels saved';

  @override
  String get rainOverrideStopped => 'The forecast decides again';

  @override
  String get rainDataCredit => 'Weather data: MET Norway';

  @override
  String get settingRainFeeEnabledName => 'Rain prices';

  @override
  String get settingRainFeeEnabledRole => 'While rain is forecast, a delivery costs a fixed extra';

  @override
  String get settingRainFeeEnabledHelp => 'The forecast of MET Norway, at the centre of the customer\'s delivery zone, gives each hour a rain level, whose extra is added to the delivery fee with the usual commission. Set the levels, and override the forecast when it is wrong, on the Delivery fee in rain page. Switched off, rain adds nothing, overridden or not.';

  @override
  String get rainLevelOutOfOrder => 'A heavier rain cannot cost less than a lighter one';

  @override
  String orderFeeHourPrice(String price) {
    return 'Hour price: $price';
  }

  @override
  String orderFeeRain(String extra) {
    return 'Rain: $extra';
  }

  @override
  String get catalog => 'Catalog';

  @override
  String get searchCatalog => 'Name or barcode';

  @override
  String get catalogEmpty => 'No verified product yet';

  @override
  String get catalogEmptyHint => 'Shops choose their products here, and each shop sets its own price. Tap + to add one.';

  @override
  String get noProductsFound => 'No product found';

  @override
  String get addProduct => 'Add a product';

  @override
  String get editProduct => 'Edit the product';

  @override
  String get productName => 'Product name';

  @override
  String get productNameRequired => 'Write the product\'s name';

  @override
  String get howItIsSold => 'How it is sold';

  @override
  String get soldByPiece => 'By the piece';

  @override
  String get soldByWeight => 'By weight';

  @override
  String get barcodeOptional => 'Barcode (optional)';

  @override
  String get barcodeHint => 'The digits under the bars';

  @override
  String get scanBarcode => 'Scan the barcode with the camera';

  @override
  String get scannerUnavailable => 'The scanner did not open. Check the internet connection and try again, or type the digits.';

  @override
  String barcodeIs(String barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get productSaved => 'Product saved';

  @override
  String get selectImage => 'Select Image';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get cropPhoto => 'Crop photo';

  @override
  String get photoNotPicked => 'The photo could not be used. Check that the app may use the camera and your photos, then try again.';

  @override
  String get kinds => 'Kinds of places';

  @override
  String get kindsHint => 'Customers see these pictures first on their home, in this order. A change shows the next time their app starts.';

  @override
  String get addKind => 'Add a kind';

  @override
  String get editKind => 'Edit the kind';

  @override
  String get kindSaved => 'Kind saved';

  @override
  String get newKindHint => 'Customers do not see a new kind until you switch it on in the list.';

  @override
  String get nameInArabic => 'Name in Arabic';

  @override
  String get nameInFrench => 'Name in French';

  @override
  String get nameInEnglish => 'Name in English';

  @override
  String get kindNameRequired => 'Write the name in the three languages';

  @override
  String get kindWorksLike => 'Its places work like';

  @override
  String get kindWorksLikeHint => 'A restaurant sells dishes, a store sells products. You cannot change this later.';

  @override
  String placesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
      zero: 'No place yet',
    );
    return '$_temp0';
  }

  @override
  String get kindOfPlace => 'Kind of place';

  @override
  String hiddenKind(String name) {
    return '$name (hidden)';
  }

  @override
  String get placeKindSaved => 'Kind of place changed';

  @override
  String get stepOpenedToAll => 'Offered to all the drivers';

  @override
  String stepFeeAdded(String price) {
    return '$price added to the delivery fee';
  }

  @override
  String orderFeeAdded(String price) {
    return 'Added by the customer: $price';
  }

  @override
  String get moneyRestaurantAdded => 'Added by the restaurant for the driver';

  @override
  String get moneyStoreAdded => 'Added by the store for the driver';

  @override
  String get settingWaitForDriverBeforePreparingName => 'Wait for a driver before preparing';

  @override
  String get settingWaitForDriverBeforePreparingRole => 'A delivery is prepared only once a driver has accepted it';

  @override
  String get settingWaitForDriverBeforePreparingHelp => 'The restaurant or the store accepts the order, then the drivers are asked, and nothing is prepared until one of them accepts. When nobody accepts, the customer can add to the delivery fee, wait, or cancel for free. Switched off, a delivery can be prepared at once, and the customer can add nothing. Pickup and dine-in have no driver and never wait.';

  @override
  String get settingNoDriverCustomerMinutesName => 'Time before the customer is told';

  @override
  String get settingNoDriverCustomerMinutesRole => 'How long the drivers are asked before the customer reads that nobody accepted';

  @override
  String get settingNoDriverCustomerMinutesHelp => 'After these minutes, or as soon as every driver has refused, the customer gets an alert and can add to the delivery fee, wait, or cancel for free. Each time the customer adds money, the drivers are asked again for the same time. When a restaurant asks its preferred drivers first, they get this time before all the others. The server checks every 5 minutes, so the alert can come up to 5 minutes later.';

  @override
  String get settingMaxDeliveryFeeAddedName => 'Most a customer can add';

  @override
  String get settingMaxDeliveryFeeAddedRole => 'To one order\'s delivery fee, all the customer\'s additions together';

  @override
  String get settingMaxDeliveryFeeAddedHelp => 'When no driver accepts, the customer can add 20, 50 or 100 DZD, or type an amount: a multiple of 5, at least 20. The drivers are then asked again at the new fee. The platform takes its percentage on it, as on the rest of the delivery fee, and the driver gets what is left. 0 allows no addition, and so does anything below 20.';

  @override
  String get settingScheduledDeliveryOpensMinutesName => 'Delivery opens before its hour';

  @override
  String get settingScheduledDeliveryOpensMinutesRole => 'How long before its hour the restaurant or the store and the drivers get a delivery ordered for later';

  @override
  String get settingScheduledDeliveryOpensMinutesHelp => 'With 15, a delivery for 20:00 opens at 19:45: it joins the new orders of its restaurant or store, and the drivers can accept it, so that it is prepared on time. It is never marked ready before its hour. With 0 it opens at its hour, as it does while deliveries do not wait for a driver.';

  @override
  String get settingNoDriverCancelMinutesName => 'Time before the order is cancelled';

  @override
  String get settingNoDriverCancelMinutesRole => 'How long an order waits for a driver before it is cancelled by itself';

  @override
  String get settingNoDriverCancelMinutesHelp => 'An order no driver has accepted for this long, and so not prepared, is cancelled by itself: otherwise a driver could accept it the next morning, and it would be prepared for nobody. The customer and the restaurant or the store are told why. An order already prepared is never cancelled by itself. The minutes start again when an operator offers it again, or when a driver gives it back. 0 never cancels.';

  @override
  String get settingStuckOrderReminderMinutesName => 'Time between reminders';

  @override
  String get settingStuckOrderReminderMinutesRole => 'How often whoever has a late order is reminded of it';

  @override
  String get settingStuckOrderReminderMinutesHelp => 'When a restaurant, a store or a driver takes too long (no answer, not started, not marked ready, not delivered), they are reminded after this many minutes, then each time the same minutes pass. Operators are reminded the same way of an order waiting to be verified. The server checks every five minutes, so a reminder can come up to five minutes later.';

  @override
  String get settingStuckOrderMaxRemindersName => 'Number of reminders';

  @override
  String get settingStuckOrderMaxRemindersRole => 'How many reminders before the operators are alerted';

  @override
  String get settingStuckOrderMaxRemindersHelp => 'After this many reminders with nothing done, the operators are alerted and the order shows among their problem orders. 0 goes to the operators without reminding first.';

  @override
  String get settingStuckOrderOperatorMinutesName => 'Time between operator alerts';

  @override
  String get settingStuckOrderOperatorMinutesRole => 'How long before the operators are alerted, and alerted again';

  @override
  String get settingStuckOrderOperatorMinutesHelp => 'Once the reminders are over, the operators are alerted after this many minutes, then each time they pass, so they can call or cancel the order.';

  @override
  String get settingStuckOrderMaxOperatorAlertsName => 'Number of operator alerts';

  @override
  String get settingStuckOrderMaxOperatorAlertsRole => 'How many times the operators are alerted of a late order';

  @override
  String get settingStuckOrderMaxOperatorAlertsHelp => 'After the last alert, an order nobody verified or answered is cancelled by itself. Once a restaurant or store has accepted an order, it never is: it stays among the problem orders until someone ends it. With 0, no alert is sent and the operators do not see the late order.';

  @override
  String get settingStuckOrderCancelMinutesName => 'Time before cancelling';

  @override
  String get settingStuckOrderCancelMinutesRole => 'How long after the last alert an unanswered order is cancelled';

  @override
  String get settingStuckOrderCancelMinutesHelp => 'Only an order nobody verified or answered is cancelled by itself. The customer is told why, and the restaurant or store is told if the order had reached it. Once accepted, an order is never cancelled by itself: an operator decides. 0 never cancels.';

  @override
  String get settingRestaurantAddsForDriverName => 'Restaurants and stores add for the driver';

  @override
  String get settingRestaurantAddsForDriverRole => 'A restaurant or a store can pay the driver a part of the delivery';

  @override
  String get settingRestaurantAddsForDriverHelp => 'In its profile, each one writes how much it adds for the driver, by the price of the order, and it can change the amount of an order as it accepts it. The customer pays the same: the driver hands the restaurant or the store that much less. The platform takes its percentage of the delivery on it too. Switched off, nothing is added to the new orders, and the amounts written are kept for the day you switch it on again.';

  @override
  String get settingMaxRestaurantAddsForDriverName => 'Most a restaurant or a store can add';

  @override
  String get settingMaxRestaurantAddsForDriverRole => 'The highest amount for one order';

  @override
  String get settingMaxRestaurantAddsForDriverHelp => 'It limits the amounts written in the profile and the one typed as an order is accepted. Whatever it is, a restaurant or a store never adds more than the price of what was ordered. 0 allows nothing.';

  @override
  String get settingMaxNoDriverRemindersName => 'Most reminders to the operators';

  @override
  String get settingMaxNoDriverRemindersRole => 'How many times the operators are reminded of one order no driver takes';

  @override
  String get settingMaxNoDriverRemindersHelp => 'After the first alert, the operators are reminded of an order that still waits, at most this many times. Offering it to the drivers again starts the count over. 0 sets no limit.';

  @override
  String get placesTitle => 'Restaurants & Stores';

  @override
  String get placesHint => 'Switch a place off to hide it from customers: they can\'t find it or order from it. Orders already placed carry on, and its own app keeps working.';

  @override
  String get placeShown => 'Shown to customers';

  @override
  String get placeHidden => 'Hidden from customers';

  @override
  String hidePlaceQuestion(String name) {
    return 'Hide $name from customers?';
  }

  @override
  String showPlaceQuestion(String name) {
    return 'Show $name to customers again?';
  }

  @override
  String get hidePlaceExplained => 'Customers won\'t find it or be able to order from it. Orders already placed carry on, and its own app keeps working.';

  @override
  String get showPlaceExplained => 'Customers will find it and can order from it again.';

  @override
  String get tellPlaceOwner => 'Tell the owner';

  @override
  String get tellPlaceOwnerHint => 'They get a notification on their phone.';

  @override
  String get placeOwnerMessage => 'Message to the owner (optional)';

  @override
  String get hidePlace => 'Hide';

  @override
  String get showPlace => 'Show';

  @override
  String get appsStatus => 'Apps status';

  @override
  String get appsStatusHelp => 'Online: the app works as usual. Offline: it shows only a message, while you make changes. Preview: everything can be seen, nothing can be changed or ordered.';

  @override
  String get allApps => 'All apps';

  @override
  String get appStatusOnline => 'Online';

  @override
  String get appStatusOffline => 'Offline';

  @override
  String get appStatusPreview => 'Preview';

  @override
  String get offlineNote => 'Message on the Offline screen';

  @override
  String get offlineNoteHelp => 'Optional: why, and when the apps come back.';

  @override
  String ordersInProgressWarning(int count) {
    return 'Orders in progress: $count. They will not move while an app is not Online.';
  }

  @override
  String get appsStatusConfirmTitle => 'Stop the orders in progress?';

  @override
  String get appsStatusSaved => 'Apps status saved';

  @override
  String get storeCategories => 'Categories';

  @override
  String get storeCategoriesHint => 'Stores put their products in these categories. Customers see them in this order.';

  @override
  String get addCategory => 'Add a category';

  @override
  String get editCategory => 'Edit the category';

  @override
  String get categorySaved => 'Category saved';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get deleteCategory => 'Delete the category';

  @override
  String deleteCategoryQuestion(String name) {
    return 'Delete the category “$name”?';
  }

  @override
  String productsInCatalog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products in the catalog',
      one: '1 product in the catalog',
      zero: 'No product in the catalog',
    );
    return '$_temp0';
  }

  @override
  String get whichStores => 'Which kinds of stores use it';

  @override
  String get whichStoresHint => 'A store chooses a kind to see its categories, and can use every one. Tick none for one that all stores use.';

  @override
  String get allStores => 'All stores';

  @override
  String get allCategories => 'All categories';

  @override
  String get kindOfStore => 'Kind of store';

  @override
  String get withoutCategory => 'Without a category';

  @override
  String get storeCategory => 'Category';

  @override
  String get storeCategoryRequired => 'Choose a category';

  @override
  String get placeMenu => 'Menu';

  @override
  String get menuOrderHint => 'Customers see them in this order: drag one by its handle.';

  @override
  String get menuEmpty => 'No category yet. Tap + to add the first one.';

  @override
  String categoryDishes(int count, int available) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dishes, $available available',
      one: '1 dish, $available available',
      zero: 'No dish yet',
    );
    return '$_temp0';
  }

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryNameRequired => 'Write the category\'s name';

  @override
  String get categoryShown => 'Shown to customers';

  @override
  String get categoryEmpty => 'No dish yet. Tap + to add the first one.';

  @override
  String get addDish => 'Add a dish';

  @override
  String get editDish => 'Edit the dish';

  @override
  String get deleteDish => 'Delete the dish';

  @override
  String get dishSaved => 'Dish saved';

  @override
  String get dishDeleted => 'Dish deleted';

  @override
  String deleteItemQuestion(String name) {
    return 'Delete “$name”? Customers will no longer see it. Past orders keep it.';
  }

  @override
  String get dishName => 'Dish name';

  @override
  String get dishNameRequired => 'Write the dish\'s name';

  @override
  String get wholePriceRequired => 'Write a whole price, from 1 to 99999';

  @override
  String get preparationMinutes => 'Preparation time (minutes)';

  @override
  String get preparationMinutesRequired => 'Write the minutes, from 1 to 300';

  @override
  String get searchWords => 'Search words';

  @override
  String get searchWordsHint => 'Other ways customers write it: “pitza” for pizza';

  @override
  String get addSearchWord => 'Add the word';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get addIngredient => 'Add the ingredient';

  @override
  String get itemAvailable => 'Available';

  @override
  String get saveAndAddAnother => 'Save and add another';

  @override
  String get menuOptions => 'Options';

  @override
  String get chooseDishOptions => 'Choose this dish\'s options';

  @override
  String get dishOptionsCaption => 'How the dish comes with each option';

  @override
  String get selectAll => 'Select all';

  @override
  String get noOptionsYet => 'No options yet: add them from the menu page, with the options icon at the top';

  @override
  String get optionNo => 'No';

  @override
  String get optionNormal => 'Normal';

  @override
  String get optionExtra => 'Extra';

  @override
  String get optionsEmpty => 'No options yet. Add the ones the dishes can take, like Onions or Olives, then tick them on each dish.';

  @override
  String optionUsedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'On $count dishes',
      one: 'On 1 dish',
      zero: 'On no dish yet',
    );
    return '$_temp0';
  }

  @override
  String get deleteOption => 'Delete the option';

  @override
  String deleteOptionQuestion(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $name? It leaves the $count dishes that have it.',
      one: 'Delete $name? It leaves the dish that has it.',
      zero: 'Delete $name?',
    );
    return '$_temp0';
  }

  @override
  String get renameOption => 'Rename the option';

  @override
  String get optionName => 'Option name';

  @override
  String get addOption => 'Add the option';

  @override
  String get ownerMessage => 'Message to the owner';

  @override
  String get ownerMessageRequired => 'Write the message';

  @override
  String get sendMessage => 'Send';

  @override
  String get ownerTold => 'Message sent to the owner';

  @override
  String get otherProducts => 'Other products';

  @override
  String get weightSold => 'Weight sold';

  @override
  String get otherWeight => 'Other';

  @override
  String get itemWeight => 'Weight';

  @override
  String get weightSoldHint => 'A customer can take it several times: 3 × 500 g is 1.5 kg.';

  @override
  String get fromTheCatalog => 'From the catalog';

  @override
  String get chosenFromCatalog => 'Chosen from the catalog';

  @override
  String get barcodeUnknown => 'Not in the catalog. Write its name: the barcode is kept with the product.';

  @override
  String get clearName => 'Clear the name';

  @override
  String get categoriesNotRead => 'The categories could not be loaded';

  @override
  String get deleteProduct => 'Delete the product';

  @override
  String get productDeleted => 'Product deleted';

  @override
  String gramsAmount(int grams) {
    return '$grams g';
  }

  @override
  String kilogramsAmount(double kilograms) {
    final intl.NumberFormat kilogramsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String kilogramsString = kilogramsNumberFormat.format(kilograms);

    return '$kilogramsString kg';
  }

  @override
  String pricePerKg(int price, String currency) {
    return '$price $currency per kg';
  }

  @override
  String get priceOfOnePiece => 'Price of one piece';

  @override
  String priceOfWeight(String weight) {
    return 'Price of $weight';
  }

  @override
  String get noProductsYet => 'No product yet. Tap + to add the first one.';

  @override
  String get searchProducts => 'Search for a product';

  @override
  String get categoryHidden => 'Hidden from customers';

  @override
  String get itemUnavailable => 'Unavailable';

  @override
  String get settingMissingItemAnswerMinutesName => 'Time to answer';

  @override
  String get settingMissingItemAnswerMinutesRole => 'How long a customer has to answer when the restaurant does not have a dish';

  @override
  String get settingMissingItemAnswerMinutesHelp => 'When a restaurant does not have a dish, its customer is asked: continue without the unavailable items, choose items again or cancel. With no answer after this many minutes, the order is cancelled and both are told. A customer who chooses items again gets these minutes again, at most twice in all. The server checks every five minutes, so a cancellation can come up to five minutes later. A store does not ask: its customer chose at checkout.';

  @override
  String paidToDeletedPlace(String place) {
    return 'Paid to $place, whose account is deleted';
  }

  @override
  String confirmPaymentToDeletedPlace(String place, String amount, String payer) {
    return '$place deleted its account. Did it receive $amount from $payer?';
  }

  @override
  String paymentsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments to confirm',
      one: '1 payment to confirm',
    );
    return '$_temp0';
  }

  @override
  String get alertCategoryPayments => 'Payments and messages';

  @override
  String get alertCategoryPaymentsDescription => 'Payments to confirm and people\'s messages';

  @override
  String get searchSettings => 'Search a setting';

  @override
  String get settingsTopicCommissions => 'Commissions';

  @override
  String get settingsTopicDistances => 'Distances & maps';

  @override
  String get settingsTopicOffers => 'Offers & loyalty';

  @override
  String get settingsTopicContact => 'Contact & links';

  @override
  String get settingsTopicGeneral => 'General';

  @override
  String get settingsSectionForEveryone => 'For everyone';

  @override
  String get settingsSectionAgreed => 'Agreed rates';

  @override
  String get settingsSectionPrice => 'Price';

  @override
  String get settingsSectionByHour => 'By hour';

  @override
  String get settingsSectionRain => 'In the rain';

  @override
  String get settingsSectionDeliveries => 'Deliveries';

  @override
  String get settingsSectionFindingDriver => 'Finding a driver';

  @override
  String get settingsSectionExtraForDriver => 'Extra money';

  @override
  String get settingsSectionBonus => 'Platform bonus';

  @override
  String get settingsSectionNewCustomers => 'New customers';

  @override
  String get settingsSectionCustomerDetails => 'Customer\'s details';

  @override
  String get settingsSectionOrderSize => 'Order size';

  @override
  String get settingsSectionScheduled => 'Orders for later';

  @override
  String get settingsSectionMissingDish => 'Missing dish';

  @override
  String get settingsSectionLate => 'Late orders';

  @override
  String get settingsSectionHowFar => 'How far';

  @override
  String get settingsSectionNoRoute => 'Estimated time';

  @override
  String get settingsSectionMap => 'Map';

  @override
  String get settingsSectionRoads => 'Road distances (Mapbox)';

  @override
  String get settingsSectionLoyalty => 'Loyalty points';

  @override
  String get settingsSectionBirthday => 'Birthday gift';

  @override
  String get settingsSectionCoupons => 'Coupons on one order';

  @override
  String get settingsSectionBestSellers => 'Best sellers';

  @override
  String get settingsSectionContactDetails => 'Contact details';

  @override
  String get settingsSectionLegal => 'Legal pages';

  @override
  String get settingsSectionDownload => 'Customer app download';

  @override
  String get settingsSectionCodes => 'Codes by e-mail';

  @override
  String get settingsSectionCustomerAccounts => 'Customer accounts';

  @override
  String get settingsSectionCountry => 'Country';

  @override
  String get settingsSectionOther => 'Other';

  @override
  String get settingNone => 'None';

  @override
  String get settingNever => 'Never';

  @override
  String get settingNoLimit => 'No limit';

  @override
  String get kmPerHourAbbr => 'km/h';

  @override
  String get secondsAbbr => 's';

  @override
  String daysUnit(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get enterNumber => 'Enter a number';

  @override
  String get enterPointAmounts => 'Enter whole numbers separated by commas, for example 100, 200, 500';

  @override
  String get settingGooglePlayUrlName => 'Google Play link';

  @override
  String get settingGooglePlayUrlRole => 'The customer app on Google Play';

  @override
  String get settingGooglePlayUrlHelp => 'The page of the customer app on Google Play. Once it is set, the website\'s home page shows a Google Play button. Leave it empty until the app is published, so no one is sent to a page that does not exist.';

  @override
  String get settingCustomerApkPathName => 'Customer app file (APK)';

  @override
  String get settingCustomerApkPathRole => 'What the website\'s download button and the app\'s update button download';

  @override
  String get settingCustomerApkPathHelp => 'Where the customer app\'s file is on the server, for example downloads/Hanya.apk: only a file of the downloads folder is accepted, and visitors save it under that name. The website shows its download button once the file is there.';

  @override
  String get homeDailyWork => 'Daily work';

  @override
  String get homeOffers => 'Offers';

  @override
  String get homePlaces => 'Places & products';

  @override
  String get homePlatform => 'Platform';

  @override
  String get homeMyApp => 'My app';

  @override
  String get itemWeightOptional => 'Total packed weight (optional)';

  @override
  String get itemTotalWeight => 'Total weight with packaging';

  @override
  String itemWeightInvalid(int kilograms) {
    return 'Write a weight from 1 g to $kilograms kg';
  }

  @override
  String get kilogramsAbbr => 'kg';

  @override
  String get gramsAbbr => 'g';

  @override
  String get settingsSectionWeight => 'Weight of an order';

  @override
  String get settingWeightLimitEnabledName => 'Limit what a driver carries';

  @override
  String get settingWeightLimitEnabledRole => 'A delivery goes only to the drivers who can carry its weight';

  @override
  String get settingWeightLimitEnabledHelp => 'Each dish and product has a weight, and each driver the most they can carry in one order. Only the drivers who can carry an order are notified of it, see it and can accept it. One too heavy for every driver available is not placed, and the customer is told why. A new or edited dish or product then needs its weight: a Restaurant or Store app not updated yet cannot add one. The limits on the number of dishes and products count for pickup and dine-in only. Switched off, every driver is offered every order.';

  @override
  String get settingDefaultDriverMaxWeightKgName => 'The most a driver carries';

  @override
  String get settingDefaultDriverMaxWeightKgRole => 'In one order, for a driver without a limit of their own';

  @override
  String get settingDefaultDriverMaxWeightKgHelp => 'The heaviest order offered to a driver you gave no limit of their own, in kilograms. Those who drive a car can have more: write it for each of them in the drivers\' weight limits. Each order counts alone: a driver with three orders may carry three times as much.';

  @override
  String get settingDefaultItemWeightGramsName => 'Weight of an item without one';

  @override
  String get settingDefaultItemWeightGramsRole => 'What a dish or a product counts for until its weight is written';

  @override
  String get settingDefaultItemWeightGramsHelp => 'The dishes and products added before the weights have none. Each counts for this many grams until its restaurant, its store or you write its own. A product sold by weight always counts for the weight it is sold in.';

  @override
  String get driverWeightLimits => 'Drivers\' weight limits';

  @override
  String get driverWeightLimitsEntryHint => 'What each one can carry: on a scooter, in a car…';

  @override
  String get driverWeightLimitsHelp => 'An order heavier than a driver\'s limit is not offered to them. A driver without a limit of their own has the general one. The limits count while \"Limit what a driver carries\" is on.';

  @override
  String weightLimitGeneral(String kg) {
    return 'General limit · $kg kg';
  }

  @override
  String weightLimitOwn(String kg) {
    return 'Own limit · $kg kg';
  }

  @override
  String useGeneralWeightLimit(String kg) {
    return 'Use the general limit ($kg kg)';
  }

  @override
  String get weightLimitLabel => 'Most in one order (kg)';

  @override
  String get weightLimitInvalid => 'Enter whole kilograms, from 1 to 1000';

  @override
  String get ingredientsEmpty => 'No ingredients yet. Add the ones the dishes are made with, like Tomato or Chicken, then tick them on each dish.';

  @override
  String get ingredientName => 'Ingredient name';

  @override
  String get renameIngredient => 'Rename the ingredient';

  @override
  String get deleteIngredient => 'Delete the ingredient';

  @override
  String deleteIngredientQuestion(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $name? It leaves the $count dishes that have it.',
      one: 'Delete $name? It leaves the dish that has it.',
      zero: 'Delete $name?',
    );
    return '$_temp0';
  }

  @override
  String ingredientOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unavailable: these dishes cannot be ordered',
      one: 'Unavailable: this dish cannot be ordered',
    );
    return '$_temp0';
  }

  @override
  String get chooseDishIngredients => 'Choose this dish\'s ingredients';

  @override
  String get noIngredientsYet => 'No ingredients yet: add them from the menu page, with the ingredients icon at the top';

  @override
  String dishMissing(String names) {
    return 'Unavailable, missing: $names';
  }

  @override
  String get messages => 'Messages';

  @override
  String unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String get messagesEmpty => 'No messages yet';

  @override
  String get writeMessage => 'Write a message';

  @override
  String get messageNewsOnly => 'Service news only, no offers';

  @override
  String get newMessage => 'New message';

  @override
  String get messageTo => 'Send to';

  @override
  String get onePerson => 'One person';

  @override
  String get choosePerson => 'Choose a person';

  @override
  String get noPersonFound => 'No one found';

  @override
  String get allCustomers => 'All customers';

  @override
  String get allDrivers => 'All drivers';

  @override
  String get allRestaurants => 'All restaurants';

  @override
  String get allOperators => 'All operators';

  @override
  String get sendMessageQuestion => 'Send this message?';

  @override
  String get messageCannotBeTakenBack => 'It cannot be taken back.';

  @override
  String get messageSent => 'Message sent';

  @override
  String get leaveUnsentQuestion => 'Leave without sending this message?';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get stores => 'Stores';

  @override
  String get operators => 'Operators';

  @override
  String get productVerified => 'Verified';

  @override
  String get productNotVerified => 'Not verified';

  @override
  String get productToFinish => 'To finish';

  @override
  String get productRemoved => 'Removed';

  @override
  String get withoutPhoto => 'No photo';

  @override
  String get withoutBrand => 'No brand';

  @override
  String get withoutSize => 'No size';

  @override
  String get withoutName => 'Without a name';

  @override
  String get productNameHint => 'As printed on the package';

  @override
  String get brandOptional => 'Brand (optional)';

  @override
  String get sizeOptional => 'Size (optional)';

  @override
  String get nameInArabicOptional => 'Name in Arabic (optional)';

  @override
  String customersWillRead(String label) {
    return 'Customers will read: $label';
  }

  @override
  String valueBefore(String value) {
    return 'Before: $value';
  }

  @override
  String get barcodeNotRight => 'This barcode is not right: check its digits';

  @override
  String get barcodeOfOneShop => 'A shop prints this code for itself: leave the barcode empty';

  @override
  String get whyTakeItOff => 'Why take it off the catalog?';

  @override
  String get removalWrong => 'Wrong record';

  @override
  String get removalNotSold => 'No longer sold';

  @override
  String get removalDuplicate => 'Listed twice';

  @override
  String get removalRequired => 'Choose a reason';

  @override
  String productSource(String source) {
    return 'Source: $source';
  }

  @override
  String get stockList => 'Stock list';

  @override
  String get typedByHand => 'Typed by hand';

  @override
  String verifiedOn(String day) {
    return 'Verified on $day';
  }

  @override
  String get scan => 'Scan';

  @override
  String get torch => 'Torch';

  @override
  String get typeDigits => 'Type the digits';

  @override
  String get pointAtBarcode => 'Point the camera at a barcode';

  @override
  String get tapToScanAgain => 'Tap to scan again';

  @override
  String get cameraRefused => 'The camera is not allowed. You can type the digits.';

  @override
  String get allowCamera => 'Allow the camera';

  @override
  String get cameraUnavailable => 'The camera cannot be used now. You can type the digits.';

  @override
  String productsChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products checked',
      one: '1 product checked',
      zero: 'Nothing checked yet',
    );
    return '$_temp0';
  }

  @override
  String get startVisit => 'Start a visit';

  @override
  String get notInCatalog => 'Not in the catalog';

  @override
  String get shopOwnCode => 'A shop prints this code for itself: the catalog does not keep it.';

  @override
  String get alreadyChecked => 'Already checked';

  @override
  String get itIsRight => 'It is right';

  @override
  String get correctProduct => 'Correct';

  @override
  String get finishLater => 'Finish later';

  @override
  String get skipProduct => 'Skip';

  @override
  String get addToCatalog => 'Add';

  @override
  String get addWithoutBarcode => 'Add without a barcode';

  @override
  String get notKeptOnPhone => 'The phone could not keep it. Free some space, then try again.';

  @override
  String get downloadCatalogFirst => 'Download the catalog once, with internet. After that, scanning works without it.';

  @override
  String get download => 'Download';

  @override
  String productsReceived(int count) {
    return 'Products received: $count';
  }

  @override
  String get sameProductQuestion => 'Is it the same product?';

  @override
  String twinInCatalog(String product) {
    return '“$product” is already in the catalog.';
  }

  @override
  String twinBarcodeReplaced(String barcode) {
    return 'If it is the same, the new barcode replaces $barcode.';
  }

  @override
  String get sameProduct => 'The same';

  @override
  String get anotherProduct => 'Another one';

  @override
  String get toSend => 'To send';

  @override
  String checksToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checks to send',
      one: '1 check to send',
      zero: 'Everything is sent',
    );
    return '$_temp0';
  }

  @override
  String get refusedByServer => 'Refused by the server';

  @override
  String checksInReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checks wait for a decision',
      one: '1 check waits for a decision',
    );
    return '$_temp0';
  }

  @override
  String catalogUpdatedOn(String when) {
    return 'Catalog updated: $when';
  }

  @override
  String get sendNow => 'Send now';

  @override
  String signInToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sign in again to send $count checks.',
      one: 'Sign in again to send 1 check.',
      zero: 'Sign in again to update the catalog.',
    );
    return '$_temp0';
  }

  @override
  String get serverNotNow => 'The server cannot answer now. It will be tried again by itself.';

  @override
  String get visit => 'Visit';

  @override
  String get visitPlace => 'Shop\'s name';

  @override
  String get visitPlaceRequired => 'Write the shop\'s name';

  @override
  String get cityOptional => 'City (optional)';

  @override
  String get addressOptional => 'Address (optional)';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get finishVisit => 'Finish the visit';

  @override
  String get visitScanned => 'Scanned';

  @override
  String get resultConfirmed => 'Right';

  @override
  String get resultCorrected => 'Corrected';

  @override
  String get resultAdded => 'Added';

  @override
  String get photosTaken => 'Photos taken';

  @override
  String get deleteCheckQuestion => 'Delete this check? What you wrote in it is lost.';

  @override
  String get scanWithoutInternet => 'Scan without internet';

  @override
  String checksStayOnPhone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checks are not sent yet. They stay on this phone and go once you sign in again.',
      one: '1 check is not sent yet. It stays on this phone and goes once you sign in again.',
    );
    return '$_temp0';
  }

  @override
  String get toReview => 'To review';

  @override
  String get nothingToReview => 'Nothing waits for a decision';

  @override
  String get checks => 'Checks';

  @override
  String get allChecks => 'All the checks';

  @override
  String get noChecks => 'No check yet';

  @override
  String get oneCheck => 'Check';

  @override
  String get productHistory => 'History';

  @override
  String get checkConfirmed => 'Confirmed';

  @override
  String get checkCorrected => 'Corrected';

  @override
  String get checkAdded => 'Added';

  @override
  String get checkRefused => 'Refused';

  @override
  String get changedMeanwhile => 'Someone else changed this product since this check.';

  @override
  String get waitsForManager => 'This person\'s checks wait for a manager.';

  @override
  String catalogSays(String value) {
    return 'In the catalog: $value';
  }

  @override
  String checkSays(String value) {
    return 'This check: $value';
  }

  @override
  String get accept => 'Accept';

  @override
  String get checkTaken => 'The catalog is up to date';

  @override
  String get checkLeft => 'Refused: the catalog stays as it was';

  @override
  String get notTaken => 'Not taken';

  @override
  String checkAcceptedBy(String name, String when) {
    return 'Accepted by $name · $when';
  }

  @override
  String checkRefusedBy(String name, String when) {
    return 'Refused by $name · $when';
  }

  @override
  String get productBrand => 'Brand';

  @override
  String get productSize => 'Size';

  @override
  String get productWeight => 'Weight';

  @override
  String get productBarcode => 'Barcode';

  @override
  String get productPhoto => 'Photo';

  @override
  String get catalogProgress => 'Progress';

  @override
  String verifiedOf(String verified, String total) {
    return '$verified of $total verified';
  }

  @override
  String get verifiedLack => 'What the verified ones lack';

  @override
  String get productSources => 'Sources';

  @override
  String get visits => 'Visits';

  @override
  String get noVisits => 'No visit yet';

  @override
  String get visitGoesOn => 'In progress';

  @override
  String get isPhotoRight => 'Is the photo good too?';

  @override
  String get isPhotoRightHelp => 'Shops and customers will see it: the right product, clear and alone.';

  @override
  String get keepPhoto => 'Keep this photo';

  @override
  String get newPhoto => 'Take a new one';
}
