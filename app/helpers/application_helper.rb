module ApplicationHelper
  # image_tag resolves attachments through polymorphic_url. Point those URLs at
  # the storage service so production pages use permanent public S3 object URLs.
  def polymorphic_url(record_or_hash_or_array, options = {})
    if active_storage_asset?(record_or_hash_or_array)
      record_or_hash_or_array.url
    else
      super
    end
  end

  def polymorphic_path(record_or_hash_or_array, options = {})
    if active_storage_asset?(record_or_hash_or_array)
      record_or_hash_or_array.url
    else
      super
    end
  end

  def url_for(options = nil)
    if active_storage_asset?(options)
      options.url
    else
      super
    end
  end

  private

  def active_storage_asset?(options)
    return false unless defined?(ActiveStorage)

    options.is_a?(ActiveStorage::Blob) ||
      options.is_a?(ActiveStorage::Attachment) ||
      options.is_a?(ActiveStorage::Preview) ||
      options.is_a?(ActiveStorage::Variant) ||
      options.is_a?(ActiveStorage::VariantWithRecord)
  end
end
