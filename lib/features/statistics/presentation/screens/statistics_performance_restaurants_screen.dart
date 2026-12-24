import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:dio/dio.dart';
import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/utils/store_name.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

class StatisticsPerformanceRestaurantsScreen extends StatefulWidget {
  static const String route = '/statistics/performance/restaurants';

  const StatisticsPerformanceRestaurantsScreen({super.key});

  @override
  State<StatisticsPerformanceRestaurantsScreen> createState() =>
      _StatisticsPerformanceRestaurantsScreenState();
}

class _StatisticsPerformanceRestaurantsScreenState
    extends State<StatisticsPerformanceRestaurantsScreen> {
  final List<_RestaurantItem> _restaurants = [];
  int _currentPage = 0;
  int _lastPage = 1;
  bool _isLoading = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  Future<void> _loadPage(int page) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final dio = sl<Dio>();
      final response = await dio.get(
        ApiConstance.managerRestaurantsPath,
        queryParameters: {'page': page, 'per_page': 10},
      );
      if (response.data is Map<String, dynamic> &&
          response.data['success'] == true) {
        final items = (response.data['data'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map((e) {
              final perf =
                  e['performance_metrics'] as Map<String, dynamic>? ?? {};
              return _RestaurantItem(
                id: (e['id'] as num?)?.toInt() ?? 0,
                name: e['name']?.toString() ?? '',
                isStore: e['store_type'] == 'store',
                isOpen: e['is_open'] as bool? ?? false,
                rating: (e['rating'] as num?)?.toDouble() ?? 0.0,
                totalOrders: (perf['total_orders'] as num?)?.toInt() ?? 0,
                completionRate:
                    (perf['completion_rate'] as num?)?.toDouble() ?? 0.0,
              );
            })
            .toList();
        // The server sends its pages beside the list (`pagination`):
        // read from `meta`, the list stopped at its first page
        final pagination =
            response.data['pagination'] as Map<String, dynamic>? ?? {};
        setState(() {
          if (page == 1) _restaurants.clear();
          _restaurants.addAll(items);
          _currentPage = (pagination['current_page'] as num?)?.toInt() ?? page;
          _lastPage = (pagination['last_page'] as num?)?.toInt() ?? 1;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    } catch (_) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.restaurantsTab)),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: MaterialTheme.getGradientBackground(context),
        child: _buildBody(context, l),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l) {
    if (_isLoading && _restaurants.isEmpty) {
      return Center(child: MaterialTheme.getCircularProgressIndicator(context));
    }

    if (_hasError && _restaurants.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.errorLoadingStatistics,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 2.h),
              ElevatedButton(
                onPressed: () => _loadPage(1),
                style: MaterialTheme.getPrimaryButtonStyle(context),
                child: Text(l.tryAgain),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isLoading && _restaurants.isEmpty) {
      return Center(
        child: Text(
          l.noStatisticsAvailable,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );
    }

    final list = RefreshIndicator(
      onRefresh: () => _loadPage(1),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(4.w),
        itemCount: _restaurants.length + 1,
        itemBuilder: (context, index) {
          if (index < _restaurants.length) {
            final r = _restaurants[index];
            return _RestaurantCard(
              restaurant: r,
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.statisticsPerformanceRestaurantDetail,
                arguments: {
                  'id': r.id,
                  'name': restaurantLabel(
                    AppLocalizations.of(context)!,
                    r.name,
                    r.isStore,
                  ),
                },
              ),
            );
          }
          // The next page's spinner, while it comes
          if (_currentPage < _lastPage && _isLoading) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Center(
                child: MaterialTheme.getCircularProgressIndicator(context),
              ),
            );
          }
          return SizedBox(height: 2.h);
        },
      ),
    );
    return LoadMoreOnScroll(
      hasMore: _currentPage < _lastPage,
      isLoadingMore: _isLoading,
      itemCount: _restaurants.length,
      onLoadMore: () => _loadPage(_currentPage + 1),
      child: list,
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _RestaurantItem {
  final int id;
  final String name;

  /// Whether the restaurant is a shop.
  final bool isStore;
  final bool isOpen;
  final double rating;
  final int totalOrders;
  final double completionRate;

  const _RestaurantItem({
    required this.id,
    required this.name,
    required this.isStore,
    required this.isOpen,
    required this.rating,
    required this.totalOrders,
    required this.completionRate,
  });
}

// ─── Widgets ──────────────────────────────────────────────────────────────────

class _RestaurantCard extends StatelessWidget {
  final _RestaurantItem restaurant;
  final VoidCallback onTap;

  const _RestaurantCard({required this.restaurant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Card(
      elevation: 0.5,
      margin: EdgeInsets.only(bottom: 1.6.h),
      shape: RoundedRectangleBorder(
        borderRadius: MaterialTheme.getBorderRadiusCard(),
      ),
      child: InkWell(
        borderRadius: MaterialTheme.getBorderRadiusCard(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.6.h),
          child: Row(
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: MaterialTheme.getBorderRadiusButton(),
                ),
                child: Center(
                  child: Icon(
                    Icons.store,
                    color: Theme.of(context).colorScheme.primary,
                    size: 5.w,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurantLabel(l, restaurant.name, restaurant.isStore),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.3.h),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: Colors.orange.shade900,
                          size: 3.5.w,
                        ),
                        SizedBox(width: 0.5.w),
                        Text(
                          restaurant.rating.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                        ),
                        SizedBox(width: 2.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 1.5.w,
                            vertical: 0.2.h,
                          ),
                          decoration: BoxDecoration(
                            color: restaurant.isOpen
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            restaurant.isOpen ? l.open : l.closed,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: restaurant.isOpen
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurface,
                size: 5.w,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
