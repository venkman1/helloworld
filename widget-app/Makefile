.DEFAULT_GOAL := widget

CXX := clang++
OBJCXXFLAGS += -fobjc-arc
LDLIBS += -framework Cocoa

BUILD_DIR := build
DEBUG_DIR := $(BUILD_DIR)/debug
OBJ_DIR := $(BUILD_DIR)/obj

APP := $(BUILD_DIR)/widget-app
TEST := $(BUILD_DIR)/widgets-smoke-tests1

# Add widget implementations here as we build more.
SHARED_SOURCES := \
	src/app/AppDelegate.mm \
	src/app/widgets/WidgetWindowController.mm \
	src/app/widgets/WidgetRegistry.mm \
	src/app/widgets/notes/NotesWidgetController.mm \
	src/app/widgets/time/TimeWidgetController.mm
SHARED_OBJECTS := $(patsubst %.mm,$(OBJ_DIR)/%.o,$(SHARED_SOURCES))

APP_OBJECTS := $(OBJ_DIR)/src/main.o $(SHARED_OBJECTS)
# The smoke test includes main.mm and defines its own entry point.
TEST_OBJECTS := $(OBJ_DIR)/tests/WidgetsSmokeTests1.o $(SHARED_OBJECTS)
OBJECTS := $(sort $(APP_OBJECTS) $(TEST_OBJECTS))

SANITIZERS := -fsanitize=address,undefined
DEBUG_FLAGS := -g -O1 -fno-omit-frame-pointer \
	$(SANITIZERS) -fno-sanitize-recover=undefined -Wall -Wextra

.PHONY: widget tests debug clean

widget: $(APP)

tests: $(TEST)

all: widget tests

$(APP): $(APP_OBJECTS)
$(TEST): $(TEST_OBJECTS)

$(APP) $(TEST):
	$(CXX) $(LDFLAGS) $^ $(LDLIBS) -o $@

$(OBJ_DIR)/%.o: %.mm
	@mkdir -p "$(@D)"
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) $(OBJCXXFLAGS) -MMD -MP -c "$<" -o "$@"

debug:
	$(MAKE) BUILD_DIR="$(DEBUG_DIR)" \
		CXXFLAGS="$(CXXFLAGS) $(DEBUG_FLAGS)" \
		LDFLAGS="$(LDFLAGS) $(SANITIZERS)" widget tests

clean:
	$(RM) "$(APP)" "$(TEST)"
	$(RM) -r "$(OBJ_DIR)" "$(DEBUG_DIR)"

-include $(OBJECTS:.o=.d)
