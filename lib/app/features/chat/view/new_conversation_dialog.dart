import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/provider/auth_provider.dart';

class _PickableEmployee {
  const _PickableEmployee({required this.id, required this.fullName});

  final String id;
  final String fullName;
}

final _pickableEmployeesProvider =
    FutureProvider.autoDispose<List<_PickableEmployee>>((ref) async {
      final dio = ref.watch(apiClientProvider).dio;
      final response = await dio.get('/employees/directory');
      return (response.data['employees'] as List)
          .map(
            (json) => _PickableEmployee(
              id: json['id'] as String,
              fullName: json['full_name'] as String? ?? '—',
            ),
          )
          .toList();
    });

/// Fetches the company's employee list and lets the user pick one to start
/// a chat with. Returns the selected employee's id, or null if cancelled.
Future<String?> showNewConversationDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (context) => const _NewConversationDialogContent(),
  );
}

class _NewConversationDialogContent extends ConsumerWidget {
  const _NewConversationDialogContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employees = ref.watch(_pickableEmployeesProvider);

    return AlertDialog(
      title: const Text('New message'),
      content: SizedBox(
        width: 320,
        height: 400,
        child: employees.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load coworkers.'),
                TextButton(
                  onPressed: () => ref.invalidate(_pickableEmployeesProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (list) => list.isEmpty
              ? const Center(child: Text('No coworkers found'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final employee = list[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          employee.fullName.isNotEmpty
                              ? employee.fullName[0]
                              : '?',
                        ),
                      ),
                      title: Text(employee.fullName),
                      onTap: () => Navigator.of(context).pop(employee.id),
                    );
                  },
                ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
