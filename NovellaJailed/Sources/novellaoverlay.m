#import "novella.h"

static NSArray *novella_rows(void) {
    return @[
        @[@"Enable", @"on"],
        @[@"Transactions", @"tx"],
        @[@"Receipts", @"rc"],
        @[@"Observer", @"ob"],
        @[@"Sideloaded", @"dl"],
        @[@"Zero Price", @"pz"],
        @[@"URL Intercept", @"ur"],
        @[@"Stealth", @"st"],
        @[@"Global Injection", @"gl"],
    ];
}

@interface NovellaOverlayController : UITableViewController
@end

@implementation NovellaOverlayController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Novella";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(novellaDismiss)];
}

- (void)novellaDismiss {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)novellaToggle:(UISwitch *)sender {
    NSString *key = novella_rows()[sender.tag][1];
    novella_setpref(key, sender.isOn);
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return novella_rows().count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    NSArray *row = novella_rows()[indexPath.row];
    cell.textLabel.text = row[0];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    UISwitch *toggle = [UISwitch new];
    toggle.on = novella_pref(row[1]);
    toggle.tag = indexPath.row;
    [toggle addTarget:self action:@selector(novellaToggle:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = toggle;
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"Optimized by x6x3, Big Love to Paisseon <3\nChanges apply the next time the app is launched.";
}

@end

@interface NovellaGestureTarget : NSObject
+ (instancetype)shared;
- (void)novellaHandle:(UITapGestureRecognizer *)recognizer;
@end

@implementation NovellaGestureTarget

+ (instancetype)shared {
    static NovellaGestureTarget *instance;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ instance = [NovellaGestureTarget new]; });
    return instance;
}

- (void)novellaHandle:(UITapGestureRecognizer *)recognizer {
    if (recognizer.state != UIGestureRecognizerStateRecognized) return;
    UIViewController *top = recognizer.view.window.rootViewController;
    while (top.presentedViewController) top = top.presentedViewController;
    if ([top isKindOfClass:[UINavigationController class]] &&
        [[(UINavigationController *)top topViewController] isKindOfClass:[NovellaOverlayController class]]) return;
    NovellaOverlayController *content = [[NovellaOverlayController alloc] initWithStyle:UITableViewStyleInsetGrouped];
    UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:content];
    [top presentViewController:navigation animated:YES completion:nil];
}

@end

static void novella_attach(UIWindow *window) {
    for (UIGestureRecognizer *existing in window.gestureRecognizers) if ([existing.name isEqualToString:@"novella"]) return;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:[NovellaGestureTarget shared] action:@selector(novellaHandle:)];
    tap.numberOfTouchesRequired = 3;
    tap.cancelsTouchesInView = NO;
    tap.name = @"novella";
    [window addGestureRecognizer:tap];
}

__attribute__((constructor))
static void novella_overlay_init(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            for (UIWindow *window in [(UIWindowScene *)scene windows]) novella_attach(window);
        }
    }];
}
