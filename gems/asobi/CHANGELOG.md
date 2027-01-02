# Changelog

All notable changes to rostrum-asobi will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum-asobi adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.5.5] - 2027-01-02

### Added

- rostrum-asobi is on RubyGems.org: run `gem install rostrum-asobi`, or `bundle add rostrum-asobi` in a project with a `Gemfile`. The camera also needs [Google Chrome](https://www.google.com/chrome/): install it, and give the camera the command that runs it as `chrome:`. In a bundle on Windows, add `gem "fiddle"` to your `Gemfile`. To make a video, you also need [ffmpeg](https://ffmpeg.org/download.html).

## [0.5.4] - 2026-12-31

### Fixed

- An opacity or a blend no longer cuts off the first and last letters of words with a wide `spacing:`.

## [0.5.3] - 2026-12-31

### Fixed

- With asobi 0.5.3, a page and the live view draw words as the camera does when a picture has more than eight lines of them. The words stood up to a quarter of a pixel off, and where they stood depended on the picture before.

## [0.5.2] - 2026-12-31

### Fixed

- With asobi 0.5.3, an opacity around a look with a shadow or a blend fades that picture once it is finished. The shadow showed through the faded picture, and the blend mixed with what was behind the faded look.

## [0.5.1] - 2026-12-31

### Changed

- The gem takes asobi 0.5.3 or a later 0.5, where it took 0.5.1.

### Fixed

- With asobi 0.5.2 or 0.5.3, the camera left out words whose baseline was between two pixels, such as words that slide up or down.

## [0.5.0] - 2026-12-28

### Removed

- The reference and the signatures don't say how to make `Rostrum::Asobi::Undrawable`, `Unsupported`, or `Moved`, since you only rescue them.

### Changed

- **Breaking:** The error for a release of asobi whose player the gem doesn't know is `Rostrum::Asobi::Moved`, where it was `Asobi::Edits::Moved`, so rescue it by its new name. The gem adds no name to `Asobi`.

## [0.4.0] - 2026-12-28

### Removed

- The classes and modules that you can name are `Rostrum::Asobi::Camera`, `Screening`, `Reader`, `Writer`, `Undrawable`, `Unsupported`, `Paints`, `Looks`, `Matrices`, `Rects`, and `Paths`, and `Asobi::Edits::Moved`. Every other one, `Asobi::FontTags` included, and every constant of theirs, is private.
- `Rostrum::Asobi::Reader.new` and `Writer.new` are documented without arguments. To read or write a kind of value in your own way, subclass and override the method for it.
- The signatures and the reference have only what you can use. Of `Paints`, `Looks`, and `Matrices`, that's `read` and `write`, so code that type-checks against their other methods, or against `Writer#arts`, `Reader#together`, or the private parts of the gem, no longer does.

## [0.3.3] - 2026-12-28

### Fixed

- Words move with the shapes beside them as a picture slides up or down, or zooms, in films, on pages, and in the live view. They stood still, and then jumped by up to a pixel. Words at rest look the same where their baseline is on a whole pixel. Between two pixels, they stand where the picture has them, with softer edges; put their baseline on a whole pixel to keep them sharp, with `Rostrum::Metrics#middle`.

## [0.3.2] - 2026-12-28

### Fixed

- A word's middle is where `Rostrum::Metrics#middle` says at every scale. The player rounded the font's ascent and descent again at each size the words were drawn at, so words shifted against the shapes beside them as a picture zoomed. In a scaled picture, words can stand a fraction of a pixel from where an earlier release put them.

## [0.3.1] - 2026-12-28

### Changed

- `Rostrum::Asobi::Screening` raises `Rostrum::Asobi::Undrawable` at a film whose images come to more than 15 MB, and names the frame and the image that went over. It showed such a film at fewer frames a second, or raised asobi's error, which named neither. A camera shoots a film however large its images are.
- `Rostrum::Asobi::Screening#show` raises `Asobi::Edits::Moved` before it opens the live view, with a release of asobi whose player the gem doesn't know.

### Fixed

- `Rostrum::Asobi::Screening` shows an image of 10 to 15 MB, where the page showed an error in place of the film.

## [0.3.0] - 2026-12-28

### Added

- Draw a look's blend `:add`, which adds the layer's light to what lies under it. The camera and `Rostrum::Asobi::Writer` raised `ArgumentError` at one.
- `Rostrum::Asobi::Reader` reads an image that asobi paints in a color, as its shape in that color, and one with a line around it.

### Changed

- **Breaking:** The gem takes asobi 0.5.1 or a later 0.5, where it took 0.4.0 alone. With a release whose player it doesn't know, the camera and the pages raise `Asobi::Edits::Moved`, which says so.
- **Breaking:** `image` in a sketch is asobi's own, where it was this gem's. It draws a picture 100 long unless told otherwise, so give the width or the height that you want. It takes a JPEG or an SVG too, which `Reader` refuses, since Rostrum's images are PNG files.
- An image drawn smaller than it is is smoother.
- `Rostrum::Asobi::Reader` leaves out a style that changes nothing, such as `blended(:normal)`.

### Fixed

- One picture can have images of more than 15 MB together.

## [0.2.2] - 2026-12-28

### Changed

- `Rostrum::Asobi::Camera#shoot` asks for each picture as it shoots it, where it asked for a minute's pictures at a time, and gives a picture the same pixels whatever it shot before. Along the edges of shapes, a few pixels are a shade lighter or darker than they were.
- A picture that asobi can't draw raises `Rostrum::Asobi::Undrawable`, an `ArgumentError`, whose message starts with the number of its frame.

### Fixed

- A film of any length can have another image in every frame. The camera raised `ArgumentError` once the images of a minute came to 15 MB, "asobi kept fewer than the 3600 frames of the page".
- An image that Chrome can't read raises an error, where the camera left it out of the picture.

## [0.2.1] - 2026-12-28

### Added

- Draw a look's blend `:multiply`, read it from asobi's `multiply`, and write it back. asobi 0.4.0 has no `add`, so a picture with the blend `:add` raises `ArgumentError`.

## [0.2.0] - 2026-12-27

### Changed

- **Breaking:** A clip whose window is one shape shows its picture as much as the window is opaque, and a line on the window counts, at its width, as they did for a window of several pictures. A look on such a window changed nothing.

### Fixed

- A blurred shadow inside a `Placed` picture is stretched with it when the matrix stretches the picture further one way than the other, as when a card turns over. It was blurred as far both ways.
- Words with a shadow or a clip are drawn whole, where a word of wide letters lost its ends.

## [0.1.2] - 2026-12-27

### Fixed

- A look inside another keeps what it has: `Rostrum::Asobi::Writer` put an outer look's fill, line, and opacity in place of an inner one's, and faded a picture before the shadow inside the look was cast. An inner fill now stays, two opacities multiply, and an opacity around a shadow fades the picture and its shadow as one.
- Each of a look's shadows is cast, and each of its clips cuts, where only the last of each kind did.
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

[Unreleased]: https://github.com/motive-rb/Rostrum/compare/rostrum-asobi/v0.5.5...HEAD
[0.5.5]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.5.5
[0.5.4]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.5.4
[0.5.3]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.5.3
[0.5.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.5.2
[0.5.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.5.1
[0.5.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.5.0
[0.4.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.4.0
[0.3.3]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.3.3
[0.3.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.3.2
[0.3.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.3.1
[0.3.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.3.0
[0.2.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.2.2
[0.2.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.2.1
[0.2.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.2.0
[0.1.2]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.1.2
[0.1.1]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.1.1
[0.1.0]: https://github.com/motive-rb/Rostrum/releases/tag/rostrum-asobi/v0.1.0
