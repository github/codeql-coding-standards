// semmle-extractor-options:--clang -std=c11
#include "interface.h"

extern int first_object, second_object; // NON_COMPLIANT
void source_function(void);             // NON_COMPLIANT
extern _Thread_local int thread_object; // NON_COMPLIANT
DECLARE_INTERFACE_OBJECT(macro_object); // NON_COMPLIANT

extern int shared_object = 1; // COMPLIANT - definition
extern int shared_object;     // NON_COMPLIANT - redeclaration after definition
int tentative_object;         // COMPLIANT
int tentative_object;         // COMPLIANT
static int internal_object;   // COMPLIANT
extern int internal_object;   // COMPLIANT - retains internal linkage

static void internal_function(void); // COMPLIANT
extern void internal_function(void); // COMPLIANT - retains internal linkage
void source_function(void) {}        // COMPLIANT

void test_block_scope(void) { // COMPLIANT
  extern int first_object;    // NON_COMPLIANT
  int local_object;           // COMPLIANT
}
