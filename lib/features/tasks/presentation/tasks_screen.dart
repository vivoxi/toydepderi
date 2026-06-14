import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/tasks/presentation/task_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

/// Işler — the wedding to-do checklist for the active toý.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider).valueOrNull ?? const [];
    final counts = ref.watch(taskCountsProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceSoft,
        title: const Text('Işler'),
        actions: [
          if (counts.total > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text('${counts.done}/${counts.total}',
                    style: AppTextStyles.caption),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTask(context, ref),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Iş goş', style: TextStyle(color: Colors.white)),
      ),
      body: tasks.isEmpty
          ? const Center(
              child: Text('Entek iş ýok.',
                  style: TextStyle(color: AppColors.text3)),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (_, i) => _TaskRow(task: tasks[i]),
            ),
    );
  }

  Future<void> _addTask(BuildContext context, WidgetRef ref) async {
    final toy = ref.read(activeToyProvider).valueOrNull;
    if (toy == null) return;
    final ctrl = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Täze iş'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
              labelText: 'Näme etmeli', border: OutlineInputBorder()),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Goýbolsun'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Goş'),
          ),
        ],
      ),
    );
    if (title != null && title.isNotEmpty) {
      await ref.read(taskDaoProvider).addTask(toyId: toy.id, title: title);
    }
  }
}

class _TaskRow extends ConsumerWidget {
  final TaskRow task;
  const _TaskRow({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = task.dueDate;
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.negativeSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: AppColors.negativeOn),
      ),
      onDismissed: (_) => ref.read(taskDaoProvider).deleteTask(task.id),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => ref.read(taskDaoProvider).setDone(task.id, !task.isDone),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Icon(
                task.isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: task.isDone ? AppColors.primary : AppColors.text3,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTextStyles.body.copyWith(
                        color: task.isDone ? AppColors.text3 : AppColors.text,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (due != null) ...[
                      const SizedBox(height: 2),
                      Text(DateFormat('d MMM yyyy').format(due),
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.text3)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
