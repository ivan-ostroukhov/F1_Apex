import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../common/localization/generated/app_localizations.dart';
import '../../../../common/network/local_storage_service.dart';
import '../../../schedule/data/repositories/schedule_repository.dart';
import '../../../schedule/domain/models/race_model.dart';
import '../../services/android_widget_service.dart';
import '../../services/desktop_widget_service.dart';
import '../widgets/race_schedule_glass_widget.dart';

class WidgetsGalleryScreen extends StatefulWidget {
  const WidgetsGalleryScreen({super.key});

  @override
  State<WidgetsGalleryScreen> createState() => _WidgetsGalleryScreenState();
}

class _WidgetsGalleryScreenState extends State<WidgetsGalleryScreen> {
  RaceModel? _currentRace;
  bool _is24Hour = true;
  int _selectedFilterIndex = 0;

  final List<_WidgetItemData> _widgetsList = const [
    _WidgetItemData(
      title: 'Расписание гонок',
      hasPalette: true,
      sizes: ['S', 'M', 'L'],
      badgeColor: Color(0xFFFFD700),
      isAvailable: true,
    ),
    _WidgetItemData(
      title: 'обратный отсчет гонка',
      hasPalette: true,
      sizes: ['S', 'M'],
      badgeColor: Color(0xFFE10600),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Прогресс сезона',
      hasPalette: true,
      sizes: ['S', 'M'],
      badgeColor: Color(0xFFE10600),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Виджет фотографий',
      hasPalette: false,
      sizes: ['S', 'M'],
      badgeColor: Color(0xFFE10600),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Любимый автогонщик',
      hasPalette: true,
      sizes: ['S', 'M', 'L'],
      badgeColor: Color(0xFFFFD700),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Хронология пилота',
      hasPalette: false,
      sizes: ['M'],
      badgeColor: Color(0xFF0070D2),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Любимая команда',
      hasPalette: true,
      sizes: ['S', 'M', 'L'],
      badgeColor: Color(0xFFFFD700),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Моя команда',
      hasPalette: false,
      sizes: ['M'],
      badgeColor: Color(0xFF0070D2),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Виджет статистики F1',
      hasPalette: false,
      sizes: ['M'],
      badgeColor: Color(0xFF0070D2),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Новости Ф1',
      hasPalette: false,
      sizes: ['S', 'M', 'L'],
      badgeColor: Color(0xFFFFD700),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Виджет Чемпионов',
      hasPalette: false,
      sizes: ['M'],
      badgeColor: Color(0xFF0070D2),
      isAvailable: false,
    ),
    _WidgetItemData(
      title: 'Чемпионат гонщиков',
      hasPalette: false,
      sizes: ['S', 'M', 'L'],
      badgeColor: Color(0xFFFFD700),
      isAvailable: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _is24Hour = LocalStorageService.getString('is_24_hour') != 'false';
    _loadCurrentRace();
  }

  Future<void> _loadCurrentRace() async {
    try {
      final scheduleRepo = ScheduleRepository();
      final races = await scheduleRepo.getSeasonSchedule();
      final now = DateTime.now();

      RaceModel? targetRace;
      for (final r in races) {
        if (!r.isCompleted || (r.date != null && r.date!.isAfter(now.subtract(const Duration(days: 2))))) {
          targetRace = r;
          break;
        }
      }

      if (mounted) {
        setState(() {
          _currentRace = targetRace ?? races.where((r) => r.round == '21').firstOrNull ?? (races.isNotEmpty ? races.last : null);
        });
        if (Platform.isAndroid) {
          AndroidWidgetService.updateWidget(race: _currentRace, is24Hour: _is24Hour);
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.widgetsTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.unfold_more, color: Colors.white70, size: 18),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Container(
              height: 40,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilterIndex = 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _selectedFilterIndex == 0
                              ? const Color(0xFF2E5BFF)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'УЛЬТРА',
                          style: TextStyle(
                            color: _selectedFilterIndex == 0 ? Colors.white : Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilterIndex = 1),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _selectedFilterIndex == 1
                              ? const Color(0xFF2E5BFF)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'БЕСПЛАТНО',
                          style: TextStyle(
                            color: _selectedFilterIndex == 1 ? Colors.white : Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _widgetsList.length,
              separatorBuilder: (_, __) => Divider(
                color: Colors.white.withValues(alpha: 0.08),
                height: 1,
              ),
              itemBuilder: (context, index) {
                final item = _widgetsList[index];
                return _buildWidgetListItem(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWidgetListItem(_WidgetItemData item) {
    return InkWell(
      onTap: () {
        if (item.isAvailable) {
          _openWidgetConfigSheet();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF231F20),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              content: Text(
                'Виджет «${item.title}» будет доступен в следующем обновлении!',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                item.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (item.hasPalette) ...[
              const Icon(
                Icons.palette_outlined,
                color: Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: item.badgeColor.withValues(alpha: 0.8),
                  width: 1.2,
                ),
              ),
              child: Text(
                item.sizes.join(' | '),
                style: TextStyle(
                  color: item.badgeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: Colors.white38,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _openWidgetConfigSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _WidgetConfigModal(
          race: _currentRace,
          is24Hour: _is24Hour,
          onApply: (style, size) async {
            await _applyWidget(style, size);
          },
        );
      },
    );
  }

  Future<void> _applyWidget(String style, String size) async {
    LocalStorageService.setString('desktop_widget_style', style);
    LocalStorageService.setString('desktop_widget_size', size);

    try {
      if (Platform.isWindows) {
        final success = await DesktopWidgetService.createRaceScheduleWidget(
          size: size,
          style: style,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF231F20),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              content: Row(
                children: [
                  Icon(
                    success ? Icons.check_circle : Icons.error_outline,
                    color: success ? const Color(0xFF00D2BE) : Colors.redAccent,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      success
                          ? 'Виджет F1 успешно настроен и размещен на рабочем столе!'
                          : 'Не удалось активировать виджет.',
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      } else if (Platform.isAndroid) {
        await AndroidWidgetService.updateWidget(
          race: _currentRace,
          is24Hour: _is24Hour,
        );
        final pinned = await AndroidWidgetService.requestPinWidget();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF231F20),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF00D2BE)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(pinned
                        ? 'Запрос на добавление виджета отправлен на главный экран!'
                        : 'Виджет обновлен! Зажмите экран "Домой" -> Виджеты -> f1_app.'),
                  ),
                ],
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF231F20),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text('Ошибка активации: $e'),
          ),
        );
      }
    }
  }
}

class _WidgetItemData {
  final String title;
  final bool hasPalette;
  final List<String> sizes;
  final Color badgeColor;
  final bool isAvailable;

  const _WidgetItemData({
    required this.title,
    required this.hasPalette,
    required this.sizes,
    required this.badgeColor,
    required this.isAvailable,
  });
}

class _WidgetConfigModal extends StatefulWidget {
  final RaceModel? race;
  final bool is24Hour;
  final Future<void> Function(String style, String size) onApply;

  const _WidgetConfigModal({
    required this.race,
    required this.is24Hour,
    required this.onApply,
  });

  @override
  State<_WidgetConfigModal> createState() => _WidgetConfigModalState();
}

class _WidgetConfigModalState extends State<_WidgetConfigModal> {
  int _currentStep = 0;
  int _selectedStyleIndex = 0;
  String _selectedSize = 'L';
  late final PageController _pageController;

  final List<Map<String, String>> _styles = const [
    {
      'id': 'carbon',
      'title': 'Карбон',
    },
    {
      'id': 'classic',
      'title': 'Классический',
    },
    {
      'id': 'track',
      'title': 'Трек',
    },
  ];

  @override
  void initState() {
    super.initState();
    final savedStyle = LocalStorageService.getString('desktop_widget_style') ?? 'carbon';
    final savedSize = LocalStorageService.getString('desktop_widget_size') ?? 'L';
    final idx = _styles.indexWhere((s) => s['id'] == savedStyle);
    if (idx != -1) {
      _selectedStyleIndex = idx;
    }
    _selectedSize = savedSize;
    _pageController = PageController(initialPage: _selectedStyleIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(
        color: const Color(0xFF141215),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE10600).withValues(alpha: 0.25),
            blurRadius: 60,
            spreadRadius: -10,
            offset: const Offset(40, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Stack(
          children: [
            Positioned(
              right: -80,
              bottom: -80,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFE10600).withValues(alpha: 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 14, right: 14, left: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 32),
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white70, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _currentStep == 0 ? _buildStep1Design() : _buildStep2Size(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1Design() {
    final currentStyle = _styles[_selectedStyleIndex];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Container(
            height: 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Row(
              children: List.generate(_styles.length, (i) {
                final isSelected = _selectedStyleIndex == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedStyleIndex = i);
                      _pageController.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _styles[i]['title']!,
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: [
                IconButton(
                  onPressed: _selectedStyleIndex > 0
                      ? () {
                          final prev = _selectedStyleIndex - 1;
                          setState(() => _selectedStyleIndex = prev);
                          _pageController.animateToPage(
                            prev,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    color: _selectedStyleIndex > 0 ? Colors.white70 : Colors.white24,
                    size: 18,
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    scrollBehavior: const MaterialScrollBehavior().copyWith(
                      dragDevices: {
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.touch,
                        PointerDeviceKind.stylus,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    itemCount: _styles.length,
                    onPageChanged: (idx) {
                      setState(() => _selectedStyleIndex = idx);
                    },
                    itemBuilder: (context, index) {
                      final st = _styles[index]['id']!;
                      return Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: RaceScheduleGlassWidget(
                            race: widget.race,
                            is24Hour: widget.is24Hour,
                            width: 440,
                            height: 170,
                            style: st,
                            size: 'L',
                            showShadow: true,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                IconButton(
                  onPressed: _selectedStyleIndex < _styles.length - 1
                      ? () {
                          final next = _selectedStyleIndex + 1;
                          setState(() => _selectedStyleIndex = next);
                          _pageController.animateToPage(
                            next,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                  icon: Icon(
                    Icons.arrow_forward_ios,
                    color: _selectedStyleIndex < _styles.length - 1 ? Colors.white70 : Colors.white24,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_styles.length, (i) {
              final isSel = _selectedStyleIndex == i;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedStyleIndex = i);
                  _pageController.animateToPage(
                    i,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: isSel ? 20 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: isSel ? Colors.white : Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          const Text(
            'Расписание гонок',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.palette_outlined, color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(
                currentStyle['title']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFD700), width: 1.2),
                ),
                child: const Text(
                  'S | M | L',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                setState(() => _currentStep = 1);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                elevation: 0,
              ),
              child: const Text(
                'Далее',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildStep2Size() {
    final styleId = _styles[_selectedStyleIndex]['id']!;

    double previewWidth;
    double previewHeight;
    if (_selectedSize == 'S') {
      previewWidth = 240;
      previewHeight = 135;
    } else if (_selectedSize == 'M') {
      previewWidth = 350;
      previewHeight = 155;
    } else {
      previewWidth = 440;
      previewHeight = 170;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: RaceScheduleGlassWidget(
                  race: widget.race,
                  is24Hour: widget.is24Hour,
                  width: previewWidth,
                  height: previewHeight,
                  style: styleId,
                  size: _selectedSize,
                  showShadow: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Выберите размер виджета',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSizeChip('S', 'Маленький'),
              const SizedBox(width: 10),
              _buildSizeChip('M', 'Средний'),
              const SizedBox(width: 10),
              _buildSizeChip('L', 'Большой'),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _currentStep = 0),
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await widget.onApply(styleId, _selectedSize);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Применить',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildSizeChip(String sizeKey, String label) {
    final isSelected = _selectedSize == sizeKey;
    return GestureDetector(
      onTap: () => setState(() => _selectedSize = sizeKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFF231F20),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              sizeKey,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black87 : Colors.white60,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
