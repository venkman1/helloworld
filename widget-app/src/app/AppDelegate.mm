#import "AppDelegate.h"
#define TIME_WIDGET "Time and Weather"
#define NOTES_WIDGET "Notes"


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
    /*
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
    _launcher.alphaValue = 0.9;
    
    //create the buttons, text field, and put them inside horizontal or vertical stack views.
    NSTextField *heading = [NSTextField labelWithString:@"Widgets!"];
    heading.font = [NSFont boldSystemFontOfSize:28];

    _clockButton = [NSButton buttonWithTitle:@TIME_WIDGET
                                     target:self
                                     action:@selector(toggleClock:)];
    _notesButton = [NSButton buttonWithTitle:@NOTES_WIDGET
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
    */

    //new code
    NSScreen *screen = NSScreen.mainScreen;

    // Scale the outer padding slightly on larger displays.
    CGFloat padding = screen
        ? MIN(28.0, MAX(16.0, NSWidth(screen.visibleFrame) * 0.015))
        : 20.0;

    NSTextField *heading = [NSTextField labelWithString:@"Widgets!"];
    heading.font = [NSFont boldSystemFontOfSize:28];
    heading.alignment = NSTextAlignmentCenter;

    _clockButton = [NSButton buttonWithTitle:@TIME_WIDGET
                                     target:self
                                     action:@selector(toggleClock:)];
    _notesButton = [NSButton buttonWithTitle:@NOTES_WIDGET
                                     target:self
                                     action:@selector(toggleNotes:)];
    [_clockButton setButtonType:NSButtonTypePushOnPushOff];
    [_notesButton setButtonType:NSButtonTypePushOnPushOff];

    NSStackView *buttons = [NSStackView stackViewWithViews:@[
        _clockButton, _notesButton
    ]];
    buttons.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    buttons.alignment = NSLayoutAttributeCenterY;
    buttons.spacing = 12.0;

    NSStackView *layout = [NSStackView stackViewWithViews:@[
        heading, buttons 
    ]];
    layout.orientation = NSUserInterfaceLayoutOrientationVertical;
    layout.alignment = NSLayoutAttributeCenterX;
    layout.spacing = 16.0;
    layout.translatesAutoresizingMaskIntoConstraints = NO;

    // Measure the controls at their natural sizes and add padding on all sides.
    NSSize fitting = layout.fittingSize;
    NSRect contentRect = NSIntegralRect(NSMakeRect(
        0, 0, fitting.width + 2 * padding, fitting.height + 2 * padding));

    //create the main widgets launcher window
    _launcher = [[NSWindow alloc]
        initWithContentRect:contentRect
                  styleMask:NSWindowStyleMaskTitled |
                            NSWindowStyleMaskClosable |
                            NSWindowStyleMaskMiniaturizable |
                            NSWindowStyleMaskResizable
                    backing:NSBackingStoreBuffered
                      defer:NO];
    _launcher.title = @"Widgets!";
    _launcher.contentMinSize = contentRect.size;
    _launcher.releasedWhenClosed = NO;
    _launcher.delegate = self;

    // Keep the controls centered if the user enlarges the window.
    NSView *content = _launcher.contentView;
    [content addSubview:layout];
    [NSLayoutConstraint activateConstraints:@[
        [layout.centerXAnchor constraintEqualToAnchor:content.centerXAnchor],
        [layout.centerYAnchor constraintEqualToAnchor:content.centerYAnchor]
    ]];

    if (screen) {
        NSRect area = screen.visibleFrame;
        NSRect frame = _launcher.frame; // Includes the title bar.
        [_launcher setFrameOrigin:NSMakePoint(
            NSMidX(area) - NSWidth(frame) / 2.0,
            NSMidY(area) - NSHeight(frame) / 2.0)];
    } else {
        [_launcher center];
    }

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
        _clockWindow = [self newWidgetWindowWithTitle:@TIME_WIDGET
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
    
    //make the time update automatically. NSTimer calls our "updateClock" method in its selector section every second.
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
        _notesWindow = [self newWidgetWindowWithTitle:@NOTES_WIDGET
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

