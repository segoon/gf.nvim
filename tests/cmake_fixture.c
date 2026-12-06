/* Stand-in for cmake -P used by cmake_root_spec.lua on both hosts. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
    const char *root = getenv("GF_TEST_CMAKE_ROOT");
    const char *mode = getenv("GF_TEST_CMAKE_MODE");
    char log_path[4096];
    if (!root || !mode || argc != 3 || strcmp(argv[1], "-P") != 0)
        return 1;
    FILE *script = fopen(argv[2], "r");
    if (!script)
        return 1;
    fclose(script);
    if (snprintf(log_path, sizeof log_path, "%s/calls", root) >= (int)sizeof log_path)
        return 1;
    FILE *log = fopen(log_path, "a");
    if (!log)
        return 1;
    fputs("call\n", log);
    fclose(log);
    if (strcmp(mode, "fail") == 0)
        return 1;
    fprintf(stderr, "gf.nvim CMAKE_ROOT=%s\n", strcmp(mode, "relative") == 0 ? "relative" : root);
    return 0;
}
