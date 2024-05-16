Rails.application.routes.draw do
  devise_for :users,
  controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }
  root to: "home#index"

  resources :customers
  # Route for downloading failed records as CSV
  post 'download_failed_records', to: 'customers#download_failed_records'

  resources :employees
  resources :particulars
  resources :sales_invoices
  resources :customer_payments
  resources :companies

  get "customers_list", to:"sales_invoices#customers_list"
  get "get_sales_invoice", to:"home#get_sales_invoice"
  get "generate_pdf", to:"sales_invoices#generate_pdf"
  post "update_status", to:"sales_invoices#update_status"
  get "generate_customer_pdf", to:"sales_invoices#generate_customer_pdf"
  post "import_customers", to:"customers#import_customers"
  post "change_password", to:"users#change_password"
  get "profile", to:"users#profile"
  put "update_profile", to:"users#update_profile"
  post "update_profile_image", to:"users#update_profile_image"
  delete "remove_profile_image", to:"users#remove_profile_image"
  get "measurement_pdf", to:"customers#measurement_pdf"
  get "deleted_sales_invoices", to:"sales_invoices#deleted_sales_invoices"
  put "restore_invoice/:id", to:"sales_invoices#restore_invoice", as: :restore_invoice

  get 'customer_reports', to: "particulars#customer_reports"
  get 'new_customers_list', to: "particulars#new_customers_list"
  get 'customer_particulars_list', to: 'particulars#customer_particulars_list'

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
end
