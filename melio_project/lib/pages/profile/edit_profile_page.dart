import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:melio_project/pages/chatbot/chatbot_theme.dart';

class EditProfilePage extends StatefulWidget {
  final String? currentName;
  final String? currentUsername;
  final String? currentBio;

  const EditProfilePage({
    super.key,
    this.currentName,
    this.currentUsername,
    this.currentBio,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _calorieController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbController;
  late final TextEditingController _fatController;
  late final TextEditingController _startWeightController;
  late final TextEditingController _goalWeightController;

  Uint8List? _selectedImageBytes;
  String? _existingBase64;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName ?? '');
    _bioController = TextEditingController(text: widget.currentBio ?? '');
    _calorieController = TextEditingController();
    _proteinController = TextEditingController();
    _carbController = TextEditingController();
    _fatController = TextEditingController();
    _startWeightController = TextEditingController();
    _goalWeightController = TextEditingController();

    _fetchCurrentUserData();
  }

  Future<void> _fetchCurrentUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data() ?? {};
        setState(() {
          if (_nameController.text.isEmpty) {
            _nameController.text = data['fullName'] ?? user.displayName ?? '';
          }
          if (_bioController.text.isEmpty) {
            _bioController.text = data['bio'] ?? '';
          }
          _existingBase64 = data['photoBase64'];

          // Goals pre-filled from Firestore
          _calorieController.text = (data['calorieGoal'] ?? 2150).toString();
          _proteinController.text = (data['proteinGoal'] ?? 150).toString();
          _carbController.text = (data['carbGoal'] ?? 220).toString();
          _fatController.text = (data['fatGoal'] ?? 65).toString();
          _startWeightController.text = (data['startWeight'] ?? 190.0).toString();
          _goalWeightController.text = (data['goalWeight'] ?? 165.0).toString();
        });
      }
    } catch (e) {
      debugPrint("Error fetching profile goals: $e");
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 256,
      maxHeight: 256,
      imageQuality: 65,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _calorieController.dispose();
    _proteinController.dispose();
    _carbController.dispose();
    _fatController.dispose();
    _startWeightController.dispose();
    _goalWeightController.dispose();
    super.dispose();
  }

  void _save() async {
    if (_saving) return;

    final name = _nameController.text.trim();
    final bio = _bioController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      final userUpdates = <String, dynamic>{
        'fullName': name,
        'bio': bio,
        'calorieGoal': int.tryParse(_calorieController.text.trim()) ?? 2150,
        'proteinGoal': int.tryParse(_proteinController.text.trim()) ?? 150,
        'carbGoal': int.tryParse(_carbController.text.trim()) ?? 220,
        'fatGoal': int.tryParse(_fatController.text.trim()) ?? 65,
        'startWeight': double.tryParse(_startWeightController.text.trim()) ?? 190.0,
        'goalWeight': double.tryParse(_goalWeightController.text.trim()) ?? 165.0,
      };

      if (_selectedImageBytes != null) {
        userUpdates['photoBase64'] = base64Encode(_selectedImageBytes!);
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(userUpdates, SetOptions(merge: true));

      await user.updateDisplayName(name);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        scaffoldBackgroundColor: ChatBotTheme.background,
        textTheme: GoogleFonts.josefinSansTextTheme().apply(
          bodyColor: Colors.black,
          displayColor: Colors.black,
        ),
      ),
      child: Scaffold(
        appBar: ChatBotTheme.buildAppBar(
          title: 'Edit Profile',
          actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
        ),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Avatar + Photo Picker Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: ChatBotTheme.mint,
                      backgroundImage: _selectedImageBytes != null
                          ? MemoryImage(_selectedImageBytes!)
                          : (_existingBase64 != null && _existingBase64!.isNotEmpty
                              ? MemoryImage(base64Decode(_existingBase64!))
                              : null),
                      child: (_selectedImageBytes == null &&
                              (_existingBase64 == null || _existingBase64!.isEmpty))
                          ? const Icon(Icons.person, size: 42, color: Colors.white)
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: ChatBotTheme.skyBlue,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Icon(Icons.edit, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Change Photo'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Name field
            const Text('Edit Name', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),

            // Bio field
            const Text('Edit Bio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            TextField(
              controller: _bioController,
              maxLines: 4,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 24),

            // Weight Targets Section
            const Divider(),
            const SizedBox(height: 12),
            const Text('Weight Journey Goals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Set your starting weight and goal weight:', style: TextStyle(fontSize: 13, color: Colors.black54)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Start Weight (lbs)', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      TextField(
                        controller: _startWeightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          hintText: '190.0',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Goal Weight (lbs)', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      TextField(
                        controller: _goalWeightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          hintText: '165.0',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Nutrition Goals Section
            const Divider(),
            const SizedBox(height: 12),
            const Text('Daily Nutrition Goals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Customize your daily targets:', style: TextStyle(fontSize: 13, color: Colors.black54)),
            const SizedBox(height: 16),
            const Text('Daily Calories (kcal)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            TextField(
              controller: _calorieController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'e.g. 2150',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Protein (g)', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      TextField(
                        controller: _proteinController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '150',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Carbs (g)', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      TextField(
                        controller: _carbController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '220',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Fat (g)', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      TextField(
                        controller: _fatController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '65',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: UploadButton(text: 'Save', onPressed: _save),
          ),
        ),
      ),
    );
  }
}

class UploadButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const UploadButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          colors: [Color(0xFFC5E7DB), Color(0xFFB5DEFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onPressed,
          child: Center(
            child: Text(
              text,
              style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }
}