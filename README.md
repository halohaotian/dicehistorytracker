# DiceHistoryTracker

A dice rolling app for tabletop gamers that records every roll. Roll custom dice combinations and analyze your luck with history and statistics.

## Features

- Dice roller supporting multiple dice types (d4 through d20 and custom)
- Session-based roll history
- Statistics: frequency distribution, averages, and streaks
- Persistent local storage of all rolls
- Deep-link support for quick navigation

## Tech Stack

SwiftUI · Swift 6 · iOS 17+ · XcodeGen

## Getting Started

```bash
xcodegen generate
xcodebuild -project DiceHistoryTracker.xcodeproj -scheme DiceHistoryTracker \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```
