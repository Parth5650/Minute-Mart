import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Fixed admin credentials
  static const String adminEmail = 'admin123@gmail.com';
  static const String adminPassword = 'admin@123';

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document in Firestore
      if (userCredential.user != null) {
        final UserRole role = _determineUserRole(email);
        final UserModel userModel = UserModel(
          id: userCredential.user!.uid,
          email: email,
          fullName: fullName,
          role: role,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(userModel.toMap());
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last login time and ensure user document exists
      if (userCredential.user != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();
            
        if (!userDoc.exists) {
          // Create user document if it doesn't exist (for existing Firebase Auth users)
          final UserRole role = _determineUserRole(userCredential.user!.email ?? '');
          final UserModel userModel = UserModel(
            id: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            fullName: userCredential.user!.displayName ?? 'User',
            role: role,
            createdAt: DateTime.now(),
            lastLoginAt: DateTime.now(),
          );
          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set(userModel.toMap());
        } else {
          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set({'lastLoginAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
        }
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  // Get user data from Firestore
  Future<UserModel?> getUserData(String userId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  // Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        throw Exception('Google sign-in aborted');
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        // Ensure user doc
        final userDoc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
        final role = _determineUserRole(userCredential.user!.email ?? '');
        final model = UserModel(
          id: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          fullName: userCredential.user!.displayName ?? 'User',
          role: role,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );
        if (!userDoc.exists) {
          await _firestore.collection('users').doc(model.id).set(model.toMap());
        } else {
          await _firestore.collection('users').doc(model.id).set({'lastLoginAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
        }
      }
      return userCredential;
    } catch (e) {
      throw Exception('Google sign-in failed: $e');
    }
  }

  // Update user data
  Future<void> updateUserData(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .set(data, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update user data: $e');
    }
  }

  // Delete user account
  Future<void> deleteUserAccount() async {
    try {
      if (currentUser != null) {
        // Delete user document from Firestore
        await _firestore
            .collection('users')
            .doc(currentUser!.uid)
            .delete();

        // Delete user from Firebase Auth
        await currentUser!.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete user account: $e');
    }
  }

  // Handle Firebase Auth errors
  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'weak-password':
          return 'The password provided is too weak.';
        case 'email-already-in-use':
          return 'An account already exists for that email.';
        case 'user-not-found':
          return 'No user found for that email.';
        case 'wrong-password':
          return 'Wrong password provided.';
        case 'invalid-email':
          return 'The email address is invalid.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        case 'too-many-requests':
          return 'Too many requests. Try again later.';
        case 'operation-not-allowed':
          return 'Email/password accounts are not enabled.';
        default:
          return 'An error occurred: ${error.message}';
      }
    }
    return 'An unexpected error occurred.';
  }
  
  // Determine user role based on email
  UserRole _determineUserRole(String email) {
    return email.toLowerCase() == adminEmail.toLowerCase() 
        ? UserRole.admin 
        : UserRole.user;
  }
  
  // Check if current user is admin
  Future<bool> isCurrentUserAdmin() async {
    final user = currentUser;
    if (user == null) return false;
    
    final userData = await getUserData(user.uid);
    return userData?.isAdmin ?? false;
  }
  
  // Create admin account if it doesn't exist
  Future<void> ensureAdminAccountExists() async {
    try {
      // Check if admin document exists in Firestore
      final adminQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: adminEmail)
          .where('role', isEqualTo: 'admin')
          .limit(1)
          .get();
          
      if (adminQuery.docs.isEmpty) {
        // Admin doesn't exist, create the account
        try {
          final userCredential = await _auth.createUserWithEmailAndPassword(
            email: adminEmail,
            password: adminPassword,
          );
          
          if (userCredential.user != null) {
            final adminModel = UserModel(
              id: userCredential.user!.uid,
              email: adminEmail,
              fullName: 'Administrator',
              role: UserRole.admin,
              createdAt: DateTime.now(),
              lastLoginAt: DateTime.now(),
            );
            
            await _firestore
                .collection('users')
                .doc(userCredential.user!.uid)
                .set(adminModel.toMap());
                
            print('✅ Admin account created successfully');
          }
        } catch (authError) {
          // Admin account might already exist in Auth but not in Firestore
          if (authError is FirebaseAuthException && authError.code == 'email-already-in-use') {
            print('ℹ️ Admin account exists in Auth, checking Firestore...');
            
            // Try to sign in and create Firestore document
            try {
              final signInResult = await _auth.signInWithEmailAndPassword(
                email: adminEmail,
                password: adminPassword,
              );
              
              if (signInResult.user != null) {
                final adminModel = UserModel(
                  id: signInResult.user!.uid,
                  email: adminEmail,
                  fullName: 'Administrator',
                  role: UserRole.admin,
                  createdAt: DateTime.now(),
                  lastLoginAt: DateTime.now(),
                );
                
                await _firestore
                    .collection('users')
                    .doc(signInResult.user!.uid)
                    .set(adminModel.toMap());
                    
                print('✅ Admin Firestore document created');
                await _auth.signOut(); // Sign out after creating
              }
            } catch (e) {
              print('❌ Failed to create admin Firestore document: $e');
            }
          } else {
            print('❌ Failed to create admin account: $authError');
          }
        }
      } else {
        print('✅ Admin account already exists');
      }
    } catch (e) {
      print('❌ Error ensuring admin account: $e');
    }
  }
}

