# Widgets!

Widgets! is a lightweight macOS AppKit launcher for a clock and a notepad.
Click **Time** or **Notes** to open its widget. Click the same button
again or use the widget's red close button to close it.

Planned Functionality- The completed Notes and Time widgets will do the following.

"Notes" will act as a translucent, hovering textbox to the right of the screen in its unfocused state. Upon clicking, the user will be able to add text or images to a note, which will get saved to disk. In the active state, previously created notes will be also be visible as a list on the left of the widget window.

"Time" will be a widget that displays local time, date, weather as well as the times for two optional time zones which the user may choose. 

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
./build/widgets-smoke-tests1
```

## Clean

```sh
make clean
```

This removes executables and object files from `build/`.
