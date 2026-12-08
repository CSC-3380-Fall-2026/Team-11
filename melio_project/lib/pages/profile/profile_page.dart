import "dart:convert";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:melio_project/pages/chatbot/chatbot_theme.dart";
import "package:melio_project/pages/profile/settings_page.dart";
import "package:melio_project/pages/profile/edit_profile_page.dart";
import "package:melio_project/pages/workout_log/workout_service.dart";
import "package:melio_project/pages/nutrition_log/nutrition_service.dart";

typedef T = ChatBotTheme;

const _dark = Color(0xFF2B2833);
const _muted = Color(0xFF7A7685);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WorkoutService().getVerifiedStreak();
  }

  void _signUserOut() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Profile")),
        body: const Center(child: Text("No user is currently logged in.")),
      );
    }

    final creationDate = currentUser.metadata.creationTime ?? DateTime.now();
    const monthsUpper = [
      'JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE',
      'JULY', 'AUGUST', 'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER',
    ];
    final memberSince = '${monthsUpper[creationDate.month - 1]} ${creationDate.year}';

    const monthsTitle = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final currentMonthName = monthsTitle[DateTime.now().month - 1];

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data?.data() ?? {};

        // Profile Info
        final String name = data['fullName'] ?? currentUser.displayName ?? "No Name";
        final String rawUsername = data['username'] ?? "username";
        final String username = rawUsername.startsWith('@') ? rawUsername : '@$rawUsername';
        final String? photoBase64 = data['photoBase64'];
        final String bio = data['bio'] ?? "No bio yet. Tap 'Edit Profile' to add one!";

        // Stats
        final String totalWorkouts = (data['totalWorkouts'] ?? 0).toString();
        final String longestStreak = (data['longestStreak'] ?? 0).toString();
        final String avgWorkoutTime = (data['avgWorkoutTime'] ?? 0).toString();
        final int currentStreak = (data['currentStreak'] as num?)?.toInt() ?? 0;

        // Start & Goal Weights
        final double startWeight = (data['startWeight'] as num?)?.toDouble() ?? 190.0;
        final double goalWeight = (data['goalWeight'] as num?)?.toDouble() ?? 165.0;

        return Theme(
          data: ThemeData(
            scaffoldBackgroundColor: T.background,
            textTheme: GoogleFonts.josefinSansTextTheme().apply(
              bodyColor: _dark,
              displayColor: _dark,
            ),
          ),
          child: Scaffold(
            appBar: T.buildAppBar(
              title: "Profile",
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  tooltip: 'Log Out',
                  onPressed: _signUserOut,
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    );
                  },
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Avatar + Edit Profile Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: T.mint,
                          backgroundImage: (photoBase64 != null && photoBase64.isNotEmpty)
                              ? MemoryImage(base64Decode(photoBase64))
                              : null,
                          child: (photoBase64 == null || photoBase64.isEmpty)
                              ? const Icon(Icons.person, size: 42, color: Colors.white)
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: const Color(0xFF81FD47),
                              shape: BoxShape.circle,
                              border: Border.all(color: T.background, width: 4),
                            ),
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfilePage(
                              currentName: name,
                              currentUsername: rawUsername,
                              currentBio: data['bio'] ?? '',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: const Text('Edit profile'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _dark,
                        side: const BorderSide(color: T.lavender, width: 1.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Name & Username
                Text(
                  name,
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700, letterSpacing: -1),
                ),
                Text(username, style: const TextStyle(color: _muted)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.north_east, size: 12),
                    const SizedBox(width: 6),
                    Text(
                      'MEMBER SINCE $memberSince',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                    ),
                  ],
                ),

                // Bio
                const SizedBox(height: 20),
                Text(bio, style: const TextStyle(fontSize: 14, color: _muted)),

                const Divider(height: 48),

                // Stats Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('My Stats', style: TextStyle(fontSize: 20)),
                    Text('$currentMonthName ↗', style: const TextStyle(fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 20),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(child: Stat(totalWorkouts, '', 'Workouts')),
                      const VerticalDivider(),
                      Expanded(child: Stat(longestStreak, ' weeks', 'Longest Streak')),
                      const VerticalDivider(),
                      Expanded(child: Stat(avgWorkoutTime, ' hours', 'Avg Workout Time')),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Streak Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: T.lavender.withValues(alpha: 0.2),
                    border: Border.all(color: T.lavender),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department_outlined),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentStreak > 0 ? '$currentStreak Day Streak!' : 'Current Streak',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              currentStreak > 0
                                  ? 'Showing up looks good on you.'
                                  : 'Missed a workout! Complete your next session to start a streak.',
                              style: const TextStyle(fontSize: 11, color: _muted),
                            ),
                          ],
                        ),
                      ),
                      if (currentStreak > 0)
                        for (var i = 0; i < (currentStreak > 5 ? 5 : currentStreak); i++)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: T.lavender,
                              child: Icon(Icons.check, size: 13, color: T.textLight),
                            ),
                          )
                      else
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text("0 days", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _muted)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Average Daily Intake Section
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Average Daily Intake', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('All Time', style: TextStyle(fontSize: 12, color: _muted, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 12),
                StreamBuilder<Map<String, double>>(
                  stream: NutritionService().streamAverageNutrition(),
                  builder: (context, avgSnapshot) {
                    final averages = avgSnapshot.data ?? {
                      'calories': 0.0,
                      'protein': 0.0,
                      'carbs': 0.0,
                      'fat': 0.0,
                    };

                    final avgCalories = averages['calories']!.round().toString();
                    final avgProtein = averages['protein']!.round().toString();
                    final avgCarbs = averages['carbs']!.round().toString();
                    final avgFat = averages['fat']!.round().toString();

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: T.lavender.withValues(alpha: 0.6)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _NutritionStat(label: 'Avg Calories', value: avgCalories, unit: ' kcal', accentColor: Colors.orange.shade700),
                          const VerticalDivider(width: 1),
                          _NutritionStat(label: 'Avg Protein', value: avgProtein, unit: 'g', accentColor: const Color(0xFFE5885C)),
                          const VerticalDivider(width: 1),
                          _NutritionStat(label: 'Avg Carbs', value: avgCarbs, unit: 'g', accentColor: const Color(0xFF67A4E8)),
                          const VerticalDivider(width: 1),
                          _NutritionStat(label: 'Avg Fat', value: avgFat, unit: 'g', accentColor: const Color(0xFFDCA12D)),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // ==========================================
                // WEIGHT TARGETS CARD (ONLY START & GOAL)
                // ==========================================
                const Text(
                  'Weight Targets',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: T.lavender.withValues(alpha: 0.6)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _WeightStatItem(
                        label: 'Start Weight',
                        value: '${startWeight.toStringAsFixed(1)}',
                        unit: ' lbs',
                        valueColor: _dark,
                      ),
                      const VerticalDivider(width: 1),
                      _WeightStatItem(
                        label: 'Goal Weight',
                        value: '${goalWeight.toStringAsFixed(1)}',
                        unit: ' lbs',
                        valueColor: const Color(0xFF23835B), // Green
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}

class Stat extends StatelessWidget {
  final String value, unit, label;
  const Stat(this.value, this.unit, this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: value,
              style: const TextStyle(fontSize: 32, letterSpacing: -1),
              children: [
                TextSpan(text: unit, style: const TextStyle(fontSize: 12, letterSpacing: 0)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11, color: _muted)),
        ],
      ),
    );
  }
}

class _NutritionStat extends StatelessWidget {
  final String label, value, unit;
  final Color accentColor;

  const _NutritionStat({
    required this.label,
    required this.value,
    required this.unit,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            text: value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: accentColor),
            children: [
              TextSpan(text: unit, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal, color: _muted)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _muted)),
      ],
    );
  }
}

class _WeightStatItem extends StatelessWidget {
  final String label, value, unit;
  final Color valueColor;

  const _WeightStatItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            text: value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: valueColor),
            children: [
              TextSpan(text: unit, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: _muted)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _muted)),
      ],
    );
  }
}