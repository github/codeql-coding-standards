#include <stdbool.h>
#include <stdlib.h>

int *p;
int f1();
void (*g1)(void);
int (*g2)(int);
void *g3 = NULL;

struct S {
  int (*fp)(void);
  int x;
};

typedef int (*handler_t)(void);
handler_t get_handler(void);

void f0(void) {
  (bool)(p != NULL); // COMPLIANT
  (bool)(p);         // NON_COMPLIANT

  if (p == 0) // COMPLIANT
    return;

  if (p == NULL) // COMPLIANT
    return;

  if (!p) // NON_COMPLIANT
    return;

  if (p) // NON_COMPLIANT
    return;

  if (!p && *p == 7) // NON_COMPLIANT
    return;
}

void f2(void) {
  if (f1 == 0) // COMPLIANT
    return;

  if (f1 > 0) // COMPLIANT
    return;

  if (f1() == 0) // COMPLIANT
    return;

  if (f1() > 0) // COMPLIANT
    return;

  if (g1 == 0) // COMPLIANT
    return;

  if (g2 == NULL) // COMPLIANT
    return;

  if (g1 != 0x0) // COMPLIANT
    return;

  if (f1) // NON_COMPLIANT - implicit comparison
    return;

  if (g1) // NON_COMPLIANT - implicit comparison
    return;
}

void f3(void *p1) {
  if (g1 == p1) // COMPLIANT - comparing to variable
    return;

  if (g2 == g3) // COMPLIANT - comparing to variable
    return;
}

typedef void (*func_t)(void);
void f4(void) {
  func_t l1 = g1;
  l1 == 0;         // COMPLIANT
  l1 == NULL;      // COMPLIANT
  l1 == (func_t)0; // COMPLIANT - cast to function pointer type
}

void f5(void) {
  g1 + 0;     // COMPLIANT - not a comparison
  g1 == g2;   // COMPLIANT - not comparing to constant
  g1 ? 1 : 0; // NON_COMPLIANT - implicit comparison
}

void f6(void) {
  struct S s;
  if (s.fp == NULL) // COMPLIANT
    f1();

  if (s.fp() == NULL) // COMPLIANT
    return;

  if (s.fp) // NON_COMPLIANT
    return;

  if (get_handler == 0) // COMPLIANT - missing parentheses
    return;

  if (get_handler) // NON_COMPLIANT - implicit
    return;

  if (get_handler() == 0) // COMPLIANT
    return;

  if (get_handler()) // NON_COMPLIANT - implicit
    return;

  if (get_handler() == (handler_t)0) // COMPLIANT
    return;

  if (get_handler()() == 0) // COMPLIANT
    return;
}

int ret_neg_pointer(int *ptr) {
  return !ptr; // NON_COMPLIANT
}

void array_test() {
  int a[2];
  if (a) // NON_COMPLIANT
    return;
}