# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for Step, Apple's Objective-C APIs from Ruby, which runs only on a
# Mac: a module that keeps each call to a C function, by name and arguments,
# and answers the few whose answers the camera reads.
module StandInStep
  Matrix = Data.define(:a, :b, :c, :d, :tx, :ty)
  Data_ = Data.define(:bytes) do
    def read_bytes(count) = bytes * count
  end
  # A struct type: Step::CGRect[0, 0, 4, 2] is the struct's fields.
  Struct_ = Data.define(:name) do
    def [](*fields) = [name, *fields]
  end
  # An Objective-C class, answering its messages with what they were sent.
  Class_ = Data.define(:name) do
    def alloc = self
    def init_with_string(text, attributes:) = [name, text, attributes]
    def data_with_bytes(bytes, length:) = [name, bytes, length]
  end

  ANSWERS = Ractor.make_shareable({
CGBitmapContextGetData: Data_.new("\x7F".b),
CTLineGetTypographicBounds: 30.0,
CTFontGetAscent: 9.3,
CTFontGetDescent: 2.4,
CTFontGetCapHeight: 6.5,
CTFontCopyFamilyName: ".AppleSystemUIFont",
CGBitmapContextGetBytesPerRow: 16,
CGBitmapContextGetHeight: 2,
})

  # A frame drawn at twice its size, y growing up.
  DOUBLED = Matrix.new(2.0, 0.0, 0.0, -2.0, 0.0, 4.0)

  # +ctm+ is the context's matrix, whatever is concatenated to it.
  def self.new(ctm = DOUBLED) = Module.new do
    extend StandInStep
    keep(ANSWERS.merge(CGContextGetCTM: ctm))
    %i[CGRect CGSize CGAffineTransform].each { const_set(it, Struct_.new(it)) }
    %i[NSData NSAttributedString].each { const_set(it, Class_.new(it)) }
    %i[
      KCGColorSpaceSRGB
      KCGImageAlphaPremultipliedLast
      KCGLineJoinRound
      KCGLineCapRound
      KCGInterpolationHigh
      KCGBlendModeDestinationIn
      KCGBlendModeMultiply
      KCGBlendModePlusLighter
      KCTFontAttributeName
      KCTForegroundColorFromContextAttributeName
      KCTKernAttributeName
      KCTFontFamilyNameAttribute
      KCTFontTraitsAttribute
      KCTFontWeightTrait
      KCTFontUIFontSystem
].each { const_set(it, it) }
  end

  # What a test reads and changes is kept in the methods themselves, since on
  # Ruby 4.0 only the main Ractor can set a module's instance variables.
  def keep(answers)
    calls = []
    define_singleton_method(:calls) { calls }
    define_singleton_method(:answers) { answers }
  end

  def framework(name) = calls << [:framework, name]

  def method_missing(name, *arguments) = name.start_with?("CG", "CT") ? (calls << [name, *arguments]) && answers.fetch(name, name) : super

  def respond_to_missing?(name, all) = name.start_with?("CG", "CT") || super

  def named(name) = calls.select { it.first == name }
end
