import { Controller } from "@hotwired/stimulus"

// Saves a count entry without a Save button. Typing and stepper taps are
// debounced so a burst of changes saves once; blur or Enter saves right away.
export default class extends Controller {
  static targets = ["input", "status"]
  static values = { delay: { type: Number, default: 600 }, clearable: Boolean }

  // The save response replaces this form, so keep focus in the field if the
  // person was still in it.
  static refocusId = null

  connect() {
    if (this.constructor.refocusId !== this.inputTarget.id) return

    this.constructor.refocusId = null
    this.inputTarget.focus()
  }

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
    if (input.value === input.defaultValue) return

    if (this.clearableValue && Number(input.value) === 0) {
      if (input.defaultValue === "") return
      this.element.querySelector("input[name=_method]").value = "delete"
    } else if (!input.checkValidity() || Number(input.value) < 1) {
      return
    }

    if (this.hasStatusTarget) this.statusTarget.textContent = "Saving…"
    if (document.activeElement === input) this.constructor.refocusId = input.id
    this.element.requestSubmit()
  }

  step(amount) {
    const current = parseInt(this.inputTarget.value, 10) || 0
    const min = parseInt(this.inputTarget.min, 10) || 1
    this.inputTarget.value = Math.max(min, current + amount)

    this.queue()
  }

  queue() {
    if (this.hasStatusTarget) this.statusTarget.textContent = ""
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.save(), this.delayValue)
  }
}
