class AddVariationsToProducts < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :variations, :text
  end
end
