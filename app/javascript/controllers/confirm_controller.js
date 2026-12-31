import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "dialog", "message" ]

  connect() {
    this.resolver = null
    if (window.Turbo?.config?.forms) {
      window.Turbo.config.forms.confirm = (message) => this.ask(message)
    } else {
      window.Turbo?.setConfirmMethod((message) => this.ask(message))
    }
  }

  disconnect() {
    if (window.Turbo?.config?.forms) {
      window.Turbo.config.forms.confirm = (message) => Promise.resolve(window.confirm(message))
    } else {
      window.Turbo?.setConfirmMethod((message) => Promise.resolve(window.confirm(message)))
    }
  }

  ask(message) {
    this.messageTarget.textContent = message
    this.dialogTarget.showModal()
    return new Promise((resolve) => {
      this.resolver = resolve
    })
  }

  cancel() {
    this.dialogTarget.close()
    this.resolver?.(false)
    this.resolver = null
  }

  accept() {
    this.dialogTarget.close()
    this.resolver?.(true)
    this.resolver = null
  }
}
