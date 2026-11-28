import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../../../../common/localization/generated/app_localizations.dart';
import '../../../../common/preferences/user_preferences.dart';
import '../../../schedule/domain/models/race_model.dart';
import '../../../schedule/domain/schedule_repository.dart';
import '../../services/desktop_widget_service.dart';
import '../widgets/race_schedule_glass_widget.dart';

class DesktopWidgetApp extends StatelessWidget {
  final IScheduleRepository scheduleRepository;

  const DesktopWidgetApp({super.key, required this.scheduleRepository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: _DesktopWidgetHome(scheduleRepository: scheduleRepository),
    );
  }
}

class _DesktopWidgetHome extends StatefulWidget {
  final IScheduleRepository scheduleRepository;

  const _DesktopWidgetHome({required this.scheduleRepository});

  @override
  State<_DesktopWidgetHome> createState() => _DesktopWidgetHomeState();
}

class _DesktopWidgetHomeState extends State<_DesktopWidgetHome> {
  RaceModel? _race;
  bool _is24Hour = true;
  bool _isPinned = false;
  bool _isHovered = false;
  String _style = 'carbon';
  String _size = 'L';
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _is24Hour = UserPreferences.is24Hour;
    _isPinned = UserPreferences.desktopWidgetPinned;
    _style = UserPreferences.desktopWidgetStyle;
    _size = UserPreferences.desktopWidgetSize;
    _fetchSchedule();
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (_) => _fetchSchedule());

    const MethodChannel('com.f1app.apex/desktop_widgets').setMethodCallHandler((call) async {
      if (call.method == 'updateConfig') {
        final args = call.arguments;
        if (args is Map) {
          setState(() {
            if (args.containsKey('size') && args['size'] != null) {
              _size = args['size'].toString();
            }
            if (args.containsKey('style') && args['style'] != null) {
              _style = args['style'].toString();
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchSchedule() async {
    try {
      final races = await widget.scheduleRepository.getSeasonSchedule();
      final now = DateTime.now();

      RaceModel? target;
      for (final r in races) {
        if (!r.isCompleted || (r.date != null && r.date!.isAfter(now.subtract(const Duration(days: 2))))) {
          target = r;
          break;
        }
      }

      if (mounted) {
        setState(() {
          _style = UserPreferences.desktopWidgetStyle;
          _size = UserPreferences.desktopWidgetSize;
          _race = target ?? races.where((r) => r.round == '21').firstOrNull ?? (races.isNotEmpty ? races.last : null);
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onPanStart: _isPinned ? null : (_) => DesktopWidgetService.startDragging(),
          child: Stack(
            children: [
              Positioned.fill(
                child: RaceScheduleGlassWidget(
                  race: _race,
                  is24Hour: _is24Hour,
                  width: double.infinity,
                  showShadow: false,
                  borderRadius: 24,
                  style: _style,
                  size: _size,
                ),
              ),
              if (_isHovered)
                Positioned(
                  top: 6,
                  right: 8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildControlButton(
                        icon: _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                        color: _isPinned ? const Color(0xFF00D2BE) : Colors.white70,
                        onTap: () {
                          final newVal = !_isPinned;
                          setState(() => _isPinned = newVal);
                          UserPreferences.setDesktopWidgetPinned(newVal);
                        },
                      ),
                      const SizedBox(width: 4),
                      _buildControlButton(
                        icon: Icons.close,
                        color: Colors.white70,
                        onTap: () => DesktopWidgetService.closeWidget(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.8),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, size: 12, color: color),
      ),
    );
  }
}
