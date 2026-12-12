
require "test_helper"

class RankingsControllerTest < ActionDispatch::IntegrationTest
  def login_as(user)
    post login_path, params: {
      email: user.email,
      password: "password"
    }

    assert_redirected_to main_menu_path
  end

  test "should redirect to login when not logged in" do
    get rankings_url

    assert_redirected_to login_path
  end

  test "should rank users using only completed quizzes" do
    login_as(users(:one))

    get rankings_url

    assert_response :success

    assert_select "tbody tr", count: 1
    assert_select "tbody tr td", text: "Test User"
    assert_select "tbody tr td", text: "0.0％"
    assert_select "tbody tr td", text: "1位"

    assert_select "tbody tr td", text: "Test User Two", count: 0
  end

  test "should rank users by correct rate" do
    quizzes(:two).update!(completed: true)

    login_as(users(:one))

    get rankings_url

    assert_response :success

    assert_select "tbody tr", count: 2

    assert_select "tbody tr:nth-child(1)" do
      assert_select "td", text: "1位"
      assert_select "td", text: "Test User Two"
      assert_select "td", text: "100.0％"
    end

    assert_select "tbody tr:nth-child(2)" do
      assert_select "td", text: "2位"
      assert_select "td", text: "Test User"
      assert_select "td", text: "0.0％"
    end
  end

  test "should rank users by correct count when correct rates are equal" do
    quizzes(:two).update!(completed: true)

    quiz_questions(:one).update!(
      selected_answer: quiz_questions(:one).correct_answer
    )

    quizzes(:one).quiz_questions.create!(
      word: words(:two),
      position: 2,
      selected_answer: "MyString",
      correct_answer: "MyString"
    )

    login_as(users(:one))

    get rankings_url

    assert_response :success

    assert_select "tbody tr:nth-child(1)" do
      assert_select "td", text: "1位"
      assert_select "td", text: "Test User"
      assert_select "td", text: "100.0％"
    end

    assert_select "tbody tr:nth-child(2)" do
      assert_select "td", text: "2位"
      assert_select "td", text: "Test User Two"
      assert_select "td", text: "100.0％"
    end

    assert_select "p", text: /2問中\s*2問正解/
  end

    test "should assign the same rank to users with equal scores" do
    quizzes(:two).update!(completed: true)

    quiz_questions(:one).update!(
      selected_answer: quiz_questions(:one).correct_answer
    )

    third_user = User.create!(
      name: "Test User Three",
      email: "test3@example.com",
      password: "password",
      password_confirmation: "password"
    )

    third_word = third_user.words.create!(
      word: "apple",
      meaning: "りんご"
    )

    third_quiz = third_user.quizzes.create!(completed: true)

    third_quiz.quiz_questions.create!(
      word: third_word,
      position: 1,
      selected_answer: "みかん",
      correct_answer: "りんご"
    )

    login_as(users(:two))

    get rankings_url

    assert_response :success
    assert_select "tbody tr", count: 3

    assert_select "tbody tr:nth-child(1)" do
      assert_select "td", text: "1位"
      assert_select "td", text: "100.0％"
    end

    assert_select "tbody tr:nth-child(2)" do
      assert_select "td", text: "1位"
      assert_select "td", text: "100.0％"
    end

    assert_select "tbody tr:nth-child(3)" do
      assert_select "td", text: "3位"
      assert_select "td", text: "Test User Three"
      assert_select "td", text: "0.0％"
    end

    assert_select "p", text: /1位でした/
  end
end
