# The two files of an audit

Both are in the reports folder of the project, outside the project (SKILL.md, "The two files"). Write them
in simple English (ASD-STE100). Give the file and the line of each place, and the commands that a next agent can run again.

## SECURITY-PLAN.md

A plan that another agent can follow without this conversation.

```markdown
# Security audit plan

Date, scope (full or follow-up, and why), commit of the project, commit of the skill
(`git -C ~/.dotfiles log -1 --format=%h -- config/claude/skills/k-security-audit`).

One paragraph: what the program is, how users get it and update it, what an agent does with this plan (follow the
tasks in order, write the findings in SECURITY-REPORT.md, do not fix: the user decides).

## Threat model

The assets. The attackers, numbered (1, 2, 3…), the most probable first, with what each one controls. What an
attacker wants here (run code, read or write files outside a root, send data out, freeze or crash, ship a changed
release).

## Rules

- What stays read-only (outside the project, the user's config).
- What a proof is: a test in the project's test sources, in a class or file named after the security domain
  (`<Prefix>SecurityTest`), that does no harm (marker files in a temporary directory, local server only, fake
  secrets).
- No external service, no commit, no push, no issue.
- Imported or generated code: report a flaw against the script or the pinned commit that makes it.
- The fields of a finding: id (`S1`, `S2`…), severity, file and line, attacker (a number of the threat model),
  steps, effect, proof (test name or facts), proposed fix.
- The severities, defined for this project: what is critical, high, medium, low and info here.

## Leads found while writing this plan

| Lead | Where | Why it matters |
|---|---|---|
| L1 | file (function) | what you suspect, and the task that confirms or rejects it |

## Tasks

### 1. Inventory of the sinks

The search commands (processes, network, file reads and writes, regexes, renderers, logs, secrets), and the table
that the report must give.

### 2. <Domain> (L1, L2)

What to read, what to try (the hostile inputs, the measures), what to write. One task per domain, in the order of
risk.

## Report

The parts of SECURITY-REPORT.md (below), and the rule: one domain at a time, then stop for the user's choice.
```

## SECURITY-REPORT.md

```markdown
# Security report

Date of each audit, its scope, the commit of the project and the commit of the skill. One line: the audit follows
SECURITY-PLAN.md, one domain at a time; each finding has a test that fails while the flaw is there.

## Summary

| Id | Severity | Title | Domain | Proof | Status |
|---|---|---|---|---|---|
| S1 | critical | … | … | `XSecurityTest` | fixed, `<commit>` |

Each test failed before its fix and passes after it. Notes that touch several domains (a build cache problem, a
setting that the user changed).

## Domain: <name>

What was checked, how, and the measures (time, size, number of files or commits). The facts of the platform or
library that the domain depends on, measured in a test when possible.

### S1: <the defect, in one line> (<severity>)

- **Who:** the attacker (or "nobody attacks; the user's own data leaks").
- **How:** the code path, with file and line.
- **Effect:** what happens, measured.
- **Proof:** the test (path and name), or the facts (command and output).
- **Fix (proposed)**, then **Fix (`<commit>`)** once applied: what changed.

### Hardening ideas (info)

Numbered. For each: the fact, the idea, its cost. Then "applied (`<commit>`)" or "left, because …".

### Safe in this domain

Each check and why it is safe.

### Not covered

What was not checked, and why.

## Left

What is not done, what only the user can do (secrets, accounts, refused settings), the leads not confirmed.

## Notes for the skill

What the skill did not say and should say:

- checks that found something and are not in references/domains.md (with the type of project);
- checks that gave nothing here;
- problems with the tools, and their fixes (the command that worked);
- severities that had to change, and why;
- steps of the method that did not work, and what worked.
```
