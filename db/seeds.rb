# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# デモ用ユーザーと単語データを作成する
if ENV["DEMO_PASSWORD"].present?
  ActiveRecord::Base.transaction do
    user = User.find_or_create_by!(email: "demo@example.com") do |u|
      u.name = "デモユーザー"
      u.password = ENV.fetch("DEMO_PASSWORD")
    end

    words = {
      "apple" => "りんご",
      "banana" => "バナナ",
      "orange" => "オレンジ",
      "dog" => "犬",
      "cat" => "猫",
      "bird" => "鳥",
      "book" => "本",
      "water" => "水",
      "school" => "学校",
      "flower" => "花",
      "mountain" => "山",
      "river" => "川"
    }

    words.each do |word, meaning|
      user.words.find_or_create_by!(word: word) do |w|
        w.meaning = meaning
      end
    end
  end
end
