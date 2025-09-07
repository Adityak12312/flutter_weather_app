import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  bool _isSettingApiKey = false;

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  void _loadApiKey() {
    final weatherProvider = context.read<WeatherProvider>();
    if (weatherProvider.isDemoMode) {
      _apiKeyController.text = '';
    } else {
      _apiKeyController.text = '••••••••••••••••••••••••••••••••'; // Masked
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer3<WeatherProvider, ThemeProvider, SettingsProvider>(
        builder: (context, weatherProvider, themeProvider, settingsProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // API Configuration Section
              _buildSectionHeader('API Configuration'),
              _buildApiKeySection(weatherProvider),

              const SizedBox(height: 30),

              // Display Settings Section
              _buildSectionHeader('Display Settings'),
              _buildThemeSection(themeProvider),
              _buildUnitsSection(settingsProvider),
              _buildDisplayOptionsSection(settingsProvider),

              const SizedBox(height: 30),

              // App Settings Section
              _buildSectionHeader('App Settings'),
              _buildAppSettingsSection(settingsProvider),

              const SizedBox(height: 30),

              // Privacy Section
              _buildSectionHeader('Privacy'),
              _buildPrivacySection(settingsProvider),

              const SizedBox(height: 30),

              // About Section
              _buildSectionHeader('About'),
              _buildAboutSection(),

              const SizedBox(height: 30),

              // Reset Section
              _buildResetSection(settingsProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildApiKeySection(WeatherProvider weatherProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  weatherProvider.isDemoMode ? Icons.key_off : Icons.key,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Text(
                  'OpenWeatherMap API Key',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            if (weatherProvider.isDemoMode)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Demo Mode Active',
                          style: TextStyle(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'You are currently using demo data. Add your API key to get real weather information.',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 15),

            TextField(
              controller: _apiKeyController,
              decoration: InputDecoration(
                labelText: 'API Key',
                hintText: 'Enter your OpenWeatherMap API key',
                prefixIcon: const Icon(Icons.vpn_key),
                suffixIcon: _isSettingApiKey
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        icon: const Icon(Icons.save),
                        onPressed: () => _saveApiKey(weatherProvider),
                      ),
              ),
              obscureText: !weatherProvider.isDemoMode,
              onSubmitted: (_) => _saveApiKey(weatherProvider),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSettingApiKey ? null : () => _saveApiKey(weatherProvider),
                    icon: const Icon(Icons.save),
                    label: Text(_isSettingApiKey ? 'Saving...' : 'Save API Key'),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: _showApiKeyHelp,
                  child: const Text('Get API Key'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSection(ThemeProvider themeProvider) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(themeProvider.themeIcon, color: AppColors.primary),
            title: const Text('Theme'),
            subtitle: Text('Current: ${themeProvider.currentThemeName}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemeDialog(themeProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitsSection(SettingsProvider settingsProvider) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.thermostat, color: AppColors.primary),
            title: const Text('Temperature Unit'),
            subtitle: Text('Use ${settingsProvider.temperatureUnit}'),
            value: settingsProvider.useCelsius,
            onChanged: (_) => settingsProvider.toggleTemperatureUnit(),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.straighten, color: AppColors.primary),
            title: const Text('Measurement System'),
            subtitle: Text(settingsProvider.useMetricUnits ? 'Metric (km, kg)' : 'Imperial (mi, lb)'),
            value: settingsProvider.useMetricUnits,
            onChanged: (_) => settingsProvider.toggleMetricUnits(),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplayOptionsSection(SettingsProvider settingsProvider) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.schedule, color: AppColors.primary),
            title: const Text('Show Hourly Forecast'),
            subtitle: const Text('Display 24-hour weather forecast'),
            value: settingsProvider.showHourlyForecast,
            onChanged: (_) => settingsProvider.toggleHourlyForecast(),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.air, color: AppColors.primary),
            title: const Text('Show Air Quality'),
            subtitle: const Text('Display air quality index and pollution data'),
            value: settingsProvider.showAirQuality,
            onChanged: (_) => settingsProvider.toggleAirQuality(),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.access_time, color: AppColors.primary),
            title: const Text('24-Hour Format'),
            subtitle: Text(settingsProvider.show24HourFormat ? '24:00' : '12:00 AM/PM'),
            value: settingsProvider.show24HourFormat,
            onChanged: (_) => settingsProvider.toggleTimeFormat(),
          ),
        ],
      ),
    );
  }

  Widget _buildAppSettingsSection(SettingsProvider settingsProvider) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications, color: AppColors.primary),
            title: const Text('Notifications'),
            subtitle: const Text('Weather alerts and updates'),
            value: settingsProvider.notificationsEnabled,
            onChanged: (_) => settingsProvider.toggleNotifications(),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.refresh, color: AppColors.primary),
            title: const Text('Auto Refresh'),
            subtitle: Text('Refresh every ${settingsProvider.refreshIntervalMinutes} minutes'),
            value: settingsProvider.autoRefreshEnabled,
            onChanged: (_) => settingsProvider.toggleAutoRefresh(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.timer, color: AppColors.primary),
            title: const Text('Refresh Interval'),
            subtitle: Text('${settingsProvider.refreshIntervalMinutes} minutes'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showRefreshIntervalDialog(settingsProvider),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.location_on, color: AppColors.primary),
            title: const Text('Location Services'),
            subtitle: const Text('Use GPS for weather location'),
            value: settingsProvider.locationServicesEnabled,
            onChanged: (_) => settingsProvider.toggleLocationServices(),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection(SettingsProvider settingsProvider) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.analytics, color: AppColors.primary),
            title: const Text('Share Usage Data'),
            subtitle: const Text('Help improve the app with anonymous usage statistics'),
            value: settingsProvider.shareUsageData,
            onChanged: (_) => settingsProvider.toggleUsageDataSharing(),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.bug_report, color: AppColors.primary),
            title: const Text('Share Crash Reports'),
            subtitle: const Text('Automatically send crash reports to help fix issues'),
            value: settingsProvider.shareCrashReports,
            onChanged: (_) => settingsProvider.toggleCrashReportSharing(),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.info, color: AppColors.primary),
            title: Text('App Version'),
            subtitle: Text(AppConstants.appVersion),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.description, color: AppColors.primary),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new),
            onTap: _showPrivacyPolicy,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.gavel, color: AppColors.primary),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.open_in_new),
            onTap: _showTermsOfService,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.code, color: AppColors.primary),
            title: const Text('Open Source'),
            subtitle: const Text('View on GitHub'),
            trailing: const Icon(Icons.open_in_new),
            onTap: _showSourceCode,
          ),
        ],
      ),
    );
  }

  Widget _buildResetSection(SettingsProvider settingsProvider) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.restore, color: AppColors.error),
        title: const Text('Reset to Defaults'),
        subtitle: const Text('Restore all settings to their default values'),
        onTap: () => _showResetDialog(settingsProvider),
      ),
    );
  }

  Future<void> _saveApiKey(WeatherProvider weatherProvider) async {
    final apiKey = _apiKeyController.text.trim();

    if (apiKey.isEmpty || apiKey.contains('•')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid API key'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSettingApiKey = true;
    });

    try {
      await weatherProvider.setApiKey(apiKey);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('API key saved successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      _loadApiKey(); // Refresh the display
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save API key: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isSettingApiKey = false;
      });
    }
  }

  void _showApiKeyHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Get API Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('To get your free OpenWeatherMap API key:'),
            const SizedBox(height: 10),
            const Text('1. Visit openweathermap.org'),
            const Text('2. Create a free account'),
            const Text('3. Verify your email address'),
            const Text('4. Go to "API Keys" section'),
            const Text('5. Generate a new API key'),
            const Text('6. Copy and paste it here'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Note: API key activation takes ~10 minutes',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppTheme.values.map((theme) {
            return RadioListTile<AppTheme>(
              title: Text(_getThemeName(theme)),
              subtitle: Text(_getThemeDescription(theme)),
              value: theme,
              groupValue: themeProvider.currentTheme,
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setTheme(value);
                  Navigator.of(context).pop();
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showRefreshIntervalDialog(SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refresh Interval'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [5, 10, 15, 30, 60].map((minutes) {
            return RadioListTile<int>(
              title: Text('$minutes minutes'),
              value: minutes,
              groupValue: settingsProvider.refreshIntervalMinutes,
              onChanged: (value) {
                if (value != null) {
                  settingsProvider.setRefreshInterval(value);
                  Navigator.of(context).pop();
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'This will reset all settings to their default values. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              settingsProvider.resetToDefaults();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings reset to defaults'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  String _getThemeName(AppTheme theme) {
    switch (theme) {
      case AppTheme.light:
        return 'Light';
      case AppTheme.dark:
        return 'Dark';
      case AppTheme.system:
        return 'System';
    }
  }

  String _getThemeDescription(AppTheme theme) {
    switch (theme) {
      case AppTheme.light:
        return 'Always use light theme';
      case AppTheme.dark:
        return 'Always use dark theme';
      case AppTheme.system:
        return 'Follow system setting';
    }
  }

  void _showPrivacyPolicy() {
    // In a real app, this would open a web browser or show the policy
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy policy would open here')),
    );
  }

  void _showTermsOfService() {
    // In a real app, this would open a web browser or show the terms
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terms of service would open here')),
    );
  }

  void _showSourceCode() {
    // In a real app, this would open the GitHub repository
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('GitHub repository would open here')),
    );
  }
}