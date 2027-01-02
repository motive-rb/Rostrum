# Changelog

All notable changes to rostrum-projector will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum-projector adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.2] - 2027-01-02

### Added

- rostrum-projector is on RubyGems.org: run `gem install rostrum-projector`, or `bundle add rostrum-projector` in a project with a `Gemfile`. The command's default camera runs [Google Chrome](https://www.google.com/chrome/). Unless you're on a Mac with Chrome in `/Applications`, give its path with `--chrome PATH`. In a bundle on Windows, add `gem "fiddle"` to your `Gemfile`. For `--camera core_graphics`, on a Mac with Apple silicon, add `gem "rostrum-core_graphics"` and `gem "step", github: "setdef/Step", tag: "v0.1.0"` to your `Gemfile`. `--render` also needs [ffmpeg](https://ffmpeg.org/download.html).

## [0.2.1] - 2026-12-28

### Changed

- The gem needs `rostrum-asobi` 0.3.1 or a later 0.x.

### Fixed

- For a film that asobi can't show, because it's longer than a minute, isn't at 60 frames a second, or has more than 15 MB of images, the command says so and exits 1. It ended with a backtrace. `--render` still writes such a film's video, and leaves out the page.

## [0.2.0] - 2026-12-28

### Removed

- The classes of the gem that you can name are `Rostrum::Projector` and `Rostrum::Projector::Meter`. Every other one inside `Projector` is private.
- The signatures and the reference have only those two, so code that type-checks against the gem's other classes, or against `Projector`'s private methods, no longer does.

## [0.1.5] - 2026-12-28

### Changed

- The gem needs `rostrum` 0.2.13 or a later 0.2.

### Fixed

- Without ffmpeg, `--render` says what to install and exits 1, before it renders the score, starts a camera, or writes a file. It ended with a backtrace after the camera had started drawing. `Projector#render` raises `IOError` with the same message.

## [0.1.4] - 2026-12-28

### Added

- `--from 12 --to 14.5` keeps `--render` to that stretch of the film, with its part of the score, so you can watch one scene without waiting for those before it. Leave either out for the film's start or its end. The page shows the whole film, so a stretch comes without it.

## [0.1.3] - 2026-12-28

### Added

- `--sheet 0.5,3,7.25,12` writes one PNG that has the frame at each of those times, side by side, so that you can check many moments in one look. It's as large as one frame, however many there are.

### Changed

- The gem needs `rostrum` 0.2.11 or a later 0.2.

## [0.1.2] - 2026-12-28

### Added

- `--still 7.25` writes a PNG of the frame that's on the screen at 7.25 seconds, without rendering the score or a video, so it takes only as long as one frame does, and doesn't need ffmpeg.
- `--help` shows an example of each thing that the command can do.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is `https://github.com/motive-rb/Rostrum`, where the project's source, releases, and security reports are.

## [0.1.0] - 2026-12-22

### Added

- Give a film a command with `Rostrum::Projector`: it shows the film in asobi's live view while you edit it, and with `--render` writes the score, a page, and a video.
- Choose the camera that shoots the video with `--camera`: `asobi`, `core_graphics`, or one that your film's code adds.
- Write the video with a camera that another program holds, such as a Lota game, with `Projector#render`.

[Unreleased]: https://github.com/motive-rb/Rostrum/compare/rostrum-projector/v0.2.2...HEAD
[0.2.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.2.2
[0.2.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.2.1
[0.2.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.2.0
[0.1.5]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.1.5
[0.1.4]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.1.4
[0.1.3]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.1.3
[0.1.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.1.2
[0.1.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.1.1
[0.1.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-projector/v0.1.0
