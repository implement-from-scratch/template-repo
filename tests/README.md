# Tests

- `test_*.c`: unit tests. Each file is a standalone program linked against
  everything in `src/` except `main.c`. Use `assert`, and test error paths as
  well as the normal case.
- `integration.sh`: runs the built program and checks its output. It takes
  the program path and, optionally, a command to run it under (for example
  valgrind, which `make valgrind` passes).

```bash
make test                 # all unit tests
make test-one T=example   # only tests/test_example.c
make integration-test     # tests/integration.sh
```
