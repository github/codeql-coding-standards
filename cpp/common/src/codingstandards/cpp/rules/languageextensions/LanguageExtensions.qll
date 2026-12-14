/** Provides shared detection of C compiler extensions. */

import cpp
import codingstandards.cpp.AlertReporting
import codingstandards.cpp.Customizations
import codingstandards.cpp.Exclusions
import codingstandards.cpp.Extensions

/** A compiler extension in C code. */
abstract class CCompilerExtension extends CompilerExtension {
  /** Gets a message describing this extension. */
  abstract string getMessage();
}

/** Provides configuration for detecting C compiler extensions. */
signature module LanguageExtensionsConfigSig {
  /** Gets the query whose exclusions are applied. */
  Query getQuery();

  /** Holds if exclusions are checked on the extension before macro unwrapping. */
  predicate useOriginalElement();
}

/** Provides compiler-extension problems using `Config`. */
module LanguageExtensions<LanguageExtensionsConfigSig Config> {
  /** Holds if `element` is reported for a compiler extension described by `message`. */
  query predicate problems(Element element, string message) {
    exists(CCompilerExtension extension |
      element = MacroUnwrapper<CCompilerExtension>::unwrapElement(extension) and
      (
        if Config::useOriginalElement()
        then not isExcluded(extension, Config::getQuery())
        else not isExcluded(element, Config::getQuery())
      ) and
      message = extension.getMessage()
    )
  }
}
