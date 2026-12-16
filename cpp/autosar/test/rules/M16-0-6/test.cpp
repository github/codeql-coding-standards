#define OPEN_PAREN(x) (x  // NON_COMPLIANT: x has no right delimiter.
#define CLOSE_PAREN(x) x) // NON_COMPLIANT: x has no left delimiter.
#define MEMBER_ACCESS(x, member)                                               \
  (x).member // COMPLIANT: member is not an expression.
#define MEMBER_POINTER_ACCESS(x, member)                                       \
  (x)->member // COMPLIANT: member is not an expression.