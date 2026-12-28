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

static const char *_nv_ico = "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";

static UIImage *_nv_logo(void) {
    static UIImage *im;
    static dispatch_once_t o;
    dispatch_once(&o, ^{
        NSData *d = [[NSData alloc] initWithBase64EncodedString:@(_nv_ico) options:0];
        if (d) im = [UIImage imageWithData:d scale:2];
    });
    return im;
}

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

    UIScrollView *sv = [UIScrollView new];
    sv.showsVerticalScrollIndicator = YES;
    sv.showsHorizontalScrollIndicator = NO;
    sv.bounces = YES;
    [_card addSubview:sv];

    UILabel *tt = [UILabel new];
    tt.text = @"Novella";
    tt.textColor = [UIColor whiteColor];
    tt.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBold];
    tt.textAlignment = NSTextAlignmentCenter;
    tt.frame = CGRectMake(0, y, cw, 26);
    [sv addSubview:tt];
    y += 26;

    UILabel *ver = [UILabel new];
    ver.text = @"v" NOVELLA;
    ver.textColor = [UIColor colorWithWhite:1 alpha:0.4];
    ver.font = [UIFont systemFontOfSize:12];
    ver.textAlignment = NSTextAlignmentCenter;
    ver.frame = CGRectMake(0, y, cw, 16);
    [sv addSubview:ver];
    y += 24;

    UIView *sep1 = [UIView new];
    sep1.backgroundColor = [UIColor colorWithWhite:1 alpha:0.08];
    sep1.frame = CGRectMake(16, y, cw - 32, 1);
    [sv addSubview:sep1];
    y += 13;

    NSMutableArray *rws = [_nv_rows() mutableCopy];
    if (novella_wl_mode()) [rws insertObject:@[@"wl", @"This App"] atIndex:0];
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
        sw.on = [r[0] isEqualToString:@"wl"] ? novella_wl_has([[NSBundle mainBundle] bundleIdentifier]) : novella_pref(r[0]);
        sw.accessibilityIdentifier = r[0];
        [sw addTarget:self action:@selector(chg:) forControlEvents:UIControlEventValueChanged];
        CGFloat sww = sw.bounds.size.width;
        sw.frame = CGRectMake(cw - 32 - sww, (44 - sw.bounds.size.height) / 2, sww, sw.bounds.size.height);
        [row addSubview:sw];

        [sv addSubview:row];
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
    [sv addSubview:ap];
    y += 54;

    UIView *sep2 = [UIView new];
    sep2.backgroundColor = [UIColor colorWithWhite:1 alpha:0.08];
    sep2.frame = CGRectMake(16, y, cw - 32, 1);
    [sv addSubview:sep2];
    y += 13;

    NVCreditRow *dev = [[NVCreditRow alloc] initWithFrame:CGRectMake(16, y, cw - 32, 44)
        role:@"Developer" name:_nv_dev()
        avatarURL:[NSString stringWithFormat:@"%@.png", _nv_devurl()]
        link:_nv_devurl()];
    [sv addSubview:dev];
    y += 48;

    NVCreditRow *con = [[NVCreditRow alloc] initWithFrame:CGRectMake(16, y, cw - 32, 44)
        role:@"Contributor" name:_nv_con()
        avatarURL:[NSString stringWithFormat:@"%@.png", _nv_conurl()]
        link:_nv_conurl()];
    [sv addSubview:con];
    y += 52;

    UILabel *love = [UILabel new];
    love.text = [NSString stringWithFormat:@"%@ <3", _nv_love()];
    love.textColor = [UIColor colorWithWhite:1 alpha:0.3];
    love.font = [UIFont systemFontOfSize:11];
    love.textAlignment = NSTextAlignmentCenter;
    love.frame = CGRectMake(0, y, cw, 16);
    [sv addSubview:love];
    y += 24;

    sv.contentSize = CGSizeMake(cw, y);
    CGFloat H = self.bounds.size.height;
    CGFloat ch = MIN(y, H - 60);
    sv.frame = CGRectMake(0, 0, cw, ch);
    _card.frame = CGRectMake((W - cw) / 2, H, cw, ch);
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)t {
    return ![t.view isDescendantOfView:_card];
}

- (void)bgTap:(UITapGestureRecognizer *)g { [self tgl]; }

- (void)chg:(UISwitch *)s {
    if ([s.accessibilityIdentifier isEqualToString:@"wl"]) novella_wl_set([[NSBundle mainBundle] bundleIdentifier], s.on);
    else novella_setpref(s.accessibilityIdentifier, s.on);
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

static UIImage *_nv_star_img(CGFloat sz) {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(sz, sz), NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat cx = sz / 2, cy = sz / 2, r = sz * 0.42, ri = sz * 0.12;
    UIBezierPath *p = [UIBezierPath bezierPath];
    for (int i = 0; i < 8; i++) {
        CGFloat a = (i * M_PI / 4) - M_PI / 2;
        CGFloat cr = (i % 2 == 0) ? r : ri;
        CGPoint pt = CGPointMake(cx + cr * cos(a), cy + cr * sin(a));
        i == 0 ? [p moveToPoint:pt] : [p addLineToPoint:pt];
    }
    [p closePath];
    [[UIColor colorWithRed:0.72 green:0.55 blue:0.92 alpha:0.9] setFill];
    [p fill];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

@implementation NVFab
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    if (!self) return nil;
    self.backgroundColor = [UIColor clearColor];
    self.layer.shadowColor = [UIColor colorWithRed:0.72 green:0.55 blue:0.92 alpha:1].CGColor;
    self.layer.shadowOpacity = 0.6;
    self.layer.shadowRadius = 8;
    self.layer.shadowOffset = CGSizeMake(0, 2);
    UIImageView *l = [[UIImageView alloc] initWithFrame:self.bounds];
    l.image = _nv_star_img(f.size.width);
    l.contentMode = UIViewContentModeScaleAspectFit;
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
