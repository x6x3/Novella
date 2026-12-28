#import "overlay.h"

static const char *kfb = "nvfb";
static const char *kgs = "nvgs";

static NSArray *rows(void) {
    return @[
        @[@"on", @"Enable"],
        @[@"tx", @"Transactions"],
        @[@"rc", @"Receipts"],
        @[@"ob", @"Observer"],
        @[@"dl", @"Sideloaded"],
        @[@"pz", @"Zero Price"],
        @[@"ur", @"URL Intercept"],
        @[@"st", @"Stealth"],
        @[@"ex", @"Extra SDKs"]
    ];
}

static UIColor *acc(void) { return [UIColor colorWithRed:0.80 green:0.63 blue:0.87 alpha:1]; }

@interface NVPanel : UIView <UIGestureRecognizerDelegate>
@property (nonatomic) UIView *cd;
@property (nonatomic) UILabel *tt;
@property (nonatomic) UILabel *sb;
@property (nonatomic) UIScrollView *sc;
@property (nonatomic) UIButton *ap;
@property (nonatomic) UIButton *cl;
@property (nonatomic) UILabel *ft;
@property (nonatomic) BOOL dty;
- (void)tgl;
@end

@implementation NVPanel
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (!self) return nil;
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.55];
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.alpha = 0;
    self.hidden = YES;
    _cd = [UIView new];
    _cd.backgroundColor = [UIColor colorWithRed:0.09 green:0.09 blue:0.11 alpha:0.97];
    _cd.layer.cornerRadius = 22;
    _cd.layer.masksToBounds = YES;
    [self addSubview:_cd];
    _tt = [UILabel new];
    _tt.text = @"Novella";
    _tt.textColor = [UIColor whiteColor];
    _tt.font = [UIFont systemFontOfSize:24 weight:UIFontWeightBold];
    _tt.textAlignment = NSTextAlignmentCenter;
    [_cd addSubview:_tt];
    _sb = [UILabel new];
    _sb.text = @"by x6x3";
    _sb.textColor = [UIColor colorWithWhite:1 alpha:0.5];
    _sb.font = [UIFont systemFontOfSize:13];
    _sb.textAlignment = NSTextAlignmentCenter;
    [_cd addSubview:_sb];
    _sc = [UIScrollView new];
    _sc.alwaysBounceVertical = YES;
    [_cd addSubview:_sc];
    int i = 0;
    for (NSArray *r in rows()) {
        UIView *rw = [UIView new];
        rw.tag = 100 + i;
        rw.backgroundColor = [UIColor colorWithWhite:1 alpha:0.06];
        rw.layer.cornerRadius = 12;
        UILabel *lb = [UILabel new];
        lb.text = r[1];
        lb.textColor = [UIColor whiteColor];
        lb.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        lb.tag = 1;
        [rw addSubview:lb];
        UISwitch *sw = [UISwitch new];
        sw.onTintColor = acc();
        sw.on = novella_pref(r[0]);
        sw.accessibilityIdentifier = r[0];
        [sw addTarget:self action:@selector(chg:) forControlEvents:UIControlEventValueChanged];
        sw.tag = 2;
        [rw addSubview:sw];
        [_sc addSubview:rw];
        i++;
    }
    _ap = [UIButton buttonWithType:UIButtonTypeSystem];
    [_ap setTitle:@"Apply and Restart App" forState:UIControlStateNormal];
    [_ap setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    _ap.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _ap.backgroundColor = acc();
    _ap.layer.cornerRadius = 13;
    [_ap addTarget:self action:@selector(app) forControlEvents:UIControlEventTouchUpInside];
    [_cd addSubview:_ap];
    _cl = [UIButton buttonWithType:UIButtonTypeSystem];
    [_cl setTitle:@"Close" forState:UIControlStateNormal];
    [_cl setTitleColor:[UIColor colorWithWhite:1 alpha:0.7] forState:UIControlStateNormal];
    _cl.titleLabel.font = [UIFont systemFontOfSize:15];
    [_cl addTarget:self action:@selector(tgl) forControlEvents:UIControlEventTouchUpInside];
    [_cd addSubview:_cl];
    _ft = [UILabel new];
    _ft.text = @"by x6x3, forked from Paisseon\nBig Love to Paisseon <3";
    _ft.numberOfLines = 2;
    _ft.textColor = [UIColor colorWithWhite:1 alpha:0.4];
    _ft.font = [UIFont systemFontOfSize:11];
    _ft.textAlignment = NSTextAlignmentCenter;
    [_cd addSubview:_ft];
    UITapGestureRecognizer *tp = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tgl)];
    tp.delegate = self;
    [self addGestureRecognizer:tp];
    return self;
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)t {
    return ![t.view isDescendantOfView:_cd];
}
- (void)chg:(UISwitch *)s {
    novella_setpref(s.accessibilityIdentifier, s.on);
    _dty = YES;
    [_ap setTitle:@"Apply and Restart App" forState:UIControlStateNormal];
    _ap.alpha = 1;
}
- (void)app {
    [[NSUserDefaults standardUserDefaults] synchronize];
    exit(0);
}
- (void)tgl {
    if (self.hidden) {
        self.hidden = NO;
        [self.superview bringSubviewToFront:self];
        [UIView animateWithDuration:0.2 animations:^{ self.alpha = 1; }];
    } else {
        [UIView animateWithDuration:0.2 animations:^{ self.alpha = 0; } completion:^(BOOL f) { self.hidden = YES; }];
    }
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat W = self.bounds.size.width, H = self.bounds.size.height;
    CGFloat cw = MIN(340, W - 32), ch = MIN(560, H - 80);
    _cd.frame = CGRectMake((W - cw) / 2, (H - ch) / 2, cw, ch);
    _tt.frame = CGRectMake(0, 16, cw, 30);
    _sb.frame = CGRectMake(0, 46, cw, 18);
    CGFloat bt = 14 + 48 + 30 + 36 + 10;
    _sc.frame = CGRectMake(0, 74, cw, ch - 74 - bt);
    CGFloat y = 0;
    for (UIView *rw in _sc.subviews) {
        if (rw.tag < 100) continue;
        rw.frame = CGRectMake(16, y, cw - 32, 46);
        UIView *lb = [rw viewWithTag:1];
        lb.frame = CGRectMake(14, 0, cw - 120, 46);
        UIView *sw = [rw viewWithTag:2];
        sw.center = CGPointMake(rw.bounds.size.width - 14 - sw.bounds.size.width / 2, 23);
        y += 54;
    }
    _sc.contentSize = CGSizeMake(cw, y + 4);
    _ap.frame = CGRectMake(16, ch - bt + 8, cw - 32, 46);
    _cl.frame = CGRectMake(16, ch - bt + 8 + 48, cw - 32, 28);
    _ft.frame = CGRectMake(16, ch - 42, cw - 32, 32);
}
@end

@interface NVFab : UIView
@property (nonatomic, weak) NVPanel *pn;
@end

@implementation NVFab
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (!self) return nil;
    self.backgroundColor = acc();
    self.layer.cornerRadius = f.size.width / 2;
    self.layer.shadowColor = [UIColor blackColor].CGColor;
    self.layer.shadowOpacity = 0.35;
    self.layer.shadowRadius = 5;
    self.layer.shadowOffset = CGSizeMake(0, 2);
    UILabel *l = [[UILabel alloc] initWithFrame:self.bounds];
    l.text = @"N";
    l.textAlignment = NSTextAlignmentCenter;
    l.textColor = [UIColor blackColor];
    l.font = [UIFont systemFontOfSize:20 weight:UIFontWeightHeavy];
    [self addSubview:l];
    [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tp)]];
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(mv:)]];
    return self;
}
- (void)tp { [_pn tgl]; }
- (void)mv:(UIPanGestureRecognizer *)g {
    UIView *sv = self.superview;
    if (!sv) return;
    CGPoint p = [g locationInView:sv];
    CGFloat m = self.bounds.size.width / 2;
    p.x = MAX(m, MIN(sv.bounds.size.width - m, p.x));
    p.y = MAX(m + 20, MIN(sv.bounds.size.height - m, p.y));
    self.center = p;
}
@end

@interface NVGest : NSObject <UIGestureRecognizerDelegate>
@property (nonatomic, weak) NVPanel *pn;
+ (instancetype)sh;
- (void)tp;
@end

@implementation NVGest
+ (instancetype)sh {
    static NVGest *g;
    static dispatch_once_t o;
    dispatch_once(&o, ^{ g = [NVGest new]; });
    return g;
}
- (void)tp { [_pn tgl]; }
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b { return YES; }
@end

static __weak UIWindow *cur;
static NVPanel *pnl;
static NVFab *fab;

static BOOL okw(UIWindow *w) {
    if (!w || w.hidden || w.bounds.size.width < 100) return NO;
    NSString *n = NSStringFromClass([w class]);
    if ([n hasPrefix:@"UIText"] || [n hasPrefix:@"UIRemote"] || [n hasPrefix:@"_UI"] || [n containsString:@"Keyboard"]) return NO;
    return w.windowLevel <= UIWindowLevelNormal + 1;
}

static void att(UIWindow *w) {
    if (!okw(w)) return;
    if (!pnl) {
        pnl = [[NVPanel alloc] initWithFrame:w.bounds];
        fab = [[NVFab alloc] initWithFrame:CGRectMake(w.bounds.size.width - 56, w.bounds.size.height * 0.4, 44, 44)];
        fab.pn = pnl;
        NVGest.sh.pn = pnl;
    }
    if (cur != w) {
        [pnl removeFromSuperview];
        [fab removeFromSuperview];
        pnl.frame = w.bounds;
        [w addSubview:pnl];
        [w addSubview:fab];
        cur = w;
    }
    if (!objc_getAssociatedObject(w, kgs)) {
        UITapGestureRecognizer *g = [[UITapGestureRecognizer alloc] initWithTarget:NVGest.sh action:@selector(tp)];
        g.numberOfTouchesRequired = 3;
        g.cancelsTouchesInView = NO;
        g.delegate = NVGest.sh;
        [w addGestureRecognizer:g];
        objc_setAssociatedObject(w, kgs, g, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    objc_setAssociatedObject(w, kfb, fab, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (fab.superview == w) {
        [w bringSubviewToFront:fab];
        [w bringSubviewToFront:pnl];
        [w bringSubviewToFront:fab];
    }
}

static void (*obk)(id, SEL);

static void nbk(id s, SEL c) {
    if (obk) obk(s, c);
    UIWindow *w = s;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (w.isKeyWindow) att(w);
    });
}

void novella_overlay_init(void) {
    Method m = class_getInstanceMethod([UIWindow class], @selector(becomeKeyWindow));
    if (!m) return;
    obk = (void (*)(id, SEL))method_getImplementation(m);
    method_setImplementation(m, (IMP)nbk);
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSTimer scheduledTimerWithTimeInterval:3 repeats:YES block:^(NSTimer *t) {
            UIWindow *w = cur;
            if (w && fab.superview == w) {
                [w bringSubviewToFront:pnl];
                [w bringSubviewToFront:fab];
                pnl.frame = w.bounds;
            }
        }];
    });
    novella_log(@"ov: ok");
}
