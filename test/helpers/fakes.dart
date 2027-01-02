import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/services/device_info_service.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/app_version/presentation/controller/app_version_bloc.dart';
import 'package:delivery_manager/features/app_version/presentation/controller/app_version_event.dart';
import 'package:delivery_manager/features/app_version/presentation/controller/app_version_state.dart';
import 'package:delivery_manager/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:delivery_manager/features/bank/data/datasource/bank_remote_data_source.dart';
import 'package:delivery_manager/features/bank/domain/repositories/base_bank_repository.dart';
import 'package:delivery_manager/features/bank/domain/usecases/answer_payment_usecase.dart';
import 'package:delivery_manager/features/bank/domain/usecases/get_driver_balance_usecase.dart';
import 'package:delivery_manager/features/bank/domain/usecases/get_transactions_usecase.dart';
import 'package:delivery_manager/features/bank/domain/usecases/record_restaurant_payment_usecase.dart';
import 'package:delivery_manager/features/bank/domain/usecases/record_system_payment_usecase.dart';
import 'package:delivery_manager/features/bank/domain/usecases/record_platform_payment_usecase.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_bloc.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_event.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_state.dart';
import 'package:delivery_manager/features/auth/data/datasource/google_auth_remote_data_source.dart';
import 'package:delivery_manager/features/auth/data/datasource/secure_storage_local_data_source.dart';
import 'package:delivery_manager/features/auth/data/datasource/token_local_data_source.dart';
import 'package:delivery_manager/features/auth/data/datasource/token_remote_data_source.dart';
import 'package:delivery_manager/features/auth/domain/repository/base_auth_repository.dart';
import 'package:delivery_manager/features/auth/domain/repository/base_secure_storage_repository.dart';
import 'package:delivery_manager/features/auth/domain/repository/base_token_repository.dart';
import 'package:delivery_manager/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/clear_token_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/google_sign_in_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/google_sign_out_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/load_credentials_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/login_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/logout_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/resend_password_reset_otp_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/resend_verification_email_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/reset_password_authenticated_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/save_credentials_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/save_token_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/send_password_reset_otp_authenticated_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/verify_password_reset_otp_authenticated_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/verify_password_reset_otp_usecase.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_bloc.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_event.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_state.dart';
import 'package:delivery_manager/features/auth/presentation/controller/splash_bloc.dart';
import 'package:delivery_manager/features/auth/presentation/controller/splash_event.dart';
import 'package:delivery_manager/features/auth/presentation/controller/splash_state.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/domain/usecases/campaigns_usecases.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_scan_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/domain/usecases/kinds_usecases.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/usecases/menu_usecases.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_ingredients_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_state.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_state.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_state.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/domain/usecases/store_categories_usecases.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/features/coupons/data/datasource/coupons_remote_data_source.dart';
import 'package:delivery_manager/features/coupons/domain/repository/base_coupons_repository.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_event.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/features/countdown/presentation/controller/countdown_bloc.dart';
import 'package:delivery_manager/features/dashboard/data/datasource/dashboard_remote_data_source.dart';
import 'package:delivery_manager/features/dashboard/domain/repository/base_dashboard_repository.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_bloc.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_event.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:delivery_manager/features/countdown/presentation/controller/countdown_event.dart';
import 'package:delivery_manager/features/countdown/presentation/controller/countdown_state.dart';
import 'package:delivery_manager/features/localization/presentation/controller/localization_bloc.dart';
import 'package:delivery_manager/features/localization/presentation/controller/localization_event.dart';
import 'package:delivery_manager/features/localization/presentation/controller/localization_state.dart';
import 'package:delivery_manager/features/places/domain/usecases/places_usecases.dart';
import 'package:delivery_manager/features/profile/presentation/controller/profile_bloc.dart';
import 'package:delivery_manager/features/profile/presentation/controller/profile_event.dart';
import 'package:delivery_manager/features/profile/presentation/controller/profile_state.dart';
import 'package:delivery_manager/features/theme/presentation/controller/theme_bloc.dart';
import 'package:delivery_manager/features/theme/presentation/controller/theme_event.dart';
import 'package:delivery_manager/features/theme/presentation/controller/theme_state.dart';
import 'package:delivery_manager/features/users/data/datasource/users_remote_data_source.dart';
import 'package:delivery_manager/features/users/domain/repository/base_users_repository.dart';
import 'package:delivery_manager/features/users/domain/usecases/activate_user_usecase.dart';
import 'package:delivery_manager/features/users/domain/usecases/approve_user_usecase.dart';
import 'package:delivery_manager/features/users/domain/usecases/get_users_usecase.dart';
import 'package:delivery_manager/features/users/domain/usecases/reject_user_usecase.dart';
import 'package:delivery_manager/features/users/domain/usecases/suspend_user_usecase.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_bloc.dart';
import 'package:delivery_manager/features/delivery_areas/domain/entities/delivery_area.dart';
import 'package:delivery_manager/features/delivery_areas/domain/usecases/delivery_areas_usecases.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_bloc.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_event.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_state.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/usecases/delivery_fee_sessions_usecases.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_bloc.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_event.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_state.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/domain/usecases/rain_fee_usecases.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_bloc.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_event.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_state.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/domain/usecases/commissions_usecases.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_bloc.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_event.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_state.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/domain/usecases/orders_usecases.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_event.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';

/// One mocktail class per bloc, use case, repository and data source that a
/// test replaces, grouped by feature. Grows one feature at a time.

// ---------------------------------------------------------------- Blocs

class MockAppVersionBloc extends MockBloc<AppVersionEvent, AppVersionState>
    implements AppVersionBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class MockSplashBloc extends MockBloc<SplashEvent, SplashState>
    implements SplashBloc {}

class MockCountdownBloc extends MockBloc<CountdownEvent, CountdownState>
    implements CountdownBloc {}

class MockLocalizationBloc
    extends MockBloc<LocalizationEvent, LocalizationState>
    implements LocalizationBloc {}

class MockThemeBloc extends MockBloc<ThemeEvent, ThemeState>
    implements ThemeBloc {}

class MockProfileBloc extends MockBloc<ProfileEvent, ProfileState>
    implements ProfileBloc {}

class MockUsersBloc extends MockBloc<UsersEvent, UsersState>
    implements UsersBloc {}

class MockCouponsBloc extends MockBloc<CouponsEvent, CouponsState>
    implements CouponsBloc {}

class MockDashboardBloc extends MockBloc<DashboardEvent, DashboardState>
    implements DashboardBloc {}

class MockBankBloc extends MockBloc<BankEvent, BankState> implements BankBloc {}

// ----------------------------------------------------------------- Auth

class MockTokenRepository extends Mock implements BaseTokenRepository {}

class MockAuthRepository extends Mock implements BaseAuthRepository {}

class MockSecureStorageRepository extends Mock
    implements BaseSecureStorageRepository {}

class MockAuthRemoteDataSource extends Mock
    implements BaseAuthRemoteDataSource {}

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockGoogleSignInAccount extends Mock implements GoogleSignInAccount {}

class MockGoogleSignInAuthentication extends Mock
    implements GoogleSignInAuthentication {}

class MockUserCredential extends Mock implements UserCredential {}

class MockFirebaseUser extends Mock implements User {}

class MockDeviceInfoService extends Mock implements DeviceInfoService {}

class MockGoogleAuthRemoteDataSource extends Mock
    implements BaseGoogleAuthRemoteDataSource {}

class MockTokenRemoteDataSource extends Mock
    implements BaseTokenRemoteDataSource {}

class MockTokenLocalDataSource extends Mock
    implements BaseTokenLocalDataSource {}

class MockSecureStorageLocalDataSource extends Mock
    implements BaseSecureStorageLocalDataSource {}

class MockLoadCredentialsUseCase extends Mock
    implements LoadCredentialsUseCase {}

class MockSaveCredentialsUseCase extends Mock
    implements SaveCredentialsUseCase {}

class MockCheckAuthStatusUseCase extends Mock
    implements CheckAuthStatusUseCase {}

class MockClearTokenUseCase extends Mock implements ClearTokenUseCase {}

class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}

class MockGoogleSignInUseCase extends Mock implements GoogleSignInUseCase {}

class MockGoogleSignOutUseCase extends Mock implements GoogleSignOutUseCase {}

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class MockResendPasswordResetOtpUseCase extends Mock
    implements ResendPasswordResetOtpUseCase {}

class MockResendVerificationEmailUseCase extends Mock
    implements ResendVerificationEmailUseCase {}

class MockResetPasswordAuthenticatedUseCase extends Mock
    implements ResetPasswordAuthenticatedUseCase {}

class MockResetPasswordUseCase extends Mock implements ResetPasswordUseCase {}

class MockSaveTokenUseCase extends Mock implements SaveTokenUseCase {}

class MockSendPasswordResetOtpAuthenticatedUseCase extends Mock
    implements SendPasswordResetOtpAuthenticatedUseCase {}

class MockVerifyPasswordResetOtpAuthenticatedUseCase extends Mock
    implements VerifyPasswordResetOtpAuthenticatedUseCase {}

class MockVerifyPasswordResetOtpUseCase extends Mock
    implements VerifyPasswordResetOtpUseCase {}

// ---------------------------------------------------------------- Users

class MockUsersRepository extends Mock implements BaseUsersRepository {}

class MockUsersRemoteDataSource extends Mock
    implements BaseUsersRemoteDataSource {}

class MockGetUsersUseCase extends Mock implements GetUsersUseCase {}

class MockRecordPlatformPaymentUseCase extends Mock
    implements RecordPlatformPaymentUseCase {}

class MockCommissionsBloc
    extends MockBloc<CommissionsEvent, CommissionsState>
    implements CommissionsBloc {}

class MockGetCommissionsUseCase extends Mock
    implements GetCommissionsUseCase {}

class MockSetCommissionUseCase extends Mock
    implements SetCommissionUseCase {}

class MockOrdersBloc extends MockBloc<OrdersEvent, OrdersState>
    implements OrdersBloc {}

class MockGetOrdersUseCase extends Mock implements GetOrdersUseCase {}

class MockGetOrderDetailsUseCase extends Mock
    implements GetOrderDetailsUseCase {}

class MockCatalogBloc extends MockBloc<CatalogEvent, CatalogState>
    implements CatalogBloc {}

class MockScanBloc extends MockBloc<ScanEvent, ScanState> implements ScanBloc {}

class MockCatalogSyncBloc extends MockBloc<CatalogSyncEvent, CatalogSyncState>
    implements CatalogSyncBloc {}

class MockGetCatalogUseCase extends Mock implements GetCatalogUseCase {}

class MockSaveCatalogProductUseCase extends Mock
    implements SaveCatalogProductUseCase {}

class MockKindsBloc extends MockBloc<KindsEvent, KindsState>
    implements KindsBloc {}

class MockGetKindsUseCase extends Mock implements GetKindsUseCase {}

class MockSaveKindUseCase extends Mock implements SaveKindUseCase {}

class MockOrderKindsUseCase extends Mock implements OrderKindsUseCase {}

class MockSetPlaceKindUseCase extends Mock implements SetPlaceKindUseCase {}

class MockStoreCategoriesBloc
    extends MockBloc<StoreCategoriesEvent, StoreCategoriesState>
    implements StoreCategoriesBloc {}

class MockGetStoreCategoriesUseCase extends Mock
    implements GetStoreCategoriesUseCase {}

class MockSaveStoreCategoryUseCase extends Mock
    implements SaveStoreCategoryUseCase {}

class MockOrderStoreCategoriesUseCase extends Mock
    implements OrderStoreCategoriesUseCase {}

class MockDeleteStoreCategoryUseCase extends Mock
    implements DeleteStoreCategoryUseCase {}

class MockTellPlaceOwnerUseCase extends Mock implements TellPlaceOwnerUseCase {}

class MockMenuCategoriesBloc
    extends MockBloc<MenuListEvent, MenuListState<MenuCategory>>
    implements MenuCategoriesBloc {}

class MockDishesBloc extends MockBloc<MenuListEvent, MenuListState<MenuItem>>
    implements DishesBloc {}

class MockMenuOptionsBloc
    extends MockBloc<MenuListEvent, MenuListState<MenuOption>>
    implements MenuOptionsBloc {}

class MockMenuIngredientsBloc
    extends MockBloc<MenuListEvent, MenuListState<MenuOption>>
    implements MenuIngredientsBloc {}

class MockMessagesBloc extends MockBloc<MessagesEvent, MessagesState>
    implements MessagesBloc {}

class MockConversationBloc
    extends MockBloc<ConversationEvent, ConversationState>
    implements ConversationBloc {}

class MockGetConversationsUseCase extends Mock
    implements GetConversationsUseCase {}

class MockStoreProductsBloc
    extends MockBloc<StoreProductsEvent, StoreProductsState>
    implements StoreProductsBloc {}

class MockProductFormBloc extends MockBloc<ProductFormEvent, ProductFormState>
    implements ProductFormBloc {}

class MockGetMenuCategoriesUseCase extends Mock
    implements GetMenuCategoriesUseCase {}

class MockSaveMenuCategoryUseCase extends Mock
    implements SaveMenuCategoryUseCase {}

class MockDeleteMenuCategoryUseCase extends Mock
    implements DeleteMenuCategoryUseCase {}

class MockOrderMenuCategoriesUseCase extends Mock
    implements OrderMenuCategoriesUseCase {}

class MockGetDishesUseCase extends Mock implements GetDishesUseCase {}

class MockGetProductsUseCase extends Mock implements GetProductsUseCase {}

class MockSaveMenuItemUseCase extends Mock implements SaveMenuItemUseCase {}

class MockTickDishOptionsUseCase extends Mock
    implements TickDishOptionsUseCase {}

class MockDeleteMenuItemUseCase extends Mock implements DeleteMenuItemUseCase {}

class MockOrderDishesUseCase extends Mock implements OrderDishesUseCase {}

class MockGetMenuOptionsUseCase extends Mock implements GetMenuOptionsUseCase {}

class MockSaveMenuOptionUseCase extends Mock implements SaveMenuOptionUseCase {}

class MockDeleteMenuOptionUseCase extends Mock
    implements DeleteMenuOptionUseCase {}

class MockOrderMenuOptionsUseCase extends Mock
    implements OrderMenuOptionsUseCase {}

class MockCampaignsBloc extends MockBloc<CampaignsEvent, CampaignsState>
    implements CampaignsBloc {}

class MockGetCampaignsUseCase extends Mock implements GetCampaignsUseCase {}

class MockSaveCampaignUseCase extends Mock implements SaveCampaignUseCase {}

class MockGetCampaignDetailsUseCase extends Mock
    implements GetCampaignDetailsUseCase {}

class MockGetCouponResultsUseCase extends Mock
    implements GetCouponResultsUseCase {}

class MockDeliveryAreasBloc
    extends MockBloc<DeliveryAreasEvent, DeliveryAreasState>
    implements DeliveryAreasBloc {}

class MockGetDeliveryAreasUseCase extends Mock
    implements GetDeliveryAreasUseCase {}

class MockSaveDeliveryAreaUseCase extends Mock
    implements SaveDeliveryAreaUseCase {}

class MockSwitchDeliveryAreaUseCase extends Mock
    implements SwitchDeliveryAreaUseCase {}

class MockDeleteDeliveryAreaUseCase extends Mock
    implements DeleteDeliveryAreaUseCase {}

class MockDeliveryFeeSessionsBloc
    extends MockBloc<DeliveryFeeSessionsEvent, DeliveryFeeSessionsState>
    implements DeliveryFeeSessionsBloc {}

class MockGetDeliveryFeeSessionsUseCase extends Mock
    implements GetDeliveryFeeSessionsUseCase {}

class MockSaveDeliveryFeeSessionsUseCase extends Mock
    implements SaveDeliveryFeeSessionsUseCase {}

class MockRainFeeBloc extends MockBloc<RainFeeEvent, RainFeeState>
    implements RainFeeBloc {}

class MockGetRainFeeUseCase extends Mock implements GetRainFeeUseCase {}

class MockSaveRainFeeLevelsUseCase extends Mock
    implements SaveRainFeeLevelsUseCase {}

class MockForceRainUseCase extends Mock implements ForceRainUseCase {}

class MockStopRainUseCase extends Mock implements StopRainUseCase {}

class MockApproveUserUseCase extends Mock implements ApproveUserUseCase {}

class MockRejectUserUseCase extends Mock implements RejectUserUseCase {}

class MockSuspendUserUseCase extends Mock implements SuspendUserUseCase {}

class MockActivateUserUseCase extends Mock implements ActivateUserUseCase {}

// -------------------------------------------------------------- Coupons

class MockCouponsRepository extends Mock implements BaseCouponsRepository {}

class MockCouponsRemoteDataSource extends Mock
    implements BaseCouponsRemoteDataSource {}

// ------------------------------------------------------------- Settings

class MockDashboardRepository extends Mock implements BaseDashboardRepository {}

class MockDashboardRemoteDataSource extends Mock
    implements BaseDashboardRemoteDataSource {}

// ----------------------------------------------------- Catalog in the shops

class MockCatalogScanRepository extends Mock
    implements BaseCatalogScanRepository {}

class MockCatalogReviewRepository extends Mock
    implements BaseCatalogReviewRepository {}

// ----------------------------------------------------------------- Bank

class MockBankRepository extends Mock implements BaseBankRepository {}

class MockBankRemoteDataSource extends Mock implements BankRemoteDataSource {}

class MockGetDriverBalanceUseCase extends Mock
    implements GetDriverBalanceUseCase {}

class MockRecordRestaurantPaymentUseCase extends Mock
    implements RecordRestaurantPaymentUseCase {}

class MockRecordSystemPaymentUseCase extends Mock
    implements RecordSystemPaymentUseCase {}

class MockGetTransactionsUseCase extends Mock
    implements GetTransactionsUseCase {}

class MockAnswerPaymentUseCase extends Mock implements AnswerPaymentUseCase {}

// ------------------------------------------------------- Event fallbacks

class _AnyAppVersionEvent extends Fake implements AppVersionEvent {}

class _AnyAuthEvent extends Fake implements AuthEvent {}

class _AnySplashEvent extends Fake implements SplashEvent {}

class _AnyCountdownEvent extends Fake implements CountdownEvent {}

class _AnyLocalizationEvent extends Fake implements LocalizationEvent {}

class _AnyThemeEvent extends Fake implements ThemeEvent {}

class _AnyProfileEvent extends Fake implements ProfileEvent {}

class _AnyUsersEvent extends Fake implements UsersEvent {}

class _AnyDeliveryAreasEvent extends Fake implements DeliveryAreasEvent {}

class _AnyDeliveryFeeSessionsEvent extends Fake
    implements DeliveryFeeSessionsEvent {}

class _AnyRainFeeEvent extends Fake implements RainFeeEvent {}

class _AnyCommissionsEvent extends Fake
    implements CommissionsEvent {}

class _AnyOrdersEvent extends Fake implements OrdersEvent {}

class _AnyCatalogEvent extends Fake implements CatalogEvent {}

class _AnyKindsEvent extends Fake implements KindsEvent {}

class _AnyStoreCategoriesEvent extends Fake implements StoreCategoriesEvent {}

class _AnyMenuListEvent extends Fake implements MenuListEvent {}

class _AnyStoreProductsEvent extends Fake implements StoreProductsEvent {}

class _AnyProductFormEvent extends Fake implements ProductFormEvent {}

class _AnyCampaignsEvent extends Fake implements CampaignsEvent {}

class _AnyCouponsEvent extends Fake implements CouponsEvent {}

class _AnyDashboardEvent extends Fake implements DashboardEvent {}

class _AnyBankEvent extends Fake implements BankEvent {}

/// The values `any()` stands for in `when(...)`: run once per test file, in
/// `setUpAll`.
void registerFallbacks() {
  registerFallbackValue(const NoParameters());
  registerFallbackValue(const LoginParameters(email: '', password: ''));
  registerFallbackValue(const SaveTokenParameters(token: ''));
  registerFallbackValue(ResendPasswordResetOtpParameters(email: ''));
  registerFallbackValue(
    const VerifyPasswordResetOtpParameters(email: '', otp: ''),
  );
  registerFallbackValue(
    const ResetPasswordParameters(
      email: '',
      otp: '',
      password: '',
      passwordConfirmation: '',
    ),
  );
  registerFallbackValue(
    const VerifyPasswordResetOtpAuthenticatedParameters(otp: ''),
  );
  registerFallbackValue(
    const ResetPasswordAuthenticatedParameters(
      otp: '',
      newPassword: '',
      newPasswordConfirmation: '',
    ),
  );
  registerFallbackValue(
    const SaveCredentialsParameters(email: '', password: '', rememberMe: false),
  );
  registerFallbackValue(_AnyAppVersionEvent());
  registerFallbackValue(_AnyAuthEvent());
  registerFallbackValue(_AnySplashEvent());
  registerFallbackValue(_AnyCountdownEvent());
  registerFallbackValue(_AnyLocalizationEvent());
  registerFallbackValue(_AnyThemeEvent());
  registerFallbackValue(_AnyProfileEvent());
  registerFallbackValue(_AnyUsersEvent());
  registerFallbackValue(_AnyDeliveryAreasEvent());
  registerFallbackValue(
    const DeliveryAreaDraft(name: '', latitude: 0, longitude: 0, radiusKm: 1),
  );
  registerFallbackValue(_AnyDeliveryFeeSessionsEvent());
  registerFallbackValue(<DeliveryFeeSession>[]);
  registerFallbackValue(_AnyRainFeeEvent());
  registerFallbackValue(<RainFeeLevel>[]);
  registerFallbackValue(const ForceRainParameters(mmPerHour: 0, hours: 1));
  registerFallbackValue(_AnyCommissionsEvent());
  registerFallbackValue(
    const CommissionsQuery(party: CommissionParty.restaurants),
  );
  registerFallbackValue(
    const CommissionChange(party: CommissionParty.restaurants, id: 0),
  );
  registerFallbackValue(_AnyOrdersEvent());
  registerFallbackValue(const OrdersQuery());
  registerFallbackValue(_AnyCatalogEvent());
  registerFallbackValue(const OpenScanEvent());
  registerFallbackValue(const SendChecksEvent());
  registerFallbackValue(const CatalogQuery());
  registerFallbackValue(
    const CatalogDraft(name: '', unit: SaleUnit.piece, storeCategoryId: 0),
  );
  registerFallbackValue(_AnyKindsEvent());
  registerFallbackValue(const KindDraft());
  registerFallbackValue(_AnyStoreCategoriesEvent());
  registerFallbackValue(
    const StoreCategoryDraft(nameAr: '', nameFr: '', nameEn: ''),
  );
  registerFallbackValue(const PlaceKind(restaurantId: 0, kindId: 0));
  registerFallbackValue((id: 0, message: ''));
  registerFallbackValue(const LoadMessagesEvent());
  registerFallbackValue(const LoadConversationEvent());
  registerFallbackValue(_AnyMenuListEvent());
  registerFallbackValue(_AnyStoreProductsEvent());
  registerFallbackValue(_AnyProductFormEvent());
  registerFallbackValue(const ProductsQuery(restaurantId: 0));
  registerFallbackValue((restaurantId: 0, id: 0));
  registerFallbackValue((id: 0, page: 1));
  registerFallbackValue(const MenuOrder(restaurantId: 0, ids: []));
  registerFallbackValue(const CategoryDraft(restaurantId: 0));
  registerFallbackValue(const MenuItemDraft(restaurantId: 0));
  registerFallbackValue(
    const DishTicks(restaurantId: 0, dishId: 0, ticks: {}),
  );
  registerFallbackValue((restaurantId: 0, id: null as int?, name: ''));
  registerFallbackValue(const ChecksQuery());
  registerFallbackValue(_AnyCampaignsEvent());
  registerFallbackValue(const CampaignsQuery());
  registerFallbackValue(const CampaignDraft(name: '', oncePerCustomer: true));
  registerFallbackValue(_AnyCouponsEvent());
  registerFallbackValue(_AnyDashboardEvent());
  registerFallbackValue(_AnyBankEvent());
  registerFallbackValue(GetTransactionsParams());
  registerFallbackValue(
    const AnswerPaymentParams(transactionId: 0, confirm: true),
  );
  registerFallbackValue(
    RecordRestaurantPaymentParams(restaurantId: 0, amount: 0),
  );
  registerFallbackValue(RecordSystemPaymentParams(driverId: 0, amount: 0));
  registerFallbackValue(const RecordPlatformPaymentParams(amount: 0));
}
