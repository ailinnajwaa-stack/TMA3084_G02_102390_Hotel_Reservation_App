import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> saveReservation(Map<String, Object?> data) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    throw StateError('Please sign up or log in first.');
  }
  await FirebaseFirestore.instance.collection('reservations').add({
    ...data,
    'uid': user.uid,
    'createdAt': FieldValue.serverTimestamp(),
  });
}