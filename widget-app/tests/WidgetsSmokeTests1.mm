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
    NSString *_mode;
    BOOL _expectQuit;
}

- (instancetype)initWithMode:(NSString *)mode {
    self = [super init];
    if (self) _mode = [mode copy];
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
    
    //check if notes button opens the notes widget window; also check if cmdw and cmdq shortcuts work.
    [notes performClick:nil];
    NSWindow *widget = VisibleWidget(launcher);
    Check(widget != nil, "Expected Notes to reopen");
    [widget makeKeyAndOrderFront:nil];

    if ([_mode isEqualToString:@"cmd-w"]) {
        SendCommand(widget, @"w", 13);

        // Check after the close event has finished processing.
        dispatch_async(dispatch_get_main_queue(), ^{
            Check(!widget.isVisible && launcher.isVisible,
                  "Cmd-W on Notes should close only Notes");
            Check(notes.state == NSControlStateValueOff,
                  "Cmd-W should reset the Notes toggle");

            [launcher makeKeyAndOrderFront:nil];
            self->_expectQuit = YES;
            SendCommand(launcher, @"w", 13);
        });
    } else {
        _expectQuit = YES;
        SendCommand(widget, @"q", 12);
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{
        Check(NO, "The shortcut did not quit the app");
    });
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [super applicationWillTerminate:notification];
    Check(_expectQuit, "App quit before the quit shortcut was sent");
    std::printf("PASS: %s\n", _mode.UTF8String);
    std::fflush(stdout);
}

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        Check(argc == 2, "Pass cmd-w or cmd-q");
        NSString *mode = [NSString stringWithUTF8String:argv[1]];
        Check([@[@"cmd-w", @"cmd-q"] containsObject:mode], "Unknown test mode");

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
