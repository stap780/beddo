class ArticleMapping < ApplicationRecord
  belongs_to :product

  validates :seller_article, presence: true, uniqueness: true
  validates :product, presence: true

  def self.product_for(seller_article)
    find_by(seller_article: seller_article.to_s.strip)&.product
  end

  def self.ransackable_attributes(_auth_object = nil)
    attribute_names
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[product]
  end
end
