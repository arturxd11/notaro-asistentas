# Pašto dėžučių prijungimas prie Claude (MCP konektorius „imap“, kiekviena dėžutė - atskira paskyra, pvz. „biuras“).
# Langas atskirai nuo programos: programos ir jos duomenų bazės NELIEČIA.
# Ką daro:
#   0) lentelėje rodo jau prijungtas dėžutes; mygtukas „+ Pridėti pašto dėžutę“ prideda eilutę, ✖ - pašalina;
#   1) kiekvienai naujai ar pakeistai dėžutei suranda IMAP serverį ir patikrina el. paštą + slaptažodį;
#   2) įrašo paskyras į %USERPROFILE%\.imap-mcp\accounts.json (nepavykusios neįrašomos)
#      (slaptažodis užšifruotas AES-256-CBC raktu iš .imap-mcp\.key - taip, kaip reikalauja imap-mcp).
#   3) prijungia pašto serverį kaip atskirą Claude konektorių (nepriklauso nuo projekto aplanko):
#      - išpakuoja node pašto serverį iš pasto_serveris.zip (guli šalia šio skripto) į %LOCALAPPDATA%\ClaudePastas
#        (programa Notaro asistentas nereikalinga ir netikrinama);
#      - įrašo „imap“ į Claude pokalbių nustatymus (claude_desktop_config.json) ir į Claude Code
#        nustatymus visiems aplankams (%USERPROFILE%\.claude.json, mcpServers).
# Kitos paskyros ir kiti konektoriai paliekami, prieš keitimą kiekvienas failas išsaugomas kaip *.atsarginis.
# Pirma paruošiamas serveris, tik tada rašomas accounts.json ir nustatymai (kad neliktų pusiau atlikto darbo).
# Testams: -ImapAplankas, -KonektoriausAplankas, -ClaudeJson, -DesktopKonfig, -ServerioZip.

param(
  [string]$ImapAplankas = (Join-Path $env:USERPROFILE '.imap-mcp'),
  [string]$ServerioZip = (Join-Path $PSScriptRoot 'pasto_serveris.zip'),
  [string]$KonektoriausAplankas = (Join-Path $env:LOCALAPPDATA 'ClaudePastas'),
  [string]$ClaudeJson = (Join-Path $env:USERPROFILE '.claude.json'),
  [string[]]$DesktopKonfig = @(),
  [switch]$NetikrintiClaude   # tik testams: netikrinti, ar Claude uždarytas
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()


# ---------- Patikrinimas (vyksta atskirame sraute, kad langas „nesustingtų“) ----------

# $sarasas - eilutės {i, el, pw, srv}; rezultatai dedami į $bus.rez[i], $bus.dabar - tikrinamos eilutės numeris
$tikrinimas = {
  param($sarasas, $bus)
  $ErrorActionPreference = 'Stop'
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

  function Kabutes([string]$s) {
    if ($s -match "[`r`n`0]") { throw 'Neleistini simboliai el. pašte ar slaptažodyje.' }
    return '"' + $s.Replace('\', '\\').Replace('"', '\"') + '"'
  }

  # Grąžina: 'ok' | 'slaptazodis' (serveris atmetė) | 'rysys' (nepavyko prisijungti - bandome kitą serverį)
  function Patikrinti-Serveryje($h, [int]$p, $u, $pw) {
    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
      $ar = $tcp.BeginConnect($h, $p, $null, $null)
      if (-not $ar.AsyncWaitHandle.WaitOne(8000)) { return @{ kodas = 'rysys' } }
      $tcp.EndConnect($ar)
      $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false)
      $ssl.ReadTimeout = 10000; $ssl.WriteTimeout = 10000
      $ssl.AuthenticateAsClient($h, $null, [System.Security.Authentication.SslProtocols]::Tls12, $false)
      $kod = New-Object System.Text.UTF8Encoding($false)
      $r = New-Object System.IO.StreamReader($ssl, $kod)
      $w = New-Object System.IO.StreamWriter($ssl, $kod)
      $w.NewLine = "`r`n"; $w.AutoFlush = $true
      $pirma = $r.ReadLine()
      if ($pirma -notmatch '^\* (OK|PREAUTH)') { return @{ kodas = 'rysys' } }
      # Serveriai.lt prie neteisingo slaptažodžio atsako tyčia vėluodami (~20 s), todėl laukiame ilgai
      $ssl.ReadTimeout = 45000
      $w.WriteLine('a1 LOGIN ' + (Kabutes $u) + ' ' + (Kabutes $pw))
      do { $e = $r.ReadLine(); if ($null -eq $e) { return @{ kodas = 'rysys' } } } until ($e.StartsWith('a1 '))
      if ($e -notmatch '^a1 OK') { return @{ kodas = 'slaptazodis' } }
      $ssl.ReadTimeout = 15000
      $w.WriteLine('a2 SELECT INBOX')
      $laisku = $null
      do {
        $e = $r.ReadLine(); if ($null -eq $e) { break }
        if ($e -match '^\* (\d+) EXISTS') { $laisku = [int]$Matches[1] }
      } until ($e.StartsWith('a2 '))
      try { $w.WriteLine('a3 LOGOUT') } catch { }
      return @{ kodas = 'ok'; laisku = $laisku }
    } catch {
      return @{ kodas = 'rysys' }
    } finally {
      $tcp.Close()
    }
  }

  # Galimi serveriai - ta pati paieška kaip programoje (src/lib/pasto-dezute.ts)
  function Kandidatai($dom, $ranka) {
    $rez = New-Object System.Collections.ArrayList
    $prideti = {
      param($h, $p = 993)
      $h = ([string]$h).ToLower().TrimEnd('.')
      if ($h -and -not ($rez | Where-Object { $_.host -eq $h -and $_.port -eq $p })) { [void]$rez.Add(@{ host = $h; port = [int]$p }) }
    }
    if ($ranka) { & $prideti $ranka }
    foreach ($u in @("https://autoconfig.$dom/mail/config-v1.1.xml", "https://$dom/.well-known/autoconfig/mail/config-v1.1.xml")) {
      try {
        $xml = (Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 4).Content
        foreach ($b in [regex]::Matches($xml, '<incomingServer type="imap">[\s\S]*?</incomingServer>')) {
          $h = [regex]::Match($b.Value, '<hostname>([^<]+)</hostname>').Groups[1].Value.Trim()
          $p = [regex]::Match($b.Value, '<port>(\d+)</port>').Groups[1].Value
          if ($h -and $p -and $b.Value -match '<socketType>SSL</socketType>') { & $prideti $h ([int]$p) }
        }
      } catch { }
    }
    try {
      foreach ($s in (Resolve-DnsName "_imaps._tcp.$dom" -Type SRV -DnsOnly -ErrorAction Stop | Where-Object { $_.Type -eq 'SRV' })) { & $prideti $s.NameTarget $s.Port }
    } catch { }
    try {
      $mx = @(Resolve-DnsName $dom -Type MX -DnsOnly -ErrorAction Stop | Where-Object { $_.Type -eq 'MX' } | Sort-Object Preference)
      foreach ($m in ($mx | Select-Object -First 2)) { & $prideti $m.NameExchange }
      if ($mx.Count) {
        $pagr = (($mx[0].NameExchange.TrimEnd('.') -split '\.') | Select-Object -Last 3) -join '.'
        & $prideti "imap.$pagr"; & $prideti "mail.$pagr"
      }
    } catch { }
    # Tikrą hostingo serverio vardą (pvz., slyva.serveriai.lt) rodo atvirkštinis DNS (PTR)
    $vardai = @($dom) + @($rez | ForEach-Object { $_.host }) | Select-Object -Unique | Select-Object -First 4
    foreach ($v in $vardai) {
      try {
        foreach ($ip in (Resolve-DnsName $v -Type A -DnsOnly -ErrorAction Stop | Where-Object { $_.Type -eq 'A' } | Select-Object -First 2)) {
          try { foreach ($ptr in (Resolve-DnsName $ip.IPAddress -Type PTR -DnsOnly -ErrorAction Stop | Where-Object { $_.Type -eq 'PTR' })) { & $prideti $ptr.NameHost } } catch { }
        }
      } catch { }
    }
    & $prideti "imap.$dom"; & $prideti "mail.$dom"; & $prideti $dom
    return $rez
  }

  function Tikrinti-Viena($elPastas, $slaptazodis, $serveris) {
  try {
    $dom = $elPastas.Split('@')[1].ToLower()
    $bus.zinute = 'Ieškomas pašto serveris...'
    $bandyta = @()
    foreach ($k in (Kandidatai $dom $serveris)) {
      try { [void][System.Net.Dns]::GetHostAddresses($k.host) } catch { continue }
      $bus.zinute = 'Jungiamasi prie ' + $k.host + ':' + $k.port + ' ...'
      $r = Patikrinti-Serveryje $k.host $k.port $elPastas $slaptazodis
      if ($r.kodas -eq 'ok') { return @{ ok = $true; host = $k.host; port = $k.port; laisku = $r.laisku } }
      if ($r.kodas -eq 'slaptazodis') { return @{ ok = $false; klaida = 'Serveris ' + $k.host + ' rastas, bet el. paštas ar slaptažodis neteisingas.' } }
      $bandyta += ($k.host + ':' + $k.port)
    }
    $b = if ($bandyta.Count) { ($bandyta | Select-Object -Unique) -join ', ' } else { 'nieko' }
    return @{ ok = $false; klaida = 'Serverio automatiškai rasti nepavyko (bandyta: ' + $b + '). Įrašykite IMAP serverį į stulpelį Serveris.' }
  } catch {
    return @{ ok = $false; klaida = $_.Exception.Message }
  }
  }

  foreach ($x in $sarasas) {
    $bus.dabar = $x.i
    $bus.rez[$x.i] = Tikrinti-Viena $x.el $x.pw $x.srv
  }
  $bus.dabar = -1
}

# ---------- accounts.json (kaip imap-mcp-server: AES-256-CBC, „iv:šifras“ šešioliktainiu) ----------

function Gauti-Rakta {
  $kelias = Join-Path $ImapAplankas '.key'
  if (Test-Path -LiteralPath $kelias) { return ([IO.File]::ReadAllText($kelias)).Trim() }
  $b = New-Object byte[] 32
  [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
  $naujas = ($b | ForEach-Object { $_.ToString('x2') }) -join ''
  [IO.File]::WriteAllText($kelias, $naujas, (New-Object System.Text.UTF8Encoding($false)))
  return $naujas
}

function Uzsifruoti([string]$tekstas, [string]$raktasHex) {
  $rakt = New-Object byte[] 32
  for ($i = 0; $i -lt 32; $i++) { $rakt[$i] = [Convert]::ToByte($raktasHex.Substring($i * 2, 2), 16) }
  $aes = [Security.Cryptography.Aes]::Create()
  $aes.Mode = [Security.Cryptography.CipherMode]::CBC
  $aes.Padding = [Security.Cryptography.PaddingMode]::PKCS7
  $aes.Key = $rakt
  $aes.GenerateIV()
  $duom = [Text.Encoding]::UTF8.GetBytes($tekstas)
  $sif = $aes.CreateEncryptor().TransformFinalBlock($duom, 0, $duom.Length)
  $hex = { param($x) ($x | ForEach-Object { $_.ToString('x2') }) -join '' }
  return (& $hex $aes.IV) + ':' + (& $hex $sif)
}

function Skaityti-Paskyras {
  $failas = Join-Path $ImapAplankas 'accounts.json'
  if (-not (Test-Path -LiteralPath $failas)) { return @() }
  $tekstas = [IO.File]::ReadAllText($failas).TrimStart([char]0xFEFF).Trim()
  if (-not $tekstas) { return @() }
  if ($tekstas[0] -ne '[') { throw 'accounts.json turi būti sąrašas - failas neliestas.' }
  # PowerShell 5.1 ConvertFrom-Json grąžina sąrašą kaip vieną objektą, todėl išvardijame po vieną
  $duota = ConvertFrom-Json $tekstas
  foreach ($a in $duota) { $a }
}

# $pakeitimai: @{ orig = senas vardas arba $null; name; el; pw = slaptažodis arba $null (paliekamas senas); host; port }
# $salinti: paskyrų vardai, kuriuos reikia pašalinti
function Irasyti-Paskyras($pakeitimai, $salinti) {
  [void](New-Item -ItemType Directory -Force -Path $ImapAplankas)
  $failas = Join-Path $ImapAplankas 'accounts.json'
  $sarasas = @(Skaityti-Paskyras)
  if (Test-Path -LiteralPath $failas) { Copy-Item -LiteralPath $failas -Destination ($failas + '.atsarginis') -Force }
  $rez = @()
  foreach ($v in @($salinti)) {
    if (-not $v) { continue }
    $sarasas = @($sarasas | Where-Object { $_.name -ne $v })
    $rez += ('Paskyra ' + $v + ': pašalinta')
  }
  $rakt = $null
  foreach ($p in @($pakeitimai)) {
    if (-not $p) { continue }
    $raktas = if ($p.orig) { $p.orig } else { $p.name }
    $senas = $sarasas | Where-Object { $_.name -eq $raktas } | Select-Object -First 1
    if ($p.pw) {
      if (-not $rakt) { $rakt = Gauti-Rakta }
      $slapt = Uzsifruoti $p.pw $rakt
    } elseif ($senas) {
      $slapt = $senas.password
    } else { throw ('Paskyrai ' + $p.name + ' trūksta slaptažodžio.') }
    $nauja = [ordered]@{
      name       = $p.name
      host       = $(if ($p.host) { $p.host } else { $senas.host })
      port       = [int]$(if ($p.port) { $p.port } else { $senas.port })
      user       = $p.el
      password   = $slapt
      tls        = $true
      email      = $p.el
      id         = $(if ($senas -and $senas.id -is [string]) { $senas.id } else { [guid]::NewGuid().ToString() })
      saveToSent = $true
    }
    $sarasas = @($sarasas | Where-Object { $_.name -ne $raktas -and $_.name -ne $p.name }) + @([pscustomobject]$nauja)
    if (-not $senas) { $kas = 'pridėta' }
    elseif ($p.orig -and $p.orig -ne $p.name) { $kas = 'pervadinta (buvo ' + $p.orig + ')' }
    else { $kas = 'atnaujinta' }
    $rez += ('Paskyra ' + $p.name + ' (' + $p.el + '): ' + $kas)
  }
  $json = ConvertTo-Json -InputObject @($sarasas) -Depth 6
  $laikinas = $failas + '.' + $PID + '.tmp'
  [IO.File]::WriteAllText($laikinas, $json, (New-Object System.Text.UTF8Encoding($false)))
  Move-Item -LiteralPath $laikinas -Destination $failas -Force
  return $rez
}

# ---------- Konektorius (nepriklauso nuo projekto aplanko) ----------

$KONEKTORIAUS_VARDAS = 'imap'
# imap_list_accounts - parodo prijungtų dėžučių vardus (accountName) ir ID, be slaptažodžių
$IRANKIAI = 'imap_list_accounts,imap_search_emails,imap_get_email,imap_get_latest_emails,imap_find_thread_messages,imap_find_email_by_message_id,imap_list_folders,imap_save_draft,imap_send_email,imap_add_keyword,imap_connect'

if (-not $DesktopKonfig) {
  # Naujos Claude versijos nustatymus laiko %LOCALAPPDATA%\Claude-Data\claude_<id>\ (tą failą atidaro Settings > Developer > Edit config);
  # senos versijos - %APPDATA%\Claude. Rašome į abi vietas.
  $DesktopKonfig = @()
  Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Claude-Data') -Directory -Filter 'claude*' -ErrorAction SilentlyContinue |
    ForEach-Object { $DesktopKonfig += (Join-Path $_.FullName 'claude_desktop_config.json') }
  $DesktopKonfig += (Join-Path $env:APPDATA 'Claude\claude_desktop_config.json')
}

# JSON failus keičia node (PowerShell 5.1 ConvertTo-Json sugadintų didelį .claude.json)
$KONFIG_JS = @'
const fs = require("fs"), path = require("path");
const [failas, rusis, vardas, komanda, skriptas, irankiai] = process.argv.slice(2);
try {
  let obj = {};
  if (fs.existsSync(failas)) {
    const t = fs.readFileSync(failas, "utf8").replace(/^﻿/, "").trim();
    if (t) obj = JSON.parse(t);
    fs.copyFileSync(failas, failas + ".atsarginis");
  }
  if (typeof obj !== "object" || obj === null || Array.isArray(obj)) throw new Error("netikėtas failo turinys");
  if (typeof obj.mcpServers !== "object" || obj.mcpServers === null || Array.isArray(obj.mcpServers)) obj.mcpServers = {};
  const buvo = !!obj.mcpServers[vardas];
  const s = { command: komanda, args: [skriptas], env: { IMAP_MCP_ENABLED_TOOLS: irankiai } };
  obj.mcpServers[vardas] = rusis === "code" ? { type: "stdio", ...s } : s;
  fs.mkdirSync(path.dirname(failas), { recursive: true });
  const laikinas = failas + "." + process.pid + ".tmp";
  fs.writeFileSync(laikinas, JSON.stringify(obj, null, 2));
  fs.renameSync(laikinas, failas);
  process.stdout.write(buvo ? "pakeista" : "pridėta");
} catch (e) {
  process.stdout.write(e.message);
  process.exitCode = 1;
}
'@

$SERVERIO_FAILAS = 'node_modules\imap-mcp-server\dist\index.js'

# Išpakuoja pasto_serveris.zip į $KonektoriausAplankas (per laikiną aplanką, kad neliktų pusiau išpakuoto serverio)
function Ispakuoti-Zip {
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $zip = Get-Item -LiteralPath $ServerioZip
  $versija = [string]$zip.Length + '|' + $zip.LastWriteTimeUtc.Ticks
  $zyme = Join-Path $KonektoriausAplankas '.zip-versija'
  if ((Test-Path -LiteralPath (Join-Path $KonektoriausAplankas $SERVERIO_FAILAS)) -and (Test-Path -LiteralPath $zyme) -and
      ([IO.File]::ReadAllText($zyme) -eq $versija)) { return 'jau išpakuotas iš pasto_serveris.zip' }
  $naujas = $KonektoriausAplankas + '.naujas'
  $senas = $KonektoriausAplankas + '.senas'
  foreach ($a in @($naujas, $senas)) { if (Test-Path -LiteralPath $a) { Remove-Item -LiteralPath $a -Recurse -Force } }
  try {
    [IO.Compression.ZipFile]::ExtractToDirectory($zip.FullName, $naujas)
  } catch {
    if (Test-Path -LiteralPath $naujas) { Remove-Item -LiteralPath $naujas -Recurse -Force -ErrorAction SilentlyContinue }
    throw ('Nepavyko išpakuoti pasto_serveris.zip: ' + $_.Exception.Message)
  }
  if (-not (Test-Path -LiteralPath (Join-Path $naujas $SERVERIO_FAILAS))) {
    Remove-Item -LiteralPath $naujas -Recurse -Force
    throw 'pasto_serveris.zip sugadintas (jame nėra pašto serverio).'
  }
  if (Test-Path -LiteralPath $KonektoriausAplankas) {
    try { Rename-Item -LiteralPath $KonektoriausAplankas -NewName (Split-Path $senas -Leaf) }
    catch {
      Remove-Item -LiteralPath $naujas -Recurse -Force -ErrorAction SilentlyContinue
      throw 'Senas pašto serveris dar naudojamas. Visiškai uždarykite Claude ir bandykite dar kartą.'
    }
  }
  Rename-Item -LiteralPath $naujas -NewName (Split-Path $KonektoriausAplankas -Leaf)
  [IO.File]::WriteAllText($zyme, $versija)
  if (Test-Path -LiteralPath $senas) { Remove-Item -LiteralPath $senas -Recurse -Force -ErrorAction SilentlyContinue }
  return 'išpakuotas iš pasto_serveris.zip'
}

function Paruosti-Serveri {
  $idx = Join-Path $KonektoriausAplankas $SERVERIO_FAILAS
  # Node serveris imamas tik iš pasto_serveris.zip (programa Notaro asistentas netikrinama ir nenaudojama)
  if (Test-Path -LiteralPath $ServerioZip) {
    $kas = Ispakuoti-Zip
  } elseif (Test-Path -LiteralPath $idx) {
    $kas = 'pasto_serveris.zip nerastas, naudojama jau išpakuota kopija'
  } else {
    throw ('Nerastas failas pasto_serveris.zip šalia skripto (' + $ServerioZip + '). Nukopijuokite visą aplanką ir bandykite dar kartą.')
  }
  return @{ node = (Join-Path $KonektoriausAplankas 'node.exe'); idx = $idx; kas = $kas }
}

function Prijungti-Konektoriu($s) {
  $rez = @('Pašto serveris: ' + $s.kas + ' -> ' + $KonektoriausAplankas)
  # node rašo UTF-8; be šito lietuviškos raidės žurnale būtų sugadintos
  try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
  $js = Join-Path $KonektoriausAplankas 'konfig.js'
  [IO.File]::WriteAllText($js, $KONFIG_JS, (New-Object System.Text.UTF8Encoding($false)))
  $failai = @(@{ f = $ClaudeJson; r = 'code'; pav = 'Claude Code (visi aplankai)' })
  foreach ($d in $DesktopKonfig) { $failai += @{ f = $d; r = 'desktop'; pav = 'Claude pokalbiai' } }
  foreach ($f in $failai) {
    $atsakymas = & $s.node $js $f.f $f.r $KONEKTORIAUS_VARDAS $s.node $s.idx $IRANKIAI
    if ($LASTEXITCODE -ne 0) { throw ($f.pav + ': ' + $atsakymas + ' (' + $f.f + ')') }
    $rez += ($f.pav + ': konektorius ' + $KONEKTORIAUS_VARDAS + ' ' + $atsakymas + ' (' + $f.f + ')')
  }
  return $rez
}

# ---------- Langas ----------

Add-Type -Namespace Pastas -Name Win -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, string l);'
# Pilkas užuominos tekstas tuščiame lauke (.NET Framework TextBox neturi PlaceholderText)
function Uzuomina($t, $tekstas) { [void][Pastas.Win]::SendMessage($t.Handle, 0x1501, [IntPtr]1, $tekstas) }

$sriftas = New-Object System.Drawing.Font('Segoe UI', 9.5)
$forma = New-Object System.Windows.Forms.Form
$forma.Text = 'Pašto dėžučių prijungimas prie Claude'
$forma.Size = New-Object System.Drawing.Size(1010, 640)
$forma.MinimumSize = New-Object System.Drawing.Size(1010, 500)
$forma.StartPosition = 'CenterScreen'
$forma.Font = $sriftas

$aprasas = New-Object System.Windows.Forms.Label
$aprasas.Location = New-Object System.Drawing.Point(15, 10)
$aprasas.Size = New-Object System.Drawing.Size(965, 60)
$aprasas.Anchor = 'Top, Left, Right'
$aprasas.Text = ('Pašto dėžutės prijungiamos prie Claude vienu konektoriumi ' + [char]0x201E + 'imap' + [char]0x201C +
  ', veikiančiu bet kuriame pokalbyje ir aplanke. Kiekviena dėžutė - atskira paskyra su savo vardu (pokalbyje: ' + [char]0x201E + 'parodyk laiškus iš biuras' + [char]0x201C + '). ' +
  'Naujai dėžutei slaptažodis privalomas; jau prijungtai - tik jei jį keičiate. Prieš išsaugant uždarykite Claude.')
$forma.Controls.Add($aprasas)

$stulpeliai = @(
  @{ t = 'Paskyros vardas'; x = 0; w = 130 },
  @{ t = 'El. paštas'; x = 135; w = 230 },
  @{ t = 'Slaptažodis'; x = 370; w = 160 },
  @{ t = 'IMAP serveris (nebūtina)'; x = 535; w = 175 },
  @{ t = 'Būsena'; x = 715; w = 205 }
)
foreach ($s in $stulpeliai) {
  $l = New-Object System.Windows.Forms.Label
  $l.Text = $s.t
  $l.Location = New-Object System.Drawing.Point((18 + $s.x), 75)
  $l.Size = New-Object System.Drawing.Size($s.w, 20)
  $l.Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
  $forma.Controls.Add($l)
}

$skydas = New-Object System.Windows.Forms.Panel
$skydas.Location = New-Object System.Drawing.Point(15, 97)
$skydas.Size = New-Object System.Drawing.Size(965, 230)
$skydas.Anchor = 'Top, Left, Right'
$skydas.AutoScroll = $true
$skydas.BorderStyle = 'FixedSingle'
$forma.Controls.Add($skydas)

$eilutes = New-Object System.Collections.ArrayList
$EILUTES_AUKSTIS = 32

function Isdestyti {
  $skydas.SuspendLayout()
  $y = 0
  foreach ($r in $eilutes) {
    foreach ($c in $r.Valdikliai) { $c.Top = $y + 4 + $(if ($c -is [System.Windows.Forms.Label]) { 3 } else { 0 }) - $skydas.VerticalScroll.Value }
    $y += $EILUTES_AUKSTIS
  }
  $skydas.ResumeLayout()
}

function Busena($r, $tekstas, $spalva) {
  $r.Busena.Text = $tekstas
  $r.Busena.ForeColor = $spalva
}

function Nauja-Eilute($paskyra) {
  $r = @{ Orig = $null; OrigEl = ''; OrigHost = ''; Salinti = $false }
  $mk = {
    param($x, $w, $slaptas)
    $t = New-Object System.Windows.Forms.TextBox
    $t.Left = 3 + $x; $t.Width = $w
    if ($slaptas) { $t.UseSystemPasswordChar = $true }
    $skydas.Controls.Add($t)
    $t
  }
  $r.Vardas = & $mk 0 130 $false
  $r.ElPastas = & $mk 135 230 $false
  $r.Slaptazodis = & $mk 370 160 $true
  $r.Serveris = & $mk 535 175 $false
  $r.Busena = New-Object System.Windows.Forms.Label
  $r.Busena.Left = 718; $r.Busena.Width = 200; $r.Busena.AutoEllipsis = $true
  $skydas.Controls.Add($r.Busena)
  $r.Trinti = New-Object System.Windows.Forms.Button
  $r.Trinti.Left = 922; $r.Trinti.Width = 28; $r.Trinti.Height = 25; $r.Trinti.Text = '✖'
  $skydas.Controls.Add($r.Trinti)
  $r.Valdikliai = @($r.Vardas, $r.ElPastas, $r.Slaptazodis, $r.Serveris, $r.Busena, $r.Trinti)

  if ($paskyra) {
    $r.Orig = [string]$paskyra.name
    $r.OrigEl = [string]$(if ($paskyra.email) { $paskyra.email } else { $paskyra.user })
    $r.OrigHost = [string]$paskyra.host
    $r.Vardas.Text = $r.Orig
    $r.ElPastas.Text = $r.OrigEl
    $r.Serveris.Text = $r.OrigHost
    Uzuomina $r.Slaptazodis 'nekeičiamas'
    Busena $r '✔ prijungta' ([System.Drawing.Color]::Green)
  } else {
    Uzuomina $r.Slaptazodis 'privaloma'
    Uzuomina $r.ElPastas 'vardas@domenas.lt'
    Busena $r 'nauja' ([System.Drawing.Color]::Gray)
  }
  Uzuomina $r.Vardas 'pvz. biuras'

  # Paskyros vardas pagal el. paštą, jei dar neįvestas
  $r.ElPastas.Add_Leave({
    $e = $eilutes | Where-Object { $_.ElPastas -eq $this } | Select-Object -First 1
    if ($e -and -not $e.Vardas.Text.Trim() -and $this.Text -match '^([^@\s]+)@') {
      $e.Vardas.Text = (($Matches[1].ToLower()) -replace '[^a-z0-9_-]', '')
    }
  })
  $r.Trinti.Add_Click({
    $e = $eilutes | Where-Object { $_.Trinti -eq $this } | Select-Object -First 1
    if (-not $e) { return }
    if (-not $e.Orig) {
      foreach ($c in $e.Valdikliai) { $skydas.Controls.Remove($c); $c.Dispose() }
      [void]$eilutes.Remove($e)
      Isdestyti
      return
    }
    if ($e.Salinti) {
      $e.Salinti = $false
      foreach ($c in @($e.Vardas, $e.ElPastas, $e.Slaptazodis, $e.Serveris)) { $c.Enabled = $true }
      $e.Trinti.Text = '✖'
      Busena $e '✔ prijungta' ([System.Drawing.Color]::Green)
      return
    }
    $tekstas = 'Pašalinti paskyrą ' + $e.Orig + ' (' + $e.OrigEl + ') iš Claude?' + [Environment]::NewLine + 'Ji bus pašalinta paspaudus Patikrinti ir išsaugoti.'
    if ($e.Orig -eq 'biuras') { $tekstas += [Environment]::NewLine + [Environment]::NewLine + 'DĖMESIO: paskyrą biuras naudoja programos Claude užduotys (laiškų rūšiavimas, paskyrimai).' }
    $ats = [System.Windows.Forms.MessageBox]::Show($forma, $tekstas, 'Pašalinti paskyrą', 'YesNo', 'Warning')
    if ($ats -ne 'Yes') { return }
    $e.Salinti = $true
    foreach ($c in @($e.Vardas, $e.ElPastas, $e.Slaptazodis, $e.Serveris)) { $c.Enabled = $false }
    $e.Trinti.Text = '↺'
    Busena $e 'bus pašalinta' ([System.Drawing.Color]::DarkOrange)
  })

  [void]$eilutes.Add($r)
  Isdestyti
  return $r
}

$prideti = New-Object System.Windows.Forms.Button
$prideti.Text = '+ Pridėti pašto dėžutę'
$prideti.Location = New-Object System.Drawing.Point(15, 335)
$prideti.Size = New-Object System.Drawing.Size(190, 32)
$forma.Controls.Add($prideti)
$prideti.Add_Click({ $r = Nauja-Eilute $null; $skydas.ScrollControlIntoView($r.Vardas); [void]$r.ElPastas.Focus() })

$mygtukas = New-Object System.Windows.Forms.Button
$mygtukas.Text = 'Patikrinti ir išsaugoti'
$mygtukas.Location = New-Object System.Drawing.Point(780, 333)
$mygtukas.Size = New-Object System.Drawing.Size(200, 36)
$mygtukas.Anchor = 'Top, Right'
$mygtukas.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
$forma.Controls.Add($mygtukas)

$zurnalas = New-Object System.Windows.Forms.TextBox
$zurnalas.Multiline = $true
$zurnalas.ReadOnly = $true
$zurnalas.ScrollBars = 'Vertical'
$zurnalas.BackColor = [System.Drawing.Color]::White
$zurnalas.Location = New-Object System.Drawing.Point(15, 378)
$zurnalas.Size = New-Object System.Drawing.Size(965, 205)
$zurnalas.Anchor = 'Top, Bottom, Left, Right'
$forma.Controls.Add($zurnalas)

function Rasyti($t) { $zurnalas.AppendText($t + "`r`n") }

function Uzrakinti([bool]$taip) {
  foreach ($c in @($prideti, $mygtukas, $skydas)) { $c.Enabled = -not $taip }
}

# ---------- Patikrinimas ir išsaugojimas ----------

$bus = [hashtable]::Synchronized(@{ zinute = ''; dabar = -1; rez = [hashtable]::Synchronized(@{}) })
$darbas = @{ ps = $null; h = $null; paskutine = ''; tikrinamos = @(); dabar = -1 }
$laikmatis = New-Object System.Windows.Forms.Timer
$laikmatis.Interval = 300

# Surenka, ką reikia daryti. Grąžina $null, jei yra klaidų (jos parodomos eilutėse)
function Surinkti {
  $ok = $true
  $vardai = @{}
  $planas = @{ tikrinti = @(); pervadinti = @(); salinti = @() }
  for ($i = 0; $i -lt $eilutes.Count; $i++) {
    $r = $eilutes[$i]
    if ($r.Salinti) { $planas.salinti += $r.Orig; continue }
    $v = $r.Vardas.Text.Trim(); $el = $r.ElPastas.Text.Trim(); $pw = $r.Slaptazodis.Text; $srv = $r.Serveris.Text.Trim()
    if (-not $r.Orig -and -not $v -and -not $el -and -not $pw -and -not $srv) { continue }  # tuščia nauja eilutė
    $klaida = $null
    if ($el -notmatch '^[^\s@"\\]+@[^\s@"\\]+\.[^\s@"\\]+$') { $klaida = 'neteisingas el. paštas' }
    elseif ($v -notmatch '^[A-Za-z0-9_-]{1,30}$') { $klaida = 'vardas: tik raidės a-z, skaičiai, - ir _' }
    elseif ($vardai.ContainsKey($v.ToLower())) { $klaida = 'toks vardas jau yra' }
    elseif ($srv -and $srv -notmatch '^[a-zA-Z0-9]([a-zA-Z0-9.-]*[a-zA-Z0-9])?$') { $klaida = 'neteisingas serveris' }
    $keiciasi = (-not $r.Orig) -or ($el -ne $r.OrigEl) -or ($srv -and $srv -ne $r.OrigHost)
    if (-not $klaida -and $keiciasi -and -not $pw) { $klaida = 'įveskite slaptažodį' }
    if ($klaida) { Busena $r ('✖ ' + $klaida) ([System.Drawing.Color]::Red); $ok = $false; continue }
    $vardai[$v.ToLower()] = $true
    if ($pw) {
      $planas.tikrinti += @{ i = $i; el = $el; pw = $pw; srv = $srv; vardas = $v }
      Busena $r 'laukia patikrinimo' ([System.Drawing.Color]::Gray)
    } elseif ($v -ne $r.Orig) {
      $planas.pervadinti += @{ i = $i; orig = $r.Orig; name = $v; el = $el; pw = $null; host = $null; port = $null }
    }
  }
  if (-not $ok) { return $null }
  return $planas
}

function Issaugoti($pakeitimai, $salinti) {
  $pakeitimai = @($pakeitimai | Where-Object { $_ })
  $salinti = @($salinti | Where-Object { $_ })
  Rasyti 'Ruošiamas pašto serveris (pirmą kartą gali užtrukti iki minutės)...'
  $forma.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
  [System.Windows.Forms.Application]::DoEvents()
  try { $s = Paruosti-Serveri } finally { $forma.Cursor = [System.Windows.Forms.Cursors]::Default }
  if ($pakeitimai.Count -or $salinti.Count) {
    foreach ($e in (Irasyti-Paskyras $pakeitimai $salinti)) { Rasyti $e }
  }
  foreach ($e in (Prijungti-Konektoriu $s)) { Rasyti $e }
}

# Po išsaugojimo eilutės tampa „prijungtomis“, pašalintos dingsta
function Atnaujinti-Eilutes($pakeitimai) {
  # Pirma atnaujiname pagal numerius (i), tik tada šaliname - kitaip numeriai pasislinktų
  foreach ($p in @($pakeitimai | Where-Object { $_ })) {
    $r = $eilutes[$p.i]
    $r.Orig = $p.name; $r.OrigEl = $p.el
    if ($p.host) { $r.OrigHost = $p.host; $r.Serveris.Text = $p.host }
    if (-not $p.pw) { Busena $r '✔ pervadinta' ([System.Drawing.Color]::Green) }
    $r.Slaptazodis.Text = ''
    Uzuomina $r.Slaptazodis 'nekeičiamas'
  }
  foreach ($r in @($eilutes)) {
    if ($r.Salinti) {
      foreach ($c in $r.Valdikliai) { $skydas.Controls.Remove($c); $c.Dispose() }
      [void]$eilutes.Remove($r)
    }
  }
  Isdestyti
}

$laikmatis.Add_Tick({
  if ($bus.dabar -ne $darbas.dabar) {
    $darbas.dabar = $bus.dabar
    if ($bus.dabar -ge 0) { Busena $eilutes[$bus.dabar] 'tikrinama...' ([System.Drawing.Color]::Blue) }
  }
  if ($bus.zinute -and $bus.zinute -ne $darbas.paskutine -and $bus.dabar -ge 0) {
    $darbas.paskutine = $bus.zinute
    Rasyti ($eilutes[$bus.dabar].ElPastas.Text.Trim() + ': ' + $bus.zinute)
  }
  if (-not $darbas.h.IsCompleted) { return }
  $laikmatis.Stop()
  try { [void]$darbas.ps.EndInvoke($darbas.h) } catch { Rasyti ('KLAIDA tikrinant: ' + $_.Exception.Message) }
  $darbas.ps.Dispose()

  $pakeitimai = @()
  $nepavyko = 0
  foreach ($x in $darbas.tikrinamos) {
    $r = $eilutes[$x.i]
    $res = $bus.rez[$x.i]
    if ($res -and $res.ok) {
      $kiek = if ($null -ne $res.laisku) { ', laiškų: ' + $res.laisku } else { '' }
      Busena $r ('✔ ' + $res.host + $kiek) ([System.Drawing.Color]::Green)
      Rasyti ($x.el + ': prisijungta prie ' + $res.host + ':' + $res.port + $kiek)
      $pakeitimai += @{ i = $x.i; orig = $r.Orig; name = $x.vardas; el = $x.el; pw = $x.pw; host = $res.host; port = $res.port }
    } else {
      $kl = if ($res) { $res.klaida } else { 'patikrinti nepavyko' }
      Busena $r ('✖ ' + $kl) ([System.Drawing.Color]::Red)
      Rasyti ('KLAIDA ' + $x.el + ': ' + $kl)
      $nepavyko++
    }
  }
  try {
    $visi = @($pakeitimai) + @($darbas.pervadinti)
    Issaugoti $visi $darbas.salinti
    Atnaujinti-Eilutes $visi
    if ($nepavyko) {
      Rasyti ('Išsaugota, bet ' + $nepavyko + ' dėžučių patikrinti nepavyko (pažymėtos raudonai) - jos neįrašytos. Pataisykite ir spauskite dar kartą.')
    } else {
      Rasyti 'BAIGTA. Atidarykite Claude - paštas veiks bet kuriame pokalbyje ir aplanke.'
    }
  } catch {
    Rasyti ('KLAIDA: ' + $_.Exception.Message)
  }
  Uzrakinti $false
})

$mygtukas.Add_Click({
  # Veikianti Claude programa nustatymus perrašo savo kopija, todėl ji turi būti visiškai uždaryta
  $veikia = @(Get-Process -Name 'claude' -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path -notmatch '\\claude-code\\' })
  if ($veikia.Count -and -not $NetikrintiClaude) { Rasyti 'KLAIDA: Claude dar veikia. Uždarykite jį visiškai: piktograma prie laikrodžio - dešinys pelės mygtukas - Quit. Tada spauskite dar kartą.'; return }
  $planas = Surinkti
  if (-not $planas) { Rasyti 'KLAIDA: pataisykite raudonai pažymėtas eilutes.'; return }
  Uzrakinti $true
  $darbas.tikrinamos = @($planas.tikrinti)
  $darbas.pervadinti = @($planas.pervadinti)
  $darbas.salinti = @($planas.salinti)
  $bus.rez.Clear(); $bus.dabar = -1; $bus.zinute = ''
  $darbas.dabar = -1; $darbas.paskutine = ''
  $sarasas = @($planas.tikrinti | ForEach-Object { @{ i = $_.i; el = $_.el; pw = $_.pw; srv = $_.srv } })
  $ps = [powershell]::Create()
  [void]$ps.AddScript($tikrinimas.ToString()).AddArgument($sarasas).AddArgument($bus)
  $darbas.ps = $ps
  $darbas.h = $ps.BeginInvoke()
  $laikmatis.Start()
})

# ---------- Pradžia: jau prijungtos dėžutės ----------

$forma.Add_Shown({
  try {
    $esamos = @(Skaityti-Paskyras)
  } catch {
    Rasyti ('KLAIDA skaitant accounts.json: ' + $_.Exception.Message)
    $esamos = @()
  }
  foreach ($a in $esamos) { [void](Nauja-Eilute $a) }
  if (-not ($esamos | Where-Object { $_.name -eq 'biuras' })) {
    $r = Nauja-Eilute $null
    $r.Vardas.Text = 'biuras'
  }
  Rasyti ('Paskyros saugomos: ' + (Join-Path $ImapAplankas 'accounts.json') + '. Jau prijungtų dėžučių: ' + $esamos.Count + '.')
})

[void]$forma.ShowDialog()
