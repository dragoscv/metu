<#
Land gate for the metu repo -- the `landGate.metu` entry in agentq-config.json.

Why it exists: agentq runs a repo's land gate inside a freshly reset slot, and it
only installs dependencies when `git diff --name-only <base> HEAD` shows a lockfile
change. A land whose topic does NOT touch pnpm-lock.yaml therefore reaches the gate
with NO node_modules, and a bare `pnpm ...` fails there and blocks every land.

What it runs: the repo's OWN scripts. `pnpm turbo run lint typecheck test` is exactly
what ci.yml runs (lint + typecheck, then test; turbo typecheck/lint depend on ^build,
so the packages are built first). `test` is currently a no-op -- see
.github/instructions/testing.instructions.md ("Zero test files exist today"). `build`
is deliberately NOT run: ci.yml only builds with dummy DATABASE_URL/AUTH_SECRET env
supplied, which a bare gate slot does not have, and the local husky hooks do not build
either.

Exit 0 = the branch may land. Non-zero = it may not.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'

# This script lives at <repo>\scripts\land_gate.ps1, so the repo root is its parent.
# Resolve everything from the SCRIPT's directory: the caller's cwd is not our cwd.
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (Test-Path (Join-Path $root 'node_modules')) {
    Write-Host 'land_gate: node_modules present - skipping install'
} else {
    Write-Host 'land_gate: node_modules absent - running pnpm install --frozen-lockfile --prefer-offline'
    & pnpm install --frozen-lockfile --prefer-offline
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine("land_gate: pnpm install FAILED ($LASTEXITCODE) - cannot gate this slot")
        exit $LASTEXITCODE
    }
    Write-Host 'land_gate: install done'
}

Write-Host 'land_gate: pnpm turbo run lint typecheck test (the repo gate)'
& pnpm turbo run lint typecheck test
$code = $LASTEXITCODE
if ($code -ne 0) { Write-Host "land_gate: FAILED ($code)" } else { Write-Host 'land_gate: PASS' }
exit $code
