import 'package:flutter/material.dart';
import 'shared/firebase_authentication.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _message = '';
  bool _isLogin = true;

  final TextEditingController txtUserName = TextEditingController();
  final TextEditingController txtPassword = TextEditingController();
  // Nouveaux champs pour le formulaire d'inscription
  final TextEditingController txtDisplayName = TextEditingController();
  final TextEditingController txtPhone = TextEditingController();

  late FirebaseAuthentication auth;
  bool _firebaseReady = false;

  @override
  void initState() {
    super.initState();
    // Firebase est déjà initialisé dans main.dart
    auth = FirebaseAuthentication();
    _firebaseReady = true;
  }

  Widget userInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: TextFormField(
        controller: txtUserName,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          hintText: 'Email',
          icon: Icon(Icons.email),
        ),
        validator: (text) => text!.isEmpty ? 'Email is required' : '',
      ),
    );
  }

  Widget passwordInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: TextFormField(
        controller: txtPassword,
        keyboardType: TextInputType.emailAddress,
        obscureText: true,
        decoration: const InputDecoration(
          hintText: 'Password',
          icon: Icon(Icons.enhanced_encryption),
        ),
        validator: (text) => text!.isEmpty ? 'Password is required' : '',
      ),
    );
  }

  // Nouveaux champs pour le mode inscription uniquement
  Widget displayNameInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: TextFormField(
        controller: txtDisplayName,
        keyboardType: TextInputType.name,
        decoration: const InputDecoration(
          hintText: 'Nom complet',
          icon: Icon(Icons.person),
        ),
        validator: (text) =>
            _isLogin ? null : (text!.isEmpty ? 'Nom requis' : null),
      ),
    );
  }

  Widget phoneInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: TextFormField(
        controller: txtPhone,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          hintText: 'Téléphone',
          icon: Icon(Icons.phone),
        ),
      ),
    );
  }

  Widget btnMain() {
    final String btnText = _isLogin ? 'Log in' : 'Sign up';
    return Padding(
      padding: const EdgeInsets.only(top: 128),
      child: SizedBox(
        height: 60,
        child: ElevatedButton(
          onPressed: _firebaseReady ? _onMainPressed : null,
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all(
              Theme.of(context).primaryColorLight,
            ),
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
          child: Text(
            btnText,
            style: TextStyle(
              fontSize: 18,
              color: Theme.of(context).primaryColorDark,
            ),
          ),
        ),
      ),
    );
  }

  void _onMainPressed() {
    String userId = '';
    if (_isLogin) {
      auth.login(txtUserName.text.trim(), txtPassword.text).then((value) {
        if (value == null) {
          setState(() {
            _message = 'Login Error';
          });
        } else {
          userId = value;
          setState(() {
            _message = 'User $userId successfully logged in';
          });
          // Optionally navigate to a home screen
          // changeScreen();
        }
      });
    } else {
      // Création utilisateur + données supplémentaires dans Firestore
      auth.createUser(txtUserName.text.trim(), txtPassword.text).then((
        value,
      ) async {
        if (value == null) {
          setState(() {
            _message = 'Registration Error';
          });
        } else {
          userId = value;

          // Ajouter les données supplémentaires au profil Firestore
          if (txtDisplayName.text.isNotEmpty || txtPhone.text.isNotEmpty) {
            await auth.updateUserProfile(userId, {
              'displayName': txtDisplayName.text,
              'phoneNumber': txtPhone.text,
            });
          }

          setState(() {
            _message = 'User $userId successfully signed in';
          });
        }
      });
    }
  }

  Widget btnSecondary() {
    final String buttonText = _isLogin ? 'Sign up' : 'Log In';
    return TextButton(
      onPressed: () {
        setState(() {
          _isLogin = !_isLogin;
        });
      },
      child: Text(buttonText),
    );
  }

  Widget btnGoogle() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: SizedBox(
        width: double.infinity, // Occupe toute la largeur disponible
        child: OutlinedButton.icon(
          icon: const Icon(Icons.login, color: Colors.red),
          label: const Text('Connexion avec Google'),
          onPressed: _firebaseReady
              ? () {
                  setState(() {
                    _message = 'Connexion Google en cours...';
                  });
                  // Force la sélection du compte après déconnexion
                  auth
                      .signInWithGoogle(selectAccount: true)
                      .then((value) {
                        if (value == null) {
                          setState(() {
                            _message = 'Échec de connexion avec Google';
                          });
                        } else {
                          setState(() {
                            _message = 'Connecté avec Google (ID: $value)';
                          });
                          // Vous pouvez rediriger l'utilisateur ici
                          // changeScreen();
                        }
                      })
                      .catchError((error) {
                        setState(() {
                          _message = 'Erreur: ${error.toString()}';
                        });
                      });
                }
              : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.black87,
            backgroundColor: Colors.white,
            side: const BorderSide(color: Colors.grey),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }

  Widget txtMessage() {
    return Text(
      _message,
      style: TextStyle(
        fontSize: 16,
        color: Theme.of(context).primaryColorDark,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Screen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _firebaseReady
                ? () {
                    auth.logout().then((value) {
                      setState(() {
                        _message = value
                            ? 'User Logged Out'
                            : 'Unable to Log Out';
                      });
                    });
                  }
                : null,
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(36),
        child: ListView(
          children: [
            userInput(),
            passwordInput(),
            // Affichage conditionnel des champs supplémentaires en mode inscription
            if (!_isLogin) ...[displayNameInput(), phoneInput()],
            btnMain(),
            btnSecondary(),
            btnGoogle(),
            // Ajouter un bouton spécifique pour changer de compte Google
            if (auth.getCurrentUser() != null &&
                auth.getCurrentUser()!.providerData.any(
                  (info) => info.providerId == 'google.com',
                ))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextButton(
                  onPressed: _firebaseReady
                      ? () {
                          auth.logout().then((success) {
                            if (success) {
                              setState(() {
                                _message =
                                    'Déconnecté. Sélectionnez un nouveau compte Google.';
                              });
                            }
                          });
                        }
                      : null,
                  child: const Text('Changer de compte Google'),
                ),
              ),
            const SizedBox(height: 12),
            txtMessage(),
          ],
        ),
      ),
    );
  }
}
