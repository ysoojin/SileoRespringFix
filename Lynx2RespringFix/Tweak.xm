// Lynx2RespringFix 0.6.3 — targeted Lynx 2.5.4 RootHide respring shim.
// 0.5 diagnostic proved Apply -> Confirm invokes -[LynxRootListController respring].
// Replace only that method with the SpringBoard-only respring used in the
// working SileoRespringFix and iCleanerProRespringFix patches.
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>
#import <spawn.h>
#import <roothide.h>
#import <string.h>
#import <unistd.h>
#import <dispatch/dispatch.h>

extern char **environ;
static BOOL sHookInstalled = NO;
static BOOL sRespringScheduled = NO;

static BOOL IsSettings(void) {
    return [[[NSBundle mainBundle] bundleIdentifier]
            isEqualToString:@"com.apple.Preferences"];
}

static BOOL SpringBoardOnlyRespring(void) {
    const char *killall = jbroot("/usr/bin/killall");
    if (!killall || access(killall, X_OK) != 0) {
        NSLog(@"[Lynx2RespringFix] killall unavailable; refusing original respring");
        return NO;
    }

    pid_t child = 0;
    char *const argv[] = {(char *)"killall", (char *)"SpringBoard", NULL};
    int status = posix_spawn(&child, killall, NULL, NULL, argv, environ);
    NSLog(@"[Lynx2RespringFix] SpringBoard-only respring spawn status=%d", status);
    // Deliberately do not use Lynx's original respring as a fallback.
    return status == 0;
}

static void ReplacementRespring(id self, SEL _cmd) {
    NSLog(@"[Lynx2RespringFix] intercepted -[LynxRootListController respring]");
    // Original Lynx method schedules its own respring approximately one second
    // later; give preferences/UI changes time to settle before restarting.
    if (sRespringScheduled) return;
    sRespringScheduled = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC),
        dispatch_get_main_queue(), ^{
            (void)SpringBoardOnlyRespring();
            // Release the request guard even when killall was successfully
            // launched: Settings can survive a SpringBoard-only restart.
            // A permanent guard made later Lynx Apply operations do nothing.
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC),
                dispatch_get_main_queue(), ^{
                    sRespringScheduled = NO;
                });
        });
}

static BOOL InstallHook(void) {
    if (!IsSettings()) return NO;
    if (sHookInstalled) return YES;
    Class cls = objc_lookUpClass("LynxRootListController");
    if (!cls) return NO;
    Method method = class_getInstanceMethod(cls, @selector(respring));
    if (!method) return NO;

    const char *encoding = method_getTypeEncoding(method);
    if (!encoding || encoding[0] != 'v') {
        NSLog(@"[Lynx2RespringFix] respring signature changed; no hook installed");
        return NO;
    }

    method_setImplementation(method, (IMP)ReplacementRespring);
    sHookInstalled = method_getImplementation(method) == (IMP)ReplacementRespring;
    NSLog(@"[Lynx2RespringFix] method hook installed=%d", (int)sHookInstalled);
    return sHookInstalled;
}

static void OnLynxBundleImage(const struct mach_header *header, intptr_t slide) {
    Dl_info info = {0};
    if (!dladdr(header, &info) || !info.dli_fname ||
        !strstr(info.dli_fname, "lynxprefs.bundle/lynxprefs")) return;
    dispatch_async(dispatch_get_main_queue(), ^{ InstallHook(); });
}

%hook NSBundle
- (BOOL)load {
    BOOL loaded = %orig;
    if (loaded && [[self bundleIdentifier] isEqualToString:@"com.mtac.lynxprefs"])
        InstallHook();
    return loaded;
}
- (Class)principalClass {
    Class klass = %orig;
    if ([[self bundleIdentifier] isEqualToString:@"com.mtac.lynxprefs"])
        InstallHook();
    return klass;
}
%end

// Retain the proven 0.5 diagnostic's late-loading entry points.
%hook UIViewController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    if (!IsSettings()) return;
    if ([NSStringFromClass([self class]) isEqualToString:@"LynxRootListController"])
        InstallHook();
}
%end

%hook UINavigationController
- (void)pushViewController:(UIViewController *)controller animated:(BOOL)animated {
    %orig;
    if (!IsSettings()) return;
    if ([NSStringFromClass([controller class]) isEqualToString:@"LynxRootListController"])
        InstallHook();
}
%end

%ctor {
    @autoreleasepool {
        if (!IsSettings()) return;
        NSLog(@"[Lynx2RespringFix] 0.6.3 loaded into Settings");
        _dyld_register_func_for_add_image(OnLynxBundleImage);
        dispatch_async(dispatch_get_main_queue(), ^{ InstallHook(); });
    }
}
