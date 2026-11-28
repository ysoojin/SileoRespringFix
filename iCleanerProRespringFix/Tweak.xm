// Experimental iCleaner-specific RootHide respring shim with diagnostics.
// Logs only process names and respring-related keywords; no shell arguments,
// user file paths, or private application data are recorded.
#import <Foundation/Foundation.h>
#import <spawn.h>
#import <roothide.h>
#include <ctype.h>
#include <dlfcn.h>
#include <stdint.h>
#include <fcntl.h>
#include <signal.h>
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

// Safe, restricted classification of launchctl actions.
static const char *knownLaunchctlVerb(const char *exe, char *const argv[]) {
    if (strcmp(baseName(exe), "launchctl") != 0 || !argv || !argv[1]) return "-";
    static const char *verbs[] = {"stop", "start", "kickstart", "bootout", "bootstrap",
                                  "enable", "disable", "kill", "list", "print", NULL};
    for (int i = 0; verbs[i]; i++) if (strcmp(argv[1], verbs[i]) == 0) return verbs[i];
    return "other";
}

// Resolve only the process name of a kill() target; never log full process paths.
static void nameOfPid(pid_t target, char *output, size_t outputSize) {
    if (!output || outputSize < 2) return;
    snprintf(output, outputSize, "-");
    if (target <= 0) return;
    void *handle = dlopen("/usr/lib/libproc.dylib", RTLD_LAZY | RTLD_LOCAL);
    if (!handle) {
        snprintf(output, outputSize, "unavailable");
        return;
    }
    typedef int (*ProcNameFunction)(int, void *, uint32_t);
    ProcNameFunction procNameFn = (ProcNameFunction)dlsym(handle, "proc_name");
    if (procNameFn) {
        char name[128] = {0};
        if (procNameFn((int)target, name, sizeof(name)) > 0 && name[0])
            snprintf(output, outputSize, "%.63s", name);
        else
            snprintf(output, outputSize, "unknown");
    } else {
        snprintf(output, outputSize, "unavailable");
    }
    dlclose(handle);
}

static void logEvent(const char *kind, const char *exe, char *const argv[], pid_t target, int signalNumber) {
    // Keep the prior test5 matching behavior intact. Log classified metadata only.
    int hasSbreload = 0, hasKillall = 0, hasBackboardd = 0, hasSpringBoard = 0;
    if (argv) {
        for (int i = 0; i < 8 && argv[i]; i++) {
            if (strstr(argv[i], "sbreload")) hasSbreload = 1;
            if (strstr(argv[i], "killall")) hasKillall = 1;
            if (strstr(argv[i], "backboardd")) hasBackboardd = 1;
            if (strstr(argv[i], "SpringBoard")) hasSpringBoard = 1;
        }
    }
    char targetName[64] = {0};
    nameOfPid(target, targetName, sizeof(targetName));
    const char *verb = knownLaunchctlVerb(exe, argv);
    char line[512];
    int length = snprintf(line, sizeof(line),
        "%ld v=test6 pid=%ld event=%s exe=%s verb=%s sbreload=%d killall=%d backboardd=%d SpringBoard=%d target=%ld target_name=%s sig=%d\n",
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

static bool isPlainSbreload(const char *command) {
    if (!command) return false;
    while (isspace((unsigned char)*command)) command++;
    const char *end = command + strlen(command);
    while (end > command && isspace((unsigned char)end[-1])) end--;
    const char *slash = command;
    for (const char *p = command; p < end; p++) {
        if (*p == '/') slash = p + 1;
    }
    size_t nameLength = (size_t)(end - slash);
    return nameLength == 8 && strncmp(slash, "sbreload", 8) == 0;
}

static bool isSbreloadSpawn(const char *path, char *const argv[]) {
    const char *name = baseName(path);
    if (strcmp(name, "sbreload") == 0) return true;
    if ((strcmp(name, "sh") == 0 || strcmp(name, "bash") == 0 ||
         strcmp(name, "dash") == 0) && argv && argv[1] && argv[2] &&
        strcmp(argv[1], "-c") == 0 && isPlainSbreload(argv[2])) {
        return true;
    }
    return false;
}

// Convert only a confirmed backboardd restart command from iCleaner Pro.
// Other launchctl actions (list, print, enable/disable, bootout, etc.) are left untouched.
// We have not yet observed the exact argv; unmatched calls remain logged unchanged.
// iCleaner diagnostic2 recorded two launchctl "stop" calls whose
// arguments referenced backboardd. Test4's argv[2]/argv[3] restrictions
// were too narrow for at least some command forms.
//
// Only a STOP operation with a standalone backboardd service label can
// be redirected. Unrelated launchctl operations are never modified.
static bool isBackboarddServiceArgument(const char *argument) {
    if (!argument) return false;
    const char *lastSlash = strrchr(argument, '/');
    const char *label = lastSlash ? lastSlash + 1 : argument;
    return strcmp(label, "com.apple.backboardd") == 0 ||
           strcmp(label, "backboardd") == 0;
}

static bool isBackboarddStop(const char *path, char *const argv[]) {
    if (strcmp(baseName(path), "launchctl") != 0 || !argv || !argv[1] ||
        strcmp(argv[1], "stop") != 0) return false;

    // Options and service-domain prefixes vary across launchctl versions.
    // Match any argument representing precisely the backboardd service.
    for (int i = 2; i < 8 && argv[i]; i++) {
        if (isBackboarddServiceArgument(argv[i])) return true;
    }
    return false;
}

%hookf(int, posix_spawn,
       pid_t *pid, const char *path,
       const posix_spawn_file_actions_t *fileActions,
       const posix_spawnattr_t *attributes,
       char *const argv[], char *const envp[]) {
    logEvent("posix_spawn", path, argv, 0, 0);
    if (isSbreloadSpawn(path, argv) || isBackboarddStop(path, argv)) {
        const char *replacement = jbroot("/usr/bin/killall");
        char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
        logEvent(strcmp(baseName(path), "launchctl") == 0 ? "replace_launchctl_backboardd" : "replace_sbreload", replacement, args, 0, 0);
        return %orig(pid, replacement, fileActions, attributes, args, envp);
    }
    return %orig;
}

%hookf(int, posix_spawnp,
       pid_t *pid, const char *path,
       const posix_spawn_file_actions_t *fileActions,
       const posix_spawnattr_t *attributes,
       char *const argv[], char *const envp[]) {
    logEvent("posix_spawnp", path, argv, 0, 0);
    if (isSbreloadSpawn(path, argv) || isBackboarddStop(path, argv)) {
        const char *replacement = jbroot("/usr/bin/killall");
        char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
        logEvent(strcmp(baseName(path), "launchctl") == 0 ? "replace_launchctl_backboardd" : "replace_sbreload", replacement, args, 0, 0);
        return %orig(pid, replacement, fileActions, attributes, args, envp);
    }
    return %orig;
}

// Observe alternative process launch paths without changing their behavior.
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
        // Injection is limited by the MobileSubstrate filter plist.
        // Record the actual host bundle ID before installing interception hooks.
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        logEvent("loaded", [bundleID UTF8String], NULL, 0, 0);
        %init;
    }
}
