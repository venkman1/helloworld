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
    NSArray<Class<WidgetDefinition>> *_widgetTypes;
    NSMutableDictionary<NSString *, WidgetWindowController *> *_widgets;
    NSMutableDictionary<NSString *, NSButton *> *_widgetButtons;
    NSPanel *_opacityPanel;
    NSSlider *_opacitySlider;
    CGFloat _globalOpacity;
    BOOL _runOnStartup;
    BOOL _runMinimized;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    _globalOpacity = 0.9; //default value.

    //Read local file for app settings. File is in "../resources/settings.wg", and contains a JSON with keys: opacity, runOnStartup, runMinimized.
    NSURL *url = [NSURL fileURLWithPath:@"resources/settings.wg"];
    NSError *error = nil;
    NSData *bytes = [NSData dataWithContentsOfURL:url options:0 error:&error];

    if (!bytes) {
        NSLog(@"Could not read %@: %@", url.path, error.localizedDescription);
    } else {
        id parsed = [NSJSONSerialization JSONObjectWithData:bytes
                                                    options:0
                                                      error:&error];

        if ([parsed isKindOfClass:NSDictionary.class]) {
            NSDictionary *settings = parsed;
            NSNumber *opacity = settings[@"opacity"];
            BOOL startupSetting = settings[@"runOnStartup"];
            BOOL minimizedSetting = settings[@"runMinimized"];

            NSLog(@"Settings read from file: %@", settings);
            if ([opacity isKindOfClass:NSNumber.class] &&
                opacity.doubleValue >= 0.0 && opacity.doubleValue <= 1.0) {
                _globalOpacity = opacity.doubleValue;
                _runOnStartup = startupSetting;
                _runMinimized = minimizedSetting;
            }
        } else {
            NSLog(@"Expected a JSON object in settings.wg. %@",
                  error.localizedDescription ?: @"Check the file contents.");
        }
    }
    NSLog(@"Opacity: %.2f, Run on Startup: %@, Run Minimized: %@",
      _globalOpacity,
      _runOnStartup ? @"YES" : @"NO",
      _runMinimized ? @"YES" : @"NO");
    //End file reading operations

    NSScreen *screen = NSScreen.mainScreen;

    // Scale the outer padding slightly on larger displays.
    CGFloat padding = screen
        ? MIN(28.0, MAX(16.0, NSWidth(screen.visibleFrame) * 0.015))
        : 20.0;

    NSTextField *heading = [NSTextField labelWithString:@"widgets!"];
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
    _launcher.title = @"widgets!";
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
    //NSLog(@"opacity clicked");
    _opacityPanel = [[NSPanel alloc]
        initWithContentRect:NSMakeRect(0, 0, 240, 100)
                  styleMask:NSWindowStyleMaskTitled |
                            NSWindowStyleMaskClosable
                    backing:NSBackingStoreBuffered
                      defer:NO];

    _opacityPanel.title = @"opacity";
    _opacityPanel.releasedWhenClosed = NO;
    _opacityPanel.floatingPanel = YES;

    // Display percentages while storing opacity as a value between 0 and 1.
    _opacitySlider = [NSSlider sliderWithValue:_globalOpacity * 100
                                    minValue:20
                                    maxValue:100
                                       target:nil
                                       action:NULL];

    NSButton *save = [NSButton buttonWithTitle:@"save"
                                       target:self
                                       action:@selector(saveOpacity:)];

    NSStackView *layout = [NSStackView stackViewWithViews:@[
        _opacitySlider, save
    ]];
    layout.orientation = NSUserInterfaceLayoutOrientationVertical;
    layout.alignment = NSLayoutAttributeCenterX;
    layout.spacing = 12;
    layout.translatesAutoresizingMaskIntoConstraints = NO;

    NSView *content = _opacityPanel.contentView;
    [content addSubview:layout];

    [NSLayoutConstraint activateConstraints:@[
        [layout.centerXAnchor constraintEqualToAnchor:content.centerXAnchor],
        [layout.centerYAnchor constraintEqualToAnchor:content.centerYAnchor],
        [_opacitySlider.widthAnchor constraintEqualToConstant:200]
    ]];

    // Position the panel near the selected menu item.
    NSPoint mouse = NSEvent.mouseLocation;
    [_opacityPanel setFrameTopLeftPoint:NSMakePoint(mouse.x + 10, mouse.y)];
    [_opacityPanel makeKeyAndOrderFront:nil];
}

- (void)saveOpacity:(id)sender {
    CGFloat selectedOpacity = _opacitySlider.doubleValue / 100.0;

    NSURL *url = [NSURL fileURLWithPath:@"resources/settings.wg"];
    NSError *error = nil;

    // Read the existing settings.
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:&error];

    if (!data) {
        NSLog(@"Error reading settings: %@", error.localizedDescription);
        return;
    }

    // Parse into a mutable dictionary so individual values can be modified.
    id parsed = [NSJSONSerialization JSONObjectWithData:data
                                                options:NSJSONReadingMutableContainers
                                                  error:&error];

    if (![parsed isKindOfClass:NSMutableDictionary.class]) {
        NSLog(@"Invalid settings file");
        return;
    }

    NSMutableDictionary *settings = parsed;
    //settings[@"opacity"] = @(selectedOpacity);
    settings[@"opacity"] = [NSDecimalNumber decimalNumberWithString:
    [NSString stringWithFormat:@"%.2f", selectedOpacity]];

    // Convert the updated dictionary back into JSON.
    NSData *updatedData = [NSJSONSerialization dataWithJSONObject:settings
                                                         options:NSJSONWritingPrettyPrinted
                                                           error:&error];

    // Atomically replace the settings file.
    if (!updatedData ||
        ![updatedData writeToURL:url options:NSDataWritingAtomic error:&error]) {
        NSLog(@"Error saving settings: %@", error.localizedDescription);
        return;
    }

    // Apply the successfully saved opacity.
    _globalOpacity = selectedOpacity;

    for (WidgetWindowController *controller in _widgets.allValues) {
        controller.window.alphaValue = _globalOpacity;
    }

    NSLog(@"Saved opacity: %.2f", _globalOpacity);
    [_opacityPanel close];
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
            controller.window.alphaValue = _globalOpacity;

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

