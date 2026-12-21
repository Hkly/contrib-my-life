import { Controller } from "@hotwired/stimulus"

// Toasts drop in from above on wide screens and rise from below on phones.
const HIDDEN = ["opacity-0", "-translate-y-2", "max-sm:translate-y-2"]

// Slides a toast in, then removes it after dismissAfter ms (0 keeps it until dismissed).
export default class extends Controller {
  static values = { dismissAfter: Number }

  connect() {
    requestAnimationFrame(() => this.element.classList.remove(...HIDDEN))
    if (this.dismissAfterValue > 0) {
      this.timeout = setTimeout(() => this.dismiss(), this.dismissAfterValue)
    }
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  dismiss() {
    clearTimeout(this.timeout)
    this.element.classList.add(...HIDDEN)
    setTimeout(() => this.element.remove(), 300)
  }
}
