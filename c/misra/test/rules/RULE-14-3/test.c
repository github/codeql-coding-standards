#include <stdbool.h>

void f1(int p1) {
  if (2 > 3) { // NON_COMPLIANT
  }

  if (p1 > 0) { // COMPLIANT
  }

  if (p1 < 10 && p1 > 20) { // NON_COMPLIANT
  }
}

void f2() {
  while (20 > 10) { // NON_COMPLIANT
    if (1 > 2) {
    } // NON_COMPLIANT
  }

  for (int i = 10; i < 5; i++) { // NON_COMPLIANT
  }
}

void f3() {
  while (true) { // COMPLIANT - permitted by exception 1
  }
  while (1 < 2) { // NON_COMPLIANT - likely an indication of a bug
  }
}

void f4() {
  do {
  } while (0u == 1u); // COMPLIANT - by exception 2
}

void f5(bool b1) {
  true ? 1 : 2; // NON_COMPLIANT
  1 ? 1 : 2;    // NON_COMPLIANT
  b1 ? 1 : 2;   // COMPLIANT
}

void f6(int p1) {
  while (p1 < 10 && p1 > 12) { // NON_COMPLIANT
  }
  while (1 == 0 && p1 > 12) { // NON_COMPLIANT
  }
}

void infinite_loops_compliant() {
  while (1) { // COMPLIANT
  }

  while (true) { // COMPLIANT
  }

  for (;;) { // COMPLIANT
  }

  do {
  } while (true); // COMPLIANT

  do {
  } while (false); // COMPLIANT
}

void infinite_loops_noncompliant() {
  int v = 0;
  do {
  } while (v < 20 && v > 30); // NON_COMPLIANT
}

void mutually_exclusive_ranges(int p1) {
  while (p1 <= 10 && p1 > 12) { // NON_COMPLIANT
  }
  while (p1 < 10 && p1 >= 12) { // NON_COMPLIANT
  }
  while (p1 < 10 && p1 >= 12) { // NON_COMPLIANT
  }
  while (p1 <= 10 && p1 >= 12) { // NON_COMPLIANT
  }
  while (p1 < 10 && p1 > 10) { // NON_COMPLIANT
  }
}