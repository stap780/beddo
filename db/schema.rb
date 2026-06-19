# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_14_163000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "article_mappings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "product_id", null: false
    t.string "seller_article", null: false
    t.datetime "updated_at", null: false
    t.string "wb_article"
    t.index ["product_id"], name: "index_article_mappings_on_product_id"
    t.index ["seller_article"], name: "index_article_mappings_on_seller_article", unique: true
  end

  create_table "catalog_import_reviews", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "account_type", null: false
    t.bigint "catalog_import_id"
    t.datetime "created_at", null: false
    t.string "external_key", null: false
    t.jsonb "payload", default: {}, null: false
    t.string "seller_sku"
    t.string "source", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["account_type", "account_id", "external_key"], name: "index_catalog_import_reviews_on_account_and_key", unique: true
    t.index ["catalog_import_id"], name: "index_catalog_import_reviews_on_catalog_import_id"
  end

  create_table "catalog_imports", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "created_count", default: 0, null: false
    t.string "filename"
    t.bigint "ozon_id"
    t.integer "queued_count", default: 0, null: false
    t.string "source", null: false
    t.datetime "updated_at", null: false
    t.integer "updated_count", default: 0, null: false
    t.bigint "user_id"
    t.bigint "wb_id"
    t.index ["ozon_id"], name: "index_catalog_imports_on_ozon_id"
    t.index ["user_id"], name: "index_catalog_imports_on_user_id"
    t.index ["wb_id"], name: "index_catalog_imports_on_wb_id"
  end

  create_table "characteristics", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "property_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["property_id", "title"], name: "index_characteristics_on_property_id_and_title", unique: true
    t.index ["property_id"], name: "index_characteristics_on_property_id"
  end

  create_table "email_deliveries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "error_message"
    t.string "job_id"
    t.string "mailer_class", null: false
    t.string "mailer_method", null: false
    t.jsonb "metadata", default: {}
    t.text "recipient_email", null: false
    t.bigint "recipient_id", null: false
    t.string "recipient_type", null: false
    t.bigint "record_id"
    t.string "record_type"
    t.datetime "sent_at"
    t.string "status", default: "pending", null: false
    t.text "subject"
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_email_deliveries_on_job_id"
    t.index ["recipient_type", "recipient_id"], name: "index_email_deliveries_on_recipient"
    t.index ["record_type", "record_id"], name: "index_email_deliveries_on_record"
    t.index ["status"], name: "index_email_deliveries_on_status"
  end

  create_table "export_columns", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "export_id", null: false
    t.string "field_key"
    t.string "header_title", null: false
    t.string "sheet_name"
    t.datetime "updated_at", null: false
    t.index ["export_id"], name: "index_export_columns_on_export_id"
  end

  create_table "exports", force: :cascade do |t|
    t.string "active_job_id"
    t.datetime "created_at", null: false
    t.integer "data_start_row", default: 5
    t.text "error_message"
    t.datetime "exported_at"
    t.string "format", default: "xlsx", null: false
    t.integer "header_row", default: 2
    t.string "marketplace"
    t.string "name", null: false
    t.string "sheet_name", default: "Шаблон"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["status"], name: "index_exports_on_status"
    t.index ["user_id"], name: "index_exports_on_user_id"
  end

  create_table "features", force: :cascade do |t|
    t.bigint "characteristic_id", null: false
    t.datetime "created_at", null: false
    t.bigint "featureable_id", null: false
    t.string "featureable_type", null: false
    t.bigint "property_id", null: false
    t.datetime "updated_at", null: false
    t.index ["characteristic_id"], name: "index_features_on_characteristic_id"
    t.index ["featureable_type", "featureable_id", "property_id"], name: "index_features_on_featureable_and_property", unique: true
    t.index ["featureable_type", "featureable_id"], name: "index_features_on_featureable"
    t.index ["property_id"], name: "index_features_on_property_id"
  end

  create_table "images", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "main", default: false, null: false
    t.integer "position", default: 1, null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.bigint "variant_id", null: false
    t.index ["variant_id", "position"], name: "index_images_on_variant_id_and_position"
    t.index ["variant_id"], name: "index_images_on_variant_id"
  end

  create_table "mvideos", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "seller_id"
    t.jsonb "settings", default: {}
    t.string "token"
    t.datetime "updated_at", null: false
  end

  create_table "order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "external_sku"
    t.bigint "order_id", null: false
    t.decimal "price", precision: 12, scale: 2
    t.integer "quantity", default: 1, null: false
    t.string "sku"
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "variant_id"
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["variant_id"], name: "index_order_items_on_variant_id"
  end

  create_table "orders", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "external_id", null: false
    t.bigint "mvideo_id"
    t.string "number"
    t.bigint "ozon_id"
    t.bigint "production_order_id"
    t.string "source", null: false
    t.string "status", default: "new", null: false
    t.datetime "synced_at"
    t.decimal "total_sum", precision: 12, scale: 2
    t.datetime "updated_at", null: false
    t.bigint "wb_id"
    t.index ["mvideo_id"], name: "index_orders_on_mvideo_id"
    t.index ["ozon_id", "external_id"], name: "index_orders_on_ozon_id_and_external_id", unique: true, where: "(ozon_id IS NOT NULL)"
    t.index ["ozon_id"], name: "index_orders_on_ozon_id"
    t.index ["production_order_id"], name: "index_orders_on_production_order_id"
    t.index ["source", "external_id"], name: "index_orders_on_source_and_external_id", unique: true
    t.index ["status"], name: "index_orders_on_status"
    t.index ["wb_id", "external_id"], name: "index_orders_on_wb_id_and_external_id", unique: true, where: "(wb_id IS NOT NULL)"
    t.index ["wb_id"], name: "index_orders_on_wb_id"
  end

  create_table "ozons", force: :cascade do |t|
    t.string "api_key"
    t.string "client_id"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.jsonb "settings", default: {}
    t.datetime "updated_at", null: false
  end

  create_table "production_order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "product_id"
    t.bigint "production_order_id", null: false
    t.string "production_title", null: false
    t.integer "quantity", default: 1, null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "variant_id"
    t.index ["product_id"], name: "index_production_order_items_on_product_id"
    t.index ["production_order_id"], name: "index_production_order_items_on_production_order_id"
    t.index ["variant_id"], name: "index_production_order_items_on_variant_id"
  end

  create_table "production_orders", force: :cascade do |t|
    t.string "active_job_id"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "error_message"
    t.datetime "scheduled_for"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["status"], name: "index_production_orders_on_status"
    t.index ["user_id"], name: "index_production_orders_on_user_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "canonical_key", null: false
    t.datetime "created_at", null: false
    t.string "status", default: "draft", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["canonical_key"], name: "index_products_on_canonical_key", unique: true
    t.index ["status"], name: "index_products_on_status"
    t.index ["title"], name: "index_products_on_title"
  end

  create_table "properties", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "handle"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["handle"], name: "index_properties_on_handle", unique: true
    t.index ["title"], name: "index_properties_on_title", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "varbinds", force: :cascade do |t|
    t.bigint "bindable_id", null: false
    t.string "bindable_type", null: false
    t.datetime "created_at", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.datetime "updated_at", null: false
    t.string "value", null: false
    t.index ["bindable_type", "bindable_id", "value"], name: "index_varbinds_on_bindable_and_value", unique: true
    t.index ["bindable_type", "bindable_id"], name: "index_varbinds_on_bindable"
    t.index ["record_type", "record_id", "bindable_type", "bindable_id"], name: "index_varbinds_on_record_and_bindable", unique: true
    t.index ["record_type", "record_id"], name: "index_varbinds_on_record"
    t.index ["value"], name: "index_varbinds_on_value"
  end

  create_table "variants", force: :cascade do |t|
    t.string "barcode"
    t.datetime "created_at", null: false
    t.decimal "old_price", precision: 12, scale: 2
    t.integer "package_height"
    t.integer "package_length"
    t.integer "package_width"
    t.decimal "price", precision: 12, scale: 2
    t.bigint "product_id", null: false
    t.string "sku"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "vat", default: 0, null: false
    t.integer "weight"
    t.index ["barcode"], name: "index_variants_on_barcode"
    t.index ["product_id"], name: "index_variants_on_product_id"
    t.index ["sku"], name: "index_variants_on_sku"
  end

  create_table "wbs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.jsonb "settings", default: {}
    t.string "token"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "article_mappings", "products"
  add_foreign_key "catalog_import_reviews", "catalog_imports"
  add_foreign_key "catalog_imports", "ozons"
  add_foreign_key "catalog_imports", "users"
  add_foreign_key "catalog_imports", "wbs"
  add_foreign_key "characteristics", "properties"
  add_foreign_key "export_columns", "exports"
  add_foreign_key "exports", "users"
  add_foreign_key "features", "characteristics"
  add_foreign_key "features", "properties"
  add_foreign_key "images", "variants"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "variants"
  add_foreign_key "orders", "mvideos"
  add_foreign_key "orders", "ozons"
  add_foreign_key "orders", "production_orders"
  add_foreign_key "orders", "wbs"
  add_foreign_key "production_order_items", "production_orders"
  add_foreign_key "production_order_items", "products"
  add_foreign_key "production_order_items", "variants"
  add_foreign_key "production_orders", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "variants", "products"
end
