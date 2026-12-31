# noise

Use this package when you need a smooth pseudo-random field: a value at every point of a line, plane, space or four-dimensional space that varies continuously, looks random, and is the same for the same seed on every machine.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/noise", branch: "main")`
- `.product(name: "Noise", package: "noise")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Noise` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Noise

- `Noise` (struct)
- `Noise.Cache` (struct)
- `Noise.Grain` (struct)
- `Noise.Wave` (struct)
