
import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final DatabaseReference _database =
      FirebaseDatabase.instance.ref();

  Future<void> saveUser({
    required String uid,
    required String email,
  }) async {
    await _database.child('users').child(uid).set({
      'uid': uid,
      'email': email,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<DataSnapshot> getUser(String uid) async {
    return await _database.child('users').child(uid).get();
  }
}
