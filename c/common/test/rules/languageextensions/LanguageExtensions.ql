import codingstandards.c.Extensions
import codingstandards.cpp.rules.languageextensions.LanguageExtensions

module TestFileConfig implements LanguageExtensionsConfigSig {
  Query getQuery() { result instanceof TestQuery }

  predicate useOriginalElement() { 1 = 0 }
}

import LanguageExtensions<TestFileConfig>
