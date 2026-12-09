import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

Future<void> openRecipeLink(String url) async {
  final uri = Uri.parse(url);
  final focused = uri.hasFragment
      ? uri
      : Uri.parse('$url#:~:text=${Uri.encodeComponent("jump to recipe")}');

  await launchUrl(
    focused,
    mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.inAppBrowserView,
    webOnlyWindowName: '_blank',
  );
}

class RecipeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future importRecipeFromUrl(String urlString) async {
    final Uri uri = Uri.parse(urlString);

    String title = _titleFromUrl(uri);

    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final document = html_parser.parse(response.body);

        final ogTitle = document
            .querySelector('meta[property="og:title"]')
            ?.attributes['content'];
        final pageTitle = document.querySelector('title')?.text;
        final found = (ogTitle ?? pageTitle ?? '').trim();
        if (found.isNotEmpty) title = found;
      }
    } catch (_) {}

    final recipeData = {
      'title': title,
      'recipeUrl': urlString,
      'category': 'Recipe',
      'pinned': false,
      'createdAt': FieldValue.serverTimestamp(),
    };

    DocumentReference docRef = await _firestore
        .collection('recipes')
        .add(recipeData);

    return {'id': docRef.id, ...recipeData};
  }

  String _titleFromUrl(Uri uri) {
    final host = uri.host.replaceFirst('www.', '');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    for (final seg in segments.reversed) {
      if (!RegExp(r'[a-zA-Z]').hasMatch(seg)) continue;
      final slug = seg
          .replaceAll(RegExp(r'\.\w+$'), '')
          .replaceAll(RegExp(r'[-_]?\d{4,}$'), '');
      final words = slug
          .split(RegExp(r'[-_]+'))
          .where((w) => w.isNotEmpty)
          .map((w) => w[0].toUpperCase() + w.substring(1))
          .toList();
      if (words.isNotEmpty) return words.join(' ');
    }
    return host;
  }

  Future searchRecipes(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    String searchQuery = query.toLowerCase();

    QuerySnapshot snapshot = await _firestore
        .collection('recipes')
        .orderBy('title')
        .startAt([searchQuery])
        .endAt(['$searchQuery\uf8ff'])
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {'id': doc.id, ...data};
    }).toList();
  }

  Stream<List<Map<String, dynamic>>> streamRecipes() {
    return _firestore
        .collection('recipes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) {
            final data = doc.data();
            return {'id': doc.id, ...data};
          }).toList(),
        );
  }

  Future togglePin(String id, bool pinned) async {
    await _firestore.collection('recipes').doc(id).update({'pinned': pinned});
  }

  Future deleteRecipe(String id) async {
    await _firestore.collection('recipes').doc(id).delete();
  }
}