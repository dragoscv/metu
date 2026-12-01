<#
Land gate for the metu repo -- the `landGate.metu` entry in agentq-config.json.

Why it exists: agentq runs a repo's land gate inside a freshly reset slot, and it
only installs dependencies when `git diff --name-only <base> HEAD` shows a lockfile
change. A land whose topic does NOT touch pnpm-lock.yaml therefore reaches the gate
with NO node_modules, and a bare `pnpm ...` fails there and blocks every land.

What it runs: the repo's OWN scripts -- `pnpm turbo run typecheck test` (turbo typecheck
depends on ^build, so the packages are built first). `test` is currently a no-op -- see
.github/instructions/testing.instructions.md ("Zero test files exist today").

Two repo scripts the CI additionally runs are deliberately NOT run here, both with a
reason, neither is the gate's job to fix:
    * `build` only succeeds in ci.yml because it is handed dummy DATABASE_URL/AUTH_SECRET
        env a bare gate slot does not have; the local husky hooks do not build either.
    * `lint` is genuinely RED on main right now, so including it would fail every land.
        VERIFIED 2026-12-01: `pnpm turbo run lint` fails in `@metu/hub` with
        "'eslint' is not recognized as an internal or external command", in BOTH a freshly
        installed bare slot and the main clone; only apps/web declares eslint, and pnpm
        12.8.0 does not public-hoist it to the workspace root. Re-add `lint` here once the
        non-web packages declare eslint again.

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

Write-Host 'land_gate: pnpm turbo run typecheck test (the repo gate)'
& pnpm turbo run typecheck test
$code = $LASTEXITCODE
if ($code -ne 0) { Write-Host "land_gate: FAILED ($code)" } else { Write-Host 'land_gate: PASS' }
exit $code
