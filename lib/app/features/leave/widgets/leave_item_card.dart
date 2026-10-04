// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class LeaveItemCard extends StatelessWidget {
  final dynamic request; // LeaveRequestItem

  const LeaveItemCard({super.key, required this.request});

  int _calculateDays(String? startStr, String? endStr) {
    if (startStr == null || endStr == null) return 1;
    try {
      final start = DateTime.parse(startStr);
      final end = DateTime.parse(endStr);
      final difference = end.difference(start).inDays + 1;
      return difference > 0 ? difference : 1;
    } catch (_) {
      return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = (request.status as String? ?? 'pending').toLowerCase();
    final isApproved = status == 'approved';
    final isRejected = status == 'rejected';

    final statusColor = isApproved
        ? const Color(0xFF00B894)
        : isRejected
        ? Colors.red
        : Colors.orange;

    final days = _calculateDays(request.startDate, request.endDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.confirmation_number_outlined,
                size: 18,
                color: Color(0xFF6C5CE7),
              ),
              const SizedBox(width: 8),
              Text(
                request.startDate ?? 'Date',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Leave Date',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      // Wrapped in Flexible to adapt dynamically without throwing overflow errors
                      Text(
                        '${request.startDate} - ${request.endDate}',
                        overflow: TextOverflow.ellipsis,
                        maxLines:
                            2, // Allows wrapping to 2 lines if space is tight
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Total Leave',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$days ${days == 1 ? "Day" : "Days"}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isApproved
                        ? Icons.check_circle
                        : isRejected
                        ? Icons.cancel
                        : Icons.access_time_filled,
                    size: 16,
                    color: statusColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${status[0].toUpperCase()}${status.substring(1)}',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text(
                    'By ',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const CircleAvatar(
                    radius: 10,
                    backgroundColor: Color(0xFFFFD2E8),
                    child: Icon(Icons.person, size: 12, color: Colors.pink),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    request.leaveType ?? 'Admin',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
