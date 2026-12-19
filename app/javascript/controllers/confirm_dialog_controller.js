import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Replaces the browser's confirm() for data-turbo-confirm, so the prompt matches the app
// and works in embedded browsers that don't support native dialogs.
export default class extends Controller {
  static targets = [ "message", "confirmButton" ]

  connect() {
    Turbo.config.forms.confirm = (message, element) => this.ask(message, element)
  }

  disconnect() {
    delete Turbo.config.forms.confirm
  }

  ask(message, element) {
    this.messageTarget.textContent = message
    this.confirmButtonTarget.textContent = element?.dataset.confirmButton || "Confirm"
    this.element.returnValue = ""
    this.element.showModal()

    return new Promise(resolve => {
      this.element.addEventListener("close", () => resolve(this.element.returnValue === "confirm"), { once: true })
    })
  }

  // Clicking the backdrop (outside the panel) cancels.
  backdropClick(event) {
    if (event.target === this.element) this.element.close()
  }
}
