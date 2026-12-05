import 'package:flutter/material.dart';
import '../../models/user_profile.dart';

class ProfileForm extends StatefulWidget {
  final UserProfile profile;

  const ProfileForm({
    super.key,
    required this.profile,
  });

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.profile.name;
    _caloriesController.text =
        widget.profile.calorieTarget.toString();
    _proteinController.text =
        widget.profile.proteinTarget.toString();
    _carbsController.text =
        widget.profile.carbTarget.toString();
    _fatController.text =
        widget.profile.fatTarget.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final updatedProfile = widget.profile.copyWith(
      name: _nameController.text.trim(),
      calorieTarget: int.parse(_caloriesController.text.trim()),
      proteinTarget: double.parse(_proteinController.text.trim()),
      carbTarget: double.parse(_carbsController.text.trim()),
      fatTarget: double.parse(_fatController.text.trim()),
    );

    Navigator.pop(context, updatedProfile);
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
            const Text(
              'Edit Profile',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your name';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Nutrition Targets',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            _numberField(
              controller: _caloriesController,
              label: 'Daily Calories (kcal)',
              wholeNumber: true,
            ),

            const SizedBox(height: 16),

            _numberField(
              controller: _proteinController,
              label: 'Protein (g)',
            ),

            const SizedBox(height: 16),

            _numberField(
              controller: _carbsController,
              label: 'Carbohydrates (g)',
            ),

            const SizedBox(height: 16),

            _numberField(
              controller: _fatController,
              label: 'Fat (g)',
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveProfile,
                child: const Text('Save Changes'),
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

        if (number == null || !number.isFinite || number <= 0) {
          return 'Enter a positive value';
        }

        return null;
      },
    );
  }
}