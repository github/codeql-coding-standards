extern int external_declaration; // COMPLIANT
int initialized_in_header = 0;   // COMPLIANT
int header_tentative;            // NON_COMPLIANT
static int static_object;        // NON_COMPLIANT

int initialized_in_source; // NON_COMPLIANT
