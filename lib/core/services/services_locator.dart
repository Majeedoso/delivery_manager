import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../network/api_constance.dart';
import '../utils/app_timeouts.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'device_info_service.dart';
import 'logging_service.dart';
import 'public_settings_service.dart';
import '../../features/theme/presentation/controller/theme_bloc.dart';
import '../../features/countdown/presentation/controller/countdown_bloc.dart';
import '../../features/auth/data/datasource/auth_local_data_source.dart';
import '../../features/auth/data/datasource/auth_remote_data_source.dart';
import '../../features/auth/data/datasource/google_auth_remote_data_source.dart';
import '../../features/auth/data/datasource/secure_storage_local_data_source.dart';
import '../../features/auth/data/datasource/token_local_data_source.dart';
import '../../features/auth/data/datasource/token_remote_data_source.dart';
import '../../features/auth/data/repository/auth_repository.dart';
import '../../features/auth/data/repository/secure_storage_repository.dart';
import '../../features/auth/data/repository/token_repository.dart';
import '../../features/auth/domain/repository/base_auth_repository.dart';
import '../../features/auth/domain/repository/base_secure_storage_repository.dart';
import '../../features/auth/domain/repository/base_token_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/google_sign_in_usecase.dart';
import '../../features/auth/domain/usecases/google_sign_out_usecase.dart';
import '../../features/auth/domain/usecases/save_credentials_usecase.dart';
import '../../features/auth/domain/usecases/load_credentials_usecase.dart';
import '../../features/auth/domain/usecases/clear_credentials_usecase.dart';
import '../../features/auth/domain/usecases/save_token_usecase.dart';
import '../../features/auth/domain/usecases/get_token_usecase.dart';
import '../../features/auth/domain/usecases/validate_token_usecase.dart';
import '../../features/auth/domain/usecases/check_auth_status_usecase.dart';
import '../../features/auth/domain/usecases/clear_token_usecase.dart';
import '../../features/auth/domain/usecases/resend_verification_email_usecase.dart';
import '../../features/auth/domain/usecases/resend_password_reset_otp_usecase.dart';
import '../../features/auth/domain/usecases/verify_password_reset_otp_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_usecase.dart';
import '../../features/auth/domain/usecases/send_password_reset_otp_authenticated_usecase.dart';
import '../../features/auth/domain/usecases/verify_password_reset_otp_authenticated_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_authenticated_usecase.dart';
import '../../features/auth/presentation/controller/auth_bloc.dart';
import '../../features/auth/presentation/controller/splash_bloc.dart';
import '../../features/localization/data/datasource/localization_local_data_source.dart';
import '../../features/localization/data/repository/localization_repository.dart';
import '../../features/localization/domain/repository/base_localization_repository.dart';
import '../../features/localization/presentation/controller/localization_bloc.dart';
import '../../features/profile/data/datasource/profile_remote_data_source.dart';
import '../../features/profile/data/repository/profile_repository.dart';
import '../../features/profile/domain/repository/base_profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/domain/usecases/update_profile_usecase.dart';
import '../../features/profile/domain/usecases/change_password_usecase.dart';
import '../../features/profile/domain/usecases/change_email_usecase.dart';
import '../../features/profile/domain/usecases/confirm_email_change_usecase.dart';
import '../../features/profile/domain/usecases/send_delete_account_otp_usecase.dart';
import '../../features/profile/domain/usecases/verify_delete_account_otp_usecase.dart';
import '../../features/profile/presentation/controller/profile_bloc.dart';
import '../../features/app_version/data/datasource/app_version_remote_data_source.dart';
import '../../features/app_version/data/repository/app_version_repository.dart';
import '../../features/app_version/domain/repository/base_app_version_repository.dart';
import '../../features/app_version/domain/usecases/check_app_version_usecase.dart';
import '../../features/app_version/presentation/controller/app_version_bloc.dart';
import '../../features/app_config/data/datasource/app_config_remote_data_source.dart';
import '../../features/app_config/data/repository/app_config_repository.dart';
import '../../features/app_config/domain/repository/base_app_config_repository.dart';
import '../../features/app_config/domain/usecases/get_legal_urls_usecase.dart';
import '../../features/app_config/domain/usecases/get_contact_info_usecase.dart';
import '../../features/bank/data/datasource/bank_remote_data_source.dart';
import '../../features/bank/data/repositories/bank_repository_impl.dart';
import '../../features/bank/domain/repositories/base_bank_repository.dart';
import '../../features/bank/domain/usecases/get_driver_balance_usecase.dart';
import '../../features/bank/domain/usecases/record_restaurant_payment_usecase.dart';
import '../../features/bank/domain/usecases/record_system_payment_usecase.dart';
import '../../features/bank/domain/usecases/record_platform_payment_usecase.dart';
import '../../features/bank/domain/usecases/get_transactions_usecase.dart';
import '../../features/bank/domain/usecases/answer_payment_usecase.dart';
import '../../features/bank/presentation/controller/bank_bloc.dart';
import '../../features/coupons/data/datasource/coupons_remote_data_source.dart';
import '../../features/coupons/data/repository/coupons_repository.dart';
import '../../features/coupons/domain/repository/base_coupons_repository.dart';
import '../../features/coupons/presentation/controller/coupons_bloc.dart';
import '../../features/users/data/datasource/users_remote_data_source.dart';
import '../../features/users/data/repository/users_repository_impl.dart';
import '../../features/users/domain/repository/base_users_repository.dart';
import '../../features/users/domain/usecases/get_users_usecase.dart';
import '../../features/users/domain/usecases/approve_user_usecase.dart';
import '../../features/users/domain/usecases/reject_user_usecase.dart';
import '../../features/users/domain/usecases/suspend_user_usecase.dart';
import '../../features/users/domain/usecases/activate_user_usecase.dart';
import '../../features/users/presentation/controller/users_bloc.dart';
import '../../features/delivery_areas/data/datasource/delivery_areas_remote_data_source.dart';
import '../../features/delivery_areas/data/repository/delivery_areas_repository_impl.dart';
import '../../features/delivery_areas/domain/repository/base_delivery_areas_repository.dart';
import '../../features/delivery_areas/domain/usecases/delivery_areas_usecases.dart';
import '../../features/delivery_areas/presentation/controller/delivery_areas_bloc.dart';
import '../../features/delivery_fee_sessions/data/datasource/delivery_fee_sessions_remote_data_source.dart';
import '../../features/delivery_fee_sessions/data/repository/delivery_fee_sessions_repository_impl.dart';
import '../../features/delivery_fee_sessions/domain/repository/base_delivery_fee_sessions_repository.dart';
import '../../features/delivery_fee_sessions/domain/usecases/delivery_fee_sessions_usecases.dart';
import '../../features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_bloc.dart';
import '../../features/app_status/data/datasource/apps_status_remote_data_source.dart';
import '../../features/app_status/data/repository/apps_status_repository_impl.dart';
import '../../features/app_status/domain/repository/base_apps_status_repository.dart';
import '../../features/app_status/domain/usecases/apps_status_usecases.dart';
import '../../features/app_status/presentation/controller/apps_status_bloc.dart';
import '../../features/rain_fee/data/datasource/rain_fee_remote_data_source.dart';
import '../../features/rain_fee/data/repository/rain_fee_repository_impl.dart';
import '../../features/rain_fee/domain/repository/base_rain_fee_repository.dart';
import '../../features/rain_fee/domain/usecases/rain_fee_usecases.dart';
import '../../features/rain_fee/presentation/controller/rain_fee_bloc.dart';
import '../../features/commissions/data/datasource/commissions_remote_data_source.dart';
import '../../features/commissions/data/repository/commissions_repository_impl.dart';
import '../../features/commissions/domain/repository/base_commissions_repository.dart';
import '../../features/commissions/domain/usecases/commissions_usecases.dart';
import '../../features/commissions/presentation/controller/commissions_bloc.dart';
import '../../features/campaigns/data/datasource/campaigns_remote_data_source.dart';
import '../../features/campaigns/data/repository/campaigns_repository_impl.dart';
import '../../features/campaigns/domain/repository/base_campaigns_repository.dart';
import '../../features/campaigns/domain/usecases/campaigns_usecases.dart';
import '../../features/campaigns/presentation/controller/campaigns_bloc.dart';
import '../../features/catalog/data/datasource/catalog_remote_data_source.dart';
import '../../features/catalog/data/repository/catalog_repository_impl.dart';
import '../../features/catalog/domain/repository/base_catalog_repository.dart';
import '../../features/catalog/domain/usecases/catalog_usecases.dart';
import '../../features/catalog/presentation/controller/catalog_bloc.dart';
import '../../features/catalog_scan/data/datasource/catalog_database.dart';
import '../../features/catalog_scan/data/datasource/catalog_review_remote_data_source.dart';
import '../../features/catalog_scan/data/datasource/catalog_scan_remote_data_source.dart';
import '../../features/catalog_scan/data/repository/catalog_review_repository_impl.dart';
import '../../features/catalog_scan/data/repository/catalog_scan_repository_impl.dart';
import '../../features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import '../../features/catalog_scan/domain/repository/base_catalog_scan_repository.dart';
import '../../features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import '../../features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import '../../features/catalog_scan/presentation/controller/scan_bloc.dart';
import '../../features/kinds/data/datasource/kinds_remote_data_source.dart';
import '../../features/kinds/data/repository/kinds_repository_impl.dart';
import '../../features/kinds/domain/repository/base_kinds_repository.dart';
import '../../features/kinds/domain/usecases/kinds_usecases.dart';
import '../../features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/store_categories/data/datasource/store_categories_remote_data_source.dart';
import 'package:delivery_manager/features/store_categories/data/repository/store_categories_repository_impl.dart';
import 'package:delivery_manager/features/store_categories/domain/repository/base_store_categories_repository.dart';
import 'package:delivery_manager/features/store_categories/domain/usecases/store_categories_usecases.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import '../../features/places/data/datasource/places_remote_data_source.dart';
import '../../features/places/data/repository/places_repository_impl.dart';
import '../../features/places/domain/repository/base_places_repository.dart';
import '../../features/places/domain/usecases/places_usecases.dart';
import '../../features/places/presentation/controller/places_bloc.dart';
import '../../features/menu/data/datasource/menu_remote_data_source.dart';
import '../../features/menu/data/repository/menu_repository_impl.dart';
import '../../features/menu/domain/entities/menu.dart';
import '../../features/menu/domain/repository/base_menu_repository.dart';
import '../../features/menu/domain/usecases/menu_usecases.dart';
import '../../features/menu/presentation/controller/dishes_bloc.dart';
import '../../features/menu/presentation/controller/menu_categories_bloc.dart';
import '../../features/menu/presentation/controller/menu_ingredients_bloc.dart';
import '../../features/menu/presentation/controller/menu_options_bloc.dart';
import '../../features/menu/presentation/controller/product_form_bloc.dart';
import '../../features/menu/presentation/controller/store_products_bloc.dart';
import '../../features/messages/data/datasource/messages_remote_data_source.dart';
import '../../features/messages/data/repository/messages_repository_impl.dart';
import '../../features/messages/domain/repository/base_messages_repository.dart';
import '../../features/messages/domain/usecases/messages_usecases.dart';
import '../../features/messages/presentation/controller/conversation_bloc.dart';
import '../../features/messages/presentation/controller/messages_bloc.dart';
import '../../features/orders/data/datasource/orders_remote_data_source.dart';
import '../../features/orders/data/repository/orders_repository_impl.dart';
import '../../features/orders/domain/repository/base_orders_repository.dart';
import '../../features/orders/domain/usecases/orders_usecases.dart';
import '../../features/orders/presentation/controller/orders_bloc.dart';
import '../../features/dashboard/data/datasource/dashboard_remote_data_source.dart';
import '../../features/dashboard/data/repository/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repository/base_dashboard_repository.dart';
import '../../features/dashboard/presentation/controller/dashboard_bloc.dart';
import '../interceptors/retry_interceptor.dart';

/// Fires when the backend returns 403 ACCOUNT_NOT_APPROVED mid-session (the
/// manager's account was suspended). The main app widget listens to this to
/// send the manager back to sign in.
final accountSuspendedEvents = StreamController<void>.broadcast();

final sl = GetIt.instance;

class ServicesLocator {
  /// Reset GetIt instance (useful for testing)
  ///
  /// This method safely resets GetIt, clearing all registered services.
  /// It's safe to call even if GetIt is not initialized.
  static void reset() {
    try {
      // Check if GetIt has any registrations before resetting
      // We check for Dio as it's one of the first services registered
      if (sl.isRegistered<Dio>()) {
        sl.reset();
      }
    } catch (e) {
      // If reset fails, try to reset anyway (might be in a bad state)
      try {
        sl.reset(dispose: false);
      } catch (_) {
        // If that also fails, ignore - GetIt might already be reset
      }
    }
  }

  /// Helper function to safely register a service
  /// This prevents "already registered" errors in integration tests
  static void _safeRegister<T extends Object>(T Function() factory) {
    try {
      if (!sl.isRegistered<T>()) {
        sl.registerLazySingleton<T>(factory);
      }
    } catch (e) {
      // If registration fails, that's okay - might already be registered
    }
  }

  Future<void> init() async {
    // Always reset before initialization (useful for integration tests)
    // This prevents "already registered" errors when main() is called multiple times
    try {
      // Try to reset - this is safe even if nothing is registered
      sl.reset(dispose: false);
    } catch (e) {
      // If reset fails, that's okay - services might not be registered yet
      // The registration checks below will handle duplicates
    }
    // External
    // Register Dio
    _safeRegister<Dio>(() {
      final dio = Dio(
        BaseOptions(
          baseUrl: ApiConstance.baseUrl,
          connectTimeout: AppTimeouts.apiRequest,
          receiveTimeout: AppTimeouts.apiRequest,
          sendTimeout: AppTimeouts.apiRequest,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      // Add authentication and language interceptor
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            // Get token from secure storage
            final tokenRepository = sl<BaseTokenRepository>();
            final tokenResult = await tokenRepository.getToken();

            tokenResult.fold(
              (failure) {
                // Token retrieval failed
              },
              (token) {
                if (token != null && token.isNotEmpty) {
                  options.headers['Authorization'] = 'Bearer $token';
                }
              },
            );

            // Add Accept-Language header based on current app language
            try {
              final sharedPreferences = sl<SharedPreferences>();
              final languageCode =
                  sharedPreferences.getString('selected_language') ?? 'ar';
              // Validate language code (must be one of: ar, en, fr)
              final validLanguages = ['ar', 'en', 'fr'];
              final validLanguageCode = validLanguages.contains(languageCode)
                  ? languageCode
                  : 'ar';
              options.headers['Accept-Language'] = validLanguageCode;
            } catch (e) {
              // If language retrieval fails, default to Arabic
              options.headers['Accept-Language'] = 'ar';
            }

            handler.next(options);
          },
          onError: (error, handler) {
            // Detect mid-session account suspension
            if (error.response?.statusCode == 403) {
              final data = error.response?.data;
              if (data is Map && data['error_code'] == 'ACCOUNT_NOT_APPROVED') {
                accountSuspendedEvents.add(null);
              }
            }
            handler.next(error);
          },
        ),
      );

      // Add retry interceptor after auth (so retries include auth token in headers)
      // Note: Logger might not be registered yet, but interceptor has fallback
      dio.interceptors.add(
        RetryInterceptor(maxRetries: 3, retryDelay: const Duration(seconds: 2)),
      );

      return dio;
    });

    // Register FirebaseAuth
    _safeRegister<FirebaseAuth>(() => FirebaseAuth.instance);

    // Register GoogleSignIn
    _safeRegister<GoogleSignIn>(
      () => GoogleSignIn(
        // Add scopes for email and profile access
        scopes: ['email', 'profile'],
        // Force account picker to show every time (prevents auto-selection from other apps)
        signInOption: SignInOption.standard,
      ),
    );

    // Register SharedPreferences
    final sharedPreferences = await SharedPreferences.getInstance();
    _safeRegister<SharedPreferences>(() => sharedPreferences);

    // Logging Service - should be registered early for use throughout the app
    _safeRegister<LoggingService>(() => LoggingService());

    // What the manager sets on the server and the app needs (map token,
    // timers): read from the backend's settings table, never from .env
    _safeRegister<PublicSettingsService>(
      () => PublicSettingsService(
        dio: sl<Dio>(),
        preferences: sl<SharedPreferences>(),
      ),
    );

    // DeviceInfoService — anti-spam device fingerprint for registration/login
    sl.registerLazySingleton<DeviceInfoService>(
      () => DeviceInfoService(const FlutterSecureStorage()),
    );

    // Data Sources
    sl.registerLazySingleton<BaseAuthRemoteDataSource>(
      () => AuthRemoteDataSource(dio: sl(), deviceInfoService: sl()),
    );
    sl.registerLazySingleton<BaseAuthLocalDataSource>(
      () => AuthLocalDataSource(sharedPreferences: sl()),
    );
    // An earlier version also kept the sign-in token in these plain
    // preferences, which Android backs up: those copies are removed at start
    // (the token stays in the encrypted storage, nobody is signed out)
    try {
      await sl<BaseAuthLocalDataSource>().clearToken();
    } catch (_) {
      // Never stops the start
    }
    sl.registerLazySingleton<BaseGoogleAuthRemoteDataSource>(
      () => GoogleAuthRemoteDataSource(
        firebaseAuth: sl(),
        googleSignIn: sl(),
        dio: sl(),
        deviceInfoService: sl(),
      ),
    );
    sl.registerLazySingleton<BaseSecureStorageLocalDataSource>(
      () => SecureStorageLocalDataSource(),
    );
    sl.registerLazySingleton<BaseTokenLocalDataSource>(
      () => TokenLocalDataSource(),
    );
    sl.registerLazySingleton<BaseTokenRemoteDataSource>(
      () => TokenRemoteDataSource(dio: sl()),
    );
    sl.registerLazySingleton<BaseLocalizationLocalDataSource>(
      () => LocalizationLocalDataSource(sharedPreferences: sl()),
    );
    sl.registerLazySingleton<BaseProfileRemoteDataSource>(
      () => ProfileRemoteDataSource(dio: sl(), tokenRepository: sl()),
    );
    sl.registerLazySingleton<BaseCouponsRemoteDataSource>(
      () => CouponsRemoteDataSource(dio: sl(), logger: sl()),
    );

    // App Version Data Sources
    sl.registerLazySingleton<BaseAppVersionRemoteDataSource>(
      () => AppVersionRemoteDataSource(dio: sl()),
    );

    // Repository
    sl.registerLazySingleton<BaseAuthRepository>(
      () => AuthRepository(
        baseAuthRemoteDataSource: sl(),
        baseAuthLocalDataSource: sl(),
        baseGoogleAuthRemoteDataSource: sl(),
        baseTokenRepository: sl(),
      ),
    );
    sl.registerLazySingleton<BaseSecureStorageRepository>(
      () => SecureStorageRepository(sl()),
    );
    sl.registerLazySingleton<BaseTokenRepository>(
      () => TokenRepository(localDataSource: sl(), remoteDataSource: sl()),
    );
    sl.registerLazySingleton<BaseLocalizationRepository>(
      () => LocalizationRepository(baseLocalizationLocalDataSource: sl()),
    );
    sl.registerLazySingleton<BaseProfileRepository>(
      () => ProfileRepository(
        baseProfileRemoteDataSource: sl(),
      ),
    );
    sl.registerLazySingleton<BaseCouponsRepository>(
      () => CouponsRepository(remoteDataSource: sl()),
    );

    // App Version Repository
    sl.registerLazySingleton<BaseAppVersionRepository>(
      () => AppVersionRepository(remoteDataSource: sl()),
    );

    // App Config Data Source
    sl.registerLazySingleton<BaseAppConfigRemoteDataSource>(
      () => AppConfigRemoteDataSourceImpl(dio: sl()),
    );

    // App Config Repository
    sl.registerLazySingleton<BaseAppConfigRepository>(
      () => AppConfigRepository(remoteDataSource: sl()),
    );

    // Use Cases
    sl.registerLazySingleton(() => LoginUseCase(sl()));
    sl.registerLazySingleton(() => LogoutUseCase(sl()));
    sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
    sl.registerLazySingleton(() => GoogleSignInUseCase(sl()));
    sl.registerLazySingleton(() => GoogleSignOutUseCase(sl()));
    sl.registerLazySingleton(() => SaveCredentialsUseCase(sl()));
    sl.registerLazySingleton(() => LoadCredentialsUseCase(sl()));
    sl.registerLazySingleton(() => ClearCredentialsUseCase(sl()));
    sl.registerLazySingleton(() => SaveTokenUseCase(sl()));
    sl.registerLazySingleton(() => GetTokenUseCase(sl()));
    sl.registerLazySingleton(() => ValidateTokenUseCase(sl()));
    sl.registerLazySingleton(() => CheckAuthStatusUseCase(sl()));
    sl.registerLazySingleton(() => ClearTokenUseCase(sl()));
    sl.registerLazySingleton(() => ResendVerificationEmailUseCase(sl()));
    sl.registerLazySingleton(() => ResendPasswordResetOtpUseCase(sl()));
    sl.registerLazySingleton(() => VerifyPasswordResetOtpUseCase(sl()));
    sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));
    sl.registerLazySingleton(
      () => SendPasswordResetOtpAuthenticatedUseCase(sl()),
    );
    sl.registerLazySingleton(
      () => VerifyPasswordResetOtpAuthenticatedUseCase(sl()),
    );
    sl.registerLazySingleton(() => ResetPasswordAuthenticatedUseCase(sl()));
    sl.registerLazySingleton(() => GetProfileUseCase(sl()));
    sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));
    sl.registerLazySingleton(() => ChangePasswordUseCase(sl()));
    sl.registerLazySingleton(() => ChangeEmailUseCase(sl()));
    sl.registerLazySingleton(() => ConfirmEmailChangeUseCase(sl()));
    sl.registerLazySingleton(() => SendDeleteAccountOtpUseCase(sl()));
    sl.registerLazySingleton(() => VerifyDeleteAccountOtpUseCase(sl()));

    // App Version Use Cases
    sl.registerLazySingleton(() => CheckAppVersionUseCase(sl()));
    sl.registerLazySingleton(() => GetLegalUrlsUseCase(sl()));
    sl.registerLazySingleton(() => GetContactInfoUseCase(sl()));

    // Bloc
    sl.registerFactory(
      () => AuthBloc(
        loginUseCase: sl(),
        logoutUseCase: sl(),
        getCurrentUserUseCase: sl(),
        googleSignInUseCase: sl(),
        googleSignOutUseCase: sl(),
        saveTokenUseCase: sl(),
        checkAuthStatusUseCase: sl(),
        clearTokenUseCase: sl(),
        resendVerificationEmailUseCase: sl(),
        resendPasswordResetOtpUseCase: sl(),
        verifyPasswordResetOtpUseCase: sl(),
        resetPasswordUseCase: sl(),
        sendPasswordResetOtpAuthenticatedUseCase: sl(),
        verifyPasswordResetOtpAuthenticatedUseCase: sl(),
        resetPasswordAuthenticatedUseCase: sl(),
        loadCredentialsUseCase: sl(),
        saveCredentialsUseCase: sl(),
        logger: sl(),
      ),
    );
    sl.registerFactory(() => LocalizationBloc(sl()));
    sl.registerFactory(() => ThemeBloc(sharedPreferences: sl(), logger: sl()));
    sl.registerFactory(() => CountdownBloc(logger: sl()));
    sl.registerFactory(
      () => ProfileBloc(
        getProfileUseCase: sl(),
        updateProfileUseCase: sl(),
        changePasswordUseCase: sl(),
        changeEmailUseCase: sl(),
        confirmEmailChangeUseCase: sl(),
        sendDeleteAccountOtpUseCase: sl(),
        verifyDeleteAccountOtpUseCase: sl(),
        loadCredentialsUseCase: sl(),
        saveCredentialsUseCase: sl(),
        logger: sl(),
      ),
    );
    sl.registerFactory(
      () => CouponsBloc(
        repository: sl<BaseCouponsRepository>(),
      ),
    );

    // App Version BLoC
    sl.registerFactory(() => AppVersionBloc(checkAppVersionUseCase: sl()));

    // Note: SplashBloc authBloc and appVersionBloc should be provided from context, not service locator
    // We'll pass null and set it up in the widget tree
    sl.registerFactory(
      () => SplashBloc(
        authBloc: null, // Will be set from context in the widget tree
        appVersionBloc: null, // Will be set from context in the widget tree
        logger: sl(),
      ),
    );

    // Bank Data Source
    sl.registerLazySingleton<BankRemoteDataSource>(
      () => BankRemoteDataSourceImpl(dio: sl(), logger: sl()),
    );

    // Bank Repository
    sl.registerLazySingleton<BaseBankRepository>(
      () => BankRepositoryImpl(remoteDataSource: sl()),
    );

    // Bank Use Cases
    sl.registerLazySingleton(() => GetDriverBalanceUseCase(sl()));
    sl.registerLazySingleton(() => RecordRestaurantPaymentUseCase(sl()));
    sl.registerLazySingleton(() => RecordSystemPaymentUseCase(sl()));
    sl.registerLazySingleton(() => RecordPlatformPaymentUseCase(sl()));
    sl.registerLazySingleton(() => GetTransactionsUseCase(sl()));
    sl.registerLazySingleton(() => AnswerPaymentUseCase(sl()));

    // Bank BLoC
    sl.registerFactory(
      () => BankBloc(
        getDriverBalanceUseCase: sl(),
        recordRestaurantPaymentUseCase: sl(),
        recordSystemPaymentUseCase: sl(),
        getTransactionsUseCase: sl(),
        answerPaymentUseCase: sl(),
        recordPlatformPaymentUseCase: sl(),
        bankRepository: sl<BaseBankRepository>(),
      ),
    );

    // Users Remote Data Source
    sl.registerLazySingleton<BaseUsersRemoteDataSource>(
      () => UsersRemoteDataSourceImpl(
        dio: sl(),
        tokenRepository: sl(),
      ),
    );

    // Users Repository
    sl.registerLazySingleton<BaseUsersRepository>(
      () => UsersRepositoryImpl(
        remoteDataSource: sl(),
      ),
    );

    // Users Use Cases
    sl.registerLazySingleton(() => GetUsersUseCase(sl()));
    sl.registerLazySingleton(() => ApproveUserUseCase(sl()));
    sl.registerLazySingleton(() => RejectUserUseCase(sl()));
    sl.registerLazySingleton(() => SuspendUserUseCase(sl()));
    sl.registerLazySingleton(() => ActivateUserUseCase(sl()));

    // Users BLoC
    sl.registerFactory(
      () => UsersBloc(
        getUsersUseCase: sl(),
        approveUserUseCase: sl(),
        rejectUserUseCase: sl(),
        suspendUserUseCase: sl(),
        activateUserUseCase: sl(),
        getKindsUseCase: sl(),
        setPlaceKindUseCase: sl(),
      ),
    );

    // Delivery zones: where customers can order
    sl.registerLazySingleton<BaseDeliveryAreasRemoteDataSource>(
      () => DeliveryAreasRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseDeliveryAreasRepository>(
      () => DeliveryAreasRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetDeliveryAreasUseCase(sl()));
    sl.registerLazySingleton(() => SaveDeliveryAreaUseCase(sl()));
    sl.registerLazySingleton(() => SwitchDeliveryAreaUseCase(sl()));
    sl.registerLazySingleton(() => DeleteDeliveryAreaUseCase(sl()));
    sl.registerFactory(
      () => DeliveryAreasBloc(
        getAreas: sl(),
        saveArea: sl(),
        switchArea: sl(),
        deleteArea: sl(),
      ),
    );

    // The delivery fee by hour: each session's own price per metre
    sl.registerLazySingleton<BaseDeliveryFeeSessionsRemoteDataSource>(
      () => DeliveryFeeSessionsRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseDeliveryFeeSessionsRepository>(
      () => DeliveryFeeSessionsRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetDeliveryFeeSessionsUseCase(sl()));
    sl.registerLazySingleton(() => SaveDeliveryFeeSessionsUseCase(sl()));
    sl.registerFactory(
      () => DeliveryFeeSessionsBloc(getSessions: sl(), saveSessions: sl()),
    );

    // The other apps Online, Offline or Preview (the owner's ask, 2026-12-25)
    sl.registerLazySingleton<BaseAppsStatusRemoteDataSource>(
      () => AppsStatusRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseAppsStatusRepository>(
      () => AppsStatusRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetAppsStatusUseCase(sl()));
    sl.registerLazySingleton(() => SaveAppsStatusUseCase(sl()));
    sl.registerFactory(
      () => AppsStatusBloc(getAppsStatus: sl(), saveAppsStatus: sl()),
    );

    // The messages with the people of the other apps (the owner's ask,
    // 2027-01-01)
    sl.registerLazySingleton<BaseMessagesRemoteDataSource>(
      () => MessagesRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseMessagesRepository>(
      () => MessagesRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetConversationsUseCase(sl()));
    sl.registerLazySingleton(() => SendToEveryoneUseCase(sl()));
    sl.registerLazySingleton(() => GetConversationUseCase(sl()));
    sl.registerLazySingleton(() => SendMessageUseCase(sl()));
    sl.registerFactory(() => MessagesBloc(getConversations: sl()));
    sl.registerFactoryParam<ConversationBloc, int, void>(
      (userId, _) => ConversationBloc(
        getMessages: (page) =>
            sl<GetConversationUseCase>()((userId: userId, page: page)),
        sendMessage: (text) =>
            sl<SendMessageUseCase>()((userId: userId, text: text)),
      ),
    );

    // The delivery fee in the rain: the levels and the manager's override
    sl.registerLazySingleton<BaseRainFeeRemoteDataSource>(
      () => RainFeeRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseRainFeeRepository>(
      () => RainFeeRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetRainFeeUseCase(sl()));
    sl.registerLazySingleton(() => SaveRainFeeLevelsUseCase(sl()));
    sl.registerLazySingleton(() => ForceRainUseCase(sl()));
    sl.registerLazySingleton(() => StopRainUseCase(sl()));
    sl.registerFactory(
      () => RainFeeBloc(
        getRainFee: sl(),
        saveLevels: sl(),
        forceRain: sl(),
        stopRain: sl(),
      ),
    );

    // Each restaurant's own commission
    sl.registerLazySingleton<BaseCommissionsRemoteDataSource>(
      () => CommissionsRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseCommissionsRepository>(
      () => CommissionsRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetCommissionsUseCase(sl()));
    sl.registerLazySingleton(() => SetCommissionUseCase(sl()));
    sl.registerFactory(
      () => CommissionsBloc(getCommissions: sl(), setCommission: sl()),
    );

    // The restaurants and stores hidden from customers or shown again
    sl.registerLazySingleton<BasePlacesRemoteDataSource>(
      () => PlacesRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BasePlacesRepository>(
      () => PlacesRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetPlacesUseCase(sl()));
    sl.registerLazySingleton(() => SetPlaceVisibilityUseCase(sl()));
    sl.registerLazySingleton(() => TellPlaceOwnerUseCase(sl()));
    sl.registerFactory(
      () => PlacesBloc(getPlaces: sl(), setVisibility: sl()),
    );

    // The menu of a restaurant, the products of a store: their lists' blocs are
    // made for one place
    sl.registerLazySingleton<BaseMenuRemoteDataSource>(
      () => MenuRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseMenuRepository>(
      () => MenuRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetMenuCategoriesUseCase(sl()));
    sl.registerLazySingleton(() => SaveMenuCategoryUseCase(sl()));
    sl.registerLazySingleton(() => DeleteMenuCategoryUseCase(sl()));
    sl.registerLazySingleton(() => OrderMenuCategoriesUseCase(sl()));
    sl.registerLazySingleton(() => GetDishesUseCase(sl()));
    sl.registerLazySingleton(() => SaveMenuItemUseCase(sl()));
    sl.registerLazySingleton(() => TickDishOptionsUseCase(sl()));
    sl.registerLazySingleton(() => DeleteMenuItemUseCase(sl()));
    sl.registerLazySingleton(() => OrderDishesUseCase(sl()));
    sl.registerLazySingleton(() => GetMenuOptionsUseCase(sl()));
    sl.registerLazySingleton(() => SaveMenuOptionUseCase(sl()));
    sl.registerLazySingleton(() => DeleteMenuOptionUseCase(sl()));
    sl.registerLazySingleton(() => OrderMenuOptionsUseCase(sl()));
    sl.registerLazySingleton(() => GetProductsUseCase(sl()));
    sl.registerFactoryParam<MenuCategoriesBloc, int, void>(
      (restaurantId, _) => MenuCategoriesBloc(
        restaurantId: restaurantId,
        getCategories: sl(),
        saveCategory: sl(),
        deleteCategory: sl(),
        orderCategories: sl(),
      ),
    );
    sl.registerFactoryParam<DishesBloc, MenuRef, void>(
      (category, _) => DishesBloc(
        category: category,
        getDishes: sl(),
        saveItem: sl(),
        tickOptions: sl(),
        deleteItem: sl(),
        orderDishes: sl(),
      ),
    );
    sl.registerFactoryParam<MenuOptionsBloc, int, void>(
      (restaurantId, _) => MenuOptionsBloc(
        restaurantId: restaurantId,
        getOptions: sl(),
        saveOption: sl(),
        deleteOption: sl(),
        orderOptions: sl(),
      ),
    );
    // Its ingredients: a list like the options, at its own address
    sl.registerFactoryParam<MenuIngredientsBloc, int, void>((restaurantId, _) {
      final ingredients = MenuRepositoryImpl(
        remoteDataSource: MenuRemoteDataSource(
          dio: sl(),
          word: 'ingredient',
          logger: sl(),
        ),
      );
      return MenuIngredientsBloc(
        restaurantId: restaurantId,
        getOptions: GetMenuOptionsUseCase(ingredients),
        saveOption: SaveMenuOptionUseCase(ingredients),
        deleteOption: DeleteMenuOptionUseCase(ingredients),
        orderOptions: OrderMenuOptionsUseCase(ingredients),
      );
    });
    sl.registerFactoryParam<StoreProductsBloc, int, void>(
      (restaurantId, _) => StoreProductsBloc(
        restaurantId: restaurantId,
        getProducts: sl(),
        saveItem: sl(),
      ),
    );
    sl.registerFactory(
      () => ProductFormBloc(getCatalog: sl(), saveItem: sl(), deleteItem: sl()),
    );

    // Every order on the platform
    sl.registerLazySingleton<BaseOrdersRemoteDataSource>(
      () => OrdersRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseOrdersRepository>(
      () => OrdersRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetOrdersUseCase(sl()));
    sl.registerLazySingleton(() => GetOrderDetailsUseCase(sl()));
    sl.registerFactory(
      () => OrdersBloc(getOrders: sl(), getOrderDetails: sl()),
    );

    // The advertising campaigns, and what their codes brought
    sl.registerLazySingleton<BaseCampaignsRemoteDataSource>(
      () => CampaignsRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseCampaignsRepository>(
      () => CampaignsRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetCampaignsUseCase(sl()));
    sl.registerLazySingleton(() => SaveCampaignUseCase(sl()));
    sl.registerLazySingleton(() => GetCampaignDetailsUseCase(sl()));
    sl.registerLazySingleton(() => GetCouponResultsUseCase(sl()));
    sl.registerFactory(
      () => CampaignsBloc(
        getCampaigns: sl(),
        saveCampaign: sl(),
        getCampaign: sl(),
        getCouponResults: sl(),
      ),
    );

    // The catalog the shops choose their products from
    sl.registerLazySingleton<BaseCatalogRemoteDataSource>(
      () => CatalogRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseCatalogRepository>(
      () => CatalogRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetCatalogUseCase(sl()));
    sl.registerLazySingleton(() => SaveCatalogProductUseCase(sl()));
    sl.registerFactory(
      () => CatalogBloc(getCatalog: sl(), saveProduct: sl()),
    );

    // Scan mode: the catalog on the phone, and the checks made in the shops
    sl.registerLazySingleton(() => CatalogDatabase());
    sl.registerLazySingleton(
      () => CatalogScanRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseCatalogScanRepository>(
      () => CatalogScanRepositoryImpl(
        database: sl(),
        remoteDataSource: sl(),
        userId: () async =>
            (await sl<BaseAuthLocalDataSource>().getCurrentUser())?.id,
      ),
    );
    // One for the whole app: two would send the same check twice
    sl.registerLazySingleton(() => CatalogSyncBloc(sl()));
    sl.registerFactory(
      () => ScanBloc(
        repository: sl(),
        send: () => sl<CatalogSyncBloc>().add(const SendChecksEvent()),
      ),
    );
    // Those checks, read and decided at the office
    sl.registerLazySingleton(
      () => CatalogReviewRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseCatalogReviewRepository>(
      () => CatalogReviewRepositoryImpl(sl()),
    );

    // The categories of the shops' products
    sl.registerLazySingleton<BaseStoreCategoriesRemoteDataSource>(
      () => StoreCategoriesRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseStoreCategoriesRepository>(
      () => StoreCategoriesRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetStoreCategoriesUseCase(sl()));
    sl.registerLazySingleton(() => SaveStoreCategoryUseCase(sl()));
    sl.registerLazySingleton(() => OrderStoreCategoriesUseCase(sl()));
    sl.registerLazySingleton(() => DeleteStoreCategoryUseCase(sl()));
    sl.registerFactory(
      () => StoreCategoriesBloc(
        getCategories: sl(),
        getKinds: sl(),
        saveCategory: sl(),
        orderCategories: sl(),
        deleteCategory: sl(),
      ),
    );

    // The kinds of places on the customer's home
    sl.registerLazySingleton<BaseKindsRemoteDataSource>(
      () => KindsRemoteDataSource(dio: sl(), logger: sl()),
    );
    sl.registerLazySingleton<BaseKindsRepository>(
      () => KindsRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton(() => GetKindsUseCase(sl()));
    sl.registerLazySingleton(() => SaveKindUseCase(sl()));
    sl.registerLazySingleton(() => OrderKindsUseCase(sl()));
    sl.registerLazySingleton(() => SetPlaceKindUseCase(sl()));
    sl.registerFactory(
      () => KindsBloc(getKinds: sl(), saveKind: sl(), orderKinds: sl()),
    );

    // Dashboard Remote Data Source
    sl.registerLazySingleton<BaseDashboardRemoteDataSource>(
      () => DashboardRemoteDataSource(dio: sl(), logger: sl()),
    );

    // Dashboard Repository
    sl.registerLazySingleton<BaseDashboardRepository>(
      () => DashboardRepositoryImpl(remoteDataSource: sl()),
    );

    // Dashboard BLoC
    sl.registerFactory(
      () => DashboardBloc(repository: sl<BaseDashboardRepository>()),
    );
  }
}
