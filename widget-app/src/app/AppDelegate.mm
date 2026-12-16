#import "AppDelegate.h"
#import "widgets/WidgetRegistry.h"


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
    //NSTextField *_clockLabel;
    //NSDateFormatter *_clockFormatter;
    //NSTimer *_clockTimer;
    NSArray<Class<WidgetDefinition>> *_widgetTypes;
    NSMutableDictionary<NSString *, WidgetWindowController *> *_widgets;
    NSMutableDictionary<NSString *, NSButton *> *_widgetButtons;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    NSScreen *screen = NSScreen.mainScreen;

    // Scale the outer padding slightly on larger displays.
    CGFloat padding = screen
        ? MIN(28.0, MAX(16.0, NSWidth(screen.visibleFrame) * 0.015))
        : 20.0;

    NSTextField *heading = [NSTextField labelWithString:@"Widgets!"];
    heading.font = [NSFont boldSystemFontOfSize:([NSFont systemFontSize] + 10)];

    heading.alignment = NSTextAlignmentCenter;
    _widgetTypes = SupportedWidgetClasses();
    _widgets = [NSMutableDictionary dictionary];
    _widgetButtons = [NSMutableDictionary dictionary];

    NSMutableArray<NSButton *> *launcherButtons = [NSMutableArray array];
    for (Class<WidgetDefinition> type in _widgetTypes) {
        NSButton *button = [NSButton buttonWithTitle:[type launcherTitle]
                                         target:self
                                         action:@selector(toggleWidget:)];
        [button setButtonType:NSButtonTypePushOnPushOff];

        button.identifier = [type widgetID];
        _widgetButtons[button.identifier] = button;
        [launcherButtons addObject:button];
    }

    NSStackView *buttons = [NSStackView stackViewWithViews:launcherButtons];
    buttons.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    buttons.alignment = NSLayoutAttributeCenterY;
    buttons.spacing = 12.0;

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
    _launcher.alphaValue = 0.9;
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

- (void)ShowOpacitySettings:(id) sender {
    //show the opacity window here, with a slider to control opacity. Min opacity is 15%.
    NSLog(@"opacity clicked");
}

- (void)RunOnStartupToggle:(NSMenuItem *) sender {
    //checkbox to start app on launch
    if(sender.state == NSControlStateValueOff) {
        sender.state = NSControlStateValueOn;
    } else {
        sender.state = NSControlStateValueOff;
    }
}
- (void)RunMinimizedToggle:(NSMenuItem *) sender {
    //checkbox to start app minimized/in background on launch
     if(sender.state == NSControlStateValueOff) {
        sender.state = NSControlStateValueOn;
    } else {
        sender.state = NSControlStateValueOff;
    }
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
}
- (void)toggleWidget:(NSButton *)sender {
    NSString *widgetID = sender.identifier;
    WidgetWindowController *controller = _widgets[widgetID];

    if (controller.window.isVisible) {
        [controller.window performClose:sender];
        return;
    }

    if (!controller) {
        for (NSUInteger index = 0; index < _widgetTypes.count; index++) {
            Class<WidgetDefinition> type = _widgetTypes[index];
            if (![[type widgetID] isEqualToString:widgetID]) continue;

            controller = [[(Class)type alloc] init];
            if (!controller) break;

            _widgets[widgetID] = controller;
            controller.window.identifier = widgetID;

            // Place each widget once so reopening it keeps its dragged position.
            if (index < 2) {
                [self showWidget:controller.window onRight:(index == 1)];
            } else {
                [controller.window center];
            }

            // Observe closure without taking over the widget's window delegate.
            [NSNotificationCenter.defaultCenter
                addObserver:self
                   selector:@selector(widgetWindowWillClose:)
                       name:NSWindowWillCloseNotification
                     object:controller.window];
            break;
        }
    }

    if (!controller) {
        sender.state = NSControlStateValueOff;
        return;
    }

    [controller showWindow:sender];
    sender.state = NSControlStateValueOn;
}

- (void)widgetWindowWillClose:(NSNotification *)notification {
    NSWindow *window = notification.object;
    _widgetButtons[window.identifier].state = NSControlStateValueOff;
}

- (void)windowWillClose:(NSNotification *)notification {
    if (notification.object == _launcher) {
        // Let AppKit finish closing the launcher before quitting.
        dispatch_async(dispatch_get_main_queue(), ^{
            [NSApp terminate:nil];
        });
    }
}

@end

