// Experimental, iCleaner Pro-only sbreload interception.
// This does NOT modify the global sbreload utility or other applications.
// iCleaner Pro is proprietary; whether its current version uses these APIs
// for Respring is not independently established.
#import <Foundation/Foundation.h>
#import <spawn.h>
#import <roothide.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char *lastPathComponent(const char *path) {
    if (!path) return "";
    const char *slash = strrchr(path, '/');
    return slash ? slash + 1 : path;
}

static bool isExactSbreloadCommand(const char *command) {
    if (!command) return false;
    while (isspace((unsigned char)*command)) command++;

    // Only a plain "sbreload" command (optionally given with a path).
    // Do not rewrite compound shell scripts or unrecognized command lines.
    const char *end = command + strlen(command);
    while (end > command && isspace((unsigned char)end[-1])) end--;
    if (end == command) return false;
    size_t length = (size_t)(end - command);
    const char *base = lastPathComponent(command);
    if (base < command || base > end) return false;
    size_t baseLength = (size_t)(end - base);
    return length < 512 && baseLength == strlen("sbreload")
        && strncmp(base, "sbreload", baseLength) == 0;
}

static bool isTargetSpawn(const char *path, char *const argv[]) {
    const char *name = lastPathComponent(path);
    if (strcmp(name, "sbreload") == 0) return true;

    // Some applications invoke a simple command via /bin/sh -c sbreload.
    if ((strcmp(name, "sh") == 0 || strcmp(name, "bash") == 0 ||
         strcmp(name, "dash") == 0) &&
        argv && argv[1] && argv[2] &&
        strcmp(argv[1], "-c") == 0 && isExactSbreloadCommand(argv[2])) {
        return true;
    }
    return false;
}

%hookf(int, posix_spawn,
       pid_t *pid,
       const char *path,
       const posix_spawn_file_actions_t *fileActions,
       const posix_spawnattr_t *attributes,
       char *const argv[],
       char *const envp[]) {
    if (isTargetSpawn(path, argv)) {
        const char *replacement = jbroot("/usr/bin/killall");
        char *const replacementArgs[] = {(char *)"killall", (char *)"SpringBoard", NULL};
        NSLog(@"[iCleanerProRespringFix] Redirecting sbreload spawn to killall SpringBoard");
        return %orig(pid, replacement, fileActions, attributes, replacementArgs, envp);
    }
    return %orig;
}

%hookf(int, posix_spawnp,
       pid_t *pid,
       const char *path,
       const posix_spawn_file_actions_t *fileActions,
       const posix_spawnattr_t *attributes,
       char *const argv[],
       char *const envp[]) {
    if (isTargetSpawn(path, argv)) {
        const char *replacement = jbroot("/usr/bin/killall");
        char *const replacementArgs[] = {(char *)"killall", (char *)"SpringBoard", NULL};
        NSLog(@"[iCleanerProRespringFix] Redirecting sbreload spawnp to killall SpringBoard");
        return %orig(pid, replacement, fileActions, attributes, replacementArgs, envp);
    }
    return %orig;
}

%hookf(int, system, const char *command) {
    if (isExactSbreloadCommand(command)) {
        const char *replacement = jbroot("/usr/bin/killall");
        char newCommand[1024];
        int n = snprintf(newCommand, sizeof(newCommand), "%s SpringBoard", replacement);
        if (n > 0 && (size_t)n < sizeof(newCommand)) {
            NSLog(@"[iCleanerProRespringFix] Redirecting sbreload system() to killall SpringBoard");
            return %orig(newCommand);
        }
    }
    return %orig;
}

%ctor {
    @autoreleasepool {
        NSString *bundle = [[NSBundle mainBundle] bundleIdentifier];
        if ([bundle isEqualToString:@"com.exile90.icleanerpro"] ||
            [bundle isEqualToString:@"com.ivanobilenchi.icleaner"]) {
            NSLog(@"[iCleanerProRespringFix] Injected into iCleaner Pro");
            %init;
        }
    }
}
