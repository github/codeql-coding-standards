/**
 * @id c/misra/external-declaration-outside-header
 * @name RULE-8-19: There should be no external declarations in a source file
 * @description Declaring external interfaces outside the file scope of a header bypasses the shared
 *              interface and can lead to inconsistent declarations.
 * @kind problem
 * @precision high
 * @problem.severity recommendation
 * @tags external/misra/id/rule-8-19
 *       maintainability
 *       external/misra/c/2025
 *       external/misra/obligation/advisory
 */

import cpp
import codingstandards.c.misra

from DeclarationEntry de, string scope
where
  not isExcluded(de, Declarations11Package::externalDeclarationOutsideHeaderQuery()) and
  not de.getDeclaration().isStatic() and
  not de.isDefinition() and
  (
    de.getDeclaration() instanceof Function and
    not de.(FunctionDeclarationEntry).isImplicit()
    or
    de.getDeclaration() instanceof GlobalVariable and de.hasSpecifier("extern")
  ) and
  (
    if exists(DeclStmt ds | ds.getADeclarationEntry() = de)
    then scope = "at block scope"
    else (
      not exists(Include i | i.getIncludedFile() = de.getFile()) and
      scope = "outside a header file"
    )
  )
select de, "The external declaration of '" + de.getName() + "' appears " + scope + "."
