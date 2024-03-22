Rails.application.routes.draw do
  devise_for :users,
  controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }
  root to: "home#index"

  resources :customers
  get 'download_failed_records', to:"customers#download_failed_records"

  resources :employees
  resources :particulars
  resources :sales_invoices
  resources :customer_payments
  get "customers_list", to:"sales_invoices#customers_list"
  get "get_sales_invoice", to:"home#get_sales_invoice"
  get "generate_pdf", to:"sales_invoices#generate_pdf"
  post "import_customers", to:"customers#import_customers"
  post "change_password", to:"users#change_password"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
end
