import { Controller } from "@hotwired/stimulus"

// Shows a save right away instead of waiting for the server: paints the day's
// square, moves the pressed state to the tapped button, and locks the buttons
// so quick repeat taps can't pile up. A failed save puts everything back.
export default class extends Controller {
  static values = { squareId: String }

  start(event) {
    const submitter = event.detail.formSubmission.submitter
    const color = submitter?.dataset.squareColor
    if (color === undefined) return

    this.buttons = [ ...this.element.querySelectorAll("button") ]
    this.saved = {
      color: this.square?.style.backgroundColor,
      pressed: this.buttons.map((button) => button.getAttribute("aria-pressed"))
    }

    if (this.square) this.square.style.backgroundColor = color
    const clearing = submitter.hasAttribute("data-clears-day")
    this.buttons.forEach((button) => {
      if (button.hasAttribute("aria-pressed")) button.setAttribute("aria-pressed", !clearing && button === submitter)
      button.disabled = true
    })
  }

  end(event) {
    if (!this.saved) return
    if (!event.detail.success) this.restore()
    this.saved = null
  }

  restore() {
    if (this.square) this.square.style.backgroundColor = this.saved.color
    this.buttons.forEach((button, i) => {
      if (this.saved.pressed[i] !== null) button.setAttribute("aria-pressed", this.saved.pressed[i])
      button.disabled = false
    })
  }

  get square() {
    return document.getElementById(this.squareIdValue)
  }
}
