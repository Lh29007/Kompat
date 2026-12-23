# 👋 Bienvenue sur Kompat !

**Kompat 1.0.0, c'est ProtonCLI qui grandit et prend un nouveau nom.**  
Un outil en ligne de commande pour gérer GE-Proton, les Steam Linux Runtimes et tes jeux Windows sous Linux, sans avoir besoin de lancer le client Steam à chaque fois.

L'idée est simple : te laisser gérer tes runtimes, tes préfixes Wine et tes sauvegardes depuis le terminal, sans installation compliquée ni droits administrateur.

> Kompat est **ProtonCLI v1**. Seul le nom du projet et la commande changent : les anciens dossiers de données et de configuration sont conservés pour ne pas casser les installations existantes.

## ✨ Ce que Kompat sait faire

- 🚀 Initialiser l'environnement avec une seule commande : `kompat init`.
- 🎮 Installer et mettre à jour GE-Proton dans son propre dossier.
- 📦 Télécharger les archives avec `aria2c` si disponible, sinon avec `curl` (reprise et nouvelles tentatives incluses).
- 🔎 Vérifier les archives et leur empreinte SHA-256 lorsque GitHub la fournit.
- 🧰 Installer Steam Linux Runtime 4 directement depuis l'archive officielle de Valve.
- 🧭 Détecter les runtimes déjà installés par Steam : Runtime 4, Sniper, Soldier et Scout.
- 📦 Utiliser Pressure-Vessel quand un lanceur compatible est disponible, avec un repli direct vers Proton clairement signalé.
- 💾 Sauvegarder les anciens runtimes avant leur remplacement.
- 🗂️ Gérer plusieurs versions de Proton et choisir celle utilisée par chaque jeu.
- 🧪 Créer, sauvegarder, restaurer et gérer des préfixes Wine séparés par jeu.
- 🩺 Diagnostiquer les dépendances, Vulkan, le matériel graphique et les runtimes.
- 📝 Conserver des journaux de lancement horodatés.
- 🔐 Fonctionner sans root, avec une installation utilisateur.

Kompat n'est pas affilié à Valve.

## 🐧 Prérequis

- Une distribution Linux.
- `sh` et les utilitaires d'archives habituels.
- `curl`, `python3` et `tar` pour installer GE-Proton.
- `curl`, `xz` et `sha256sum` pour installer Steam Linux Runtime 4.
- En option : `aria2c`, `lspci`, `vulkaninfo` et le client Steam.

Kompat télécharge Runtime 4 depuis le dépôt public de Valve, vérifie son SHA-256 publié puis l'installe dans son espace privé. Les demandes d'installation de Runtime 3 et Runtime 2 passent par un client Steam déjà installé. Les runtimes gérés par Steam sont détectés, mais Kompat ne les modifie pas.

## 📥 Installation

### Installation rapide avec curl

Pas besoin de cloner le dépôt : cette commande récupère le script d'installation du projet et l'exécute.

```sh
curl -fsSL https://raw.githubusercontent.com/Lh29007/Kompat/main/install.sh | sh
```

Le script télécharge automatiquement le binaire `kompat`, vérifie sa syntaxe puis l'installe dans `~/.local/bin` par défaut. Il supprime aussi l'ancien exécutable `proton-cli` de ce même dossier s'il existe.

### Installation depuis le dépôt

Tu préfères garder une copie du projet sous la main ? Aucun souci :

```sh
git clone https://github.com/Lh29007/Kompat.git
cd Kompat
sh install.sh
```

Tu peux personnaliser le dossier d'installation avec `KOMPAT_INSTALL_DIR`. L'ancien nom de variable `PROTONCLI_INSTALL_DIR` reste accepté pour compatibilité.

Si `~/.local/bin` n'est pas dans ton `PATH`, ajoute-le à ton profil shell comme indiqué par le script, puis recharge ton terminal.

## 🚦 Premier démarrage

Une fois Kompat installé, lance simplement :

```sh
kompat init
```

Cette commande prépare les dossiers, installe la dernière version compatible de GE-Proton, récupère Steam Linux Runtime 4 dans le dossier privé de Kompat et définit GE-Proton comme runtime par défaut. Elle ne démarre pas Steam.

## 🎮 En pratique

Enregistrer un jeu puis le lancer :

```sh
kompat game add portal2 "$HOME/Games/Portal 2/portal2.exe"
kompat game launch portal2
```

Mettre GE-Proton à jour :

```sh
kompat update --runtime
```

Quand une mise à jour remplace le runtime actuel, Kompat crée une sauvegarde compressée de l'ancienne version.

## 🧩 Gérer les runtimes

```sh
kompat runtime list
kompat runtime default
kompat runtime steam list
kompat runtime steam install 4
kompat runtime versions
```

- Runtime 4 peut être installé directement depuis l'archive officielle de Valve.
- Les demandes d'installation de Runtime 3 et Runtime 2 sont transmises au client Steam.
- Les installations Steam existantes de Runtime 4, Sniper, Soldier et Scout sont détectées automatiquement.
- GE-Proton 11 et versions ultérieures ciblent Runtime 4 ; GE-Proton 8 à 10 ciblent Sniper ; GE-Proton 5 à 7 ciblent Soldier.

Kompat privilégie le lanceur Pressure-Vessel correspondant lorsqu'il est disponible. Sinon, il indique qu'il passe au lancement direct de Proton. Attention : ce lancement direct n'offre pas le même isolement que Pressure-Vessel.

Restaurer un runtime depuis une archive :

```sh
kompat runtime restore /chemin/vers/archive.tar.gz
```

## 💾 Préfixes et sauvegardes

Sauvegarder le préfixe d'un jeu :

```sh
kompat prefix backup portal2
```

Restaurer une sauvegarde :

```sh
kompat prefix restore portal2 /chemin/vers/backup.tar.gz --yes
```

La réinitialisation, la suppression et la restauration d'un préfixe peuvent remplacer des données. Kompat demande donc une confirmation explicite avec `--yes` pour ces opérations.

## 🩺 Diagnostic

Un souci de dépendance ou de runtime ? Commence par :

```sh
kompat doctor
```

Le rapport examine les dépendances, le matériel graphique, Vulkan, les Steam Runtimes détectés, les runtimes Proton gérés et l'espace disque disponible. Les journaux de lancement sont conservés dans le dossier de données de Kompat.

## 📁 Où sont stockées les données ?

Kompat respecte les variables XDG. Les anciens noms de dossiers sont volontairement conservés pour faciliter la transition depuis ProtonCLI.

| Contenu | Emplacement par défaut |
| --- | --- |
| GE-Proton, Runtime 4 géré, jeux, préfixes, journaux, cache et sauvegardes | `~/.local/share/proton-cli/` |
| Configuration | `~/.config/proton-cli/` |
| Sélection du runtime par défaut | `~/.config/proton-cli/default-runtime` |

Si `XDG_DATA_HOME` ou `XDG_CONFIG_HOME` est défini, Kompat utilise ces emplacements à la place.

## 🧪 Lancer les tests

Depuis la racine du dépôt :

```sh
sh -n kompat
sh -n install.sh
sh tests/test-cli.sh
```

## ⚠️ À savoir

- L'installation autonome ne provisionne actuellement que Steam Linux Runtime 4.
- Runtime 4 nécessite l'accès au dépôt public de Valve ainsi que `curl`, `xz` et `sha256sum`.
- Installer Runtime 3 ou Runtime 2 nécessite le client Steam.
- Pressure-Vessel dépend aussi de la prise en charge des user namespaces et de la configuration de l'hôte.
- Le lancement direct de Proton n'est pas équivalent à l'isolation de Pressure-Vessel.
- La vérification SHA-256 de GE-Proton n'est possible que si l'API GitHub fournit le condensat de l'archive.
- Un diagnostic Vulkan ne garantit pas la compatibilité de chaque jeu. La compatibilité anti-triche dépend du jeu.

## 📜 Licence

MIT

---

Merci d'essayer Kompat ! Les retours, idées et contributions sont les bienvenus. 💙
