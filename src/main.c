/* Example program: prints the number of words read from standard input. */
#include "example.h"

#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    char line[4096];
    size_t total = 0;

    while (fgets(line, sizeof(line), stdin) != NULL) {
        total += count_words(line);
    }
    if (ferror(stdin)) {
        perror("stdin");
        return EXIT_FAILURE;
    }
    printf("%zu\n", total);
    return EXIT_SUCCESS;
}
