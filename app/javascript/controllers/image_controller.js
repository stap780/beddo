import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"

export default class extends Controller {
  static targets = ["filesInput"]
  static values = {
    fieldPrefix: String,
    frameId: String,
  }

  triggerFileInput(event) {
    event.preventDefault()
    this.filesInputTarget.click()
  }

  uploadFile() {
    const input = this.filesInputTarget
    const url = input.dataset.directUploadUrl
    const existingCount = this._itemsCount()

    Array.from(input.files).forEach((file, index) => {
      const upload = new DirectUpload(file, url)
      upload.create((error, blob) => {
        if (error) {
          alert(error)
        } else {
          this._appendUploadedImage(blob, existingCount + index + 1, existingCount + index === 0)
        }
      })
    })

    input.value = ""
  }

  async _appendUploadedImage(blob, position, main) {
    await fetch("/images/upload", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Accept": "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content,
      },
      body: JSON.stringify({
        blob_signed_id: blob.signed_id,
        field_prefix: this.fieldPrefixValue,
        frame_id: this.frameIdValue,
        position: position,
        main: main,
      }),
    }).then((response) => response.text())
      .then((html) => Turbo.renderStreamMessage(html))
  }

  _itemsCount() {
    return this.element.querySelectorAll("[data-image-item]").length
  }
}
