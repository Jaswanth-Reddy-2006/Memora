import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';

class MemoryHubScreen extends StatefulWidget {
  const MemoryHubScreen({super.key});

  @override
  State<MemoryHubScreen> createState() => _MemoryHubScreenState();
}

class _MemoryHubScreenState extends State<MemoryHubScreen> {
  final _descCtrl = TextEditingController();
  final _narrativeCtrl = TextEditingController();
  String _selectedImpact = 'soothing';
  bool _isFavorite = false;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Memory Hub', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add a Shared Memory',
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Upload a photo from the past to help your loved one feel connected.',
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            
            // Photo Placeholder (Simulation)
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border, width: 2, style: BorderStyle.solid),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 10))
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_rounded, size: 60, color: AppColors.primary),
                  const SizedBox(height: 12),
                  Text('Tap to select photo', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.primary)),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            _buildInputField('Memory Title', 'e.g. Grandma\'s 80th Birthday', _descCtrl),
            const SizedBox(height: 20),
            _buildInputField('The Story (AI will narrate this)', 'e.g. This was at the park. Lily was so happy to see the ducks...', _narrativeCtrl, maxLines: 3),
            
            const SizedBox(height: 32),
            
            Text('Emotional Impact', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Row(
              children: [
                _ImpactChip(label: 'Soothing', value: 'soothing', selected: _selectedImpact == 'soothing', onSelect: (v) => setState(() => _selectedImpact = v)),
                const SizedBox(width: 12),
                _ImpactChip(label: 'Exciting', value: 'exciting', selected: _selectedImpact == 'exciting', onSelect: (v) => setState(() => _selectedImpact = v)),
              ],
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _uploadMemory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: _isUploading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text('Save to Memory Bridge', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, String hint, TextEditingController ctrl, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(20),
          ),
        ),
      ],
    );
  }

  void _uploadMemory() async {
    setState(() => _isUploading = true);
    // Simulation of upload logic
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Memory uploaded successfully! 🎉')),
      );
      Navigator.pop(context);
    }
  }
}

class _ImpactChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final Function(String) onSelect;

  const _ImpactChip({required this.label, required this.value, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelect(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
