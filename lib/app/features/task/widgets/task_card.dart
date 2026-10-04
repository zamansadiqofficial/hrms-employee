import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  final dynamic task;
  final VoidCallback onTap;

  const TaskCard({super.key, required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFF6C5CE7),
                    child: const Icon(Icons.bolt, size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.title ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildChip(
                    task.status.replaceAll('_', ' '),
                    Colors.grey[200]!,
                    Colors.black87,
                    icon: Icons.access_time,
                  ),
                  const SizedBox(width: 8),
                  _buildChip('High', Colors.red[100]!, Colors.red, icon: Icons.flag),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: task.status == 'done' ? 1.0 : (task.status == 'in_progress' ? 0.5 : 0.1),
                color: const Color(0xFF6C5CE7),
                backgroundColor: Colors.grey[200],
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.amber,
                    child: Icon(Icons.person, size: 14, color: Colors.white),
                  ),
                  Row(
                    children: [
                      if (task.dueDate != null) ...[
                        Chip(
                          avatar: const Icon(Icons.calendar_today, size: 12),
                          label: Text('${task.dueDate}', style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 6),
                      ],
                      const Chip(
                        avatar: Icon(Icons.chat_bubble_outline, size: 12),
                        label: Text('2', style: TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color bg, Color text, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: text),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}