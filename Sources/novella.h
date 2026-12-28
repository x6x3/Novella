#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <dlfcn.h>
#import <mach-o/dyld.h>
#import <sys/sysctl.h>
#import <mach/mach.h>
#define NOVELLA "1.0.0b-fork.6"
void novella_log(NSString *f, ...) NS_FORMAT_FUNCTION(1, 2);
NSString *novella_getlog(void);
BOOL novella_pref(NSString *k);
void novella_setpref(NSString *k, BOOL v);
BOOL novella_wl_mode(void);
BOOL novella_wl_has(NSString *bid);
void novella_wl_set(NSString *bid, BOOL on);
void novella_overlay_init(void);
NSDictionary *rco(NSString *pid);
NSDictionary *rcn(NSString *pid);
NSData *rcv(NSString *pid);
