class CompaniesController < ApplicationController
  def edit
  end

  def update
    @company = Company.find(params[:id])
    if @company.update(company_params)
      redirect_to edit_company_path(@company), notice: "Company updated successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @company.errors.full_messages.join(', ') })
    end
  end

  private

  def company_params
    params.require(:company).permit(:name, :mobile, :email, :address, :logo)
  end
end
