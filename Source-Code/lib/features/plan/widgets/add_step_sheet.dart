import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../models/checklist_item.dart';

class AddStepSheet extends StatefulWidget {
  const AddStepSheet({
    super.key,
    required this.phase,
    required this.nextOrder,
  });

  final PlanPhase phase;
  final int nextOrder;

  @override
  State<AddStepSheet> createState() => _AddStepSheetState();
}

class _AddStepSheetState extends State<AddStepSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _guidanceController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Family');

  @override
  void dispose() {
    _titleController.dispose();
    _guidanceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final item = ChecklistItem(
      id: 'chk-custom-${DateTime.now().microsecondsSinceEpoch}',
      phase: widget.phase,
      title: _titleController.text.trim(),
      guidance: _guidanceController.text.trim().isEmpty
          ? 'Custom step added for your group pickup plan.'
          : _guidanceController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'General'
          : _categoryController.text.trim(),
      isCustom: true,
      order: widget.nextOrder,
    );
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add ${widget.phase.label} Step',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Step title',
                  prefixIcon: Icon(Icons.task_alt_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category (e.g. Kit, Comms, Medical)',
                  prefixIcon: Icon(Icons.label_outline),
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              TextFormField(
                controller: _guidanceController,
                decoration: const InputDecoration(
                  labelText: 'Practical guidance notes',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.add),
                label: const Text('Add Step'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
