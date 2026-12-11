require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "name is required" do
    user = build_user(name: "")
    assert_not user.valid?
    assert user.errors.of_kind?(:name, :blank)
  end

  test "email is required" do
    user = build_user(email: "")
    assert_not user.valid?
    assert user.errors.of_kind?(:email, :blank)
  end

  test "email must be unique" do
    build_user.save!

    user = build_user
    assert_not user.valid?
    assert user.errors.of_kind?(:email, :taken)
  end

  test "valid user" do
    assert build_user.valid?
  end

  test "invalid email format" do
    user = build_user(email: "invalid-email")
    assert_not user.valid?
    assert user.errors.of_kind?(:email, :invalid)
  end

  test "email is normalized" do
    user = build_user(email: " TEST@EXAMPLE.COM ")
    assert_equal "test@example.com", user.email
  end

  test "normalized email must be unique" do
    build_user.save!

    user = build_user(email: " TEST@EXAMPLE.COM ")
    assert_not user.valid?
    assert user.errors.of_kind?(:email, :taken)
  end

  test "database prevents duplicate emails" do
    build_user.save!

    assert_raises ActiveRecord::RecordNotUnique do
      build_user.save!(validate: false)
    end
  end

    test "password must be at least six characters" do
    user = build_user(password: "12345", password_confirmation: "12345")

    assert_not user.valid?
    assert user.errors.of_kind?(:password, :too_short)
  end

  test "six character password is valid" do
    user = build_user(password: "123456", password_confirmation: "123456")

    assert user.valid?
  end

  test "password is required for new users" do
    user = build_user(password: nil, password_confirmation: nil)

    assert_not user.valid?
    assert user.errors.of_kind?(:password, :blank)
  end

  test "user can be updated without changing password" do
    user = build_user
    user.save!
    user.reload

    assert user.update(name: "Updated User")
  end

  private

  def build_user(**attributes)
    User.new({
      name: "Valid User",
      email: "test@example.com",
      password: "password",
      password_confirmation: "password"
    }.merge(attributes))
  end
end
