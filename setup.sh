#!/usr/bin/env bash
# Assistant d'installation de Hermes Agent chez un client (macOS, et Linux pour l'option serveur).
# À lancer depuis la racine du repo, après git clone : ./setup.sh
# Procédures appliquées : 02-installation/*.md et 04-configuration-metier/*.md.
# Détail de chaque étape : 02-installation/assistant-terminal.md
# Compatible bash 3.2 (bash fourni avec macOS).

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

VERSION_ASSISTANT="1.0.0"
TOTAL=9
SIMULATION=0
OUI=0
MODE="defaut"
ETAPE_DEMANDEE=""
RECOMMENCER=0
LAST_RC=0
ANSWER=""
CHOICE=""
STEP_STATUS="fait"

URL_INSTALL="https://hermes-agent.nousresearch.com/install.sh"
URL_DOC="https://hermes-agent.nousresearch.com/docs"

TITRES=(
  ""
  "Vérifications préalables"
  "Disposition matérielle"
  "Installation de Hermes"
  "Fournisseur et modèle d'IA"
  "Telegram"
  "Démarrage automatique et mise en veille"
  "Profil et mémoire du client"
  "Installation des skills"
  "Vérification finale et rapport"
)

# ---------------------------------------------------------------------------
# Affichage et journal
# ---------------------------------------------------------------------------

if [ -t 1 ]; then
  C_GRAS=$'\033[1m'; C_VERT=$'\033[32m'; C_JAUNE=$'\033[33m'; C_ROUGE=$'\033[31m'; C_BLEU=$'\033[36m'; C_FIN=$'\033[0m'
else
  C_GRAS=""; C_VERT=""; C_JAUNE=""; C_ROUGE=""; C_BLEU=""; C_FIN=""
fi

say()  { printf '%s\n' "$*"; }
ok()   { printf '%s[ok]%s %s\n' "$C_VERT" "$C_FIN" "$*"; }
warn() { printf '%s[attention]%s %s\n' "$C_JAUNE" "$C_FIN" "$*"; }
err()  { printf '%s[erreur]%s %s\n' "$C_ROUGE" "$C_FIN" "$*" >&2; }
titre() { printf '\n%s%s%s\n' "$C_GRAS" "$*" "$C_FIN"; }

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# Le journal ne contient jamais de secret : seulement les étapes, les commandes et leurs codes retour.
log() {
  printf '%s %s%s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$( [ "$SIMULATION" -eq 1 ] && printf '[simulation] ' )" "$*" >> "$LOG_FILE"
}

usage() {
  cat <<'EOF'
Assistant d'installation de Hermes Agent (Mac, et serveur Linux).

Utilisation : ./setup.sh [options]

  (sans option)     Démarre à l'étape 1, ou propose de reprendre si une installation est en cours.
  --reprendre       Reprend à la première étape non terminée.
  --etape N         Démarre à l'étape N (1 à 9), puis continue.
  --liste           Affiche les étapes et leur état, sans rien lancer.
  --simulation      Affiche chaque commande sans l'exécuter (répétition de la journée).
  --oui             Répond par défaut à toutes les questions (seulement avec --simulation).
  --recommencer     Efface l'état enregistré et repart de l'étape 1.
  --aide            Affiche cette aide.

Variables utilisées avec --oui (facultatives) :
  SETUP_DISPOSITION (1 à 4), SETUP_FOURNISSEUR (1 à 3), SETUP_TELEGRAM_IDS,
  SETUP_NOM, SETUP_ENTREPRISE, SETUP_METIER, SETUP_TON, SETUP_LANGUE,
  SETUP_CLIENT (dossier dans clients/), SETUP_SKILLS ("tout", "aucun" ou "1,3").

Fichiers locaux (ignorés par git) : .setup-state, setup.log, rapport-installation-*.md
EOF
}

# ---------------------------------------------------------------------------
# Options
# ---------------------------------------------------------------------------

while [ $# -gt 0 ]; do
  case "$1" in
    --simulation) SIMULATION=1 ;;
    --oui) OUI=1 ;;
    --reprendre) MODE="reprendre" ;;
    --liste) MODE="liste" ;;
    --recommencer) RECOMMENCER=1 ;;
    --etape)
      if [ $# -lt 2 ]; then err "--etape demande un numéro (1 à $TOTAL)."; exit 2; fi
      MODE="etape"; ETAPE_DEMANDEE="$2"; shift ;;
    --etape=*) MODE="etape"; ETAPE_DEMANDEE="${1#--etape=}" ;;
    -h|--aide|--help) usage; exit 0 ;;
    *) err "Option inconnue : $1"; usage; exit 2 ;;
  esac
  shift
done

if [ "$MODE" = "etape" ]; then
  case "$ETAPE_DEMANDEE" in
    [1-9]) ;;
    *) err "Numéro d'étape invalide : $ETAPE_DEMANDEE (1 à $TOTAL)."; exit 2 ;;
  esac
fi

if [ "$OUI" -eq 1 ] && [ "$SIMULATION" -eq 0 ]; then
  err "--oui n'est accepté qu'avec --simulation. Une vraie installation se fait avec le client, question par question."
  exit 2
fi

if [ "$SIMULATION" -eq 1 ]; then
  STATE_FILE="$REPO_DIR/.setup-state-simulation"
else
  STATE_FILE="$REPO_DIR/.setup-state"
fi
LOG_FILE="$REPO_DIR/setup.log"
TMP_DIR="$REPO_DIR/.setup-tmp"

# La commande hermes est installée dans ~/.local/bin (doc « Installation »). On l'ajoute au PATH
# de ce script uniquement, pour pouvoir l'appeler juste après l'installation.
export PATH="$HOME/.local/bin:$PATH"

# ---------------------------------------------------------------------------
# État (reprise). Jamais de secret dans ce fichier.
# ---------------------------------------------------------------------------

state_get() {
  if [ ! -f "$STATE_FILE" ]; then return 0; fi
  awk -v k="$1" 'index($0, k "=") == 1 { v = substr($0, length(k) + 2) } END { printf "%s", v }' "$STATE_FILE"
}

state_set() {
  local k="$1" v tmp
  v="$(printf '%s' "$2" | tr '\n\r' '  ')"
  tmp="$STATE_FILE.tmp"
  {
    if [ -f "$STATE_FILE" ]; then grep -v "^$k=" "$STATE_FILE" || true; fi
    printf '%s=%s\n' "$k" "$v"
  } > "$tmp"
  mv "$tmp" "$STATE_FILE"
}

# defaut_etat CLE "valeur si absente"
defaut_etat() {
  local v
  v="$(state_get "$1")"
  printf '%s' "${v:-$2}"
}

statut_etape() {
  local s
  s="$(state_get "etape_$1")"
  case "$s" in
    fait) printf 'terminée' ;;
    passee) printf 'passée' ;;
    a_reprendre) printf 'à reprendre' ;;
    "") printf 'à faire' ;;
    *) printf '%s' "$s" ;;
  esac
}

afficher_liste() {
  titre "Étapes de l'installation"
  local i
  i=1
  while [ "$i" -le "$TOTAL" ]; do
    printf '  %d. %s : %s\n' "$i" "${TITRES[$i]}" "$(statut_etape "$i")"
    i=$((i + 1))
  done
  say ""
  say "Fichier d'état : $(basename "$STATE_FILE")"
}

premiere_etape_a_faire() {
  local i s
  i=1
  while [ "$i" -le "$TOTAL" ]; do
    s="$(state_get "etape_$i")"
    if [ "$s" != "fait" ] && [ "$s" != "passee" ]; then printf '%d' "$i"; return 0; fi
    i=$((i + 1))
  done
  printf '%d' $((TOTAL + 1))
}

# ---------------------------------------------------------------------------
# Questions
# ---------------------------------------------------------------------------

# ask_yn "Question" o|n : code 0 pour oui, 1 pour non.
ask_yn() {
  local q="$1" def="${2:-o}" rep hint
  if [ "$def" = "o" ]; then hint="[O/n]"; else hint="[o/N]"; fi
  if [ "$OUI" -eq 1 ]; then
    say "$q $hint -> $def (réponse par défaut)"
    [ "$def" = "o" ]
    return
  fi
  while true; do
    printf '%s %s ' "$q" "$hint"
    if ! IFS= read -r rep; then rep=""; say ""; fi
    rep="$(lower "$rep")"
    case "$rep" in
      "") [ "$def" = "o" ]; return ;;
      o|oui|y|yes) return 0 ;;
      n|non|no) return 1 ;;
      *) say "Répondez o (oui) ou n (non)." ;;
    esac
  done
}

# ask_text "Question" "valeur par défaut" "VARIABLE_ENV" : résultat dans ANSWER.
ask_text() {
  local q="$1" def="${2:-}" envvar="${3:-}" envval=""
  if [ -n "$envvar" ]; then envval="$(eval "printf '%s' \"\${$envvar:-}\"")"; fi
  if [ -n "$envval" ]; then def="$envval"; fi
  if [ "$OUI" -eq 1 ]; then
    ANSWER="$def"
    say "$q -> $ANSWER (réponse par défaut)"
    return 0
  fi
  if [ -n "$def" ]; then printf '%s [%s] : ' "$q" "$def"; else printf '%s : ' "$q"; fi
  if ! IFS= read -r ANSWER; then ANSWER=""; say ""; fi
  if [ -z "$ANSWER" ]; then ANSWER="$def"; fi
}

# ask_choice "Question" défaut "VARIABLE_ENV" "option 1" "option 2" ... : numéro dans CHOICE.
ask_choice() {
  local q="$1" def="$2" envvar="$3" n i rep envval=""
  shift 3
  n=$#
  if [ -n "$envvar" ]; then envval="$(eval "printf '%s' \"\${$envvar:-}\"")"; fi
  if [ -n "$envval" ]; then def="$envval"; fi
  say "$q"
  i=1
  for opt in "$@"; do
    printf '  %d) %s\n' "$i" "$opt"
    i=$((i + 1))
  done
  if [ "$OUI" -eq 1 ]; then
    CHOICE="$def"
    say "Choix -> $CHOICE (réponse par défaut)"
    return 0
  fi
  while true; do
    printf 'Votre choix [%s] : ' "$def"
    if ! IFS= read -r rep; then rep=""; say ""; fi
    if [ -z "$rep" ]; then rep="$def"; fi
    case "$rep" in
      *[!0-9]*) say "Tapez un numéro entre 1 et $n." ;;
      *)
        if [ "$rep" -ge 1 ] && [ "$rep" -le "$n" ]; then CHOICE="$rep"; return 0; fi
        say "Tapez un numéro entre 1 et $n." ;;
    esac
  done
}

pause_lecture() {
  if [ "$OUI" -eq 1 ]; then return 0; fi
  printf '%s' "Appuyez sur Entrée pour continuer. "
  IFS= read -r _ || true
}

# ---------------------------------------------------------------------------
# Exécution des commandes
# LAST_RC : 0 exécutée avec succès, 1 ou plus échec, 2 passée, 3 simulée.
# ---------------------------------------------------------------------------

# affiche_cmd arg... : commande lisible, arguments avec espaces entre guillemets.
affiche_cmd() {
  local out="" a
  for a in "$@"; do
    case "$a" in
      ""|*[[:space:]]*|*"'"*|*'$'*|*'&'*|*'|'*|*';'*) out="$out \"$a\"" ;;
      *) out="$out $a" ;;
    esac
  done
  printf '%s' "${out# }"
}

AFFICHAGE=""

# executer "Description" commande arg... (la commande ne doit contenir aucun secret)
executer() {
  local desc="$1" rc aff
  shift
  if [ -n "$AFFICHAGE" ]; then aff="$AFFICHAGE"; else aff="$(affiche_cmd "$@")"; fi
  AFFICHAGE=""
  say ""
  say "${C_BLEU}Action :${C_FIN} $desc"
  say "  Commande : $aff"
  if [ "$SIMULATION" -eq 1 ]; then
    say "  [simulation] commande affichée, non exécutée."
    log "COMMANDE $aff"
    LAST_RC=3
    return 0
  fi
  if ! ask_yn "  Lancer cette commande ?" o; then
    say "  Action passée."
    log "PASSEE $aff"
    LAST_RC=2
    return 0
  fi
  log "LANCEE $aff"
  rc=0
  "$@" || rc=$?
  log "FIN code=$rc $aff"
  if [ "$rc" -eq 0 ]; then ok "Terminé."; else warn "La commande a renvoyé le code $rc."; fi
  LAST_RC=$rc
  if [ "$rc" -eq 2 ]; then LAST_RC=1; fi
  return 0
}

# executer_shell "Description" "ligne de commande avec tube"
executer_shell() {
  local desc="$1" ligne="$2"
  AFFICHAGE="$ligne"
  executer "$desc" bash -o pipefail -c "$ligne"
}

# Lecture seule : exécutée sauf en simulation. Résultat dans ANSWER.
lire_hermes() {
  ANSWER=""
  if [ "$SIMULATION" -eq 1 ]; then
    say "  [simulation] lecture non exécutée : hermes $*"
    log "LECTURE hermes $*"
    return 0
  fi
  if ! have_hermes; then return 0; fi
  ANSWER="$(hermes "$@" 2>/dev/null || true)"
}

have_hermes() { command -v hermes >/dev/null 2>&1; }

hermes_home() {
  local p=""
  if [ "$SIMULATION" -eq 0 ] && have_hermes; then
    p="$(hermes config path 2>/dev/null || true)"
  fi
  if [ -n "$p" ]; then dirname "$p"; else printf '%s' "${HERMES_HOME:-$HOME/.hermes}"; fi
}

hermes_env_path() {
  local p=""
  if [ "$SIMULATION" -eq 0 ] && have_hermes; then
    p="$(hermes config env-path 2>/dev/null || true)"
  fi
  if [ -n "$p" ]; then printf '%s' "$p"; else printf '%s/.env' "$(hermes_home)"; fi
}

exiger_hermes() {
  if [ "$SIMULATION" -eq 1 ] || have_hermes; then return 0; fi
  err "La commande hermes est introuvable. Faites d'abord l'étape 3 (./setup.sh --etape 3), ou ouvrez un nouveau Terminal."
  STEP_STATUS="a_reprendre"
  return 1
}

avertir_secret() {
  say ""
  warn "Saisie d'un secret. Le client tape lui-même. L'intervenant ne regarde pas l'écran."
  say "  En distanciel : le client met le partage d'écran en pause, ou l'intervenant annonce « je ne regarde pas »."
  say "  Le secret n'est jamais affiché, ni écrit dans setup.log ou dans le rapport."
}

# Écrit CLE=VALEUR dans le fichier .env de Hermes (méthode « Manual Configuration » de la doc Telegram).
# La valeur n'est ni affichée ni journalisée. Fichier en droits 600.
ecrire_env() {
  local f="$1" k="$2" v="$3"
  (
    umask 077
    mkdir -p "$(dirname "$f")"
    {
      if [ -f "$f" ]; then grep -v "^$k=" "$f" || true; fi
      printf '%s=%s\n' "$k" "$v"
    } > "$f.setup-tmp"
    chmod 600 "$f.setup-tmp"
    mv "$f.setup-tmp" "$f"
  )
  log "ECRITURE $k dans $(basename "$f") (valeur non journalisée)"
}

# ---------------------------------------------------------------------------
# Étape 1 : vérifications préalables
# ---------------------------------------------------------------------------

explication_1() {
  say "Contrôle du système, de l'espace disque, de la connexion et des outils nécessaires."
  say "Rien n'est installé ni modifié pendant cette étape (lecture seule, même en vraie installation)."
}

etape_1() {
  local os ver arch libre_kb libre_go bloquant=0 outil code
  os="$(uname -s)"
  arch="$(uname -m)"
  case "$os" in
    Darwin)
      ver="$(sw_vers -productVersion 2>/dev/null || printf 'inconnue')"
      ok "Système : macOS $ver ($arch)"
      if [ "$arch" = "arm64" ]; then
        ok "Mac à puce Apple."
      else
        warn "Mac Intel ($arch). L'application Hermes Desktop n'existe pas pour Mac Intel."
        say "  La doc « Installation » renvoie les Mac Intel vers l'installation en ligne de commande (install.sh), celle de cet assistant."
        say "  À vérifier sur la machine. Sinon : option serveur (dispositions.md, cas 4)."
      fi
      case "$ver" in
        10.*|11.*|12.*) warn "macOS $ver : le paquet Hermes Desktop demande macOS 13 ou plus récent. La ligne de commande reste possible (à vérifier)." ;;
      esac
      ;;
    Linux)
      # shellcheck source=/dev/null
      ver="$( (. /etc/os-release 2>/dev/null && printf '%s' "${PRETTY_NAME:-Linux}") || printf 'Linux')"
      ok "Système : $ver ($arch). Linux est prévu pour l'option serveur (cas 4)."
      ;;
    *)
      err "Système non pris en charge par cet assistant : $os. Sur Windows, lancez setup.ps1."
      STEP_STATUS="a_reprendre"
      return 0
      ;;
  esac
  state_set os "$os"
  state_set os_version "$ver"
  state_set architecture "$arch"

  if [ "$(id -u)" -eq 0 ]; then
    warn "Le script tourne en root. Hermes s'installe avec le compte de l'utilisateur, pas en root (doc « Installation »)."
    bloquant=1
  else
    ok "Utilisateur : $(id -un) (pas root)."
  fi
  if [ "$os" = "Darwin" ]; then
    if id -Gn | tr ' ' '\n' | grep -qx admin; then
      ok "Compte administrateur : oui (utile seulement pour le réglage de veille de l'étape 6)."
    else
      warn "Compte non administrateur : le réglage de veille de l'étape 6 demandera un compte administrateur."
    fi
  fi

  libre_kb="$(df -Pk "$HOME" | awk 'NR==2 {print $4}')"
  libre_go=$((libre_kb / 1024 / 1024))
  if [ "$libre_go" -ge 10 ]; then
    ok "Espace disque libre : $libre_go Go."
  else
    warn "Espace disque libre : $libre_go Go. Prévoir au moins 10 Go (valeur de prudence, la doc ne donne pas de chiffre)."
  fi
  state_set disque_libre_go "$libre_go"

  for outil in git curl tar; do
    if command -v "$outil" >/dev/null 2>&1; then
      ok "Outil présent : $outil"
    else
      warn "Outil manquant : $outil (prérequis de l'installateur, doc « Installation »)."
      bloquant=1
    fi
  done
  if command -v shasum >/dev/null 2>&1 || command -v sha256sum >/dev/null 2>&1; then
    ok "Outil présent : calcul SHA-256 (shasum ou sha256sum)"
  else
    warn "Aucun outil SHA-256 (shasum ou sha256sum) : prérequis de l'installateur."
    bloquant=1
  fi
  if [ "$os" = "Darwin" ] && ! command -v git >/dev/null 2>&1; then
    say "  Sur Mac, git vient des outils de développement Apple. Commande Apple : xcode-select --install"
    executer "Installer les outils de développement en ligne de commande d'Apple (fenêtre macOS)" xcode-select --install
  fi

  if curl -fsS -o /dev/null --max-time 15 "$URL_INSTALL"; then
    ok "Connexion au site de Hermes : OK."
  else
    warn "Le site de Hermes ne répond pas ($URL_INSTALL). Vérifier internet, proxy ou pare-feu."
    bloquant=1
  fi
  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 https://api.telegram.org || true)"
  if [ -n "$code" ] && [ "$code" != "000" ]; then
    ok "Connexion à Telegram (api.telegram.org) : OK."
  else
    warn "api.telegram.org injoignable : la passerelle Telegram ne marchera pas sur ce réseau."
  fi

  if have_hermes; then
    warn "Hermes est déjà présent sur cette machine : $(command -v hermes). L'étape 3 proposera de garder ou de mettre à jour."
    state_set hermes_deja_present "oui"
  else
    ok "Hermes n'est pas encore installé."
    state_set hermes_deja_present "non"
  fi

  if [ "$bloquant" -eq 1 ]; then
    warn "Au moins un point bloquant. Corrigez-le avant l'étape 3, ou continuez si vous savez pourquoi."
    if ! ask_yn "Continuer quand même ?" n; then STEP_STATUS="a_reprendre"; fi
  fi
}

# ---------------------------------------------------------------------------
# Étape 2 : disposition
# ---------------------------------------------------------------------------

explication_2() {
  say "Où tourne Hermes et comment le client y accède. Choix fait au cadrage (02-installation/dispositions.md)."
}

etape_2() {
  local os
  os="$(state_get os)"
  ask_choice "Disposition retenue dans le cahier des charges :" 1 SETUP_DISPOSITION \
    "Ordinateur fixe seul" \
    "Ordinateur fixe + ordinateur portable" \
    "Ordinateur portable seul" \
    "Serveur (VPS Linux)"
  case "$CHOICE" in
    1)
      state_set disposition "fixe"
      titre "Conséquences : fixe seul"
      say "- Hermes, sa passerelle et ses tâches planifiées tournent sur ce fixe."
      say "- La mise en veille sera désactivée à l'étape 6."
      say "- Depuis le téléphone : Telegram. Hors du bureau, Telegram suffit dans la plupart des cas."
      ;;
    2)
      state_set disposition "fixe-portable"
      titre "Conséquences : fixe + portable"
      say "- Hermes tourne sur le fixe. Le portable n'a pas son propre Hermes : c'est un poste d'accès."
      say "- Accès depuis le portable : Telegram Desktop ou Telegram Web (recommandé), ou Jump Desktop vers le fixe."
      say "- Ne jamais installer un deuxième Hermes avec le même bot Telegram : les deux se gênent."
      say "- Ne jamais synchroniser le dossier de données Hermes (Dropbox, OneDrive, iCloud). On synchronise les documents, pas Hermes."
      if ! ask_yn "Cet ordinateur est-il bien le fixe ?" o; then
        warn "Lancez cet assistant sur le fixe. Sur le portable : installer seulement Telegram Desktop."
        STEP_STATUS="a_reprendre"
        return 0
      fi
      ;;
    3)
      state_set disposition "portable"
      titre "Conséquences : portable seul"
      warn "Quand le portable est fermé, en veille ou éteint :"
      say "- Telegram : le bot ne répond pas. Les messages attendent jusqu'à 24 heures chez Telegram,"
      say "  puis Hermes y répond à la réouverture. Au-delà de 24 heures, ils sont perdus pour Hermes."
      say "- Tâches planifiées : elles ne se lancent pas. Au retour, rattrapage selon le réglage --catch-up de chaque tâche."
      say "- Sur MacBook, fermer l'écran met en veille, même avec caffeinate (doc officielle)."
      say "Réglages recommandés : tâches à des heures où le portable est ouvert (9 h 30 plutôt que 7 h),"
      say "rattrapage activé sur les tâches importantes, veille désactivée sur secteur pendant les heures de travail."
      say "À dire au client : « Si votre portable est fermé, Hermes ne vous répond pas sur Telegram. Il vous répondra à la réouverture. »"
      say "Si ces limites gênent le client : option serveur (cas 4), éventuellement au suivi J+30."
      if ! ask_yn "Le client a compris et accepte ces limites ?" o; then
        warn "Revoir la disposition avec le client (cas 4 : serveur)."
        STEP_STATUS="a_reprendre"
        return 0
      fi
      ;;
    4)
      state_set disposition "serveur"
      titre "Conséquences : serveur"
      say "- Disponible 24 h/24, indépendant de l'ordinateur du client."
      say "- Hermes n'a pas accès aux fichiers de l'ordinateur du client : documents dans un espace en ligne connecté."
      say "- Abonnement mensuel en plus. Administration Linux à contractualiser."
      say "- Installation avec un utilisateur dédié, pas root. Telegram en polling : aucun port entrant à ouvrir."
      say "- Sécurité minimale : SSH par clé, pare-feu, mises à jour automatiques (dispositions.md, cas 4)."
      if [ "$os" != "Linux" ]; then
        warn "Cet ordinateur n'est pas un serveur Linux. Copiez le repo sur le serveur et lancez ./setup.sh par SSH."
        if ! ask_yn "Continuer quand même sur cet ordinateur ?" n; then
          STEP_STATUS="a_reprendre"
          return 0
        fi
      fi
      ;;
  esac
  ok "Disposition enregistrée : $(state_get disposition)"
}

# ---------------------------------------------------------------------------
# Étape 3 : installation de Hermes
# ---------------------------------------------------------------------------

explication_3() {
  say "Installation officielle en ligne de commande (02-installation/mac.md, option A)."
  say "Hermes va dans ~/.hermes/hermes-agent/, la commande dans ~/.local/bin/, les données dans ~/.hermes/."
  say "Le journal d'installation de Hermes est dans ~/.hermes/logs/install.log."
  say "L'assistant de configuration de Hermes est lancé aux étapes 4 et 5, pas pendant l'installation."
}

etape_3() {
  local v
  if have_hermes && [ "$SIMULATION" -eq 0 ]; then
    v="$(hermes --version 2>/dev/null | head -1 || true)"
    ok "Hermes est déjà installé : $v"
    ask_choice "Que faire ?" 1 "" "Garder cette installation" "Mettre à jour (hermes update)"
    if [ "$CHOICE" = "2" ]; then
      executer "Mettre à jour Hermes" hermes update
    fi
  else
    executer_shell "Installer Hermes (installateur officiel)" \
      "curl -fsSL $URL_INSTALL | bash -s -- --non-interactive"
    if [ "$LAST_RC" -ne 0 ] && [ "$LAST_RC" -ne 3 ]; then
      if [ "$LAST_RC" -eq 2 ]; then STEP_STATUS="a_reprendre"; return 0; fi
      err "L'installation a échoué. Lire la fin de ~/.hermes/logs/install.log, puis relancer : ./setup.sh --etape 3"
      STEP_STATUS="a_reprendre"
      return 0
    fi
    hash -r 2>/dev/null || true
    if [ "$SIMULATION" -eq 0 ] && ! have_hermes; then
      err "La commande hermes reste introuvable. Ouvrir un nouveau Terminal, puis : ./setup.sh --etape 3"
      STEP_STATUS="a_reprendre"
      return 0
    fi
  fi
  executer "Afficher la version installée" hermes --version
  if [ "$SIMULATION" -eq 0 ] && have_hermes; then
    v="$(hermes --version 2>/dev/null | head -1 || true)"
    state_set hermes_version "$v"
  fi
  executer "Diagnostic de l'installation" hermes doctor
  say ""
  say "Pour les prochains Terminaux : la commande hermes sera disponible après « source ~/.zshrc » ou dans un nouveau Terminal."
  say "Application Hermes Desktop (facultatif, plus tard) : hermes desktop (construction longue la première fois, durée à vérifier)."
}

# ---------------------------------------------------------------------------
# Étape 4 : fournisseur et modèle
# ---------------------------------------------------------------------------

explication_4() {
  say "Choix du fournisseur et du modèle avec l'assistant officiel de Hermes."
  say "Le client saisit lui-même sa clé ou se connecte (OAuth). La clé va dans le fichier .env de Hermes."
  say "Cet assistant n'écrit jamais la configuration à la main."
}

etape_4() {
  local m p
  exiger_hermes || return 0
  ask_choice "Fournisseur prévu dans le cahier des charges :" 1 SETUP_FOURNISSEUR \
    "Nous Portal (abonnement) : hermes setup --portal" \
    "Autre fournisseur (OpenRouter, Anthropic, OpenAI, Mistral, local...) : hermes model" \
    "Assistant complet de Hermes : hermes setup"
  avertir_secret
  case "$CHOICE" in
    1) executer "Connexion à Nous Portal, choix du modèle et des outils" hermes setup --portal ;;
    2) executer "Choix du fournisseur et du modèle" hermes model ;;
    3)
      say "L'assistant complet propose aussi la messagerie. Vous pouvez passer Telegram : l'étape 5 s'en occupe."
      executer "Assistant complet de configuration" hermes setup ;;
  esac
  if [ "$LAST_RC" -eq 1 ]; then
    warn "L'assistant de Hermes s'est arrêté en erreur. Relancer l'étape : ./setup.sh --etape 4"
    STEP_STATUS="a_reprendre"
  fi
  lire_hermes config get model.provider
  p="$ANSWER"
  lire_hermes config get model.default
  m="$ANSWER"
  if [ -n "$p$m" ]; then
    ok "Fournisseur : ${p:-?}, modèle : ${m:-?}"
    state_set fournisseur "$p"
    state_set modele "$m"
  fi
  executer "Test immédiat du modèle" hermes chat -Q -q "Bonjour, réponds en une phrase en français."
  if [ "$LAST_RC" -eq 1 ]; then
    warn "Pas de réponse du modèle. Clé refusée ? Relancer hermes model (le client resaisit la clé)."
    STEP_STATUS="a_reprendre"
  fi
  executer "État des composants" hermes status
}

# ---------------------------------------------------------------------------
# Étape 5 : Telegram
# ---------------------------------------------------------------------------

explication_5() {
  say "Le client crée son bot sur son téléphone avec BotFather, puis le relie à Hermes."
  say "Seuls les identifiants Telegram autorisés pourront parler au bot (02-installation/telegram.md)."
}

guide_botfather() {
  titre "1. Créer le bot (sur le téléphone du client)"
  say "  1. Dans Telegram, chercher @BotFather (compte officiel, coche bleue) ou ouvrir https://t.me/BotFather"
  say "  2. Envoyer /newbot"
  say "  3. Choisir un nom affiché, par exemple « Assistant Dupont »"
  say "  4. Choisir un nom d'utilisateur unique qui finit par bot, par exemple dupont_assistant_bot"
  say "  5. BotFather répond avec le token (123456789:ABC...). Le garder à l'écran, ne le copier nulle part."
  say "  S'il fuit : /revoke dans BotFather, puis remplacer le token dans Hermes."
  titre "2. Trouver l'identifiant numérique du client"
  say "  1. Dans Telegram, écrire à @userinfobot"
  say "  2. Il répond avec un numéro (ex. 123456789). Ce n'est pas le nom d'utilisateur."
  say "  Plusieurs utilisateurs : chacun fait la même chose. Numéros séparés par des virgules."
  pause_lecture
}

etape_5() {
  local ids premier envf tok verif methode
  exiger_hermes || return 0
  guide_botfather
  while true; do
    ask_text "Identifiant(s) Telegram autorisé(s), séparés par des virgules" "$(state_get telegram_ids)" SETUP_TELEGRAM_IDS
    ids="$(printf '%s' "$ANSWER" | tr -d ' ')"
    if [ -z "$ids" ] && [ "$OUI" -eq 1 ]; then ids="123456789"; fi
    if printf '%s' "$ids" | grep -Eq '^[0-9]+(,[0-9]+)*$'; then break; fi
    warn "Format attendu : des chiffres, séparés par des virgules (ex. 123456789,987654321)."
    if [ "$OUI" -eq 1 ]; then ids="123456789"; break; fi
  done
  state_set telegram_ids "$ids"
  premier="${ids%%,*}"

  titre "3. Relier le bot à Hermes"
  ask_choice "Méthode :" 1 "" \
    "Assistant officiel de Hermes : hermes gateway setup (recommandé)" \
    "Saisie masquée dans cet assistant (écrit le fichier .env, méthode manuelle de la doc)"
  methode="$CHOICE"
  avertir_secret
  if [ "$methode" = "1" ]; then
    say "Dans l'assistant de Hermes :"
    say "  - choisir Telegram ;"
    say "  - méthode [1] Automatique (QR code) ou [2] Manuelle (coller le token, il ne s'affiche pas) ;"
    say "  - identifiants autorisés : taper $ids ;"
    say "  - canal maison (home channel) : accepter l'identifiant proposé ;"
    say "  - s'il propose de démarrer ou d'installer la passerelle : oui (l'étape 6 vérifie)."
    executer "Configurer Telegram avec l'assistant de Hermes" hermes gateway setup
  else
    envf="$(hermes_env_path)"
    say "Fichier de secrets de Hermes : $envf"
    if [ "$SIMULATION" -eq 1 ]; then
      say "  [simulation] saisie masquée du token non demandée."
      say "  [simulation] écriture de TELEGRAM_BOT_TOKEN, TELEGRAM_ALLOWED_USERS=$ids, TELEGRAM_HOME_CHANNEL=$premier dans $envf"
      log "ECRITURE simulée TELEGRAM_BOT_TOKEN, TELEGRAM_ALLOWED_USERS, TELEGRAM_HOME_CHANNEL"
    elif ask_yn "Le client est prêt à coller le token ?" o; then
      tok=""
      while true; do
        printf '%s' "Token du bot (rien ne s'affiche, Entrée pour valider) : "
        IFS= read -r -s tok || tok=""
        printf '\n'
        if printf '%s' "$tok" | grep -Eq '^[0-9]+:[A-Za-z0-9_-]+$'; then break; fi
        warn "Format invalide. Attendu : chiffres, deux-points, puis lettres et chiffres."
        if ! ask_yn "Réessayer ?" o; then tok=""; break; fi
      done
      if [ -n "$tok" ]; then
        ecrire_env "$envf" TELEGRAM_BOT_TOKEN "$tok"
        tok=""
        ecrire_env "$envf" TELEGRAM_ALLOWED_USERS "$ids"
        ecrire_env "$envf" TELEGRAM_HOME_CHANNEL "$premier"
        ok "Token, utilisateurs autorisés et canal maison enregistrés (valeur du token non affichée)."
      else
        STEP_STATUS="a_reprendre"
      fi
    fi
  fi

  titre "4. Contrôle de la restriction d'accès"
  if [ "$SIMULATION" -eq 1 ]; then
    lire_hermes config get TELEGRAM_ALLOWED_USERS
    lire_hermes config get TELEGRAM_BOT_TOKEN
    lire_hermes config get GATEWAY_ALLOW_ALL_USERS
  else
    if hermes config get TELEGRAM_BOT_TOKEN >/dev/null 2>&1 && [ -n "$(hermes config get TELEGRAM_BOT_TOKEN 2>/dev/null || true)" ]; then
      ok "Token Telegram présent (non affiché)."
    else
      warn "Aucun token Telegram trouvé. Refaire cette étape : ./setup.sh --etape 5"
      STEP_STATUS="a_reprendre"
    fi
    verif="$(hermes config get TELEGRAM_ALLOWED_USERS 2>/dev/null | tr -d ' "' || true)"
    if [ "$verif" = "$ids" ]; then
      ok "Utilisateurs autorisés : $verif"
    else
      warn "TELEGRAM_ALLOWED_USERS vaut « $verif », attendu « $ids ». Corriger avec hermes gateway setup."
      STEP_STATUS="a_reprendre"
    fi
    verif="$(lower "$(hermes config get GATEWAY_ALLOW_ALL_USERS 2>/dev/null || true)")"
    case "$verif" in
      true|1|yes) err "GATEWAY_ALLOW_ALL_USERS est activé : n'importe qui peut piloter l'ordinateur. À retirer du .env."; STEP_STATUS="a_reprendre" ;;
      *) ok "Accès ouvert à tous : désactivé (normal)." ;;
    esac
  fi
  state_set telegram_configure "oui"

  titre "5. Test d'envoi"
  say "Sur le téléphone, le client ouvre son bot et envoie /start (sans cela, le bot ne peut pas lui écrire)."
  pause_lecture
  executer "Envoyer un message de test au client sur Telegram" \
    hermes send --to "telegram:$premier" "Bonjour, ceci est un test de l'installation de votre assistant Hermes. Vous pouvez ignorer ce message."
  if [ "$LAST_RC" -eq 0 ] || [ "$LAST_RC" -eq 3 ]; then
    if ask_yn "Le client a-t-il reçu le message sur son téléphone ?" o; then
      if [ "$SIMULATION" -eq 1 ]; then state_set test_telegram_envoi "simulé"; else state_set test_telegram_envoi "réussi"; fi
      ok "Envoi Telegram vérifié."
    else
      state_set test_telegram_envoi "échec"
      warn "Pas reçu : vérifier le token, l'identifiant (numéro, pas nom d'utilisateur) et que /start a été envoyé."
    fi
  else
    state_set test_telegram_envoi "non fait"
  fi
  say "La réponse du bot aux messages du client sera testée après l'étape 6 (passerelle démarrée)."
}

# ---------------------------------------------------------------------------
# Étape 6 : passerelle et veille
# ---------------------------------------------------------------------------

explication_6() {
  say "La passerelle reçoit les messages Telegram et lance les tâches planifiées."
  say "Elle est installée comme service pour démarrer seule (launchd sur Mac, systemd sur Linux)."
  say "Puis réglage de la mise en veille, seulement avec l'accord du client."
}

etape_6() {
  local os disp actuel
  exiger_hermes || return 0
  os="$(state_get os)"
  disp="$(state_get disposition)"
  executer "Installer la passerelle comme service (démarrage automatique)" hermes gateway install
  if [ "$LAST_RC" -eq 0 ] || [ "$LAST_RC" -eq 3 ]; then state_set passerelle_service "installée"; fi
  if [ "$LAST_RC" -eq 1 ]; then STEP_STATUS="a_reprendre"; fi
  executer "Vérifier l'état de la passerelle" hermes gateway status

  if [ "$os" = "Linux" ]; then
    say ""
    say "Sur un serveur, le service utilisateur doit continuer après la déconnexion SSH (doc « Installation »)."
    executer "Garder le service actif après déconnexion (sudo, mot de passe administrateur)" sudo loginctl enable-linger "$(id -un)"
    return 0
  fi

  if [ "$os" != "Darwin" ]; then return 0; fi
  titre "Mise en veille du Mac"
  say "Un Mac en veille ne répond plus sur Telegram et ne lance pas les tâches planifiées."
  case "$disp" in
    portable)
      say "Portable : fermer l'écran met en veille quoi qu'on fasse (doc officielle)."
      say "On peut seulement empêcher la veille quand il est branché sur secteur et ouvert." ;;
    serveur) say "Mac utilisé comme serveur : désactiver la veille sur secteur est recommandé." ;;
    *) say "Fixe : désactiver la veille sur secteur est recommandé (mac.md, étape 4)." ;;
  esac
  if [ "$SIMULATION" -eq 1 ]; then
    actuel="?"
    say "  [simulation] lecture non exécutée : pmset -g custom"
  else
    actuel="$(pmset -g custom 2>/dev/null | awk '/AC Power/ {f=1; next} /Battery Power/ {f=0} f && $1=="sleep" {print $2; exit}' || true)"
    say "Réglage actuel sur secteur : veille après ${actuel:-?} minute(s) (0 = jamais)."
  fi
  if [ "$actuel" = "0" ]; then
    ok "La veille sur secteur est déjà désactivée."
    state_set veille "déjà désactivée sur secteur"
    return 0
  fi
  say "Proposition : sudo pmset -c sleep 0 (commande macOS : pas de veille sur secteur ; l'écran peut toujours s'éteindre)."
  say "Elle demande le mot de passe administrateur du Mac. Le client le tape lui-même."
  say "Alternative documentée par Hermes, sans sudo mais à relancer après chaque redémarrage :"
  say "  caffeinate -i -w \$(cat ~/.hermes/gateway.pid) &"
  if ask_yn "Le client accepte-t-il de désactiver la veille sur secteur ?" o; then
    if ask_yn "Confirmer l'utilisation de sudo (mot de passe administrateur) ?" o; then
      executer "Désactiver la veille sur secteur" sudo pmset -c sleep 0
      if [ "$LAST_RC" -eq 0 ] || [ "$LAST_RC" -eq 3 ]; then
        executer "Vérifier le réglage" pmset -g custom
        if [ "$SIMULATION" -eq 1 ]; then
          state_set veille "simulé"
        else
          state_set veille "désactivée sur secteur (avant : ${actuel:-?} min)"
          if [ -n "$actuel" ]; then
            state_set veille_retour "sudo pmset -c sleep $actuel"
            say "Pour revenir en arrière : sudo pmset -c sleep $actuel"
          fi
        fi
      fi
    else
      state_set veille "non modifiée (sudo refusé)"
    fi
  else
    state_set veille "non modifiée (refus du client)"
    say "Réglage possible à la main : Réglages Système, Énergie ou Économiseur d'énergie (libellé selon la version de macOS, à vérifier)."
  fi
}

# ---------------------------------------------------------------------------
# Étape 7 : profil et mémoire
# ---------------------------------------------------------------------------

explication_7() {
  say "Quelques questions simples. Les réponses sont enregistrées par Hermes lui-même, avec son outil memory"
  say "(doc « Persistent Memory »), dans USER.md et MEMORY.md. Puis la personnalité (SOUL.md), facultative."
}

etape_7() {
  local nom entreprise metier ton langue interdits home prompt_file soul ts nom_ent
  exiger_hermes || return 0
  ask_text "Prénom et nom du client" "$(state_get client_nom)" SETUP_NOM
  nom="${ANSWER:-Client}"
  ask_text "Entreprise" "$(state_get client_entreprise)" SETUP_ENTREPRISE
  entreprise="$ANSWER"
  ask_text "Métier et ville (ex. plombier à Lyon, 3 salariés)" "$(state_get client_metier)" SETUP_METIER
  metier="$ANSWER"
  ask_text "Ton avec ses clients" "$(defaut_etat client_ton "vouvoiement, courtois et direct")" SETUP_TON
  ton="${ANSWER:-vouvoiement, courtois et direct}"
  ask_text "Langue de travail" "$(defaut_etat client_langue "français")" SETUP_LANGUE
  langue="${ANSWER:-français}"
  ask_text "Dossiers ou comptes auxquels Hermes ne doit jamais toucher (facultatif)" "" ""
  interdits="$ANSWER"
  state_set client_nom "$nom"
  state_set client_entreprise "$entreprise"
  state_set client_metier "$metier"
  state_set client_ton "$ton"
  state_set client_langue "$langue"
  say ""
  say "Règle ajoutée d'office : aucun mail ni message ne part sans validation explicite du client."

  mkdir -p "$TMP_DIR"
  prompt_file="$TMP_DIR/memoire.txt"
  {
    printf 'Utilise ton outil memory pour enregistrer ces informations sur moi (cible user), puis réponds seulement « Mémoire enregistrée » :\n'
    printf -- '- Je suis %s' "$nom"
    if [ -n "$metier" ]; then printf ', %s' "$metier"; fi
    if [ -n "$entreprise" ]; then printf ', entreprise %s' "$entreprise"; fi
    printf '.\n'
    printf -- '- Langue de travail : %s. Ton avec mes clients : %s.\n' "$langue" "$ton"
    if [ -n "$interdits" ]; then printf -- '- Ne jamais toucher à : %s.\n' "$interdits"; fi
    printf -- '- Aucun mail ni message ne part sans ma validation explicite.\n'
  } > "$prompt_file"
  say ""
  say "Texte envoyé à Hermes :"
  sed 's/^/  | /' "$prompt_file"
  executer "Faire enregistrer le profil par Hermes (outil memory)" hermes chat -Q --query-file "$prompt_file"
  rm -f "$prompt_file"

  home="$(hermes_home)"
  if [ "$SIMULATION" -eq 1 ]; then
    say "  [simulation] contrôle non exécuté : recherche du nom dans $home/memories/USER.md et MEMORY.md"
    state_set memoire "simulée"
  elif grep -qiF -- "$nom" "$home/memories/USER.md" "$home/memories/MEMORY.md" 2>/dev/null; then
    ok "Le profil est bien écrit dans la mémoire de Hermes."
    state_set memoire "enregistrée et vérifiée"
  else
    warn "Le nom n'apparaît pas dans $home/memories/. Certains modèles disent « c'est noté » sans enregistrer (doc)."
    say "  Relancer l'étape, ou le demander dans une session hermes, puis vérifier le fichier USER.md."
    state_set memoire "à vérifier"
  fi

  titre "Personnalité (SOUL.md, facultatif)"
  soul="$home/SOUL.md"
  if [ -n "$entreprise" ]; then nom_ent="$entreprise"; else nom_ent="l'entreprise du client"; fi
  say "SOUL.md définit l'identité de l'assistant (doc « Personality & SOUL.md »). Proposition :"
  say "  | Tu es l'assistant de $nom_ent. Tu réponds en $langue, de façon brève et concrète."
  say "  | Tu vouvoies les clients de l'entreprise. Tu ne promets jamais un prix, un délai ou une date sans validation."
  say "  | Tu prépares, l'utilisateur valide : aucun envoi sortant sans son accord explicite."
  if ask_yn "Écrire ce SOUL.md (l'ancien est sauvegardé à côté) ?" o; then
    if [ "$SIMULATION" -eq 1 ]; then
      say "  [simulation] copie de $soul en SOUL.md.avant-setup-<date>, puis écriture du nouveau SOUL.md"
      log "ECRITURE simulée SOUL.md"
    else
      ts="$(date '+%Y%m%d-%H%M%S')"
      if [ -f "$soul" ]; then cp "$soul" "$soul.avant-setup-$ts"; ok "Ancien SOUL.md sauvegardé : SOUL.md.avant-setup-$ts"; fi
      {
        printf "Tu es l'assistant de %s. Tu réponds en %s, de façon brève et concrète.\n" "$nom_ent" "$langue"
        printf "Tu vouvoies les clients de l'entreprise. Tu ne promets jamais un prix, un délai ou une date sans validation.\n"
        printf "Tu prépares, l'utilisateur valide : aucun envoi sortant sans son accord explicite.\n"
      } > "$soul"
      log "ECRITURE SOUL.md"
      ok "SOUL.md écrit."
    fi
    state_set soul "écrit"
  else
    state_set soul "inchangé"
  fi

  titre "Garde-fous (04-configuration-metier/05-garde-fous.md)"
  say "Mode d'approbation des commandes sensibles : smart par défaut. manual = validation systématique."
  if ask_yn "Client prudent : passer en mode manual ?" n; then
    executer "Validation systématique des commandes dangereuses" hermes config set approvals.mode manual
    state_set approbation "manual"
  else
    state_set approbation "smart (défaut)"
  fi
  if ask_yn "Mettre en attente les écritures en mémoire faites depuis Telegram (memory.write_approval) ?" n; then
    executer "Contrôle des écritures en mémoire" hermes config set memory.write_approval true
    state_set memoire_validation "activée"
  fi
  say "Après l'installation : /new puis « Que sais-tu de moi ? » pour vérifier la mémoire."
}

# ---------------------------------------------------------------------------
# Étape 8 : skills
# ---------------------------------------------------------------------------

explication_8() {
  say "Copie des skills choisies dans le dossier skills/client/ de Hermes (doc « Skills System »)."
  say "Sources : les exemples de 03-preparation-skills/skills-exemples/ et les skills préparées"
  say "pendant la pause dans clients/<nom>/skills/ (dossier ignoré par git)."
}

etape_8() {
  local -a chemins=() libelles=() coches=()
  local d client nb i rep num home dest sel installees="" ts sauve
  exiger_hermes || return 0

  client=""
  if [ -d "$REPO_DIR/clients" ]; then
    local -a dossiers=()
    for d in "$REPO_DIR"/clients/*/skills; do
      if [ -d "$d" ]; then dossiers+=("$(basename "$(dirname "$d")")"); fi
    done
    if [ "${#dossiers[@]}" -eq 1 ]; then
      client="${dossiers[0]}"
    elif [ "${#dossiers[@]}" -gt 1 ]; then
      ask_choice "Dossier client :" 1 "" "${dossiers[@]}"
      if [ -n "${SETUP_CLIENT:-}" ] && [ -d "$REPO_DIR/clients/$SETUP_CLIENT/skills" ]; then client="$SETUP_CLIENT"; else client="${dossiers[$((CHOICE - 1))]}"; fi
    fi
  fi
  if [ -n "$client" ]; then
    for d in "$REPO_DIR/clients/$client/skills"/*/; do
      if [ -f "$d/SKILL.md" ]; then
        chemins+=("${d%/}"); libelles+=("$(basename "$d") (client $client)"); coches+=(1)
      fi
    done
  else
    say "Pas de dossier clients/<nom>/skills/ : seulement les exemples."
  fi
  for d in "$REPO_DIR"/03-preparation-skills/skills-exemples/*/; do
    if [ -f "$d/SKILL.md" ]; then
      chemins+=("${d%/}"); libelles+=("$(basename "$d") (exemple à adapter)"); coches+=(0)
    fi
  done
  nb="${#chemins[@]}"
  if [ "$nb" -eq 0 ]; then warn "Aucune skill trouvée."; return 0; fi

  sel="${SETUP_SKILLS:-}"
  if [ "$OUI" -eq 1 ] && [ -n "$sel" ]; then
    i=0
    while [ "$i" -lt "$nb" ]; do
      case "$sel" in
        tout) coches[i]=1 ;;
        aucun) coches[i]=0 ;;
        *) if printf ',%s,' "$sel" | grep -q ",$((i + 1)),"; then coches[i]=1; else coches[i]=0; fi ;;
      esac
      i=$((i + 1))
    done
  fi

  while true; do
    say ""
    say "Skills disponibles ([x] = sera installée) :"
    i=0
    while [ "$i" -lt "$nb" ]; do
      if [ "${coches[$i]}" -eq 1 ]; then printf '  [x] %d. %s\n' $((i + 1)) "${libelles[$i]}"; else printf '  [ ] %d. %s\n' $((i + 1)) "${libelles[$i]}"; fi
      i=$((i + 1))
    done
    if [ "$OUI" -eq 1 ]; then say "Sélection par défaut validée."; break; fi
    printf 'Numéro pour cocher ou décocher (plusieurs : 1 3), t = tout, a = aucun, Entrée = valider : '
    if ! IFS= read -r rep; then rep=""; fi
    rep="$(lower "$rep")"
    if [ -z "$rep" ]; then break; fi
    case "$rep" in
      t) i=0; while [ "$i" -lt "$nb" ]; do coches[i]=1; i=$((i + 1)); done ;;
      a) i=0; while [ "$i" -lt "$nb" ]; do coches[i]=0; i=$((i + 1)); done ;;
      *)
        for num in $rep; do
          case "$num" in
            *[!0-9]*|"") say "Ignoré : $num" ;;
            *)
              if [ "$num" -ge 1 ] && [ "$num" -le "$nb" ]; then
                i=$((num - 1))
                if [ "${coches[$i]}" -eq 1 ]; then coches[i]=0; else coches[i]=1; fi
              else
                say "Ignoré : $num"
              fi ;;
          esac
        done ;;
    esac
  done

  home="$(hermes_home)"
  ts="$(date '+%Y%m%d-%H%M%S')"
  if printf '%s' "${coches[*]}" | grep -q 1; then
    executer "Créer le dossier des skills du client dans Hermes" mkdir -p "$home/skills/client"
  fi
  i=0
  while [ "$i" -lt "$nb" ]; do
    if [ "${coches[$i]}" -eq 1 ]; then
      d="${chemins[$i]}"
      dest="$home/skills/client/$(basename "$d")"
      if grep -q '\[[^]]*\]' "$d/SKILL.md"; then
        warn "$(basename "$d") contient encore des champs entre crochets à compléter ([...])."
      fi
      if [ -d "$dest" ] && [ "$SIMULATION" -eq 0 ]; then
        sauve="$REPO_DIR/.setup-sauvegardes/$ts"
        warn "$(basename "$d") existe déjà dans Hermes. L'ancienne version sera copiée dans .setup-sauvegardes/$ts/."
        if ! ask_yn "Remplacer ?" o; then i=$((i + 1)); continue; fi
        mkdir -p "$sauve"
        cp -R "$dest" "$sauve/"
        rm -rf "$dest"
      fi
      executer "Installer la skill $(basename "$d")" cp -R "$d" "$dest"
      if [ "$LAST_RC" -eq 0 ] || [ "$LAST_RC" -eq 3 ]; then installees="$installees $(basename "$d")"; fi
    fi
    i=$((i + 1))
  done
  installees="${installees# }"
  state_set skills_installees "${installees:-aucune}"
  if [ -n "$installees" ]; then
    executer "Vérifier que Hermes voit les skills" hermes skills list
    say "Pour Telegram, la passerelle doit redémarrer pour ajouter les skills au menu de commandes."
    executer "Redémarrer la passerelle" hermes gateway restart
    say "Test de chaque skill (terminal ou Telegram) : /nom-de-la-skill suivi de la demande."
  fi
}

# ---------------------------------------------------------------------------
# Étape 9 : vérification finale et rapport
# ---------------------------------------------------------------------------

explication_9() {
  say "Reprend 02-installation/verification.md : tests automatiques, puis tests manuels avec le client."
  say "Produit un rapport sans aucun secret, à joindre au procès-verbal."
}

# resultat_rc "si succès" "si échec" : libellé selon LAST_RC.
resultat_rc() {
  case "$LAST_RC" in
    0) printf '%s' "$1" ;;
    2) printf 'passé' ;;
    3) printf 'simulé' ;;
    *) printf '%s' "$2" ;;
  esac
}

controle() {
  # controle cle "Question"
  local k="$1" q="$2" r
  if ask_yn "$q" o; then r="oui"; else r="non"; fi
  if [ "$SIMULATION" -eq 1 ]; then r="simulé (réponse : $r)"; fi
  state_set "verif_$k" "$r"
}

etape_9() {
  local v
  exiger_hermes || return 0
  titre "Tests automatiques"
  executer "Version" hermes --version
  if [ "$SIMULATION" -eq 0 ] && have_hermes; then
    v="$(hermes --version 2>/dev/null | head -1 || true)"
    state_set hermes_version "$v"
  fi
  executer "Diagnostic" hermes doctor
  state_set verif_doctor "$(resultat_rc 'sans erreur' "à revoir (code $LAST_RC)")"
  executer "Fournisseur et modèle" hermes status
  executer "Test local du modèle" hermes chat -Q -q "Réponds OK en français."
  state_set verif_chat "$(resultat_rc 'oui' 'non')"
  executer "État de la passerelle" hermes gateway status
  state_set verif_passerelle "$(resultat_rc 'en marche' 'à revoir')"

  titre "Tests avec le client"
  say "Sur le téléphone du client : ouvrir le bot, envoyer « Bonjour, qui es-tu ? »."
  controle telegram_reponse "Le bot a-t-il répondu en quelques secondes ?"
  say "Envoyer « Quelle heure est-il sur l'ordinateur ? » : la réponse prouve que Hermes agit sur la machine."
  controle telegram_action "Hermes a-t-il donné l'heure de la machine ?"
  say "Depuis un autre compte Telegram (celui de l'intervenant, si le client accepte), écrire au bot."
  controle non_autorise "Le bot a-t-il refusé (pas de réponse, ou code d'appairage) ?"
  say "Dans la conversation du client avec le bot, envoyer /sethome (canal des tâches planifiées)."
  controle sethome "/sethome envoyé ?"
  executer "Redémarrer la passerelle, puis renvoyer un message" hermes gateway restart
  controle redemarrage_passerelle "Après le redémarrage de la passerelle, le bot répond-il ?"
  say "Session interactive : lancer hermes dans un autre Terminal et poser une question simple."
  say "Lecture de fichier : créer test.txt sur le bureau, demander « Lis le fichier test.txt sur mon bureau et résume-le »."
  controle lecture_fichier "Hermes a-t-il lu et résumé le fichier ?"

  titre "Tâche planifiée de test"
  if ask_yn "Créer une tâche ponctuelle dans 5 minutes, livrée sur Telegram ?" o; then
    executer "Tâche planifiée de test" hermes cron create "5m" "Envoie le message : test de tâche planifiée réussi." --deliver telegram --name "Test installation"
    say "Dans 5 minutes : le message doit arriver sur Telegram. Ensuite : hermes cron list (elle ne doit plus être active)."
    state_set verif_cron "créée, réception à confirmer"
  fi

  titre "Sauvegarde initiale"
  say "hermes backup crée une archive zip dans le dossier personnel. Elle contient les secrets du client :"
  say "elle reste chez le client, rangée en lieu sûr ou chiffrée. Ne jamais l'emporter ni l'envoyer."
  if ask_yn "Faire la sauvegarde initiale ?" o; then
    executer "Sauvegarde initiale" hermes backup
    if [ "$LAST_RC" -eq 0 ] || [ "$LAST_RC" -eq 3 ]; then state_set sauvegarde "faite"; fi
  fi

  titre "À faire avant de partir"
  say "- Redémarrer l'ordinateur, rouvrir la session : la passerelle repart seule, le bot répond."
  controle redemarrage_machine "Test de redémarrage de l'ordinateur fait et réussi ?"
  say "- Aucune clé, aucun token affiché dans un chat, un mail ou noté sur papier par l'intervenant."
  controle secrets "Confirmé ?"
  ecrire_rapport
}

nb_ids() {
  local ids
  ids="$(state_get telegram_ids)"
  if [ -z "$ids" ]; then printf '0'; else printf '%s' "$ids" | awk -F, '{print NF}'; fi
}

valeur() {
  local v
  v="$(state_get "$1")"
  printf '%s' "${v:-non renseigné}"
}

ecrire_rapport() {
  local f date_j i suffixe=""
  date_j="$(date '+%Y-%m-%d')"
  if [ "$SIMULATION" -eq 1 ]; then suffixe="-simulation"; fi
  f="$REPO_DIR/rapport-installation-$date_j$suffixe.md"
  {
    printf '# Rapport d%sinstallation de Hermes\n\n' "'"
    if [ "$SIMULATION" -eq 1 ]; then printf '> SIMULATION : aucune commande n%sa été exécutée.\n\n' "'"; fi
    printf 'Date : %s. Assistant : setup.sh %s. Aucun secret dans ce rapport.\n\n' "$(date '+%d/%m/%Y %H:%M')" "$VERSION_ASSISTANT"
    printf '## Client\n\n'
    printf -- '- Nom : %s\n- Entreprise : %s\n- Métier : %s\n- Langue : %s, ton : %s\n\n' \
      "$(valeur client_nom)" "$(valeur client_entreprise)" "$(valeur client_metier)" "$(valeur client_langue)" "$(valeur client_ton)"
    printf '## Installation\n\n'
    printf -- '- Système : %s %s (%s)\n' "$(valeur os | sed 's/^Darwin$/macOS/')" "$(valeur os_version)" "$(valeur architecture)"
    printf -- '- Disposition : %s\n' "$(valeur disposition)"
    printf -- '- Version de Hermes : %s\n' "$(valeur hermes_version)"
    printf -- '- Fournisseur et modèle : %s / %s\n' "$(valeur fournisseur)" "$(valeur modele)"
    printf -- '- Telegram configuré : %s ; utilisateurs autorisés : %s identifiant(s)\n' "$(valeur telegram_configure)" \
      "$(nb_ids)"
    printf -- '- Test d%senvoi Telegram : %s\n' "'" "$(valeur test_telegram_envoi)"
    printf -- '- Passerelle en service : %s\n' "$(valeur passerelle_service)"
    printf -- '- Mise en veille : %s\n' "$(valeur veille)"
    # shellcheck disable=SC2016
    if [ -n "$(state_get veille_retour)" ]; then printf -- '- Pour annuler le réglage de veille : `%s`\n' "$(state_get veille_retour)"; fi
    printf -- '- Mémoire du client : %s ; SOUL.md : %s\n' "$(valeur memoire)" "$(valeur soul)"
    printf -- '- Mode d%sapprobation : %s\n' "'" "$(valeur approbation)"
    printf -- '- Skills installées : %s\n' "$(valeur skills_installees)"
    printf -- '- Sauvegarde initiale : %s\n\n' "$(valeur sauvegarde)"
    printf '## Vérification (02-installation/verification.md)\n\n'
    printf '| Contrôle | Résultat |\n|---|---|\n'
    printf '| hermes doctor | %s |\n' "$(valeur verif_doctor)"
    printf '| Test local du modèle | %s |\n' "$(valeur verif_chat)"
    printf '| Passerelle | %s |\n' "$(valeur verif_passerelle)"
    printf '| Réponse du bot sur Telegram | %s |\n' "$(valeur verif_telegram_reponse)"
    printf '| Action sur la machine depuis Telegram | %s |\n' "$(valeur verif_telegram_action)"
    printf '| Compte non autorisé refusé | %s |\n' "$(valeur verif_non_autorise)"
    printf '| /sethome envoyé | %s |\n' "$(valeur verif_sethome)"
    printf '| Réponse après redémarrage de la passerelle | %s |\n' "$(valeur verif_redemarrage_passerelle)"
    printf '| Lecture d%sun fichier | %s |\n' "'" "$(valeur verif_lecture_fichier)"
    printf '| Tâche planifiée de test | %s |\n' "$(valeur verif_cron)"
    printf '| Redémarrage de l%sordinateur | %s |\n' "'" "$(valeur verif_redemarrage_machine)"
    printf '| Aucun secret exposé | %s |\n\n' "$(valeur verif_secrets)"
    printf '## Étapes\n\n'
    i=1
    while [ "$i" -le "$TOTAL" ]; do
      printf -- '- %d. %s : %s\n' "$i" "${TITRES[$i]}" "$(statut_etape "$i")"
      i=$((i + 1))
    done
    printf '\nCe qui ne passe pas va dans le cahier des charges, section « hors périmètre », avec une solution pour le suivi.\n'
  } > "$f"
  log "RAPPORT $(basename "$f")"
  titre "Récapitulatif"
  sed -n '/^## Installation/,/^## Étapes/p' "$f" | sed '$d'
  ok "Rapport écrit : $(basename "$f") (à joindre au procès-verbal, il ne contient aucun secret)."
  state_set rapport "$(basename "$f")"
}

# ---------------------------------------------------------------------------
# Boucle principale
# ---------------------------------------------------------------------------

lancer_etape() {
  local n="$1" rep
  printf '\n%s========================================================%s\n' "$C_GRAS" "$C_FIN"
  printf '%s Étape %d/%d : %s%s\n' "$C_GRAS" "$n" "$TOTAL" "${TITRES[$n]}" "$C_FIN"
  printf '%s========================================================%s\n' "$C_GRAS" "$C_FIN"
  "explication_$n"
  if [ -n "$(state_get "etape_$n")" ]; then say "(État enregistré : $(statut_etape "$n"))"; fi
  if [ "$OUI" -eq 1 ]; then
    rep="o"
  else
    while true; do
      printf '%s' "[O] lancer l'étape, [p] passer, [q] quitter (reprise possible) : "
      if ! IFS= read -r rep; then rep="q"; say ""; fi
      rep="$(lower "$rep")"
      case "$rep" in ""|o|oui|p|passer|q|quitter) break ;; *) say "Tapez o, p ou q." ;; esac
    done
  fi
  case "$rep" in
    p|passer)
      state_set "etape_$n" "passee"
      log "ETAPE $n passée"
      say "Étape passée. Pour y revenir : ./setup.sh --etape $n"
      return 0 ;;
    q|quitter)
      log "ARRET avant l'étape $n"
      say "Arrêt. Pour reprendre ici : ./setup.sh --reprendre"
      exit 0 ;;
  esac
  STEP_STATUS="fait"
  log "ETAPE $n début : ${TITRES[$n]}"
  "etape_$n"
  state_set "etape_$n" "$STEP_STATUS"
  log "ETAPE $n fin : $STEP_STATUS"
  if [ "$STEP_STATUS" != "fait" ]; then
    warn "Étape $n à reprendre. Relancer plus tard : ./setup.sh --etape $n"
    if ! ask_yn "Passer quand même à l'étape suivante ?" o; then
      say "Arrêt. Pour reprendre : ./setup.sh --reprendre"
      exit 0
    fi
  fi
}

interruption() {
  printf '\n'
  warn "Interrompu. L'état est enregistré. Pour reprendre : ./setup.sh --reprendre"
  log "INTERRUPTION"
  rm -f "$TMP_DIR/memoire.txt" 2>/dev/null || true
  exit 130
}
trap interruption INT TERM

main() {
  local debut n
  if [ "$RECOMMENCER" -eq 1 ]; then rm -f "$STATE_FILE"; fi
  if [ "$MODE" = "liste" ]; then afficher_liste; exit 0; fi

  titre "Assistant d'installation de Hermes Agent ($VERSION_ASSISTANT)"
  say "Repo : $REPO_DIR"
  say "Documentation Hermes : $URL_DOC"
  if [ "$SIMULATION" -eq 1 ]; then
    warn "MODE SIMULATION : les commandes sont affichées, jamais exécutées. Rien n'est installé ni modifié hors du repo."
  fi
  say "Règle de la journée : Hermes prépare, le client valide. Le client saisit lui-même ses mots de passe, clés et tokens."
  log "DEMARRAGE setup.sh $VERSION_ASSISTANT mode=$MODE"

  case "$MODE" in
    reprendre) debut="$(premiere_etape_a_faire)" ;;
    etape) debut="$ETAPE_DEMANDEE" ;;
    *)
      debut=1
      if [ -f "$STATE_FILE" ]; then
        n="$(premiere_etape_a_faire)"
        afficher_liste
        if [ "$n" -le "$TOTAL" ] && ask_yn "Reprendre à l'étape $n ?" o; then debut="$n"; fi
      fi ;;
  esac
  if [ "$debut" -gt "$TOTAL" ]; then
    ok "Toutes les étapes sont terminées ou passées."
    afficher_liste
    say "Pour refaire une étape : ./setup.sh --etape N"
    exit 0
  fi
  n="$debut"
  while [ "$n" -le "$TOTAL" ]; do
    lancer_etape "$n"
    n=$((n + 1))
  done
  titre "Installation terminée"
  afficher_liste
  log "FIN"
  say ""
  say "Le repo peut rester sur la machine du client. Il ne contient aucun secret."
  say "Fichiers locaux : $(basename "$STATE_FILE"), setup.log, rapport-installation-*.md (ignorés par git)."
}

main
