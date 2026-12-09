import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nutrition_model.dart';
import 'nutrition_service.dart';

class NutritionLogWidget extends StatelessWidget {
  const NutritionLogWidget({super.key});

  String get _formattedToday {
    final now = DateTime.now();
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return "TODAY · ${months[now.month - 1]} ${now.day}";
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DailyNutrition>(
      stream: NutritionService().streamDailyNutrition(),
      builder: (context, nutritionSnap) {
        final daily = nutritionSnap.data ?? DailyNutrition(date: '');

        // Calorie calculation
        final calorieGoal = daily.calorieGoal > 0 ? daily.calorieGoal : 2150;
        final totalCalories = daily.totalCalories;
        final calorieProgress = (totalCalories / calorieGoal).clamp(0.0, 1.0);
        final remainingCalories = daily.remainingCalories > 0 ? daily.remainingCalories : 0;

        // Macro targets (customize or pull from Firestore)
        const int proteinGoal = 150;
        const int carbsGoal = 220;
        const int fatGoal = 65;

        final currentProtein = daily.totalProtein.toInt();
        final currentCarbs = daily.totalCarbs.toInt();
        final currentFat = daily.totalFat.toInt();

        // Optional: Read streak from the user doc for the bottom pill
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: currentUser != null
              ? FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots()
              : null,
          builder: (context, userSnap) {
            final userData = userSnap.data?.data() ?? {};
            final int streak = (userData['currentStreak'] as num?)?.toInt() ?? 0;

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFD4EFE4), // Mint pastel
                    Color(0xFFCCE8F9), // Soft blue pastel
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. DATE HEADER
                  Text(
                    _formattedToday,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: Colors.blueGrey.shade800.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 2. MAIN ROW: CIRCULAR CALORIE RING + MACRO BARS
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Circular Calorie Ring
                      SizedBox(
                        width: 116,
                        height: 116,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Background track ring
                            SizedBox(
                              width: 116,
                              height: 116,
                              child: CircularProgressIndicator(
                                value: 1.0,
                                strokeWidth: 12,
                                strokeCap: StrokeCap.round,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  const Color(0xFF5CC094).withValues(alpha: 0.25),
                                ),
                              ),
                            ),
                            // Filled progress ring
                            SizedBox(
                              width: 116,
                              height: 116,
                              child: CircularProgressIndicator(
                                value: calorieProgress,
                                strokeWidth: 12,
                                strokeCap: StrokeCap.round,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF5CC094), // Teal/green from mockup
                                ),
                              ),
                            ),
                            // Inside text
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "$totalCalories",
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF1E2833),
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Text(
                                  "/ $calorieGoal kcal",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blueGrey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),

                      // Right Side: Protein, Carbs, Fat Bars
                      Expanded(
                        child: Column(
                          children: [
                            _MacroBar(
                              label: "Protein",
                              current: currentProtein,
                              target: proteinGoal,
                              barColor: const Color(0xFFE5885C), // Coral/Orange
                            ),
                            const SizedBox(height: 14),
                            _MacroBar(
                              label: "Carbs",
                              current: currentCarbs,
                              target: carbsGoal,
                              barColor: const Color(0xFF67A4E8), // Sky Blue
                            ),
                            const SizedBox(height: 14),
                            _MacroBar(
                              label: "Fat",
                              current: currentFat,
                              target: fatGoal,
                              barColor: const Color(0xFFDCA12D), // Gold/Amber
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // 3. BOTTOM CAPSULES (Remaining & Streak)
                  Row(
                    children: [
                      // Remaining Pill
                      _PillBadge(
                        emoji: "🔥",
                        text: "$remainingCalories kcal remaining",
                      ),
                      const SizedBox(width: 10),

                      // Streak Pill
                      _PillBadge(
                        emoji: "🎖️",
                        text: "$streak day streak",
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// Custom Macro Progress Bar matching the mockup
class _MacroBar extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color barColor;

  const _MacroBar({
    required this.label,
    required this.current,
    required this.target,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E2833),
              ),
            ),
            RichText(
              text: TextSpan(
                text: "$current",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E2833),
                ),
                children: [
                  TextSpan(
                    text: "/${target}g",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFB0CDDE).withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

// Rounded white translucent pill capsule at the bottom
class _PillBadge extends StatelessWidget {
  final String emoji;
  final String text;

  const _PillBadge({required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2833),
            ),
          ),
        ],
      ),
    );
  }
}