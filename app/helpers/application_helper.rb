module ApplicationHelper
  include WillPaginate::ViewHelpers

  def nav_link(label, path)
    active = current_page?(path) || (path != dashboard_path && request.path.start_with?(path.to_s))
    classes = "block px-3 py-2 rounded-lg hover:bg-violet-500/50 #{'bg-violet-500/75' if active}"
    link_to label, path, class: classes
  end

  def turbo_id_for(obj)
    return obj.id if obj.persisted?
    return obj.id if obj.id.present?

    obj.hash
  end

  def delete_icon
    '<svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
      </svg>'.html_safe
  end

  def edit_icon
    '<svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4 text-violet-700" fill="none" viewBox="0 0 24 24" stroke="currentColor">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
    </svg>'.html_safe
  end

  def page_header(title, &block)
    content_tag(:div, class: "flex items-center justify-between mb-6") do
      safe_join([
        content_tag(:h1, title, class: "text-2xl font-semibold text-gray-900"),
        block ? capture(&block) : nil
      ].compact)
    end
  end

  def primary_button(label, path, **options)
    link_to label, path, class: "inline-flex items-center px-4 py-2 rounded-lg bg-violet-600 text-white hover:bg-violet-700 #{options[:class]}", **options.except(:class)
  end

  def varbind_icon
    '<svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13.828 10.172a4 4 0 00-5.656 0l-4 4a4 4 0 105.656 5.656l1.102-1.101m-.758-4.899a4 4 0 005.656 0l4-4a4 4 0 00-5.656-5.656l-1.1 1.1" />
      </svg>'.html_safe
  end

  def images_icon
    '<svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
      </svg>'.html_safe
  end

  def link_to_varbind(path, **options)
    options[:class] ||= "p-2 rounded-md bg-blue-50 hover:bg-blue-100 flex items-center justify-center h-8"
    options[:title] ||= "Привязки"

    link_to path, **options do
      varbind_icon
    end
  end

  def link_to_variant_images(path, **options)
    options[:class] ||= "p-2 rounded-md bg-green-50 hover:bg-green-100 flex items-center justify-center h-8"
    options[:title] ||= "Изображения"

    link_to path, **options do
      images_icon
    end
  end

  def features_icon
    '<svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
      </svg>'.html_safe
  end

  def link_to_variant_features(path, **options)
    options[:class] ||= "p-2 rounded-md bg-amber-50 hover:bg-amber-100 flex items-center justify-center h-8"
    options[:title] ||= "Характеристики"

    link_to path, **options do
      features_icon
    end
  end

  def copy_icon
    '<svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 16H6a2 2 0 01-2-2V6a2 2 0 012-2h8a2 2 0 012 2v2m-6 12h8a2 2 0 002-2v-8a2 2 0 00-2-2h-8a2 2 0 00-2 2v8a2 2 0 002 2z" />
      </svg>'.html_safe
  end

  def link_to_variant_copy(path, **options)
    options[:class] ||= "p-2 rounded-md bg-slate-100 hover:bg-slate-200 flex items-center justify-center h-8"
    options[:title] ||= "Копировать вариант"
    options[:data] = (options[:data] || {}).merge(turbo_method: :post, turbo_confirm: "Скопировать вариант?")

    link_to path, **options do
      copy_icon
    end
  end

  def feature_destroy_path(featureable, feature)
    product_variant_feature_path(featureable.product, featureable, feature)
  end

  def variant_thumbnail_url(variant)
    main = variant.main_image
    return unless main

    if main.file.attached?
      url_for(main.file.variant(:thumb))
    elsif main.url.present?
      main.url
    end
  end

  def link_to_edit(path, **options)
    options[:class] ||= "p-2 rounded-md bg-violet-100 hover:bg-violet-200 flex items-center justify-center h-8"
    options[:title] ||= "Изменить"

    link_to path, **options do
      edit_icon
    end
  end

  def link_to_delete(path, **options)
    options[:class] ||= "flex items-center justify-center px-2 py-1 border border-transparent text-xs font-medium rounded text-red-700 bg-red-100 hover:bg-red-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 transition duration-150 ease-in-out h-8"
    options[:title] ||= "Удалить"
    options[:data] ||= {}

    link_to path, **options do
      delete_icon
    end
  end

  def link_to_back(path, **options)
    options[:class] ||= "text-gray-600 hover:text-gray-900 flex items-center gap-1 text-sm"
    link_to path, **options do
      raw('<span class="mr-1">&#8592;</span>') + "Назад"
    end
  end

  def marketplace_account_options_for_varbind(varbind)
    options = []
    Ozon.order(:name).each { |ozon| options << ["Ozon — #{ozon.name}", "Ozon:#{ozon.id}"] }
    Wb.order(:name).each { |wb| options << ["WB — #{wb.name}", "Wb:#{wb.id}"] }

    selected =
      if varbind.bindable_type.present? && varbind.bindable_id.present?
        "#{varbind.bindable_type}:#{varbind.bindable_id}"
      end

    options_for_select(options, selected)
  end

  def marketplace_account_label(varbind)
    varbind.marketplace_label || "—"
  end

  def order_source_label(order)
    case order.source
    when "ozon"
      order.ozon&.name || "Ozon"
    when "wb"
      order.wb&.name || "WB"
    else
      order.source
    end
  end

  def catalog_filter_options
    options = [
      ["Все каталоги", ""],
      ["Без маркетплейса", "none"],
      ["На маркетплейсе", "any"]
    ]
    Ozon.order(:name).each { |ozon| options << ["Ozon — #{ozon.name}", "Ozon:#{ozon.id}"] }
    Wb.order(:name).each { |wb| options << ["WB — #{wb.name}", "Wb:#{wb.id}"] }
    options
  end

  def product_status_label(status)
    { "draft" => "Черновик", "active" => "Активен", "archived" => "Архив" }[status] || status
  end

  def export_field_options
    [
      ["Variant: SKU", "variant.sku"],
      ["Variant: название", "variant.title"],
      ["Variant: цена", "variant.price"],
      ["Variant: старая цена", "variant.old_price"],
      ["Variant: НДС", "variant.vat"],
      ["Variant: штрихкод", "variant.barcode"],
      ["Variant: вес", "variant.weight"],
      ["Variant: ширина упаковки", "variant.package_width"],
      ["Variant: высота упаковки", "variant.package_height"],
      ["Variant: длина упаковки", "variant.package_length"],
      ["Variant: главное фото", "variant.main_image"],
      ["Variant: дополнительные фото", "variant.additional_images"],
      ["Product: название", "product.title"],
      ["Feature: значение параметра", "feature.value"]
    ]
  end

end
