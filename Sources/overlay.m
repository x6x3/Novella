#import "overlay.h"

static const char *kfb = "nvfb";
static const char *kgs = "nvgs";

static NSString *_nv_d(NSString *b) {
    NSData *d = [[NSData alloc] initWithBase64EncodedString:b options:0];
    if (!d) return b;
    NSMutableData *r = [d mutableCopy];
    uint8_t *p = r.mutableBytes;
    for (NSUInteger i = 0; i < r.length; i++) p[i] ^= 0x5A;
    return [[NSString alloc] initWithData:r encoding:NSUTF8StringEncoding] ?: b;
}

static NSString *_nv_dev(void) { return _nv_d(@"CjszKSk/NTQ="); }
static NSString *_nv_con(void) { return _nv_d(@"ImwiaQ=="); }
static NSString *_nv_devurl(void) { return _nv_d(@"Mi4uKilgdXU9My4yLzh0OTU3dQo7MykpPzU0"); }
static NSString *_nv_conurl(void) { return _nv_d(@"Mi4uKilgdXU9My4yLzh0OTU3dSJsImk="); }
static NSString *_nv_love(void) { return _nv_d(@"GDM9ehY1LD96LjV6CjszKSk/NTQ="); }

static NSArray *_nv_rows(void) {
    return @[
        @[@"on", @"Enable"],
        @[@"rc", @"Receipts"],
        @[@"ob", @"Observer"],
        @[@"st", @"Stealth"],
        @[@"pz", @"Zero Price"],
        @[@"ex", @"Extra SDKs"]
    ];
}

static UIColor *_nv_p1(void) { return [UIColor colorWithRed:0.482 green:0.184 blue:0.745 alpha:1]; }
static UIColor *_nv_p2(void) { return [UIColor colorWithRed:0.357 green:0.114 blue:0.600 alpha:1]; }

static CAGradientLayer *_nv_grad(CGRect f) {
    CAGradientLayer *g = [CAGradientLayer layer];
    g.colors = @[(id)_nv_p1().CGColor, (id)_nv_p2().CGColor];
    g.startPoint = CGPointMake(0, 0);
    g.endPoint = CGPointMake(1, 1);
    g.frame = f;
    return g;
}

@interface NVAvatar : UIView
@property (nonatomic) UIImageView *iv;
@property (nonatomic) UILabel *fl;
@end

@implementation NVAvatar
- (instancetype)initWithFrame:(CGRect)f letter:(NSString *)l url:(NSString *)u {
    self = [super initWithFrame:f];
    if (!self) return nil;
    self.layer.cornerRadius = f.size.width / 2;
    self.clipsToBounds = YES;
    self.backgroundColor = _nv_p2();
    _fl = [[UILabel alloc] initWithFrame:self.bounds];
    _fl.text = l;
    _fl.textColor = [UIColor whiteColor];
    _fl.font = [UIFont systemFontOfSize:f.size.width * 0.45 weight:UIFontWeightBold];
    _fl.textAlignment = NSTextAlignmentCenter;
    [self addSubview:_fl];
    _iv = [[UIImageView alloc] initWithFrame:self.bounds];
    _iv.contentMode = UIViewContentModeScaleAspectFill;
    _iv.alpha = 0;
    [self addSubview:_iv];
    if (u) {
        NSURL *nu = [NSURL URLWithString:u];
        if (nu) {
            [[NSURLSession.sharedSession dataTaskWithURL:nu completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {
                if (!d) return;
                UIImage *img = [UIImage imageWithData:d];
                if (!img) return;
                dispatch_async(dispatch_get_main_queue(), ^{
                    self->_iv.image = img;
                    [UIView animateWithDuration:0.2 animations:^{ self->_iv.alpha = 1; }];
                });
            }] resume];
        }
    }
    return self;
}
@end

@interface NVCreditRow : UIView
@property (nonatomic) NSString *url;
@end

@implementation NVCreditRow
- (instancetype)initWithFrame:(CGRect)f role:(NSString *)r name:(NSString *)n avatarURL:(NSString *)au link:(NSString *)lk {
    self = [super initWithFrame:f];
    if (!self) return nil;
    _url = lk;
    NVAvatar *av = [[NVAvatar alloc] initWithFrame:CGRectMake(0, (f.size.height - 32) / 2, 32, 32) letter:[n substringToIndex:1] url:au];
    [self addSubview:av];
    UILabel *rl = [UILabel new];
    rl.text = r;
    rl.textColor = [UIColor colorWithWhite:1 alpha:0.5];
    rl.font = [UIFont systemFontOfSize:12];
    rl.frame = CGRectMake(42, 4, f.size.width - 42, 16);
    [self addSubview:rl];
    UILabel *nl = [UILabel new];
    nl.text = n;
    nl.textColor = [UIColor whiteColor];
    nl.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    nl.frame = CGRectMake(42, 20, f.size.width - 42, 20);
    [self addSubview:nl];
    UITapGestureRecognizer *tp = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(go)];
    [self addGestureRecognizer:tp];
    self.userInteractionEnabled = YES;
    return self;
}
- (void)go {
    NSURL *u = [NSURL URLWithString:_url];
    if (u) [[UIApplication sharedApplication] openURL:u options:@{} completionHandler:nil];
}
@end

@interface NVPanel : UIView <UIGestureRecognizerDelegate>
@property (nonatomic) UIVisualEffectView *bg;
@property (nonatomic) UIView *card;
@property (nonatomic) BOOL dty;
- (void)tgl;
@end

@implementation NVPanel
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (!self) return nil;
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.alpha = 0;
    self.hidden = YES;
    _bg = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
    _bg.frame = f;
    _bg.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:_bg];
    _card = [UIView new];
    _card.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:0.95];
    _card.layer.cornerRadius = 20;
    _card.clipsToBounds = YES;
    [self addSubview:_card];
    UITapGestureRecognizer *tp = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bgTap:)];
    tp.delegate = self;
    [_bg addGestureRecognizer:tp];
    return self;
}

- (void)buildCard {
    for (UIView *v in _card.subviews) [v removeFromSuperview];
    CGFloat W = self.bounds.size.width;
    CGFloat cw = MIN(320, W - 40);
    CGFloat y = 20;

    UILabel *tt = [UILabel new];
    tt.text = @"Novella";
    tt.textColor = [UIColor whiteColor];
    tt.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBold];
    tt.textAlignment = NSTextAlignmentCenter;
    tt.frame = CGRectMake(0, y, cw, 26);
    [_card addSubview:tt];
    y += 26;

    UILabel *ver = [UILabel new];
    ver.text = @"v" NOVELLA;
    ver.textColor = [UIColor colorWithWhite:1 alpha:0.4];
    ver.font = [UIFont systemFontOfSize:12];
    ver.textAlignment = NSTextAlignmentCenter;
    ver.frame = CGRectMake(0, y, cw, 16);
    [_card addSubview:ver];
    y += 24;

    UIView *sep1 = [UIView new];
    sep1.backgroundColor = [UIColor colorWithWhite:1 alpha:0.08];
    sep1.frame = CGRectMake(16, y, cw - 32, 1);
    [_card addSubview:sep1];
    y += 13;

    NSArray *rws = _nv_rows();
    for (NSArray *r in rws) {
        UIView *row = [UIView new];
        row.frame = CGRectMake(16, y, cw - 32, 44);

        UILabel *lb = [UILabel new];
        lb.text = r[1];
        lb.textColor = [UIColor whiteColor];
        lb.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        lb.frame = CGRectMake(0, 0, cw - 32 - 60, 44);
        [row addSubview:lb];

        UISwitch *sw = [UISwitch new];
        sw.onTintColor = _nv_p1();
        sw.on = novella_pref(r[0]);
        sw.accessibilityIdentifier = r[0];
        [sw addTarget:self action:@selector(chg:) forControlEvents:UIControlEventValueChanged];
        CGFloat sww = sw.bounds.size.width;
        sw.frame = CGRectMake(cw - 32 - sww, (44 - sw.bounds.size.height) / 2, sww, sw.bounds.size.height);
        [row addSubview:sw];

        [_card addSubview:row];
        y += 48;
    }
    y += 4;

    UIButton *ap = [UIButton buttonWithType:UIButtonTypeSystem];
    [ap setTitle:@"Apply" forState:UIControlStateNormal];
    [ap setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    ap.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    ap.layer.cornerRadius = 12;
    ap.clipsToBounds = YES;
    ap.frame = CGRectMake(16, y, cw - 32, 46);
    CAGradientLayer *gl = _nv_grad(CGRectMake(0, 0, cw - 32, 46));
    [ap.layer insertSublayer:gl atIndex:0];
    [ap addTarget:self action:@selector(app) forControlEvents:UIControlEventTouchUpInside];
    [_card addSubview:ap];
    y += 54;

    UIView *sep2 = [UIView new];
    sep2.backgroundColor = [UIColor colorWithWhite:1 alpha:0.08];
    sep2.frame = CGRectMake(16, y, cw - 32, 1);
    [_card addSubview:sep2];
    y += 13;

    NVCreditRow *dev = [[NVCreditRow alloc] initWithFrame:CGRectMake(16, y, cw - 32, 44)
        role:@"Developer" name:_nv_dev()
        avatarURL:[NSString stringWithFormat:@"%@.png", _nv_devurl()]
        link:_nv_devurl()];
    [_card addSubview:dev];
    y += 48;

    NVCreditRow *con = [[NVCreditRow alloc] initWithFrame:CGRectMake(16, y, cw - 32, 44)
        role:@"Contributor" name:_nv_con()
        avatarURL:[NSString stringWithFormat:@"%@.png", _nv_conurl()]
        link:_nv_conurl()];
    [_card addSubview:con];
    y += 52;

    UILabel *love = [UILabel new];
    love.text = [NSString stringWithFormat:@"%@ <3", _nv_love()];
    love.textColor = [UIColor colorWithWhite:1 alpha:0.3];
    love.font = [UIFont systemFontOfSize:11];
    love.textAlignment = NSTextAlignmentCenter;
    love.frame = CGRectMake(0, y, cw, 16);
    [_card addSubview:love];
    y += 24;

    CGFloat H = self.bounds.size.height;
    CGFloat ch = MIN(y, H - 60);
    _card.frame = CGRectMake((W - cw) / 2, H, cw, ch);
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)t {
    return ![t.view isDescendantOfView:_card];
}

- (void)bgTap:(UITapGestureRecognizer *)g { [self tgl]; }

- (void)chg:(UISwitch *)s {
    novella_setpref(s.accessibilityIdentifier, s.on);
    _dty = YES;
}

- (void)app {
    [[NSUserDefaults standardUserDefaults] synchronize];
    exit(0);
}

- (void)tgl {
    if (self.hidden) {
        self.hidden = NO;
        [self.superview bringSubviewToFront:self];
        [self buildCard];
        CGFloat W = self.bounds.size.width;
        CGFloat cw = _card.bounds.size.width;
        CGFloat ch = _card.bounds.size.height;
        CGFloat H = self.bounds.size.height;
        _card.frame = CGRectMake((W - cw) / 2, H, cw, ch);
        self.alpha = 0;
        [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.85 initialSpringVelocity:0.5 options:0 animations:^{
            self.alpha = 1;
            self->_card.frame = CGRectMake((W - cw) / 2, (H - ch) / 2, cw, ch);
        } completion:nil];
    } else {
        CGFloat W = self.bounds.size.width;
        CGFloat cw = _card.bounds.size.width;
        CGFloat H = self.bounds.size.height;
        [UIView animateWithDuration:0.25 animations:^{
            self.alpha = 0;
            self->_card.frame = CGRectMake((W - cw) / 2, H, cw, self->_card.bounds.size.height);
        } completion:^(BOOL f) { self.hidden = YES; }];
    }
}
@end

@interface NVFab : UIView
@property (nonatomic, weak) NVPanel *pn;
@end

@implementation NVFab
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (!self) return nil;
    self.backgroundColor = [UIColor clearColor];
    self.layer.shadowColor = _nv_p1().CGColor;
    self.layer.shadowOpacity = 0.5;
    self.layer.shadowRadius = 10;
    self.layer.shadowOffset = CGSizeMake(0, 2);
    UILabel *l = [[UILabel alloc] initWithFrame:self.bounds];
    l.text = @"\u2726";
    l.textAlignment = NSTextAlignmentCenter;
    l.textColor = _nv_p1();
    l.font = [UIFont systemFontOfSize:28];
    l.tag = 99;
    [self addSubview:l];
    self.alpha = 0;
    self.transform = CGAffineTransformMakeScale(0.3, 0.3);
    [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tp)]];
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(mv:)]];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [UIView animateWithDuration:0.4 delay:0 usingSpringWithDamping:0.6 initialSpringVelocity:0.8 options:0 animations:^{
            self.alpha = 1;
            self.transform = CGAffineTransformIdentity;
        } completion:nil];
    });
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
