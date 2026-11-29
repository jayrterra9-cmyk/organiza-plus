import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/local_store.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.selectedDate});
  final DateTime selectedDate;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final String _dateKey;
  late List<Task> _tasks;

  @override
  void initState() {
    super.initState();
    _dateKey = DateFormat('yyyy-MM-dd').format(widget.selectedDate);
    _tasks = LocalStore.instance.tasksFor(_dateKey);
  }

  List<Task> get _orderedTasks {
    final copy = [..._tasks];
    copy.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    return copy;
  }

  Future<void> _save() => LocalStore.instance.saveTasks(_dateKey, _tasks);

  Future<void> _showAddDialog() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: const Row(
          children: [
            Icon(Icons.add_task_rounded, color: AppTheme.purple),
            SizedBox(width: 10),
            Text('Nova tarefa'),
          ],
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ex.: Estudar Flutter'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 46)),
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (title == null || title.isEmpty) return;
    setState(() => _tasks.add(Task(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title)));
    await _save();
  }

  Future<void> _toggle(Task task, bool? value) async {
    setState(() => task.isCompleted = value ?? false);
    await _save();
  }

  Future<void> _remove(Task task) async {
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
    await _save();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('“${task.title}” foi removida.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat("EEEE, dd 'de' MMMM", 'pt_BR').format(widget.selectedDate);
    final pending = _tasks.where((task) => !task.isCompleted).length;
    final completed = _tasks.length - pending;

    return Scaffold(
      appBar: AppBar(title: const Text('Minhas tarefas', style: TextStyle(fontWeight: FontWeight.w900))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: AppTheme.pink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova tarefa', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppTheme.navy, AppTheme.purple]),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [BoxShadow(color: Color(0x3016213E), blurRadius: 24, offset: Offset(0, 12))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateLabel[0].toUpperCase() + dateLabel.substring(1), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _Counter(icon: Icons.timelapse_rounded, value: pending, label: 'Pendentes', color: AppTheme.pink),
                            const SizedBox(width: 12),
                            _Counter(icon: Icons.check_circle_rounded, value: completed, label: 'Concluídas', color: AppTheme.aqua),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _tasks.isEmpty
                      ? const _EmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 110),
                          itemCount: _orderedTasks.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final task = _orderedTasks[index];
                            return Dismissible(
                              key: ValueKey(task.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _remove(task),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                                child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: task.isCompleted ? const Color(0xFFBFECE5) : const Color(0xFFE7E1FF)),
                                ),
                                child: CheckboxListTile(
                                  value: task.isCompleted,
                                  onChanged: (value) => _toggle(task, value),
                                  activeColor: AppTheme.aqua,
                                  checkColor: AppTheme.navy,
                                  controlAffinity: ListTileControlAffinity.leading,
                                  secondary: IconButton(
                                    tooltip: 'Remover',
                                    onPressed: () => _remove(task),
                                    icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFF98A2B3)),
                                  ),
                                  title: Text(
                                    task.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: task.isCompleted ? const Color(0xFF98A2B3) : AppTheme.navy,
                                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  subtitle: Text(task.isCompleted ? 'Tarefa concluída' : 'Tarefa em andamento'),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.icon, required this.value, required this.label, required this.color});
  final IconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text('$value', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(width: 6),
            Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(color: AppTheme.aqua.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: const Icon(Icons.task_alt_rounded, size: 52, color: Color(0xFF079785)),
            ),
            const SizedBox(height: 20),
            const Text('Dia livre por enquanto!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.navy)),
            const SizedBox(height: 8),
            const Text('Toque em “Nova tarefa” para planejar seu dia.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF667085))),
          ],
        ),
      ),
    );
  }
}
