#import "prefs.h"

@implementation NovellaRootListController

- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *a = [NSMutableArray new];

    PSSpecifier *g1 = [PSSpecifier groupSpecifierWithName:nil];
    [a addObject:g1];

    Class al = NSClassFromString(@"ATLApplicationListMultiSelectionController");
    if (!al) al = NSClassFromString(@"ATLApplicationListSelectionController");
    if (al) {
        PSSpecifier *ap = [PSSpecifier preferenceSpecifierNamed:@"Choose Apps" target:self set:nil get:nil detail:al cell:2 edit:nil];
        [ap setProperty:@"/var/mobile/Library/Preferences/com.novella.prefs.plist" forKey:@"ALSettingsPath"];
        [ap setProperty:@"app-" forKey:@"ALSettingsKeyPrefix"];
        [ap setProperty:@"com.novella.prefs" forKey:@"defaults"];
        [ap setProperty:@YES forKey:@"ALAllowsSelection"];
        [a addObject:ap];
    } else {
        PSSpecifier *ga = [PSSpecifier preferenceSpecifierNamed:@"All apps" target:nil set:nil get:nil detail:nil cell:0 edit:nil];
        [ga setProperty:@"Loads globally" forKey:@"footerText"];
        [a addObject:ga];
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
