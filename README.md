# NovaStream Windows — version 1.0

Lecteur IPTV personnel pour Windows 10/11 x64, adapté aux grands écrans.
Basé sur la branche Flutter multiplateforme d'Another IPTV Player (MIT),
avec l'identité de NovaStream. Aucun abonnement NovaStream, aucune publicité
intégrée à l'application, aucune playlist ou chaîne fournie.

## Fonctions

- Plusieurs playlists Xtream Codes (serveur, identifiant, mot de passe) ou M3U (URL/fichier).
- TV en direct, films, séries, catégories, recherche, favoris et historique.
- Reprise des vidéos via la base locale, lecture Media Kit/MPV, choix des pistes
  audio et sous-titres lorsque disponibles, plein écran.
- Navigation latérale sur les grands écrans, thème sombre bleu, interface française.
- Bouton Programme TV dans le lecteur TV Xtream : les prochains programmes
  fournis par le serveur (API get_short_epg). Pas de grille EPG complète ni de guide M3U.
- Téléchargement local des films/épisodes en fichier HTTP(S) direct (MP4, MKV…)
  lorsque l'accès et les droits le permettent. Pas de capture du direct,
  pas de téléchargement de flux HLS/DASH, pas de contournement de protections.
  Un fournisseur limitant les connexions simultanées peut refuser le téléchargement
  pendant la lecture. Les téléchargements sont enregistrés dans le dossier
  de données de l'application et accessibles depuis le menu Téléchargements.
- Aucune synchronisation avec iOS : ajouter à nouveau sa playlist sur Windows.

Seuls les contenus auxquels tu es autorisé à accéder doivent être utilisés.
Le code d'activation propriétaire d'Iron TV Max seul n'est pas compatible.
L'application n'ajoute pas de publicité, mais les éventuelles publicités
intégrées aux chaînes et aux flux eux-mêmes restent présentes.

## Construire sans installer Flutter (GitHub Desktop + GitHub Actions)

1. Extraire entièrement le ZIP du projet. Dans le dossier NovaStream_Windows,
   tu dois voir notamment lib, windows, pubspec.yaml et .github.
2. Dans GitHub Desktop, faire File > Add Local Repository, choisir exactement ce
   dossier, puis créer un dépôt Git lorsque demandé. Vérifier que tous les fichiers
   du projet et le dossier .github font partie du dépôt (ne pas créer un dossier vide
   imbriqué). Faire le commit initial si nécessaire.
3. Publish repository : garder le dépôt privé si souhaité. Un dépôt privé est soumis
   au quota de minutes GitHub Actions ; les exécutions standard des dépôts publics
   sont gratuites. Ne jamais publier les identifiants de playlist. Vérifier le quota
   et les éventuels frais avant une exécution privée.
4. Sur GitHub, ouvrir Actions > NovaStream - Build Windows x64. Le premier push sur
   main lance la compilation. Si nécessaire, sélectionner Run workflow sur main.
5. Une fois la coche verte affichée, ouvrir Summary, en bas Artifacts :
   - NovaStream-Windows-Setup : ZIP avec l'installateur, si l'étape NSIS a réussi.
   - NovaStream-Windows-x64 : ZIP portable complet (à extraire intégralement).
   - NovaStream-Windows-Build-Log : journal technique, si disponible.
6. Extraire le ZIP d'installation ou portable, puis lancer
   NovaStream-Windows-Setup.exe ou NovaStream.exe. La version portable nécessite
   les DLL et le dossier data à côté du fichier exe.

L'installateur est sans signature Authenticode commerciale et peut afficher
un avertissement d'éditeur inconnu. Vérifier la provenance du fichier sur son
propre dépôt GitHub. Ne pas désactiver son antivirus.
Si le runtime C++ manque, utiliser le redistribuable x64 officiel Microsoft :
https://aka.ms/vs/17/release/vc_redist.x64.exe

## Compiler directement sur un PC Windows

Prérequis : Flutter 3.35.7, Git, Visual Studio 2022 avec workload
« Développement Desktop en C++ », Windows SDK, et espace disque suffisant.
Dans PowerShell depuis ce projet :

```powershell
flutter config --enable-windows-desktop
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test test/novastream_test.dart
.\scripts\build-windows.ps1
```

Le dossier output/portable contient les fichiers exécutables.
Facultatif : avec NSIS installé, exécuter .\scripts\build-installer.ps1.

## État de validation

Le projet a été adapté depuis la base Flutter fournie et contrôlé statiquement.
Il n'a pas encore été compilé, installé ou testé sur un système Windows.
Le workflow réalise la compilation et les tests des utilitaires de téléchargement.
Après compilation, tester la connexion Xtream/M3U, le lecteur, le guide,
les téléchargements et la reprise avec une source autorisée.

Voir LICENSE et NOTICE.md pour les crédits.
