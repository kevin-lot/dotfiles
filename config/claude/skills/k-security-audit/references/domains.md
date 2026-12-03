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
- Test and debug hooks: are they out of the release build? Check the binary with `strings`.

## 5. Files and permissions

- Modes of the directories and files that the program makes: cache, state, config, logs. Are
  directories that exist already closed too?
- Temporary files: a name that others can guess, a symbolic link followed, the mode set after
  the write.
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

## 9. Robustness

- Panics or exceptions that data from outside can cause. Scan with the linters of the
  language: indexing, slicing, arithmetic overflow, `unwrap`.
- What happens after a panic in a worker: a caller that hangs, a lost thread?
- Memory without a limit. Recursion without a limit.
- Slow peers that keep all the workers busy.
- Isolation of errors: can one bad item stop the work on the other items (a refresh queue, a
  loop)? Which types of errors does the handler really catch (in Dart, an `Error` is not an
  `Exception`)?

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
