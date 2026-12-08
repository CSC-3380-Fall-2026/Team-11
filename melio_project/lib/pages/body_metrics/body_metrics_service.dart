import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'body_metrics_model.dart';

class BodyMetricsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? get _metricsRef {
    if(_uid == null) return null; 
    return _db.collection('users').doc(_uid).collection('body_metrics');
  }

  //log new entry whenever the user wants
  Future<void> logMetrics(BodyMetrics metrics) async {
    if (_uid == null || _metricsRef == null) return;

    final userRef = _db.collection('users').doc(_uid);
    final userDoc = await userRef.get();
    final userData = userDoc.data() ?? {};

    //get previous weight to calulcate change
    final double? prevWeight = (userData['weight'] as num?)?.toDouble();
    final double delta = prevWeight != null ? (metrics.weight - prevWeight) : 0.0;

    //unique timestamp id for each log 
    final logId = metrics.id.isNotEmpty ? metrics.id : DateTime.now().millisecondsSinceEpoch.toString();

    await _metricsRef!.doc(logId).set(metrics.toMap(), SetOptions(merge: true));

    //update main profile
    final Map<String, dynamic> userUpdates = { 
      'weight' : metrics.weight,
      'weightDelta' : delta,
      'lastWeightDate' : metrics.formattedDate,
    };

    if (userData['startWeight'] == null) {userUpdates['startWeight'] = metrics.weight;}

    if(metrics.waist != null) userUpdates['waist'] = metrics.waist;
    if (metrics.hips != null) userUpdates['hips'] = metrics.hips;
    if (metrics.thighs != null) userUpdates['thighs'] = metrics.thighs;
    if (metrics.biceps != null) userUpdates['biceps'] = metrics.biceps;

    await userRef.set(userUpdates, SetOptions(merge: true));
  }

  //stream latest entry
  Stream<BodyMetrics?> streamLatestMetrics() {
    if (_metricsRef == null) return Stream.value(null);

    return _metricsRef!
        .orderBy('date', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return BodyMetrics.fromMap(doc.id, doc.data());
    });
  }

  //stream all history (newest to oldest)
  Stream<List<BodyMetrics>> streamMetricsHistory() {
    if (_metricsRef == null) return Stream.value([]);

    return _metricsRef!
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BodyMetrics.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  //update body metric goals at users will
  Future<void> updateBodyGoals({
  double? startWeight,
  double? goalWeight,
  double? goalWaist,
  double? goalBiceps,
  }) async {
    if (_uid == null) return;

    final updates = <String, dynamic>{};
    if (startWeight != null) updates['startWeight'] = startWeight;
    if (goalWeight != null) updates['goalWeight'] = goalWeight;
    if (goalWaist != null) updates['goalWaist'] = goalWaist;
    if (goalBiceps != null) updates['goalBiceps'] = goalBiceps;

    await _db.collection('users').doc(_uid).set(updates, SetOptions(merge: true));
  }

}