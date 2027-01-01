#pragma once

#include <stdbool.h>

#ifndef EASYNOTEPAD_VPHONE_DEBUG
#define EASYNOTEPAD_VPHONE_DEBUG 0
#endif

static inline bool cyanide_vphone_debug_build(void)
{
#if EASYNOTEPAD_VPHONE_DEBUG
    return true;
#else
    return false;
#endif
}
