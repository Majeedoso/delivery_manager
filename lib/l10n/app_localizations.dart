import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'Hanya Manager'**
  String get appName;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Phone field label
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// Remember me checkbox label
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// Forgot password screen title
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// Google sign in button text
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// Sign-in page button that opens the e-mail form
  ///
  /// In en, this message translates to:
  /// **'Sign in with Email'**
  String get signInWithEmail;

  /// Checking authentication status message
  ///
  /// In en, this message translates to:
  /// **'Checking authentication...'**
  String get checkingAuthentication;

  /// Logout button text
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Language selection label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// OR text between login options
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// Profile screen title
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// User type field label
  ///
  /// In en, this message translates to:
  /// **'User Type'**
  String get userType;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// App settings section title
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// Privacy section title
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// Privacy policy link
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Terms of service link
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// App information section title
  ///
  /// In en, this message translates to:
  /// **'App Information'**
  String get appInformation;

  /// App version label
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Check for updates option
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkForUpdates;

  /// About app screen title
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// Description of the app shown in about page
  ///
  /// In en, this message translates to:
  /// **'The Manager app gives you complete oversight of the entire delivery platform. Approve users, monitor performance, configure system settings, and manage coupons — all from a powerful admin dashboard.'**
  String get aboutDescription;

  /// Features section title
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// User authentication feature
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userAuthentication;

  /// User authentication description
  ///
  /// In en, this message translates to:
  /// **'Approve drivers, restaurants, stores, and operators, and manage account suspensions'**
  String get userAuthenticationDescription;

  /// Multi-language support feature
  ///
  /// In en, this message translates to:
  /// **'Analytics & Reports'**
  String get multiLanguageSupport;

  /// Multi-language support description
  ///
  /// In en, this message translates to:
  /// **'Monitor revenue, order trends, and platform performance through detailed dashboards'**
  String get multiLanguageSupportDescription;

  /// Secure storage feature
  ///
  /// In en, this message translates to:
  /// **'System Settings'**
  String get secureStorage;

  /// Secure storage description
  ///
  /// In en, this message translates to:
  /// **'Configure delivery fees, commission rates, and platform-wide operational rules'**
  String get secureStorageDescription;

  /// Google sign-in feature
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get googleSignIn;

  /// Google sign-in description
  ///
  /// In en, this message translates to:
  /// **'Create coupons, set their limits and the zones where they apply'**
  String get googleSignInDescription;

  /// Contact us section title
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// The copyright line, with the current year
  ///
  /// In en, this message translates to:
  /// **'© {year} Hanya Manager. All rights reserved.'**
  String copyright(String year);

  /// Website label
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// Edit profile screen title
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Change password screen title
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// Change email screen title
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmail;

  /// Update profile button text
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get updateProfile;

  /// Main screen title
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get main;

  /// Refresh button text
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Total label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// Delivery fee label
  ///
  /// In en, this message translates to:
  /// **'Delivery Fee'**
  String get deliveryFee;

  /// Confirmed status
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// Statistics screen title
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// Statistics money tab title
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get statisticsMoney;

  /// Statistics orders tab title
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get statisticsOrders;

  /// Orders placed count label
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersPlaced;

  /// Orders pending verification count label
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get ordersPendingVerification;

  /// Orders accepted by operator count label
  ///
  /// In en, this message translates to:
  /// **'Accepted by Operator'**
  String get ordersAcceptedByOperator;

  /// Orders accepted by restaurant count label
  ///
  /// In en, this message translates to:
  /// **'Accepted by Restaurant or Store'**
  String get ordersAcceptedByRestaurant;

  /// Orders rejected by operator count label
  ///
  /// In en, this message translates to:
  /// **'Rejected by Operator'**
  String get ordersRejectedByOperator;

  /// Orders rejected by restaurant count label
  ///
  /// In en, this message translates to:
  /// **'Rejected by Restaurant or Store'**
  String get ordersRejectedByRestaurant;

  /// Orders accepted by driver count label
  ///
  /// In en, this message translates to:
  /// **'Accepted by Driver'**
  String get ordersAcceptedByDriver;

  /// Orders canceled count label
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get ordersCancelled;

  /// Message when no user data is available
  ///
  /// In en, this message translates to:
  /// **'No user data available'**
  String get noUserDataAvailable;

  /// Default user name when no name is available
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// Delivered orders status label
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// Reset password screen title
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// Reset password form title
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get resetYourPassword;

  /// Description for forgot password form
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you an OTP code to reset your password.'**
  String get enterEmailDescription;

  /// Email address field label
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// Send OTP button text
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// OTP input screen title
  ///
  /// In en, this message translates to:
  /// **'Enter OTP Code'**
  String get enterOtpCode;

  /// OTP input description
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit OTP sent to your email\nIt will be verified automatically when complete'**
  String get enterOtpDescription;

  /// Set new password screen title
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get setNewPassword;

  /// New password form description
  ///
  /// In en, this message translates to:
  /// **'Enter your new password below'**
  String get enterNewPasswordDescription;

  /// New password field label
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// Confirm new password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmNewPassword;

  /// Resend OTP button text
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// Verify email screen title
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmail;

  /// Enter OTP label
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// OTP sent to email message
  ///
  /// In en, this message translates to:
  /// **'OTP sent to'**
  String get otpSentTo;

  /// Verify OTP button text
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// Confirm email change button text
  ///
  /// In en, this message translates to:
  /// **'Confirm Email Change'**
  String get confirmEmailChange;

  /// Resend countdown text
  ///
  /// In en, this message translates to:
  /// **'You can resend OTP in {seconds}s'**
  String resendIn(int seconds);

  /// Badge text for unverified email
  ///
  /// In en, this message translates to:
  /// **'Email Not Verified'**
  String get emailNotVerified;

  /// Email verification required message
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address before accessing this resource. A verification code (OTP) has been sent to your email address. Please check your inbox and enter the 6-digit code to verify your email.'**
  String get emailVerificationRequired;

  /// Resend verification email button text
  ///
  /// In en, this message translates to:
  /// **'Resend Verification'**
  String get resendVerificationEmail;

  /// Check status button text
  ///
  /// In en, this message translates to:
  /// **'Check Status'**
  String get checkStatus;

  /// Check status description text
  ///
  /// In en, this message translates to:
  /// **'Tap \"Check Status\" to see if your account has been approved'**
  String get checkStatusDescription;

  /// Initialization status message
  ///
  /// In en, this message translates to:
  /// **'Initializing...'**
  String get initializing;

  /// Initialization failed error message
  ///
  /// In en, this message translates to:
  /// **'Initialization failed'**
  String get initializationFailed;

  /// Checking internet connection status message
  ///
  /// In en, this message translates to:
  /// **'Checking internet connection...'**
  String get checkingInternet;

  /// No internet connection error message
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No internet connection description
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get noInternetDescription;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Update required screen title
  ///
  /// In en, this message translates to:
  /// **'Update Required'**
  String get updateRequired;

  /// Update required description text
  ///
  /// In en, this message translates to:
  /// **'A new version of the app is available. Please update to continue using the app.'**
  String get updateRequiredDescription;

  /// Minimum required version label
  ///
  /// In en, this message translates to:
  /// **'Minimum Required Version'**
  String get minimumRequiredVersion;

  /// Latest available version label
  ///
  /// In en, this message translates to:
  /// **'Latest Available Version'**
  String get latestAvailableVersion;

  /// Update now button text
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNow;

  /// Update is required message
  ///
  /// In en, this message translates to:
  /// **'Update is required to continue'**
  String get updateIsRequired;

  /// User's current app version label
  ///
  /// In en, this message translates to:
  /// **'Your Current Version'**
  String get yourCurrentVersion;

  /// Update available message (required)
  ///
  /// In en, this message translates to:
  /// **'An update is available. Please update to continue using the app.'**
  String get updateAvailable;

  /// Optional update available message
  ///
  /// In en, this message translates to:
  /// **'A new version is available. Update to get the latest features.'**
  String get updateAvailableOptional;

  /// App up to date message
  ///
  /// In en, this message translates to:
  /// **'Your app is up to date!'**
  String get appUpToDate;

  /// Account status label
  ///
  /// In en, this message translates to:
  /// **'Account Status'**
  String get accountStatus;

  /// Logout confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get areYouSureLogout;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Theme setting label
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// System payment option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// Email required validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// Email format validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// Password required validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// Password minimum length validation message
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// New email address field label
  ///
  /// In en, this message translates to:
  /// **'New Email Address'**
  String get newEmailAddress;

  /// Current password field label
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// Validation message when new email is same as current email
  ///
  /// In en, this message translates to:
  /// **'New email must be different from current email'**
  String get newEmailMustBeDifferent;

  /// Single day time unit
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// Month period option for period selector
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// Year period option for period selector
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// Date range period option for period selector
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// From label
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// To label
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// Select date placeholder
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// Error message for statistics loading
  ///
  /// In en, this message translates to:
  /// **'Error loading statistics'**
  String get errorLoadingStatistics;

  /// Message when no statistics data is available
  ///
  /// In en, this message translates to:
  /// **'No statistics available'**
  String get noStatisticsAvailable;

  /// Overview section title
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// Label for total count of orders
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get totalOrders;

  /// Accepted label (singular)
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// Pending status label
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// Rejected status
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// Performance metrics section title
  ///
  /// In en, this message translates to:
  /// **'Performance Metrics'**
  String get performanceMetrics;

  /// Explanation when success rate is good
  ///
  /// In en, this message translates to:
  /// **'High success rate means you\'re accepting orders you can fulfill reliably.'**
  String get acceptedOrdersSuccessRateGood;

  /// Explanation when success rate is bad
  ///
  /// In en, this message translates to:
  /// **'Low success rate indicates issues with order fulfillment - review your capacity.'**
  String get acceptedOrdersSuccessRateBad;

  /// Explanation when failure rate is good
  ///
  /// In en, this message translates to:
  /// **'Low failure rate shows reliable order handling.'**
  String get acceptedOrdersFailureRateGood;

  /// Explanation when failure rate is bad
  ///
  /// In en, this message translates to:
  /// **'High failure rate damages reputation - consider why orders are failing.'**
  String get acceptedOrdersFailureRateBad;

  /// Explanation when response time is good
  ///
  /// In en, this message translates to:
  /// **'Fast response times lead to better customer satisfaction and higher order acceptance.'**
  String get averageRespondingTimeGood;

  /// Explanation when response time is bad
  ///
  /// In en, this message translates to:
  /// **'Slow response times may result in cancelled orders and unhappy customers.'**
  String get averageRespondingTimeBad;

  /// Label for good performance explanation
  ///
  /// In en, this message translates to:
  /// **'When good'**
  String get whenGood;

  /// Label for bad performance explanation
  ///
  /// In en, this message translates to:
  /// **'When bad'**
  String get whenBad;

  /// Closing time label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// All period option for period selector
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// Single second time unit
  ///
  /// In en, this message translates to:
  /// **'second'**
  String get second;

  /// Plural seconds time unit
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// Single minute time unit
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get minute;

  /// Single hour time unit
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get hour;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// Network timeout error message
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Please check your internet connection and try again.'**
  String get errorNetworkTimeout;

  /// Connection error message
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to server. Please check your internet connection and ensure the server is running.'**
  String get errorConnectionError;

  /// Request cancelled error message
  ///
  /// In en, this message translates to:
  /// **'Request was cancelled. Please try again.'**
  String get errorRequestCancelled;

  /// Generic network error message
  ///
  /// In en, this message translates to:
  /// **'Network error occurred. Please check your internet connection and try again.'**
  String get errorNetworkGeneric;

  /// Invalid request error (400)
  ///
  /// In en, this message translates to:
  /// **'Invalid request. Please check your input and try again.'**
  String get errorInvalidRequest;

  /// Session expired error (401)
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please login again.'**
  String get errorSessionExpired;

  /// No permission error (403)
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get errorNoPermission;

  /// Not found error (404)
  ///
  /// In en, this message translates to:
  /// **'The requested resource was not found.'**
  String get errorNotFound;

  /// Conflict error (409)
  ///
  /// In en, this message translates to:
  /// **'This action conflicts with the current state. Please refresh and try again.'**
  String get errorConflict;

  /// Validation error (422)
  ///
  /// In en, this message translates to:
  /// **'Validation error. Please check your input.'**
  String get errorValidation;

  /// Too many requests error (429)
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a moment and try again.'**
  String get errorTooManyRequests;

  /// Server unavailable error (5xx)
  ///
  /// In en, this message translates to:
  /// **'Service temporarily unavailable. Please try again later.'**
  String get errorServerUnavailable;

  /// Generic server error
  ///
  /// In en, this message translates to:
  /// **'Server error occurred. Please try again later.'**
  String get errorServerGeneric;

  /// Local database error
  ///
  /// In en, this message translates to:
  /// **'Unable to save data locally. Please try again.'**
  String get errorDatabaseLocal;

  /// Cache load error
  ///
  /// In en, this message translates to:
  /// **'Unable to load cached data. Please refresh.'**
  String get errorCacheLoad;

  /// Authentication failed error
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please check your credentials and try again.'**
  String get errorAuthFailed;

  /// Invalid credentials error
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please check your credentials and try again.'**
  String get errorInvalidCredentials;

  /// Authentication required error
  ///
  /// In en, this message translates to:
  /// **'Authentication required. Please login again.'**
  String get errorAuthRequired;

  /// Sign-in cancelled message
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get errorSignInCancelled;

  /// Server maintenance message
  ///
  /// In en, this message translates to:
  /// **'Service is temporarily unavailable for maintenance. Please try again later.'**
  String get errorServerMaintenance;

  /// Database server error
  ///
  /// In en, this message translates to:
  /// **'Database error occurred. Please try again later.'**
  String get errorDatabaseServer;

  /// Role name for customer
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// Role name for restaurant
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get restaurant;

  /// Role name for a shop, whose owner uses the Store app
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// A shop's name, among the restaurants: it says that it is a shop
  ///
  /// In en, this message translates to:
  /// **'Store · {name}'**
  String storeNamed(String name);

  /// Description field label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// Is Open toggle label
  ///
  /// In en, this message translates to:
  /// **'Is Open'**
  String get isOpen;

  /// Notes field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// Label for rejection reason
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get rejectionReason;

  /// Confirm button text
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Load more button text
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// Drivers section title
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get drivers;

  /// Call button tooltip
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// Current password required validation message
  ///
  /// In en, this message translates to:
  /// **'Current password is required'**
  String get currentPasswordRequired;

  /// New password required validation message
  ///
  /// In en, this message translates to:
  /// **'New password is required'**
  String get newPasswordRequired;

  /// Password minimum length validation message (8 characters)
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength8;

  /// Password complexity validation message
  ///
  /// In en, this message translates to:
  /// **'Password must contain uppercase, lowercase, number, and symbol'**
  String get passwordComplexity;

  /// Confirm new password required validation message
  ///
  /// In en, this message translates to:
  /// **'Please confirm your new password'**
  String get pleaseConfirmNewPassword;

  /// Passwords do not match validation message
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// Delete account dialog title and button text
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// Delete account confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently deleted.\n\nYou will need to verify your identity with an OTP code sent to your email.'**
  String get deleteAccountConfirmation;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Error message when URL cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Error opening URL: {error}'**
  String errorOpeningUrl(String error);

  /// Success message when email is verified
  ///
  /// In en, this message translates to:
  /// **'Email verified successfully'**
  String get emailVerifiedSuccessfully;

  /// Error message when email OTP verification fails
  ///
  /// In en, this message translates to:
  /// **'Failed to verify email OTP'**
  String get failedToVerifyEmailOtp;

  /// Request timeout error message
  ///
  /// In en, this message translates to:
  /// **'Request timeout. Please check your internet connection and try again.'**
  String get requestTimeoutCheckConnection;

  /// Connection error message
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to server. Please check your internet connection.'**
  String get cannotConnectToServer;

  /// Success message when verification OTP is sent
  ///
  /// In en, this message translates to:
  /// **'Verification OTP sent successfully. Please check your email.'**
  String get verificationOtpSentSuccessfully;

  /// Error message when resending verification OTP fails
  ///
  /// In en, this message translates to:
  /// **'Failed to resend verification OTP'**
  String get failedToResendVerificationOtp;

  /// Success message when email change OTP is sent
  ///
  /// In en, this message translates to:
  /// **'Email change OTP sent successfully. Please check your new email.'**
  String get emailChangeOtpSentSuccessfully;

  /// Validation message for OTP input
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 6-digit OTP'**
  String get pleaseEnterValid6DigitOtp;

  /// Message when URL is not available
  ///
  /// In en, this message translates to:
  /// **'URL not available. Please try again later.'**
  String get urlNotAvailable;

  /// Closed status for a day
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// Sunday day name
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// Opening time label
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// Title for unsaved changes dialog
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get unsavedChanges;

  /// Message for unsaved changes dialog
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Do you want to save them or discard them?'**
  String get unsavedChangesMessage;

  /// Save button text
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Discard button text
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// Latitude field label
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// Longitude field label
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// Search hint text
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Status name for active
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// Edit button text
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Delete button text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Selected label
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// Remove button text
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Is active toggle label
  ///
  /// In en, this message translates to:
  /// **'Is Active'**
  String get isActive;

  /// Clear filters button text
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// Bank feature title
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bank;

  /// Error message when data fails to load
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get errorLoadingData;

  /// No data available message
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// Amount label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// Role name for driver
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// Transactions page title
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// Bank archive page title
  ///
  /// In en, this message translates to:
  /// **'Bank Archive'**
  String get bankArchive;

  /// Approved by label
  ///
  /// In en, this message translates to:
  /// **'Approved by'**
  String get approvedBy;

  /// Transaction type label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get transactionType;

  /// Select driver label
  ///
  /// In en, this message translates to:
  /// **'Select Driver'**
  String get selectDriver;

  /// Date label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Tab label for credits (money owed to driver)
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get receivables;

  /// Tab label for debts (money driver owes)
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get payables;

  /// Credits and Debts screen title
  ///
  /// In en, this message translates to:
  /// **'Credits and Debts'**
  String get receivablesAndPayables;

  /// New transaction screen title
  ///
  /// In en, this message translates to:
  /// **'New Transaction'**
  String get newTransaction;

  /// Transaction history screen title
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get transactionsHistory;

  /// Section title for performance metrics
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// All time period option
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get allTime;

  /// Today period option
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// This week period option
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// This month period option
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// This year period option
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// Response speed metric label
  ///
  /// In en, this message translates to:
  /// **'Response Speed'**
  String get responseSpeed;

  /// Description of response speed metric
  ///
  /// In en, this message translates to:
  /// **'Time to accept or reject orders'**
  String get responseSpeedDescription;

  /// Preparation speed metric label
  ///
  /// In en, this message translates to:
  /// **'Preparation Speed'**
  String get preparationSpeed;

  /// Description of preparation speed metric
  ///
  /// In en, this message translates to:
  /// **'Time to prepare accepted orders'**
  String get preparationSpeedDescription;

  /// Decision quality metric label
  ///
  /// In en, this message translates to:
  /// **'Decision Quality'**
  String get decisionQuality;

  /// Description of decision quality metric
  ///
  /// In en, this message translates to:
  /// **'Rate of completed vs accepted orders'**
  String get decisionQualityDescription;

  /// Poor decisions metric label
  ///
  /// In en, this message translates to:
  /// **'Poor Decisions'**
  String get poorDecisions;

  /// Description of poor decisions metric
  ///
  /// In en, this message translates to:
  /// **'Rate of cancelled orders after acceptance'**
  String get poorDecisionsDescription;

  /// Label for total debt amount
  ///
  /// In en, this message translates to:
  /// **'Total Debt'**
  String get totalDebt;

  /// System debt label
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemDebt;

  /// System debt description
  ///
  /// In en, this message translates to:
  /// **'Amount owed to system manager for delivery fees'**
  String get systemDebtDescription;

  /// Restaurant debts section title
  ///
  /// In en, this message translates to:
  /// **'Restaurants & Stores'**
  String get restaurantDebts;

  /// Restaurants section title
  ///
  /// In en, this message translates to:
  /// **'Restaurants & Stores'**
  String get restaurantCredits;

  /// Record payment dialog title
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPayment;

  /// Record system payment dialog title
  ///
  /// In en, this message translates to:
  /// **'Record System Payment'**
  String get recordSystemPayment;

  /// Message when driver has no debts
  ///
  /// In en, this message translates to:
  /// **'No Outstanding Debts'**
  String get noDebts;

  /// Confirmed at label
  ///
  /// In en, this message translates to:
  /// **'Confirmed At'**
  String get confirmedAt;

  /// Invalid amount error message
  ///
  /// In en, this message translates to:
  /// **'Invalid amount'**
  String get invalidAmount;

  /// Message when no transactions are available
  ///
  /// In en, this message translates to:
  /// **'No Transactions Found'**
  String get noTransactionsFound;

  /// Payment type label
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get paymentType;

  /// Restaurant selection hint
  ///
  /// In en, this message translates to:
  /// **'Select Restaurant'**
  String get selectRestaurant;

  /// New transaction: the store that pays, chosen among those that owe
  ///
  /// In en, this message translates to:
  /// **'Select Store'**
  String get selectStore;

  /// Label for payment date selection
  ///
  /// In en, this message translates to:
  /// **'Payment Date'**
  String get paymentDate;

  /// Label for total credits amount
  ///
  /// In en, this message translates to:
  /// **'Total Credits'**
  String get totalCredits;

  /// Label indicating overpayment credit (money paid in excess)
  ///
  /// In en, this message translates to:
  /// **'Overpay'**
  String get overpay;

  /// Time between food ready and driver pickup
  ///
  /// In en, this message translates to:
  /// **'Pickup Speed'**
  String get pickupSpeed;

  /// Description of pickup speed metric
  ///
  /// In en, this message translates to:
  /// **'Time from food ready to pickup'**
  String get pickupSpeedDescription;

  /// Percentage of orders completed successfully
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRate;

  /// Percentage of orders cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancellation Rate'**
  String get cancellationRate;

  /// Description of cancellation rate metric
  ///
  /// In en, this message translates to:
  /// **'Percentage of accepted orders that were cancelled'**
  String get cancellationRateDescription;

  /// OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Understood button text for dialogs
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get understood;

  /// Try again button text
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Title for wrong app error dialog
  ///
  /// In en, this message translates to:
  /// **'Wrong App'**
  String get wrongApp;

  /// Title for account not found error dialog
  ///
  /// In en, this message translates to:
  /// **'Account Not Found'**
  String get accountNotFound;

  /// Message for account not found error
  ///
  /// In en, this message translates to:
  /// **'No manager account uses this email. Manager accounts are created by the platform\'s team, not in the app.'**
  String get accountNotFoundMessage;

  /// Title for login failed error dialog
  ///
  /// In en, this message translates to:
  /// **'Login Failed'**
  String get loginFailed;

  /// Message for invalid credentials error
  ///
  /// In en, this message translates to:
  /// **'The email or password you entered is incorrect. Please check your credentials and try again.'**
  String get invalidCredentialsMessage;

  /// User management screen title
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// Error title when users fail to load
  ///
  /// In en, this message translates to:
  /// **'Error Loading Users'**
  String get errorLoadingUsers;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'No Users Found'**
  String get noUsersFound;

  /// Message when filtered results are empty
  ///
  /// In en, this message translates to:
  /// **'No users match your filters'**
  String get noUsersMatchFilters;

  /// Message when there are no users at all
  ///
  /// In en, this message translates to:
  /// **'No users in the system'**
  String get noUsersInSystem;

  /// Success message after approving user
  ///
  /// In en, this message translates to:
  /// **'User approved successfully'**
  String get userApprovedSuccessfully;

  /// Success message after rejecting user
  ///
  /// In en, this message translates to:
  /// **'User rejected successfully'**
  String get userRejectedSuccessfully;

  /// Success message after suspending user
  ///
  /// In en, this message translates to:
  /// **'User suspended successfully'**
  String get userSuspendedSuccessfully;

  /// Success message after activating user
  ///
  /// In en, this message translates to:
  /// **'User activated successfully'**
  String get userActivatedSuccessfully;

  /// Status dropdown hint
  ///
  /// In en, this message translates to:
  /// **'Change Status'**
  String get changeStatus;

  /// Status name for pending approval
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pendingApproval;

  /// Status name for suspended
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get suspended;

  /// Role name for operator
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get operator;

  /// Role name for manager
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get manager;

  /// Filters section title
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// Clear button text
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// All roles filter option
  ///
  /// In en, this message translates to:
  /// **'All Roles'**
  String get allRoles;

  /// All statuses filter option
  ///
  /// In en, this message translates to:
  /// **'All Statuses'**
  String get allStatuses;

  /// Reject user dialog title
  ///
  /// In en, this message translates to:
  /// **'Reject User'**
  String get rejectUser;

  /// Reject user dialog subtitle
  ///
  /// In en, this message translates to:
  /// **'Rejecting: {userName}'**
  String rejectingUser(String userName);

  /// Rejection reason field label
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason *'**
  String get rejectionReasonLabel;

  /// Rejection reason field hint
  ///
  /// In en, this message translates to:
  /// **'Enter reason for rejection...'**
  String get enterRejectionReason;

  /// Helper text for minimum characters
  ///
  /// In en, this message translates to:
  /// **'Minimum 10 characters'**
  String get minimumCharacters;

  /// Validation error for empty rejection reason
  ///
  /// In en, this message translates to:
  /// **'Rejection reason is required'**
  String get rejectionReasonRequired;

  /// Validation error for short rejection reason
  ///
  /// In en, this message translates to:
  /// **'Reason must be at least 10 characters'**
  String get reasonMinimum10Characters;

  /// Suspend user dialog title
  ///
  /// In en, this message translates to:
  /// **'Suspend User'**
  String get suspendUser;

  /// Suspend user dialog subtitle
  ///
  /// In en, this message translates to:
  /// **'Suspending: {userName}'**
  String suspendingUser(String userName);

  /// Suspension reason field label
  ///
  /// In en, this message translates to:
  /// **'Suspension Reason *'**
  String get suspensionReasonLabel;

  /// Suspension reason field hint
  ///
  /// In en, this message translates to:
  /// **'Enter reason for suspension...'**
  String get enterSuspensionReason;

  /// Validation error for empty suspension reason
  ///
  /// In en, this message translates to:
  /// **'Suspension reason is required'**
  String get suspensionReasonRequired;

  /// Search users hint text
  ///
  /// In en, this message translates to:
  /// **'Name, email or phone'**
  String get searchUsers;

  /// No description provided for @coupons.
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get coupons;

  /// No description provided for @restaurantCoupons.
  ///
  /// In en, this message translates to:
  /// **'Restaurant & Store Coupons'**
  String get restaurantCoupons;

  /// No description provided for @deliveryCoupons.
  ///
  /// In en, this message translates to:
  /// **'Delivery Coupons'**
  String get deliveryCoupons;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @newDeliveryCoupon.
  ///
  /// In en, this message translates to:
  /// **'New Delivery Coupon'**
  String get newDeliveryCoupon;

  /// No description provided for @newCoupon.
  ///
  /// In en, this message translates to:
  /// **'New Coupon'**
  String get newCoupon;

  /// No description provided for @noDeliveryCouponsYet.
  ///
  /// In en, this message translates to:
  /// **'No delivery coupons yet'**
  String get noDeliveryCouponsYet;

  /// No description provided for @noCouponsYet.
  ///
  /// In en, this message translates to:
  /// **'No coupons yet'**
  String get noCouponsYet;

  /// No description provided for @createFirstDeliveryCoupon.
  ///
  /// In en, this message translates to:
  /// **'Create your first delivery coupon!'**
  String get createFirstDeliveryCoupon;

  /// No description provided for @createFirstCoupon.
  ///
  /// In en, this message translates to:
  /// **'Create your first coupon to attract more customers!'**
  String get createFirstCoupon;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @valid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get valid;

  /// No description provided for @uses.
  ///
  /// In en, this message translates to:
  /// **'Uses'**
  String get uses;

  /// No description provided for @minOrder.
  ///
  /// In en, this message translates to:
  /// **'Min Order'**
  String get minOrder;

  /// No description provided for @dzd.
  ///
  /// In en, this message translates to:
  /// **'DZD'**
  String get dzd;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @globalAllRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Global (all restaurants and stores)'**
  String get globalAllRestaurants;

  /// No description provided for @issuer.
  ///
  /// In en, this message translates to:
  /// **'Issuer: '**
  String get issuer;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes?'**
  String get discardChanges;

  /// No description provided for @editCoupon.
  ///
  /// In en, this message translates to:
  /// **'Edit Coupon'**
  String get editCoupon;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @couponCode.
  ///
  /// In en, this message translates to:
  /// **'Coupon Code'**
  String get couponCode;

  /// No description provided for @couponCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. SUMMER20'**
  String get couponCodeHint;

  /// No description provided for @pleaseEnterCouponCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a coupon code'**
  String get pleaseEnterCouponCode;

  /// No description provided for @codeMinLength.
  ///
  /// In en, this message translates to:
  /// **'Code must be at least 3 characters'**
  String get codeMinLength;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get percentage;

  /// No description provided for @fixedAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed Amount'**
  String get fixedAmount;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @min1.
  ///
  /// In en, this message translates to:
  /// **'Min 1'**
  String get min1;

  /// No description provided for @max100Percent.
  ///
  /// In en, this message translates to:
  /// **'Max 100%'**
  String get max100Percent;

  /// No description provided for @discountAppliesTo.
  ///
  /// In en, this message translates to:
  /// **'Discount Applies To'**
  String get discountAppliesTo;

  /// No description provided for @orderSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Order Subtotal'**
  String get orderSubtotal;

  /// No description provided for @validityPeriod.
  ///
  /// In en, this message translates to:
  /// **'Validity Period'**
  String get validityPeriod;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @restaurantOptional.
  ///
  /// In en, this message translates to:
  /// **'Restaurant or Store (Optional)'**
  String get restaurantOptional;

  /// No description provided for @couponZonesOptional.
  ///
  /// In en, this message translates to:
  /// **'Coupon Zones (Optional)'**
  String get couponZonesOptional;

  /// No description provided for @manageZones.
  ///
  /// In en, this message translates to:
  /// **'Manage Zones'**
  String get manageZones;

  /// No description provided for @usageLimitsOptional.
  ///
  /// In en, this message translates to:
  /// **'Usage Limits (Optional)'**
  String get usageLimitsOptional;

  /// No description provided for @totalUses.
  ///
  /// In en, this message translates to:
  /// **'Total uses'**
  String get totalUses;

  /// No description provided for @perCustomer.
  ///
  /// In en, this message translates to:
  /// **'Per customer'**
  String get perCustomer;

  /// No description provided for @orderConstraintsOptional.
  ///
  /// In en, this message translates to:
  /// **'Order Constraints (Optional)'**
  String get orderConstraintsOptional;

  /// No description provided for @minOrderDzd.
  ///
  /// In en, this message translates to:
  /// **'Min order (DZD)'**
  String get minOrderDzd;

  /// No description provided for @maxDiscountDzd.
  ///
  /// In en, this message translates to:
  /// **'Max discount (DZD)'**
  String get maxDiscountDzd;

  /// No description provided for @singleDishOnly.
  ///
  /// In en, this message translates to:
  /// **'One dish only'**
  String get singleDishOnly;

  /// No description provided for @singleDishOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Only for an order of one dish, once'**
  String get singleDishOnlyHint;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get descriptionOptional;

  /// No description provided for @internalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Internal note about this coupon...'**
  String get internalNoteHint;

  /// No description provided for @noCouponZonesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No coupon zones available. Create zones to restrict coupon availability.'**
  String get noCouponZonesAvailable;

  /// No description provided for @selectZonesInfo.
  ///
  /// In en, this message translates to:
  /// **'Select zones (applies to all if none selected)'**
  String get selectZonesInfo;

  /// No description provided for @noRestaurantsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No restaurants or stores available. This coupon will be global.'**
  String get noRestaurantsAvailable;

  /// No description provided for @selectedRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Selected Restaurant'**
  String get selectedRestaurant;

  /// No description provided for @allRestaurantsGlobal.
  ///
  /// In en, this message translates to:
  /// **'All Restaurants & Stores (Global)'**
  String get allRestaurantsGlobal;

  /// No description provided for @kmRadius.
  ///
  /// In en, this message translates to:
  /// **'km radius'**
  String get kmRadius;

  /// No description provided for @couponZones.
  ///
  /// In en, this message translates to:
  /// **'Coupon Zones'**
  String get couponZones;

  /// No description provided for @addZone.
  ///
  /// In en, this message translates to:
  /// **'Add Zone'**
  String get addZone;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get success;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Error occurred'**
  String get errorOccurred;

  /// No description provided for @noCouponZonesYet.
  ///
  /// In en, this message translates to:
  /// **'No coupon zones yet'**
  String get noCouponZonesYet;

  /// No description provided for @createZonesToRestrict.
  ///
  /// In en, this message translates to:
  /// **'Create zones to restrict coupons\\nto specific areas'**
  String get createZonesToRestrict;

  /// No description provided for @createZone.
  ///
  /// In en, this message translates to:
  /// **'Create Zone'**
  String get createZone;

  /// No description provided for @editZone.
  ///
  /// In en, this message translates to:
  /// **'Edit Zone'**
  String get editZone;

  /// No description provided for @zoneNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Zone Name *'**
  String get zoneNameRequired;

  /// No description provided for @zoneNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Downtown Area'**
  String get zoneNameHint;

  /// No description provided for @optionalDescription.
  ///
  /// In en, this message translates to:
  /// **'Optional description'**
  String get optionalDescription;

  /// No description provided for @latitudeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 36.7538'**
  String get latitudeHint;

  /// No description provided for @longitudeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 3.0588'**
  String get longitudeHint;

  /// No description provided for @radiusKm.
  ///
  /// In en, this message translates to:
  /// **'Radius (km)'**
  String get radiusKm;

  /// No description provided for @radiusHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 5.0'**
  String get radiusHint;

  /// No description provided for @km.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get km;

  /// No description provided for @zoneNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Zone name is required'**
  String get zoneNameIsRequired;

  /// No description provided for @deleteZone.
  ///
  /// In en, this message translates to:
  /// **'Delete Zone'**
  String get deleteZone;

  /// No description provided for @deleteZoneConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{zoneName}\"?'**
  String deleteZoneConfirmation(Object zoneName);

  /// Currency abbreviation
  ///
  /// In en, this message translates to:
  /// **'DZD'**
  String get currency;

  /// Revenue overview section header
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get revenueOverview;

  /// Total revenue label
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get totalRevenue;

  /// Food subtotal label
  ///
  /// In en, this message translates to:
  /// **'Dishes & Products'**
  String get subtotalRevenue;

  /// Delivery fees collected label
  ///
  /// In en, this message translates to:
  /// **'Delivery Fees'**
  String get deliveryFeesCollected;

  /// Platform earnings section header
  ///
  /// In en, this message translates to:
  /// **'Revenues'**
  String get platformEarnings;

  /// Platform revenue label
  ///
  /// In en, this message translates to:
  /// **'Platform Revenue'**
  String get platformRevenue;

  /// Short label for platform revenue card
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get platformShort;

  /// Driver earnings label
  ///
  /// In en, this message translates to:
  /// **'Driver Earnings'**
  String get driverEarnings;

  /// Short label for drivers earnings card
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get driversShort;

  /// Restaurant earnings label
  ///
  /// In en, this message translates to:
  /// **'Restaurant Earnings'**
  String get restaurantEarnings;

  /// Short label for restaurants earnings card
  ///
  /// In en, this message translates to:
  /// **'Restaurants & Stores'**
  String get restaurantsShort;

  /// No description provided for @totalRevenueDesc.
  ///
  /// In en, this message translates to:
  /// **'Total amount paid by customers for all delivered orders: the dishes, the products and the delivery fees.'**
  String get totalRevenueDesc;

  /// No description provided for @subtotalRevenueDesc.
  ///
  /// In en, this message translates to:
  /// **'The total of the dishes and products in all delivered orders, excluding delivery fees.'**
  String get subtotalRevenueDesc;

  /// No description provided for @deliveryFeesDesc.
  ///
  /// In en, this message translates to:
  /// **'Total delivery fees charged to customers across all delivered orders.'**
  String get deliveryFeesDesc;

  /// No description provided for @platformRevenueDesc.
  ///
  /// In en, this message translates to:
  /// **'The platform\'s commission: a percentage taken from the orders of restaurants and stores and from driver delivery fees.'**
  String get platformRevenueDesc;

  /// No description provided for @driversRevenueDesc.
  ///
  /// In en, this message translates to:
  /// **'What drivers actually keep: delivery fees collected minus the platform\'s commission on deliveries.'**
  String get driversRevenueDesc;

  /// No description provided for @restaurantsRevenueDesc.
  ///
  /// In en, this message translates to:
  /// **'What restaurants and stores actually keep: the revenue of their orders minus the platform\'s commission.'**
  String get restaurantsRevenueDesc;

  /// No description provided for @restaurantEarningsSection.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get restaurantEarningsSection;

  /// No description provided for @restaurantNetEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net Earnings'**
  String get restaurantNetEarnings;

  /// No description provided for @driverEarningsSection.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get driverEarningsSection;

  /// No description provided for @driverNetEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net Earnings'**
  String get driverNetEarnings;

  /// No description provided for @averageOrderValueDesc.
  ///
  /// In en, this message translates to:
  /// **'The average total amount (dishes or products + delivery) per delivered order in the selected period.'**
  String get averageOrderValueDesc;

  /// Order metrics section header
  ///
  /// In en, this message translates to:
  /// **'Order Metrics'**
  String get orderMetrics;

  /// Average order value label
  ///
  /// In en, this message translates to:
  /// **'Average Order Value'**
  String get averageOrderValue;

  /// Statistics ratings tab title
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get statisticsRatings;

  /// Statistics performance tile title
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get statisticsPerformance;

  /// Delivery performance section header
  ///
  /// In en, this message translates to:
  /// **'Delivery Performance'**
  String get deliveryPerformance;

  /// Total deliveries label
  ///
  /// In en, this message translates to:
  /// **'Total Deliveries'**
  String get totalDeliveries;

  /// Completed deliveries label
  ///
  /// In en, this message translates to:
  /// **'Completed Deliveries'**
  String get completedDeliveries;

  /// Cancelled deliveries label
  ///
  /// In en, this message translates to:
  /// **'Cancelled Deliveries'**
  String get cancelledDeliveries;

  /// On-time delivery rate label
  ///
  /// In en, this message translates to:
  /// **'On-Time Rate'**
  String get onTimeRate;

  /// Average delivery time label
  ///
  /// In en, this message translates to:
  /// **'Avg. Delivery Time'**
  String get avgDeliveryTime;

  /// Fastest delivery label
  ///
  /// In en, this message translates to:
  /// **'Fastest Delivery'**
  String get fastestDelivery;

  /// Slowest delivery label
  ///
  /// In en, this message translates to:
  /// **'Slowest Delivery'**
  String get slowestDelivery;

  /// Tooltip for total deliveries card
  ///
  /// In en, this message translates to:
  /// **'The total number of delivery orders in the selected period.'**
  String get totalDeliveriesDesc;

  /// Tooltip for completed deliveries card
  ///
  /// In en, this message translates to:
  /// **'Orders that were successfully delivered to the customer.'**
  String get completedDeliveriesDesc;

  /// Tooltip for cancelled deliveries card
  ///
  /// In en, this message translates to:
  /// **'Orders that were cancelled after being accepted.'**
  String get cancelledDeliveriesDesc;

  /// Tooltip for completion rate card
  ///
  /// In en, this message translates to:
  /// **'Percentage of accepted orders that were successfully delivered.'**
  String get completionRateDesc;

  /// Tooltip for average delivery time card
  ///
  /// In en, this message translates to:
  /// **'Average time in minutes from order pickup to delivery.'**
  String get avgDeliveryTimeDesc;

  /// Tooltip for on-time rate card
  ///
  /// In en, this message translates to:
  /// **'Percentage of deliveries completed within the target time.'**
  String get onTimeRateDesc;

  /// Tooltip for fastest delivery card
  ///
  /// In en, this message translates to:
  /// **'The shortest delivery time recorded in the selected period.'**
  String get fastestDeliveryDesc;

  /// Tooltip for slowest delivery card
  ///
  /// In en, this message translates to:
  /// **'The longest delivery time recorded in the selected period.'**
  String get slowestDeliveryDesc;

  /// Minutes abbreviation
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesAbbr;

  /// Average rating label
  ///
  /// In en, this message translates to:
  /// **'Average Rating'**
  String get averageRating;

  /// Total ratings count label
  ///
  /// In en, this message translates to:
  /// **'Total Ratings'**
  String get totalRatings;

  /// Rating distribution section header
  ///
  /// In en, this message translates to:
  /// **'Rating Distribution'**
  String get ratingDistribution;

  /// Food quality rating label
  ///
  /// In en, this message translates to:
  /// **'Food Quality'**
  String get foodQualityRating;

  /// Restaurant service rating label
  ///
  /// In en, this message translates to:
  /// **'Restaurant Service'**
  String get restaurantServiceRating;

  /// Delivery speed rating label
  ///
  /// In en, this message translates to:
  /// **'Delivery Speed'**
  String get deliverySpeedRating;

  /// Customer reorder rate label
  ///
  /// In en, this message translates to:
  /// **'Reorder Rate'**
  String get reorderRate;

  /// Customer recommend rate label
  ///
  /// In en, this message translates to:
  /// **'Recommend Rate'**
  String get recommendRate;

  /// Rating out of 5 suffix
  ///
  /// In en, this message translates to:
  /// **'out of 5'**
  String get outOf5;

  /// Restaurants tab label in ratings screen
  ///
  /// In en, this message translates to:
  /// **'Restaurants & Stores'**
  String get restaurantsTab;

  /// Reviews count suffix
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get reviews;

  /// Empty state when no ratings exist
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// Drivers tab label in ratings screen
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get driversTab;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Platform settings'**
  String get dashboard;

  /// No description provided for @failedToLoadSettings.
  ///
  /// In en, this message translates to:
  /// **'Failed to load settings'**
  String get failedToLoadSettings;

  /// No description provided for @noSettingsFound.
  ///
  /// In en, this message translates to:
  /// **'No settings found'**
  String get noSettingsFound;

  /// No description provided for @settingUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Setting updated successfully'**
  String get settingUpdatedSuccessfully;

  /// No description provided for @emptyInParentheses.
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get emptyInParentheses;

  /// No description provided for @newValue.
  ///
  /// In en, this message translates to:
  /// **'New value'**
  String get newValue;

  /// No description provided for @invalidRouteArguments.
  ///
  /// In en, this message translates to:
  /// **'Invalid route arguments'**
  String get invalidRouteArguments;

  /// No description provided for @invalidAppVersionArgument.
  ///
  /// In en, this message translates to:
  /// **'Invalid app version argument'**
  String get invalidAppVersionArgument;

  /// No description provided for @globalCoupons.
  ///
  /// In en, this message translates to:
  /// **'Global Coupons'**
  String get globalCoupons;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code'**
  String get enterVerificationCode;

  /// No description provided for @weSentVerificationCodeTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification code to {email}'**
  String weSentVerificationCodeTo(Object email);

  /// No description provided for @confirmAccountDeletionCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter the code to confirm account deletion. This action cannot be undone.'**
  String get confirmAccountDeletionCodeMessage;

  /// Fallback error message when app version check fails
  ///
  /// In en, this message translates to:
  /// **'Unable to check for updates. Please try again later.'**
  String get unableToCheckForUpdates;

  /// Detailed account status message shown while account is pending approval
  ///
  /// In en, this message translates to:
  /// **'Your account is pending manager approval. Please wait for a manager to review and approve your account before you can access the system. You will be notified once your account is approved.'**
  String get accountPendingApprovalMessage;

  /// Account status message shown when account is suspended
  ///
  /// In en, this message translates to:
  /// **'Your account has been suspended. Please contact support for assistance.'**
  String get accountSuspendedMessage;

  /// Account status message shown when account is rejected
  ///
  /// In en, this message translates to:
  /// **'Your account has been rejected. Please contact support for more information.'**
  String get accountRejectedMessage;

  /// Under the amount of a debt or credit: the period it covers, e.g. "(Week Balance)"
  ///
  /// In en, this message translates to:
  /// **'({period} Balance)'**
  String balanceForPeriod(String period);

  /// The update button when there is no download for this device (an iPhone without a link) or it can't be opened
  ///
  /// In en, this message translates to:
  /// **'The update can\'t be opened on this device. Please contact us to get the new version.'**
  String get updateLinkUnavailable;

  /// pageNotFound
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFound;

  /// accountApprovedRedirectingMessage
  ///
  /// In en, this message translates to:
  /// **'Your account has been approved! Redirecting...'**
  String get accountApprovedRedirectingMessage;

  /// accountPendingApproval
  ///
  /// In en, this message translates to:
  /// **'Account Pending Approval'**
  String get accountPendingApproval;

  /// accountPendingApprovalFallbackMessage
  ///
  /// In en, this message translates to:
  /// **'Your account is pending manager approval. Please wait for a manager to review and approve your account before you can access the system.'**
  String get accountPendingApprovalFallbackMessage;

  /// accountRejected
  ///
  /// In en, this message translates to:
  /// **'Account Rejected'**
  String get accountRejected;

  /// accountSuspended
  ///
  /// In en, this message translates to:
  /// **'Account Suspended'**
  String get accountSuspended;

  /// appFailedToInitializeProperly
  ///
  /// In en, this message translates to:
  /// **'The app failed to initialize properly.'**
  String get appFailedToInitializeProperly;

  /// pleaseConfirmYourPassword
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmYourPassword;

  /// nameIsRequired
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// Edit profile: the name is under 2 characters
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get nameTooShort;

  /// Edit profile: the phone number is under 10 digits
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at least 10 digits'**
  String get phoneTooShort;

  /// How many times a coupon was used, when it has no limit
  ///
  /// In en, this message translates to:
  /// **'{count} (unlimited)'**
  String usesUnlimited(int count);

  /// What a global coupon's discount applies to: the order's final total
  ///
  /// In en, this message translates to:
  /// **'Final Total (Global)'**
  String get finalTotalGlobal;

  /// How many coupon zones the coupon form has selected
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 zone selected} other{{count} zones selected}}'**
  String zonesSelected(int count);

  /// The platform setting system_manager_order_percentage: its name
  ///
  /// In en, this message translates to:
  /// **'Commission on orders'**
  String get settingSystemManagerOrderPercentageName;

  /// The platform setting system_manager_order_percentage: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The platform\'s part of the food subtotal'**
  String get settingSystemManagerOrderPercentageRole;

  /// The platform setting system_manager_order_percentage: its how it works
  ///
  /// In en, this message translates to:
  /// **'The percentage of every order\'s food subtotal that the platform keeps as its commission. For example, 10 means the platform earns 10 DZD for every 100 DZD of food ordered. When an order is delivered, the bank records it as owed by the restaurant to the platform (the driver owes the restaurant the whole food subtotal). A restaurant with a rate of its own (Restaurant commissions, on this page) pays that one instead.'**
  String get settingSystemManagerOrderPercentageHelp;

  /// The platform setting system_manager_delivery_fee_percentage: its name
  ///
  /// In en, this message translates to:
  /// **'Share of the delivery fee'**
  String get settingSystemManagerDeliveryFeePercentageName;

  /// The platform setting system_manager_delivery_fee_percentage: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The platform\'s part of each delivery fee'**
  String get settingSystemManagerDeliveryFeePercentageRole;

  /// The platform setting system_manager_delivery_fee_percentage: its how it works
  ///
  /// In en, this message translates to:
  /// **'The percentage of the delivery fee that goes to the platform; the driver keeps the rest. For example, with 30 the platform keeps 30% of each delivery fee and the driver 70%. The bank applies it every time an order is delivered. A driver with a rate of their own (Driver commissions, on this page) pays that one instead.'**
  String get settingSystemManagerDeliveryFeePercentageHelp;

  /// The platform setting contact_email: its name
  ///
  /// In en, this message translates to:
  /// **'Support email'**
  String get settingContactEmailName;

  /// The platform setting contact_email: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Shown in every app'**
  String get settingContactEmailRole;

  /// The platform setting contact_email: its how it works
  ///
  /// In en, this message translates to:
  /// **'Shown with the other contact details on the Contact and About pages of every app (customer, driver, restaurant, operator). Change it whenever your support address changes, so users always reach the right inbox.'**
  String get settingContactEmailHelp;

  /// The platform setting contact_phone: its name
  ///
  /// In en, this message translates to:
  /// **'Support phone'**
  String get settingContactPhoneName;

  /// The platform setting contact_phone: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Shown in every app'**
  String get settingContactPhoneRole;

  /// The platform setting contact_phone: its how it works
  ///
  /// In en, this message translates to:
  /// **'Shown on the Contact page of every app. The apps read it from the server, so a change here reaches every app at once, with no new app version.'**
  String get settingContactPhoneHelp;

  /// The platform setting contact_website: its name
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get settingContactWebsiteName;

  /// The platform setting contact_website: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Shown in every app'**
  String get settingContactWebsiteRole;

  /// The platform setting contact_website: its how it works
  ///
  /// In en, this message translates to:
  /// **'The address of your platform\'s website, shown on the About and Contact pages of every app and opened in the phone\'s browser when tapped.'**
  String get settingContactWebsiteHelp;

  /// The platform setting contact_address: its name
  ///
  /// In en, this message translates to:
  /// **'Postal address'**
  String get settingContactAddressName;

  /// The platform setting contact_address: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The company\'s address'**
  String get settingContactAddressRole;

  /// The platform setting contact_address: its how it works
  ///
  /// In en, this message translates to:
  /// **'Your company\'s official address. It is printed in the contact part of the Privacy Policy and Terms of Service pages (in every language) and sent to the apps with the other contact details. Leave it empty to hide the address line.'**
  String get settingContactAddressHelp;

  /// The platform setting minimum_delivery_fee: its name
  ///
  /// In en, this message translates to:
  /// **'Minimum delivery fee'**
  String get settingMinimumDeliveryFeeName;

  /// The platform setting minimum_delivery_fee: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The least a delivery costs'**
  String get settingMinimumDeliveryFeeRole;

  /// The platform setting minimum_delivery_fee: its how it works
  ///
  /// In en, this message translates to:
  /// **'The least a customer is ever charged for delivery, however close the restaurant is. For example, 50 means even a 300-metre order costs 50 DZD for delivery. Set 0 for no minimum: the formula\'s result is used as it is.'**
  String get settingMinimumDeliveryFeeHelp;

  /// The platform setting maximum_delivery_fee: its name
  ///
  /// In en, this message translates to:
  /// **'Maximum delivery fee'**
  String get settingMaximumDeliveryFeeName;

  /// The platform setting maximum_delivery_fee: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The most a delivery costs'**
  String get settingMaximumDeliveryFeeRole;

  /// The platform setting maximum_delivery_fee: its how it works
  ///
  /// In en, this message translates to:
  /// **'The most a customer can be charged for delivery, however far the restaurant is. For example, 500 means a 20 km order never costs more than 500 DZD for delivery. Set 0 for no maximum: the formula\'s result is used as it is.'**
  String get settingMaximumDeliveryFeeHelp;

  /// The platform setting max_driver_concurrent_orders: its name
  ///
  /// In en, this message translates to:
  /// **'Orders a driver holds at once'**
  String get settingMaxDriverConcurrentOrdersName;

  /// The platform setting max_driver_concurrent_orders: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The most active orders per driver'**
  String get settingMaxDriverConcurrentOrdersRole;

  /// The platform setting max_driver_concurrent_orders: its how it works
  ///
  /// In en, this message translates to:
  /// **'The most active orders one driver can hold at the same time. Once a driver holds this many, no new order is offered to them until one is delivered or given back. Raise it for busy periods; lower it to keep deliveries short.'**
  String get settingMaxDriverConcurrentOrdersHelp;

  /// The platform setting fixed_delivery_fee: its name
  ///
  /// In en, this message translates to:
  /// **'Fixed delivery fee'**
  String get settingFixedDeliveryFeeName;

  /// The platform setting fixed_delivery_fee: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The flat part of every delivery fee'**
  String get settingFixedDeliveryFeeRole;

  /// The platform setting fixed_delivery_fee: its how it works
  ///
  /// In en, this message translates to:
  /// **'A flat amount in every delivery fee, whatever the distance: fee = fixed fee + (price per metre × distance in metres), then rounded and kept between the minimum and the maximum. Raising it raises what every customer pays for delivery.'**
  String get settingFixedDeliveryFeeHelp;

  /// The platform setting price_per_meter: its name
  ///
  /// In en, this message translates to:
  /// **'Price per metre'**
  String get settingPricePerMeterName;

  /// The platform setting price_per_meter: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The distance part of the delivery fee'**
  String get settingPricePerMeterRole;

  /// The platform setting price_per_meter: its how it works
  ///
  /// In en, this message translates to:
  /// **'What each metre of road between the restaurant and the delivery address adds to the fee. For example, 0.02 DZD per metre means a 5 km route adds 100 DZD to the fixed fee. The road distance comes from Mapbox or OpenRouteService. At the hours of a slot switched on (Delivery fee by hour), the slot\'s own price applies instead.'**
  String get settingPricePerMeterHelp;

  /// The platform setting max_delivery_distance_km: its name
  ///
  /// In en, this message translates to:
  /// **'Maximum delivery distance'**
  String get settingMaxDeliveryDistanceKmName;

  /// The platform setting max_delivery_distance_km: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How far a delivery can go'**
  String get settingMaxDeliveryDistanceKmRole;

  /// The platform setting max_delivery_distance_km: its how it works
  ///
  /// In en, this message translates to:
  /// **'An order whose delivery address is farther than this many kilometres from the restaurant is refused when it is placed. It spares drivers very long trips and keeps delivery times predictable. Raise or lower it to widen or narrow your service area.'**
  String get settingMaxDeliveryDistanceKmHelp;

  /// The platform setting average_city_speed_kmh: its name
  ///
  /// In en, this message translates to:
  /// **'City speed'**
  String get settingAverageCitySpeedKmhName;

  /// The platform setting average_city_speed_kmh: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'For the delivery time when no route is known'**
  String get settingAverageCitySpeedKmhRole;

  /// The platform setting average_city_speed_kmh: its how it works
  ///
  /// In en, this message translates to:
  /// **'When neither Mapbox nor OpenRouteService answers, the distance is measured in a straight line and this speed gives the time the delivery takes through city streets. A usual value is 25 to 40 km/h, for traffic and stops.'**
  String get settingAverageCitySpeedKmhHelp;

  /// The platform setting average_highway_speed_kmh: its name
  ///
  /// In en, this message translates to:
  /// **'Highway speed'**
  String get settingAverageHighwaySpeedKmhName;

  /// The platform setting average_highway_speed_kmh: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'For the long part of such a trip'**
  String get settingAverageHighwaySpeedKmhRole;

  /// The platform setting average_highway_speed_kmh: its how it works
  ///
  /// In en, this message translates to:
  /// **'Used with the city speed in that straight-line estimate: beyond the city-to-highway distance, the rest of the trip is counted at this faster speed. A usual value is 80 to 120 km/h.'**
  String get settingAverageHighwaySpeedKmhHelp;

  /// The platform setting city_highway_transition_km: its name
  ///
  /// In en, this message translates to:
  /// **'City-to-highway distance'**
  String get settingCityHighwayTransitionKmName;

  /// The platform setting city_highway_transition_km: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Where the city speed stops'**
  String get settingCityHighwayTransitionKmRole;

  /// The platform setting city_highway_transition_km: its how it works
  ///
  /// In en, this message translates to:
  /// **'In that straight-line estimate, a trip shorter than this is counted entirely at city speed; the kilometres beyond it at highway speed. For example, 5 means the first 5 km at city speed and the rest at highway speed.'**
  String get settingCityHighwayTransitionKmHelp;

  /// The platform setting currency: its name
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingCurrencyName;

  /// The platform setting currency: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The platform\'s currency code'**
  String get settingCurrencyRole;

  /// The platform setting currency: its how it works
  ///
  /// In en, this message translates to:
  /// **'The ISO 4217 code of the currency of every amount on the platform: order totals, delivery fees, earnings, notifications. For example, \"DZD\" for the Algerian dinar. The server writes it after amounts and sends it to every app.'**
  String get settingCurrencyHelp;

  /// The platform setting birthday_gift_enabled: its name
  ///
  /// In en, this message translates to:
  /// **'Offer the birthday order'**
  String get settingBirthdayGiftEnabledName;

  /// The platform setting birthday_gift_enabled: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Once a year, up to the cap'**
  String get settingBirthdayGiftEnabledRole;

  /// The platform setting birthday_gift_enabled: its how it works
  ///
  /// In en, this message translates to:
  /// **'When it is switched on, a customer who orders on their birthday gets that order paid for, up to the birthday gift cap, once a year. When it is switched off, there is no birthday gift. It turns the promotion on or off without touching the code.'**
  String get settingBirthdayGiftEnabledHelp;

  /// The platform setting birthday_gift_cap: its name
  ///
  /// In en, this message translates to:
  /// **'Cap of the gift'**
  String get settingBirthdayGiftCapName;

  /// The platform setting birthday_gift_cap: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The most a birthday gift covers'**
  String get settingBirthdayGiftCapRole;

  /// The platform setting birthday_gift_cap: its how it works
  ///
  /// In en, this message translates to:
  /// **'The most a birthday gift covers, in the platform\'s currency. For example, with a cap of 500, a 700 DZD birthday order is reduced by 500 DZD. It keeps the gift reasonable on large orders.'**
  String get settingBirthdayGiftCapHelp;

  /// The platform setting customer_restaurant_radius_km: its name
  ///
  /// In en, this message translates to:
  /// **'Restaurant and store search radius'**
  String get settingCustomerRestaurantRadiusKmName;

  /// The platform setting customer_restaurant_radius_km: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Which restaurants and stores a customer sees'**
  String get settingCustomerRestaurantRadiusKmRole;

  /// The platform setting customer_restaurant_radius_km: its how it works
  ///
  /// In en, this message translates to:
  /// **'A customer is shown the restaurants within this many kilometres of where they are. A larger radius shows more choice, but may include restaurants too far to deliver in good time.'**
  String get settingCustomerRestaurantRadiusKmHelp;

  /// The platform setting customer_restaurant_prefilter_radius_km: its name
  ///
  /// In en, this message translates to:
  /// **'Search pre-filter radius'**
  String get settingCustomerRestaurantPrefilterRadiusKmName;

  /// The platform setting customer_restaurant_prefilter_radius_km: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'A first, quicker sorting of the restaurants and stores'**
  String get settingCustomerRestaurantPrefilterRadiusKmRole;

  /// The platform setting customer_restaurant_prefilter_radius_km: its how it works
  ///
  /// In en, this message translates to:
  /// **'Before the exact distance check, the database keeps only the restaurants within this larger radius, which is quicker. It must be at least the restaurant search radius: smaller, it would leave out nearby restaurants; much larger, it only makes the search slower.'**
  String get settingCustomerRestaurantPrefilterRadiusKmHelp;

  /// The platform setting privacy_policy_url: its name
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy link'**
  String get settingPrivacyPolicyUrlName;

  /// The platform setting privacy_policy_url: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Shown in every app'**
  String get settingPrivacyPolicyUrlRole;

  /// The platform setting privacy_policy_url: its how it works
  ///
  /// In en, this message translates to:
  /// **'Opened in the phone\'s browser when someone taps \"Privacy Policy\" in any app. Change it here whenever you publish a new version of your policy: no app update is needed.'**
  String get settingPrivacyPolicyUrlHelp;

  /// The platform setting terms_of_service_url: its name
  ///
  /// In en, this message translates to:
  /// **'Terms of Service link'**
  String get settingTermsOfServiceUrlName;

  /// The platform setting terms_of_service_url: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Shown in every app'**
  String get settingTermsOfServiceUrlRole;

  /// The platform setting terms_of_service_url: its how it works
  ///
  /// In en, this message translates to:
  /// **'Opened in the phone\'s browser when someone taps \"Terms of Service\" in any app. Change it here whenever you revise your terms: no app update is needed.'**
  String get settingTermsOfServiceUrlHelp;

  /// The platform setting min_order_scheduling_minutes: its name
  ///
  /// In en, this message translates to:
  /// **'Scheduling notice'**
  String get settingMinOrderSchedulingMinutesName;

  /// The platform setting min_order_scheduling_minutes: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How far ahead an order is scheduled'**
  String get settingMinOrderSchedulingMinutesRole;

  /// The platform setting min_order_scheduling_minutes: its how it works
  ///
  /// In en, this message translates to:
  /// **'A customer scheduling an order must pick a time at least this many minutes ahead. For example, 30 means no order can be scheduled for the next 30 minutes. It gives restaurants and drivers enough time to get ready.'**
  String get settingMinOrderSchedulingMinutesHelp;

  /// The platform setting number_of_orders_to_be_trusted: its name
  ///
  /// In en, this message translates to:
  /// **'Orders to become trusted'**
  String get settingNumberOfOrdersToBeTrustedName;

  /// The platform setting number_of_orders_to_be_trusted: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'When an operator stops checking a customer\'s orders'**
  String get settingNumberOfOrdersToBeTrustedRole;

  /// The platform setting number_of_orders_to_be_trusted: its how it works
  ///
  /// In en, this message translates to:
  /// **'A new customer\'s orders are checked by an operator before they reach the restaurant. Once a customer has this many delivered orders, they become \"trusted\" and their next orders go straight to the restaurant. Lower it to trust sooner; raise it for more checking.'**
  String get settingNumberOfOrdersToBeTrustedHelp;

  /// The platform setting operator_sees_customer_names: its name
  ///
  /// In en, this message translates to:
  /// **'Operators see customers\' names'**
  String get settingOperatorSeesCustomerNamesName;

  /// The platform setting operator_sees_customer_names: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Whether operators read the customer\'s name on orders and alerts'**
  String get settingOperatorSeesCustomerNamesRole;

  /// The platform setting operator_sees_customer_names: its how it works
  ///
  /// In en, this message translates to:
  /// **'Drivers and restaurants never see the customer\'s name. Operators see it while this is switched on, on the orders to check, the problem orders and their alerts. Switched off, operators see the phone number without a name.'**
  String get settingOperatorSeesCustomerNamesHelp;

  /// The platform setting restaurant_customer_phone: its name
  ///
  /// In en, this message translates to:
  /// **'Customer\'s phone for restaurants & stores'**
  String get settingRestaurantCustomerPhoneName;

  /// The platform setting restaurant_customer_phone: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'When restaurants and stores read the customer\'s phone number on an order'**
  String get settingRestaurantCustomerPhoneRole;

  /// The platform setting restaurant_customer_phone: its how it works
  ///
  /// In en, this message translates to:
  /// **'In progress only: a restaurant or a store reads the phone number of an order until it is delivered, refused or cancelled, then no longer. Always: afterwards too, in its archive. Never: not at all, for delivery, pickup and dine-in alike. Drivers and operators are not affected.'**
  String get settingRestaurantCustomerPhoneHelp;

  /// A choice of restaurant_customer_phone: only while the order is in progress
  ///
  /// In en, this message translates to:
  /// **'In progress only'**
  String get settingRestaurantCustomerPhoneInProgress;

  /// A choice of restaurant_customer_phone: on every order
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get settingRestaurantCustomerPhoneAlways;

  /// A choice of restaurant_customer_phone: on no order
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get settingRestaurantCustomerPhoneNever;

  /// The platform setting otp_validity_minutes: its name
  ///
  /// In en, this message translates to:
  /// **'Code validity'**
  String get settingOtpValidityMinutesName;

  /// The platform setting otp_validity_minutes: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long an emailed code works'**
  String get settingOtpValidityMinutesRole;

  /// The platform setting otp_validity_minutes: its how it works
  ///
  /// In en, this message translates to:
  /// **'Codes are emailed to reset a password, verify or change an email address and confirm an account deletion. A code works for this many minutes after it is sent, and the email says so. Shorter is safer; longer is kinder to slow mailboxes.'**
  String get settingOtpValidityMinutesHelp;

  /// The platform setting otp_resend_wait_seconds: its name
  ///
  /// In en, this message translates to:
  /// **'Wait before a new code'**
  String get settingOtpResendWaitSecondsName;

  /// The platform setting otp_resend_wait_seconds: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Between two emailed codes'**
  String get settingOtpResendWaitSecondsRole;

  /// The platform setting otp_resend_wait_seconds: its how it works
  ///
  /// In en, this message translates to:
  /// **'After a code is emailed, a new one can be asked for only after this many seconds; the apps show the countdown. It limits the emails sent to one address.'**
  String get settingOtpResendWaitSecondsHelp;

  /// The platform setting max_saved_addresses: its name
  ///
  /// In en, this message translates to:
  /// **'Saved addresses per customer'**
  String get settingMaxSavedAddressesName;

  /// The platform setting max_saved_addresses: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How many addresses a customer keeps'**
  String get settingMaxSavedAddressesRole;

  /// The platform setting max_saved_addresses: its how it works
  ///
  /// In en, this message translates to:
  /// **'The most delivery addresses one customer can keep in the app. One more is refused with a message.'**
  String get settingMaxSavedAddressesHelp;

  /// The platform setting max_items_per_order: its name
  ///
  /// In en, this message translates to:
  /// **'Dishes per order'**
  String get settingMaxItemsPerOrderName;

  /// The platform setting max_items_per_order: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Different dishes in one order'**
  String get settingMaxItemsPerOrderRole;

  /// The platform setting max_items_per_order: its how it works
  ///
  /// In en, this message translates to:
  /// **'An order with more different dishes than this is refused. It keeps one order to what a kitchen and a driver can handle at once. While the weight of an order is limited, this counts for pickup and dine-in only.'**
  String get settingMaxItemsPerOrderHelp;

  /// The platform setting max_items_per_shop_order: its name
  ///
  /// In en, this message translates to:
  /// **'Products per store order'**
  String get settingMaxItemsPerShopOrderName;

  /// The platform setting max_items_per_shop_order: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Different products in one order from a store'**
  String get settingMaxItemsPerShopOrderRole;

  /// The platform setting max_items_per_shop_order: its how it works
  ///
  /// In en, this message translates to:
  /// **'An order from a store with more different products than this is refused. Stores have their own limit because shopping has more lines than a meal. While the weight of an order is limited, this counts for pickup only.'**
  String get settingMaxItemsPerShopOrderHelp;

  /// The platform setting max_quantity_per_item: its name
  ///
  /// In en, this message translates to:
  /// **'Portions per dish'**
  String get settingMaxQuantityPerItemName;

  /// The platform setting max_quantity_per_item: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Portions of one dish in one order'**
  String get settingMaxQuantityPerItemRole;

  /// The platform setting max_quantity_per_item: its how it works
  ///
  /// In en, this message translates to:
  /// **'The largest quantity of one dish a customer can order. A larger quantity is refused with a message. While the weight of an order is limited, this counts for pickup and dine-in only.'**
  String get settingMaxQuantityPerItemHelp;

  /// The platform setting max_quantity_per_shop_item: its name
  ///
  /// In en, this message translates to:
  /// **'Quantity per store product'**
  String get settingMaxQuantityPerShopItemName;

  /// The platform setting max_quantity_per_shop_item: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Quantity of one product in one order from a store'**
  String get settingMaxQuantityPerShopItemRole;

  /// The platform setting max_quantity_per_shop_item: its how it works
  ///
  /// In en, this message translates to:
  /// **'The largest quantity of one product a customer can order from a store. For a product sold by weight it counts portions: 50 × 500 g is 25 kg. A larger quantity is refused with a message. While the weight of an order is limited, this counts for pickup only.'**
  String get settingMaxQuantityPerShopItemHelp;

  /// The platform setting amount_rounding_step: its name
  ///
  /// In en, this message translates to:
  /// **'Rounding step'**
  String get settingAmountRoundingStepName;

  /// The platform setting amount_rounding_step: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Rounding of delivery fees'**
  String get settingAmountRoundingStepRole;

  /// The platform setting amount_rounding_step: its how it works
  ///
  /// In en, this message translates to:
  /// **'Delivery fees are rounded up to a multiple of this amount. With 5, a fee of 162 DZD becomes 165. Set 1 to stop rounding them. Coupon discounts are never rounded: only what the customer pays is rounded up to the next 5 DZD, whatever this setting says.'**
  String get settingAmountRoundingStepHelp;

  /// The platform setting loyalty_coupon_validity_days: its name
  ///
  /// In en, this message translates to:
  /// **'Loyalty coupon validity'**
  String get settingLoyaltyCouponValidityDaysName;

  /// The platform setting loyalty_coupon_validity_days: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long a loyalty coupon can be used'**
  String get settingLoyaltyCouponValidityDaysRole;

  /// The platform setting loyalty_coupon_validity_days: its how it works
  ///
  /// In en, this message translates to:
  /// **'A coupon obtained with loyalty points can be used for this many days. The customer app shows the number before the points are spent.'**
  String get settingLoyaltyCouponValidityDaysHelp;

  /// The platform setting default_delivery_time_minutes: its name
  ///
  /// In en, this message translates to:
  /// **'Default delivery time'**
  String get settingDefaultDeliveryTimeMinutesName;

  /// The platform setting default_delivery_time_minutes: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'When the route is unknown'**
  String get settingDefaultDeliveryTimeMinutesRole;

  /// The platform setting default_delivery_time_minutes: its how it works
  ///
  /// In en, this message translates to:
  /// **'When the road route to a customer can\'t be computed (no position yet, or no routing service), this many minutes is shown and used as the delivery time.'**
  String get settingDefaultDeliveryTimeMinutesHelp;

  /// The platform setting route_cache_minutes: its name
  ///
  /// In en, this message translates to:
  /// **'Time a distance is kept'**
  String get settingRouteCacheMinutesName;

  /// The platform setting route_cache_minutes: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long a computed distance is reused'**
  String get settingRouteCacheMinutesRole;

  /// The platform setting route_cache_minutes: its how it works
  ///
  /// In en, this message translates to:
  /// **'The road distance between a restaurant and a delivery spot is kept this many minutes instead of being asked again. The fee charged is then the fee shown, and fewer routing requests are made. Lower it only if roads change very often.'**
  String get settingRouteCacheMinutesHelp;

  /// The platform setting max_route_lookups_per_day: its name
  ///
  /// In en, this message translates to:
  /// **'Most per day'**
  String get settingMaxRouteLookupsPerDayName;

  /// The platform setting max_route_lookups_per_day: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Most road distances Mapbox is asked in a day'**
  String get settingMaxRouteLookupsPerDayRole;

  /// The platform setting max_route_lookups_per_day: its how it works
  ///
  /// In en, this message translates to:
  /// **'Each restaurant shown at a new spot asks Mapbox for its road distance, which Mapbox bills past its free monthly allowance. Once this many are asked in a day, OpenRouteService (free) or a straight line answers until midnight, as when Mapbox is down; the fee shown is still the fee charged. 0 never asks Mapbox.'**
  String get settingMaxRouteLookupsPerDayHelp;

  /// The platform setting max_route_lookups_per_customer_per_day: its name
  ///
  /// In en, this message translates to:
  /// **'Most per customer per day'**
  String get settingMaxRouteLookupsPerCustomerPerDayName;

  /// The platform setting max_route_lookups_per_customer_per_day: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Most road distances one customer can have Mapbox asked in a day'**
  String get settingMaxRouteLookupsPerCustomerPerDayRole;

  /// The platform setting max_route_lookups_per_customer_per_day: its how it works
  ///
  /// In en, this message translates to:
  /// **'Counted per account, and per network address for visitors without an account (visitors sharing one address share it). Past it, that customer alone sees approximate distances until midnight; the others are not affected. 0 never asks Mapbox.'**
  String get settingMaxRouteLookupsPerCustomerPerDayHelp;

  /// The platform setting no_driver_alert_minutes: its name
  ///
  /// In en, this message translates to:
  /// **'Time before each operator alert'**
  String get settingNoDriverAlertMinutesName;

  /// The platform setting no_driver_alert_minutes: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long an order waits for a driver before the operators are alerted, then between reminders'**
  String get settingNoDriverAlertMinutesRole;

  /// The platform setting no_driver_alert_minutes: its how it works
  ///
  /// In en, this message translates to:
  /// **'An order, prepared or not, can wait with nobody to take it. Once it has waited this long, the operators get an urgent alert and find it among their problem orders, with the customer\'s and the restaurant\'s numbers, to offer it again or cancel it. When the customer has just added to the delivery fee, the drivers get their minutes first. When every driver has refused and the customer can add no more, the operators are alerted at once. While it still waits, they are reminded each time this many minutes pass. The server checks every 5 minutes, so an alert can come up to 5 minutes later. Offering it again counts the minutes from then.'**
  String get settingNoDriverAlertMinutesHelp;

  /// The platform setting max_arrival_notices: its name
  ///
  /// In en, this message translates to:
  /// **'Arrival notices per order'**
  String get settingMaxArrivalNoticesName;

  /// The platform setting max_arrival_notices: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How many times a driver at the door can notify the customer'**
  String get settingMaxArrivalNoticesRole;

  /// The platform setting max_arrival_notices: its how it works
  ///
  /// In en, this message translates to:
  /// **'On an order on its way, the driver\'s \"I\'ve Arrived\" button counts its notices: 0/3, then 1/3, and so on. Each tap sends the customer a notification; the first one also marks the order arrived. Once this many are sent, the button is disabled and the driver can still call the customer. Raise it if customers often miss the first notices; lower it to spare them repeated alerts.'**
  String get settingMaxArrivalNoticesHelp;

  /// The platform setting driver_bonus_enabled: its name
  ///
  /// In en, this message translates to:
  /// **'Driver bonuses'**
  String get settingDriverBonusEnabledName;

  /// The platform setting driver_bonus_enabled: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Operators may add a bonus, paid by the platform, when they resend an order no driver takes'**
  String get settingDriverBonusEnabledRole;

  /// The platform setting driver_bonus_enabled: its how it works
  ///
  /// In en, this message translates to:
  /// **'When every driver turns an order down, or none takes it in time, the operator who resends it may add a bonus for the driver, within the limits below. The customer pays the same and the restaurant\'s share does not change: the platform pays the bonus, out of the cash the driver would have held for it, or owes it to the driver. The driver sees it inside what they earn. A bonus is never lowered once given; a refused or cancelled order gives it back to the day\'s limits.'**
  String get settingDriverBonusEnabledHelp;

  /// The platform setting driver_bonus_max_per_order: its name
  ///
  /// In en, this message translates to:
  /// **'Most per order'**
  String get settingDriverBonusMaxPerOrderName;

  /// The platform setting driver_bonus_max_per_order: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The highest bonus one order can get, all its resends together'**
  String get settingDriverBonusMaxPerOrderRole;

  /// The platform setting driver_bonus_max_per_order: its how it works
  ///
  /// In en, this message translates to:
  /// **'The operator types the order\'s whole bonus, which can never go above this. 0 allows no bonus.'**
  String get settingDriverBonusMaxPerOrderHelp;

  /// The platform setting driver_bonus_max_per_operator_per_day: its name
  ///
  /// In en, this message translates to:
  /// **'Most per operator per day'**
  String get settingDriverBonusMaxPerOperatorPerDayName;

  /// The platform setting driver_bonus_max_per_operator_per_day: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'What one operator can give in bonuses in a day'**
  String get settingDriverBonusMaxPerOperatorPerDayRole;

  /// The platform setting driver_bonus_max_per_operator_per_day: its how it works
  ///
  /// In en, this message translates to:
  /// **'Counted on the local day, from midnight. Only what the operator adds counts: raising a bonus from 40 to 70 counts 30. 0 allows no bonus.'**
  String get settingDriverBonusMaxPerOperatorPerDayHelp;

  /// The platform setting driver_bonus_max_per_day: its name
  ///
  /// In en, this message translates to:
  /// **'Most per day, all operators'**
  String get settingDriverBonusMaxPerDayName;

  /// The platform setting driver_bonus_max_per_day: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'What all operators together can give in bonuses in a day'**
  String get settingDriverBonusMaxPerDayRole;

  /// The platform setting driver_bonus_max_per_day: its how it works
  ///
  /// In en, this message translates to:
  /// **'Counted on the local day, from midnight, for every operator together, so the platform\'s cost for a day stays known. 0 allows no bonus.'**
  String get settingDriverBonusMaxPerDayHelp;

  /// The platform setting map_default_latitude: its name
  ///
  /// In en, this message translates to:
  /// **'Map centre: latitude'**
  String get settingMapDefaultLatitudeName;

  /// The platform setting map_default_latitude: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Where the apps\' map opens'**
  String get settingMapDefaultLatitudeRole;

  /// The platform setting map_default_latitude: its how it works
  ///
  /// In en, this message translates to:
  /// **'When someone opens the map to pick a place and no position is known yet, the map opens here. Set it, with the longitude, to the centre of your service area. A value between -90 and 90.'**
  String get settingMapDefaultLatitudeHelp;

  /// The platform setting map_default_longitude: its name
  ///
  /// In en, this message translates to:
  /// **'Map centre: longitude'**
  String get settingMapDefaultLongitudeName;

  /// The platform setting map_default_longitude: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Where the apps\' map opens'**
  String get settingMapDefaultLongitudeRole;

  /// The platform setting map_default_longitude: its how it works
  ///
  /// In en, this message translates to:
  /// **'The longitude that goes with the map centre\'s latitude: the centre of your service area. A value between -180 and 180.'**
  String get settingMapDefaultLongitudeHelp;

  /// The platform setting app_mapbox_access_token: its name
  ///
  /// In en, this message translates to:
  /// **'Map token (Mapbox)'**
  String get settingAppMapboxAccessTokenName;

  /// The platform setting app_mapbox_access_token: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Draws the maps in the apps'**
  String get settingAppMapboxAccessTokenRole;

  /// The platform setting app_mapbox_access_token: its how it works
  ///
  /// In en, this message translates to:
  /// **'The Mapbox public token (it starts with \"pk.\") the customer, driver, restaurant and manager apps draw their maps with. The apps read it from the server, so replacing it here needs no new app version. A secret token (\"sk.\") is refused: this one is handed to every app. The keys the server measures road distances with are not here: they are secrets, kept in the server\'s .env file.'**
  String get settingAppMapboxAccessTokenHelp;

  /// The platform setting local_timezone: its name
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get settingLocalTimezoneName;

  /// The platform setting local_timezone: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Of the opening hours of restaurants and stores'**
  String get settingLocalTimezoneRole;

  /// The platform setting local_timezone: its how it works
  ///
  /// In en, this message translates to:
  /// **'Restaurants enter their opening hours as local times, for example 11:00 to 23:00. This is the time zone those hours are read in when the platform decides whether a restaurant is open. Use a standard name such as \"Africa/Algiers\"; anything else is refused.'**
  String get settingLocalTimezoneHelp;

  /// The platform setting best_seller_count: its name
  ///
  /// In en, this message translates to:
  /// **'Best sellers per restaurant or store'**
  String get settingBestSellerCountName;

  /// The platform setting best_seller_count: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How many dishes get the badge'**
  String get settingBestSellerCountRole;

  /// The platform setting best_seller_count: its how it works
  ///
  /// In en, this message translates to:
  /// **'In the customer app, a restaurant\'s most ordered dishes carry a \"Best seller\" badge. This is how many of its dishes get it: those in the most delivered orders. Set 0 to show no badge.'**
  String get settingBestSellerCountHelp;

  /// The platform setting best_seller_days: its name
  ///
  /// In en, this message translates to:
  /// **'Best seller period'**
  String get settingBestSellerDaysName;

  /// The platform setting best_seller_days: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The days the badge looks back on'**
  String get settingBestSellerDaysRole;

  /// The platform setting best_seller_days: its how it works
  ///
  /// In en, this message translates to:
  /// **'Only orders delivered within this many past days count for the badge, so it follows what customers order now. For example, 30 means the last month of delivered orders.'**
  String get settingBestSellerDaysHelp;

  /// The platform setting best_seller_min_orders: its name
  ///
  /// In en, this message translates to:
  /// **'Orders to be a best seller'**
  String get settingBestSellerMinOrdersName;

  /// The platform setting best_seller_min_orders: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The least a dish needs for the badge'**
  String get settingBestSellerMinOrdersRole;

  /// The platform setting best_seller_min_orders: its how it works
  ///
  /// In en, this message translates to:
  /// **'A dish gets the badge only if it was in at least this many delivered orders during that period. A new restaurant with few orders shows no badge until its dishes reach this number.'**
  String get settingBestSellerMinOrdersHelp;

  /// The platform setting loyalty_enabled: its name
  ///
  /// In en, this message translates to:
  /// **'Customers earn points'**
  String get settingLoyaltyEnabledName;

  /// The platform setting loyalty_enabled: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'On each delivered order, to spend on coupons'**
  String get settingLoyaltyEnabledRole;

  /// The platform setting loyalty_enabled: its how it works
  ///
  /// In en, this message translates to:
  /// **'When it is switched on, customers earn points on every delivered order and can spend them on discount coupons. When it is switched off, no point is earned and none can be spent; the balances already earned are kept. It pauses the loyalty programme without losing anything.'**
  String get settingLoyaltyEnabledHelp;

  /// The platform setting loyalty_earn_rate: its name
  ///
  /// In en, this message translates to:
  /// **'Points earned per DZD'**
  String get settingLoyaltyEarnRateName;

  /// The platform setting loyalty_earn_rate: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'What an order earns'**
  String get settingLoyaltyEarnRateRole;

  /// The platform setting loyalty_earn_rate: its how it works
  ///
  /// In en, this message translates to:
  /// **'The loyalty points a customer receives for each dinar paid for a delivered order (its total, delivery included, after discounts). For example, 0.1 means a 1000 DZD order earns 100 points. A higher rate makes the programme more rewarding; a lower one costs the platform less.'**
  String get settingLoyaltyEarnRateHelp;

  /// The platform setting loyalty_redeem_rate: its name
  ///
  /// In en, this message translates to:
  /// **'Value of a point'**
  String get settingLoyaltyRedeemRateName;

  /// The platform setting loyalty_redeem_rate: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'When a customer spends it on a coupon'**
  String get settingLoyaltyRedeemRateRole;

  /// The platform setting loyalty_redeem_rate: its how it works
  ///
  /// In en, this message translates to:
  /// **'What one loyalty point is worth when a customer spends it on a coupon. For example, 0.5 means 200 points make a 100 DZD coupon. It sets the real cost of the programme: lower protects margins, higher attracts more customers to spend their points.'**
  String get settingLoyaltyRedeemRateHelp;

  /// The platform setting loyalty_min_redeem_points: its name
  ///
  /// In en, this message translates to:
  /// **'Minimum points to spend'**
  String get settingLoyaltyMinRedeemPointsName;

  /// The platform setting loyalty_min_redeem_points: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The least a customer spends at once'**
  String get settingLoyaltyMinRedeemPointsRole;

  /// The platform setting loyalty_min_redeem_points: its how it works
  ///
  /// In en, this message translates to:
  /// **'A customer can\'t spend fewer points than this at once. A floor (for example 100 points) avoids tiny coupons and lets customers build up a real balance first.'**
  String get settingLoyaltyMinRedeemPointsHelp;

  /// The platform setting loyalty_tiers: its name
  ///
  /// In en, this message translates to:
  /// **'Redemption tiers'**
  String get settingLoyaltyTiersName;

  /// The platform setting loyalty_tiers: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The point amounts a customer can spend'**
  String get settingLoyaltyTiersRole;

  /// The platform setting loyalty_tiers: its how it works
  ///
  /// In en, this message translates to:
  /// **'The exact point amounts a customer can spend at once: whole numbers separated by commas, for example 100, 500, 1000, 2000. The customer app offers only these. Each should be at least the minimum points to spend.'**
  String get settingLoyaltyTiersHelp;

  /// The platform setting max_coupons_per_category: its name
  ///
  /// In en, this message translates to:
  /// **'Coupons of one kind per order'**
  String get settingMaxCouponsPerCategoryName;

  /// The platform setting max_coupons_per_category: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Stacking coupons of the same kind'**
  String get settingMaxCouponsPerCategoryRole;

  /// The platform setting max_coupons_per_category: its how it works
  ///
  /// In en, this message translates to:
  /// **'The most coupons of the same kind (restaurant, delivery or global) one order can use. With 1, a customer can\'t put two restaurant coupons on one order. Loyalty coupons count as restaurant coupons. Raise it to let coupons of the same kind be combined.'**
  String get settingMaxCouponsPerCategoryHelp;

  /// The platform setting max_coupon_categories: its name
  ///
  /// In en, this message translates to:
  /// **'Kinds of coupon per order'**
  String get settingMaxCouponCategoriesName;

  /// The platform setting max_coupon_categories: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'Combining different kinds of coupon'**
  String get settingMaxCouponCategoriesRole;

  /// The platform setting max_coupon_categories: its how it works
  ///
  /// In en, this message translates to:
  /// **'The most different kinds of coupon (restaurant, delivery, global) one order can use together. For example, 2 means an order can combine at most two kinds, such as a restaurant coupon and a delivery coupon. With 3, all three can be used together.'**
  String get settingMaxCouponCategoriesHelp;

  /// Question before the manager confirms a payment a driver or a restaurant sent: the amount and who sent it
  ///
  /// In en, this message translates to:
  /// **'Did you receive {amount} from {payer}?'**
  String confirmPaymentReceived(String amount, String payer);

  /// Confirmation once the manager recorded a payment received from a restaurant or a driver (the form starts again)
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentRecordedNotice;

  /// Label before the date a payment was refused, as confirmedAt for a confirmed one
  ///
  /// In en, this message translates to:
  /// **'Refused At'**
  String get refusedAt;

  /// On the new payment page, when the restaurant or driver chosen has sent a payment the manager has not answered yet
  ///
  /// In en, this message translates to:
  /// **'A payment they sent from their app is waiting for your answer in the transaction history: it is not counted yet.'**
  String get paymentWaitingForAnswer;

  /// Why the platform owes a restaurant: a loyalty coupon a customer used there
  ///
  /// In en, this message translates to:
  /// **'Loyalty Coupon Credit'**
  String get reasonLoyaltyCouponCredit;

  /// Reject button text
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// On a payment: the note its payer wrote with it
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String paymentNote(String note);

  /// On a payment: why the other side confirmed or refused it
  ///
  /// In en, this message translates to:
  /// **'Answer: {note}'**
  String paymentAnswer(String note);

  /// Confirmation once the driver confirmed a restaurant's payment (its card leaves the list)
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get paymentConfirmedNotice;

  /// Confirmation once the driver refused a restaurant's payment (its card leaves the list)
  ///
  /// In en, this message translates to:
  /// **'Payment refused'**
  String get paymentRefusedNotice;

  /// Title of the dialog where the driver refuses a restaurant's payment, saying why
  ///
  /// In en, this message translates to:
  /// **'Refuse this payment?'**
  String get refusePaymentTitle;

  /// Hint of the reason field when the driver refuses a restaurant's payment
  ///
  /// In en, this message translates to:
  /// **'Why? (e.g. not received)'**
  String get refusePaymentReasonHint;

  /// Title of the dialog before the driver confirms a restaurant's payment
  ///
  /// In en, this message translates to:
  /// **'Payment received?'**
  String get confirmPaymentReceivedTitle;

  /// Title of the page listing what makes up an amount owed to the driver
  ///
  /// In en, this message translates to:
  /// **'Credit Details'**
  String get creditDetails;

  /// Title of the page listing what makes up an amount the driver owes
  ///
  /// In en, this message translates to:
  /// **'Debt Details'**
  String get debtDetails;

  /// Section: the amounts each delivered order put on the driver
  ///
  /// In en, this message translates to:
  /// **'Order Settlements'**
  String get orderSettlements;

  /// Section: the payments made or received in cash
  ///
  /// In en, this message translates to:
  /// **'Cash Transactions'**
  String get cashTransactions;

  /// A debt or credit with nothing in the chosen period
  ///
  /// In en, this message translates to:
  /// **'No transactions in selected date range'**
  String get noTransactionsInPeriod;

  /// A payment the driver received
  ///
  /// In en, this message translates to:
  /// **'Received Payment'**
  String get receivedPayment;

  /// A payment the driver made
  ///
  /// In en, this message translates to:
  /// **'Sent Payment'**
  String get sentPayment;

  /// Sum of the order settlements of a debt
  ///
  /// In en, this message translates to:
  /// **'Total Order Settlements'**
  String get totalOrderSettlements;

  /// Sum of the payments the driver made
  ///
  /// In en, this message translates to:
  /// **'Total Cash Outgoing'**
  String get totalCashOutgoing;

  /// Sum of the payments the driver received
  ///
  /// In en, this message translates to:
  /// **'Total Cash Incoming'**
  String get totalCashIncoming;

  /// What remains once settlements and payments are counted
  ///
  /// In en, this message translates to:
  /// **'Net Balance'**
  String get netBalance;

  /// Balance details: how much of these orders the payments (of any date, the oldest orders first) already paid
  ///
  /// In en, this message translates to:
  /// **'Paid towards these orders'**
  String get paidTowardsOrders;

  /// Balance details, days chosen: the cash the restaurant paid during those days (it may pay other days' orders)
  ///
  /// In en, this message translates to:
  /// **'Cash paid in these days'**
  String get cashPaidInTheseDays;

  /// Balance details, days chosen: the cash the restaurant received during those days (it may pay other days' orders)
  ///
  /// In en, this message translates to:
  /// **'Cash received in these days'**
  String get cashReceivedInTheseDays;

  /// Why a payment the driver made was counted
  ///
  /// In en, this message translates to:
  /// **'Overcharge'**
  String get reasonOvercharge;

  /// Why an amount was counted: a delivered order
  ///
  /// In en, this message translates to:
  /// **'Order Settlement'**
  String get reasonOrderSettlement;

  /// Why an amount was counted: a coupon the platform pays back to the driver
  ///
  /// In en, this message translates to:
  /// **'Coupon Credit'**
  String get reasonCouponCredit;

  /// Why an amount was counted: a coupon for every customer, paid back to the driver
  ///
  /// In en, this message translates to:
  /// **'Global Coupon Credit'**
  String get reasonGlobalCouponCredit;

  /// Why an amount was counted: a customer's birthday gift, paid back to the driver
  ///
  /// In en, this message translates to:
  /// **'Birthday Gift Credit'**
  String get reasonBirthdayCredit;

  /// The delivery zones page and its door on the home page: where customers can order (not the coupons' zones)
  ///
  /// In en, this message translates to:
  /// **'Delivery Zones'**
  String get deliveryAreas;

  /// The delivery zones page: what the zones are for
  ///
  /// In en, this message translates to:
  /// **'Customers can order only at a door inside a zone that is on.'**
  String get deliveryAreasHelp;

  /// The delivery zones page, empty
  ///
  /// In en, this message translates to:
  /// **'No delivery zone yet: no customer can order.'**
  String get noDeliveryAreasYet;

  /// The delivery zones page: the button and the form's title for a new zone
  ///
  /// In en, this message translates to:
  /// **'Add a delivery zone'**
  String get addDeliveryArea;

  /// The delivery zones page: the form's title for a zone changed
  ///
  /// In en, this message translates to:
  /// **'Edit the delivery zone'**
  String get editDeliveryArea;

  /// The delivery zones page: under a zone that is on
  ///
  /// In en, this message translates to:
  /// **'On: customers can order there'**
  String get deliveryAreaOn;

  /// The delivery zones page: under a zone that is off
  ///
  /// In en, this message translates to:
  /// **'Off: no customer can order there'**
  String get deliveryAreaOff;

  /// The delivery zones page: the question's title before a zone is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete the delivery zone'**
  String get deleteDeliveryArea;

  /// The delivery zones page: the question before a zone is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Customers there will no longer be able to order.'**
  String deleteDeliveryAreaConfirmation(String name);

  /// The delivery zone form: a centre that is no place on Earth
  ///
  /// In en, this message translates to:
  /// **'Latitude from -90 to 90, longitude from -180 to 180'**
  String get coordinatesInvalid;

  /// The delivery zone form: a radius the server would refuse
  ///
  /// In en, this message translates to:
  /// **'The radius goes from 0.1 to 100 km'**
  String get radiusOutOfRange;

  /// The bank: the button on what the platform owes a restaurant or a driver
  ///
  /// In en, this message translates to:
  /// **'Pay from the platform'**
  String get payFromPlatform;

  /// The bank: the title of the platform payment form
  ///
  /// In en, this message translates to:
  /// **'A payment from the platform to {name}'**
  String platformPaymentTitle(String name);

  /// The bank: under the platform payment form's title
  ///
  /// In en, this message translates to:
  /// **'It counts at once, and they are told. Paying more than is owed makes the difference their debt to the platform.'**
  String get platformPaymentHelp;

  /// The bank: once the platform payment is recorded
  ///
  /// In en, this message translates to:
  /// **'Payment from the platform recorded'**
  String get platformPaymentRecorded;

  /// The bank's archive: a payment the platform made
  ///
  /// In en, this message translates to:
  /// **'Paid by the platform'**
  String get paidByThePlatform;

  /// A balance's details: what a side paid beyond its debts, owed back by the other (anyone may pay more than they owe)
  ///
  /// In en, this message translates to:
  /// **'Paid beyond what was owed'**
  String get paidBeyondWhatWasOwed;

  /// The platform as a party in the money pages (the "system" key is the theme option)
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemAccount;

  /// How many reviews a restaurant or a driver has
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String ratingsCount(int count);

  /// The bank: what a driver or a restaurant owed the platform, set against what it owed them when one paid the other (no cash changed hands), as a row, a total and an archive entry
  ///
  /// In en, this message translates to:
  /// **'Set-off'**
  String get setOffLabel;

  /// The bank's history: the heading of yesterday's payments
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// The bank's history: every kind of payment (the kind filter)
  ///
  /// In en, this message translates to:
  /// **'All kinds'**
  String get allKinds;

  /// The bank's history: what the platform paid in the days shown (confirmed, in cash)
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get historyPaid;

  /// The bank's history: what the platform received in the days shown (confirmed, in cash)
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get historyReceived;

  /// The bank's history: what a set-off entry was
  ///
  /// In en, this message translates to:
  /// **'What the platform owed them, deducted from what they owed it. No cash changed hands.'**
  String get setOffExplanation;

  /// The bank's history: the days a restaurant's payment paid for
  ///
  /// In en, this message translates to:
  /// **'For {from} – {to}'**
  String paymentForDays(String from, String to);

  /// The bank, an amount's details: what is left once what each side owes the other is set off, the amount a payment asks
  ///
  /// In en, this message translates to:
  /// **'After set-off'**
  String get afterSetOff;

  /// The delivery zones and coupon zones pages: the button that opens the zones on a map, where they are drawn
  ///
  /// In en, this message translates to:
  /// **'Draw on the map'**
  String get drawZonesOnMap;

  /// The zones map: the bar's button that draws a new zone, and the name on that circle until it is saved
  ///
  /// In en, this message translates to:
  /// **'New circle'**
  String get newCircle;

  /// The zones map: the bar's + button, a larger radius for the chosen circle
  ///
  /// In en, this message translates to:
  /// **'Larger circle'**
  String get circleLarger;

  /// The zones map: the bar's - button, a smaller radius for the chosen circle
  ///
  /// In en, this message translates to:
  /// **'Smaller circle'**
  String get circleSmaller;

  /// The zones map: the button beside the map that shows it closer
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// The zones map: the button beside the map that shows more of it
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// The zones map: the button beside the map that fits every zone on the screen
  ///
  /// In en, this message translates to:
  /// **'Show all zones'**
  String get showAllZones;

  /// The zones map, above it while no circle is chosen
  ///
  /// In en, this message translates to:
  /// **'Tap a zone\'s name to change it, or draw a new circle.'**
  String get mapHintPick;

  /// The zones map, above it while a circle is chosen: a finger on it drags it, on the white dot at its edge resizes it
  ///
  /// In en, this message translates to:
  /// **'Drag the circle to move it, or the dot on its edge to change its radius.'**
  String get mapHintMove;

  /// A yes-or-no setting switched on (the manager's settings)
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingOn;

  /// A yes-or-no setting switched off (the manager's settings)
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingOff;

  /// Statistics: orders finished, delivered by a driver or handed over by the restaurant (takeout, dine-in)
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get ordersCompleted;

  /// The manager's page of each restaurant's commission, and its entry on Platform settings → Commissions
  ///
  /// In en, this message translates to:
  /// **'Restaurant and store commissions'**
  String get restaurantCommissions;

  /// Under the entry to the restaurant commissions page, on Platform settings → Commissions
  ///
  /// In en, this message translates to:
  /// **'A rate agreed with a restaurant or a store, instead of the global one'**
  String get restaurantCommissionsEntryHint;

  /// Restaurant commissions page: how a rate works
  ///
  /// In en, this message translates to:
  /// **'A restaurant or a store without a rate of its own pays the global one. 0 means no commission. A change applies to the orders placed after it.'**
  String get restaurantCommissionsHelp;

  /// Restaurant commissions page: the search field
  ///
  /// In en, this message translates to:
  /// **'Restaurant or store name'**
  String get searchRestaurantsByName;

  /// Restaurant commissions page: nothing to list, or nothing matches the search
  ///
  /// In en, this message translates to:
  /// **'No restaurants or stores found'**
  String get noRestaurantsFound;

  /// Restaurant commissions page: a restaurant without a rate of its own pays the global one
  ///
  /// In en, this message translates to:
  /// **'Global rate · {rate}%'**
  String commissionGlobalRate(String rate);

  /// Restaurant commissions page: the rate agreed with the restaurant
  ///
  /// In en, this message translates to:
  /// **'Own rate · {rate}%'**
  String commissionOwnRate(String rate);

  /// Restaurant commission dialog: the switch that gives the restaurant the global rate
  ///
  /// In en, this message translates to:
  /// **'Use the global rate ({rate}%)'**
  String useGlobalCommission(String rate);

  /// Restaurant commission dialog: the field for the restaurant's own rate
  ///
  /// In en, this message translates to:
  /// **'Commission (%)'**
  String get commissionPercentLabel;

  /// Restaurant commission dialog: the typed rate is not a percentage from 0 to 100
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage from 0 to 100'**
  String get commissionPercentInvalid;

  /// The manager's page of each driver's commission on the delivery fee, and its entry on Platform settings → Commissions
  ///
  /// In en, this message translates to:
  /// **'Driver commissions'**
  String get driverCommissions;

  /// Under the entry to the driver commissions page, on Platform settings → Commissions
  ///
  /// In en, this message translates to:
  /// **'A rate agreed with a driver, instead of the global one'**
  String get driverCommissionsEntryHint;

  /// Driver commissions page: how a rate works
  ///
  /// In en, this message translates to:
  /// **'A driver without a rate of their own pays the global one on each delivery fee. 0 means no commission. A change applies to the orders they take after it.'**
  String get driverCommissionsHelp;

  /// Driver commissions page: the search field
  ///
  /// In en, this message translates to:
  /// **'Search a driver by name'**
  String get searchDriversByName;

  /// Driver commissions page: nothing to list, or nothing matches the search
  ///
  /// In en, this message translates to:
  /// **'No drivers found'**
  String get noDriversFound;

  /// Home door and title of the page listing every order
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// Title of one order's page
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get orderDetails;

  /// An order card's heading: its number (K7R3X)
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String orderNumber(String number);

  /// Orders page: nothing matches the status and the days chosen
  ///
  /// In en, this message translates to:
  /// **'No orders for these filters'**
  String get noOrdersForFilters;

  /// Orders page, status filter: every order
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get orderGroupAll;

  /// Orders page, status filter: the orders on their way
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get orderGroupCurrent;

  /// Orders page, status filter: the delivered orders
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get orderGroupFinished;

  /// Orders page, status filter: refused by the operator or the restaurant
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get orderGroupRejected;

  /// Orders page, status filter: cancelled by anyone
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderGroupCancelled;

  /// An order's status: an operator has to verify it
  ///
  /// In en, this message translates to:
  /// **'Waiting for verification'**
  String get orderStatusPendingVerification;

  /// An order's status: let through, the restaurant has to accept it
  ///
  /// In en, this message translates to:
  /// **'Waiting for the restaurant'**
  String get orderStatusWaitingForRestaurant;

  /// A shop's order: let through, the shop has to answer it
  ///
  /// In en, this message translates to:
  /// **'Waiting for the store'**
  String get orderStatusWaitingForStore;

  /// An order's status
  ///
  /// In en, this message translates to:
  /// **'Refused by the operator'**
  String get orderStatusRefusedByOperator;

  /// An order's status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'Accepted by the restaurant'**
  String get orderStatusAcceptedByRestaurant;

  /// A shop's order: its status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'Accepted by the store'**
  String get orderStatusAcceptedByStore;

  /// An order's status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'Refused by the restaurant'**
  String get orderStatusRefusedByRestaurant;

  /// A shop's order: its status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'Refused by the store'**
  String get orderStatusRefusedByStore;

  /// A step of an order's timeline: the restaurant cancelled it while preparing it
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the restaurant'**
  String get orderStatusCancelledByRestaurant;

  /// A step of a shop's order's timeline: the shop cancelled it after accepting it
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the store'**
  String get orderStatusCancelledByStore;

  /// An order's status
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get orderStatusPreparing;

  /// An order's status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get orderStatusReady;

  /// An order's status
  ///
  /// In en, this message translates to:
  /// **'Driver assigned'**
  String get orderStatusDriverAssigned;

  /// An order's status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'Picked up by the driver'**
  String get orderStatusPickedUp;

  /// An order's status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'On its way to the customer'**
  String get orderStatusOnItsWay;

  /// An order's status, and a step of its timeline
  ///
  /// In en, this message translates to:
  /// **'Driver at the door'**
  String get orderStatusDriverAtDoor;

  /// A delivered order's status
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// A finished takeout order's status
  ///
  /// In en, this message translates to:
  /// **'Handed to customer'**
  String get orderStatusHandedToCustomer;

  /// A finished dine-in order's status
  ///
  /// In en, this message translates to:
  /// **'Served'**
  String get orderStatusServed;

  /// An order's status
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the customer'**
  String get orderStatusCancelledByCustomer;

  /// An order's status
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the operator'**
  String get orderStatusCancelledByOperator;

  /// An order's status
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the manager'**
  String get orderStatusCancelledByManager;

  /// An order's status
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get orderStatusRefunded;

  /// How the customer gets the order
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get orderTypeDelivery;

  /// How the customer gets the order
  ///
  /// In en, this message translates to:
  /// **'Takeout'**
  String get orderTypeTakeout;

  /// How the customer gets a shop's order: they come for it
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get storePickup;

  /// How the customer gets the order
  ///
  /// In en, this message translates to:
  /// **'Dine-in'**
  String get orderTypeDineIn;

  /// The time a scheduled order is for
  ///
  /// In en, this message translates to:
  /// **'Scheduled: {time}'**
  String orderScheduledFor(String time);

  /// The last driver who gave the order back, while no other has it
  ///
  /// In en, this message translates to:
  /// **'Previous driver: {name}'**
  String orderPreviousDriver(String name);

  /// A delivery no driver has taken
  ///
  /// In en, this message translates to:
  /// **'No driver yet'**
  String get orderNoDriverYet;

  /// Order card: the operator who let the order through
  ///
  /// In en, this message translates to:
  /// **'Confirmed by operator: {name}'**
  String orderConfirmedByOperator(String name);

  /// Order card: the operator who refused the order
  ///
  /// In en, this message translates to:
  /// **'Refused by operator: {name}'**
  String orderRefusedByOperator(String name);

  /// How an order is paid
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// An order's payment: done
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentPaid;

  /// An order's payment: not yet
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get paymentNotPaidYet;

  /// An order's payment: failed
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get paymentFailed;

  /// Order page: the steps of the order, oldest first
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get orderTimeline;

  /// Order page: the dishes ordered, and their price
  ///
  /// In en, this message translates to:
  /// **'Dishes'**
  String get orderDishes;

  /// Order page, a shop's order: the products ordered, and their price
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get orderProducts;

  /// Order page, a shop's order: beside a product the shop did not have, no longer in the order
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get itemNotAvailable;

  /// Order page: what a shop's customer chose at checkout: the product leaves the order
  ///
  /// In en, this message translates to:
  /// **'If a product is missing: remove it'**
  String get ifMissingRemoveIt;

  /// Order page: what a shop's customer chose at checkout: the whole order is cancelled
  ///
  /// In en, this message translates to:
  /// **'If a product is missing: cancel the order'**
  String get ifMissingCancelOrder;

  /// Order page: what the customer pays and the platform's shares
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get orderPrice;

  /// Order page: how the order is paid and whether it is
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get orderPayment;

  /// Order page: the delivery address, the restaurant's address
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get orderAddress;

  /// Order page: what the customer wrote for the driver
  ///
  /// In en, this message translates to:
  /// **'Delivery instructions'**
  String get orderInstructions;

  /// Order page: the birthday gift taken off the price
  ///
  /// In en, this message translates to:
  /// **'Birthday gift'**
  String get orderBirthdayGift;

  /// Order card and page, the price step by step: what the dishes cost
  ///
  /// In en, this message translates to:
  /// **'Dishes total'**
  String get orderDishesTotal;

  /// A shop's order, the price step by step: what the products cost
  ///
  /// In en, this message translates to:
  /// **'Products total'**
  String get orderProductsTotal;

  /// Order card and page, the price step by step: the coupons taken off the dishes (their codes follow)
  ///
  /// In en, this message translates to:
  /// **'Discount on the dishes'**
  String get orderDishesDiscount;

  /// A shop's order, the price step by step: the coupons taken off the products (their codes follow)
  ///
  /// In en, this message translates to:
  /// **'Discount on the products'**
  String get orderProductsDiscount;

  /// Order card and page, the price step by step: what is left once the dishes' coupons are taken off
  ///
  /// In en, this message translates to:
  /// **'Total after the dishes discount'**
  String get orderTotalAfterDishesDiscount;

  /// A shop's order, the price step by step: what is left once the products' coupons are taken off
  ///
  /// In en, this message translates to:
  /// **'Total after the products discount'**
  String get orderTotalAfterProductsDiscount;

  /// Order card and page, the price step by step: the coupon the customer got for their loyalty points (its code follows)
  ///
  /// In en, this message translates to:
  /// **'Loyalty points discount'**
  String get orderLoyaltyDiscount;

  /// Order card and page, the price step by step: what is left once the loyalty points' coupon is taken off
  ///
  /// In en, this message translates to:
  /// **'Total after the loyalty points discount'**
  String get orderTotalAfterLoyaltyDiscount;

  /// Order card and page, the price step by step: the coupons taken off the delivery fee (their codes follow)
  ///
  /// In en, this message translates to:
  /// **'Discount on the delivery'**
  String get orderDeliveryDiscount;

  /// Order card and page, the price step by step: what is left, with the delivery fee, once its coupons are taken off
  ///
  /// In en, this message translates to:
  /// **'Total after the delivery discount'**
  String get orderTotalAfterDeliveryDiscount;

  /// Order card and page, the price step by step: the coupons taken off the whole order (their codes follow)
  ///
  /// In en, this message translates to:
  /// **'Discount on the whole order'**
  String get orderWholeOrderDiscount;

  /// Order card and page, the price step by step: what is left once the whole-order coupons are taken off, before the birthday gift
  ///
  /// In en, this message translates to:
  /// **'Total after the whole-order discount'**
  String get orderTotalAfterWholeOrderDiscount;

  /// Order card and page, the price step by step: what the customer pays, after every discount
  ///
  /// In en, this message translates to:
  /// **'Net total'**
  String get orderNetTotal;

  /// Order page, a shop's order: what the total was before the products the shop did not have were removed
  ///
  /// In en, this message translates to:
  /// **'Total when ordered'**
  String get totalWhenOrdered;

  /// Order page: the commission on the dishes, at the rate fixed on the order
  ///
  /// In en, this message translates to:
  /// **'Platform\'s share of the dishes ({percent}%)'**
  String platformShareOfDishes(String percent);

  /// Order page: the commission on the delivery fee, at the rate fixed on the order
  ///
  /// In en, this message translates to:
  /// **'Platform\'s share of the delivery fee ({percent}%)'**
  String platformShareOfDelivery(String percent);

  /// Order card and page, the price step by step: what rounding the customer's payment up to the next 5 DZD added (orders placed since 2026-12-16)
  ///
  /// In en, this message translates to:
  /// **'Rounded up to the next 5 DZD'**
  String get roundedUpTo5;

  /// Order page: the title of the platform's account of the order (orders placed since 2026-12-16)
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get orderSettlement;

  /// Order page, settlement: the commission on the dishes, at the rate fixed on the order
  ///
  /// In en, this message translates to:
  /// **'Restaurant commission ({percent}%)'**
  String moneyRestaurantCommission(String percent);

  /// A shop's order, settlement: the commission on the products, at the rate fixed on the order
  ///
  /// In en, this message translates to:
  /// **'Store commission ({percent}%)'**
  String moneyStoreCommission(String percent);

  /// Order page, settlement: the commission on the delivery fee, at the driver's rate fixed on the order
  ///
  /// In en, this message translates to:
  /// **'Driver commission ({percent}%)'**
  String moneyDriverCommission(String percent);

  /// Order page and finance report: the part of the commission the driver and the restaurant owe the platform (the coupons or a bonus absorbed the rest)
  ///
  /// In en, this message translates to:
  /// **'Commission owed to the platform'**
  String get moneyCommissionCollected;

  /// Order page and finance report: the commission the coupons left no cash for (never owed to the platform)
  ///
  /// In en, this message translates to:
  /// **'Commission absorbed by the coupons'**
  String get moneyCommissionAbsorbed;

  /// Order page, settlement: the discounts the platform pays for (its coupons, loyalty points, the birthday gift)
  ///
  /// In en, this message translates to:
  /// **'Platform\'s coupons'**
  String get moneyPlatformCoupons;

  /// Order page, settlement: the bonus an operator added for the driver, which the platform pays
  ///
  /// In en, this message translates to:
  /// **'Driver\'s bonus'**
  String get moneyDriverBonus;

  /// Order page: the commission the driver's bonus left no cash for (never owed to the platform)
  ///
  /// In en, this message translates to:
  /// **'Commission absorbed by the driver\'s bonus'**
  String get moneyCommissionAbsorbedByBonus;

  /// Order page: the commission the coupons and the driver's bonus left no cash for (never owed to the platform)
  ///
  /// In en, this message translates to:
  /// **'Commission absorbed by the coupons and the driver\'s bonus'**
  String get moneyCommissionAbsorbedByCouponsAndBonus;

  /// Order page, settlement: what rounding the customer's payment up to 5 DZD brought the platform
  ///
  /// In en, this message translates to:
  /// **'Customer payment rounding'**
  String get moneyRoundingIncome;

  /// Order page, settlement: a delivery no driver has taken yet
  ///
  /// In en, this message translates to:
  /// **'The cash is shared out once a driver takes the order.'**
  String get moneyWaitsForDriver;

  /// Order page, settlement: what the order brings the platform, or costs it
  ///
  /// In en, this message translates to:
  /// **'Order result'**
  String get moneyOrderResult;

  /// Order page, settlement: what the customer paid in cash
  ///
  /// In en, this message translates to:
  /// **'Cash collected from the customer'**
  String get moneyCollected;

  /// Order page, settlement: the driver's share, kept out of the cash
  ///
  /// In en, this message translates to:
  /// **'Kept by the driver'**
  String get moneyDriverKeeps;

  /// Order page, settlement: the cash the driver hands the restaurant
  ///
  /// In en, this message translates to:
  /// **'Paid by the driver to the restaurant'**
  String get moneyDriverToRestaurant;

  /// A shop's order, settlement: the cash the driver hands the shop
  ///
  /// In en, this message translates to:
  /// **'Paid by the driver to the store'**
  String get moneyDriverToStore;

  /// Order page, settlement: the cash kept for the platform, owed to it
  ///
  /// In en, this message translates to:
  /// **'Held for the platform'**
  String get moneyHeldForPlatform;

  /// Order page, settlement: a takeout's cash the restaurant keeps as its share
  ///
  /// In en, this message translates to:
  /// **'Kept by the restaurant'**
  String get moneyRestaurantKeeps;

  /// A shop's order, settlement: a pickup's cash the shop keeps as its share
  ///
  /// In en, this message translates to:
  /// **'Kept by the store'**
  String get moneyStoreKeeps;

  /// Order page, settlement: what the platform owed the restaurant before the rounding was taken off
  ///
  /// In en, this message translates to:
  /// **'Payable to the restaurant before the rounding'**
  String get moneyPayableToRestaurantBefore;

  /// A shop's order, settlement: what the platform owed the shop before the rounding was taken off
  ///
  /// In en, this message translates to:
  /// **'Payable to the store before the rounding'**
  String get moneyPayableToStoreBefore;

  /// Order page, settlement: what the platform owes the restaurant for the order
  ///
  /// In en, this message translates to:
  /// **'Payable to the restaurant'**
  String get moneyPayableToRestaurant;

  /// A shop's order, settlement: what the platform owes the shop for the order
  ///
  /// In en, this message translates to:
  /// **'Payable to the store'**
  String get moneyPayableToStore;

  /// Order page, settlement: what the platform owed the driver before the rounding was taken off
  ///
  /// In en, this message translates to:
  /// **'Payable to the driver before the rounding'**
  String get moneyPayableToDriverBefore;

  /// Order page, settlement: what the platform owes the driver for the order
  ///
  /// In en, this message translates to:
  /// **'Payable to the driver'**
  String get moneyPayableToDriver;

  /// Order page, settlement: the rounding taken off what the platform owes
  ///
  /// In en, this message translates to:
  /// **'Rounding taken off'**
  String get moneyRoundingApplied;

  /// Order page, settlement: what the driver owes the platform for the order
  ///
  /// In en, this message translates to:
  /// **'Owed by the driver'**
  String get moneyOwedByDriver;

  /// Order page, settlement: the part of the driver's debt that is rounding they keep for the platform
  ///
  /// In en, this message translates to:
  /// **'Of which rounding held by the driver'**
  String get moneyRoundingHeld;

  /// Order page, settlement: what the restaurant owes the platform for the order
  ///
  /// In en, this message translates to:
  /// **'Owed by the restaurant'**
  String get moneyOwedByRestaurant;

  /// A shop's order, settlement: what the shop owes the platform for the order
  ///
  /// In en, this message translates to:
  /// **'Owed by the store'**
  String get moneyOwedByStore;

  /// Order page, settlement: when the order's money was settled (at delivery)
  ///
  /// In en, this message translates to:
  /// **'Settled on {time}'**
  String moneySettledAt(String time);

  /// Order page, settlement: the manager took a delivered order back
  ///
  /// In en, this message translates to:
  /// **'Settlement reversed on {time}'**
  String moneyReversedAt(String time);

  /// Order page, settlement: the order is not delivered yet
  ///
  /// In en, this message translates to:
  /// **'Not settled yet'**
  String get moneyNotSettled;

  /// Bank payment forms: an amount with centimes was typed
  ///
  /// In en, this message translates to:
  /// **'Cash is paid in whole dinars.'**
  String get wholeDinarsOnly;

  /// Bank payment forms: the centimes of the amount due, left on the balance
  ///
  /// In en, this message translates to:
  /// **'{amount} stay owed for a later payment: cash is paid in whole dinars.'**
  String centimesKept(String amount);

  /// Bank details: what the platform owes for an order whose cash did not cover a share
  ///
  /// In en, this message translates to:
  /// **'Share the cash did not cover'**
  String get reasonOrderShare;

  /// Money overview: the title of the finance report
  ///
  /// In en, this message translates to:
  /// **'Finance report'**
  String get financeReport;

  /// Money overview, finance report: the orders it counts
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No order settled under the rules in force since 16 December 2026 on these days.} =1{1 order settled under the rules in force since 16 December 2026, by the day it was delivered.} other{{count} orders settled under the rules in force since 16 December 2026, by the day they were delivered.}}'**
  String financeReportNote(int count);

  /// Finance report: what rounding the customers' payments up to 5 DZD brought in
  ///
  /// In en, this message translates to:
  /// **'Rounding income'**
  String get financeRoundingIncome;

  /// Finance report: what the rounding income is
  ///
  /// In en, this message translates to:
  /// **'What customers paid above their order\'s amount, up to the next 5 DZD. Recorded once per order.'**
  String get financeRoundingIncomeDesc;

  /// Finance report: the rounding that paid part of the platform's debts to drivers
  ///
  /// In en, this message translates to:
  /// **'Rounding taken off what the platform owes drivers'**
  String get financeRoundingToDrivers;

  /// Finance report: the rounding that paid part of the platform's debts to restaurants
  ///
  /// In en, this message translates to:
  /// **'Rounding taken off what the platform owes restaurants and stores'**
  String get financeRoundingToRestaurants;

  /// Finance report: the rounding drivers keep for the platform
  ///
  /// In en, this message translates to:
  /// **'Rounding held by drivers'**
  String get financeRoundingHeld;

  /// Finance report: what the rounding held by drivers is
  ///
  /// In en, this message translates to:
  /// **'Rounding the drivers keep for the platform, until they pay what they owe it.'**
  String get financeRoundingHeldDesc;

  /// Finance report: the commission of the orders settled
  ///
  /// In en, this message translates to:
  /// **'Commission earned'**
  String get financeCommissionAccrued;

  /// Finance report: what the commission earned is
  ///
  /// In en, this message translates to:
  /// **'The commission on the restaurants\' dishes, the stores\' products and the drivers\' delivery fees, at each order\'s own rates.'**
  String get financeCommissionAccruedDesc;

  /// Finance report: the commission on the dishes
  ///
  /// In en, this message translates to:
  /// **'From restaurants and stores'**
  String get financeCommissionFromRestaurants;

  /// Finance report: the commission on the delivery fees
  ///
  /// In en, this message translates to:
  /// **'From drivers'**
  String get financeCommissionFromDrivers;

  /// Finance report: what the commission owed to the platform is
  ///
  /// In en, this message translates to:
  /// **'The part of the commission drivers, restaurants and stores owe the platform, whether they have paid it yet or not.'**
  String get financeCommissionCollectedDesc;

  /// Finance report: what the commission absorbed by the coupons is
  ///
  /// In en, this message translates to:
  /// **'The commission the coupons left no cash for. It is never owed to the platform.'**
  String get financeCommissionAbsorbedDesc;

  /// Finance report: the discounts the platform funded
  ///
  /// In en, this message translates to:
  /// **'Discounts paid by the platform'**
  String get financeDiscountsPlatform;

  /// Finance report: the discounts the restaurants funded
  ///
  /// In en, this message translates to:
  /// **'Discounts paid by restaurants and stores'**
  String get financeDiscountsRestaurants;

  /// Finance report: the discounts the drivers funded
  ///
  /// In en, this message translates to:
  /// **'Discounts paid by drivers'**
  String get financeDiscountsDrivers;

  /// Finance report card: the bonuses the platform paid drivers on the orders of the period
  ///
  /// In en, this message translates to:
  /// **'Drivers\' bonuses'**
  String get financeDriverBonuses;

  /// Finance report card: what the drivers' bonuses are
  ///
  /// In en, this message translates to:
  /// **'What operators added to drivers\' shares when resending orders no driver took. The platform pays them.'**
  String get financeDriverBonusesDesc;

  /// Finance report card, when the period has drivers' bonuses: the commission the cash did not bring in
  ///
  /// In en, this message translates to:
  /// **'Commission absorbed by the coupons and drivers\' bonuses'**
  String get financeCommissionAbsorbedWithBonuses;

  /// Finance report card, when the period has drivers' bonuses: what that commission is
  ///
  /// In en, this message translates to:
  /// **'The commission the coupons and the drivers\' bonuses left no cash for. It is never owed to the platform.'**
  String get financeCommissionAbsorbedWithBonusesDesc;

  /// Finance report: what the orders settled brought the platform, or cost it
  ///
  /// In en, this message translates to:
  /// **'Platform\'s result'**
  String get financePlatformResult;

  /// Finance report: what the platform's result is
  ///
  /// In en, this message translates to:
  /// **'The commission earned, less the platform\'s coupons and drivers\' bonuses, plus the rounding.'**
  String get financePlatformResultDesc;

  /// A dish option the customer removed
  ///
  /// In en, this message translates to:
  /// **'No {name}'**
  String dishOptionNo(String name);

  /// A dish option the customer doubled
  ///
  /// In en, this message translates to:
  /// **'Extra {name}'**
  String dishOptionExtra(String name);

  /// A dish option normally left out that the customer added
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String dishOptionWith(String name);

  /// A dish option normally doubled that the customer wants as usual
  ///
  /// In en, this message translates to:
  /// **'Regular {name}'**
  String dishOptionRegular(String name);

  /// Timeline: the customer placed the order
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get stepPlaced;

  /// Timeline: a trusted customer's order skips the operator
  ///
  /// In en, this message translates to:
  /// **'Let through without verification (trusted customer)'**
  String get stepAutoConfirmed;

  /// Timeline: an operator let the order through
  ///
  /// In en, this message translates to:
  /// **'Confirmed by the operator'**
  String get stepOperatorConfirmed;

  /// Timeline: the order reached the restaurant
  ///
  /// In en, this message translates to:
  /// **'Received by the restaurant'**
  String get stepReceivedByRestaurant;

  /// Timeline of a shop's order: it reached the shop
  ///
  /// In en, this message translates to:
  /// **'Received by the store'**
  String get stepReceivedByStore;

  /// Timeline: an operator had an order given back after its pickup prepared again
  ///
  /// In en, this message translates to:
  /// **'Sent back to the restaurant to prepare again'**
  String get stepPrepareAgain;

  /// Timeline of a shop's order: an operator had it, given back after its pickup, prepared again
  ///
  /// In en, this message translates to:
  /// **'Sent back to the store to prepare again'**
  String get stepStorePrepareAgain;

  /// Timeline: the restaurant started preparing it
  ///
  /// In en, this message translates to:
  /// **'Preparation started'**
  String get stepPreparing;

  /// Timeline: a driver took the order or was given it
  ///
  /// In en, this message translates to:
  /// **'Driver assigned: {name}'**
  String stepDriverAssigned(String name);

  /// Timeline: a driver turned the offer down
  ///
  /// In en, this message translates to:
  /// **'A driver declined it'**
  String get stepDriverDeclined;

  /// Timeline: the driver gave the order back
  ///
  /// In en, this message translates to:
  /// **'The driver gave it back'**
  String get stepDriverGaveBack;

  /// Timeline: an operator sent the order to the drivers again
  ///
  /// In en, this message translates to:
  /// **'Offered to the drivers again'**
  String get stepResentToPool;

  /// Timeline: the order waited too long without a driver
  ///
  /// In en, this message translates to:
  /// **'No driver took it: the operators were alerted'**
  String get stepNoDriverAlert;

  /// Timeline: a manager set the status, or a status the app does not know
  ///
  /// In en, this message translates to:
  /// **'Status changed: {status}'**
  String stepStatusChanged(String status);

  /// Coupon form: the largest order the coupon takes, in dinars
  ///
  /// In en, this message translates to:
  /// **'Max order (DZD)'**
  String get maxOrderDzd;

  /// Coupon form: the maximum order typed is below the minimum
  ///
  /// In en, this message translates to:
  /// **'Must be at least the min order'**
  String get maxOrderBelowMin;

  /// Coupon form: the most dishes an order may hold to use the coupon
  ///
  /// In en, this message translates to:
  /// **'Max dishes in the order'**
  String get maxDishesInOrder;

  /// Coupon form: under the maximum of dishes
  ///
  /// In en, this message translates to:
  /// **'1: one dish only. The same dish twice counts as two.'**
  String get maxDishesHelp;

  /// Coupon form: section of who may use the coupon
  ///
  /// In en, this message translates to:
  /// **'Who can use it'**
  String get whoCanUseIt;

  /// Coupon form: the coupon is for every customer (and the button that makes it so)
  ///
  /// In en, this message translates to:
  /// **'Every customer'**
  String get everyCustomer;

  /// Coupon form: button and page title to pick the one customer the coupon is for
  ///
  /// In en, this message translates to:
  /// **'Choose a customer'**
  String get chooseCustomer;

  /// Coupon form: pick another customer for the coupon
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeCustomer;

  /// Coupon form switch and coupon card: only for a customer who has not ordered yet
  ///
  /// In en, this message translates to:
  /// **'First order only'**
  String get firstOrderOnly;

  /// Coupon form: under the first-order-only switch
  ///
  /// In en, this message translates to:
  /// **'For a customer who has never ordered: a refused or cancelled order does not count'**
  String get firstOrderOnlyHint;

  /// Coupon form switch and coupon card: may go on an order beside another coupon of its kind
  ///
  /// In en, this message translates to:
  /// **'Can be combined'**
  String get canBeCombined;

  /// Coupon form: under the can-be-combined switch (the setting: coupons of one kind per order)
  ///
  /// In en, this message translates to:
  /// **'Beside another coupon of its kind on one order, once Settings allow more than one per order'**
  String get canBeCombinedHint;

  /// Coupon form: the advertising campaign the coupon belongs to
  ///
  /// In en, this message translates to:
  /// **'Campaign (Optional)'**
  String get campaignOptional;

  /// Coupon form: the coupon is in no campaign (and the button that makes it so)
  ///
  /// In en, this message translates to:
  /// **'No campaign'**
  String get noCampaign;

  /// Coupon form: button and page title to pick the campaign the coupon belongs to
  ///
  /// In en, this message translates to:
  /// **'Choose a campaign'**
  String get chooseCampaign;

  /// Coupon form: pick another campaign for the coupon
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeCampaign;

  /// Customer picker: the search field
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchCustomers;

  /// Customer picker: nothing matches
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get noCustomersFound;

  /// Coupon card: the most dishes an order may hold
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One dish only} other{Up to {count} dishes}}'**
  String upToDishes(int count);

  /// Coupon card: the largest order the coupon takes (amount with its currency)
  ///
  /// In en, this message translates to:
  /// **'Orders up to {amount}'**
  String ordersUpTo(String amount);

  /// Coupon card: the one customer the coupon is for
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String forCustomer(String name);

  /// Coupon card button: what the coupon brought
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// Home door and page title: the advertising campaigns
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaigns;

  /// Campaigns: button and dialog title
  ///
  /// In en, this message translates to:
  /// **'New campaign'**
  String get newCampaign;

  /// Campaign page: dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit campaign'**
  String get editCampaign;

  /// Campaign dialog: the name field
  ///
  /// In en, this message translates to:
  /// **'Campaign name'**
  String get campaignName;

  /// Campaign dialog: the name is missing
  ///
  /// In en, this message translates to:
  /// **'Enter the campaign\'s name'**
  String get campaignNameRequired;

  /// Campaigns: the search field
  ///
  /// In en, this message translates to:
  /// **'Search a campaign by name'**
  String get searchCampaigns;

  /// Campaigns: the list is empty
  ///
  /// In en, this message translates to:
  /// **'No campaigns yet'**
  String get noCampaignsYet;

  /// Campaigns: under the empty list
  ///
  /// In en, this message translates to:
  /// **'A campaign groups the codes you spread, to see what they brought'**
  String get noCampaignsYetHint;

  /// Campaigns: nothing matches the search
  ///
  /// In en, this message translates to:
  /// **'No campaigns found'**
  String get noCampaignsFound;

  /// Campaign card: how many coupon codes the campaign holds
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No codes yet} =1{1 code} other{{count} codes}}'**
  String campaignCodesCount(int count);

  /// Campaign card: how many of its codes are active
  ///
  /// In en, this message translates to:
  /// **'Active: {count}'**
  String activeCodesCount(int count);

  /// Campaign results: customers
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersLabel;

  /// Campaign page: button to make a coupon code in the campaign
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCode;

  /// Campaign page: what the new code discounts
  ///
  /// In en, this message translates to:
  /// **'Which kind of code?'**
  String get whichKindOfCode;

  /// Campaign and coupon results: the orders placed with its codes
  ///
  /// In en, this message translates to:
  /// **'See its orders'**
  String get seeItsOrders;

  /// Orders page title when it shows the orders of a coupon or a campaign
  ///
  /// In en, this message translates to:
  /// **'Orders with {label}'**
  String ordersWith(String label);

  /// Campaign page: the coupon codes in it
  ///
  /// In en, this message translates to:
  /// **'Codes'**
  String get campaignCodes;

  /// Campaign page: the campaign holds no code
  ///
  /// In en, this message translates to:
  /// **'No codes yet: make one with \"New code\", many with \"Several codes\", or choose this campaign on a coupon'**
  String get noCodesInCampaign;

  /// Campaign page: button, and the page it opens, to make many coupon codes at once
  ///
  /// In en, this message translates to:
  /// **'Several codes'**
  String get severalCodes;

  /// Campaign dialog switch and campaign page: a customer uses one of its codes, once
  ///
  /// In en, this message translates to:
  /// **'Once per customer'**
  String get oncePerCustomer;

  /// Campaign dialog: under the once-per-customer switch
  ///
  /// In en, this message translates to:
  /// **'Each customer can use one code of the campaign, one time'**
  String get oncePerCustomerHint;

  /// Several codes: how many the app makes up
  ///
  /// In en, this message translates to:
  /// **'How many codes'**
  String get howManyCodes;

  /// Several codes: how many can be made at once
  ///
  /// In en, this message translates to:
  /// **'From 1 to {max}'**
  String fromOneTo(int max);

  /// Several codes: the letters and digits every made-up code starts with
  ///
  /// In en, this message translates to:
  /// **'Start of the codes (Optional)'**
  String get codesStart;

  /// Several codes: under the field of their start
  ///
  /// In en, this message translates to:
  /// **'8 letters and digits follow, as in HANYA7K4RWX2F'**
  String get codesStartHelp;

  /// Several codes: switch between codes made up by the app and codes the manager types
  ///
  /// In en, this message translates to:
  /// **'Type the codes myself'**
  String get typeCodesMyself;

  /// Several codes: under the type-them-myself switch (a channel: Facebook, Instagram, flyers)
  ///
  /// In en, this message translates to:
  /// **'For example one per channel: FB10, INSTA10'**
  String get typeCodesMyselfHint;

  /// Several codes: under the box where the manager types them
  ///
  /// In en, this message translates to:
  /// **'One code per line'**
  String get oneCodePerLine;

  /// Several codes: the typed codes that cannot be codes
  ///
  /// In en, this message translates to:
  /// **'3 to 50 letters or digits, nothing else: {codes}'**
  String codesWrong(String codes);

  /// Several codes: the codes typed twice
  ///
  /// In en, this message translates to:
  /// **'Typed more than once: {codes}'**
  String codesRepeated(String codes);

  /// Several codes: too many were typed (max: 500)
  ///
  /// In en, this message translates to:
  /// **'At most {max} codes at a time'**
  String codesAtMost(int max);

  /// Several codes: the most uses of each one, all customers together
  ///
  /// In en, this message translates to:
  /// **'Uses of each code'**
  String get usesOfEachCode;

  /// Several codes: under the uses of each code
  ///
  /// In en, this message translates to:
  /// **'Empty: no limit'**
  String get emptyNoLimit;

  /// Several codes, the question before they are made (uses: a number, or 'no limit')
  ///
  /// In en, this message translates to:
  /// **'Uses of each code: {uses}'**
  String usesOfEachCodeAre(String uses);

  /// Several codes, the question before they are made: 'Uses of each code: no limit'
  ///
  /// In en, this message translates to:
  /// **'no limit'**
  String get noLimit;

  /// Several codes: the question before they are made
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create 1 code?} other{Create {count} codes?}}'**
  String createCodesQuestion(int count);

  /// Campaign page: when codes were made together
  ///
  /// In en, this message translates to:
  /// **'Made on {date}'**
  String codesMadeOn(String date);

  /// Campaign page: button to copy the codes made together, one per line
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get copyAll;

  /// Campaign page: button to share the codes made together as a file
  ///
  /// In en, this message translates to:
  /// **'File for Excel'**
  String get fileForExcel;

  /// Campaign page: the copy icon of a code
  ///
  /// In en, this message translates to:
  /// **'Copy the code'**
  String get copyCode;

  /// Campaign page: a code was copied
  ///
  /// In en, this message translates to:
  /// **'{code} copied'**
  String codeCopied(String code);

  /// Campaign page: the codes made together were copied
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 code copied} other{{count} codes copied}}'**
  String codesCopied(int count);

  /// Campaign page: the phone could not make or share the file
  ///
  /// In en, this message translates to:
  /// **'The file could not be shared'**
  String get fileNotShared;

  /// Coupon results page title
  ///
  /// In en, this message translates to:
  /// **'Results of {code}'**
  String resultsOf(String code);

  /// Campaign and coupon results: no order yet
  ///
  /// In en, this message translates to:
  /// **'No order has used it yet'**
  String get notUsedYet;

  /// Results: orders placed with the codes
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get resultsPlaced;

  /// Results: orders refused or cancelled
  ///
  /// In en, this message translates to:
  /// **'Refused or cancelled'**
  String get resultsFailed;

  /// Results: customers with no completed order before
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get newCustomers;

  /// Results: what the completed orders sold
  ///
  /// In en, this message translates to:
  /// **'Sales of the completed orders'**
  String get resultsSales;

  /// Results: the discount of the manager's and loyalty codes
  ///
  /// In en, this message translates to:
  /// **'Discount paid by the platform'**
  String get discountPaidByPlatform;

  /// Results: the discount of the restaurants' own codes
  ///
  /// In en, this message translates to:
  /// **'Discount paid by restaurants and stores'**
  String get discountPaidByRestaurants;

  /// Results: the platform's commissions on those orders
  ///
  /// In en, this message translates to:
  /// **'Platform\'s share'**
  String get platformShare;

  /// Results: what the same customers ordered later
  ///
  /// In en, this message translates to:
  /// **'Afterwards'**
  String get afterwards;

  /// Results: customers who ordered again later
  ///
  /// In en, this message translates to:
  /// **'Came back'**
  String get cameBack;

  /// Results: what the afterwards section counts
  ///
  /// In en, this message translates to:
  /// **'Completed orders the same customers placed later, without these codes, up to today'**
  String get afterwardsInfo;

  /// Results: money of the orders
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// Results: what the codes brought the platform, less what they cost it
  ///
  /// In en, this message translates to:
  /// **'Platform\'s balance'**
  String get platformBalance;

  /// Results: how the balance is worked out
  ///
  /// In en, this message translates to:
  /// **'Its share of these orders and of the later ones, less the discount it paid. A customer is new with no completed order before, on the same account.'**
  String get platformBalanceInfo;

  /// Results: the platform's discount divided by the new customers
  ///
  /// In en, this message translates to:
  /// **'Cost per new customer'**
  String get costPerNewCustomer;

  /// Results: orders day by day
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get byDay;

  /// The delivery fee by hour page and its door on Platform settings → Delivery fee: hour sessions with their own price per metre
  ///
  /// In en, this message translates to:
  /// **'Delivery fee by hour'**
  String get deliveryFeeSessions;

  /// Platform settings → Delivery fee: under the door that opens the delivery fee by hour page
  ///
  /// In en, this message translates to:
  /// **'A different price per metre at the hours you choose'**
  String get deliveryFeeSessionsEntryHint;

  /// The delivery fee by hour page: what the slots do
  ///
  /// In en, this message translates to:
  /// **'At the hours of a slot switched on, each metre of road costs the slot\'s price; at other hours, the usual price per metre. A scheduled order pays the price of the hour it is delivered. Switch a slot off to keep it for later.'**
  String get deliveryFeeSessionsHelp;

  /// The delivery fee by hour page: a day without any slot
  ///
  /// In en, this message translates to:
  /// **'No slot: the usual price per metre'**
  String get noFeeSlots;

  /// The delivery fee by hour page: the button of each day that adds a slot to it
  ///
  /// In en, this message translates to:
  /// **'Add a slot'**
  String get addFeeSlot;

  /// The slot form's title for a new slot on that day
  ///
  /// In en, this message translates to:
  /// **'New slot · {day}'**
  String newFeeSlotOn(String day);

  /// The slot form's title for a slot of that day changed
  ///
  /// In en, this message translates to:
  /// **'Slot · {day}'**
  String feeSlotOn(String day);

  /// The slot form: removes the slot from the week, which is saved with the page's Save
  ///
  /// In en, this message translates to:
  /// **'Delete the slot'**
  String get deleteFeeSlot;

  /// The slot form: the hour the slot starts
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get feeSessionStartsAt;

  /// The slot form: the hour the slot ends
  ///
  /// In en, this message translates to:
  /// **'Ends at'**
  String get feeSessionEndsAt;

  /// The slot form: how the two hours are read
  ///
  /// In en, this message translates to:
  /// **'An end before the start runs into the next day; the same hour for both covers the whole day.'**
  String get feeSessionHoursHelp;

  /// The slot form: the slot's own price per metre of road
  ///
  /// In en, this message translates to:
  /// **'Price per metre'**
  String get feeSessionPrice;

  /// The delivery fee by hour page: a slot's price
  ///
  /// In en, this message translates to:
  /// **'{price} {currency} per metre'**
  String feeSessionPriceText(String price, String currency);

  /// The delivery fee by hour page: a slot whose start and end are the same hour
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get feeSessionAllDay;

  /// The delivery fee by hour page: a slot that ends after midnight
  ///
  /// In en, this message translates to:
  /// **'{start} – {end} (next day)'**
  String feeSessionHoursNextDay(String start, String end);

  /// The slot form: an hour was not chosen
  ///
  /// In en, this message translates to:
  /// **'Choose when it starts and when it ends'**
  String get feeSessionChooseHours;

  /// The slot form: a price the server would refuse
  ///
  /// In en, this message translates to:
  /// **'The price per metre goes from 0 to 9999'**
  String get feeSessionPriceOutOfRange;

  /// The slot form, and a slot's switch: two slots switched on cannot cover the same moment
  ///
  /// In en, this message translates to:
  /// **'These hours overlap {day}\'s slot {hours}, which is switched on: change them, or switch that slot off first.'**
  String feeSlotOverlaps(String day, String hours);

  /// The delivery fee by hour page: the week was saved
  ///
  /// In en, this message translates to:
  /// **'Delivery fee by hour saved'**
  String get deliveryFeeSessionsSaved;

  /// The delivery fee in rain page and its door on Platform settings → Delivery fee: a fixed extra while rain is forecast
  ///
  /// In en, this message translates to:
  /// **'Delivery fee in rain'**
  String get rainFee;

  /// Platform settings → Delivery fee: under the door that opens the delivery fee in rain page
  ///
  /// In en, this message translates to:
  /// **'A fixed extra while rain is forecast'**
  String get rainFeeEntryHint;

  /// The delivery fee in rain page: the banner while the rain_fee_enabled setting is off
  ///
  /// In en, this message translates to:
  /// **'Rain prices are switched off: deliveries cost the usual fee. Switch them on in Platform settings, under Delivery Fee.'**
  String get rainFeeOff;

  /// The delivery fee in rain page: the section of each zone at this hour
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get rainFeeNow;

  /// The delivery fee in rain page: under the Now section title
  ///
  /// In en, this message translates to:
  /// **'What a delivery in each zone pays for the rain at this hour'**
  String get rainFeeNowHelp;

  /// The delivery fee in rain page: under the Now section title while rain prices are switched off (the zones' extras are a preview)
  ///
  /// In en, this message translates to:
  /// **'What a delivery in each zone would pay for the rain at this hour, once rain prices are on'**
  String get rainFeeNowHelpOff;

  /// The delivery fee in rain page: no zone to show
  ///
  /// In en, this message translates to:
  /// **'No delivery zone is switched on.'**
  String get rainFeeNoZones;

  /// A zone's line: the forecast's rain at its centre this hour
  ///
  /// In en, this message translates to:
  /// **'{mm} mm of rain this hour'**
  String rainZoneMm(String mm);

  /// A zone's line: the forecast gives no rain this hour
  ///
  /// In en, this message translates to:
  /// **'No rain this hour'**
  String get rainZoneDry;

  /// A zone's line: met.no could not be read; no extra is added
  ///
  /// In en, this message translates to:
  /// **'No forecast at the moment'**
  String get rainZoneUnknown;

  /// A rain extra on the delivery fee (Arabic says it in words: a leading + sign moves in right-to-left text)
  ///
  /// In en, this message translates to:
  /// **'+{amount} {currency}'**
  String rainExtra(String amount, String currency);

  /// A zone or a level that adds nothing to the delivery fee
  ///
  /// In en, this message translates to:
  /// **'No extra'**
  String get rainNoExtra;

  /// The override's card, and the confirmation once it is applied
  ///
  /// In en, this message translates to:
  /// **'The forecast is overridden'**
  String get rainOverrideTitle;

  /// The override's card: the rain forced and the time it ends
  ///
  /// In en, this message translates to:
  /// **'Rain from {mm} mm in the hour, until {time}'**
  String rainOverrideRain(String mm, String time);

  /// The override's card: no rain forced, and the time it ends
  ///
  /// In en, this message translates to:
  /// **'No rain, until {time}'**
  String rainOverrideNoRain(String time);

  /// The override's card: the manager who set it
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String rainOverrideBy(String name);

  /// The override's card: ends it now
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get rainOverrideStop;

  /// Opens the choice of a rain level, or no rain, for a few hours
  ///
  /// In en, this message translates to:
  /// **'Override the forecast'**
  String get rainOverrideButton;

  /// The override dialog: what it does
  ///
  /// In en, this message translates to:
  /// **'For when the forecast is wrong: what you choose applies in every zone until it ends, then the forecast decides again.'**
  String get rainOverrideHelp;

  /// The override dialog: the choice that forces no rain
  ///
  /// In en, this message translates to:
  /// **'No rain'**
  String get rainOverrideNone;

  /// The override dialog: the label of the hours to choose
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get rainOverrideFor;

  /// The override dialog: how long it lasts
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String rainHours(int hours);

  /// The override dialog: forces the rain chosen
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get rainOverrideApply;

  /// The delivery fee in rain page: the section of the levels
  ///
  /// In en, this message translates to:
  /// **'Rain levels'**
  String get rainLevels;

  /// The delivery fee in rain page: how the levels work
  ///
  /// In en, this message translates to:
  /// **'The forecast\'s rain in the hour, at the centre of the customer\'s delivery zone, chooses the level: the highest one it reaches adds its amount to the delivery fee, rounded up like the rest of the fee. Below the first level nothing is added. A scheduled order pays the rain forecast for its hour.'**
  String get rainLevelsHelp;

  /// A level's line, and its choice in the override dialog
  ///
  /// In en, this message translates to:
  /// **'From {mm} mm of rain in the hour'**
  String rainLevelTitle(String mm);

  /// The delivery fee in rain page: no level
  ///
  /// In en, this message translates to:
  /// **'No level: rain adds nothing'**
  String get noRainLevels;

  /// The delivery fee in rain page: adds a level
  ///
  /// In en, this message translates to:
  /// **'Add a level'**
  String get addRainLevel;

  /// The level form's title for a new level
  ///
  /// In en, this message translates to:
  /// **'New level'**
  String get newRainLevel;

  /// The level form's title for a level changed
  ///
  /// In en, this message translates to:
  /// **'Rain level'**
  String get rainLevelEdit;

  /// The level form: removes the level, which is saved with the page's Save
  ///
  /// In en, this message translates to:
  /// **'Delete the level'**
  String get deleteRainLevel;

  /// The level form: the rain the level starts at
  ///
  /// In en, this message translates to:
  /// **'From (mm in the hour)'**
  String get rainLevelMm;

  /// The level form: a hint for choosing the amounts of rain
  ///
  /// In en, this message translates to:
  /// **'The forecast smooths showers out: more than 5 mm in an hour is rare in it.'**
  String get rainLevelMmHelp;

  /// The level form: the amount the level adds
  ///
  /// In en, this message translates to:
  /// **'Extra on delivery fee'**
  String get rainLevelExtra;

  /// The level form: an amount of rain the server would refuse
  ///
  /// In en, this message translates to:
  /// **'The rain goes from 0.1 to 100 mm'**
  String get rainLevelMmOutOfRange;

  /// The level form: an extra the server would refuse
  ///
  /// In en, this message translates to:
  /// **'The extra is a whole number from 0 to 9999'**
  String get rainLevelExtraOutOfRange;

  /// The level form: two levels cannot start at the same amount
  ///
  /// In en, this message translates to:
  /// **'Another level starts at this amount of rain'**
  String get rainLevelTaken;

  /// The delivery fee in rain page: the levels were saved
  ///
  /// In en, this message translates to:
  /// **'Rain levels saved'**
  String get rainFeeSaved;

  /// The delivery fee in rain page: the override was stopped
  ///
  /// In en, this message translates to:
  /// **'The forecast decides again'**
  String get rainOverrideStopped;

  /// The delivery fee in rain page: the forecast's credit, which its licence (CC BY 4.0) asks for
  ///
  /// In en, this message translates to:
  /// **'Weather data: MET Norway'**
  String get rainDataCredit;

  /// The platform setting rain_fee_enabled: its name
  ///
  /// In en, this message translates to:
  /// **'Rain prices'**
  String get settingRainFeeEnabledName;

  /// The platform setting rain_fee_enabled: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'While rain is forecast, a delivery costs a fixed extra'**
  String get settingRainFeeEnabledRole;

  /// The platform setting rain_fee_enabled: its how it works
  ///
  /// In en, this message translates to:
  /// **'The forecast of MET Norway, at the centre of the customer\'s delivery zone, gives each hour a rain level, whose extra is added to the delivery fee with the usual commission. Set the levels, and override the forecast when it is wrong, on the Delivery fee in rain page. Switched off, rain adds nothing, overridden or not.'**
  String get settingRainFeeEnabledHelp;

  /// The level form: a level whose extra is below a lighter rain's, or above a heavier rain's (the server refuses it too)
  ///
  /// In en, this message translates to:
  /// **'A heavier rain cannot cost less than a lighter one'**
  String get rainLevelOutOfOrder;

  /// Under an order's delivery fee: the price per metre of the hour slot it was delivered in ({price}: feeSessionPriceText)
  ///
  /// In en, this message translates to:
  /// **'Hour price: {price}'**
  String orderFeeHourPrice(String price);

  /// Under an order's delivery fee: what the rain added to it ({extra}: rainExtra)
  ///
  /// In en, this message translates to:
  /// **'Rain: {extra}'**
  String orderFeeRain(String extra);

  /// The products the shops choose from: the home's tile and the page's title
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get catalog;

  /// The catalog's search box
  ///
  /// In en, this message translates to:
  /// **'Name or barcode'**
  String get searchCatalog;

  /// No product of the catalog is verified yet
  ///
  /// In en, this message translates to:
  /// **'No verified product yet'**
  String get catalogEmpty;

  /// Under the empty catalog
  ///
  /// In en, this message translates to:
  /// **'Shops choose their products here, and each shop sets its own price. Tap + to add one.'**
  String get catalogEmptyHint;

  /// No product of the catalog has the words searched
  ///
  /// In en, this message translates to:
  /// **'No product found'**
  String get noProductsFound;

  /// The + button and the title of a new product's form
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get addProduct;

  /// The title of the form of a product of the catalog
  ///
  /// In en, this message translates to:
  /// **'Edit the product'**
  String get editProduct;

  /// The name's field in the product's form
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// Under the name's field, left empty
  ///
  /// In en, this message translates to:
  /// **'Write the product\'s name'**
  String get productNameRequired;

  /// Over the choice: by the piece or by weight
  ///
  /// In en, this message translates to:
  /// **'How it is sold'**
  String get howItIsSold;

  /// A product sold one by one
  ///
  /// In en, this message translates to:
  /// **'By the piece'**
  String get soldByPiece;

  /// A product sold by weight
  ///
  /// In en, this message translates to:
  /// **'By weight'**
  String get soldByWeight;

  /// The barcode's field in the product's form
  ///
  /// In en, this message translates to:
  /// **'Barcode (optional)'**
  String get barcodeOptional;

  /// Under the barcode's field
  ///
  /// In en, this message translates to:
  /// **'The digits under the bars'**
  String get barcodeHint;

  /// The camera at the start of a barcode's field
  ///
  /// In en, this message translates to:
  /// **'Scan the barcode with the camera'**
  String get scanBarcode;

  /// The camera could not read a barcode: Google's scanner is missing, or not downloaded yet
  ///
  /// In en, this message translates to:
  /// **'The scanner did not open. Check the internet connection and try again, or type the digits.'**
  String get scannerUnavailable;

  /// A product's barcode on its card
  ///
  /// In en, this message translates to:
  /// **'Barcode: {barcode}'**
  String barcodeIs(String barcode);

  /// After a product of the catalog is added or edited
  ///
  /// In en, this message translates to:
  /// **'Product saved'**
  String get productSaved;

  /// Where a product's photo comes from
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get selectImage;

  /// Takes the photo with the phone's camera
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// Takes a photo the phone already has
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// The title of the page that frames the photo
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get cropPhoto;

  /// The camera or the gallery failed
  ///
  /// In en, this message translates to:
  /// **'The photo could not be used. Check that the app may use the camera and your photos, then try again.'**
  String get photoNotPicked;

  /// What the customer's home shows as pictures (Restaurants, Stores...): the home's tile and the page's title
  ///
  /// In en, this message translates to:
  /// **'Kinds of places'**
  String get kinds;

  /// Over the list of the kinds of places
  ///
  /// In en, this message translates to:
  /// **'Customers see these pictures first on their home, in this order. A change shows the next time their app starts.'**
  String get kindsHint;

  /// The + button and the title of a new kind's form
  ///
  /// In en, this message translates to:
  /// **'Add a kind'**
  String get addKind;

  /// The title of a kind's form
  ///
  /// In en, this message translates to:
  /// **'Edit the kind'**
  String get editKind;

  /// After a kind of place is added or edited
  ///
  /// In en, this message translates to:
  /// **'Kind saved'**
  String get kindSaved;

  /// In a new kind's form
  ///
  /// In en, this message translates to:
  /// **'Customers do not see a new kind until you switch it on in the list.'**
  String get newKindHint;

  /// A field in the kind's form
  ///
  /// In en, this message translates to:
  /// **'Name in Arabic'**
  String get nameInArabic;

  /// A field in the kind's form
  ///
  /// In en, this message translates to:
  /// **'Name in French'**
  String get nameInFrench;

  /// A field in the kind's form
  ///
  /// In en, this message translates to:
  /// **'Name in English'**
  String get nameInEnglish;

  /// Under each name left empty in the kind's form
  ///
  /// In en, this message translates to:
  /// **'Write the name in the three languages'**
  String get kindNameRequired;

  /// Over the choice in a new kind's form: Restaurant or Store
  ///
  /// In en, this message translates to:
  /// **'Its places work like'**
  String get kindWorksLike;

  /// Under the choice in a new kind's form: Restaurant or Store
  ///
  /// In en, this message translates to:
  /// **'A restaurant sells dishes, a store sells products. You cannot change this later.'**
  String get kindWorksLikeHint;

  /// On a kind's card: its restaurants or shops
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No place yet} =1{1 place} other{{count} places}}'**
  String placesCount(int count);

  /// Over the choice of a restaurant's or a shop's kind, on its account's card
  ///
  /// In en, this message translates to:
  /// **'Kind of place'**
  String get kindOfPlace;

  /// A kind that customers do not see, in the choice of a place's kind
  ///
  /// In en, this message translates to:
  /// **'{name} (hidden)'**
  String hiddenKind(String name);

  /// After a restaurant or a shop is given another kind
  ///
  /// In en, this message translates to:
  /// **'Kind of place changed'**
  String get placeKindSaved;

  /// Order timeline: the restaurant's preferred drivers did not accept, every driver is asked
  ///
  /// In en, this message translates to:
  /// **'Offered to all the drivers'**
  String get stepOpenedToAll;

  /// Order timeline: the customer added money to find a driver (50 DZD); who did it is said under it
  ///
  /// In en, this message translates to:
  /// **'{price} added to the delivery fee'**
  String stepFeeAdded(String price);

  /// Under an order's delivery fee: the part of it the customer added to find a driver
  ///
  /// In en, this message translates to:
  /// **'Added by the customer: {price}'**
  String orderFeeAdded(String price);

  /// Order's money: the part of the delivery the restaurant pays the driver
  ///
  /// In en, this message translates to:
  /// **'Added by the restaurant for the driver'**
  String get moneyRestaurantAdded;

  /// Order's money: the part of the delivery the store pays the driver
  ///
  /// In en, this message translates to:
  /// **'Added by the store for the driver'**
  String get moneyStoreAdded;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Wait for a driver before preparing'**
  String get settingWaitForDriverBeforePreparingName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'A delivery is prepared only once a driver has accepted it'**
  String get settingWaitForDriverBeforePreparingRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'The restaurant or the store accepts the order, then the drivers are asked, and nothing is prepared until one of them accepts. When nobody accepts, the customer can add to the delivery fee, wait, or cancel for free. Switched off, a delivery can be prepared at once, and the customer can add nothing. Pickup and dine-in have no driver and never wait.'**
  String get settingWaitForDriverBeforePreparingHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Time before the customer is told'**
  String get settingNoDriverCustomerMinutesName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long the drivers are asked before the customer reads that nobody accepted'**
  String get settingNoDriverCustomerMinutesRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'After these minutes, or as soon as every driver has refused, the customer gets an alert and can add to the delivery fee, wait, or cancel for free. Each time the customer adds money, the drivers are asked again for the same time. When a restaurant asks its preferred drivers first, they get this time before all the others. The server checks every 5 minutes, so the alert can come up to 5 minutes later.'**
  String get settingNoDriverCustomerMinutesHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Most a customer can add'**
  String get settingMaxDeliveryFeeAddedName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'To one order\'s delivery fee, all the customer\'s additions together'**
  String get settingMaxDeliveryFeeAddedRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'When no driver accepts, the customer can add 20, 50 or 100 DZD, or type an amount: a multiple of 5, at least 20. The drivers are then asked again at the new fee. The platform takes its percentage on it, as on the rest of the delivery fee, and the driver gets what is left. 0 allows no addition, and so does anything below 20.'**
  String get settingMaxDeliveryFeeAddedHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Delivery opens before its hour'**
  String get settingScheduledDeliveryOpensMinutesName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long before its hour the restaurant or the store and the drivers get a delivery ordered for later'**
  String get settingScheduledDeliveryOpensMinutesRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'With 15, a delivery for 20:00 opens at 19:45: it joins the new orders of its restaurant or store, and the drivers can accept it, so that it is prepared on time. It is never marked ready before its hour. With 0 it opens at its hour, as it does while deliveries do not wait for a driver.'**
  String get settingScheduledDeliveryOpensMinutesHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Time before the order is cancelled'**
  String get settingNoDriverCancelMinutesName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long an order waits for a driver before it is cancelled by itself'**
  String get settingNoDriverCancelMinutesRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'An order no driver has accepted for this long, and so not prepared, is cancelled by itself: otherwise a driver could accept it the next morning, and it would be prepared for nobody. The customer and the restaurant or the store are told why. An order already prepared is never cancelled by itself. The minutes start again when an operator offers it again, or when a driver gives it back. 0 never cancels.'**
  String get settingNoDriverCancelMinutesHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Time between reminders'**
  String get settingStuckOrderReminderMinutesName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How often whoever has a late order is reminded of it'**
  String get settingStuckOrderReminderMinutesRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'When a restaurant, a store or a driver takes too long (no answer, not started, not marked ready, not delivered), they are reminded after this many minutes, then each time the same minutes pass. Operators are reminded the same way of an order waiting to be verified. The server checks every five minutes, so a reminder can come up to five minutes later.'**
  String get settingStuckOrderReminderMinutesHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Number of reminders'**
  String get settingStuckOrderMaxRemindersName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How many reminders before the operators are alerted'**
  String get settingStuckOrderMaxRemindersRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'After this many reminders with nothing done, the operators are alerted and the order shows among their problem orders. 0 goes to the operators without reminding first.'**
  String get settingStuckOrderMaxRemindersHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Time between operator alerts'**
  String get settingStuckOrderOperatorMinutesName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long before the operators are alerted, and alerted again'**
  String get settingStuckOrderOperatorMinutesRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'Once the reminders are over, the operators are alerted after this many minutes, then each time they pass, so they can call or cancel the order.'**
  String get settingStuckOrderOperatorMinutesHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Number of operator alerts'**
  String get settingStuckOrderMaxOperatorAlertsName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How many times the operators are alerted of a late order'**
  String get settingStuckOrderMaxOperatorAlertsRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'After the last alert, an order nobody verified or answered is cancelled by itself. Once a restaurant or store has accepted an order, it never is: it stays among the problem orders until someone ends it. With 0, no alert is sent and the operators do not see the late order.'**
  String get settingStuckOrderMaxOperatorAlertsHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Time before cancelling'**
  String get settingStuckOrderCancelMinutesName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long after the last alert an unanswered order is cancelled'**
  String get settingStuckOrderCancelMinutesRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'Only an order nobody verified or answered is cancelled by itself. The customer is told why, and the restaurant or store is told if the order had reached it. Once accepted, an order is never cancelled by itself: an operator decides. 0 never cancels.'**
  String get settingStuckOrderCancelMinutesHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Restaurants and stores add for the driver'**
  String get settingRestaurantAddsForDriverName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'A restaurant or a store can pay the driver a part of the delivery'**
  String get settingRestaurantAddsForDriverRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'In its profile, each one writes how much it adds for the driver, by the price of the order, and it can change the amount of an order as it accepts it. The customer pays the same: the driver hands the restaurant or the store that much less. The platform takes its percentage of the delivery on it too. Switched off, nothing is added to the new orders, and the amounts written are kept for the day you switch it on again.'**
  String get settingRestaurantAddsForDriverHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Most a restaurant or a store can add'**
  String get settingMaxRestaurantAddsForDriverName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The highest amount for one order'**
  String get settingMaxRestaurantAddsForDriverRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'It limits the amounts written in the profile and the one typed as an order is accepted. Whatever it is, a restaurant or a store never adds more than the price of what was ordered. 0 allows nothing.'**
  String get settingMaxRestaurantAddsForDriverHelp;

  /// Setting: its name
  ///
  /// In en, this message translates to:
  /// **'Most reminders to the operators'**
  String get settingMaxNoDriverRemindersName;

  /// Setting: what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How many times the operators are reminded of one order no driver takes'**
  String get settingMaxNoDriverRemindersRole;

  /// Setting: how it works
  ///
  /// In en, this message translates to:
  /// **'After the first alert, the operators are reminded of an order that still waits, at most this many times. Offering it to the drivers again starts the count over. 0 sets no limit.'**
  String get settingMaxNoDriverRemindersHelp;

  /// The home's tile and the title of the page that hides restaurants and stores from customers
  ///
  /// In en, this message translates to:
  /// **'Restaurants & Stores'**
  String get placesTitle;

  /// Over the list of the places to hide or show
  ///
  /// In en, this message translates to:
  /// **'Switch a place off to hide it from customers: they can\'t find it or order from it. Orders already placed carry on, and its own app keeps working.'**
  String get placesHint;

  /// A place customers find, on its card
  ///
  /// In en, this message translates to:
  /// **'Shown to customers'**
  String get placeShown;

  /// A place the manager hid, on its card
  ///
  /// In en, this message translates to:
  /// **'Hidden from customers'**
  String get placeHidden;

  /// The question before a place is hidden
  ///
  /// In en, this message translates to:
  /// **'Hide {name} from customers?'**
  String hidePlaceQuestion(String name);

  /// The question before a hidden place is shown again
  ///
  /// In en, this message translates to:
  /// **'Show {name} to customers again?'**
  String showPlaceQuestion(String name);

  /// In the question before a place is hidden
  ///
  /// In en, this message translates to:
  /// **'Customers won\'t find it or be able to order from it. Orders already placed carry on, and its own app keeps working.'**
  String get hidePlaceExplained;

  /// In the question before a hidden place is shown again
  ///
  /// In en, this message translates to:
  /// **'Customers will find it and can order from it again.'**
  String get showPlaceExplained;

  /// A switch in the question: the owner gets a notification
  ///
  /// In en, this message translates to:
  /// **'Tell the owner'**
  String get tellPlaceOwner;

  /// Under the switch that tells the owner
  ///
  /// In en, this message translates to:
  /// **'They get a notification on their phone.'**
  String get tellPlaceOwnerHint;

  /// The field of the manager's own words in the notification
  ///
  /// In en, this message translates to:
  /// **'Message to the owner (optional)'**
  String get placeOwnerMessage;

  /// The button that hides a place from customers
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hidePlace;

  /// The button that shows a hidden place to customers again
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showPlace;

  /// Home door and title of the page where the manager sets each other app Online, Offline or Preview
  ///
  /// In en, this message translates to:
  /// **'Apps status'**
  String get appsStatus;

  /// What each status of the apps means
  ///
  /// In en, this message translates to:
  /// **'Online: the app works as usual. Offline: it shows only a message, while you make changes. Preview: everything can be seen, nothing can be changed or ordered.'**
  String get appsStatusHelp;

  /// Row that sets the five apps at once
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get allApps;

  /// An app works as usual
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get appStatusOnline;

  /// An app shows only a message
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get appStatusOffline;

  /// An app shows everything and sends nothing
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get appStatusPreview;

  /// Field: what the apps set Offline show under their sentence
  ///
  /// In en, this message translates to:
  /// **'Message on the Offline screen'**
  String get offlineNote;

  /// Help under the Offline message field
  ///
  /// In en, this message translates to:
  /// **'Optional: why, and when the apps come back.'**
  String get offlineNoteHelp;

  /// Warning on the apps status page
  ///
  /// In en, this message translates to:
  /// **'Orders in progress: {count}. They will not move while an app is not Online.'**
  String ordersInProgressWarning(int count);

  /// Asked before an app leaves Online while orders are in progress
  ///
  /// In en, this message translates to:
  /// **'Stop the orders in progress?'**
  String get appsStatusConfirmTitle;

  /// Confirmation once the apps status is saved
  ///
  /// In en, this message translates to:
  /// **'Apps status saved'**
  String get appsStatusSaved;

  /// The categories of the shops' products: the page's title, and the icon on the catalog
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get storeCategories;

  /// Over the list of the categories
  ///
  /// In en, this message translates to:
  /// **'Stores put their products in these categories. Customers see them in this order.'**
  String get storeCategoriesHint;

  /// The + button and the title of a new category's form
  ///
  /// In en, this message translates to:
  /// **'Add a category'**
  String get addCategory;

  /// The title of a category's form
  ///
  /// In en, this message translates to:
  /// **'Edit the category'**
  String get editCategory;

  /// After a category is added or edited
  ///
  /// In en, this message translates to:
  /// **'Category saved'**
  String get categorySaved;

  /// After a category is deleted
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categoryDeleted;

  /// The button in a category's form, and the title of its question
  ///
  /// In en, this message translates to:
  /// **'Delete the category'**
  String get deleteCategory;

  /// Asked before a category is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete the category “{name}”?'**
  String deleteCategoryQuestion(String name);

  /// On a category's card: the catalog's products in it
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No product in the catalog} =1{1 product in the catalog} other{{count} products in the catalog}}'**
  String productsInCatalog(int count);

  /// Over the kinds of stores to tick in a category's form
  ///
  /// In en, this message translates to:
  /// **'Which kinds of stores use it'**
  String get whichStores;

  /// Under the kinds of stores to tick in a category's form
  ///
  /// In en, this message translates to:
  /// **'A store chooses a kind to see its categories, and can use every one. Tick none for one that all stores use.'**
  String get whichStoresHint;

  /// A category that every kind of store uses
  ///
  /// In en, this message translates to:
  /// **'All stores'**
  String get allStores;

  /// The catalog's filter by category
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// The list before the categories: it shows the categories of one kind of store, or all of them
  ///
  /// In en, this message translates to:
  /// **'Kind of store'**
  String get kindOfStore;

  /// The catalog's filter, and the card of a product not sorted yet
  ///
  /// In en, this message translates to:
  /// **'Without a category'**
  String get withoutCategory;

  /// The field in the form of a product of the catalog
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get storeCategory;

  /// Under the category's field, left empty
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get storeCategoryRequired;

  /// On a restaurant's card: a tap opens its menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get placeMenu;

  /// Over a list of categories, dishes or options
  ///
  /// In en, this message translates to:
  /// **'Customers see them in this order: drag one by its handle.'**
  String get menuOrderHint;

  /// A restaurant's menu without a category
  ///
  /// In en, this message translates to:
  /// **'No category yet. Tap + to add the first one.'**
  String get menuEmpty;

  /// Under a category's name: its dishes, and how many can be ordered
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No dish yet} =1{1 dish, {available} available} other{{count} dishes, {available} available}}'**
  String categoryDishes(int count, int available);

  /// A menu category's form
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// Under an empty category name
  ///
  /// In en, this message translates to:
  /// **'Write the category\'s name'**
  String get categoryNameRequired;

  /// The switch of a menu category
  ///
  /// In en, this message translates to:
  /// **'Shown to customers'**
  String get categoryShown;

  /// A category without a dish
  ///
  /// In en, this message translates to:
  /// **'No dish yet. Tap + to add the first one.'**
  String get categoryEmpty;

  /// The title of a new dish's form
  ///
  /// In en, this message translates to:
  /// **'Add a dish'**
  String get addDish;

  /// The title of a dish's form
  ///
  /// In en, this message translates to:
  /// **'Edit the dish'**
  String get editDish;

  /// The button that deletes a dish
  ///
  /// In en, this message translates to:
  /// **'Delete the dish'**
  String get deleteDish;

  /// Said once a dish is saved
  ///
  /// In en, this message translates to:
  /// **'Dish saved'**
  String get dishSaved;

  /// Said once a dish is deleted
  ///
  /// In en, this message translates to:
  /// **'Dish deleted'**
  String get dishDeleted;

  /// Asked before a dish or a product is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? Customers will no longer see it. Past orders keep it.'**
  String deleteItemQuestion(String name);

  /// A dish's form
  ///
  /// In en, this message translates to:
  /// **'Dish name'**
  String get dishName;

  /// Under an empty dish name
  ///
  /// In en, this message translates to:
  /// **'Write the dish\'s name'**
  String get dishNameRequired;

  /// Under the price of a dish or a product, empty or out of range
  ///
  /// In en, this message translates to:
  /// **'Write a whole price, from 1 to 99999'**
  String get wholePriceRequired;

  /// A dish's form
  ///
  /// In en, this message translates to:
  /// **'Preparation time (minutes)'**
  String get preparationMinutes;

  /// Under a dish's preparation time, empty or out of range
  ///
  /// In en, this message translates to:
  /// **'Write the minutes, from 1 to 300'**
  String get preparationMinutesRequired;

  /// Other words a customer finds a dish by
  ///
  /// In en, this message translates to:
  /// **'Search words'**
  String get searchWords;

  /// Under the search words of a dish
  ///
  /// In en, this message translates to:
  /// **'Other ways customers write it: “pitza” for pizza'**
  String get searchWordsHint;

  /// The + beside the search words
  ///
  /// In en, this message translates to:
  /// **'Add the word'**
  String get addSearchWord;

  /// A dish's form
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// The + beside the ingredients
  ///
  /// In en, this message translates to:
  /// **'Add the ingredient'**
  String get addIngredient;

  /// The switch of a dish or a product
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get itemAvailable;

  /// Saves a new dish or product, then empties the form for the next one
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get saveAndAddAnother;

  /// A restaurant's options, the page and the field of a dish's form
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get menuOptions;

  /// On the list the options are ticked in
  ///
  /// In en, this message translates to:
  /// **'Choose this dish\'s options'**
  String get chooseDishOptions;

  /// Over the ticked options
  ///
  /// In en, this message translates to:
  /// **'How the dish comes with each option'**
  String get dishOptionsCaption;

  /// The first box of a dish's list of options: ticks them all, or none
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// On a dish's form when the restaurant has no option
  ///
  /// In en, this message translates to:
  /// **'No options yet: add them from the menu page, with the options icon at the top'**
  String get noOptionsYet;

  /// The dish comes without this option
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get optionNo;

  /// The dish comes with this option
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get optionNormal;

  /// The dish comes with more of this option
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get optionExtra;

  /// The Options page without an option
  ///
  /// In en, this message translates to:
  /// **'No options yet. Add the ones the dishes can take, like Onions or Olives, then tick them on each dish.'**
  String get optionsEmpty;

  /// Under an option's name
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{On no dish yet} =1{On 1 dish} other{On {count} dishes}}'**
  String optionUsedBy(int count);

  /// The title of the question before an option is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete the option'**
  String get deleteOption;

  /// Asked before an option is deleted
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Delete {name}?} =1{Delete {name}? It leaves the dish that has it.} other{Delete {name}? It leaves the {count} dishes that have it.}}'**
  String deleteOptionQuestion(String name, int count);

  /// The title of the dialog that renames an option
  ///
  /// In en, this message translates to:
  /// **'Rename the option'**
  String get renameOption;

  /// The field that adds or renames an option
  ///
  /// In en, this message translates to:
  /// **'Option name'**
  String get optionName;

  /// The + of the Options page
  ///
  /// In en, this message translates to:
  /// **'Add the option'**
  String get addOption;

  /// What the manager writes to a place's owner
  ///
  /// In en, this message translates to:
  /// **'Message to the owner'**
  String get ownerMessage;

  /// Under an empty message to the owner
  ///
  /// In en, this message translates to:
  /// **'Write the message'**
  String get ownerMessageRequired;

  /// Sends the message to the owner
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendMessage;

  /// Said once the owner's notification is sent
  ///
  /// In en, this message translates to:
  /// **'Message sent to the owner'**
  String get ownerTold;

  /// The products of a store without a category
  ///
  /// In en, this message translates to:
  /// **'Other products'**
  String get otherProducts;

  /// A product sold by weight: the weight its price pays for
  ///
  /// In en, this message translates to:
  /// **'Weight sold'**
  String get weightSold;

  /// A weight that is not one of the buttons
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherWeight;

  /// The field of a weight a product is sold by, other than those offered
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get itemWeight;

  /// Under the weights
  ///
  /// In en, this message translates to:
  /// **'A customer can take it several times: 3 × 500 g is 1.5 kg.'**
  String get weightSoldHint;

  /// Over the catalog's products that match the name typed
  ///
  /// In en, this message translates to:
  /// **'From the catalog'**
  String get fromTheCatalog;

  /// Under the name of a product taken from the catalog
  ///
  /// In en, this message translates to:
  /// **'Chosen from the catalog'**
  String get chosenFromCatalog;

  /// Under a barcode the catalog does not have
  ///
  /// In en, this message translates to:
  /// **'Not in the catalog. Write its name: the barcode is kept with the product.'**
  String get barcodeUnknown;

  /// The cross in a product's name
  ///
  /// In en, this message translates to:
  /// **'Clear the name'**
  String get clearName;

  /// On a product's form, with Retry
  ///
  /// In en, this message translates to:
  /// **'The categories could not be loaded'**
  String get categoriesNotRead;

  /// The button that deletes a store's product
  ///
  /// In en, this message translates to:
  /// **'Delete the product'**
  String get deleteProduct;

  /// Said once a store's product is deleted
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get productDeleted;

  /// A weight under a kilogram
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String gramsAmount(int grams);

  /// A weight in kilograms: 1, 1.5
  ///
  /// In en, this message translates to:
  /// **'{kilograms} kg'**
  String kilogramsAmount(double kilograms);

  /// What a kilogram costs at the price of the weight sold
  ///
  /// In en, this message translates to:
  /// **'{price} {currency} per kg'**
  String pricePerKg(int price, String currency);

  /// The price of a product sold by the piece
  ///
  /// In en, this message translates to:
  /// **'Price of one piece'**
  String get priceOfOnePiece;

  /// The price of a product sold by weight
  ///
  /// In en, this message translates to:
  /// **'Price of {weight}'**
  String priceOfWeight(String weight);

  /// A store without a product
  ///
  /// In en, this message translates to:
  /// **'No product yet. Tap + to add the first one.'**
  String get noProductsYet;

  /// The search over a store's products
  ///
  /// In en, this message translates to:
  /// **'Search for a product'**
  String get searchProducts;

  /// On the card of a menu category customers do not see
  ///
  /// In en, this message translates to:
  /// **'Hidden from customers'**
  String get categoryHidden;

  /// On the card of a dish or a product that cannot be ordered
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get itemUnavailable;

  /// The platform setting missing_item_answer_minutes: its name
  ///
  /// In en, this message translates to:
  /// **'Time to answer'**
  String get settingMissingItemAnswerMinutesName;

  /// The platform setting missing_item_answer_minutes: its what it is for, in a line
  ///
  /// In en, this message translates to:
  /// **'How long a customer has to answer when the restaurant does not have a dish'**
  String get settingMissingItemAnswerMinutesRole;

  /// The platform setting missing_item_answer_minutes: its how it works
  ///
  /// In en, this message translates to:
  /// **'When a restaurant does not have a dish, its customer is asked: continue without the unavailable items, choose items again or cancel. With no answer after this many minutes, the order is cancelled and both are told. A customer who chooses items again gets these minutes again, at most twice in all. The server checks every five minutes, so a cancellation can come up to five minutes later. A store does not ask: its customer chose at checkout.'**
  String get settingMissingItemAnswerMinutesHelp;

  /// The bank's history: a driver's payment to a restaurant or a store whose account is deleted; the manager answers it
  ///
  /// In en, this message translates to:
  /// **'Paid to {place}, whose account is deleted'**
  String paidToDeletedPlace(String place);

  /// Question before the manager confirms a driver's payment to a restaurant or a store whose account is deleted
  ///
  /// In en, this message translates to:
  /// **'{place} deleted its account. Did it receive {amount} from {payer}?'**
  String confirmPaymentToDeletedPlace(String place, String amount, String payer);

  /// Said by a screen reader for the number on the Bank button
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment to confirm} other{{count} payments to confirm}}'**
  String paymentsWaiting(int count);

  /// The name of the app's alerts in the phone's settings
  ///
  /// In en, this message translates to:
  /// **'Payments and messages'**
  String get alertCategoryPayments;

  /// What the app's alerts are, in the phone's settings
  ///
  /// In en, this message translates to:
  /// **'Payments to confirm and people\'s messages'**
  String get alertCategoryPaymentsDescription;

  /// The hint of the search on the platform settings page
  ///
  /// In en, this message translates to:
  /// **'Search a setting'**
  String get searchSettings;

  /// A topic of the platform settings page
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get settingsTopicCommissions;

  /// A topic of the platform settings page
  ///
  /// In en, this message translates to:
  /// **'Distances & maps'**
  String get settingsTopicDistances;

  /// A topic of the platform settings page
  ///
  /// In en, this message translates to:
  /// **'Offers & loyalty'**
  String get settingsTopicOffers;

  /// A topic of the platform settings page
  ///
  /// In en, this message translates to:
  /// **'Contact & links'**
  String get settingsTopicContact;

  /// A topic of the platform settings page
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsTopicGeneral;

  /// A section of a topic of the platform settings: the two global commissions
  ///
  /// In en, this message translates to:
  /// **'For everyone'**
  String get settingsSectionForEveryone;

  /// A section of a topic of the platform settings: the commissions agreed with one restaurant, store or driver
  ///
  /// In en, this message translates to:
  /// **'Agreed rates'**
  String get settingsSectionAgreed;

  /// A section of a topic of the platform settings: what makes the delivery fee
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get settingsSectionPrice;

  /// A section of a topic of the platform settings: the delivery fee at chosen hours
  ///
  /// In en, this message translates to:
  /// **'By hour'**
  String get settingsSectionByHour;

  /// A section of a topic of the platform settings: the delivery fee while rain is forecast
  ///
  /// In en, this message translates to:
  /// **'In the rain'**
  String get settingsSectionRain;

  /// A section of a topic of the platform settings: the drivers at work
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get settingsSectionDeliveries;

  /// A section of a topic of the platform settings: an order no driver has accepted yet
  ///
  /// In en, this message translates to:
  /// **'Finding a driver'**
  String get settingsSectionFindingDriver;

  /// A section of a topic of the platform settings: what the customer and the restaurant or store can add
  ///
  /// In en, this message translates to:
  /// **'Extra money'**
  String get settingsSectionExtraForDriver;

  /// A section of a topic of the platform settings: the bonus an operator gives a driver
  ///
  /// In en, this message translates to:
  /// **'Platform bonus'**
  String get settingsSectionBonus;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get settingsSectionNewCustomers;

  /// A section of a topic of the platform settings: their name and phone
  ///
  /// In en, this message translates to:
  /// **'Customer\'s details'**
  String get settingsSectionCustomerDetails;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Order size'**
  String get settingsSectionOrderSize;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Orders for later'**
  String get settingsSectionScheduled;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Missing dish'**
  String get settingsSectionMissingDish;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Late orders'**
  String get settingsSectionLate;

  /// A section of a topic of the platform settings: deliveries, search and zones
  ///
  /// In en, this message translates to:
  /// **'How far'**
  String get settingsSectionHowFar;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get settingsSectionNoRoute;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get settingsSectionMap;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Road distances (Mapbox)'**
  String get settingsSectionRoads;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Loyalty points'**
  String get settingsSectionLoyalty;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Birthday gift'**
  String get settingsSectionBirthday;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Coupons on one order'**
  String get settingsSectionCoupons;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get settingsSectionBestSellers;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get settingsSectionContactDetails;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Legal pages'**
  String get settingsSectionLegal;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Customer app download'**
  String get settingsSectionDownload;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Codes by e-mail'**
  String get settingsSectionCodes;

  /// A section of a topic of the platform settings
  ///
  /// In en, this message translates to:
  /// **'Customer accounts'**
  String get settingsSectionCustomerAccounts;

  /// A section of a topic of the platform settings: the currency and the time zone
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get settingsSectionCountry;

  /// A section of a topic of the platform settings: the settings added on the server since this app
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get settingsSectionOther;

  /// A minimum or maximum delivery fee of 0: there is none
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingNone;

  /// A time before cancelling of 0: never cancelled
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get settingNever;

  /// A number of reminders of 0: there is no limit
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get settingNoLimit;

  /// The unit of a speed, after the number
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get kmPerHourAbbr;

  /// The unit of a time in seconds, after the number
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get secondsAbbr;

  /// The unit of a time in days, after the number
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String daysUnit(num count);

  /// Under a setting whose value is not a number
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get enterNumber;

  /// Under the redemption tiers when they cannot be read
  ///
  /// In en, this message translates to:
  /// **'Enter whole numbers separated by commas, for example 100, 200, 500'**
  String get enterPointAmounts;

  /// A platform setting's name
  ///
  /// In en, this message translates to:
  /// **'Google Play link'**
  String get settingGooglePlayUrlName;

  /// What the setting is for, in a line
  ///
  /// In en, this message translates to:
  /// **'The customer app on Google Play'**
  String get settingGooglePlayUrlRole;

  /// How the setting works
  ///
  /// In en, this message translates to:
  /// **'The page of the customer app on Google Play. Once it is set, the website\'s home page shows a Google Play button. Leave it empty until the app is published, so no one is sent to a page that does not exist.'**
  String get settingGooglePlayUrlHelp;

  /// A platform setting's name
  ///
  /// In en, this message translates to:
  /// **'Customer app file (APK)'**
  String get settingCustomerApkPathName;

  /// What the setting is for, in a line
  ///
  /// In en, this message translates to:
  /// **'What the website\'s download button and the app\'s update button download'**
  String get settingCustomerApkPathRole;

  /// How the setting works
  ///
  /// In en, this message translates to:
  /// **'Where the customer app\'s file is on the server, for example downloads/Hanya.apk: only a file of the downloads folder is accepted, and visitors save it under that name. The website shows its download button once the file is there.'**
  String get settingCustomerApkPathHelp;

  /// A group of doors on the manager's home
  ///
  /// In en, this message translates to:
  /// **'Daily work'**
  String get homeDailyWork;

  /// A group of doors on the manager's home
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get homeOffers;

  /// A group of doors on the manager's home
  ///
  /// In en, this message translates to:
  /// **'Places & products'**
  String get homePlaces;

  /// A group of doors on the manager's home
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get homePlatform;

  /// A group of doors on the manager's home
  ///
  /// In en, this message translates to:
  /// **'My app'**
  String get homeMyApp;

  /// The form of a dish or a product: what one weighs, while the manager does not limit what a driver carries
  ///
  /// In en, this message translates to:
  /// **'Total packed weight (optional)'**
  String get itemWeightOptional;

  /// The form of a dish or a product: what one weighs, while the manager limits what a driver carries
  ///
  /// In en, this message translates to:
  /// **'Total weight with packaging'**
  String get itemTotalWeight;

  /// The form of a dish or a product: the weight is missing or out of bounds
  ///
  /// In en, this message translates to:
  /// **'Write a weight from 1 g to {kilograms} kg'**
  String itemWeightInvalid(int kilograms);

  /// The unit after a number of kilograms
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kilogramsAbbr;

  /// The unit after a number of grams
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramsAbbr;

  /// A section of a topic of the platform settings: what a driver can carry in one order
  ///
  /// In en, this message translates to:
  /// **'Weight of an order'**
  String get settingsSectionWeight;

  /// A platform setting's name
  ///
  /// In en, this message translates to:
  /// **'Limit what a driver carries'**
  String get settingWeightLimitEnabledName;

  /// What the setting is for, in a line
  ///
  /// In en, this message translates to:
  /// **'A delivery goes only to the drivers who can carry its weight'**
  String get settingWeightLimitEnabledRole;

  /// How the setting works
  ///
  /// In en, this message translates to:
  /// **'Each dish and product has a weight, and each driver the most they can carry in one order. Only the drivers who can carry an order are notified of it, see it and can accept it. One too heavy for every driver available is not placed, and the customer is told why. A new or edited dish or product then needs its weight: a Restaurant or Store app not updated yet cannot add one. The limits on the number of dishes and products count for pickup and dine-in only. Switched off, every driver is offered every order.'**
  String get settingWeightLimitEnabledHelp;

  /// A platform setting's name
  ///
  /// In en, this message translates to:
  /// **'The most a driver carries'**
  String get settingDefaultDriverMaxWeightKgName;

  /// What the setting is for, in a line
  ///
  /// In en, this message translates to:
  /// **'In one order, for a driver without a limit of their own'**
  String get settingDefaultDriverMaxWeightKgRole;

  /// How the setting works
  ///
  /// In en, this message translates to:
  /// **'The heaviest order offered to a driver you gave no limit of their own, in kilograms. Those who drive a car can have more: write it for each of them in the drivers\' weight limits. Each order counts alone: a driver with three orders may carry three times as much.'**
  String get settingDefaultDriverMaxWeightKgHelp;

  /// A platform setting's name
  ///
  /// In en, this message translates to:
  /// **'Weight of an item without one'**
  String get settingDefaultItemWeightGramsName;

  /// What the setting is for, in a line
  ///
  /// In en, this message translates to:
  /// **'What a dish or a product counts for until its weight is written'**
  String get settingDefaultItemWeightGramsRole;

  /// How the setting works
  ///
  /// In en, this message translates to:
  /// **'The dishes and products added before the weights have none. Each counts for this many grams until its restaurant, its store or you write its own. A product sold by weight always counts for the weight it is sold in.'**
  String get settingDefaultItemWeightGramsHelp;

  /// The page of the most each driver can carry in one order, and its door in the platform settings
  ///
  /// In en, this message translates to:
  /// **'Drivers\' weight limits'**
  String get driverWeightLimits;

  /// Under the door of the drivers' weight limits
  ///
  /// In en, this message translates to:
  /// **'What each one can carry: on a scooter, in a car…'**
  String get driverWeightLimitsEntryHint;

  /// At the top of the drivers' weight limits
  ///
  /// In en, this message translates to:
  /// **'An order heavier than a driver\'s limit is not offered to them. A driver without a limit of their own has the general one. The limits count while \"Limit what a driver carries\" is on.'**
  String get driverWeightLimitsHelp;

  /// Drivers' weight limits: the driver has the general one
  ///
  /// In en, this message translates to:
  /// **'General limit · {kg} kg'**
  String weightLimitGeneral(String kg);

  /// Drivers' weight limits: the one the manager gave the driver
  ///
  /// In en, this message translates to:
  /// **'Own limit · {kg} kg'**
  String weightLimitOwn(String kg);

  /// A driver's weight limit: the switch that gives them the general one
  ///
  /// In en, this message translates to:
  /// **'Use the general limit ({kg} kg)'**
  String useGeneralWeightLimit(String kg);

  /// A driver's weight limit: the field
  ///
  /// In en, this message translates to:
  /// **'Most in one order (kg)'**
  String get weightLimitLabel;

  /// A driver's weight limit: what was typed is refused
  ///
  /// In en, this message translates to:
  /// **'Enter whole kilograms, from 1 to 1000'**
  String get weightLimitInvalid;

  /// A restaurant's ingredients, while it has none
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet. Add the ones the dishes are made with, like Tomato or Chicken, then tick them on each dish.'**
  String get ingredientsEmpty;

  /// The box of a new ingredient, or of its new name
  ///
  /// In en, this message translates to:
  /// **'Ingredient name'**
  String get ingredientName;

  /// The title of the dialog that renames an ingredient
  ///
  /// In en, this message translates to:
  /// **'Rename the ingredient'**
  String get renameIngredient;

  /// Deletes an ingredient of a restaurant, and the title of the question before
  ///
  /// In en, this message translates to:
  /// **'Delete the ingredient'**
  String get deleteIngredient;

  /// The question before deleting an ingredient, with how many dishes have it
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Delete {name}?} =1{Delete {name}? It leaves the dish that has it.} other{Delete {name}? It leaves the {count} dishes that have it.}}'**
  String deleteIngredientQuestion(String name, int count);

  /// Under the name of an ingredient switched off, beside how many dishes have it
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Unavailable: this dish cannot be ordered} other{Unavailable: these dishes cannot be ordered}}'**
  String ingredientOff(int count);

  /// What the closed list of ingredients says on a dish's form
  ///
  /// In en, this message translates to:
  /// **'Choose this dish\'s ingredients'**
  String get chooseDishIngredients;

  /// A dish's form, while the restaurant has no ingredients: where they are written
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet: add them from the menu page, with the ingredients icon at the top'**
  String get noIngredientsYet;

  /// On a dish customers cannot order, because its restaurant switched off some of its ingredients: their names
  ///
  /// In en, this message translates to:
  /// **'Unavailable, missing: {names}'**
  String dishMissing(String names);

  /// The home's button and the page of the conversations with the people of the other apps
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// Said by a screen reader for the number on the Messages button and on a conversation
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread message} other{{count} unread messages}}'**
  String unreadMessages(int count);

  /// The messages page, or a conversation, with nothing in it
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get messagesEmpty;

  /// The field where a message is typed
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get writeMessage;

  /// Under the field where the manager types a message: the law asks for people's consent before any offer (law 18-05, articles 31 and 40)
  ///
  /// In en, this message translates to:
  /// **'Service news only, no offers'**
  String get messageNewsOnly;

  /// The button and the page to write to one person or to everyone of an app
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// New message: over the choice of who gets it
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get messageTo;

  /// New message: opens the search of the one person to write to
  ///
  /// In en, this message translates to:
  /// **'One person'**
  String get onePerson;

  /// The title of the search of the one person to write to
  ///
  /// In en, this message translates to:
  /// **'Choose a person'**
  String get choosePerson;

  /// The search of a person: nothing matches
  ///
  /// In en, this message translates to:
  /// **'No one found'**
  String get noPersonFound;

  /// New message: everyone in the Customer app
  ///
  /// In en, this message translates to:
  /// **'All customers'**
  String get allCustomers;

  /// New message: everyone in the Driver app
  ///
  /// In en, this message translates to:
  /// **'All drivers'**
  String get allDrivers;

  /// New message: everyone in the Restaurant app
  ///
  /// In en, this message translates to:
  /// **'All restaurants'**
  String get allRestaurants;

  /// New message: everyone in the Operator app
  ///
  /// In en, this message translates to:
  /// **'All operators'**
  String get allOperators;

  /// The question before a message goes to everyone of an app
  ///
  /// In en, this message translates to:
  /// **'Send this message?'**
  String get sendMessageQuestion;

  /// Under the question before a message goes to everyone of an app
  ///
  /// In en, this message translates to:
  /// **'It cannot be taken back.'**
  String get messageCannotBeTakenBack;

  /// Once a message went to everyone of an app
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get messageSent;

  /// The question on leaving the new message page with words typed
  ///
  /// In en, this message translates to:
  /// **'Leave without sending this message?'**
  String get leaveUnsentQuestion;

  /// Choosing a person to write to: the restaurants alone
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// Choosing a person to write to: the stores alone
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get stores;

  /// Choosing a person to write to: the operators alone
  ///
  /// In en, this message translates to:
  /// **'Operators'**
  String get operators;

  /// A product of the catalog a person has compared with the real one: a filter, its status
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get productVerified;

  /// A product of the catalog that came from a file, and that nobody has compared with the real one
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get productNotVerified;

  /// A product of the catalog a person has seen, without writing everything yet
  ///
  /// In en, this message translates to:
  /// **'To finish'**
  String get productToFinish;

  /// A product taken off the catalog
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get productRemoved;

  /// The catalog's filter: the products without a photo
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get withoutPhoto;

  /// The catalog's filter: the products without a brand
  ///
  /// In en, this message translates to:
  /// **'No brand'**
  String get withoutBrand;

  /// The catalog's filter: the products without a size
  ///
  /// In en, this message translates to:
  /// **'No size'**
  String get withoutSize;

  /// In the place of a product's name nobody has written yet
  ///
  /// In en, this message translates to:
  /// **'Without a name'**
  String get withoutName;

  /// Under the name's field in the product's form
  ///
  /// In en, this message translates to:
  /// **'As printed on the package'**
  String get productNameHint;

  /// The brand's field in the product's form
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get brandOptional;

  /// The field of a package's size, 500 g or 6 x 33 cl, in the product's form
  ///
  /// In en, this message translates to:
  /// **'Size (optional)'**
  String get sizeOptional;

  /// A field of the product's form
  ///
  /// In en, this message translates to:
  /// **'Name in Arabic (optional)'**
  String get nameInArabicOptional;

  /// Under the size in the product's form: the name, the brand and the size on one line
  ///
  /// In en, this message translates to:
  /// **'Customers will read: {label}'**
  String customersWillRead(String label);

  /// Under a field just changed: what it said
  ///
  /// In en, this message translates to:
  /// **'Before: {value}'**
  String valueBefore(String value);

  /// Under the barcode's field
  ///
  /// In en, this message translates to:
  /// **'This barcode is not right: check its digits'**
  String get barcodeNotRight;

  /// Under the barcode's field: a code a shop's scale prints
  ///
  /// In en, this message translates to:
  /// **'A shop prints this code for itself: leave the barcode empty'**
  String get barcodeOfOneShop;

  /// Over the reasons, for a product being taken off the catalog
  ///
  /// In en, this message translates to:
  /// **'Why take it off the catalog?'**
  String get whyTakeItOff;

  /// A reason to take a product off the catalog: what is written of it is false
  ///
  /// In en, this message translates to:
  /// **'Wrong record'**
  String get removalWrong;

  /// A reason to take a product off the catalog
  ///
  /// In en, this message translates to:
  /// **'No longer sold'**
  String get removalNotSold;

  /// A reason to take a product off the catalog: it is in it twice
  ///
  /// In en, this message translates to:
  /// **'Listed twice'**
  String get removalDuplicate;

  /// Under the reasons when none is chosen
  ///
  /// In en, this message translates to:
  /// **'Choose a reason'**
  String get removalRequired;

  /// The file a product of the catalog came from
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String productSource(String source);

  /// A source of the catalog: the manager's own list of products
  ///
  /// In en, this message translates to:
  /// **'Stock list'**
  String get stockList;

  /// A source of the catalog: the products a person typed
  ///
  /// In en, this message translates to:
  /// **'Typed by hand'**
  String get typedByHand;

  /// The day a person compared a product of the catalog with the real one
  ///
  /// In en, this message translates to:
  /// **'Verified on {day}'**
  String verifiedOn(String day);

  /// The page that reads barcodes in a shop, and the button and the door that open it
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// The button that lights the phone's lamp while scanning
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get torch;

  /// The button and the title of the small window where the digits of a barcode are typed
  ///
  /// In en, this message translates to:
  /// **'Type the digits'**
  String get typeDigits;

  /// Under the camera while nothing is read yet
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a barcode'**
  String get pointAtBarcode;

  /// Over the camera, off after a minute without use
  ///
  /// In en, this message translates to:
  /// **'Tap to scan again'**
  String get tapToScanAgain;

  /// In place of the camera when its use was refused
  ///
  /// In en, this message translates to:
  /// **'The camera is not allowed. You can type the digits.'**
  String get cameraRefused;

  /// The button under it
  ///
  /// In en, this message translates to:
  /// **'Allow the camera'**
  String get allowCamera;

  /// In place of the camera when it cannot be opened
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used now. You can type the digits.'**
  String get cameraUnavailable;

  /// Scan mode: what was checked during the visit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing checked yet} =1{1 product checked} other{{count} products checked}}'**
  String productsChecked(int count);

  /// Scan mode: says in which shop one is, if wanted
  ///
  /// In en, this message translates to:
  /// **'Start a visit'**
  String get startVisit;

  /// Scan mode: the barcode is of no product of the catalog
  ///
  /// In en, this message translates to:
  /// **'Not in the catalog'**
  String get notInCatalog;

  /// Scan mode: a code like a scale's label was read
  ///
  /// In en, this message translates to:
  /// **'A shop prints this code for itself: the catalog does not keep it.'**
  String get shopOwnCode;

  /// Scan mode: this person checked the product a moment ago
  ///
  /// In en, this message translates to:
  /// **'Already checked'**
  String get alreadyChecked;

  /// Scan mode, a button: what the phone says of the product is what its package says
  ///
  /// In en, this message translates to:
  /// **'It is right'**
  String get itIsRight;

  /// Scan mode, a button (a verb): opens the product's form
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctProduct;

  /// Scan mode, a button: keeps the barcode and a photo, the rest is typed at the office
  ///
  /// In en, this message translates to:
  /// **'Finish later'**
  String get finishLater;

  /// Scan mode, a button: goes on to the next product without saying anything
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipProduct;

  /// Scan mode, a button: opens the form of a product that is not in the catalog
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addToCatalog;

  /// The same, when the code read is a shop's own
  ///
  /// In en, this message translates to:
  /// **'Add without a barcode'**
  String get addWithoutBarcode;

  /// The phone's storage is full
  ///
  /// In en, this message translates to:
  /// **'The phone could not keep it. Free some space, then try again.'**
  String get notKeptOnPhone;

  /// Scan mode, the first time
  ///
  /// In en, this message translates to:
  /// **'Download the catalog once, with internet. After that, scanning works without it.'**
  String get downloadCatalogFirst;

  /// The button under it
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// While the catalog is being downloaded
  ///
  /// In en, this message translates to:
  /// **'Products received: {count}'**
  String productsReceived(int count);

  /// A new product reads like one of the catalog
  ///
  /// In en, this message translates to:
  /// **'Is it the same product?'**
  String get sameProductQuestion;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'“{product}” is already in the catalog.'**
  String twinInCatalog(String product);

  /// Under it, when that product has another barcode
  ///
  /// In en, this message translates to:
  /// **'If it is the same, the new barcode replaces {barcode}.'**
  String twinBarcodeReplaced(String barcode);

  /// The button that says yes
  ///
  /// In en, this message translates to:
  /// **'The same'**
  String get sameProduct;

  /// The button that says no
  ///
  /// In en, this message translates to:
  /// **'Another one'**
  String get anotherProduct;

  /// The list of the checks made on this phone that the server does not have yet
  ///
  /// In en, this message translates to:
  /// **'To send'**
  String get toSend;

  /// At its top
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everything is sent} =1{1 check to send} other{{count} checks to send}}'**
  String checksToSend(int count);

  /// The checks of that list the server will not take, each with its reason
  ///
  /// In en, this message translates to:
  /// **'Refused by the server'**
  String get refusedByServer;

  /// The checks sent that a manager has to accept
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check waits for a decision} other{{count} checks wait for a decision}}'**
  String checksInReview(int count);

  /// When the phone last read the catalog's changes
  ///
  /// In en, this message translates to:
  /// **'Catalog updated: {when}'**
  String catalogUpdatedOn(String when);

  /// The button that sends them
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// The session has ended
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Sign in again to update the catalog.} =1{Sign in again to send 1 check.} other{Sign in again to send {count} checks.}}'**
  String signInToSend(int count);

  /// The server is busy or down
  ///
  /// In en, this message translates to:
  /// **'The server cannot answer now. It will be tried again by itself.'**
  String get serverNotNow;

  /// The title of the page where a visit to a shop is started and ended
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visit;

  /// The name of the shop visited
  ///
  /// In en, this message translates to:
  /// **'Shop\'s name'**
  String get visitPlace;

  /// Under it, when it is empty
  ///
  /// In en, this message translates to:
  /// **'Write the shop\'s name'**
  String get visitPlaceRequired;

  /// The city of the shop visited
  ///
  /// In en, this message translates to:
  /// **'City (optional)'**
  String get cityOptional;

  /// Its address
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressOptional;

  /// A few words
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// The button that ends the visit
  ///
  /// In en, this message translates to:
  /// **'Finish the visit'**
  String get finishVisit;

  /// The barcodes read during a visit, before their number
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get visitScanned;

  /// The products that were right, before their number
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get resultConfirmed;

  /// The products corrected, before their number
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get resultCorrected;

  /// The products added, before their number
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get resultAdded;

  /// Before their number
  ///
  /// In en, this message translates to:
  /// **'Photos taken'**
  String get photosTaken;

  /// Asked before a check the server refused is deleted from the phone
  ///
  /// In en, this message translates to:
  /// **'Delete this check? What you wrote in it is lost.'**
  String get deleteCheckQuestion;

  /// On the start page without internet: opens the scanner on what the phone holds
  ///
  /// In en, this message translates to:
  /// **'Scan without internet'**
  String get scanWithoutInternet;

  /// Asked before signing out while some checks are not sent yet
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check is not sent yet. It stays on this phone and goes once you sign in again.} other{{count} checks are not sent yet. They stay on this phone and go once you sign in again.}}'**
  String checksStayOnPhone(int count);

  /// The checks of the catalog that wait for a manager
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get toReview;

  /// The list of the checks that wait, when there is none
  ///
  /// In en, this message translates to:
  /// **'Nothing waits for a decision'**
  String get nothingToReview;

  /// Title of a list of checks of the catalog
  ///
  /// In en, this message translates to:
  /// **'Checks'**
  String get checks;

  /// Opens the list of all the checks made
  ///
  /// In en, this message translates to:
  /// **'All the checks'**
  String get allChecks;

  /// A list of checks with none
  ///
  /// In en, this message translates to:
  /// **'No check yet'**
  String get noChecks;

  /// Title of the page of one check
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get oneCheck;

  /// Title of the checks of one product, and the form's button that opens them
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get productHistory;

  /// What one check says of its product: it was right
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get checkConfirmed;

  /// What one check says of its product
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get checkCorrected;

  /// What one check says of its product
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get checkAdded;

  /// Beside a check that a manager refused
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get checkRefused;

  /// Why a check waits
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this product since this check.'**
  String get changedMeanwhile;

  /// Why a check waits
  ///
  /// In en, this message translates to:
  /// **'This person\'s checks wait for a manager.'**
  String get waitsForManager;

  /// Before what the catalog has now, on a check that waits
  ///
  /// In en, this message translates to:
  /// **'In the catalog: {value}'**
  String catalogSays(String value);

  /// Before what the person wrote, on a check that waits
  ///
  /// In en, this message translates to:
  /// **'This check: {value}'**
  String checkSays(String value);

  /// Takes what a check says into the catalog
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// Said once a check was accepted
  ///
  /// In en, this message translates to:
  /// **'The catalog is up to date'**
  String get checkTaken;

  /// Said once a check was refused
  ///
  /// In en, this message translates to:
  /// **'Refused: the catalog stays as it was'**
  String get checkLeft;

  /// Beside a field that the manager did not take from a check
  ///
  /// In en, this message translates to:
  /// **'Not taken'**
  String get notTaken;

  /// Who accepted a check, and when
  ///
  /// In en, this message translates to:
  /// **'Accepted by {name} · {when}'**
  String checkAcceptedBy(String name, String when);

  /// Who refused a check, and when
  ///
  /// In en, this message translates to:
  /// **'Refused by {name} · {when}'**
  String checkRefusedBy(String name, String when);

  /// Name of a field of a product
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get productBrand;

  /// Name of a field of a product: what its package holds
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get productSize;

  /// Name of a field of a product
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get productWeight;

  /// Name of a field of a product
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get productBarcode;

  /// Name of a field of a product
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get productPhoto;

  /// How far the catalog is verified
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get catalogProgress;

  /// The products verified among those of the catalog
  ///
  /// In en, this message translates to:
  /// **'{verified} of {total} verified'**
  String verifiedOf(String verified, String total);

  /// Title over what the verified products still lack
  ///
  /// In en, this message translates to:
  /// **'What the verified ones lack'**
  String get verifiedLack;

  /// Title over the files the products came from
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get productSources;

  /// The visits to the shops where the catalog was checked
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// The list of the visits when there is none
  ///
  /// In en, this message translates to:
  /// **'No visit yet'**
  String get noVisits;

  /// Beside a visit that is not finished
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get visitGoesOn;

  /// Scan mode, a question: the photo Open Food Facts gave, shown large
  ///
  /// In en, this message translates to:
  /// **'Is the photo good too?'**
  String get isPhotoRight;

  /// Under that photo, what a good one is
  ///
  /// In en, this message translates to:
  /// **'Shops and customers will see it: the right product, clear and alone.'**
  String get isPhotoRightHelp;

  /// A button: the photo is good
  ///
  /// In en, this message translates to:
  /// **'Keep this photo'**
  String get keepPhoto;

  /// A button: opens the camera
  ///
  /// In en, this message translates to:
  /// **'Take a new one'**
  String get newPhoto;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
