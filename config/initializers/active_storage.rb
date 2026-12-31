# Keep listing photos in the order chosen in the admin editor.
# The first photo is the cover image on the shop and product pages.
Rails.application.config.to_prepare do
  ActiveStorage::Attachment.class_eval do
    default_scope { order(:position, :id) }
  end
end

# Public S3 URLs come from the bucket policy, not object ACLs.
# Bucket owner enforced rejects x-amz-acl, so strip the ACL Rails adds for public: true.
# Direct uploads still need the Cache-Control header that the signed PUT URL expects.
module ActiveStorageS3PublicWithoutAcl
  def initialize(...)
    super
    upload_options.delete(:acl)
    upload_options.delete("acl")
  end

  def headers_for_direct_upload(...)
    headers = super
    cache_control = s3_cache_control
    headers["Cache-Control"] = cache_control if cache_control.present?
    headers
  end

  def url_for_direct_upload(key, expires_in:, content_type:, content_length:, checksum:, custom_metadata: {})
    cache_control = s3_cache_control
    return super if cache_control.blank?

    instrument :url, key: key do |payload|
      generated_url = object_for(key).presigned_url :put, expires_in: expires_in.to_i,
        content_type: content_type, content_length: content_length, content_md5: checksum,
        cache_control: cache_control, metadata: custom_metadata,
        whitelist_headers: [ "content-length", "cache-control" ],
        **upload_options.except(:cache_control, "cache_control", :acl, "acl")

      payload[:url] = generated_url
      generated_url
    end
  end

  private

  def s3_cache_control
    upload_options[:cache_control] || upload_options["cache_control"]
  end
end

Rails.application.config.to_prepare do
  require "active_storage/service/s3_service"
  service = ActiveStorage::Service::S3Service
  service.prepend(ActiveStorageS3PublicWithoutAcl) unless service < ActiveStorageS3PublicWithoutAcl
end
