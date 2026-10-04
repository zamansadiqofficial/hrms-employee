// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class BurnoutStatsCard extends StatelessWidget {
  final String status; // 'Good' or 'Poor'
  final int completedDifference;

  const BurnoutStatsCard({
    super.key,
    this.status = 'Good',
    this.completedDifference = 4,
  });

  @override
  Widget build(BuildContext context) {
    final bool isGood = status == 'Good';
    final Color primaryColor = isGood ? Colors.green : Colors.deepOrange;
    final Color badgeBgColor = (isGood ? Colors.green : Colors.deepOrange)
        .withOpacity(0.15);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Sprint 20 - Burnout Stats',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.grey, fontSize: 13),
                children: [
                  const TextSpan(text: "You've completed "),
                  TextSpan(
                    text: '$completedDifference more tasks than usual',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const TextSpan(
                    text: ', maintain your task with your supervisor',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    isGood
                        ? Icons.sentiment_satisfied_alt
                        : Icons.sentiment_dissatisfied,
                    color: primaryColor,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: isGood ? 0.3 : 0.7,
                        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                        backgroundColor: Colors.grey[200],
                        minHeight: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
