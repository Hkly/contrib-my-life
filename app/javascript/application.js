// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// iOS Safari only shows :active pressed styles once the page listens for touches.
document.addEventListener("touchstart", () => {}, { passive: true })

// Tells the page transition CSS what kind of move this is. Links can say "tab" or "back";
// other links push, and form submits fade. Turbo marks browser back itself.
const root = document.documentElement
document.addEventListener("turbo:click", ({ target }) => {
  root.dataset.navTransition = target.closest("[data-nav-transition]")?.dataset.navTransition || "push"
})
document.addEventListener("turbo:submit-start", () => { root.dataset.navTransition = "fade" })
document.addEventListener("turbo:submit-end", ({ detail }) => {
  if (!detail.fetchResponse?.redirected) delete root.dataset.navTransition
})
document.addEventListener("turbo:load", () => { delete root.dataset.navTransition })
