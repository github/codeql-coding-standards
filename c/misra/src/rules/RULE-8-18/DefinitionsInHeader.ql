/**
 * @id c/misra/definitions-in-header
 * @name RULE-8-18: There shall be no tentative definitions in a header file
 * @description Tentative definitions in headers can introduce unintended definitions in multiple
 *              translation units.
 * @kind problem
 * @precision high
 * @problem.severity warning
 * @tags external/misra/id/rule-8-18
 *       correctness
 *       maintainability
 *       external/misra/c/2025
 *       external/misra/obligation/required
 */

import cpp
import codingstandards.c.misra

/**
 * A file-scope variable declaration entry that represents a tentative definition.
 */
class TentativeDefinition extends VariableDeclarationEntry {
  TentativeDefinition() {
    this.getVariable() instanceof GlobalVariable and
    not this.hasSpecifier("extern") and
    (
      // non-definition entry when the variable is initialized elsewhere
      // in the same translation unit.
      not this.isDefinition()
      or
      // definition entry even without an explicit initializer.
      not exists(this.getVariable().getInitializer())
    )
  }
}

from TentativeDefinition definition
where
  not isExcluded(definition, Declarations5Package::definitionsInHeaderQuery()) and
  exists(Include include | include.getIncludedFile() = definition.getFile())
select definition,
  "Tentative definition of '" + definition.getName() + "' appears in a header file."
