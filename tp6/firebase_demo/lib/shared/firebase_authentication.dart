import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthentication {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // Configuration améliorée avec les scopes requis
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    // Pas besoin de serverClientId pour la version Android
  );

  Future<String?> createUser(String email, String password) async {
    try {
      UserCredential credential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Stocke des informations utilisateur dans Firestore
      if (credential.user != null) {
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
          // Vous pouvez ajouter d'autres champs selon vos besoins
          // 'displayName': '',
          // 'phoneNumber': '',
        });
      }

      return credential.user!.uid;
    } on FirebaseAuthException catch (e) {
      print('Erreur création utilisateur: ${e.message}');
      return null;
    } catch (e) {
      print('Erreur inattendue: $e');
      return null;
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      UserCredential credential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      // Mettre à jour la date de dernière connexion
      if (credential.user != null) {
        await _firestore.collection('users').doc(credential.user!.uid).update({
          'lastLogin': FieldValue.serverTimestamp(),
        });
      }

      return credential.user!.uid;
    } on FirebaseAuthException catch (e) {
      print('Erreur connexion: ${e.message}');
      return null;
    } catch (e) {
      print('Erreur inattendue: $e');
      return null;
    }
  }

  Future<bool> logout() async {
    try {
      // Déconnexion de Firebase Auth
      await _firebaseAuth.signOut();

      // Déconnexion de Google Sign-In
      try {
        await _googleSignIn.signOut();
        print('Déconnecté de Google Sign-In');
      } catch (googleError) {
        print('Erreur lors de la déconnexion Google: $googleError');
        // On continue même si la déconnexion Google échoue
      }

      // Déconnexion réussie
      return true;
    } on FirebaseAuthException catch (e) {
      print('Erreur déconnexion: ${e.message}');
      return false;
    } catch (e) {
      print('Erreur inattendue: $e');
      return false;
    }
  }

  // Récupérer le profil utilisateur depuis Firestore
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      return doc.exists ? doc.data() as Map<String, dynamic> : null;
    } catch (e) {
      print('Erreur récupération profil: $e');
      return null;
    }
  }

  // Mettre à jour le profil utilisateur
  Future<bool> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      return true;
    } catch (e) {
      print('Erreur mise à jour profil: $e');
      return false;
    }
  }

  // Obtenir l'utilisateur actuellement connecté
  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  // Se connecter avec Google
  Future<String?> signInWithGoogle({bool selectAccount = false}) async {
    try {
      // Déconnecter Google si on veut forcer la sélection de compte
      if (selectAccount) {
        try {
          await _googleSignIn.signOut();
          print(
            'Déconnexion de Google effectuée pour forcer la sélection de compte',
          );
        } catch (e) {
          print('Erreur lors de la déconnexion préalable: $e');
          // Continue même en cas d'échec
        }
      }

      // Déclencher le flux d'authentification Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // Si l'utilisateur annule, retourner null
      if (googleUser == null) {
        return null;
      }

      // Obtenir les détails d'authentification du compte Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Créer un nouvel credential avec les tokens Google
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Se connecter à Firebase avec ce credential
      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);

      // Ajouter/mettre à jour l'utilisateur dans Firestore
      if (userCredential.user != null) {
        try {
          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set({
                'email': userCredential.user!.email,
                'displayName': userCredential.user!.displayName,
                'photoURL': userCredential.user!.photoURL,
                'lastLogin': FieldValue.serverTimestamp(),
                'provider': 'google',
              }, SetOptions(merge: true));
        } catch (firestoreError) {
          // En cas d'erreur Firestore, on log mais on retourne quand même l'ID utilisateur
          // car l'authentification a bien fonctionné
          print('Erreur lors de la mise à jour Firestore: $firestoreError');
          print(
            'L\'authentification est réussie mais les données utilisateur n\'ont pas été mises à jour.',
          );
        }
        return userCredential.user!.uid;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print('Erreur de connexion Google (Firebase): ${e.message}');
      return null;
    } catch (e) {
      // Journalisation détaillée pour le débogage
      print('Erreur détaillée lors de la connexion Google: $e');
      if (e.toString().contains('ApiException: 10')) {
        print(
          'Cette erreur indique souvent que l\'application n\'est pas correctement configurée dans la console Google Cloud.',
        );
        print(
          'Vérifiez que l\'empreinte SHA-1 du certificat de débogage est enregistrée dans Firebase.',
        );
      }
      return null;
    }
  }
}
