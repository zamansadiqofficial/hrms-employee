import 'package:flutter/material.dart';

class ExpenseHeader extends StatelessWidget {
  const ExpenseHeader({super.key});

  static const primaryColor = Color(0xFF6C5CE7);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 64, 20, 78),
      decoration: const BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Expense Summary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Claim your expenses here.",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          const Icon(
            Icons.credit_card,
            size: 56,
            color: Colors.white24,
          ),
        ],
      ),
    );
  }
}
