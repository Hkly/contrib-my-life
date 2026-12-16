import { Controller } from "@hotwired/stimulus"

// Shows the most recent weeks first when the calendar is wider than its container.
export default class extends Controller {
  connect() {
    this.element.scrollLeft = this.element.scrollWidth
  }
}
