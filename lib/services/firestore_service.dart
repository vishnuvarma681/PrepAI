import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/activity_item.dart';
import '../models/analysis_record.dart';
import '../models/ats_result.dart';
import '../models/interview_record.dart';
import '../models/user_profile.dart';

/// All Firestore access goes through this class (no Firestore calls in UI code).
/// History collections (analyses, interviews, ...) are added in later phases.
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Creates `users/{uid}` if it does not exist yet. Safe to call repeatedly.
  Future<void> ensureUserProfile(User user, {String? name}) async {
    final ref = _users.doc(user.uid);
    final snapshot = await ref.get();
    if (snapshot.exists) return;

    final candidate = (name ?? user.displayName ?? '').trim();
    await ref.set({
      'uid': user.uid,
      'name': candidate.isEmpty ? 'Student' : candidate,
      'email': user.email ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<UserProfile?> getProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return UserProfile.fromMap(data);
  }

  /// Live updates of the profile document.
  Stream<UserProfile?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserProfile.fromMap(data);
    });
  }

  Future<void> updateName(String uid, String name) {
    return _users.doc(uid).update({'name': name.trim()});
  }

  /// Latest analyses and interviews of the user, newest first.
  /// Filters by userId only (no composite index needed) and sorts here.
  Future<List<ActivityItem>> getRecentActivity(String uid,
      {int limit = 5}) async {
    final results = await Future.wait([
      _db.collection('analyses').where('userId', isEqualTo: uid).limit(25).get(),
      _db
          .collection('interviews')
          .where('userId', isEqualTo: uid)
          .limit(25)
          .get(),
    ]);

    final items = <ActivityItem>[
      for (final d in results[0].docs)
        ActivityItem.fromAnalysis(AnalysisRecord.fromMap(d.id, d.data())),
      for (final d in results[1].docs)
        ActivityItem.fromInterview(InterviewRecord.fromMap(d.id, d.data())),
    ];

    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    items.sort((a, b) => (b.date ?? epoch).compareTo(a.date ?? epoch));
    return items.take(limit).toList();
  }

  /// Saves one ATS analysis to the `analyses` collection.
  Future<void> saveAnalysis({
    required String uid,
    required String fileName,
    required String jobDescription,
    required AtsResult result,
  }) async {
    await _db.collection('analyses').add({
      'userId': uid,
      'fileName': fileName,
      'jobDescription': jobDescription.length > 2000
          ? jobDescription.substring(0, 2000)
          : jobDescription,
      ...result.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
