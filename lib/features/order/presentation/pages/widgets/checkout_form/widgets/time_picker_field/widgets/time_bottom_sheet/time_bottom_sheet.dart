

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../cubits/chekout_cubit/chekout_cubit.dart';
import 'widgets/time_wheel_picker.dart';

class TimeBottomSheet extends StatelessWidget {
  const TimeBottomSheet({super.key, required this.field});
  final FormFieldState<DateTime> field;

  @override
  Widget build(BuildContext context) {
    final CheckoutCubit cubit = context.read<CheckoutCubit>();
    final today = DateUtils.dateOnly(DateTime.now());
    var selectedDay = cubit.state.scheduledTime == null
        ? today
        : DateUtils.dateOnly(cubit.state.scheduledTime!);
    final current = cubit.state.scheduledTime;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SizedBox(width: 48),
            Text(
              'Укажите дату и время',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),

            IconButton(
              icon: const Icon(
                Icons.done,
                color: Color(0xff07aa55),
              ),
              splashRadius: 20,
              // icon: Text('ОК',style: TextStyle(color: const Color(0xff07aa55),fontSize: 16,fontWeight: FontWeight.w800)),
              onPressed: () {
                context.router.pop('programmaly');
              },

            ),
          ],
        ),
        SizedBox(height: 24),
        StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                //  mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 82, //92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      itemCount: 7,
                      separatorBuilder: (_, _) =>
                      const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final day = today.add(
                          Duration(days: index),
                        );
                        return _DayCard(
                          date: day,
                          selected: DateUtils.isSameDay(
                            day,
                            selectedDay,
                          ),
                          onTap: () {
                            setSheetState(
                                  () => selectedDay = day,
                            );
                            final previous =
                                cubit.state.scheduledTime;
                            final time = previous != null
                                ? TimeOfDay.fromDateTime(
                              previous,
                            )
                                : TimeOfDay.now();
                            final dt = DateTime(
                              day.year,
                              day.month,
                              day.day,
                              time.hour,
                              time.minute,
                            );
                            cubit.setScheduledTime(dt);
                            field.didChange(dt);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        TimeWheelPicker(
          initialTime: current != null
              ? TimeOfDay.fromDateTime(current)
              : null,
          //startTime: const TimeOfDay(hour: 10, minute: 0),
          endTime: const TimeOfDay(hour: 22, minute: 0),
          stepMinutes: 15,
          onInitialized: (TimeOfDay time) {
            final base = cubit.state.scheduledTime ?? DateTime.now();
            final dt = DateTime(base.year, base.month, base.day, time.hour, time.minute);
            cubit.setScheduledTime(dt);
            field.didChange(dt);
          },
          onChanged: (time) {
            final base =
                cubit.state.scheduledTime ?? DateTime.now();
            final dt = DateTime(
              base.year,
              base.month,
              base.day,
              time.hour,
              time.minute,
            );
            cubit.setScheduledTime(dt);
            field.didChange(dt);
          },
        ),
        const SizedBox(
          height: 36,
        ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  static const _months = [
    'янв.',
    'фев.',
    'мар.',
    'апр.',
    'май.',
    'июн.',
    'июл.',
    'авг.',
    'сен.',
    'окт.',
    ' ноя.',
    'дек.',
  ];
  static const _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : Colors.black;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 56, //64,
        //padding: const EdgeInsets.symmetric(vertical:2 /*10*/),
        decoration: BoxDecoration(
          color: selected ? const Color(0xff07aa55) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xff07aa55) /*scheme.primary */
                : Colors.black,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _months[date.month - 1],
              style: TextStyle(fontSize: 14, color: foreground),
            ),
            const SizedBox(height: 2),
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                height: 1.1,
                color: foreground,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _weekdays[date.weekday - 1],
              style: TextStyle(fontSize: 14, color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
