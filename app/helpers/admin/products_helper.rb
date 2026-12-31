module Admin::ProductsHelper
  def admin_status_classes(status)
    case status.to_s
    when "active"
      "bg-emerald-50 text-emerald-800 ring-emerald-200"
    when "sold"
      "bg-amber-50 text-amber-900 ring-amber-200"
    else
      "bg-stone-100 text-stone-600 ring-stone-200"
    end
  end

  def admin_field_error(product, attribute)
    return if product.errors[attribute].blank?

    tag.p product.errors[attribute].to_sentence, class: "mt-1.5 text-sm text-red-700", id: "#{attribute}_error"
  end

  def admin_input_classes(product, attribute)
    base = "admin-input"
    product.errors[attribute].any? ? "#{base} admin-input-error" : base
  end
end
