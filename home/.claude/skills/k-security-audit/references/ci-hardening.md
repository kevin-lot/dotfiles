# CI, supply chain and repository settings

The method and the commands of a hardening of the CI, first done on an IntelliJ plugin (Kotlin, Gradle, GitHub
Actions, a public repository, releases that IDEs install as updates). Adapt the build tool (Gradle, Cargo, npm…).
Each change is one commit; each setting needs the user's yes.

## Order of the fixes

1. No token after the checkout (`persist-credentials: false`).
2. Full tool versions in `mise.toml`, and `mise.lock` with checksums.
3. A CI job `audit`: zizmor on the workflows, exceptions in `.github/zizmor.yml` with their reasons.
4. Lock files for every dependency (transitive ones too), and osv-scanner in the `audit` job; accept only what is not
   in the shipped artifact, with a reason and an end date.
5. A dependency agent (GitHub agentic workflow), as in `lokal-drive`: it updates the tools, the build tool, the
   libraries and the platform, rewrites the locks, and opens one pull request. The user adds its secret.
6. The licenses of imported code in the shipped artifact (MIT, Apache 2.0 and `NOTICE`).
7. Settings: immutable releases, a ruleset for the release tags, a ruleset for the default branch.

## Checks (read only)

| Area | What to check | How |
|---|---|---|
| Triggers | `pull_request`, not `pull_request_target`; the release job runs only on a pushed tag | read the workflow |
| Permissions | `contents: read` at the top; write only in the job that needs it | read the workflow; `gh api repos/<r>/actions/permissions/workflow` |
| Injection | no `${{ … }}` inside a `run:` script; values go through `env:` | read the workflow; zizmor |
| Cache | a pull request cannot write a cache that `main` or a tag restores | `cache-read-only` outside `main`; GitHub scopes the PR caches |
| Artifacts | the release uses the artifact of the same run, named files only | read the workflow |
| Checkout | `persist-credentials: false` (no token in `.git/config`) | zizmor `artipacked` |
| Action pins | each `uses:` is a full SHA, and the SHA is the commit of the tag in the comment | `gh api` (see 3.1) |
| Build tool | the Gradle wrapper jar equals the official one; the distribution has a checksum | `sha256sum` vs `https://services.gradle.org/distributions/gradle-<v>-wrapper.jar.sha256` |
| Dependencies | fixed versions (no `+`, no `latest`), known repositories | `grep` of the build files |
| Tool versions | `mise.toml` pins full versions; `mise.lock` holds checksums | read `mise.toml` |
| Imports | upstream code is fetched at a full SHA; no upstream code runs | read the import scripts |
| npm fixtures | `package-lock.json` has `integrity` hashes; no install scripts | `grep` |
| Repository | protections, rulesets, immutable releases, collaborators, secrets, webhooks, deploy keys | `gh api` (see 3.2) |
| Secrets | the whole history, all refs | own regex with masked output, then gitleaks |
| `.gitignore` | rules for `.env`, keys, `.npmrc`, `local.properties` | read it |
| Licenses | the shipped artifact holds the licenses of imported code | `unzip -l` of the zip and of each jar |


## Repository settings (only with the user's yes)

```bash
gh api --method PUT repos/<owner>/<repo>/immutable-releases
```

```bash
gh api --method POST repos/<owner>/<repo>/rulesets --input - <<'EOF'
{
  "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}],
  "conditions": {"ref_name": {"exclude": [], "include": ["refs/tags/v*"]}},
  "enforcement": "active",
  "name": "release tags",
  "rules": [{"type": "creation"}, {"type": "deletion"}, {"type": "update"}],
  "target": "tag"
}
EOF
```

```bash
gh api --method POST repos/<owner>/<repo>/rulesets --input - <<'EOF'
{
  "conditions": {"ref_name": {"exclude": [], "include": ["~DEFAULT_BRANCH"]}},
  "enforcement": "active",
  "name": "main",
  "rules": [{"type": "deletion"}, {"type": "non_fast_forward"}],
  "target": "branch"
}
EOF
```

- `actor_id: 5` with `RepositoryRole` is the admin role: only an admin creates, moves or deletes a release tag.
- The `main` ruleset requires no pull request: a single developer can still push to `main`.
- To check at the next release: `gh release create <tag> <files> --verify-tag` with immutable releases on (gh uploads
  the files to a draft first, which is allowed).
- Left to the user: each collaborator with write access (still needed? two-factor authentication?).


## Tools

### mise and its lock

- Pin the full version (`java = "temurin-25.0.5.1+2.0.LTS"`, not `temurin-25`).
- `mise lock --platform linux-x64` writes `mise.lock` (checksum and URL of each tool). Run it after each change of
  `mise.toml`. `jdx/mise-action` then installs the locked versions.
- In a job that needs only some tools: `install_args: osv-scanner zizmor` and `cache: false`.

### zizmor

- Pinned in `mise.toml`. CI step: `zizmor --format=github .github/workflows`, with `GH_TOKEN: ${{ github.token }}`
  (the online audits: impostor commits, known vulnerable actions).
- Give `.github/workflows`, not `.`: the repository can hold test workflows (fixtures) that must not fail the CI.
- Exceptions go in `.github/zizmor.yml`, one comment with the reason each:

  ```yaml
  rules:
    cache-poisoning:
      ignore:
        - ci.yml
  ```

### osv-scanner and lock files

- osv-scanner reads lock files only. Gradle writes none by default: turn on `dependencyLocking { lockAllConfigurations() }`
  in `allprojects` (and in `buildSrc`).
- CI step: `osv-scanner scan source --config=osv-scanner.toml --format=gh-annotations --recursive --x-exclude=<fixtures> .`
- Accepted vulnerabilities go in `osv-scanner.toml`, each with a reason and an end date, so it comes back:

  ```toml
  [[IgnoredVulns]]
  id = "GHSA-…"
  ignoreUntil = 2027-03-05
  reason = "<package> <version>, a dependency of <what> (the tests only)."
  ```

- Accept only what is not in the shipped artifact. Check the artifact first (`unzip -Z1`).

### The dependency agent (gh aw)

- Source: `.github/workflows/dependencies-github-agentic-workflow.md` (front matter + steps in prose). Compile:
  `gh aw compile dependencies-github-agentic-workflow`. Commit the `.md`, the `.lock.yml`, `.github/aw/actions-lock.json`
  and the generated `.gitattributes`. Never edit the `.lock.yml`.
- The agent only reads; a separate job writes the pull request after a threat check (`safe-outputs`).
- Steps of the prompt: find or make the branch; update each tool of `mise.toml` (then `mise lock`); update the build
  tool (with its checksum); update the plugins and libraries one at a time (minor first, then major; undo what does
  not pass); update the platform; rewrite the locks after each change; run the full check before each commit; scan
  with osv-scanner; write one pull request with the list of updates, the left-out ones and the unfixed advisories.
- `network.allowed`: prefer the ecosystems (`defaults`, `github`, `java`, `kotlin`, …); add the hosts that no
  ecosystem covers (here `api.osv.dev`, `api.deps.dev`, some JetBrains hosts). `gh aw compile` proposes ecosystems.
- `tools.bash`: list each command prefix the agent may run (`"./gradlew:*"`, `"mise latest:*"`, `curl` limited to
  the version endpoints).
- The owner adds the secret: `gh secret set ANTHROPIC_API_KEY`. The agent never sets it.


## Problems met and their fixes

### Checks

- **zsh does not split words.** `set -- $var` in a loop gives one word in zsh: a SHA check printed false
  differences. Use `${=var}` in zsh, or `bash -c`.
- **Annotated tags.** `gh api repos/<a>/git/ref/tags/<t>` can give an object of type `tag`. Dereference it with
  `gh api repos/<a>/git/tags/<sha> --jq .object.sha` before comparing with the pinned SHA.
- **Secrets in the output.** The history scan prints the kind, the file, the commit, the first characters and the
  length, never the value. gitleaks with `--redact=100`.
- **A tool with no version set** (mise shim error): run it once with `mise exec <tool>@<version> -- <tool>`
  (gitleaks, actionlint with shellcheck), without changing the user's config.

### Repository settings to read

```bash
gh api repos/<r>/rulesets
gh api repos/<r>/branches/main/protection
gh api repos/<r>/immutable-releases
gh api repos/<r>/actions/permissions
gh api repos/<r>/actions/permissions/workflow
gh api repos/<r>/actions/permissions/fork-pr-contributor-approval
gh api repos/<r>/collaborators --jq '.[] | [.login, .role_name] | @tsv'
gh api repos/<r> --jq '.security_and_analysis'
```

Also the counts of `actions/secrets`, `hooks`, `keys` and `environments`.

### zizmor

- An inline `# zizmor: ignore[rule]` does not work after the version comment of a pinned action
  (`# v5.5.0, zizmor: …`), and a changed version comment makes a new finding. Use the config file.
- `cache-poisoning` on a workflow that releases from a tag and uses caches: acceptable when only `main` writes the
  caches and whoever can push to `main` can push a tag. Write this reason in the config.
- gh aw generates `npm install -g @anthropic-ai/claude-code@<version>`: zizmor `adhoc-packages`. Accept it for the
  `.lock.yml` file (fixed version, `NPM_CONFIG_MIN_RELEASE_AGE`).

### Gradle locking

- `./gradlew dependencies --write-locks` writes the lock of the root project only. Add a task in `allprojects` that
  resolves every configuration, and run `./gradlew lockDependencies --write-locks`:

  ```kotlin
  tasks.register("lockDependencies") {
      notCompatibleWithConfigurationCache("reads the configurations of the project when it runs")
      doFirst { require(gradle.startParameter.isWriteDependencyLocks) { "run it with --write-locks" } }
      doLast {
          configurations.filter { it.isCanBeResolved && !it.name.startsWith("intellijPluginVerifier") }.forEach { it.resolve() }
      }
  }
  ```

- Configurations with dynamic versions (the IDEs of the IntelliJ Plugin Verifier) fail to lock: turn locking off
  for them (`resolutionStrategy.deactivateDependencyLocking()`).
- Properties that change the resolved versions (offline pins): set `lockMode = LockMode.LENIENT` when they are present.
- Check after the change: the full test suite and the build pass with the locks; the task writes the same locks a
  second time.

### gh aw

- The default protected files of a pull request include `build.gradle.kts`, `gradle.properties`, `package.json`,
  `pom.xml`, `README.md`, `CLAUDE.md` and the top-level dot folders. Exclude the build files that the agent must
  change (`protected-files.exclude`), and keep `.github/` and the instruction files blocked.
- The first compile reports every secret and action as new and asks for approval: read the list (the standard secrets
  of gh aw, the pinned actions), then compile again.

### Licenses in the artifact

- Copy them with `processResources` of the root project, in one copy spec
  (`from(dir) { include(...); into("META-INF") }`). `from("a", "b") { … }` does not compile in Kotlin DSL (vararg).
- A test checks that `NOTICE` names each `THIRD_PARTY_LICENSE-*` file; `unzip -Z1` checks the jar.

## Decided against in the first project, to ask again

- Checksums of each build artifact (`verification-metadata.xml` for Gradle): costly when a platform brings hundreds of
  artifacts. The locks pin the versions only.
- Signing of the artifact: it protects only the clients that know the certificate.
- Secret scanning, push protection, Dependabot for the actions, gitleaks in the CI: free for a public repository. Ask.
