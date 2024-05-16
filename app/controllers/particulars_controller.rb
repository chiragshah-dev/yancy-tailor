class ParticularsController < ApplicationController
	def index
    @particulars = Particular.paginate( page: params[:page], per_page: 5).order("created_at DESC")
  end

  def new
    @particular = Particular.new
  end

  def create
    @particular = ParticularService.create(particular_params)
    if @particular
      redirect_to particulars_path, notice: "Particular created successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @particular.errors.full_messages.join(', ') } )
    end
  end

  def edit
    @particular = ParticularService.set_particular(params)
  end

  def update
    particular = ParticularService.set_particular(params)
    @particular = ParticularService.update(particular_params, particular)
    if @particular
      redirect_to particulars_path, notice: "Particular updated successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @particular.errors.full_messages.join(', ') } )
    end
  end

  def show
    @particular = ParticularService.set_particular(params)
  end

  def destroy
    particular = ParticularService.set_particular(params)
    @particular = ParticularService.destroy(particular)
    if @particular
      redirect_to particulars_path, notice: "Particular deleted successfully"
    else
      redirect_to particulars_path, notice: "Particular can't be deleted"
    end
  end

  def customer_reports
  end

  def new_customers_list
    if params[:customer_id].present? && params[:particular_id].present?
      @particular = Particular.find params[:particular_id]
      particular_name = @particular.name
      @customer_particulars = CustomerParticular.where(customer_id: params[:customer_id], particular_id: params[:particular_id])

      render json: { customer_particulars: @customer_particulars, particular_name: particular_name }
    else
      @customers = Customer.where("name LIKE ? OR mobile LIKE ?", "%#{params[:term]}%", "%#{params[:term]}%")

      render json: { customer_list: @customers }
    end
  end

  # Method to handle fetching customer particulars
  def customer_particulars_list
    @customer_particulars = CustomerParticular.where(customer_id: params[:customer_id], particular_id: params[:particular_id])
    render json: { customer_particulars: @customer_particulars }
  end

  private

  def particular_params
    params.require(:particular).permit(:name, measurement: [])
  end
end
