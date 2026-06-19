import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    url: String,
    frame: String,
    featureableType: String,
    productId: String,
    variantId: String,
  }

  updateCharacteristic(event) {
    const frame = document.getElementById(this.frameValue)
    if (!frame) return

    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("property_id", event.target.value)
    url.searchParams.set("turbo_frame_id", this.frameValue)

    if (this.hasFeatureableTypeValue) {
      url.searchParams.set("featureable_type", this.featureableTypeValue)
    }

    if (this.hasProductIdValue && this.productIdValue) {
      url.searchParams.set("product_id", this.productIdValue)
    }

    if (this.hasVariantIdValue && this.variantIdValue) {
      url.searchParams.set("variant_id", this.variantIdValue)
    }

    frame.src = url.toString()
    frame.reload()
  }
}
