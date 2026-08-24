import 'package:material_ui/material_ui.dart';

/// A [DropdownButton] with a custom theme.
/// Currently, there is no easy way to apply color and border radius to all [DropdownButton].
class CustomDropdownButton<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T>? onChanged;
  final bool expanded;

  const CustomDropdownButton({
    super.key,
    required this.value,
    required this.items,
    this.onChanged,
    this.expanded = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).buttonTheme.colorScheme!.onSecondary,
      shape: RoundedRectangleBorder(borderRadius: .circular(10)),
      child: DropdownButton<T>(
        value: value,
        isExpanded: expanded,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        underline: Container(),
        borderRadius: .circular(10),
        dropdownColor: Theme.of(context).buttonTheme.colorScheme!.onSecondary,
        items: items,
        onChanged: onChanged == null
            ? null
            : (value) {
                if (value != null) {
                  onChanged!(value);
                }
              },
      ),
    );
  }
}
