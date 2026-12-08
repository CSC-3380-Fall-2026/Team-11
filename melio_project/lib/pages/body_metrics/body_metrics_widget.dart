import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'body_metrics_log_sheet.dart';

class BodyProgressCard extends StatelessWidget {
  const BodyProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: user != null
          ? FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots()
          : null,
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? {};

        // 1. Read weights from Firestore (with fallbacks)
        final double currentWeight = (data['weight'] as num?)?.toDouble() ?? 176.0;
        final double startWeight = (data['startWeight'] as num?)?.toDouble() ?? 190.0;
        final double goalWeight = (data['goalWeight'] as num?)?.toDouble() ?? 165.0;

        // 2. Read optional body circumferences if recorded
        final double? waist = (data['waist'] as num?)?.toDouble();
        final double? hips = (data['hips'] as num?)?.toDouble();
        final double? thighs = (data['thighs'] as num?)?.toDouble();
        final double? biceps = (data['biceps'] as num?)?.toDouble();

        // 3. Smart calculation for both weight loss and muscle gain (bulking)
        final bool isWeightLoss = startWeight >= goalWeight;
        final double totalToChange = (startWeight - goalWeight).abs();
        final double changedSoFar = isWeightLoss 
            ? (startWeight - currentWeight) 
            : (currentWeight - startWeight);

        final double progressPercent = totalToChange > 0
            ? (changedSoFar / totalToChange).clamp(0.0, 1.0)
            : 0.0;

        final double toGo = (currentWeight - goalWeight).abs();

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE5E9EC)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Row: Title & "Log Weigh-In" button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Weight Journey",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E2833),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        builder: (_) => LogBodyMetricsSheet(currentWeight: currentWeight),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4EFE4), // Mint accent
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.add, size: 14, color: Color(0xFF1B6A4C)),
                          SizedBox(width: 4),
                          Text(
                            "Log Weigh-In",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1B6A4C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Three Milestone Columns: START ➔ CURRENT ➔ GOAL
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MilestoneItem(
                    label: "START",
                    value: "${startWeight.toStringAsFixed(1)} lbs",
                    color: Colors.grey.shade600,
                  ),
                  _MilestoneItem(
                    label: "CURRENT",
                    value: "${currentWeight.toStringAsFixed(1)} lbs",
                    color: const Color(0xFF23835B), // Green highlight
                    isCurrent: true,
                  ),
                  _MilestoneItem(
                    label: "GOAL",
                    value: "${goalWeight.toStringAsFixed(1)} lbs",
                    color: const Color(0xFF5391DC), // Blue
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Visual Progress Track Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressPercent,
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF23835B)),
                ),
              ),
              const SizedBox(height: 12),

              // Bottom Stats Summary
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    changedSoFar >= 0
                        ? "🎉 ${changedSoFar.toStringAsFixed(1)} lbs ${isWeightLoss ? 'lost' : 'gained'} (${(progressPercent * 100).toInt()}%)"
                        : "${(-changedSoFar).toStringAsFixed(1)} lbs ${isWeightLoss ? 'gained' : 'lost'}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  Text(
                    "${toGo.toStringAsFixed(1)} lbs to go",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),

              // Optional: Circumference Measurements Badges (if user recorded any)
              if (waist != null || hips != null || thighs != null || biceps != null) ...[
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (waist != null) _MeasurementChip(label: 'Waist', value: '${waist.toStringAsFixed(1)} in'),
                    if (hips != null) _MeasurementChip(label: 'Hips', value: '${hips.toStringAsFixed(1)} in'),
                    if (thighs != null) _MeasurementChip(label: 'Thighs', value: '${thighs.toStringAsFixed(1)} in'),
                    if (biceps != null) _MeasurementChip(label: 'Biceps', value: '${biceps.toStringAsFixed(1)} in'),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MilestoneItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isCurrent;

  const _MilestoneItem({
    required this.label,
    required this.value,
    required this.color,
    this.isCurrent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: isCurrent ? 18 : 15,
            fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MeasurementChip extends StatelessWidget {
  final String label;
  final String value;

  const _MeasurementChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        "$label: $value",
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF4A5568)),
      ),
    );
  }
}