require "will_paginate"
class EmployeesController < ApplicationController
	def index
    @employees = Employee.paginate( page: params[:page], per_page: 5).order("created_at DESC")
  end

  def new
    @employee = Employee.new
  end

  def create
    @employee = EmployeeService.create(employee_params)
    if @employee
      redirect_to employees_path, notice: "Employee created successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @employee.errors.full_messages.join(', ') } )
    end
  end

  def edit
    @employee = EmployeeService.set_employee(params)
  end

  def update
    employee = EmployeeService.set_employee(params)
    @employee = EmployeeService.update(employee_params, employee)
    if @employee
      redirect_to employees_path, notice: "Employee updated successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @employee.errors.full_messages.join(', ') } )
    end
  end

  def show
    @employee = EmployeeService.set_employee(params)
  end

  def destroy
    employee = EmployeeService.set_employee(params)
    @employee = EmployeeService.destroy(employee)
    redirect_to employees_path, notice: "Employee deleted successfully"
  end

  private

  def employee_params
    params.require(:employee).permit(:email, :name, :mobile, :city, :state, :country, :address, :dob, :maritial_status, :hiring_date, :home_phone)
  end
end
