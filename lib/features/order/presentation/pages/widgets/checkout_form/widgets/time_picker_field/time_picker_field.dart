import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planet_sushi_client_app/features/order/presentation/pages/widgets/checkout_form/widgets/time_picker_field/widgets/time_bottom_sheet/time_bottom_sheet.dart';


import '../../../../../cubits/chekout_cubit/chekout_cubit.dart';
import 'widgets/time_bottom_sheet/widgets/time_wheel_picker.dart';

class TimePickerField extends StatelessWidget {
  const TimePickerField({super.key, required this.fieldKey});

  final GlobalKey<FormFieldState<DateTime>> fieldKey;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CheckoutCubit>().state;
    final label = state.scheduledTime == null
        ? 'Выбрать время'
        : DateFormat('dd.MM.yyyy HH:mm').format(state.scheduledTime!);

    return FormField<DateTime>(
      key: fieldKey,
      initialValue: state.scheduledTime,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null) return 'Выберите время';
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.access_time),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: !field.hasError
                      ? const Color(0xFF000000)
                      : const Color(0xFFB3261E), // Цвет рамки
                ),
              ),
              onPressed: () async {
                final CheckoutCubit cubit = context.read<CheckoutCubit>();
                final today = DateUtils.dateOnly(DateTime.now());
                var selectedDay = cubit.state.scheduledTime == null
                    ? today
                    : DateUtils.dateOnly(cubit.state.scheduledTime!);
                final current = cubit.state.scheduledTime;

                final result = await showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  //useSafeArea: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24.0),
                    ),
                  ),
                  builder: (sheetContext) {
                    return TimeBottomSheet(field: field);
                  },
                );
                /*if (result == null) {
                  print('Окно закрыто свайпом вниз, тапом по фону или кнопкой Назад');
                } else {
                  print('Окно закрыто программно с результатом: $result');
                }*/
              },
            ),
            (field.hasError)
                ? Padding(
                    padding: const EdgeInsets.only(top: 6, left: 12),
                    child: Text(
                      field.errorText!,
                      style: const TextStyle(
                        color: Color(0xFFB3261E) /*Colors.red[800]*/,
                        fontSize: 12,
                      ),
                    ),
                  )
                : const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}


