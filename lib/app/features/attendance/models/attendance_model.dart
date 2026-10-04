
class AttendanceHistoryItem {
  final String checkIn;
  final String? checkOut;
  final double hoursWorked;

  AttendanceHistoryItem({required this.checkIn, this.checkOut, required this.hoursWorked,});

  factory AttendanceHistoryItem.fromJson(Map<String, dynamic> json) => AttendanceHistoryItem(
        checkIn: json['check_in'] as String,
        checkOut: json['check_out'] as String?,
        hoursWorked: (json['hours_worked'] as num?)?.toDouble() ?? 0,
      );
}
