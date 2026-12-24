import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

class EditWorkoutPage extends StatefulWidget {
  const EditWorkoutPage({required this.workout, super.key});
  final SetModel workout;

  @override
  State<EditWorkoutPage> createState() => _EditWorkoutPageState();
}

class _EditWorkoutPageState extends State<EditWorkoutPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  late TextEditingController _notesController;
  late SetType _selectedSetType;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _repsController = TextEditingController(
      text: widget.workout.reps.toString(),
    );
    _notesController = TextEditingController(text: widget.workout.note ?? '');
    _selectedSetType = widget.workout.setType;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_weightController.text.isEmpty) {
      _weightController.text = formatDecimal(
        widget.workout.weightKg,
        context.l10n.localeName,
      );
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    context.read<WorkoutBloc>().add(
      SetUpdated(
        widget.workout.copyWith(
          weightKg: parseDecimal(_weightController.text),
          reps: int.parse(_repsController.text.trim()),
          setType: _selectedSetType,
          // An empty string clears the note.
          note: _notesController.text.trim(),
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.edit)),
      body: SingleChildScrollView(
        padding: context.paddingMedium,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.workout.exercise.nameIn(context.l10n.localeName),
                style: context.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.mediumValue),
              TextFormField(
                controller: _weightController,
                decoration: InputDecoration(
                  labelText: context.l10n.weight,
                  hintText: context.l10n.weightHint,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.requiredField;
                  }
                  final weight = parseDecimal(value);
                  if (weight == null || weight <= 0) {
                    return context.l10n.enterValidNumber;
                  }
                  return null;
                },
              ),
              SizedBox(height: context.mediumValue),
              TextFormField(
                controller: _repsController,
                decoration: InputDecoration(
                  labelText: context.l10n.reps,
                  hintText: context.l10n.repsHint,
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.requiredField;
                  }
                  final reps = int.tryParse(value.trim());
                  if (reps == null || reps <= 0) {
                    return context.l10n.enterValidInteger;
                  }
                  return null;
                },
              ),
              SizedBox(height: context.mediumValue),
              DropdownButtonFormField<SetType>(
                initialValue: _selectedSetType,
                decoration: InputDecoration(labelText: context.l10n.setType),
                items: SetType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.label(context.l10n)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedSetType = value;
                    });
                  }
                },
              ),
              SizedBox(height: context.mediumValue),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: context.l10n.notes,
                  hintText: context.l10n.notesHint,
                ),
                maxLines: 3,
              ),
              SizedBox(height: context.highValue),
              FilledButton(
                onPressed: _submitForm,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(context.l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
