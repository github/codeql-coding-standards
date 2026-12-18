import codingstandards.cpp.rules.reservedmacronameshared.ReservedMacroNameShared

module TestFileConfig implements ReservedMacroNameSharedConfigSig {
  Query getQuery() { result instanceof TestQuery }
}

import ReservedMacroNameShared<TestFileConfig>
