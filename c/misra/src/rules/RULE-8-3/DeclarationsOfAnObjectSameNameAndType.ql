/**
 * @id c/misra/declarations-of-an-object-same-name-and-type
 * @name RULE-8-3: All declarations of an object shall use the same names and type qualifiers
 * @description Using different types across the same declarations disallows strong type checking
 *              and can lead to undefined behaviour.
 * @kind problem
 * @precision very-high
 * @problem.severity error
 * @tags external/misra/id/rule-8-3
 *       correctness
 *       external/misra/c/2012/third-edition-first-revision
 *       external/misra/obligation/required
 */

import cpp
import codingstandards.c.misra
import codingstandards.cpp.types.Compatible

/** Holds if `v` has qualified name `name` and link target `target`, as a field or global. */
pragma[noinline]
private predicate objectKey(Variable v, string name, LinkTarget target, boolean isField) {
  name = v.getQualifiedName() and
  (
    isField = false and target = v.(GlobalVariable).getALinkTarget()
    or
    isField = true and target = v.(Field).getDeclaringType().(Class).getALinkTarget()
  )
}

/** Holds if `decl1` and `decl2` are distinct declarations of the same object. */
predicate relevantPair(VariableDeclarationEntry decl1, VariableDeclarationEntry decl2) {
  not decl1 = decl2 and
  not decl1.getVariable().getDeclaringType().isAnonymous() and
  // Matching by variable identity would miss declarations that use type aliases.
  exists(string name, LinkTarget target, boolean isField |
    objectKey(decl1.getVariable(), name, target, isField) and
    objectKey(decl2.getVariable(), name, target, isField)
  )
}

predicate relevantTypes(Type a, Type b) {
  exists(VariableDeclarationEntry varA, VariableDeclarationEntry varB |
    a = varA.getType() and
    b = varB.getType() and
    relevantPair(varA, varB)
  )
}

from VariableDeclarationEntry decl1, VariableDeclarationEntry decl2
where
  not isExcluded(decl1, Declarations4Package::declarationsOfAnObjectSameNameAndTypeQuery()) and
  not isExcluded(decl2, Declarations4Package::declarationsOfAnObjectSameNameAndTypeQuery()) and
  relevantPair(decl1, decl2) and
  not TypeEquivalence<TypeNamesMatchConfig, relevantTypes/2>::equalTypes(decl1.getType(),
    decl2.getType())
select decl1,
  "The object $@ of type " + decl1.getType().toString() +
    " does not use the same type names as re-declaration $@ of type " + decl2.getType().toString(),
  decl1, decl1.getName(), decl2, decl2.getName()
