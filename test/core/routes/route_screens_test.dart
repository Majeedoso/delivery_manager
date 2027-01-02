import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/core/utils/enums.dart';
import 'package:delivery_manager/features/app_config/domain/entities/contact_info.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_bloc.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_event.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_state.dart';
import 'package:delivery_manager/features/app_status/presentation/screens/apps_status_screen.dart';
import 'package:delivery_manager/features/app_config/domain/entities/legal_urls.dart';
import 'package:delivery_manager/features/app_config/domain/usecases/get_contact_info_usecase.dart';
import 'package:delivery_manager/features/app_config/domain/usecases/get_legal_urls_parameters.dart';
import 'package:delivery_manager/features/app_config/domain/usecases/get_legal_urls_usecase.dart';
import 'package:delivery_manager/features/app_version/domain/entities/app_version.dart';
import 'package:delivery_manager/features/app_version/presentation/controller/app_version_bloc.dart';
import 'package:delivery_manager/features/app_version/presentation/controller/app_version_state.dart';
import 'package:delivery_manager/features/app_version/presentation/screens/update_required_screen.dart';
import 'package:delivery_manager/features/auth/data/datasource/auth_local_data_source.dart';
import 'package:delivery_manager/features/auth/domain/entities/user.dart';
import 'package:delivery_manager/features/auth/domain/usecases/load_credentials_usecase.dart';
import 'package:delivery_manager/features/auth/domain/usecases/save_credentials_usecase.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_bloc.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_state.dart';
import 'package:delivery_manager/features/auth/presentation/screens/account_status_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/login_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/reset_password_unauthenticated_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/verify_email_otp_screen.dart';
import 'package:delivery_manager/features/bank/data/models/driver_balance_model.dart';
import 'package:delivery_manager/features/bank/domain/repositories/base_bank_repository.dart';
import 'package:delivery_manager/features/bank/domain/usecases/get_transactions_usecase.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_bloc.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_event.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_state.dart';
import 'package:delivery_manager/features/bank/presentation/screens/bank_archive_screen.dart';
import 'package:delivery_manager/features/bank/presentation/screens/bank_main_screen.dart';
import 'package:delivery_manager/features/bank/presentation/screens/driver_debt_details_screen.dart';
import 'package:delivery_manager/features/bank/presentation/screens/new_transaction_screen.dart';
import 'package:delivery_manager/features/bank/presentation/screens/receivables_payables_screen.dart';
import 'package:delivery_manager/features/countdown/presentation/controller/countdown_bloc.dart';
import 'package:delivery_manager/features/countdown/presentation/controller/countdown_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaign_screen.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaigns_screen.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/coupon_results_screen.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/screens/catalog_product_screen.dart';
import 'package:delivery_manager/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_check_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_checks_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_progress_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_visits_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/scan_screen.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:delivery_manager/features/kinds/presentation/screens/kind_screen.dart';
import 'package:delivery_manager/features/kinds/presentation/screens/kinds_screen.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/features/store_categories/presentation/screens/store_categories_screen.dart';
import 'package:delivery_manager/features/store_categories/presentation/screens/store_category_screen.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_ingredients_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_state.dart';
import 'package:delivery_manager/features/menu/presentation/screens/category_dishes_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/dish_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_categories_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_category_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_options_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/store_product_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/store_products_screen.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_state.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_state.dart';
import 'package:delivery_manager/features/messages/presentation/screens/conversation_screen.dart';
import 'package:delivery_manager/features/messages/presentation/screens/messages_screen.dart';
import 'package:delivery_manager/features/messages/presentation/screens/new_message_screen.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_bloc.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_event.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_state.dart';
import 'package:delivery_manager/features/places/presentation/screens/places_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_event.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/coupons_home_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/coupons_list_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/customer_picker_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/delivery_zones_screen.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_bloc.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_bloc.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_event.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_state.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/screens/delivery_areas_screen.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_bloc.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_event.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_state.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/screens/delivery_fee_sessions_screen.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_bloc.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_event.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_state.dart';
import 'package:delivery_manager/features/rain_fee/presentation/screens/rain_fee_screen.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_bloc.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_event.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_state.dart';
import 'package:delivery_manager/features/commissions/presentation/screens/commissions_screen.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/order_details_screen.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_event.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:delivery_manager/features/dashboard/presentation/screens/dashboard_category_screen.dart';
import 'package:delivery_manager/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:delivery_manager/features/home/presentation/screens/main_screen.dart';
import 'package:delivery_manager/features/localization/presentation/controller/localization_bloc.dart';
import 'package:delivery_manager/features/localization/presentation/controller/localization_state.dart';
import 'package:delivery_manager/features/localization/presentation/screens/first_run_language_screen.dart';
import 'package:delivery_manager/features/profile/presentation/controller/profile_bloc.dart';
import 'package:delivery_manager/features/profile/presentation/controller/profile_event.dart';
import 'package:delivery_manager/features/profile/presentation/controller/profile_state.dart';
import 'package:delivery_manager/features/profile/presentation/screens/change_email_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/change_password_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/profile_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/reset_password_authenticated_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/verify_delete_account_otp_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/verify_email_change_otp_screen.dart';
import 'package:delivery_manager/features/settings/presentation/screens/about_screen.dart';
import 'package:delivery_manager/features/settings/presentation/screens/settings_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_main_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_driver_detail_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_restaurant_detail_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_driver_detail_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_restaurant_detail_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_screen.dart';
import 'package:delivery_manager/features/theme/presentation/controller/theme_bloc.dart';
import 'package:delivery_manager/features/theme/presentation/controller/theme_state.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_bloc.dart';
import 'package:delivery_manager/features/users/domain/entities/managed_user.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_event.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_state.dart';
import 'package:delivery_manager/features/users/presentation/screens/users_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/api_json.dart';
import '../../helpers/fake_backend.dart';
import '../../helpers/fakes.dart';
import '../../helpers/locator.dart';
import '../../helpers/pump.dart';
import '../../helpers/routes.dart';

class _MockGetLegalUrlsUseCase extends Mock implements GetLegalUrlsUseCase {}

class _MockGetContactInfoUseCase extends Mock
    implements GetContactInfoUseCase {}

class _MockAuthLocalDataSource extends Mock
    implements BaseAuthLocalDataSource {}

class _MockPlacesBloc extends MockBloc<PlacesEvent, PlacesState>
    implements PlacesBloc {}

class _MockAppsStatusBloc extends MockBloc<AppsStatusEvent, AppsStatusState>
    implements AppsStatusBloc {}

/// Every name in the route table builds its screen with the blocs and
/// services the app gives it. A route whose builder throws, or reads a bloc
/// nobody provides, only fails when the manager taps their way to it.
void main() {
  setUpAll(() {
    registerFallbacks();
    registerFallbackValue(const NoParameters());
    registerFallbackValue(const GetLegalUrlsParameters());
    registerFallbackValue(const LoadPlacesEvent());
    registerFallbackValue(const LoadAppsStatusEvent());
  });

  late List<BlocProvider> appBlocs;
  late MockProfileBloc profile;
  late MockUsersBloc users;
  late MockCouponsBloc coupons;
  late MockDashboardBloc dashboard;
  late MockBankBloc bank;
  late MockDeliveryAreasBloc deliveryAreas;
  late MockDeliveryFeeSessionsBloc deliveryFeeSessions;
  late MockRainFeeBloc rainFee;
  late MockCommissionsBloc commissions;
  late MockOrdersBloc orders;
  late MockCampaignsBloc campaigns;
  late MockCatalogBloc catalog;
  late MockCatalogReviewRepository catalogReview;
  late MockKindsBloc kinds;
  late MockStoreCategoriesBloc storeCategories;
  late _MockPlacesBloc places;
  late _MockAppsStatusBloc appsStatus;
  late MockMenuCategoriesBloc menuCategories;
  late MockDishesBloc dishes;
  late MockMenuOptionsBloc menuOptions;
  late MockMenuIngredientsBloc menuIngredients;
  late MockMessagesBloc messages;
  late MockConversationBloc conversation;
  late MockStoreProductsBloc storeProducts;
  late MockProductFormBloc productForm;

  /// Whose menu each of them was made for.
  late Map<Type, Object> menuOf;

  setUp(() async {
    T stub<T extends BlocBase<S>, S>(T bloc, S state) {
      whenListen(bloc as dynamic, Stream<S>.empty(), initialState: state);
      return bloc;
    }

    final auth = stub<MockAuthBloc, AuthState>(
      MockAuthBloc(),
      const AuthState(
        requestState: RequestState.loaded,
        user: User(
          id: 1,
          name: 'Karim Haddad',
          email: 'karim@example.dz',
          phone: '0550123456',
          role: UserRole.manager,
          status: 'active',
        ),
        isAuthenticated: true,
      ),
    );
    // What main.dart puts above every page
    appBlocs = [
      BlocProvider<LocalizationBloc>.value(
        value: stub<MockLocalizationBloc, LocalizationState>(
          MockLocalizationBloc(),
          const LocalizationState(firstRunCheckCompleted: true),
        ),
      ),
      BlocProvider<ThemeBloc>.value(
        value: stub<MockThemeBloc, ThemeState>(
          MockThemeBloc(),
          const ThemeState(currentTheme: ThemeMode.light),
        ),
      ),
      BlocProvider<AuthBloc>.value(value: auth),
      BlocProvider<CountdownBloc>.value(
        value: stub<MockCountdownBloc, CountdownState>(
          MockCountdownBloc(),
          const CountdownState(),
        ),
      ),
    ];

    // Blocs a route or a screen creates itself
    registerBloc<AuthBloc>(auth);
    registerBloc<ProfileBloc>(
      profile = stub<MockProfileBloc, ProfileState>(
        MockProfileBloc(),
        const ProfileState(),
      ),
    );
    registerBloc<AppVersionBloc>(
      stub<MockAppVersionBloc, AppVersionState>(
        MockAppVersionBloc(),
        const AppVersionState(),
      ),
    );
    registerBloc<UsersBloc>(
      users = stub<MockUsersBloc, UsersState>(
        MockUsersBloc(),
        const UsersState(),
      ),
    );
    registerBloc<DeliveryAreasBloc>(
      deliveryAreas = stub<MockDeliveryAreasBloc, DeliveryAreasState>(
        MockDeliveryAreasBloc(),
        const DeliveryAreasState(),
      ),
    );
    registerBloc<DeliveryFeeSessionsBloc>(
      deliveryFeeSessions =
          stub<MockDeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
            MockDeliveryFeeSessionsBloc(),
            const DeliveryFeeSessionsState(),
          ),
    );
    registerBloc<RainFeeBloc>(
      rainFee = stub<MockRainFeeBloc, RainFeeState>(
        MockRainFeeBloc(),
        const RainFeeState(),
      ),
    );
    registerBloc<CommissionsBloc>(
      commissions = stub<MockCommissionsBloc, CommissionsState>(
        MockCommissionsBloc(),
        const CommissionsState(),
      ),
    );
    registerBloc<OrdersBloc>(
      orders = stub<MockOrdersBloc, OrdersState>(
        MockOrdersBloc(),
        const OrdersState(),
      ),
    );
    registerBloc<CampaignsBloc>(
      campaigns = stub<MockCampaignsBloc, CampaignsState>(
        MockCampaignsBloc(),
        const CampaignsState(),
      ),
    );
    registerBloc<KindsBloc>(
      kinds = stub<MockKindsBloc, KindsState>(
        MockKindsBloc(),
        const KindsState(),
      ),
    );
    registerBloc<StoreCategoriesBloc>(
      storeCategories = stub<MockStoreCategoriesBloc, StoreCategoriesState>(
        MockStoreCategoriesBloc(),
        const StoreCategoriesState(),
      ),
    );
    registerBloc<PlacesBloc>(
      places = stub<_MockPlacesBloc, PlacesState>(
        _MockPlacesBloc(),
        const PlacesState(),
      ),
    );
    registerBloc<AppsStatusBloc>(
      appsStatus = stub<_MockAppsStatusBloc, AppsStatusState>(
        _MockAppsStatusBloc(),
        const AppsStatusState(),
      ),
    );
    menuOf = {};
    menuCategories = stub(
      MockMenuCategoriesBloc(),
      const MenuListState<MenuCategory>(),
    );
    dishes = stub(MockDishesBloc(), const MenuListState<MenuItem>());
    menuOptions = stub(
      MockMenuOptionsBloc(),
      const MenuListState<MenuOption>(
        status: MenuListStatus.loaded,
        rows: [MenuOption(id: 1, name: 'Olives')],
      ),
    );
    menuIngredients = stub(
      MockMenuIngredientsBloc(),
      const MenuListState<MenuOption>(
        status: MenuListStatus.loaded,
        rows: [
          MenuOption(id: 1, name: 'Tomate', dishes: 12, isAvailable: false),
        ],
      ),
    );
    sl.registerFactoryParam<MenuCategoriesBloc, int, void>((restaurantId, _) {
      menuOf[MenuCategoriesBloc] = restaurantId;
      return menuCategories;
    });
    sl.registerFactoryParam<DishesBloc, MenuRef, void>((category, _) {
      menuOf[DishesBloc] = category;
      return dishes;
    });
    sl.registerFactoryParam<MenuOptionsBloc, int, void>((restaurantId, _) {
      menuOf[MenuOptionsBloc] = restaurantId;
      return menuOptions;
    });
    sl.registerFactoryParam<MenuIngredientsBloc, int, void>((restaurantId, _) {
      menuOf[MenuIngredientsBloc] = restaurantId;
      return menuIngredients;
    });
    registerBloc<MessagesBloc>(
      messages = stub<MockMessagesBloc, MessagesState>(
        MockMessagesBloc(),
        const MessagesState(),
      ),
    );
    conversation = stub(MockConversationBloc(), const ConversationState());
    sl.registerFactoryParam<ConversationBloc, int, void>((userId, _) {
      menuOf[ConversationBloc] = userId;
      return conversation;
    });
    storeProducts = stub(
      MockStoreProductsBloc(),
      const StoreProductsState(query: ProductsQuery(restaurantId: 9)),
    );
    sl.registerFactoryParam<StoreProductsBloc, int, void>((restaurantId, _) {
      menuOf[StoreProductsBloc] = restaurantId;
      return storeProducts;
    });
    registerBloc<ProductFormBloc>(
      productForm = stub<MockProductFormBloc, ProductFormState>(
        MockProductFormBloc(),
        const ProductFormState(),
      ),
    );
    registerService<CatalogSyncBloc>(
      stub<MockCatalogSyncBloc, CatalogSyncState>(
        MockCatalogSyncBloc(),
        const CatalogSyncState(),
      ),
    );
    registerBloc<ScanBloc>(
      stub<MockScanBloc, ScanState>(
        MockScanBloc(),
        ScanState(desk: ScanDesk(lastSync: DateTime(2027, 1, 10))),
      ),
    );
    registerService<BaseCatalogReviewRepository>(
      catalogReview = MockCatalogReviewRepository(),
    );
    when(
      () => catalogReview.getChecks(any(), any()),
    ).thenAnswer((_) async => const Right(Rows([])));
    when(
      () => catalogReview.getVisits(any()),
    ).thenAnswer((_) async => const Right(Rows([])));
    when(
      () => catalogReview.getProgress(),
    ).thenAnswer((_) async => const Right(CatalogProgress()));
    registerBloc<CatalogBloc>(
      catalog = stub<MockCatalogBloc, CatalogState>(
        MockCatalogBloc(),
        const CatalogState(),
      ),
    );
    registerBloc<CouponsBloc>(
      coupons = stub<MockCouponsBloc, CouponsState>(
        MockCouponsBloc(),
        const CouponsState(),
      ),
    );
    registerBloc<DashboardBloc>(
      dashboard = stub<MockDashboardBloc, DashboardState>(
        MockDashboardBloc(),
        const DashboardState(),
      ),
    );
    registerBloc<BankBloc>(
      bank = stub<MockBankBloc, BankState>(MockBankBloc(), const BankInitial()),
    );

    final payments = MockGetTransactionsUseCase();
    when(() => payments(any())).thenAnswer(
      (_) async => Right(
        PaginatedTransactions(
          transactions: const [],
          currentPage: 1,
          totalPages: 1,
          hasMore: false,
          total: 12,
        ),
      ),
    );
    registerUseCase<GetTransactionsUseCase>(payments);

    final conversations = MockGetConversationsUseCase();
    when(() => conversations(any())).thenAnswer(
      (_) async => const Right(
        ConversationsPage(conversations: [], unread: 12, hasMore: false),
      ),
    );
    registerUseCase<GetConversationsUseCase>(conversations);

    final legalUrls = _MockGetLegalUrlsUseCase();
    when(() => legalUrls(any())).thenAnswer(
      (_) async => const Right(
        LegalUrls(privacyPolicyUrl: null, termsOfServiceUrl: null),
      ),
    );
    final contact = _MockGetContactInfoUseCase();
    when(() => contact(any())).thenAnswer(
      (_) async =>
          const Right(ContactInfo(email: null, phone: null, website: null)),
    );
    final loadCredentials = MockLoadCredentialsUseCase();
    when(
      () => loadCredentials(any()),
    ).thenAnswer((_) async => const Right({'email': null, 'rememberMe': null}));
    registerUseCase<GetLegalUrlsUseCase>(legalUrls);
    registerUseCase<GetContactInfoUseCase>(contact);
    registerUseCase<LoadCredentialsUseCase>(loadCredentials);
    registerUseCase<SaveCredentialsUseCase>(MockSaveCredentialsUseCase());

    final local = _MockAuthLocalDataSource();
    when(() => local.getCurrentUser()).thenAnswer((_) async => null);
    registerService<BaseAuthLocalDataSource>(local);
    // The statistics pages ask the server themselves
    final backend = FakeBackend()
      ..reply('GET', '/manager/analytics/revenue', body: revenueSummaryJson())
      ..reply('GET', '/manager/finance/report', body: financeReportJson())
      ..reply('GET', '/manager/statistics/orders', body: orderStatisticsJson())
      ..reply(
        'GET',
        '/manager/ratings/statistics',
        body: ratingStatisticsJson(),
      )
      ..reply(
        'GET',
        '/manager/deliveries/analytics',
        body: deliveryAnalyticsJson(),
      )
      ..reply(
        'GET',
        '/manager/restaurants/statistics/overview',
        body: restaurantStatisticsJson(),
      )
      ..reply(
        'GET',
        '/manager/restaurants/4/statistics',
        body: restaurantStatisticsJson(),
      )
      ..reply(
        'GET',
        '/manager/restaurants',
        body: managerRestaurantsJson([managerRestaurantJson()]),
      )
      ..reply(
        'GET',
        '/manager/drivers',
        body: managerDriversJson([managerDriverJson()]),
      );
    registerService<Dio>(testDio(backend));
    SharedPreferences.setMockInitialValues({});
    registerService<SharedPreferences>(await SharedPreferences.getInstance());
  });

  const appVersion = AppVersion(
    minimumVersion: '1.2.0',
    currentVersion: '1.2.0',
  );
  final pizzeria = DriverBalanceModel.fromJson(
    managerBalanceJson(credits: [balanceEntryJson()]),
  ).restaurantCredits.single;
  const yacine = <String, dynamic>{'id': 25, 'name': 'Yacine Bouzid'};
  const lePhare = <String, dynamic>{'id': 4, 'name': 'Pizzeria Le Phare'};
  const Person karim = (id: 12, name: 'Karim B.', app: ManagedApp.driver);
  const place = Place(id: 4, name: 'Pizzeria Le Phare');
  const pizzas = MenuCategory(id: 3, name: 'Pizzas');
  const margherita = MenuItem(
    id: 21,
    categoryId: 3,
    name: 'Margherita',
    price: 450,
    preparationMinutes: 15,
  );
  const store = Place(id: 9, name: 'Superette Nour', isStore: true, kindId: 2);
  const semolina = MenuItem(
    id: 51,
    categoryId: 31,
    name: 'Semoule',
    price: 60,
    portionGrams: 500,
    storeCategoryId: 7,
  );

  /// Each route with the arguments the app pushes it with, and its screen.
  final routes = <String, (Object?, Type)>{
    AppRoutes.firstRunLanguage: (null, FirstRunLanguageScreen),
    AppRoutes.login: (null, LoginScreen),
    AppRoutes.loginEmail: (null, LoginScreen),
    AppRoutes.forgotPassword: (null, ForgotPasswordScreen),
    AppRoutes.resetPasswordUnauthenticated: (
      <String, String>{'email': 'karim@example.dz', 'otp': '123456'},
      ResetPasswordUnauthenticatedScreen,
    ),
    AppRoutes.accountStatus: (null, AccountStatusScreen),
    AppRoutes.verifyEmailOtp: (
      <String, dynamic>{'email': 'karim@example.dz'},
      VerifyEmailOtpScreen,
    ),
    AppRoutes.updateRequired: (
      <String, dynamic>{
        'appVersion': appVersion,
        'userCurrentVersion': '1.1.0',
      },
      UpdateRequiredScreen,
    ),
    AppRoutes.main: (null, MainScreen),
    AppRoutes.profile: (null, ProfileScreen),
    AppRoutes.editProfile: (null, EditProfileScreen),
    AppRoutes.changePassword: (null, ChangePasswordScreen),
    AppRoutes.changeEmail: (null, ChangeEmailScreen),
    AppRoutes.verifyEmailChangeOtp: (
      <String, dynamic>{'newEmail': 'new@example.dz'},
      VerifyEmailChangeOtpScreen,
    ),
    AppRoutes.resetPasswordAuthenticated: (
      null,
      ResetPasswordAuthenticatedScreen,
    ),
    AppRoutes.verifyDeleteAccountOtp: (null, VerifyDeleteAccountOtpScreen),
    AppRoutes.settings: (null, SettingsScreen),
    AppRoutes.about: (null, AboutScreen),
    AppRoutes.bank: (null, BankMainScreen),
    AppRoutes.bankReceivables: (null, ReceivablesPayablesScreen),
    AppRoutes.bankNewTransaction: (null, NewTransactionScreen),
    AppRoutes.bankArchive: (null, BankArchiveScreen),
    AppRoutes.driverDebtDetails: (
      <String, dynamic>{
        'item': pizzeria,
        'period': 'all',
        'dateFrom': null,
        'dateTo': null,
      },
      DriverDebtDetailsScreen,
    ),
    AppRoutes.statistics: (null, StatisticsMainScreen),
    AppRoutes.statisticsMoney: (null, StatisticsMoneyScreen),
    AppRoutes.statisticsMoneyOverview: (null, StatisticsMoneyOverviewScreen),
    AppRoutes.statisticsMoneyRestaurants: (
      null,
      StatisticsMoneyRestaurantsScreen,
    ),
    AppRoutes.statisticsMoneyRestaurantDetail: (
      lePhare,
      StatisticsMoneyRestaurantDetailScreen,
    ),
    AppRoutes.statisticsMoneyDrivers: (null, StatisticsMoneyDriversScreen),
    AppRoutes.statisticsMoneyDriverDetail: (
      yacine,
      StatisticsMoneyDriverDetailScreen,
    ),
    AppRoutes.statisticsOrders: (null, StatisticsOrdersScreen),
    AppRoutes.statisticsOrdersOverview: (null, StatisticsOrdersOverviewScreen),
    AppRoutes.statisticsOrdersRestaurants: (
      null,
      StatisticsOrdersRestaurantsScreen,
    ),
    AppRoutes.statisticsOrdersDrivers: (null, StatisticsOrdersDriversScreen),
    AppRoutes.statisticsRatings: (null, StatisticsRatingsScreen),
    AppRoutes.statisticsRatingsOverview: (
      null,
      StatisticsRatingsOverviewScreen,
    ),
    AppRoutes.statisticsRatingsRestaurants: (
      null,
      StatisticsRatingsRestaurantsScreen,
    ),
    AppRoutes.statisticsRatingsDrivers: (null, StatisticsRatingsDriversScreen),
    AppRoutes.statisticsPerformance: (null, StatisticsPerformanceScreen),
    AppRoutes.statisticsPerformanceOverview: (
      null,
      StatisticsPerformanceOverviewScreen,
    ),
    AppRoutes.statisticsPerformanceRestaurants: (
      null,
      StatisticsPerformanceRestaurantsScreen,
    ),
    AppRoutes.statisticsPerformanceRestaurantDetail: (
      lePhare,
      StatisticsPerformanceRestaurantDetailScreen,
    ),
    AppRoutes.statisticsPerformanceDrivers: (
      null,
      StatisticsPerformanceDriversScreen,
    ),
    AppRoutes.statisticsPerformanceDriverDetail: (
      yacine,
      StatisticsPerformanceDriverDetailScreen,
    ),
    AppRoutes.coupons: (null, CouponsHomeScreen),
    AppRoutes.restaurantCoupons: (null, CouponsListScreen),
    AppRoutes.deliveryCoupons: (null, CouponsListScreen),
    AppRoutes.globalCoupons: (null, CouponsListScreen),
    AppRoutes.deliveryZones: (null, DeliveryZonesScreen),
    AppRoutes.customerPicker: (null, CustomerPickerScreen),
    AppRoutes.campaignPicker: (null, CampaignsScreen),
    AppRoutes.deliveryAreas: (null, DeliveryAreasScreen),
    AppRoutes.deliveryFeeSessions: (null, DeliveryFeeSessionsScreen),
    AppRoutes.rainFee: (null, RainFeeScreen),
    AppRoutes.restaurantCommissions: (null, CommissionsScreen),
    AppRoutes.driverCommissions: (null, CommissionsScreen),
    AppRoutes.driverWeightLimits: (null, CommissionsScreen),
    AppRoutes.orders: (null, OrdersScreen),
    AppRoutes.orderDetails: (<String, dynamic>{'id': 41}, OrderDetailsScreen),
    AppRoutes.campaigns: (null, CampaignsScreen),
    AppRoutes.campaign: (<String, dynamic>{'id': 8}, CampaignScreen),
    AppRoutes.couponResults: (<String, dynamic>{'id': 31}, CouponResultsScreen),
    AppRoutes.catalog: (null, CatalogScreen),
    AppRoutes.catalogProduct: (null, CatalogProductScreen),
    AppRoutes.scan: (null, ScanScreen),
    AppRoutes.catalogChecks: (
      (query: const ChecksQuery(productId: 4), of: 'Semoule'),
      CatalogChecksScreen,
    ),
    AppRoutes.catalogCheck: (
      (
        check: CatalogCheck(
          id: 31,
          result: CheckResult.corrected,
          state: CheckState.waiting,
          after: const {'name': 'Semoule extra fine'},
          checkedAt: DateTime(2026, 9, 30),
        ),
        categories: const <StoreCategory>[],
      ),
      CatalogCheckScreen,
    ),
    AppRoutes.catalogVisits: (null, CatalogVisitsScreen),
    AppRoutes.catalogProgress: (null, CatalogProgressScreen),
    AppRoutes.storeCategories: (null, StoreCategoriesScreen),
    AppRoutes.storeCategory: (null, StoreCategoryScreen),
    AppRoutes.kinds: (null, KindsScreen),
    AppRoutes.kind: (null, KindScreen),
    AppRoutes.places: (null, PlacesScreen),
    AppRoutes.placeMenu: (place, MenuCategoriesScreen),
    AppRoutes.menuOptions: (4, MenuOptionsScreen),
    AppRoutes.menuIngredients: (4, MenuOptionsScreen),
    AppRoutes.categoryDishes: (
      (restaurantId: 4, category: pizzas),
      CategoryDishesScreen,
    ),
    AppRoutes.menuCategory: (
      (restaurantId: 4, category: pizzas),
      MenuCategoryScreen,
    ),
    AppRoutes.dish: (
      (restaurantId: 4, category: pizzas, dish: margherita),
      DishScreen,
    ),
    AppRoutes.placeProducts: (store, StoreProductsScreen),
    AppRoutes.placeProduct: (
      (place: store, product: semolina),
      StoreProductScreen,
    ),
    AppRoutes.messages: (null, MessagesScreen),
    AppRoutes.newMessage: (null, NewMessageScreen),
    AppRoutes.conversation: (karim, ConversationScreen),
    AppRoutes.personPicker: (null, CustomerPickerScreen),
    AppRoutes.appsStatus: (null, AppsStatusScreen),
    AppRoutes.users: (null, UsersScreen),
    AppRoutes.dashboard: (null, DashboardScreen),
    AppRoutes.dashboardCategory: (
      <String, dynamic>{'category': 'delivery_fee'},
      DashboardCategoryScreen,
    ),
  };

  Future<void> openRoute(
    WidgetTester tester,
    String route, [
    Object? arguments,
    Locale locale = const Locale('en'),
  ]) async {
    await pumpPage(
      tester,
      const SizedBox(),
      locale: locale,
      blocs: appBlocs,
      onGenerateRoute: appRoute,
      settle: false,
    );
    navigatorKey.currentState!.pushNamed(route, arguments: arguments);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// The app drawn again under the open page, as when the manager changes
  /// the language or the theme: MaterialApp builds every open route anew.
  Future<void> redrawApp(WidgetTester tester) async {
    await pumpPage(
      tester,
      const SizedBox(),
      locale: const Locale('fr'),
      blocs: appBlocs,
      onGenerateRoute: appRoute,
      settle: false,
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  routes.forEach((route, expected) {
    final (arguments, screen) = expected;

    testWidgets('$route builds $screen', (tester) async {
      await openRoute(tester, route, arguments);

      expect(tester.takeException(), isNull);
      expect(find.byType(screen), findsOneWidget);

      // Some screens wait a moment before their first step
      await tester.pump(const Duration(seconds: 3));
    });

    // The owner's rule, 2026-12-09: no word of the app is cut off
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('$route: whole on a phone in ${locale.languageCode}', (
        tester,
      ) async {
        await openRoute(tester, route, arguments, locale);

        for (final text in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          expect(
            text.didExceedMaxLines,
            isFalse,
            reason: text.text.toPlainText(),
          );
          // Nor at its foot, in a box lower than its letters (an icon's line
          // is rounded up, by less than a pixel)
          if (text.overflow != TextOverflow.visible) {
            expect(
              text.getMaxIntrinsicHeight(text.size.width) - text.size.height,
              lessThan(1),
              reason: text.text.toPlainText(),
            );
          }
        }
        await tester.pump(const Duration(seconds: 3));
      });
    }
  });

  group('a page\'s own version check', () {
    // The splash checks the version as it opens; the settings only when the
    // manager asks
    for (final (route, atOnce) in [
      (AppRoutes.splash, 1),
      (AppRoutes.settings, 0),
    ]) {
      testWidgets('$route: never made twice, and ended with the page', (
        tester,
      ) async {
        final made = <MockAppVersionBloc>[];
        await sl.unregister<AppVersionBloc>();
        sl.registerFactory<AppVersionBloc>(() {
          final bloc = MockAppVersionBloc();
          whenListen(
            bloc,
            const Stream<AppVersionState>.empty(),
            initialState: const AppVersionState(),
          );
          made.add(bloc);
          return bloc;
        });

        await openRoute(tester, route);
        await redrawApp(tester);

        expect(
          made,
          hasLength(atOnce),
          reason: 'each redraw of the app made another one',
        );

        navigatorKey.currentState!.pop();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 3));

        for (final bloc in made) {
          verify(() => bloc.close()).called(1);
        }
      });
    }
  });

  group('a page asks for its data once, and not again at a redraw', () {
    // Typed: through `dynamic`, the matcher reached add() as null and the
    // call was never recorded
    Future<void> asksOnce<E extends Object>(
      WidgetTester tester,
      String route,
      Bloc<E, Object?> bloc,
      E expected, [
      Object? arguments,
    ]) async {
      await openRoute(tester, route, arguments);

      final asked = verify(() => bloc.add(captureAny<E>())).captured;
      expect(asked, [expected], reason: route);

      await redrawApp(tester);
      verifyNever(() => bloc.add(any<E>()));
    }

    testWidgets('the account to edit', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.editProfile,
        profile,
        const GetProfileEvent(),
      );
    });

    testWidgets('the users', (tester) async {
      await openRoute(tester, AppRoutes.users);
      expect(verify(() => users.add(captureAny())).captured, const [
        LoadUsersEvent(),
        // (the choice of a place's kind, on its card)
        LoadPlaceKindsEvent(),
      ]);

      await redrawApp(tester);
      verifyNever(() => users.add(any()));
    });

    testWidgets('the platform\'s settings', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.dashboard,
        dashboard,
        const LoadSettingsEvent(),
      );
    });

    testWidgets('the delivery zones', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.deliveryAreas,
        deliveryAreas,
        const LoadDeliveryAreasEvent(),
      );
    });

    testWidgets('the delivery fee by hour', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.deliveryFeeSessions,
        deliveryFeeSessions,
        const LoadDeliveryFeeSessionsEvent(),
      );
    });

    testWidgets('the delivery fee in the rain', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.rainFee,
        rainFee,
        const LoadRainFeeEvent(),
      );
    });

    testWidgets('each restaurant\'s commission', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.restaurantCommissions,
        commissions,
        const LoadCommissionsEvent(party: CommissionParty.restaurants),
      );
      expect(
        tester.widget<CommissionsScreen>(find.byType(CommissionsScreen)).party,
        CommissionParty.restaurants,
      );
    });

    testWidgets('each driver\'s commission', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.driverCommissions,
        commissions,
        const LoadCommissionsEvent(party: CommissionParty.drivers),
      );
      expect(
        tester.widget<CommissionsScreen>(find.byType(CommissionsScreen)).party,
        CommissionParty.drivers,
      );
    });

    testWidgets('the most each driver carries', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.driverWeightLimits,
        commissions,
        const LoadCommissionsEvent(party: CommissionParty.driverWeights),
      );
      expect(
        tester.widget<CommissionsScreen>(find.byType(CommissionsScreen)).party,
        CommissionParty.driverWeights,
      );
    });

    testWidgets('today\'s orders', (tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await asksOnce(
        tester,
        AppRoutes.orders,
        orders,
        LoadOrdersEvent(OrdersQuery(from: today, to: today)),
      );
    });

    testWidgets('the orders of a code, of every day', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.orders,
        orders,
        const LoadOrdersEvent(OrdersQuery(couponId: 31)),
        <String, dynamic>{'couponId': 31, 'label': 'FB10'},
      );
      expect(
        tester.widget<OrdersScreen>(find.byType(OrdersScreen)).label,
        'FB10',
      );
    });

    testWidgets('the orders of a campaign, of every day', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.orders,
        orders,
        const LoadOrdersEvent(OrdersQuery(campaignId: 8)),
        <String, dynamic>{'campaignId': 8, 'label': 'Ramadan'},
      );
    });

    testWidgets('the campaigns', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.campaigns,
        campaigns,
        const LoadCampaignsEvent(),
      );
    });

    testWidgets('the shops\' catalog, and the product its form edits', (
      tester,
    ) async {
      await asksOnce(
        tester,
        AppRoutes.catalog,
        catalog,
        const LoadCatalogEvent(),
      );

      const semolina = CatalogProduct(
        id: 4,
        name: 'Semoule fine',
        unit: SaleUnit.kg,
      );
      verify(
        () => storeCategories.add(const LoadStoreCategoriesEvent()),
      ).called(1);
      final flour = StoreCategoryModel.fromJson(storeCategoryJson());
      final stores = KindModel.fromJson(kindJson(id: 8, storeType: 'store'));
      await openRoute(tester, AppRoutes.catalogProduct, (
        product: semolina,
        categories: <StoreCategory>[flour],
        kinds: <Kind>[stores],
        kindId: 8,
      ));
      final form = tester.widget<CatalogProductScreen>(
        find.byType(CatalogProductScreen),
      );
      expect(form.product, semolina);
      expect(form.categories, [flour]);
      expect(form.kinds, [stores]);
      expect(form.kindId, 8);
    });

    testWidgets('the catalog opens on the products a number counts', (
      tester,
    ) async {
      const query = CatalogQuery(
        status: ProductStatus.imported,
        source: 'stock',
      );
      await asksOnce(
        tester,
        AppRoutes.catalog,
        catalog,
        const LoadCatalogEvent(query),
        query,
      );
    });

    testWidgets('the checks of the catalog, and the one it opens', (
      tester,
    ) async {
      const query = ChecksQuery(visit: 'v-1');
      await openRoute(tester, AppRoutes.catalogChecks, (
        query: query,
        of: 'Superette Nour · Blida',
      ));
      verify(() => catalogReview.getChecks(query, 1)).called(1);
      verify(
        () => storeCategories.add(const LoadStoreCategoriesEvent()),
      ).called(1);
      expect(find.text('Superette Nour · Blida'), findsOneWidget);

      final check = CatalogCheck(
        id: 31,
        result: CheckResult.corrected,
        state: CheckState.waiting,
        after: const {'name': 'Semoule extra fine'},
        checkedAt: DateTime(2026, 9, 30),
      );
      when(
        () => catalogReview.decide(
          31,
          isTaken: false,
          fields: any(named: 'fields'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => Right(check));
      await openRoute(tester, AppRoutes.catalogCheck, (
        check: check,
        categories: const <StoreCategory>[],
      ));
      await tester.tap(
        find.text(lookupAppLocalizations(const Locale('en')).reject),
      );
      await tester.pump();
      verify(
        () => catalogReview.decide(31, isTaken: false, note: ''),
      ).called(1);
    });

    testWidgets('the categories of the shops\' products, and the one its form '
        'edits', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.storeCategories,
        storeCategories,
        const LoadStoreCategoriesEvent(),
      );

      final flour = StoreCategoryModel.fromJson(storeCategoryJson());
      final stores = KindModel.fromJson(kindJson(storeType: 'store'));
      await openRoute(tester, AppRoutes.storeCategory, (
        category: flour,
        kinds: <Kind>[stores],
      ));
      final form = tester.widget<StoreCategoryScreen>(
        find.byType(StoreCategoryScreen),
      );
      expect(form.category, flour);
      expect(form.kinds, [stores]);
    });

    testWidgets('the kinds of places, and the kind its form edits', (
      tester,
    ) async {
      await asksOnce(tester, AppRoutes.kinds, kinds, const LoadKindsEvent());

      final stores = KindModel.fromJson(kindJson());
      await openRoute(tester, AppRoutes.kind, stores);
      expect(tester.widget<KindScreen>(find.byType(KindScreen)).kind, stores);
    });

    testWidgets('the restaurants and stores to hide from customers', (
      tester,
    ) async {
      await asksOnce(tester, AppRoutes.places, places, const LoadPlacesEvent());
    });

    testWidgets('a restaurant\'s menu, its options, its ingredients and a '
        'category\'s dishes', (tester) async {
      const load = LoadMenuListEvent();
      await asksOnce<MenuListEvent>(
        tester,
        AppRoutes.placeMenu,
        menuCategories,
        load,
        place,
      );
      await asksOnce<MenuListEvent>(
        tester,
        AppRoutes.menuOptions,
        menuOptions,
        load,
        4,
      );
      await asksOnce<MenuListEvent>(
        tester,
        AppRoutes.menuIngredients,
        menuIngredients,
        load,
        4,
      );
      await asksOnce<MenuListEvent>(
        tester,
        AppRoutes.categoryDishes,
        dishes,
        load,
        (restaurantId: 4, category: pizzas),
      );
      expect(menuOf, {
        MenuCategoriesBloc: 4,
        MenuOptionsBloc: 4,
        MenuIngredientsBloc: 4,
        DishesBloc: (restaurantId: 4, id: 3),
      });
    });

    testWidgets('a new category\'s form: nothing', (tester) async {
      await openRoute(tester, AppRoutes.menuCategory, (
        restaurantId: 4,
        category: null,
      ));

      expect(
        tester
            .widget<MenuCategoryScreen>(find.byType(MenuCategoryScreen))
            .category,
        isNull,
      );
      expect(menuOf, {MenuCategoriesBloc: 4});
      verifyNever(() => menuCategories.add(any()));
    });

    testWidgets('a new dish\'s form: the restaurant\'s categories, its '
        'options and its ingredients', (tester) async {
      const newDish = (restaurantId: 4, category: pizzas, dish: null);
      await asksOnce<MenuListEvent>(
        tester,
        AppRoutes.dish,
        menuCategories,
        const LoadMenuListEvent(),
        newDish,
      );
      verify(() => menuOptions.add(const LoadMenuListEvent())).called(1);
      verify(() => menuIngredients.add(const LoadMenuListEvent())).called(1);
      verifyNever(() => dishes.add(any()));
      expect(menuOf, {
        MenuCategoriesBloc: 4,
        MenuOptionsBloc: 4,
        MenuIngredientsBloc: 4,
        DishesBloc: (restaurantId: 4, id: 3),
      });
      expect(
        tester.widget<DishScreen>(find.byType(DishScreen)).dish,
        isNull,
      );
    });

    testWidgets('a store\'s products', (tester) async {
      await asksOnce<StoreProductsEvent>(
        tester,
        AppRoutes.placeProducts,
        storeProducts,
        const LoadProductsEvent(),
        store,
      );
      expect(menuOf, {StoreProductsBloc: 9});
    });

    testWidgets('a new product\'s form: the stores\' categories', (
      tester,
    ) async {
      await asksOnce<StoreCategoriesEvent>(
        tester,
        AppRoutes.placeProduct,
        storeCategories,
        const LoadStoreCategoriesEvent(),
        (place: store, product: null),
      );
      verifyNever(() => productForm.add(any()));
      expect(
        tester
            .widget<StoreProductScreen>(find.byType(StoreProductScreen))
            .product,
        isNull,
      );
    });

    testWidgets('the messages', (tester) async {
      await asksOnce<MessagesEvent>(
        tester,
        AppRoutes.messages,
        messages,
        const LoadMessagesEvent(),
      );
    });

    testWidgets('the conversation of whoever it was opened for', (
      tester,
    ) async {
      await asksOnce<ConversationEvent>(
        tester,
        AppRoutes.conversation,
        conversation,
        const LoadConversationEvent(),
        karim,
      );
      expect(menuOf, {ConversationBloc: 12});
    });

    testWidgets('anyone who can be written to: every active account', (
      tester,
    ) async {
      await asksOnce(
        tester,
        AppRoutes.personPicker,
        users,
        const FilterUsersEvent(status: UserStatus.active),
      );
      expect(
        tester
            .widget<CustomerPickerScreen>(find.byType(CustomerPickerScreen))
            .anyone,
        isTrue,
      );
    });

    testWidgets('the apps\' status', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.appsStatus,
        appsStatus,
        const LoadAppsStatusEvent(),
      );
    });

    testWidgets('the campaigns a code can join, to choose one', (
      tester,
    ) async {
      await asksOnce(
        tester,
        AppRoutes.campaignPicker,
        campaigns,
        const LoadCampaignsEvent(),
      );
      expect(
        tester.widget<CampaignsScreen>(find.byType(CampaignsScreen)).picking,
        isTrue,
      );
    });

    testWidgets('one campaign', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.campaign,
        campaigns,
        const LoadCampaignEvent(8),
        <String, dynamic>{'id': 8},
      );
      expect(tester.widget<CampaignScreen>(find.byType(CampaignScreen)).id, 8);
    });

    testWidgets('what one code brought', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.couponResults,
        campaigns,
        const LoadCouponResultsEvent(31),
        <String, dynamic>{'id': 31},
      );
    });

    testWidgets('the customers a coupon can be for', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.customerPicker,
        users,
        const FilterUsersEvent(role: UserRole.customer),
      );
    });

    testWidgets('one order, whole', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.orderDetails,
        orders,
        const LoadOrderDetailsEvent(41),
        <String, dynamic>{'id': 41},
      );
      expect(
        tester.widget<OrderDetailsScreen>(find.byType(OrderDetailsScreen)).orderId,
        41,
      );
    });

    testWidgets('a kind of coupon', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.deliveryCoupons,
        coupons,
        const LoadCouponsEvent(refresh: true, discountTarget: 'delivery_fee'),
      );
    });

    testWidgets('the payments sent from the apps', (tester) async {
      await asksOnce(
        tester,
        AppRoutes.bankArchive,
        bank,
        const GetTransactionsEvent(),
      );
    });
  });

  // A tap on the notification of a payment to confirm
  testWidgets('the history of payments opens on those that wait', (
    tester,
  ) async {
    await openRoute(tester, AppRoutes.bankArchive, 'pending');

    verify(
      () => bank.add(const GetTransactionsEvent(status: 'pending')),
    ).called(1);
  });

  // As when a page is reloaded in a browser, which keeps its name alone
  for (final route in [
    AppRoutes.placeMenu,
    AppRoutes.menuOptions,
    AppRoutes.menuIngredients,
    AppRoutes.categoryDishes,
    AppRoutes.menuCategory,
    AppRoutes.dish,
    AppRoutes.placeProducts,
    AppRoutes.placeProduct,
    AppRoutes.conversation,
  ]) {
    testWidgets('$route without whose it is says so', (tester) async {
      await openRoute(tester, route);

      expect(
        find.text(
          lookupAppLocalizations(const Locale('en')).invalidRouteArguments,
        ),
        findsOneWidget,
      );
    });
  }

  test('every route the table knows is opened above', () {
    // Read from the sources: AppRoutes' names and values, and the names the
    // table uses
    final values = {
      for (final m in RegExp(
        r'''static const String (\w+) =\s*['"]([^'"]+)['"];''',
      ).allMatches(File('lib/core/routes/app_routes.dart').readAsStringSync()))
        m[1]!: m[2]!,
    };
    final generated = {
      for (final m in RegExp(r'AppRoutes\.(\w+): \(context\)').allMatches(
        File('lib/core/routes/route_generator.dart').readAsStringSync(),
      ))
        values[m[1]!]!,
    };

    // The splash route is tested with the app (its bloc runs for real)
    expect(generated, hasLength(greaterThan(40)), reason: 'the table was read');
    expect({...routes.keys, AppRoutes.splash}, containsAll(generated));
  });
}
