import { Controller } from "@hotwired/stimulus"

// Fills the emoji field from a set of quick picks. Picking the selected emoji again clears it.
// The picks open as a dropdown from the field on devices with a mouse. Touch screens use the emoji keyboard instead.
export default class extends Controller {
  static targets = ["input", "option", "panel"]

  connect() {
    this.sync()
    if (this.isDropdown) this.close()
  }

  open() {
    if (!this.isDropdown) return

    this.panelTarget.dataset.open = ""
    this.inputTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    delete this.panelTarget.dataset.open
    this.inputTarget.setAttribute("aria-expanded", "false")
  }

  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  closeOnFocusOut(event) {
    if (!this.element.contains(event.relatedTarget)) this.close()
  }

  // Keeps focus in the field so clicking a pick doesn't blur it and close the dropdown first.
  keepFocus(event) {
    event.preventDefault()
  }

  pick(event) {
    const emoji = event.currentTarget.dataset.emoji
    this.inputTarget.value = this.inputTarget.value === emoji ? "" : emoji
    this.sync()
    this.close()
  }

  sync() {
    const value = this.inputTarget.value.trim()
    for (const option of this.optionTargets) {
      option.setAttribute("aria-pressed", option.dataset.emoji === value)
    }
  }

  get isDropdown() {
    return window.matchMedia("(pointer: fine)").matches
  }
}
