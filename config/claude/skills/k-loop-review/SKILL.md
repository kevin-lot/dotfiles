---
name: k-loop-review
description: Runs /code-review in a loop, with the same arguments. Each round fixes all the findings in one commit, until a review finds nothing more. Then it runs the checks of the project until they pass, and pushes one time. Use only when the user asks for a loop review, a review in a loop, or /k-loop-review.
argument-hint: "[low|medium|high|xhigh|max] [PR number | branch | path]"
---

# Loop review

Arguments: `$ARGUMENTS`

Goal: a branch where `/code-review` finds nothing more to fix, and where the checks pass.
Speak to the user in the language of the user.

## Before the first round

- **Arguments:** they are those of `/code-review`. Keep them for all the rounds. `ultra` is not
  possible here: only the user can start it. Tell the user, and stop.
- **Pull request or branch:** work in the folder that has its branch, with the last commits of
  GitHub. If no folder has it, ask the user where to work. Do not change the branch of a folder.
- **Default branch:** never commit on it. If the work is there, ask the user.
- **Changes not committed:** if they are the work to review, commit them first, in their own commit.
  If they can come from another session, ask the user.

## 1. Review: 20 rounds at most

Each round:

1. Start `/code-review` with the Skill tool and the arguments of the user. It must read the local
   code, with the fixes of the rounds before. A pull request number makes it read the diff of
   GitHub, which does not have these fixes. So give it the local range
   `origin/<base of the pull request>...HEAD` in place of the number.
2. Fix all the findings, the small ones too, with their tests.
3. Make one commit for the round. Do not push: each push starts the CI.

The loop ends when a review gives nothing to fix.

### A false finding

A review can report a problem that does not exist. Do not change correct code for it:

- Look for a proof: read the callers and the code around, or write a test that shows the problem.
- Set a finding aside only with a proof that it is false, for example the line that prevents the
  problem. With no proof, fix it.
- A finding set aside does not count in the next rounds, unless the code of its proof changed.

## 2. Checks: 5 tries at most

Run the checks of the project (its `CLAUDE.md` gives the command). If they fail, fix the cause, make
a commit, and run them again. Do not remove a test or turn off a rule to make them pass.

After 5 tries that fail, stop. Do not push. Tell the user what blocks.

## 3. Push: one time

The start of this skill is the yes of the user for this push, and only for it. Push the branch
when the checks pass. Never push to the default branch, never force a push, never merge. Do not
open a pull request: offer it, if there is none.

After 20 rounds with findings left, do the checks and the push too, and list these findings.

## Questions

When you have a question, stop and ask it. Do not guess. Examples: a fix changes a behaviour or a
decision of the user, two fixes are possible and their effects are different, a finding comes back
after its fix. Keep the commits on the computer, with no push. Continue from there after the answer.

## At the end

Tell the user, in a short summary:

- the number of rounds, and why the loop stopped;
- the findings that are fixed, with the commit of each round;
- the findings set aside, each with its proof;
- the result of the checks, and what their fixes changed: no review read these changes;
- if the push is done.
