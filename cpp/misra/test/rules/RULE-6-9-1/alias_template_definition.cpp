// The definition completes `Expected<Blank, Error>`, and the instantiation of
// `touch` makes this translation unit's copy of the header differ.
#include "alias_template.h"
ExpectedBlank<Error> makeResource() { return {}; } // COMPLIANT
int use = touch(1);
