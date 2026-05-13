import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'custom_button.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  int _selectedType = 0;
  final List<String> _languages = ['Vietnamese', 'English', 'Japanese', 'Korean', 'French'];
  final List<String> _selectedLanguages = ['English'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTheme.borderLightColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _IconBox(
                  icon: Icons.close_rounded,
                  onTap: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Filters',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimaryColor),
                    ),
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
            const SizedBox(height: 28),
            _SectionTitle('Experience type'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _TypeOption(label: 'Local guide', selected: _selectedType == 0, onTap: () => setState(() => _selectedType = 0))),
                const SizedBox(width: 12),
                Expanded(child: _TypeOption(label: 'Ready tour', selected: _selectedType == 1, onTap: () => setState(() => _selectedType = 1))),
              ],
            ),
            const SizedBox(height: 24),
            _SectionTitle('Date & time'),
            const SizedBox(height: 12),
            const _CleanField(hint: 'Choose date', icon: Icons.calendar_month_rounded),
            const SizedBox(height: 12),
            const _CleanField(hint: 'Choose time', icon: Icons.schedule_rounded),
            const SizedBox(height: 24),
            _SectionTitle('Guide language'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: _languages.map((lang) {
                final isSelected = _selectedLanguages.contains(lang);
                return ChoiceChip(
                  label: Text(lang),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      isSelected ? _selectedLanguages.remove(lang) : _selectedLanguages.add(lang);
                    });
                  },
                  selectedColor: AppTheme.primaryColor,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: isSelected ? AppTheme.primaryColor : AppTheme.borderLightColor),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textPrimaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            _SectionTitle('Budget'),
            const SizedBox(height: 12),
            const _CleanField(hint: 'Max price / hour', icon: Icons.payments_outlined, keyboardType: TextInputType.number),
            const SizedBox(height: 32),
            CustomButton(
              text: 'APPLY FILTERS',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.textPrimaryColor),
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.textPrimaryColor : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? AppTheme.textPrimaryColor : AppTheme.borderLightColor),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppTheme.textPrimaryColor,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _CleanField extends StatelessWidget {
  const _CleanField({required this.hint, required this.icon, this.keyboardType});
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.textSecondaryColor, size: 20),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderLightColor),
        ),
        child: Icon(icon, color: AppTheme.textPrimaryColor),
      ),
    );
  }
}
