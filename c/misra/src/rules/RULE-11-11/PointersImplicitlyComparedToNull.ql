/**
 * @id c/misra/pointers-implicitly-compared-to-null
 * @name RULE-11-11: Pointers shall not be implicitly compared to NULL
 * @description Implicit comparison of pointers to NULL can be harder to read and may lead to
 *              unintended behavior.
 * @kind problem
 * @precision very-high
 * @problem.severity error
 * @tags external/misra/id/rule-11-11
 *       correctness
 *       external/misra/c/2025
 *       external/misra/obligation/required
 */

import cpp
import codingstandards.c.misra
import codingstandards.cpp.exprs.FunctionExprs
import codingstandards.cpp.exprs.Guards

final class FinalElement = Element;

predicate isPointerType(Type t) {
  t.getUnspecifiedType() instanceof PointerType or
  t.getUnspecifiedType() instanceof PointerToMemberType or
  t.getUnspecifiedType() instanceof NullPointerType
}

class PointerTypeExpression extends Expr {
  PointerTypeExpression() {
    isPointerType(this.getType()) or
    this instanceof FunctionExpr
  }
}

class RelevantGuardCondition extends GuardCondition {
  RelevantGuardCondition() {
    //operand of logical operator
    exists(BinaryLogicalOperation b | b.getAnOperand() = this)
    or
    exists(UnaryLogicalOperation b | b.getAnOperand() = this)
    or
    //first operand of conditional operator
    exists(ConditionalExpr b | b.getChild(0) = this)
    or
    //controlling expression of loop or if
    exists(Loop loop | loop.getControllingExpr() = this)
    or
    exists(SwitchStmt switch | switch.getControllingExpr() = this)
    or
    exists(IfStmt ifStmt | ifStmt.getControllingExpr() = this)
  }
}

class ImplicitBoolConversion extends PointerTypeExpression {
  ImplicitBoolConversion() {
    // Conversions to bool
    exists(Conversion conv |
      conv.getType().getUnspecifiedType() instanceof BoolType and
      conv.getExpr() = this
    )
  }
}

class ImplicitComparison extends FinalElement, RelevantGuardCondition instanceof PointerTypeExpression
{
  ImplicitComparison() {
    this.valueControlsEdge(_, _, _) and
    not super.getParent() instanceof ComparisonOperation
  }
}

from PointerTypeExpression comparison
where
  not isExcluded(comparison, NullPackage::pointersImplicitlyComparedToNullQuery()) and
  (
    comparison instanceof ImplicitBoolConversion
    or
    comparison instanceof ImplicitComparison
  ) and
  // exclude things like assert macro, trust those
  not comparison.isAffectedByMacro()
select comparison, "Pointer implicitly compared to NULL."
