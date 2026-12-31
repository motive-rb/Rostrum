<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# The asobi extensions

[`gems/asobi/lib/rostrum/asobi/asobi_ext/`](../../gems/asobi/lib/rostrum/asobi/asobi_ext/) contains two monkey patches of asobi, which give its `text` a `weight:` and a `spacing:`. They would be as useful in asobi as they are here, so each stays easy for asobi's maintainer to take: copy one file and require it.

So a patch is one file that opens `module Asobi`, and it shows everything that its option changes. It is under MIT-0, while most of rostrum-asobi is under AGPL-3.0-or-later. It needs only asobi and a Ruby that asobi runs on, 3.2 or later, although this gem needs a later one. It doesn't mention Rostrum.

The two patches repeat the code that edits asobi's player. If they shared it, someone who wanted one option would have to find, read, and copy a second file.

## Tags in the font's names

asobi keeps a string, a size, a font, and an alignment for words, and hands its painters the same. A field for a weight would change that value, every painter, the format of a reel, and the player's check of it. A font's list of names already goes through all of them, and a browser passes over a name it can't find. So each patch puts its option there, as a tag.

The cost is that nothing fails where the tags aren't read. A page whose player wasn't edited shows the words in their font, without the weight or the spacing.

asobi also estimates how wide words are, and neither patch changes the estimate. An effect can cut off words that are spaced far apart. rostrum-asobi's player makes room for them with an edit in `look_drawing.rb`.

## How the gem uses the patches

The gem requires the two files, as anyone would. It writes a font with asobi's `text`, and `FontNames` has a pattern that reads the tags back.

A patch raises `KeyError` when a passage that it edits isn't in the player, with the passage as the error's key. The gem's edits of the player, in `edits.rb`, are prepended after the patches, so `Edits` gets that error and raises `Moved` in its place. The patches must therefore be required first.

The patches' modules are private constants, so a release promises only the two options, as [the public surface](public-surface.md) explains.
