// A different alias template with the same name, internal to this translation
// unit.
namespace {
template <typename T> using Result = T;
}

Result<int> compute() { return 0; } // NON_COMPLIANT
