import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"

export default class extends Controller {
  static targets = ["filesInput"]
  static values = {
    attachUrl: String,
    frameId: String,
  }

  triggerFileInput(event) {
    event.preventDefault()
    this.filesInputTarget.click()
  }

  uploadFile() {
    const input = this.filesInputTarget
    const url = input.dataset.directUploadUrl

    Array.from(input.files).forEach((file) => {
      const upload = new DirectUpload(file, url)
      upload.create((error, blob) => {
        if (error) {
          alert(error)
        } else {
          this._attachBlob(blob.signed_id)
        }
      })
    })

    input.value = ""
  }

  async _attachBlob(blobSignedId) {
    await fetch(this.attachUrlValue, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content,
      },
      body: JSON.stringify({ blob_signed_id: blobSignedId }),
    })
      .then((response) => response.text())
      .then((html) => Turbo.renderStreamMessage(html))
  }
}
