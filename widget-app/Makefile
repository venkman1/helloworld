.DEFAULT_GOAL := widget

CXX := clang++
OBJCXXFLAGS := -fobjc-arc
LDLIBS := -framework Cocoa

BUILD_DIR := build
APP_SRC := src/main.mm
TEST_SRC := tests/WidgetsSmokeTests1.mm
APP := $(BUILD_DIR)/widget-app
TEST := $(BUILD_DIR)/widgets-smoke-tests1

.PHONY: widget tests clean

widget: $(APP)

tests: $(TEST)

$(APP): $(APP_SRC) | $(BUILD_DIR)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) $(OBJCXXFLAGS) $(LDFLAGS) $< $(LDLIBS) -o $@

# The smoke test includes src/main.mm, so compile only the test source.
$(TEST): $(TEST_SRC) $(APP_SRC) | $(BUILD_DIR)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) $(OBJCXXFLAGS) $(LDFLAGS) $< $(LDLIBS) -o $@

$(BUILD_DIR):
	mkdir -p $@

clean:
	$(RM) $(APP) $(TEST)
