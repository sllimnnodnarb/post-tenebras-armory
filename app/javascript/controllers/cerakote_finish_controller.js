import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["option"]
  static values = { imageSelector: String }

  connect() {
    this.preload()
    this.boundReset = () => this.resetSelection()
    window.addEventListener("cerakote:reset", this.boundReset)
  }

  disconnect() {
    window.removeEventListener("cerakote:reset", this.boundReset)
  }

  select(event) {
    const button = event.currentTarget
    const src = button.dataset.cerakoteFinishSrc
    const image = this.imageElement()
    if (!image || !src) return

    this.markSelected(button)
    if (image.getAttribute("src") === src || image.src.endsWith(src)) return

    image.style.transition = "opacity 180ms ease"
    image.style.opacity = "0"

    window.setTimeout(() => {
      const reveal = () => { image.style.opacity = "1" }
      image.addEventListener("load", reveal, { once: true })
      image.src = src
      image.alt = button.dataset.cerakoteFinishAlt || image.alt
      if (image.complete) reveal()
    }, 180)
  }

  preload() {
    this.optionTargets.forEach((button) => {
      const src = button.dataset.cerakoteFinishSrc
      if (!src) return
      const image = new Image()
      image.src = src
    })
  }

  markSelected(selected) {
    this.optionTargets.forEach((button) => {
      const active = button === selected
      button.classList.toggle("is-selected", active)
      button.setAttribute("aria-pressed", active ? "true" : "false")
    })
  }

  resetSelection() {
    this.optionTargets.forEach((button) => {
      button.classList.remove("is-selected")
      button.setAttribute("aria-pressed", "false")
    })
  }

  imageElement() {
    if (this.imageSelectorValue) return document.querySelector(this.imageSelectorValue)
    return this.element.querySelector("[data-cerakote-finish-image]")
  }
}
