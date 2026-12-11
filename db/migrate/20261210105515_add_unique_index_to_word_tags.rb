class AddUniqueIndexToWordTags < ActiveRecord::Migration[8.1]
  def change
    add_index :word_tags, [ :word_id, :tag_id ], unique: true
  end
end
