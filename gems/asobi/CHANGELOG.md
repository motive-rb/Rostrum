# Changelog

All notable changes to rostrum-asobi will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum-asobi adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed

- A film whose frames all draw nothing, such as one clipped by an empty window, is shot as empty frames, where the camera raised `NoMethodError`.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is `https://github.com/motive-rb/Rostrum`, where the project's source, releases, and security reports are.

## [0.1.0] - 2026-12-22

### Added

- Shoot a film with asobi 0.4.0 in headless Chrome, on macOS, Linux, or Windows, and measure its type, with `Rostrum::Asobi::Camera`. In a bundle on Windows, add `gem "fiddle"` to your Gemfile.
- Show a film with its score in asobi's live view, or save it as a page, with `Rostrum::Asobi::Screening`.
- Turn asobi's pictures into Rostrum's and back, with `Rostrum::Asobi::Reader` and `Rostrum::Asobi::Writer`.
- Draw a PNG file in an asobi sketch with `image`, and give `text` a `weight:` and a `spacing:`.

[Unreleased]: https://github.com/motive-rb/Rostrum/compare/rostrum-asobi/v0.1.1...HEAD
[0.1.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.1.1
[0.1.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.1.0
