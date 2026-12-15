#import "WidgetRegistry.h"

#import "notes/NotesWidgetController.h"
#import "time/TimeWidgetController.h"

NSArray<Class<WidgetDefinition>> *SupportedWidgetClasses(void) {
    // The order here determines the order of the launcher buttons.
    return @[TimeWidgetController.class, NotesWidgetController.class];
}
