- Added MISRA C:2025 suites; support remains incomplete. The default MISRA C
  suites continue to target MISRA C:2023.
- `RULE-15-5` - `SinglePointOfExit.ql`:
  - Disapplied by default; recategorization can reactivate the query.
- When queries share a rule ID, recategorization changes only queries whose default
  category permits the transition. The report lists applicable source categories together.
- `RULE-17-6` - `UseOfArrayStatic.ql`:
  - Excluded from 2025 suites; Rule 17.5 array-size contract checks remain enabled.
- `RULE-21-8` - `TerminationFunctionsOfStdlibhUsed.ql`:
  - Report enabled assertions that call non-returning assertion-failure helpers.