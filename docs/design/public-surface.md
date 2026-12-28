<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# The public surface

What someone can name of a gem, type-check against, and look up in the reference is what a release promises them. Each gem's `public_names_test.rb` lists those names. Everything else is private.

## Constants

`private_constant` sits beside each private class, module, or constant, and not in one list that a new file could miss.

Ruby refuses a qualified name of a private constant wherever the reference is, the gem's methods included. So code reaches a private constant by its bare name, from inside the namespace that holds it. What reopens another library's class to add to it, such as a `prepend` into one of asobi's, is written there too.

## Signatures

RBS has no visibility for a class. It does leave out the signature files under a folder whose name starts with `_` when it loads a gem's for someone else's project, so private signatures live in the gem's `sig/_internal/`, at the paths they would have under `sig/`. Steep reads both, and checks the code against every signature. The public files also validate alone.

RDoc gives a page to every class it reads, private ones too, and ignores `:nodoc:` in a signature file. So the documentation site and the doc coverage check read the public signature files, and neither `lib/` nor `sig/_internal/`.

A public signature can't mention what is private, even as a superclass or an included module. A value built on `Kept`, such as `Rect`, is declared there as a `Data`, and each method it gets from a private module is declared on the class. The file under `_internal/` reopens the class and includes the module. What every picture answers is told in full once, on `Rostrum`'s page, and in short on each picture's class.

A method that is there only for another part of a gem stays callable, since Ruby has no visibility for that, and its signature lives under `_internal/`.

`rake surface` fails when a public signature declares a private constant, when a public constant has no public signature, and when the public signatures don't validate without the private ones. It doesn't look at methods: which side a method's signature is on is for review to catch.

## Ractors

A Ractor other than the main one can read a constant only when everything in it is frozen, and nobody outside a gem can freeze a private one. So each constant that making or drawing a picture reads is shared whole where it is defined, and a test makes and draws pictures in a second Ractor.

The projector's command and the asobi camera don't run outside the main Ractor, whatever this repository's constants hold: they read constants of Ruby's libraries and of asobi that aren't shareable.
