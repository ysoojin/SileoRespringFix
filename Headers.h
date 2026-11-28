@import UIKit;
#import <spawn.h>
#import <roothide.h>

@interface DownloadsTableViewController : UIViewController
@end

@interface DownloadConfirmButton : UIButton
@end

void respring() {
	extern char **environ;
	pid_t pid;

	// RootHide's jailbreak root is randomized. Resolve the path at runtime.
	const char *killallPath = jbroot("/usr/bin/killall");

	const char *args_sb[] = {"killall", "SpringBoard", NULL};
	posix_spawn(&pid, killallPath, NULL, NULL, (char *const *)args_sb, environ);

	const char *args_sileo[] = {"killall", "Sileo", NULL};
	posix_spawn(&pid, killallPath, NULL, NULL, (char *const *)args_sileo, environ);
}
