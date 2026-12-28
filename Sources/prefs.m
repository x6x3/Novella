#import "prefs.h"
#import <objc/message.h>

static NSString *const kDom = @"com.novella.prefs";

static id nvget(NSString *k) {
    CFPreferencesSynchronize((__bridge CFStringRef)kDom, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    return CFBridgingRelease(CFPreferencesCopyValue((__bridge CFStringRef)k, (__bridge CFStringRef)kDom, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
}

static void nvset(NSString *k, id v) {
    CFPreferencesSetValue((__bridge CFStringRef)k, (__bridge CFPropertyListRef)v, (__bridge CFStringRef)kDom, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    CFPreferencesSynchronize((__bridge CFStringRef)kDom, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
}

static NSArray *nvapps(void) {
    NSMutableDictionary *m = [NSMutableDictionary new];
    Class lc = objc_getClass("LSApplicationWorkspace");
    if (lc) {
        id ws = ((id(*)(id, SEL))objc_msgSend)(lc, sel_registerName("defaultWorkspace"));
        NSArray *all = ws ? ((id(*)(id, SEL))objc_msgSend)(ws, sel_registerName("allInstalledApplications")) : nil;
        for (id p in all) {
            NSString *bid = nil, *nm = nil, *ty = nil;
            @try {
                if ([p respondsToSelector:sel_registerName("bundleIdentifier")]) bid = [p valueForKey:@"bundleIdentifier"];
                if (!bid && [p respondsToSelector:sel_registerName("applicationIdentifier")]) bid = [p valueForKey:@"applicationIdentifier"];
                if ([p respondsToSelector:sel_registerName("localizedName")]) nm = [p valueForKey:@"localizedName"];
                if ([p respondsToSelector:sel_registerName("applicationType")]) ty = [p valueForKey:@"applicationType"];
            } @catch (NSException *e) {}
            if (![bid isKindOfClass:[NSString class]] || !bid.length) continue;
            if ([bid hasPrefix:@"com.apple."]) continue;
            if ([ty isKindOfClass:[NSString class]] && ![ty isEqualToString:@"User"]) continue;
            m[bid] = ([nm isKindOfClass:[NSString class]] && nm.length) ? nm : bid;
        }
    }
    if (m.count == 0) {
        NSFileManager *fm = [NSFileManager defaultManager];
        NSString *root = @"/var/containers/Bundle/Application";
        for (NSString *u in [fm contentsOfDirectoryAtPath:root error:nil]) {
            NSString *d = [root stringByAppendingPathComponent:u];
            for (NSString *a in [fm contentsOfDirectoryAtPath:d error:nil]) {
                if (![a hasSuffix:@".app"]) continue;
                NSDictionary *inf = [NSDictionary dictionaryWithContentsOfFile:[[d stringByAppendingPathComponent:a] stringByAppendingPathComponent:@"Info.plist"]];
                NSString *bid = inf[@"CFBundleIdentifier"];
                if (!bid || [bid hasPrefix:@"com.apple."]) continue;
                m[bid] = inf[@"CFBundleDisplayName"] ?: inf[@"CFBundleName"] ?: bid;
            }
        }
    }
    NSMutableArray *r = [NSMutableArray new];
    for (NSString *k in m) [r addObject:@[k, m[k]]];
    [r sortUsingComparator:^NSComparisonResult(NSArray *x, NSArray *y) { return [x[1] caseInsensitiveCompare:y[1]]; }];
    return r;
}

@implementation NovellaRootListController

- (id)getWM:(PSSpecifier *)s {
    return @([nvget(@"wm") boolValue]);
}

- (void)setWM:(id)v specifier:(PSSpecifier *)s {
    nvset(@"wm", @([v boolValue]));
    _specifiers = nil;
    [self reloadSpecifiers];
}

- (id)getApp:(PSSpecifier *)s {
    NSArray *w = nvget(@"whitelist");
    return @([w isKindOfClass:[NSArray class]] && [w containsObject:[s propertyForKey:@"bid"]]);
}

- (void)setApp:(id)v specifier:(PSSpecifier *)s {
    NSString *bid = [s propertyForKey:@"bid"];
    NSArray *w = nvget(@"whitelist");
    NSMutableArray *a = [w isKindOfClass:[NSArray class]] ? [w mutableCopy] : [NSMutableArray new];
    if ([v boolValue]) { if (![a containsObject:bid]) [a addObject:bid]; }
    else [a removeObject:bid];
    nvset(@"whitelist", a);
}

- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *a = [NSMutableArray new];

    PSSpecifier *g1 = [PSSpecifier groupSpecifierWithName:nil];
    [g1 setProperty:@"Off loads in every app. On loads only in the apps you pick." forKey:@"footerText"];
    [a addObject:g1];

    PSSpecifier *wm = [PSSpecifier preferenceSpecifierNamed:@"Whitelist Mode" target:self set:@selector(setWM:specifier:) get:@selector(getWM:) detail:nil cell:6 edit:nil];
    [wm setProperty:@"wm" forKey:@"key"];
    [a addObject:wm];

    if ([nvget(@"wm") boolValue]) {
        PSSpecifier *ga = [PSSpecifier groupSpecifierWithName:@"Apps"];
        [a addObject:ga];
        for (NSArray *p in nvapps()) {
            PSSpecifier *sp = [PSSpecifier preferenceSpecifierNamed:[NSString stringWithFormat:@"%@\n%@", p[1], p[0]] target:self set:@selector(setApp:specifier:) get:@selector(getApp:) detail:nil cell:6 edit:nil];
            [sp setProperty:p[0] forKey:@"bid"];
            [sp setProperty:p[0] forKey:@"key"];
            [a addObject:sp];
        }
    }

    PSSpecifier *g2 = [PSSpecifier groupSpecifierWithName:nil];
    [a addObject:g2];

    PSSpecifier *sc = [PSSpecifier preferenceSpecifierNamed:@"Source Code" target:self set:nil get:nil detail:nil cell:13 edit:nil];
    [sc setButtonAction:@selector(src)];
    [a addObject:sc];

    PSSpecifier *g3 = [PSSpecifier groupSpecifierWithName:nil];
    [a addObject:g3];

    PSSpecifier *dev = [PSSpecifier preferenceSpecifierNamed:@"Developer: Paisseon" target:self set:nil get:nil detail:nil cell:13 edit:nil];
    [dev setButtonAction:@selector(openDev)];
    [a addObject:dev];

    PSSpecifier *con = [PSSpecifier preferenceSpecifierNamed:@"Contributor: x6x3" target:self set:nil get:nil detail:nil cell:13 edit:nil];
    [con setButtonAction:@selector(openCon)];
    [a addObject:con];

    PSSpecifier *g4 = [PSSpecifier groupSpecifierWithName:nil];
    [g4 setProperty:@"Big Love to Paisseon <3" forKey:@"footerText"];
    [a addObject:g4];

    _specifiers = a;
    return _specifiers;
}

- (void)src {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://github.com/x6x3/Novella"] options:@{} completionHandler:nil];
}

- (void)openDev {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://github.com/Paisseon"] options:@{} completionHandler:nil];
}

- (void)openCon {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://github.com/x6x3"] options:@{} completionHandler:nil];
}

@end
