import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_bloc.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_event.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    this.initialName,
    this.initialWeight,
    this.initialHeight,
    this.initialPhotoUrl,
    this.initialTargetWeight,
  });
  final String? initialName;
  final double? initialWeight;
  final double? initialHeight;
  final String? initialPhotoUrl;
  final double? initialTargetWeight;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  late TextEditingController _targetWeightController;
  XFile? _pickedImage;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _weightController = TextEditingController();
    _heightController = TextEditingController();
    _targetWeightController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final locale = context.l10n.localeName;
    String format(double? value) =>
        value == null ? '' : formatDecimal(value, locale);
    _weightController.text = format(widget.initialWeight);
    _heightController.text = format(widget.initialHeight);
    _targetWeightController.text = format(widget.initialTargetWeight);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _pickedImage = picked;
      });
    }
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<ProfileBloc>().add(
        UpdateProfile(
          name: _nameController.text.trim(),
          height: parseDecimal(_heightController.text)!,
          targetWeight: parseDecimal(_targetWeightController.text)!,
          weight: parseDecimal(_weightController.text)!,
          photoUrl: _pickedImage?.path ?? widget.initialPhotoUrl,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? requiredValidator(String? value) =>
        value == null || value.trim().isEmpty ? l10n.requiredField : null;
    String? decimalValidator(String? value) {
      if (value == null || value.trim().isEmpty) return l10n.requiredField;
      final number = parseDecimal(value);
      return number == null || number <= 0 ? l10n.enterValidNumber : null;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 48,
                    backgroundImage: _pickedImage != null
                        ? FileImage(File(_pickedImage!.path))
                        : (widget.initialPhotoUrl != null
                                  ? NetworkImage(widget.initialPhotoUrl!)
                                  : null)
                              as ImageProvider?,
                    child:
                        _pickedImage == null && widget.initialPhotoUrl == null
                        ? const Icon(AppIcons.profile, size: 48)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.name),
                validator: requiredValidator,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _weightController,
                decoration: InputDecoration(labelText: l10n.weightKgLabel),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: decimalValidator,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _targetWeightController,
                decoration: InputDecoration(
                  labelText: l10n.targetWeightKgLabel,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: decimalValidator,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _heightController,
                decoration: InputDecoration(labelText: l10n.heightCmLabel),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: decimalValidator,
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _saveProfile, child: Text(l10n.save)),
            ],
          ),
        ),
      ),
    );
  }
}
