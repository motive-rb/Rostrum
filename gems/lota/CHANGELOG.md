# Changelog

All notable changes to rostrum-lota will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum-lota adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.1] - 2027-01-02

### Added

- rostrum-lota is on RubyGems.org: run `gem install rostrum-lota`, or `bundle add rostrum-lota` in a project with a `Gemfile`. The camera draws inside a running Lota game: run `gem install lota`, and install the game's gems with [the Ruby that Lota's README names](https://github.com/setdef/Lota#gems-tests-and-irb), since Lota doesn't find gems that another build of Ruby installed. Give the camera a font file for each family that your film uses. To make a video, you also need [ffmpeg](https://ffmpeg.org/download.html).

## [0.3.0] - 2026-12-28

### Fixed

- Drawing in several Ractors at once no longer takes freezing constants of the camera's parts that only the main Ractor could read.

### Removed

- `Rostrum::Lota::Camera` is the one class of `Rostrum::Lota` that you can name. Every other one is private, with its constants.
- The signatures and the reference have the camera and what it calls of Lota alone, so code that type-checks against the gem's other classes no longer does.

## [0.2.7] - 2026-12-28

### Fixed

- A see-through line round words is as opaque as its color says. The camera drew it several times over, so it came out nearly opaque.

## [0.2.6] - 2026-12-28

### Fixed

- A path's curves are smooth at any size that a matrix gives the picture. A picture made many times larger showed the straight steps they are drawn in.

## [0.2.5] - 2026-12-28

### Fixed

- A line that isn't closed stays open, so a check mark is two lines. The camera drew a line back to its start.
- A line's corners and ends are round, at any size that a matrix gives the picture. The corners came to a point.
- A see-through line is as opaque where it turns, ends, or crosses itself as it is anywhere else.

## [0.2.4] - 2026-12-28

### Fixed

- A path is filled by its fill rule, so a letter drawn as an outline keeps its holes. The camera filled them.
- Words with spacing keep their font's kerning, so pairs such as "AV" and "To" sit as close as the font sets them, plus the spacing, and each line ends where `Camera#width` says it does.

## [0.2.3] - 2026-12-28

### Fixed

- A film of any length can have another image in every frame. The camera kept every image of the film on the graphics card until it had shot the last frame, and now frees one once a frame doesn't have it.

## [0.2.2] - 2026-12-28

### Added

- Draw a look's blend: `:multiply`, which darkens what lies under the layer, or `:add`, which brightens it.

## [0.2.1] - 2026-12-28

### Changed

- The gem needs rostrum 0.2.3 or later.

## [0.2.0] - 2026-12-27

### Changed

- **Breaking:** A clip shows its picture as much as its window is opaque, so a window's opacity, its colors' alpha, and its lines, at their width, count, and so do its words. A window that paints nothing shows nothing.
- An opacity fades what is inside it as one, so parts that overlap don't show through each other.
- A shadow blurs as far as its `blur` says, where it was always sharp.

### Fixed

- A clip holds for the whole group it is on, where it stopped after a picture in the group that had a look, and one clip inside another cuts by both.
- A look's effects go on in their order: a shadow after a clip is the shadow of what the clip left, and falls outside the window.
- The shadow of an image is its shape in the shadow's color, where it was the image tinted by that color.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is `https://github.com/motive-rb/Rostrum`, where the project's source, releases, and security reports are.

## [0.1.0] - 2026-12-22

### Added

- Shoot a film inside a running Lota game, and measure its type, with `Rostrum::Lota::Camera`. You give it a font file for each family that the film uses.

[Unreleased]: https://github.com/motive-rb/Rostrum/compare/rostrum-lota/v0.3.1...HEAD
[0.3.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.3.1
[0.3.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.3.0
[0.2.7]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.7
[0.2.6]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.6
[0.2.5]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.5
[0.2.4]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.4
[0.2.3]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.3
[0.2.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.2
[0.2.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.1
[0.2.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.2.0
[0.1.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.1.1
[0.1.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-lota/v0.1.0
