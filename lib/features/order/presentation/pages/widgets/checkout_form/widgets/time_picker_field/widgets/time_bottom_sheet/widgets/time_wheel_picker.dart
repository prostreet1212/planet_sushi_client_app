import 'package:flutter/material.dart';

/// Колесо выбора времени с фиксированным шагом (по умолчанию 15 минут).
/// Например: 16:00, 16:15, 16:30, ...
class TimeWheelPicker extends StatefulWidget {
  const TimeWheelPicker({
    super.key,
    required this.onInitialized,
    required this.onChanged,
    this.initialTime,
    this.startTime,// = const TimeOfDay(hour: 10, minute: 0),
    this.endTime = const TimeOfDay(hour: 20, minute: 0),
    this.stepMinutes = 15,
    this.leadMinutes = 30,
    this.itemExtent = 44,
    this.visibleItemCount = 5,
  })  : assert(stepMinutes > 0, 'stepMinutes must be positive'),
        assert(visibleItemCount > 0 && visibleItemCount% 2 == 1,
        'visibleItemCount must be odd');

  /// Начальное время (не обязательно кратное шагу — будет округлено).
  final TimeOfDay? initialTime;

  /// Границы доступного диапазона.
  final TimeOfDay? startTime;
  final TimeOfDay endTime;

  /// На сколько минут вперёд от «сейчас» начинать (при startTime == null).
  final int leadMinutes;

  /// Шаг в минутах.
  final int stepMinutes;

  final ValueChanged<TimeOfDay>? onInitialized;
  final ValueChanged<TimeOfDay> onChanged;

  final double itemExtent;
  final int visibleItemCount;

  @override
  State<TimeWheelPicker> createState() => _TimeWheelPickerState();
}

class _TimeWheelPickerState extends State<TimeWheelPicker> {
  static const _accent = Color(0xff07aa55);

  late final List<TimeOfDay> _times;
  late final FixedExtentScrollController _controller;
  late int _selectedIndex;

  //int get _startMinutes => widget.startTime.hour * 60 + widget.startTime.minute;
  late final int _startMinutes;
  int get _endMinutes => widget.endTime.hour * 60 + widget.endTime.minute;

  @override
  void initState() {
    super.initState();
    _startMinutes = _resolveStartMinutes();
    _times = _buildTimes();
    _selectedIndex = _initialIndex();
    _controller = FixedExtentScrollController(initialItem: _selectedIndex);
    // Post-frame: во время build нельзя emit'ить состояние кубита
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onInitialized?.call(_times[_selectedIndex]);
    });
  }

  int _resolveStartMinutes() {
    final explicit = widget.startTime;
    if (explicit != null) {
      return explicit.hour * 60 + explicit.minute;
    }
    final now = DateTime.now();
    final target = now.hour * 60 + now.minute + widget.leadMinutes;
    final step = widget.stepMinutes;
    // округление вверх до шага: 10:37 -> 10:45
    final rounded = ((target + step - 1) ~/ step) * step;
    return rounded.clamp(0, 24 * 60 - step);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<TimeOfDay> _buildTimes() {
    final start = _startMinutes;
    final end = _endMinutes < start ? start : _endMinutes;
    final step = widget.stepMinutes;
    return [
      for (var m = start; m <= end; m += step)
        TimeOfDay(hour: m ~/ 60, minute: m % 60),
    ];
  }

  int _initialIndex() {
    final initial = widget.initialTime;
    if (initial == null) return 0;
    final minutes = initial.hour * 60 + initial.minute;
    final index =
    ((minutes - _startMinutes) / widget.stepMinutes).round();
    return index.clamp(0, _times.length - 1);
  }

  String _format(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.black12, // Цвет рамки
          width: 2.0, // Толщина рамки
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      //height: widget.itemExtent * widget.visibleItemCount,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Подсветка выбранной строки
          IgnorePointer(
            child: Container(
              height: widget.itemExtent,
              margin: const EdgeInsets.symmetric(horizontal: 48),
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),

              ),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: widget.itemExtent,
            physics: const FixedExtentScrollPhysics(),
            perspective: 0.003,
            diameterRatio: 1.6,
            overAndUnderCenterOpacity: 0.6,
            onSelectedItemChanged: (index) {
              setState(() => _selectedIndex = index);
              widget.onChanged(_times[index]);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: _times.length,
              builder: (context, index) {
                final selected = index == _selectedIndex;
                return Center(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 150),
                    style: TextStyle(
                      fontSize: selected ? 22 : 18,
                      fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected ? _accent : Colors.black54,
                    ),
                    child: Text(_format(_times[index]),style: TextStyle(fontFamily: 'Digital'),),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}