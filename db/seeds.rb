# frozen_string_literal: true

User.find_or_create_by!(email_address: "admin@beddo.local") do |user|
  user.password = "beddo123"
  user.password_confirmation = "beddo123"
end

[
  ["Ozon BEDDO", { client_id: nil, api_key: nil }],
  ["Ozon BEDDO SLEEP", { client_id: nil, api_key: nil }],
  ["WB Фабрика сна", { token: nil }],
  ["WB BEDDO SLEEP", { token: nil }]
].each do |name, attrs|
  if name.start_with?("Ozon")
    Ozon.find_or_create_by!(name: name) { |record| record.assign_attributes(attrs) }
  else
    Wb.find_or_create_by!(name: name) { |record| record.assign_attributes(attrs) }
  end
end

if File.exist?(Rails.root.join("db/seed_data/production_products.csv"))
  result = ProductionSeedImporter.call
  puts "Production seed: +#{result.products_created} products, +#{result.mappings_created} mappings"
else
  puts "Skip production seed: db/seed_data/production_products.csv not found"
end

puts "Seeded admin@beddo.local / beddo123"
