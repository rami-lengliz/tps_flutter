# Configuration de Google Sign-In pour Firebase Demo

Pour résoudre l'erreur `ApiException: 10` lors de l'authentification Google, suivez ces étapes :

## 1. Obtenez l'empreinte SHA-1 de votre clé de débogage

```bash
cd ~/Desktop/louay/tousFlutter/tp6/firebase_demo
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Copiez la valeur SHA-1 qui s'affiche (format: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX)

## 2. Ajoutez l'empreinte SHA-1 à votre projet Firebase

1. Connectez-vous à la [console Firebase](https://console.firebase.google.com/)
2. Sélectionnez votre projet (tp6firebase-b6b32)
3. Cliquez sur l'icône ⚙️ (Paramètres) en haut à droite
4. Allez dans "Paramètres du projet"
5. Sélectionnez l'onglet "Général"
6. Faites défiler jusqu'à "Vos applications" et sélectionnez l'application Android
7. Cliquez sur "Ajouter une empreinte"
8. Collez l'empreinte SHA-1 que vous avez copiée
9. Enregistrez

## 3. Activez Google Sign-In dans Firebase Authentication

1. Dans la console Firebase, allez à "Authentication" dans le menu de gauche
2. Cliquez sur l'onglet "Sign-in method"
3. Activez le fournisseur "Google"
4. Enregistrez

## 4. Mettez à jour le fichier google-services.json

1. Dans la console Firebase, allez dans les paramètres du projet
2. Cliquez sur l'application Android
3. Téléchargez le nouveau fichier google-services.json
4. Remplacez l'ancien fichier dans `android/app/` par le nouveau

## 5. Relancez l'application

```bash
cd ~/Desktop/louay/tousFlutter/tp6/firebase_demo
flutter clean
flutter run
```

## Remarques

- L'erreur 10 indique généralement un problème avec l'empreinte SHA-1
- Assurez-vous que l'ID du package dans build.gradle.kts correspond à celui dans google-services.json
- Pour le débogage, activez la journalisation détaillée en ajoutant `adb logcat *:E` dans un terminal