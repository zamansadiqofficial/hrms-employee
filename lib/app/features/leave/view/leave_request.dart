// ignore_for_file: use_build_context_synchronously, unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/leave_form_provider.dart';
import '../provider/leave_provider.dart';

class SubmitLeaveScreen extends ConsumerStatefulWidget {
  const SubmitLeaveScreen({super.key});

  @override
  ConsumerState<SubmitLeaveScreen> createState() => _SubmitLeaveScreenState();
}

class _SubmitLeaveScreenState extends ConsumerState<SubmitLeaveScreen> {
  final TextEditingController contactController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String? selectedTaskDelegation;
  String countryCode = 'INA';

  static const primaryColor = Color(0xFF8C7CFF);
  static const lightPurpleColor = Color(0xFFF3F0FF);
  static const backgroundColor = Color(0xFFF7F8FC);
  static const borderColor = Color(0xFFE0E0E0);

  @override
  void dispose() {
    contactController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _showCategoryBottomSheet(List<LeaveType> leaveTypes) async {
    final tempSelected = ValueNotifier<LeaveType?>(
      ref.read(leaveFormProvider).selectedType ??
          (leaveTypes.isNotEmpty ? leaveTypes.first : null),
    );

    try {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) {
          return ValueListenableBuilder<LeaveType?>(
            valueListenable: tempSelected,
            builder: (context, selected, _) {
              return Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Leave Category',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Select Leave category',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.5,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: leaveTypes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final type = leaveTypes[index];
                          final isSelected = selected?.id == type.id;

                          return InkWell(
                            onTap: () => tempSelected.value = type,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? lightPurpleColor
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? primaryColor
                                      : borderColor,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    type.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? primaryColor
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected
                                            ? primaryColor
                                            : Colors.grey.shade400,
                                        width: 2,
                                      ),
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              side: const BorderSide(color: primaryColor),
                            ),
                            child: const Text(
                              'Close Message',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              ref
                                  .read(leaveFormProvider.notifier)
                                  .selectType(selected);
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Submit ',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              );
            },
          );
        },
      );
    } finally {
      tempSelected.dispose();
    }
  }

  Future<void> _selectDuration() async {
    final duration = ValueNotifier(
      _LeaveDurationState(
        focusedMonth:
            ref.read(leaveFormProvider).selectedDuration?.start ??
            DateTime.now(),
        start: ref.read(leaveFormProvider).selectedDuration?.start,
        end: ref.read(leaveFormProvider).selectedDuration?.end,
      ),
    );

    try {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) {
          return ValueListenableBuilder<_LeaveDurationState>(
            valueListenable: duration,
            builder: (context, selection, _) {
              final daysInMonth = DateUtils.getDaysInMonth(
                selection.focusedMonth.year,
                selection.focusedMonth.month,
              );
              final firstDayOffset =
                  DateTime(
                    selection.focusedMonth.year,
                    selection.focusedMonth.month,
                    1,
                  ).weekday %
                  7;

              final monthNames = [
                'January',
                'February',
                'March',
                'April',
                'May',
                'June',
                'July',
                'August',
                'September',
                'October',
                'November',
                'December',
              ];

              void onDateTap(DateTime date) {
                if (selection.start == null || selection.end != null) {
                  duration.value = _LeaveDurationState(
                    focusedMonth: selection.focusedMonth,
                    start: date,
                  );
                } else if (date.isBefore(selection.start!)) {
                  duration.value = _LeaveDurationState(
                    focusedMonth: selection.focusedMonth,
                    start: date,
                  );
                } else {
                  duration.value = _LeaveDurationState(
                    focusedMonth: selection.focusedMonth,
                    start: selection.start,
                    end: date,
                  );
                }
              }

              return Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Leave Duration',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Select Leave Duration',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    // Month Navigation Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            size: 18,
                            color: primaryColor,
                          ),
                          onPressed: () {
                            duration.value = _LeaveDurationState(
                              focusedMonth: DateTime(
                                selection.focusedMonth.year,
                                selection.focusedMonth.month - 1,
                              ),
                              start: selection.start,
                              end: selection.end,
                            );
                          },
                        ),
                        Text(
                          '${monthNames[selection.focusedMonth.month - 1]} ${selection.focusedMonth.year}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                            color: primaryColor,
                          ),
                          onPressed: () {
                            duration.value = _LeaveDurationState(
                              focusedMonth: DateTime(
                                selection.focusedMonth.year,
                                selection.focusedMonth.month + 1,
                              ),
                              start: selection.start,
                              end: selection.end,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Days of week header
                    Row(
                      children:
                          ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                              .map(
                                (day) => Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    // padding:  EdgeInsets.vertical(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF2F2F5),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      day,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 8),

                    // Days Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 35,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 0,
                          ),
                      itemBuilder: (context, index) {
                        final dayNumber = index - firstDayOffset + 1;
                        if (dayNumber < 1 || dayNumber > daysInMonth) {
                          return const SizedBox.shrink();
                        }

                        final currentDate = DateTime(
                          selection.focusedMonth.year,
                          selection.focusedMonth.month,
                          dayNumber,
                        );

                        final isStart =
                            selection.start != null &&
                            DateUtils.isSameDay(currentDate, selection.start);
                        final isEnd =
                            selection.end != null &&
                            DateUtils.isSameDay(currentDate, selection.end);
                        final isInRange =
                            selection.start != null &&
                            selection.end != null &&
                            currentDate.isAfter(selection.start!) &&
                            currentDate.isBefore(selection.end!);

                        Color? bg = Colors.transparent;
                        BorderRadius shape = BorderRadius.zero;

                        if (isStart && isEnd) {
                          shape = BorderRadius.circular(20);
                          bg = primaryColor;
                        } else if (isStart) {
                          shape = const BorderRadius.horizontal(
                            left: Radius.circular(20),
                          );
                          bg = primaryColor;
                        } else if (isEnd) {
                          shape = const BorderRadius.horizontal(
                            right: Radius.circular(20),
                          );
                          bg = primaryColor;
                        } else if (isInRange) {
                          bg = lightPurpleColor;
                        }

                        return InkWell(
                          onTap: () => onDateTap(currentDate),
                          child: Container(
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: shape,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$dayNumber',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isStart || isEnd
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isStart || isEnd
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // Actions
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          final current = duration.value;
                          if (current.start != null) {
                            ref
                                .read(leaveFormProvider.notifier)
                                .selectDuration(current.start!, current.end);
                          }
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Submit Date',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          side: const BorderSide(color: primaryColor),
                        ),
                        child: const Text(
                          'Close Message',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } finally {
      duration.dispose();
    }
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leaveProvider);
    final formState = ref.watch(leaveFormProvider);
    final selectedType = formState.selectedType;
    final selectedDuration = formState.selectedDuration;
    final errorMessage = formState.errorMessage;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFECEBFF),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: primaryColor,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Submit Leave',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fill Leave Information',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Information about leave details',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),

                      // 1. Leave Category Field
                      const Text(
                        'Leave Category',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _showCategoryBottomSheet(state.leaveTypes),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.folder_special_outlined,
                                color: primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  selectedType?.name ?? 'Select Category',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: selectedType == null
                                        ? Colors.grey.shade600
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 2. Leave Duration Field
                      const Text(
                        'Leave Duration',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _selectDuration,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_outlined,
                                color: primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  selectedDuration == null
                                      ? 'Select Duration'
                                      : "${_formatDate(selectedDuration.start)} - ${_formatDate(selectedDuration.end)}",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: selectedDuration == null
                                        ? Colors.grey.shade600
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 5. Leave Description
                      const Text(
                        'Leave Description',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Enter Leave Description',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 14,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: primaryColor),
                          ),
                        ),
                      ),

                      if (errorMessage != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          errorMessage,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Submit Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                color: Theme.of(context).colorScheme.onPrimary,
                width: double.infinity,
                height: 52,
                child: Consumer(
                  builder: (context, ref, child) {
                    final formState = ref.watch(leaveFormProvider);

                    return ElevatedButton(
                      onPressed: () async {
                        if (formState.selectedType == null ||
                            formState.selectedDuration == null) {
                          ref
                              .read(leaveFormProvider.notifier)
                              .setError(
                                'Please select a leave category and duration',
                              );
                          return;
                        }

                        ref.read(leaveFormProvider.notifier).clearError();

                        final error = await ref
                            .read(leaveProvider.notifier)
                            .submitRequest(
                              leaveTypeId: formState.selectedType!.id,
                              startDate: formState.selectedDuration!.start,
                              endDate: formState.selectedDuration!.end,
                              reason: descriptionController.text.trim(),
                            );

                        if (error != null) {
                          ref.read(leaveFormProvider.notifier).setError(error);
                          return;
                        }

                        if (context.mounted) Navigator.pop(context, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Submit Now',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveDurationState {
  const _LeaveDurationState({required this.focusedMonth, this.start, this.end});

  final DateTime focusedMonth;
  final DateTime? start;
  final DateTime? end;
}
