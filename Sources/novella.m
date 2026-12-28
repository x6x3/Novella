#import "novella.h"
#import <StoreKit/StoreKit.h>

#define RBS 512
static NSMutableArray *rbf;
static NSLock *rlk;

void novella_log(NSString *f, ...) {
    va_list a; va_start(a, f);
    NSString *s = [[NSString alloc] initWithFormat:f arguments:a];
    va_end(a);
    static dispatch_once_t ot;
    dispatch_once(&ot, ^{ rbf = [NSMutableArray new]; rlk = [NSLock new]; });
    [rlk lock];
    [rbf addObject:s];
    if (rbf.count > RBS) [rbf removeObjectAtIndex:0];
    [rlk unlock];
    NSLog(@"[Novella] %@", s);
}

NSString *novella_getlog(void) {
    if (!rbf) return @"";
    [rlk lock];
    NSString *r = [rbf componentsJoinedByString:@"\n"];
    [rlk unlock];
    return r;
}

static NSUserDefaults *prf(void) {
    static NSUserDefaults *d;
    static dispatch_once_t o;
    dispatch_once(&o, ^{ d = [[NSUserDefaults alloc] initWithSuiteName:@"com.novella.prefs"]; });
    return d;
}

static NSDictionary *gpl(void) {
    static NSDictionary *g;
    static dispatch_once_t o;
    dispatch_once(&o, ^{
        NSArray *ps = @[@"/var/jb/var/mobile/Library/Preferences/com.novella.prefs.plist",
                        @"/var/mobile/Library/Preferences/com.novella.prefs.plist",
                        @"/private/var/mobile/Library/Preferences/com.novella.prefs.plist"];
        for (NSString *p in ps) {
            NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:p];
            if (d) { g = d; break; }
        }
        if (!g) g = @{};
    });
    return g;
}

BOOL novella_pref(NSString *k) {
    id v = [prf() objectForKey:k];
    if (!v) v = gpl()[k];
    if (!v) return YES;
    return [v boolValue];
}

void novella_setpref(NSString *k, BOOL v) { [prf() setBool:v forKey:k]; [prf() synchronize]; }

static NSArray *wll(void) {
    id v = [prf() objectForKey:@"whitelist"];
    if (![v isKindOfClass:[NSArray class]]) v = gpl()[@"whitelist"];
    return [v isKindOfClass:[NSArray class]] ? v : @[];
}

BOOL novella_wl_mode(void) {
    id v = [prf() objectForKey:@"wm"];
    if (!v) v = gpl()[@"wm"];
    return v ? [v boolValue] : NO;
}

BOOL novella_wl_has(NSString *bid) {
    if (!bid) return NO;
    if ([wll() containsObject:bid]) return YES;
    NSDictionary *g = gpl();
    return [g[[@"app-" stringByAppendingString:bid]] boolValue];
}

void novella_wl_set(NSString *bid, BOOL on) {
    if (!bid) return;
    NSMutableArray *a = [wll() mutableCopy];
    if (on) { if (![a containsObject:bid]) [a addObject:bid]; }
    else [a removeObject:bid];
    [prf() setObject:a forKey:@"whitelist"];
    [prf() synchronize];
}

static BOOL sid(void) {
    if (!novella_wl_mode()) return YES;
    return novella_wl_has([[NSBundle mainBundle] bundleIdentifier]);
}

static const uint8_t SIG[] = {
    0x03,0x42,0xFB,0x17,0x13,0xCE,0x78,0xFD,0x08,0x3D,0xA8,0x30,0x13,0xE0,0xAE,0xC6,
    0x6D,0x4C,0xA5,0x57,0xFC,0x32,0x34,0xED,0xA3,0xEE,0xC5,0x0D,0xB4,0xCD,0x03,0xD1,
    0xF1,0x39,0x25,0x54,0xF9,0x7C,0xD0,0x42,0x4A,0x6E,0xAB,0x04,0xC8,0x0B,0xDB,0x1D,
    0x24,0xB0,0x9A,0xBC,0xAC,0x33,0x3E,0x37,0xD8,0x23,0xFF,0x1F,0x58,0x46,0xD1,0x7D,
    0x66,0xD3,0x3C,0x63,0xF3,0x1D,0xD5,0x4C,0xB6,0xEE,0x6B,0x5D,0x9F,0x0E,0x20,0x9B,
    0x10,0xFB,0xFA,0xC7,0x90,0xB1,0x98,0x38,0xEC,0x37,0xBE,0x37,0x2F,0x8F,0xB5,0x4C,
    0x9C,0x55,0x4D,0x09,0xE6,0x85,0x8D,0xCF,0xBF,0x53,0x27,0x4F,0x5B,0x6A,0xA6,0x22,
    0xAF,0x2B,0x81,0x1A,0x3E,0xE7,0xF1,0xDD,0x7D,0x82,0xD7,0x49,0x9F,0xF6,0xC1,0x27,
    0xAA,0xC5,0xE1,0x53,0xC5,0x84,0x63,0x0F,0xCB,0x6B,0x1A,0x4D,0xBD,0x8E,0x3F,0x43,
    0xA6,0x38,0xBB,0xD1,0xCE,0x90,0xA8,0x14,0x06,0x84,0xE8,0x04,0xA7,0x01,0xBD,0x68,
    0x96,0xC8,0xB9,0xA1,0xAF,0xA7,0xDF,0x6A,0xE4,0x3F,0x55,0x07,0xD4,0xC8,0x65,0x4D,
    0xDA,0x1D,0x2A,0x4C,0x92,0x2D,0x39,0x1A,0x3E,0x85,0x03,0x36,0x0D,0xD2,0x8D,0x41,
    0x75,0xD5,0xAE,0x3C,0x6C,0xB0,0xC1,0x6F,0xAD,0xAC,0x08,0xE1,0xAD,0x95,0xDE,0x01,
    0x12,0x6C,0x4A,0x9E,0xCB,0x48,0xED,0x4A,0x11,0xE7,0x28,0xDC,0x06,0xCD,0x37,0x03,
    0x2F,0xB4,0xD2,0x7F,0x8C,0xAC,0x29,0xFF,0x64,0xAE,0x45,0x81,0xFF,0x9A,0x6B,0x4E,
    0xC9,0xDD,0x6E,0xA3,0x8A,0x90,0x04,0xF5,0x17,0x84,0x8C,0x14,0x46,0x99,0xA0,0x18,
    0x24,0x00,0x00,0x05,0x80,0x30,0x82,0x05,0x7C,0x30,0x82,0x04,0x64,0xA0,0x03,0x02,
    0x01,0x02,0x02,0x08,0x0E,0xEB,0x57,0x87,0xE7,0x9E,0x09,0x8D,0x30,0x0D,0x06,0x09,
    0x2A,0x86,0x48,0x86,0xF7,0x0D,0x01,0x01,0x05,0x05,0x00,0x30,0x81,0x96,0x31,0x0B,
    0x30,0x09,0x06,0x03,0x55,0x04,0x06,0x13,0x02,0x55,0x53,0x31,0x13,0x30,0x11,0x06,
    0x03,0x55,0x04,0x0A,0x0C,0x0A,0x41,0x70,0x70,0x6C,0x65,0x20,0x49,0x6E,0x63,0x2E
};

NSDictionary *rco(NSString *pid) {
    NSString *bid = [[NSBundle mainBundle] bundleIdentifier] ?: @"com.app";
    int64_t now = (int64_t)([[NSDate date] timeIntervalSince1970] * 1000);
    NSString *nd = [NSString stringWithFormat:@"%@ Etc/GMT", [NSDate date]];
    int rid = arc4random_uniform(0x07151129);
    NSString *ver = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.0";
    NSString *vid = [[[UIDevice currentDevice] identifierForVendor] UUIDString] ?: [[NSUUID UUID] UUIDString];
    NSData *sd = [NSData dataWithBytes:SIG length:sizeof(SIG)];
    return @{
        @"signature": [sd base64EncodedStringWithOptions:0],
        @"purchase-info": @{
            @"app-item-id": @(rid).stringValue,
            @"bundle-id": bid,
            @"bvrs": ver,
            @"external-version-identifier": ver,
            @"item-id": @(rid).stringValue,
            @"original-purchase-date": nd,
            @"original-purchase-date-ms": @(now).stringValue,
            @"original-purchase-date-pst": nd,
            @"original-transaction-id": @(rid).stringValue,
            @"product-id": pid ?: @"com.app.product",
            @"purchase-date": nd,
            @"purchase-date-ms": @(now).stringValue,
            @"purchase-date-pst": nd,
            @"quantity": @"1",
            @"transaction-id": @(rid).stringValue,
            @"unique-identifier": @(rid).stringValue,
            @"unique-vendor-identifier": vid
        },
        @"pod": @"44",
        @"signing-status": @"0"
    };
}

NSDictionary *rcn(NSString *pid) {
    NSString *bid = [[NSBundle mainBundle] bundleIdentifier] ?: @"com.app";
    int64_t now = (int64_t)([[NSDate date] timeIntervalSince1970] * 1000);
    NSString *nd = [NSString stringWithFormat:@"%@ Etc/GMT", [NSDate date]];
    int64_t rid = arc4random_uniform(0x07151129);
    NSString *ver = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.0";
    int64_t exp = 0xf2a52380LL * 1000;
    NSString *ed = [NSString stringWithFormat:@"%@ Etc/GMT", [NSDate dateWithTimeIntervalSince1970:0xf2a52380]];
    NSDictionary *inf = @{
        @"quantity": @"1",
        @"product_id": pid ?: bid,
        @"transaction_id": @(rid).stringValue,
        @"original_transaction_id": @(rid).stringValue,
        @"purchase_date": nd,
        @"purchase_date_ms": @(now).stringValue,
        @"purchase_date_pst": nd,
        @"original_purchase_date": nd,
        @"original_purchase_date_ms": @(now).stringValue,
        @"original_purchase_date_pst": nd,
        @"expires_date": ed,
        @"expires_date_ms": @(exp).stringValue,
        @"expires_date_pst": ed,
        @"is_trial_period": @"false",
        @"is_in_intro_offer_period": @"false",
        @"in_app_ownership_type": @"PURCHASED",
        @"web_order_line_item_id": @(arc4random()).stringValue
    };
    return @{
        @"receipt_type": @"Production",
        @"adam_id": @(rid),
        @"app_item_id": @(rid),
        @"bundle_id": bid,
        @"application_version": ver,
        @"download_id": @(rid),
        @"version_external_identifier": @0,
        @"receipt_creation_date": nd,
        @"receipt_creation_date_ms": @(now).stringValue,
        @"receipt_creation_date_pst": nd,
        @"request_date": nd,
        @"request_date_ms": @(now).stringValue,
        @"request_date_pst": nd,
        @"original_purchase_date": nd,
        @"original_purchase_date_ms": @(now).stringValue,
        @"original_purchase_date_pst": nd,
        @"original_application_version": ver,
        @"in_app": @[inf]
    };
}

NSData *rcv(NSString *pid) {
    NSDictionary *rct = rcn(pid);
    NSData *rd = [NSJSONSerialization dataWithJSONObject:rct options:0 error:nil];
    NSString *b64 = [rd base64EncodedStringWithOptions:0];
    NSDictionary *ren = @{
        @"auto_renew_product_id": pid ?: @"",
        @"original_transaction_id": [[NSUUID UUID] UUIDString],
        @"product_id": pid ?: @"",
        @"auto_renew_status": @"1",
        @"expiration_intent": @"0"
    };
    NSDictionary *rsp = @{
        @"status": @0,
        @"environment": @"Production",
        @"receipt": rct,
        @"latest_receipt_info": rct[@"in_app"],
        @"latest_receipt": b64 ?: @"",
        @"pending_renewal_info": @[ren]
    };
    return [NSJSONSerialization dataWithJSONObject:rsp options:0 error:nil];
}

@interface NovellaObserver : NSObject <SKPaymentTransactionObserver>
@property (nonatomic) NSMutableArray *obs;
@property (nonatomic) NSMutableArray *pch;
@property (nonatomic) NSLock *lk;
@end
@implementation NovellaObserver
+ (instancetype)sh {
    static NovellaObserver *i;
    static dispatch_once_t o;
    dispatch_once(&o, ^{ i = [NovellaObserver new]; i.obs = [NSMutableArray new]; i.pch = [NSMutableArray new]; i.lk = [NSLock new]; });
    return i;
}
- (void)add:(id)ob {
    [self.lk lock];
    if (![self.obs containsObject:ob]) [self.obs addObject:ob];
    [self.lk unlock];
}
- (void)rem:(id)ob {
    [self.lk lock];
    [self.obs removeObject:ob];
    [self.lk unlock];
}
- (NSArray *)snap {
    [self.lk lock];
    NSArray *o = [self.obs copy];
    [self.lk unlock];
    return o;
}
- (void)paymentQueue:(SKPaymentQueue *)q updatedTransactions:(NSArray<SKPaymentTransaction *> *)ts {
    [self.lk lock];
    NSMutableArray *cur = [NSMutableArray new];
    for (id t in ts) {
        if (![self.pch containsObject:t]) { [cur addObject:t]; [self.pch addObject:t]; }
    }
    if (self.pch.count > 256) [self.pch removeObjectsInRange:NSMakeRange(0, self.pch.count - 128)];
    [self.lk unlock];
    if (cur.count == 0) return;
    for (id ob in [self snap]) {
        if ([ob respondsToSelector:@selector(paymentQueue:updatedTransactions:)])
            [ob paymentQueue:q updatedTransactions:cur];
    }
}
- (BOOL)paymentQueue:(SKPaymentQueue *)q shouldAddStorePayment:(SKPayment *)p forProduct:(SKProduct *)pr {
    for (id ob in [self snap]) {
        if ([ob respondsToSelector:@selector(paymentQueue:shouldAddStorePayment:forProduct:)])
            if ([ob paymentQueue:q shouldAddStorePayment:p forProduct:pr]) return YES;
    }
    return YES;
}
- (void)paymentQueueRestoreCompletedTransactionsFinished:(SKPaymentQueue *)q {
    for (id ob in [self snap]) {
        if ([ob respondsToSelector:@selector(paymentQueueRestoreCompletedTransactionsFinished:)])
            [ob paymentQueueRestoreCompletedTransactionsFinished:q];
    }
}
- (void)paymentQueue:(SKPaymentQueue *)q restoreCompletedTransactionsFailedWithError:(NSError *)e {
    [self paymentQueueRestoreCompletedTransactionsFinished:q];
}
- (void)paymentQueue:(SKPaymentQueue *)q removedTransactions:(NSArray<SKPaymentTransaction *> *)ts {
    for (id ob in [self snap]) {
        if ([ob respondsToSelector:@selector(paymentQueue:removedTransactions:)])
            [ob paymentQueue:q removedTransactions:ts];
    }
}
- (void)paymentQueue:(SKPaymentQueue *)q updatedDownloads:(NSArray<SKDownload *> *)ds {
    for (id ob in [self snap]) {
        if ([ob respondsToSelector:@selector(paymentQueue:updatedDownloads:)])
            [ob paymentQueue:q updatedDownloads:ds];
    }
}
- (void)paymentQueueDidChangeStorefront:(SKPaymentQueue *)q {
    for (id ob in [self snap]) {
        if ([ob respondsToSelector:@selector(paymentQueueDidChangeStorefront:)])
            [ob paymentQueueDidChangeStorefront:q];
    }
}
- (BOOL)paymentQueue:(SKPaymentQueue *)q shouldContinueTransaction:(SKPaymentTransaction *)t inStorefront:(SKStorefront *)sf API_AVAILABLE(ios(13.0)) {
    return YES;
}
- (void)paymentQueue:(SKPaymentQueue *)q didRevokeEntitlementsForProductIdentifiers:(NSArray<NSString *> *)ids API_AVAILABLE(ios(14.0)) {
}
@end

@interface NovellaDelegate : NSObject <SKProductsRequestDelegate>
@property (nonatomic) NSMutableArray *dls;
@property (nonatomic) NSMutableArray *pds;
@property (nonatomic) NSLock *lk;
@end
@implementation NovellaDelegate
+ (instancetype)sh {
    static NovellaDelegate *i;
    static dispatch_once_t o;
    dispatch_once(&o, ^{ i = [NovellaDelegate new]; i.dls = [NSMutableArray new]; i.pds = [NSMutableArray new]; i.lk = [NSLock new]; });
    return i;
}
- (void)add:(id)dl {
    [self.lk lock];
    if (![self.dls containsObject:dl]) [self.dls addObject:dl];
    [self.lk unlock];
}
- (void)productsRequest:(SKProductsRequest *)rq didReceiveResponse:(SKProductsResponse *)rsp {
    NSArray *ps = rsp.products;
    [self.lk lock]; NSArray *dls = [self.dls copy]; [self.lk unlock];
    if (ps.count > 0) {
        for (id d in dls) {
            if ([d respondsToSelector:@selector(productsRequest:didReceiveResponse:)])
                [d productsRequest:rq didReceiveResponse:rsp];
        }
        return;
    }
    [self.lk lock];
    if (self.pds.count == 0) {
        id ir = [rq valueForKey:@"_productsRequestInternal"];
        NSSet *ids = ir ? [ir valueForKey:@"_productIdentifiers"] : nil;
        for (NSString *pid in ids ?: @[]) {
            SKProduct *p = [[SKProduct alloc] init];
            @try {
                [p setValuesForKeysWithDictionary:@{
                    @"price": [NSDecimalNumber decimalNumberWithString:@"0.01"],
                    @"priceLocale": [NSLocale localeWithLocaleIdentifier:@"en_US"],
                    @"productIdentifier": pid,
                    @"localizedDescription": pid,
                    @"localizedTitle": pid
                }];
                [self.pds addObject:p];
            } @catch (NSException *e) {}
        }
    }
    [self.lk unlock];
    SKProductsResponse *fr = [[SKProductsResponse alloc] init];
    @try { [fr setValue:self.pds forKey:@"products"]; } @catch (NSException *e) {}
    for (id d in dls) {
        if ([d respondsToSelector:@selector(productsRequest:didReceiveResponse:)])
            [d productsRequest:rq didReceiveResponse:fr];
    }
}
- (void)requestDidFinish:(SKRequest *)rq {
    [self.lk lock]; NSArray *dls = [self.dls copy]; [self.lk unlock];
    for (id d in dls) {
        if ([d respondsToSelector:@selector(requestDidFinish:)])
            [d requestDidFinish:rq];
    }
}
- (void)request:(SKRequest *)rq didFailWithError:(NSError *)e {
    [self productsRequest:(id)rq didReceiveResponse:[[SKProductsResponse alloc] init]];
}
@end

static BOOL pgf;

static BOOL nbl(NSString *u) {
    if (!pgf || !u.length) return NO;
    NSString *l = u.lowercaseString;
    return [l containsString:@"appsflyer"] || [l containsString:@"skadsdkless"] || [l containsString:@"cdp.cloud.unity3d.com"] || [l containsString:@"thind.cloud.unity3d.com"] || [l containsString:@"unityanalytics"] || [l containsString:@"perf-events.cloud.unity3d.com"];
}

static BOOL nvu(NSString *u) {
    if (!u.length) return NO;
    NSString *l = u.lowercaseString;
    if (pgf && ([l containsString:@"validate"] || [l containsString:@"verify"])) return YES;
    return [l containsString:@"verifyreceipt"] || [l containsString:@"sandbox.itunes.apple.com"] || [l containsString:@"buy.itunes.apple.com"] ||
           [l containsString:@"/buy/"] || [l containsString:@"/subscription/"] || [l containsString:@"receipt"] ||
           [l containsString:@"purchase"] || [l containsString:@"iap"];
}

@interface NovellaProtocol : NSURLProtocol
@end
@implementation NovellaProtocol
+ (BOOL)canInitWithRequest:(NSURLRequest *)rq {
    if ([NSURLProtocol propertyForKey:@"novella_handled" inRequest:rq]) return NO;
    return nvu(rq.URL.absoluteString) || nbl(rq.URL.absoluteString);
}
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)rq { return rq; }
- (void)startLoading {
    if (nbl(self.request.URL.absoluteString)) {
        NSHTTPURLResponse *br = [[NSHTTPURLResponse alloc] initWithURL:self.request.URL statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:@{@"Content-Type": @"application/json"}];
        [self.client URLProtocol:self didReceiveResponse:br cacheStoragePolicy:NSURLCacheStorageNotAllowed];
        [self.client URLProtocol:self didLoadData:[@"{}" dataUsingEncoding:NSUTF8StringEncoding]];
        [self.client URLProtocolDidFinishLoading:self];
        return;
    }
    NSString *lp = [NovellaDelegate sh].pds.count > 0 ? [[NovellaDelegate sh].pds[0] valueForKey:@"productIdentifier"] : @"com.app.product";
    NSData *rd = rcv(lp);
    NSHTTPURLResponse *rsp = [[NSHTTPURLResponse alloc] initWithURL:self.request.URL statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:@{@"Content-Type": @"application/json"}];
    [self.client URLProtocol:self didReceiveResponse:rsp cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    if (rd) [self.client URLProtocol:self didLoadData:rd];
    [self.client URLProtocolDidFinishLoading:self];
}
- (void)stopLoading {}
@end

static int htx(id s, SEL c) { return 1; }
static id hti(id s, SEL c) { return [[NSUUID UUID] UUIDString]; }
static id hte(id s, SEL c) { return nil; }
static id htd(id s, SEL c) { return [NSDate date]; }

static void htk(void) {
    if (!novella_pref(@"tx")) return;
    Class tx = [SKPaymentTransaction class];
    Method m;
    m = class_getInstanceMethod(tx, @selector(transactionState));
    if (m) method_setImplementation(m, (IMP)htx);
    m = class_getInstanceMethod(tx, @selector(transactionIdentifier));
    if (m) method_setImplementation(m, (IMP)hti);
    m = class_getInstanceMethod(tx, @selector(error));
    if (m) method_setImplementation(m, (IMP)hte);
    m = class_getInstanceMethod(tx, @selector(transactionDate));
    if (m) method_setImplementation(m, (IMP)htd);
    m = class_getInstanceMethod(tx, sel_registerName("matchingIdentifier"));
    if (m) method_setImplementation(m, (IMP)hti);
    m = class_getInstanceMethod(tx, sel_registerName("transactionReceipt"));
    if (m) {
        method_setImplementation(m, imp_implementationWithBlock(^NSData *(id s) {
            id py = ((id(*)(id,SEL))objc_msgSend)(s, @selector(payment));
            NSString *pid = py ? ((id(*)(id,SEL))objc_msgSend)(py, @selector(productIdentifier)) : nil;
            NSDictionary *rc = rco(pid);
            return [NSJSONSerialization dataWithJSONObject:rc options:0 error:nil] ?: [NSData data];
        }));
    }
    novella_log(@"tx: ok");
}

static IMP oao, oro;
static void hao(id s, SEL c, id ob) { [[NovellaObserver sh] add:ob]; if (oao) ((void(*)(id,SEL,id))oao)(s, c, [NovellaObserver sh]); }
static void hro(id s, SEL c, id ob) { [[NovellaObserver sh] rem:ob]; if (oro) ((void(*)(id,SEL,id))oro)(s, c, ob); }

static void hob(void) {
    if (!novella_pref(@"ob")) return;
    Class pq = [SKPaymentQueue class];
    Method m = class_getInstanceMethod(pq, @selector(addTransactionObserver:));
    if (m) { oao = method_getImplementation(m); method_setImplementation(m, (IMP)hao); }
    m = class_getInstanceMethod(pq, @selector(removeTransactionObserver:));
    if (m) { oro = method_getImplementation(m); method_setImplementation(m, (IMP)hro); }
    novella_log(@"ob: ok");
}

static IMP osd;
static void hsd(id s, SEL c, id dl) { [[NovellaDelegate sh] add:dl]; if (osd) ((void(*)(id,SEL,id))osd)(s, c, [NovellaDelegate sh]); }

static void hdl(void) {
    if (!novella_pref(@"dl")) return;
    Class pr = [SKProductsRequest class];
    Method m = class_getInstanceMethod(pr, @selector(setDelegate:));
    if (m) { osd = method_getImplementation(m); method_setImplementation(m, (IMP)hsd); }
    novella_log(@"dl: ok");
}

static void hpr(void) {
    if (!novella_pref(@"pz")) return;
    Class pd = [SKProduct class];
    Method m = class_getInstanceMethod(pd, @selector(price));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^NSDecimalNumber *(id s) { return [NSDecimalNumber zero]; }));
    novella_log(@"pz: ok");
}

static void hcp(void) {
    Method m = class_getClassMethod([SKPaymentQueue class], @selector(canMakePayments));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^BOOL(id s) { return YES; }));
    novella_log(@"cp: ok");
}

static void hrc(void) {
    if (!novella_pref(@"rc")) return;
    Class nb = [NSBundle class];
    SEL ar = @selector(appStoreReceiptURL);
    Method m = class_getInstanceMethod(nb, ar);
    if (!m) return;
    __block IMP oa = method_getImplementation(m);
    method_setImplementation(m, imp_implementationWithBlock(^NSURL *(id s) {
        NSURL *ou = oa ? ((NSURL*(*)(id,SEL))oa)(s, ar) : nil;
        if (!ou) ou = [[[NSBundle mainBundle] bundleURL] URLByAppendingPathComponent:@"_NovellaReceipt"];
        NSDictionary *rct = rcn([[NSBundle mainBundle] bundleIdentifier] ?: @"com.app");
        NSData *d = [NSJSONSerialization dataWithJSONObject:rct options:0 error:nil];
        if (d) [d writeToURL:ou atomically:YES];
        return ou;
    }));
    novella_log(@"rc: ok");
}

static void hur(void) {
    if (!novella_pref(@"ur")) return;
    [NSURLProtocol registerClass:[NovellaProtocol class]];
    Class us = [NSURLSession class];
    SEL ds = sel_registerName("dataTaskWithRequest:completionHandler:");
    Method m = class_getInstanceMethod(us, ds);
    if (!m) return;
    __block IMP ou = method_getImplementation(m);
    method_setImplementation(m, imp_implementationWithBlock(^id(id s, NSURLRequest *rq, void(^hd)(NSData*,NSURLResponse*,NSError*)) {
        NSString *url = rq.URL.absoluteString;
        if (nbl(url)) rq = [NSURLRequest requestWithURL:[NSURL URLWithString:@"http://127.0.0.1:9/"]];
        else if (nvu(url)) {
            void(^nh)(NSData*,NSURLResponse*,NSError*) = ^(NSData *d, NSURLResponse *r, NSError *e) {
                NSString *lp = [NovellaDelegate sh].pds.count > 0 ? [[NovellaDelegate sh].pds[0] valueForKey:@"productIdentifier"] : @"com.app.product";
                NSData *rd = rcv(lp);
                hd(rd ?: d, r, nil);
            };
            return ((id(*)(id,SEL,id,id))ou)(s, ds, rq, nh);
        }
        return ((id(*)(id,SEL,id,id))ou)(s, ds, rq, hd);
    }));
    SEL du = sel_registerName("dataTaskWithURL:completionHandler:");
    Method m2 = class_getInstanceMethod(us, du);
    if (m2) {
        __block IMP o2 = method_getImplementation(m2);
        method_setImplementation(m2, imp_implementationWithBlock(^id(id s, NSURL *u, void(^hd)(NSData*,NSURLResponse*,NSError*)) {
            if (nbl(u.absoluteString)) u = [NSURL URLWithString:@"http://127.0.0.1:9/"];
            else if (nvu(u.absoluteString) && hd) {
                void(^nh)(NSData*,NSURLResponse*,NSError*) = ^(NSData *d, NSURLResponse *r, NSError *e) {
                    NSString *lp = [NovellaDelegate sh].pds.count > 0 ? [[NovellaDelegate sh].pds[0] valueForKey:@"productIdentifier"] : @"com.app.product";
                    NSData *rd = rcv(lp);
                    hd(rd ?: d, r, nil);
                };
                return ((id(*)(id,SEL,id,id))o2)(s, du, u, nh);
            }
            return ((id(*)(id,SEL,id,id))o2)(s, du, u, hd);
        }));
    }
    novella_log(@"ur: ok");
}

static uint32_t (*oic)(void);
static const char *(*ogn)(uint32_t);
static const struct mach_header *(*ogh)(uint32_t);
static int (*oda)(const void *, Dl_info *);
static int (*osc)(int *, u_int, void *, size_t *);

static uint32_t nic(void) { uint32_t c = oic ? oic() : 0; return c > 0 ? c - 1 : c; }
static const char *ngn(uint32_t i) {
    const char *n = ogn ? ogn(i) : NULL;
    if (n && (strstr(n, "Novella.dylib") || strstr(n, "novella.dylib") || strstr(n, "Satella") || strstr(n, "satella")))
        return "/usr/lib/libSystem.B.dylib";
    return n;
}
static const struct mach_header *ngh(uint32_t i) {
    const char *n = ogn ? ogn(i) : NULL;
    if (n && (strstr(n, "Novella.dylib") || strstr(n, "novella.dylib") || strstr(n, "Satella") || strstr(n, "satella")))
        return NULL;
    return ogh ? ogh(i) : NULL;
}
static int nda(const void *a, Dl_info *i) {
    int r = oda ? oda(a, i) : 0;
    if (r && i && i->dli_fname && (strstr(i->dli_fname, "Novella.dylib") || strstr(i->dli_fname, "Satella"))) {
        i->dli_fname = "/usr/lib/libSystem.B.dylib";
        i->dli_sname = NULL;
        i->dli_saddr = NULL;
    }
    return r;
}
static int nsc(int *nm, u_int nl, void *op, size_t *ol) {
    int r = osc ? osc(nm, nl, op, ol) : -1;
    if (r == 0 && nl == 4 && nm[0] == CTL_KERN && nm[1] == KERN_PROC && nm[2] == KERN_PROC_PID) {
        struct kinfo_proc *kp = (struct kinfo_proc *)op;
        if (kp) kp->kp_proc.p_flag &= ~P_TRACED;
    }
    return r;
}

static void hdy(void) {
    if (!novella_pref(@"st")) return;
    void *h = dlsym(RTLD_DEFAULT, "MSHookFunction");
    if (h) {
        void (*mhf)(void *, void *, void **) = h;
        mhf((void *)_dyld_image_count, (void *)nic, (void **)&oic);
        mhf((void *)_dyld_get_image_name, (void *)ngn, (void **)&ogn);
        mhf((void *)_dyld_get_image_header, (void *)ngh, (void **)&ogh);
        mhf((void *)dladdr, (void *)nda, (void **)&oda);
        mhf((void *)sysctl, (void *)nsc, (void **)&osc);
    } else {
        oic = _dyld_image_count;
        ogn = _dyld_get_image_name;
        ogh = _dyld_get_image_header;
    }
    novella_log(@"dy: ok");
}

static void hoi(void) {
    Class oi = NSClassFromString(@"OpenIapModule");
    if (!oi) oi = objc_getClass("OpenIapModule");
    if (!oi) return;
    Method m;
#define HOI(S, B) do { m = class_getInstanceMethod(oi, sel_registerName(S)); if (m) method_setImplementation(m, imp_implementationWithBlock(B)); } while(0)
    HOI("requestPurchaseWithSku:quantity:type:completion:", ^(id x, NSString *sk, NSNumber *qt, NSString *tp, void (^cb)(id,id,id)) {
        novella_log(@"oi: buy %@", sk);
        if (cb) cb(@{@"transactionId": [[NSUUID UUID] UUIDString], @"productId": sk ?: @"", @"transactionReceipt": @"", @"purchaseToken": [[NSUUID UUID] UUIDString], @"transactionDate": @([[NSDate date] timeIntervalSince1970] * 1000)}, nil, nil);
    });
    HOI("requestPurchaseWithPayload:completion:", ^(id x, id pl, void (^cb)(id,id,id)) {
        if (cb) cb(@{@"transactionId": [[NSUUID UUID] UUIDString], @"productId": @"payload", @"purchaseToken": [[NSUUID UUID] UUIDString]}, nil, nil);
    });
    HOI("requestSubscriptionWithSku:offer:completion:", ^(id x, NSString *sk, id of, void (^cb)(id,id,id)) {
        novella_log(@"oi: sub %@", sk);
        if (cb) cb(@{@"transactionId": [[NSUUID UUID] UUIDString], @"productId": sk ?: @"", @"purchaseToken": [[NSUUID UUID] UUIDString]}, nil, nil);
    });
    HOI("verifyPurchaseWithSku:completion:", ^(id x, NSString *sk, void (^cb)(id,id,id)) { if (cb) cb(@YES, nil, nil); });
    HOI("hasActiveSubscriptionsWithCompletion:", ^(id x, void (^cb)(id,id,id)) { if (cb) cb(@YES, nil, nil); });
    HOI("isTransactionVerifiedIOSWithSku:completion:", ^(id x, NSString *sk, void (^cb)(id,id,id)) { if (cb) cb(@YES, nil, nil); });
    HOI("getAvailablePurchasesWithCompletion:", ^(id x, void (^cb)(id,id,id)) { if (cb) cb(@[], nil, nil); });
    HOI("restorePurchasesWithCompletion:", ^(id x, void (^cb)(id,id,id)) { if (cb) cb(@[], nil, nil); });
    HOI("getActiveSubscriptionsWithCompletion:", ^(id x, void (^cb)(id,id,id)) { if (cb) cb(@[@"all"], nil, nil); });
    HOI("currentEntitlementIOSWithSku:completion:", ^(id x, NSString *sk, void (^cb)(id,id,id)) {
        if (cb) cb(@{@"productId": sk ?: @"", @"transactionId": [[NSUUID UUID] UUIDString]}, nil, nil);
    });
    HOI("latestTransactionIOSWithSku:completion:", ^(id x, NSString *sk, void (^cb)(id,id,id)) {
        if (cb) cb(@{@"productId": sk ?: @"", @"transactionId": [[NSUUID UUID] UUIDString], @"transactionDate": @([[NSDate date] timeIntervalSince1970] * 1000)}, nil, nil);
    });
    HOI("finishTransactionWithPurchaseId:productId:isConsumable:completion:", ^(id x, NSString *pi, NSString *pd, NSNumber *ic, void (^cb)(id,id,id)) { if (cb) cb(@YES, nil, nil); });
#undef HOI
    novella_log(@"oi: ok");
}

static void hun(void) {
    Class pd = NSClassFromString(@"ProductDefinition");
    if (pd) {
        Method m = class_getInstanceMethod(pd, sel_registerName("type"));
        if (m) method_setImplementation(m, imp_implementationWithBlock(^int(id s) { return 0; }));
    }
    Class sb = NSClassFromString(@"SKProductBridge");
    if (sb) {
        Method m = class_getInstanceMethod(sb, sel_registerName("price"));
        if (m) method_setImplementation(m, imp_implementationWithBlock(^NSDecimalNumber *(id s) { return [NSDecimalNumber zero]; }));
    }
    for (NSString *cn in @[@"UnityPurchasing", @"StoreKitStore", @"AppleStoreImpl"]) {
        Class c = NSClassFromString(cn);
        if (!c) continue;
        Method m = class_getInstanceMethod(c, sel_registerName("finishTransaction:"));
        if (m) {
            __block IMP of = method_getImplementation(m);
            method_setImplementation(m, imp_implementationWithBlock(^(id s, id t) {
                novella_log(@"un: fin %@", cn);
                if (of) ((void(*)(id,SEL,id))of)(s, sel_registerName("finishTransaction:"), t);
            }));
        }
    }
    if (pd || sb) novella_log(@"un: ok");
}

static void haf(void) {
    for (NSString *cn in @[@"AFSDKPaymentObserver", @"AFSDKStoreKit"]) {
        Class c = NSClassFromString(cn);
        if (!c) continue;
        if ([cn isEqualToString:@"AFSDKPaymentObserver"]) {
            Method m = class_getInstanceMethod(c, sel_registerName("paymentQueue:updatedTransactions:"));
            if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, id q, NSArray *ts) {}));
        }
        if ([cn isEqualToString:@"AFSDKStoreKit"]) {
            Method m = class_getInstanceMethod(c, sel_registerName("validateAndSendInAppPurchase:"));
            if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, id p) {}));
            m = class_getInstanceMethod(c, sel_registerName("start"));
            if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s) {}));
        }
    }
    novella_log(@"af: ok");
}

#define HSK(C, S, B) do { Class _c = NSClassFromString(@#C); if (!_c) break; Method _m = class_getInstanceMethod(_c, sel_registerName(S)); if (!_m) _m = class_getClassMethod(_c, sel_registerName(S)); if (_m) method_setImplementation(_m, imp_implementationWithBlock(B)); } while(0)

static void hrv(void) {
    Class rc = NSClassFromString(@"RCPurchases");
    if (!rc) rc = NSClassFromString(@"Purchases");
    if (!rc) return;
    for (NSString *sn in @[@"purchaseProduct:withCompletion:", @"purchasePackage:withCompletion:", @"purchase:completion:", @"purchaseProduct:withDiscount:completion:"]) {
        Method m = class_getInstanceMethod(rc, sel_registerName(sn.UTF8String));
        if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, id p, ...) {
            novella_log(@"rv: buy");
        }));
    }
    for (NSString *sn in @[@"restorePurchasesWithCompletion:", @"restoreTransactionsWithCompletion:", @"syncPurchasesWithCompletion:"]) {
        Method m = class_getInstanceMethod(rc, sel_registerName(sn.UTF8String));
        if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^cb)(id, id)) {
            if (cb) cb(@{@"allPurchasedProductIdentifiers": [NSSet set], @"activeSubscriptions": [NSSet set]}, nil);
        }));
    }
    Method m = class_getInstanceMethod(rc, sel_registerName("getCustomerInfoWithCompletion:"));
    if (!m) m = class_getInstanceMethod(rc, sel_registerName("customerInfoWithCompletion:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^cb)(id, id)) {
        if (cb) cb(@{@"allPurchasedProductIdentifiers": [NSSet set], @"activeSubscriptions": [NSSet set], @"entitlements": @{@"all": @{}}}, nil);
    }));
    novella_log(@"rv: ok");
}

static void hqn(void) {
    Class qn = NSClassFromString(@"Qonversion");
    if (!qn) qn = NSClassFromString(@"QNPurchasesService");
    if (!qn) return;
    for (NSString *sn in @[@"purchaseProduct:completion:", @"purchase:completion:"]) {
        Method m = class_getInstanceMethod(qn, sel_registerName(sn.UTF8String));
        if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, id p, void(^cb)(id, id, id)) {
            novella_log(@"qn: buy");
            if (cb) cb(@{}, nil, nil);
        }));
    }
    for (NSString *sn in @[@"checkEntitlements:", @"checkPermissions:", @"restore:"]) {
        Method m = class_getInstanceMethod(qn, sel_registerName(sn.UTF8String));
        if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^cb)(id, id)) {
            if (cb) cb(@{}, nil);
        }));
    }
    novella_log(@"qn: ok");
}

static void had(void) {
    Class ad = NSClassFromString(@"Adapty");
    if (!ad) return;
    for (NSString *sn in @[@"makePurchaseWithProduct:completion:", @"makePurchase:completion:", @"makePurchaseWithProduct:offerDiscount:completion:"]) {
        Method m = class_getClassMethod(ad, sel_registerName(sn.UTF8String));
        if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, ...) { novella_log(@"ad: buy"); }));
    }
    Method m = class_getClassMethod(ad, sel_registerName("restorePurchasesWithCompletion:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^cb)(id, id)) { if (cb) cb(@{}, nil); }));
    m = class_getClassMethod(ad, sel_registerName("getProfileWithCompletion:"));
    if (!m) m = class_getClassMethod(ad, sel_registerName("getProfile:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^cb)(id, id)) {
        if (cb) cb(@{@"accessLevels": @{}, @"subscriptions": @{}, @"nonSubscriptions": @{}}, nil);
    }));
    novella_log(@"ad: ok");
}

static void hsw(void) {
    Class sw = NSClassFromString(@"Superwall");
    if (!sw) return;
    Method m = class_getClassMethod(sw, sel_registerName("sharedInstance"));
    if (!m) return;
    for (NSString *sn in @[@"handleDeepLink:", @"register:handler:", @"identify:"]) {
        Method mm = class_getInstanceMethod(sw, sel_registerName(sn.UTF8String));
        if (mm) method_setImplementation(mm, imp_implementationWithBlock(^(id s, ...) {}));
    }
    novella_log(@"sw: ok");
}

static void hgf(void) {
    Class gf = NSClassFromString(@"Glassfy");
    if (!gf) return;
    Method m = class_getClassMethod(gf, sel_registerName("purchaseSku:completion:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, id sk, void(^cb)(id, id)) {
        novella_log(@"gf: buy");
        if (cb) cb(@{@"permissions": @{@"all": @{@"isValid": @YES}}}, nil);
    }));
    m = class_getClassMethod(gf, sel_registerName("restorePurchasesWithCompletion:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^cb)(id, id)) {
        if (cb) cb(@{@"permissions": @{@"all": @{@"isValid": @YES}}}, nil);
    }));
    m = class_getClassMethod(gf, sel_registerName("permissionsWithCompletion:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^cb)(id, id)) {
        if (cb) cb(@{@"all": @{@"isValid": @YES}}, nil);
    }));
    novella_log(@"gf: ok");
}

static void hpl(void) {
    Class pl = NSClassFromString(@"Purchasely");
    if (!pl) return;
    Method m = class_getClassMethod(pl, sel_registerName("purchaseWithPlanVendorId:success:failure:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, NSString *pid, void(^ok)(void), void(^fl)(NSError*)) {
        novella_log(@"pl: buy %@", pid);
        if (ok) ok();
    }));
    m = class_getClassMethod(pl, sel_registerName("restoreAllProductsWithSuccess:failure:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^(id s, void(^ok)(void), void(^fl)(NSError*)) { if (ok) ok(); }));
    m = class_getClassMethod(pl, sel_registerName("isDeeplinkHandled:"));
    if (m) method_setImplementation(m, imp_implementationWithBlock(^BOOL(id s, NSURL *u) { return YES; }));
    novella_log(@"pl: ok");
}

static void hs2(void) {
    NSArray *cn = @[@"_TtC8StoreKit7Product", @"_TtC8StoreKit11Transaction", @"_TtC8StoreKit9AppStore", @"_TtC8StoreKit19VerificationResult", @"StoreKit.Product", @"StoreKit.Transaction", @"StoreKit.AppStore"];
    NSArray *sn = @[@"purchase", @"purchaseWithOptions:", @"purchase:options:", @"sync", @"finish", @"currentEntitlements", @"showManageSubscriptions:", @"beginRefundRequest"];
    int n = 0;
    for (NSString *c in cn) {
        Class k = NSClassFromString(c);
        if (!k) continue;
        for (NSString *x in sn) {
            SEL sl = sel_registerName(x.UTF8String);
            Method m = class_getInstanceMethod(k, sl);
            if (!m) continue;
            const char *te = method_getTypeEncoding(m);
            if (!te || te[0] != 'v') continue;
            method_setImplementation(m, imp_implementationWithBlock(^(id s) { novella_log(@"s2: %@", x); }));
            n++;
        }
    }
    if (n) novella_log(@"s2: ok %d", n);
}


static void *(*igd)(void);
static void **(*iga)(void *, size_t *);
static void *(*igi)(void *);
static size_t (*icn)(void *);
static void *(*ikc)(void *, size_t);
static const char *(*icm)(void *);
static void *(*icq)(void *, void **);
static const char *(*imn)(void *);
static uint32_t (*ipn)(void *);
static void *(*irt)(void *);
static const char *(*itn)(void *);
static void *(*iss)(const char *);
static void (*pmh)(void *, void *, void **);
static const char *const OBF = "丞不三业下丟丑丞丛";

#define PT(N) static void *pt##N; static unsigned char pb##N(void *s, void *m) { return 1; }
#define PS(N) static void *(*ps##N)(void *, void *); static void *pq##N(void *s, void *m) { void *r = ps##N ? ps##N(s, m) : NULL; return r ?: (iss ? iss("novella-tx") : NULL); }
#define PP(N) static int (*pp##N)(void *, void *, void *); static int pr##N(void *s, void *a, void *m) { return 0; }
PT(0) PT(1) PT(2) PT(3) PT(4) PT(5) PT(6) PT(7)
PS(0) PS(1) PS(2) PS(3) PS(4) PS(5)
PP(0) PP(1) PP(2) PP(3)
static void *pbf[8] = {pb0, pb1, pb2, pb3, pb4, pb5, pb6, pb7};
static void *psf[6] = {pq0, pq1, pq2, pq3, pq4, pq5};
static void *psq[6] = {&ps0, &ps1, &ps2, &ps3, &ps4, &ps5};
static void *prx[4] = {pr0, pr1, pr2, pr3};
static void *prq[4] = {&pp0, &pp1, &pp2, &pp3};
static void *ptq[8] = {&pt0, &pt1, &pt2, &pt3, &pt4, &pt5, &pt6, &pt7};

static BOOL pgk(void) {
    if (!pmh) return NO;
    void *d = igd ? igd() : NULL;
    if (!d) return NO;
    size_t na = 0;
    void **as = iga(d, &na);
    if (!as || !na) return NO;
    int nb = 0, ns = 0, np = 0;
    for (size_t i = 0; i < na; i++) {
        void *im = igi(as[i]);
        size_t nc = im ? icn(im) : 0;
        for (size_t j = 0; j < nc; j++) {
            void *c = ikc(im, j);
            const char *cn = c ? icm(c) : NULL;
            if (!cn) continue;
            BOOL tx = !strcmp(cn, OBF);
            void *m = NULL;
            for (void *q = NULL; (m = icq(c, &q)); ) {
                const char *mn = imn(m);
                const char *rt = itn(irt(m));
                void *fp = *(void **)m;
                if (!mn || !rt || !fp) continue;
                if (!strcmp(mn, "ProcessPurchase") && ipn(m) == 1 && np < 4) {
                    pmh(fp, prx[np], prq[np]);
                    np++;
                } else if (tx && ipn(m) == 0 && !strncmp(mn, "get_", 4)) {
                    if (!strcmp(rt, "System.Boolean") && nb < 8) { pmh(fp, pbf[nb], ptq[nb]); nb++; }
                    else if (!strcmp(rt, "System.String") && ns < 6) { pmh(fp, psf[ns], psq[ns]); ns++; }
                }
            }
        }
    }
    novella_log(@"pg: txb=%d txs=%d pp=%d", nb, ns, np);
    return YES;
}

static void pgr(int n) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (pgk()) return;
        if (n > 0) pgr(n - 1);
    });
}

static void hpg_resolve(void) {
    igd = dlsym(RTLD_DEFAULT, "il2cpp_domain_get");
    if (!igd) return;
    iga = dlsym(RTLD_DEFAULT, "il2cpp_domain_get_assemblies");
    igi = dlsym(RTLD_DEFAULT, "il2cpp_assembly_get_image");
    icn = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count");
    ikc = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class");
    icm = dlsym(RTLD_DEFAULT, "il2cpp_class_get_name");
    icq = dlsym(RTLD_DEFAULT, "il2cpp_class_get_methods");
    imn = dlsym(RTLD_DEFAULT, "il2cpp_method_get_name");
    ipn = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param_count");
    irt = dlsym(RTLD_DEFAULT, "il2cpp_method_get_return_type");
    itn = dlsym(RTLD_DEFAULT, "il2cpp_type_get_name");
    iss = dlsym(RTLD_DEFAULT, "il2cpp_string_new");
    pmh = dlsym(RTLD_DEFAULT, "MSHookFunction");
    if (!pmh) pmh = dlsym(RTLD_DEFAULT, "DobbyHook");
    if (iga && igi && icn && ikc && icm && icq && imn && ipn && irt && itn && pmh) pgr(40);
    else novella_log(@"pg: no il2cpp api");
}

static void hpg(void) {
    NSString *b = [[NSBundle mainBundle] bundleIdentifier];
    void *h = dlsym(RTLD_DEFAULT, "il2cpp_domain_get");
    if (!h && ![b isEqualToString:@"com.pixelgun3d.ios"]) return;
    pgf = YES;
    novella_log(@"pg: detect il2cpp=%d", h != NULL);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 8 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        hpg_resolve();
    });
}

__attribute__((constructor))
static void novella_init(void) {
    NSString *a0 = [[NSProcessInfo processInfo] arguments].firstObject;
    if (![a0 hasPrefix:@"/var/containers/Bundle/Application"] &&
        ![a0 hasPrefix:@"/private/var/containers/Bundle/Application"]) return;
    NSString *bid = [[NSBundle mainBundle] bundleIdentifier];
    if ([bid hasPrefix:@"com.apple."]) return;
    novella_overlay_init();
    if (!sid()) { novella_log(@"wl: skip %@", bid); return; }
    if (!novella_pref(@"on")) return;
    novella_log(@"Novella v%s init %@", NOVELLA, bid);
    hcp();
    htk();
    hob();
    hdl();
    hpr();
    hrc();
    hur();
    hdy();
    hoi();
    hun();
    haf();
    hrv();
    hqn();
    had();
    hsw();
    hgf();
    hpl();
    hs2();
    hpg();
    novella_log(@"Novella: done (%d hooks)", 18);
}
