/** Provides the reserved-macro detector shared by MISRA C guideline identities. */

import cpp
import codingstandards.cpp.Customizations
import codingstandards.cpp.Exclusions
import codingstandards.cpp.Naming

/** Gets a reserved name defined or undefined by `directive`. */
private string getReservedMacroName(PreprocessorDirective directive) {
  (
    directive.(Macro).hasName(result)
    or
    directive.(PreprocessorUndef).getName() = result
  ) and
  (
    Naming::Cpp14::hasStandardLibraryMacroName(result)
    or
    Naming::Cpp14::hasStandardLibraryObjectName(result)
    or
    result.regexpMatch("_.*")
    or
    result = "defined"
  )
}

/** Provides configuration for detecting reserved macro names. */
signature module ReservedMacroNameSharedConfigSig {
  /** Gets the query whose exclusions are applied. */
  Query getQuery();
}

/** Provides reserved-macro problems using `Config`. */
module ReservedMacroNameShared<ReservedMacroNameSharedConfigSig Config> {
  /** Holds if `directive` defines or undefines a reserved name described by `message`. */
  query predicate problems(PreprocessorDirective directive, string message) {
    not isExcluded(directive, Config::getQuery()) and
    exists(string name | name = getReservedMacroName(directive) |
      message = "Reserved identifier '" + name + "' has been undefined or redefined."
    )
  }
}
