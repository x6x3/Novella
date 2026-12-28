#import <UIKit/UIKit.h>
#import <objc/runtime.h>

@interface PSListController : UIViewController {
    NSArray *_specifiers;
}
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name target:(id)target;
- (NSArray *)specifiers;
@end

@interface NovellaRootListController : PSListController
@end
