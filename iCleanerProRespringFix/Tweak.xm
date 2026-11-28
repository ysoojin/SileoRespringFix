// iCleaner Pro 7.10.0 RootHide Respring Fix.
// Replace iCleaner's backboardd restart with a SpringBoard-only respring.
#import <Foundation/Foundation.h>
#import <spawn.h>
#import <roothide.h>
#include <unistd.h>

extern char **environ;

%hook ICThisDevice

+ (void)respring {
    const char *killallPath = jbroot("/usr/bin/killall");
    if (!killallPath || access(killallPath, X_OK) != 0) {
        // Never fall back to restarting backboardd.
        return;
    }

    char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
    pid_t processId = 0;
    (void)posix_spawn(&processId, killallPath, NULL, NULL, args, environ);
}

%end

%ctor {
    @autoreleasepool {
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        if ([bundleID isEqualToString:@"com.ivanobilenchi.icleaner"] ||
            [bundleID isEqualToString:@"com.exile90.icleanerpro"]) {
            %init;
        }
    }
}
