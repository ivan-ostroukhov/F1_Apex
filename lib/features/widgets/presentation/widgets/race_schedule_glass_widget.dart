import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../common/utils/f1_colors.dart';
import '../../../../common/utils/f1_media.dart';
import '../../../schedule/domain/models/race_model.dart';

class RaceScheduleGlassWidget extends StatelessWidget {
  final RaceModel? race;
  final bool is24Hour;
  final double width;
  final double? height;
  final bool showShadow;
  final double borderRadius;
  final String style;
  final String size;

  const RaceScheduleGlassWidget({
    super.key,
    this.race,
    this.is24Hour = true,
    this.width = 540,
    this.height,
    this.showShadow = true,
    this.borderRadius = 24,
    this.style = 'carbon',
    this.size = 'L',
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRace = race ?? _createFallbackRace();
    final sessions = _extractDisplaySessions(effectiveRace);
    final countryCode = _resolveCountryCode(effectiveRace);
    final trackAsset = F1Media.getTrackAssetPath(effectiveRace.circuitId);
    final nextSession = _findNextSession(effectiveRace);
    final stageColor = F1Colors.getCircuitColor(
      effectiveRace.circuitId.isNotEmpty ? effectiveRace.circuitId : effectiveRace.raceName,
    );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 28,
                  spreadRadius: -4,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: stageColor.withValues(alpha: 0.12),
                  blurRadius: 40,
                  spreadRadius: 2,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: CustomPaint(
            painter: _GlassStripesPainter(),
            child: Container(
              padding: _resolvePadding(),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF231F20).withValues(alpha: 0.88),
                    const Color(0xFF141315).withValues(alpha: 0.92),
                    const Color(0xFF0D0D0E).withValues(alpha: 0.96),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                  width: 1.2,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: _buildBody(
                      context,
                      effectiveRace,
                      sessions,
                      countryCode,
                      trackAsset,
                      nextSession,
                      stageColor,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  EdgeInsets _resolvePadding() {
    if (size == 'S') {
      return const EdgeInsets.symmetric(horizontal: 10, vertical: 8);
    } else if (size == 'M') {
      return const EdgeInsets.symmetric(horizontal: 12, vertical: 9);
    }
    return const EdgeInsets.symmetric(horizontal: 14, vertical: 10);
  }

  Widget _buildBody(
    BuildContext context,
    RaceModel race,
    List<_SessionDisplayItem> sessions,
    String countryCode,
    String trackAsset,
    RaceSession? nextSession,
    Color stageColor,
  ) {
    if (size == 'S') {
      if (style == 'classic') {
        return _buildCompactClassicLayout(race, sessions, stageColor);
      } else if (style == 'track') {
        return _buildCompactTrackLayout(race, sessions, trackAsset, stageColor);
      }
      return _buildCompactLayout(race, sessions, trackAsset, nextSession, stageColor);
    }
    if (style == 'classic') {
      return _buildClassicLayout(race, sessions, stageColor);
    } else if (style == 'track') {
      return _buildTrackLayout(race, sessions, trackAsset, stageColor);
    }
    return _buildCarbonLayout(race, sessions, countryCode, trackAsset, nextSession, stageColor);
  }

  Widget _buildCompactClassicLayout(
    RaceModel race,
    List<_SessionDisplayItem> sessions,
    Color stageColor,
  ) {
    final nextDate = sessions.isNotEmpty ? sessions.last.time : (race.date ?? DateTime.now());
    final raceTimeStr = is24Hour
        ? DateFormat('d MMM | HH:mm').format(nextDate)
        : DateFormat('d MMM | hh:mm a').format(nextDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildLightsMatrix(stageColor),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              race.locality.isNotEmpty ? race.locality : race.country,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              raceTimeStr,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Race',
              style: TextStyle(
                color: stageColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              is24Hour
                  ? DateFormat('HH:mm').format(nextDate)
                  : DateFormat('hh:mm a').format(nextDate),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactTrackLayout(
    RaceModel race,
    List<_SessionDisplayItem> sessions,
    String trackAsset,
    Color stageColor,
  ) {
    final raceDate = sessions.isNotEmpty ? sessions.last.time : (race.date ?? DateTime.now());
    final dateRange = race.dateRange.isNotEmpty ? race.dateRange : DateFormat('dd - dd MMM').format(raceDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    race.country.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    race.locality.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: stageColor,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              race.round.padLeft(2, '0'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 17,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Center(
              child: Image.asset(
                trackAsset,
                fit: BoxFit.contain,
                color: stageColor.withValues(alpha: 0.95),
                errorBuilder: (_, __, ___) => const SizedBox(),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              dateRange,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              is24Hour
                  ? DateFormat('HH:mm').format(raceDate)
                  : DateFormat('hh:mm a').format(raceDate),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactLayout(
    RaceModel race,
    List<_SessionDisplayItem> sessions,
    String trackAsset,
    RaceSession? nextSession,
    Color stageColor,
  ) {
    final sessionName = nextSession != null ? nextSession.title : 'Race';
    final sessionDate = nextSession != null ? nextSession.startTime : (race.date ?? DateTime.now());
    final dateFormatted = is24Hour
        ? DateFormat('d MMM | HH:mm').format(sessionDate)
        : DateFormat('d MMM | hh:mm a').format(sessionDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    race.country,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    race.locality,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: stageColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${race.round}/',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Center(
              child: Image.asset(
                trackAsset,
                fit: BoxFit.contain,
                color: stageColor.withValues(alpha: 0.95),
                errorBuilder: (_, __, ___) => const SizedBox(),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              sessionName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              dateFormatted,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCarbonLayout(
    RaceModel race,
    List<_SessionDisplayItem> sessions,
    String countryCode,
    String trackAsset,
    RaceSession? nextSession,
    Color stageColor,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSessionsRow(sessions, stageColor),
        _buildCarbonBottomSection(
          race: race,
          countryCode: countryCode,
          trackAsset: trackAsset,
          nextSession: nextSession,
          stageColor: stageColor,
        ),
      ],
    );
  }

  Widget _buildSessionsRow(List<_SessionDisplayItem> sessions, Color stageColor) {
    final displaySessions = size == 'M' ? sessions.take(4).toList() : sessions;
    return Row(
      children: displaySessions.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isLast = index == displaySessions.length - 1;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 2.5,
                height: size == 'M' ? 22 : 25,
                decoration: BoxDecoration(
                  color: item.isNext ? stageColor : stageColor.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: item.isNext
                      ? [
                          BoxShadow(
                            color: stageColor.withValues(alpha: 0.6),
                            blurRadius: 5,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.shortTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size == 'M' ? 10.5 : 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      item.dateStr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: size == 'M' ? 8 : 8.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      item.timeStr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: size == 'M' ? 8.5 : 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast) const SizedBox(width: 4),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCarbonBottomSection({
    required RaceModel race,
    required String countryCode,
    required String trackAsset,
    required RaceSession? nextSession,
    required Color stageColor,
  }) {
    final sessionName = nextSession != null ? nextSession.title : 'Race';
    final sessionDate = nextSession != null ? nextSession.startTime : (race.date ?? DateTime.now());
    final dateFormatted = is24Hour
        ? DateFormat('d MMM | HH:mm').format(sessionDate)
        : DateFormat('d MMM | hh:mm a').format(sessionDate);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                race.country,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size == 'M' ? 16 : 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                race.locality,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: stageColor,
                  fontSize: size == 'M' ? 10.5 : 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              SizedBox(height: size == 'M' ? 6 : 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${race.round}/',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35),
                      fontSize: size == 'M' ? 20 : 25,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          sessionName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: size == 'M' ? 10.5 : 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          dateFormatted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: size == 'M' ? 9 : 9.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: SizedBox(
            height: size == 'M' ? 58 : 68,
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Positioned(
                  right: 4,
                  child: Text(
                    countryCode,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.07),
                      fontSize: size == 'M' ? 44 : 52,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Image.asset(
                      trackAsset,
                      fit: BoxFit.contain,
                      color: stageColor.withValues(alpha: 0.95),
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClassicLayout(
    RaceModel race,
    List<_SessionDisplayItem> sessions,
    Color stageColor,
  ) {
    final nextDate = sessions.isNotEmpty ? sessions.last.time : (race.date ?? DateTime.now());
    final raceTimeStr = is24Hour
        ? DateFormat('d MMM | HH:mm').format(nextDate)
        : DateFormat('d MMM | hh:mm a').format(nextDate);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: size == 'M' ? 5 : 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLightsMatrix(stageColor),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    race.locality.isNotEmpty ? race.locality : race.country,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size == 'M' ? 17 : 19,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    raceTimeStr,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: size == 'M' ? 10 : 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: size == 'M' ? 6 : 6,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: sessions.take(4).map((s) {
              return Row(
                children: [
                  Icon(
                    s.shortTitle.contains('Race') ? Icons.flag_rounded : Icons.cloud_outlined,
                    size: size == 'M' ? 12 : 13,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    DateFormat('d').format(s.time),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size == 'M' ? 11 : 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    DateFormat('EEE').format(s.time).toUpperCase(),
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: size == 'M' ? 8.5 : 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      s.shortTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size == 'M' ? 11 : 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    s.timeStr,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: size == 'M' ? 9.5 : 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildLightsMatrix(Color stageColor) {
    final matrixColors = [
      [const Color(0xFF0070D2), const Color(0xFFE10600), const Color(0xFFE10600), const Color(0xFF0070D2), const Color(0xFFFF8000)],
      [const Color(0xFF0070D2), const Color(0xFFE10600), const Color(0xFF00D2BE), const Color(0xFF00D2BE), const Color(0xFF00D2BE)],
      [const Color(0xFFFF8000), const Color(0xFF00D2BE), const Color(0xFFFF8000), Colors.white24, Colors.white24],
      [Colors.white12, Colors.white12, Colors.white12, Colors.white12, Colors.white12],
    ];

    final dotSize = size == 'S' ? 7.5 : (size == 'M' ? 9.0 : 10.5);
    final dotMargin = size == 'S' ? 2.5 : 3.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: matrixColors.map((row) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: size == 'S' ? 1.0 : 1.2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: row.map((color) {
              return Container(
                width: dotSize,
                height: dotSize,
                margin: EdgeInsets.only(right: dotMargin),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: color != Colors.white12 && color != Colors.white24
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.6),
                            blurRadius: 3,
                            spreadRadius: 0.5,
                          )
                        ]
                      : null,
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrackLayout(
    RaceModel race,
    List<_SessionDisplayItem> sessions,
    String trackAsset,
    Color stageColor,
  ) {
    final raceDate = sessions.isNotEmpty ? sessions.last.time : (race.date ?? DateTime.now());
    final dateRange = race.dateRange.isNotEmpty ? race.dateRange : DateFormat('dd - dd MMM').format(raceDate);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: size == 'M' ? 3 : 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    race.country.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size == 'M' ? 14 : 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    race.locality.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: stageColor,
                      fontSize: size == 'M' ? 10 : 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateRange,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: size == 'M' ? 9.5 : 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    race.round.padLeft(2, '0'),
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: size == 'M' ? 20 : 24,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Race',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: size == 'M' ? 10 : 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          is24Hour
                              ? DateFormat('HH:mm').format(raceDate)
                              : DateFormat('hh:mm a').format(raceDate),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: size == 'M' ? 9 : 9.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: size == 'M' ? 3 : 3,
          child: Center(
            child: Image.asset(
              trackAsset,
              fit: BoxFit.contain,
              color: stageColor.withValues(alpha: 0.95),
              errorBuilder: (_, __, ___) => const SizedBox(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: size == 'M' ? 5 : 4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: sessions.take(4).map((s) {
              return Row(
                children: [
                  Text(
                    DateFormat('dd').format(s.time),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size == 'M' ? 10.5 : 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    DateFormat('EEE').format(s.time).toUpperCase(),
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: size == 'M' ? 8.5 : 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      s.shortTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size == 'M' ? 10.5 : 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    s.timeStr,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: size == 'M' ? 9.5 : 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  List<_SessionDisplayItem> _extractDisplaySessions(RaceModel race) {
    final now = DateTime.now();
    final items = <_SessionDisplayItem>[];

    if (race.sessions.isEmpty) {
      final baseDate = race.date ?? DateTime(2026, 11, 21, 22, 0);
      final fp1 = baseDate.subtract(const Duration(days: 2, hours: 8));
      final fp2 = baseDate.subtract(const Duration(days: 2, hours: 4));
      final fp3 = baseDate.subtract(const Duration(days: 1, hours: 8));
      final quali = baseDate.subtract(const Duration(days: 1, hours: 4));

      return [
        _SessionDisplayItem('FP1', fp1, is24Hour, now),
        _SessionDisplayItem('FP2', fp2, is24Hour, now),
        _SessionDisplayItem('FP3', fp3, is24Hour, now),
        _SessionDisplayItem('Quali', quali, is24Hour, now),
        _SessionDisplayItem('Race', baseDate, is24Hour, now),
      ];
    }

    for (final s in race.sessions) {
      String short = s.title;
      final lower = short.toLowerCase();
      if (lower.contains('practice 1')) {
        short = 'FP1';
      } else if (lower.contains('practice 2')) {
        short = 'FP2';
      } else if (lower.contains('practice 3')) {
        short = 'FP3';
      } else if (lower.contains('sprint qualifying')) {
        short = 'Sprint SQ';
      } else if (lower.contains('sprint')) {
        short = 'Sprint';
      } else if (lower.contains('qualifying')) {
        short = 'Quali';
      } else if (lower.contains('race')) {
        short = 'Race';
      }

      items.add(_SessionDisplayItem(short, s.startTime, is24Hour, now));
    }

    return items.take(5).toList();
  }

  RaceSession? _findNextSession(RaceModel race) {
    final now = DateTime.now();
    for (final s in race.sessions) {
      if (s.startTime.isAfter(now)) {
        return s;
      }
    }
    return race.sessions.isNotEmpty ? race.sessions.last : null;
  }

  String _resolveCountryCode(RaceModel race) {
    final c = race.country.toLowerCase();
    if (c.contains('saudi')) return 'SAU';
    if (c.contains('united states') || c.contains('usa')) return 'USA';
    if (c.contains('vegas')) return 'LVS';
    if (c.contains('bahrain')) return 'BHR';
    if (c.contains('australia')) return 'AUS';
    if (c.contains('japan')) return 'JPN';
    if (c.contains('china')) return 'CHN';
    if (c.contains('miami')) return 'MIA';
    if (c.contains('italy') || c.contains('imola') || c.contains('monza')) return 'ITA';
    if (c.contains('monaco')) return 'MON';
    if (c.contains('canada')) return 'CAN';
    if (c.contains('spain')) return 'ESP';
    if (c.contains('austria')) return 'AUT';
    if (c.contains('britain') || c.contains('united kingdom')) return 'GBR';
    if (c.contains('hungary')) return 'HUN';
    if (c.contains('belgium')) return 'BEL';
    if (c.contains('netherlands')) return 'NLD';
    if (c.contains('azerbaijan')) return 'AZE';
    if (c.contains('singapore')) return 'SGP';
    if (c.contains('mexico')) return 'MEX';
    if (c.contains('brazil')) return 'BRA';
    if (c.contains('qatar')) return 'QAT';
    if (c.contains('abu dhabi') || c.contains('uae')) return 'UAE';
    return race.country.length >= 3 ? race.country.substring(0, 3).toUpperCase() : 'F1';
  }

  RaceModel _createFallbackRace() {
    return RaceModel(
      round: '21',
      raceName: 'Las Vegas Grand Prix',
      circuitId: 'las_vegas',
      circuitName: 'Las Vegas Strip Circuit',
      locality: 'Las Vegas',
      country: 'United States',
      date: DateTime(2026, 11, 22, 06, 0),
      dateRange: '19 - 22 Nov',
      isCompleted: false,
    );
  }
}

class _SessionDisplayItem {
  final String shortTitle;
  final DateTime time;
  final bool is24Hour;
  final DateTime now;

  _SessionDisplayItem(this.shortTitle, this.time, this.is24Hour, this.now);

  String get dateStr => DateFormat('MMM dd').format(time);

  String get timeStr {
    return is24Hour
        ? DateFormat('HH:mm').format(time)
        : DateFormat('hh:mm a').format(time);
  }

  bool get isCompleted => time.isBefore(now);
  bool get isNext => !isCompleted && time.difference(now).inHours <= 36;
}

class _GlassStripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..strokeWidth = 1.0;

    const spacing = 10.0;
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, size.height),
        Offset(i + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
