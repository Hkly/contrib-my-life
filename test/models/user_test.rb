require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "requires a valid email_address" do
    user = User.new(email_address: "not-an-email", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "is invalid"
  end

  test "requires a password of at least 8 characters" do
    user = User.new(email_address: "short@example.com", password: "short")
    assert_not user.valid?
    assert_includes user.errors[:password], "is too short (minimum is 8 characters)"
  end

  test "normalizes a browser time zone to its Rails name" do
    assert_equal "Pacific Time (US & Canada)", User.new(time_zone: "America/Los_Angeles").time_zone
  end

  test "defaults a blank time zone to UTC" do
    assert_equal "UTC", User.new(time_zone: "").time_zone
  end

  test "rejects an unknown time zone" do
    user = User.new(email_address: "tz@example.com", password: "password123", time_zone: "Mars/Olympus_Mons")
    assert_not user.valid?
    assert_includes user.errors[:time_zone], "is not a valid time zone"
  end
end
