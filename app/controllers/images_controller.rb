class ImagesController < ApplicationController
  include ActionView::RecordIdentifier

  before_action :set_product, except: :upload
  before_action :set_variant, except: :upload
  before_action :set_image, only: %i[destroy make_main]

  def upload
    @blob = ActiveStorage::Blob.find_signed!(params[:blob_signed_id])
    @field_prefix = params[:field_prefix].presence || "product[variants_attributes][0][images_attributes]"
    @frame_id = params[:frame_id].presence || "variant-images"
    @position = params[:position].presence || 1
    @main = ActiveModel::Type::Boolean.new.cast(params[:main])

    render turbo_stream: turbo_stream.append(
      @frame_id,
      partial: "images/uploaded_image",
      locals: {
        blob: @blob,
        field_prefix: @field_prefix,
        position: @position,
        main: @main
      }
    )
  end

  def attach
    @image = @variant.images.build(main: @variant.images.none?)
    @image.file.attach(ActiveStorage::Blob.find_signed!(params[:blob_signed_id]))

    respond_to do |format|
      if @image.save
        format.turbo_stream { render turbo_stream: image_update_streams }
      else
        flash.now[:alert] = @image.errors.full_messages.to_sentence
        format.turbo_stream { render turbo_stream: render_turbo_flash, status: :unprocessable_entity }
      end
    end
  end

  def create
    @image = @variant.images.build(image_params)
    if @image.save
      redirect_to edit_product_path(@product), notice: "Изображение добавлено"
    else
      redirect_to edit_product_path(@product), alert: @image.errors.full_messages.to_sentence
    end
  end

  def destroy
    @image.destroy

    respond_to do |format|
      format.turbo_stream { render turbo_stream: image_remove_streams }
      format.html { redirect_to edit_product_path(@product), notice: "Изображение удалено" }
    end
  end

  def make_main
    @image.update!(main: true)
    @variant.reload

    respond_to do |format|
      format.turbo_stream { render turbo_stream: image_gallery_refresh_streams }
      format.html { redirect_to edit_product_path(@product), notice: "Главное фото обновлено" }
    end
  end

  def reorder
    image_ids = Array(params[:image_ids]).map(&:to_i)
    variant_image_ids = @variant.images.pluck(:id)

    unless image_ids.sort == variant_image_ids.sort
      flash.now[:alert] = "Неверный порядок изображений"
      return respond_to do |format|
        format.turbo_stream { render turbo_stream: render_turbo_flash, status: :unprocessable_entity }
      end
    end

    images_by_id = @variant.images.index_by(&:id)

    Image.transaction do
      image_ids.each_with_index do |id, index|
        images_by_id.fetch(id).update!(position: index + 1)
      end
    end

    @variant.images.reload

    respond_to do |format|
      format.turbo_stream { render turbo_stream: image_gallery_refresh_streams }
    end
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_variant
    @variant = @product.variants.find(params[:variant_id])
  end

  def set_image
    @image = @variant.images.find(params[:id])
  end

  def image_params
    params.require(:image).permit(:file, :url, :main, :position)
  end

  def image_update_streams
    [
      turbo_stream.append(
        dom_id(@variant, :images),
        partial: "images/variant_image",
        locals: { image: @image, variant: @variant, product: @product }
      ),
      variant_row_stream
    ]
  end

  def image_remove_streams
    [
      turbo_stream.remove(dom_id(@variant, dom_id(@image))),
      variant_row_stream
    ]
  end

  def image_gallery_refresh_streams
    @variant.images.reload.map do |image|
      turbo_stream.replace(
        dom_id(@variant, dom_id(image)),
        partial: "images/variant_image",
        locals: { image: image, variant: @variant, product: @product }
      )
    end + [variant_row_stream]
  end

  def variant_row_stream
    turbo_stream.replace(
      dom_id(@product, dom_id(@variant)),
      partial: "variants/variant",
      locals: { variant: @variant.reload, product: @product }
    )
  end
end
