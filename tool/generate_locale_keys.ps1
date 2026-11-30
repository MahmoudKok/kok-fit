$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$english = Get-Content -LiteralPath (Join-Path $root 'assets/i18n/en.json') -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
$arabic = Get-Content -LiteralPath (Join-Path $root 'assets/i18n/ar.json') -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable

if (Compare-Object $english.Keys $arabic.Keys) {
  throw 'English and Arabic translation keys must match.'
}

$lines = @(
  '// Generated from assets/i18n by tool/generate_locale_keys.ps1.'
  ''
  'abstract final class LocaleKeys {'
)
foreach ($key in $english.Keys) {
  if ($key -cnotmatch '^[a-z][a-z0-9_]*$') {
    throw "Invalid locale key: $key"
  }
  $lines += "  static const String $key = '$key';"
}
$lines += '}'
$directory = Join-Path $root 'lib/generated'
[void][IO.Directory]::CreateDirectory($directory)
[IO.File]::WriteAllText(
  (Join-Path $directory 'locale_keys.g.dart'),
  (($lines -join "`n") + "`n")
)
