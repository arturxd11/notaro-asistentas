# Pašto konektoriaus patikra. Surenka, kas įdiegta ir kur, į diagnostika.txt darbalaukyje.
# Slaptažodžių NErašo (tik paskyrų vardus, serverius ir el. pašto adresus).

$ErrorActionPreference = 'Continue'
$isvestis = New-Object System.Collections.Generic.List[string]
function Irasas($t) { $isvestis.Add([string]$t) }
function Antraste($t) { Irasas ''; Irasas ('===== ' + $t + ' =====') }

Antraste 'Kompiuteris'
Irasas ('Data: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm'))
Irasas ('Vartotojas: ' + $env:USERNAME + '   Administratorius: ' + ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))
Irasas ('USERPROFILE: ' + $env:USERPROFILE)
Irasas ('LOCALAPPDATA: ' + $env:LOCALAPPDATA)
Irasas ('APPDATA: ' + $env:APPDATA)
Irasas ('Windows: ' + [Environment]::OSVersion.VersionString)

Antraste 'Claude programa'
$msix = @(Get-AppxPackage -Name 'Claude*' -ErrorAction SilentlyContinue)
foreach ($p in $msix) { Irasas ('MSIX: ' + $p.Name + ' ' + $p.Version + ' -> ' + $p.InstallLocation) }
foreach ($k in @("$env:LOCALAPPDATA\AnthropicClaude", "$env:LOCALAPPDATA\Programs\Claude", "$env:ProgramFiles\Claude")) {
  if (Test-Path $k) { Irasas ('Įprastas diegimas: ' + $k) }
}
if (-not $msix.Count) { Irasas 'MSIX paketas nerastas' }
$proc = @(Get-Process -Name 'claude' -ErrorAction SilentlyContinue)
Irasas ('Claude procesų dabar: ' + $proc.Count + $(if ($proc.Count) { ' (' + (($proc | ForEach-Object { $_.Path } | Select-Object -Unique) -join '; ') + ')' }))

Antraste 'Pašto paskyros (.imap-mcp)'
$imap = Join-Path $env:USERPROFILE '.imap-mcp'
Irasas ('.key: ' + (Test-Path "$imap\.key"))
if (Test-Path "$imap\accounts.json") {
  try {
    $acc = @((Get-Content "$imap\accounts.json" -Raw -Encoding UTF8) | ConvertFrom-Json)
    foreach ($a in $acc) { Irasas ('paskyra: ' + $a.name + ' | ' + $a.email + ' | ' + $a.host + ':' + $a.port + ' | tls=' + $a.tls + ' | slaptažodis užšifruotas=' + ([string]$a.password -match '^[0-9a-f]{32}:[0-9a-f]+$')) }
  } catch { Irasas ('accounts.json KLAIDA: ' + $_.Exception.Message) }
} else { Irasas 'accounts.json NĖRA' }

Antraste 'Pašto serveris (ClaudePastas)'
$kon = Join-Path $env:LOCALAPPDATA 'ClaudePastas'
$node = Join-Path $kon 'node.exe'
$idx = Join-Path $kon 'node_modules\imap-mcp-server\dist\index.js'
Irasas ('node.exe: ' + (Test-Path $node) + '   index.js: ' + (Test-Path $idx))
if (Test-Path $node) {
  try { Irasas ('node versija: ' + (& $node -v)) } catch { Irasas ('node NEPASILEIDŽIA: ' + $_.Exception.Message) }
}
if ((Test-Path $node) -and (Test-Path $idx)) {
  $js = Join-Path $env:TEMP 'pasto-diag.js'
  @'
const {spawn}=require("child_process");
const p=spawn(process.argv[2],[process.argv[3]],{env:{...process.env,IMAP_MCP_ENABLED_TOOLS:"imap_list_folders,imap_connect"}});
let buf="",klaidos="";p.stderr.on("data",d=>klaidos+=d);
p.stdout.on("data",d=>{buf+=d;const ls=buf.split("\n");buf=ls.pop();for(const l of ls){try{const m=JSON.parse(l);if(m.id===2){console.log("Serveris atsako, įrankiai: "+m.result.tools.map(t=>t.name).join(", "));p.kill();process.exit(0)}}catch{}}});
const w=o=>p.stdin.write(JSON.stringify(o)+"\n");
w({jsonrpc:"2.0",id:1,method:"initialize",params:{protocolVersion:"2024-11-05",capabilities:{},clientInfo:{name:"diag",version:"1"}}});
setTimeout(()=>{w({jsonrpc:"2.0",method:"notifications/initialized"});w({jsonrpc:"2.0",id:2,method:"tools/list"})},3000);
setTimeout(()=>{console.log("Serveris NEATSAKĖ per 40 s. stderr: "+klaidos.slice(0,800));p.kill();process.exit(1)},40000);
'@ | Set-Content -LiteralPath $js -Encoding UTF8
  Irasas (& $node $js $node $idx 2>&1 | Out-String).Trim()
  Remove-Item -LiteralPath $js -ErrorAction SilentlyContinue
}

Antraste 'Nustatymų failai (mcpServers)'
$failai = @((Join-Path $env:USERPROFILE '.claude.json'), (Join-Path $env:APPDATA 'Claude\claude_desktop_config.json'))
Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Claude-Data') -Directory -Filter 'claude*' -ErrorAction SilentlyContinue | ForEach-Object { $failai += (Join-Path $_.FullName 'claude_desktop_config.json') }
Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Packages') -Directory -Filter 'Claude_*' -ErrorAction SilentlyContinue |
  ForEach-Object { $failai += (Join-Path $_.FullName 'LocalCache\Roaming\Claude\claude_desktop_config.json') }
foreach ($f in $failai) {
  if (-not (Test-Path -LiteralPath $f)) { Irasas ($f + ' -> NĖRA'); continue }
  try {
    $o = (Get-Content -LiteralPath $f -Raw -Encoding UTF8) | ConvertFrom-Json
    $vardai = if ($o.mcpServers) { ($o.mcpServers.PSObject.Properties.Name) -join ', ' } else { '(nėra mcpServers)' }
    Irasas ($f + ' -> serveriai: ' + $vardai)
    if ($o.mcpServers.imap) {
      Irasas ('   imap.command: ' + $o.mcpServers.imap.command + '  (yra: ' + (Test-Path -LiteralPath $o.mcpServers.imap.command) + ')')
      Irasas ('   imap.args: ' + ($o.mcpServers.imap.args -join ' ') + '  (yra: ' + (Test-Path -LiteralPath ($o.mcpServers.imap.args | Select-Object -First 1)) + ')')
    }
  } catch { Irasas ($f + ' -> KLAIDA skaitant: ' + $_.Exception.Message) }
}

Antraste 'Claude žurnalai (imap)'
$zurnalai = @(Join-Path $env:APPDATA 'Claude\logs')
Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Claude-Data') -Directory -Filter 'claude*' -ErrorAction SilentlyContinue | ForEach-Object { $zurnalai += (Join-Path $_.FullName 'logs') }
Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Packages') -Directory -Filter 'Claude_*' -ErrorAction SilentlyContinue |
  ForEach-Object { $zurnalai += (Join-Path $_.FullName 'LocalCache\Roaming\Claude\logs') }
foreach ($z in $zurnalai) {
  if (-not (Test-Path $z)) { Irasas ($z + ' -> NĖRA'); continue }
  Irasas ($z + ' -> ' + ((Get-ChildItem $z -File | Select-Object -ExpandProperty Name) -join ', '))
  foreach ($l in (Get-ChildItem $z -File -Filter '*imap*' -ErrorAction SilentlyContinue)) {
    Irasas ('--- ' + $l.Name + ' (paskutinės 30 eilučių) ---')
    Get-Content -LiteralPath $l.FullName -Tail 30 -Encoding UTF8 | ForEach-Object { Irasas $_ }
  }
  $main = Join-Path $z 'main.log'
  if (Test-Path $main) {
    Irasas '--- main.log eilutės apie MCP / imap (paskutinės 25) ---'
    Get-Content -LiteralPath $main -Encoding UTF8 | Select-String -Pattern 'imap|mcp|claude_desktop_config' | Select-Object -Last 25 | ForEach-Object { Irasas $_.Line }
  }
}

$rez = Join-Path ([Environment]::GetFolderPath('Desktop')) 'diagnostika.txt'
[IO.File]::WriteAllLines($rez, $isvestis, (New-Object System.Text.UTF8Encoding($true)))
Start-Process notepad.exe -ArgumentList "`"$rez`""
