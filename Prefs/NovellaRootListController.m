#import "NovellaRootListController.h"

@implementation NovellaRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (UIView *)novellaHeaderView {
    NSBundle *bundle = [NSBundle bundleForClass:[self class]];
    UIImage *icon = [UIImage imageWithContentsOfFile:[bundle pathForResource:@"icon@3x" ofType:@"png"]];
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 140)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UIImageView *iconView = [[UIImageView alloc] initWithImage:icon];
    iconView.frame = CGRectMake(0, 16, 60, 60);
    iconView.layer.cornerRadius = 13;
    iconView.layer.masksToBounds = YES;
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    iconView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    [header addSubview:iconView];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 84, 0, 34)];
    title.text = @"Novella";
    title.font = [UIFont systemFontOfSize:28 weight:UIFontWeightBold];
    title.textAlignment = NSTextAlignmentCenter;
    title.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [header addSubview:title];

    return header;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    UITableView *table = [self valueForKey:@"table"];
    UIView *header = [self novellaHeaderView];
    header.frame = CGRectMake(0, 0, table.bounds.size.width, 140);
    table.tableHeaderView = header;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UITableView *table = [self valueForKey:@"table"];
    UIView *header = table.tableHeaderView;
    if (!header) return;
    CGFloat width = table.bounds.size.width;
    for (UIView *view in header.subviews) {
        CGRect frame = view.frame;
        frame.size.width = [view isKindOfClass:[UIImageView class]] ? 60 : width;
        frame.origin.x = [view isKindOfClass:[UIImageView class]] ? (width - 60) / 2 : 0;
        view.frame = frame;
    }
}

@end
