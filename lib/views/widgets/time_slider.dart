import 'package:material_ui/material_ui.dart';

class TimeSlider extends StatelessWidget {
  const TimeSlider({super.key, required this.animationTime, this.onChanged});

  final int animationTime;
  final void Function(double)? onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        "Time: ${animationTime}s",
        style: Theme.of(context).textTheme.titleSmall,
      ),
      subtitle: Slider(
        padding: EdgeInsets.fromLTRB(4, 8, 4, 8),
        value: animationTime.toDouble(),
        min: 1.0,
        max: 10.0,
        inactiveColor: Theme.of(context).colorScheme.surfaceDim,
        onChanged: onChanged,
        divisions: 9,
      ),
    );
  }
}
