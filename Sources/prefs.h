#import <UIKit/UIKit.h>
#import <objc/runtime.h>

@interface PSSpecifier : NSObject
+ (instancetype)preferenceSpecifierNamed:(NSString *)n target:(id)t set:(SEL)s get:(SEL)g detail:(Class)d cell:(long long)c edit:(Class)e;
+ (instancetype)groupSpecifierWithName:(NSString *)n;
+ (instancetype)emptyGroupSpecifier;
- (void)setProperty:(id)v forKey:(NSString *)k;
- (id)propertyForKey:(NSString *)k;
- (void)setButtonAction:(SEL)a;
@end

@interface PSListController : UIViewController {
    NSArray *_specifiers;
}
- (NSArray *)specifiers;
- (void)reloadSpecifiers;
@end

@interface NovellaRootListController : PSListController
@property (nonatomic) NSArray *apps;
@end
