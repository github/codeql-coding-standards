# Deviation reference

This reference summarizes the deviation mechanism of CodeQL Coding Standards.
The authoritative description is the
[Applying deviations](https://github.com/github/codeql-coding-standards/blob/main/docs/user_manual.md#applying-deviations)
section of the user manual.

## Contents

- [How deviations take effect](#how-deviations-take-effect)
- [Deviation records](#deviation-records)
- [Scoping a deviation record](#scoping-a-deviation-record)
- [Code identifier attributes](#code-identifier-attributes)
- [Code identifier comments](#code-identifier-comments)
- [Deviation permits](#deviation-permits)
- [Validating deviations](#validating-deviations)

## How deviations take effect

Deviations are declared in `coding-standards.yml` files. A file applies to
source files in its own directory and all subdirectories.

The files are only read if the CodeQL database is created with the
configuration processing step. In GitHub Actions this is the
`github/codeql-coding-standards/apply-configuration` action, run before the
build. On the command line it is the
`scripts/configuration/process_coding_standards_config.py` script passed as an
extra `--command` to `codeql database create`. If the project's workflow does
not include this step, a new deviation has no effect. Report this in the
explanation; do not edit the workflow.

By default a deviated alert is not reported at all. If
`report-deviated-alerts: true` is set, deviated alerts are reported with a
suppression instead.

## Deviation records

Deviation records are entries of the top-level `deviations` list. Supported
keys:

| Key               | Required | Meaning                                                                                       |
| ----------------- | -------- | --------------------------------------------------------------------------------------------- |
| `rule-id`         | Yes      | Rule identifier, as the rule directory name, for example `RULE-17-7`, `A0-4-2`, `EXP30-C`.  |
| `query-id`        | No       | The query `@id`, for example `c/misra/goto-statement-used`. Requires `rule-id`.             |
| `justification`   | Yes      | Why the deviation is acceptable.                                                              |
| `scope`           | No       | When the deviation can be applied.                                                            |
| `background`      | No       | Relevant background information.                                                              |
| `requirements`    | No       | Requirements that must be satisfied to use the deviation.                                     |
| `paths`           | No       | Files or directories, relative to the `coding-standards.yml` file, that the record covers.    |
| `code-identifier` | No       | Identifier that marks the source locations the record covers.                                 |
| `permit-id`       | No       | Identifier of a deviation permit to inherit properties from.                                  |
| `raised-by`       | No       | Mapping with `name` and `date`. Requires `approved-by`.                                       |
| `approved-by`     | No       | Mapping with `name` and `date`. Requires `raised-by`.                                         |

`rule-id` and `query-id` must match an existing query exactly, otherwise the
record is reported as invalid and ignored.

## Scoping a deviation record

```yaml
deviations:
  # Applies at locations marked with the code identifier only.
  - rule-id: "RULE-10-4"
    query-id: "c/misra/operands-with-mismatched-essential-type-category"
    justification: >-
      The operands are compared after an explicit range check, see the
      COMPLIANT test case for this pattern.
    code-identifier: "rule-10-4-checked-compare"
  # Applies to a single file and a directory, relative to this file.
  - rule-id: "RULE-21-6"
    justification: "Command line tools that are out of scope for MISRA C compliance."
    paths:
      - "tools/cli_main.c"
      - "examples"
  # Applies to every file in this directory and its subdirectories.
  - rule-id: "A18-1-1"
    query-id: "cpp/autosar/c-style-arrays-used"
    justification: "C-style arrays are required by the X third-party library API."
```

Prefer, in order: a `code-identifier` record applied at the exact location, a
`paths` record limited to the affected file, and an unscoped record.

## Code identifier attributes

Apply a code identifier with an attribute on a function, statement, or
variable. The attribute is inherited by the code nested inside the element.

```cpp
[[codeql::autosar_deviation("a0-4-2-deviation")]]
long double read_sensor();

void f() {
  [[codeql::misra_deviation("id-1", "id-2")]] int x = g();
}
```

The standard name is one of `misra`, `autosar`, or `cert`. Attributes are an
extension before C23 and unknown attributes may cause warnings in C++14. Use
attributes only if the project already uses them or its compiler configuration
supports them; otherwise use comments.

## Code identifier comments

```cpp
long double x2; // a0-4-2-deviation
long double x4; // codeql::autosar_deviation(a0-4-2-deviation)

// codeql::autosar_deviation_next_line(a0-4-2-deviation)
long double x6;

// codeql::autosar_deviation_begin(a0-4-2-deviation)
long double x7;
long double x8;
// codeql::autosar_deviation_end(a0-4-2-deviation)
```

- A plain identifier or `codeql::<standard>_deviation(...)` applies to the
  same line.
- `..._deviation_next_line(...)` applies to the next line.
- `..._deviation_begin(...)` and `..._deviation_end(...)` apply to the lines
  between them, must be in the same file, and pair with the nearest unmatched
  marker for the same identifier.
- Comment markers cannot be used inside a macro body. Mark the macro
  expansion, or use an attribute.

Choose between same-line, next-line, and begin/end markers based on the
project's formatting configuration and existing deviation comments.

## Deviation permits

A permit holds properties shared by many records. Records reference it with
`permit-id` and can override any inherited property.

```yaml
deviation-permits:
  - permit-id: "DP-third-party-arrays"
    rule-id: "A18-1-1"
    query-id: "cpp/autosar/c-style-arrays-used"
    justification: "C-style arrays are required by the X third-party library API."

deviations:
  - permit-id: "DP-third-party-arrays"
    paths:
      - "src/adapters"
```

Reuse an existing permit when it matches. Create a new permit only when the
same justification is needed in several records.

## Validating deviations

The query packs include queries that report problems with deviation
configuration. They are in `cpp/common/src/codingstandards/cpp/deviations/`:

- `InvalidDeviationRecords.ql`
- `InvalidDeviationPermits.ql`
- `InvalidDeviationCodeIdentifier.ql`
- `ListDeviationRecords.ql`

When possible, also check that the YAML parses and that each `rule-id` and
`query-id` exists in the reference repository.
