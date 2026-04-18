param(
    [Parameter(Mandatory)][string]$ConfigFile,
    [Parameter(Mandatory)][string]$ServerIP,
    [Parameter(Mandatory)][string]$BackendPort
)

$content = Get-Content $ConfigFile -Raw

$content = $content -replace '(?m)^#define CFG_SERVER_IP\s+"[^"]*"', "#define CFG_SERVER_IP `"$ServerIP`""
$content = $content -replace '(?m)^#define CFG_BACKEND_PORT\s+"[^"]*"', "#define CFG_BACKEND_PORT `"$BackendPort`""

Set-Content $ConfigFile $content -NoNewline
