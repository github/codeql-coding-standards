#ifndef RULE_8_19_INTERFACE_H
#define RULE_8_19_INTERFACE_H

extern int shared_object;         // COMPLIANT
void header_function(void);       // COMPLIANT
extern const int header_constant; // COMPLIANT

#define DECLARE_INTERFACE_OBJECT(name) extern int name

static inline void test_header_block_scope(void) { // COMPLIANT
  extern int
      header_block_object; // NON_COMPLIANT - block scope even in a header
  void header_block_function(void); // NON_COMPLIANT
}

#endif
