#import "prefs.h"

@implementation NovellaRootListController

- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *a = [NSMutableArray new];
    PSSpecifier *g1 = [PSSpecifier groupSpecifierWithName:@"Apps"];
    [g1 setProperty:@"Choose the apps Novella loads into. Leave empty to load into every app. Options are changed inside the app with the floating N button or a 3-finger tap." forKey:@"footerText"];
    [a addObject:g1];
    Class al = NSClassFromString(@"ATLApplicationListMultiSelectionController");
    if (!al) al = NSClassFromString(@"ATLApplicationListSelectionController");
    if (al) {
        PSSpecifier *ap = [PSSpecifier preferenceSpecifierNamed:@"Enabled Apps" target:self set:nil get:nil detail:al cell:2 edit:nil];
        [ap setProperty:@"/var/mobile/Library/Preferences/com.novella.prefs.plist" forKey:@"ALSettingsPath"];
        [ap setProperty:@"app-" forKey:@"ALSettingsKeyPrefix"];
        [ap setProperty:@"com.novella.prefs" forKey:@"defaults"];
        [ap setProperty:@YES forKey:@"ALAllowsSelection"];
        [a addObject:ap];
    } else {
        PSSpecifier *gm = [PSSpecifier groupSpecifierWithName:nil];
        [gm setProperty:@"Install AltList to pick apps. Without it Novella loads into every app." forKey:@"footerText"];
        [a addObject:gm];
    }
    PSSpecifier *g2 = [PSSpecifier groupSpecifierWithName:@"Source"];
    [g2 setProperty:@"by x6x3, forked from Paisseon" forKey:@"footerText"];
    [a addObject:g2];
    PSSpecifier *sc = [PSSpecifier preferenceSpecifierNamed:@"Source Code" target:self set:nil get:nil detail:nil cell:13 edit:nil];
    [sc setButtonAction:@selector(src)];
    [a addObject:sc];
    _specifiers = a;
    return _specifiers;
}

- (void)src {
    NSURL *u = [NSURL URLWithString:@"https://github.com/x6x3/Novella"];
    [[UIApplication sharedApplication] openURL:u options:@{} completionHandler:nil];
}

@end
