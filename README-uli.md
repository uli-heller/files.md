Ulis Notizen zu "files.md"
==========================

Bauen
-----

```
go build -o "files-md-server-$(git describe --tags)" ./cmd/server
# Erzeugt "files-md-server-0.1" (= sauberes Bauen von einem Tag)
# oder "files-md-server-0.1-2-g3c0d4d0b" (= unsauberes Bauen einer Zwischenversion)
```

Upstream-Änderungen einbinden
-----------------------------

Ausgangspunkt: Letzte Version von "uli" ist ausgecheckt und sauber,
also bspw. keine nicht committete Dateien:

```
$ git status
Auf Branch main
Ihr Branch ist auf demselben Stand wie 'origin/main'.

nichts zu committen, Arbeitsverzeichnis unverändert
```

Für den nachfolgenden Ablauf
gibt es ein Hilfsskript [uli-rebase.sh](uli-rebase.sh): Übernimmt die Schritte, die mit "(*)" markiert sind!

Ablauf:

- (*) `git fetch --all` -> Änderungen an "upstream" werden üblicherweise angezeigt
- (*) Prüfen: Ist "upstream/main" in der aktuellen Version enthalten? `git merge-base --is-ancestor upstream/main HEAD`
  - (*) Ja, "upstream/main" ist enthalten -> kein Handlungsbedarf, ENDE
    ```
    $ git branch --contains upstream/main
    * main
    $ git merge-base --is-ancestor upstream/main HEAD && echo "Enthalten" || echo "Nicht enthalten"
    Enthalten
    ```
  - (*) Nein, "upstream/main" ist nicht enthalten -> weiter geht's!
    ```
    $ git branch --contains upstream/main
      main
    $ git merge-base --is-ancestor upstream/main HEAD && echo "Enthalten" || echo "Nicht enthalten"
    Nicht enthalten
    ```
- (*) Letzte Versionsnummer ermitteln:
  - `git describe --tags` -> 0.4-1-g539b7cb9 (eine Änderung seit der Versionsnummer)
  - `git describe --tags --abbrev=0` -> 0.4 (Versionsnummer)
- (*) Commit-Id der letzten Version ermitteln: `git rev-parse 0.4^{commit}` -> b42d367b8e091b30c04986de97f827c9decd44c6
- (*) Patch-Id der letzten Version ermitteln: `git show 0.4|git patch-id --stable|cut -d " " -f 1` -> fd2a90b7db893549b7ef244a1d53ca95f4473bec
- (*) Änderungen übernehmen nach "upstream/main": `git rebase upstream/main` -> idealerweise klappt das problemlos
- (*) Patch-Ids/Commit-Ids ermitteln: `git show upstream/main..HEAD|git patch-id --stable`
  ```
  52b664052982ca644e8533830bae5831d75b5b3c 27006f8c80d6c1eea98ffa4c1768feb6c22327f2
  3b072c283ff2716a7a1c377603c0f335c5028ffc ffaec7b77c5f2dd7e67512d16c1d397f4d31c3c2
  3f1b8e749bbe8ac3b2e7d222302ea74cbf5c3b5f 6b842ce6ec17d97d1cbaa0e5097c05beaf4b453c
  ...
  ```
- (*) Commit-Id zur Patch-Id ermitteln: Suchen nach "fd2a90b7db893549b7ef244a1d53ca95f4473bec" -> 39f16d8f73ac05535058762deacc2947cbff4eb8
- (*) Tag setzen: `git tag 0.4-rebased 39f16d8f73ac05535058762deacc2947cbff4eb8`
- Neuen Zweig und Tag hochschieben: `git push --force-with-lease; git push --tags`

Version veröffentlichen
-----------------------

Hilfsskript [uli-package.sh](uli-package.sh): Übernimmt die Schritte, die mit "(*)" markiert sind!

- Versionsnummer festlegen: 0.2
- Versionshistorie in README-uli.md erweitern
- Neuen Stand von README-uli.md in Git speichern: `git commit -m 0.2 README-uli.md"
- Git-Tag erzeugen: `git tag 0.2`
- Git-Tag an Github übertragen: `git push --tags`
- (*) Bauen: `go build -o "files-md-server-0.2/bin/files-md-server" ./cmd/server`
- (*) Web-Verzeichnis kopieren: `cp -a web files-md-server-0.2/web"
- (*) Verpacken: `tar -cf - files-md-server-0.2|xz -c9 >"files-md-server-0.2-$(uname|tr A-Z a-z)-$(uname -m).tar.xz"`
- (*) Virencheck
- (*) Signieren
- Release auf Github erzeugen
- Hochladen: files-md-server-0.2-linux-x86_64.tar.xz, files-md-server-0.2-linux-x86_64.tar.xz.virustotal.json, files-md-server-0.2-linux-x86_64.tar.xz.ssh-sig

Module aktualisieren
--------------------

"files.md" nutzt lokale Kopien aller
Go-Module. Sie liegen unterhalb von "vendor".

- Go-Version manuell anpassen:
  ```diff
  diff --git a/go.mod b/go.mod
  index 4f95b908..b15d5da4 100644
  --- a/go.mod
  +++ b/go.mod
  @@ -1,26 +1,25 @@
   module github.com/zakirullin/files.md
   
  -go 1.24
  +go 1.27.4
   
  ```
- Module aktualisieren: `go get -u ./...`
- Module aufräumen: `go mod tidy`
- "vendor"-Ordner aktualisieren:
  - `rm -rf vendor`
  - `go mod vendor`
  - `git add vendor`

### Unklarheit: Keine Änderungen sichtbar

#### Frage

Ich habe ein Go-Projekt mit Go-Modulen. ich speichere die in vendor. Ich habe dies ausgeführt:

```
35785  [2026-12-02 08:44:24] go get -u ./...
35786  [2026-12-02 08:44:38] go mod tidy
35787  [2026-12-02 08:44:46] rm -rf vendor
35789  [2026-12-02 08:44:55] go mod vendor
35790  [2026-12-02 08:45:01] git add vendor
35792  [2026-12-02 08:45:12] git diff
```

Ich sehe:

```diff
uli@ulicsl:~/git/forked/files.md$ git diff
diff --git a/go.mod b/go.mod
index b15d5da4..1e392a6e 100644
--- a/go.mod
+++ b/go.mod
@@ -11,7 +11,7 @@ require (
        github.com/spf13/afero v1.15.0
        github.com/stretchr/testify v1.8.4
        golang.org/x/crypto v0.59.0
-       golang.org/x/exp v0.0.0-20261124000051-d6646c509b6d
+       golang.org/x/exp v0.0.0-20261201173642-769317750722
        golang.org/x/text v0.44.0
 )

diff --git a/go.sum b/go.sum
index 7310de1f..0557a486 100644
--- a/go.sum
+++ b/go.sum
@@ -23,8 +23,8 @@ github.com/stretchr/testify v1.8.4 h1:CcVxjf3Q8PM0mHUKJCdn+eZZtm5yQwehR5yeSVQQcU
 github.com/stretchr/testify v1.8.4/go.mod h1:sz/lmYIOXD/1dqDmKjjqLyZ2RngseejIcXlSw2iwfAo=
 golang.org/x/crypto v0.59.0 h1:xS2jhqYbzNrpvkWP2YTDf4TJwBy3ykR03i8vFDxEc7c=
 golang.org/x/crypto v0.59.0/go.mod h1:veDyUwATGs3c+vN3VfTbzViMGXeTBk3WyhBOkn+F/4U=
-golang.org/x/exp v0.0.0-20261124000051-d6646c509b6d h1:GxW3ezPxBJFxB7GVPlqeQ6mi67zWQC5dFSzidYXJrV8=
-golang.org/x/exp v0.0.0-20261124000051-d6646c509b6d/go.mod h1:xeYMf2GfgE/gQmBtvdPsBN608YETsXuvoiEhaOxGg/w=
+golang.org/x/exp v0.0.0-20261201173642-769317750722 h1:VosQxzHsylmMUdAOvSmy86vLnKp0f828pM1YXo1mpy4=
+golang.org/x/exp v0.0.0-20261201173642-769317750722/go.mod h1:VuBSChp6hKKsNlZeim+zdYf6WqX/LiHrHn6IRHeBvM4=
 golang.org/x/net v0.63.0 h1:HCoTmNh9EpD1PpK8gBNFY4gcTY4N+KQEO8ylfIKqFJ0=
 golang.org/x/net v0.63.0/go.mod h1:15JLg3IX1bLjHK264EZQEbIpTiR/KVLuo9CTRWd0pig=
 golang.org/x/text v0.44.0 h1:YItdp/mQNGnsmrgpcdA5yQ3bnRxCfo/Tj/iByGW9GGo=
```

Warum hat sich die Versionsnummer bei exp geändert, der Ordner unterhalb von "vendor" enthält dafür aber keinerlei Änderung?

#### Antwort

Das liegt daran, wie go mod vendor arbeitet und was sich im Repository golang.org/x/exp tatsächlich geändert hat:

1. Nur genutzte Pakete werden kopiert: go mod vendor kopiert nicht das gesamte Repository golang.org/x/exp,
   sondern nur die konkreten Unterpakete (und deren Dateien), die dein Projekt direkt
   oder indirekt importiert (z. B. nur golang.org/x/exp/slices).
2. Änderung betraf ein anderes Paket: Das Repository golang.org/x/exp ist ein großes Sammel-Modul
   mit vielen unabhängigen Paketen. Der neue Commit (769317750722 vom 01.12.2026)
   hat vermutlich ein völlig anderes Paket (z. B. slog, trace oder rand) oder nur
   interne Dateien/Tests geändert – nicht aber das spezifische Unterpaket, das dein Code nutzt.
3. Git sieht keine Datei-Änderung: Da die kopierten .go-Dateien in
   deinem vendor/golang.org/x/exp/...-Unterordner byte-für-byte identisch geblieben sind,
   erkennt Git dort keinen Unterschied (`git add vendor` hat nichts zu stagen).
4. Hinweis zu git diff: Zusätzlich zeigt git diff ohne --staged (oder --cached) ohnehin
   nur ungestagte Änderungen an. Da du git add vendor bereits ausgeführt hast, wäre ein
   eventueller Diff in vendor/modules.txt (wo die neue Versionsnummer drinsteht!) nur
   über `git diff --staged` sichtbar.

Versionen und Änderungen
------------------------

### Unreleased

### 0.8

- Neue Änderungen von 'upstream' - fix move to file

### 0.7

- Neue Änderungen von 'upstream' - PWA-Icon

### 0.6

- uli-package.sh: Virencheck und Signierung, SBOM und Trivy-Checks
- uli-rebase.sh: Neues Skript
- Neue Änderungen von 'upstream'

### 0.5 - Fünfte Testversion

- Änderungen vom Upstream-Projekt bis 2026-12-01 aufgenommen

### 0.4 - Vierte Testversion

- Verzeichnis in TAR-Datei aufgenommen
- TAR-Datei umbenannt - heißt nun wie Server-Binary

### 0.3 - Dritte Testversion

- OS und ARCH in Dateinamen aufgenommen (files-md-0.3-linux-x86_64.tar.xz)
- Server-Binary nach "bin"

### 0.2 - Zweite Testversion

- Änderungen an der Handhabungsbeschreibung
- Neues Skript: uli-package.sh

### 0.1 - Erste Testversion

Dies ist eine erste Testversion!
