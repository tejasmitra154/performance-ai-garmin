import 'package:flutter/material.dart';
import '../../models/meal.dart';
import '../../theme/app_colors.dart';

class MealForm extends StatefulWidget {
  final DateTime selectedDate;
  final Meal? existingMeal;

  const MealForm({
    super.key,
    required this.selectedDate,
    this.existingMeal,
  });

  @override
  State<MealForm> createState() => _MealFormState();
}

class _MealFormState extends State<MealForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _notesController = TextEditingController();

  bool get isEditing => widget.existingMeal != null;

@override
void initState() {
  super.initState();

  final meal = widget.existingMeal;

  if (meal != null) {
    _nameController.text = meal.name;
    _caloriesController.text = meal.calories.toString();
    _proteinController.text = meal.protein.toString();
    _carbsController.text = meal.carbs.toString();
    _fatController.text = meal.fat.toString();
    _notesController.text = meal.notes ?? '';
  }
}

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveMeal() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final meal = Meal(
      id: widget.existingMeal?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      date: widget.existingMeal?.date ?? widget.selectedDate,
      calories: int.parse(_caloriesController.text.trim()),
      protein: double.parse(_proteinController.text.trim()),
      carbs: double.parse(_carbsController.text.trim()),
      fat: double.parse(_fatController.text.trim()),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    Navigator.pop(context, meal);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEditing ? 'Edit Meal' : 'Log Meal',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              MaterialLocalizations.of(context)
                  .formatFullDate(widget.selectedDate),
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Meal Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a meal name';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            _numberField(
              controller: _caloriesController,
              label: 'Calories (kcal)',
              wholeNumber: true,
            ),

            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _numberField(
                    controller: _proteinController,
                    label: 'Protein (g)',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _numberField(
                    controller: _carbsController,
                    label: 'Carbs (g)',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _numberField(
              controller: _fatController,
              label: 'Fat (g)',
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveMeal,
                child: Text(
                  isEditing ? 'Save Changes' : 'Save Meal',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    bool wholeNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(
        decimal: !wholeNumber,
      ),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final input = value?.trim() ?? '';

        final number = wholeNumber
            ? int.tryParse(input)
            : double.tryParse(input);

        if (number == null || !number.isFinite || number < 0) {
          return 'Invalid value';
        }

        return null;
      },
    );
  }
}