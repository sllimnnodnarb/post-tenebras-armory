# Keep listing photos in the order chosen in the admin editor.
# The first photo is the cover image on the shop and product pages.
Rails.application.config.to_prepare do
  ActiveStorage::Attachment.class_eval do
    default_scope { order(:position, :id) }
  end
end
