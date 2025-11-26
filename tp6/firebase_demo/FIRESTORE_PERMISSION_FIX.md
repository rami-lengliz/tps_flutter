# Solution rapide pour l'erreur Firestore Permission-Denied

Si vous voyez l'erreur "Missing or insufficient permissions" lors de l'utilisation de l'authentification Google, vous avez deux options:

## Option 1 : Configurer correctement les règles Firestore (Recommandé)

1. Allez dans la [console Firebase](https://console.firebase.google.com/)
2. Sélectionnez votre projet
3. Cliquez sur "Firestore Database" dans le menu de gauche
4. Cliquez sur l'onglet "Règles"
5. Remplacez les règles par celles-ci:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow create: if request.auth != null;
    }
    
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

## Option 2 : Solution temporaire

Si vous rencontrez toujours des problèmes avec les règles Firestore et que vous souhaitez uniquement tester l'authentification Google sans écriture dans Firestore, vous pouvez modifier le code comme nous l'avons fait pour capturer et ignorer les erreurs Firestore.

Maintenant vous devriez pouvoir vous connecter avec Google et l'application ne plantera plus, même si l'écriture dans Firestore échoue.