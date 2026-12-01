# Agentic Autofix for CodeQL Coding Standards

This document describes how to use the `coding-standards-autofix` agent skill
with GitHub Copilot, for example with
[Agentic Autofix in Code Scanning](https://docs.github.com/en/code-security/concepts/code-scanning/copilot-autofix-for-code-scanning),
to remediate alerts produced by CodeQL Coding Standards.

## What the skill does

The skill is in [`skills/coding-standards-autofix`](../skills/coding-standards-autofix/SKILL.md).
It follows the [Agent Skills specification](https://agentskills.io/specification)
and guides an agent to:

- learn each rule from the query, its help, and its `COMPLIANT` and
  `NON_COMPLIANT` test cases in this repository;
- check the project for existing deviations before changing code;
- apply a minimal code fix that complies with the whole standard; or
- propose a narrowly scoped deviation record when an alert is a false
  positive or the code is intentionally non-compliant, as described in
  [Applying deviations](user_manual.md#applying-deviations);
- make no change when the evidence is insufficient, and explain why.

## Installing the skill in a project

Copilot cloud agent only loads skills that are present in the repository it
works on. Install a copy of the skill in the project repository with the
[GitHub CLI](https://cli.github.com/manual/gh_skill_install):

```bash
gh skill install github/codeql-coding-standards coding-standards-autofix \
  --dir .github/skills \
  --pin <version>
```

Replace `<version>` with the CodeQL Coding Standards release tag (for example
`v2.63.0`) that matches the query packs used to analyze the project, so the
guidance matches the queries that report the alerts. The tag must be a release
that includes the skill. Without `--pin`, the latest release is used.

`gh skill install` adds source tracking metadata to the `SKILL.md`
frontmatter. Commit the `.github/skills/coding-standards-autofix` directory.

After upgrading the query packs, update the skill by running the same command
with the new version and `--force`, then commit the result. Pinned skills are
skipped by `gh skill update`.

## Project-specific instructions

Keep the skill unmodified, so it can be updated. Put project-specific
guidance in the project's `.github/copilot-instructions.md` instead, for
example:

- which standard and version the project follows, and which code is intended
  to comply (for example only `src/`, not `examples/` or `third_party/`);
- the location and conventions of the project's deviation files, permits, and
  code identifiers;
- the project's error handling conventions and how to build and test it;
- who must approve new deviations.

To make sure the skill is used for code scanning alerts, also add a short
pointer to it, for example:

```markdown
When remediating or triaging CodeQL Coding Standards alerts, follow the
`coding-standards-autofix` skill in `.github/skills/coding-standards-autofix/`.
```

## Prerequisites for deviations

Deviation records in `coding-standards.yml` files only take effect if the
CodeQL database is created with the configuration processing step, for
example by running the `github/codeql-coding-standards/apply-configuration`
action before the build in the CodeQL workflow. See
[Deviation records](user_manual.md#deviation-records).
