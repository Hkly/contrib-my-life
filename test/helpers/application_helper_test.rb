require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "every launch screen link has an image" do
    hrefs = launch_screen_tags("system").scan(/href="([^"]+)"/).flatten

    assert_equal LAUNCH_SCREENS.size * 2, hrefs.size
    hrefs.each { |href| assert Rails.public_path.join(href.delete_prefix("/")).exist?, "missing #{href}" }
  end

  test "a chosen theme only links its own launch screens" do
    assert_no_match "light-", launch_screen_tags("dark")
  end
end
