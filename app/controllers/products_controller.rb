class ProductsController < ApplicationController
  def index
    invoice = Invoice.create({invoice_total: 200.00})
    invoice.record_payment(100.00, :charge)
    # filters = params.permit(:name, :min_price, :max_price, :category_id, :per_page, :page, :sort)
    # @products = Product.all
    # @products = @products.by_name(filters[:name])
    # @products = @products.by_price_range(filters[:min_price], filters[:max_price])
    # @products = @products.by_category(filters[:category_id])

    # if filters[:sort].present?
    #   sort_option = case filters[:sort]
    #                 when 'price_asc' then { price: :asc }
    #                 when 'price_desc' then { price: :desc }
    #                 when 'name_asc' then { name: :asc }
    #                 when 'name_desc' then { name: :desc }
    #                 else { updated_at: :desc }
    #                 end
    #   @products = @products.order(sort_option) unless sort_option.empty?
    # end

    # @products = @products.page(filters[:page]).per(filters[:per_page] || 10)

    # version = Rails.cache.fetch("products_version") { Time.current.to_i }
    # cache_key = ["products", filters.to_h.sort.to_h.to_param, "p#{filters[:page]}", "pp#{filters[:per_page] || 10}", "v#{version}"].join(":")
    # @products = Rails.cache.fetch(cache_key, expires_in: 10.minutes) do
    #   {
    #     products: @products&.as_json(only: [:name, :price, :category_id]),
    #     meta:{
    #       current_page: @products.current_page,
    #       total_pages: @products.total_pages,
    #       total_count: @products.total_count
    #     }
    #   }
    # end
    # render json: @products, status: :ok
    render json: invoice, status: :ok
  end
end