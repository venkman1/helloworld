#import <Cocoa/Cocoa.h>
#include <cstdio>
#include <cstdlib>

// Reuse the real app and give the test harness its own entry point.
#define main widgets_main
#include "../src/main.mm"
#undef main

static void Check(BOOL passed, const char *message) {
    if (!passed) {
        std::fprintf(stderr, "FAIL: %s\n", message);
        std::exit(EXIT_FAILURE);
    } else {
        std::fprintf(stdout, "PASS: %s\n", message);
    }
}

static NSButton *FindButton(NSView *view, NSString *text) {
    if ([view isKindOfClass:NSButton.class]) {
        NSButton *button = (NSButton *)view;
        if ([button.title localizedCaseInsensitiveContainsString:text]) {
            return button;
        }
    }

    for (NSView *child in view.subviews) {
        NSButton *match = FindButton(child, text);
        if (match) return match;
    }
    return nil;
}

static NSWindow *VisibleWidget(NSWindow *launcher) {
    NSWindow *widget = nil;
    for (NSWindow *window in NSApp.windows) {
        if (window != launcher && window.isVisible) {
            Check(widget == nil, "Expected only one open widget");
            widget = window;
        }
    }
    return widget;
}

static void SendCommand(NSWindow *window, NSString *key, unsigned short keyCode) {
    Check(NSApp.isActive, "Widgets must be the active app for shortcut tests");
    Check(NSApp.keyWindow == window, "Expected window must have keyboard focus");

    NSEvent *event = [NSEvent keyEventWithType:NSEventTypeKeyDown
                                    location:NSZeroPoint
                               modifierFlags:NSEventModifierFlagCommand
                                   timestamp:NSProcessInfo.processInfo.systemUptime
                                windowNumber:window.windowNumber
                                     context:nil
                                  characters:key
                 charactersIgnoringModifiers:key
                                   isARepeat:NO
                                     keyCode:keyCode];
    [NSApp sendEvent:event];
}

@interface SmokeDelegate : AppDelegate
- (instancetype)initWithMode:(NSString *)mode;
@end

@implementation SmokeDelegate {
    BOOL _expectQuit;
}

- (instancetype)initWithMode:(NSString *)mode {
    self = [super init];
    return self;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    [super applicationDidFinishLaunching:notification];

    // Let AppKit finish activating the app and making the launcher key.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{
        [self runChecks];
    });
}

- (void)runChecks {
    //Function that contains our unit tests.
    NSWindow *launcher = NSApp.keyWindow;
    Check(launcher.isVisible && [launcher.title isEqualToString:@"Widgets!"],
          "Expected a visible Widgets! launcher");
    
    //Check if buttons exist, and if they are two distinct buttons.
    NSButton *notes = FindButton(launcher.contentView, @"Notes");
    NSButton *time = FindButton(launcher.contentView, @"Time");
    Check(notes && time && notes != time, "Expected distinct Notes and Time buttons");

    //for each button, check their "toggle" capability.
    for (NSButton *button in @[notes, time]) {
        [button performClick:nil];
        NSWindow *widget = VisibleWidget(launcher);
        Check(widget != nil, "Clicking a launcher button should open a widget");
        Check(button.state == NSControlStateValueOn, "Toggle should be on");

        [button performClick:nil];
        Check(!widget.isVisible, "Clicking the same button again should close the widget");
        Check(button.state == NSControlStateValueOff, "Toggle should be off");
    }
    
    //The following checks if clicking buttons open the widget windows. 
    //We also check whether cmd+w closes the widget windows and resets the buttons.
    [notes performClick:nil];
    NSWindow *widget = VisibleWidget(launcher);
    Check(widget != nil, "Expected Notes to reopen");
    [widget makeKeyAndOrderFront:nil];
    SendCommand(widget, @"w", 13);
    dispatch_async(dispatch_get_main_queue(), ^{
            Check(!widget.isVisible && launcher.isVisible,
                  "Cmd-W on Notes should close only Notes");
            Check(notes.state == NSControlStateValueOff,
                  "Cmd-W should reset the Notes toggle");
        });
    [time performClick:nil];
    widget = VisibleWidget(launcher);
    Check(widget != nil, "Expected Time and Weather to reopen");
    [widget makeKeyAndOrderFront:nil];
    SendCommand(widget, @"w", 13);
    dispatch_async(dispatch_get_main_queue(), ^{
            Check(!widget.isVisible && launcher.isVisible,
                  "Cmd-W on Time should close only Time");
            Check(notes.state == NSControlStateValueOff,
                  "Cmd-W should reset the Time toggle");
        });

    //cmd+w tests passed.
    




    //Quit the app and tests here.
    _expectQuit = YES;
    SendCommand(launcher, @"q", 12);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{
        Check(NO, "Cmd+Q shortcut did not quit the app");
    });
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [super applicationWillTerminate:notification];
    Check(_expectQuit, "App quit before the quit shortcut was sent");
    std::printf("PASSED all tests.\n");
    std::fflush(stdout);
}

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSString *mode = [NSString stringWithUTF8String:"test"];

        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];

        static SmokeDelegate *delegate;
        delegate = [[SmokeDelegate alloc] initWithMode:mode];
        app.delegate = delegate;
        InstallMenu(app);

        [app run];
        Check(NO, "App event loop returned before normal termination");
    }

    //If we get here, AppKit did not quit the process/app normally.
    return EXIT_FAILURE;
}
