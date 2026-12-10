require "test_helper"

class WordTagTest < ActiveSupport::TestCase
  test "word and tag combination must be unique" do
    word_tag = WordTag.new(word: words(:one), tag: tags(:one))

    assert_not word_tag.valid?
    assert word_tag.errors.of_kind?(:word_id, :taken)
  end

  test "word can have different tags" do
    tag = Tag.create!(name: "New Tag", user: users(:one))
    word_tag = WordTag.new(word: words(:one), tag: tag)

    assert word_tag.save
  end

  test "database prevents duplicate word and tag combinations" do
    word_tag = WordTag.new(word: words(:one), tag: tags(:one))

    assert_raises ActiveRecord::RecordNotUnique do
      word_tag.save!(validate: false)
    end
  end
end
