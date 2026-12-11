require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get users_new_url
    assert_response :success
  end

  test "should create user" do
    assert_difference("User.count", 1) do
      post users_url, params: {
        user: {
          name: "ControllerTest User",
          email: "controller-test@example.com",
          password: "password",
          password_confirmation: "password"
        }
      }
    end

    assert_redirected_to main_menu_path
  end

  test "guest can access root" do
    get root_path

    assert_response :success
  end

  test "logged in user is redirected from root to main menu" do
    post login_path, params: {
      email: users(:one).email,
      password: "password"
    }

    assert_redirected_to main_menu_path

    get root_path

    assert_redirected_to main_menu_path
  end
end
