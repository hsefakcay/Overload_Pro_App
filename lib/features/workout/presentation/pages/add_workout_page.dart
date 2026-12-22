import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_image.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_state.dart';
import 'package:overload_pro_app/features/workout/presentation/widgets/custom_dropdown.dart';
import 'package:overload_pro_app/features/workout/presentation/widgets/custom_text_field.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';
import 'package:uuid/uuid.dart';

/// Logs a set of [exercise].
///
/// Shows the exercise's last set and record, and starts from the last set's
/// weight and reps so a repeat set is one change and a tap on save.
class AddWorkoutPage extends StatefulWidget {
  const AddWorkoutPage({required this.exercise, super.key});

  final ExerciseModel exercise;

  @override
  State<AddWorkoutPage> createState() => _AddWorkoutPageState();
}

class _AddWorkoutPageState extends State<AddWorkoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();
  final _notesController = TextEditingController();

  SetType _selectedSetType = SetType.rir1_2;
  ExerciseHistory? _history;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final state = context.read<WorkoutBloc>().state;
    if (state is! WorkoutLoaded) return;
    final key = exerciseKey(widget.exercise);
    final sets = state.workoutSets.where((s) => exerciseKey(s.exercise) == key);
    if (sets.isEmpty) return;

    final history = groupSetsByExercise(sets).single;
    _history = history;
    _weightController.text =
        formatDecimal(history.lastSet.weight, context.l10n.localeName);
    _repsController.text = '${history.lastSet.reps}';
    _selectedSetType = history.lastSet.setType;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final notes = _notesController.text.trim();
    context.read<WorkoutBloc>().add(
          AddWorkout(
            SetModel(
              id: const Uuid().v4(),
              weight: parseDecimal(_weightController.text)!,
              reps: int.parse(_repsController.text.trim()),
              setType: _selectedSetType,
              exercise: widget.exercise,
              notes: notes.isEmpty ? null : notes,
              completedAt: DateTime.now(),
            ),
          ),
        );
    // Back to the tab the user started from, past the exercise picker.
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ExerciseSummary(
                exercise: widget.exercise,
                history: _history,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _weightController,
                labelText: '${l10n.weight} (${l10n.kg})',
                hintText: l10n.weightHint,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  final weight = parseDecimal(value);
                  return weight == null || weight <= 0
                      ? l10n.enterValidNumber
                      : null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _repsController,
                labelText: l10n.reps,
                hintText: l10n.repsHint,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  final reps = int.tryParse(value.trim());
                  return reps == null || reps <= 0
                      ? l10n.enterValidInteger
                      : null;
                },
              ),
              const SizedBox(height: 16),
              CustomDropdown<SetType>(
                value: _selectedSetType,
                labelText: l10n.setType,
                hintText: l10n.selectSetType,
                items: [
                  for (final type in SetType.values)
                    DropdownMenuItem(
                      value: type,
                      child: Text(type.label(l10n)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _selectedSetType = value);
                },
                menuMaxHeight: context.height * 0.3,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _notesController,
                labelText: l10n.notes,
                hintText: l10n.notesHint,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Image, muscle group, last set and record of the exercise being logged.
class _ExerciseSummary extends StatelessWidget {
  const _ExerciseSummary({required this.exercise, required this.history});

  final ExerciseModel exercise;
  final ExerciseHistory? history;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final history = this.history;
    final muscle = MuscleGroup.fromKey(exercise.muscleGroup)?.label(l10n);
    final muted = context.bodySmall.copyWith(color: colors.onSurfaceVariant);
    final strong = context.bodyLarge.copyWith(fontWeight: FontWeight.w700);
    String kg(double value) =>
        '${formatDecimal(value, l10n.localeName)} ${l10n.kg}';

    return Row(
      children: [
        ExerciseImage.forExercise(
          exercise,
          width: 88,
          height: 88,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (muscle != null) Text(muscle, style: muted),
              if (history != null) ...[
                const SizedBox(height: 6),
                Text(l10n.lastSet, style: muted),
                Text(
                  '${kg(history.lastSet.weight)} × ${history.lastSet.reps}',
                  style: strong,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(AppIcons.record, size: 14, color: colors.primary),
                    const SizedBox(width: 4),
                    Text(
                      '${l10n.personalBest}: ${kg(history.bestWeight)}',
                      style: muted,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
