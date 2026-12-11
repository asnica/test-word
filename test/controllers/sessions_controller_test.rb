require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get login_path
    assert_response :success
  end

  test "should log in with valid credentials" do
    post login_path, params: {
      email: users(:one).email,
      password: "password"
    }

    assert_redirected_to main_menu_path
    follow_redirect!
    assert_response :success
  end

  test "should not log in with incorrect password" do
    post login_path, params: {
      email: users(:one).email,
      password: "wrong_password"
    }

    assert_response :unprocessable_entity
  end

  test "should not log in with unknown email" do
    post login_path, params: {
      email: "unknown@example.com",
      password: "password"
    }

    assert_response :unprocessable_entity
  end

  test "should log in with normalized email" do
    post login_path, params: {
      email: " #{users(:one).email.upcase} ",
      password: "password"
    }

    assert_redirected_to main_menu_path
    follow_redirect!
    assert_response :success
  end
end
