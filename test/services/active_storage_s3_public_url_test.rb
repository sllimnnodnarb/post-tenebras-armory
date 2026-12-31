require "test_helper"

class ActiveStorageS3PublicUrlTest < ActiveSupport::TestCase
  setup do
    @service = ActiveStorage::Service::S3Service.new(
      bucket: "post-tenebras-armory",
      access_key_id: "test",
      secret_access_key: "test",
      region: "ca-central-1",
      public: true,
      upload: { cache_control: "public, max-age=31536000" }
    )
  end

  test "amazon storage config is public and cacheable" do
    config = Rails.application.config_for(:storage)[:amazon] || YAML.safe_load(
      ERB.new(File.read(Rails.root.join("config/storage.yml"))).result,
      aliases: true
    )["amazon"]

    amazon = config.respond_to?(:deep_symbolize_keys) ? config.deep_symbolize_keys : config
    assert_equal true, amazon[:public]
    assert_equal "public, max-age=31536000", amazon.dig(:upload, :cache_control)
  end

  test "public S3 URLs are permanent and unsigned" do
    url = @service.url(
      "photo-key",
      expires_in: 5.minutes,
      filename: ActiveStorage::Filename.new("photo.jpg"),
      content_type: "image/jpeg",
      disposition: :inline
    )

    assert_match %r{\Ahttps://post-tenebras-armory\.s3\.ca-central-1\.amazonaws\.com/photo-key\z}, url
    assert_no_match(/X-Amz-Signature|X-Amz-Expires/, url)
  end

  test "uploads and direct uploads do not set an ACL" do
    assert_nil @service.upload_options[:acl]
    assert_nil @service.upload_options["acl"]

    headers = @service.headers_for_direct_upload(
      "photo-key",
      content_type: "image/jpeg",
      checksum: "abc",
      filename: ActiveStorage::Filename.new("photo.jpg")
    )

    assert_equal "public, max-age=31536000", headers["Cache-Control"]
    assert_nil headers["x-amz-acl"]
    assert_nil headers["X-Amz-Acl"]

    upload_url = @service.url_for_direct_upload(
      "photo-key",
      expires_in: 5.minutes,
      content_type: "image/jpeg",
      content_length: 10,
      checksum: "abc"
    )
    assert_match(/cache-control/i, upload_url)
    assert_no_match(/x-amz-acl/i, upload_url)
  end
end
