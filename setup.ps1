#Requires -Version 5.1
<#
.SYNOPSIS
  Assistant d'installation de Hermes Agent chez un client (Windows natif, sans WSL).

.DESCRIPTION
  À lancer depuis la racine du repo, après git clone, dans PowerShell (pas en administrateur) :
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
    .\setup.ps1
  Procédures appliquées : 02-installation\windows.md, telegram.md, verification.md et 04-configuration-metier\.
  Détail de chaque étape : 02-installation\assistant-terminal.md

.PARAMETER Simulation
  Affiche chaque commande sans l'exécuter (répétition de la journée).
.PARAMETER Oui
  Répond par défaut à toutes les questions (seulement avec -Simulation).
.PARAMETER Reprendre
  Reprend à la première étape non terminée.
.PARAMETER Etape
  Démarre à l'étape N (1 à 9), puis continue.
.PARAMETER Liste
  Affiche les étapes et leur état, sans rien lancer.
.PARAMETER Recommencer
  Efface l'état enregistré et repart de l'étape 1.
#>
[CmdletBinding()]
param(
  [switch]$Simulation,
  [switch]$Oui,
  [switch]$Reprendre,
  [int]$Etape = 0,
  [switch]$Liste,
  [switch]$Recommencer,
  [switch]$Aide
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { Write-Verbose $_.Exception.Message }

$script:RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $script:RepoDir

$script:VersionAssistant = '1.0.0'
$script:Total = 9
$script:LastRc = 0
$script:StepStatus = 'fait'
$script:Utf8SansBom = New-Object System.Text.UTF8Encoding $false
$script:UrlInstall = 'https://hermes-agent.nousresearch.com/install.ps1'
$script:EstWindows = ($env:OS -eq 'Windows_NT')

$script:Titres = @(
  '',
  'Vérifications préalables',
  'Disposition matérielle',
  'Installation de Hermes',
  "Fournisseur et modèle d'IA",
  'Telegram',
  'Démarrage automatique et mise en veille',
  'Profil et mémoire du client',
  'Installation des skills',
  'Vérification finale et rapport'
)

if ($Aide) {
  Get-Help -Detailed $MyInvocation.MyCommand.Path
  @'
Variables utilisées avec -Oui (facultatives) :
  SETUP_DISPOSITION (1 à 4), SETUP_FOURNISSEUR (1 à 3), SETUP_TELEGRAM_IDS,
  SETUP_NOM, SETUP_ENTREPRISE, SETUP_METIER, SETUP_TON, SETUP_LANGUE,
  SETUP_CLIENT (dossier dans clients\), SETUP_SKILLS ("tout", "aucun" ou "1,3").
Fichiers locaux (ignorés par git) : .setup-state, setup.log, rapport-installation-*.md
'@ | Write-Host
  exit 0
}

if ($Oui -and -not $Simulation) {
  Write-Host "[erreur] -Oui n'est accepté qu'avec -Simulation. Une vraie installation se fait avec le client, question par question." -ForegroundColor Red
  exit 2
}
if ($Etape -ne 0 -and ($Etape -lt 1 -or $Etape -gt $script:Total)) {
  Write-Host "[erreur] Numéro d'étape invalide : $Etape (1 à $($script:Total))." -ForegroundColor Red
  exit 2
}
if (-not $script:EstWindows -and -not $Simulation) {
  Write-Host "[erreur] setup.ps1 est prévu pour Windows. Sur Mac ou Linux : ./setup.sh" -ForegroundColor Red
  exit 2
}

if ($Simulation) { $script:StateFile = Join-Path $script:RepoDir '.setup-state-simulation' }
else { $script:StateFile = Join-Path $script:RepoDir '.setup-state' }
$script:LogFile = Join-Path $script:RepoDir 'setup.log'
$script:TmpDir = Join-Path $script:RepoDir '.setup-tmp'

# La commande hermes est dans %LOCALAPPDATA%\hermes\bin (doc « Installation »). Ajout au PATH de cette session seulement.
if ($script:EstWindows -and $env:LOCALAPPDATA) {
  $env:Path = (Join-Path $env:LOCALAPPDATA 'hermes\bin') + ';' + $env:Path
}

# ---------------------------------------------------------------------------
# Affichage et journal (jamais de secret dans le journal)
# ---------------------------------------------------------------------------

function Say([string]$Texte = '') { Write-Host $Texte }
function Ok([string]$Texte) { Write-Host '[ok] ' -ForegroundColor Green -NoNewline; Write-Host $Texte }
function Warn([string]$Texte) { Write-Host '[attention] ' -ForegroundColor Yellow -NoNewline; Write-Host $Texte }
function Err([string]$Texte) { Write-Host '[erreur] ' -ForegroundColor Red -NoNewline; Write-Host $Texte }
function Titre([string]$Texte) { Write-Host ''; Write-Host $Texte -ForegroundColor White }

function Add-Journal([string]$Texte) {
  $prefixe = ''
  if ($Simulation) { $prefixe = '[simulation] ' }
  $ligne = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ' + $prefixe + $Texte + [Environment]::NewLine
  [System.IO.File]::AppendAllText($script:LogFile, $ligne, $script:Utf8SansBom)
}

# ---------------------------------------------------------------------------
# État (reprise). Jamais de secret dans ce fichier.
# ---------------------------------------------------------------------------

function Get-Etat([string]$Cle) {
  if (-not (Test-Path -LiteralPath $script:StateFile)) { return '' }
  $valeur = ''
  foreach ($l in [System.IO.File]::ReadAllLines($script:StateFile, $script:Utf8SansBom)) {
    if ($l.StartsWith("$Cle=")) { $valeur = $l.Substring($Cle.Length + 1) }
  }
  return $valeur
}

function Set-Etat([string]$Cle, [string]$Valeur) {
  $Valeur = ($Valeur -replace "[`r`n]", ' ')
  $lignes = New-Object System.Collections.Generic.List[string]
  if (Test-Path -LiteralPath $script:StateFile) {
    foreach ($l in [System.IO.File]::ReadAllLines($script:StateFile, $script:Utf8SansBom)) {
      if (-not $l.StartsWith("$Cle=")) { $lignes.Add($l) }
    }
  }
  $lignes.Add("$Cle=$Valeur")
  [System.IO.File]::WriteAllLines($script:StateFile, $lignes.ToArray(), $script:Utf8SansBom)
}

function Get-DefautEtat([string]$Cle, [string]$Defaut) {
  $v = Get-Etat $Cle
  if ($v) { return $v } else { return $Defaut }
}

function Get-StatutEtape([int]$N) {
  switch (Get-Etat "etape_$N") {
    'fait' { return 'terminée' }
    'passee' { return 'passée' }
    'a_reprendre' { return 'à reprendre' }
    '' { return 'à faire' }
    default { return (Get-Etat "etape_$N") }
  }
}

function Show-Liste {
  Titre "Étapes de l'installation"
  for ($i = 1; $i -le $script:Total; $i++) {
    Say ('  {0}. {1} : {2}' -f $i, $script:Titres[$i], (Get-StatutEtape $i))
  }
  Say ''
  Say ("Fichier d'état : " + (Split-Path -Leaf $script:StateFile))
}

function Get-PremiereEtapeAFaire {
  for ($i = 1; $i -le $script:Total; $i++) {
    $s = Get-Etat "etape_$i"
    if ($s -ne 'fait' -and $s -ne 'passee') { return $i }
  }
  return ($script:Total + 1)
}

# ---------------------------------------------------------------------------
# Questions
# ---------------------------------------------------------------------------

function Read-OuiNon([string]$Question, [string]$Defaut = 'o') {
  if ($Defaut -eq 'o') { $hint = '[O/n]' } else { $hint = '[o/N]' }
  if ($Oui) {
    Say "$Question $hint -> $Defaut (réponse par défaut)"
    return ($Defaut -eq 'o')
  }
  while ($true) {
    $r = Read-Host "$Question $hint"
    if ($null -eq $r) { $r = '' }
    $r = $r.Trim().ToLower()
    if ($r -eq '') { return ($Defaut -eq 'o') }
    if (@('o', 'oui', 'y', 'yes') -contains $r) { return $true }
    if (@('n', 'non', 'no') -contains $r) { return $false }
    Say 'Répondez o (oui) ou n (non).'
  }
}

function Get-EnvVar([string]$Nom) {
  if (-not $Nom) { return '' }
  $v = [Environment]::GetEnvironmentVariable($Nom)
  if ($v) { return $v } else { return '' }
}

function Read-Texte([string]$Question, [string]$Defaut = '', [string]$VarEnv = '') {
  $e = Get-EnvVar $VarEnv
  if ($e) { $Defaut = $e }
  if ($Oui) {
    Say "$Question -> $Defaut (réponse par défaut)"
    return $Defaut
  }
  if ($Defaut) { $r = Read-Host "$Question [$Defaut]" } else { $r = Read-Host $Question }
  if (-not $r) { return $Defaut }
  return $r
}

function Read-Choix([string]$Question, [int]$Defaut, [string]$VarEnv, [string[]]$Options) {
  $e = Get-EnvVar $VarEnv
  if ($e -match '^[0-9]+$') { $Defaut = [int]$e }
  Say $Question
  for ($i = 0; $i -lt $Options.Count; $i++) { Say ('  {0}) {1}' -f ($i + 1), $Options[$i]) }
  if ($Oui) {
    Say "Choix -> $Defaut (réponse par défaut)"
    return $Defaut
  }
  while ($true) {
    $r = Read-Host "Votre choix [$Defaut]"
    if (-not $r) { return $Defaut }
    if ($r -match '^[0-9]+$' -and [int]$r -ge 1 -and [int]$r -le $Options.Count) { return [int]$r }
    Say "Tapez un numéro entre 1 et $($Options.Count)."
  }
}

function Wait-Lecture {
  if ($Oui) { return }
  [void](Read-Host 'Appuyez sur Entrée pour continuer')
}

# ---------------------------------------------------------------------------
# Exécution des commandes
# LastRc : 0 succès, 1 échec, 2 passée, 3 simulée.
# ---------------------------------------------------------------------------

function Format-Commande([string]$Commande, [string[]]$Arguments) {
  $parts = @($Commande)
  foreach ($a in $Arguments) {
    if ($a -eq '' -or $a -match '[\s''"$&|;]') { $parts += '"' + $a + '"' } else { $parts += $a }
  }
  return ($parts -join ' ')
}

# La commande ne doit contenir aucun secret.
function Invoke-Action([string]$Description, [string]$Commande, [string[]]$Arguments = @(), [string]$Affichage = '') {
  if (-not $Affichage) { $Affichage = Format-Commande $Commande $Arguments }
  Say ''
  Write-Host 'Action : ' -ForegroundColor Cyan -NoNewline
  Say $Description
  Say "  Commande : $Affichage"
  if ($Simulation) {
    Say '  [simulation] commande affichée, non exécutée.'
    Add-Journal "COMMANDE $Affichage"
    $script:LastRc = 3
    return
  }
  if (-not (Read-OuiNon '  Lancer cette commande ?' 'o')) {
    Say '  Action passée.'
    Add-Journal "PASSEE $Affichage"
    $script:LastRc = 2
    return
  }
  Add-Journal "LANCEE $Affichage"
  $rc = 0
  try {
    $global:LASTEXITCODE = 0
    & $Commande @Arguments
    if ($null -ne $LASTEXITCODE) { $rc = $LASTEXITCODE }
  }
  catch {
    Warn ("Erreur : " + $_.Exception.Message)
    $rc = 1
  }
  Add-Journal "FIN code=$rc $Affichage"
  if ($rc -eq 0) { Ok 'Terminé.' } else { Warn "La commande a renvoyé le code $rc." }
  if ($rc -eq 2 -or $rc -eq 3) { $rc = 1 }
  $script:LastRc = $rc
}

function Test-Hermes { return [bool](Get-Command hermes -ErrorAction SilentlyContinue) }

# Lecture seule, sortie capturée. Rien en simulation.
function Read-Hermes([string[]]$Arguments) {
  if ($Simulation) {
    Say ('  [simulation] lecture non exécutée : hermes ' + ($Arguments -join ' '))
    Add-Journal ('LECTURE hermes ' + ($Arguments -join ' '))
    return ''
  }
  if (-not (Test-Hermes)) { return '' }
  $old = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $global:LASTEXITCODE = 0
    $out = & hermes @Arguments 2>$null
    if ($LASTEXITCODE -ne 0) { return '' }
    if ($null -eq $out) { return '' }
    return (($out | Out-String).Trim())
  }
  catch { return '' }
  finally { $ErrorActionPreference = $old }
}

function Get-HermesHome {
  $p = Read-HermesSilencieux @('config', 'path')
  if ($p) { return (Split-Path -Parent $p) }
  if ($env:HERMES_HOME) { return $env:HERMES_HOME }
  if ($script:EstWindows) { return (Join-Path $env:LOCALAPPDATA 'hermes') }
  return (Join-Path $HOME '.hermes')
}

function Get-HermesEnvPath {
  $p = Read-HermesSilencieux @('config', 'env-path')
  if ($p) { return $p }
  return (Join-Path (Get-HermesHome) '.env')
}

function Read-HermesSilencieux([string[]]$Arguments) {
  if ($Simulation -or -not (Test-Hermes)) { return '' }
  $old = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $out = & hermes @Arguments 2>$null
    if ($LASTEXITCODE -ne 0 -or $null -eq $out) { return '' }
    return (($out | Out-String).Trim())
  }
  catch { return '' }
  finally { $ErrorActionPreference = $old }
}

function Assert-Hermes {
  if ($Simulation -or (Test-Hermes)) { return $true }
  Err "La commande hermes est introuvable. Faites d'abord l'étape 3 (.\setup.ps1 -Etape 3), ou ouvrez un nouveau PowerShell."
  $script:StepStatus = 'a_reprendre'
  return $false
}

function Show-AvertissementSecret {
  Say ''
  Warn "Saisie d'un secret. Le client tape lui-même. L'intervenant ne regarde pas l'écran."
  Say "  En distanciel : le client met le partage d'écran en pause, ou l'intervenant annonce « je ne regarde pas »."
  Say '  Le secret n''est jamais affiché, ni écrit dans setup.log ou dans le rapport.'
}

# Écrit CLE=VALEUR dans le .env de Hermes (méthode « Manual Configuration » de la doc Telegram).
# UTF-8 sans BOM (la doc Windows signale les problèmes de BOM). Valeur jamais affichée ni journalisée.
function Set-EnvHermes([string]$Fichier, [string]$Cle, [string]$Valeur) {
  $lignes = New-Object System.Collections.Generic.List[string]
  if (Test-Path -LiteralPath $Fichier) {
    foreach ($l in [System.IO.File]::ReadAllLines($Fichier, $script:Utf8SansBom)) {
      if (-not $l.StartsWith("$Cle=")) { $lignes.Add($l) }
    }
  }
  else {
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Fichier))
  }
  $lignes.Add("$Cle=$Valeur")
  [System.IO.File]::WriteAllLines($Fichier, $lignes.ToArray(), $script:Utf8SansBom)
  Add-Journal "ECRITURE $Cle dans .env (valeur non journalisée)"
}

function Get-ResultatRc([string]$SiOk, [string]$SiEchec) {
  switch ($script:LastRc) {
    0 { return $SiOk }
    2 { return 'passé' }
    3 { return 'simulé' }
    default { return $SiEchec }
  }
}

# ---------------------------------------------------------------------------
# Étape 1 : vérifications préalables
# ---------------------------------------------------------------------------

function Show-Explication1 {
  Say "Contrôle de Windows, de l'espace disque, de la connexion et des droits."
  Say "Rien n'est installé ni modifié pendant cette étape (lecture seule, même en vraie installation)."
}

function Invoke-Etape1 {
  $bloquant = $false
  if ($script:EstWindows) {
    $v = [Environment]::OSVersion.Version
    $nom = 'Windows'
    try { $nom = (Get-CimInstance Win32_OperatingSystem).Caption } catch { Write-Verbose $_.Exception.Message }
    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
    Ok "Système : $nom, version $v ($arch)"
    if ($v.Major -lt 10) {
      Err 'Windows 10 ou 11 nécessaire (doc « Windows (Native) Guide »).'
      $bloquant = $true
    }
    elseif ($v.Build -ge 22621) {
      Ok 'Windows 11 22H2 ou plus récent : ligne de commande, et aussi paquet Hermes Desktop (MSIX) possible.'
    }
    else {
      Warn 'Windows 10 ou Windows 11 avant 22H2 : ligne de commande seulement (pas de paquet MSIX). Cet assistant utilise la ligne de commande.'
    }
    if ($arch -eq 'ARM64') {
      Warn 'Windows ARM : pris en charge, avec limites (pas de transcription vocale locale Faster-Whisper, Chromium x64 émulé).'
    }
    Set-Etat 'os' 'Windows'
    Set-Etat 'os_version' "$nom $v"
    Set-Etat 'architecture' $arch
    $admin = $false
    try {
      $id = [Security.Principal.WindowsIdentity]::GetCurrent()
      $admin = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    }
    catch { Write-Verbose $_.Exception.Message }
    if ($admin) {
      Warn "PowerShell est ouvert en administrateur. Ce n'est pas nécessaire : fermez-le et rouvrez PowerShell normalement (doc)."
      $bloquant = $true
    }
    else {
      Ok "PowerShell ouvert sans droits administrateur (normal). Une validation UAC sera demandée une fois à l'étape 6."
    }
    $drive = New-Object System.IO.DriveInfo ($env:SystemDrive)
  }
  else {
    Warn 'Simulation hors Windows : les informations système ci-dessous sont celles de cette machine.'
    Set-Etat 'os' 'Windows (simulation hors Windows)'
    Set-Etat 'os_version' ([Environment]::OSVersion.VersionString)
    Set-Etat 'architecture' ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString())
    $drive = New-Object System.IO.DriveInfo ('/')
  }
  $libre = [math]::Floor($drive.AvailableFreeSpace / 1GB)
  if ($libre -ge 10) { Ok "Espace disque libre : $libre Go." }
  else { Warn "Espace disque libre : $libre Go. Prévoir au moins 10 Go (valeur de prudence, la doc ne donne pas de chiffre)." }
  Set-Etat 'disque_libre_go' "$libre"

  Ok ("Stratégie d'exécution de cette session : " + (Get-ExecutionPolicy))
  if (Get-Command git -ErrorAction SilentlyContinue) { Ok 'Git présent.' }
  else { Ok "Git absent : l'installateur de Hermes installe une version vérifiée de Git for Windows (doc)." }

  try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { Write-Verbose $_.Exception.Message }
  try {
    [void](Invoke-WebRequest -Uri $script:UrlInstall -UseBasicParsing -TimeoutSec 15)
    Ok 'Connexion au site de Hermes : OK.'
  }
  catch {
    Warn "Le site de Hermes ne répond pas ($($script:UrlInstall)). Vérifier internet, proxy ou pare-feu."
    $bloquant = $true
  }
  $telegramOk = $false
  try { [void](Invoke-WebRequest -Uri 'https://api.telegram.org' -UseBasicParsing -TimeoutSec 15 -MaximumRedirection 0); $telegramOk = $true }
  catch { if ($_.Exception.PSObject.Properties['Response'] -and $_.Exception.Response) { $telegramOk = $true } }
  if ($telegramOk) { Ok 'Connexion à Telegram (api.telegram.org) : OK.' }
  else { Warn 'api.telegram.org injoignable : la passerelle Telegram ne marchera pas sur ce réseau.' }

  if (Test-Hermes) {
    Warn ('Hermes est déjà présent : ' + (Get-Command hermes).Source + ". L'étape 3 proposera de garder ou de mettre à jour.")
    Set-Etat 'hermes_deja_present' 'oui'
  }
  else {
    Ok "Hermes n'est pas encore installé."
    Set-Etat 'hermes_deja_present' 'non'
  }
  if ($bloquant) {
    Warn 'Au moins un point bloquant. Corrigez-le avant l''étape 3, ou continuez si vous savez pourquoi.'
    if (-not (Read-OuiNon 'Continuer quand même ?' 'n')) { $script:StepStatus = 'a_reprendre' }
  }
}

# ---------------------------------------------------------------------------
# Étape 2 : disposition
# ---------------------------------------------------------------------------

function Show-Explication2 {
  Say 'Où tourne Hermes et comment le client y accède. Choix fait au cadrage (02-installation\dispositions.md).'
}

function Invoke-Etape2 {
  $c = Read-Choix 'Disposition retenue dans le cahier des charges :' 1 'SETUP_DISPOSITION' @(
    'Ordinateur fixe seul',
    'Ordinateur fixe + ordinateur portable',
    'Ordinateur portable seul',
    'Serveur (VPS Linux)')
  switch ($c) {
    1 {
      Set-Etat 'disposition' 'fixe'
      Titre 'Conséquences : fixe seul'
      Say '- Hermes, sa passerelle et ses tâches planifiées tournent sur ce fixe.'
      Say "- La mise en veille sera désactivée à l'étape 6."
      Say "- La passerelle démarre à l'ouverture de session Windows. Prévoir la reconnexion après les redémarrages de mise à jour."
      Say '- Depuis le téléphone : Telegram.'
    }
    2 {
      Set-Etat 'disposition' 'fixe-portable'
      Titre 'Conséquences : fixe + portable'
      Say "- Hermes tourne sur le fixe. Le portable n'a pas son propre Hermes : c'est un poste d'accès."
      Say '- Accès depuis le portable : Telegram Desktop ou Telegram Web (recommandé), ou Jump Desktop vers le fixe.'
      Say '- Ne jamais installer un deuxième Hermes avec le même bot Telegram : les deux se gênent.'
      Say '- Ne jamais synchroniser le dossier de données Hermes (OneDrive, Dropbox). On synchronise les documents, pas Hermes.'
      if (-not (Read-OuiNon 'Cet ordinateur est-il bien le fixe ?' 'o')) {
        Warn 'Lancez cet assistant sur le fixe. Sur le portable : installer seulement Telegram Desktop.'
        $script:StepStatus = 'a_reprendre'
        return
      }
    }
    3 {
      Set-Etat 'disposition' 'portable'
      Titre 'Conséquences : portable seul'
      Warn 'Quand le portable est fermé, en veille ou éteint :'
      Say "- Telegram : le bot ne répond pas. Les messages attendent jusqu'à 24 heures chez Telegram,"
      Say "  puis Hermes y répond à la réouverture. Au-delà de 24 heures, ils sont perdus pour Hermes."
      Say '- Tâches planifiées : elles ne se lancent pas. Au retour, rattrapage selon le réglage --catch-up de chaque tâche.'
      Say "- Fermer le capot met en veille selon le réglage « Lorsque je ferme le capot » (Options d'alimentation)."
      Say "Réglages recommandés : tâches à des heures où le portable est ouvert, rattrapage activé sur les tâches importantes,"
      Say 'veille désactivée sur secteur pendant les heures de travail.'
      Say "À dire au client : « Si votre portable est fermé, Hermes ne vous répond pas sur Telegram. Il vous répondra à la réouverture. »"
      Say 'Si ces limites gênent le client : option serveur (cas 4), éventuellement au suivi J+30.'
      if (-not (Read-OuiNon 'Le client a compris et accepte ces limites ?' 'o')) {
        Warn 'Revoir la disposition avec le client (cas 4 : serveur).'
        $script:StepStatus = 'a_reprendre'
        return
      }
    }
    4 {
      Set-Etat 'disposition' 'serveur'
      Titre 'Conséquences : serveur'
      Say "- Disponible 24 h/24, indépendant de l'ordinateur du client."
      Say "- Hermes n'a pas accès aux fichiers de l'ordinateur du client : documents dans un espace en ligne connecté."
      Say '- Abonnement mensuel en plus. Administration Linux à contractualiser.'
      Warn "Le serveur est sous Linux : copiez le repo sur le serveur et lancez ./setup.sh par SSH. setup.ps1 ne l'installe pas."
      Say 'Sur ce PC Windows, seulement Telegram Desktop (ou Hermes Desktop connecté au serveur, à tester avant de le proposer).'
      $script:StepStatus = 'a_reprendre'
      if (Read-OuiNon "Arrêter l'assistant ici ?" 'o') {
        Set-Etat 'etape_2' 'a_reprendre'
        Say 'Arrêt. Sur le serveur : ./setup.sh'
        exit 0
      }
      return
    }
  }
  Ok ('Disposition enregistrée : ' + (Get-Etat 'disposition'))
}

# ---------------------------------------------------------------------------
# Étape 3 : installation
# ---------------------------------------------------------------------------

function Show-Explication3 {
  Say 'Installation officielle en ligne de commande, sans WSL (02-installation\windows.md, option A).'
  Say "Hermes va dans %LOCALAPPDATA%\hermes\. La commande hermes est ajoutée au PATH de l'utilisateur."
  Say "Pas besoin de droits administrateur. L'assistant de configuration de Hermes est lancé aux étapes 4 et 5."
}

function Invoke-Etape3 {
  if ((Test-Hermes) -and -not $Simulation) {
    $v = Read-Hermes @('--version')
    Ok "Hermes est déjà installé : $(($v -split "`n")[0])"
    $c = Read-Choix 'Que faire ?' 1 '' @('Garder cette installation', 'Mettre à jour (hermes update)')
    if ($c -eq 2) { Invoke-Action 'Mettre à jour Hermes' 'hermes' @('update') }
  }
  else {
    $ligne = "& ([scriptblock]::Create((irm $($script:UrlInstall)))) -NonInteractive"
    # Lancé dans un PowerShell séparé : un « exit » de l'installateur ne ferme pas cet assistant.
    $ps = (Get-Process -Id $PID).Path
    Invoke-Action 'Installer Hermes (installateur officiel)' $ps @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', $ligne) $ligne
    if ($script:LastRc -eq 2) { $script:StepStatus = 'a_reprendre'; return }
    if ($script:LastRc -eq 1) {
      Err "L'installation a échoué. Lire la sortie ci-dessus et %LOCALAPPDATA%\hermes\logs\install.log, puis : .\setup.ps1 -Etape 3"
      $script:StepStatus = 'a_reprendre'
      return
    }
    if (-not $Simulation -and -not (Test-Hermes)) {
      $exe = Join-Path $env:LOCALAPPDATA 'hermes\bin\hermes.exe'
      if (Test-Path -LiteralPath $exe) { $env:Path = (Split-Path -Parent $exe) + ';' + $env:Path }
    }
    if (-not $Simulation -and -not (Test-Hermes)) {
      Err 'La commande hermes reste introuvable. Ouvrir un nouveau PowerShell, puis : .\setup.ps1 -Etape 3'
      $script:StepStatus = 'a_reprendre'
      return
    }
  }
  Invoke-Action 'Afficher la version installée' 'hermes' @('--version')
  $v = Read-HermesSilencieux @('--version')
  if ($v) { Set-Etat 'hermes_version' (($v -split "`n")[0]) }
  Invoke-Action "Diagnostic de l'installation" 'hermes' @('doctor')
  Say ''
  Say 'Dans les prochains PowerShell, la commande hermes sera disponible directement.'
  Say 'Application Hermes Desktop (facultatif, plus tard) : hermes desktop (durée de construction à vérifier).'
}

# ---------------------------------------------------------------------------
# Étape 4 : fournisseur et modèle
# ---------------------------------------------------------------------------

function Show-Explication4 {
  Say "Choix du fournisseur et du modèle avec l'assistant officiel de Hermes."
  Say 'Le client saisit lui-même sa clé ou se connecte (OAuth). La clé va dans le .env de Hermes.'
  Say "Ne pas mettre de clé dans les variables d'environnement Windows. Cet assistant n'écrit jamais la configuration à la main."
}

function Invoke-Etape4 {
  if (-not (Assert-Hermes)) { return }
  $c = Read-Choix 'Fournisseur prévu dans le cahier des charges :' 1 'SETUP_FOURNISSEUR' @(
    'Nous Portal (abonnement, recommandé par la doc sur Windows) : hermes setup --portal',
    'Autre fournisseur (OpenRouter, Anthropic, OpenAI, Mistral, local...) : hermes model',
    'Assistant complet de Hermes : hermes setup')
  Show-AvertissementSecret
  switch ($c) {
    1 { Invoke-Action 'Connexion à Nous Portal, choix du modèle et des outils' 'hermes' @('setup', '--portal') }
    2 { Invoke-Action 'Choix du fournisseur et du modèle' 'hermes' @('model') }
    3 {
      Say "L'assistant complet propose aussi la messagerie. Vous pouvez passer Telegram : l'étape 5 s'en occupe."
      Invoke-Action 'Assistant complet de configuration' 'hermes' @('setup')
    }
  }
  if ($script:LastRc -eq 1) {
    Warn "L'assistant de Hermes s'est arrêté en erreur. Relancer l'étape : .\setup.ps1 -Etape 4"
    $script:StepStatus = 'a_reprendre'
  }
  $p = Read-Hermes @('config', 'get', 'model.provider')
  $m = Read-Hermes @('config', 'get', 'model.default')
  if ($p -or $m) {
    Ok "Fournisseur : $p, modèle : $m"
    Set-Etat 'fournisseur' $p
    Set-Etat 'modele' $m
  }
  Invoke-Action 'Test immédiat du modèle' 'hermes' @('chat', '-Q', '-q', 'Bonjour, réponds en une phrase en français.')
  if ($script:LastRc -eq 1) {
    Warn 'Pas de réponse du modèle. Clé refusée ? Relancer hermes model (le client resaisit la clé).'
    $script:StepStatus = 'a_reprendre'
  }
  Invoke-Action 'État des composants' 'hermes' @('status')
}

# ---------------------------------------------------------------------------
# Étape 5 : Telegram
# ---------------------------------------------------------------------------

function Show-Explication5 {
  Say 'Le client crée son bot sur son téléphone avec BotFather, puis le relie à Hermes.'
  Say 'Seuls les identifiants Telegram autorisés pourront parler au bot (02-installation\telegram.md).'
}

function Show-GuideBotFather {
  Titre '1. Créer le bot (sur le téléphone du client)'
  Say '  1. Dans Telegram, chercher @BotFather (compte officiel, coche bleue) ou ouvrir https://t.me/BotFather'
  Say '  2. Envoyer /newbot'
  Say '  3. Choisir un nom affiché, par exemple « Assistant Dupont »'
  Say "  4. Choisir un nom d'utilisateur unique qui finit par bot, par exemple dupont_assistant_bot"
  Say "  5. BotFather répond avec le token (123456789:ABC...). Le garder à l'écran, ne le copier nulle part."
  Say "  S'il fuit : /revoke dans BotFather, puis remplacer le token dans Hermes."
  Titre "2. Trouver l'identifiant numérique du client"
  Say '  1. Dans Telegram, écrire à @userinfobot'
  Say "  2. Il répond avec un numéro (ex. 123456789). Ce n'est pas le nom d'utilisateur."
  Say '  Plusieurs utilisateurs : chacun fait la même chose. Numéros séparés par des virgules.'
  Wait-Lecture
}

function Invoke-Etape5 {
  if (-not (Assert-Hermes)) { return }
  Show-GuideBotFather
  while ($true) {
    $ids = (Read-Texte 'Identifiant(s) Telegram autorisé(s), séparés par des virgules' (Get-Etat 'telegram_ids') 'SETUP_TELEGRAM_IDS') -replace '\s', ''
    if (-not $ids -and $Oui) { $ids = '123456789' }
    if ($ids -match '^[0-9]+(,[0-9]+)*$') { break }
    Warn 'Format attendu : des chiffres, séparés par des virgules (ex. 123456789,987654321).'
    if ($Oui) { $ids = '123456789'; break }
  }
  Set-Etat 'telegram_ids' $ids
  $premier = ($ids -split ',')[0]

  Titre '3. Relier le bot à Hermes'
  $methode = Read-Choix 'Méthode :' 1 '' @(
    'Assistant officiel de Hermes : hermes gateway setup (recommandé)',
    'Saisie masquée dans cet assistant (écrit le fichier .env, méthode manuelle de la doc)')
  Show-AvertissementSecret
  if ($methode -eq 1) {
    Say "Dans l'assistant de Hermes :"
    Say '  - choisir Telegram ;'
    Say "  - méthode [1] Automatique (QR code) ou [2] Manuelle (coller le token, il ne s'affiche pas) ;"
    Say "  - identifiants autorisés : taper $ids ;"
    Say "  - canal maison (home channel) : accepter l'identifiant proposé ;"
    Say "  - s'il propose de démarrer ou d'installer la passerelle : oui (l'étape 6 vérifie)."
    Invoke-Action "Configurer Telegram avec l'assistant de Hermes" 'hermes' @('gateway', 'setup')
  }
  else {
    $envf = Get-HermesEnvPath
    Say "Fichier de secrets de Hermes : $envf"
    if ($Simulation) {
      Say '  [simulation] saisie masquée du token non demandée.'
      Say "  [simulation] écriture de TELEGRAM_BOT_TOKEN, TELEGRAM_ALLOWED_USERS=$ids, TELEGRAM_HOME_CHANNEL=$premier dans $envf"
      Add-Journal 'ECRITURE simulée TELEGRAM_BOT_TOKEN, TELEGRAM_ALLOWED_USERS, TELEGRAM_HOME_CHANNEL'
    }
    elseif (Read-OuiNon 'Le client est prêt à coller le token ?' 'o') {
      $tok = ''
      while ($true) {
        $sec = Read-Host "Token du bot (rien ne s'affiche, Entrée pour valider)" -AsSecureString
        $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
        try { $tok = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
        finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
        if ($tok -match '^[0-9]+:[A-Za-z0-9_-]+$') { break }
        Warn 'Format invalide. Attendu : chiffres, deux-points, puis lettres et chiffres.'
        $tok = ''
        if (-not (Read-OuiNon 'Réessayer ?' 'o')) { break }
      }
      if ($tok) {
        Set-EnvHermes $envf 'TELEGRAM_BOT_TOKEN' $tok
        $tok = ''
        Set-EnvHermes $envf 'TELEGRAM_ALLOWED_USERS' $ids
        Set-EnvHermes $envf 'TELEGRAM_HOME_CHANNEL' $premier
        Ok 'Token, utilisateurs autorisés et canal maison enregistrés (valeur du token non affichée).'
      }
      else { $script:StepStatus = 'a_reprendre' }
    }
  }

  Titre "4. Contrôle de la restriction d'accès"
  if ($Simulation) {
    [void](Read-Hermes @('config', 'get', 'TELEGRAM_ALLOWED_USERS'))
    [void](Read-Hermes @('config', 'get', 'TELEGRAM_BOT_TOKEN'))
    [void](Read-Hermes @('config', 'get', 'GATEWAY_ALLOW_ALL_USERS'))
  }
  else {
    if (Read-HermesSilencieux @('config', 'get', 'TELEGRAM_BOT_TOKEN')) { Ok 'Token Telegram présent (non affiché).' }
    else { Warn 'Aucun token Telegram trouvé. Refaire cette étape : .\setup.ps1 -Etape 5'; $script:StepStatus = 'a_reprendre' }
    $verif = (Read-HermesSilencieux @('config', 'get', 'TELEGRAM_ALLOWED_USERS')) -replace '[\s"]', ''
    if ($verif -eq $ids) { Ok "Utilisateurs autorisés : $verif" }
    else { Warn "TELEGRAM_ALLOWED_USERS vaut « $verif », attendu « $ids ». Corriger avec hermes gateway setup."; $script:StepStatus = 'a_reprendre' }
    $ouvert = (Read-HermesSilencieux @('config', 'get', 'GATEWAY_ALLOW_ALL_USERS')).ToLower()
    if (@('true', '1', 'yes') -contains $ouvert) {
      Err "GATEWAY_ALLOW_ALL_USERS est activé : n'importe qui peut piloter l'ordinateur. À retirer du .env."
      $script:StepStatus = 'a_reprendre'
    }
    else { Ok 'Accès ouvert à tous : désactivé (normal).' }
  }
  Set-Etat 'telegram_configure' 'oui'

  Titre "5. Test d'envoi"
  Say 'Sur le téléphone, le client ouvre son bot et envoie /start (sans cela, le bot ne peut pas lui écrire).'
  Wait-Lecture
  Invoke-Action 'Envoyer un message de test au client sur Telegram' 'hermes' @('send', '--to', "telegram:$premier",
    "Bonjour, ceci est un test de l'installation de votre assistant Hermes. Vous pouvez ignorer ce message.")
  if ($script:LastRc -eq 0 -or $script:LastRc -eq 3) {
    if (Read-OuiNon 'Le client a-t-il reçu le message sur son téléphone ?' 'o') {
      if ($Simulation) { Set-Etat 'test_telegram_envoi' 'simulé' } else { Set-Etat 'test_telegram_envoi' 'réussi' }
      Ok 'Envoi Telegram vérifié.'
    }
    else {
      Set-Etat 'test_telegram_envoi' 'échec'
      Warn "Pas reçu : vérifier le token, l'identifiant (numéro, pas nom d'utilisateur) et que /start a été envoyé."
    }
  }
  else { Set-Etat 'test_telegram_envoi' 'non fait' }
  Say "La réponse du bot aux messages du client sera testée après l'étape 6 (passerelle démarrée)."
}

# ---------------------------------------------------------------------------
# Étape 6 : passerelle et veille
# ---------------------------------------------------------------------------

function Show-Explication6 {
  Say 'La passerelle reçoit les messages Telegram et lance les tâches planifiées.'
  Say "hermes gateway install crée la tâche planifiée Hermes_Gateway, lancée à l'ouverture de session,"
  Say 'sans droits élevés (une validation UAC à l''enregistrement). Puis réglage de la mise en veille, avec accord du client.'
}

function Invoke-Etape6 {
  if (-not (Assert-Hermes)) { return }
  $disp = Get-Etat 'disposition'
  Say 'Une fenêtre UAC peut apparaître : le client clique lui-même sur Oui (à distance, la fenêtre UAC peut ne pas être contrôlable).'
  Invoke-Action "Installer le démarrage automatique de la passerelle (tâche planifiée à l'ouverture de session)" 'hermes' @('gateway', 'install')
  if ($script:LastRc -eq 0 -or $script:LastRc -eq 3) { Set-Etat 'passerelle_service' 'installée (tâche planifiée Hermes_Gateway)' }
  if ($script:LastRc -eq 1) { $script:StepStatus = 'a_reprendre' }
  Invoke-Action "Vérifier l'état de la passerelle" 'hermes' @('gateway', 'status')
  Invoke-Action 'Vérifier la tâche planifiée (lecture seule)' 'schtasks' @('/Query', '/TN', 'Hermes_Gateway', '/V', '/FO', 'LIST')
  if ($script:LastRc -eq 1) { Say "  Si la tâche n'existe pas, Hermes a pu passer par le dossier Démarrage (stratégie de groupe). hermes gateway status le précise." }
  Say ''
  Say "La passerelle tourne seulement quand la session Windows du client est ouverte."
  Say "Après un redémarrage de mise à jour, il faut rouvrir la session. Ouverture de session automatique : à évaluer avec le client."

  Titre 'Mise en veille'
  Say 'Un PC en veille ne répond plus sur Telegram et ne lance pas les tâches planifiées.'
  if ($disp -eq 'portable') {
    Say "Portable : fermer le capot met en veille selon le réglage « Lorsque je ferme le capot » (Panneau de configuration, Options d'alimentation, à vérifier)."
    Say 'On peut seulement empêcher la veille quand il est branché sur secteur.'
  }
  else { Say 'Fixe : désactiver la veille sur secteur est recommandé (windows.md, étape 4).' }
  $avant = ''
  if (-not $Simulation) {
    try {
      $lignes = @(& powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE 2>$null | Where-Object { $_ -match ':\s*0x[0-9a-fA-F]+\s*$' })
      if ($lignes.Count -ge 2) {
        $hex = ($lignes[$lignes.Count - 2] -replace '^.*:\s*0x', '').Trim()
        $avant = [string]([Convert]::ToInt64($hex, 16) / 60)
        Say "Réglage actuel sur secteur : veille après $avant minute(s) (0 = jamais). Lecture à vérifier selon la langue de Windows."
      }
    }
    catch { Write-Verbose $_.Exception.Message }
  }
  else { Say '  [simulation] lecture non exécutée : powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE' }
  if ($avant -eq '0') {
    Ok 'La veille sur secteur est déjà désactivée.'
    Set-Etat 'veille' 'déjà désactivée sur secteur'
    return
  }
  Say 'Proposition : powercfg /change standby-timeout-ac 0 (commande Windows : jamais de veille sur secteur ; l''écran peut toujours s''éteindre).'
  Say 'Équivalent manuel : Paramètres, Système, Alimentation (libellés selon la version de Windows, à vérifier).'
  if (Read-OuiNon 'Le client accepte-t-il de désactiver la veille sur secteur ?' 'o') {
    Invoke-Action 'Désactiver la veille sur secteur' 'powercfg' @('/change', 'standby-timeout-ac', '0')
    if ($script:LastRc -eq 0) {
      Set-Etat 'veille' "désactivée sur secteur (avant : $avant min)"
      if ($avant) {
        Set-Etat 'veille_retour' "powercfg /change standby-timeout-ac $avant"
        Say "Pour revenir en arrière : powercfg /change standby-timeout-ac $avant"
      }
    }
    elseif ($script:LastRc -eq 3) { Set-Etat 'veille' 'simulé' }
  }
  else { Set-Etat 'veille' 'non modifiée (refus du client)' }
}

# ---------------------------------------------------------------------------
# Étape 7 : profil et mémoire
# ---------------------------------------------------------------------------

function Show-Explication7 {
  Say 'Quelques questions simples. Les réponses sont enregistrées par Hermes lui-même, avec son outil memory'
  Say '(doc « Persistent Memory »), dans USER.md et MEMORY.md. Puis la personnalité (SOUL.md), facultative.'
}

function Invoke-Etape7 {
  if (-not (Assert-Hermes)) { return }
  $nom = Read-Texte 'Prénom et nom du client' (Get-Etat 'client_nom') 'SETUP_NOM'
  if (-not $nom) { $nom = 'Client' }
  $entreprise = Read-Texte 'Entreprise' (Get-Etat 'client_entreprise') 'SETUP_ENTREPRISE'
  $metier = Read-Texte 'Métier et ville (ex. plombier à Lyon, 3 salariés)' (Get-Etat 'client_metier') 'SETUP_METIER'
  $ton = Read-Texte 'Ton avec ses clients' (Get-DefautEtat 'client_ton' 'vouvoiement, courtois et direct') 'SETUP_TON'
  $langue = Read-Texte 'Langue de travail' (Get-DefautEtat 'client_langue' 'français') 'SETUP_LANGUE'
  $interdits = Read-Texte 'Dossiers ou comptes auxquels Hermes ne doit jamais toucher (facultatif)' '' ''
  Set-Etat 'client_nom' $nom
  Set-Etat 'client_entreprise' $entreprise
  Set-Etat 'client_metier' $metier
  Set-Etat 'client_ton' $ton
  Set-Etat 'client_langue' $langue
  Say ''
  Say "Règle ajoutée d'office : aucun mail ni message ne part sans validation explicite du client."

  $texte = New-Object System.Text.StringBuilder
  [void]$texte.AppendLine('Utilise ton outil memory pour enregistrer ces informations sur moi (cible user), puis réponds seulement « Mémoire enregistrée » :')
  $ligne = "- Je suis $nom"
  if ($metier) { $ligne += ", $metier" }
  if ($entreprise) { $ligne += ", entreprise $entreprise" }
  [void]$texte.AppendLine($ligne + '.')
  [void]$texte.AppendLine("- Langue de travail : $langue. Ton avec mes clients : $ton.")
  if ($interdits) { [void]$texte.AppendLine("- Ne jamais toucher à : $interdits.") }
  [void]$texte.AppendLine('- Aucun mail ni message ne part sans ma validation explicite.')
  [void](New-Item -ItemType Directory -Force -Path $script:TmpDir)
  $fichier = Join-Path $script:TmpDir 'memoire.txt'
  [System.IO.File]::WriteAllText($fichier, $texte.ToString(), $script:Utf8SansBom)
  Say ''
  Say 'Texte envoyé à Hermes :'
  foreach ($l in ($texte.ToString().TrimEnd() -split "`r?`n")) { Say "  | $l" }
  try { Invoke-Action 'Faire enregistrer le profil par Hermes (outil memory)' 'hermes' @('chat', '-Q', '--query-file', $fichier) }
  finally { Remove-Item -LiteralPath $fichier -Force -ErrorAction SilentlyContinue }

  $home_ = Get-HermesHome
  $mem = Join-Path $home_ 'memories'
  if ($Simulation) {
    Say "  [simulation] contrôle non exécuté : recherche du nom dans $(Join-Path $mem 'USER.md') et MEMORY.md"
    Set-Etat 'memoire' 'simulée'
  }
  else {
    $trouve = $false
    foreach ($f in @('USER.md', 'MEMORY.md')) {
      $p = Join-Path $mem $f
      if ((Test-Path -LiteralPath $p) -and ([System.IO.File]::ReadAllText($p).IndexOf($nom, [StringComparison]::OrdinalIgnoreCase) -ge 0)) { $trouve = $true }
    }
    if ($trouve) { Ok 'Le profil est bien écrit dans la mémoire de Hermes.'; Set-Etat 'memoire' 'enregistrée et vérifiée' }
    else {
      Warn "Le nom n'apparaît pas dans $mem. Certains modèles disent « c'est noté » sans enregistrer (doc)."
      Say '  Relancer l''étape, ou le demander dans une session hermes, puis vérifier USER.md.'
      Set-Etat 'memoire' 'à vérifier'
    }
  }

  Titre 'Personnalité (SOUL.md, facultatif)'
  if ($entreprise) { $nomEnt = $entreprise } else { $nomEnt = "l'entreprise du client" }
  $soulTexte = "Tu es l'assistant de $nomEnt. Tu réponds en $langue, de façon brève et concrète.`n" +
    "Tu vouvoies les clients de l'entreprise. Tu ne promets jamais un prix, un délai ou une date sans validation.`n" +
    "Tu prépares, l'utilisateur valide : aucun envoi sortant sans son accord explicite.`n"
  Say "SOUL.md définit l'identité de l'assistant (doc « Personality & SOUL.md »). Proposition :"
  foreach ($l in ($soulTexte.TrimEnd() -split "`n")) { Say "  | $l" }
  $soul = Join-Path $home_ 'SOUL.md'
  if (Read-OuiNon "Écrire ce SOUL.md (l'ancien est sauvegardé à côté) ?" 'o') {
    if ($Simulation) {
      Say "  [simulation] copie de $soul en SOUL.md.avant-setup-<date>, puis écriture du nouveau SOUL.md"
      Add-Journal 'ECRITURE simulée SOUL.md'
    }
    else {
      $ts = Get-Date -Format 'yyyyMMdd-HHmmss'
      if (Test-Path -LiteralPath $soul) { Copy-Item -LiteralPath $soul -Destination "$soul.avant-setup-$ts"; Ok "Ancien SOUL.md sauvegardé : SOUL.md.avant-setup-$ts" }
      [System.IO.File]::WriteAllText($soul, $soulTexte, $script:Utf8SansBom)
      Add-Journal 'ECRITURE SOUL.md'
      Ok 'SOUL.md écrit (UTF-8 sans BOM).'
    }
    Set-Etat 'soul' 'écrit'
  }
  else { Set-Etat 'soul' 'inchangé' }

  Titre 'Garde-fous (04-configuration-metier\05-garde-fous.md)'
  Say "Mode d'approbation des commandes sensibles : smart par défaut. manual = validation systématique."
  if (Read-OuiNon 'Client prudent : passer en mode manual ?' 'n') {
    Invoke-Action 'Validation systématique des commandes dangereuses' 'hermes' @('config', 'set', 'approvals.mode', 'manual')
    Set-Etat 'approbation' 'manual'
  }
  else { Set-Etat 'approbation' 'smart (défaut)' }
  if (Read-OuiNon 'Mettre en attente les écritures en mémoire faites depuis Telegram (memory.write_approval) ?' 'n') {
    Invoke-Action 'Contrôle des écritures en mémoire' 'hermes' @('config', 'set', 'memory.write_approval', 'true')
    Set-Etat 'memoire_validation' 'activée'
  }
  Say "Après l'installation : /new puis « Que sais-tu de moi ? » pour vérifier la mémoire."
}

# ---------------------------------------------------------------------------
# Étape 8 : skills
# ---------------------------------------------------------------------------

function Show-Explication8 {
  Say 'Copie des skills choisies dans le dossier skills\client\ de Hermes (doc « Skills System »).'
  Say 'Sources : les exemples de 03-preparation-skills\skills-exemples\ et les skills préparées'
  Say 'pendant la pause dans clients\<nom>\skills\ (dossier ignoré par git).'
}

function Invoke-Etape8 {
  if (-not (Assert-Hermes)) { return }
  $skills = New-Object System.Collections.Generic.List[object]
  $client = ''
  $dossierClients = Join-Path $script:RepoDir 'clients'
  if (Test-Path -LiteralPath $dossierClients) {
    $dossiers = @(Get-ChildItem -LiteralPath $dossierClients -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'skills') } | ForEach-Object { $_.Name })
    if ($dossiers.Count -eq 1) { $client = $dossiers[0] }
    elseif ($dossiers.Count -gt 1) {
      $envClient = Get-EnvVar 'SETUP_CLIENT'
      if ($envClient -and ($dossiers -contains $envClient)) { $client = $envClient }
      else { $c = Read-Choix 'Dossier client :' 1 '' $dossiers; $client = $dossiers[$c - 1] }
    }
  }
  if ($client) {
    foreach ($d in (Get-ChildItem -LiteralPath (Join-Path $dossierClients "$client\skills") -Directory)) {
      if (Test-Path -LiteralPath (Join-Path $d.FullName 'SKILL.md')) {
        $skills.Add([pscustomobject]@{ Chemin = $d.FullName; Nom = $d.Name; Libelle = "$($d.Name) (client $client)"; Coche = $true })
      }
    }
  }
  else { Say 'Pas de dossier clients\<nom>\skills\ : seulement les exemples.' }
  foreach ($d in (Get-ChildItem -LiteralPath (Join-Path $script:RepoDir '03-preparation-skills\skills-exemples') -Directory)) {
    if (Test-Path -LiteralPath (Join-Path $d.FullName 'SKILL.md')) {
      $skills.Add([pscustomobject]@{ Chemin = $d.FullName; Nom = $d.Name; Libelle = "$($d.Name) (exemple à adapter)"; Coche = $false })
    }
  }
  if ($skills.Count -eq 0) { Warn 'Aucune skill trouvée.'; return }

  $sel = Get-EnvVar 'SETUP_SKILLS'
  if ($Oui -and $sel) {
    for ($i = 0; $i -lt $skills.Count; $i++) {
      if ($sel -eq 'tout') { $skills[$i].Coche = $true }
      elseif ($sel -eq 'aucun') { $skills[$i].Coche = $false }
      else { $skills[$i].Coche = ((',' + $sel + ',').Contains(',' + ($i + 1) + ',')) }
    }
  }
  while ($true) {
    Say ''
    Say 'Skills disponibles ([x] = sera installée) :'
    for ($i = 0; $i -lt $skills.Count; $i++) {
      if ($skills[$i].Coche) { $m = '[x]' } else { $m = '[ ]' }
      Say ('  {0} {1}. {2}' -f $m, ($i + 1), $skills[$i].Libelle)
    }
    if ($Oui) { Say 'Sélection par défaut validée.'; break }
    $r = Read-Host 'Numéro pour cocher ou décocher (plusieurs : 1 3), t = tout, a = aucun, Entrée = valider'
    if (-not $r) { break }
    $r = $r.Trim().ToLower()
    if ($r -eq 't') { foreach ($s in $skills) { $s.Coche = $true }; continue }
    if ($r -eq 'a') { foreach ($s in $skills) { $s.Coche = $false }; continue }
    foreach ($n in ($r -split '[\s,]+')) {
      if ($n -match '^[0-9]+$' -and [int]$n -ge 1 -and [int]$n -le $skills.Count) { $skills[[int]$n - 1].Coche = -not $skills[[int]$n - 1].Coche }
      elseif ($n) { Say "Ignoré : $n" }
    }
  }

  $home_ = Get-HermesHome
  $destRacine = Join-Path $home_ 'skills\client'
  $ts = Get-Date -Format 'yyyyMMdd-HHmmss'
  $installees = @()
  if (@($skills | Where-Object { $_.Coche }).Count -gt 0) {
    if ($Simulation) { Invoke-Action 'Créer le dossier des skills du client dans Hermes' 'New-Item' @('-ItemType', 'Directory', '-Force', $destRacine) }
    else {
      Say ''
      Say "Dossier des skills du client : $destRacine"
      [void](New-Item -ItemType Directory -Force -Path $destRacine)
    }
  }
  foreach ($s in $skills) {
    if (-not $s.Coche) { continue }
    $dest = Join-Path $destRacine $s.Nom
    if ([System.IO.File]::ReadAllText((Join-Path $s.Chemin 'SKILL.md')) -match '\[[^\]]*\]') {
      Warn "$($s.Nom) contient encore des champs entre crochets à compléter ([...])."
    }
    if (-not $Simulation -and (Test-Path -LiteralPath $dest)) {
      Warn "$($s.Nom) existe déjà dans Hermes. L'ancienne version sera copiée dans .setup-sauvegardes\$ts\."
      if (-not (Read-OuiNon 'Remplacer ?' 'o')) { continue }
      $sauve = Join-Path $script:RepoDir ".setup-sauvegardes\$ts"
      [void](New-Item -ItemType Directory -Force -Path $sauve)
      Copy-Item -LiteralPath $dest -Destination $sauve -Recurse
      Remove-Item -LiteralPath $dest -Recurse -Force
    }
    Invoke-Action "Installer la skill $($s.Nom)" 'Copy-Item' @('-LiteralPath', $s.Chemin, '-Destination', $dest, '-Recurse')
    if ($script:LastRc -eq 0 -or $script:LastRc -eq 3) { $installees += $s.Nom }
  }
  if ($installees.Count -gt 0) { Set-Etat 'skills_installees' ($installees -join ' ') } else { Set-Etat 'skills_installees' 'aucune' }
  if ($installees.Count -gt 0) {
    Invoke-Action 'Vérifier que Hermes voit les skills' 'hermes' @('skills', 'list')
    Say 'Pour Telegram, la passerelle doit redémarrer pour ajouter les skills au menu de commandes.'
    Invoke-Action 'Redémarrer la passerelle' 'hermes' @('gateway', 'restart')
    Say 'Test de chaque skill (terminal ou Telegram) : /nom-de-la-skill suivi de la demande.'
  }
}

# ---------------------------------------------------------------------------
# Étape 9 : vérification finale et rapport
# ---------------------------------------------------------------------------

function Show-Explication9 {
  Say 'Reprend 02-installation\verification.md : tests automatiques, puis tests manuels avec le client.'
  Say 'Produit un rapport sans aucun secret, à joindre au procès-verbal.'
}

function Invoke-Controle([string]$Cle, [string]$Question) {
  if (Read-OuiNon $Question 'o') { $r = 'oui' } else { $r = 'non' }
  if ($Simulation) { $r = "simulé (réponse : $r)" }
  Set-Etat "verif_$Cle" $r
}

function Invoke-Etape9 {
  if (-not (Assert-Hermes)) { return }
  Titre 'Tests automatiques'
  Invoke-Action 'Version' 'hermes' @('--version')
  $v = Read-HermesSilencieux @('--version')
  if ($v) { Set-Etat 'hermes_version' (($v -split "`n")[0]) }
  Invoke-Action 'Diagnostic' 'hermes' @('doctor')
  Set-Etat 'verif_doctor' (Get-ResultatRc 'sans erreur' "à revoir (code $($script:LastRc))")
  Invoke-Action 'Fournisseur et modèle' 'hermes' @('status')
  Invoke-Action 'Test local du modèle' 'hermes' @('chat', '-Q', '-q', 'Réponds OK en français.')
  Set-Etat 'verif_chat' (Get-ResultatRc 'oui' 'non')
  Invoke-Action 'État de la passerelle' 'hermes' @('gateway', 'status')
  Set-Etat 'verif_passerelle' (Get-ResultatRc 'en marche' 'à revoir')

  Titre 'Tests avec le client'
  Say 'Sur le téléphone du client : ouvrir le bot, envoyer « Bonjour, qui es-tu ? ».'
  Invoke-Controle 'telegram_reponse' 'Le bot a-t-il répondu en quelques secondes ?'
  Say "Envoyer « Quelle heure est-il sur l'ordinateur ? » : la réponse prouve que Hermes agit sur la machine."
  Invoke-Controle 'telegram_action' "Hermes a-t-il donné l'heure de la machine ?"
  Say "Depuis un autre compte Telegram (celui de l'intervenant, si le client accepte), écrire au bot."
  Invoke-Controle 'non_autorise' "Le bot a-t-il refusé (pas de réponse, ou code d'appairage) ?"
  Say 'Dans la conversation du client avec le bot, envoyer /sethome (canal des tâches planifiées).'
  Invoke-Controle 'sethome' '/sethome envoyé ?'
  Invoke-Action 'Redémarrer la passerelle, puis renvoyer un message' 'hermes' @('gateway', 'restart')
  Invoke-Controle 'redemarrage_passerelle' 'Après le redémarrage de la passerelle, le bot répond-il ?'
  Say 'Session interactive : lancer hermes dans un autre PowerShell et poser une question simple.'
  Say 'Lecture de fichier : créer test.txt sur le bureau, demander « Lis le fichier test.txt sur mon bureau et résume-le ».'
  Invoke-Controle 'lecture_fichier' 'Hermes a-t-il lu et résumé le fichier ?'

  Titre 'Tâche planifiée de test'
  if (Read-OuiNon 'Créer une tâche ponctuelle dans 5 minutes, livrée sur Telegram ?' 'o') {
    Invoke-Action 'Tâche planifiée de test' 'hermes' @('cron', 'create', '5m', 'Envoie le message : test de tâche planifiée réussi.', '--deliver', 'telegram', '--name', 'Test installation')
    Say 'Dans 5 minutes : le message doit arriver sur Telegram. Ensuite : hermes cron list (elle ne doit plus être active).'
    Set-Etat 'verif_cron' 'créée, réception à confirmer'
  }

  Titre 'Sauvegarde initiale'
  Say 'hermes backup crée une archive zip. Elle contient les secrets du client :'
  Say "elle reste chez le client, rangée en lieu sûr ou chiffrée. Ne jamais l'emporter ni l'envoyer."
  if (Read-OuiNon 'Faire la sauvegarde initiale ?' 'o') {
    Invoke-Action 'Sauvegarde initiale' 'hermes' @('backup')
    if ($script:LastRc -eq 0 -or $script:LastRc -eq 3) { Set-Etat 'sauvegarde' 'faite' }
  }

  Titre 'À faire avant de partir'
  Say "- Redémarrer l'ordinateur, rouvrir la session : la passerelle repart seule, le bot répond."
  Invoke-Controle 'redemarrage_machine' "Test de redémarrage de l'ordinateur fait et réussi ?"
  Say "- Aucune clé, aucun token affiché dans un chat, un mail ou noté sur papier par l'intervenant."
  Invoke-Controle 'secrets' 'Confirmé ?'
  Write-Rapport
}

function Get-Valeur([string]$Cle) {
  $v = Get-Etat $Cle
  if ($v) { return $v } else { return 'non renseigné' }
}

function Write-Rapport {
  $suffixe = ''
  if ($Simulation) { $suffixe = '-simulation' }
  $f = Join-Path $script:RepoDir ('rapport-installation-' + (Get-Date -Format 'yyyy-MM-dd') + $suffixe + '.md')
  $ids = Get-Etat 'telegram_ids'
  if ($ids) { $nbIds = @($ids -split ',').Count } else { $nbIds = 0 }
  $r = New-Object System.Collections.Generic.List[string]
  $r.Add("# Rapport d'installation de Hermes"); $r.Add('')
  if ($Simulation) { $r.Add("> SIMULATION : aucune commande n'a été exécutée."); $r.Add('') }
  $r.Add('Date : ' + (Get-Date -Format 'dd/MM/yyyy HH:mm') + ". Assistant : setup.ps1 $($script:VersionAssistant). Aucun secret dans ce rapport."); $r.Add('')
  $r.Add('## Client'); $r.Add('')
  $r.Add('- Nom : ' + (Get-Valeur 'client_nom'))
  $r.Add('- Entreprise : ' + (Get-Valeur 'client_entreprise'))
  $r.Add('- Métier : ' + (Get-Valeur 'client_metier'))
  $r.Add('- Langue : ' + (Get-Valeur 'client_langue') + ', ton : ' + (Get-Valeur 'client_ton')); $r.Add('')
  $r.Add('## Installation'); $r.Add('')
  $r.Add('- Système : ' + (Get-Valeur 'os') + ' ' + (Get-Valeur 'os_version') + ' (' + (Get-Valeur 'architecture') + ')')
  $r.Add('- Disposition : ' + (Get-Valeur 'disposition'))
  $r.Add('- Version de Hermes : ' + (Get-Valeur 'hermes_version'))
  $r.Add('- Fournisseur et modèle : ' + (Get-Valeur 'fournisseur') + ' / ' + (Get-Valeur 'modele'))
  $r.Add('- Telegram configuré : ' + (Get-Valeur 'telegram_configure') + " ; utilisateurs autorisés : $nbIds identifiant(s)")
  $r.Add("- Test d'envoi Telegram : " + (Get-Valeur 'test_telegram_envoi'))
  $r.Add('- Passerelle en service : ' + (Get-Valeur 'passerelle_service'))
  $r.Add('- Mise en veille : ' + (Get-Valeur 'veille'))
  if (Get-Etat 'veille_retour') { $r.Add('- Pour annuler le réglage de veille : `' + (Get-Etat 'veille_retour') + '`') }
  $r.Add('- Mémoire du client : ' + (Get-Valeur 'memoire') + ' ; SOUL.md : ' + (Get-Valeur 'soul'))
  $r.Add("- Mode d'approbation : " + (Get-Valeur 'approbation'))
  $r.Add('- Skills installées : ' + (Get-Valeur 'skills_installees'))
  $r.Add('- Sauvegarde initiale : ' + (Get-Valeur 'sauvegarde')); $r.Add('')
  $r.Add('## Vérification (02-installation/verification.md)'); $r.Add('')
  $r.Add('| Contrôle | Résultat |'); $r.Add('|---|---|')
  $lignes = @(
    @('hermes doctor', 'verif_doctor'), @('Test local du modèle', 'verif_chat'), @('Passerelle', 'verif_passerelle'),
    @('Réponse du bot sur Telegram', 'verif_telegram_reponse'), @('Action sur la machine depuis Telegram', 'verif_telegram_action'),
    @('Compte non autorisé refusé', 'verif_non_autorise'), @('/sethome envoyé', 'verif_sethome'),
    @('Réponse après redémarrage de la passerelle', 'verif_redemarrage_passerelle'), @("Lecture d'un fichier", 'verif_lecture_fichier'),
    @('Tâche planifiée de test', 'verif_cron'), @("Redémarrage de l'ordinateur", 'verif_redemarrage_machine'), @('Aucun secret exposé', 'verif_secrets'))
  foreach ($l in $lignes) { $r.Add('| ' + $l[0] + ' | ' + (Get-Valeur $l[1]) + ' |') }
  $r.Add(''); $r.Add('## Étapes'); $r.Add('')
  for ($i = 1; $i -le $script:Total; $i++) { $r.Add("- $i. " + $script:Titres[$i] + ' : ' + (Get-StatutEtape $i)) }
  $r.Add(''); $r.Add('Ce qui ne passe pas va dans le cahier des charges, section « hors périmètre », avec une solution pour le suivi.')
  [System.IO.File]::WriteAllLines($f, $r.ToArray(), $script:Utf8SansBom)
  Add-Journal ('RAPPORT ' + (Split-Path -Leaf $f))
  Titre 'Récapitulatif'
  $dans = $false
  foreach ($l in $r) {
    if ($l -eq '## Installation') { $dans = $true }
    if ($l -eq '## Étapes') { $dans = $false }
    if ($dans) { Say $l }
  }
  Ok ('Rapport écrit : ' + (Split-Path -Leaf $f) + ' (à joindre au procès-verbal, il ne contient aucun secret).')
  Set-Etat 'rapport' (Split-Path -Leaf $f)
}

# ---------------------------------------------------------------------------
# Boucle principale
# ---------------------------------------------------------------------------

function Invoke-LancerEtape([int]$N) {
  Say ''
  Say '========================================================'
  Write-Host (" Étape {0}/{1} : {2}" -f $N, $script:Total, $script:Titres[$N]) -ForegroundColor White
  Say '========================================================'
  & "Show-Explication$N"
  if (Get-Etat "etape_$N") { Say ('(État enregistré : ' + (Get-StatutEtape $N) + ')') }
  $rep = 'o'
  if (-not $Oui) {
    while ($true) {
      $rep = Read-Host "[O] lancer l'étape, [p] passer, [q] quitter (reprise possible)"
      if ($null -eq $rep) { $rep = '' }
      $rep = $rep.Trim().ToLower()
      if (@('', 'o', 'oui', 'p', 'passer', 'q', 'quitter') -contains $rep) { break }
      Say 'Tapez o, p ou q.'
    }
  }
  if ($rep -eq 'p' -or $rep -eq 'passer') {
    Set-Etat "etape_$N" 'passee'
    Add-Journal "ETAPE $N passée"
    Say "Étape passée. Pour y revenir : .\setup.ps1 -Etape $N"
    return
  }
  if ($rep -eq 'q' -or $rep -eq 'quitter') {
    Add-Journal "ARRET avant l'étape $N"
    Say 'Arrêt. Pour reprendre ici : .\setup.ps1 -Reprendre'
    exit 0
  }
  $script:StepStatus = 'fait'
  Add-Journal ("ETAPE $N début : " + $script:Titres[$N])
  & "Invoke-Etape$N"
  Set-Etat "etape_$N" $script:StepStatus
  Add-Journal "ETAPE $N fin : $($script:StepStatus)"
  if ($script:StepStatus -ne 'fait') {
    Warn "Étape $N à reprendre. Relancer plus tard : .\setup.ps1 -Etape $N"
    if (-not (Read-OuiNon "Passer quand même à l'étape suivante ?" 'o')) {
      Say 'Arrêt. Pour reprendre : .\setup.ps1 -Reprendre'
      exit 0
    }
  }
}

if ($Recommencer -and (Test-Path -LiteralPath $script:StateFile)) { Remove-Item -LiteralPath $script:StateFile -Force }
if ($Liste) { Show-Liste; exit 0 }

Titre "Assistant d'installation de Hermes Agent ($($script:VersionAssistant))"
Say "Repo : $($script:RepoDir)"
Say 'Documentation Hermes : https://hermes-agent.nousresearch.com/docs'
if ($Simulation) { Warn "MODE SIMULATION : les commandes sont affichées, jamais exécutées. Rien n'est installé ni modifié hors du repo." }
Say 'Règle de la journée : Hermes prépare, le client valide. Le client saisit lui-même ses mots de passe, clés et tokens.'
Add-Journal "DEMARRAGE setup.ps1 $($script:VersionAssistant)"

$termine = $false
try {
  if ($Reprendre) { $debut = Get-PremiereEtapeAFaire }
  elseif ($Etape -ne 0) { $debut = $Etape }
  else {
    $debut = 1
    if (Test-Path -LiteralPath $script:StateFile) {
      $n = Get-PremiereEtapeAFaire
      Show-Liste
      if ($n -le $script:Total -and (Read-OuiNon "Reprendre à l'étape $n ?" 'o')) { $debut = $n }
    }
  }
  if ($debut -gt $script:Total) {
    Ok 'Toutes les étapes sont terminées ou passées.'
    Show-Liste
    Say 'Pour refaire une étape : .\setup.ps1 -Etape N'
    $termine = $true
    exit 0
  }
  for ($n = $debut; $n -le $script:Total; $n++) { Invoke-LancerEtape $n }
  Titre 'Installation terminée'
  Show-Liste
  Add-Journal 'FIN'
  Say ''
  Say 'Le repo peut rester sur la machine du client. Il ne contient aucun secret.'
  Say ('Fichiers locaux : ' + (Split-Path -Leaf $script:StateFile) + ', setup.log, rapport-installation-*.md (ignorés par git).')
  $termine = $true
}
finally {
  if (-not $termine) {
    $memo = Join-Path $script:TmpDir 'memoire.txt'
    if (Test-Path -LiteralPath $memo) { Remove-Item -LiteralPath $memo -Force -ErrorAction SilentlyContinue }
  }
}
