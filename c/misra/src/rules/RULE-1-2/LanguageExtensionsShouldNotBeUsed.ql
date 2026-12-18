/**
 * @id c/misra/language-extensions-should-not-be-used
 * @name RULE-1-2: Language extensions should not be used
 * @description Language extensions are not portable to other compilers and should not be used.
 * @kind problem
 * @precision high
 * @problem.severity error
 * @tags external/misra/id/rule-1-2
 *       maintainability
 *       readability
 *       external/misra/c/2012/third-edition-first-revision
 *       external/misra/legacy
 *       external/misra/obligation/advisory
 */

import cpp
import codingstandards.c.misra
import codingstandards.c.Extensions
import codingstandards.cpp.rules.languageextensions.LanguageExtensions

module LanguageExtensionsShouldNotBeUsedConfig implements LanguageExtensionsConfigSig {
  Query getQuery() { result = Language3Package::languageExtensionsShouldNotBeUsedQuery() }

  predicate useOriginalElement() { 1 = 1 }
}

import LanguageExtensions<LanguageExtensionsShouldNotBeUsedConfig>
