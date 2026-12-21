// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// iOS Safari only shows :active pressed styles once the page listens for touches.
document.addEventListener("touchstart", () => {}, { passive: true })
