import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/coach_viewmodel.dart';
import '../../services/fitness_context.dart';

class CoachView extends StatefulWidget {
  const CoachView({super.key});
  @override
  State<CoachView> createState() => _CoachViewState();
}

class _CoachViewState extends State<CoachView> {
  final input = TextEditingController();
  bool shareFitness = false;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> settings(CoachViewModel vm) async {
    final key = TextEditingController();
    final model = TextEditingController(text: vm.model);
    final result = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AI settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Personal use only. API billing is separate. Never distribute a client with an embedded key.',
            ),
            TextField(
              controller: key,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'OpenAI API key (blank keeps saved key)',
              ),
            ),
            TextField(
              controller: model,
              decoration: const InputDecoration(labelText: 'Model ID'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, [key.text.trim(), model.text.trim()]),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    key.dispose();
    model.dispose();
    if (result != null && result[1].isNotEmpty && mounted)
      await vm.configure(result[0], result[1]);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CoachViewModel>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'AI Coach',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'AI settings',
                  onPressed: vm.ready && !vm.busy ? () => settings(vm) : null,
                  icon: const Icon(Icons.settings),
                ),
                PopupMenuButton<String>(
                  enabled: !vm.busy && vm.ready,
                  onSelected: (v) async {
                    if (v == 'key') {
                      await vm.forgetKey();
                      return;
                    }
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Clear conversation?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                    );
                    if (yes == true && mounted) vm.clear();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'clear',
                      child: Text('Clear conversation'),
                    ),
                    PopupMenuItem(value: 'key', child: Text('Forget API key')),
                  ],
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Share fitness data with AI'),
              subtitle: const Text(
                'Sends current metrics, targets and recent logs to OpenAI. Chat messages are sent whenever you ask.',
              ),
              value: shareFitness,
              onChanged: vm.busy
                  ? null
                  : (v) => setState(() => shareFitness = v),
            ),
            if (!vm.configured)
              TextButton(
                onPressed: vm.ready ? () => settings(vm) : null,
                child: const Text('Configure OpenAI API key'),
              ),
            Expanded(
              child: vm.messages.isEmpty
                  ? const Center(
                      child: Text('Ask about training, nutrition or recovery.'),
                    )
                  : ListView.builder(
                      reverse: true,
                      itemCount: vm.messages.length,
                      itemBuilder: (_, i) {
                        final message = vm.messages[vm.messages.length - 1 - i];
                        final user = message['role'] == 'user';
                        return Align(
                          alignment: user
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Card(
                            color: user ? const Color(0xFF30442A) : null,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: SelectableText(message['content'] ?? ''),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (vm.busy) const LinearProgressIndicator(),
            if (vm.error != null)
              Text(
                vm.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Ask your AI coach...',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Send',
                  onPressed: vm.configured && !vm.busy
                      ? () {
                          final text = input.text.trim();
                          if (text.isEmpty) return;
                          final data = shareFitness
                              ? buildFitnessContext(context)
                              : <String, dynamic>{};
                          input.clear();
                          vm.send(text, data);
                        }
                      : null,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
