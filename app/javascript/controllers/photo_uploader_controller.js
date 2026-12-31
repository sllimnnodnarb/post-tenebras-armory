import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"

export default class extends Controller {
  static targets = [ "gallery", "dropzone", "input", "errors", "status", "card" ]
  static values = {
    directUploadUrl: String,
    maxBytes: Number,
    acceptedTypes: Array
  }

  connect() {
    this.uploadsInFlight = 0
    this.dragCard = null
    this.form = this.element.closest("form")
    this.boundSubmit = this.onSubmit.bind(this)
    this.form?.addEventListener("submit", this.boundSubmit)
    this.refreshCoverBadges()
    this.bindCardDrag()
  }

  disconnect() {
    this.form?.removeEventListener("submit", this.boundSubmit)
  }

  browse(event) {
    if (event.type === "keydown") event.preventDefault()
    this.inputTarget.click()
  }

  filesSelected() {
    this.addFiles(this.inputTarget.files)
    this.inputTarget.value = ""
  }

  dragEnter(event) {
    event.preventDefault()
    this.dropzoneTarget.classList.add("is-dragover")
  }

  dragOver(event) {
    event.preventDefault()
    this.dropzoneTarget.classList.add("is-dragover")
  }

  dragLeave(event) {
    if (!this.dropzoneTarget.contains(event.relatedTarget)) {
      this.dropzoneTarget.classList.remove("is-dragover")
    }
  }

  drop(event) {
    event.preventDefault()
    this.dropzoneTarget.classList.remove("is-dragover")
    this.addFiles(event.dataTransfer.files)
  }

  addFiles(fileList) {
    const files = Array.from(fileList || [])
    const messages = []

    files.forEach((file) => {
      const error = this.validateFile(file)
      if (error) {
        messages.push(error)
        return
      }
      this.uploadFile(file)
    })

    this.showErrors(messages)
  }

  validateFile(file) {
    if (!this.acceptedTypesValue.includes(file.type)) {
      return `${file.name} is not a supported image. Use JPEG, PNG, WebP, or GIF.`
    }
    if (file.size > this.maxBytesValue) {
      return `${file.name} is larger than 10 MB.`
    }
    return null
  }

  uploadFile(file) {
    const card = this.buildCard(file)
    this.galleryTarget.appendChild(card)
    this.refreshCoverBadges()
    this.bindCardDrag()

    this.uploadsInFlight += 1
    this.setStatus("Uploading photos…")

    const upload = new DirectUpload(file, this.directUploadUrlValue)
    upload.create((error, blob) => {
      this.uploadsInFlight -= 1

      if (error) {
        card.remove()
        this.refreshCoverBadges()
        this.showErrors([ `${file.name} could not be uploaded. Try again.` ])
      } else {
        const signedField = card.querySelector("[data-signed-id]")
        const orderField = card.querySelector("[data-order-token]")
        signedField.value = blob.signed_id
        orderField.value = `blob:${blob.signed_id}`
        card.dataset.photoToken = orderField.value
        card.querySelector("[data-progress]")?.classList.add("hidden")
      }

      if (this.uploadsInFlight === 0) this.setStatus("")
    })
  }

  buildCard(file) {
    const template = this.element.querySelector("template")
    const card = template.content.firstElementChild.cloneNode(true)
    const preview = card.querySelector("[data-preview]")
    preview.src = URL.createObjectURL(file)
    preview.alt = file.name
    card.querySelector("[data-progress]")?.classList.remove("hidden")
    return card
  }

  remove(event) {
    const card = event.currentTarget.closest("[data-photo-uploader-target='card']")
    card?.remove()
    this.refreshCoverBadges()
  }

  moveLeft(event) {
    const card = event.currentTarget.closest("[data-photo-uploader-target='card']")
    const previous = card?.previousElementSibling
    if (card && previous) this.galleryTarget.insertBefore(card, previous)
    this.refreshCoverBadges()
  }

  moveRight(event) {
    const card = event.currentTarget.closest("[data-photo-uploader-target='card']")
    const next = card?.nextElementSibling
    if (card && next) this.galleryTarget.insertBefore(next, card)
    this.refreshCoverBadges()
  }

  bindCardDrag() {
    this.cardTargets.forEach((card) => {
      card.ondragstart = (event) => {
        this.dragCard = card
        card.classList.add("is-dragging")
        event.dataTransfer.effectAllowed = "move"
      }
      card.ondragend = () => {
        card.classList.remove("is-dragging")
        this.dragCard = null
        this.refreshCoverBadges()
      }
      card.ondragover = (event) => {
        event.preventDefault()
        if (!this.dragCard || this.dragCard === card) return
        const bounds = card.getBoundingClientRect()
        const before = event.clientX < bounds.left + bounds.width / 2
        this.galleryTarget.insertBefore(this.dragCard, before ? card : card.nextSibling)
      }
    })
  }

  refreshCoverBadges() {
    this.cardTargets.forEach((card, index) => {
      const badge = card.querySelector("[data-cover-badge]")
      if (badge) badge.classList.toggle("hidden", index !== 0)

      const token = card.dataset.photoToken || card.querySelector("[data-order-token]")?.value
      const orderField = card.querySelector("[name='product[photo_order][]']")
      if (orderField && token) orderField.value = token
    })
  }

  onSubmit(event) {
    if (this.uploadsInFlight > 0) {
      event.preventDefault()
      this.showErrors([ "Please wait for photos to finish uploading." ])
      return
    }

    const unfinished = this.cardTargets.some((card) => {
      const signedField = card.querySelector("[data-signed-id]")
      return signedField && !signedField.value
    })

    if (unfinished) {
      event.preventDefault()
      this.showErrors([ "Some photos are still uploading. Try again in a moment." ])
      return
    }

    this.inputTarget.disabled = true
    this.refreshCoverBadges()
  }

  showErrors(messages) {
    if (!messages.length) {
      this.errorsTarget.classList.add("hidden")
      this.errorsTarget.textContent = ""
      return
    }

    this.errorsTarget.classList.remove("hidden")
    this.errorsTarget.innerHTML = messages.map((message) => `<p>${this.escape(message)}</p>`).join("")
  }

  setStatus(message) {
    this.statusTarget.textContent = message
  }

  escape(value) {
    return value.replace(/[&<>"']/g, (char) => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#39;"
    }[char]))
  }
}
