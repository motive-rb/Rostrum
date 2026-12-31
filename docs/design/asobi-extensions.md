<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# The asobi extensions

The files in [`gems/asobi/lib/rostrum/asobi/asobi_ext/`](../../gems/asobi/lib/rostrum/asobi/asobi_ext/) give asobi's `text` two options that are useful without Rostrum: `weight:` and `spacing:`. They are under MIT-0, while most of rostrum-asobi is under AGPL-3.0-or-later, so that anyone can put either option into asobi or into other code.

## Taking one option

The weight is `text_weight.rb`, and the spacing is `text_spacing.rb`. Each shows what its option changes in asobi. Every other file in the folder is code that both need. So to take one option, copy the folder without the other option's file, and require the file of the one you want. The signatures are at the matching paths under [`sig/_internal/`](../../gems/asobi/sig/_internal/rostrum/asobi/asobi_ext/), and that of `Moved` is under [`sig/`](../../gems/asobi/sig/rostrum/asobi/asobi_ext/edits.rbs).

The files fit asobi 0.5.1. With a release whose player differs where an option edits it, making a page raises `Moved`. The Ruby side has no such check: `text` and the SVG writer are changed by `prepend`, so compare those two methods with a later release's.

A copy still says that it is rostrum-asobi, in its namespace and in the message of `Moved`.

## Tags in the font's names

asobi keeps a string, a size, a font, and an alignment for words, and hands its painters the same. A field for a weight would change that value, every painter, the format of a reel, and the player's check of it. A font's list of names already goes through all of them, and a browser passes over a name it can't find. So each option is written there as a tag.

The cost is that nothing fails where the tags aren't read. A page whose player wasn't edited shows the words in their font, without the weight or the spacing.

An option doesn't prepend a method of its own to `text`, though that would keep more of it in one file. With two such methods, the order in which the files were loaded would decide which bad value is reported first, and in which order the tags are written.

## What the options leave alone

asobi estimates how wide words are from their letters and their size, and neither option changes the estimate. Words that are bold or widely spaced can be wider than asobi's box for them, so a page or a look's effects can cut them off. rostrum-asobi's player makes room for them in a look, with an edit in `look_drawing.rb`, which a copy of the folder doesn't have.

The gem's other edits of the player are outside the folder, since neither option needs them.

## Dependencies

The rest of rostrum-asobi uses the folder: it writes a `Rostrum::Font` with `text`, reads the tags back, and its other edits of the player go through `Edits`. A file in the folder must not use the rest of the gem, or rostrum.

That is why two classes have the same six fields. `TaggedSVG::Words` and `Texts::Painted` each hold what asobi hands a painter for words, one for the SVG writer and one for the reader of asobi's pictures. The reader could use the first, but then the folder would have to answer questions that only Rostrum asks.

The folder's constants are private, as [the public surface](public-surface.md) explains, except for `Moved`, which callers rescue.
