import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/voice_prompt_service.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  int _score = 0;
  bool _isFinished = false;

  final List<Map<String, String>> _questions = [
    {'image': 'https://plus.unsplash.com/premium_photo-1664197316315-7790b4d4f828?q=80&w=1000&auto=format&fit=crop', 'name': 'Amit', 'relation': 'Son'},
    {'image': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?q=80&w=1000&auto=format&fit=crop', 'name': 'Lily', 'relation': 'Grandchild'},
  ];

  void _checkAnswer(String selectedName, String actualName) {
    if (selectedName == actualName) {
      setState(() => _score++);
      VoicePromptService().speak("That's right! That is $actualName.", style: 'cheerful');
    } else {
      VoicePromptService().speak("Actually, that's $actualName. Remember when we saw them last week?", style: 'comforting');
    }
    
    if (_score == _questions.length || true) { // Just a demo
       setState(() => _isFinished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Memory Game', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: _isFinished ? _buildResult() : _buildGame(),
    );
  }

  Widget _buildGame() {
    final q = _questions[0];
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Text(
            'Who is this?',
            style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 32),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Image.network(q['image']!, height: 300, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 48),
          Row(
            children: [
              Expanded(child: _AnswerBtn(label: 'Amit', onTap: () => _checkAnswer('Amit', q['name']!))),
              const SizedBox(width: 16),
              Expanded(child: _AnswerBtn(label: 'David', onTap: () => _checkAnswer('David', q['name']!))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.stars_rounded, size: 80, color: Colors.amber),
          const SizedBox(height: 24),
          Text('Great Job!', style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('You recognized your family!', style: GoogleFonts.poppins(fontSize: 18, color: AppColors.textSecondary)),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
            child: const Text('Go Home'),
          )
        ],
      ),
    );
  }
}

class _AnswerBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _AnswerBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
        side: const BorderSide(color: AppColors.border),
      ),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700)),
    );
  }
}
