module Admin::InquiriesHelper
  def inquiry_status_classes(status)
    case status.to_s
    when "new"
      "bg-amber-50 text-amber-900 ring-amber-200"
    when "contacted"
      "bg-sky-50 text-sky-900 ring-sky-200"
    when "closed"
      "bg-stone-100 text-stone-600 ring-stone-200"
    else
      "bg-stone-100 text-stone-600 ring-stone-200"
    end
  end
end
