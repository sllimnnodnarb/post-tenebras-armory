class CreateInquiries < ActiveRecord::Migration[8.0]
  def change
    create_table :inquiries do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :phone
      t.text :message, null: false
      t.references :product, null: true, foreign_key: { on_delete: :nullify }
      t.string :status, null: false, default: "new"

      t.timestamps
    end

    add_index :inquiries, :status
    add_index :inquiries, :created_at
  end
end
