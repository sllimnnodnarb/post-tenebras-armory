# Development sample data for the listing manager.
if Rails.env.development?
  admin = User.find_or_initialize_by(email: "admin@example.com")
  admin.password = "password123"
  admin.password_confirmation = "password123"
  admin.admin = true
  admin.save!

  rifle = Product.find_or_initialize_by(name: "Vincens Tenebras")
  rifle.assign_attributes(
    subtitle: "conquering darkness",
    description: "A precision rifle built for confident shots in open country.",
    price: 9650,
    category: "rifle",
    status: "active"
  )
  rifle.save!

  if rifle.photos.blank? && File.exist?(Rails.root.join("public/rifle-1.jpeg"))
    rifle.photos.attach(
      io: File.open(Rails.root.join("public/rifle-1.jpeg")),
      filename: "rifle-1.jpeg",
      content_type: "image/jpeg"
    )
  end
end
