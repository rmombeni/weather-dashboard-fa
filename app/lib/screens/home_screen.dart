import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/weather_data.dart';
import '../services/weather_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/forecast_card.dart';
import '../widgets/location_card.dart';
import '../widgets/masthead.dart';
import '../widgets/sun_moon_card.dart';
import '../widgets/weather_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onToggleTheme});

  final ValueChanged<bool> onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _service = WeatherService();
  final TextEditingController _cityController = TextEditingController();

  WeatherData? _data;
  WeatherException? _error;
  bool _loading = true;
  String _loadingMessage = 'در حال دریافت آب و هوای تهران…';
  int _activeDay = 0;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load('Tehran', 'در حال دریافت آب و هوای تهران…');
    _autoLocate();
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  int _clampIndex(int value, int length) {
    if (length <= 0) return 0;
    if (value < 0) return 0;
    if (value >= length) return length - 1;
    return value;
  }

  Future<void> _load(String query, String message) async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
      _loadingMessage = message;
    });

    try {
      final data = await _service.fetch(query);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _data = data;
        _loading = false;
        _activeDay = 0;
      });
    } on WeatherException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
        _error = WeatherException(
          'دریافت اطلاعات آب و هوا با خطا مواجه شد.',
          'لطفاً دوباره تلاش کنید.',
        );
      });
    }
  }

  Future<void> _autoLocate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      final coords =
          '${position.latitude.toStringAsFixed(4)},${position.longitude.toStringAsFixed(4)}';
      await _load(coords, 'در حال دریافت آب و هوای موقعیت فعلی شما…');
    } catch (_) {
      // Keep the default city when auto location is unavailable.
    }
  }

  Future<void> _locate() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
      _loadingMessage = 'در حال دریافت موقعیت مکانی شما…';
    });

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw WeatherException(
          'سرویس موقعیت مکانی غیرفعال است.',
          'لطفاً GPS را روشن کنید یا نام شهر را دستی وارد کنید.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw WeatherException(
          'دسترسی به موقعیت مکانی فعال نشد.',
          'لطفاً دسترسی مکان را در تنظیمات فعال کنید یا نام شهر را دستی وارد کنید.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!mounted || requestId != _requestId) return;
      final coords =
          '${position.latitude.toStringAsFixed(4)},${position.longitude.toStringAsFixed(4)}';
      await _load(coords, 'در حال دریافت آب و هوای موقعیت فعلی شما…');
    } on WeatherException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
        _error = WeatherException(
          'دسترسی به موقعیت مکانی فعال نشد.',
          'لطفاً دسترسی مکان را در تنظیمات فعال کنید یا نام شهر را دستی وارد کنید.',
        );
      });
    }
  }

  void _search() {
    final value = _cityController.text.trim();
    if (value.isEmpty) return;
    FocusScope.of(context).unfocus();
    _load(value, 'در حال دریافت آب و هوای $value…');
  }

  void _refresh() {
    final value = _cityController.text.trim();
    _load(value.isEmpty ? 'Tehran' : value, 'در حال به‌روزرسانی آب و هوا…');
  }

  void _toggleTheme() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    widget.onToggleTheme(isDark);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final data = _data;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Masthead(
              controller: _cityController,
              onSearch: _search,
              onRefresh: _refresh,
              onLocate: _locate,
              onToggleTheme: _toggleTheme,
              isDark: isDark,
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    if (_loading)
                      LoadingCard(message: _loadingMessage)
                    else if (_error != null)
                      ErrorCard(
                        message: _error!.message,
                        hint: _error!.hint,
                        onRetry: _refresh,
                      )
                    else if (data != null) ...[
                      WeatherCard(data: data),
                      const SizedBox(height: 12),
                      SunMoonCard(
                        day: data.forecast.isEmpty
                            ? null
                            : data.forecast[_clampIndex(
                                _activeDay,
                                data.forecast.length,
                              )],
                      ),
                      const SizedBox(height: 12),
                      ForecastCard(
                        data: data,
                        activeDay: _activeDay,
                        onDayChanged: (index) {
                          setState(() => _activeDay = index);
                        },
                      ),
                      const SizedBox(height: 12),
                      LocationCard(data: data),
                    ],
                    const SizedBox(height: 12),
                    const _Footnote(),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: TextButton(
        onPressed: () async {
          try {
            await launchUrl(
              Uri.parse('https://wttr.in'),
              mode: LaunchMode.externalApplication,
            );
          } catch (_) {
            // Ignore launch failures.
          }
        },
        style: TextButton.styleFrom(
          foregroundColor: palette.textMuted,
          minimumSize: const Size(0, 32),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          textStyle: const TextStyle(fontSize: 11),
        ),
        child: const Text('منبع داده: wttr.in'),
      ),
    );
  }
}
