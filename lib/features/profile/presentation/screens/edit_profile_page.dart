import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_bloc.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_event.dart';
import 'package:overload_pro_app/features/profile/domain/profile_repository.dart';
import 'package:overload_pro_app/product/di/locator.dart';
import 'package:overload_pro_app/product/services/app_files.dart';

/// Form for the profile: name, current and target weight, height, photo.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({required this.data, super.key});

  final ProfileData data;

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
    _nameController = TextEditingController(
      text: widget.data.profile.name ?? '',
    );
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
    final profile = widget.data.profile;
    _weightController.text = format(widget.data.currentWeightKg);
    _heightController.text = format(profile.heightCm);
    _targetWeightController.text = format(profile.targetWeightKg);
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
    // A small JPEG is plenty for an avatar and keeps backups light.
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        _pickedImage = picked;
      });
    }
  }

  /// The picked photo, else the saved one.
  ImageProvider? _photo() {
    final picked = _pickedImage;
    if (picked != null) return FileImage(File(picked.path));
    final saved = widget.data.profile.photoPath;
    if (saved == null) return null;
    final file = locator<AppFiles>().resolve(saved);
    return file.existsSync() ? FileImage(file) : null;
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<ProfileBloc>().add(
        ProfileSaved(
          name: _nameController.text.trim(),
          heightCm: parseDecimal(_heightController.text)!,
          targetWeightKg: parseDecimal(_targetWeightController.text)!,
          currentWeightKg: parseDecimal(_weightController.text)!,
          newPhoto: _pickedImage == null ? null : File(_pickedImage!.path),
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
                    foregroundImage: _photo(),
                    child: const Icon(AppIcons.profile, size: 48),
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
              FilledButton(
                onPressed: _saveProfile,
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
