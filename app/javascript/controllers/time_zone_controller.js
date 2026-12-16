import { Controller } from "@hotwired/stimulus"

// Fills a hidden field with the browser's IANA time zone, e.g. "America/Los_Angeles".
export default class extends Controller {
  connect() {
    const timeZone = Intl.DateTimeFormat().resolvedOptions().timeZone
    if (timeZone) this.element.value = timeZone
  }
}
