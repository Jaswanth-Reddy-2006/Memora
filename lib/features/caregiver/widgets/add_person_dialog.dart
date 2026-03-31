import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/person_profile.dart';
import '../../../core/services/person_service.dart';
import '../../../core/providers/session_provider.dart';

class AddPersonDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  final PersonProfile? existingPerson;

  const AddPersonDialog({super.key, required this.onSuccess, this.existingPerson});

  @override
  State<AddPersonDialog> createState() => _AddPersonDialogState();
}

class _AddPersonDialogState extends State<AddPersonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _relationship = 'friend';
  bool _isWarning = false;
  File? _image;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.existingPerson != null) {
      _nameCtrl.text = widget.existingPerson!.name;
      _notesCtrl.text = widget.existingPerson!.notes;
      _relationship = widget.existingPerson!.relationship;
      _isWarning = widget.existingPerson!.isWarning;
    }
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final session = context.read<SessionProvider>().session;
    if (session?.linkedPatientId == null) return;

    setState(() => _isLoading = true);

    String base64Image = '';
    if (_image != null) {
      final bytes = await _image!.readAsBytes();
      base64Image = base64Encoding(bytes);
    }

    final data = {
      'name': _nameCtrl.text,
      'relationship': _relationship,
      'notes': _notesCtrl.text,
      'isWarning': _isWarning,
      if (base64Image.isNotEmpty) 'photoData': base64Image,
      'patientId': session!.linkedPatientId!,
    };

    bool success;
    if (widget.existingPerson != null) {
       final res = await PersonService.updatePerson(widget.existingPerson!.id!, data);
       success = res != null;
    } else {
       final res = await PersonService.addPerson(data);
       success = res != null;
    }

    setState(() => _isLoading = false);

    if (success) {
      widget.onSuccess();
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save profile. Try again.')),
      );
    }
  }

  String base64Encoding(List<int> bytes) {
    return base64Encode(bytes);
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.existingPerson != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Profile' : 'Add Person', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  image: _image != null 
                    ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover)
                    : null,
                ),
                child: _image == null 
                  ? const Icon(Icons.camera_alt_rounded, color: AppColors.primary, size: 32)
                  : null,
              ),
            ),
            const SizedBox(height: 8),
            Text('Tap to capture face', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameCtrl,
              decoration: _inputDecoration('Full Name', Icons.person_outline_rounded),
              validator: (v) => (v == null || v.isEmpty) ? 'Name required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _relationship,
              decoration: _inputDecoration('Relationship', Icons.family_restroom_rounded),
              items: ['son', 'daughter', 'spouse', 'sibling', 'doctor', 'nurse', 'friend', 'neighbor', 'other']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e[0].toUpperCase() + e.substring(1))))
                  .toList(),
              onChanged: (v) => setState(() => _relationship = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: _inputDecoration('Notes (Optional)', Icons.notes_rounded),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text('Security Warning', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: Text('Flag if suspicious or unwelcome', style: GoogleFonts.poppins(fontSize: 12)),
              activeColor: AppColors.emergency,
              value: _isWarning,
              onChanged: (v) => setState(() => _isWarning = v),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), 
          child: Text('Cancel', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
        ),
        _isLoading
            ? const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator())
            : ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(isEdit ? 'Update' : 'Add Person'),
              ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      labelStyle: GoogleFonts.poppins(fontSize: 14),
    );
  }
}
