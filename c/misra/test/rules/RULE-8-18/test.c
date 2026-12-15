// semmle-extractor-options:--clang -std=c11 -nostdinc
#include "sample.h"

int initialized_in_source = 0; // COMPLIANT
