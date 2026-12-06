#include "example.h"

#include <ctype.h>
#include <stdbool.h>

size_t count_words(const char *text)
{
    size_t count = 0;
    bool in_word = false;

    for (const char *p = text; *p != '\0'; p++) {
        /* isspace needs an unsigned char value, or EOF. */
        if (isspace((unsigned char)*p)) {
            in_word = false;
        } else if (!in_word) {
            in_word = true;
            count++;
        }
    }
    return count;
}
