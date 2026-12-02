# Contributing to metu

metu is MIT-licensed (see [LICENSE](LICENSE)). By opening a pull request you agree
that your contribution is licensed under the same terms.

Before changing anything, read [`.github/copilot-instructions.md`](.github/copilot-instructions.md) —
it is the brief every contributor (human or agent) is expected to read first. Domain
rules live in [`.github/instructions/`](.github/instructions/), multi-step recipes in
[`.github/skills/`](.github/skills/), and background in [`docs/`](docs/).

## Setup

- **Toolchain** — the Node and pnpm versions are pinned: `.nvmrc` / `.node-version`
  for Node (use `fnm use` or `nvm use`), and `packageManager` in `package.json` for
  pnpm (`corepack enable` picks it up). Always use **pnpm** — never npm or yarn.
- **Install** — `pnpm install`. Shared dependency versions come from the
  `pnpm-workspace.yaml` `catalog:`; add a new version there, not inline.
- **Environment** — `Copy-Item .env.example .env.local` and fill it in.
  [`.env.example`](.env.example) is the list of variables; `docs/development.md`
  (§ Environment) describes the optional ones and `docs/deployment.md` (§ Vercel
  environment variables) the production set.
- **Database** — `pnpm db:push` applies the Drizzle schema to your Neon dev branch
  (creates the `vector` and `pg_trgm` extensions first). `pnpm db:seed` loads demo
  data.

## Scripts

| Command                                                  | What it does                                                      |
| -------------------------------------------------------- | ----------------------------------------------------------------- |
| `pnpm dev`                                               | web + worker + mcp-server in parallel (Turborepo)                 |
| `pnpm build` / `pnpm lint` / `pnpm typecheck`            | per-package build, ESLint, `tsc`                                  |
| `pnpm test`                                              | Vitest across the workspace (Turborepo)                           |
| `pnpm exec vitest run`                                   | the same suite from the repository root (root `vitest.config.ts`) |
| `pnpm format`                                            | Prettier                                                          |
| `pnpm db:generate` / `db:push` / `db:studio` / `db:seed` | Drizzle                                                           |
| `pnpm lint:workspace-scope`                              | fails on a query that is missing its `workspace_id` filter        |

## Before you open a PR

1. **Run the verifying command and read its output** — `pnpm typecheck`, `pnpm lint`
   and `pnpm test` must pass. A change is not done until you have seen it pass.
2. **Conventional Commits** — `type(scope): subject`, imperative, lower-case. The
   allowed types and the package/app scope list are declared in
   [`commitlint.config.cjs`](commitlint.config.cjs) and enforced by
   [`.husky/commit-msg`](.husky/commit-msg).
3. **One concern per PR**; keep diffs small (< 400 lines when possible). The hooks
   format only the files the commit changes (`.husky/pre-commit`).
4. **Update the changelog** — add an entry to [`CHANGELOG.md`](CHANGELOG.md) when a
   release-facing behaviour changes.

## Reporting bugs and security issues

- Bugs and feature requests go through GitHub issues.
- **Do not open a public issue for a security problem.** Send it privately to the
  maintainer (see the repository owner on GitHub); never file it as a public issue.

## Where the deeper docs live

[`docs/README.md`](docs/README.md) is the index. Start with
[`docs/architecture.md`](docs/architecture.md) for the system design,
[`docs/development.md`](docs/development.md) for local setup and
[`docs/deployment.md`](docs/deployment.md) for production. The licence policy is in
[`docs/legal/license-policy.md`](docs/legal/license-policy.md).
