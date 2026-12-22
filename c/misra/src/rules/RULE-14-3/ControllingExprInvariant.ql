/**
 * @id c/misra/controlling-expr-invariant
 * @name RULE-14-3: Controlling expressions shall not be invariant
 * @description If a controlling expression has an invariant value then it is possible that there is
 *              a programming error.
 * @kind problem
 * @precision very-high
 * @problem.severity error
 * @tags external/misra/id/rule-14-3
 *       correctness
 *       maintainability
 *       readability
 *       external/misra/c/2012/third-edition-first-revision
 *       external/misra/obligation/required
 */

import cpp
import codingstandards.c.misra
import codingstandards.c.misra.EssentialTypes

/**
 * Predicate to check if a control structure has a logical AND expression with two operands that appear mutually exclusive.
 * This is sufficient to define a case of invariance.
 * This only captures scenarios using constants as operands to the 2 comparisons.
 */
predicate logicalAndWithMutualExclusiveCondition(LogicalAndExpr e) {
  exists(
    RelationalOperation first, RelationalOperation second, Literal firstConstant,
    Literal secondConstant, Variable v
  |
    e.getAnOperand() = first and
    e.getAnOperand() = second and
    first.getAnOperand() = firstConstant and
    second.getAnOperand() = secondConstant and
    //this only applies when they refer to the same variable
    first.getAnOperand() = v.getAnAccess() and
    second.getAnOperand() = v.getAnAccess() and
    (
      //first is strictly less than second constant
      firstConstant.getValue() < secondConstant.getValue() and
      (first instanceof LTExpr or first instanceof LEExpr) and
      (second instanceof GTExpr or second instanceof GEExpr)
      or
      //first and second constant are same but ranges are exclusive
      firstConstant.getValue() = secondConstant.getValue() and
      first instanceof LTExpr and
      second instanceof GTExpr
    )
  )
}

/**
 * Predicate to check if a control structure has a logical AND expression with an operand that is always false.
 * This is sufficient to define a case of invariance.
 */
predicate logicalAndWithObservedFalseCond(LogicalAndExpr e) {
  exists(ComparisonOperation observedFalse |
    e.getAnOperand() = observedFalse and
    conditionAlwaysFalse(observedFalse)
  )
}

from Expr expr, string message
where
  not isExcluded(expr, Statements5Package::controllingExprInvariantQuery()) and
  (
    exists(IfStmt ifStmt |
      (
        ifStmt.getControllingExpr() = expr and
        (
          conditionAlwaysFalse(expr)
          or
          logicalAndWithObservedFalseCond(expr)
          or
          logicalAndWithMutualExclusiveCondition(expr)
          or
          conditionAlwaysTrue(expr)
        )
      )
    ) and
    message = "Controlling expression in if statement has an invariant value."
    or
    exists(Loop loop |
      loop.getControllingExpr() = expr and
      (
        conditionAlwaysFalse(expr) and
        not (
          getEssentialTypeCategory(getEssentialType(expr)) instanceof EssentiallyBooleanType and
          expr.getValue() = "0"
        )
        or
        logicalAndWithObservedFalseCond(expr)
        or
        logicalAndWithMutualExclusiveCondition(expr)
        or
        conditionAlwaysTrue(expr) and
        // Exception allows for infinite loops, but we only permit that for literals like `true`
        not expr instanceof Literal
      )
    ) and
    message = "Controlling expression in loop statement has an invariant value."
    or
    exists(SwitchStmt switch |
      switch.getControllingExpr() = expr and
      (
        conditionAlwaysFalse(expr) or
        logicalAndWithObservedFalseCond(expr) or
        logicalAndWithMutualExclusiveCondition(expr) or
        conditionAlwaysTrue(expr)
      )
    ) and
    message = "Controlling expression in switch statement has an invariant value."
    or
    exists(ConditionalExpr conditional |
      conditional.getCondition() = expr and
      (
        conditionAlwaysFalse(expr) or
        logicalAndWithObservedFalseCond(expr) or
        logicalAndWithMutualExclusiveCondition(expr) or
        conditionAlwaysTrue(expr)
      )
    ) and
    message = "Controlling expression in conditional statement has an invariant value."
  ) and
  // Exclude cases where the controlling expressions is affected by a macro, because they can appear
  // invariant in a particular invocation, but be variant between invocations.
  not (
    expr.isAffectedByMacro() and
    // Permit boolean literal macros
    not expr instanceof BooleanLiteral
  ) and
  // Exclude template variables, because they can be instantiated with different values.
  not expr = any(TemplateVariable tv).getAnInstantiation().getAnAccess()
select expr, message
