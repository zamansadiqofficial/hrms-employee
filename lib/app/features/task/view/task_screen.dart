import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/task_provider.dart';
import '../widgets/burnout_card.dart';
import '../widgets/task_card.dart';
import '../widgets/task_header.dart';
import '../widgets/workSummary_card.dart';
import 'task_detail.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tasksProvider.notifier).fetchMyTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasksProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(tasksProvider.notifier).fetchMyTasks(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    const TaskHeader(),
                    Transform.translate(
                      offset: const Offset(0, -60),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          children: [
                            WorkSummaryCard(
                              todoCount: state.tasks
                                  .where((t) => t.status == 'todo')
                                  .length,
                              inProgressCount: state.tasks
                                  .where((t) => t.status == 'in_progress')
                                  .length,
                              doneCount: state.tasks
                                  .where((t) => t.status == 'done')
                                  .length,
                            ),
                            const SizedBox(height: 12),
                            const BurnoutStatsCard(
                              status: 'Good',
                              completedDifference: 4,
                            ),
                            const SizedBox(height: 16),
                            _buildFilterBar(state.tasks),
                            const SizedBox(height: 16),
                            if (state.tasks.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Text('No tasks assigned yet.'),
                              )
                            else
                              ...state.tasks
                                  .where((t) => _filterTask(t.status))
                                  .map(
                                    (task) => TaskCard(
                                      task: task,
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              TaskDetailScreen(task: task),
                                        ),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          //   child: SizedBox(
          //     width: double.infinity,
          //     child: ElevatedButton(
          //       style: ElevatedButton.styleFrom(
          //         backgroundColor: const Color(0xFF6C5CE7),
          //         padding: const EdgeInsets.symmetric(vertical: 16),
          //         shape: RoundedRectangleBorder(
          //           borderRadius: BorderRadius.circular(24),
          //         ),
          //       ),
          //       onPressed: () {},
          //       child: const Text(
          //         'Create Task',
          //         style: TextStyle(color: Colors.white, fontSize: 16),
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  bool _filterTask(String status) {
    if (_selectedFilter == 'All') return true;
    if (_selectedFilter == 'In Progress' && status == 'in_progress') {
      return true;
    }
    if (_selectedFilter == 'Finish' && status == 'done') return true;
    if (_selectedFilter == 'To Do' && status == 'todo') return true;
    return false;
  }

  Widget _buildFilterBar(List tasks) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildFilterChip('All', tasks.length),
          _buildFilterChip(
            'In Progress',
            tasks.where((t) => t.status == 'in_progress').length,
          ),
          _buildFilterChip(
            'Finish',
            tasks.where((t) => t.status == 'done').length,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C5CE7) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 10,
              backgroundColor: isSelected ? Colors.orange : Colors.grey[300],
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
