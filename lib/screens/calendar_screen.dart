import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../theme.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    // Base date calculation
    final baseDate = DateTime(2027, 1, 11).add(Duration(days: state.weekOffset * 7));
    final startDateStr = '${baseDate.day}';
    final endDate = baseDate.add(const Duration(days: 6));
    final endDateStr = '${endDate.day} ${_monthName(endDate.month)} ${endDate.year}';
    final weekRangeLabel = '$startDateStr–$endDateStr';

    final filteredEvents = state.agendaEvents.where((e) {
      if (state.calendarFilter != 'all' && e.category != state.calendarFilter) {
        return false;
      }
      if (state.selectedDayIndex != null) {
        final dayNum = baseDate.add(Duration(days: state.selectedDayIndex!)).day.toString();
        return e.day == dayNum;
      }
      return true;
    }).toList();

    return AnimatedFadeSlide(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Calendrier', style: TextStyle(fontFamily: 'Georgia', fontSize: 26, fontWeight: FontWeight.w600, color: Color(0xFF25303D))),
                    SizedBox(height: 6),
                    Text('Consultez vos cours, épreuves et travaux à rendre au même endroit.', style: TextStyle(color: EcampusColors.muted, fontSize: 13, height: 1.4)),
                  ],
                ),
                // Month view expand toggle
                IconButton(
                  icon: Icon(
                    state.isMonthCalendarExpanded ? Icons.calendar_view_month : Icons.calendar_month_outlined,
                    color: EcampusColors.wine,
                    size: 26,
                  ),
                  onPressed: () => state.toggleMonthCalendarExpanded(),
                  tooltip: 'Dérouler sur tout le mois',
                ),
              ],
            ),
            const SizedBox(height: 20),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Week Navigation Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _periodControlBtn('‹', () => state.changeWeek(-1)),
                          const SizedBox(width: 8),
                          Text(weekRangeLabel, style: const TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          _periodControlBtn('›', () => state.changeWeek(1)),
                        ],
                      ),
                      TextButton(
                        onPressed: () => state.toggleMonthCalendarExpanded(),
                        child: Text(
                          state.isMonthCalendarExpanded ? 'Réduire ↑' : 'Vue Mois ↓',
                          style: const TextStyle(color: EcampusColors.wine, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Expanded Month View (Grayscale past days)
                  if (state.isMonthCalendarExpanded) ...[
                    const Text('Janvier 2027 · Vue mensuelle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: EcampusColors.ink)),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: 31,
                      itemBuilder: (context, idx) {
                        final dayNum = idx + 1;
                        final isPast = dayNum < 14; // Current day 14
                        final hasEvent = state.agendaEvents.any((e) => e.day == dayNum.toString());

                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: isPast ? Colors.black.withValues(alpha: 0.04) : EcampusColors.paper,
                            border: dayNum == 14 ? Border.all(color: EcampusColors.wine, width: 2) : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNum',
                                style: TextStyle(
                                  color: isPast ? EcampusColors.muted.withValues(alpha: 0.5) : EcampusColors.ink,
                                  fontSize: 12,
                                  fontWeight: dayNum == 14 ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              if (hasEvent) ...[
                                const SizedBox(height: 3),
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    color: EcampusColors.gold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    // Standard Week Days row with Dot Markers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(7, (idx) {
                        final d = baseDate.add(Duration(days: idx));
                        final dayName = _dayShortName(d.weekday);
                        final dayNum = '${d.day}';
                        final isSelected = state.selectedDayIndex == idx;
                        final hasEvent = state.agendaEvents.any((e) => e.day == dayNum);

                        return InkWell(
                          onTap: () => state.selectCalendarDay(idx),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: isSelected ? EcampusColors.wine : Colors.transparent,
                            ),
                            child: Column(
                              children: [
                                Text(dayName, style: TextStyle(color: isSelected ? Colors.white : EcampusColors.muted, fontSize: 10)),
                                const SizedBox(height: 4),
                                Text(dayNum, style: TextStyle(color: isSelected ? Colors.white : EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                // Dot Marker for events
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: hasEvent ? (isSelected ? Colors.white : EcampusColors.gold) : Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Category Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterBtn(context, 'Tout', 'all', state.calendarFilter == 'all'),
                        const SizedBox(width: 8),
                        _filterBtn(context, 'Cours', 'class', state.calendarFilter == 'class'),
                        const SizedBox(width: 8),
                        _filterBtn(context, 'À rendre', 'deadline', state.calendarFilter == 'deadline'),
                        const SizedBox(width: 8),
                        _filterBtn(context, 'Évaluations', 'exam', state.calendarFilter == 'exam'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: EcampusColors.line),
                  const SizedBox(height: 12),
                  if (filteredEvents.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Aucun événement pour ce filtre.', style: TextStyle(color: EcampusColors.muted, fontSize: 12))),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredEvents.length,
                      separatorBuilder: (context, index) => const Divider(height: 1, color: EcampusColors.line),
                      itemBuilder: (context, index) {
                        final event = filteredEvents[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: EcampusColors.paper,
                                ),
                                child: Column(
                                  children: [
                                    Text(event.day, style: TextStyle(color: EcampusColors.wine, fontSize: 13, fontWeight: FontWeight.bold, height: 1)),
                                    Text(event.month, style: const TextStyle(color: EcampusColors.wine, fontSize: 9)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 4,
                                height: 34,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: event.isGold ? EcampusColors.gold : EcampusColors.wine,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(event.title, style: const TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 3),
                                    Text('${event.time} · ${event.subtitle}', style: const TextStyle(color: EcampusColors.muted, fontSize: 11)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = ['janv.', 'févr.', 'mars', 'avril', 'mai', 'juin', 'juill.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
    return months[month - 1];
  }

  String _dayShortName(int weekday) {
    const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return days[weekday - 1];
  }

  Widget _periodControlBtn(String label, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: EcampusColors.line),
          borderRadius: BorderRadius.circular(6),
          color: Colors.white,
        ),
        child: Text(label, style: const TextStyle(color: EcampusColors.muted, fontSize: 14, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _filterBtn(BuildContext context, String label, String filterKey, bool isPressed) {
    final state = context.read<AppState>();
    return InkWell(
      onTap: () => state.setCalendarFilter(filterKey),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: isPressed ? const Color(0xFFDFCACA) : EcampusColors.line),
          borderRadius: BorderRadius.circular(8),
          color: isPressed ? EcampusColors.wineSoft : EcampusColors.surface,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isPressed ? EcampusColors.wineDeep : EcampusColors.muted,
            fontSize: 11,
            fontWeight: isPressed ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
