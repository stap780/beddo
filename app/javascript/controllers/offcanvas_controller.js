import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this._closing = false
    this._frame = this.element

    this._observer = new MutationObserver(() => this._sync())
    this._observer.observe(this._frame, { childList: true, subtree: true })

    this._beforeRender = (event) => {
      if (event.target === this._frame) this._deferOpen()
    }
    this._afterLoad = (event) => {
      if (event.target === this._frame) this._deferOpen()
    }

    addEventListener("turbo:before-frame-render", this._beforeRender)
    addEventListener("turbo:frame-load", this._afterLoad)
    this._sync()
  }

  disconnect() {
    this._observer?.disconnect()
    removeEventListener("turbo:before-frame-render", this._beforeRender)
    removeEventListener("turbo:frame-load", this._afterLoad)
  }

  open() {
    this._query()
    if (!this._panel || !this._backdrop) return

    this._backdrop.classList.remove("hidden")
    requestAnimationFrame(() => this._backdrop.classList.remove("opacity-0"))
    this._panel.classList.remove("translate-x-full")
  }

  close() {
    if (this._closing) return
    this._closing = true
    this._query()
    if (!this._panel || !this._backdrop) {
      this._closing = false
      return
    }

    this._panel.classList.add("translate-x-full")
    this._backdrop.classList.add("opacity-0")

    setTimeout(() => {
      this._backdrop.classList.add("hidden")
      this._frame.innerHTML = ""
      this._closing = false
    }, 250)
  }

  _query() {
    this._backdrop = this._frame.querySelector("[data-offcanvas-backdrop]")
    this._panel = this._frame.querySelector("[data-offcanvas-panel]")
  }

  _deferOpen() {
    requestAnimationFrame(() => this.open())
  }

  _sync() {
    if (this._frame.innerHTML.trim().length > 0) this.open()
  }
}
