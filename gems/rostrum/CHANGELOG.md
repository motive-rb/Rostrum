# Changelog

All notable changes to rostrum will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.5.1] - 2027-01-02

### Added

- rostrum is on RubyGems.org: run `gem install rostrum`, or `bundle add rostrum` in a project with a `Gemfile`. To make a video, you also need [ffmpeg](https://ffmpeg.org/download.html).

## [0.5.0] - 2026-12-28

### Removed

- `Rostrum::Encoder.input`, `Encoder#command`, `#open`, and `#close`, and `Rostrum::Recording#close_after` are out of the reference and the signatures, since only rostrum calls them. To write a file of your own, make a `Rostrum::Recording` of an `Encoder`, and call `record`, or `<<` and `close`.

### Changed

- **Breaking:** `Rostrum::Still#make`, `Rostrum::Encoder`, and `Rostrum::Recording` raise the `IOError` that `Rostrum::Print#check_ffmpeg` does when ffmpeg can't be run. They raised `Errno::ENOENT`, or another `SystemCallError`, so rescue `IOError` where you rescued those.

## [0.4.0] - 2026-12-28

### Changed

- **Breaking:** `Rostrum::Path` raises `ArgumentError` for commands that don't start with a `[:move, x, y]`, and so does `Rostrum::Path.of`. An empty path still draws nothing.

## [0.3.2] - 2026-12-28

### Fixed

- `Rostrum::Print#make` raises `IOError` when ffmpeg stops partway, as when the video's folder doesn't exist, or the stage is an odd number of pixels wide. It raised `Errno::EPIPE` unless the film was very small. `Rostrum::Still#make` and `Rostrum::Recording` do the same.

## [0.3.1] - 2026-12-28

### Fixed

- Pictures, colors, and matrices can be made, and asked for their `bounds`, `outlines`, and `moved_since`, in any Ractor. Making one outside the main Ractor raised `Ractor::IsolationError`.

## [0.3.0] - 2026-12-28

### Removed

- `Rostrum::Upright` and the constants that only rostrum's own code used, such as `Rostrum::Look::SLOT` and `Rostrum::Matrix::SLOT`, are private. The classes and modules that you can name are `Film`, `Stage`, `Frame`, `Print`, `Still`, `Rect`, `Path`, `Words`, `Image`, `Group`, `Styled`, `Placed`, `Look`, `Shadow`, `Clip`, `Color`, `Font`, `Matrix`, `Metrics`, `Encoder`, and `Recording`. `Rect#middle` and `Image#middle` work as before.
- The signatures and the reference have only what you can use. The types of private classes are gone, as are the private methods of public ones, so code that type-checks against them no longer does.

## [0.2.13] - 2026-12-28

### Added

- `Rostrum::Print#check_ffmpeg` raises `IOError` when ffmpeg can't be run, so a program can find out before it spends time on a film.

### Fixed

- Without ffmpeg, `Rostrum::Print#make` raises `IOError` with a message that says what to install, before the camera starts or a file is written. It raised `Errno::ENOENT` after the camera had drawn a frame.

## [0.2.12] - 2026-12-28

### Changed

- `Rostrum::Color.of_light` keeps more of the color of light that is too bright to show. Candlelight at twice as bright as can be shown is 255, 238, 221, where it was 255, 247, 238, and very bright light still turns white. More light never looks darker, and light that can be shown comes out as before.
- `Rostrum::Color.of_light` takes less than a third as long as it did for light that is too bright to show, and `Rostrum::Color#mix` about two thirds as long.

## [0.2.11] - 2026-12-28

### Added

- `Rostrum::Film#sheet` answers one picture that has every moment you ask for, side by side, so that you can compare them in one frame.

## [0.2.10] - 2026-12-28

### Added

- `Rostrum::Film#stretch` answers a part of a film, from one second to another, with that part of its score. It's a film like any other, so you can shoot it, print it, or show it without waiting for the rest.

## [0.2.9] - 2026-12-28

### Added

- `Rostrum::Color#light` answers how much red, green, and blue light a color is, and `Rostrum::Color.of_light` makes a color from such amounts, so you can add lamps together or average exposures. Light that is too bright to show keeps its hue and eases toward white.
- `Rostrum::Color#mix` blends a color with another, so that the middle of the blend looks like the middle. Give it `as: :light` to blend them as light does. An opacity is blended evenly either way.

## [0.2.8] - 2026-12-28

### Added

- Every picture answers `moved_since(earlier)`: how far the farthest-moving shape, line of words, or image in it went since an earlier picture, in pixels. It is `nil` when the two aren't made of the same parts, since nothing says what moved where. A picture with words needs a `ruler:`, as for `bounds`.

## [0.2.7] - 2026-12-28

### Added

- Every picture answers its `bounds`: the rectangle that it reaches on the frame, its lines' widths and its shadows included, and no more of it than its clips leave. It is `nil` when the picture draws nothing. Only the camera has the font of a picture's words, so a picture with words raises `ArgumentError` unless you give a ruler, such as the camera, as `ruler:`.

## [0.2.6] - 2026-12-28

### Added

- Every picture answers its `outlines`: its shapes, in the order they're drawn, each as a `Rostrum::Styled` path, where it ends up on the frame and in the look it ends up in. A picture with words raises `ArgumentError`, since only the camera has their font, so put a `Rostrum::Path` of the letters in their place first.

## [0.2.5] - 2026-12-28

### Added

- `Rostrum::Matrix.rotation` turns what it places by degrees, clockwise on the frame, and `Rostrum::Matrix.scale` resizes it, each around any point you give as `about:`. `Rostrum::Matrix#*` makes two matrices into one that does both, the second first, and `Rostrum::Matrix#inverse` answers the matrix that undoes one. It raises `ArgumentError` for a matrix that flattens everything, which nothing undoes.

## [0.2.4] - 2026-12-28

### Added

- `Rostrum::Look` takes a `blend:`, by which the finished layer mixes with what lies under it. `:multiply` darkens, as shade and a paper's grain do, and `:add` brightens, as light does. It takes a release of your camera's gem that can blend: `rostrum-core_graphics` and `rostrum-lota` draw both, and `rostrum-asobi` draws `:multiply`. An earlier release raises `NoMethodError` at a picture with a blend.
- A camera of your own draws a blend when its painter has a `blended` method, and its layer a `blend`.

## [0.2.3] - 2026-12-27

### Added

- `Rostrum::Look#apply` puts a look on a camera's layer in the order that every camera has to: the opacity, by the layer's `fade`, and then each effect. A camera of your own no longer works that order out.

## [0.2.2] - 2026-12-27

### Fixed

- The signatures say how far a `Rostrum::Shadow` blurs: its `blur` is twice the standard deviation of the Gaussian, as in CSS, and as the asobi camera draws it. They said it was the standard deviation, so a camera of your own that goes by them blurs twice as far as it should.

## [0.2.1] - 2026-12-27

### Added

- `Rostrum::Image.of` makes an image from raw pixels, so a texture or a map of light worked out in Ruby needs no PNG encoder: from a width, a height, and four bytes a pixel, or from anything that answers those three, such as a `Rostrum::Frame` that a camera shot as `:rgba`.

## [0.2.0] - 2026-12-27

### Changed

- **Breaking:** A picture and everything it is made of take only Rostrum's own values: making one raises `ArgumentError` for anything else, such as another gem's matrix or shape, a `String` or `nil` where a number goes, or a path command that doesn't exist. Make Rostrum's from another gem's with `Rostrum::Matrix.of` and `Rostrum::Path.of`.

## [0.1.3] - 2026-12-27

### Added

- `Rostrum::Path.of` makes a path from anything whose `commands` are moves, lines, cubic curves, and closes, such as the outline of a word from the gem [fount](https://github.com/motive-rb/Fount), and `Rostrum::Matrix.of` a matrix from anything with the members `a` to `f`. Neither needs the other gem afterwards, and each raises `ArgumentError`, saying what is missing or wrong, for anything else.

## [0.1.2] - 2026-12-27

### Changed

- A picture keeps frozen copies of the `String`s and `Array`s it is made from, so changing one of those leaves the picture as it was, and changing what a picture gives back, such as a path's `commands` or a group's `pictures`, raises `FrozenError`.
- A picture's numbers read back as `Float`s, except a color's red, green, and blue and a font's weight, which read back as `Integer`s when whole. An image's bytes read back as a binary `String`.

### Fixed

- Two pictures made from the same values are `eql?` and have one hash, whether a number was given as `0` or `0.0`, so a `Hash`, a `Set`, and `uniq` take them for one.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is `https://github.com/motive-rb/Rostrum`, where the project's source, releases, and security reports are.

## [0.1.0] - 2026-12-22

### Added

- Describe a film as plain values: a `Rostrum::Film` whose scene answers its picture `at` any time, made of rectangles, paths, words, and PNG images, with colors, opacity, shadows, and clips.
- Make a film into an H.264 video with its score, with `Rostrum::Print`, or one moment of it into an image file, with `Rostrum::Still`. Both run ffmpeg.
- Write a camera, as any object with a `shoot` method. The signatures declare the interfaces that a camera, a ruler, and a score meet.

[Unreleased]: https://github.com/motive-rb/Rostrum/compare/rostrum/v0.5.1...HEAD
[0.5.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.5.1
[0.5.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.5.0
[0.4.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.4.0
[0.3.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.3.2
[0.3.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.3.1
[0.3.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.3.0
[0.2.13]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.13
[0.2.12]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.12
[0.2.11]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.11
[0.2.10]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.10
[0.2.9]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.9
[0.2.8]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.8
[0.2.7]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.7
[0.2.6]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.6
[0.2.5]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.5
[0.2.4]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.4
[0.2.3]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.3
[0.2.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.2
[0.2.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.1
[0.2.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.2.0
[0.1.3]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.1.3
[0.1.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.1.2
[0.1.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.1.1
[0.1.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum/v0.1.0
