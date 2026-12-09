import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:melio_project/pages/nutrition_log/nutrition_page.dart';
import 'package:melio_project/pages/workout_log/workout_log_page.dart';

class AddEntryChoicePage extends StatelessWidget {
  const AddEntryChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Add to Melio',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Text(
              'What would you like to add?',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2D3142),
              ),
            ),
            const SizedBox(height: 24),
            _AddEntryButton(
              icon: Icons.fitness_center,
              label: 'Add Workout Routine',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WorkoutLogPage()),
                );
              },
            ),
            const SizedBox(height: 16),
            _AddEntryButton(
              icon: Icons.restaurant,
              label: 'Add Nutrition Entry',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NutritionPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AddEntryButton extends StatelessWidget {
  const _AddEntryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF2D3142),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
