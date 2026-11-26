import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Numeric [TextFormField] with a coloured icon and unit suffix.
class MetricInputField extends StatelessWidget {
  const MetricInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.suffix,
    required this.color,
    required this.validator,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String suffix;
  final Color color;
  final String? Function(String?) validator;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: textInputAction,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: color),
        suffixText: suffix,
      ),
    );
  }
}
