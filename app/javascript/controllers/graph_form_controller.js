import { Controller } from "@hotwired/stimulus"

// The new graph form: shows the activity fields only for activity graphs and
// the square color only for count graphs, and adds or removes activity rows.
export default class extends Controller {
  static targets = ["mode", "activities", "countColor", "list", "template"]
  static values = { colors: Array, placeholders: Array }

  connect() {
    this.modeChanged()
  }

  modeChanged() {
    if (!this.hasActivitiesTarget) return

    const activity = this.modeTargets.find((radio) => radio.checked)?.value === "activity"
    this.#show(this.activitiesTarget, activity)
    this.#show(this.countColorTarget, !activity)
  }

  add() {
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, Date.now().toString())
    this.listTarget.insertAdjacentHTML("beforeend", html)

    const row = this.listTarget.lastElementChild
    const index = this.listTarget.children.length - 1
    row.querySelector("input[type=color]").value = this.colorsValue[index % this.colorsValue.length]
    const name = row.querySelector("input[type=text]")
    name.placeholder = this.placeholdersValue[index % this.placeholdersValue.length]
    name.focus()
  }

  remove(event) {
    event.currentTarget.closest("[data-graph-form-row]").remove()
  }

  // Disabled fields aren't submitted, so a count graph never sends activities.
  #show(fieldset, on) {
    fieldset.hidden = !on
    fieldset.disabled = !on
  }
}
