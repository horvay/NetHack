/* Seed 74's two recorded descents depend on NetHack's full-moon luck.
 * Give only those test processes a fixed calendar. Leave the engine,
 * animation clocks and the player's environment untouched. */
#include <time.h>

time_t
time(time_t *result)
{
    const time_t noon = 1798286400; /* 2026-12-26 12:00 UTC */

    if (result)
        *result = noon;
    return noon;
}
