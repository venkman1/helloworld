#import <Cocoa/Cocoa.h>
#import "app/AppDelegate.h"


static void InstallMenu(NSApplication *app) {
    //Add cmd+w and cmd+q functionality to exit app.
    //NSApplication *app is the app object. We create our desired menu functionality and add it to the app's mainMenu field.
    NSMenu *bar = [[NSMenu alloc] initWithTitle:@""];

    NSMenuItem *appItem = [[NSMenuItem alloc] init];
    appItem.submenu = [[NSMenu alloc] initWithTitle:@"Widget App"];
    NSMenuItem *quit = [appItem.submenu addItemWithTitle:@"Quit Widgets!"
                                                action:@selector(terminate:)
                                         keyEquivalent:@"q"];
    quit.target = app;
    [bar addItem:appItem];

    NSMenuItem *fileItem = [[NSMenuItem alloc] init];
    fileItem.submenu = [[NSMenu alloc] initWithTitle:@"File"];
    // A nil target lets AppKit route Close to the focused window.
    [fileItem.submenu addItemWithTitle:@"Close Window"
                              action:@selector(performClose:)
                       keyEquivalent:@"w"];
    [bar addItem:fileItem];

    //adding the settings menu.
    NSMenuItem *settingsItem = [[NSMenuItem alloc] init];
    settingsItem.submenu = [[NSMenu alloc] initWithTitle:@"Settings"];
    NSMenuItem *opacity = [settingsItem.submenu addItemWithTitle:@"Opacity (Global)" 
                                   action:@selector(ShowOpacitySettings:)
                                   keyEquivalent:@""]; //opacity control
    opacity.target = app.delegate;


    NSMenuItem *startupParent =
    [settingsItem.submenu addItemWithTitle:@"Run on Startup"
                           action:NULL
                    keyEquivalent:@""];

    NSMenu *startupMenu = [[NSMenu alloc] initWithTitle:@"Run on Startup"];
    startupParent.submenu = startupMenu;
    
    NSMenuItem *runOnStartup = [startupMenu addItemWithTitle:@"Run Widgets on Startup"
                action:@selector(RunOnStartupToggle:)
                keyEquivalent:@""];
    runOnStartup.target = app.delegate;
    runOnStartup.state = NSControlStateValueOff; //runonstartup checkbox

    NSMenuItem *runMinimized = [startupMenu addItemWithTitle:@"Run Widgets in Background"
                                    action:@selector(RunMinimizedToggle:)
                                    keyEquivalent:@""];
    runMinimized.state = NSControlStateValueOff; //runMinimized checkbox
    runMinimized.target = app.delegate;

    [bar addItem:settingsItem];

    app.mainMenu = bar;
}

int main() {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];

        static AppDelegate *delegate;
        delegate = [[AppDelegate alloc] init];
        app.delegate = delegate;

        InstallMenu(app);
        [app run];
    }
    return 0;
}
