#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <dlfcn.h>
#import <mach-o/dyld.h>
#import <sys/sysctl.h>
#import <mach/mach.h>
#define NVL "1.0.0b-fork.1"
void nvl(NSString *f, ...) NS_FORMAT_FUNCTION(1, 2);
NSString *nvg(void);
BOOL nvp(NSString *k);
void nvs(NSString *k, BOOL v);
void nva(NSString *bid);
void nvr(NSString *bid);
NSDictionary *rco(NSString *pid);
NSDictionary *rcn(NSString *pid);
NSData *rcv(NSString *pid);
