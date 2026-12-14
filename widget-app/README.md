# Widgets!

Widgets! is a lightweight macOS AppKit launcher for a clock and a scratchpad.
Click **Time** or **Notes App** to open its widget. Click the same button
again or use the widget's red close button to close it.

Both widgets are draggable, use 90% opacity, and stay open when you switch
apps. They cannot be minimized. Notes are kept until the app quits.

**⌘W** closes the focused window. Closing the launcher or pressing **⌘Q**
quits the app.

## Build and run

Requires macOS and the Xcode Command Line Tools. Run these commands from
the project root. Note that "make all" builds both the widget-app as well as the widgets-smoke-tests1 under build.

```sh
make widget
./build/widget-app
```

## Smoke tests

Run the tests from Terminal in a logged-in macOS desktop session. Let the
test app keep keyboard focus while it runs.

```sh
make tests
./build/widgets-smoke-tests1 cmd-w && ./build/widgets-smoke-tests1 cmd-q
```

The tests check the launcher title and button labels, widget toggling, and
the **⌘W** and **⌘Q** shortcuts.

## Clean

```sh
make clean
```

This removes both executables from `build/`.
