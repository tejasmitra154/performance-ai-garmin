import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class GarminConnectionForm extends StatefulWidget {
  const GarminConnectionForm({super.key});

  @override
  State<GarminConnectionForm> createState() =>
      _GarminConnectionFormState();
}

class _GarminConnectionFormState
    extends State<GarminConnectionForm> {
  final _apiKeyController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscureKey = true;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(
      context,
      _apiKeyController.text.trim(),
    );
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
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.watch,
              size: 48,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),

            const Text(
              'Connect Garmin',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Connect your Garmin account to access '
              'your personal fitness data.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 24),

            TextFormField(
              controller: _apiKeyController,
              obscureText: _obscureKey,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'Personal API Key',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _obscureKey
                      ? 'Show API key'
                      : 'Hide API key',
                  icon: Icon(
                    _obscureKey
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureKey = !_obscureKey;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your API key';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            const Text(
              'Your API key is only retained during '
              'the current app session.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Connect Garmin'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}