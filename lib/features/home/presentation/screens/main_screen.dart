import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:delivery_manager/core/utils/enums.dart';
import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_bloc.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_state.dart';
import 'package:delivery_manager/features/auth/presentation/screens/login_screen.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/widgets/count_badge.dart';
import 'package:delivery_manager/features/bank/presentation/widgets/waiting_payments_badge.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/scan_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/to_send_badge.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  static const String route = '/main';

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    NotificationService.askOnce();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.requestState == RequestState.loaded &&
            !state.isAuthenticated) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(LoginScreen.route, (route) => false);
        } else if (state.requestState == RequestState.error) {
          ErrorSnackBar.show(context, state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text(AppLocalizations.of(context)!.appName)),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: MaterialTheme.getGradientBackground(context),
            child: _buildMainContent(context, state),
          ),
        );
      },
    );
  }

  Widget _buildMainContent(BuildContext context, AuthState state) {
    if (state.user == null) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.noUserDataAvailable,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGroup(context, l10n.homeDailyWork, [
            (l10n.orders, 'assets/images/orders.ico', AppRoutes.orders),
            (l10n.bank, 'assets/images/bank.ico', AppRoutes.bank),
            (
              l10n.statistics,
              'assets/images/statistics.ico',
              AppRoutes.statistics,
            ),
            // With the people of the other apps
            (
              l10n.messages,
              'assets/images/fluent/speech_balloon.png',
              AppRoutes.messages,
            ),
          ]),
          _buildGroup(context, l10n.homeOffers, [
            (l10n.coupons, 'assets/images/coupons.ico', AppRoutes.coupons),
            (
              l10n.campaigns,
              'assets/images/fluent/megaphone.png',
              AppRoutes.campaigns,
            ),
          ]),
          _buildGroup(context, l10n.homePlaces, [
            // Their menus, and which ones are hidden from customers
            (
              l10n.placesTitle,
              'assets/images/fluent/convenience_store.png',
              AppRoutes.places,
            ),
            // The pictures of the customer's home
            (
              l10n.kinds,
              'assets/images/fluent/card_index_dividers.png',
              AppRoutes.kinds,
            ),
            // The products the shops choose from
            (
              l10n.catalog,
              'assets/images/fluent/package.png',
              AppRoutes.catalog,
            ),
            // Those products checked in the shops
            if (ScanScreen.isOffered)
              (l10n.scan, 'assets/images/fluent/camera.png', AppRoutes.scan),
          ]),
          _buildGroup(context, l10n.homePlatform, [
            (
              l10n.userManagement,
              'assets/images/user_management.ico',
              AppRoutes.users,
            ),
            // Where customers can order
            (
              l10n.deliveryAreas,
              'assets/images/fluent/round_pushpin.png',
              AppRoutes.deliveryAreas,
            ),
            (
              l10n.dashboard,
              'assets/images/fluent/control_knobs.png',
              AppRoutes.dashboard,
            ),
            // The other apps Online, Offline or Preview
            (
              l10n.appsStatus,
              'assets/images/fluent/mobile_phone.png',
              AppRoutes.appsStatus,
            ),
          ]),
          _buildGroup(context, l10n.homeMyApp, [
            (l10n.profile, 'assets/images/profile.ico', AppRoutes.profile),
            (l10n.settings, 'assets/images/settings.ico', AppRoutes.settings),
            (l10n.aboutApp, 'assets/images/info.ico', AppRoutes.about),
          ]),
        ],
      ),
    );
  }

  /// Doors that go together under their title, three a row: each one's name,
  /// its picture and the page it opens (the owner's ask, 2026-12-24).
  Widget _buildGroup(
    BuildContext context,
    String title,
    List<(String, String, String)> doors,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              children: [
                for (final (name, picture, route) in doors)
                  SizedBox(
                    width: (constraints.maxWidth / 3).floorToDouble(),
                    child: _buildDoor(context, name, picture, route),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoor(
    BuildContext context,
    String name,
    String picture,
    String route,
  ) {
    final icon = Image.asset(picture, width: 17.w, height: 17.w);
    return InkWell(
      borderRadius: MaterialTheme.getBorderRadiusButton(),
      onTap: () => Navigator.of(context).pushNamed(route),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
        child: Column(
          children: [
            // The payments that wait are counted on the Bank, the answers not
            // read on the Messages, the checks not sent on Scan
            switch (route) {
              AppRoutes.bank => WaitingPaymentsBadge(child: icon),
              AppRoutes.messages => CountBadge(
                count: () async => (await sl<GetConversationsUseCase>()(
                  1,
                )).fold((_) => null, (page) => page.unread),
                says: AppLocalizations.of(context)!.unreadMessages,
                child: icon,
              ),
              AppRoutes.scan => ScanDoor(child: icon),
              _ => icon,
            },
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                // Or "Management" is broken in two on a small phone
                fontSize: 16.sp,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
