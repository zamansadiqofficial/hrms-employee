import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_provider.dart';

class _PickableEmployee {
  final String id;
  final String fullName;
  _PickableEmployee({required this.id, required this.fullName});
}

/// Fetches the company's employee list and lets the user pick one to start
/// a chat with. Returns the selected employee's id, or null if cancelled.
Future<String?> showNewConversationDialog(BuildContext context) async {
  return showDialog<String>(
    context: context,
    builder: (context) => const _NewConversationDialogContent(),
  );
}

class _NewConversationDialogContent extends ConsumerStatefulWidget {
  const _NewConversationDialogContent();

  @override
  ConsumerState<_NewConversationDialogContent> createState() => _NewConversationDialogContentState();
}

class _NewConversationDialogContentState extends ConsumerState<_NewConversationDialogContent> {
  List<_PickableEmployee> _employees = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dio = ref.read(apiClientProvider).dio;
      final response = await dio.get('/employees/directory');
      final list = (response.data['employees'] as List)
          .map((j) => _PickableEmployee(id: j['id'] as String, fullName: j['full_name'] as String? ?? '—'))
          .toList();
      if (mounted) setState(() { _employees = list; _loading = false; });
    } on DioException {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New message'),
      content: SizedBox(
        width: 320,
        height: 400,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _employees.isEmpty
                ? const Center(child: Text('No coworkers found'))
                : ListView.builder(
                    itemCount: _employees.length,
                    itemBuilder: (context, index) {
                      final e = _employees[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text(e.fullName.isNotEmpty ? e.fullName[0] : '?')),
                        title: Text(e.fullName),
                        onTap: () => Navigator.of(context).pop(e.id),
                      );
                    },
                  ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    );
  }
}