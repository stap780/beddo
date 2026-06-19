import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["position", "hposition"]
  static values = {
    reorderUrl: String,
  }

  connect() {
    this.draggedItem = null
  }

  dragStart(event) {
    this.draggedItem = event.currentTarget
    event.currentTarget.classList.add("opacity-50")
    event.dataTransfer.effectAllowed = "move"
  }

  dragOver(event) {
    event.preventDefault()

    const target = event.currentTarget
    if (!this.draggedItem || target === this.draggedItem) return

    const rect = target.getBoundingClientRect()
    const placeAfter = event.clientX > rect.left + rect.width / 2
    this.element.insertBefore(this.draggedItem, placeAfter ? target.nextSibling : target)
  }

  dragEnd(event) {
    event.currentTarget.classList.remove("opacity-50")
    this.draggedItem = null
    this.updatePositions()

    if (this.hasReorderUrlValue) {
      this.persistOrder()
    }
  }

  updatePositions() {
    this.positionTargets.forEach((position, index) => {
      position.innerText = index + 1
    })

    this.hpositionTargets.forEach((position, index) => {
      position.value = index + 1
    })
  }

  async persistOrder() {
    const imageIds = Array.from(this.element.querySelectorAll("[data-image-id]"))
      .map((element) => element.dataset.imageId)

    if (imageIds.length === 0) return

    await fetch(this.reorderUrlValue, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        Accept: "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content,
      },
      body: JSON.stringify({ image_ids: imageIds }),
    })
      .then((response) => response.text())
      .then((html) => Turbo.renderStreamMessage(html))
  }
}
