#!/usr/bin/env bash
# Installatiehulp voor Abonnementenbeheer (YouTube).
# Gebruik: bash installeer.sh
# Werkt in Google Cloud Shell (elk systeem), en lokaal op Mac, Linux en
# Windows met WSL, als 'gcloud' (en liefst 'gh') geinstalleerd is.
# Opnieuw uitvoeren kan: wat al klaar is, wordt overgeslagen.
set -euo pipefail

BRON_EIGENAAR="henk-ai"
REPO="youtube-abonnementen"

kop()  { printf '\n\033[1m== %s\033[0m\n' "$1"; }
ok()   { printf '  OK  %s\n' "$1"; }
stopt(){ printf '\nGESTOPT: %s\n' "$1" >&2; exit 1; }
vraag(){ local a; read -r -p "$1" a || stopt "Geen invoer. Start met: bash installeer.sh"; printf '%s' "$a"; }
wacht(){ vraag "  Klaar? Druk op Enter. " >/dev/null; }

command -v gcloud >/dev/null 2>&1 || stopt "'gcloud' ontbreekt. Gebruik Google Cloud Shell: https://shell.cloud.google.com"

# ---------------------------------------------------------------- GitHub
kop "1/4  Eigen kopie op GitHub"
if command -v gh >/dev/null 2>&1; then
  gh auth status >/dev/null 2>&1 || gh auth login --hostname github.com --git-protocol https --web
  EIGENAAR=$(gh api user --jq .login)
  if [ "$EIGENAAR" = "$BRON_EIGENAAR" ]; then
    ok "Je bent de eigenaar, kopie niet nodig"
  elif gh api "repos/$EIGENAAR/$REPO" >/dev/null 2>&1; then
    ok "Kopie bestaat al: $EIGENAAR/$REPO"
  else
    gh repo fork "$BRON_EIGENAAR/$REPO" --clone=false
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      gh api "repos/$EIGENAAR/$REPO/branches/main" >/dev/null 2>&1 && break
      sleep 3
    done
    ok "Kopie gemaakt: $EIGENAAR/$REPO"
  fi
  if gh api "repos/$EIGENAAR/$REPO/pages" >/dev/null 2>&1; then
    ok "GitHub Pages staat al aan"
  elif gh api -X POST "repos/$EIGENAAR/$REPO/pages" -f 'source[branch]=main' -f 'source[path]=/' >/dev/null; then
    ok "GitHub Pages aangezet"
  else
    echo "  Pages aanzetten lukte niet. Doe het met de hand:"
    echo "  https://github.com/$EIGENAAR/$REPO/settings/pages  ->  Deploy from a branch, main, / (root), Save"
    wacht
  fi
else
  echo "  'gh' ontbreekt hier, dus dit deel doe je in de browser:"
  echo "  a. Maak een kopie:  https://github.com/$BRON_EIGENAAR/$REPO/fork"
  EIGENAAR=$(vraag "  b. Je GitHub-gebruikersnaam: ")
  [[ "$EIGENAAR" =~ ^[A-Za-z0-9-]+$ ]] || stopt "Dat is geen geldige GitHub-gebruikersnaam."
  echo "  c. Zet Pages aan:   https://github.com/$EIGENAAR/$REPO/settings/pages"
  echo "     Deploy from a branch, main, / (root), Save"
  wacht
fi
EIGENAAR=$(printf '%s' "$EIGENAAR" | tr '[:upper:]' '[:lower:]')
BRON="https://$EIGENAAR.github.io"
APP="$BRON/$REPO/"

# ---------------------------------------------------------------- Google
kop "2/4  Google Cloud-project"
ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>/dev/null || true)
if [ -z "$ACCOUNT" ]; then
  gcloud auth login
  ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format='value(account)')
fi
ok "Google-account: $ACCOUNT"
NIEUW="yt-abonnementen-$(printf '%05d' $((RANDOM * 3 % 100000)))"
echo "  Enter = nieuw project '$NIEUW'. Of typ de ID van een bestaand project."
PROJECT=$(vraag "  Project-ID: ")
PROJECT=${PROJECT:-$NIEUW}
if gcloud projects describe "$PROJECT" >/dev/null 2>&1; then
  ok "Bestaand project: $PROJECT"
elif [ "$PROJECT" = "$NIEUW" ]; then
  gcloud projects create "$PROJECT" --name="YouTube abonnementen" \
    || stopt "Project maken lukte niet. Open eerst eenmalig https://console.cloud.google.com en accepteer de voorwaarden."
  ok "Project gemaakt: $PROJECT"
else
  stopt "Project '$PROJECT' bestaat niet, of $ACCOUNT heeft er geen toegang toe."
fi
gcloud services enable youtube.googleapis.com --project="$PROJECT"
ok "YouTube Data API v3 staat aan"

# ---------------------------------------------------------------- Handwerk
kop "3/4  Toestemming en client-ID (kan Google alleen in de browser)"
cat <<TEKST

  A. Toestemmingsscherm
     https://console.cloud.google.com/auth/overview?project=$PROJECT
     Get started -> naam 'Abonnementenbeheer' -> Audience: External -> je e-mailadres

TEKST
wacht
cat <<TEKST

  B. Jezelf toelaten
     https://console.cloud.google.com/auth/audience?project=$PROJECT
     Test users -> Add users -> het Google-account van je YouTube-abonnementen

TEKST
wacht
cat <<TEKST

  C. Client-ID maken
     https://console.cloud.google.com/auth/clients/create?project=$PROJECT
     Application type:               Web application
     Authorized JavaScript origins:  $BRON
     Authorized redirect URIs:       leeg laten
     Create -> kopieer de Client ID (niet het client secret)

TEKST
while :; do
  CLIENT=$(vraag "  Plak de Client ID: ")
  CLIENT=$(printf '%s' "$CLIENT" | tr -d '[:space:]')
  [[ "$CLIENT" =~ ^[A-Za-z0-9_-]+\.apps\.googleusercontent\.com$ ]] && break
  echo "  Een Client ID eindigt op .apps.googleusercontent.com"
done

# ---------------------------------------------------------------- Klaar
kop "4/4  Klaar"
cat <<TEKST
  Open deze link een keer op elk apparaat. De client-ID wordt dan vanzelf ingevuld:

  ${APP}#client=$CLIENT

  Zie je een 404? GitHub is dan nog aan het publiceren. Wacht een paar minuten.

  Bewaar deze gegevens:
    App:        $APP
    Project-ID: $PROJECT
    Client-ID:  $CLIENT
TEKST
