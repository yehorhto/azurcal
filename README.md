# AzurCal

🇫🇷 [Français](#français) · 🇬🇧 [English](#english)

---

## Français

**AzurCal** est une application Android qui affiche l'emploi du temps ADE de
l'Université Côte d'Azur de façon simple et rapide (le site de l'université
est lent et peu pratique sur téléphone).

> Application non officielle, faite par un étudiant. Elle n'est pas affiliée à
> l'Université Côte d'Azur.

### Fonctions
- Vue **Jour** et vue **Agenda** (semaine), avec « EN COURS », pauses déjeuner et trous dans la journée.
- Fonctionne **hors ligne** : la dernière copie téléchargée est affichée si le réseau est coupé.
- Couleurs des matières comme dans ADE, modifiables matière par matière.
- Mode sombre, français (par défaut) et anglais.

### Installer l'application
1. Sur ton téléphone, ouvre la page **[Releases](../../releases/latest)** de ce dépôt.
2. Télécharge le fichier **`app-release.apk`**.
3. Ouvre-le. Android demande d'autoriser « Installer des applications inconnues » pour ton navigateur ou ton gestionnaire de fichiers : accepte, puis installe.
4. Pour une mise à jour, installe simplement le nouvel APK par-dessus : tes réglages sont conservés.

### Première connexion
1. Lance l'application et appuie sur **Se connecter avec le compte universitaire**.
2. Connecte-toi sur la page de l'université. **Ton mot de passe est saisi sur le site de l'université : l'application ne le voit jamais et ne le stocke pas.**
3. L'application génère toute seule le lien de ton calendrier (« Export » → « Generate URL »). Cela prend quelques secondes et ne se fait qu'une fois.
4. Si l'export automatique échoue, appuie toi-même sur *Export* puis *Generate URL* : l'application récupère le lien.

Le lien peut cesser de fonctionner quand l'ADE passe à une nouvelle année : l'application affiche alors la dernière copie, et tu te reconnectes pour obtenir un nouveau lien.

> ⚠️ Le lien de ton calendrier est personnel. Ne le publie pas.

### Compiler soi-même
Il faut [Flutter](https://docs.flutter.dev/get-started/install) et le SDK Android.

```
flutter pub get
flutter analyze
flutter test
flutter run -d <id-du-téléphone>      # test sur téléphone
flutter build apk --release           # APK signé (voir ci-dessous)
```

Le fichier créé est `build/app/outputs/flutter-apk/app-release.apk`.

**Signature (pour le mainteneur).** La version « release » est signée avec une clé personnelle, qui n'est **jamais** dans le dépôt. Elle est lue dans `android/key.properties` (ignoré par Git) :

```
storePassword=...
keyPassword=...
keyAlias=azurcal
storeFile=C:/chemin/vers/azurcal-release.jks
```

Sans cette clé, la compilation « release » s'arrête. Sauvegarde la clé et son mot de passe : si elle est perdue, tout le monde doit désinstaller puis réinstaller l'application.

---

## English

**AzurCal** is an Android app that shows your Université Côte d'Azur ADE
timetable in a simple, fast way (the university website is slow and hard to
use on a phone).

> Unofficial app made by a student. Not affiliated with Université Côte d'Azur.

### Features
- **Day** view and **Agenda** (week) view, with a "NOW" marker, lunch breaks and gaps in the day.
- Works **offline**: the last downloaded copy is shown when there is no network.
- Subject colours like in ADE, changeable per subject.
- Dark mode, French (default) and English.

### Install the app
1. On your phone, open the **[Releases](../../releases/latest)** page of this repository.
2. Download the file **`app-release.apk`**.
3. Open it. Android asks you to allow "Install unknown apps" for your browser or file manager: allow it, then install.
4. To update, just install the new APK over the old one: your settings are kept.

### First login
1. Start the app and tap **Log in with university account**.
2. Log in on the university page. **You type your password on the university's own site: the app never sees it and never stores it.**
3. The app creates your calendar link by itself ("Export" → "Generate URL"). It takes a few seconds and happens only once.
4. If the automatic export fails, press *Export* then *Generate URL* yourself: the app picks the link up.

The link may stop working when ADE starts a new year: the app then shows the saved copy, and you log in again to get a new link.

> ⚠️ Your calendar link is personal. Do not share it.

### Build it yourself
You need [Flutter](https://docs.flutter.dev/get-started/install) and the Android SDK.

```
flutter pub get
flutter analyze
flutter test
flutter run -d <phone-id>             # test on a phone
flutter build apk --release           # signed APK (see below)
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`.

**Signing (for the maintainer).** The release build is signed with a personal key that is **never** in the repository. It is read from `android/key.properties` (ignored by Git):

```
storePassword=...
keyPassword=...
keyAlias=azurcal
storeFile=C:/path/to/azurcal-release.jks
```

Without this key the release build stops. Back up the key and its password: if it is lost, everyone has to uninstall and reinstall the app.
