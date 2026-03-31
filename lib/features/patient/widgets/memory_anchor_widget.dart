import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/voice_prompt_service.dart';

class MemoryAnchorWidget extends StatelessWidget {
  const MemoryAnchorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35),
        image: const DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1542810634-71277d95dcbb?q=80&w=1000&auto=format&fit=crop'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 30, offset: const Offset(0, 15))
        ],
      ),
      child: Stack(
        children: [
          // Glass Overlay at the bottom
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(35)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.white.withValues(alpha: 0.15),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'MEMORY OF THE HOUR',
                              style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white70, letterSpacing: 1.5),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sunset with Lily at the park',
                              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => VoicePromptService().speak(
                          "This is a photo of you and Lily at the park last summer. She was so happy to see the ducks!", 
                          style: 'cheerful'
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 24),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Favorite Indicator
          Positioned(
             top: 20, right: 20,
             child: Container(
               padding: const EdgeInsets.all(8),
               decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), shape: BoxShape.circle),
               child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
             ),
          ),
        ],
      ),
    );
  }
}
