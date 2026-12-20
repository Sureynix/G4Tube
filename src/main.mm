#import <Cocoa/Cocoa.h>
#include <iostream>

// Pure C++ logic
void onButtonClicked() {
    std::cout << "Hello from C++ on the iBook G4!\n";
}

static NSMenuItem *MakeItem(NSString *title, SEL action, id target, NSString *keyEquivalent) {
    NSMenuItem *item = [[[NSMenuItem alloc] initWithTitle:title
                                                   action:action
                                            keyEquivalent:(keyEquivalent ? keyEquivalent : @"")] autorelease];
    [item setTarget:target];
    return item;
}

// Frame spanning from below the menu bar to the Dock — or, when the Dock is
// set to autohide, all the way to the bottom of the screen.
static NSRect G4TubeUsableScreenFrame() {
    NSRect screenFrame = [[NSScreen mainScreen] frame];       // full screen, incl. menu bar + Dock
    NSRect usableFrame = [[NSScreen mainScreen] visibleFrame]; // excludes menu bar + visible Dock

    // Is the Dock set to autohide? (com.apple.dock suite, "autohide" key)
    NSUserDefaults *dockDefaults = [NSUserDefaults standardUserDefaults];
    [dockDefaults addSuiteNamed:@"com.apple.dock"];
    BOOL dockAutohides = [dockDefaults boolForKey:@"autohide"];
    [dockDefaults removeSuiteNamed:@"com.apple.dock"];

    if (dockAutohides) {
        // Tiger caveat: visibleFrame may still stop short of the screen edge
        // (the small boundary strip the Dock uses to reveal itself). Drop the
        // bottom edge to the real screen bottom, keep the top below the menu bar.
        usableFrame.origin.y = NSMinY(screenFrame);
        usableFrame.size.height = NSMaxY(usableFrame) - NSMinY(screenFrame);
    }
    return usableFrame;
}

@interface MenuController : NSObject {
    // Add instance variables here if needed (10.4 requires explicit ivars)
}
- (void)showPreferences:(id)sender;
@end

@implementation MenuController


- (void)showPreferences:(id)sender {
    // Open preferences window or C++ settings handler
}

@end


void BuildMainMenuBar(MenuController *menuController) {
    NSMenu *mainMenu = [[[NSMenu alloc] initWithTitle:@"MainMenu"] autorelease];

    // 1. App Menu ("G4Tube")
    NSMenuItem *appMenuItem = [[[NSMenuItem alloc] initWithTitle:@"G4Tube" action:nil keyEquivalent:@""] autorelease];
    NSMenu *appMenu = [[[NSMenu alloc] initWithTitle:@"G4Tube"] autorelease];

    [appMenu addItem:MakeItem(@"About G4Tube", @selector(orderFrontStandardAboutPanel:), nil, @"")];
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItem:MakeItem(@"Preferences...", @selector(showPreferences:), menuController, @",")];
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItem:MakeItem(@"Hide G4Tube", @selector(hide:), nil, @"h")];

    NSMenuItem *hideOthers = MakeItem(@"Hide Others", @selector(hideOtherApplications:), nil, @"h");
    [hideOthers setKeyEquivalentModifierMask:(NSAlternateKeyMask | NSCommandKeyMask)]; //
    [appMenu addItem:hideOthers];

    [appMenu addItem:MakeItem(@"Show All", @selector(unhideAllApplications:), nil, @"")];
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItem:MakeItem(@"Quit G4Tube", @selector(terminate:), nil, @"q")];

    [appMenuItem setSubmenu:appMenu];
    [mainMenu addItem:appMenuItem];

    [NSApp performSelector:@selector(setAppleMenu:) withObject:appMenu];

    // 2. File Menu
    NSMenuItem *fileMenuItem = [[[NSMenuItem alloc] initWithTitle:@"File" action:nil keyEquivalent:@""] autorelease];
    NSMenu *fileMenu = [[[NSMenu alloc] initWithTitle:@"File"] autorelease];


    [fileMenu addItem:MakeItem(@"Close Window", @selector(performClose:), nil, @"w")];

    [fileMenuItem setSubmenu:fileMenu];
    [mainMenu addItem:fileMenuItem];

    // 3. Edit Menu
    NSMenuItem *editMenuItem = [[[NSMenuItem alloc] initWithTitle:@"Edit" action:nil keyEquivalent:@""] autorelease];
    NSMenu *editMenu = [[[NSMenu alloc] initWithTitle:@"Edit"] autorelease];

    [editMenu addItem:MakeItem(@"Undo", @selector(undo:), nil, @"z")];

    NSMenuItem *redoItem = MakeItem(@"Redo", @selector(redo:), nil, @"Z");
    [redoItem setKeyEquivalentModifierMask:(NSShiftKeyMask | NSCommandKeyMask)]; //
    [editMenu addItem:redoItem];

    [editMenu addItem:[NSMenuItem separatorItem]];
    [editMenu addItem:MakeItem(@"Cut", @selector(cut:), nil, @"x")];
    [editMenu addItem:MakeItem(@"Copy", @selector(copy:), nil, @"c")];
    [editMenu addItem:MakeItem(@"Paste", @selector(paste:), nil, @"v")];
    [editMenu addItem:MakeItem(@"Select All", @selector(selectAll:), nil, @"a")];

    [editMenuItem setSubmenu:editMenu];
    [mainMenu addItem:editMenuItem];

    // 4. Window Menu
    NSMenuItem *windowMenuItem = [[[NSMenuItem alloc] initWithTitle:@"Window" action:nil keyEquivalent:@""] autorelease];
    NSMenu *windowMenu = [[[NSMenu alloc] initWithTitle:@"Window"] autorelease];

    [windowMenu addItem:MakeItem(@"Minimize", @selector(performMiniaturize:), nil, @"m")];
    [windowMenu addItem:MakeItem(@"Zoom", @selector(performZoom:), nil, @"")];
    [windowMenu addItem:[NSMenuItem separatorItem]];
    [windowMenu addItem:MakeItem(@"Bring All to Front", @selector(arrangeInFront:), nil, @"")];

    [windowMenuItem setSubmenu:windowMenu];
    [mainMenu addItem:windowMenuItem];
    [NSApp setWindowsMenu:windowMenu];
    [NSApp setMainMenu:mainMenu];



}

// Thin Objective-C++ delegate to handle Cocoa events
@interface AppDelegate : NSObject {
    NSWindow *window;
    NSButton *button;
    MenuController *menuController;
}
- (void)buttonPressed:(id)sender;
- (void)centerButton;
@end

@implementation AppDelegate

- (void)centerButton {
    NSRect content = [[window contentView] bounds];
    NSRect f = [button frame];
    [button setFrame:NSMakeRect(floor((NSWidth(content) - NSWidth(f)) / 2.0),
                                floor((NSHeight(content) - NSHeight(f)) / 2.0),
                                NSWidth(f), NSHeight(f))];
}

- (void)refitWindow:(NSNotification *)note {
    NSRect target = G4TubeUsableScreenFrame();   // never cache visibleFrame (docs say it can change between calls)
    if (!NSEqualRects(target, [window frame])) {
        [window setFrame:target display:YES];
        [self centerButton];
    }
}


- (void)applicationWillFinishLaunching:(NSNotification *)notification {
    menuController = [[MenuController alloc] init];
    BuildMainMenuBar(menuController);
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    // 1. Create the main window (Classic Cocoa coordinates start from bottom-left)
    //NSRect frame = NSMakeRect(200, 200, 400, 250);
    window = [[NSWindow alloc] initWithContentRect:G4TubeUsableScreenFrame()
                                         styleMask:(NSTitledWindowMask |
                                                    NSClosableWindowMask |
                                                    NSMiniaturizableWindowMask)
                                           backing:NSBackingStoreBuffered
                                             defer:NO];
    [window setReleasedWhenClosed:NO];
    [window setTitle:@"iBook G4 C++ App"];

    // 2. Add a native Aqua button
    // NSRect content = [[window contentView] bounds];
    button = [[NSButton alloc] initWithFrame:NSMakeRect(0,0, 140, 32)];
    [button setTitle:@"Run C++ Code"];
    [button setBezelStyle:NSRoundedBezelStyle];
    [button setTarget:self];
    [button setAction:@selector(buttonPressed:)];
    [[window contentView] addSubview:button];
    [self centerButton];

    [window makeKeyAndOrderFront:nil];

    // Re-fit when display configuration changes (resolution, monitor swaps)
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(refitWindow:)
                                                 name:NSApplicationDidChangeScreenParametersNotification
                                               object:NSApp];
    // No public notification exists for Dock autohide toggles, so also re-fit
    // whenever the app becomes active (user may toggle it in System Prefs
    // while we're in the background).
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(refitWindow:)
                                                 name:NSApplicationDidBecomeActiveNotification
                                               object:NSApp];

}

- (void)buttonPressed:(id)sender {
    onButtonClicked();
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

- (void)dealloc {
    [window release];
    [menuController release];
    [button release];
    [super dealloc];
}
@end


int main(int argc, const char *argv[]) {
    // Classic Mac OS X 10.4/10.5 requires manual autorelease pools (no ARC!)
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];


    NSApplication *app = [NSApplication sharedApplication];

    AppDelegate *delegate = [[[AppDelegate alloc] init] autorelease];
    [app setDelegate:delegate];

    [app run];
    [pool release];
    return 0;
}
