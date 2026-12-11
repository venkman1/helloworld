#import <Cocoa/Cocoa.h>

static void InstallMenu(NSApplication *app) {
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

    app.mainMenu = bar;
}

static void PinContent(NSWindow *window, NSView *view, CGFloat inset) {
    NSView *content = window.contentView;
    view.translatesAutoresizingMaskIntoConstraints = NO;
    [content addSubview:view];

    [NSLayoutConstraint activateConstraints:@[
        [view.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:inset],
        [view.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-inset],
        [view.topAnchor constraintEqualToAnchor:content.topAnchor constant:inset],
        [view.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-inset]
    ]];
}

@interface AppDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate>
@end

@implementation AppDelegate {
    NSWindow *_launcher;
    NSWindow *_clockWindow;
    NSWindow *_notesWindow;
    NSButton *_clockButton;
    NSButton *_notesButton;
    NSTextField *_clockLabel;
    NSDateFormatter *_clockFormatter;
    NSTimer *_clockTimer;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    _launcher = [[NSWindow alloc]
        initWithContentRect:NSMakeRect(0, 0, 460, 240)
                  styleMask:NSWindowStyleMaskTitled |
                            NSWindowStyleMaskClosable |
                            NSWindowStyleMaskMiniaturizable |
                            NSWindowStyleMaskResizable
                    backing:NSBackingStoreBuffered
                      defer:NO];
    _launcher.title = @"Widgets!";
    _launcher.contentMinSize = NSMakeSize(320, 180);
    _launcher.releasedWhenClosed = NO;
    _launcher.delegate = self;

    NSTextField *heading = [NSTextField labelWithString:@"Widgets!"];
    heading.font = [NSFont boldSystemFontOfSize:28];

    _clockButton = [NSButton buttonWithTitle:@"Time"
                                     target:self
                                     action:@selector(toggleClock:)];
    _notesButton = [NSButton buttonWithTitle:@"Notes App"
                                     target:self
                                     action:@selector(toggleNotes:)];
    [_clockButton setButtonType:NSButtonTypePushOnPushOff];
    [_notesButton setButtonType:NSButtonTypePushOnPushOff];

    NSStackView *buttons = [NSStackView stackViewWithViews:@[
        _clockButton, _notesButton
    ]];
    buttons.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    buttons.spacing = 12;


    NSStackView *layout = [NSStackView stackViewWithViews:@[
        heading, buttons
    ]];
    layout.orientation = NSUserInterfaceLayoutOrientationVertical;
    layout.alignment = NSLayoutAttributeCenterX;
    layout.spacing = 16;
    layout.translatesAutoresizingMaskIntoConstraints = NO;

    NSView *content = _launcher.contentView;
    [content addSubview:layout];
    [NSLayoutConstraint activateConstraints:@[
        [layout.centerXAnchor constraintEqualToAnchor:content.centerXAnchor],
        [layout.centerYAnchor constraintEqualToAnchor:content.centerYAnchor]
    ]];

    [_launcher center];
    [_launcher makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (NSWindow *)newWidgetWindowWithTitle:(NSString *)title size:(NSSize)size {
    NSWindow *window = [[NSWindow alloc]
        initWithContentRect:NSMakeRect(0, 0, size.width, size.height)
                  styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
                    backing:NSBackingStoreBuffered
                      defer:NO];
    window.title = title;
    window.alphaValue = 0.9;
    window.movable = YES;                // Drag by the title bar.
    window.hidesOnDeactivate = NO;       // Stay visible when another app is active.
    window.releasedWhenClosed = NO;
    window.delegate = self;

    return window;
}

- (void)showWidget:(NSWindow *)window onRight:(BOOL)onRight {
    NSScreen *screen = _launcher.screen ?: NSScreen.mainScreen;
    if (screen) {
        NSRect area = screen.visibleFrame;
        CGFloat inset = 20;
        CGFloat x = onRight
            ? NSMaxX(area) - NSWidth(window.frame) - inset
            : NSMinX(area) + inset;
        [window setFrameTopLeftPoint:NSMakePoint(x, NSMaxY(area) - inset)];
    }
    [window makeKeyAndOrderFront:nil];
}

- (void)toggleClock:(NSButton *)sender {
    if (_clockWindow.isVisible) {
        [_clockWindow performClose:sender];
        return;
    }

    if (!_clockWindow) {
        _clockWindow = [self newWidgetWindowWithTitle:@"Time"
                                                size:NSMakeSize(260, 80)];
        _clockLabel = [NSTextField labelWithString:@""];
        _clockLabel.alignment = NSTextAlignmentCenter;
        _clockLabel.font = [NSFont monospacedDigitSystemFontOfSize:22
                                                           weight:NSFontWeightMedium];

        NSView *content = _clockWindow.contentView;
        _clockLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [content addSubview:_clockLabel];
        [NSLayoutConstraint activateConstraints:@[
            [_clockLabel.centerXAnchor constraintEqualToAnchor:content.centerXAnchor],
            [_clockLabel.centerYAnchor constraintEqualToAnchor:content.centerYAnchor]
        ]];

        _clockFormatter = [[NSDateFormatter alloc] init];
        _clockFormatter.timeStyle = NSDateFormatterMediumStyle;
    }

    [self showWidget:_clockWindow onRight:NO];
    sender.state = NSControlStateValueOn;
    [self updateClock:nil];

    _clockTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                  target:self
                                                selector:@selector(updateClock:)
                                                userInfo:nil
                                                 repeats:YES];
}

- (void)updateClock:(NSTimer *)timer {
    _clockLabel.stringValue = [_clockFormatter stringFromDate:[NSDate date]];
}

- (void)toggleNotes:(NSButton *)sender {
    if (_notesWindow.isVisible) {
        [_notesWindow performClose:sender];
        return;
    }

    if (!_notesWindow) {
        _notesWindow = [self newWidgetWindowWithTitle:@"Notes App"
                                                size:NSMakeSize(320, 240)];
        NSScrollView *scrollView = [NSTextView scrollableTextView];
        NSTextView *editor = (NSTextView *)scrollView.documentView;
        editor.richText = NO;
        editor.font = [NSFont systemFontOfSize:14];
        PinContent(_notesWindow, scrollView, 12);
        _notesWindow.initialFirstResponder = editor;
    }

    [self showWidget:_notesWindow onRight:YES];
    sender.state = NSControlStateValueOn;
}

- (void)windowWillClose:(NSNotification *)notification {
    // The red close button, the launcher toggle, and ⌘W all reach here.
    if (notification.object == _clockWindow) {
        _clockButton.state = NSControlStateValueOff;
        [_clockTimer invalidate];
        _clockTimer = nil;
    } else if (notification.object == _notesWindow) {
        _notesButton.state = NSControlStateValueOff;
    } else if (notification.object == _launcher) {
        // Let AppKit finish closing the window before quitting.
        dispatch_async(dispatch_get_main_queue(), ^{
            [NSApp terminate:nil];
        });
    }
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [_clockTimer invalidate];
}

@end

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
