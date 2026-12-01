import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tito_groups/helper/helper_function.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Returns null on success, otherwise an error message.
  Future<String?> register(
      String fullName, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      final user = cred.user;
      if (user == null) return "Registration failed";
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fullName': fullName,
        'email': email,
        'uid': user.uid,
      });
      await HelperFunctions.saveUserLoggedInStatus(true);
      await HelperFunctions.saveUserName(fullName);
      await HelperFunctions.saveUserEmail(email);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? e.code;
    } catch (e) {
      return "Something went wrong. Please try again.";
    }
  }

  /// Returns null on success, otherwise an error message.
  Future<String?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      final user = cred.user;
      if (user == null) return "Login failed";
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      await HelperFunctions.saveUserLoggedInStatus(true);
      await HelperFunctions.saveUserEmail(email);
      await HelperFunctions.saveUserName(
          (doc.data()?['fullName'] as String?) ?? '');
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? e.code;
    } catch (e) {
      return "Something went wrong. Please try again.";
    }
  }

  Future<void> signOut() async {
    await HelperFunctions.clearUser();
    await _auth.signOut();
  }
}
