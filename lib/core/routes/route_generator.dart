import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/auth/presentation/screens/splash_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/login_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/reset_password_unauthenticated_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/account_status_screen.dart';
import 'package:delivery_manager/features/auth/presentation/screens/verify_email_otp_screen.dart';
import 'package:delivery_manager/features/home/presentation/screens/main_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/profile_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/change_password_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/change_email_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/verify_email_change_otp_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/reset_password_authenticated_screen.dart';
import 'package:delivery_manager/features/profile/presentation/screens/verify_delete_account_otp_screen.dart';
import 'package:delivery_manager/features/profile/presentation/controller/profile_bloc.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_bloc.dart';
import 'package:delivery_manager/features/auth/presentation/controller/splash_bloc.dart';
import 'package:delivery_manager/features/settings/presentation/screens/settings_screen.dart';
import 'package:delivery_manager/features/settings/presentation/screens/about_screen.dart';
import 'package:delivery_manager/features/localization/presentation/controller/localization_bloc.dart';
import 'package:delivery_manager/features/localization/presentation/screens/first_run_language_screen.dart';
import 'package:delivery_manager/features/app_version/presentation/controller/app_version_bloc.dart';
import 'package:delivery_manager/features/app_version/presentation/screens/update_required_screen.dart';
import 'package:delivery_manager/features/app_version/domain/entities/app_version.dart';
import 'package:delivery_manager/features/bank/presentation/screens/bank_main_screen.dart';
import 'package:delivery_manager/features/bank/presentation/screens/receivables_payables_screen.dart';
import 'package:delivery_manager/features/bank/presentation/screens/new_transaction_screen.dart';
import 'package:delivery_manager/features/bank/presentation/screens/bank_archive_screen.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_bloc.dart';
import 'package:delivery_manager/features/bank/presentation/screens/driver_debt_details_screen.dart';
import 'package:delivery_manager/features/bank/domain/entities/restaurant_debt.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_main_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_restaurant_detail_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_driver_detail_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_money_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_orders_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_ratings_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_overview_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_restaurants_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_restaurant_detail_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_drivers_screen.dart';
import 'package:delivery_manager/features/statistics/presentation/screens/statistics_performance_driver_detail_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/coupons_home_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/coupons_list_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/delivery_zones_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/customer_picker_screen.dart';
import 'package:delivery_manager/core/utils/enums.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_bloc.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_event.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/screens/delivery_areas_screen.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_bloc.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_event.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/screens/delivery_fee_sessions_screen.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_bloc.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_event.dart';
import 'package:delivery_manager/features/app_status/presentation/screens/apps_status_screen.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_bloc.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_event.dart';
import 'package:delivery_manager/features/rain_fee/presentation/screens/rain_fee_screen.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_bloc.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_event.dart';
import 'package:delivery_manager/features/commissions/presentation/screens/commissions_screen.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaign_screen.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaigns_screen.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/coupon_results_screen.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/screens/catalog_product_screen.dart';
import 'package:delivery_manager/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/paged_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/progress_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/review_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_check_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_checks_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_progress_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_visits_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/scan_screen.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/screens/kind_screen.dart';
import 'package:delivery_manager/features/kinds/presentation/screens/kinds_screen.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/screens/store_categories_screen.dart';
import 'package:delivery_manager/features/store_categories/presentation/screens/store_category_screen.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_ingredients_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/screens/category_dishes_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/dish_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_categories_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_category_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_options_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/store_product_screen.dart';
import 'package:delivery_manager/features/menu/presentation/screens/store_products_screen.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_event.dart';
import 'package:delivery_manager/features/messages/presentation/screens/conversation_screen.dart';
import 'package:delivery_manager/features/messages/presentation/screens/messages_screen.dart';
import 'package:delivery_manager/features/messages/presentation/screens/new_message_screen.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_bloc.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_event.dart';
import 'package:delivery_manager/features/places/presentation/screens/places_screen.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/screens/order_details_screen.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/users/presentation/screens/users_screen.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_bloc.dart';
import 'package:delivery_manager/features/users/domain/entities/managed_user.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_event.dart';
import 'package:delivery_manager/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:delivery_manager/features/dashboard/presentation/screens/dashboard_category_screen.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_bloc.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

/// Route generator for the application
///
/// This class handles all route generation and navigation setup.
/// It provides a centralized location for managing routes and their
/// associated BLoC providers.
class RouteGenerator {
  /// A name the table doesn't know: a readable page instead of the error
  /// MaterialApp throws without it.
  static Route<dynamic> unknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (context) => Scaffold(
        body: Center(child: Text(AppLocalizations.of(context)!.pageNotFound)),
      ),
    );
  }

  /// A page opened without what it needs, as when it is reloaded in a browser.
  static Widget _invalidArguments(BuildContext context) => Scaffold(
    body: Center(
      child: Text(AppLocalizations.of(context)!.invalidRouteArguments),
    ),
  );

  /// Generate routes for the MaterialApp
  ///
  /// Returns a map of route names to route builders.
  /// Each route is configured with the necessary BLoC providers.
  static Map<String, WidgetBuilder> generateRoutes() {
    return {
      AppRoutes.firstRunLanguage: (context) => BlocProvider.value(
        value: context.read<LocalizationBloc>(),
        child: const FirstRunLanguageScreen(),
      ),
      AppRoutes.splash: (context) => BlocProvider(
        create: (context) => sl<AppVersionBloc>(),
        child: BlocProvider(
          create: (context) => SplashBloc(
            authBloc: context.read<AuthBloc>(),
            appVersionBloc: context.read<AppVersionBloc>(),
          ),
          child: const SplashScreen(),
        ),
      ),
      AppRoutes.login: (context) => const LoginScreen(),
      AppRoutes.loginEmail: (context) => const LoginScreen(withEmail: true),
      AppRoutes.main: (context) => const MainScreen(),
      AppRoutes.profile: (context) => BlocProvider(
        create: (context) => sl<ProfileBloc>(),
        child: const ProfileScreen(),
      ),
      // The screen asks for the profile itself
      AppRoutes.editProfile: (context) => BlocProvider(
        create: (context) => sl<ProfileBloc>(),
        child: const EditProfileScreen(),
      ),
      AppRoutes.changePassword: (context) => BlocProvider(
        create: (context) => sl<ProfileBloc>(),
        child: const ChangePasswordScreen(),
      ),
      AppRoutes.changeEmail: (context) => BlocProvider(
        create: (context) => sl<ProfileBloc>(),
        child: const ChangeEmailScreen(),
      ),
      AppRoutes.verifyEmailChangeOtp: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args == null || args is! Map<String, dynamic>) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return BlocProvider(
          create: (context) => sl<ProfileBloc>(),
          child: VerifyEmailChangeOtpScreen(
            newEmail: args['newEmail'] as String? ?? '',
          ),
        );
      },
      AppRoutes.resetPasswordAuthenticated: (context) => BlocProvider(
        create: (context) => sl<ProfileBloc>(),
        child: const ResetPasswordAuthenticatedScreen(),
      ),
      AppRoutes.verifyDeleteAccountOtp: (context) => BlocProvider(
        create: (context) => sl<ProfileBloc>(),
        child: const VerifyDeleteAccountOtpScreen(),
      ),
      AppRoutes.settings: (context) => BlocProvider.value(
        value: context.read<LocalizationBloc>(),
        child: BlocProvider(
          create: (context) => sl<AppVersionBloc>(),
          child: const SettingsScreen(),
        ),
      ),
      AppRoutes.about: (context) => const AboutScreen(),
      AppRoutes.updateRequired: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args == null || args is! Map<String, dynamic>) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        final appVersion = args['appVersion'];
        final userCurrentVersion = args['userCurrentVersion'];
        if (appVersion == null || appVersion is! AppVersion) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidAppVersionArgument)),
          );
        }
        return UpdateRequiredScreen(
          appVersion: appVersion,
          userCurrentVersion: userCurrentVersion as String? ?? 'Unknown',
        );
      },
      AppRoutes.accountStatus: (context) => const AccountStatusScreen(),
      AppRoutes.verifyEmailOtp: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args == null || args is! Map<String, dynamic>) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return VerifyEmailOtpScreen(email: args['email'] as String? ?? '');
      },
      AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
      AppRoutes.resetPasswordUnauthenticated: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args == null || args is! Map<String, String>) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return ResetPasswordUnauthenticatedScreen(
          email: args['email'] ?? '',
          otp: args['otp'] ?? '',
        );
      },
      // Bank routes
      AppRoutes.bank: (context) => const BankMainScreen(),
      AppRoutes.bankReceivables: (context) => BlocProvider(
        create: (context) => sl<BankBloc>(),
        child: const ReceivablesPayablesScreen(),
      ),
      AppRoutes.bankNewTransaction: (context) => BlocProvider(
        create: (context) => sl<BankBloc>(),
        child: const NewTransactionScreen(),
      ),
      AppRoutes.bankArchive: (context) => BlocProvider(
        create: (context) => sl<BankBloc>(),
        child: BankArchiveScreen(
          status: switch (ModalRoute.of(context)?.settings.arguments) {
            final String status => status,
            _ => null,
          },
        ),
      ),
      AppRoutes.driverDebtDetails: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;

        // Support both Map arguments (with date range) and direct RestaurantDebt
        RestaurantDebt? item;
        String? period;
        DateTime? dateFrom;
        DateTime? dateTo;

        if (args is Map<String, dynamic>) {
          // Whatever else came is not an amount (a cast broke the page)
          final given = args['item'];
          item = given is RestaurantDebt ? given : null;
          period = args['period'] is String ? args['period'] : null;
          dateFrom = args['dateFrom'] is DateTime ? args['dateFrom'] : null;
          dateTo = args['dateTo'] is DateTime ? args['dateTo'] : null;
        } else if (args is RestaurantDebt) {
          item = args;
        }

        if (item == null) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return BlocProvider(
          create: (context) => sl<BankBloc>(),
          child: DriverDebtDetailsScreen(
            debtItem: item,
            initialPeriod: period,
            initialDateFrom: dateFrom,
            initialDateTo: dateTo,
          ),
        );
      },
      // Statistics routes
      AppRoutes.statistics: (context) => const StatisticsMainScreen(),
      AppRoutes.statisticsMoney: (context) => const StatisticsMoneyScreen(),
      AppRoutes.statisticsMoneyOverview: (context) =>
          const StatisticsMoneyOverviewScreen(),
      AppRoutes.statisticsMoneyRestaurants: (context) =>
          const StatisticsMoneyRestaurantsScreen(),
      AppRoutes.statisticsMoneyRestaurantDetail: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        // An id and a name, or the page says so (a cast broke the page)
        if (args is! Map<String, dynamic> ||
            args['id'] is! int ||
            args['name'] is! String) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return StatisticsMoneyRestaurantDetailScreen(
          restaurantId: args['id'] as int,
          restaurantName: args['name'] as String,
        );
      },
      AppRoutes.statisticsMoneyDrivers: (context) =>
          const StatisticsMoneyDriversScreen(),
      AppRoutes.statisticsMoneyDriverDetail: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        // An id and a name, or the page says so (a cast broke the page)
        if (args is! Map<String, dynamic> ||
            args['id'] is! int ||
            args['name'] is! String) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return StatisticsMoneyDriverDetailScreen(
          driverId: args['id'] as int,
          driverName: args['name'] as String,
        );
      },
      AppRoutes.statisticsOrders: (context) => const StatisticsOrdersScreen(),
      AppRoutes.statisticsOrdersOverview: (context) =>
          const StatisticsOrdersOverviewScreen(),
      AppRoutes.statisticsOrdersRestaurants: (context) =>
          const StatisticsOrdersRestaurantsScreen(),
      AppRoutes.statisticsOrdersDrivers: (context) =>
          const StatisticsOrdersDriversScreen(),
      AppRoutes.statisticsRatings: (context) => const StatisticsRatingsScreen(),
      AppRoutes.statisticsRatingsOverview: (context) =>
          const StatisticsRatingsOverviewScreen(),
      AppRoutes.statisticsRatingsRestaurants: (context) =>
          const StatisticsRatingsRestaurantsScreen(),
      AppRoutes.statisticsRatingsDrivers: (context) =>
          const StatisticsRatingsDriversScreen(),
      AppRoutes.statisticsPerformance: (context) =>
          const StatisticsPerformanceScreen(),
      AppRoutes.statisticsPerformanceOverview: (context) =>
          const StatisticsPerformanceOverviewScreen(),
      AppRoutes.statisticsPerformanceRestaurants: (context) =>
          const StatisticsPerformanceRestaurantsScreen(),
      AppRoutes.statisticsPerformanceRestaurantDetail: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        // An id and a name, or the page says so (a cast broke the page)
        if (args is! Map<String, dynamic> ||
            args['id'] is! int ||
            args['name'] is! String) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return StatisticsPerformanceRestaurantDetailScreen(
          restaurantId: args['id'] as int,
          restaurantName: args['name'] as String,
        );
      },
      AppRoutes.statisticsPerformanceDrivers: (context) =>
          const StatisticsPerformanceDriversScreen(),
      AppRoutes.statisticsPerformanceDriverDetail: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        // An id and a name, or the page says so (a cast broke the page)
        if (args is! Map<String, dynamic> ||
            args['id'] is! int ||
            args['name'] is! String) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        return StatisticsPerformanceDriverDetailScreen(
          driverId: args['id'] as int,
          driverName: args['name'] as String,
        );
      },
      AppRoutes.coupons: (context) => const CouponsHomeScreen(),
      AppRoutes.restaurantCoupons: (context) => BlocProvider(
        create: (context) => sl<CouponsBloc>(),
        child: CouponsListScreen(
          title: AppLocalizations.of(context)!.restaurantCoupons,
          discountTarget: 'subtotal',
        ),
      ),
      AppRoutes.deliveryCoupons: (context) => BlocProvider(
        create: (context) => sl<CouponsBloc>(),
        child: CouponsListScreen(
          title: AppLocalizations.of(context)!.deliveryCoupons,
          discountTarget: 'delivery_fee',
        ),
      ),
      AppRoutes.globalCoupons: (context) => BlocProvider(
        create: (context) => sl<CouponsBloc>(),
        child: CouponsListScreen(
          title: AppLocalizations.of(context)!.globalCoupons,
          discountTarget: 'final_total',
        ),
      ),
      // Its own bloc: the coupon form's is not above the navigator, and
      // the page found none (an error page)
      AppRoutes.deliveryZones: (context) => BlocProvider(
        create: (context) => sl<CouponsBloc>(),
        child: const DeliveryZonesScreen(),
      ),
      AppRoutes.customerPicker: (context) => BlocProvider(
        create: (context) => sl<UsersBloc>()
          ..add(const FilterUsersEvent(role: UserRole.customer)),
        child: const CustomerPickerScreen(),
      ),
      // Where customers can order
      AppRoutes.deliveryAreas: (context) => BlocProvider(
        create: (context) =>
            sl<DeliveryAreasBloc>()..add(const LoadDeliveryAreasEvent()),
        child: const DeliveryAreasScreen(),
      ),
      // A price per metre at chosen hours
      AppRoutes.deliveryFeeSessions: (context) => BlocProvider(
        create: (context) =>
            sl<DeliveryFeeSessionsBloc>()
              ..add(const LoadDeliveryFeeSessionsEvent()),
        child: const DeliveryFeeSessionsScreen(),
      ),
      // A delivery costs more while it rains
      AppRoutes.rainFee: (context) => BlocProvider(
        create: (context) => sl<RainFeeBloc>()..add(const LoadRainFeeEvent()),
        child: const RainFeeScreen(),
      ),
      // The other apps Online, Offline or Preview
      AppRoutes.appsStatus: (context) => BlocProvider(
        create: (context) =>
            sl<AppsStatusBloc>()..add(const LoadAppsStatusEvent()),
        child: const AppsStatusScreen(),
      ),
      // Each restaurant's and each driver's own commission
      AppRoutes.restaurantCommissions: (context) => BlocProvider(
        create: (context) =>
            sl<CommissionsBloc>()..add(
              const LoadCommissionsEvent(party: CommissionParty.restaurants),
            ),
        child: const CommissionsScreen(party: CommissionParty.restaurants),
      ),
      AppRoutes.driverCommissions: (context) => BlocProvider(
        create: (context) =>
            sl<CommissionsBloc>()
              ..add(const LoadCommissionsEvent(party: CommissionParty.drivers)),
        child: const CommissionsScreen(party: CommissionParty.drivers),
      ),
      // The most each driver carries in one order
      AppRoutes.driverWeightLimits: (context) => BlocProvider(
        create: (context) =>
            sl<CommissionsBloc>()..add(
              const LoadCommissionsEvent(party: CommissionParty.driverWeights),
            ),
        child: const CommissionsScreen(party: CommissionParty.driverWeights),
      ),
      // Every order, or a code's or a campaign's; one whole, with its timeline
      AppRoutes.orders: (context) {
        final (couponId, campaignId, label) =
            switch (ModalRoute.of(context)?.settings.arguments) {
              {'couponId': final int id, 'label': final String label} => (
                id,
                null,
                label,
              ),
              {'campaignId': final int id, 'label': final String label} => (
                null,
                id,
                label,
              ),
              _ => (null, null, null),
            };
        return BlocProvider(
          create: (context) => sl<OrdersBloc>(),
          child: OrdersScreen(
            couponId: couponId,
            campaignId: campaignId,
            label: label,
          ),
        );
      },
      AppRoutes.orderDetails: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is! Map<String, dynamic> || args['id'] is! int) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        final id = args['id'] as int;
        return BlocProvider(
          create: (context) => sl<OrdersBloc>()..add(LoadOrderDetailsEvent(id)),
          child: OrderDetailsScreen(orderId: id),
        );
      },
      // The advertising campaigns; one; what one code brought
      AppRoutes.campaigns: (context) => BlocProvider(
        create: (context) => sl<CampaignsBloc>(),
        child: const CampaignsScreen(),
      ),
      AppRoutes.campaignPicker: (context) => BlocProvider(
        create: (context) => sl<CampaignsBloc>(),
        child: const CampaignsScreen(picking: true),
      ),
      AppRoutes.campaign: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args case {'id': final int id}) {
          return BlocProvider(
            create: (context) => sl<CampaignsBloc>(),
            child: CampaignScreen(id: id),
          );
        }
        return Scaffold(
          body: Center(
            child: Text(AppLocalizations.of(context)!.invalidRouteArguments),
          ),
        );
      },
      AppRoutes.couponResults: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args case {'id': final int id}) {
          return BlocProvider(
            create: (context) => sl<CampaignsBloc>(),
            child: CouponResultsScreen(couponId: id),
          );
        }
        return Scaffold(
          body: Center(
            child: Text(AppLocalizations.of(context)!.invalidRouteArguments),
          ),
        );
      },
      // The catalog the shops choose their products from; a product's form
      AppRoutes.catalog: (context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => sl<CatalogBloc>()),
          BlocProvider(create: (context) => sl<StoreCategoriesBloc>()),
        ],
        child: CatalogScreen(
          query:
              ModalRoute.of(context)?.settings.arguments as CatalogQuery? ??
              const CatalogQuery(),
        ),
      ),
      AppRoutes.catalogProduct: (context) {
        final given =
            ModalRoute.of(context)?.settings.arguments
                as ({
                  CatalogProduct? product,
                  List<StoreCategory> categories,
                  List<Kind> kinds,
                  int? kindId,
                })?;
        return BlocProvider(
          create: (context) => sl<CatalogBloc>(),
          child: CatalogProductScreen(
            product: given?.product,
            categories: given?.categories ?? const [],
            kinds: given?.kinds ?? const [],
            kindId: given?.kindId,
          ),
        );
      },
      // Those products checked in the shops
      AppRoutes.scan: (context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => sl<ScanBloc>()),
          // The app's own, which goes on once the page is closed
          BlocProvider.value(value: sl<CatalogSyncBloc>()),
        ],
        child: const ScanScreen(),
      ),
      // What was said of them there, read at the office
      AppRoutes.catalogChecks: (context) {
        final given =
            ModalRoute.of(context)?.settings.arguments
                as ({ChecksQuery query, String? of})?;
        final query = given?.query ?? const ChecksQuery();
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              // (read with the categories, not once they are here)
              lazy: false,
              create: (context) => PagedBloc<CatalogCheck>(
                (page) =>
                    sl<BaseCatalogReviewRepository>().getChecks(query, page),
              )..add(const LoadRowsEvent()),
            ),
            BlocProvider(
              create: (context) =>
                  sl<StoreCategoriesBloc>()
                    ..add(const LoadStoreCategoriesEvent()),
            ),
          ],
          child: CatalogChecksScreen(query: query, of: given?.of),
        );
      },
      AppRoutes.catalogCheck: (context) {
        final given =
            ModalRoute.of(context)!.settings.arguments!
                as ({CatalogCheck check, List<StoreCategory> categories});
        return BlocProvider(
          create: (context) => ReviewBloc(sl(), id: given.check.id),
          child: CatalogCheckScreen(
            check: given.check,
            categories: given.categories,
          ),
        );
      },
      AppRoutes.catalogVisits: (context) => BlocProvider(
        create: (context) => PagedBloc<PastVisit>(
          (page) => sl<BaseCatalogReviewRepository>().getVisits(page),
        )..add(const LoadRowsEvent()),
        child: const CatalogVisitsScreen(),
      ),
      AppRoutes.catalogProgress: (context) => BlocProvider(
        create: (context) =>
            ProgressBloc(sl())..add(const LoadProgressEvent()),
        child: const CatalogProgressScreen(),
      ),
      // The categories of the shops' products; a category's form
      AppRoutes.storeCategories: (context) => BlocProvider(
        create: (context) => sl<StoreCategoriesBloc>(),
        child: const StoreCategoriesScreen(),
      ),
      AppRoutes.storeCategory: (context) {
        final given =
            ModalRoute.of(context)?.settings.arguments
                as ({StoreCategory? category, List<Kind> kinds})?;
        return BlocProvider(
          create: (context) => sl<StoreCategoriesBloc>(),
          child: StoreCategoryScreen(
            category: given?.category,
            kinds: given?.kinds ?? const [],
          ),
        );
      },
      // The kinds of places on the customer's home; a kind's form
      AppRoutes.kinds: (context) => BlocProvider(
        create: (context) => sl<KindsBloc>(),
        child: const KindsScreen(),
      ),
      AppRoutes.kind: (context) => BlocProvider(
        create: (context) => sl<KindsBloc>(),
        child: KindScreen(
          kind: ModalRoute.of(context)?.settings.arguments as Kind?,
        ),
      ),
      // The messages with the people of the other apps, a new one, one
      // person's conversation, and the search of whom to write to
      AppRoutes.messages: (context) => BlocProvider(
        create: (context) =>
            sl<MessagesBloc>()..add(const LoadMessagesEvent()),
        child: const MessagesScreen(),
      ),
      AppRoutes.newMessage: (context) => const NewMessageScreen(),
      AppRoutes.conversation: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            final Person person => BlocProvider(
              create: (context) => sl<ConversationBloc>(param1: person.id),
              child: ConversationScreen(person: person),
            ),
            _ => _invalidArguments(context),
          },
      AppRoutes.personPicker: (context) => BlocProvider(
        create: (context) => sl<UsersBloc>()
          ..add(const FilterUsersEvent(status: UserStatus.active)),
        child: const CustomerPickerScreen(anyone: true),
      ),
      // The restaurants and stores hidden from customers or shown again
      AppRoutes.places: (context) => BlocProvider(
        create: (context) => sl<PlacesBloc>()..add(const LoadPlacesEvent()),
        child: const PlacesScreen(),
      ),
      // A restaurant's menu: its categories, its options, its ingredients, a
      // category's dishes, and the forms of a category and of a dish
      AppRoutes.placeMenu: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            final Place place => BlocProvider(
              create: (context) => sl<MenuCategoriesBloc>(param1: place.id),
              child: MenuCategoriesScreen(place: place),
            ),
            _ => _invalidArguments(context),
          },
      AppRoutes.menuOptions: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            final int restaurantId => BlocProvider(
              create: (context) => sl<MenuOptionsBloc>(param1: restaurantId),
              child: const MenuOptionsScreen(),
            ),
            _ => _invalidArguments(context),
          },
      AppRoutes.menuIngredients: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            final int restaurantId => BlocProvider<MenuOptionsBloc>(
              create: (context) =>
                  sl<MenuIngredientsBloc>(param1: restaurantId),
              child: const MenuOptionsScreen(isIngredients: true),
            ),
            _ => _invalidArguments(context),
          },
      AppRoutes.categoryDishes: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            (:final int restaurantId, :final MenuCategory category) =>
              BlocProvider(
                create: (context) => sl<DishesBloc>(
                  param1: (restaurantId: restaurantId, id: category.id),
                ),
                child: CategoryDishesScreen(
                  restaurantId: restaurantId,
                  category: category,
                ),
              ),
            _ => _invalidArguments(context),
          },
      AppRoutes.menuCategory: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            (:final int restaurantId, :final MenuCategory? category) =>
              BlocProvider(
                create: (context) =>
                    sl<MenuCategoriesBloc>(param1: restaurantId),
                child: MenuCategoryScreen(
                  restaurantId: restaurantId,
                  category: category,
                ),
              ),
            _ => _invalidArguments(context),
          },
      AppRoutes.dish: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            (
              :final int restaurantId,
              :final MenuCategory category,
              :final MenuItem? dish,
            ) =>
              MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (context) => sl<DishesBloc>(
                      param1: (restaurantId: restaurantId, id: category.id),
                    ),
                  ),
                  BlocProvider(
                    create: (context) =>
                        sl<MenuCategoriesBloc>(param1: restaurantId)
                          ..add(const LoadMenuListEvent()),
                  ),
                  BlocProvider(
                    create: (context) =>
                        sl<MenuOptionsBloc>(param1: restaurantId)
                          ..add(const LoadMenuListEvent()),
                  ),
                  BlocProvider(
                    create: (context) =>
                        sl<MenuIngredientsBloc>(param1: restaurantId)
                          ..add(const LoadMenuListEvent()),
                  ),
                ],
                child: DishScreen(
                  restaurantId: restaurantId,
                  category: category,
                  dish: dish,
                ),
              ),
            _ => _invalidArguments(context),
          },
      // A store's products, and the form of one
      AppRoutes.placeProducts: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            final Place place => BlocProvider(
              create: (context) => sl<StoreProductsBloc>(param1: place.id),
              child: StoreProductsScreen(place: place),
            ),
            _ => _invalidArguments(context),
          },
      AppRoutes.placeProduct: (context) =>
          switch (ModalRoute.of(context)?.settings.arguments) {
            (:final Place place, :final MenuItem? product) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context) => sl<ProductFormBloc>()),
                BlocProvider(
                  create: (context) =>
                      sl<StoreCategoriesBloc>()
                        ..add(const LoadStoreCategoriesEvent()),
                ),
              ],
              child: StoreProductScreen(place: place, product: product),
            ),
            _ => _invalidArguments(context),
          },
      // User management routes
      AppRoutes.users: (context) => BlocProvider(
        create: (context) => sl<UsersBloc>()
          ..add(const LoadUsersEvent())
          ..add(const LoadPlaceKindsEvent()),
        child: const UsersScreen(),
      ),
      // Dashboard (settings editor) routes
      AppRoutes.dashboard: (context) => BlocProvider(
        create: (context) => sl<DashboardBloc>(),
        child: const DashboardScreen(),
      ),
      AppRoutes.dashboardCategory: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args == null || args is! Map<String, dynamic>) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(child: Text(l10n.invalidRouteArguments)),
          );
        }
        final category = args['category'] as String? ?? '';
        return BlocProvider(
          create: (context) => sl<DashboardBloc>(),
          child: DashboardCategoryScreen(category: category),
        );
      },
    };
  }
}
