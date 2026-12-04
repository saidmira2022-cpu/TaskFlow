import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_service.dart';

const Color primary = Color(0xFF3157D5);
const Color darkBlue = Color(0xFF172554);
const Color background = Color(0xFFF4F7FC);

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final TaskService service = TaskService();

  List<Task> tasks = [];
  bool loading = true;
  String selectedFilter = 'Toutes';

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    setState(() => loading = true);

    try {
      final result = await service.getTasks();
      if (!mounted) return;

      setState(() {
        tasks = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage('Erreur de chargement: $e', isError: true);
    }
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF15803D),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<Task?> showTaskDialog({Task? existingTask}) async {
    final titleController = TextEditingController(
      text: existingTask?.titre ?? '',
    );
    final descriptionController = TextEditingController(
      text: existingTask?.description ?? '',
    );
    final dateController = TextEditingController(
      text: existingTask?.dateEcheance ?? '',
    );

    String priority = existingTask?.priorite ?? 'Moyenne';

    final result = await showDialog<Task>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(
                existingTask == null ? 'Nouvelle tâche' : 'Modifier la tâche',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: inputDecoration(
                          'Titre de la tâche',
                          Icons.title,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: inputDecoration(
                          'Description',
                          Icons.description_outlined,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: priority,
                        decoration: inputDecoration(
                          'Priorité',
                          Icons.flag_outlined,
                        ),
                        items: ['Haute', 'Moyenne', 'Basse']
                            .map(
                              (p) => DropdownMenuItem(value: p, child: Text(p)),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => priority = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: dateController,
                        readOnly: true,
                        decoration: inputDecoration(
                          'Date d’échéance',
                          Icons.calendar_month,
                        ),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );

                          if (date != null) {
                            dateController.text =
                                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isEmpty ||
                        dateController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Remplissez le titre et la date'),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      Task(
                        id: existingTask?.id,
                        titre: titleController.text.trim(),
                        description: descriptionController.text.trim(),
                        priorite: priority,
                        dateEcheance: dateController.text,
                        terminee: existingTask?.terminee ?? false,
                      ),
                    );
                  },
                  child: Text(existingTask == null ? 'Ajouter' : 'Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
    dateController.dispose();

    return result;
  }

  Future<void> addTask() async {
    final task = await showTaskDialog();
    if (task == null) return;

    try {
      await service.addTask(task);
      await loadTasks();
      if (mounted) showMessage('Tâche ajoutée avec succès');
    } catch (e) {
      if (mounted) showMessage('Erreur: $e', isError: true);
    }
  }

  Future<void> editTask(Task oldTask) async {
    final updatedTask = await showTaskDialog(existingTask: oldTask);
    if (updatedTask == null) return;

    try {
      await service.updateTask(updatedTask);
      await loadTasks();
      if (mounted) showMessage('Tâche modifiée avec succès');
    } catch (e) {
      if (mounted) showMessage('Erreur: $e', isError: true);
    }
  }

  Future<void> deleteTask(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content: Text('Voulez-vous supprimer "${task.titre}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true || task.id == null) return;

    try {
      await service.deleteTask(task.id!);
      await loadTasks();
      if (mounted) showMessage('Tâche supprimée');
    } catch (e) {
      if (mounted) showMessage('Erreur: $e', isError: true);
    }
  }

  Future<void> completeTask(Task task) async {
    if (task.id == null) return;

    try {
      await service.completeTask(task.id!);
      await loadTasks();
      if (mounted) showMessage('Tâche marquée comme terminée');
    } catch (e) {
      if (mounted) showMessage('Erreur: $e', isError: true);
    }
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFDCE3F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
    );
  }

  List<Task> get filteredTasks {
    if (selectedFilter == 'En cours') {
      return tasks.where((t) => !t.terminee).toList();
    }
    if (selectedFilter == 'Terminées') {
      return tasks.where((t) => t.terminee).toList();
    }
    return tasks;
  }

  Color priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'haute':
        return const Color(0xFFDC2626);
      case 'basse':
        return const Color(0xFF16A34A);
      default:
        return const Color(0xFFD97706);
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((t) => t.terminee).length;
    final pending = tasks.length - completed;
    final progress = tasks.isEmpty ? 0.0 : completed / tasks.length;

    return Scaffold(
      backgroundColor: background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTask,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 5,
        icon: const Icon(Icons.add),
        label: const Text(
          'Nouvelle tâche',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadTasks,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF172554), Color(0xFF3157D5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.task_alt,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TaskFlow',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'TASK MANAGEMENT',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: loadTasks,
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                            ),
                            tooltip: 'Actualiser',
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        'Bonjour !',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Organisez votre travail.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Progression globale',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${(progress * 100).round()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor: Colors.white24,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF6EE7B7),
                                ),
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              '$completed tâches terminées sur ${tasks.length}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Vue d’ensemble',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: darkBlue,
                        ),
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cardWidth = (constraints.maxWidth - 24) / 3;

                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              statCard(
                                'Total',
                                tasks.length,
                                Icons.list_alt,
                                primary,
                                cardWidth,
                              ),
                              statCard(
                                'En cours',
                                pending,
                                Icons.pending_actions,
                                const Color(0xFFD97706),
                                cardWidth,
                              ),
                              statCard(
                                'Terminées',
                                completed,
                                Icons.check_circle_outline,
                                const Color(0xFF16A34A),
                                cardWidth,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Mes tâches',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: darkBlue,
                              ),
                            ),
                          ),
                          Text(
                            '${filteredTasks.length} résultat(s)',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['Toutes', 'En cours', 'Terminées'].map((
                            filter,
                          ) {
                            final selected = selectedFilter == filter;
                            return Padding(
                              padding: const EdgeInsets.only(right: 9),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: selected,
                                onSelected: (_) {
                                  setState(() => selectedFilter = filter);
                                },
                                selectedColor: primary,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFF64748B),
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide(
                                  color: selected
                                      ? primary
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: primary),
                  ),
                )
              else if (filteredTasks.isEmpty)
                SliverFillRemaining(hasScrollBody: false, child: emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return taskCard(filteredTasks[index]);
                    }, childCount: filteredTasks.length),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget statCard(
    String title,
    int value,
    IconData icon,
    Color color,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE8EDF5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 9),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkBlue,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                title,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget taskCard(Task task) {
    final color = priorityColor(task.priorite);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE8EDF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: task.terminee
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  task.terminee
                      ? Icons.check_circle
                      : Icons.assignment_outlined,
                  color: task.terminee ? const Color(0xFF16A34A) : primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  task.titre,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                    decoration: task.terminee
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Options',
                onSelected: (value) {
                  if (value == 'edit') editTask(task);
                  if (value == 'delete') deleteTask(task);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 19),
                        SizedBox(width: 9),
                        Text('Modifier'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red, size: 19),
                        SizedBox(width: 9),
                        Text('Supprimer'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              task.description,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              infoBadge(Icons.flag_outlined, task.priorite, color),
              infoBadge(
                Icons.calendar_today_outlined,
                task.dateEcheance,
                const Color(0xFF64748B),
              ),
              infoBadge(
                task.terminee ? Icons.check_circle : Icons.timelapse,
                task.terminee ? 'Terminée' : 'En cours',
                task.terminee
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFD97706),
              ),
            ],
          ),
          if (!task.terminee) ...[
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => completeTask(task),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Marquer comme terminée'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF15803D),
                  side: const BorderSide(color: Color(0xFFBBF7D0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget infoBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFE8EEFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.task_alt, size: 45, color: primary),
            ),
            const SizedBox(height: 18),
            const Text(
              'Aucune tâche trouvée',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: darkBlue,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajoutez une tâche pour commencer à organiser votre travail.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
