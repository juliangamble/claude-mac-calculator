# Mac Calculator

A simple native calculator for the Mac, built with Claude Code. It adds, subtracts, multiplies and divides.

<img src="docs/calculator.png" width="376" alt="The calculator window, showing 42">

## Goals

- Find out how efficient it is to build a Mac app with Claude. A calculator is a kind of hello world of Mac apps.
- End up with a real native app, written in Swift and SwiftUI, with no third-party code.
- Keep it small. There are no scientific functions, memory keys or history.

## Outcome

It works, and it was quick to build. For a simple app like this, it was comparable to building Java, Python or JavaScript applications with Claude.

- All four operations work by mouse and by keyboard.
- The arithmetic is separate from the window, and has 59 test cases.
- It runs on its own, without the Claude app.
- The tests found a bug in how very large numbers were shown. They missed one where a long answer stretched the window, which only turned up by looking at a picture.

What it doesn't do:

- There is no undo.
- It isn't notarized by Apple, so there is no download. You build it yourself.
- The build script makes an app for the kind of Mac you build it on. It has only been tried on Apple silicon.

## Build it

You need macOS 14 or later and Xcode. It was built with Xcode 27.3, and older versions haven't been tried. The Command Line Tools on their own were not enough.

```sh
./scripts/build-app.sh
open build/Calculator.app
```

Run the tests:

```sh
swift test
```

## How it behaves

| You press | You get |
|---|---|
| `2 + 3 × 4 =` | `20`, because it works from left to right |
| `0.1 + 0.2 =` | `0.3`, because it uses decimal arithmetic |
| `5 + × 3 =` | `15`, because the last operator wins |
| `8 ÷ 0 =` | `Error`, and the next digit starts again |

Keys: digits, `.`, `+ - * /`, Return or `=`, Escape to clear, Backspace to delete a digit, and Command-C to copy the display.

## Where things are

- `Sources/CalculatorCore` – the arithmetic, with no user interface
- `Sources/CalculatorApp` – the window, buttons and keyboard input
- `Tests` – the test cases
- `scripts` – packages the app and draws its icon

## Licence

MIT. See [LICENSE](LICENSE).
