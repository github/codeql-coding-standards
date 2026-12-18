/**
 * Provides a predicate for finding uses of function-like macro parameters that are not delimited
 * in the macro definition. Only the macro definition is inspected, not macro expansions.
 */

import cpp
import codingstandards.cpp.FunctionLikeMacro

/**
 * Holds if the definition of `m` uses its parameter `param` without delimiters, apart from uses
 * as an operand of `#` or `##`.
 *
 * Parentheses always count as delimiters. `left` and `right` are regex character-class fragments
 * for any additional characters that count as delimiters on the left and right of `param`.
 */
bindingset[left, right]
predicate hasUndelimitedParameterUse(FunctionLikeMacro m, string param, string left, string right) {
  param = m.getAParameter() and
  exists(string squishedBody |
    //chop out identifiers that contain a substring matching our parameter identifier (i.e., wrapped in other valid identifier characters)
    squishedBody =
      m.getBody()
          .replaceAll(" ", "")
          .regexpReplaceAll("(\\.|->)" + param + "\\b", "")
          .regexpReplaceAll("([\\w]*" + param + "[\\w]+)|([\\w]+" + param + "[\\w]*)", "") and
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

/** Holds if `m` uses `param` without parentheses, apart from uses as an operand of `#` or `##`. */
predicate hasUnparenthesizedParameterUse(FunctionLikeMacro m, string param) {
  hasUndelimitedParameterUse(m, param, "", "")
}
