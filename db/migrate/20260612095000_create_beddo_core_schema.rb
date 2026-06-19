class CreateBeddoCoreSchema < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :title, null: false
      t.string :status, null: false, default: "draft"
      t.timestamps
    end
    add_index :products, :title
    add_index :products, :status

    create_table :variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string :sku
      t.string :production_sku
      t.string :title
      t.decimal :price, precision: 12, scale: 2
      t.decimal :old_price, precision: 12, scale: 2
      t.integer :vat, default: 0, null: false
      t.string :barcode
      t.integer :weight
      t.integer :package_width
      t.integer :package_height
      t.integer :package_length
      t.timestamps
    end
    add_index :variants, :sku
    add_index :variants, :production_sku
    add_index :variants, :barcode

    create_table :properties do |t|
      t.string :title, null: false
      t.string :handle
      t.timestamps
    end
    add_index :properties, :title, unique: true
    add_index :properties, :handle, unique: true

    create_table :characteristics do |t|
      t.references :property, null: false, foreign_key: true
      t.string :title, null: false
      t.timestamps
    end
    add_index :characteristics, [:property_id, :title], unique: true

    create_table :features do |t|
      t.references :featureable, polymorphic: true, null: false
      t.references :property, null: false, foreign_key: true
      t.references :characteristic, null: false, foreign_key: true
      t.timestamps
    end
    add_index :features, [:featureable_type, :featureable_id, :property_id], unique: true, name: "index_features_on_featureable_and_property"

    create_table :ozons do |t|
      t.string :name, null: false
      t.string :client_id
      t.string :api_key
      t.jsonb :settings, default: {}
      t.timestamps
    end

    create_table :wbs do |t|
      t.string :name, null: false
      t.string :token
      t.jsonb :settings, default: {}
      t.timestamps
    end

    create_table :mvideos do |t|
      t.string :name, null: false
      t.string :token
      t.string :seller_id
      t.jsonb :settings, default: {}
      t.timestamps
    end

    create_table :varbinds do |t|
      t.references :record, polymorphic: true, null: false
      t.references :bindable, polymorphic: true, null: false
      t.string :value, null: false
      t.timestamps
    end
    add_index :varbinds, [:bindable_type, :bindable_id, :value], unique: true, name: "index_varbinds_on_bindable_and_value"
    add_index :varbinds, [:record_type, :record_id, :bindable_type, :bindable_id], unique: true, name: "index_varbinds_on_record_and_bindable"
    add_index :varbinds, :value

    create_table :images do |t|
      t.references :variant, null: false, foreign_key: true
      t.integer :position, null: false, default: 1
      t.boolean :main, null: false, default: false
      t.string :url
      t.timestamps
    end
    add_index :images, [:variant_id, :position]

    create_table :production_orders do |t|
      t.references :user, foreign_key: true
      t.string :status, null: false, default: "pending"
      t.datetime :scheduled_for
      t.datetime :completed_at
      t.text :error_message
      t.string :active_job_id
      t.timestamps
    end
    add_index :production_orders, :status

    create_table :orders do |t|
      t.string :source, null: false
      t.references :ozon, foreign_key: true
      t.references :wb, foreign_key: true
      t.references :mvideo, foreign_key: true
      t.string :external_id, null: false
      t.string :number
      t.string :status, null: false, default: "new"
      t.references :production_order, foreign_key: true
      t.decimal :total_sum, precision: 12, scale: 2
      t.datetime :synced_at
      t.timestamps
    end
    add_index :orders, [:source, :external_id], unique: true
    add_index :orders, :status
    add_index :orders, [:ozon_id, :external_id], unique: true, where: "ozon_id IS NOT NULL"
    add_index :orders, [:wb_id, :external_id], unique: true, where: "wb_id IS NOT NULL"

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :variant, foreign_key: true
      t.integer :quantity, null: false, default: 1
      t.decimal :price, precision: 12, scale: 2
      t.string :title
      t.string :sku
      t.string :external_sku
      t.timestamps
    end

    create_table :production_order_items do |t|
      t.references :production_order, null: false, foreign_key: true
      t.references :variant, foreign_key: true
      t.string :production_sku, null: false
      t.string :title
      t.integer :quantity, null: false, default: 1
      t.timestamps
    end

    create_table :exports do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :format, null: false, default: "xlsx"
      t.string :marketplace
      t.string :status, null: false, default: "pending"
      t.text :error_message
      t.datetime :exported_at
      t.string :active_job_id
      t.integer :header_row, default: 2
      t.integer :data_start_row, default: 5
      t.string :sheet_name, default: "Шаблон"
      t.timestamps
    end
    add_index :exports, :status

    create_table :export_columns do |t|
      t.references :export, null: false, foreign_key: true
      t.string :field_key, null: false
      t.string :header_title, null: false
      t.string :sheet_name
      t.timestamps
    end

    create_table :email_deliveries do |t|
      t.references :recipient, polymorphic: true, null: false
      t.references :record, polymorphic: true
      t.string :status, null: false, default: "pending"
      t.string :mailer_class, null: false
      t.string :mailer_method, null: false
      t.text :recipient_email, null: false
      t.text :subject
      t.text :error_message
      t.string :job_id
      t.jsonb :metadata, default: {}
      t.datetime :sent_at
      t.timestamps
    end
    add_index :email_deliveries, :status
    add_index :email_deliveries, :job_id
  end
end
