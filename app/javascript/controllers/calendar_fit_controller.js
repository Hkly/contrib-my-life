import { Controller } from "@hotwired/stimulus"

const COLUMN_PITCH = 15 // 12px square + 3px gap
const GAP = 3

// Sizes the calendar to a whole number of week columns and snaps the sideways scroll to columns,
// so no square is cut off at either edge. Starts scrolled to the most recent weeks.
export default class extends Controller {
  static targets = ["scroller", "grid"]

  connect() {
    this.observer = new ResizeObserver(() => this.fit())
    this.observer.observe(this.element.parentElement)
  }

  disconnect() {
    this.observer.disconnect()
  }

  fit() {
    const parent = this.element.parentElement
    const style = getComputedStyle(parent)
    const available = parent.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight)
    const weeks = Math.ceil(this.gridTarget.children.length / 7)

    this.scrollerTarget.scrollLeft = 0
    const labelsWidth = this.gridTarget.getBoundingClientRect().left - this.scrollerTarget.firstElementChild.getBoundingClientRect().left
    const columns = Math.max(1, Math.min(weeks, Math.floor((available - labelsWidth + GAP) / COLUMN_PITCH)))

    this.element.style.width = `${labelsWidth + columns * COLUMN_PITCH - GAP}px`
    this.scrollerTarget.style.scrollPaddingLeft = `${labelsWidth + this.scrollerPadding}px`
    this.scrollerTarget.scrollLeft = this.scrollerTarget.scrollWidth
  }

  get scrollerPadding() {
    return parseFloat(getComputedStyle(this.scrollerTarget).paddingLeft) || 0
  }
}
