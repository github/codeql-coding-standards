#define READ_AT(a, i) consume(i, a[i])       // COMPLIANT
#define READ_NEXT(a, i) consume(i, a[i + 1]) // NON_COMPLIANT: second use of i.
#define INIT(x, y)                                                             \
  { x, y }            // COMPLIANT
#define IDENTITY(x) x // NON_COMPLIANT: x is the entire replacement list.

#define TRAILING(x) 0, x // NON_COMPLIANT: x has no right delimiter.
#define LEADING(x) x, 0  // NON_COMPLIANT: x has no left delimiter.
