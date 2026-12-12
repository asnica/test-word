class RankingsController < ApplicationController
  before_action :require_login

  def index
    users = User.with_quiz_stats

    previous_score = nil
    rank = 0

    @rankings = users.map.with_index do |user, index|
      score = [ user.correct_rate, user.correct_count ]

      if score != previous_score
        rank = index + 1
      end

      previous_score = score

      {
        user: user,
        total_count: user.total_count,
        correct_count: user.correct_count,
        correct_rate: user.correct_rate.to_f,
        rank: rank
      }
    end

    @my_ranking = @rankings.find do |ranking|
      ranking[:user].id == current_user.id
    end
  end
end
