#define READ_AT(a, i) consume(i, a[i])       // COMPLIANT
#define READ_NEXT(a, i) consume(i, a[i + 1]) // NON_COMPLIANT: second use of i.
#define INIT(x, y)                                                             \
  { x, y }            // COMPLIANT
#define IDENTITY(x) x // NON_COMPLIANT: x is the entire replacement list.

#define TRAILING(x) 0, x // NON_COMPLIANT: x has no right delimiter.
#define LEADING(x) x, 0  // NON_COMPLIANT: x has no left delimiter.

#define MACRO(X, Y) (X * Y)        // NON_COMPLIANT
#define MACROTWO(X, Y) ((X) * (Y)) // COMPLIANT
#define MACROTHREE(X) a##X *(X)    // COMPLIANT
// Y is a member name; (X).(Y) is invalid.
#define MACROFOUR(X, Y) (X).Y // COMPLIANT[FALSE_POSITIVE]

#define MACROFIVE(Y) MACROSIX(Y) // COMPLIANT
#define MACROSIX(X) ((X) + 1)    // COMPLIANT
