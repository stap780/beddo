class AddCatalogFoundation < ActiveRecord::Migration[8.1]
  def up
    add_column :products, :canonical_key, :string
    add_index :products, :canonical_key, unique: true

    say_with_time "Backfilling product canonical keys" do
      Product.reset_column_information
      Product.find_each do |product|
        key = product.title.to_s.strip.downcase.tr("х×", "xx").gsub(/\s+/, " ")
        product.update_columns(canonical_key: key)
      end
    end
    change_column_null :products, :canonical_key, false

    create_table :article_mappings do |t|
      t.string :seller_article, null: false
      t.references :product, null: false, foreign_key: true
      t.string :wb_article
      t.timestamps
    end
    add_index :article_mappings, :seller_article, unique: true

    create_table :catalog_imports do |t|
      t.string :source, null: false
      t.references :ozon, foreign_key: true
      t.references :wb, foreign_key: true
      t.string :filename
      t.integer :created_count, default: 0, null: false
      t.integer :updated_count, default: 0, null: false
      t.integer :queued_count, default: 0, null: false
      t.references :user, foreign_key: true
      t.timestamps
    end

    create_table :catalog_import_reviews do |t|
      t.references :catalog_import, foreign_key: true
      t.string :source, null: false
      t.string :account_type, null: false
      t.bigint :account_id, null: false
      t.string :external_key, null: false
      t.string :seller_sku
      t.string :title
      t.jsonb :payload, default: {}, null: false
      t.timestamps
    end
    add_index :catalog_import_reviews, [:account_type, :account_id, :external_key],
              unique: true, name: "index_catalog_import_reviews_on_account_and_key"

    add_reference :production_order_items, :product, foreign_key: true
  end

  def down
    remove_reference :production_order_items, :product, foreign_key: true
    drop_table :catalog_import_reviews
    drop_table :catalog_imports
    drop_table :article_mappings
    remove_index :products, :canonical_key
    remove_column :products, :canonical_key
  end
end
