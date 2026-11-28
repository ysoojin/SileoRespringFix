// iCleaner Pro 7.10.0-specific RootHide respring fix.
//
// Analysis of the original iCleaner.app/iCleaner Mach-O found:
//   +[ICThisDevice respring] calls stopDaemonWithIdentifier:
//   @"com.apple.backboardd", sleeps five seconds, and calls stopTasks:
//   with backboardd, SpringBoard, and sbreload.
//
// The fix hooks that actual class method, not generic process APIs.
// Replaces it with a SpringBoard-only restart, as already shown to
// preserve ClockChime's Immortalizer indicator when performed from CC.
#import <Foundation/Foundation.h>
#import <spawn.h>
#import <roothide.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <time.h>

extern char **environ;
static const char *kLogPath = "/var/mobile/Documents/iCleanerProRespringFix.log";

static void iCleanerFixLog(const char *event, int result) {
    char line[256];
    int length = snprintf(line, sizeof(line),
        "%ld v=test7 event=%s result=%d\n",
        (long)time(NULL), event, result);
    if (length <= 0) return;
    if ((size_t)length >= sizeof(line)) length = (int)sizeof(line) - 1;
    int fd = open(kLogPath, O_WRONLY | O_CREAT | O_APPEND, 0644);
    if (fd >= 0) {
        (void)write(fd, line, (size_t)length);
        (void)close(fd);
    }
}

%hook ICThisDevice

+ (void)respring {
    iCleanerFixLog("ICThisDevice_respring_intercepted", 0);

    // Keep backboardd and other daemons running; only restart SpringBoard.
    const char *killallPath = jbroot("/usr/bin/killall");
    if (!killallPath || access(killallPath, X_OK) != 0) {
        iCleanerFixLog("killall_unavailable_no_respring", -1);
        // Fail closed. Do not call original iCleaner respring,
        // which would terminate backboardd and lose the hourglass.
        return;
    }

    char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
    pid_t processId = 0;
    int spawnStatus = posix_spawn(&processId, killallPath, NULL, NULL, args, environ);
    iCleanerFixLog("springboard_only_spawn_result", spawnStatus);
    // No %orig: original method explicitly stops backboardd.
}

%end

%ctor {
    @autoreleasepool {
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        if ([bundleID isEqualToString:@"com.ivanobilenchi.icleaner"] ||
            [bundleID isEqualToString:@"com.exile90.icleanerpro"]) {
            iCleanerFixLog("loaded_method_hook", 0);
            %init;
        }
    }
}
