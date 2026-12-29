# Domains of a security audit

Select the domains that apply to the project. Adapt each check to the language and the code.
Each check is a question: find the code that answers it.

## 1. Race conditions and shared state

- Are the locks always taken in the same order? Is a lock held during I/O or an `await`?
- Is there a check, then an action, with a change possible between the two (TOCTOU)?
- Can a background job (download, upload, cache fill) end after the state changed, and write
  over newer data?
- Can a cache eviction or a cleanup delete a file that is in use or about to become user data?
- Is remote data read without the lock, then applied later? Can old data undo newer changes?
- Can two orders of the same events give a different state?

## 2. Data from outside

Data that other people control: shared files, names, metadata, server answers.

- Names and paths: separators, `.` and `..`, NUL, control characters, direction controls
  (U+202E), length limits.
- Links: can a target point outside its root?
- Trees and graphs: can the data make a loop? Is the depth limited? Is there recursion?
- Sizes, offsets and counts: overflow, negative values, very large allocations.
- Numbers: `NaN`, `Infinity`, values so large that they become negative.
- Parsers (XML, JSON, tags, binary formats): external entities (XXE), entity expansion
  ("billion laughs"), very deep nesting. Give the parser hundreds of random and cut files.
  Measure the time, not only the crashes.
- Regexes on data from outside: nested or repeated groups (`(a+)+`, `(\s*x)*`) take exponential time; a lazy
  `[\s\S]*?` that searches again from each start takes quadratic time on a long input that does not match (many
  `<a `, many blank lines). On the JVM, a long alternation or group repeated on a long line overflows the stack. Test
  each regex with about 50 000 hostile characters and a time limit; fix with possessive quantifiers, character classes
  that cannot overlap, and an end at `\z` for an unclosed block.
- Names used as paths: a dependency name, a package coordinate or a module name from a manifest
  (`"../../x": "1"` in `package.json`, `..` in a Maven coordinate) becomes a path outside its root. Accept only the
  syntax of a real name.
- Sizes before allocation: an image or a diagram made from data (`width * height`), a count of items (slices,
  steps, nodes). Check the product before you allocate.
- Display: markup in HTML, notifications or GUI labels; escape sequences in a terminal.
- URLs from the data: which schemes reach a player, an image loader or another program
  (`file:`, `data:`, `javascript:`, custom schemes)? Keep `http` and `https` only, when that is
  enough.

## 3. Local IPC and APIs

- Who can call: session or system bus, socket modes, local ports, sandboxed apps?
- Methods that delete or send: do they check their input, a limit, a confirmation?
- Do paths, IDs and JSON from the caller stay inside what they may touch?
- Can another program fake a signal or a callback?

## 4. Secrets

- Login (OAuth): PKCE, `state`, the address of the redirect server, time limits, what the
  answer page shows.
- Storage: keyring or a file with mode `0600`, atomic write, no symbolic link followed.
- Leaks: logs, error messages (URLs with a token or a query), status APIs, debug output,
  process arguments, environment.
- The output of a child tool that goes into a log: tools quote the addresses as written, with
  `https://user:token@host` (cargo, git, npm). Replace the user and password before the log, on the whole text,
  before you cut it to a length.
- Test and debug hooks: are they out of the release build? Check the binary with `strings`.

## 5. Files and permissions

- Modes of the directories and files that the program makes: cache, state, config, logs. Are
  directories that exist already closed too?
- Temporary files: a name that others can guess, a symbolic link followed, the mode set after
  the write.
  A fixed name in the shared temporary folder (`/tmp/<app>-x`) also lets another user make it first (a file in place
  of a folder): the feature stops. Keep the data in memory, or use a private temporary folder.
- Reads without a size limit: a manifest or a config of a project that is 1 GB, a device file (`/dev/zero`). Read with
  a limit (for example 8 MB).
- Writes into files that are not the user's own: a rename or a refactoring that follows a reference into a library, a
  vendored folder, a virtual environment or `node_modules`, which are often writable.
- Mounts and shared directories: `allow_other`, `setuid`, `dev`.

## 6. Network

- TLS: the certificates are verified, no option turns this off.
- Redirects: does the `Authorization` header go to another host? Does a redirect go from
  `https` to `http`?
- Addresses from the data: can they make the program send requests to the local network (SSRF)?
- Clear text: does a setting allow `http` (Android `usesCleartextTraffic`)?
- Time limits: on the full request or on each read? Can a long transfer finish? Can a silent
  server keep a place in a queue or a worker for ever?
- Answers: is the status code checked (`206` for a range)? Is the parsing typed?
- Sizes: is the body limited in memory and on disk? What if the server sends more than its
  `Content-Length`, or gives no `Content-Length`?

## 7. Commands, SQL and injection

- Commands: a shell or separate arguments? Can an argument start with `-`? `PATH`?
- SQL built with text concatenation instead of parameters.
- Templates, and deserialisation of data from outside.

## 8. Build, packages, CI and supply chain

- Triggers: `pull_request_target`, `workflow_run`, event data in a `run:` script.
- Token permissions: does each workflow set `permissions:` itself, or does it depend on the
  setting of the repository? What does each job get?
- The checkout keeps the token in `.git/config` (`persist-credentials`). Before you set it to
  `false`, find which step pushes, and with which token. Some actions remove the token of the
  checkout and put their own: then `false` does not protect the code that they run.
- Secrets: of the repository or of an environment? Which branches and tags can use them? Does a
  secret go into the environment of a step that runs code of the dependencies?
- Protections of the default branch and of the release tags. Check the plan first: on GitHub
  Free, a private repository has no rulesets and no branch protection (the API answers 403).
- Caches: can a job that runs code of the dependencies save a cache? Which other jobs restore
  it (the CI of the default branch, a release or signing job)?
- Actions pinned by commit SHA, above all near a secret.
- Bots and agents with a write token: what code do they run (build scripts of dependencies)?
  Can they read text from outside (prompt injection)? Which tools do they have?
- Packages: install scripts, file modes, `setuid`. Handling of the signing key.
- Audit of the dependency advisories in the CI.
- The commit of each pinned action is the commit of the tag in its comment (dereference an annotated tag). See
  references/ci-hardening.md.
- The build tool: the wrapper jar is the official one; the distribution has a checksum (`distributionSha256Sum`).
- Tool versions are full versions with checksums (`mise.lock`).
- Lock files for every ecosystem (Gradle has none by default), so that an advisory scanner can read them.
- The update channel of the releases (an update feed, `latest/download/…`): who can publish, can a published release
  change (immutable releases), are the release tags and the default branch protected (rulesets), who has write
  access. The artifact signed or not, and what a client checks.
- The licenses of imported code in the shipped artifact (MIT and Apache 2.0 ask for them; `NOTICE`): look into the
  artifact (`unzip -Z1`), not into the repository.

## 9. Robustness

- Panics or exceptions that data from outside can cause. Scan with the linters of the
  language: indexing, slicing, arithmetic overflow, `unwrap`.
- What happens after a panic in a worker: a caller that hangs, a lost thread?
- Memory without a limit. Recursion without a limit.
- A parser on data from outside: exponential time on nested input (a grammar with backtracking on `{{{{…`), stack
  overflow on deep or long input. Give it hostile inputs with a time limit.
- Slow peers that keep all the workers busy.
- Isolation of errors: can one bad item stop the work on the other items (a refresh queue, a
  loop)? Which types of errors does the handler really catch (in Dart, an `Error` is not an
  `Exception`)?

## 10. Code that runs when a project or a file opens

For editors, IDE plugins, language servers, linters, build tools: programs that open projects that other people
wrote.

- Which programs does the tool run on open: an interpreter of the project (`.venv/bin/python`), a tool that a project
  file names (`.cargo/config.toml` `rustc` and `rustc-wrapper`, `rust-toolchain.toml`, a Gradle wrapper, `.npmrc`,
  git `core.fsmonitor`, `.envrc`)? Do they run before the user trusts the project (the trust dialog of the IDE)?
- Does a value of the project (a path, an argument) reach the command line of a tool?
- Does the tool fetch from the network on open (a git dependency, a registry)? This is the normal job of a trusted
  build, not of an untrusted one.

## 11. Renderers and previews

HTML, Markdown, SVG, images, diagrams that a program shows.

- Remote loads: images, CSS `background-image`, `<table background>`, `<input type=image>`, frames, fonts. Some
  renderers (Swing `JEditorPane`) load them at once, on the UI thread, with no time limit: a tracking request and a
  frozen UI.
- Tags that make objects: `<object classid=…>`, `<applet>`, `<embed>` (Swing makes any Java component that a class
  name gives). Tags that break the layout (`<frameset>` with no rows).
- Keep raw HTML to an allowlist of tags, attributes and schemes (as GitHub does); escape the rest.
- Links: which schemes reach the operating system (`smb:`, `vscode:`, custom handlers)? Keep `http`, `https`,
  `mailto`; open `file:` in the program itself.
- Generated images: a size limit before the allocation; no file in a shared folder.

## 12. Logs

- What goes into the log of the program, which users attach to bug reports: the output of child tools (addresses
  with credentials), file contents, environment variables, tokens in URLs.
- Events at a high rate (each key, each request) at the `info` level: the log rotates and loses the lines that a bug
  report needs. Use `debug`.
- The messages of the exceptions that the program throws (the platform logs them).

## 13. Input handling in a UI

- A global key or event handler (a dispatcher that runs before the keymap): does it check that the focus is on the
  exact component, not anywhere inside a panel that also holds a search field or another text field?
- Does it send a fixed sequence only, never data from a project or a setting?

## 14. Secrets in the history

- Search every commit of every branch and tag (`git log --all --patch`), with a regex for the known token formats
  (AWS, GitHub, Slack, OpenAI, Anthropic, Google, private keys, JWT, `scheme://user:password@`,
  `password|secret|token|api_key = …`). Print the kind, the file, the commit, the first characters and the length,
  never the value. Then gitleaks: `gitleaks git --log-opts=--all --redact=100`.
- Classify each match: code (`token: Token`), templates, fake test values, real secrets.
- The fixtures that look like secrets (`.env` of a test project): check that they hold no secret, and that the
  project says that they are fixtures.
- `.gitignore`: rules for `.env`, `.env.*`, `*.key`, `*.p12`, `*.pem`, `.npmrc`, `local.properties`, so that a
  `git add --all` of an agent does not commit a secret.
- Absolute paths of the author's machine in old files: the user name of the machine, not a secret.

## Tools by language

Download a tool only after the yes of the user. Pin it in the tool file of the project (for
example `mise.toml`).

- Rust: `cargo audit`; `cargo clippy` with `indexing_slicing`, `arithmetic_side_effects`,
  `unwrap_used`, `panic`.
- Python: `pip-audit`, `bandit`.
- JavaScript and TypeScript: `npm audit`.
- Go: `govulncheck`, `gosec`.
- Dart and Flutter, or more than one ecosystem: `osv-scanner` on the lock files.
- GitHub Actions: `actionlint`, `zizmor`, the repository settings through `gh api`.
- Shell: `shellcheck`.
- Secrets in the history: `gitleaks` (`--redact`), and a regex with masked output.
- Lock files of any ecosystem: `osv-scanner scan source --recursive` (see references/ci-hardening.md for Gradle).
- A tool that is not in the project: run it once, `mise exec <tool>@<version> -- <tool> …`. Do not change the global
  config of the user.
- In zsh, `$var` is not split into words (`set -- $var` gives one word): use `${=var}`, or run the loop in bash.
