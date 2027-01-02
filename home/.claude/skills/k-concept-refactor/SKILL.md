---
name: k-concept-refactor
description: Refactor of a project by concept, not by similar lines, in two phases. First an analysis of the full project with no change of the code (the gestures and the objects of the app, where each one is coded, its data and its behaviour), written as an ordered list in design/roadmap.md, that the user approves. Then one concept at a time, with its design, its tests on the old code and one pull request. Use when the user asks for a refactor by concept, an analysis of the concepts of a project, a search for missing types or widgets, or /k-concept-refactor.
---

# Refactor by concept

Goal: one type for each concept of the project, with its data and its behaviour, and no copy of it.
Speak to the user in the language of the user. Write the files in simple English (ASD-STE100).

Start from the intention, not from the code: what does the user of the app do, and which objects
does the user handle? Code that looks the same can be two concepts. Code that looks different can
be one concept.

Example: an app shows a commit id in one panel and a git command in another. The two have a
different code for the tooltip and for the copy. A search for similar lines groups only the text and
its icon. The concept is "a text to copy": the text, its tooltip, the click and the copy. One
widget has all of it, and the two copies go away.

## Rules

- A concept gets a type only when it has data **and** a behaviour. Two lines that are the same in
  10 places stay as they are: a function for them makes the code harder to read.
- Look for what exists before you write a type: a type of the project, then the standard library,
  the framework, or a library. Tell the user about a new dependency, and wait for the yes.
- The good result is one new file that is easy to read, and deletions in the other files. Many small
  changes in many files are a sign that the concept is wrong.
- Do not change the behaviour of the app. When you find a bug, tell the user: its fix is apart.
- Follow the CLAUDE.md of the project: conventions, tests, checks, design docs.

## Phase 1: the analysis

Do not change the code in this phase.

1. Read the CLAUDE.md, the roadmap and the design docs of the project. `design/architecture/` can
   explain why two things are apart.
2. List the gestures and the objects of the app, in the full project and its tests. Examples:
   copy, confirm, drag, wait for data, report a result, fill a form, simulate a click in a test.
3. For each one, find all the places that code it. Note the files, the data and the behaviour. Read
   the code: a search for a name does not find a copy with another name.
4. Keep the candidates that follow the rules above. Check each one in the code before you write it
   down, and count its copies.
5. Put them in order. First the ones that make the next ones safer (for example the tools of the
   tests, so that the tests do not depend on the structure of the code), then the ones that remove
   the most code.
6. Write the list in `design/roadmap.md`, or in the place that the project uses for its next steps.
   For each concept: its name, what it has, the copies of today with their files, and the type.
   Add what must stay apart, and why.
7. Give the user the list in a short table. Stop, and wait for the yes or the changes of the user.

## Phase 2: one concept at a time

Do these steps for each concept, in the order of the list.

1. **Design:** read again the code of the concept. Tell the user what it is for in simple words
   first, then the type, its data, its behaviour, what goes away, and what does not change. Use a
   drawing when it helps. Stop, and wait for the yes.
2. **Tests first:** find the behaviour that has no test. Write these tests on the old code, and run
   them: they must pass before the refactor. They check what the user sees, not the structure.
3. **Refactor:** write the type, move all the places to it, and delete the copies. Search for a
   place that is left, in the comments and the docs too.
4. **Proof:** the same tests pass on the new code, and the checks of the project pass. If a test had
   to change, say which one and why.
5. **Docs:** rewrite the file of the subject in `design/architecture/` as the code is now, if the
   project has this folder. Then remove the item from the list.
6. **Pull request:** one for each concept, in the way of the project. Commit, push and merge only
   with the yes of the user.

If the design shows that the concept is false (no common behaviour, or a type with many options for
its cases), say so. Remove it from the list, with the reason, and go to the next one.

## At the end of each concept

Tell the user, in a short summary: the new type, the lines added and removed, the result of the
checks, what is not verified, and the next concept of the list.
