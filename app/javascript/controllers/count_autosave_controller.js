import { Controller } from "@hotwired/stimulus"

// Saves a count entry without a Save button. Typing saves on change (blur or
// Enter); taps on the stepper buttons are debounced so rapid taps save once.
export default class extends Controller {
  static targets = ["input", "status"]
  static values = { delay: { type: Number, default: 600 } }

  disconnect() {
    clearTimeout(this.timeout)
  }

  increment() {
    this.step(1)
  }

  decrement() {
    this.step(-1)
  }

  save() {
    clearTimeout(this.timeout)
    const input = this.inputTarget
    if (input.value === input.defaultValue || !input.checkValidity()) return

    if (this.hasStatusTarget) this.statusTarget.textContent = "Saving…"
    this.element.requestSubmit()
  }

  step(amount) {
    const current = parseInt(this.inputTarget.value, 10) || 0
    const min = parseInt(this.inputTarget.min, 10) || 1
    this.inputTarget.value = Math.max(min, current + amount)

    if (this.hasStatusTarget) this.statusTarget.textContent = ""
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.save(), this.delayValue)
  }
}
