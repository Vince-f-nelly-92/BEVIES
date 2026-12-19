$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$source = Get-Content 'lib/firebase_options.dart' -Raw
$match = [regex]::Match($source, '(?s)static\s+const\s+FirebaseOptions\s+web\s*=\s*FirebaseOptions\s*\((.*?)\);')
if (!$match.Success) { throw 'Configuration Web introuvable dans lib/firebase_options.dart.' }
$config = @{}
foreach ($field in @('apiKey','appId','messagingSenderId','projectId','authDomain','storageBucket','measurementId','databaseURL')) {
  $m = [regex]::Match($match.Groups[1].Value, "\b${field}\s*:\s*'([^']+)'")
  if ($m.Success) { $config[$field] = $m.Groups[1].Value }
}
foreach ($field in @('apiKey','appId','messagingSenderId','projectId')) { if (!$config.ContainsKey($field)) { throw "Champ Firebase absent : $field" } }
if ($config.projectId -ne 'bevies-ecc64') { throw 'Projet Firebase inattendu.' }
$js = 'self.BEVIES_FIREBASE_CONFIG = ' + ($config | ConvertTo-Json -Compress) + ';'
[System.IO.File]::WriteAllText((Join-Path $PWD 'web/bevies-firebase-config.js'), $js, (New-Object System.Text.UTF8Encoding($false)))
Write-Host 'Configuration Web Push creee.' -ForegroundColor Green
