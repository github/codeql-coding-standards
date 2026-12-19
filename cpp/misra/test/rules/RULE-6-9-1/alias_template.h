#pragma once
struct Blank {};
struct Error {};
template <class T, class E> class Expected {
  T value;
};
template <class E> using ExpectedBlank = Expected<Blank, E>;

ExpectedBlank<Error> makeResource(); // COMPLIANT
template <class T> int touch(T) { return 0; }
