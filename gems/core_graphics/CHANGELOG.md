# Changelog

All notable changes to rostrum-core_graphics will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum-core_graphics adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.1] - 2027-01-02

### Added

- rostrum-core_graphics is on RubyGems.org: run `gem install rostrum-core_graphics`, or `bundle add rostrum-core_graphics` in a project with a `Gemfile`. The camera draws on a Mac with Apple silicon, through [Step](https://github.com/setdef/Step), which the gem doesn't install. The gem named `step` on RubyGems.org is an unrelated one, so add `gem "step", github: "setdef/Step", tag: "v0.1.0"` to your `Gemfile`. Building Step takes Apple's command line tools, which `xcode-select --install` installs. To make a video, you also need [ffmpeg](https://ffmpeg.org/download.html).

## [0.3.0] - 2026-12-28

### Fixed

- Drawing in several Ractors at once no longer takes freezing the drawing modes that `Brush` keeps. Only the main Ractor could read them.

### Removed

- The classes and modules of `Rostrum::CoreGraphics` that you can name are `Camera`, `Painter`, `Type`, `Canvas`, `Bitmap`, `Brush`, and `Umbra`. Every other one is private, as are `Camera::FRAMEWORKS`, `Brush::PATHS`, and `Brush::TEXT`. A camera of your own loads CoreGraphics, CoreText, and ImageIO with `step.framework`.
- The signatures and the reference have only what you can use. `Canvas.matrix`, `Bitmap.context`, `Bitmap.srgb`, and the private methods and classes of the gem are gone from them, so code that type-checks against them no longer does.

## [0.2.5] - 2026-12-28

### Fixed

- Words move as smoothly as shapes while a picture slides or zooms, where they stood still and then jumped by up to a pixel. A word's baseline stays in one place in its picture at every scale, so in a scaled picture it can stand a fraction of a pixel from where an earlier release put it.

## [0.2.4] - 2026-12-28

### Fixed

- Words without spacing keep their font's kerning, so pairs such as "AV" and "To" sit as close as the font sets them, and `Camera#width` answers that width. Words come out narrower wherever the font kerns, so check a layout that you measured with an earlier release.

## [0.2.3] - 2026-12-28

### Added

- Draw a look's blend: `:multiply`, which darkens what lies under the layer, or `:add`, which brightens it.

## [0.2.2] - 2026-12-28

### Changed

- The gem needs rostrum 0.2.3 or later.

## [0.2.1] - 2026-12-27

### Fixed

- A shadow blurs half as far as it did, which is as far as the asobi camera blurs it.

## [0.2.0] - 2026-12-27

### Changed

- **Breaking:** A shadow is part of the picture it is on, so a `Placed` picture's matrix moves the shadow inside it too: the shadow turns, grows, and is mirrored with the picture. A shadow inside a turn falls another way than it did. To keep it falling one way whichever way the picture turns, put the shadow around the `Placed` picture.
- **Breaking:** A clip shows its picture as much as its window is opaque, so a window's opacity, its colors' alpha, and its lines, at their width, count. A window that paints nothing shows nothing.
- A blurred shadow inside a `Placed` picture whose matrix stretches it further one way than the other raises `ArgumentError`, since Core Graphics can't draw it.

### Fixed

- Words and images can be a clip's window, and a window's path is filled by its fill rule, holes included.
- A look's effects go on in their order: a shadow after a clip is the shadow of what the clip left, and falls outside the window. Each of a look's shadows is cast, not the last alone.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is `https://github.com/motive-rb/Rostrum`, where the project's source, releases, and security reports are.

## [0.1.0] - 2026-12-22

### Added

- Shoot a film with Apple's Core Graphics and Core Text on macOS, and measure its type, with `Rostrum::CoreGraphics::Camera`. You give it Step, which the gem doesn't install.

[Unreleased]: https://github.com/motive-rb/Rostrum/compare/rostrum-core_graphics/v0.3.1...HEAD
[0.3.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.3.1
[0.3.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.3.0
[0.2.5]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.2.5
[0.2.4]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.2.4
[0.2.3]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.2.3
[0.2.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.2.2
[0.2.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.2.1
[0.2.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.2.0
[0.1.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.1.1
[0.1.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-core_graphics/v0.1.0
