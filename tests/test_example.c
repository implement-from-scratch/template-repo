/* Unit tests for src/example.c. Each test file is a standalone program. */
#include "example.h"

#include <assert.h>
#include <stdio.h>

int main(void)
{
    assert(count_words("") == 0);
    assert(count_words("   \t\n") == 0);
    assert(count_words("one") == 1);
    assert(count_words("one two  three") == 3);
    assert(count_words("  leading and trailing  ") == 3);
    assert(count_words("tabs\tand\nnewlines") == 3);
    printf("example tests passed\n");
    return 0;
}
