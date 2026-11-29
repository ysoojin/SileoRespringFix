// iCleanerPro RootHide 0.2.3 — preserve ClockChime on clean-completion Respring.
// In iCleaner Pro 7.10.0, the cleanup-completion "Yes" action uses
// UIDevice's -rebuildUICacheAndRespring, which invokes uicache before
// eventually reaching the +[ICThisDevice respring] method fixed by v0.2.2.
// Skip the uicache step to preserve ClockChime / Immortalizer's hourglass.
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <spawn.h>
#import <roothide.h>
#include <unistd.h>

extern char **environ;

static void ICOnlyRestartSpringBoard(void) {
    const char *killallPath = jbroot("/usr/bin/killall");
    if (!killallPath || access(killallPath, X_OK) != 0) {
        // Never fall back to restarting backboardd or userspace.
        return;
    }
    char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
    pid_t processId = 0;
    (void)posix_spawn(&processId, killallPath, NULL, NULL, args, environ);
}

%hook ICThisDevice
+ (void)respring {
    // Keep the existing SpringBoard-only path for iCleaner addons/preferences.
    ICOnlyRestartSpringBoard();
}
%end

%hook UIDevice
- (void)rebuildUICacheAndRespring {
    // Clean-completion uses this method. Avoid the extra uicache step.
    // This also suppresses explicit "Rebuild UICache and Respring" inside iCleaner.
    ICOnlyRestartSpringBoard();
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
