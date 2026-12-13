require "test_helper"

class WordTest < ActiveSupport::TestCase
  test "is invalid without a user" do
    word = Word.new(word: "book", meaning: "本")

    assert_not word.valid?
    assert word.errors.of_kind?(:user, :blank)
  end

  test "is valid with a user" do
    word = Word.new(
      word: "book",
      meaning: "本",
      user: users(:one)
    )

    assert word.valid?
  end

  test "should create word with synonyms" do
    word = users(:one).words.create!(
      word: "happy",
      meaning: "幸せ",
      synonyms_attributes: [
        { name: "glad" },
        { name: "joyful" }
      ]
    )

    assert_equal [ "glad", "joyful" ],
      word.synonyms.reload.pluck(:name).sort
  end

  test "should update existing synonym" do
    word = words(:one)
    synonym = synonyms(:one)

    word.update!(
      synonyms_attributes: [
        { id: synonym.id, name: "updated synonym" }
      ]
    )

    assert_equal "updated synonym", synonym.reload.name
  end

  test "should destroy existing synonym" do
    word = words(:one)
    synonym = synonyms(:one)

    assert_difference("Synonym.count", -1) do
      word.update!(
        synonyms_attributes: [
          { id: synonym.id, _destroy: "1" }
        ]
      )
    end

    assert_not Synonym.exists?(synonym.id)
  end

  test "should reject blank synonym attributes" do
    word = users(:one).words.create!(
      word: "happy",
      meaning: "幸せ",
      synonyms_attributes: [
        { name: "" },
        { name: "glad" }
      ]
    )

    assert_equal [ "glad" ],
      word.synonyms.reload.pluck(:name)
  end
end
