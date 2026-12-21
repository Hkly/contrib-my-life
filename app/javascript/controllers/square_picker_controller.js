import { Controller } from "@hotwired/stimulus"

// Outlines the day's square as soon as it's tapped (or picked with the day
// arrows), before the entry editor finishes loading.
export default class extends Controller {
  pick(event) {
    const link = event.target.closest("[data-picks-square]")
    if (!link) return

    const square = document.getElementById(link.dataset.picksSquare)
    if (!square) return

    document.querySelectorAll("[data-selected][aria-current=date]").forEach((selected) => {
      delete selected.dataset.selected
      selected.removeAttribute("aria-current")
    })
    square.dataset.selected = ""
    square.setAttribute("aria-current", "date")
  }
}
