import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["ozonField", "wbField"]

  connect() {
    this.toggle()
  }

  toggle() {
    const source = this.element.querySelector("[name='catalog_import[source]']")?.value
    this.ozonFieldTarget.classList.toggle("hidden", source !== "ozon")
    this.wbFieldTarget.classList.toggle("hidden", source !== "wb")
  }
}
