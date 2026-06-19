class RemoveVariantProductionSku < ActiveRecord::Migration[8.1]
  def change
    remove_index :variants, :production_sku, if_exists: true
    remove_column :variants, :production_sku, :string

    rename_column :production_order_items, :production_sku, :production_title
  end
end
