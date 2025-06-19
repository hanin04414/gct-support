# Configuration de l'Application GCT Support

## 🔑 Configuration de l'API Gemini

Pour activer les réponses automatiques avec l'IA Gemini, suivez ces étapes :

## 📱 Nouvelles Fonctionnalités Avancées

L'application GCT Support inclut maintenant des fonctionnalités avancées :

### 1. Obtenir une clé API Gemini

1. Rendez-vous sur [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Connectez-vous avec votre compte Google
3. Cliquez sur "Create API Key"
4. Copiez la clé générée

### 2. Configurer la clé dans l'application

1. Ouvrez le fichier `lib/services/gemini_service.dart`
2. Trouvez la ligne :
   ```dart
   static const String _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
   ```
3. Remplacez `YOUR_GEMINI_API_KEY_HERE` par votre vraie clé API :
   ```dart
   static const String _apiKey = 'votre_cle_api_ici';
   ```

### 3. Test de l'intégration

1. Lancez l'application
2. Créez un compte utilisateur
3. Créez un nouveau ticket
4. Vérifiez qu'une réponse automatique Gemini est générée

## 🚀 Lancement de l'Application

### Prérequis
- Flutter SDK (>=3.10.0)
- Dart SDK (>=3.0.0)
- Un émulateur Android/iOS ou un appareil physique

### Installation
```bash
# Naviguer vers le dossier du projet
cd gct_support

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run
```

### Compilation pour production
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## 📱 Utilisation de l'Application

### Premier lancement
1. **Inscription** : Créez un compte en sélectionnant votre département
2. **Connexion** : Utilisez vos identifiants pour vous connecter

### Pour les Employés
1. **Créer un ticket** :
   - Décrivez votre problème avec le niveau de priorité
   - **🆕 Ajoutez une photo** du problème (galerie ou caméra)
   - **🆕 Utilisez la saisie vocale** pour dicter la description
2. **Suivre les tickets** : Consultez l'état et les réponses à vos tickets
3. **Consulter les guides** : **🆕 Accédez aux documents PDF** de votre département
4. **Profil** : Gérez vos informations personnelles

### Pour les Chefs de Département
1. **Gérer les tickets** :
   - Voir tous les tickets de votre département avec images
   - **🆕 Répondre avec saisie vocale** pour plus de rapidité
2. **Changer le statut** : Marquer les tickets comme résolus ou fermés
3. **Gestion des guides** :
   - **🆕 Ajouter des documents PDF** pour le département
   - **🆕 Organiser les guides** par catégories
   - **🆕 Supprimer les documents** obsolètes
4. **Statistiques** : Voir les métriques de votre département

## 🆕 Nouvelles Fonctionnalités Détaillées

### 📸 Support d'Images pour Tickets
- **Upload depuis la galerie** : Sélectionnez une image existante
- **Prise de photo** : Utilisez la caméra pour capturer le problème
- **Affichage optimisé** : Les chefs voient les images dans les détails du ticket
- **Compression automatique** : Images optimisées pour économiser l'espace

### 🎤 Reconnaissance Vocale et TTS
- **Saisie vocale** : Dictez les descriptions de tickets et réponses
- **Reconnaissance en français** : Optimisé pour la langue française
- **Feedback visuel** : Indicateur d'écoute en temps réel
- **Conversion automatique** : Parole convertie en texte instantanément

### 📚 Système de Guides PDF
- **Gestion par département** : Documents organisés par hiérarchie
- **Recherche avancée** : Trouvez rapidement les guides par nom
- **Accès hiérarchique** : Employés voient les guides de leur département
- **Gestion chef** : Ajout/suppression de documents par les chefs
- **Visualiseur intégré** : Lecture PDF directement dans l'app
- **Statistiques** : Suivi de l'utilisation des documents

## 🗃️ Structure de la Base de Données

L'application utilise SQLite avec les tables suivantes :

### `departments`
- Hiérarchie organisationnelle complète
- Support des niveaux : Direction → Service → Sous-service

### `users`
- Informations utilisateur avec rôles (employé/chef)
- Liaison avec les départements

### `tickets`
- Tickets de support avec priorités et statuts
- Liaison avec utilisateurs et départements

### `responses`
- Réponses aux tickets (Gemini + Chefs)
- Horodatage et type de réponse

## 🔧 Dépannage

### Problèmes courants

#### L'API Gemini ne fonctionne pas
- Vérifiez que la clé API est correctement configurée
- Assurez-vous d'avoir une connexion internet
- Vérifiez les quotas de votre compte Google AI

#### Erreurs de compilation
```bash
# Nettoyer le cache
flutter clean
flutter pub get

# Vérifier la configuration
flutter doctor
```

#### Base de données corrompue
- Supprimez l'application et réinstallez-la
- Les données seront réinitialisées avec la structure organisationnelle

### Logs de débogage
Pour activer les logs détaillés :
```bash
flutter run --verbose
```

## 📞 Support Technique

Pour toute question ou problème :
1. Vérifiez cette documentation
2. Consultez les logs d'erreur
3. Contactez l'équipe de développement GCT

## 🔄 Mises à jour

### Mise à jour des dépendances
```bash
flutter pub upgrade
```

### Mise à jour de Flutter
```bash
flutter upgrade
```

## 🛡️ Sécurité

- Les mots de passe sont hashés avec SHA-256
- Les sessions sont gérées de manière sécurisée
- Aucune donnée sensible n'est stockée en clair

## 📋 Fonctionnalités Avancées

### Filtrage des tickets
- Par date de création
- Par statut (ouvert, en cours, résolu, fermé)
- Par département (pour les chefs)

### Notifications
- Réponses automatiques Gemini instantanées
- Notifications pour les nouvelles réponses des chefs

### Statistiques
- Nombre total de tickets par département
- Répartition par statut
- Métriques de performance (pour les chefs)
