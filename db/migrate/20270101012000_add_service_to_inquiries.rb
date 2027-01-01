class AddServiceToInquiries < ActiveRecord::Migration[8.0]
  def change
    add_column :inquiries, :service, :string
  end
end
