require "test_helper"

class SynonymTest < ActiveSupport::TestCase
  test "should save valid synonym" do
    synonym = Synonym.new(
      name: "similar word",
      word: words(:one)
    )

    assert synonym.save
  end

  test "should not save synonym without name" do
    synonym = Synonym.new(
      name: "",
      word: words(:one)
    )

    assert_not synonym.save
    assert synonym.errors.of_kind?(:name, :blank)
  end

  test "should not save synonym with same name for the same word" do
    synonym = Synonym.new(
      name: synonyms(:one).name,
      word: words(:one)
    )

    assert_not synonym.save
    assert synonym.errors.of_kind?(:name, :taken)
  end

  test "should allow same synonym name for different words" do
    Synonym.create!(
      name: "similar word",
      word: words(:one)
    )

    synonym = Synonym.new(
      name: "similar word",
      word: words(:two)
    )

    assert synonym.save
  end
end
