# [System Name]

[Brief 1-sentence summary of what this system does.]

## Architecture Overview

[High-level description of the system components. Explain the main modules, their responsibilities, and how they interact with each other.]

## Memory Layout

[This is a mandatory section. Use a text-based diagram (ASCII) to show:
- Pointer relationships
- Data structure padding
- Segment usage (stack, heap, etc.)
- Memory alignment considerations

Example format:
```
+------------------+
| Stack Frame      |
| - local vars     |
| - return addr    |
+------------------+
| Heap             |
| - malloc'd data  |
+------------------+
```
]

## How it Works

[Step-by-step walkthrough of the primary logic flow. For example:
- "From Socket Listen to Request Handle"
- "From Input Parsing to Output Generation"
- "From Memory Allocation to Deallocation"

Break down the flow into clear, numbered steps that explain the educational core of the system.]

## Building and Testing

Requires a C11 compiler and `make` (CI runs on Ubuntu). `scripts/setup.sh`
installs the other tools at the versions CI uses, or use the Dockerfile:
`make docker-check`, or open the repository in a dev container.

```bash
make build                # ./app
make test                 # unit tests: every tests/test_*.c is one program
make test-one T=example   # one unit test
make integration-test     # tests/integration.sh against the built program
make check                # format-check, cppcheck, unit and integration tests
make sanitize             # tests under AddressSanitizer and UBSan
make valgrind             # tests and the program under valgrind
make coverage             # build with --coverage and write .gcov files
make docker-check         # check and sanitize inside the Dockerfile's image
```

Run `make check` before every pull request. Formatting uses clang-format
18.1.8 (`pipx install clang-format==18.1.8`), the version CI pins, with the
rules in `.clang-format`.

CI (`.github/workflows/ci.yml`) runs clang-format and cppcheck, builds and
tests with gcc and clang, runs the tests under ASan and UBSan and under
valgrind, and runs `make docker-check`. `security.yml` runs CodeQL.
`rust-ci.yml` runs `cargo fmt`, `clippy`, and `cargo test` when the
repository has a `Cargo.toml`.

---

<!--
Template notes: delete this comment block in your repository.

Starting a new guide from this template:
1. Replace src/example.c, src/main.c, include/example.h, and
   tests/test_example.c with your code. Set TARGET in the Makefile.
2. Fill in every section above. "Memory Layout" is mandatory.
3. Write chapters as docs/NN_snake_case_title.md and list them in
   docs/README.md under "## Part N: ..." headings. The website reads that
   file to build the guide's roadmap.
4. For a Rust project, add Cargo.toml and delete ci.yml if there is no C.
5. Add the repository name to website/config/repos.ts to publish it.

A guide is done when:
- `make check`, `make sanitize`, and `make valgrind` pass in CI.
- Tests fail when the code is wrong: they assert, they cover error paths,
  and an end-to-end test runs the real program.
- Every chapter points to the source file it explains, and the code shown
  in a chapter matches the code in src/.
- The README describes only commands and features that exist.
-->
