require "test_helper"
require "base64"
require "stringio"

class WordTest < ActiveSupport::TestCase
  test "is invalid without a user" do
    word = Word.new(word: "book", meaning: "本")

    assert_not word.valid?
    assert word.errors.of_kind?(:user, :blank)
  end

  test "is valid with a user" do
    assert build_word.valid?
  end

  test "is valid without an image" do
    word = build_word

    assert_not word.image.attached?
    assert word.valid?
  end

  test "accepts a valid PNG image" do
    word = build_word

    word.image.attach(
      io: StringIO.new(png_data),
      filename: "test.png",
      content_type: "image/png"
    )

    assert word.valid?
  end

  test "rejects an invalid image format" do
    word = build_word

    word.image.attach(
      io: StringIO.new("test text"),
      filename: "test.txt",
      content_type: "text/plain"
    )

    assert_not word.valid?
    assert_includes word.errors[:image],
      "はJPEG、PNG、GIF、WebP形式にしてください"
  end

  test "rejects an image larger than 5MB" do
    word = build_word

    word.image.attach(
      io: StringIO.new(png_data + ("\0" * 5.megabytes)),
      filename: "large.png",
      content_type: "image/png"
    )

    assert_not word.valid?
    assert_includes word.errors[:image],
      "は5MB以下にしてください"
  end

  private

  def build_word
    Word.new(
      word: "book",
      meaning: "本",
      user: users(:one)
    )
  end

  def png_data
    Base64.decode64(
      "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII="
    )
  end
end
