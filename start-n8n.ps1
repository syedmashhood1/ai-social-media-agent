$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$env:SOCIAL_AGENT_DIR = $root
Write-Host "Project folder: $root"
Write-Host "Open http://localhost:5678 after n8n finishes starting."
n8n start
