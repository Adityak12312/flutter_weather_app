import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/weather_header.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/hourly_forecast_widget.dart';
import '../widgets/daily_forecast_widget.dart';
import '../widgets/air_quality_widget.dart';
import '../widgets/weather_details_widget.dart';
import '../widgets/search_widget.dart';
import '../widgets/favorites_widget.dart';
import '../screens/settings_screen.dart';
import '../utils/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> 
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  late TabController _tabController;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = 
      GlobalKey<RefreshIndicatorState>();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<WeatherProvider>(
      builder: (context, weatherProvider, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _getBackgroundGradient(weatherProvider),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header with search and settings
                  WeatherHeader(
                    onSearchTap: () => _showSearchBottomSheet(),
                    onSettingsTap: () => _navigateToSettings(),
                    onLocationTap: () => weatherProvider.getCurrentLocationWeather(),
                  ),

                  // Tab Bar
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      indicatorPadding: const EdgeInsets.all(5),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white.withOpacity(0.7),
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: const [
                        Tab(text: 'Today'),
                        Tab(text: 'Forecast'),
                        Tab(text: 'Air Quality'),
                        Tab(text: 'Details'),
                      ],
                    ),
                  ),

                  // Tab Content
                  Expanded(
                    child: RefreshIndicator(
                      key: _refreshIndicatorKey,
                      onRefresh: () => weatherProvider.refreshWeather(),
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildTodayTab(weatherProvider),
                          _buildForecastTab(weatherProvider),
                          _buildAirQualityTab(weatherProvider),
                          _buildDetailsTab(weatherProvider),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating Action Button for quick location refresh
          floatingActionButton: weatherProvider.isLoading
              ? null
              : FloatingActionButton(
                  onPressed: () => weatherProvider.getCurrentLocationWeather(),
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: const Icon(
                    Icons.my_location,
                    color: Colors.white,
                  ),
                ),
        );
      },
    );
  }

  Widget _buildTodayTab(WeatherProvider weatherProvider) {
    if (weatherProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (weatherProvider.hasError) {
      return _buildErrorWidget(weatherProvider);
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Current Weather Card
          CurrentWeatherCard(weather: weatherProvider.currentWeather),

          const SizedBox(height: 20),

          // Hourly Forecast
          if (context.read<SettingsProvider>().showHourlyForecast)
            HourlyForecastWidget(forecasts: weatherProvider.hourlyForecast),
        ],
      ),
    );
  }

  Widget _buildForecastTab(WeatherProvider weatherProvider) {
    if (weatherProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (weatherProvider.hasError) {
      return _buildErrorWidget(weatherProvider);
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Daily Forecast
          DailyForecastWidget(forecasts: weatherProvider.dailyForecast),

          const SizedBox(height: 20),

          // Detailed Hourly Forecast
          if (context.read<SettingsProvider>().showHourlyForecast)
            HourlyForecastWidget(
              forecasts: weatherProvider.hourlyForecast,
              showDetailed: true,
            ),
        ],
      ),
    );
  }

  Widget _buildAirQualityTab(WeatherProvider weatherProvider) {
    if (weatherProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (weatherProvider.hasError) {
      return _buildErrorWidget(weatherProvider);
    }

    if (!context.read<SettingsProvider>().showAirQuality) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.air_outlined,
              size: 64,
              color: Colors.white.withOpacity(0.5),
            ),
            const SizedBox(height: 20),
            Text(
              'Air Quality Display Disabled',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Enable in settings to view air quality data',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Air Quality Widget
          AirQualityWidget(airQuality: weatherProvider.airQuality),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(WeatherProvider weatherProvider) {
    if (weatherProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (weatherProvider.hasError) {
      return _buildErrorWidget(weatherProvider);
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Weather Details
          WeatherDetailsWidget(weather: weatherProvider.currentWeather),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(WeatherProvider weatherProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.white.withOpacity(0.8),
            ),
            const SizedBox(height: 20),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              weatherProvider.errorMessage,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => weatherProvider.refreshWeather(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getBackgroundGradient(WeatherProvider weatherProvider) {
    if (weatherProvider.currentWeather?.condition != null) {
      final isNight = _isNightTime(weatherProvider.currentWeather!);
      return AppColors.getWeatherGradient(
        weatherProvider.currentWeather!.condition,
        isNight,
      );
    }
    return AppColors.primaryGradient;
  }

  bool _isNightTime(weather) {
    final now = DateTime.now();
    return now.isBefore(weather.sunrise) || now.isAfter(weather.sunset);
  }

  void _showSearchBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            const SizedBox(height: 20),

            // Search Widget
            const Expanded(
              child: SearchWidget(),
            ),

            // Favorites
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const FavoritesWidget(),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }
}