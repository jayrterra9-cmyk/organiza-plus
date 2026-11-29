import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../theme/app_theme.dart';
import 'auth_screen.dart';
import 'tasks_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  void _openTasks() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TasksScreen(selectedDate: _selectedDay)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = DateFormat("dd 'de' MMMM 'de' yyyy", 'pt_BR').format(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Olá, Jayr!', style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.navy)),
            Text('Escolha o dia que deseja organizar', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Color(0xFF667085))),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const AuthScreen()),
              (_) => false,
            ),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.purple, Color(0xFF9B5CFF), AppTheme.pink],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [BoxShadow(color: Color(0x336C4DFF), blurRadius: 28, offset: Offset(0, 14))],
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(23)),
                      child: TableCalendar<void>(
                        locale: 'pt_BR',
                        firstDay: DateTime.utc(2020, 1, 1),
                        lastDay: DateTime.utc(2035, 12, 31),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                        onDaySelected: (selected, focused) => setState(() {
                          _selectedDay = selected;
                          _focusedDay = focused;
                        }),
                        onPageChanged: (focused) => _focusedDay = focused,
                        calendarStyle: CalendarStyle(
                          outsideDaysVisible: false,
                          todayDecoration: BoxDecoration(color: AppTheme.aqua.withValues(alpha: 0.7), shape: BoxShape.circle),
                          selectedDecoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [AppTheme.purple, AppTheme.pink]),
                            shape: BoxShape.circle,
                          ),
                          selectedTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.navy),
                        ),
                        daysOfWeekStyle: const DaysOfWeekStyle(
                          weekdayStyle: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.purple),
                          weekendStyle: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.pink),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(color: AppTheme.aqua.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(17)),
                          child: const Icon(Icons.event_available_rounded, color: Color(0xFF079785)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Dia selecionado', style: TextStyle(color: Color(0xFF667085))),
                              const SizedBox(height: 2),
                              Text(selectedLabel, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.navy)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _openTasks,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Ver tarefas deste dia'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
