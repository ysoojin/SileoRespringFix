// iCleanerPro RootHide 0.2.3~cleanup1 — experimental cleanup-flow respring shim.
// In iCleaner Pro 7.10.0, the cleanup-completion "Yes" action uses
// UIDevice's -rebuildUICacheAndRespring, which invokes uicache before
// eventually reaching the +[ICThisDevice respring] method fixed by v0.2.2.
// This test omits the uicache step to isolate whether it disrupts
// ClockChime / Immortalizer's hourglass.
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
        NSLog(@"[iCleanerPro RootHide] killall unavailable; original restart blocked");
        return;
    }
    char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
    pid_t processId = 0;
    int status = posix_spawn(&processId, killallPath, NULL, NULL, args, environ);
    NSLog(@"[iCleanerPro RootHide] SpringBoard-only spawn status=%d", status);
}

%hook ICThisDevice
+ (void)respring {
    // Keep the 0.2.2 path for iCleaner addons/preferences.
    ICOnlyRestartSpringBoard();
}
%end

%hook UIDevice
- (void)rebuildUICacheAndRespring {
    // Special cleanup-completion action uses this method; skip uicache,
    // which is not needed for a plain SpringBoard restart and may interfere
    // with Immortalizer. Does also affect an explicit "Rebuild UICache and
    // Respring" command inside iCleaner; this is a limited diagnostic test.
    NSLog(@"[iCleanerPro RootHide] intercepted rebuildUICacheAndRespring");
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
