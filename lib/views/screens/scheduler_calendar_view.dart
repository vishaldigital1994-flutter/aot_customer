import 'package:customer/services/scheduler_service.dart';
import 'package:customer/views/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class SchedulerCalendarView extends StatefulWidget {
  final String memberId;

  const SchedulerCalendarView({super.key, required this.memberId});

  @override
  State<SchedulerCalendarView> createState() => _SchedulerCalendarViewState();
}

class _SchedulerCalendarViewState extends State<SchedulerCalendarView> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  Map<DateTime, List> _events = {};

  String _schedulerType = "Daily";
  bool _autoBooking = true;
  bool _reminder = true;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSchedulers();
  }

  Future<void> _loadSchedulers() async {
    final data = await SchedulerService.getMemberSchedulers(widget.memberId);

    Map<DateTime, List> map = {};

    for (var s in data) {
      DateTime date = DateTime.parse(s['scheduleDate']);
      DateTime key = DateTime(date.year, date.month, date.day);

      map[key] = map[key] ?? [];
      map[key]!.add(s);
    }

    setState(() {
      _events = map;
    });
  }

  List _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  Future<void> _saveScheduler() async {
    await SchedulerService.createScheduler({
      "memberId": widget.memberId,
      "scheduleDate": _selectedDay.toIso8601String(),
      "scheduleType": _schedulerType,
      "autoBooking": _autoBooking,
      "reminder": _reminder,
      "note": _noteCtrl.text,
      "pickup": {"address": "Home"},
      "drop": {"address": "Office"},
    });

    _noteCtrl.clear();
    _loadSchedulers();
  }

  Widget _typeCard(String type) {
    final bool selected = _schedulerType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _schedulerType = type),
        child: Card(
          color: selected
              ? AppColors.primary
              : AppColors.primary.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Text(
                type,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scheduler Calendar"),
        backgroundColor: AppColors.primary,
      ),

      /// ✅ FIX STARTS HERE
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// SCHEDULER TYPE
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Scheduler Type",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _typeCard("Daily"),
                        _typeCard("Weekly"),
                        _typeCard("Monthly"),
                        _typeCard("Custom"),
                      ],
                    ),
                  ],
                ),
              ),

              /// SWITCHES
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _autoBooking,
                      activeColor: AppColors.primary,
                      title: const Text("Auto Booking"),
                      subtitle: const Text("Automatically create booking"),
                      onChanged: (v) => setState(() => _autoBooking = v),
                    ),
                    SwitchListTile(
                      value: _reminder,
                      activeColor: AppColors.primary,
                      title: const Text("Reminder Notification"),
                      subtitle: const Text("Notify before scheduled ride"),
                      onChanged: (v) => setState(() => _reminder = v),
                    ),
                  ],
                ),
              ),

              /// NOTE
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _noteCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Add note for rider (optional)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              /// SAVE BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.save),
                    label: const Text("Save Scheduler"),
                    onPressed: _saveScheduler,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              /// CALENDAR
              TableCalendar(
                firstDay: DateTime.utc(2022),
                lastDay: DateTime.utc(2035),
                focusedDay: _focusedDay,
                calendarFormat: CalendarFormat.month,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                eventLoader: _getEventsForDay,
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              /// EVENT LIST (FIXED)
              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                children: _getEventsForDay(_selectedDay).map((s) {
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.schedule),
                      title: Text(s['scheduleType']),
                      subtitle: s['note'] != null
                          ? Text("Note: ${s['note']}")
                          : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await SchedulerService.deleteScheduler(s['_id']);
                          _loadSchedulers();
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
