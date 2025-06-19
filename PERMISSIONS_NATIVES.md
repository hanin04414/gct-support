# 🔐 Permissions Natives - GCT Support

## 📱 Fonctionnement des Permissions Natives

L'application utilise maintenant les **demandes de permissions natives** du système d'exploitation au lieu de dialogues personnalisés. Cela offre une meilleure expérience utilisateur et respecte les standards de chaque plateforme.

## 🎤 Permission Microphone (Reconnaissance Vocale)

### Comportement
1. **Premier clic sur l'icône microphone** : Le système affiche automatiquement la demande de permission native
2. **Permission accordée** : La reconnaissance vocale démarre immédiatement
3. **Permission refusée** : Un message d'erreur s'affiche dans l'application
4. **Permission refusée définitivement** : L'application ouvre automatiquement les paramètres système

### Messages Système
- **iOS** : "GCT Support souhaite accéder au microphone"
- **Android** : "Autoriser GCT Support à enregistrer des fichiers audio ?"

### Configuration
```xml
<!-- iOS (Info.plist) -->
<key>NSMicrophoneUsageDescription</key>
<string>Cette application a besoin d'accéder au microphone pour la saisie vocale des tickets et réponses.</string>

<key>NSSpeechRecognitionUsageDescription</key>
<string>Cette application utilise la reconnaissance vocale pour convertir la parole en texte dans les tickets et réponses.</string>

<!-- Android (AndroidManifest.xml) -->
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

## 📸 Permission Caméra

### Comportement
1. **Clic sur "Photo"** : Demande native de permission caméra
2. **Permission accordée** : L'appareil photo s'ouvre
3. **Permission refusée** : Retour silencieux à l'écran (pas de message d'erreur)
4. **Permission refusée définitivement** : Ouverture automatique des paramètres

### Messages Système
- **iOS** : "GCT Support souhaite accéder à l'appareil photo"
- **Android** : "Autoriser GCT Support à prendre des photos et enregistrer des vidéos ?"

### Configuration
```xml
<!-- iOS (Info.plist) -->
<key>NSCameraUsageDescription</key>
<string>Cette application a besoin d'accéder à la caméra pour prendre des photos des problèmes techniques.</string>

<!-- Android (AndroidManifest.xml) -->
<uses-permission android:name="android.permission.CAMERA" />
```

## 🖼️ Permission Galerie Photo

### Comportement
1. **Clic sur "Galerie"** : Demande native de permission photos
2. **Permission accordée** : La galerie s'ouvre
3. **Permission limitée (iOS)** : Accès partiel aux photos (acceptable)
4. **Permission refusée** : Retour silencieux à l'écran

### Messages Système
- **iOS** : "GCT Support souhaite accéder à vos photos"
- **Android** : "Autoriser GCT Support à accéder aux photos, contenus multimédias et fichiers sur votre appareil ?"

### Configuration
```xml
<!-- iOS (Info.plist) -->
<key>NSPhotoLibraryUsageDescription</key>
<string>Cette application a besoin d'accéder à la galerie photo pour sélectionner des images des problèmes techniques.</string>

<!-- Android (AndroidManifest.xml) -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

## 🔄 Gestion Intelligente des Permissions

### États des Permissions
- **`granted`** : Permission accordée ✅
- **`denied`** : Permission refusée, peut être redemandée 🔄
- **`permanentlyDenied`** : Permission refusée définitivement, ouverture des paramètres 🔧
- **`restricted`** : Permission restreinte par le système 🚫
- **`limited`** : Permission limitée (iOS photos) ⚠️

### Logique Implémentée
```dart
// Exemple pour le microphone
final micStatus = await Permission.microphone.status;

if (micStatus.isDenied || micStatus.isRestricted) {
  // Demande native de permission
  final permission = await Permission.microphone.request();
  if (permission != PermissionStatus.granted) {
    // Afficher message d'erreur
    return;
  }
}

if (micStatus.isPermanentlyDenied) {
  // Ouvrir les paramètres système
  await openAppSettings();
  return;
}
```

## 🎯 Avantages des Permissions Natives

### Expérience Utilisateur
- **Interface familière** : L'utilisateur reconnaît les dialogues système
- **Confiance accrue** : Les permissions natives inspirent plus confiance
- **Cohérence** : Même expérience que les autres applications
- **Accessibilité** : Support automatique des fonctionnalités d'accessibilité

### Technique
- **Moins de code** : Pas besoin de gérer des dialogues personnalisés
- **Maintenance réduite** : Le système gère les cas complexes
- **Conformité** : Respect des guidelines iOS et Android
- **Sécurité** : Impossible de contourner les permissions système

## 🛠️ Dépannage

### Si les permissions ne fonctionnent pas

1. **Vérifier les fichiers de configuration**
   - iOS : `ios/Runner/Info.plist`
   - Android : `android/app/src/main/AndroidManifest.xml`

2. **Nettoyer et reconstruire**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

3. **Réinitialiser les permissions**
   - iOS : Supprimer et réinstaller l'app
   - Android : Paramètres > Apps > GCT Support > Permissions

4. **Vérifier les logs**
   ```bash
   flutter logs
   ```

### Messages d'erreur courants
- **"Permission microphone requise"** : L'utilisateur a refusé la permission
- **"Service vocal non disponible"** : Problème d'initialisation du service
- **Retour silencieux** : Permission refusée pour caméra/galerie (comportement normal)

## 📋 Checklist de Test

### Test des Permissions
- [ ] Premier lancement : demandes natives s'affichent
- [ ] Permission accordée : fonctionnalité fonctionne
- [ ] Permission refusée : message d'erreur approprié
- [ ] Permission définitivement refusée : ouverture des paramètres
- [ ] Réaccorder permission : fonctionnalité fonctionne à nouveau

### Plateformes
- [ ] iOS Simulator
- [ ] iOS Device
- [ ] Android Emulator
- [ ] Android Device

### Fonctionnalités
- [ ] Reconnaissance vocale (tickets)
- [ ] Reconnaissance vocale (réponses)
- [ ] Prise de photo
- [ ] Sélection galerie
- [ ] Ouverture paramètres si refus définitif
