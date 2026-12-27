# C++ conventions
<!-- roles: implementor -->
<!-- rule: cpp-conventions -->

Apply these refinements to project-controlled C++ names.
Preserve externally fixed API, sysfs, command-line and CMake names.
Use structured names without CamelCase and reserve short or single-word identifiers for very local scopes.
When semantic-sort naming also applies, order the descriptive components inside the following type markers:

- Suffix struct and class names with `_o`.
- Prefix indices with `i_` and strings with `s_`.
- Prefix pointers with `p_` and objects with `o_`.

Use `clang-format` with the local `.clang-format` file.
Enable the compiler's highest warning level and treat warnings as errors with `-Werror`.
