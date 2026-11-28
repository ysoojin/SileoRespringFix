// iCleaner Pro-only passive diagnostic for RootHide.
// No respring commands or signals are modified by this diagnostic build.
// Records executable basenames, known launchctl verbs, and kill PID names;
// it does not retain arbitrary argument strings or personal file paths.
#import <Foundation/Foundation.h>
#import <spawn.h>
#include <dlfcn.h>
#include <fcntl.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static const char *kDiagnosticPath = "/var/mobile/Documents/iCleanerProRespringFix.log";

static const char *baseName(const char *path) {
    if (!path) return "(null)";
    const char *slash = strrchr(path, '/');
    return slash ? slash + 1 : path;
}

static const char *safeLaunchctlVerb(char *const argv[]) {
    if (!argv || !argv[1]) return "-";
    static const char *allowed[] = {
        "stop", "start", "kickstart", "bootout", "bootstrap",
        "enable", "disable", "list", "print", "kill",
        "remove", "reboot", "submit", "load", "unload", NULL
    };
    for (int i = 0; allowed[i]; i++) {
        if (strcmp(argv[1], allowed[i]) == 0) return allowed[i];
    }
    return "other";
}

static void getProcessName(pid_t target, char *result, size_t capacity) {
    if (!result || !capacity) return;
    snprintf(result, capacity, "-");
    if (target <= 0) return;

    // Resolve only the executable name, not its full path.
    // Dynamic resolution avoids adding an SDK-specific libproc link dependency.
    void *handle = dlopen("/usr/lib/libproc.dylib", RTLD_LAZY | RTLD_LOCAL);
    if (!handle) {
        snprintf(result, capacity, "unavailable");
        return;
    }
    typedef int (*ProcNameFunction)(int, void *, uint32_t);
    ProcNameFunction fn = (ProcNameFunction)dlsym(handle, "proc_name");
    if (fn) {
        char name[128] = {0};
        if (fn((int)target, name, sizeof(name)) > 0 && name[0]) {
            snprintf(result, capacity, "%s", name);
        } else {
            snprintf(result, capacity, "unknown");
        }
    } else {
        snprintf(result, capacity, "unavailable");
    }
    dlclose(handle);
}

static void logEvent(const char *kind, const char *exe, char *const argv[],
                     pid_t target, int signalNumber) {
    int hasSbreload = 0, hasKillall = 0, hasBackboardd = 0, hasSpringBoard = 0;
    if (argv) {
        for (int i = 0; i < 8 && argv[i]; i++) {
            if (strstr(argv[i], "sbreload")) hasSbreload = 1;
            if (strstr(argv[i], "killall")) hasKillall = 1;
            if (strstr(argv[i], "backboardd")) hasBackboardd = 1;
            if (strstr(argv[i], "SpringBoard")) hasSpringBoard = 1;
        }
    }
    const char *verb = strcmp(baseName(exe), "launchctl") == 0
        ? safeLaunchctlVerb(argv) : "-";
    char targetName[64] = {0};
    getProcessName(target, targetName, sizeof(targetName));

    char line[512];
    int length = snprintf(line, sizeof(line),
        "%ld v=diagnostic2 pid=%ld event=%s exe=%s verb=%s sbreload=%d killall=%d backboardd=%d SpringBoard=%d target=%ld target_name=%s sig=%d\n",
        (long)time(NULL), (long)getpid(), kind, baseName(exe), verb,
        hasSbreload, hasKillall, hasBackboardd, hasSpringBoard,
        (long)target, targetName, signalNumber);
    if (length <= 0) return;
    if ((size_t)length >= sizeof(line)) length = (int)sizeof(line) - 1;
    int fd = open(kDiagnosticPath, O_WRONLY | O_CREAT | O_APPEND, 0644);
    if (fd >= 0) {
        (void)write(fd, line, (size_t)length);
        (void)close(fd);
    }
}

%hookf(int, posix_spawn, pid_t *pid, const char *path,
       const posix_spawn_file_actions_t *actions,
       const posix_spawnattr_t *attributes,
       char *const argv[], char *const envp[]) {
    logEvent("posix_spawn", path, argv, 0, 0);
    return %orig;
}

%hookf(int, posix_spawnp, pid_t *pid, const char *path,
       const posix_spawn_file_actions_t *actions,
       const posix_spawnattr_t *attributes,
       char *const argv[], char *const envp[]) {
    logEvent("posix_spawnp", path, argv, 0, 0);
    return %orig;
}

%hookf(int, execve, const char *path, char *const argv[], char *const envp[]) {
    logEvent("execve", path, argv, 0, 0);
    return %orig;
}

%hookf(int, kill, pid_t target, int signalNumber) {
    logEvent("kill", "(direct)", NULL, target, signalNumber);
    return %orig;
}

%ctor {
    @autoreleasepool {
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        logEvent("loaded", [bundleID UTF8String], NULL, 0, 0);
        %init;
    }
}
