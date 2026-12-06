# Build for a C project in this organization.
#
# Layout: src/*.c (main.c holds main), include/*.h, tests/test_*.c (unit
# tests, one program each), tests/integration.sh (optional end-to-end test).
# Every repo uses the same target names; see `make help`.

TARGET := app

CC ?= gcc
# CFLAGS and LDFLAGS are for the user (make CFLAGS="-O0 -g"). Required flags
# live in ALL_CFLAGS so that overriding CFLAGS does not drop them.
CFLAGS ?= -O2
LDFLAGS ?=
ALL_CFLAGS := -std=c11 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pedantic -Iinclude \
	$(CFLAGS)
ALL_LDFLAGS := $(LDFLAGS)
LIBS :=

# SANITIZE=1 builds everything with AddressSanitizer and UBSan.
ifeq ($(SANITIZE),1)
ALL_CFLAGS += -g -O1 -fno-omit-frame-pointer -fsanitize=address,undefined -fno-sanitize-recover=all
ALL_LDFLAGS += -fsanitize=address,undefined
endif

BUILD_DIR := build
SRCS := $(wildcard src/*.c)
LIB_SRCS := $(filter-out src/main.c,$(SRCS))
LIB_OBJS := $(LIB_SRCS:src/%.c=$(BUILD_DIR)/%.o)
MAIN_OBJ := $(BUILD_DIR)/main.o
HEADERS := $(wildcard include/*.h src/*.h)
TEST_SRCS := $(wildcard tests/test_*.c)
TEST_BINS := $(TEST_SRCS:tests/%.c=$(BUILD_DIR)/%)
FORMAT_FILES := $(wildcard src/*.c src/*.h include/*.h tests/*.c)
VALGRIND := valgrind --leak-check=full --errors-for-leak-kinds=definite --error-exitcode=1 -q

.PHONY: all build test test-one integration-test check docs-check format format-check lint sanitize \
	valgrind coverage run clean docker-check help rust-build rust-test rust-fmt rust-clippy rust-check \
	rust-clean

all: build

build: $(TARGET)

$(TARGET): $(MAIN_OBJ) $(LIB_OBJS)
	$(CC) $(ALL_CFLAGS) -o $@ $^ $(ALL_LDFLAGS) $(LIBS)

$(BUILD_DIR)/%.o: src/%.c $(HEADERS)
	@mkdir -p $(@D)
	$(CC) $(ALL_CFLAGS) -c -o $@ $<

# Unit tests link against everything in src/ except main.c.
$(BUILD_DIR)/test_%: tests/test_%.c $(LIB_OBJS) $(HEADERS)
	@mkdir -p $(@D)
	$(CC) $(ALL_CFLAGS) -o $@ $< $(LIB_OBJS) $(ALL_LDFLAGS) $(LIBS)

test: $(TEST_BINS)
	@set -e; for t in $(TEST_BINS); do echo "== $$t"; ./$$t; done
	@echo "All unit tests passed."

# Run one unit test: make test-one T=example
test-one: $(BUILD_DIR)/test_$(T)
	./$(BUILD_DIR)/test_$(T)

integration-test: $(TARGET)
	@if [ -x tests/integration.sh ]; then ./tests/integration.sh ./$(TARGET); \
	else echo "No tests/integration.sh"; fi

check: format-check lint docs-check test integration-test

format:
	clang-format -i $(FORMAT_FILES)

format-check:
	clang-format --dry-run --Werror $(FORMAT_FILES)

lint:
	cppcheck --enable=warning,performance,portability --error-exitcode=1 --inline-suppr \
		--suppress=missingIncludeSystem -D_POSIX_C_SOURCE=200809L -Iinclude src tests

# Code quoted in docs/ must match the source (see the script for the rules).
docs-check:
	python3 scripts/check_doc_snippets.py

sanitize:
	$(MAKE) clean
	$(MAKE) SANITIZE=1 test integration-test

# The integration script runs the program under the command given after it.
valgrind: $(TEST_BINS) $(TARGET)
	@set -e; for t in $(TEST_BINS); do $(VALGRIND) ./$$t; done
	@if [ -x tests/integration.sh ]; then ./tests/integration.sh ./$(TARGET) $(VALGRIND); fi

coverage:
	$(MAKE) clean
	$(MAKE) CFLAGS="-O0 -g --coverage" LDFLAGS="--coverage" test integration-test
	gcov -o $(BUILD_DIR) $(SRCS)

run: $(TARGET)
	./$(TARGET)

clean:
	rm -rf $(BUILD_DIR) $(TARGET) *.gcov

# Run `make check` and `make sanitize` inside the Dockerfile's environment
# (Linux, same tools as CI). SYS_PTRACE lets LeakSanitizer run in a container.
DOCKER_IMAGE := ifs-$(TARGET)-dev
docker-check:
	docker build -t $(DOCKER_IMAGE) .
	docker run --rm --cap-add=SYS_PTRACE -u "$$(id -u):$$(id -g)" -v "$(CURDIR)":/work \
		$(DOCKER_IMAGE) sh -c 'make check && make sanitize'

# Rust projects (Cargo.toml at the root)
rust-build:
	cargo build
rust-test:
	cargo test
rust-fmt:
	cargo fmt --check
rust-clippy:
	cargo clippy --all-targets -- -D warnings
rust-check: rust-fmt rust-clippy rust-test
rust-clean:
	cargo clean

help:
	@echo "build             Build ./$(TARGET)"
	@echo "run               Build and run ./$(TARGET)"
	@echo "test              Build and run all unit tests (tests/test_*.c)"
	@echo "test-one T=name   Run tests/test_<name>.c only"
	@echo "integration-test  Run tests/integration.sh against ./$(TARGET)"
	@echo "check             format-check + lint + docs-check + test + integration-test"
	@echo "docs-check        Code quoted in docs/ matches the source"
	@echo "sanitize          Run tests under ASan and UBSan"
	@echo "valgrind          Run tests and ./$(TARGET) under valgrind"
	@echo "coverage          Build with --coverage, run tests, write .gcov files"
	@echo "docker-check      Run check and sanitize inside the Dockerfile's environment"
	@echo "rust-check        cargo fmt --check, clippy, and test (Rust projects)"
