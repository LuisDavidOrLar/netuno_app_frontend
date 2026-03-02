import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import '../../../../shared/theme/theme_controller.dart';
import '../widgets/custom_header.dart';

class SettingsView extends StatefulWidget {
  final VoidCallback? onBack;
  const SettingsView({super.key, this.onBack});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {

  @override
  Widget build(BuildContext context) {
    
    return AnimatedBuilder(
      animation: ThemeController(),
      builder: (context, _) {
        return Column(
          children: [
            CustomHeader(title: 'Configuración', onBack: widget.onBack),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: [
                   _buildSettingItem(
                    title: 'Elegir tema',
                    subtitle: ThemeController().currentSelection,
                    onTap: () => _showThemeDialog(context),
                  ),
                ],
              ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildSettingItem({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyles.inputText.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyles.inputText.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {

        String tempSelectedTheme = ThemeController().currentSelection;
        
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                  'Elegir tema', 
                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 20, fontWeight: FontWeight.normal)
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildRadioOption('Oscuro', tempSelectedTheme, (val) {
                    ThemeController().setThemeFromSelection(val);
                    Navigator.pop(context);
                  }),
                  _buildRadioOption('Claro', tempSelectedTheme, (val) {
                    ThemeController().setThemeFromSelection(val);
                    Navigator.pop(context);
                  }),
                  _buildRadioOption('Predeterminado del sistema', tempSelectedTheme, (val) {
                    ThemeController().setThemeFromSelection(val);
                    Navigator.pop(context);
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar', style: TextStyle(color: Color(0xFF8AB4F8))),
                ),
              ],
            );
          }
        );
      },
    );
  }


  Widget _buildRadioOption(String label, String groupValue, Function(String) onChanged) {
    return RadioListTile<String>(
      title: Text(label, style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
      value: label,
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
      activeColor: const Color(0xFF8AB4F8), 
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
