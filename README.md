# GCT Support - Application de Support IT

Une application Flutter pour la gestion des tickets de support IT dans l'organisation GCT avec intégration de l'API Gemini pour les réponses automatiques.

## 🏢 Structure Organisationnelle

L'application supporte la hiérarchie organisationnelle suivante :

### Directions (Niveau 1)
- **Direction Technique**
- **Direction Administrative**
- **Direction Informatique**
- **Direction Financière**

### Services sous Direction Financière (Niveau 2)
- **Service Comptabilité Générale**
- **Service Comptabilité Analytique**
- **Service Trésorerie**

### Sous-services (Niveau 3)
#### Sous Comptabilité Générale :
- B.S.F
- DCDCIMPUTATION
- Gestion d'Immobilisation

#### Sous Trésorerie :
- Règlement Fournisseur
- Gestion de la Trésorerie

## 🚀 Fonctionnalités

### ✅ Implémentées
- **Authentification** : Inscription et connexion avec sélection de département et rôle
- **Gestion des utilisateurs** : Employés et chefs de département
- **Base de données SQLite** : Structure complète avec hiérarchie organisationnelle
- **Interface utilisateur** : Design français élégant et responsive
- **Navigation** : Tableau de bord, tickets, profil
- **Intégration Gemini** : Service configuré pour réponses automatiques

### 🔄 En cours de développement
- **Système de réponses** : Affichage des réponses Gemini et des chefs
- **Gestion complète des tickets** : Création, visualisation, filtrage
- **Gestion de profil** : Interface de modification des informations utilisateur

## 🛠️ Technologies Utilisées

- **Flutter** : Framework de développement mobile
- **SQLite** : Base de données locale
- **Gemini API** : Intelligence artificielle pour réponses automatiques
- **Material Design 3** : Interface utilisateur moderne

## 📦 Dépendances

```yaml
dependencies:
  flutter: sdk
  sqflite: ^2.3.0
  shared_preferences: ^2.2.2
  http: ^1.1.0
  crypto: ^3.0.3
  intl: ^0.20.2
  google_generative_ai: ^0.2.2
  flutter_localizations: sdk
```

## 🔧 Installation et Configuration

### Prérequis
- Flutter SDK (>=3.10.0)
- Dart SDK (>=3.0.0)

### Installation
1. Cloner le projet
2. Installer les dépendances :
   ```bash
   flutter pub get
   ```

### Configuration Gemini API
1. Obtenir une clé API Gemini
2. Remplacer `YOUR_GEMINI_API_KEY_HERE` dans `lib/services/gemini_service.dart`

### Lancement
```bash
flutter run
```

## 📱 Utilisation

### Pour les Employés
1. **Inscription** : Créer un compte en sélectionnant son département
2. **Connexion** : Se connecter avec email/mot de passe
3. **Créer un ticket** : Décrire le problème avec priorité
4. **Suivre les tickets** : Voir l'état et les réponses

### Pour les Chefs
1. **Gestion des tickets** : Voir tous les tickets du département
2. **Réponses** : Répondre aux tickets avec solutions personnalisées
3. **Statistiques** : Suivre les performances du support

## 🎨 Design

L'application utilise un thème français élégant avec :
- **Couleur principale** : Bleu (#1976D2)
- **Interface** : Material Design 3
- **Langue** : Français
- **Navigation** : Bottom navigation avec 3 onglets

## 🗃️ Structure de la Base de Données

### Tables
- **departments** : Hiérarchie organisationnelle
- **users** : Utilisateurs avec rôles
- **tickets** : Tickets de support
- **responses** : Réponses (Gemini + Chefs)

## 🔐 Sécurité

- **Mots de passe** : Hashage SHA-256
- **Sessions** : Gestion sécurisée avec SharedPreferences
- **Validation** : Contrôles côté client et base de données

## 📄 Licence

Ce projet est développé pour l'organisation GCT.

## 🤝 Contribution

Pour contribuer au projet :
1. Créer une branche feature
2. Implémenter les changements
3. Tester l'application
4. Soumettre une pull request

## 📞 Support

Pour toute question ou problème, contacter l'équipe de développement GCT.
