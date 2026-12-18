import { Controller } from "@hotwired/stimulus"

// Marks the grid square for the day shown in the entry editor.
export default class extends Controller {
  static values = { squareId: String }

  connect() {
    this.clear()
    const square = document.getElementById(this.squareIdValue)
    if (!square) return

    square.dataset.selected = ""
    square.setAttribute("aria-current", "date")
  }

  disconnect() {
    this.clear()
  }

  clear() {
    document.querySelectorAll("[data-selected][aria-current=date]").forEach((square) => {
      delete square.dataset.selected
      square.removeAttribute("aria-current")
    })
  }
}
