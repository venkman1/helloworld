#import "TimeWidgetController.h"

@interface TimeWidgetController () <NSWindowDelegate>
@end

@implementation TimeWidgetController {
    NSTextField *_clockLabel;
    NSDateFormatter *_formatter;
    NSTimer *_timer;
}

+ (NSString *)widgetID {
    return @"time";
}

+ (NSString *)launcherTitle {
    return @"Time";
}

- (instancetype)init {
    self = [super initWithTitle:TimeWidgetController.launcherTitle
                   contentSize:NSMakeSize(260, 80)];
    if (!self) return nil;

    _formatter = [[NSDateFormatter alloc] init];
    _formatter.timeStyle = NSDateFormatterMediumStyle;

    _clockLabel = [NSTextField labelWithString:@""];
    _clockLabel.font = [NSFont monospacedDigitSystemFontOfSize:22
                                                      weight:NSFontWeightMedium];
    _clockLabel.translatesAutoresizingMaskIntoConstraints = NO;

    NSView *content = self.window.contentView;
    [content addSubview:_clockLabel];
    [NSLayoutConstraint activateConstraints:@[
        [_clockLabel.centerXAnchor constraintEqualToAnchor:content.centerXAnchor],
        [_clockLabel.centerYAnchor constraintEqualToAnchor:content.centerYAnchor]
    ]];

    self.window.delegate = self;
    return self;
}

- (void)showWindow:(id)sender {
    // Set the time immediately so the label is populated on the first frame.
    [self updateClock:nil];
    [super showWindow:sender];

    if (!_timer) {
        _timer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                 target:self
                                               selector:@selector(updateClock:)
                                               userInfo:nil
                                                repeats:YES];
    }
}

- (void)updateClock:(NSTimer *)timer {
    _clockLabel.stringValue = [_formatter stringFromDate:[NSDate date]];
}

- (void)windowWillClose:(NSNotification *)notification {
    // The red close button, the launcher toggle, and ⌘W all stop the timer.
    [_timer invalidate];
    _timer = nil;
}

@end
