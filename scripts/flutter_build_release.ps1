Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$EnvFile = if ($env:SERVIO_ENV_FILE) {
  $env:SERVIO_ENV_FILE
} else {
  Join-Path $RootDir ".env.local"
}

if (-not (Test-Path -LiteralPath $EnvFile)) {
  $fallbackEnv = Join-Path $RootDir ".env"
  if (Test-Path -LiteralPath $fallbackEnv) {
    $EnvFile = $fallbackEnv
  } else {
    throw "Missing environment file. Create .env.local from .env.example."
  }
}

$envValues = @{}
foreach ($line in Get-Content -LiteralPath $EnvFile) {
  $trimmed = $line.Trim()
  if (-not $trimmed -or $trimmed.StartsWith("#")) {
    continue
  }

  $separatorIndex = $trimmed.IndexOf("=")
  if ($separatorIndex -lt 1) {
    continue
  }

  $key = $trimmed.Substring(0, $separatorIndex).Trim()
  $value = $trimmed.Substring($separatorIndex + 1).Trim()

  if (
    ($value.StartsWith('"') -and $value.EndsWith('"')) -or
    ($value.StartsWith("'") -and $value.EndsWith("'"))
  ) {
    $value = $value.Substring(1, $value.Length - 2)
  }

  $envValues[$key] = $value
}

if (
  [string]::IsNullOrWhiteSpace($envValues["SUPABASE_URL"]) -or
  [string]::IsNullOrWhiteSpace($envValues["SUPABASE_ANON_KEY"])
) {
  throw "SUPABASE_URL and SUPABASE_ANON_KEY must be set in $EnvFile."
}

$dartDefines = @(
  "--dart-define=SUPABASE_URL=$($envValues["SUPABASE_URL"])",
  "--dart-define=SUPABASE_ANON_KEY=$($envValues["SUPABASE_ANON_KEY"])",
  "--dart-define=R2_PUBLIC_URL=$($envValues["R2_PUBLIC_URL"])",
  "--dart-define=GOOGLE_MAPS_API_KEY=$($envValues["GOOGLE_MAPS_API_KEY"])"
)

if (-not [string]::IsNullOrWhiteSpace($envValues["GOOGLE_MAPS_ANDROID_API_KEY"])) {
  $dartDefines += "--dart-define=GOOGLE_MAPS_ANDROID_API_KEY=$($envValues["GOOGLE_MAPS_ANDROID_API_KEY"])"
}

if (-not [string]::IsNullOrWhiteSpace($envValues["FCM_ENABLED"])) {
  $dartDefines += "--dart-define=FCM_ENABLED=$($envValues["FCM_ENABLED"])"
}

if (-not [string]::IsNullOrWhiteSpace($envValues["CRASHLYTICS_ENABLED"])) {
  $dartDefines += "--dart-define=CRASHLYTICS_ENABLED=$($envValues["CRASHLYTICS_ENABLED"])"
}

if (-not [string]::IsNullOrWhiteSpace($envValues["CRASHLYTICS_TEST_ENABLED"])) {
  $dartDefines += "--dart-define=CRASHLYTICS_TEST_ENABLED=$($envValues["CRASHLYTICS_TEST_ENABLED"])"
}

Push-Location $RootDir
try {
  flutter build appbundle --release @dartDefines @args
} finally {
  Pop-Location
}
