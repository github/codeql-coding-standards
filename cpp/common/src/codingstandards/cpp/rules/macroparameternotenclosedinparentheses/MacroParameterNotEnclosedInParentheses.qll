/**
 * Provides a library with a `problems` predicate for the following issue:
 * In the definition of a function-like macro, each instance of a parameter
 * shall be enclosed in parentheses, otherwise the result of preprocessor macro
 * substitution may not be as expected. The MISRA C check also accepts square
 * brackets, braces, and commas as delimiters.
 *
 * Both checks inspect only the macro definition, not macro expansions.
 */

import cpp
import codingstandards.cpp.Customizations
import codingstandards.cpp.Exclusions
import codingstandards.cpp.FunctionLikeMacro

abstract class MacroParameterNotEnclosedInParenthesesSharedQuery extends Query {
  /** Holds if the query accepts the additional delimiters allowed by MISRA C. */
  predicate acceptsAdditionalMisraDelimiters() { none() }
}

MacroParameterNotEnclosedInParenthesesSharedQuery getQuery() { any() }

/**
 * Holds if `body` uses `param` without delimiters, apart from uses with `#` or `##`.
 * `left` and `right` are additional regex character-class fragments for each side.
 */
bindingset[body, param, left, right]
private predicate hasUndelimitedUse(string body, string param, string left, string right) {
  exists(string squishedBody |
    //chop out identifiers that contain a substring matching our parameter identifier (i.e., wrapped in other valid identifier characters)
    squishedBody =
      body.regexpReplaceAll("([\\w]*" + param + "[\\w]+)|([\\w]+" + param + "[\\w]*)", "")
          .replaceAll(" ", "") and
    (
      // Missing left delimiter, as in `1 + x`.
      squishedBody.regexpMatch(".*[^\\(" + left + "]" + param + ".*")
      or
      // Missing right delimiter, as in `x + 1`.
      squishedBody.regexpMatch(".*" + param + "[^\\)" + right + "].*")
      or
      // Check replacement-list boundaries, as in `x)`, `(x`, or `x` alone.
      squishedBody.length() >= param.length() and
      (
        squishedBody.prefix(param.length()) = param or
        squishedBody.suffix(squishedBody.length() - param.length()) = param
      )
    ) and
    not (
      //case where param is right hand side operand to either # or ## operator
      squishedBody.regexpMatch(".*\\#{1,2}?" + param + ".*")
      or
      //case where param is left hand side operand to either # or ## operator
      squishedBody.regexpMatch(".*" + param + "\\#{1,2}?.*")
    )
  )
}

query predicate problems(FunctionLikeMacro m, string message) {
  exists(string param, string left, string right |
    not isExcluded(m, getQuery()) and
    param = m.getAParameter() and
    hasUndelimitedUse(m.getBody(), param, left, right) and
    if getQuery().acceptsAdditionalMisraDelimiters()
    then (
      left = "\\[{," and
      right = "\\]\\[}," and
      message =
        "Access of parameter '" + param + "' is not appropriately delimited in macro '" +
          m.getName() + "'."
    ) else (
      // Preserve the original AUTOSAR behavior: only parentheses count as delimiters.
      left = "" and
      right = "" and
      message =
        "Accesses of parameter '" + param + "' are not always enclosed in parentheses in the macro "
          + m.getName() + "."
    )
  )
}
