namespace :beddo do
  desc "Import production catalog and article mappings from db/seed_data/*.csv"
  task import_production_seed: :environment do
    result = ProductionSeedImporter.call

    puts "Production products created: #{result.products_created}"
    puts "Production products updated: #{result.products_updated}"
    puts "Article mappings created: #{result.mappings_created}"
    puts "Article mappings updated: #{result.mappings_updated}"
    puts "Article mappings skipped: #{result.mappings_skipped}"
    puts "Total products: #{Product.count}"
    puts "Total article mappings: #{ArticleMapping.count}"
  end
end
