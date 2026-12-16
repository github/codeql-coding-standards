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

query predicate problems(FunctionLikeMacro m, string message) {
  exists(string param, string squishedBody, string left, string right |
    not isExcluded(m, getQuery()) and
    param = m.getAParameter() and
    //chop out identifiers that contain a substring matching our parameter identifier (i.e., wrapped in other valid identifier characters)
    squishedBody =
      m.getBody()
          .regexpReplaceAll("([\\w]*" + param + "[\\w]+)|([\\w]+" + param + "[\\w]*)", "")
          .replaceAll(" ", "") and
    (
      squishedBody.regexpMatch(".*[^\\(" + left + "]" + param + ".*") or
      squishedBody.regexpMatch(".*" + param + "[^\\)" + right + "].*") or
      squishedBody.regexpMatch("^" + param + "$")
    ) and
    not (
      //case where param is right hand side operand to either # or ## operator
      squishedBody.regexpMatch(".*\\#{1,2}?" + param + ".*")
      or
      //case where param is left hand side operand to either # or ## operator
      squishedBody.regexpMatch(".*" + param + "\\#{1,2}?.*")
    ) and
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
