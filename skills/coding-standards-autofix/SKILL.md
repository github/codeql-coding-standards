---
name: coding-standards-autofix
description: >-
  Remediate or triage code scanning alerts produced by CodeQL Coding Standards
  (MISRA C, MISRA C++, AUTOSAR C++, CERT C, CERT C++) in a C or C++ project.
  Use when fixing such an alert, deciding whether an alert is a false positive,
  or recording a deviation in a coding-standards.yml file. Do not use when
  developing the CodeQL Coding Standards queries themselves.
license: MIT
---

# CodeQL Coding Standards autofix

This skill guides the remediation of alerts reported by the
[CodeQL Coding Standards](https://github.com/github/codeql-coding-standards)
query packs. Each alert must end in exactly one of these outcomes:

- **Code fix**: the smallest change that makes the flagged code compliant.
- **Deviation**: the alert is a false positive, or the code is intentionally
  non-compliant, and a narrowly scoped deviation record is proposed instead
  of a code change.
- **No change**: the evidence is insufficient to decide. Explain what is
  missing. Never suppress an alert you are uncertain about.

Project-specific facts (build commands, coding conventions, error handling
policies, which code is intended to be compliant, existing deviation files)
belong to the project's own `.github/copilot-instructions.md`. Read it first;
it takes precedence over the generic guidance in this skill.

## Step 1: Identify the rule

From the alert, collect:

- the query id (for example `c/misra/goto-statement-used`), which has the form
  `<language>/<standard>/<query-name>`;
- the rule id, from the `external/<standard>/id/<rule-id>` tag or the alert
  title (for example `RULE-15-1`, `A0-1-1`, `EXP30-C`);
- the file, line, and message of the alert.

## Step 2: Learn the rule from the reference implementation

The [`github/codeql-coding-standards`](https://github.com/github/codeql-coding-standards)
repository is the source of truth for what a query detects. Read it at the
release tag that matches the query pack version used by the project (for
example `v2.50.0`), if the version can be determined from the project's CodeQL
workflow or configuration. Otherwise use the default branch.

Layout, per language (`c`, `cpp`) and standard (`misra`, `autosar`, `cert`):

```text
<language>/<standard>/src/rules/<rule-id>/<QueryName>.ql   # query and metadata
<language>/<standard>/src/rules/<rule-id>/<QueryName>.md   # help, if published
<language>/<standard>/test/rules/<rule-id>/                # test cases
```

The rule directory name is the rule id, for example `RULE-15-1` or `DIR-4-10`
(MISRA), `A0-1-1` or `M0-1-1` (AUTOSAR), and `EXP30-C` or `CON50-CPP` (CERT).

1. Read the `.ql` file. The `@name` and `@description` metadata summarize the
   rule. Many queries reuse a shared implementation imported from
   `<language>/common/src/codingstandards/<language>/rules/<shared-query>/`.
2. Read the help `.md` file when it exists. Help for some standards is not
   published in this repository; rely on the query and its tests instead.
3. Read the test files. A `.testref` file contains the path of the shared test
   directory under `<language>/common/test/rules/`. In the test sources,
   lines marked `// COMPLIANT` are not reported and lines marked
   `// NON_COMPLIANT` are reported. The matching `.expected` file lists the
   exact results. Use these as the ground truth for what compliant code
   looks like and for which constructs are out of scope for the query.

The list of supported rules is published as `supported_rules_list_<version>.csv`
in each [release](https://github.com/github/codeql-coding-standards/releases).

## Step 3: Check for existing deviations

Before changing code, search the project for deviations that cover the alert.
Deviations may be expressed with:

- `coding-standards.yml` files (deviation records, deviation permits, and
  guideline re-categorizations), in the alert's directory or any ancestor;
- code identifier attributes, for example `[[codeql::misra_deviation("id")]]`;
- code identifier comments, for example `// codeql::misra_deviation(id)`;
- project-specific documents such as `DEVIATIONS.md` or a compliance matrix.

If a deviation clearly covers the rule and location, the alert should not have
been reported. Check that the deviation is well formed (see
[references/deviations.md](references/deviations.md)) and that the project's
CodeQL workflow processes `coding-standards.yml` files. Report the finding;
do not change code to silence an alert that is already deviated.

If a deviation for the same rule exists elsewhere in the project, use it as
evidence of project policy. Reuse its `code-identifier` or `permit-id` when it
fits, instead of inventing a new one.

Never delete, weaken, or widen an existing deviation, permit, or
re-categorization as part of a fix.

## Step 4: Decide between a code fix and a deviation

Propose a **code fix** when the code violates the rule as the tests define it
and the project intends this code to comply with the standard.

Propose a **deviation** only when one of the following is supported by
evidence:

- **False positive**: the query reports code that its own `COMPLIANT` test
  cases, help, or rule text treat as compliant, or the query misinterprets the
  code (for example a macro expansion or a template instantiation).
- **Intentional non-compliance**: the project documents that this code does
  not follow the rule (for example third-party code, generated code, or a
  documented design decision such as dynamic memory allocation in a module
  that is out of scope for the standard).

The presence of a design issue that would need an architectural change to
comply is a signal to stop and ask, or to propose a deviation that a human
must approve. It is not a reason to redesign the code.

If neither outcome is supported by evidence, make no change and explain what
evidence is missing.

## Step 5a: Apply a code fix

- **Minimal diff.** Change the smallest amount of code that removes the alert.
  Do not refactor, rename, reformat unrelated lines, or change public APIs
  unless the rule requires it.
- **Related alerts.** If other alerts from the same standard are reported on
  the same lines, fix them together.
- **No drive-by changes.** Do not add features, change build flags, update
  dependencies, or improve code that the alert does not point at.
- **Comply with the whole standard.** The new code must satisfy every rule of
  the standard in use, not only the rule being fixed. For example, do not fix
  an essential type rule by adding a cast that violates another rule. Compare
  the result with the `COMPLIANT` cases in the tests.
- **Preserve intended behavior.** Keep the behavior the code was written for.
  If the alert points at undefined or unsafe behavior (for example an
  overflow), fix the underlying defect and follow the project's existing
  error handling conventions.
- **Follow project style.** Respect `.clang-format` or equivalent settings.

## Step 5b: Propose a deviation

Do not modify the flagged code to work around the alert. A deviation is a
change like any other: if you are expected to deliver a pull request, deliver
the deviation as a pull request. Do not stop without a change, and do not
dismiss the alert instead.

Add the narrowest deviation that covers the alert, in this order of
preference:

1. A `code-identifier` deviation record, applied at the exact location with an
   attribute or a comment marker.
2. A deviation record scoped with `paths` to the affected file or directory.
3. An unscoped deviation record, only if the rule is inapplicable to the whole
   directory tree that the `coding-standards.yml` file covers.

Every new deviation record must have:

- `rule-id`, exactly as the rule directory name (for example `RULE-17-7`);
- `query-id`, set to the query `@id`, when the rule has more than one query
  and only one of them is deviated;
- `justification`, stating the evidence: what the query reports, why the
  code is compliant or intentionally non-compliant, and which test case,
  help text, or project document supports it.

Add the record to the nearest existing `coding-standards.yml` that covers the
alert location. Create a new one only if none exists, in the most specific
directory that covers the affected code. Leave `raised-by` and `approved-by`
to humans, unless the project's existing records show a convention for them.

The exact syntax, all supported fields, and examples are in
[references/deviations.md](references/deviations.md).

## Step 6: Keep the change clean

Only change checked-in source files and deviation files. Do not add or modify:

- build output, generated files, or editor and IDE state;
- `.gitignore`;
- CodeQL workflow or configuration files, for example under
  `.github/workflows/`. Use deviations, not workflow edits, to change what is
  reported.

## Step 7: Explain the change

In the pull request description or the response:

- state the rule, query id, and outcome (code fix, deviation, or no change);
- for a code fix, explain why the old code violated the rule and why the new
  code is compliant. If the change is meant to preserve behavior, show that it
  does. If it fixes a defect, describe the scenario that was unsafe;
- for a deviation, summarize the evidence, cite the test cases or documents
  used, and link to the
  [deviation documentation](https://github.com/github/codeql-coding-standards/blob/main/docs/user_manual.md#applying-deviations)
  so a reviewer can approve or reject it;
- cite any existing deviation that was found, with its file path and its
  `rule-id`, `query-id`, `permit-id`, `code-identifier`, or `paths`.
