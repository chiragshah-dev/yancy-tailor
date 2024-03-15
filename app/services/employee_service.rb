require "will_paginate"
class EmployeeService

  def self.set_employee(params)
    Employee.find(params[:id])
  end
 
  def self.all_employee
    @employees = Employee.paginate( page: params[:page])
  end

  def self.create(params)
    @employee = Employee.new(params)
    if @employee.save
      true
    else
      false
    end
  end

  def self.update(params, employee)
    if @employee = employee.update(params)
      true
    else
      false
    end
  end

  def self.destroy(employee)
    if @employee = employee.destroy
      true
    else
      false
    end
  end

end