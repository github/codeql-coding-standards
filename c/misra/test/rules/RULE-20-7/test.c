#define READ_AT(a, i) consume(i, a[i])       // COMPLIANT
#define READ_NEXT(a, i) consume(i, a[i + 1]) // NON_COMPLIANT: second use of i.
#define INIT(x, y)                                                             \
  { x, y }            // COMPLIANT
#define IDENTITY(x) x // NON_COMPLIANT: x is the entire replacement list.
